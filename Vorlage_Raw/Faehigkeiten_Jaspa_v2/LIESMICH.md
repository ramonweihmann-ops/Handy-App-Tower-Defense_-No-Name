# Jaspa – zwei neue Kartenmotive, jeweils zwei Varianten

Geliefert: crossbow_ult_a.png, crossbow_ult_b.png, sym_sternenwirbel_a.png, sym_sternenwirbel_b.png. Alle 512 × 512 Pixel, RGBA, eingebettetes sRGB, transparenter Hintergrund und mindestens 41 Pixel Rand. PRUEFUNG.json dokumentiert Maße und Motivbereiche. VARIANTEN.png zeigt die vier Fassungen groß und mit 56 Pixeln.

## Unterschiede und Auswahl
- Prachtstück A: acht kleine Splitter gleichmäßig um einen großen vierzackigen Stern, kleine runde Goldfassung. Sehr symmetrisch; bei den axialen Splittern sind die kurzen Flugspuren weniger deutlich.
- Prachtstück B: acht kleine Splitter paarweise in den diagonalen Freiräumen, klarere Flugspuren und breitere runde Goldfassung. Zwei goldene Funkelsterne. Die kleinen Splitter besitzen zugunsten der Lesbarkeit keine goldenen Mitten.
- Sternenwirbel A: nahezu kreisrunde cyanfarbene Umlaufbahn, großer Stern oben rechts, kleiner zentraler lila Strudel.
- Sternenwirbel B: schräge elliptische Umlaufbahn, großer Stern unten rechts und kleinerer Strudel links oben. Die räumliche Gewichtung hebt den Stern stärker hervor.

## Verbindliche Freigabe vom 07.12.2026

Der Nutzer hat anhand der beiden Bilder ausdrücklich beide B-Varianten ausgewählt. Claude soll ausschließlich diese freigegebenen Dateien verwenden:

- `crossbow_ult.png` = `crossbow_ult_b.png`: Prachtstück mit acht paarweise ausfliegenden Splittern und runder Goldfassung.
- `sym_sternenwirbel.png` = `sym_sternenwirbel_b.png`: großer Stern unten rechts, schräge cyanfarbene Umlaufbahn, kleiner lila Strudel links oben.

Die A-Dateien sind nur archivierte Alternativen und dürfen nicht eingebaut werden. Die Dateien unter den exakten Spielnamen sind bytegleich mit den ausgewählten B-Dateien.

Für den Einbau die bisherigen Ressourcen `game/ui/karten/crossbow_ult.webp` und `game/ui/karten/sym_sternenwirbel.webp` aus diesen PNGs ersetzen beziehungsweise neu exportieren. Transparenz und sRGB erhalten, vorzugsweise verlustfreies WebP; keine Hintergrundfarbe einbacken. Importcache erneuern und Darstellung mit 56 Pixeln sowie im Detailfeld prüfen. Keine Fähigkeitskennungen oder Spielmechanik ändern. Die sechs anderen Jaspa-Logos bleiben unverändert. Diese Lieferung bestätigt die Auswahl; Spielressourcen wurden hier noch nicht ersetzt.

Die sechs bestehenden Jaspa-Logos in v1 bleiben unverändert. Die v2-Dateien ersetzen nur Prachtstück und Sternenwirbel. Konturen, Facetten, Farbwelt und mintgrüne Symbiosekennzeichnung orientieren sich an v1; kleine Unterschiede bei Kurven und Glanz entstehen durch die neue Bildgenerierung. Keine Menschen, Schrift oder Kartenrahmen. Nur eingebaute Bildgenerierung, technische Größenanpassung und Transparenzprüfung lokal.
