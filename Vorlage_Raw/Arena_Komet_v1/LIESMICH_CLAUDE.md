# Kometen-Arena für Claude

Die freigegebene Karte mit acht orangefarbenen Dreiecken ist arena_komet.png (1536 × 1024). Alternativ ist arena_komet_3072x2048.png eine zweifach vergrößerte Kopie ohne zusätzliche Bilddetails. Nur eine der beiden ins Spiel laden.

## Einbau

arena_komet.json verwendet Pixel im Originalbild, Ursprung oben links, x nach rechts und y nach unten. Beim großen Bild beide Koordinaten verdoppeln. Für die Anzeige Karte und Punkte gemeinsam proportional skalieren und denselben Kameraversatz anwenden. Im Hochformat bei Bedarf die Kamera mitführen.

- heldenstart [767, 437] liegt mittig im Kometenfeld. Emblem und Plattenfugen sind begehbar.
- tore folgt dem Uhrzeigersinn ab Norden. Monster von markierung über ring bis eintritt führen und dann den Helden verfolgen. Erst nach dem Eintritt die Laufgrenze anwenden.
- ringkontur zeichnet den Cyan-Ring mit 128 Punkten nach. Beide Punktlisten vom letzten zum ersten Punkt schließen.
- empfohlene_laufgrenze ist ein Vorschlag für den Fußpunkt, um 4,5 Prozent der Bezugsradien nach innen versetzt. Je nach Figurengröße im Spiel prüfen und anpassen.
- Für gleichmäßiges Tempo in der Bodenebene näherungsweise u = (x − 767) / 632 und v = (y − 437) / 345 verwenden. Für die Grenze die gemessene Kontur nutzen.

pruefbild.png dient nur zur Kontrolle. Weiß zeigt Ring und Heldenstart, Grün die Laufgrenze, Gelb die acht Wege mit Eintrittspunkten. Die Werte wurden am Bild geprüft. Ein Spieltest steht aus.
