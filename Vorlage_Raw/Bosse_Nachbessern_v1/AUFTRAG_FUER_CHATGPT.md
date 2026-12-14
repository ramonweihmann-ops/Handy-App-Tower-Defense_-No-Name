# Fünf Bosse neu entwerfen und mit Meshy bauen – Auftrag für ChatGPT (Stand 14.12.2026)

Wunsch des Nutzers vom 14.12.2026 (Seite „Bosse im Überblick“): diese fünf Bosse mit Meshy nachbessern, vorher
von ChatGPT neu entwerfen lassen.

| Nr. | ID | Boss | Welt(en) | Heute gebaut mit |
|---|---|---|---|---|
| 05 | `gift_kroete` | Giftkröte | 5 Giftsumpf | Aufsatz auf die Schleimmutter |
| 06 | `kristall_kaefer` | Kristallkäfer | 6 Kristallhöhlen | Aufsatz auf den Koloss |
| 16 | `donner_riese` | Donnerriese | 18 Blitzfront | Aufsatz auf den Koloss |
| 22 | `pilz_riese` | Pilzriese | 24 Sporennebel | eigenes Blender-Skript |
| 25 | `schlund_waechter` | Schlundwächter | 29–30 Schwarzes Loch | eigenes Blender-Skript |

Die heutigen Modelle (von vorn und schräg) liegen in `Vorlage_Raw/Bosse_Nachbessern_v1/bisher/`, dazu zwei
gelungene Meshy-Bosse als Stilvorbild: `stil_urwaldriese_*.png` und `stil_tiefseekrake_*.png`.

- **Teil A – neue Entwürfe:** kostenlos (Bildgenerierung von ChatGPT). Zuerst nur Teil A.
- **Teil B – Meshy:** erst, wenn der Nutzer die Entwürfe freigegeben **und** die Credits freigegeben hat
  (Schätzung: 5 Erzeugungen zu je etwa 30 Credits, zusammen etwa 150 Credits).

---

## Teil A: Text für ChatGPT

Bitte für mein Handyspiel (Tower Defense, kindgerechter Comic-Stil) fünf Bosse neu entwerfen, als Bildvorlagen
für 3D-Modelle. Alles liegt auf GitHub: Repository `Handy-App-Tower-Defense_-No-Name`, Branch
`claude/amazing-hypatia-yl59v4`, Ordner `Vorlage_Raw/Bosse_Nachbessern_v1/bisher/`.

- `<id>_vorn.png` und `<id>_schraeg.png`: so sehen die fünf Bosse heute im Spiel aus. Idee, Farben und Thema
  bleiben, aber die Figuren sollen deutlich hochwertiger, ausdrucksstärker und „bossiger“ werden.
- `stil_urwaldriese_*.png` und `stil_tiefseekrake_*.png`: so soll das Ergebnis wirken. Weiche, runde Comic-Formen,
  große ausdrucksstarke Augen, kräftige Farben, klare Silhouette, wenige große Details statt vieler kleiner.

### Die fünf Bosse

1. **`gift_kroete` – Giftkröte (Giftsumpf).** Riesige, fette Sumpfkröte, giftgrün mit lila Flecken und Warzen,
   gelbe Augen mit schweren Lidern, breites fieses Grinsen. Neu: blubbernde Giftblasen und Pilze auf dem Rücken,
   kleine Krone oder Seerosenblatt als Hut, Giftsäcke an den Backen. Sitzt geduckt auf **vier Beinen**
   (kräftige Hinterbeine, kurze Vorderbeine), Schwimmhäute an den Füßen.
2. **`kristall_kaefer` – Kristallkäfer (Kristallhöhlen).** Großer Käfer mit dunkel-lila Panzer, aus dem rosa und
   türkise Kristalle wachsen, leuchtende Adern im Panzer. Neu: mächtige Kristall-Kiefer vorn, deutlich
   erkennbares Gesicht mit großen Augen, Kristalle als Krone auf dem Rücken. **Genau sechs Beine**, drei je Seite,
   gut voneinander getrennt.
3. **`donner_riese` – Donnerriese (Blitzfront).** Muskulöser Riese, Haut blau mit hellen Blitz-Adern, Kopf und
   Schultern stecken in einer dunklen Gewitterwolke, aus der kleine gelbe Blitze zucken. Neu: ein echtes Gesicht
   (wütende leuchtende Augen, Bart aus Wolken), Armschienen und Gürtel aus dunklem Metall mit gelbem Blitzzeichen.
   **Zweibeiner**, zwei Arme, zwei Beine.
4. **`pilz_riese` – Pilzriese (Sporennebel).** Wandelnder Riesenpilz: breiter beiger Hut mit orangen Lamellen und
   Flecken, Körper ein dicker brauner Stiel mit Gesicht (breites Maul mit Zähnen). Neu: kleinere Pilze wachsen auf
   Schultern und Armen, schwebende Sporen am Hutrand, mehr Ausdruck im Gesicht. **Zweibeiner**, zwei Arme, zwei
   Beine.
5. **`schlund_waechter` – Schlundwächter (Schwarzes Loch).** Gepanzerter Koloss in lila Sternen-Rüstung mit
   türkisen Leuchtstreifen und goldenen Kanten, in der Brust ein wirbelndes Schwarzes Loch mit goldenem Ring.
   Neu: Helm mit leuchtendem Visier und kleinen Hörnern, Sternenmuster auf den Platten, Schulterplatten mit
   schwebenden Gesteinsbrocken. **Zweibeiner**, zwei Arme, zwei Beine.

### Je Boss drei Bilder

- `<id>_vorn.png` – von vorn (wird später die Eingabe für Meshy)
- `<id>_links.png` – von der linken Seite
- `<id>_hinten.png` – von hinten (im Spiel sieht man Bosse oft schräg von hinten)

### Regeln für alle Bilder

- **Eine Figur je Bild, ganzer Körper, schlichter heller Hintergrund**, keine Schrift, kein Boden, keine Schatten
  am Boden, keine Effekte, die frei in der Luft schweben (Sporen und Blitze nur direkt am Körper).
- Gleiche Figur, gleiche Farben und gleiche Proportionen in allen drei Ansichten.
- **Zweibeiner in A-Pose:** Arme etwa 40 Grad vom Körper abgespreizt, Ellbogen gestreckt, Beine gerade und
  hüftbreit, klare Lücken zwischen Armen und Körper und zwischen den Beinen. **Hände leer**, keine Waffe.
- **Kröte und Käfer:** natürliche Stehhaltung, alle Beine gut sichtbar und voneinander getrennt, Maul geschlossen.
- Keine dünnen, frei abstehenden Teile (lange Antennen, Fäden, Ketten), die beim 3D-Bau abbrechen.

### Ablage

Bitte die 15 Bilder in `Vorlage_Raw/Bosse_Nachbessern_v1/entwurf/` hochladen (Dateinamen wie oben). Danach zeigt
Claude dem Nutzer alle Entwürfe zur Freigabe. **Teil B erst nach dieser Freigabe.**

---

## Teil B: Meshy (erst nach Freigabe der Entwürfe und der Credits)

Bitte aus den freigegebenen Vorlagen in `Vorlage_Raw/Bosse_Nachbessern_v1/entwurf/` bei Meshy je ein 3D-Modell
erzeugen.

**Kostenrahmen: höchstens 5 Erzeugungen, etwa 150 Meshy-Credits, nur mit Freigabe des Nutzers.** Wenn Rigging
oder Bewegungen extra kosten, vorher melden und nicht ungefragt buchen. Je Boss nur ein Versuch; wenn er
misslingt, melden statt sofort neu erzeugen.

| ID | Körperbau | Meshy-Rigging |
|---|---|---|
| `gift_kroete` | Kröte auf vier Beinen | **nicht nötig** (Claude baut Skelett und Bewegungen) |
| `kristall_kaefer` | Käfer, genau sechs Beine | **nicht nötig** (Claude baut Skelett und Bewegungen) |
| `donner_riese` | Zweibeiner | humanoides Rigging mit `Walking` und `Attack` |
| `pilz_riese` | Zweibeiner | humanoides Rigging mit `Walking` und `Attack` |
| `schlund_waechter` | Zweibeiner | humanoides Rigging mit `Walking` und `Attack` |

### Erzeugung

- Meshy Bild-zu-3D wie bisher, wenn möglich mit allen drei Ansichten (vorn, links, hinten), sonst nur `_vorn.png`
- Smart Topology, Ziel 10.000 Polygone, Texturen an, Posekorrektur aus, privat
- Claude verkleinert danach selbst auf das Handy-Maß (Boss höchstens 14.000 Dreiecke, Textur 1024)

### Vor dem Hochladen prüfen

- Jedes Modell von vorn, von der Seite und von oben rendern und die Gliedmaßen zählen.
- **Kristallkäfer:** genau sechs Beine (Meshy hat früher bei einem Käfer acht erzeugt; die Draufsicht ist die
  wichtigste Kontrolle).
- **Giftkröte:** genau vier Beine.
- **Zweibeiner:** zwei Arme, zwei Beine, Hände nicht mit dem Körper verschmolzen; nach dem Rigging prüfen, ob
  Laufen und Angriff die Arme sauber bewegen.
- Nur hochladen, wenn es zur Vorlage passt. Kleine Netzspitzen nur melden, Claude entfernt sie.

### Ablage

`Vorlage_Raw/Monster_Roh/Modelltests_v7/` mit je Boss:

- `<id>_vorlage.png` (die tatsächliche Meshy-Eingabe)
- `<id>_statisch_roh.glb` (unverändert)
- bei den Zweibeinern zusätzlich `<id>_rig_roh.glb` mit den mitgelieferten Bewegungen
- `<id>_vorschau_vorn.png`, `<id>_vorschau_seite.png`, `<id>_vorschau_oben.png`
- eine kurze `LIESMICH_CLAUDE.md`: verbrauchte Credits, Einstellungen, Dreiecke, Bewegungsnamen, gezählte
  Gliedmaßen, Auffälligkeiten

## Danach (Claude)

Claude baut je Boss Skelett und Bewegungen nach (`Walk`, `Attack`), verkleinert auf das Budget, rendert Prüfbilder
(Laufen, Angriff, Größe neben den Helden) und zeigt sie dem Nutzer neben den heutigen Bossen. Erst nach Freigabe
ersetzt ein neues Modell den bisherigen Boss im Spiel (`game/models/enemies_v2/bosse/<id>.glb`), dazu werden die
Boss-Bilder im Portal neu erzeugt (`tools/boss_portraits.py`).
