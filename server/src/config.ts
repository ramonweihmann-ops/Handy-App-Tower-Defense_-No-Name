// Einstellungen aus Umgebungsvariablen (im Container aus der Datei .env, siehe .env.beispiel).
// Geheimnisse (ADMIN_TOKEN, BACKUP_KEY, der Tunnel-Schlüssel) stehen nie im Code, nur in .env auf dem Mini-PC.
import { fileURLToPath } from "node:url";

export interface SearchStage {
  /** bis zu dieser Wartezeit (Sekunden) gilt die Stufe */
  until: number;
  /** Pokale höchstens so weit entfernt */
  trophies: number;
  /** Kampfkraft höchstens so viel Anteil entfernt (0,1 = ±10 %) */
  power: number;
}

export interface Config {
  port: number;
  host: string;
  dbPath: string;
  rulesPath: string;
  /** Hinter Cloudflare Tunnel: Adresse des Geräts aus CF-Connecting-IP (nur für Mengenbegrenzung, nie gespeichert) */
  trustProxy: boolean;
  adminToken: string;
  backupDir: string;
  backupKey: string;
  backupHour: number;
  backupKeep: number;
  /** Ranglisten mit Computergegnern auffüllen, solange es wenige echte Spieler gibt */
  botsInLists: boolean;
  searchStages: SearchStage[];
  /** Ab dieser Wartezeit (Sekunden) füllen Computergegner die freien Plätze */
  botFillAfter: number;
  /** Sekunden zwischen „Gegner gefunden“ und Kampfbeginn (Vorstellung der vier Kommandanten im Spiel) */
  matchCountdown: number;
  /** Sekunden nach der Kampfzeit, bis der Kampf auch ohne letzte Meldung gewertet wird */
  matchGrace: number;
  /** So viele verschiedene Spieler müssen einen Namen melden, bis er bis zur Prüfung ersetzt wird */
  reportsToHide: number;
  /** Höchstens so viele Pokale werden beim Anlegen des Kontos aus dem Spielstand übernommen */
  importTrophiesMax: number;
  /** Mengenbegrenzung je Gerät: Anfragen je Minute, neue Konten je Stunde */
  rateRequestsPerMin: number;
  rateAccountsPerHour: number;
}

const ROOT = fileURLToPath(new URL("../../", import.meta.url));

export function loadConfig(env: Record<string, string | undefined> = process.env): Config {
  const num = (k: string, d: number): number => {
    const v = env[k];
    if (v === undefined || v === "") return d;
    const n = Number(v);
    if (!Number.isFinite(n)) throw new Error(`Einstellung ${k} ist keine Zahl: ${v}`);
    return n;
  };
  return {
    port: num("PORT", 8080),
    host: env.HOST || "0.0.0.0",
    dbPath: env.DB_PATH || "daten/spiel.db",
    rulesPath: env.RULES_PATH || `${ROOT}game/data/namensregeln.json`,
    trustProxy: env.TRUST_PROXY === "1",
    adminToken: env.ADMIN_TOKEN || "",
    backupDir: env.BACKUP_DIR || "",
    backupKey: env.BACKUP_KEY || "",
    backupHour: num("BACKUP_HOUR", 3),
    backupKeep: num("BACKUP_KEEP", 14),
    botsInLists: env.BOTS_IN_LISTS !== "0",
    searchStages: parseStages(env.SEARCH_STAGES || "5:100:0.10,10:250:0.15,15:500:0.20"),
    botFillAfter: num("BOT_FILL_AFTER", 15),
    matchCountdown: num("MATCH_COUNTDOWN", 3),
    matchGrace: num("MATCH_GRACE", 10),
    reportsToHide: num("REPORTS_TO_HIDE", 3),
    importTrophiesMax: num("IMPORT_TROPHIES_MAX", 1000),
    rateRequestsPerMin: num("RATE_REQUESTS_PER_MIN", 120),
    rateAccountsPerHour: num("RATE_ACCOUNTS_PER_HOUR", 10),
  };
}

/** „5:100:0.10,10:250:0.15“ → Stufen (bis Sekunde : Pokale : Kampfkraft) */
export function parseStages(s: string): SearchStage[] {
  return s.split(",").map((part) => {
    const [until, trophies, power] = part.split(":").map(Number);
    if (![until, trophies, power].every(Number.isFinite)) throw new Error(`SEARCH_STAGES nicht lesbar: ${s}`);
    return { until, trophies, power };
  });
}
