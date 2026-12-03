// Nächtliche Sicherung: Abbild der Datenbank (VACUUM INTO, auch bei laufendem Server sicher), verschlüsselt mit
// AES-256-GCM. Der Schlüssel wird aus BACKUP_KEY abgeleitet (scrypt) und steht nur in der .env auf dem Mini-PC; ohne
// ihn lässt sich eine Sicherung nicht lesen. Aufbau einer Datei: „TDBK1“, Salz (16), IV (12), Prüfwert (16), Daten.
import { createCipheriv, createDecipheriv, randomBytes, scryptSync } from "node:crypto";
import { mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { join } from "node:path";
import type { App } from "./app.ts";
import { log } from "./log.ts";

const MAGIC = Buffer.from("TDBK1");
const SCRYPT = { N: 2 ** 15, r: 8, p: 1, maxmem: 64 * 1024 * 1024 };
export const BACKUP_PREFIX = "spiel-";
export const BACKUP_SUFFIX = ".tdbk";

function deriveKey(passphrase: string, salt: Buffer): Buffer {
  if (passphrase.length < 16) throw new Error("BACKUP_KEY fehlt oder ist kürzer als 16 Zeichen");
  return scryptSync(passphrase, salt, 32, SCRYPT);
}

export function encrypt(data: Buffer, passphrase: string): Buffer {
  const salt = randomBytes(16);
  const iv = randomBytes(12);
  const cipher = createCipheriv("aes-256-gcm", deriveKey(passphrase, salt), iv);
  const body = Buffer.concat([cipher.update(data), cipher.final()]);
  return Buffer.concat([MAGIC, salt, iv, cipher.getAuthTag(), body]);
}

export function decrypt(file: Buffer, passphrase: string): Buffer {
  if (!file.subarray(0, MAGIC.length).equals(MAGIC)) throw new Error("Das ist keine Sicherung dieses Servers");
  let o = MAGIC.length;
  const salt = file.subarray(o, (o += 16));
  const iv = file.subarray(o, (o += 12));
  const tag = file.subarray(o, (o += 16));
  const decipher = createDecipheriv("aes-256-gcm", deriveKey(passphrase, salt), iv);
  decipher.setAuthTag(tag);
  return Buffer.concat([decipher.update(file.subarray(o)), decipher.final()]);
}

function stamp(d: Date): string {
  const p = (n: number): string => String(n).padStart(2, "0");
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}_${p(d.getHours())}${p(d.getMinutes())}${p(d.getSeconds())}`;
}

/** Jetzt sichern; gibt den Pfad der Datei zurück. Ältere Sicherungen über BACKUP_KEEP hinaus werden gelöscht. */
export function backupNow(app: App): string {
  const dir = app.cfg.backupDir;
  if (!dir) throw new Error("BACKUP_DIR ist nicht gesetzt");
  mkdirSync(dir, { recursive: true });
  const name = `${BACKUP_PREFIX}${stamp(new Date(app.clock.now()))}`;
  const tmp = join(dir, `.${name}.db`);
  rmSync(tmp, { force: true });
  try {
    app.db.exec(`VACUUM INTO '${tmp.replaceAll("'", "''")}'`);
    const file = join(dir, name + BACKUP_SUFFIX);
    writeFileSync(file, encrypt(readFileSync(tmp), app.cfg.backupKey));
    prune(dir, app.cfg.backupKeep);
    return file;
  } finally {
    rmSync(tmp, { force: true });
  }
}

function prune(dir: string, keep: number): void {
  const files = readdirSync(dir).filter((f) => f.startsWith(BACKUP_PREFIX) && f.endsWith(BACKUP_SUFFIX)).sort();
  for (const f of files.slice(0, Math.max(0, files.length - keep))) rmSync(join(dir, f));
}

/** Einmal am Tag zur Stunde BACKUP_HOUR (Ortszeit des Containers, TZ) sichern */
export function scheduleBackups(app: App): NodeJS.Timeout | null {
  if (!app.cfg.backupDir || !app.cfg.backupKey) {
    log("sicherung_aus", { grund: "BACKUP_DIR oder BACKUP_KEY fehlt" });
    return null;
  }
  let lastDay = "";
  const check = (): void => {
    const now = new Date(app.clock.now());
    const day = now.toDateString();
    if (now.getHours() !== app.cfg.backupHour || day === lastDay) return;
    lastDay = day;
    try {
      const file = backupNow(app);
      log("sicherung", { datei: file.split("/").pop() ?? "" });
    } catch (e) {
      log("sicherung_fehler", { meldung: e instanceof Error ? e.message : String(e) });
    }
  };
  const t = setInterval(check, 5 * 60_000);
  t.unref();
  return t;
}
