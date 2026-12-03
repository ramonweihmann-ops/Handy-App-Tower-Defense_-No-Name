# Überleben – Währung und Werkstatt

Sieben einzeln erzeugte Motive, jeweils 512 × 512 Pixel, PNG RGBA mit echtem Alphakanal und sRGB-Profil. Motiv mittig, proportional skaliert auf maximal 430 × 430 Pixel; mindestens ca. 8 Prozent freier Rand. Keine Motive aus Sammelbildern ausgeschnitten. Erzeugt mit der eingebauten Bildgenerierung; Größenanpassung und Vergleichsübersicht anschließend zusammengestellt.

## Motivbereiche

Koordinaten: (links, oben, rechts, unten), rechts/unten exklusiv. Transparenter Außenrand und Alphakanal für alle sieben geprüft.

| Datei | Motivbereich in Pixeln |
|---|---|
| `sternensplitter.png` | (41, 81, 453, 471) |
| `werkstatt_schild.png` | (53, 69, 445, 451) |
| `werkstatt_plasma.png` | (77, 41, 438, 449) |
| `werkstatt_karten.png` | (41, 45, 453, 468) |
| `werkstatt_atem.png` | (70, 49, 452, 463) |
| `werkstatt_startkarte.png` | (43, 58, 441, 444) |
| `werkstatt_bossjaeger.png` | (56, 54, 457, 471) |

## Motive und Einbau

- sternensplitter.png: eisblauer, vollständiger symmetrischer vierzackiger Kristallstern ohne Bruchkante, warmem Goldkern und zwei Funken; ohne Plus. Als Währung ab 20 Punkten einsetzen.
- werkstatt_schild.png: blaues Schild mit vorgesetzter gläserner Panzerplatte.
- werkstatt_plasma.png: voller grüner Plasmatank mit Blitz und kleinem Lichtbogen oben.
- werkstatt_karten.png: drei violette Karten und Stoppuhr mit Vorwärtspfeil.
- werkstatt_atem.png: rotes Herz, Goldring und grüner Rückkehrpfeil.
- werkstatt_startkarte.png: goldene Karte mit kurzem Aufwärtsschweif.
- werkstatt_bossjaeger.png: abstrakte gehörnte Boss-Silhouette mit rotem Zielkreuz.

Alle sechs Verbesserungen enthalten ein helles Plus oben rechts und ein kleines cyan-goldenes Währungszeichen. Werkstatt-Symbole ab 40 Punkten anzeigen. Seitenverhältnis und vorhandenen Rand erhalten; bei WebP-Konvertierung Alphakanal bewahren, bevorzugt verlustfrei. Keine schwarze Hintergrundfläche und keine zusätzliche Leuchtaura einrechnen.

## Größenprüfung und Auffälligkeiten

uebersicht_klein.png zeigt alle sieben nebeneinander auf #1b1548. Währung sowie bestehende gems.webp und stars.webp jeweils bei exakt 128, 48 und 20 Pixeln; Werkstatt jeweils bei 128 und 40 Pixeln. Bei 100 Prozent betrachten. Die bestehenden Vergleichssymbole sind nur in der Übersicht enthalten und werden nicht ersetzt.

Bei 20 Pixeln dominiert beim Sternensplitter die cyanfarbene Sternsilhouette; kleine Funken und innere Facetten treten zurück. Die cyan-goldenen Werkstattzeichen sind vereinfachte motivbezogene Darstellungen des Splitters, keine pixelgleichen Kopien der Währung. Plus und Emblem variieren etwas in Größe; die Hauptmotive bleiben bewusst dominant. Die Panzerplatte ist illustrativ gläsern, der Hintergrund tatsächlich transparent. Keine Prüfung im laufenden Spiel erfolgt.

Die verwendeten Bildprompts stehen in BILDANWEISUNG.txt. Bestehende Spielgrafiken und Zuordnungen wurden nicht verändert.

## Freigegebene Korrektur vom 3. Dezember 2026

Ersetzt: sternensplitter.png, werkstatt_schild.png und werkstatt_karten.png. Die Währung ist jetzt ein ganzer vierzackiger Kristallstern; der Dateiname bleibt unverändert. Das Schildemblem steht gerade und mittig, das Kartenemblem verwendet dieselbe klare Sternform. Die vier anderen Werkstattmotive bleiben unverändert. Die Übersicht wurde neu erstellt.

Einbau: Die drei korrigierten PNGs unter gleichen Basisnamen nach game/ui/ueberleben/ als verlustfreie WebP-Dateien mit Alphakanal übernehmen. Vorhandene Größen, Zuordnungen und Import-Einstellungen beibehalten. Diese Lieferung aktualisiert nur Vorlagen, nicht die bereits eingebauten WebP-Dateien.
