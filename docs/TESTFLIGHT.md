# iPhone-Ausgabe über TestFlight

Stand: 15.12.2026. Ziel: Tester mit iPhone bekommen das Spiel über Apples TestFlight-App, genau wie die
Android-Tester über den Piloten bzw. den geschlossenen Test bei Google Play.

## Was schon fertig ist (im Projekt)

| Teil | Wo |
|---|---|
| Export-Vorgabe „iOS“ (Bundle-ID `com.wormholeheroes.game`, nur iPhone, Hochformat, ab iOS 15) | `game/export_presets.cfg` |
| Merkmal „ios“: kein Selbst-Updater, Testwerkzeuge versteckt | `game/scripts/updater.gd`, `game/scripts/save_game.gd` |
| Abstand oben für Notch / Dynamic Island | `game/scripts/main.gd` (`_update_safe_top`) |
| App-Symbol 1024 px ohne Transparenz (Apple verlangt das) | `game/icons/app_ios_1024.png` (aus `tools/app_symbol.py`) |
| Bau-Skript: Godot → Xcode-Projekt → Archiv → Upload | `scripts/build-ios.sh` |
| Bau auf einem Mac-Rechner von GitHub, von Hand zu starten | `.github/workflows/ios-testflight.yml` |
| Angezeigter Name auf dem iPhone: **Wormhole Heroes** | im Bau-Skript gesetzt |
| Exportkonformität (keine eigene Verschlüsselung) | im Xcode-Projekt hinterlegt, Apple fragt nicht nach |

Einen eigenen Mac braucht es nicht: GitHub stellt Mac-Rechner mit Xcode bereit, für öffentliche Projekte kostenlos.
Ohne Apple-Schlüssel läuft der Ablauf als **Probebau ohne Signatur** – er zeigt nur, dass alles kompiliert.

## Was du bei Apple einrichten musst (einmalig)

1. **Apple Developer Program** beitreten: <https://developer.apple.com/programs/enroll/> – 99 € pro Jahr.
   Als Firma braucht Apple eine D-U-N-S-Nummer (kostenlos, kann einige Tage dauern); als Einzelperson nicht.
   Der Name, unter dem du beitrittst, steht später als Anbieter im App Store.
2. **Bundle-ID anmelden:** developer.apple.com → Account → Certificates, Identifiers & Profiles → Identifiers → „+“
   → App IDs → App → Beschreibung „Wormhole Heroes“, **Explicit** `com.wormholeheroes.game`, keine Zusatzfunktionen.
3. **App anlegen:** <https://appstoreconnect.apple.com> → Apps → „+“ → Neue App: Plattform iOS, Name „Wormhole Heroes“,
   Primärsprache Deutsch, Bundle-ID aus Schritt 2, SKU z. B. `wormholeheroes-ios`, Zugriff: Vollzugriff.
4. **API-Schlüssel für den automatischen Upload:** App Store Connect → Benutzer und Zugriff → Integrationen →
   App Store Connect API → Team-Schlüssel. Beim ersten Mal „Zugriff anfordern“ (nur der Kontoinhaber), dann „+“:
   Name „GitHub TestFlight“, Zugriff **Admin** (nötig, damit Xcode Zertifikat und Profil selbst anlegen darf).
   - Die Datei `AuthKey_XXXXXXXXXX.p8` **sofort herunterladen** – Apple bietet sie nur einmal an.
   - Notieren: **Schlüssel-ID** (steht in der Liste) und **Issuer-ID** (steht über der Liste).
5. **Team-ID** nachsehen: developer.apple.com → Account → Mitgliedschaft (10 Zeichen, z. B. `AB12CD34EF`).

## Schlüssel in GitHub hinterlegen (nie in den Chat, nie ins Projekt)

GitHub → Projekt → Settings → Secrets and variables → Actions → „New repository secret“, vier Stück:

| Name | Inhalt |
|---|---|
| `IOS_TEAM_ID` | Team-ID aus Schritt 5 |
| `ASC_KEY_ID` | Schlüssel-ID aus Schritt 4 |
| `ASC_ISSUER_ID` | Issuer-ID aus Schritt 4 |
| `ASC_KEY_P8_BASE64` | die .p8-Datei als Base64-Text (siehe unten) |

Base64 unter Windows (PowerShell, Pfad anpassen) – legt den Text direkt in die Zwischenablage:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\Downloads\AuthKey_XXXXXXXXXX.p8")) | Set-Clipboard
```

Danach die .p8-Datei an einem sicheren Ort aufbewahren (Passwort-Manager); sie kann nicht erneut geladen werden.

## Eine Version zu TestFlight schicken

1. GitHub → Actions → **iOS-TestFlight** → Run workflow (Zweig wählen; Versionsname leer = der aus `release.json`).
2. Nach etwa 15–25 Minuten ist der Lauf grün; Apple verarbeitet den Build danach noch 10–30 Minuten.
3. App Store Connect → Wormhole Heroes → TestFlight: Der Build erscheint dort.

Die Build-Nummer zählt wie bei Android in Minuten seit 01.01.2026, jede Version ist also automatisch neuer.

## Tester einladen

- **Interne Tester** (bis 100, sofort, ohne Prüfung): müssen in App Store Connect als Benutzer eingetragen sein.
  Gut für dich selbst zum ersten Ausprobieren.
- **Externe Tester** (bis 10.000, über einen öffentlichen Link): TestFlight → Externe Tests → Gruppe anlegen
  („Tester“) → Build hinzufügen → Testinformationen ausfüllen (Beschreibung, Feedback-E-Mail, Datenschutz-URL wie bei
  Google Play). Der **erste** Build einer Version geht einmal durch Apples Beta-Prüfung (meist unter 24 Stunden),
  danach „Öffentlichen Link aktivieren“.
- Tester installieren die App **TestFlight** aus dem App Store und öffnen den Link. Bei jedem neuen Build
  benachrichtigt TestFlight sie selbst – darum ist der Selbst-Updater in der iPhone-Ausgabe aus.
- Ein TestFlight-Build läuft nach 90 Tagen ab; bis dahin sollte ein neuer hochgeladen sein.

## Wenn etwas schiefgeht

- Lauf rot beim Schritt „Bauen“: Das Protokoll liegt als Datei `ios-bau-protokoll` am Lauf.
- „No Accounts“ / „No signing certificate“: Der API-Schlüssel hat nicht die Rolle **Admin**, oder `IOS_TEAM_ID` passt
  nicht zum Konto des Schlüssels.
- „No suitable application records were found“: Die App (Schritt 3) fehlt oder hat eine andere Bundle-ID.
- „The bundle version must be higher“: Zwei Läufe in derselben Minute – einfach noch einmal starten.
- Lauf abgebrochen mit „The job was not acquired by Runner … capacity“: GitHub hatte keinen freien Mac.
  Beim nächsten Start unter „Mac-Rechner“ einen anderen wählen (`macos-15` oder `macos-15-intel`, beide mit Xcode 26).
