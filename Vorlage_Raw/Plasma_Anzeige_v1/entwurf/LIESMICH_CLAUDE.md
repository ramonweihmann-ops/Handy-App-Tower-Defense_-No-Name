# Plasma-Anzeige im Kampf

Die drei freigegebenen PNGs mit transparenten Rändern als getrennte Ebenen verwenden. Die vierte Datei plasma_kombination.png zeigt die freigegebene Montage als statische Vorschau.

| Datei | Pixel | Verwendung |
|---|---|---|
| plasma_batterie.png | 1536 × 1024 | Überarbeitete Batterie links mit fünf schrägen Segmenten |
| plasma_generator.png | 1024 × 1536 | Feststehendes Gehäuse rechts |
| plasma_laufrad.png | 1280 × 1280 | Drehbare Turbine mit neun Schaufeln |
| plasma_kombination.png | 1024 × 1536 | Vergleichsbild für die Ausrichtung |

## Laufrad einsetzen

Alle Angaben beziehen sich auf die linke obere Ecke der vollständigen Generator-PNG. Transparente Ränder beim Import erhalten.

- Laufrad über dem Gehäuse auf 592 × 592 Pixel skalieren. Die linke obere Ecke liegt bei (200, 492).
- Den Drehpunkt in die Mitte des Laufrads setzen. Er liegt im Generator bei (496, 788), im unskalierten Laufrad bei (640, 640).
- Nur das Laufrad drehen. Der Cyan-Ring des Gehäuses bleibt sichtbar. Die statische Vorschau dient ausschließlich zum Abgleich.
- Bei anderer Anzeigegröße alle Maße und Positionen mit der dargestellten Breite der Generator-PNG geteilt durch 1024 multiplizieren.

## Dynamische Elemente

Das Spiel zeichnet das Kabel vom rechten Batteriepol zum linken Generatoranschluss sowie den Blitz zwischen den Cyan-Kugeln. Füllstand und Zahl in der dunkelvioletten Röhre der Batterie ergänzen. Die drei Halteringe beim Füllen sichtbar lassen. Die Grundfarbe der leeren Anzeige ist #141034.
