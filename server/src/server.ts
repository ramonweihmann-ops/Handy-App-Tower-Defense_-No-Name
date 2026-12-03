// HTTP-Server mit WebSocket unter /ws (Gegnersuche und Live-Kampf). Wird von main.ts gestartet und von den Tests.
import { createServer, type Server } from "node:http";
import { WebSocketServer, type WebSocket } from "ws";
import type { App } from "./app.ts";
import { clientKey, createHandler } from "./http.ts";
import { Hub, type Conn } from "./hub.ts";
import { log } from "./log.ts";
import { RateLimiter } from "./ratelimit.ts";

/** Ohne Anmeldung wird die Verbindung nach so vielen Sekunden getrennt */
const HELLO_TIMEOUT = 10;
/** Herzschlag: so oft (ms) prüfen, ob die Verbindung noch lebt (Cloudflare trennt still liegende nach 100 s) */
const PING_EVERY = 20_000;

export interface GameServer {
  http: Server;
  hub: Hub;
  close(): Promise<void>;
}

export function createGameServer(app: App): GameServer {
  const hub = new Hub(app);
  const http = createServer(createHandler(app, hub));
  const wss = new WebSocketServer({ noServer: true, maxPayload: 4096 });
  const connects = new RateLimiter(20, 0.5);
  const alive = new WeakMap<WebSocket, boolean>();

  http.on("upgrade", (req, socket, head) => {
    const url = new URL(req.url ?? "/", "http://x");
    if (url.pathname !== "/ws" || !connects.take(clientKey(req, app.cfg.trustProxy), app.clock.now())) {
      socket.write("HTTP/1.1 429 Too Many Requests\r\nConnection: close\r\n\r\n");
      socket.destroy();
      return;
    }
    wss.handleUpgrade(req, socket, head, (ws) => wss.emit("connection", ws));
  });

  wss.on("connection", (ws: WebSocket) => {
    alive.set(ws, true);
    ws.on("pong", () => alive.set(ws, true));
    // Je Verbindung höchstens 10 Nachrichten auf einmal, 5 pro Sekunde nach
    const limiter = new RateLimiter(10, 5);
    let dropped = 0;
    const conn: Conn = {
      playerId: null,
      send: (msg) => {
        if (ws.readyState === ws.OPEN) ws.send(JSON.stringify(msg));
      },
      close: (code, reason) => ws.close(code, reason),
    };
    const helloTimer = setTimeout(() => {
      if (conn.playerId === null) ws.close(4001, "login");
    }, HELLO_TIMEOUT * 1000);
    ws.on("message", (data, isBinary) => {
      if (isBinary) return;
      if (!limiter.take("x", app.clock.now())) {
        if (++dropped > 50) ws.close(4003, "zu viele Nachrichten");
        return;
      }
      let msg: unknown;
      try {
        msg = JSON.parse(data.toString());
      } catch {
        return conn.send({ type: "error", error: { code: "bad_message", message: "Unbekannte Nachricht." } });
      }
      try {
        hub.onMessage(conn, msg);
      } catch (e) {
        log("fehler", { ort: "ws", meldung: e instanceof Error ? e.message : String(e) });
        conn.send({ type: "error", error: { code: "server", message: "Da ist etwas schiefgegangen. Bitte versuch es gleich noch einmal." } });
      }
    });
    ws.on("close", () => {
      clearTimeout(helloTimer);
      hub.onClose(conn);
    });
    ws.on("error", () => ws.terminate());
  });

  const ping = setInterval(() => {
    for (const ws of wss.clients) {
      if (!alive.get(ws)) {
        ws.terminate();
        continue;
      }
      alive.set(ws, false);
      ws.ping();
    }
    connects.sweep(app.clock.now());
  }, PING_EVERY);
  hub.start();

  return {
    http,
    hub,
    close: () =>
      new Promise((resolve) => {
        clearInterval(ping);
        hub.stop();
        hub.endAll();
        for (const ws of wss.clients) ws.close(1001, "Server startet neu");
        wss.close();
        http.close(() => resolve());
        http.closeAllConnections();
      }),
  };
}
