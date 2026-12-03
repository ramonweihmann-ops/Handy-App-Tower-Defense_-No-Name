// Wertung, Ligen, Pokale, Saison und Kampfkraft: dieselben Regeln wie im Spiel (game/scripts/mp_data.gd).
import {
  BOSS_WAVE, LEAGUE_GUARD, LEAGUES, MATCH_TIME, POINTS_BOSS, POINTS_KILL, POINTS_SEC, POWER_TYPICAL, SEASON_CUT,
  SEASON_DAYS, SEASON_KEEP_FROM, TIER_NAMES, TROPHIES, WAVE_TIME, WAVES,
} from "./rules.ts";

export interface Standing {
  kills: number;
  bosses: number;
  secs: number;
}

export function points(kills: number, bosses: number, secs: number): number {
  return (kills - bosses) * POINTS_KILL + bosses * POINTS_BOSS + Math.trunc(Math.min(secs, MATCH_TIME)) * POINTS_SEC;
}

/** a hat länger durchgehalten und mehr Gegner besiegt als b */
function beats(a: Standing, b: Standing): boolean {
  return a.secs > b.secs && a.kills > b.kills;
}

/**
 * Ordnet die Teilnehmer nach Punkten; bei Gleichstand zählt die längere Zeit, dann mehr besiegte Gegner. Feste Regel
 * wie im Spiel: Wer früher gefallen ist UND weniger Gegner besiegt hat, steht immer hinter dem anderen.
 */
export function rank<T extends Standing>(entries: T[]): (T & { points: number; place: number })[] {
  const out = entries.map((e) => ({ ...e, points: points(e.kills, e.bosses, e.secs), place: 0 }));
  out.sort((a, b) => {
    if (a.points !== b.points) return b.points - a.points;
    if (a.secs !== b.secs) return b.secs - a.secs;
    return b.kills - a.kills;
  });
  let moved = true;
  while (moved) {
    moved = false;
    outer: for (let i = 0; i < out.length; i++) {
      for (let j = i + 1; j < out.length; j++) {
        if (beats(out[j], out[i])) {
          const [e] = out.splice(j, 1);
          out.splice(i, 0, e);
          moved = true;
          break outer;
        }
      }
    }
  }
  out.forEach((e, i) => (e.place = i + 1));
  return out;
}

export function leagueIndex(trophies: number): number {
  let idx = 0;
  LEAGUES.forEach((l, i) => {
    if (trophies >= l.from) idx = i;
  });
  return idx;
}

/** Liga mit Abstiegsschutz: aufwärts sofort, abwärts erst LEAGUE_GUARD Pokale unter der Grenze */
export function leagueHeld(trophies: number, held: number): number {
  const now = leagueIndex(trophies);
  if (now >= held) return now;
  held = Math.min(Math.max(held, 0), LEAGUES.length - 1);
  if (trophies >= LEAGUES[held].from - LEAGUE_GUARD) return held;
  return leagueHeld(trophies, held - 1);
}

/** Stufe in der Liga: 0 = III, 1 = II, 2 = I; die Legende hat keine Stufen */
export function tierIndex(trophies: number, league: number): number {
  let t = 0;
  LEAGUES[league].tiers.forEach((from, i) => {
    if (trophies >= from) t = i;
  });
  return t;
}

export function rankName(trophies: number, league: number): string {
  const l = LEAGUES[league];
  if (l.tiers.length < 2) return l.name;
  return `${l.name} ${TIER_NAMES[tierIndex(trophies, league)]}`;
}

export function rankStep(trophies: number, league: number): number {
  return league * 3 + tierIndex(trophies, league);
}

/** Pokalbereich der Stufe [ab, bis): die Gruppe der Liga-Rangliste */
export function tierRange(trophies: number, league: number): [number, number] {
  const tiers = LEAGUES[league].tiers;
  const t = tierIndex(trophies, league);
  let lo = tiers[t];
  let hi = lo + 2000;
  if (t + 1 < tiers.length) hi = tiers[t + 1];
  else if (league + 1 < LEAGUES.length) hi = LEAGUES[league + 1].from;
  if (trophies < lo) lo = Math.max(0, lo - LEAGUE_GUARD);
  return [lo, hi];
}

/** Pokale nach dem Saisonende: der Überschuss über SEASON_KEEP_FROM sinkt um ein Viertel */
export function seasonReset(trophies: number): number {
  if (trophies <= SEASON_KEEP_FROM) return trophies;
  return trophies - godotRound((trophies - SEASON_KEEP_FROM) * SEASON_CUT);
}

export function trophyDelta(trophies: number, place: number, league = -1): number {
  const idx = league >= 0 ? league : leagueIndex(trophies);
  const row = idx >= LEAGUES.length - 1 ? TROPHIES[TROPHIES.length - 1] : TROPHIES[Math.min(idx, TROPHIES.length - 2)];
  const d = row[Math.min(Math.max(place, 1), 4) - 1];
  return Math.max(d, -trophies);
}

/** Nummer der laufenden Saison (Sekunden seit 1970) */
export function season(nowS: number): number {
  return Math.floor(nowS / (SEASON_DAYS * 86400));
}

export function seasonLeft(nowS: number): number {
  return (season(nowS) + 1) * SEASON_DAYS * 86400 - nowS;
}

/** Woche wie beim wöchentlichen Event im Spiel (Wechsel Montag 0 Uhr UTC, MetaData.event_week) */
export function week(nowS: number): number {
  return Math.floor((nowS + 3 * 86400) / 604800);
}

/** Erste Sekunde nach dem Ende der Woche */
export function weekEnd(wk: number): number {
  return (wk + 1) * 604800 - 3 * 86400;
}

export function waveAt(secs: number): number {
  return Math.min(Math.max(Math.trunc(secs / WAVE_TIME) + 1, 1), WAVES);
}

/** Ab dieser Kampfzeit kann der Boss besiegt sein */
export const BOSS_FROM = (BOSS_WAVE - 1) * WAVE_TIME;

export function powerTypical(station: number): number {
  return interp(POWER_TYPICAL, station);
}

export function powerRel(power: number, station: number): number {
  return power / powerTypical(station);
}

/** Zwischen Stützstellen gleitend (logarithmisch) überblenden, wie MpData._interp */
export function interp(table: Record<number, number>, level: number): number {
  const keys = Object.keys(table).map(Number).sort((a, b) => a - b);
  if (level <= keys[0]) return table[keys[0]];
  for (let i = 1; i < keys.length; i++) {
    const a = keys[i - 1];
    const b = keys[i];
    if (level <= b) {
      const f = (level - a) / (b - a);
      return Math.exp(Math.log(table[a]) + (Math.log(table[b]) - Math.log(table[a])) * f);
    }
  }
  return table[keys[keys.length - 1]];
}

/** round() wie in Godot: x,5 von der Null weg */
export function godotRound(x: number): number {
  return Math.sign(x) * Math.round(Math.abs(x));
}
