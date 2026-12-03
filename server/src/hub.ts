// Verbindungen für Gegnersuche und Live-Kampf (WebSocket, Nachrichten als JSON mit „type“).
//
// Spiel → Server                                   Server → Spiel
//   hello {token, protocol}                          welcome {protocol, player}
//   search {station, power, hero}                    searching {waited, stage}   (jede Sekunde)
//   cancel                                           cancelled
//                                                    start {match, seed, station, slot, starts_in, elapsed, players}
//   progress {secs, kills, bosses, out}  (~1/s)      live {t, rows}              (jede Sekunde)
//   finish {secs, kills, bosses}                     result {place, delta, trophies, rank_name, rank_up, rows}
//   result_ok                                        error {error: {code, message}}
//   leave  (Kampf aufgeben)
import { ApiError, type App } from "./app.ts";
import { authenticate, clearLastResult, profile, refresh } from "./accounts.ts";
import { powerTypical } from "./league.ts";
import { log } from "./log.ts";
import { Match } from "./match.ts";
import { Matchmaker, type Seeker } from "./matchmaking.ts";
import { getPlayer, updatePlayer } from "./player.ts";
import { clamp } from "./rng.ts";
import { HERO_IDS } from "./rules.ts";
import { readPower } from "./survival.ts";

export const PROTOCOL = 1;

export interface Conn {
  send(msg: Record<string, unknown>): void;
  close(code: number, reason: string): void;
  playerId: number | null;
}

export class Hub {
  readonly mm: Matchmaker;
  private readonly app: App;
  private readonly conns = new Map<number, Conn>();
  private readonly matches = new Set<Match>();
  private readonly byPlayer = new Map<number, Match>();
  private readonly lastStatus = new Map<number, number>();
  private timer: NodeJS.Timeout | null = null;

  constructor(app: App) {
    this.app = app;
    this.mm = new Matchmaker(app.cfg.searchStages, app.cfg.botFillAfter);
  }

  start(intervalMs = 200): void {
    this.timer = setInterval(() => {
      try {
        this.tick();
      } catch (e) {
        log("fehler", { ort: "takt", meldung: e instanceof Error ? e.message : String(e) });
      }
    }, intervalMs);
  }

  stop(): void {
    if (this.timer) clearInterval(this.timer);
    this.timer = null;
  }

  stats(): { online: number; waiting: number; matches: number } {
    return { online: this.conns.size, waiting: this.mm.waiting, matches: this.matches.size };
  }

  private sendTo = (playerId: number, msg: Record<string, unknown>): void => {
    this.conns.get(playerId)?.send(msg);
  };

  private error(conn: Conn, code: string, message: string): void {
    conn.send({ type: "error", error: { code, message } });
  }

  onMessage(conn: Conn, raw: unknown): void {
    if (typeof raw !== "object" || raw === null) return this.error(conn, "bad_message", "Unbekannte Nachricht.");
    const msg = raw as Record<string, unknown>;
    try {
      if (msg.type === "hello") return this.hello(conn, msg);
      if (conn.playerId === null) return this.error(conn, "login", "Bitte zuerst anmelden.");
      const id = conn.playerId;
      const now = this.app.clock.now();
      switch (msg.type) {
        case "search":
          return this.search(conn, id, msg);
        case "cancel":
          this.mm.remove(id);
          return conn.send({ type: "cancelled" });
        case "progress":
          return this.byPlayer.get(id)?.progress(id, msg, now, false);
        case "finish":
          return this.byPlayer.get(id)?.progress(id, msg, now, true);
        case "leave":
          return this.byPlayer.get(id)?.forfeit(id);
        case "result_ok":
          return clearLastResult(this.app, getPlayer(this.app, id));
        case "ping":
          return conn.send({ type: "pong" });
        default:
          return this.error(conn, "bad_message", "Unbekannte Nachricht.");
      }
    } catch (e) {
      if (e instanceof ApiError) return this.error(conn, e.code, e.message);
      throw e;
    }
  }

  private hello(conn: Conn, msg: Record<string, unknown>): void {
    if (msg.protocol !== PROTOCOL) {
      this.error(conn, "update_needed", "Bitte aktualisiere das Spiel, um online zu spielen.");
      return conn.close(4002, "update");
    }
    let p;
    try {
      p = refresh(this.app, authenticate(this.app, msg.token));
    } catch (e) {
      if (e instanceof ApiError) {
        this.error(conn, e.code, e.message);
        return conn.close(4001, "login");
      }
      throw e;
    }
    const old = this.conns.get(p.id);
    if (old && old !== conn) {
      old.playerId = null;
      old.close(4000, "anderswo angemeldet");
    }
    conn.playerId = p.id;
    this.conns.set(p.id, conn);
    conn.send({ type: "welcome", protocol: PROTOCOL, player: profile(this.app, p) });
    clearLastResult(this.app, p);
    const m = this.byPlayer.get(p.id);
    if (m && !m.ended) {
      const seat = m.seatOf(p.id)!;
      conn.send(m.startMessage(seat, this.app.clock.now()));
    }
  }

  private search(conn: Conn, id: number, msg: Record<string, unknown>): void {
    const m = this.byPlayer.get(id);
    if (m && !m.ended) return this.error(conn, "in_match", "Du bist schon in einem Kampf.");
    const p = getPlayer(this.app, id);
    const pw = readPower(msg.power, msg.station);
    const hero = typeof msg.hero === "string" && HERO_IDS.includes(msg.hero) ? msg.hero : p.hero;
    updatePlayer(this.app, id, {
      power: pw.power, station: pw.station, hero, suspicion: p.suspicion + (pw.suspicious ? 1 : 0),
    });
    let lastOpp: string[] = [];
    try {
      lastOpp = JSON.parse(p.last_opp) as string[];
    } catch {
      lastOpp = [];
    }
    const now = this.app.clock.now();
    const seeker: Seeker = {
      playerId: id, pid: p.pid, name: p.name, hero, trophies: p.trophies, power: pw.power,
      powerRel: clamp(pw.power / powerTypical(pw.station), 0.3, 3), station: pw.station, lastOpp, since: now,
    };
    this.mm.add(seeker);
    this.lastStatus.set(id, now);
    conn.send({ type: "searching", waited: 0, stage: 0 });
  }

  onClose(conn: Conn): void {
    const id = conn.playerId;
    if (id === null || this.conns.get(id) !== conn) return;
    this.conns.delete(id);
    // Wer während der Suche geht, sucht nicht weiter; im Kampf zählt der letzte Stand (Rückkehr ist möglich)
    this.mm.remove(id);
  }

  tick(): void {
    const now = this.app.clock.now();
    for (const plan of this.mm.tick(now)) {
      const m = new Match(this.app, plan, now, this.sendTo);
      this.matches.add(m);
      for (const s of m.realSeats()) {
        this.byPlayer.set(s.playerId!, m);
        this.lastStatus.delete(s.playerId!);
        this.sendTo(s.playerId!, m.startMessage(s, now));
      }
      log("kampf_start", { echte: plan.players.length, computer: plan.bots });
    }
    for (const [id, last] of this.lastStatus) {
      const st = this.mm.status(id, now);
      if (!st) {
        this.lastStatus.delete(id);
      } else if (now - last >= 1000) {
        this.lastStatus.set(id, now);
        this.sendTo(id, { type: "searching", waited: Math.floor(st.waited), stage: st.stage });
      }
    }
    for (const m of this.matches) {
      if (m.tick(now)) {
        this.matches.delete(m);
        for (const s of m.realSeats()) {
          if (this.byPlayer.get(s.playerId!) === m) this.byPlayer.delete(s.playerId!);
        }
      }
    }
  }

  /** Beim Herunterfahren: laufende Kämpfe mit dem letzten Stand werten */
  endAll(): void {
    const now = this.app.clock.now();
    for (const m of this.matches) m.end(now);
    this.matches.clear();
    this.byPlayer.clear();
  }
}
