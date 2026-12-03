# Kartenmotive v5 – freigegebene helle Farbfassung

Stand: 3. Dezember 2026. Diese sieben Symbiose-PNGs ersetzen die ursprüngliche Farbfassung dieses Ordners. Helle, fröhliche Farben mit weicheren Lichtübergängen; Geometrien aus der vom Nutzer bestätigten zweiten Fassung übernommen. Das Meisterabzeichen bleibt unverändert.

## Korrigierte Geometrien

- Brandschrot: sichtbare Austrittsöffnung; der rückseitige Patronenboden samt Zündhütchen ist verdeckt, nur die goldene Seitenmanschette bleibt sichtbar.
- Durchschlag-Salve: die dünne Flugspur führt durch die Mittellöcher der drei Scheiben. Hinter den Scheiben wird sie verdeckt und erscheint im Zwischenraum wieder. Keine darübergelegte breite Laserfläche.

## Dateien und Maße

Alle Motive sind einzelne PNGs mit 512 × 512 Pixeln, RGBA und echtem Alphakanal, mittig mit mindestens etwa 8 Prozent Rand. Die Motivbereiche sind (links, oben, rechts, unten), Endwerte exklusiv.

| Datei | Motiv | Größe | Motivbereich |
|---|---|---|---|
| `sym_kettenexplosion.png` | Kettenexplosion | 512 × 512 | (50, 46, 466, 468) |
| `sym_frostblitz.png` | Frostblitz | 512 × 512 | (55, 48, 460, 464) |
| `sym_brandschrot.png` | Brandschrot | 512 × 512 | (41, 53, 471, 454) |
| `sym_schwerkraftbombe.png` | Schwerkraftbombe | 512 × 512 | (41, 44, 466, 467) |
| `sym_durchschlagsalve.png` | Durchschlag-Salve | 512 × 512 | (72, 68, 465, 436) |
| `sym_reparaturwucht.png` | Reparaturwucht | 512 × 512 | (47, 46, 471, 465) |
| `sym_sternenfeuer.png` | Sternenfeuer | 512 × 512 | (56, 41, 446, 456) |
| `meister_abzeichen.png` | Meisterabzeichen | 512 × 512 | (51, 44, 469, 463) |

## Einbau für Claude

1. Die sieben `sym_*.png` aus diesem Ordner als Grundlage verwenden und mit erhaltenem Alphakanal nach WebP konvertieren, vorzugsweise verlustfrei. Keine schwarze Hintergrundfläche einrechnen.
2. Die bereits vorhandenen sieben gleichnamigen Dateien in `game/ui/karten/` ersetzen: beispielsweise `sym_brandschrot.png` → `game/ui/karten/sym_brandschrot.webp`. Dateinamen und vorhandene Zuordnungen unverändert lassen. Vorhandene Godot-Importdateien und Ressourcen-Referenzen beibehalten, anschließend neu importieren.
3. Anzeige weiterhin 70 × 70 Punkte auf der Karte und 104 × 104 Punkte im Detailfeld, Seitenverhältnis erhalten. Keine zusätzliche Sättigung, Aufhellung oder Leuchtaura anwenden; die feine Mintkante ist bereits im Motiv enthalten.
4. `meister_abzeichen.webp` nicht ersetzen: das freigegebene Abzeichen ist unverändert. Seine kleine Anzeige mit 20 Punkten Breite bleibt bestehen.
5. Nach dem Neuimport alle sieben Zuordnungen und Alpha-Ränder auf echten Karten prüfen. Diese Lieferung aktualisiert die Vorlagen; die WebP-Dateien im Spiel werden durch diesen Commit nicht verändert.

## Prüfung und Vorschauen

Abmessungen, RGBA, Alphakanal und Außenränder aller acht PNGs geprüft. `uebersicht_70px.png` zeigt alle acht bei exakt 70 × 70 Bildpixeln auf hellem und dunklem Grund. `UEBERSICHT_SYMBIOSEN.png` zeigt die sieben neuen Fassungen größer mit Namen. `pruefung_meister_20px.png` bleibt als unveränderte Abzeichen-Prüfung erhalten. Keine Prüfung im laufenden Spiel erfolgt.

Alle Motive wurden einzeln mit der eingebauten Bildgenerierung beziehungsweise Bildbearbeitung erzeugt; kein Ausschneiden aus Sammelbildern und keine weiteren kostenpflichtigen Dienste. Die ältere Anleitung in BILDANWEISUNG.txt dokumentiert den Ursprung; die Ergänzung am Ende beschreibt die freigegebene Farbrevision.
