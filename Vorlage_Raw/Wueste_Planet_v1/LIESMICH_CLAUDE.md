# Wüste – Brücke und Plattform mit korrigierter Perspektive

## Dateien für das Spiel

- `desert_dunes.png`: Schlachtfeld, genau **780 × 1688 Pixel**, RGB ohne Transparenz, sRGB-Profil.
- `icon_desert_dunes.png`: Planetensymbol, **512 × 512 Pixel**, RGBA mit echter Transparenz.
- `PRUEFUNG_SCHABLONE.png`: Kontrollbild mit magentafarbenen Sollkanten, gelber Mittelachse und cyanfarbener Plattformgrenze; nicht ins Spiel übernehmen.
- `ECKEN_PRUEFUNG.png`: vergrößerte Eckenausschnitte; Fadenkreuze markieren Sollpunkte.
- `MASS_PRUEFUNG.json`: Messwerte und Messverfahren.

## Geometrie und gemessene Abweichungen

Koordinaten beziehen sich auf das fertige Bild, Ursprung oben links. Gemeint ist die **freie Fahrbahn**, nicht die Außenkante des Geländers.

| Ecke | Soll | Gemessene Rasterkante | Abweichung |
|---|---|---|---|
| Oben links | (280, 294) | (282, 294) | 2 Pixel |
| Oben rechts | (500, 294) | (500, 294) | 0 Pixel |
| Unten links | (64, 1158) | (60, 1158) | 4 Pixel |
| Unten rechts | (716, 1158) | (717, 1158) | 1 Pixel |

Die vier mathematischen Anker der Perspektivtransformation liegen exakt auf den Sollpunkten. Die Tabelle nennt dagegen die aus dem fertigen Raster abgelesenen Kanten: lokale RGB-Kontrastmessung an y=296 und y=1154, anschließend um 2 beziehungsweise 4 Pixel entlang der Kantensteigung bis zur Abschlusszeile extrapoliert. Die Abschlusszeilen y=294 und y=1158 sind die kontrollierten Montagegrenzen. Messunsicherheit durch weiche Steinkanten und Schatten etwa 2 Pixel; keine behauptete Subpixelgenauigkeit. Größte gemessene Eckabweichung: **4 Pixel**, innerhalb der geforderten etwa ±6 Pixel.

Zusätzlich wurden die Seitenkanten bei y=300, 400, 600, 800, 1000 und 1140 kontrolliert. Die dort gefundenen Kontrastkanten lagen höchstens 3 Pixel neben der geraden Sollkante. Kleine Unregelmäßigkeiten der gemalten Steinränder sind Materialdetails, kein Knick der Fahrbahn.

Die Mittelachse liegt bei x=390. Die Brücke endet bei y=1158; der schmale Anschlussbereich danach ist bereits eben. Ab y=1169 ist die Plattform durchgehend flach. Der untere Bereich bleibt ohne Figuren, Anzeigen, Querwand oder aufgesetzten Rahmen.

## Ausführung und Sichtprüfung

Der Nutzer hat die rechnerische Perspektivkorrektur ausdrücklich erlaubt. Brücke und Plattform wurden separat mit Vier-Punkt-Abbildungen korrigiert. Die Kulisse wurde nicht perspektivisch verzogen, sondern proportional skaliert. Für Stellen, die beim Versetzen der Geländer frei wurden, wurde mit der eingebauten Bildbearbeitung eine passende Hintergrundplatte aus dem vorhandenen Wüstenentwurf erstellt. Die Kulisse ist daher keine pixelidentische Kopie, ihre Formen und Perspektive wurden aber nicht rechnerisch verformt.

Die vorderen Pfeiler wurden separat proportional skaliert und aufrecht eingesetzt; sie werden seitlich vom Bildrand angeschnitten. Geländer bleiben an der geraden Brückenkante. Nur die Freistellkontur erhielt eine schmale Kantenglättung, keine flächige Weichzeichnung. Das Gesamtbild und die Ecken wurden nach der Montage angesehen. Der Anschluss an die Plattform wurde von einer zunächst doppelten Fuge bereinigt; eine natürliche Materialfuge bleibt sichtbar. Keine sichtbaren offenen Lücken in der Montage bei der abschließenden Sichtprüfung.

## Einbau

Das Hintergrundbild in der bestehenden 780 × 1688-Abbildung verwenden. Nicht zusätzlich perspektivisch verzerren oder unabhängig in Breite und Höhe strecken. Helden, Gegner, Schutzmauer und Bedienoberfläche weiterhin vom Spiel darüberlegen. Die Bilddatei enthält keine dieser Spielelemente.

Der freigegebene Wüstenentwurf wurde gestalterisch beibehalten. Die beiden Sonnen und der Mond reichen in den oberen Bereich hinein und können von der Kopfleiste teilweise verdeckt werden. Ein tatsächlicher Test mit laufendem Spiel und dessen Anzeigen steht noch aus. Die Messung belegt die Bildgeometrie, nicht eine bereits erfolgte Integration.

## Vorlagen

Geometrie: `Vorlage_Raw/Karten_v3/space_dock.png` und `Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png`. Einordnung: `kampf_im_spiel.png`, `Vorlage_Raw/Wueste_Referenz/aehnliche_planeten.png` sowie die zwei Ansichtenblätter in `Vorlage_Raw/Wuestenbosse_Referenz_v1/`. Ausschließlich eingebaute Bildgenerierung und lokale Bildverarbeitung, keine zusätzlichen kostenpflichtigen Bilddienste.
