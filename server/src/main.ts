// Startet den Spieleserver: npm start (im Container: docker compose up -d, siehe README.md).
import { App } from "./app.ts";
import { scheduleBackups } from "./backup.ts";
import { loadConfig } from "./config.ts";
import { VERSION } from "./http.ts";
import { log } from "./log.ts";
import { createGameServer } from "./server.ts";

const [major, minor] = process.versions.node.split(".").map(Number);
if (major < 22 || (major === 22 && minor < 18)) {
  console.error(`Node ${process.versions.node} ist zu alt: gebraucht wird Node 22.18 oder neuer.`);
  process.exit(1);
}

const cfg = loadConfig();
const app = new App(cfg);
const server = createGameServer(app);
const backups = scheduleBackups(app);

server.http.listen(cfg.port, cfg.host, () => {
  log("start", { version: VERSION, port: cfg.port, computergegner_in_listen: cfg.botsInLists });
});

let stopping = false;
async function stop(signal: string): Promise<void> {
  if (stopping) return;
  stopping = true;
  log("stopp", { signal });
  if (backups) clearInterval(backups);
  await server.close();
  app.close();
  process.exit(0);
}
process.on("SIGTERM", () => void stop("SIGTERM"));
process.on("SIGINT", () => void stop("SIGINT"));
