// Liga-Ranglisten (docs/WETTBEWERB.md 3.): Liga-Gruppe (30 Kommandanten derselben Stufe) und Weltrangliste (die
// besten 100 in Legende). Die Liga-Gruppe füllen Computergegner auf, solange es zu wenig echte Spieler gibt.
import { botPid, type App } from "./app.ts";
import type { PlayerRow } from "./db.ts";
import { rankName, rankStep, season, seasonLeft, tierRange } from "./league.ts";
import { heldLeague } from "./player.ts";
import { Rng } from "./rng.ts";
import { HERO_IDS, LEAGUES, SEASON_DAYS } from "./rules.ts";

const GROUP = 30;
const WORLD = 100;

export interface LeagueRow {
  rank: number;
  pid: string;
  name: string;
  hero: string;
  trophies: number;
  me: boolean;
}

function sortRows(rows: LeagueRow[]): LeagueRow[] {
  rows.sort((a, b) => (a.trophies !== b.trophies ? b.trophies - a.trophies : Number(b.me) - Number(a.me)));
  rows.forEach((r, i) => (r.rank = i + 1));
  return rows;
}

/** Liga-Gruppe der laufenden Saison: die Nächsten derselben Stufe nach Pokalen, aufgefüllt bis 30 */
export function leagueBoard(app: App, p: PlayerRow): Record<string, unknown> {
  const now = app.nowS();
  const cur = season(now);
  const league = heldLeague(p);
  const [lo, hi] = tierRange(p.trophies, league);
  const real = app.db.prepare(`SELECT pid, name, hero, trophies FROM players
      WHERE season = ? AND trophies >= ? AND trophies < ? AND id != ? ORDER BY ABS(trophies - ?), id LIMIT ?`)
    .all(cur, lo, hi, p.id, p.trophies, GROUP - 1) as { pid: string; name: string; hero: string; trophies: number }[];
  const rows: LeagueRow[] = real.map((r) => ({ rank: 0, ...r, me: false }));
  if (app.cfg.botsInLists) {
    // Computergegner wie im Spiel ohne Server (Save.leaderboard): fest je Saison und Stufe, Pokale wachsen mit der Saison
    const rng = new Rng(cur * 101 + rankStep(p.trophies, league) * 7 + 3);
    const used = [p.name, ...real.map((r) => r.name)];
    const progress = 1 - seasonLeft(now) / (SEASON_DAYS * 86400);
    for (let i = 0; i < GROUP - 1; i++) {
      const name = app.names.botName(rng, used);
      used.push(name);
      const base = rng.range(lo, lo + (hi - lo) * 0.85);
      const gain = rng.range(0, (hi - lo) * 0.25);
      const hero = rng.pick(HERO_IDS);
      const pid = botPid(rng);
      if (rows.length < GROUP - 1) rows.push({ rank: 0, pid, name, hero, trophies: Math.trunc(base + gain * progress), me: false });
    }
  }
  rows.push({ rank: 0, pid: p.pid, name: p.name, hero: p.hero, trophies: p.trophies, me: true });
  return {
    league: LEAGUES[league].id,
    rank_name: rankName(p.trophies, league),
    season_left: seasonLeft(now),
    rows: sortRows(rows),
  };
}

/** Weltrangliste: die besten 100 in Legende (nur echte Spieler). Die eigene Zeile steht immer dabei. */
export function worldBoard(app: App, p: PlayerRow): Record<string, unknown> {
  const cur = season(app.nowS());
  const from = LEAGUES[LEAGUES.length - 1].from;
  const real = app.db.prepare(`SELECT id, pid, name, hero, trophies FROM players WHERE season = ? AND trophies >= ?
      ORDER BY trophies DESC, id LIMIT ?`).all(cur, from, WORLD) as
    { id: number; pid: string; name: string; hero: string; trophies: number }[];
  const rows: LeagueRow[] = real.map((r) => ({ rank: 0, pid: r.pid, name: r.name, hero: r.hero, trophies: r.trophies, me: r.id === p.id }));
  sortRows(rows);
  if (!rows.some((r) => r.me)) {
    let rank = 0;
    if (p.trophies >= from) {
      const above = app.db.prepare("SELECT COUNT(*) AS n FROM players WHERE season = ? AND trophies > ?").get(cur, p.trophies) as { n: number };
      rank = above.n + 1;
    }
    rows.push({ rank, pid: p.pid, name: p.name, hero: p.hero, trophies: p.trophies, me: true });
  }
  return { rows };
}
