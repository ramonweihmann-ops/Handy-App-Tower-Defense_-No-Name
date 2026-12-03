# Spieleserver (Mehrspieler, Stufe D)

Der Server für den Mehrspieler mit echten Spielern (Konzept: `docs/WETTBEWERB.md`, Abschnitt 5). Er ist schlank:
Das Spiel rechnet jeder auf seinem Handy, der Server

- legt anonyme Spielerkonten an (ohne E-Mail, ohne Geräte-Kennung) und prüft Kontonamen mit denselben Regeln wie
  das Spiel (`game/data/namensregeln.json`), dazu Melden von Namen und eine kleine Verwaltung,
- sucht Gegner in Stufen nach Pokalen und Kampfkraft und füllt nach 15 Sekunden mit Computergegnern auf,
- reicht im Kampf etwa einmal pro Sekunde die Punkte der vier Kommandanten weiter (Live-Rangliste), prüft die
  Meldungen auf Plausibilität und bucht am Ende die Pokale,
- führt Ligen, Saison, Ranglisten (Liga-Gruppe, Welt, Überleben Woche und Bestzeit) und die Belohnungen am Saison-
  und Wochenende,
- sichert seine Datenbank jede Nacht verschlüsselt.

Er läuft auf dem Mini-PC „KI-Worker“ in Docker und ist über einen Cloudflare Tunnel erreichbar (kein offener Port
am Router, feste Adresse trotz wechselnder IP).

**Stand:** Das Serverprogramm ist fertig und getestet. Das Spiel spricht noch nicht mit ihm; das kommt als nächster
Schritt (Online-Modus im Spiel).

## Kosten

| Was | Kosten |
|---|---|
| Docker Desktop | kostenlos für private Nutzung und kleine Firmen (unter 250 Mitarbeitende und unter 10 Mio. $ Umsatz) |
| Cloudflare Tunnel | kostenlos |
| Eigene Domain bei Cloudflare | vorhanden: `rwtesting-environment.de` (für den Pilot freigegeben am 03.12.2026), keine zusätzlichen Kosten |
| Strom Mini-PC | etwa 3–4 € im Monat (läuft ohnehin) |

Adresse des Servers: **`https://spiel.rwtesting-environment.de`**. Ohne eigene Domain gäbe es bei Cloudflare nur
Probe-Adressen, die sich bei jedem Start ändern; für das Spiel taugt
das nicht.

## Einrichten auf dem Mini-PC (Windows)

### 1. Docker Desktop

1. Docker Desktop für Windows installieren (docker.com → Docker Desktop). Bei der Installation „WSL 2“ verwenden.
2. In Docker Desktop unter *Settings → General* „Start Docker Desktop when you sign in to your computer“ einschalten.
3. Damit der Server nach einem Windows-Neustart (Updates) von selbst wieder läuft, muss sich Windows automatisch
   anmelden: Windows-Taste, `netplwiz` eingeben, beim Konto den Haken „Benutzer müssen Benutzernamen und Kennwort
   eingeben“ entfernen. (Docker Desktop startet erst nach der Anmeldung.)

### 2. Code holen

Dafür braucht es Git für Windows (git-scm.com); beim ersten Mal fragt Git nach der Anmeldung bei GitHub. In
PowerShell, im Ordner, in dem der Server liegen soll (z. B. der freigegebene Ordner „Spieleserver“). Geholt werden
nur der Server und die Namensregeln, nicht das ganze Spiel:

```powershell
git clone --filter=blob:none --sparse https://github.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name.git spiel
cd spiel
git sparse-checkout set server game/data
git checkout claude/amazing-hypatia-yl59v4
cd server
```

(Sobald der Server in `main` übernommen ist, statt des Zweigs `git checkout main`.)

### 3. Cloudflare Tunnel anlegen

1. Bei Cloudflare anmelden (das Konto, in dem `rwtesting-environment.de` eingetragen ist).
2. *Zero Trust → Networks → Tunnels → Create a tunnel* → Art „Cloudflared“ → Name `spieleserver`.
3. Bei „Install connector“ die Umgebung *Docker* wählen. Angezeigt wird ein Befehl mit `--token eyJ…`: nur den
   langen Teil nach `--token` kopieren (das ist der `TUNNEL_TOKEN` für Schritt 4). Den Befehl selbst nicht ausführen.
4. Weiter zu *Public Hostname* (heißt je nach Stand auch *Published application routes*): Subdomain `spiel`, Domain
   `rwtesting-environment.de`, Typ `HTTP`, Adresse `spieleserver:8080`. Speichern. Cloudflare legt den Eintrag
   `spiel.rwtesting-environment.de` selbst an.

Die Bezeichnungen bei Cloudflare ändern sich gelegentlich ein wenig; gemeint ist immer: Tunnel anlegen, Token
kopieren, öffentliche Adresse auf `http://spieleserver:8080` zeigen lassen. WebSockets sind bei Cloudflare von
selbst eingeschaltet.

### 4. Einstellungen und Geheimnisse (`.env`)

```powershell
copy .env.beispiel .env
notepad .env
```

Zwei zufällige Schlüssel erzeugen (der Befehl zweimal, je einer für `ADMIN_TOKEN` und `BACKUP_KEY`):

```powershell
docker run --rm node:22-slim node -e "console.log(require('crypto').randomBytes(32).toString('base64url'))"
```

In `.env` eintragen: `TUNNEL_TOKEN` (aus Schritt 3), `ADMIN_TOKEN`, `BACKUP_KEY` und `SICHERUNG_ORDNER` (am besten
ein zweites Laufwerk, z. B. `D:/Sicherung/Spieleserver`; die Sicherungen sind verschlüsselt und dürfen auch in einen
OneDrive-Ordner, dann liegt eine Kopie außer Haus).

**`BACKUP_KEY` zusätzlich sicher aufbewahren** (z. B. Passwort-Manager): ohne ihn lässt sich keine Sicherung mehr
lesen. Die Datei `.env` bleibt auf dem Mini-PC und kommt nie ins Repository.

### 5. Starten

```powershell
docker compose up -d --build
```

### 6. Prüfen

```powershell
docker compose ps
curl.exe http://127.0.0.1:8080/api/status
curl.exe https://spiel.rwtesting-environment.de/api/status
```

Beide Adressen antworten mit `{"ok":true,…}`. `docker compose ps` zeigt beim Spieleserver „healthy“.

## Im Alltag

| Was | Befehl (im Ordner `server`) |
|---|---|
| Läuft alles? | `docker compose ps` |
| Protokoll ansehen | `docker compose logs --tail 50 spieleserver` |
| Neue Fassung einspielen | `git pull` und dann `docker compose up -d --build` |
| Anhalten / wieder starten | `docker compose stop` / `docker compose start` |
| Jetzt sichern | `docker compose exec spieleserver node src/backup-cli.ts jetzt` |

Beim Anhalten werden laufende Kämpfe mit dem letzten Stand gewertet. Ein Neustart dauert wenige Sekunden.

Das Protokoll enthält keine Namen, Schlüssel oder IP-Adressen, nur Ereignisse wie `kampf_start` oder `sicherung`.

## Sicherung und Wiederherstellen

Jede Nacht um `BACKUP_HOUR` Uhr (Standard 3 Uhr) legt der Server eine verschlüsselte Sicherung
`spiel-JJJJ-MM-TT_HHMMSS.tdbk` in `SICHERUNG_ORDNER`; die letzten `BACKUP_KEEP` (Standard 14) bleiben liegen.

Wiederherstellen (die bisherige Datenbank wird dabei nicht gelöscht, sondern als `spiel.db.vorher-…` aufgehoben):

```powershell
docker compose stop spieleserver
docker compose run --rm --no-deps spieleserver node src/backup-cli.ts einspielen /sicherung/spiel-2026-12-03_030000.tdbk
docker compose start spieleserver
```

Läuft der Server beim Einspielen noch, bricht der Befehl ab. Am besten einmal im Monat ausprobieren, ob sich die
neueste Sicherung einspielen lässt (zum Beispiel auf einem zweiten Rechner mit derselben `.env`).

## Gemeldete Namen prüfen

Melden drei verschiedene Spieler denselben Namen, bekommt der Spieler bis zur Prüfung einen Zufallsnamen. Liste:

```powershell
curl.exe -H "Authorization: Bearer DEIN_ADMIN_TOKEN" https://spiel.rwtesting-environment.de/api/admin/reviews
```

Entscheiden (`approve` = Name ist in Ordnung und kommt zurück, `block` = Name bleibt gesperrt, auch für alle anderen):

```powershell
curl.exe -X POST -H "Authorization: Bearer DEIN_ADMIN_TOKEN" -H "content-type: application/json" -d "{\"decision\":\"block\"}" https://spiel.rwtesting-environment.de/api/admin/reviews/KENNUNG
```

## Einstellungen

| Name | Standard | Bedeutung |
|---|---|---|
| `TUNNEL_TOKEN` | – | Schlüssel des Cloudflare Tunnels (nur in `.env`) |
| `ADMIN_TOKEN` | – | Zugang zur Verwaltung, mindestens 20 Zeichen; leer = Verwaltung aus |
| `BACKUP_KEY` | – | Schlüssel der Sicherungen, mindestens 16 Zeichen; leer = keine Sicherung |
| `SICHERUNG_ORDNER` | `./sicherung` | Ordner für die Sicherungen auf dem Mini-PC |
| `BACKUP_HOUR`, `BACKUP_KEEP` | `3`, `14` | Uhrzeit der Sicherung, Anzahl, die bleibt |
| `BOTS_IN_LISTS` | `1` | Ranglisten mit Computergegnern auffüllen (solange es wenige Spieler gibt) |
| `SEARCH_STAGES` | `5:100:0.10,10:250:0.15,15:500:0.20` | Gegnersuche: bis Sekunde : Pokale ± : Kampfkraft ± |
| `BOT_FILL_AFTER` | `15` | ab dieser Wartezeit (s) Computergegner |
| `REPORTS_TO_HIDE` | `3` | so viele Meldungen, bis ein Name bis zur Prüfung ersetzt wird |
| `IMPORT_TROPHIES_MAX` | `1000` | höchstens so viele Pokale übernimmt ein neues Konto aus dem Spielstand |
| `RATE_REQUESTS_PER_MIN`, `RATE_ACCOUNTS_PER_HOUR` | `120`, `10` | Mengenbegrenzung je Gerät |

## Schnittstelle für das Spiel

- HTTP (JSON) unter `/api/…`: Konto, Profil, Namen, Melden, Ranglisten, Überleben, Belohnungen. Liste der Adressen
  oben in `src/http.ts`. Anmeldung mit `Authorization: Bearer <Schlüssel>`; den Schlüssel bekommt das Spiel einmal
  beim Anlegen des Kontos und speichert ihn im Spielstand.
- WebSocket unter `/ws` für Gegnersuche und Kampf; Nachrichten oben in `src/hub.ts` (`hello`, `search`, `start`,
  `progress`, `live`, `finish`, `result` …).
- Fehler immer als `{ "error": { "code", "message" } }` mit einer Meldung, die das Spiel so anzeigen kann.
- Die Regeln (Pokale je Platz, Ligen, Computergegner …) sind dieselben wie im Spiel; `test/rules.test.ts` liest
  die GDScript-Dateien und schlägt an, wenn eine Seite abweicht.

## Entwicklung

Node.js 22.18 oder neuer (TypeScript läuft direkt, ohne Übersetzen).

```bash
cd server
npm ci
npm run typecheck && npm test     # auch in scripts/test.sh
npm start                          # http://localhost:8080, Datenbank in server/daten/
```

## Datenschutz

Gespeichert werden nur Spielname, Pokale, Liga, Zähler (Kämpfe, Siege), Zeiten im Überleben, Kampfkraft und
Spielerbild (Held), dazu die Prüfsumme des Schlüssels. Keine E-Mail, keine Geräte-Kennung, keine IP-Adresse (die
Adresse wird nur kurz im Arbeitsspeicher für die Mengenbegrenzung verwendet). Ein Konto lässt sich löschen
(`DELETE /api/me`). Vor dem Start mit echten Spielern: Datenschutzerklärung ergänzen (`docs/WETTBEWERB.md` 5.).
