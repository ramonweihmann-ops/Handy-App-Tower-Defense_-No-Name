// Gegnersuche und Live-Kampf über WebSocket mit echten Verbindungen (Uhr des Servers wird vom Test gestellt).
import assert from "node:assert/strict";
import { after, before, test } from "node:test";
import { account, api, connect, FakeClock, Player, sleep, start, testApp, type Running } from "./helpers.ts";

const clock = new FakeClock();
let r: Running;

before(async () => {
  r = await start(testApp({}, clock));
});
after(async () => {
  await r.close();
});

async function seek(token: string, power = 380): Promise<Player> {
  const { p } = await connect(r, token);
  p.send({ type: "search", station: 25, power, hero: "iska" });
  await p.next("searching");
  return p;
}

function dbRow(pid: string): any {
  return r.app.db.prepare("SELECT * FROM players WHERE pid = ?").get(pid);
}

test("vier passende Spieler: ein Kampf, Live-Rangliste, Wertung und Pokale", async () => {
  const accts = await Promise.all([100, 110, 120, 130].map((t) => account(r, { trophies: t })));
  const ps = [];
  for (const [i, a] of accts.entries()) ps.push(await seek(a.token, 380 + i));
  const starts = await Promise.all(ps.map((p) => p.next("start")));
  assert.equal(new Set(starts.map((s) => s.match)).size, 1);
  assert.equal(new Set(starts.map((s) => s.seed)).size, 1);
  assert.equal(new Set(starts.map((s) => s.slot)).size, 4);
  assert.equal(starts[0].station, 25);
  assert.equal(starts[0].starts_in, 3);
  assert.deepEqual(starts[0].players.map((x: any) => x.pid).sort(), accts.map((a) => a.player.pid).sort());

  clock.advance(3 + 60);
  ps.forEach((p, i) => p.send({ type: "progress", secs: 60, kills: 50 + i * 5, bosses: 0 }));
  await sleep(50);
  let live = await ps[0].next("live");
  while (live.rows.some((x: any) => x.secs === 0)) live = await ps[0].next("live");
  assert.equal(live.rows.length, 4);
  assert.deepEqual(live.rows.map((x: any) => x.place), [1, 2, 3, 4]);

  clock.advance(241);
  ps.forEach((p, i) => p.send({ type: "finish", secs: 300, kills: 200 + i * 20, bosses: i === 3 ? 1 : 0 }));
  const results = await Promise.all(ps.map((p) => p.next("result")));
  assert.deepEqual(results.map((x) => x.place), [4, 3, 2, 1]);
  assert.deepEqual(results.map((x) => x.delta), [-5, 5, 15, 30]);
  assert.deepEqual(results.map((x) => x.trophies), [95, 115, 135, 160]);
  assert.equal(results[3].rows[0].points, 259 * 10 + 100 + 600);
  const winner = dbRow(accts[3].player.pid);
  assert.equal(winner.games, 1);
  assert.equal(winner.wins, 1);
  assert.equal(winner.trophies, 160);
  assert.equal(winner.suspicion, 0);
  assert.deepEqual(JSON.parse(winner.last_opp).sort(), accts.slice(0, 3).map((a) => a.player.pid).sort());
  // Ergebnis bleibt gespeichert, bis das Spiel es bestätigt
  assert.ok(winner.last_result);
  ps[3].send({ type: "result_ok" });
  await sleep(100);
  assert.equal(dbRow(accts[3].player.pid).last_result, null);
  for (const p of ps) p.close();
});

test("allein: nach 15 Sekunden füllen Computergegner auf, Ausscheiden wertet gleich", async () => {
  const a = await account(r, { trophies: 300 });
  const p = await seek(a.token);
  clock.advance(14);
  await sleep(400);
  assert.ok(!p.inbox.some((m) => m.type === "start"));
  const searching = await p.next("searching");
  assert.ok(searching.waited >= 1);
  clock.advance(1.5);
  const s = await p.next("start");
  assert.equal(s.players.length, 4);
  const bots = s.players.filter((x: any) => x.pid !== a.player.pid);
  assert.equal(bots.length, 3);
  for (const b of bots) {
    assert.equal(r.app.names.check(b.name), "", b.name);
    assert.match(b.pid, /^[a-z0-9]{10}$/);
    assert.ok(Math.abs(b.trophies - 300) <= 100);
    assert.notEqual(b.hero, "iska");
  }
  clock.advance(3 + 30);
  p.send({ type: "progress", secs: 30, kills: 25, bosses: 0 });
  const live = await p.next("live");
  assert.equal(live.rows.length, 4);
  p.send({ type: "finish", secs: 31, kills: 26, bosses: 0 });
  const res = await p.next("result");
  assert.equal(res.rows.length, 4);
  const mine = res.rows.find((x: any) => x.pid === a.player.pid);
  assert.equal(mine.secs, 31);
  // Computergegner sind zu Ende gerechnet
  for (const row of res.rows.filter((x: any) => x.pid !== a.player.pid)) assert.ok(row.secs > 31);
  assert.equal(res.trophies, 300 + res.delta);
  p.close();
});

test("unplausible Meldungen werden gekappt und vermerkt", async () => {
  const a = await account(r);
  const p = await seek(a.token);
  clock.advance(15);
  await p.next("start");
  clock.advance(3 + 5);
  p.send({ type: "progress", secs: 100, kills: 500, bosses: 1 });
  await sleep(50);
  p.send({ type: "finish", secs: 8, kills: 500, bosses: 0 });
  const res = await p.next("result");
  const mine = res.rows.find((x: any) => x.pid === a.player.pid);
  assert.equal(mine.secs, 8);
  assert.equal(mine.bosses, 0);
  assert.ok(mine.kills <= 8 / 0.32 + 20, String(mine.kills));
  assert.equal(dbRow(a.player.pid).suspicion, 1);
  p.close();
});

test("neue Verbindung mitten im Kampf bekommt den Kampf zurück; zweite Anmeldung schließt die erste", async () => {
  const a = await account(r);
  const p = await seek(a.token);
  clock.advance(15);
  const s = await p.next("start");
  clock.advance(3 + 20);
  const { p: p2 } = await connect(r, a.token);
  assert.equal((await p.waitClosed()).code, 4000);
  const again = await p2.next("start");
  assert.equal(again.match, s.match);
  assert.equal(again.slot, s.slot);
  assert.ok(again.elapsed >= 20);
  p2.send({ type: "leave" });
  const res = await p2.next("result");
  assert.equal(res.match, s.match);
  p2.close();
});

test("Anmeldung: falscher Schlüssel, alte Spielversion, ohne Anmeldung", async () => {
  const p = new Player(r.wsUrl);
  await p.open();
  p.send({ type: "search", station: 1, power: 100 });
  assert.equal((await p.next("error")).error.code, "login");
  p.send({ type: "hello", token: "x".repeat(43), protocol: 1 });
  assert.equal((await p.next("error")).error.code, "login");
  assert.equal((await p.waitClosed()).code, 4001);

  const a = await account(r);
  const q = new Player(r.wsUrl);
  await q.open();
  q.send({ type: "hello", token: a.token, protocol: 0 });
  const e = await q.next("error");
  assert.equal(e.error.code, "update_needed");
  assert.equal(e.error.message, "Bitte aktualisiere das Spiel, um online zu spielen.");
  assert.equal((await q.waitClosed()).code, 4002);
});

test("abbrechen und Verbindung trennen beenden die Suche", async () => {
  const a = await account(r);
  const p = await seek(a.token);
  p.send({ type: "cancel" });
  await p.next("cancelled");
  assert.equal(r.server.hub.stats().waiting, 0);
  p.send({ type: "search", station: 25, power: 380 });
  await p.next("searching");
  assert.equal(r.server.hub.stats().waiting, 1);
  p.close();
  await sleep(100);
  assert.equal(r.server.hub.stats().waiting, 0);
  const st = await api(r, "GET", "/api/status");
  assert.equal(st.body.waiting, 0);
});
