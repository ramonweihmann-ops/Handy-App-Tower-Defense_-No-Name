// Sicherung: verschlüsseln, entschlüsseln, falscher Schlüssel, Sicherung einer laufenden Datenbank, alte löschen.
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { existsSync, mkdtempSync, readdirSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { DatabaseSync } from "node:sqlite";
import { test } from "node:test";
import { App } from "../src/app.ts";
import { backupNow, decrypt, encrypt } from "../src/backup.ts";
import { loadConfig } from "../src/config.ts";
import { createAccount } from "../src/accounts.ts";
import { FakeClock } from "./helpers.ts";

const KEY = "ein-langer-test-schluessel-fuer-die-sicherung";

test("verschlüsseln und entschlüsseln", () => {
  const data = Buffer.from("Hallo Spieleserver");
  const enc = encrypt(data, KEY);
  assert.ok(!enc.includes(data));
  assert.deepEqual(decrypt(enc, KEY), data);
  assert.throws(() => decrypt(enc, KEY + "x"));
  const broken = Buffer.from(enc);
  broken[broken.length - 1] ^= 1;
  assert.throws(() => decrypt(broken, KEY));
  assert.throws(() => encrypt(data, "kurz"));
});

test("Sicherung der Datenbank, Wiederherstellen, nur die letzten behalten", () => {
  const dir = mkdtempSync(join(tmpdir(), "spiel-test-"));
  try {
    const clock = new FakeClock();
    const app = new App(loadConfig({
      DB_PATH: join(dir, "daten", "spiel.db"), BACKUP_DIR: join(dir, "sicherung"), BACKUP_KEY: KEY, BACKUP_KEEP: "2",
    }), clock);
    const { player } = createAccount(app, { name: "Sternen Pilotin" });
    const files: string[] = [];
    for (let i = 0; i < 3; i++) {
      files.push(backupNow(app));
      clock.advance(86400);
    }
    app.close();
    const left = readdirSync(join(dir, "sicherung"));
    assert.deepEqual(left.sort(), files.slice(1).map((f) => f.split("/").pop()!).sort());
    // Wiederherstellen: entschlüsseln und öffnen
    const restored = join(dir, "zurueck.db");
    writeFileSync(restored, decrypt(readFileSync(files[2]), KEY));
    const db = new DatabaseSync(restored);
    const row = db.prepare("SELECT name FROM players WHERE pid = ?").get(player.pid) as { name: string };
    assert.equal(row.name, "Sternen Pilotin");
    db.close();
    // Im Klartext steht der Name nicht in der Sicherung
    assert.ok(!readFileSync(files[2]).includes(Buffer.from("Sternen Pilotin")));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});

test("Einspielen von Hand: nur bei angehaltenem Server, alte Datenbank bleibt liegen", () => {
  const dir = mkdtempSync(join(tmpdir(), "spiel-test-"));
  try {
    const env = { ...process.env, DB_PATH: join(dir, "spiel.db"), BACKUP_DIR: join(dir, "sicherung"), BACKUP_KEY: KEY };
    const cli = (...args: string[]) =>
      spawnSync(process.execPath, ["--disable-warning=ExperimentalWarning", "src/backup-cli.ts", ...args], { env, encoding: "utf8" });
    const app = new App(loadConfig(env), new FakeClock());
    const { player } = createAccount(app, { name: "Mondkind" });
    const file = backupNow(app);
    app.db.prepare("DELETE FROM players").run();
    // Server läuft noch (Datenbank offen): abgelehnt
    const busy = cli("einspielen", file);
    assert.equal(busy.status, 1);
    assert.match(busy.stderr, /noch in Benutzung/);
    app.close();
    const ok = cli("einspielen", file);
    assert.equal(ok.status, 0, ok.stderr);
    assert.match(ok.stdout, /1 Spieler/);
    const db = new DatabaseSync(join(dir, "spiel.db"));
    assert.equal((db.prepare("SELECT name FROM players WHERE pid = ?").get(player.pid) as { name: string }).name, "Mondkind");
    db.close();
    assert.ok(readdirSync(dir).some((f) => f.startsWith("spiel.db.vorher-")));
    // Nur entschlüsseln, nie überschreiben
    execFileSync(process.execPath, ["--disable-warning=ExperimentalWarning", "src/backup-cli.ts", "zurueck", file, join(dir, "x.db")], { env });
    assert.ok(existsSync(join(dir, "x.db")));
    assert.equal(cli("zurueck", file, join(dir, "x.db")).status, 1);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
