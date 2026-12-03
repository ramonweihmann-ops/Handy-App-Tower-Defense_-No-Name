// Ein Mehrspieler-Kampf mit vier Kommandanten (docs/MULTIPLAYER.md). Jeder spielt auf seinem Handy dieselben Wellen
// (gleicher Startwert) und meldet etwa einmal pro Sekunde seinen Stand; der Server reicht die Live-Rangliste weiter,
// rechnet die Computergegner, prüft die Meldungen auf Plausibilität und bucht am Ende die Pokale.
import { randomBytes } from "node:crypto";
import type { App } from "./app.ts";
import { BotGroup } from "./bots.ts";
import { transaction } from "./db.ts";
import { BOSS_FROM, leagueHeld, rank, rankName, rankStep, trophyDelta } from "./league.ts";
import { log } from "./log.ts";
import type { MatchPlan } from "./matchmaking.ts";
import { getPlayer, heldLeague, seasonCheck, updatePlayer } from "./player.ts";
import { LEAGUES, MATCH_TIME } from "./rules.ts";

/** So weit darf die gemeldete Kampfzeit der Uhr des Servers voraus sein (Sekunden; Netz, Uhren) */
const TIME_SLACK = 3;
/** Mehr Gegner, als auf die Bahn kommen können, kann niemand besiegen: einer alle 0,32 s, dazu die ersten auf der Bahn */
const SPAWN_GAP = 0.32;
const KILL_BUFFER = 20;
/** Live-Rangliste so oft (ms) */
const LIVE_EVERY = 1000;

export type Send = (playerId: number, msg: Record<string, unknown>) => void;

export interface Seat {
  slot: number;
  pid: string;
  name: string;
  hero: string;
  trophies: number;
  /** null = Computergegner */
  playerId: number | null;
  kills: number;
  bosses: number;
  secs: number;
  out: boolean;
  done: boolean;
  flagged: boolean;
}

export class Match {
  readonly id = randomBytes(6).toString("hex");
  readonly seed: number;
  readonly station: number;
  readonly startAt: number;
  readonly seats: Seat[] = [];
  ended = false;
  private readonly app: App;
  private readonly send: Send;
  private readonly bots: BotGroup;
  private lastLive = 0;

  constructor(app: App, plan: MatchPlan, nowMs: number, send: Send) {
    this.app = app;
    this.send = send;
    const rng = app.freshRng();
    this.seed = rng.int(1, 2 ** 31 - 1);
    // Gegnerstufe der Gruppe: der mittlere Stand der echten Spieler (bei zweien der niedrigere)
    const stations = plan.players.map((p) => p.station).sort((a, b) => a - b);
    this.station = stations[Math.floor((stations.length - 1) / 2)];
    this.startAt = nowMs + app.cfg.matchCountdown * 1000;
    for (const p of plan.players) {
      this.seats.push({
        slot: 0, pid: p.pid, name: p.name, hero: p.hero, trophies: p.trophies, playerId: p.playerId,
        kills: 0, bosses: 0, secs: 0, out: false, done: false, flagged: false,
      });
    }
    const mean = (f: (x: (typeof plan.players)[number]) => number): number =>
      plan.players.reduce((s, p) => s + f(p), 0) / plan.players.length;
    this.bots = new BotGroup(app.names, plan.bots, {
      trophies: mean((p) => p.trophies),
      powerRel: mean((p) => p.powerRel),
      seed: rng.int(1, 2 ** 31 - 1),
      takenHeroes: plan.players.map((p) => p.hero),
      avoidNames: plan.players.map((p) => p.name),
    });
    for (const b of this.bots.bots) {
      this.seats.push({
        slot: 0, pid: b.pid, name: b.name, hero: b.hero, trophies: b.trophies, playerId: null,
        kills: 0, bosses: 0, secs: 0, out: false, done: false, flagged: false,
      });
    }
    // Plätze am Tisch gemischt, damit die Reihenfolge nichts verrät
    for (let i = this.seats.length - 1; i > 0; i--) {
      const j = rng.int(0, i);
      [this.seats[i], this.seats[j]] = [this.seats[j], this.seats[i]];
    }
    this.seats.forEach((s, i) => (s.slot = i));
  }

  /** Sekunden seit Kampfbeginn (vorher negativ) */
  elapsed(nowMs: number): number {
    return (nowMs - this.startAt) / 1000;
  }

  realSeats(): Seat[] {
    return this.seats.filter((s) => s.playerId !== null);
  }

  seatOf(playerId: number): Seat | undefined {
    return this.seats.find((s) => s.playerId === playerId);
  }

  /** Nachricht „start“ für einen Spieler (auch nach neuer Verbindung mitten im Kampf) */
  startMessage(seat: Seat, nowMs: number): Record<string, unknown> {
    const t = this.elapsed(nowMs);
    return {
      type: "start",
      match: this.id,
      seed: this.seed,
      station: this.station,
      slot: seat.slot,
      starts_in: Math.max(0, -t),
      elapsed: Math.max(0, t),
      duration: MATCH_TIME,
      players: this.seats.map((s) => ({ slot: s.slot, pid: s.pid, name: s.name, hero: s.hero, trophies: s.trophies })),
    };
  }

  /** Stand eines Spielers übernehmen (final = Kampf für ihn zu Ende). Unplausibles wird gekappt und vermerkt. */
  progress(playerId: number, msg: Record<string, unknown>, nowMs: number, final: boolean): void {
    const seat = this.seatOf(playerId);
    if (!seat || seat.done || this.ended) return;
    const t = this.elapsed(nowMs);
    if (t < -0.5) return;
    let secs = Number(msg.secs);
    let kills = Math.trunc(Number(msg.kills));
    let bosses = Math.trunc(Number(msg.bosses) || 0);
    if (!Number.isFinite(secs) || !Number.isFinite(kills)) return;
    const maxSecs = Math.min(MATCH_TIME, Math.max(0, t) + TIME_SLACK);
    if (secs > maxSecs) {
      secs = maxSecs;
      seat.flagged = true;
    }
    secs = Math.max(secs, seat.secs);
    if (bosses < 0 || bosses > 1 || (bosses > 0 && secs < BOSS_FROM - TIME_SLACK)) {
      bosses = bosses > 0 && secs >= BOSS_FROM - TIME_SLACK ? 1 : 0;
      seat.flagged = true;
    }
    bosses = Math.max(bosses, seat.bosses);
    const maxKills = Math.floor(secs / SPAWN_GAP) + KILL_BUFFER + bosses;
    if (kills > maxKills) {
      kills = maxKills;
      seat.flagged = true;
    }
    kills = Math.max(kills, seat.kills, bosses);
    seat.secs = secs;
    seat.kills = kills;
    seat.bosses = bosses;
    if (msg.out === true || final) {
      seat.out = secs < MATCH_TIME - 0.5;
      seat.done = true;
    }
  }

  private standings(): ReturnType<typeof rank<Seat>> {
    return rank(this.seats);
  }

  private liveMessage(t: number): Record<string, unknown> {
    return {
      type: "live",
      t: Math.max(0, t),
      rows: this.standings().map((s) => ({
        slot: s.slot, kills: s.kills, bosses: s.bosses, secs: s.secs, points: s.points, place: s.place, out: s.out,
      })),
    };
  }

  private syncBots(t: number): void {
    this.bots.step(t);
    const bySlot = this.seats.filter((s) => s.playerId === null);
    this.bots.bots.forEach((b, i) => {
      const s = bySlot.find((x) => x.pid === b.pid) ?? bySlot[i];
      s.kills = b.kills;
      s.bosses = b.bosses;
      s.secs = b.secs;
      s.out = b.out;
    });
  }

  /** Weiterrechnen; gibt true zurück, wenn der Kampf zu Ende ist */
  tick(nowMs: number): boolean {
    if (this.ended) return true;
    const t = this.elapsed(nowMs);
    if (t >= 0) this.syncBots(t);
    const real = this.realSeats();
    if (real.every((s) => s.done) || t >= MATCH_TIME + this.app.cfg.matchGrace) {
      this.end(nowMs);
      return true;
    }
    if (t >= 0 && nowMs - this.lastLive >= LIVE_EVERY) {
      this.lastLive = nowMs;
      const msg = this.liveMessage(t);
      for (const s of real) this.send(s.playerId!, msg);
    }
    return false;
  }

  /** Spieler bricht ab (Spiel geschlossen): gilt als ausgeschieden mit dem letzten Stand */
  forfeit(playerId: number): void {
    const seat = this.seatOf(playerId);
    if (seat && !seat.done) {
      seat.out = seat.secs < MATCH_TIME - 0.5;
      seat.done = true;
    }
  }

  /** Kampf werten: Computergegner zu Ende rechnen, Plätze, Pokale buchen, Ergebnis schicken */
  end(nowMs: number): void {
    if (this.ended) return;
    this.ended = true;
    this.syncBots(MATCH_TIME);
    for (const s of this.realSeats()) {
      if (!s.done) {
        s.out = s.secs < MATCH_TIME - 0.5;
        s.done = true;
      }
    }
    const table = this.standings();
    const rows = table.map((s) => ({
      slot: s.slot, pid: s.pid, name: s.name, hero: s.hero, kills: s.kills, bosses: s.bosses, secs: s.secs,
      points: s.points, place: s.place,
    }));
    const app = this.app;
    let flagged = 0;
    for (const s of table) {
      if (s.playerId === null) continue;
      if (s.flagged) flagged++;
      let result: Record<string, unknown>;
      try {
        result = transaction(app.db, () => this.book(s.playerId!, s.place, s.flagged, rows));
      } catch {
        continue; // Konto inzwischen gelöscht
      }
      this.send(s.playerId, result);
    }
    app.db.prepare("INSERT INTO matches (station, started, ended, real_players, flagged) VALUES (?, ?, ?, ?, ?)")
      .run(this.station, Math.floor(this.startAt / 1000), Math.floor(nowMs / 1000), this.realSeats().length, flagged);
    log("kampf_ende", { echte: this.realSeats().length, verdacht: flagged, sekunden: Math.round(this.elapsed(nowMs)) });
  }

  private book(playerId: number, place: number, flagged: boolean, rows: Record<string, unknown>[]): Record<string, unknown> {
    const app = this.app;
    const p = seasonCheck(app, getPlayer(app, playerId));
    const before = p.trophies;
    const lb = heldLeague(p);
    const d = trophyDelta(before, place, lb);
    const after = before + d;
    const la = leagueHeld(after, lb);
    const rankUp = la > lb ? 2 : rankStep(after, la) > rankStep(before, lb) ? 1 : 0;
    const result = {
      type: "result",
      match: this.id,
      place,
      delta: d,
      trophies: after,
      league: la,
      league_id: LEAGUES[la].id,
      rank_name: rankName(after, la),
      rank_up: rankUp,
      rows,
    };
    updatePlayer(app, playerId, {
      trophies: after,
      league: la,
      best_league: Math.max(p.best_league, la),
      best_trophies: Math.max(p.best_trophies, after),
      games: p.games + 1,
      wins: p.wins + (place === 1 ? 1 : 0),
      season_games: p.season_games + 1,
      season_best: Math.max(p.season_best, la),
      last_opp: JSON.stringify(this.seats.filter((x) => x.playerId !== playerId).map((x) => x.pid)),
      last_result: JSON.stringify(result),
      suspicion: p.suspicion + (flagged ? 1 : 0),
    });
    return result;
  }
}
