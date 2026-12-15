# Drei Bosse aufwerten: Zombie-Koloss, Kristallriese, Wolkeneule – Auftrag für ChatGPT, danach Meshy (15.12.2026)

Wunsch des Nutzers vom 15.12.2026: „Kristallriese, Wolkeneule, Zombie-Koloss will ich nochmal überarbeiten, genau wie
bei Königin und Zauberin. Die bestehenden Models sind nicht schlecht, aber ich will sie etwas aufregender und
spannender mit mehr Details. Sie sollen aber weiter an das bestehende Design gebunden sein und nicht komplett neu
erfunden werden.“

| ID | Name | Welt | Level | Körperbau |
|---|---|---|---|---|
| `zombie_koloss` | Zombie-Koloss | 2 Zombie-Kolonie | 6–10 | Zweibeiner |
| `kristall_riese` | Kristallriese | 10 Herz des Wurmlochs | 46–50 | Zweibeiner (Affe/Yeti) |
| `wolken_eule` | Wolkeneule | 22 Goldene Türme | 106–110 | runde Eule mit Flügeln und Krallenfüßen |

Bilder in `Vorlage_Raw/Monster_Neu_v2/bisher/` (die Prompts verlinken sie direkt):

- `<id>_vorn.png`, `<id>_schraeg.png` – so sieht der Boss heute aus: **das ist die Vorlage, eng daran halten**
- `<id>_welt.png` – die Welt des Bosses mit seinen Monstern (alle bleiben)
- `stil_bosse_neu.png` – acht Bosse aus der letzten Runde: so viel Detail und Wirkung sollen die drei bekommen

## Ablauf und Kosten

- **A1 – zwei Entwürfe je Boss** (von vorn), ChatGPT, kostenlos. Der Nutzer wählt je Boss einen.
- **A2 – drei Ansichten** (vorn, links, hinten) des gewählten Entwurfs, ChatGPT, kostenlos.
- **B – Meshy macht Claude** über die Meshy-Schnittstelle: Mehrfachbild zu 3D, ohne Remesh (sonst entstehen Beulen
  wie bei der Zauberin). Schätzung: etwa 30 Credits je Boss, dazu das Meshy-Rigging für die zwei Zweibeiner,
  zusammen **etwa 100–120 Credits** (Stand heute 731).
- **Danach Claude:** Säubern, Skelett und Bewegungen, Verkleinern auf 14.000 Dreiecke, Prüfbilder alt gegen neu,
  Einbau erst nach Freigabe.

Ablage der Entwürfe: `Vorlage_Raw/Monster_Neu_v2/entwurf/` – zuerst `<id>_A.png`, `<id>_B.png`, nach der Auswahl
`<id>_vorn.png`, `<id>_links.png`, `<id>_hinten.png`.

---

## Prompt 0 – einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Drei Bosse im Spiel sind gut, aber zu
brav. Bitte überarbeite sie: aufregender, spannender, mit mehr Details – aber KEIN neues Design. Jeder Boss
bleibt klar als er selbst erkennbar: gleiche Figur, gleicher Körperbau, gleiche Farben, gleiche Merkmale.
Die Bilder sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Alle Bilder liegen im öffentlichen GitHub-Repo „ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name“,
Zweig „claude/amazing-hypatia-yl59v4“, Ordner „Vorlage_Raw/Monster_Neu_v2/bisher/“.
Bitte öffne die Bilder direkt über die Links.

Maßstab für Detail und Wirkung (bitte jetzt öffnen):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png
Das sind acht Bosse aus der letzten Runde, die gut ankommen. So viel Ausarbeitung sollen die drei bekommen:
- handmodellierter 3D-Comic-Look, satte Farben, klare große Formen, darauf gezielte Details
- Oberflächen mit Struktur (Platten, Nähte, Risse, Facetten, Federn, Gravuren) statt glattem Plastik
- ein freches, bissiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror, nichts Ekliges
- etwas Leuchtendes als Blickfang (Edelstein, Leuchtlinien, Augen), fest am Körper

Regeln für jedes Bild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft (Funken, Blitze, Sporen, Kronen nur fest am Körper)
- keine dünnen, frei abstehenden Teile (Fäden, Ketten, Stacheln wie Nadeln), die beim 3D-Bau abbrechen;
  lieber dick, rund und fest
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern,
  Beine hüftbreit, klare Lücken zwischen Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Boss bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (näher an heute), rechts „B“ (mutiger,
aber immer noch klar derselbe Boss).
```

## Prompt 1 – Zombie-Koloss

```text
Boss 1: „Zombie-Koloss“, Boss der Welt 2 „Zombie-Kolonie“ (Level 6–10), der erste große Zweibeiner-Boss.
So sieht er heute aus (das ist die Vorlage, eng daran halten):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/zombie_koloss_vorn.png
Schräg von der Seite: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/zombie_koloss_schraeg.png
Seine Welt (Krabbler, Zombie und Brecher bleiben, er ist ihr Anführer): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/zombie_koloss_welt.png

Was bleibt: der riesige, breitschultrige Zombie mit hellgrüner Haut, der lila Rüstungsanzug mit dicken
Schulterpolstern, der weiße Ring-Kragen um den Hals, der graue Gürtel, die Verbände um die Handgelenke,
die leuchtend gelbgrünen Pilze auf der Schulter, das breite Grinsen mit schiefen Zähnen, die lila Stiefel.
Was aufregender werden soll:
- mehr Masse und Haltung: noch breitere Schultern, leicht nach vorn gebeugt, mächtige Unterarme und große Hände
- die Rüstung bekommt Struktur: Nähte, Flicken, Nieten, Dellen und Kratzer, abgesetzte Ränder in Dunkellila
- der Kragen wird ein schwerer Metallring mit Bolzen, leicht verbeult
- Zombie-Details: grob genähte Narben im Gesicht und an den Armen, ein Metallbolzen oder eine Klammer am Kopf,
  ein paar schief stehende Zähne, ein Auge etwas größer als das andere
- mehr leuchtende Pilze (dick und rund, fest am Körper) auf Schulter und Rücken, dazu grün leuchtende Risse
  in der Haut, die zu den Pilzen passen
- die Verbände dicker, mit losen, aber anliegenden Enden
- Hände: vier dicke Finger, offen und leer
Zweibeiner in A-Pose. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 2 – Kristallriese

```text
Boss 2: „Kristallriese“, Boss der Welt 10 „Herz des Wurmlochs“ (Level 46–50).
So sieht er heute aus (das ist die Vorlage, eng daran halten):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/kristall_riese_vorn.png
Schräg von der Seite: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/kristall_riese_schraeg.png
Seine Welt (Sternenflatterer, Leerenwandler und Sternenpanzer bleiben): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/kristall_riese_welt.png

Was bleibt: der gewaltige, gorilla- oder yetiartige Riese mit kurzen Beinen, langen Armen und großen
Fäusten, der tief dunkelviolette Körper, die rosa-violett leuchtenden Risslinien über dem ganzen Körper,
die runden Weltraum-Flecken (wie Fenster ins Sternenall) an den Armen, die hellen Krallen an den Füßen,
das weit aufgerissene Maul mit weißen Reißzähnen und die leuchtenden Augen.
Was aufregender werden soll:
- Kristalle: dicke, facettierte Kristallsäulen in Violett, Pink und Türkis wachsen aus Schultern, Rücken und
  Unterarmen (kräftig, kurz, mit stumpfen Spitzen, fest im Körper verankert)
- der Körper wirkt wie aus Stein und Sternenstaub: Felsplatten mit leuchtenden Fugen, Brust und Bauch mit
  einem großen, leuchtenden Kristall oder Wurmloch-Wirbel in der Mitte als Herz
- die Weltraum-Flecken werden glänzende Kristallfenster mit Sternen und Nebel darin
- das Gesicht bissiger: tiefe Stirn mit dicken Steinbrauen, leuchtende Augen ohne Pupille oder mit
  schmaler Pupille, Maul offen mit kräftigen Reißzähnen; frech-böse, nicht gruselig
- Hände: große Steinhände mit vier dicken Fingern, offen und leer (keine Fäuste), Krallen kurz und dick
- Kopf etwas deutlicher vom Körper abgesetzt, damit er sich bewegen lässt
Zweibeiner in A-Pose, Arme deutlich vom Körper weg. Ganzer Körper, schlichter heller Hintergrund, keine
Schrift, kein Boden. Zwei Entwürfe A und B.
```

## Prompt 3 – Wolkeneule

```text
Boss 3: „Wolkeneule“, Boss der Welt 22 „Goldene Türme“ (Level 106–110).
So sieht sie heute aus (das ist die Vorlage, eng daran halten):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/wolken_eule_vorn.png
Schräg von der Seite: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/wolken_eule_schraeg.png
Ihre Welt (Glockling, Turmwächter und Turmpanzer bleiben: Weiß, Hellblau, Gold): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/wolken_eule_welt.png

Was bleibt: die dicke, runde Eule, deren Körper aus einer weich gestreiften Wolke besteht, die Farben
Weiß und Hellblau, die zwei Wolkenflügel an den Seiten, die runden Federohren, die großen Augen mit dicken,
bösen Brauen, der kleine goldene Schnabel, die goldenen Krallenfüße, die goldene Krone mit türkisen Steinen.
Was aufregender werden soll:
- echtes Gefieder: die Wolke bekommt Federschichten wie Schuppen auf Brust und Bauch, an den Rändern
  wolkig-flauschig, dazu goldene Federspitzen als Akzent
- die Flügel größer und kräftiger, halb ausgebreitet, mit klar geformten, dicken Schwungfedern (fest
  zusammenhängend, keine einzelnen dünnen Federn), Unterseite in etwas dunklerem Himmelblau
- prächtigere Krone: größer, mit Türmchen-Zinnen wie die Goldenen Türme und einem großen türkisen Stein
- goldener Schmuck passend zur Welt: ein breiter goldener Halsring oder eine kleine Glocke als Amulett auf
  der Brust (fest anliegend)
- das Gesicht bissiger: größere, leuchtend gelbe oder türkise Augen mit schwarzen Pupillen, dicke Brauen
  wie Federbüschel, Schnabel etwas größer und gebogen, leicht geöffnet
- kräftige goldene Krallenfüße mit drei dicken Zehen, klar sichtbar, die Eule steht fest
- ein paar dicke Wolkenbausche am Körper, keine losen Wolkenfetzen in der Luft
Keine Arme. Flügel deutlich vom Körper abgesetzt (damit sie später schlagen können). Ganzer Körper,
schlichter heller Hintergrund, keine Schrift, kein Boden. Zwei Entwürfe A und B.
```

---

## Prompt 4 – drei Ansichten (nach der Auswahl des Nutzers)

Für jeden Boss mit dem gewählten Entwurf einzeln senden:

```text
Bitte von Entwurf [A/B] des Bosses „[Name]“ drei einzelne Bilder als Vorlage für Meshy:
1. von vorn, 2. von der linken Seite, 3. von hinten.
Gleiche Figur, gleiche Farben, gleiche Proportionen und gleiche Details in allen drei Bildern, ganzer Körper,
schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten.
Zweibeiner in A-Pose, Hände offen und leer. Bei der Wolkeneule beide Flügel in allen Ansichten gleich weit
ausgebreitet, die Füße sichtbar.
Ablage im Repo: Vorlage_Raw/Monster_Neu_v2/entwurf/<id>_vorn.png, <id>_links.png, <id>_hinten.png
(zombie_koloss, kristall_riese, wolken_eule)
```

## Danach (Claude, Meshy über die Schnittstelle)

Mehrfachbild zu 3D aus den drei Ansichten, ohne Remesh, Texturen an. Zombie-Koloss und Kristallriese mit
Meshy-Rigging (Zweibeiner), dann `tools/monsters/meshy_api_knochen.py` und `build_zweibeiner.py`; dabei das
Zentimeter-Skelett der Meshy-API umrechnen (`Modelltests_v8/werkzeug/skelett_masstab.py`). Wolkeneule: eigenes
Skelett mit Flügelschlag (wie die Sturmwolke in `build_v8.py`). Säubern wie bei der Zauberin
(`werkzeug/zauberin_sauber.py`), 14.000 Dreiecke, Prüfbilder alt gegen neu, Einbau nach Freigabe.
