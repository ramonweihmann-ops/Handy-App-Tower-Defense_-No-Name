// Kontonamen: dieselben Regeln wie im Spiel (game/scripts/mp_names.gd), aus derselben Datei
// game/data/namensregeln.json. Der Server prüft jeden Namen noch einmal, damit niemand die Prüfung im Spiel umgehen
// kann; dazu kommt eine eigene Sperrliste, die bei der Prüfung gemeldeter Namen wächst (Tabelle blocked_names).
import { readFileSync } from "node:fs";
import { NAMES } from "./rules.ts";
import type { Rng } from "./rng.ts";

export interface NameRulesFile {
  min_len: number;
  max_len: number;
  max_digits: number;
  change_days: number;
  meldungen: Record<"length" | "chars" | "chain" | "letters" | "digits" | "bad", string>;
  eigenschaften: string[];
  hauptwoerter_m: string[];
  hauptwoerter_w: string[];
  hauptwoerter_s: string[];
  zahlen_nie: number[];
  gesperrt_teil: string[];
  gesperrt_anfang: string[];
  gesperrt_wort: string[];
  beispiele_erlaubt: string[];
  beispiele_gesperrt: string[];
  beispiele_form: Record<string, string>;
}

const ALLOWED = /^[A-Za-zÀ-ÖØ-öø-ÿĄĆĘŁŃŚŹŻąćęłńśźżĞİŞğış0-9 \-]+$/u;
const STREET = /(str|strasse|weg|gasse|allee|platz)[ \-]?[0-9]/u;
const PLAIN: Record<string, string> = {
  "ä": "a", "ö": "o", "ü": "u", "ß": "ss", "à": "a", "á": "a", "â": "a", "ã": "a", "å": "a",
  "æ": "ae", "ç": "c", "è": "e", "é": "e", "ê": "e", "ë": "e", "ì": "i", "í": "i", "î": "i", "ï": "i",
  "ñ": "n", "ò": "o", "ó": "o", "ô": "o", "õ": "o", "ø": "o", "ù": "u", "ú": "u", "û": "u", "ý": "y", "ÿ": "y",
  "ą": "a", "ć": "c", "ę": "e", "ł": "l", "ń": "n", "ś": "s", "ź": "z", "ż": "z", "ğ": "g", "ı": "i", "ş": "s", "\u0307": "", // polnisch, türkisch
};

export class NameRules {
  readonly r: NameRulesFile;
  /** Zusätzlich gesperrte Namen (vereinfachte Form, siehe key()) */
  blocked: (key: string) => boolean = () => false;

  constructor(file: NameRulesFile) {
    this.r = file;
  }

  static load(path: string): NameRules {
    return new NameRules(JSON.parse(readFileSync(path, "utf8")) as NameRulesFile);
  }

  get changeDays(): number {
    return this.r.change_days;
  }

  /** Ränder ohne Leerzeichen, innen höchstens ein Leerzeichen am Stück */
  clean(name: string): string {
    return name.trim().split(" ").filter((p) => p !== "").join(" ");
  }

  /** Vereinfachte Form zum Vergleichen mit der eigenen Sperrliste */
  key(name: string): string {
    return plain(this.clean(name).toLowerCase());
  }

  /** Prüft einen Namen; leer = in Ordnung, sonst ein freundlicher Hinweis für die Anzeige */
  check(name: string): string {
    const m = this.r.meldungen;
    const n = this.clean(name);
    const len = [...n].length;
    if (len < this.r.min_len || len > this.r.max_len) return m.length;
    if (!ALLOWED.test(n)) return m.chars;
    if (n.startsWith("-") || n.endsWith("-") || n.includes("--") || n.includes("- ") || n.includes(" -")) return m.chain;
    let letters = 0;
    let digits = 0;
    for (const c of n) {
      if (c >= "0" && c <= "9") digits++;
      else if (c !== " " && c !== "-") letters++;
    }
    if (letters < 2) return m.letters;
    if (digits > this.r.max_digits) return m.digits;
    if (!this.allowedContent(n) || this.blocked(this.key(n))) return m.bad;
    return "";
  }

  allowedContent(name: string): boolean {
    const low = plain(name.toLowerCase());
    if (STREET.test(low)) return false;
    for (const variant of [low, leet(low, "i"), leet(low, "l")]) {
      const compact = variant.replaceAll(" ", "").replaceAll("-", "");
      if (badIn(compact, this.r.gesperrt_teil, "part")) return false;
      for (const w of variant.replaceAll("-", " ").split(" ").filter((x) => x !== "")) {
        if (badIn(w, this.r.gesperrt_anfang, "start") || badIn(w, this.r.gesperrt_wort, "word")) return false;
      }
    }
    return true;
  }

  /** Zufälliger Name aus den Wortlisten, z. B. „Flinker Komet 27“ (erfüllt immer check()) */
  randomName(rng: Rng): string {
    const nounLists = [this.r.hauptwoerter_m, this.r.hauptwoerter_w, this.r.hauptwoerter_s];
    for (let attempt = 0; attempt < 60; attempt++) {
      const g = rng.int(0, 2);
      const adj = rng.pick(this.r.eigenschaften) + ["er", "e", "es"][g];
      const noun = rng.pick(nounLists[g]);
      let num = rng.int(2, 99);
      while (this.r.zahlen_nie.includes(num)) num = rng.int(2, 99);
      const n = `${adj} ${noun} ${num}`;
      if ([...n].length <= this.r.max_len && this.check(n) === "") return n;
    }
    return `Komet ${rng.int(100, 999)}`;
  }

  /** Name eines Computergegners: teils selbst gewählt wirkend (NAMES), teils aus den Wortlisten */
  botName(rng: Rng, avoid: readonly string[] = []): string {
    for (let attempt = 0; attempt < 40; attempt++) {
      const n = rng.next() < 0.55 ? rng.pick(NAMES) : this.randomName(rng);
      if (!avoid.includes(n)) return n;
    }
    return this.randomName(rng);
  }
}

/**
 * Steht ein Wort der Liste in s (mode: „part“ irgendwo, „start“ am Anfang, „word“ als ganzes)? Verglichen wird wie
 * geschrieben und zusammengezogen; Einzelheiten in game/scripts/mp_names.gd (_bad_in).
 */
function badIn(s: string, list: string[], mode: "part" | "start" | "word"): boolean {
  const one = squeeze(s);
  for (const bad of list) {
    const sb = squeeze(bad);
    if (mode === "part") {
      if (s.includes(bad) || (sb === bad && one.includes(bad))) return true;
    } else if (mode === "start") {
      if (s.startsWith(bad) || (one !== s && one.startsWith(sb))) return true;
    } else if (s === bad || (one !== s && one === sb)) {
      return true;
    }
  }
  return false;
}

function plain(s: string): string {
  let out = "";
  for (const c of s) out += PLAIN[c] ?? c;
  return out;
}

function leet(s: string, one: string): string {
  const map: Record<string, string> = { "0": "o", "1": one, "3": "e", "4": "a", "5": "s", "7": "t", "8": "b", "9": "g" };
  let out = "";
  for (const c of s) out += map[c] ?? c;
  return out;
}

function squeeze(s: string): string {
  let out = "";
  for (const c of s) {
    if (out === "" || out[out.length - 1] !== c) out += c;
  }
  return out;
}
