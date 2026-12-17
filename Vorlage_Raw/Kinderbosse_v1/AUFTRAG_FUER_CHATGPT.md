# Kinderbosse und neue Monster · Welten 25, 27, 29 – Auftrag für ChatGPT, danach Meshy (17.12.2026)

Freigegeben auf der Planungsseite „Kinderbosse und neue Monster · Welten 25, 27, 29“ (17.12.2026). Die Welten
25, 27 und 29 hatten bisher dieselben Monster und denselben Boss wie die Welt danach (docs/MONSTER_BAUKASTEN.md,
Merkzettel 16.12.). Jede dieser Welten bekommt jetzt einen Kinderboss (kleinere, schwächere Form des großen
Bosses) und drei eigene Monster. Die Fähigkeiten gibt es im Spiel schon (Baukasten), neu sind nur die
abgeschwächten Boss-Fähigkeiten.

| ID | Name | Welt | Stärke | Körperbau | Rolle |
|---|---|---|---|---|---|
| `mondgeistchen` | Mondgeistchen | Welt 25 Mondruinen (Level 121–125) | Kinderboss | Zweibeiner ohne Beine wie der Mondgeist: Schildleib, unten spitz | Kinderboss, kleine Form des Bosses Mondgeist |
| `kerzenwicht` | Kerzenwicht | Welt 25 Mondruinen (Level 121–125) | leicht | kleiner Stumpen mit zwei Stummelbeinen | Explodierer (Schaden Brand) |
| `mondmotte` | Mondmotte | Welt 25 Mondruinen (Level 121–125) | mittel | fliegendes Insekt mit vier Flügeln (eigenes Skelett von Claude) | Normal (Schaden Störung, Lebensart Fliegend) |
| `wasserspeier` | Wasserspeier | Welt 25 Mondruinen (Level 121–125) | stark | Zweibeiner, gedrungen, mit Flügeln auf dem Rücken | Springer (Lebensart Schale) |
| `tempelkoloesschen` | Tempelkolösschen | Welt 27 Tempelschlucht (Level 131–135) | Kinderboss | Zweibeiner | Kinderboss, kleine Form des Bosses Tempelkoloss |
| `goldmuenzling` | Goldmünzling | Welt 27 Tempelschlucht (Level 131–135) | leicht | Scheibe auf zwei Stummelbeinen (rollt, eigenes Skelett von Claude) | Flitzer (Lebensart Teilung) |
| `sphinxkaetzchen` | Sphinxkätzchen | Welt 27 Tempelschlucht (Level 131–135) | mittel | Vierbeiner (Katze) | Anführer |
| `fackelwaechter` | Fackelwächter | Welt 27 Tempelschlucht (Level 131–135) | stark | Zweibeiner | Normal (Schaden Brand, Lebensart Rüstung) |
| `schlundwaechterchen` | Schlundwächterchen | Welt 29 Trümmerfeld (Level 141–145) | Kinderboss | Zweibeiner | Kinderboss, kleine Form des Bosses Schlundwächter |
| `kometling` | Kometling | Welt 29 Trümmerfeld (Level 141–145) | leicht | Brocken mit festem Schweif (schwebt, eigenes Skelett von Claude) | Explodierer |
| `truemmerkrabbe` | Trümmerkrabbe | Welt 29 Trümmerfeld (Level 141–145) | mittel | Krabbe mit sechs Beinen und zwei Scheren (eigenes Skelett von Claude) | Ansturm (Lebensart Schale) |
| `sternenstaub_golem` | Sternenstaub-Golem | Welt 29 Trümmerfeld (Level 141–145) | stark | Zweibeiner | Heiler (Lebensart Schwamm) |

## Ablauf und Kosten

- **A1 – zwei Entwürfe je Figur** (von vorn), ChatGPT, kostenlos. Der Nutzer wählt je Figur einen.
- **A2 – drei Ansichten** (vorn, links, hinten) des gewählten Entwurfs, ChatGPT, kostenlos (Prompt 13).
- **B – Meshy macht Claude** über die Schnittstelle: Mehrfachbild zu 3D. Schätzung etwa 30 Credits je Figur,
  für alle 12 also **etwa 360 Credits**. Erst nach ausdrücklicher Freigabe von Menge und Reihenfolge.
- **Danach Claude:** Säubern, Skelett und Bewegungen, Verkleinern (leicht 5.000, mittel 7.000, stark 9.000,
  Kinderboss 12.000 Dreiecke), Prüfbilder, Einbau erst nach Freigabe.

Ablage der Entwürfe: `Vorlage_Raw/Kinderbosse_v1/entwurf/` – zuerst `<id>_A.png`, `<id>_B.png`, nach der
Auswahl `<id>_vorn.png`, `<id>_links.png`, `<id>_hinten.png`.

Tipp: In ChatGPT am besten ein Gespräch pro Welt, jeweils erst Prompt 0, dann die vier Figuren der Welt.

---

## Prompt 0 – einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf
eine Mauer zu, Helden schießen sie ab. Drei Welten bekommen jetzt neue Figuren: je einen „Kinderboss“ (eine
kleinere, kindliche und schwächere Form des großen Bosses dieses Planeten) und drei neue Monster. Bitte
entwirf diese Figuren. Die Bilder sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Alle Vorlagebilder liegen im öffentlichen GitHub-Repo „ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name“,
Zweig „claude/amazing-hypatia-yl59v4“. Bitte öffne die Bilder direkt über die Links.

Stil (bitte jetzt öffnen):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png
So sollen die Figuren aussehen:
- handmodellierter 3D-Comic-Look, satte Farben, klare große Formen, darauf gezielte Details
- sie passen genau in Farbe und Formensprache zu den Monstern ihres Planeten (die verlinke ich jeweils mit);
  auf dem Geistermond und dem Tempelplaneten heißt das: kantig, wie aus Stein gehauen
- die Fähigkeit muss man am Modell sofort sehen (z. B. eine Fackel, ein Bruch in der Münze, ein Panzer aus
  Trümmern)
- Kinderbosse: deutlich als Kind des großen Bosses erkennbar (gleiche Farben, gleiche Merkmale), aber mit
  großem Kopf, kurzem Körper und kurzen Gliedern, frech oder trotzig, nicht gruselig
- freches, lustiges oder grimmiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror,
  nichts Ekliges, nichts Blutiges

Regeln für jedes Bild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft (Funken, Staub, Flammen, Licht nur fest am Körper)
- keine dünnen, frei abstehenden Teile (Fäden, Ketten, Nadelstacheln, dünne Fühler), die beim 3D-Bau
  abbrechen; lieber dick, kurz, rund und fest
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern
  (außer der Prompt sagt ausdrücklich, dass etwas gehalten wird), Beine hüftbreit, klare Lücken zwischen
  Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Figur bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (nah an der Welt, eher schlicht),
rechts „B“ (mutiger, mehr Details).
```

## Prompt 1 – Mondgeistchen

```text
Kinderboss „Mondgeistchen“ – Welt 25 Mondruinen (Level 121–125). Rolle im Spiel: Kinderboss, kleine Form des Bosses Mondgeist.
Der große Mondgeist ist der rechte auf diesem Bild: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png

Fähigkeit im Spiel: Kleiner Mondsegen – heilt alle Monster um 5 %. Wutphase: die 3 zuletzt besiegten Monster kehren zurück.
Aussehen:
- der Mondgeist als Kind: gleiche Farben (Petrol-Grau, Mintgrün, Violett) und dieselbe kantige Steinform,
  aber kindlich: großer Kopf (fast ein Drittel der Figur), kurzer, rundlicher Schildleib, kurze Stummelarme
  mit kleinen Steinfäusten
- auf dem Kopf eine kleine, dicke Mondsichel in Mintgrün (deutlich kleiner als beim großen Mondgeist),
  Stirnreif mit violettem Kristall
- trotzig-süßes Gesicht: große leuchtende mintgrüne Augen, dicke Brauen, kleiner Schmollmund
- auf dem Schildleib ein kleiner Mondsichel-Halbkreis und ein violetter Kristall, die Spitze unten ist kurz
  und stumpf und berührt den Boden
- Schulterplatten nur angedeutet, rund und klein
Körperbau: Zweibeiner ohne Beine wie der Mondgeist: Schildleib, unten spitz. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 2 – Kerzenwicht

```text
Neues Monster (leicht) „Kerzenwicht“ – Welt 25 Mondruinen (Level 121–125). Rolle im Spiel: Explodierer (Schaden Brand).
Die Monster des Geistermonds: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png

Fähigkeit im Spiel: Platzt an der Mauer zu einer mintgrünen Geisterflamme; wird er vorher getroffen, brennen die Nachbarn.
Aussehen:
- ein kleiner, dicker Kerzenstummel aus kantigem Petrol-Stein mit heruntergelaufenem, fest anliegendem
  Wachs in Mondweiß
- oben als Haarschopf eine dicke, kurze, mintgrüne Geisterflamme, fest auf dem Docht (kompakt, keine Zipfel)
- freches Geistergesicht im Kerzenkörper: große mintgrün leuchtende Augen, breites Grinsen
- zwei kurze, dicke Stummelbeine, kleine Ärmchen fest am Körper
- ein violetter Kristall als Knopf vorn, damit er zur Welt passt
Körperbau: kleiner Stumpen mit zwei Stummelbeinen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 3 – Mondmotte

```text
Neues Monster (mittel) „Mondmotte“ – Welt 25 Mondruinen (Level 121–125). Rolle im Spiel: Normal (Schaden Störung, Lebensart Fliegend).
Die Monster des Geistermonds: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png

Fähigkeit im Spiel: Streut Mondstaub: Solange sie lebt, laden Fähigkeiten und Super der Helden langsamer.
Aussehen:
- eine dicke, flauschig-runde Motte; der Körper kantig wie Stein in Petrol-Grau, Brust mit mintgrünem Fell
- vier breite, kantige Steinflügel in Petrol und Violett mit einem mintgrünen Mondsichel-Muster auf jedem Flügel
- zwei kurze, dicke Fühler, an der Spitze je eine leuchtende mintgrüne Kugel
- große mintgrün leuchtende Augen, verschlafen-verschmitzter Blick, dicke Brauen
- sechs kurze, dicke Beinchen eng am Bauch
- Mondstaub nur als leuchtende Punkte fest auf den Flügeln, nichts schwebt frei
Körperbau: fliegendes Insekt mit vier Flügeln (eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 4 – Wasserspeier

```text
Neues Monster (stark) „Wasserspeier“ – Welt 25 Mondruinen (Level 121–125). Rolle im Spiel: Springer (Lebensart Schale).
Die Monster des Geistermonds (Steinritter als Maß für die Größe): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png

Fähigkeit im Spiel: Hüpft von Ruine zu Ruine nach vorn. Erst bröckelt seine Steinschale ab, dann sinkt das Leben.
Aussehen:
- ein gedrungener Gargoyle aus kantigem Stein in Petrol-Grau, kräftige kurze Beine zum Springen,
  große Steinfäuste
- zwei Fledermausflügel aus Stein auf dem Rücken, angelegt, dick und kurz (keine dünnen Spitzen)
- zwei kurze, dicke Hörner, Ohren wie beim Geisterlein
- auf der Brust ein mintgrün leuchtender Mondstein, Rüstungsplatten an Schultern und Knien in Hellgrau
  mit violetten Kristallen
- grimmig-freches Gesicht mit großen mintgrün leuchtenden Augen, Unterbiss mit zwei kurzen Stummelzähnen
Körperbau: Zweibeiner, gedrungen, mit Flügeln auf dem Rücken. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 5 – Tempelkolösschen

```text
Kinderboss „Tempelkolösschen“ – Welt 27 Tempelschlucht (Level 131–135). Rolle im Spiel: Kinderboss, kleine Form des Bosses Tempelkoloss.
Der große Tempelkoloss ist der rechte auf diesem Bild: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png

Fähigkeit im Spiel: Steinhaut 2 s, dann kleines Beben: Helden 0,75 s betäubt. Wutphase: ruft 1 Steinwächter.
Aussehen:
- der Tempelkoloss als Kind: gleiche Farben (Sandstein, Gold, Türkis) und dieselbe kantige Blockform,
  aber kindlich: großer Kopf, kurzer runder Rumpf, kurze dicke Beine, Arme mit großen Blockfäusten
- eine viel zu große goldene Krone, die ihm ein Stück über die Augenbrauen rutscht
- dicke violette Brauen, große Augen, entschlossener Schmollmund
- Schulterplatten in Gold und Türkis, klein und rund statt riesig
- vorn ein goldener Gürtel mit türkisem Lendenschurz wie beim großen Koloss, nur kürzer
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 6 – Goldmünzling

```text
Neues Monster (leicht) „Goldmünzling“ – Welt 27 Tempelschlucht (Level 131–135). Rolle im Spiel: Flitzer (Lebensart Teilung).
Die Monster des Tempelplaneten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png

Fähigkeit im Spiel: Rollt im Zickzack wie eine Münze. Getroffen zerbricht er in zwei halbe Münzen.
Aussehen:
- eine dicke, goldene Tempelmünze (so dick wie ein Fünftel ihres Durchmessers), hochkant stehend
- am Rand eingravierte Hieroglyphen, in der Mitte ein türkiser Skarabäus-Stempel
- ein freches Gesicht auf der Vorderseite: große Augen, dicke violette Brauen, breites Grinsen
- zwei kurze, dicke Stummelbeinchen unten und zwei Ärmchen fest an der Seite
- eine feine Bruchlinie quer durch die Mitte (zeigt, dass er in zwei Hälften zerbricht), sauber gezeichnet
Körperbau: Scheibe auf zwei Stummelbeinen (rollt, eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 7 – Sphinxkätzchen

```text
Neues Monster (mittel) „Sphinxkätzchen“ – Welt 27 Tempelschlucht (Level 131–135). Rolle im Spiel: Anführer.
Die Monster des Tempelplaneten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png

Fähigkeit im Spiel: Ihr Fauchen macht Monster in der Nähe schneller.
Aussehen:
- eine kleine Sphinx-Katze aus kantigem Sandstein, sitzt nicht, sondern steht auf vier kräftigen Pfoten
- ein türkis-goldenes Kopftuch wie bei einem Pharao (Nemes), fest am Kopf anliegend
- goldener Halskragen mit türkisen Steinen, kurzer dicker Schwanz mit goldenem Ring
- stolzer, leicht arroganter Blick, große Augen, dicke violette Brauen, Maul halb offen zum Fauchen
  mit zwei kurzen Eckzähnen
- Ohren kurz und dick
Körperbau: Vierbeiner (Katze). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 8 – Fackelwächter

```text
Neues Monster (stark) „Fackelwächter“ – Welt 27 Tempelschlucht (Level 131–135). Rolle im Spiel: Normal (Schaden Brand, Lebensart Rüstung).
Die Monster des Tempelplaneten (Steinwächter als Maß für die Größe): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png

Fähigkeit im Spiel: Setzt die Mauer mit seiner Tempelfackel in Brand und lässt eine Feuerfläche zurück.
Aussehen:
- ein breiter Tempelwächter aus kantigem Sandstein mit dicker Goldrüstung und türkisen Einlagen
- in der rechten Faust fest eine dicke, kurze goldene Fackel; die Flamme ist kompakt, orange-gelb und sitzt
  fest auf der Fackel
- Helm wie ein Tempeldach mit Goldkante, grimmiges Gesicht, dicke violette Brauen
- linke Hand offen mit klar getrennten Fingern
- breite Schulterplatten, Armschienen, Knieschützer in Gold und Türkis
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 9 – Schlundwächterchen

```text
Kinderboss „Schlundwächterchen“ – Welt 29 Trümmerfeld (Level 141–145). Rolle im Spiel: Kinderboss, kleine Form des Bosses Schlundwächter.
Der große Schlundwächter: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/entwurf/schlund_waechter_vorn.png

Fähigkeit im Spiel: Schwarzes Löchlein – schluckt 1,5 s alle Schüsse und gibt die Hälfte als Welle an die Mauer weiter. Wutphase: zieht alle Monster ein Stück nach vorn.
Aussehen:
- der Schlundwächter als Kind: gleiche Farben (Violett, Dunkelblau, leuchtendes Cyan, Gold) und derselbe
  glänzende Rüstungs-Look, aber kindlich: großer runder Helm, kurzer Rumpf, kurze dicke Beine mit großen
  goldenen Stiefelkappen
- vorn im Bauch ein kleiner Strudel wie ein schwarzes Loch mit goldenem Ring (kleiner als beim großen)
- Schulterpanzer etwas zu groß für die kurzen Arme, Hände offen mit klar getrennten Fingern
- große cyan leuchtende Augen im Helmschlitz, kecker Blick, goldene Spitze auf dem Helm
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 10 – Kometling

```text
Neues Monster (leicht) „Kometling“ – Welt 29 Trümmerfeld (Level 141–145). Rolle im Spiel: Explodierer.
Die Monster des Schwarzen Lochs: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/schlund_waechter_monster_der_welt.png

Fähigkeit im Spiel: Fliegt mit Leuchtschweif geradeaus auf die Mauer zu, schlägt dort ein und zerplatzt in Eissplitter.
Aussehen:
- ein kleiner, runder Eisbrocken in Eisblau und Violett mit kantigen Facetten
- hinten ein dicker, fester Schweif aus cyanfarbenem Licht, kurz und kompakt wie eine Flamme, fest am Körper
- freches Gesicht vorn: große Augen, dicke Brauen, verbissener Blick nach vorn (er will einschlagen)
- kleine Eiszacken auf dem Kopf, dick und kurz
- zwei winzige Ärmchen nach hinten gestreckt wie ein Flieger; unten berührt der Schweif den Boden
Körperbau: Brocken mit festem Schweif (schwebt, eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 11 – Trümmerkrabbe

```text
Neues Monster (mittel) „Trümmerkrabbe“ – Welt 29 Trümmerfeld (Level 141–145). Rolle im Spiel: Ansturm (Lebensart Schale).
Die Monster des Schwarzen Lochs: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/schlund_waechter_monster_der_welt.png

Fähigkeit im Spiel: Rennt die letzten Meter und rammt die Mauer. Ihr Panzer aus Raumschiff-Trümmern ist die Schale.
Aussehen:
- eine Krabbe, deren Panzer aus zusammengesetzten Raumschiff-Trümmern besteht: Metallplatten in Violett und
  Dunkelblau, Nieten, ein rundes Bullauge mit Cyan-Glas oben auf dem Panzer
- zwei große, dicke Scheren vorn, gepanzert, eine leicht größer als die andere
- genau sechs kurze, dicke Beine, klar getrennt
- Augen auf zwei kurzen, dicken Stielen, große cyan leuchtende Augen, entschlossener Blick
- cyan leuchtende Fugen zwischen den Platten wie bei den Monstern der Welt
Körperbau: Krabbe mit sechs Beinen und zwei Scheren (eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 12 – Sternenstaub-Golem

```text
Neues Monster (stark) „Sternenstaub-Golem“ – Welt 29 Trümmerfeld (Level 141–145). Rolle im Spiel: Heiler (Lebensart Schwamm).
Die Monster des Schwarzen Lochs: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/schlund_waechter_monster_der_welt.png
Der Schlundwächter (Stil der Welt): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/entwurf/schlund_waechter_vorn.png

Fähigkeit im Spiel: Heilt Monster in seiner Nähe mit Sternenstaub. Explosionen und Feuer machen ihm nur halben Schaden.
Aussehen:
- ein wuchtiger Golem aus dunklem, fast schwarzem Gestein mit violetten Kanten
- im Brustkorb sieht man durch eine große Öffnung einen eingeschlossenen Sternennebel in Violett und Cyan
  (fest im Körper, wie hinter Glas)
- auf den Schultern dicke, kurze Kristalle in Cyan, goldene Bänder an den Unterarmen
- große Hände offen mit klar getrennten Fingern, in der Handfläche leuchtet Sternenstaub (fest auf der Hand)
- ruhiger, gütig-grimmiger Blick mit cyan leuchtenden Augen, dicke Brauen
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 13 – drei Ansichten (nach der Auswahl des Nutzers)

Ein Prompt für alle gewählten Figuren; die Liste vor dem Abschicken auf die gewählten kürzen.

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder:
1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten.
Bitte eine Figur nach der anderen, jedes Bild einzeln (keine Collage), mit diesen Dateinamen:

Mondgeistchen      – mondgeistchen_vorn.png, mondgeistchen_links.png, mondgeistchen_hinten.png
Kerzenwicht        – kerzenwicht_vorn.png, kerzenwicht_links.png, kerzenwicht_hinten.png
Mondmotte          – mondmotte_vorn.png, mondmotte_links.png, mondmotte_hinten.png
Wasserspeier       – wasserspeier_vorn.png, wasserspeier_links.png, wasserspeier_hinten.png
Tempelkolösschen   – tempelkoloesschen_vorn.png, tempelkoloesschen_links.png, tempelkoloesschen_hinten.png
Goldmünzling       – goldmuenzling_vorn.png, goldmuenzling_links.png, goldmuenzling_hinten.png
Sphinxkätzchen     – sphinxkaetzchen_vorn.png, sphinxkaetzchen_links.png, sphinxkaetzchen_hinten.png
Fackelwächter      – fackelwaechter_vorn.png, fackelwaechter_links.png, fackelwaechter_hinten.png
Schlundwächterchen – schlundwaechterchen_vorn.png, schlundwaechterchen_links.png, schlundwaechterchen_hinten.png
Kometling          – kometling_vorn.png, kometling_links.png, kometling_hinten.png
Trümmerkrabbe      – truemmerkrabbe_vorn.png, truemmerkrabbe_links.png, truemmerkrabbe_hinten.png
Sternenstaub-Golem – sternenstaub_golem_vorn.png, sternenstaub_golem_links.png, sternenstaub_golem_hinten.png

Für alle Bilder gilt:
- exakt der freigegebene Entwurf: gleiche Figur, gleiche Farben, gleiche Proportionen, gleiche Details in allen
  drei Ansichten; auf dem Rücken nichts erfinden, was vorn nicht angelegt ist (Flügel, Fackel, Schweif und
  Panzer müssen hinten gut sichtbar und vollständig sein)
- ganzer Körper, mittig, gleich groß in allen drei Bildern, schlichter heller Hintergrund, keine Schrift,
  kein Boden, kein Schatten, nichts schwebt frei in der Luft
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten Fingern (außer bei
  gehaltenen Gegenständen), Beine hüftbreit; in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Goldmünzling: in der Seitenansicht sieht man die Dicke der Münze; Gesicht nur vorn
- Trümmerkrabbe: genau sechs Beine und zwei Scheren in allen Ansichten

Wenn du nicht alle Bilder auf einmal schaffst, mach nach jeder Figur weiter, sobald ich „weiter“ schreibe.
```

Ablage im Repo: `Vorlage_Raw/Kinderbosse_v1/entwurf/` unter den Dateinamen oben.

## Danach (Claude, Meshy über die Schnittstelle)

Nur nach ausdrücklicher Freigabe von Menge und Reihenfolge der Credits: Mehrfachbild zu 3D aus den drei
Ansichten, Texturen an. Zweibeiner mit Meshy-Rigging, alle anderen mit eigenem Skelett von Claude (Münze rollt,
Motte flattert, Komet schwebt, Krabbe mit sechs Beinen). Säubern, Verkleinern, Prüfbilder, Einbau nach
Freigabe: Welten 25/27/29 in `GameData.WORLDS` (eigene Monster und Kinderboss), Kinderboss-Fähigkeiten in
`boss_skills.gd`, danach Balance-Labor.
