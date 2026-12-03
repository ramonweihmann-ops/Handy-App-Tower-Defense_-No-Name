// HTTP-Schnittstelle (JSON). Fehler immer als { "error": { "code", "message" } } mit freundlicher Meldung.
//
//   GET    /api/status                       läuft der Server? (ohne Anmeldung)
//   POST   /api/account                      neues Konto {trophies?, name?, hero?} → {token, player}
//   GET    /api/me                           Profil, offene Belohnungen, letztes Ergebnis
//   DELETE /api/me                           Konto löschen
//   PUT    /api/me/name                      {name}
//   GET    /api/random-name                  Vorschlag aus den Wortlisten
//   POST   /api/report                       {pid} Namen melden
//   POST   /api/rewards/:id/claim            Belohnung als abgeholt melden
//   GET    /api/boards/league                Liga-Gruppe
//   GET    /api/boards/world                 Weltrangliste
//   POST   /api/survival/run                 {secs, bosses, power, station, hero}
//   GET    /api/boards/survival-week         Wochenliste Überleben
//   GET    /api/boards/survival-best         Bestenliste Überleben
//   GET    /api/admin/reviews                gemeldete Namen (Verwaltung, ADMIN_TOKEN)
//   POST   /api/admin/reviews/:pid           {decision: "approve" | "block"}
import { timingSafeEqual } from "node:crypto";
import type { IncomingMessage, ServerResponse } from "node:http";
import {
  authenticate, changeName, claimReward, clearLastResult, createAccount, decideReview, deleteAccount, profile,
  refresh, reportName, reviewList,
} from "./accounts.ts";
import { ApiError, type App } from "./app.ts";
import { schemaVersion, type PlayerRow } from "./db.ts";
import type { Hub } from "./hub.ts";
import { leagueBoard, worldBoard } from "./lists.ts";
import { log } from "./log.ts";
import { RateLimiter } from "./ratelimit.ts";
import { bestBoard, recordRun, weekBoard } from "./survival.ts";

const MAX_BODY = 8 * 1024;
export const VERSION = "1.0.0";

type Handler = (ctx: Ctx) => unknown;

interface Ctx {
  app: App;
  body: Record<string, unknown>;
  params: string[];
  player: () => PlayerRow;
}

interface Route {
  method: string;
  path: RegExp;
  handler: Handler;
  /** strengere Begrenzung (z. B. Konten anlegen) */
  limiter?: RateLimiter;
}

export function clientKey(req: IncomingMessage, trustProxy: boolean): string {
  const cf = req.headers["cf-connecting-ip"];
  if (trustProxy && typeof cf === "string" && cf !== "") return cf;
  return req.socket.remoteAddress ?? "?";
}

export function createHandler(app: App, hub: Hub): (req: IncomingMessage, res: ServerResponse) => void {
  const general = new RateLimiter(app.cfg.rateRequestsPerMin, app.cfg.rateRequestsPerMin / 60);
  const accounts = new RateLimiter(app.cfg.rateAccountsPerHour, app.cfg.rateAccountsPerHour / 3600);
  setInterval(() => {
    const now = app.clock.now();
    general.sweep(now);
    accounts.sweep(now);
  }, 60_000).unref();

  const routes: Route[] = [
    { method: "GET", path: /^\/api\/status$/, handler: () => ({ ok: true, version: VERSION, schema: schemaVersion(), ...hub.stats() }) },
    {
      method: "POST", path: /^\/api\/account$/, limiter: accounts,
      handler: ({ body }) => {
        const { token, player } = createAccount(app, body);
        log("konto_neu");
        return { status: 201, body: { token, player: profile(app, player) } };
      },
    },
    {
      method: "GET", path: /^\/api\/me$/,
      handler: ({ player }) => {
        const p = player();
        const out = profile(app, p);
        clearLastResult(app, p);
        return out;
      },
    },
    {
      method: "DELETE", path: /^\/api\/me$/,
      handler: ({ player }) => {
        deleteAccount(app, player());
        log("konto_geloescht");
        return { ok: true };
      },
    },
    { method: "PUT", path: /^\/api\/me\/name$/, handler: ({ player, body }) => profile(app, changeName(app, player(), body.name)) },
    { method: "GET", path: /^\/api\/random-name$/, handler: () => ({ name: app.names.randomName(app.freshRng()) }) },
    {
      method: "POST", path: /^\/api\/report$/,
      handler: ({ player, body }) => {
        reportName(app, player(), body.pid);
        return { ok: true };
      },
    },
    { method: "POST", path: /^\/api\/rewards\/(\d+)\/claim$/, handler: ({ player, params }) => claimReward(app, player(), Number(params[0])) },
    { method: "GET", path: /^\/api\/boards\/league$/, handler: ({ player }) => leagueBoard(app, player()) },
    { method: "GET", path: /^\/api\/boards\/world$/, handler: ({ player }) => worldBoard(app, player()) },
    { method: "POST", path: /^\/api\/survival\/run$/, handler: ({ player, body }) => recordRun(app, player(), body) },
    { method: "GET", path: /^\/api\/boards\/survival-week$/, handler: ({ player }) => ({ rows: weekBoard(app, player()) }) },
    { method: "GET", path: /^\/api\/boards\/survival-best$/, handler: ({ player }) => ({ rows: bestBoard(app, player()) }) },
    { method: "GET", path: /^\/api\/admin\/reviews$/, handler: () => ({ reviews: reviewList(app) }) },
    {
      method: "POST", path: /^\/api\/admin\/reviews\/([a-z0-9]+)$/,
      handler: ({ params, body }) => {
        decideReview(app, params[0], body.decision);
        return { ok: true };
      },
    },
  ];

  return (req, res) => {
    const send = (status: number, body: unknown): void => {
      const data = JSON.stringify(body);
      res.writeHead(status, {
        "content-type": "application/json; charset=utf-8",
        "cache-control": "no-store",
        "x-content-type-options": "nosniff",
      });
      res.end(data);
    };
    const fail = (e: ApiError): void => send(e.status, { error: { code: e.code, message: e.message } });

    const url = new URL(req.url ?? "/", "http://x");
    const key = clientKey(req, app.cfg.trustProxy);
    const now = app.clock.now();
    const match = routes.map((r) => ({ r, m: r.path.exec(url.pathname) })).filter((x) => x.m !== null);
    if (match.length === 0) return fail(new ApiError(404, "not_found", "Diese Seite gibt es nicht."));
    const hit = match.find((x) => x.r.method === req.method);
    if (!hit) return fail(new ApiError(405, "method", "Diese Anfrage geht hier nicht."));
    if (!general.take(key, now) || (hit.r.limiter && !hit.r.limiter.take(key, now))) {
      return fail(new ApiError(429, "too_many", "Gerade sind es zu viele Anfragen. Bitte warte einen Moment."));
    }
    if (url.pathname.startsWith("/api/admin/") && !adminOk(app, req)) {
      return fail(new ApiError(403, "forbidden", "Kein Zugang."));
    }

    const chunks: Buffer[] = [];
    let size = 0;
    let tooBig = false;
    req.on("data", (c: Buffer) => {
      size += c.length;
      if (size > MAX_BODY) {
        tooBig = true;
        req.destroy();
        return;
      }
      chunks.push(c);
    });
    req.on("end", () => {
      if (tooBig) return;
      try {
        let body: Record<string, unknown> = {};
        if (size > 0) {
          try {
            const parsed: unknown = JSON.parse(Buffer.concat(chunks).toString("utf8"));
            if (typeof parsed === "object" && parsed !== null && !Array.isArray(parsed)) body = parsed as Record<string, unknown>;
            else throw new Error();
          } catch {
            throw new ApiError(400, "bad_request", "Die Anfrage ist nicht lesbar.");
          }
        }
        let cached: PlayerRow | null = null;
        const player = (): PlayerRow => {
          if (!cached) {
            const auth = req.headers.authorization ?? "";
            cached = refresh(app, authenticate(app, auth.startsWith("Bearer ") ? auth.slice(7) : ""));
          }
          return cached;
        };
        const out = hit.r.handler({ app, body, params: hit.m!.slice(1), player }) as
          { status?: number; body?: unknown } | Record<string, unknown>;
        if (out && typeof out === "object" && "status" in out && typeof out.status === "number" && "body" in out) {
          send(out.status, out.body);
        } else {
          send(200, out);
        }
      } catch (e) {
        if (e instanceof ApiError) return fail(e);
        log("fehler", { pfad: url.pathname, meldung: e instanceof Error ? e.message : String(e) });
        fail(new ApiError(500, "server", "Da ist etwas schiefgegangen. Bitte versuch es gleich noch einmal."));
      }
    });
  };
}

function adminOk(app: App, req: IncomingMessage): boolean {
  const want = app.cfg.adminToken;
  if (want.length < 20) return false; // ohne ausreichend langen Schlüssel ist die Verwaltung aus
  const got = req.headers.authorization ?? "";
  const a = Buffer.from(`Bearer ${want}`);
  const b = Buffer.from(got);
  return a.length === b.length && timingSafeEqual(a, b);
}
