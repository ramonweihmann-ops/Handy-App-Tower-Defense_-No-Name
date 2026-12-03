// Konten (anonym), Profil, Namenswechsel, Melden von Namen, Löschen. Regeln: docs/WETTBEWERB.md 3. „Kontoname“.
import { createHash, randomBytes } from "node:crypto";
import { ApiError, newPid, type App } from "./app.ts";
import { transaction, type PlayerRow } from "./db.ts";
import { leagueIndex, rankName, season, seasonLeft, tierIndex } from "./league.ts";
import { getPlayer, heldLeague, seasonCheck, updatePlayer } from "./player.ts";
import { HERO_IDS, LEAGUES } from "./rules.ts";
import { survivalWeekCheck } from "./survival.ts";

/** Höchstens so viele Meldungen schickt ein Spieler am Tag */
const REPORTS_PER_DAY = 20;

export function hashToken(token: string): string {
  return createHash("sha256").update(token).digest("hex");
}

/**
 * Neues Konto. Aus dem Spielstand dürfen Pokale (bis IMPORT_TROPHIES_MAX), ein schon gewählter Name (wird noch einmal
 * geprüft) und der Held fürs Spielerbild mitkommen. Antwort: der Schlüssel (nur dieses eine Mal, gespeichert wird nur
 * seine Prüfsumme) und das Profil.
 */
export function createAccount(app: App, body: Record<string, unknown>): { token: string; player: PlayerRow } {
  const token = randomBytes(32).toString("base64url");
  const now = app.nowS();
  const trophies = Math.min(Math.max(Math.trunc(Number(body.trophies) || 0), 0), app.cfg.importTrophiesMax);
  let name = app.names.randomName(app.freshRng());
  let nameSet = 0;
  if (typeof body.name === "string" && app.names.check(body.name) === "") {
    name = app.names.clean(body.name);
    // schon im Spiel gewählt: zählt als gewählt, der nächste Wechsel ist trotzdem gleich möglich
    nameSet = 1;
  }
  const hero = typeof body.hero === "string" && HERO_IDS.includes(body.hero) ? body.hero : "dusty";
  const league = leagueIndex(trophies);
  const info = app.db.prepare(`INSERT INTO players (pid, token_hash, name, name_set, hero, trophies, league, best_league,
      best_trophies, season, season_best, created, seen) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`)
    .run(newPid(), hashToken(token), name, nameSet, hero, trophies, league, league, trophies, season(now), league, now, now);
  return { token, player: getPlayer(app, Number(info.lastInsertRowid)) };
}

/** Spieler zum Schlüssel (Kopfzeile „Authorization: Bearer …“ oder Anmeldung im Kampf) */
export function authenticate(app: App, token: unknown): PlayerRow {
  if (typeof token !== "string" || token.length < 20 || token.length > 100) {
    throw new ApiError(401, "login", "Anmeldung fehlgeschlagen. Bitte starte das Spiel neu.");
  }
  const p = app.db.prepare("SELECT * FROM players WHERE token_hash = ?").get(hashToken(token)) as PlayerRow | undefined;
  if (!p) throw new ApiError(401, "login", "Anmeldung fehlgeschlagen. Bitte starte das Spiel neu.");
  return p;
}

/** Bei jedem Besuch: zuletzt gesehen, Saison- und Wochenwechsel nachholen */
export function refresh(app: App, p: PlayerRow): PlayerRow {
  updatePlayer(app, p.id, { seen: app.nowS() });
  p = seasonCheck(app, getPlayer(app, p.id));
  survivalWeekCheck(app, p);
  return getPlayer(app, p.id);
}

/** Ab wann der Name wieder geändert werden darf (0 = jetzt). Der erste eigene Name ist frei, danach einmal in 30 Tagen. */
export function nameChangeFrom(app: App, p: PlayerRow): number {
  if (p.name_set === 0 || p.name_review === 1) return 0;
  const next = p.name_time + app.names.changeDays * 86400;
  return app.nowS() >= next ? 0 : next;
}

export function profile(app: App, p: PlayerRow): Record<string, unknown> {
  const league = heldLeague(p);
  const rewards = app.db.prepare("SELECT id, kind, data FROM rewards WHERE player = ? AND claimed = 0 ORDER BY id")
    .all(p.id) as { id: number; kind: string; data: string }[];
  const now = app.nowS();
  return {
    pid: p.pid,
    name: p.name,
    name_in_review: p.name_review === 1,
    name_change_from: nameChangeFrom(app, p),
    hero: p.hero,
    trophies: p.trophies,
    league,
    league_id: LEAGUES[league].id,
    league_name: LEAGUES[league].name,
    rank_name: rankName(p.trophies, league),
    tier: tierIndex(p.trophies, league),
    best_league: p.best_league,
    best_trophies: p.best_trophies,
    games: p.games,
    wins: p.wins,
    season: { number: season(now), left: seasonLeft(now), games: p.season_games, best_league: p.season_best },
    survival: { best: p.surv_best, games: p.surv_games },
    rewards: rewards.map((r) => ({ id: r.id, kind: r.kind, ...JSON.parse(r.data) })),
    last_result: p.last_result ? JSON.parse(p.last_result) : null,
  };
}

/** Ergebnis des letzten Kampfes ist beim Spiel angekommen */
export function clearLastResult(app: App, p: PlayerRow): void {
  if (p.last_result) updatePlayer(app, p.id, { last_result: null });
}

export function changeName(app: App, p: PlayerRow, raw: unknown): PlayerRow {
  if (typeof raw !== "string") throw new ApiError(400, "bad_request", "Bitte gib einen Namen ein.");
  const n = app.names.clean(raw);
  if (n === p.name) throw new ApiError(409, "name_same", "Das ist schon dein Name.");
  const err = app.names.check(n);
  if (err !== "") throw new ApiError(422, "name_invalid", err);
  const from = nameChangeFrom(app, p);
  if (from > 0) {
    const d = new Date(from * 1000);
    const dd = String(d.getUTCDate()).padStart(2, "0");
    const mm = String(d.getUTCMonth() + 1).padStart(2, "0");
    throw new ApiError(409, "name_locked", `Deinen Namen kannst du ab dem ${dd}.${mm}.${d.getUTCFullYear()} wieder ändern.`);
  }
  updatePlayer(app, p.id, { name: n, name_set: p.name_set + 1, name_time: app.nowS(), name_review: 0, name_before: null });
  return getPlayer(app, p.id);
}

/**
 * Einen Namen melden (aus einer Rangliste, über die öffentliche Kennung). Antwortet immer gleich, auch bei
 * Computergegnern und unbekannten Kennungen. Melden genug verschiedene Spieler denselben Namen, bekommt der Spieler bis
 * zur Prüfung einen Zufallsnamen.
 */
export function reportName(app: App, reporter: PlayerRow, pid: unknown): void {
  if (typeof pid !== "string" || pid.length > 20) throw new ApiError(400, "bad_request", "Unbekannter Spieler.");
  const now = app.nowS();
  const today = app.db.prepare("SELECT COUNT(*) AS n FROM reports WHERE reporter = ? AND time > ?")
    .get(reporter.id, now - 86400) as { n: number };
  if (today.n >= REPORTS_PER_DAY) {
    throw new ApiError(429, "too_many_reports", "Du hast heute schon viele Namen gemeldet. Danke für deine Hilfe!");
  }
  const target = app.db.prepare("SELECT * FROM players WHERE pid = ?").get(pid) as PlayerRow | undefined;
  if (!target || target.id === reporter.id || target.name_review === 1) return;
  const key = app.names.key(target.name);
  if (app.db.prepare("SELECT 1 FROM approved_names WHERE key = ?").get(key)) return;
  transaction(app.db, () => {
    app.db.prepare("INSERT OR IGNORE INTO reports (target, reporter, name, time) VALUES (?, ?, ?, ?)")
      .run(target.id, reporter.id, target.name, now);
    const count = app.db.prepare("SELECT COUNT(*) AS n FROM reports WHERE target = ? AND name = ? AND resolved = 0")
      .get(target.id, target.name) as { n: number };
    if (count.n >= app.cfg.reportsToHide) {
      updatePlayer(app, target.id, {
        name_before: target.name, name: app.names.randomName(app.freshRng()), name_review: 1,
      });
    }
  });
}

/** Für die Verwaltung: Namen, die bis zur Prüfung ersetzt sind */
export function reviewList(app: App): Record<string, unknown>[] {
  return app.db.prepare(`SELECT p.pid, p.name_before AS reported_name, p.name AS shown_name,
      (SELECT COUNT(*) FROM reports r WHERE r.target = p.id AND r.name = p.name_before AND r.resolved = 0) AS reports
      FROM players p WHERE p.name_review = 1 ORDER BY p.id`).all() as Record<string, unknown>[];
}

/** Prüfung eines gemeldeten Namens: „approve“ = Name zurück, „block“ = Name bleibt gesperrt (auch für alle anderen) */
export function decideReview(app: App, pid: string, decision: unknown): void {
  const p = app.db.prepare("SELECT * FROM players WHERE pid = ? AND name_review = 1").get(pid) as PlayerRow | undefined;
  if (!p || !p.name_before) throw new ApiError(404, "not_found", "Diese Meldung gibt es nicht (mehr).");
  const key = app.names.key(p.name_before);
  const now = app.nowS();
  transaction(app.db, () => {
    if (decision === "approve") {
      app.db.prepare("INSERT OR IGNORE INTO approved_names (key, time) VALUES (?, ?)").run(key, now);
      updatePlayer(app, p.id, { name: p.name_before!, name_review: 0, name_before: null });
    } else if (decision === "block") {
      app.db.prepare("INSERT OR IGNORE INTO blocked_names (key, time) VALUES (?, ?)").run(key, now);
      // Zufallsname bleibt; einen neuen eigenen darf er gleich wählen
      updatePlayer(app, p.id, { name_review: 0, name_before: null, name_time: 0 });
    } else {
      throw new ApiError(400, "bad_request", "Entscheidung „approve“ oder „block“ fehlt.");
    }
    app.db.prepare("UPDATE reports SET resolved = 1 WHERE target = ?").run(p.id);
  });
}

/** Belohnung abholen: Das Spiel schreibt sie gut und meldet sie hier als abgeholt (jede nur einmal) */
export function claimReward(app: App, p: PlayerRow, id: number): Record<string, unknown> {
  const r = app.db.prepare("SELECT * FROM rewards WHERE id = ? AND player = ?").get(id, p.id) as
    { id: number; kind: string; data: string; claimed: number } | undefined;
  if (!r) throw new ApiError(404, "not_found", "Diese Belohnung gibt es nicht.");
  if (r.claimed) throw new ApiError(409, "already_claimed", "Diese Belohnung hast du schon abgeholt.");
  app.db.prepare("UPDATE rewards SET claimed = ? WHERE id = ?").run(app.nowS(), id);
  return { id: r.id, kind: r.kind, ...JSON.parse(r.data) };
}

/** Konto löschen (Datenschutz: Löschung auf Wunsch) */
export function deleteAccount(app: App, p: PlayerRow): void {
  app.db.prepare("DELETE FROM players WHERE id = ?").run(p.id);
}

