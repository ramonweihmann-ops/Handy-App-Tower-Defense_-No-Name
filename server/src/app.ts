// Gemeinsamer Zustand des Servers: Einstellungen, Datenbank, Namensregeln, Uhr. Tests bauen sich ihren eigenen
// (Datenbank im Speicher, verstellbare Uhr).
import { randomBytes, randomInt } from "node:crypto";
import type { Config } from "./config.ts";
import { openDb, type Db } from "./db.ts";
import { NameRules } from "./names.ts";
import { Rng } from "./rng.ts";

export interface Clock {
  /** Millisekunden seit 1970 */
  now(): number;
}

export const realClock: Clock = { now: () => Date.now() };

export class App {
  readonly cfg: Config;
  readonly db: Db;
  readonly names: NameRules;
  clock: Clock;

  constructor(cfg: Config, clock: Clock = realClock, db?: Db) {
    this.cfg = cfg;
    this.clock = clock;
    this.db = db ?? openDb(cfg.dbPath);
    this.names = NameRules.load(cfg.rulesPath);
    const blocked = this.db.prepare("SELECT 1 FROM blocked_names WHERE key = ?");
    this.names.blocked = (key) => blocked.get(key) !== undefined;
  }

  /** Sekunden seit 1970 (ganze) */
  nowS(): number {
    return Math.floor(this.clock.now() / 1000);
  }

  /** Zufall für Dinge ohne festen Startwert (Zufallsnamen, Startwerte der Kämpfe) */
  freshRng(): Rng {
    return new Rng(randomInt(0, 2 ** 47));
  }

  close(): void {
    this.db.close();
  }
}

/** Fehler für die Antwort: { "error": { "code", "message" } } mit HTTP-Status */
export class ApiError extends Error {
  readonly status: number;
  readonly code: string;

  constructor(status: number, code: string, message: string) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

const PID_CHARS = "abcdefghjkmnpqrstuvwxyz23456789";

/** Öffentliche Kennung eines Spielers (in Ranglisten, zum Melden); verrät nichts über das Konto */
export function newPid(): string {
  const b = randomBytes(10);
  let s = "";
  for (const x of b) s += PID_CHARS[x % PID_CHARS.length];
  return s;
}

/** Kennung, die wie eine echte aussieht, für Computergegner (fester Startwert) */
export function botPid(rng: Rng): string {
  let s = "";
  for (let i = 0; i < 10; i++) s += PID_CHARS[rng.int(0, PID_CHARS.length - 1)];
  return s;
}
