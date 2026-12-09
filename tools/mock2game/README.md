# Mockups → Spiel (mock2game)

Baut die Menü-Bildschirme 1:1 nach den Design-Mockups („Menü-Entwürfe Wurmloch“) ins Spiel.

1. Mockups herunterladen (Dateien `project/*.dc.html` und die Bilder `<id>.webp`) in einen Ordner,
   z. B. `MOCKUP_DIR=/pfad/zu/mockups`.
2. Export: `MOCKUP_DIR=… node export.js cfg/home.json` → `out/home/` (Hintergrund, Knöpfe, Texte als PNG/JSON).
   `dcrt.js` bildet die Mockup-Laufzeit nach (`{{ }}`, `sc-if`, `sc-for`, Knöpfe), die Schriften kommen aus `game/fonts`.
3. Ins Spiel: `python3 to_game.py out/home home` → `game/ui_mock/home/` (WebP, Import-Einstellungen, `layout.json`).

Im Spiel setzt `scripts/ui/mock/mock_view.gd` den Bildschirm wieder zusammen: Hintergrundbild, Knöpfe
als Bilder, alle Texte als echte Texte (Schrift, Größe, Farbe, Schatten aus dem Mockup). Was sich
ändert (Level-Knoten, Werte), steht in der Konfiguration unter `live` und zeichnet das Spiel selbst.
Rote Hinweis-Punkte werden immer herausgenommen und vom Spiel nur gezeigt, wenn etwas wartet.

Konfiguration (`cfg/*.json`): `board` (Mockup-Datei), `out`, `states` (Zustände mit `set` = setState),
`overlays` (Popups: nur die neuen Elemente gegenüber dem Grundzustand), `live` (`sel` = CSS-Auswahl,
`id`, `img` = Bild mit aufnehmen), `eval` (JavaScript je Zustand/Popup, läuft nach `set`) und `script`
(Hilfs-Skript neben der Konfiguration, läuft vor jedem `eval`). Beispiele: `cfg/shop.json` baut die
Reiter Truhen/Aufladen/Event aus den Bausteinen des Mockups, `cfg/wheel.json` passt die Felder des
Glücksrads an die echten Gewinne an und nimmt Rad, Nabe und Zeiger als eigene Bilder auf.
`to_game.py` legt gleiche Bilder (z. B. denselben Hintergrund in mehreren Zuständen) nur einmal ab.

Konfiguration (`cfg/*.json`): `board` (Mockup-Datei), `out`, `states` (Zustände mit `set` = setState,
`eval` bzw. `eval_file` = JavaScript, das vorher die Seite umbaut, z. B. Symbole für alle Knoten im
Spiel ergänzen – Beispiel `cfg/upgrades_tech.js`), `overlays` (Popups: nur die neuen Elemente gegenüber
dem Grundzustand), `live` (`sel` = CSS-Auswahl, `id`, `img` = Bild mit aufnehmen, `pad` = Rand um das
Bild in Punkten, Standard 8, mehr bei Leuchten/Schatten). Liegt ein Live-Element in einem anderen, fehlt
es auf dessen Bild (so lassen sich Rahmen und Symbol getrennt aufnehmen).

`overlays` (Popups: nur die neuen Elemente gegenüber dem Grundzustand; `only_live: true` = nur die
Live-Bilder, z. B. ein Symbol je Held), `live` (`sel` = CSS-Auswahl, `id`, `img` = Bild mit aufnehmen),
`lossy_alpha` (auch Bilder mit Durchsicht verlustbehaftet, für Bildschirme mit vielen großen Symbolen).

`to_game.py` speichert gleiche Bilder nur einmal (z. B. dieselben Knöpfe in jedem Zustand; Hintergründe,
die sich nur in der Kantenglättung unterscheiden, ebenso).

Beispiele: `cfg/home.json` (Abenteuer-Pfad), `cfg/helden.json` (Heldenübersicht, Karten zeichnet das
Spiel), `cfg/held.json` (Held aufleveln: ein Zustand je Held, Fähigkeiten-Fenster, Symbole je Held).

Weitere: `cfg/taeglich.json` (Tägliche Belohnung: Tageskarten je Zustand und ihre Symbole einzeln, `taeglich.js` baut die Zustände). Die Erfolgsmeldung kommt nicht mehr aus einem Mockup, sondern aus `tools/erfolg/erfolg_bauen.py` (Vorlage `Vorlage_Raw/Neue_Erfolgsmeldung/`).

Ein Zustand kann aus einem anderen Mockup kommen: `board` im Zustand (z. B. `Kampfzellen-Leer.dc.html` als
Zustand „leer“ von `cfg/kampfzellen.json`). Die Standardwerte des Mockups (`data-props` am Skript) gibt
`dcrt.js` als `props` weiter.

Fenster im Comic-Stil (Dezember 2026, Spielseite `scripts/ui/screens/comic_window.gd`): `cfg/profil.json`,
`kontoname.json`, `einstellungen.json`, `zuruecksetzen.json`, `energie.json`, `kampfzellen.json`,
`hinweis.json`, `hinweis_lang.json`, `pause.json`, `testkarte.json`. Dazu `truhen_chancen.json` (ein Zustand je Truhe, die Zeilen mit
den Chancen zeichnet das Spiel, `cfg/truhen_chancen.js`). `script` darf auch eine Liste sein (z. B. `["fenster.js",
"truhen_chancen.js"]`). Sie nehmen mit `only` nur den
goldenen Rahmen auf (der Hintergrund bleibt durchsichtig, das Spiel legt das weichgezeichnete Menü darunter).
`cfg/fenster.js` hilft dabei: `m2gFit()` macht den Rahmen so hoch wie sein Inhalt (nach dem Entfernen von
Teilen, die erst mit dem Online-Modus kommen) und markiert ihn mit `data-m2g-frame` (dann `"only":
["[data-m2g-frame]"]`). Schalter und Umschalter kommen aus zwei Zuständen (alles an / alles aus); das Spiel
setzt jeden Knopf einzeln (`ComicWindow.look_like`).

Benötigt Node mit Playwright (Chromium) und Python mit Pillow.
