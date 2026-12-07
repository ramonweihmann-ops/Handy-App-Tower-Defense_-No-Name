# Fliegerhund – Bell-Effekte

## Verbindliche Angriffslogik

Der Hund bellt aus dem Maul. Keine Waffe, kein Laser, keine Kugeln und keine Schüsse aus Rucksack oder Düsen. Ein kreisrunder Schallring bewegt sich auf der Bodenebene zum Ziel und wächst. Ziel und weitere Gegner innerhalb des Wirkungsradius werden getroffen; Schaden und Mehrfachtreffersperre müssen im Spielcode geregelt werden, nicht anhand der sichtbaren Ringpixel.

## Dateien und Abspielung

| Unterordner | Kachel | Raster | Blatt | Bilder |
|---|---|---|---|---|
| fliegerhund_muendung | 128 × 128 | 4 × 2 | 512 × 256 | 8 |
| fliegerhund_ring | 256 × 256 | 4 × 2 | 1024 × 512 | 8 |
| fliegerhund_ring_wut | 256 × 256 | 4 × 2 | 1024 × 512 | 8 |
| fliegerhund_einschlag | 256 × 256 | 4 × 3 | 1024 × 768 | 12 |

Pro Ordner: *_sheet.png, gleichnamige JSON und *_vorschau.gif. Zeilenweise von links oben lesen. 24 Bilder pro Sekunde. Alle Blatt-PNGs: RGBA, sRGB, gerades Alpha. Letzte Kachel vollständig transparent. Sichtbare Konturen mit Objekt-Deckkraft 1 rendern; nur die vorgesehenen Endphasen verblassen.

Mündung: Anker [0, 0.5], Richtung lokal nach rechts (+X). Am Maul-Knoten ausrichten und zur Blickrichtung drehen. Nicht am Rucksack platzieren. Die drei Bögen dürfen einen kleinen Abstand zur Schnauze haben. Laufzeit einmal 8/24 Sekunden.

Ring und Wutring: Anker [0.5, 0.5], Ansicht exakt von oben. Auf eine waagerechte Ebene knapp über der Brücke legen; nicht zur Kamera ausrichten und nicht bereits elliptisch verzerren. Die Perspektivkamera erzeugt die Ellipse. Z-Fighting durch einen kleinen Bodenabstand vermeiden. Gegner müssen davor korrekt sichtbar bleiben. Die Ringtexturen enthalten keine Bodenfläche.

Während des Flugs die nullbasierten Bilder 0–3 wiederholen. Bei Flugende in 4–7 wechseln, danach entfernen. `loop:false` entspricht der einmaligen Gesamtsequenz; `flug_frames` und `ausblend_frames` sind zusätzliche Integrationshinweise und müssen vom Spielcode ausdrücklich ausgewertet werden. Der Wutring ersetzt den normalen Ring im Ausraster; nicht beide übereinander stapeln. Größe und Geschwindigkeit unabhängig von der Kachelauflösung steuern. Die JSON-Werte `groesse_m` sind Startwerte, keine gegen das aktuelle Modell vermessenen Einheiten.

Treffer: 12 Bilder einmal am Gegner abspielen, mittig ausrichten. Freie Mitte erhält den Blick auf den Gegner. Keine zusätzliche deckende Scheibe hinterlegen. Bei mehreren Gegnern Treffer sparsam auslösen, damit die Spielfläche lesbar bleibt.

## Transparenz und Texturimport

Normale Alpha-Mischung verwenden, keine additive Mischung und keine schwarze Vorverrechnung. Transparente Restpixel mit Alpha bis 3 wurden entfernt; die erzeugten Farbflächen wurden nicht neu gezeichnet. UVs exakt auf Kacheln begrenzen, Atlas-Bleeding vermeiden und keine ungeprüften Mipmaps über Kachelgrenzen verwenden. Im Zielrenderer prüfen, ob er beim Import intern vormultipliziert; nicht doppelt vormultiplizieren.

## Vorschauen und Grenzen der Prüfung

UEBERSICHT.png zeigt die vier Effektarten. KAMPFVORSCHAU_ice_world.gif und KAMPFVORSCHAU_space_dock.gif zeigen jeweils normales Bellen und anschließend Ausraster auf den echten Brückenbildern, 390 × 844 Pixel. Diese sind ausdrücklich montierte Sichtprüfungen, keine Aufnahme aus dem Spiel. Der Hund ist eine generierte Rückenansicht; die Gegner sind vorhandene Modell-Vorschaubilder. Das fertige Fliegerhund-Modell und seine Maulposition wurden nicht im Spiel geprüft.

GIFs wiederholen zur Betrachtung; die Spiel-JSONs tun das nicht automatisch. GIF-Zeiten sind in 10-ms-Schritten gespeichert (40/40/50 ms), deshalb nur angenähert 24 fps. PNG und JSON sind die maßgeblichen Laufzeitdaten.

Auf beiden Böden sind die creme-roten Konturen sichtbar, die Gegner bleiben in den Ringmitten erkennbar. Maße, transparente Mitte und leere Endkacheln sind in PRUEFUNG.json dokumentiert. Vor Veröffentlichung im Spiel noch Maul-Knoten, Bodenhöhe, Ringwachstum, Trefferzahl und Materialeinstellungen kontrollieren. Diese Lieferung enthält keine Änderung an der Spielmechanik.
