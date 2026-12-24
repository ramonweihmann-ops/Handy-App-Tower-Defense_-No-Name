# Weltraumschlacht – einheitliche Spielfläche

Die Kometen-Arena unter ../Arena_Komet_v1/ ist die Referenz. Frostkrater und Lavaschmiede wurden perspektivisch angepasst und die Landschaft unten erweitert. Die PNGs sind auf 3072 × 2048 hochskaliert. Beim Aktualisieren beide Karten und JSON-Dateien zusammen ersetzen.

## Gemeinsame Geometrie

Die neuen JSON-Dateien verwenden Pixel in 3072 × 2048, Ursprung links oben, x rechts, y unten. Die Daten von Arena 1 beziehen sich auf 1536 × 1024. Für den Vergleich diese Werte verdoppeln. Im Spiel alle Koordinaten durch die jeweilige bildgroesse normieren. Kamera und Bild gemeinsam skalieren und verschieben.

- heldenstart liegt bei [1534, 874]. Schneeflocke, Hammer und Fugen bleiben begehbar.
- empfohlene_laufgrenze ersetzt empfohlene_laufellipse. Die 128 Punkte als geschlossenes Polygon für den Fußpunkt verwenden. Das letzte Segment zurück zum ersten Punkt ergänzen.
- ringkontur entspricht dem Cyan-Ring der Kometen-Arena. Die gemalten Stein- und Schneekanten können leicht abweichen. Für Kollisionen die gemeinsame Laufgrenze verwenden.
- tore enthält acht mögliche Positionen ab Norden im Uhrzeigersinn. markierung dient der Optik auf der jeweiligen Schwelle. Für identische Laufwege Monster ab ring über eintritt ins Feld bewegen, erst danach die Laufgrenze anwenden. Nur die ausgewählten Tore aktivieren und bei Bedarf einzeln weitere öffnen. Die Portalanimation ist separat.
- Für gleiche Bewegungsgeschwindigkeit dieselbe Weltprojektion wie in Arena 1 verwenden. Bezugsradien bei doppelter Auflösung sind 1264 und 690 Pixel.

In den verkleinerten Prüfbildern zeigt Weiß Start und Referenzring, Grün die Laufgrenze, Magenta die Torschwellen und Gelb die Eintrittspunkte. Koordinaten mit Arena 1 abgeglichen. Der Test mit Figuren im Spiel steht aus.
