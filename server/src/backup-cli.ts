// Sicherung von Hand (Einstellungen aus der Umgebung wie beim Server):
//   npm run backup -- jetzt                            sofort sichern (auch bei laufendem Server)
//   npm run backup -- einspielen <datei.tdbk>          Sicherung zurückspielen (Server vorher anhalten!)
//   npm run backup -- zurueck <datei.tdbk> <ziel.db>   Sicherung nur entschlüsseln (zum Nachsehen)
// Beim Einspielen wird nichts gelöscht: Die bisherige Datenbank bleibt als spiel.db.vorher-<Zeit> liegen.
import { existsSync, readFileSync, renameSync, rmSync, writeFileSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import { App } from "./app.ts";
import { backupNow, decrypt } from "./backup.ts";
import { loadConfig } from "./config.ts";

const args = process.argv.slice(2);
const [cmd, a, b] = args;
const cfg = loadConfig();

function stop(msg: string): never {
  console.error(msg);
  process.exit(1);
}

if (cmd === "jetzt") {
  const app = new App(cfg);
  console.log(`Gesichert: ${backupNow(app)}`);
  app.close();
} else if (cmd === "einspielen" && a) {
  const db = cfg.dbPath;
  if (existsSync(`${db}-wal`) && !args.includes("--trotzdem")) {
    stop("Die Datenbank ist noch in Benutzung. Bitte zuerst den Server anhalten: docker compose stop spieleserver\n" +
      "(Ist der Server abgestürzt und läuft sicher nicht mehr: noch einmal mit --trotzdem.)");
  }
  const fresh = `${db}.neu`;
  writeFileSync(fresh, decrypt(readFileSync(a), cfg.backupKey));
  try {
    const check = new DatabaseSync(fresh);
    const n = check.prepare("SELECT COUNT(*) AS n FROM players").get() as { n: number };
    check.close();
    console.log(`Sicherung gelesen: ${n.n} Spieler`);
  } catch (e) {
    rmSync(fresh, { force: true });
    stop(`Die Sicherung ist keine gültige Datenbank: ${e instanceof Error ? e.message : String(e)}`);
  }
  const stamp = new Date().toISOString().replace(/[:.]/g, "-");
  for (const suffix of ["", "-wal", "-shm"]) {
    if (existsSync(db + suffix)) renameSync(db + suffix, `${db}.vorher-${stamp}${suffix}`);
  }
  renameSync(fresh, db);
  console.log(`Eingespielt. Die bisherige Datenbank liegt als ${db}.vorher-${stamp}. Jetzt: docker compose start spieleserver`);
} else if (cmd === "zurueck" && a && b) {
  if (existsSync(b)) stop(`${b} gibt es schon. Bitte einen neuen Dateinamen wählen (nichts wird überschrieben).`);
  writeFileSync(b, decrypt(readFileSync(a), cfg.backupKey));
  console.log(`Entschlüsselt nach ${b}`);
} else {
  stop("Aufruf: npm run backup -- jetzt | einspielen <datei.tdbk> | zurueck <datei.tdbk> <ziel.db>");
}
