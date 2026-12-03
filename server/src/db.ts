// Datenbank (SQLite, eingebaut in Node: node:sqlite). Schema als Migrationen, nur vorwärts: neue Änderungen hinten
// anhängen, bestehende nie ändern. Gespeichert wird nur, was das Spiel braucht (Name, Pokale, Zeiten, Zählerstände);
// keine Geräte-Kennung, keine IP-Adresse, keine E-Mail.
import { mkdirSync } from "node:fs";
import { dirname } from "node:path";
import { DatabaseSync } from "node:sqlite";

const MIGRATIONS: string[] = [
  // 1: erste Fassung (03.12.2026)
  `
  CREATE TABLE players (
    id INTEGER PRIMARY KEY,
    pid TEXT NOT NULL UNIQUE,
    token_hash TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    name_set INTEGER NOT NULL DEFAULT 0,
    name_time INTEGER NOT NULL DEFAULT 0,
    name_review INTEGER NOT NULL DEFAULT 0,
    name_before TEXT,
    hero TEXT NOT NULL DEFAULT 'dusty',
    trophies INTEGER NOT NULL DEFAULT 0,
    league INTEGER NOT NULL DEFAULT 0,
    best_league INTEGER NOT NULL DEFAULT 0,
    best_trophies INTEGER NOT NULL DEFAULT 0,
    games INTEGER NOT NULL DEFAULT 0,
    wins INTEGER NOT NULL DEFAULT 0,
    season INTEGER NOT NULL DEFAULT -1,
    season_games INTEGER NOT NULL DEFAULT 0,
    season_best INTEGER NOT NULL DEFAULT 0,
    power INTEGER NOT NULL DEFAULT 100,
    station INTEGER NOT NULL DEFAULT 1,
    last_opp TEXT NOT NULL DEFAULT '[]',
    last_result TEXT,
    surv_best REAL NOT NULL DEFAULT 0,
    surv_games INTEGER NOT NULL DEFAULT 0,
    surv_last INTEGER NOT NULL DEFAULT 0,
    suspicion INTEGER NOT NULL DEFAULT 0,
    created INTEGER NOT NULL,
    seen INTEGER NOT NULL
  );
  CREATE INDEX players_season_trophies ON players(season, trophies);
  CREATE INDEX players_surv_best ON players(surv_best);

  CREATE TABLE survival_groups (
    id INTEGER PRIMARY KEY,
    week INTEGER NOT NULL,
    bracket INTEGER NOT NULL,
    members INTEGER NOT NULL DEFAULT 0,
    center REAL NOT NULL,
    seed INTEGER NOT NULL
  );
  CREATE INDEX survival_groups_week ON survival_groups(week, bracket);

  CREATE TABLE survival_week (
    player INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
    week INTEGER NOT NULL,
    grp INTEGER NOT NULL REFERENCES survival_groups(id),
    best REAL NOT NULL DEFAULT 0,
    games INTEGER NOT NULL DEFAULT 0,
    rewarded INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (player, week)
  );
  CREATE INDEX survival_week_grp ON survival_week(grp);

  CREATE TABLE rewards (
    id INTEGER PRIMARY KEY,
    player INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
    ref TEXT NOT NULL,
    kind TEXT NOT NULL,
    data TEXT NOT NULL,
    created INTEGER NOT NULL,
    claimed INTEGER NOT NULL DEFAULT 0,
    UNIQUE (player, ref)
  );

  CREATE TABLE reports (
    target INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
    reporter INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    time INTEGER NOT NULL,
    resolved INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (target, reporter, name)
  );
  CREATE INDEX reports_reporter ON reports(reporter, time);

  CREATE TABLE blocked_names (key TEXT PRIMARY KEY, time INTEGER NOT NULL);
  CREATE TABLE approved_names (key TEXT PRIMARY KEY, time INTEGER NOT NULL);

  CREATE TABLE matches (
    id INTEGER PRIMARY KEY,
    station INTEGER NOT NULL,
    started INTEGER NOT NULL,
    ended INTEGER NOT NULL,
    real_players INTEGER NOT NULL,
    flagged INTEGER NOT NULL DEFAULT 0
  );
  `,
];

export interface PlayerRow {
  id: number;
  pid: string;
  token_hash: string;
  name: string;
  name_set: number;
  name_time: number;
  name_review: number;
  name_before: string | null;
  hero: string;
  trophies: number;
  league: number;
  best_league: number;
  best_trophies: number;
  games: number;
  wins: number;
  season: number;
  season_games: number;
  season_best: number;
  power: number;
  station: number;
  last_opp: string;
  last_result: string | null;
  surv_best: number;
  surv_games: number;
  surv_last: number;
  suspicion: number;
  created: number;
  seen: number;
}

export type Db = DatabaseSync;

export function openDb(path: string): Db {
  if (path !== ":memory:") mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  db.exec("PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 5000;");
  migrate(db);
  return db;
}

export function migrate(db: Db): void {
  const row = db.prepare("PRAGMA user_version").get() as { user_version: number };
  for (let v = row.user_version; v < MIGRATIONS.length; v++) {
    transaction(db, () => {
      db.exec(MIGRATIONS[v]);
      db.exec(`PRAGMA user_version = ${v + 1}`);
    });
  }
}

/** Mehrere Änderungen ganz oder gar nicht (innerhalb einer laufenden Transaktion einfach mitlaufen) */
export function transaction<T>(db: Db, fn: () => T): T {
  if (db.isTransaction) return fn();
  db.exec("BEGIN IMMEDIATE");
  try {
    const out = fn();
    db.exec("COMMIT");
    return out;
  } catch (e) {
    db.exec("ROLLBACK");
    throw e;
  }
}

export function schemaVersion(): number {
  return MIGRATIONS.length;
}
