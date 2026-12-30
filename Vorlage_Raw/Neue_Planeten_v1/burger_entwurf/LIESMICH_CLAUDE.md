# Burgerplanet – Entwurfsbilder (ChatGPT)

Gültig ist Fassung 2 in diesem Ordner, Fassung 1 liegt in fassung_1/. Das Symbol stammt aus Fassung 1. Freigabe des Nutzers steht noch aus.

# Burgerplanet

burger_planet.png ist das Spielfeld in 780 × 1688 Pixeln, RGB mit 8 Bit je Kanal. Nur pruefung_schablone.png enthält die überlagerte Vorlage B mit 32 % Deckkraft.

## Messung

Koordinaten ab links oben. Die rechte Kante bezeichnet die Grenze nach dem letzten Fahrbahnpixel.

| Ecke | Soll | Gemessen |
|---|---|---|
| oben links | (280,294) | (280,295) |
| oben rechts | (500,294) | (499,295) |
| unten links | (64,1158) | (64,1157) |
| unten rechts | (716,1158) | (716,1157) |

Die helle Horizontlinie liegt bei y = 294. Ab y = 295 ist die Fahrbahn farblich trennbar. Die Krusten enden nach Zeile 1157, die Abschlussfuge liegt bei 1158. Ab y = 1169 ist die Plattform frei. Ihre beiden Fugen liegen bei y = 1359 und 1549.

Für jede Zeile von 295 bis 1157 wurden die innersten goldenen Randpixel links und rechts ermittelt (Rot > 155 und Rot minus Blau > 95, links x < 330, rechts x > 450). Die größte horizontale Abweichung von den Geraden der Schablone beträgt 1,5 Pixel. Beide Seiten liegen innerhalb der Toleranz von 6 Pixeln.

## Bearbeitung

A als einzige Bildvorlage im eingebauten Bildwerkzeug bearbeitet. C, D, E und F dienten dem visuellen Vergleich. Sechs Laternenpaare, sechs Eisenplatten, matter Mittelglanz, zwei Plattformfugen und pfirsichfarbener Himmel. Die untersten Laternenfüße sitzen rund 30 Pixel vor dem Abschluss auf der Kruste. Kleine Detailabweichungen in der Kulisse sind durch die generative Bearbeitung möglich.

ImageMagick skalierte die Ausgabe von 853 × 1844 auf 780 × 1690 und schnitt unten zwei Pixel ab. Keine programmatische Malerei. Die Überlagerung mit B wurde ausschließlich zur Prüfung erstellt.

## Bildprompt im Wortlaut

Precisely retouch this existing Burgerplanet game background in place. Preserve full tall 780x1688 framing, camera and EXACT silhouette and position of bridge. Keep all surrounding food landscape, onion, clouds and glowing cheese and sesame bread rails identical. Soften pink sky towards peach. Replace hanging lamps with exactly SIX symmetric pairs of compact upright golden lanterns on stubby thick wooden pegs centered on top of each bread rail, no side arms or overhang. Six lights per side from tiny at horizon to largest at bottom, bases at y=304,407,538,698,900,1156 including the very ends of the rails. Keep lane completely clear. Lane starts x280 to500 at y294 and ends x64 to716 at y1158, straight edges unchanged. Change road to SIX broad matte warm brownish charcoal iron panels slightly lighter with a broad soft satin reflection down center and only five thin recessed horizontal joints at y380,485,610,760,940. Preserve rail termination and horizontal threshold at 68.6% height. Entire bottom 31% remains empty full width matching smooth dark warm iron platform, soft central sheen fading darker downwards, add exactly TWO fine visible horizontal seams across entire width at 81% and 92% of total image height. No UI, characters, faces, text, logos, buttons or wall.
