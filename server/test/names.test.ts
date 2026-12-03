// Namensregeln: dieselben Beispiele wie im Spiel (game/data/namensregeln.json, game/tests/names_check.gd).
import assert from "node:assert/strict";
import { test } from "node:test";
import { loadConfig } from "../src/config.ts";
import { NameRules } from "../src/names.ts";
import { Rng } from "../src/rng.ts";
import { NAMES } from "../src/rules.ts";

const rules = NameRules.load(loadConfig({}).rulesPath);
const r = rules.r;

test("Beispiele aus namensregeln.json", () => {
  for (const n of r.beispiele_erlaubt) assert.equal(rules.check(n), "", `„${n}“ sollte erlaubt sein`);
  for (const n of r.beispiele_gesperrt) assert.equal(rules.check(n), r.meldungen.bad, `„${n}“ sollte gesperrt sein`);
  for (const [n, key] of Object.entries(r.beispiele_form)) {
    assert.equal(rules.check(n), r.meldungen[key as keyof typeof r.meldungen], `„${n}“`);
  }
  assert.ok(r.beispiele_erlaubt.length > 20 && r.beispiele_gesperrt.length > 30);
  assert.equal(rules.clean("  Flinker   Komet  "), "Flinker Komet");
});

test("Zufallsnamen sind gültig und abwechslungsreich", () => {
  const rng = new Rng(7);
  const seen = new Set<string>();
  for (let i = 0; i < 4000; i++) {
    const n = rules.randomName(rng);
    assert.equal(rules.check(n), "", n);
    assert.ok([...n].length <= r.max_len, n);
    seen.add(n);
  }
  assert.ok(seen.size > 2500, `nur ${seen.size} verschiedene`);
});

test("Namen der Computergegner halten sich an die Regeln", () => {
  for (const n of NAMES) assert.equal(rules.check(n), "", n);
  const rng = new Rng(3);
  for (let i = 0; i < 300; i++) assert.notEqual(rules.botName(rng, ["Nebula-Nia", "Kosmo-K"]), "Nebula-Nia");
});

test("eigene Sperrliste des Servers", () => {
  const extra = new NameRules(r);
  extra.blocked = (key) => key === "sternenpups";
  assert.equal(extra.check("Sternenpups"), r.meldungen.bad);
  assert.equal(extra.check("  SternenPups "), r.meldungen.bad);
  assert.equal(extra.check("Sternenpups 2"), "");
});

test("Längen zählen Zeichen, nicht Bytes", () => {
  assert.equal(rules.check("Ääääääääääääääää"), "");
  assert.equal(rules.check("Äääääääääääääääää"), r.meldungen.length);
});
