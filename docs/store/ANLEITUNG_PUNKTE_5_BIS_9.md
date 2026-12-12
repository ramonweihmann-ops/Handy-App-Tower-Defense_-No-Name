# Was nur du erledigen kannst (Stand 09.12.2026)

Reihenfolge so, wie sie am wenigsten Wartezeit erzeugt. Alles, was danach im Projekt zu ändern ist, mache ich.

## 5. Ablauf „Android-Play“ zum ersten Mal starten (kostenlos, das Projekt ist öffentlich)

1. github.com → Projekt **Handy-App-Tower-Defense_-No-Name** → oben **Actions**.
2. Links in der Liste **Android-Play** anklicken.
3. Rechts **Run workflow** → Branch `claude/amazing-hypatia-yl59v4` lassen, beide Felder **leer** lassen →
   grüner Knopf **Run workflow**.
4. Dauer etwa 15–25 Minuten. Mir einfach „läuft“ schreiben: Ich lese das Ergebnis selbst aus und behebe Fehler.

Dieser erste Lauf ist ein reiner Probebau. Ohne Upload-Schlüssel (Punkt 6) heißt die Datei „NUR-ZUM-PRUEFEN“ und
darf nicht zu Google hochgeladen werden. Er zeigt aber, ob der Bau mit Zielversion 36 durchgeht.

## 6. Name, App-Kennung und Upload-Schlüssel

**a) Name und Kennung festlegen** (nach dem ersten Hochladen bei Google nie mehr änderbar)

- Entschieden am 09.12.2026: Store-Titel **„Wormhole Heroes: Tower Defense“**, Kennung **`com.wormholeheroes.game`**
  (eingetragen in der Vorgabe „Android Play“).
- Vor dem ersten Hochladen noch im Play Store und bei der Markenrecherche (DPMA, EUIPO) nach dem Namen suchen.

**b) Upload-Schlüssel erzeugen** (auf deinem Rechner, einmalig)

1. Java installieren, falls nicht vorhanden (z. B. „Temurin JDK“ von adoptium.net). Darin steckt `keytool`.
2. In einem Ordner, den du sicherst, ein Terminal öffnen und eingeben:

   ```
   keytool -genkeypair -v -keystore wurmloch-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```

   Ein Passwort ausdenken (mindestens 6 Zeichen) und **aufschreiben**. Die Fragen nach Name, Firma usw. kurz
   beantworten.
3. Datei **`wurmloch-upload.jks`** und Passwort an zwei sicheren Orten aufheben (z. B. Passwort-Manager + USB-Stick).
   Nie ins Projekt legen, nie in den Chat schreiben.
4. Die Datei als Text umwandeln:
   - Windows (PowerShell): `[Convert]::ToBase64String([IO.File]::ReadAllBytes("wurmloch-upload.jks")) | Set-Clipboard`
   - macOS: `base64 -i wurmloch-upload.jks | pbcopy`

   Der Text liegt jetzt in der Zwischenablage.

**c) Als Secrets bei GitHub hinterlegen**

GitHub → Projekt → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**, dreimal:

| Name | Inhalt |
|---|---|
| `PLAY_KEYSTORE_BASE64` | der Text aus der Zwischenablage |
| `PLAY_KEYSTORE_USER` | `upload` |
| `PLAY_KEYSTORE_PASSWORD` | dein Passwort aus Schritt b) 2 |

Danach Punkt 5 noch einmal starten: Jetzt entsteht das echte Bundle zum Hochladen.

**d) Google-Play-Konto** (falls noch keins da ist)

- play.google.com/console → Entwicklerkonto anlegen. **Kosten: einmalig 25 US-Dollar.** Google prüft dabei deinen
  Ausweis; das kann ein paar Tage dauern.
- Beim Anlegen der App **„Play App-Signatur“ von Google verwalten lassen** (Standard). Dann ist ein verlorener
  Upload-Schlüssel ersetzbar.
- Bei neuen privaten Konten verlangt Google vor der Veröffentlichung einen **geschlossenen Test mit mindestens 12
  Testerinnen und Testern über 14 Tage** (Stand meines Wissens, in der Konsole unter „Veröffentlichung“ nachsehen).
  Am besten jetzt schon 12 Leute mit Google-Konto sammeln.

## 7. Datenschutzerklärung

**Erledigt am 12.12.2026:** Die Seite ist online unter **https://wormholeheroes.github.io/datenschutz/** (Projekt
`wormholeheroes/wormholeheroes.github.io`, veröffentlicht aus `main`). Kontaktadresse der App:
`wormholeheroes.game@gmail.com`. Die ausgefüllte Fassung liegt nur dort; dieser Entwurf behält seine Platzhalter.
Auch Punkt 5 (Probebau) und 6 (Upload-Schlüssel, Secrets, Bundle 1.0.0) sind am 12.12. erledigt.

1. In `docs/store/DATENSCHUTZ_ENTWURF.md` (Teil A) die Platzhalter **[Name]**, **[Anschrift]**, **[E-Mail]** füllen,
   entweder selbst auf GitHub (Datei öffnen → Stift) oder du schickst mir die Angaben und ich trage sie ein.
   Hinweis: Die Seite ist öffentlich; Name und ladungsfähige Anschrift verlangt das Gesetz ohnehin (Impressum).
   Statt der Wohnanschrift geht auch eine Geschäfts- oder Impressums-Adresse (z. B. ein Impressum-Service).
2. Danach stelle ich sie als Seite unter **https://wormholeheroes.github.io/datenschutz/** bereit (entschieden am
   09.12.2026: eigene, kostenlose GitHub-Organisation statt des privaten Kontos, damit die App für sich steht).
   Dafür einmalig von dir:
   - github.com → oben rechts dein Bild → „Your organizations“ → „New organization“ → Plan „Free“, Name
     `wormholeheroes` (ist er vergeben: z. B. `wormholeheroes-game`, dann ändert sich der Link entsprechend).
   - In der Organisation ein öffentliches Projekt `wormholeheroes.github.io` anlegen.
   - Der Claude-App auf GitHub Zugriff auf dieses Projekt geben und mir Bescheid sagen.
3. Diese Adresse trägst du in der Play-Konsole unter **App-Inhalte → Datenschutzerklärung** ein.

## 8. Zielgruppe und Formulare in der Play-Konsole

Play-Konsole → deine App → **App-Inhalte** (bzw. „Richtlinien und Programme → App-Inhalte“):

| Formular | Was eintragen |
|---|---|
| Zielgruppe | Altersgruppen **13–15, 16–17, 18 und älter** ankreuzen, **nicht** unter 13 (sonst gelten die strengen Familien-Regeln) |
| Werbung | **Nein**, die App enthält keine Werbung |
| Datensicherheit | Fassung 1 aus `DATENSICHERHEIT_UND_ALTER.md`: es werden **keine Daten erhoben oder geteilt** |
| Einstufung (IARC-Fragebogen) | Antworten aus `DATENSICHERHEIT_UND_ALTER.md`, Abschnitt 2 (Comic-Gewalt, kein Blut, In-App-Käufe mit Zufallsinhalten) |
| App-Zugriff | „Alle Funktionen ohne Anmeldung verfügbar“ |
| Store-Eintrag | Texte aus `STORE_TEXTE.md`, Titelbild aus `Vorlage_Raw/Store_Titelbild_v1/titelbild_1024x500.png`, acht Bilder aus `docs/store/spielbilder/` in der Nummernfolge, Kategorie Spiele → Strategie |

## 9. Kleine Entscheidungen

- **Texte zur Testphase:** entschieden am 09.12.2026: Alle Texte bleiben, wie sie sind („Testphase: Alle Käufe sind
  geschenkt.“, „Testphase · geschenkt“, „In der Testphase gibt es keine Werbung …“); die Preise bleiben sichtbar.
- **Zahlendes Profil ab Level 149:** kommt mit dem Bericht zum Balance-Lauf (heute).
- **Doppeltes Artefakt „Livegang 15.12.“:** erledigt am 09.12.2026. Die ältere Seite vom 08.12. morgens ist gelöscht,
  gültig ist nur noch https://claude.ai/artifact/VHcbWohVTCNtWkHZu5Ymgy.
- **Server auf dem Mini-PC:** Schritt für Schritt in `server/README.md` (Docker Desktop, Code holen, Cloudflare
  Tunnel, `.env`, starten, prüfen; etwa eine Stunde). Eilt nicht: Die Play-Ausgabe verbindet sich heute noch mit
  keinem Server; nötig wird er erst für echte Mitspieler im Mehrspieler.
