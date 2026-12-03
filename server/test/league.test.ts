// Wertung, Ligen, Pokale, Saison: Beispiele aus docs/MULTIPLAYER.md und docs/WETTBEWERB.md.
import assert from "node:assert/strict";
import { test } from "node:test";
import { BotGroup } from "../src/bots.ts";
import { loadConfig } from "../src/config.ts";
import {
  leagueHeld, leagueIndex, points, powerRel, rank, rankName, season, seasonReset, tierRange, trophyDelta, week, weekEnd,
} from "../src/league.ts";
import { Matchmaker, type Seeker } from "../src/matchmaking.ts";
import { NameRules } from "../src/names.ts";
import { MATCH_TIME } from "../src/rules.ts";

test("Punkte und Plätze", () => {
  assert.equal(points(30, 1, 300), 29 * 10 + 100 + 600);
  const t = rank([
    { name: "a", kills: 50, bosses: 0, secs: 300 },
    { name: "b", kills: 40, bosses: 1, secs: 300 },
    { name: "c", kills: 70, bosses: 1, secs: 200 },
    { name: "d", kills: 10, bosses: 0, secs: 120 },
  ]);
  assert.deepEqual(t.map((e) => e.name), ["c", "a", "b", "d"]);
  // Feste Regel: früher gefallen UND weniger besiegt steht immer dahinter, auch mit Boss
  const u = rank([
    { name: "boss", kills: 20, bosses: 1, secs: 200 },
    { name: "zaeh", kills: 21, bosses: 0, secs: 201 },
  ]);
  assert.deepEqual(u.map((e) => e.name), ["zaeh", "boss"]);
  assert.deepEqual(u.map((e) => e.place), [1, 2]);
});

test("Ligen, Stufen, Abstiegsschutz", () => {
  assert.equal(leagueIndex(0), 0);
  assert.equal(leagueIndex(400), 1);
  assert.equal(leagueIndex(5500), 6);
  assert.equal(rankName(130, 0), "Bronze-Liga II");
  assert.equal(rankName(6000, 6), "Legende");
  // aus Silber fällt man erst 50 Pokale unter 400
  assert.equal(leagueHeld(360, 1), 1);
  assert.equal(leagueHeld(349, 1), 0);
  assert.deepEqual(tierRange(500, 1), [400, 600]);
  assert.deepEqual(tierRange(380, 1), [350, 600]);
});

test("Pokale je Platz und Saisonende", () => {
  assert.equal(trophyDelta(100, 1), 30);
  assert.equal(trophyDelta(100, 4), -5);
  assert.equal(trophyDelta(3, 4), -3); // nie unter null
  assert.equal(trophyDelta(2000, 4, 3), -20);
  assert.equal(trophyDelta(6000, 1, 6), 25);
  assert.equal(seasonReset(3000), 2500);
  assert.equal(seasonReset(900), 900);
  const now = Date.UTC(2026, 11, 3) / 1000;
  assert.equal(season(now + 14 * 86400), season(now) + 1);
  // Woche wechselt Montag 0 Uhr UTC (7. Dezember 2026 ist ein Montag)
  const monday = Date.UTC(2026, 11, 7) / 1000;
  assert.equal(week(monday) - week(monday - 1), 1);
  assert.equal(weekEnd(week(monday - 1)), monday);
});

test("Computergegner spielen wie im Spiel", () => {
  // Vergleichswerte aus dem Spiel (MpMatch, Station 25, Bronze, Kampfkraft 1,0, 3.000 Gegner, gemessen 03.12.2026):
  // 21 % halten durch, 245 besiegte Gegner, 54 % besiegen den Boss
  const names = NameRules.load(loadConfig({}).rulesPath);
  let alive = 0;
  let kills = 0;
  let boss = 0;
  const n = 3000;
  for (let i = 0; i < n / 3; i++) {
    const g = new BotGroup(names, 3, { trophies: 100, powerRel: 1, seed: i, takenHeroes: ["dusty"], avoidNames: [] });
    g.step(MATCH_TIME);
    for (const b of g.bots) {
      assert.notEqual(b.hero, "dusty");
      if (!b.out) alive++;
      kills += b.kills;
      boss += b.bosses;
    }
  }
  assert.ok(Math.abs(alive / n - 0.21) < 0.04, `durchgehalten ${alive / n}`);
  assert.ok(Math.abs(kills / n - 245) < 12, `besiegt ${kills / n}`);
  assert.ok(Math.abs(boss / n - 0.54) < 0.05, `Boss ${boss / n}`);
});

test("Gegnersuche in Stufen", () => {
  const stages = loadConfig({}).searchStages;
  const mm = new Matchmaker(stages, 15);
  const s = (id: number, trophies: number, power: number, since = 0, lastOpp: string[] = []): Seeker => ({
    playerId: id, pid: `p${id}`, name: `n${id}`, hero: "dusty", trophies, power, powerRel: powerRel(power, 25),
    station: 25, lastOpp, since,
  });
  // vier passende: sofort
  for (let i = 1; i <= 4; i++) mm.add(s(i, 500 + i * 10, 380 + i));
  let plans = mm.tick(100);
  assert.equal(plans.length, 1);
  assert.equal(plans[0].players.length, 4);
  assert.equal(mm.waiting, 0);
  // Pokale 300 auseinander: erst ab 10 s (±500), vorher nicht
  mm.add(s(5, 100, 380));
  mm.add(s(6, 400, 380));
  mm.add(s(7, 250, 380));
  mm.add(s(8, 380, 380));
  assert.equal(mm.tick(4000).length, 0);
  assert.equal(mm.tick(9000).length, 0);
  plans = mm.tick(10_500);
  assert.equal(plans.length, 1);
  assert.equal(plans[0].players.length, 4);
  // Kampfkraft 30 % auseinander: nie zusammen, ab 15 s mit Computergegnern
  mm.add(s(9, 100, 300));
  mm.add(s(10, 100, 400));
  assert.equal(mm.tick(14_000).length, 0);
  plans = mm.tick(15_000);
  assert.equal(plans.length, 2);
  assert.deepEqual(plans.map((p) => p.bots), [3, 3]);
  // Gegner des letzten Kampfes: in den ersten beiden Stufen nicht
  for (let i = 11; i <= 14; i++) mm.add(s(i, 100, 380, 0, i === 11 ? ["p12"] : []));
  assert.equal(mm.tick(1000).length, 0);
  plans = mm.tick(10_000);
  assert.equal(plans[0].players.length, 4);
});
