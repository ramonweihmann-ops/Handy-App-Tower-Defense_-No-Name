// Hilfen für die Tests: Server mit Datenbank im Speicher und verstellbarer Uhr, Anfragen, WebSocket-Spieler.
import type { AddressInfo } from "node:net";
import WebSocket from "ws";
import { App, type Clock } from "../src/app.ts";
import { loadConfig } from "../src/config.ts";
import { setQuiet } from "../src/log.ts";
import { createGameServer, type GameServer } from "../src/server.ts";

setQuiet(true);

/** Uhr, die nur weiterläuft, wenn der Test es sagt (Start: Mittwoch, 2. Dezember 2026, 12:00 UTC) */
export class FakeClock implements Clock {
  t = Date.UTC(2026, 11, 2, 12, 0, 0);
  now(): number {
    return this.t;
  }
  advance(secs: number): void {
    this.t += secs * 1000;
  }
}

export function testApp(env: Record<string, string> = {}, clock: Clock = new FakeClock()): App {
  return new App(loadConfig({
    DB_PATH: ":memory:", ADMIN_TOKEN: "verwaltung-test-schluessel-123", RATE_REQUESTS_PER_MIN: "100000",
    RATE_ACCOUNTS_PER_HOUR: "100000", ...env,
  }), clock);
}

export interface Running {
  app: App;
  server: GameServer;
  base: string;
  wsUrl: string;
  close(): Promise<void>;
}

export async function start(app: App): Promise<Running> {
  const server = createGameServer(app);
  await new Promise<void>((r) => server.http.listen(0, "127.0.0.1", r));
  const port = (server.http.address() as AddressInfo).port;
  return {
    app,
    server,
    base: `http://127.0.0.1:${port}`,
    wsUrl: `ws://127.0.0.1:${port}/ws`,
    close: async () => {
      await server.close();
      app.close();
    },
  };
}

export async function api(
  r: Running, method: string, path: string, token?: string, body?: unknown, headers: Record<string, string> = {},
): Promise<{ status: number; body: any }> {
  const res = await fetch(r.base + path, {
    method,
    headers: {
      ...(token ? { authorization: `Bearer ${token}` } : {}),
      ...(body !== undefined ? { "content-type": "application/json" } : {}),
      ...headers,
    },
    body: body === undefined ? undefined : typeof body === "string" ? body : JSON.stringify(body),
  });
  return { status: res.status, body: await res.json() };
}

/** Neues Konto; gibt Schlüssel und Profil zurück */
export async function account(r: Running, body: Record<string, unknown> = {}): Promise<{ token: string; player: any }> {
  const res = await api(r, "POST", "/api/account", undefined, body, { "cf-connecting-ip": `10.0.0.${Math.floor(Math.random() * 250)}` });
  if (res.status !== 201) throw new Error(`Konto: ${res.status} ${JSON.stringify(res.body)}`);
  return res.body;
}

/** Ein Spieler am WebSocket: sammelt Nachrichten, wartet auf bestimmte */
export class Player {
  readonly ws: WebSocket;
  readonly inbox: any[] = [];
  closed: { code: number; reason: string } | null = null;
  private waiters: (() => void)[] = [];

  constructor(url: string) {
    this.ws = new WebSocket(url);
    this.ws.on("message", (d) => {
      this.inbox.push(JSON.parse(d.toString()));
      this.wake();
    });
    this.ws.on("close", (code, reason) => {
      this.closed = { code, reason: reason.toString() };
      this.wake();
    });
  }

  private wake(): void {
    const w = this.waiters;
    this.waiters = [];
    for (const f of w) f();
  }

  async open(): Promise<void> {
    if (this.ws.readyState === WebSocket.OPEN) return;
    await new Promise((res, rej) => {
      this.ws.once("open", res);
      this.ws.once("error", rej);
    });
  }

  send(msg: Record<string, unknown>): void {
    this.ws.send(JSON.stringify(msg));
  }

  /** Nächste Nachricht dieser Art (ältere andere bleiben liegen) */
  async next(type: string, timeoutMs = 3000): Promise<any> {
    const end = Date.now() + timeoutMs;
    for (;;) {
      const i = this.inbox.findIndex((m) => m.type === type);
      if (i >= 0) return this.inbox.splice(i, 1)[0];
      if (this.closed) throw new Error(`Verbindung zu (${this.closed.code}), „${type}“ kam nicht`);
      const left = end - Date.now();
      if (left <= 0) throw new Error(`„${type}“ kam nicht; da: ${this.inbox.map((m) => m.type).join(", ")}`);
      await new Promise<void>((res) => {
        const t = setTimeout(res, left);
        this.waiters.push(() => {
          clearTimeout(t);
          res();
        });
      });
    }
  }

  async waitClosed(timeoutMs = 3000): Promise<{ code: number; reason: string }> {
    const end = Date.now() + timeoutMs;
    while (!this.closed) {
      if (Date.now() > end) throw new Error("Verbindung blieb offen");
      await new Promise((r) => setTimeout(r, 20));
    }
    return this.closed;
  }

  close(): void {
    this.ws.close();
  }
}

export async function connect(r: Running, token: string): Promise<{ p: Player; welcome: any }> {
  const p = new Player(r.wsUrl);
  await p.open();
  p.send({ type: "hello", token, protocol: 1 });
  return { p, welcome: await p.next("welcome") };
}

export function sleep(ms: number): Promise<void> {
  return new Promise((r) => setTimeout(r, ms));
}
