// Protokoll als eine JSON-Zeile je Ereignis (im Container: docker compose logs). Nie Namen, Schlüssel, IP-Adressen
// oder andere persönliche Daten hineinschreiben, nur Zähler und technische Angaben.

export type LogFields = Record<string, string | number | boolean>;

let quiet = false;

/** Für Tests: nichts ausgeben */
export function setQuiet(q: boolean): void {
  quiet = q;
}

export function log(event: string, fields: LogFields = {}): void {
  if (quiet) return;
  console.log(JSON.stringify({ zeit: new Date().toISOString(), ereignis: event, ...fields }));
}
