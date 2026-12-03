// Sicherung von Hand (Einstellungen aus der Umgebung wie beim Server):
//   npm run backup -- jetzt                          sofort sichern (auch bei laufendem Server)
//   npm run backup -- zurueck <datei.tdbk> <ziel.db>   Sicherung entschlüsseln (Wiederherstellen: README.md)
import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { App } from "./app.ts";
import { backupNow, decrypt } from "./backup.ts";
import { loadConfig } from "./config.ts";

const [cmd, a, b] = process.argv.slice(2);
const cfg = loadConfig();

if (cmd === "jetzt") {
  const app = new App(cfg);
  console.log(`Gesichert: ${backupNow(app)}`);
  app.close();
} else if (cmd === "zurueck" && a && b) {
  if (existsSync(b)) {
    console.error(`${b} gibt es schon. Bitte einen neuen Dateinamen wählen (nichts wird überschrieben).`);
    process.exit(1);
  }
  writeFileSync(b, decrypt(readFileSync(a), cfg.backupKey));
  console.log(`Entschlüsselt nach ${b}`);
} else {
  console.error("Aufruf: npm run backup -- jetzt | zurueck <datei.tdbk> <ziel.db>");
  process.exit(1);
}
