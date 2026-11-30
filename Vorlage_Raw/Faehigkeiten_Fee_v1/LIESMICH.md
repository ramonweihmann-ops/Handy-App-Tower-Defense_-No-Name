# Fähigkeiten-Logos der Fee, Fassung 1 (30.11.2026)

Vier Motive für die Fee, dieses Mal von Claude selbst entworfen (Wunsch vom 30.11.), nach den Fähigkeiten aus dem
Mockup „Heldenaufstellung“ und im Stil der vorhandenen Motive (`game/ui/karten`, `Faehigkeiten_Nerd_Biker_v1`):
dunkellila Umriss, satte Farben, weiche Volumen, Glanzlicht links oben, wenige große Formen. Kosten: keine.

- `petal_special.png` – Blütenregen: fünf Blätter fächern auf, Gold- und Lilaschwünge dahinter.
- `petal_ult.png` – Blütensturm: Wirbeltrichter aus Lavendelbändern mit Blättern, Goldstaub am Fuß.
- `petal_skill1.png` – Goldstaub: müder Schleim in einer goldenen Staubwolke, ein Blatt liegt davor.
- `petal_skill2.png` – Doppelblüte: zwei Fünf-Blatt-Blüten mit goldener Mitte und Goldstern.

Je 512 × 512, PNG mit echter Transparenz, Rand mindestens rund 8 Prozent (Messwerte in `DATEIPRUEFUNG.json`).
Die Motive sind gezeichnet, nicht generiert: `logos_bauen.py` schreibt die SVG-Dateien (liegen daneben), daraus sind
die PNGs gerendert. Änderungen (Farbe, Form, Anordnung) gehen also gezielt und verlustfrei.
`uebersicht_56px.png`: alle vier in Kartengröße auf #28203F über vier vorhandenen Motiven.

Unterschied zu den bisherigen Motiven: Die Flächen sind glatter und weniger gemalt als bei den von ChatGPT
erzeugten Bildern. In Kartengröße fällt das kaum auf, groß im Fähigkeiten-Fenster sieht man es.

Einbau: auf 320 × 320 verkleinern und als `game/ui/karten/<Name>.webp` ablegen, sobald die Fee im Spiel ist.
Noch nicht im Spiel.
