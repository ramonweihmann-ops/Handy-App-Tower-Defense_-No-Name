// Schnittstelle: Konto, Profil, Namen, Melden, Ranglisten, Überleben, Belohnungen, Löschen, Fehlerform.
import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { api, account, FakeClock, start, testApp, type Running } from "./helpers.ts";

const clock = new FakeClock();
let r: Running;
const ADMIN = { authorization: "Bearer verwaltung-test-schluessel-123" };

before(async () => {
  r = await start(testApp({}, clock));
});
after(async () => {
  await r.close();
});

function isError(res: { status: number; body: any }, status: number, code: string): void {
  assert.equal(res.status, status, JSON.stringify(res.body));
  assert.equal(res.body.error.code, code);
  assert.equal(typeof res.body.error.message, "string");
  assert.ok(res.body.error.message.length > 5);
}

test("Status ohne Anmeldung", async () => {
  const res = await api(r, "GET", "/api/status");
  assert.equal(res.status, 200);
  assert.equal(res.body.ok, true);
});

test("Fehler haben immer dieselbe Form", async () => {
  isError(await api(r, "GET", "/api/gibtsnicht"), 404, "not_found");
  isError(await api(r, "GET", "/api/me"), 401, "login");
  isError(await api(r, "GET", "/api/me", "x".repeat(43)), 401, "login");
  isError(await api(r, "POST", "/api/account", undefined, "{kaputt"), 400, "bad_request");
  isError(await api(r, "PATCH", "/api/me"), 405, "method");
  isError(await api(r, "GET", "/api/admin/reviews"), 403, "forbidden");
});

test("Konto anlegen: Pokale bis 1.000, gültiger Name bleibt, ungültiger wird ersetzt", async () => {
  const a = await account(r, { trophies: 5000, name: "Sternen Pilotin", hero: "nova" });
  assert.equal(a.player.trophies, 1000);
  assert.equal(a.player.league_name, "Gold-Liga");
  assert.equal(a.player.name, "Sternen Pilotin");
  assert.equal(a.player.hero, "nova");
  assert.equal(a.player.name_change_from, 0);
  const b = await account(r, { trophies: -3, name: "Hitler", hero: "gibtsnicht" });
  assert.equal(b.player.trophies, 0);
  assert.notEqual(b.player.name, "Hitler");
  assert.equal(b.player.hero, "dusty");
  const me = await api(r, "GET", "/api/me", b.token);
  assert.equal(me.status, 200);
  assert.equal(me.body.pid, b.player.pid);
  assert.equal(me.body.rank_name, "Bronze-Liga III");
});

test("Namen ändern: erster Wechsel frei, dann einmal in 30 Tagen", async () => {
  const a = await account(r);
  isError(await api(r, "PUT", "/api/me/name", a.token, { name: a.player.name }), 409, "name_same");
  const bad = await api(r, "PUT", "/api/me/name", a.token, { name: "F1ck3r" });
  isError(bad, 422, "name_invalid");
  assert.equal(bad.body.error.message, "Dieser Name geht leider nicht. Probier einen anderen!");
  isError(await api(r, "PUT", "/api/me/name", a.token, { name: "ab" }), 422, "name_invalid");
  const ok = await api(r, "PUT", "/api/me/name", a.token, { name: "  Mond   Kind " });
  assert.equal(ok.status, 200);
  assert.equal(ok.body.name, "Mond Kind");
  assert.ok(ok.body.name_change_from > 0);
  clock.advance(29 * 86400);
  const locked = await api(r, "PUT", "/api/me/name", a.token, { name: "Kometenkind" });
  isError(locked, 409, "name_locked");
  assert.match(locked.body.error.message, /^Deinen Namen kannst du ab dem \d\d\.\d\d\.\d{4} wieder ändern\.$/);
  clock.advance(86400);
  assert.equal((await api(r, "PUT", "/api/me/name", a.token, { name: "Kometenkind" })).status, 200);
});

test("Melden: nach drei Meldungen Zufallsname bis zur Prüfung, Prüfung gibt frei oder sperrt", async () => {
  const target = await account(r, { name: "Pupsrakete" });
  const reporters = await Promise.all([account(r), account(r), account(r)]);
  // Computergegner und unbekannte Kennungen: dieselbe Antwort
  assert.deepEqual((await api(r, "POST", "/api/report", reporters[0].token, { pid: "unbekannt12" })).body, { ok: true });
  for (const rep of reporters.slice(0, 2)) await api(r, "POST", "/api/report", rep.token, { pid: target.player.pid });
  // doppelt melden zählt nicht
  await api(r, "POST", "/api/report", reporters[0].token, { pid: target.player.pid });
  assert.equal((await api(r, "GET", "/api/me", target.token)).body.name, "Pupsrakete");
  await api(r, "POST", "/api/report", reporters[2].token, { pid: target.player.pid });
  let me = (await api(r, "GET", "/api/me", target.token)).body;
  assert.notEqual(me.name, "Pupsrakete");
  assert.equal(me.name_in_review, true);
  assert.equal(me.name_change_from, 0); // darf gleich einen neuen wählen
  const list = await api(r, "GET", "/api/admin/reviews", undefined, undefined, ADMIN);
  const entry = list.body.reviews.find((x: any) => x.pid === target.player.pid);
  assert.equal(entry.reported_name, "Pupsrakete");
  assert.equal(entry.reports, 3);
  // Freigeben: Name zurück, weitere Meldungen zählen nicht mehr
  assert.equal((await api(r, "POST", `/api/admin/reviews/${target.player.pid}`, undefined, { decision: "approve" }, ADMIN)).status, 200);
  me = (await api(r, "GET", "/api/me", target.token)).body;
  assert.equal(me.name, "Pupsrakete");
  assert.equal(me.name_in_review, false);

  // Sperren: Name bleibt ersetzt und ist für alle gesperrt
  const t2 = await account(r, { name: "Stinkstiefel" });
  for (const rep of reporters) await api(r, "POST", "/api/report", rep.token, { pid: t2.player.pid });
  await api(r, "POST", `/api/admin/reviews/${t2.player.pid}`, undefined, { decision: "block" }, ADMIN);
  assert.notEqual((await api(r, "GET", "/api/me", t2.token)).body.name, "Stinkstiefel");
  const other = await account(r);
  isError(await api(r, "PUT", "/api/me/name", other.token, { name: "stinkstiefel" }), 422, "name_invalid");
  isError(await api(r, "POST", "/api/admin/reviews/gibtsnicht", undefined, { decision: "block" }, ADMIN), 404, "not_found");
});

test("Liga-Rangliste: 30 Plätze, eigene Zeile, echte Spieler derselben Stufe", async () => {
  const me = await account(r, { trophies: 450 });
  const near = await account(r, { trophies: 470, name: "Nachbarin" });
  await account(r, { trophies: 900 }); // andere Stufe
  const res = await api(r, "GET", "/api/boards/league", me.token);
  assert.equal(res.status, 200);
  assert.equal(res.body.rows.length, 30);
  assert.equal(res.body.rank_name, "Silber-Liga III");
  const rows = res.body.rows;
  assert.ok(rows.some((x: any) => x.me && x.pid === me.player.pid));
  assert.ok(rows.some((x: any) => x.pid === near.player.pid && x.name === "Nachbarin"));
  for (let i = 1; i < rows.length; i++) assert.ok(rows[i - 1].trophies >= rows[i].trophies);
  for (const x of rows) assert.ok(x.trophies >= 350 && x.trophies < 600 + 200, String(x.trophies));
  assert.deepEqual(rows.map((x: any) => x.rank), Array.from({ length: 30 }, (_, i) => i + 1));
  const world = await api(r, "GET", "/api/boards/world", me.token);
  assert.equal(world.body.rows.at(-1).me, true);
  assert.equal(world.body.rows.at(-1).rank, 0);
});

test("Überleben: Lauf, Plausibilität, Wochenliste, Bestenliste, Wochenbelohnung", async () => {
  const a = await account(r);
  let res = await api(r, "POST", "/api/survival/run", a.token, { secs: 400, bosses: 1, power: 380, station: 25, hero: "iska" });
  assert.equal(res.status, 200, JSON.stringify(res.body));
  assert.equal(res.body.best, 400);
  assert.equal(res.body.new_best, true);
  assert.ok(res.body.week_rank >= 1 && res.body.week_rank <= 50);
  // Gleich danach ein 15-Minuten-Lauf: geht nicht, wird gekappt und vermerkt
  clock.advance(60);
  res = await api(r, "POST", "/api/survival/run", a.token, { secs: 900, bosses: 9, power: 380, station: 25 });
  assert.equal(res.body.secs, 90);
  assert.equal(res.body.bosses, 0);
  assert.equal(res.body.best, 400);
  const row = r.app.db.prepare("SELECT suspicion FROM players WHERE pid = ?").get(a.player.pid) as { suspicion: number };
  assert.equal(row.suspicion, 1);

  const week = (await api(r, "GET", "/api/boards/survival-week", a.token)).body.rows;
  assert.equal(week.length, 50);
  const mine = week.find((x: any) => x.me);
  assert.equal(mine.secs, 400);
  const best = (await api(r, "GET", "/api/boards/survival-best", a.token)).body.rows;
  assert.ok(best.length >= 100);
  assert.ok(best.some((x: any) => x.me));

  // Nach dem Wochenwechsel: Belohnung für den Platz, genau einmal abholbar
  clock.advance(8 * 86400);
  const me = (await api(r, "GET", "/api/me", a.token)).body;
  const reward = me.rewards.find((x: any) => x.kind === "survival_week");
  assert.ok(reward, JSON.stringify(me.rewards));
  assert.equal(reward.rank, mine.rank > 0 ? reward.rank : 0);
  assert.ok(reward.shards >= 50);
  const claim = await api(r, "POST", `/api/rewards/${reward.id}/claim`, a.token);
  assert.equal(claim.status, 200);
  assert.equal(claim.body.shards, reward.shards);
  isError(await api(r, "POST", `/api/rewards/${reward.id}/claim`, a.token), 409, "already_claimed");
  assert.equal((await api(r, "GET", "/api/me", a.token)).body.rewards.length, 0);
});

test("Saisonwechsel: Truhe der besten Liga, Pokale über 1.000 sinken", async () => {
  const a = await account(r, { trophies: 1000 });
  r.app.db.prepare("UPDATE players SET trophies = 3000, league = 4, season_games = 5, season_best = 4 WHERE pid = ?").run(a.player.pid);
  clock.advance(15 * 86400);
  const me = (await api(r, "GET", "/api/me", a.token)).body;
  assert.equal(me.trophies, 2500);
  assert.equal(me.league_name, "Diamant-Liga");
  const chest = me.rewards.find((x: any) => x.kind === "season_chest");
  assert.equal(chest.league, 4);
  assert.equal(chest.league_name, "Kristall-Liga");
  // kein zweites Mal
  clock.advance(60);
  assert.equal((await api(r, "GET", "/api/me", a.token)).body.rewards.filter((x: any) => x.kind === "season_chest").length, 1);
});

test("Zufallsname und Konto löschen", async () => {
  const a = await account(r);
  const name = await api(r, "GET", "/api/random-name");
  assert.equal(name.status, 200);
  assert.ok(name.body.name.length >= 3);
  assert.equal((await api(r, "DELETE", "/api/me", a.token)).status, 200);
  isError(await api(r, "GET", "/api/me", a.token), 401, "login");
});

test("Konten anlegen ist begrenzt (10 je Stunde und Gerät)", async () => {
  const h = { "cf-connecting-ip": "10.9.9.9" };
  const r2 = await start(testApp({ TRUST_PROXY: "1", RATE_ACCOUNTS_PER_HOUR: "10" }, new FakeClock()));
  try {
    for (let i = 0; i < 10; i++) assert.equal((await api(r2, "POST", "/api/account", undefined, {}, h)).status, 201);
    isError(await api(r2, "POST", "/api/account", undefined, {}, h), 429, "too_many");
    assert.equal((await api(r2, "POST", "/api/account", undefined, {}, { "cf-connecting-ip": "10.9.9.8" })).status, 201);
  } finally {
    await r2.close();
  }
});
