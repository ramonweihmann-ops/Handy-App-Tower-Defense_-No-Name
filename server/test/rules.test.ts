// Gleichlauf mit dem Spiel: Die Werte in src/rules.ts müssen dieselben sein wie in den GDScript-Dateien des Spiels.
// Ändert jemand eine Regel im Spiel (Pokale je Platz, Ligagrenzen, Modell der Computergegner …), schlägt dieser Test
// an, bis der Server nachgezogen ist.
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import * as R from "../src/rules.ts";

const GAME = new URL("../../game/scripts/", import.meta.url);
const read = (f: string): string => readFileSync(new URL(f, GAME), "utf8");

/** Wert einer Konstante aus GDScript lesen (Zahl, Liste oder Tabelle) */
function gd(src: string, name: string): unknown {
  const m = new RegExp(`(?:const|static var)\\s+${name}\\s*(?::\\s*[\\w\\[\\]]+\\s*)?:?=\\s*`).exec(src);
  assert.ok(m, `${name} nicht gefunden`);
  let i = m.index + m[0].length;
  let text: string;
  if (src[i] === "[" || src[i] === "{") {
    let depth = 0;
    let inStr = false;
    const startAt = i;
    for (; i < src.length; i++) {
      const c = src[i];
      if (inStr) {
        if (c === '"') inStr = false;
        continue;
      }
      if (c === '"') inStr = true;
      else if (c === "[" || c === "{") depth++;
      else if (c === "]" || c === "}") {
        depth--;
        if (depth === 0) break;
      }
    }
    text = src.slice(startAt, i + 1);
  } else {
    text = src.slice(i, src.indexOf("\n", i));
  }
  const json = text
    .replace(/#[^\n"]*$/gm, "")
    .replace(/([{,]\s*)(-?\d+)\s*:/g, '$1"$2":')
    .replace(/,\s*([\]}])/g, "$1");
  return JSON.parse(json);
}

test("Mehrspieler-Regeln wie im Spiel (mp_data.gd)", () => {
  const src = read("mp_data.gd");
  const same: [string, unknown][] = [
    ["MATCH_TIME", R.MATCH_TIME], ["WAVES", R.WAVES], ["BOSS_WAVE", R.BOSS_WAVE], ["POINTS_KILL", R.POINTS_KILL],
    ["POINTS_BOSS", R.POINTS_BOSS], ["POINTS_SEC", R.POINTS_SEC], ["TIER_NAMES", R.TIER_NAMES],
    ["LEAGUE_GUARD", R.LEAGUE_GUARD], ["TROPHIES", R.TROPHIES], ["BOT_SKILL", R.BOT_SKILL],
    ["SEASON_KEEP_FROM", R.SEASON_KEEP_FROM], ["SEASON_CUT", R.SEASON_CUT], ["BOT_SKILL_SPREAD", R.BOT_SKILL_SPREAD],
    ["SEASON_DAYS", R.SEASON_DAYS], ["NAMES", R.NAMES], ["POWER_RANGE", R.POWER_RANGE], ["POWER_PULL", R.POWER_PULL],
    ["POWER_PULL_WEAK", R.POWER_PULL_WEAK], ["TROPHY_RANGE", R.TROPHY_RANGE],
  ];
  for (const [name, mine] of same) assert.deepEqual(gd(src, name), mine, name);
  const typical = gd(src, "POWER_TYPICAL") as Record<string, number>;
  assert.deepEqual(Object.fromEntries(Object.entries(typical).map(([k, v]) => [Number(k), v])), R.POWER_TYPICAL);
  // Ligen: Name, Beginn, Stufen
  const leagues = [...src.matchAll(/\{"id": "(\w+)", "name": "([^"]+)", "from": (\d+), "tiers": \[([\d, ]+)\]/g)]
    .map((m) => ({ id: m[1], name: m[2], from: Number(m[3]), tiers: m[4].split(",").map((x) => Number(x)) }));
  assert.deepEqual(leagues, R.LEAGUES);
});

test("Computergegner wie im Spiel (mp_match.gd)", () => {
  const src = read("mp_match.gd");
  const same: [string, unknown][] = [
    ["RATE", R.BOT_RATE], ["HAZARD", R.BOT_HAZARD], ["BOSS_CHANCE", R.BOT_BOSS_CHANCE], ["BOSS_DELAY", R.BOT_BOSS_DELAY],
    ["RATE_POW", R.BOT_RATE_POW], ["HAZARD_POW", R.BOT_HAZARD_POW], ["BOSS_POW", R.BOT_BOSS_POW],
    ["WAVE_NOISE", R.BOT_WAVE_NOISE], ["STEP", R.BOT_STEP],
  ];
  for (const [name, mine] of same) assert.deepEqual(gd(src, name), mine, name);
});

test("Überleben und Helden wie im Spiel (survival_data.gd, game_data.gd)", () => {
  const surv = read("survival_data.gd");
  assert.deepEqual(gd(surv, "GROUP"), R.SURVIVAL_GROUP);
  assert.deepEqual(gd(surv, "WEEK_REWARDS"), R.SURVIVAL_WEEK_REWARDS);
  assert.deepEqual(gd(surv, "BEST_LIST"), R.SURVIVAL_BEST_LIST);
  assert.deepEqual(gd(surv, "BOSS_TIMES"), R.SURVIVAL_BOSS_TIMES);
  assert.deepEqual(gd(surv, "END_FROM"), R.SURVIVAL_END_FROM);
  const game = read("game_data.gd");
  assert.deepEqual(gd(game, "HERO_IDS"), R.HERO_IDS);
  assert.deepEqual(gd(game, "LEVEL_COUNT"), R.LEVEL_COUNT);
});
