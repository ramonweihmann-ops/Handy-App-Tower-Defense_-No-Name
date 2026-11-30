# Fähigkeiten-Logos der Fee, Fassung 2 (30.11.2026)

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

Fassung 2 (Wunsch vom 30.11.: mehr Details wie bei den anderen Logos): drei Tonstufen je Fläche mit weichen Schatten,
Glanzlichter als Fleck und Punkt, rosa Gegenlicht am Schattenrand, Blattadern, facettierte Goldfunken, zweifarbige
Schweife mit Glanzstrich, Wirbeltrichter mit gedrehten Bändern und dunklem Inneren, Schleim mit Lidern, Brauen, Wangen
und Goldstaub am Körper, Blüten mit Falten, Staubgefäßen und gewölbtem Stein. Kein Leuchten nach außen.
Gezeichnet bleibt gezeichnet: Ganz so malerisch wie die von ChatGPT erzeugten Motive sind sie nicht.

Einbau: auf 320 × 320 verkleinern und als `game/ui/karten/<Name>.webp` ablegen, sobald die Fee im Spiel ist.
Noch nicht im Spiel.
