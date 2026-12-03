// Spielerkonto lesen und schreiben, Saisonwechsel (wie Save.mp_season_check im Spiel, hier beim nächsten Besuch).
import { ApiError, type App } from "./app.ts";
import { transaction, type PlayerRow } from "./db.ts";
import { leagueHeld, leagueIndex, season, seasonReset } from "./league.ts";
import { LEAGUES } from "./rules.ts";

export function getPlayer(app: App, id: number): PlayerRow {
  const p = app.db.prepare("SELECT * FROM players WHERE id = ?").get(id) as PlayerRow | undefined;
  if (!p) throw new ApiError(401, "unknown_player", "Dein Spielerkonto wurde nicht gefunden. Bitte starte das Spiel neu.");
  return p;
}

/** Felder eines Spielers ändern (Namen der Felder kommen nur aus dem Code, nie aus Anfragen) */
export function updatePlayer(app: App, id: number, fields: Partial<PlayerRow>): void {
  const keys = Object.keys(fields) as (keyof PlayerRow)[];
  if (keys.length === 0) return;
  const sql = `UPDATE players SET ${keys.map((k) => `${k} = ?`).join(", ")} WHERE id = ?`;
  app.db.prepare(sql).run(...keys.map((k) => fields[k] as string | number | null), id);
}

/** Liga, in der der Spieler steht (mit Abstiegsschutz) */
export function heldLeague(p: PlayerRow): number {
  return leagueHeld(p.trophies, p.league);
}

/** Belohnung für das Spiel hinterlegen; ref sorgt dafür, dass es jede Belohnung nur einmal gibt */
export function addReward(app: App, playerId: number, ref: string, kind: string, data: Record<string, unknown>): void {
  app.db.prepare("INSERT OR IGNORE INTO rewards (player, ref, kind, data, created) VALUES (?, ?, ?, ?, ?)")
    .run(playerId, ref, kind, JSON.stringify(data), app.nowS());
}

/**
 * Saisonwechsel (alle zwei Wochen): Wer in der letzten Saison gespielt hat, bekommt die Truhe der höchsten Liga, die
 * er in ihr erreicht hat (das Spiel kennt den Inhalt: MetaData.MP_SEASON_CHEST). Pokale über 1.000 sinken um ein
 * Viertel des Überschusses, die Liga richtet sich neu nach den Pokalen.
 */
export function seasonCheck(app: App, p: PlayerRow): PlayerRow {
  const cur = season(app.nowS());
  if (p.season === cur) return p;
  transaction(app.db, () => {
    let trophies = p.trophies;
    let league = p.league;
    if (p.season >= 0) {
      if (p.season_games > 0) {
        const best = Math.min(Math.max(Math.max(p.season_best, heldLeague(p)), 0), LEAGUES.length - 1);
        addReward(app, p.id, `season:${p.season}`, "season_chest",
          { season: p.season, league: best, league_name: LEAGUES[best].name });
      }
      trophies = seasonReset(p.trophies);
      league = leagueIndex(trophies);
    }
    updatePlayer(app, p.id, {
      season: cur, season_games: 0, trophies, league, season_best: leagueHeld(trophies, league),
    });
  });
  return getPlayer(app, p.id);
}
