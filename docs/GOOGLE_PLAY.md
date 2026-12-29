# Ausgabe für Google Play (Stand 08.12.2026)

Das Spiel gibt es in zwei Android-Ausgaben aus demselben Projekt:

| | Pilot | Google Play |
|---|---|---|
| Export-Vorgabe | „Android“ | „Android Play“ (Merkmal `play`) |
| Datei | APK, von unserer Seite | App-Bundle (.aab), über den Store |
| Name unter dem Symbol | Station am Wurmloch | Wormhole Heroes |
| App-Kennung | `com.homipoint.wurmloch.pilot` | `com.wormholeheroes.game` (festgelegt 09.12.2026) |
| Aktualisierung | Selbst-Updater in der App | Google Play; kein Updater, kein Recht, Apps zu installieren; Hinweis „Neue Version im Play Store“ (seit 1.0.3) |
| Testwerkzeuge | sichtbar | versteckt (siebenmal auf die Versionszeile tippen, `game/README.md`) |
| „Nach Updates suchen“ | in den Einstellungen | in den Einstellungen (fragt `play.json` ab) |
| Bau | `scripts/build-android.sh`, Ablauf „Android-Release“ | `scripts/build-play.sh`, Ablauf „Android-Play“ |

Beide lassen sich nebeneinander installieren, weil die Kennungen verschieden sind. Spielstände wandern nicht von der
einen in die andere.

## Bauen

GitHub → Actions → „Android-Play“ → Run workflow. Der Lauf baut das Bundle, prüft es
(`scripts/check-play-build.sh`) und legt es 14 Tage als Datei am Lauf ab. Er lädt nichts zu Google hoch und ändert
nichts im Projekt. Kosten: keine, solange das Projekt öffentlich ist.

Geprüft wird: App-Kennung, Zielversion mindestens 36, kein Recht `REQUEST_INSTALL_PACKAGES`, nur `arm64-v8a`,
nicht als Testfassung gebaut, signiert, Größe.

So sieht man die Play-Ausgabe am Rechner: Startschalter `--ausgabe-play` (dazu `--update-vorschau` für den Hinweis).

## Googles In-App-Update (seit 1.0.4, 15.12.2026)

Zusätzlich zu `play.json` fragt die Play-Ausgabe beim Öffnen des Menüs den Play Store selbst (Bibliothek
`com.google.android.play:app-update`, eingebunden über `game/addons/play_update/`, aufgerufen in
`game/scripts/updater.gd` über `JavaClassWrapper`). Meldet Google eine neuere Version, öffnet sich einmal pro Start
Googles eigenes Update-Fenster (sofortiges Update: laden, installieren, Spiel startet neu); wer es wegdrückt, sieht oben
den Hinweis, „Jetzt aktualisieren“ öffnet das Fenster erneut. Funktioniert nur bei Installation aus dem Play Store
(auch im geschlossenen Test). Ältere Versionen (bis 1.0.2 gar kein Hinweis, 1.0.3 nur `play.json`) erfahren davon nichts –
die müssen einmal von Hand im Play Store aktualisiert werden.

## Update-Hinweis in der Play-Ausgabe (seit 1.0.3, 15.12.2026)

Google Play meldet Updates nur zögerlich (oft erst nach Stunden, still im Hintergrund). Deshalb fragt die Play-Ausgabe
beim Öffnen des Menüs `docs/pilot/play.json` ab (GitHub Pages, neben `version.json`) und zeigt bei einer höheren
Nummer oben „Neue Version … im Play Store“. „Jetzt aktualisieren“ öffnet nur die Seite des Spiels im Play Store; die App
lädt und installiert nichts selbst.

`play.json` erst eintragen, **wenn die neue Version in der Play Console veröffentlicht ist** (sonst zeigt der Hinweis
ins Leere). Inhalt: `{"code": <Versionscode des Bundles>, "name": "1.0.x", "notes": "Neu: …"}`. Den Code nennt der Lauf
„Android-Play“ im Dateinamen des Bundles (`station-play-<Version>-<Code>.aab`). Fehlt die Datei, zeigt die App nichts.

## Vorgaben von Google (nachgelesen am 08.12.2026)

- Neue Apps und Updates müssen seit 31.08.2026 Android 16 (API 36) als Zielversion haben
  (developer.android.com/google/play/requirements/target-sdk). Die Vorgabe „Android Play“ setzt 36 fest.
- Größe: höchstens 4 GB gepackter Download für das Grundmodul (developer.android.com/guide/app-bundle). Der Pilot hat
  166 MB.

## Stand

- **Geschlossener Test „Alpha“ veröffentlicht am 12.12.2026, 22:10** (Version 1.0.0, Code 497599, mit Upload-Schlüssel
  signiert; Store-Eintrag und App-Inhalte freigegeben). Link zur Teilnahme in der Konsole unter Geschlossener Test →
  Tester. Die 14 Tage laufen ab dem 12. Tester. Mustertexte für die Einladung: Artefakt „Tester einladen“.
- **Update 1.0.2 im Alpha-Test veröffentlicht am 14.12.2026** (Code 500738, Upload-Schlüssel): Töne und Musik,
  Toneinstellungen, ausführlicheres Tutorial, neue Schusstöne, Sieg-Melodie und Belohnungston. Version 1.0.1 wurde
  gebaut, aber nie hochgeladen.
- **Update 1.0.5 im Alpha-Test veröffentlicht am 18.12.2026** (Code 505572, Stand der Pilot-Version 0.10.71):
  Boss-Fähigkeiten, Monster-Eigenschaften, Kinderbosse, Sprachwahl (Englisch als Vorschau). `play.json` eingetragen.
  Der Pilot-Bau hatte `play.json` bis dahin bei jedem Lauf mitgelöscht (`scripts/build-android.sh`), seit 18.12. bleibt
  die Datei stehen.
- **Update 1.0.6 im Alpha-Test verfügbar seit 23.12.2026** (Code 513658, Stand der Pilot-Version 0.10.72): Challenge,
  fünf besondere Monster, neue Balance mit Kraftfeldern ab Level 31, Plasma-Anzeige, Zielmarkierung, Prime-Bonus,
  Fenster „Alles eingesammelt!“. Ohne Werbung. `play.json` eingetragen.
- **Update 1.0.7 im Alpha-Test verfügbar seit 27.12.2026** (Code 518066, Stand der Pilot-Version 0.10.73):
  Weltraumschlacht mit elf Helden, neun Bossen, Kometen-Liga, Giftpfeilschütze und Kometling; Bilder bis zum
  Bildschirmrand, neuer Zurückpfeil, Logo für Überleben. Ohne Werbung. `play.json` eingetragen.
- **Update 1.0.8 im Alpha-Test verfügbar seit 29.12.2026** (Code 522292, Stand der Pilot-Version 0.10.74): Neu mischen,
  neue Angebote, Kometen-Liga mit Saisons, Englisch, Ladebildschirm, Auswahl hinter SPIELEN, flüssigere Kämpfe. Ohne
  Werbung, Käufe weiter geschenkt. `play.json` eingetragen.

## Offen

- **Größen-Diät erledigt am 15.12.2026** (vereinbart am 12.12.): Die Spieldaten schrumpfen von 153,8 auf 96,4 MB, die
  App von etwa 182 auf etwa 125 MB (Pilot-APK 0.10.67 zum Vergleich: 181,8 MB). Größter Posten: Menüs, Karten,
  Schlachtfelder und Effekte lagen verlustfrei im Paket, zwei- bis sechsmal so groß wie die Original-WebP; jetzt
  verlustbehaftetes WebP mit Qualität 0,9 (−48 MB, auf Vergleichsbildern der Menüs nicht zu sehen). Dazu: Modelle ohne
  eigene Schattenkopie (−4,3 MB), alte Helden-Modelle aus dem Figurenpaket und vier verwaiste Texturen entfernt
  (−3,3 MB). Detailstufen der Modelle bleiben (sie sparen dem Handy Rechenarbeit, wären nur 4 MB). Regeln stehen in
  `tools/app_groesse.py setzen`; messen ohne Android-Werkzeuge: `godot --headless --path game --export-pack
  "Android Play" paket.pck`.
- **Knopf „Belohnung verdoppeln“** (besprochen am 12.12.2026, vorerst so gelassen): Er verdoppelt sofort ohne Video,
  trägt aber den Text „Kurzes Video · noch 5× heute“ (`game/scripts/ui/result_screen.gd`). In der Play-Konsole steht
  „Keine Werbung“, weil kein Werbeanbieter eingebaut ist. Falls ein Prüfer nachfragt: Text für die Play-Ausgabe z. B.
  in „Testphase: gratis verdoppeln“ ändern und das Bundle neu bauen. Mit echten Belohnungsvideos die Angaben zu Werbung,
  Datensicherheit und Datenschutz umstellen.
- **Erster Lauf des Ablaufs „Android-Play“.** Er ist geschrieben, aber noch nie gelaufen (im Arbeits-Container gibt es
  weder Android-SDK noch Exportvorlagen). Ob Godot 4.7.2 mit Zielversion 36 und dem SDK des GitHub-Rechners baut, zeigt
  erst dieser Lauf.
- **Name und App-Kennung** (entschieden am 09.12.2026): Store-Titel „Wormhole Heroes: Tower Defense“ (30 Zeichen),
  unter dem Symbol „Wormhole Heroes“, Kennung `com.wormholeheroes.game` (ohne Firmen- oder Domainnamen, damit die App
  für sich steht; eine Domain braucht es dafür nicht). Nach dem ersten Hochladen bei Google nie mehr änderbar. Der Pilot
  behält seine Kennung, sonst bekämen die Tester keine Updates mehr.
- **Eigener Upload-Schlüssel.** Als Secrets `PLAY_KEYSTORE_BASE64`, `PLAY_KEYSTORE_USER`, `PLAY_KEYSTORE_PASSWORD` im
  GitHub-Projekt hinterlegen; nie ins Projekt legen. Ohne sie signiert der Pilot-Testschlüssel, das Bundle heißt dann
  „NUR-ZUM-PRUEFEN“ und darf nicht hochgeladen werden.
- **Prime-Karte im Shop** (geändert am 23.12.2026): Dort stehen jetzt die echten Vorteile „+50 % Gold & Heldenkarten ·
  4 statt 3 Karten zur Wahl · Keine Werbung“ (vorher „Keine Werbung + 5 Vorteile“, das stimmte nicht).
- **Echtes Bezahlen** gibt es noch nicht: Käufe bleiben geschenkt („Testphase: Alle Käufe sind geschenkt.“). Für den
  geschlossenen Test ist das in Ordnung, für den offenen Verkauf nicht. Das Tagesangebot braucht dann zwei
  Produkte in der Play-Konsole (1,99 € und 2,99 €); welches gilt, sagt der Monatsplan (`MetaData.daily_deal_tier`).
- **Store-Eintrag:** Spielbilder, Beschreibung, Datenschutzerklärung, Angaben zu Daten und Alterseinstufung.
  **Titelbild fertig** (freigegeben am 09.12.2026: Raumstadt, alle drei Helden hinter dem Schild, zwei Schüsse):
  `Vorlage_Raw/Store_Titelbild_v1/titelbild_1024x500.png` für Google Play (1024 × 500, PNG ohne Transparenz, sRGB,
  790 KB), große Fassung `titelbild_2048x1000.png`. Die Dateien mit `_A` oder `_B` sind ältere Entwürfe. Keine Schrift
  oder Logos darüberlegen, nicht strecken; nach dem Hochladen in der Play-Konsole prüfen, wie der Store das Bild
  beschneidet (Stadt und Portal reichen bis in die Ränder). Auftrag an ChatGPT: `Vorlage_Raw/STORE_TITELBILD_FUER_CHATGPT.md`.
  **Spielbilder fertig** (Auswahl freigegeben am 09.12.2026): acht Handy-Bilder in `docs/store/spielbilder/`, je
  844 × 1688 (genau 2 : 1, PNG), in dieser Reihenfolge hochladen: 1 Kampf, 2 Bosskampf, 3 Kartenwahl, 4 Held,
  5 Fähigkeit, 6 Sammlung, 7 Überleben, 8 Kampfmenü. Die Liga ist bewusst nicht dabei (Wartebildschirm, Mehrspieler-Server
  noch nicht in Betrieb). Bei den Kampfbildern sind die 32 Pixel breiten Seitenränder weich aus dem Bild verlängert.
  **Texte, Datenschutz-Entwurf, Datensicherheit und Alterseinstufung:** `docs/store/` (alles noch zum Durchsehen).
