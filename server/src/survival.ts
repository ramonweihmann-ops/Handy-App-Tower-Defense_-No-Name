// Überleben (docs/WETTBEWERB.md 4.): Läufe speichern, Wochenliste in Gruppen zu 50 mit ähnlicher Kampfkraft,
// Bestenliste, Wochenbelohnung. Solange es wenige echte Spieler gibt, füllen Computergegner die Listen auf
// (wie im Spiel ohne Server, Save.survival_week_board / survival_best_board).
import { ApiError, botPid, type App } from "./app.ts";
import { transaction, type PlayerRow } from "./db.ts";
import { powerTypical, week, weekEnd } from "./league.ts";
import { addReward, getPlayer, updatePlayer } from "./player.ts";
import { clamp, Rng } from "./rng.ts";
import {
  HERO_IDS, LEVEL_COUNT, SURVIVAL_BEST_LIST, SURVIVAL_BOSS_TIMES, SURVIVAL_END_FROM, SURVIVAL_GROUP,
  SURVIVAL_WEEK_REWARDS,
} from "./rules.ts";

/** Längster Lauf, den der Server annimmt (die Endphase beendet jeden Lauf nach etwa 15 Minuten) */
const MAX_RUN = 3600;
/** Spielraum für die Prüfung „so lange kann der Lauf seit dem letzten gar nicht gedauert haben“ (Sekunden) */
const RUN_SLACK = 30;

export interface BoardRow {
  rank: number;
  pid: string;
  name: string;
  hero: string;
  secs: number;
  me: boolean;
}

/** Wie viele Bosse bis zur Zeit secs gekommen sein können (SurvivalData.bosses_due) */
export function bossesDue(secs: number): number {
  let n = SURVIVAL_BOSS_TIMES.filter((t) => secs >= t).length;
  if (secs >= SURVIVAL_END_FROM) n += 1 + Math.trunc((secs - SURVIVAL_END_FROM) / 60);
  return n;
}

/** Kampfkraft-Bereich für die Wochengruppen: je Bereich etwa ±12 % */
export function bracket(power: number): number {
  return Math.round(Math.log(Math.max(power, 1)) / Math.log(1.25));
}

/** Kampfkraft aus einer Anfrage prüfen: ganze Zahl, höchstens dreimal so stark wie ein typischer Spieler der Station */
export function readPower(power: unknown, station: unknown): { power: number; station: number; suspicious: boolean } {
  const st = clamp(Math.trunc(Number(station) || 1), 1, LEVEL_COUNT);
  let pw = Math.trunc(Number(power) || 100);
  let suspicious = false;
  const max = powerTypical(st) * 3;
  if (pw > max) {
    pw = Math.round(max);
    suspicious = true;
  }
  return { power: Math.max(pw, 50), station: st, suspicious };
}

/** Einen Lauf speichern. Gibt Bestzeit, Wochenbestzeit und Platz in der Wochengruppe (vorher, nachher) zurück. */
export function recordRun(app: App, p: PlayerRow, body: Record<string, unknown>): Record<string, unknown> {
  let secs = Number(body.secs);
  let bosses = Math.trunc(Number(body.bosses) || 0);
  if (!Number.isFinite(secs) || secs < 0) throw new ApiError(400, "bad_request", "Die Zeit des Laufs fehlt.");
  const now = app.nowS();
  let suspicious = false;
  // Ein Lauf kann nicht länger gedauert haben als die Zeit seit dem letzten gemeldeten Lauf
  const limit = Math.min(MAX_RUN, p.surv_last > 0 ? now - p.surv_last + RUN_SLACK : MAX_RUN);
  if (secs > limit) {
    secs = Math.max(0, limit);
    suspicious = true;
  }
  if (bosses < 0 || bosses > bossesDue(secs)) {
    bosses = clamp(bosses, 0, bossesDue(secs));
    suspicious = true;
  }
  const pw = readPower(body.power, body.station);
  const hero = typeof body.hero === "string" && HERO_IDS.includes(body.hero) ? body.hero : p.hero;
  const wk = week(now);
  const rankBefore = weekRank(app, p, now);
  const out = transaction(app.db, () => {
    updatePlayer(app, p.id, {
      power: pw.power, station: pw.station, hero, surv_best: Math.max(p.surv_best, secs), surv_games: p.surv_games + 1,
      surv_last: now, suspicion: p.suspicion + (suspicious || pw.suspicious ? 1 : 0),
    });
    const fresh = getPlayer(app, p.id);
    const row = weekRow(app, fresh, wk) ?? joinGroup(app, fresh, wk);
    app.db.prepare("UPDATE survival_week SET best = MAX(best, ?), games = games + 1 WHERE player = ? AND week = ?")
      .run(secs, p.id, wk);
    return { fresh, weekBest: Math.max(row.best, secs) };
  });
  return {
    secs,
    bosses,
    best: out.fresh.surv_best,
    new_best: secs > p.surv_best + 0.5,
    week_best: out.weekBest,
    week_rank_before: rankBefore,
    week_rank: weekRank(app, out.fresh, now),
  };
}

interface WeekRow { player: number; week: number; grp: number; best: number; games: number; rewarded: number }
interface GroupRow { id: number; week: number; bracket: number; members: number; center: number; seed: number }

function weekRow(app: App, p: PlayerRow, wk: number): WeekRow | undefined {
  return app.db.prepare("SELECT * FROM survival_week WHERE player = ? AND week = ?").get(p.id, wk) as WeekRow | undefined;
}

/** In eine Wochengruppe mit ähnlicher Kampfkraft eintragen (neue Gruppe, wenn alle voll sind) */
function joinGroup(app: App, p: PlayerRow, wk: number): WeekRow {
  const br = bracket(p.power);
  let g = app.db.prepare("SELECT * FROM survival_groups WHERE week = ? AND bracket = ? AND members < ? ORDER BY id DESC LIMIT 1")
    .get(wk, br, SURVIVAL_GROUP) as GroupRow | undefined;
  if (!g) {
    const center = clamp(p.surv_best > 0 ? p.surv_best : 300, 240, 760);
    const info = app.db.prepare("INSERT INTO survival_groups (week, bracket, center, seed) VALUES (?, ?, ?, ?)")
      .run(wk, br, center, app.freshRng().int(0, 2 ** 31 - 1));
    g = { id: Number(info.lastInsertRowid), week: wk, bracket: br, members: 0, center, seed: 0 };
  }
  app.db.prepare("UPDATE survival_groups SET members = members + 1 WHERE id = ?").run(g.id);
  app.db.prepare("INSERT INTO survival_week (player, week, grp) VALUES (?, ?, ?)").run(p.id, wk, g.id);
  return weekRow(app, p, wk)!;
}

/** Computergegner einer Wochengruppe zur Zeit nowS (ihre Zeiten wachsen über die Woche) */
function weekBots(seed: number, center: number, wk: number, nowS: number, count: number, avoid: string[], app: App): BoardRow[] {
  const rng = new Rng(seed);
  const progress = clamp((nowS - (wk * 604800 - 3 * 86400)) / 604800, 0, 1);
  const used = [...avoid];
  const rows: BoardRow[] = [];
  for (let i = 0; i < SURVIVAL_GROUP - 1; i++) {
    const name = app.names.botName(rng, used);
    used.push(name);
    const full = center * rng.range(0.55, 1.4);
    const t = full * (0.55 + 0.45 * Math.pow(progress, 0.6)) * rng.range(0.97, 1.0);
    const hero = rng.pick(HERO_IDS);
    const pid = botPid(rng);
    if (rows.length < count) rows.push({ rank: 0, pid, name, hero, secs: Math.min(t, 1150), me: false });
  }
  return rows;
}

function sortBoard(rows: BoardRow[]): BoardRow[] {
  rows.sort((a, b) => (Math.abs(a.secs - b.secs) > 1e-6 ? b.secs - a.secs : Number(b.me) - Number(a.me)));
  rows.forEach((r, i) => (r.rank = i + 1));
  return rows;
}

/** Wochenliste der eigenen Gruppe (50 Plätze). Wer diese Woche noch nicht gespielt hat, sieht eine Vorschau. */
export function weekBoard(app: App, p: PlayerRow, nowS = app.nowS()): BoardRow[] {
  const wk = week(nowS);
  const row = weekRow(app, p, wk);
  if (!row) {
    const center = clamp(p.surv_best > 0 ? p.surv_best : 300, 240, 760);
    const seed = wk * 131 + Math.trunc(center / 30) * 17 + 5;
    const bots = app.cfg.botsInLists ? weekBots(seed, center, wk, nowS, SURVIVAL_GROUP - 1, [p.name], app) : [];
    return sortBoard([...bots, { rank: 0, pid: p.pid, name: p.name, hero: p.hero, secs: 0, me: true }]);
  }
  return groupBoard(app, row.grp, p.id, nowS);
}

function groupBoard(app: App, grp: number, me: number, nowS: number): BoardRow[] {
  const g = app.db.prepare("SELECT * FROM survival_groups WHERE id = ?").get(grp) as unknown as GroupRow;
  const real = app.db.prepare(`SELECT p.id, p.pid, p.name, p.hero, w.best FROM survival_week w JOIN players p ON p.id = w.player
      WHERE w.grp = ?`).all(grp) as { id: number; pid: string; name: string; hero: string; best: number }[];
  const rows: BoardRow[] = real.map((r) => ({ rank: 0, pid: r.pid, name: r.name, hero: r.hero, secs: r.best, me: r.id === me }));
  if (app.cfg.botsInLists) {
    rows.push(...weekBots(g.seed, g.center, g.week, nowS, SURVIVAL_GROUP - rows.length, real.map((r) => r.name), app));
  }
  return sortBoard(rows);
}

export function weekRank(app: App, p: PlayerRow, nowS = app.nowS()): number {
  const row = weekRow(app, p, week(nowS));
  if (!row || row.games === 0) return 0;
  return weekBoard(app, p, nowS).find((r) => r.me)?.rank ?? 0;
}

/** Bestenliste: die besten 100 aller Zeiten. Die eigene Zeile hat „rank“ 0, wenn sie nicht unter den ersten 100 ist. */
export function bestBoard(app: App, p: PlayerRow): BoardRow[] {
  const real = app.db.prepare("SELECT id, pid, name, hero, surv_best FROM players WHERE surv_best > 0 ORDER BY surv_best DESC LIMIT ?")
    .all(SURVIVAL_BEST_LIST) as { id: number; pid: string; name: string; hero: string; surv_best: number }[];
  let rows: BoardRow[] = real.map((r) => ({ rank: 0, pid: r.pid, name: r.name, hero: r.hero, secs: r.surv_best, me: r.id === p.id }));
  if (app.cfg.botsInLists) {
    const rng = new Rng(424242);
    const used = real.map((r) => r.name);
    let t = 1010;
    for (let i = 0; i < SURVIVAL_BEST_LIST; i++) {
      const name = app.names.botName(rng, used);
      used.push(name);
      rows.push({ rank: 0, pid: botPid(rng), name, hero: rng.pick(HERO_IDS), secs: t, me: false });
      t -= rng.range(2.0, 6.5) * (i < 20 ? 1.0 : 0.6);
    }
  }
  rows = sortBoard(rows).slice(0, SURVIVAL_BEST_LIST);
  if (!rows.some((r) => r.me)) rows.push({ rank: 0, pid: p.pid, name: p.name, hero: p.hero, secs: p.surv_best, me: true });
  return rows;
}

/** Belohnungen für abgelaufene Wochen hinterlegen: Platz in der Gruppe zum Wochenende (SurvivalData.WEEK_REWARDS) */
export function survivalWeekCheck(app: App, p: PlayerRow): void {
  const cur = week(app.nowS());
  const open = app.db.prepare("SELECT * FROM survival_week WHERE player = ? AND week < ? AND rewarded = 0")
    .all(p.id, cur) as unknown as WeekRow[];
  for (const w of open) {
    transaction(app.db, () => {
      if (w.games > 0) {
        const rank = groupBoard(app, w.grp, p.id, weekEnd(w.week) - 1).find((r) => r.me)?.rank ?? SURVIVAL_GROUP;
        const r = SURVIVAL_WEEK_REWARDS.find((x) => rank <= x[0]) ?? [0, 0, 0, 0];
        addReward(app, p.id, `survival:${w.week}`, "survival_week",
          { week: w.week, rank, gems: r[1], cards: r[2], shards: r[3] });
      }
      app.db.prepare("UPDATE survival_week SET rewarded = 1 WHERE player = ? AND week = ?").run(p.id, w.week);
    });
  }
}
