# Feature-Monster je Planet – Auftrag für ChatGPT, danach Meshy (16.12.2026)

Abgestimmt im Mockup „Monster-Baukasten“ (docs/MONSTER_BAUKASTEN.md): Jeder Planet bekommt ein eigenes
Feature-Monster mit einer Fähigkeit, die es sonst nicht gibt. Wunsch des Nutzers vom 16.12.2026: Prompts zum
Kopieren für ChatGPT, damit die Vorlagen für die neuen Modelle entstehen. Welche Monster wirklich mit Meshy
gebaut werden, entscheidet der Nutzer danach.

| ID | Name | Welt | Level | Körperbau | Rolle |
|---|---|---|---|---|---|
| `schneeball_roller` | Schneeball-Roller | Planet Eiswelt · Welt 3 Frostmond | 11–15 | Kugel (rollt, eigenes Skelett von Claude) | Schwarm |
| `lavaball_roller` | Lavaball-Roller | Planet Eiswelt · Welt 4 Lava-Kolonie | 16–20 | Kugel (rollt, eigenes Skelett von Claude) | Schwarm |
| `giftpfeilschuetze` | Giftpfeilschütze | Planet Wüstenaußenposten · Welt 5 Giftsumpf | 21–25 | Zweibeiner (Frosch-Wesen) | Schütze |
| `spiegelkristall` | Spiegelkristall | Planet Wüstenaußenposten · Welt 6 Kristallhöhlen | 26–30 | Vierbeiner (Kristallwesen) | Köder |
| `meteorreiter` | Meteorreiter | Planet Lava-Asteroid · Welten 7–8 (Sternenwüste, Nebelfelder) | 31–40 | Reiter auf Meteor (ein Stück, eigenes Skelett von Claude) | Explodierer |
| `portalwaechter` | Portalwächter | Planet Nebelportal · Welten 9–10 (Schattenreich, Herz des Wurmlochs) | 41–50 | Zweibeiner | Brüter |
| `lianenschwinger` | Lianenschwinger | Planet Dschungelmond · Welten 11–12 (Rankendickicht, Blütenwipfel) | 51–60 | Zweibeiner (Affe) | Springer |
| `seeigel` | Seeigel | Planet Ozeanwelt · Welten 13–14 (Korallenriff, Tiefseegraben) | 61–70 | Kugel mit Stummelfüßen | Schwarm |
| `kristallknospe` | Kristallknospe | Planet Kristallplanet · Welt 15 Rosenkristalle | 71–75 | Knospe auf Wurzelfüßen (eigenes Skelett von Claude) | Anführer |
| `diamantdieb` | Diamantdieb | Planet Kristallplanet · Welt 16 Glitzerschlucht | 76–80 | Zweibeiner (Maulwurf) | Dieb |
| `blitzableiter` | Blitzableiter | Planet Sturmriese · Welten 17–18 (Wolkenwirbel, Blitzfront) | 81–90 | Zweibeiner | Köder |
| `mechaniker_bot` | Mechaniker-Bot | Planet Schrottwelt · Welten 19–20 (Schrotthalden, Robo-Fabrik) | 91–100 | Zweibeiner (Roboter) | Heiler |
| `ballonfahrer` | Ballonfahrer | Planet Wolkenstadt · Welten 21–22 (Himmelsbrücken, Goldene Türme) | 101–110 | Ballon mit Korb (eigenes Skelett von Claude) | Träger |
| `pilztraeger` | Pilzträger | Planet Sporenwelt · Welten 23–24 (Pilzwald, Sporennebel) | 111–120 | Zweibeiner | Träger |
| `poltergeist` | Poltergeist | Planet Geistermond · Welten 25–26 (Mondruinen, Geisterhallen) | 121–130 | Geist mit Schweif (eigenes Skelett von Claude) | Schütze |
| `skarabaeus_koenigin` | Skarabäus-Königin | Planet Tempelplanet · Welten 27–28 (Tempelschlucht, Goldenes Heiligtum) | 131–140 | Käfer, GENAU sechs Beine (eigenes Skelett von Claude) | Brüter |
| `sternenfresser` | Sternenfresser | Planet Schwarzes Loch · Welten 29–30 (Trümmerfeld, Schlund) | 141–150 | Kugel mit kurzen Beinen | Normal (wächst) |
| `schlangenbeschwoerer` | Schlangenbeschwörer | Planet Schlangenhöhle · Welten 31–32 (Schlangennest, Thron der Zauberin) | 151–160 | Schlangenwesen mit Schwanz (eigenes Skelett von Claude) | Werfer |

Die Prompts verlinken nur Bilder, die schon im Repo liegen (Welt-Übersichten und Stilvorgaben).

## Ablauf und Kosten

- **A1 – zwei Entwürfe je Monster** (von vorn), ChatGPT, kostenlos. Der Nutzer wählt je Monster einen.
- **A2 – drei Ansichten** (vorn, links, hinten) des gewählten Entwurfs, ChatGPT, kostenlos (Prompt 19).
- **B – Meshy macht Claude** über die Meshy-Schnittstelle: Mehrfachbild zu 3D, ohne Remesh. Schätzung etwa
  30 Credits je Monster, für alle 18 also **etwa 540 Credits** (Stand heute 561). Die Auswahl, welche
  zuerst gebaut werden, trifft der Nutzer.
- **Danach Claude:** Säubern, Skelett und Bewegungen, Verkleinern (leicht 5.000, mittel 7.000, stark 9.000
  Dreiecke), Prüfbilder, Einbau erst nach Freigabe.

Ablage der Entwürfe: `Vorlage_Raw/Feature_Monster_v1/entwurf/` – zuerst `<id>_A.png`, `<id>_B.png`, nach der
Auswahl `<id>_vorn.png`, `<id>_links.png`, `<id>_hinten.png`.

Tipp: In ChatGPT am besten ein Gespräch pro Planet (oder alle fünf Monster nacheinander), jeweils erst
Prompt 0, dann die Monster-Prompts.

---

## Prompt 0 – einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf
eine Mauer zu, Helden schießen sie ab. Jeder Planet im Spiel bekommt jetzt ein besonderes „Feature-Monster“
mit einer eigenen Fähigkeit. Bitte entwirf diese Monster. Die Bilder sind Vorlagen für 3D-Modelle, die danach
in Meshy (Bild zu 3D) gebaut werden.

Alle Vorlagebilder liegen im öffentlichen GitHub-Repo „ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name“,
Zweig „claude/amazing-hypatia-yl59v4“. Bitte öffne die Bilder direkt über die Links.

Stil (bitte jetzt öffnen):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png
So sollen die Feature-Monster aussehen:
- handmodellierter 3D-Comic-Look, satte Farben, klare große Formen, darauf gezielte Details
- sie passen in Farbe und Formensprache zu den Monstern ihrer Welt (die verlinke ich jeweils mit)
- die Fähigkeit muss man am Modell sofort sehen (z. B. ein Blasrohr, ein Portal, ein Ballon)
- freches, lustiges oder grimmiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror,
  nichts Ekliges, nichts Blutiges

Regeln für jedes Bild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft (Funken, Sporen, Blitze, Flammen nur fest am Körper)
- keine dünnen, frei abstehenden Teile (Fäden, Seile, Ketten, Nadelstacheln, dünne Fühler), die beim 3D-Bau
  abbrechen; lieber dick, kurz, rund und fest
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern
  (außer der Prompt sagt ausdrücklich, dass etwas gehalten wird), Beine hüftbreit, klare Lücken zwischen
  Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Monster bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (nah an der Welt, eher schlicht),
rechts „B“ (mutiger, mehr Details).
```

## Prompt 1 – Schneeball-Roller

```text
Feature-Monster 1: „Schneeball-Roller“ – Planet Eiswelt · Welt 3 Frostmond (Level 11–15). Rolle: Schwarm.
Seine Welt (Frostknäuel, Eisschwinge, Gletscherpanzer, Frost-Yeti): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/frost_yeti_welt.png
Das Frostknäuel als nächster Verwandter: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/frost_schleimling_welt.png

Fähigkeit im Spiel: Er rollt über die Bahn und wird dabei immer größer – je weiter er kommt, desto mehr Leben
und Schaden. (Das Wachsen macht das Spiel, das Modell zeigt ihn in Normalgröße.)
Aussehen:
- eine dicke, fast runde Schneekugel aus festgepresstem Schnee mit Eis-Glitzer, Weiß und Eisblau wie der Frostmond
- vorn ein freches, rundes Comic-Gesicht mitten in der Kugel: große Augen, dicke Eisbrauen, breites Grinsen
  mit zwei kurzen Hauern
- in den Schnee eingerollt und fest darin steckend: ein paar dicke, kurze Eiskristalle, kleine Steine und
  ein Büschel Frostknäuel-Fell, damit man sieht, dass er beim Rollen Dinge aufsammelt
- zwei kurze, dicke Stummelärmchen seitlich, eng an der Kugel
- keine Beine; die Kugel liegt rund auf (unten nicht abgeflacht)
- KEIN Schneemann: eine einzige Kugel, kein zweiter Kopf obendrauf
Körperbau: Kugel (rollt, eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 2 – Lavaball-Roller

```text
Feature-Monster 2: „Lavaball-Roller“ – Planet Eiswelt · Welt 4 Lava-Kolonie (Level 16–20). Rolle: Schwarm.
Seine Welt (Glutwicht, Schlackenwandler, Magmabrecher, Magma-Golem): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/magma_golem_welt.png

Fähigkeit im Spiel: Das Gegenstück zum Schneeball-Roller aus Lava. Rollt über die Bahn, wird dabei größer und
hinterlässt eine glühende Spur; an der Mauer setzt er sie in Brand.
Aussehen:
- eine runde Kugel aus dunklem Vulkangestein in glatten Platten, dazwischen gelb-orange glühende Lavafugen
  (sauber begrenzt wie beim Magma-Golem, keine Flecken)
- vorn ein freches Comic-Gesicht: glühend gelbe Augen, dicke Steinbrauen, Maul mit kurzen Zähnen und Glut innen
- auf der Oberseite ein paar kurze, dicke Obsidian-Kristalle und glühende Steinbuckel, fest angewachsen
- zwei kurze, dicke Stummelärmchen aus Stein seitlich, eng an der Kugel
- keine Beine, nichts Flüssiges, das tropft, keine Flammen in der Luft
Körperbau: Kugel (rollt, eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 3 – Giftpfeilschütze

```text
Feature-Monster 3: „Giftpfeilschütze“ – Planet Wüstenaußenposten · Welt 5 Giftsumpf (Level 21–25). Rolle: Schütze.
Seine Welt (Giftkaulquappe, Moorschlurfer, Pilzpanzer, Giftkröte): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/gift_kroete_monster_der_welt.png
Die Giftkaulquappe als Verwandte: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/gift_schleimling_welt.png

Fähigkeit im Spiel: Er bleibt etwa 5 m vor der Mauer stehen und schießt Giftpfeile. Jeder Treffer vergiftet die
Mauer einige Sekunden lang.
Aussehen:
- ein aufrecht stehendes Sumpf-Frosch-Wesen, etwas kleiner als der Moorschlurfer, Grün und Lila wie der Giftsumpf,
  glänzende Haut mit giftgrünen Leuchtflecken
- sein Mund ist ein langes, dickes Blasrohr: eine kräftige, röhrenförmige Schnauze nach vorn (dick, gerade,
  mit einem Ring aus Knochen oder Holz an der Spitze und lila Gift-Leuchten in der Öffnung) – so sieht man
  sofort, dass er schießt, und die Hände bleiben frei
- dicke, aufgeblähte Backen wie beim Pusten, große Augen oben am Kopf mit schweren Lidern, schlau-fies
- auf dem Rücken ein Köcher aus Schilf mit einem dicken Bündel Giftpfeile (Pfeile kurz, dick, eng
  zusammengebunden, mit runden lila Federn, alles fest im Köcher)
- ein Lendenschurz aus Seerosenblättern, ein paar giftgrüne Pilze an der Schulter (dick, rund, fest)
- Hände: vier dicke Finger mit runden Haftpolstern, offen und leer; Füße: breite Froschfüße mit Schwimmhäuten
Körperbau: Zweibeiner (Frosch-Wesen). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 4 – Spiegelkristall

```text
Feature-Monster 4: „Spiegelkristall“ – Planet Wüstenaußenposten · Welt 6 Kristallhöhlen (Level 26–30). Rolle: Köder.
Seine Welt (Splitterwicht, Glimmerflügler, Drusenbrecher, Kristallkäfer): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/kristall_kaefer_monster_der_welt.png

Fähigkeit im Spiel: Lenkt jeden dritten Schuss der Helden auf sich und wirft ihn als Splitter zurück auf die Mauer.
Aussehen:
- ein gedrungenes Kristallwesen auf vier kurzen, dicken Beinen, gebaut aus Violett, Pink und Türkis wie die
  Kristallhöhlen
- sein Rücken und seine Front sind ein großer, glatt polierter Spiegelkristall: eine breite, leicht gewölbte
  Facettenplatte wie ein Schild, die hell glänzt und den Blick auf sich zieht (das ist der Köder)
- in der Mitte des Spiegels ein leuchtender Kern, rundherum kräftige Facettenkanten
- kleiner Kopf vorn unter dem Spiegelrand, mit großen Augen, dicken Kristallbrauen und einem frechen Grinsen
- dicke, kurze Kristallspitzen am Rand des Spiegels (stumpf, fest)
- Füße: runde Kristallklötze mit drei dicken Zehen
Körperbau: Vierbeiner (Kristallwesen). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 5 – Meteorreiter

```text
Feature-Monster 5: „Meteorreiter“ – Planet Lava-Asteroid · Welten 7–8 (Sternenwüste, Nebelfelder) (Level 31–40). Rolle: Explodierer.
Stilvorgabe für gute Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Die Nebelfelder (Welt 8): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/nebel_schleimling_welt.png

Fähigkeit im Spiel: Taucht auf, wenn eine große Gruppe Monster auf dem Feld ist, und rast auf seinem kleinen
Meteor besonders schnell heran. Die Helden können ihn normal abschießen; erreicht er die Mauer, explodiert er.
Aussehen:
- ein kleiner, frecher Wicht mit einem dicken Nasenhorn (wie die Hornlinge der Sternenwüste), Sandbraun und Orange,
  mit Fliegerbrille auf der Stirn
- er sitzt fest auf einem kleinen Meteor wie auf einem Reittier und hält sich an zwei dicken Steinhörnern vorn
  am Meteor fest (Hände greifen die Hörner, das ist hier gewollt)
- der Meteor: ein runder, dunkler Brocken mit glühend orangen Rissen, vorn ein heller Glutkern; hinten ein
  kurzer, dicker Schweif aus Glutstein, fest am Brocken (kein freies Feuer, keine Funken in der Luft)
- der Meteor schwebt nicht: er liegt unten auf, Reiter und Meteor sind ein zusammenhängendes Stück
- Gesichtsausdruck: wild entschlossen, Zunge leicht raus, große Augen
Körperbau: Reiter auf Meteor (ein Stück, eigenes Skelett von Claude). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 6 – Portalwächter

```text
Feature-Monster 6: „Portalwächter“ – Planet Nebelportal · Welten 9–10 (Schattenreich, Herz des Wurmlochs) (Level 41–50). Rolle: Brüter.
Herz des Wurmlochs (Welt 10): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/kristall_riese_welt.png

Fähigkeit im Spiel: Trägt ein Portal auf dem Rücken; solange er lebt, kommt alle 2–3 Sekunden ein Monster daraus.
Aussehen:
- ein stämmiger, gebückter Zweibeiner in Dunkelviolett mit rosa leuchtenden Risslinien wie das Herz des Wurmlochs
- auf dem Rücken trägt er wie einen riesigen Rucksack einen dicken, runden Portalring aus Stein und Metall
  (breiter, schwerer Rahmen mit Runen und Nieten, mit zwei breiten Gurten fest am Körper)
- im Ring eine geschlossene, leuchtende Wirbelscheibe in Violett und Türkis mit Sternen (eine feste Fläche,
  kein Loch, nichts schwebt heraus)
- der Kopf etwas nach vorn geschoben, große leuchtende Augen, dicke Brauen, Unterbiss mit kurzen Hauern
- Hände: vier dicke Finger, offen und leer; Füße breit und stämmig
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 7 – Lianenschwinger

```text
Feature-Monster 7: „Lianenschwinger“ – Planet Dschungelmond · Welten 11–12 (Rankendickicht, Blütenwipfel) (Level 51–60). Rolle: Springer.
Die Monster des Dschungelmonds (Rankling, Blütenschnapper, Borkenkäfer, Urwaldriese): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_06_uebersicht.png

Fähigkeit im Spiel: Schwingt sich an Lianen in großen Sätzen über die Bahn.
Aussehen:
- ein flinker Dschungelaffe in Moosgrün und Rindenbraun, mit Blättern als Fell an Schultern und Rücken,
  passend zu Rankling und Urwaldriese
- sehr lange, kräftige Arme und große Hände, kurze Beine mit Greiffüßen, ein dicker Ringelschwanz, eng
  am Körper eingerollt
- eine dicke Liane ist mehrfach um seinen Oberkörper und einen Arm gewickelt (wie ein Seil über der Schulter,
  dick, fest anliegend, mit ein paar großen Blättern) – keine frei hängenden Enden
- großes Grinsen mit Zahnlücke, große Augen, eine Blüte hinter dem Ohr
- Hände: vier dicke Finger, offen und leer
Körperbau: Zweibeiner (Affe). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 8 – Seeigel

```text
Feature-Monster 8: „Seeigel“ – Planet Ozeanwelt · Welten 13–14 (Korallenriff, Tiefseegraben) (Level 61–70). Rolle: Schwarm.
Die Monster der Ozeanwelt (Blubberfisch, Quallenflieger, Krabbenpanzer, Tiefseekrake): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_07_uebersicht.png

Fähigkeit im Spiel: Eine Stachelkugel – wer sie trifft, bekommt kurz Stacheln zurück, der Held schießt 2 s langsamer.
Aussehen:
- eine runde Seeigel-Kugel in Violett und Korallenrot, klein und frech (kommt in Gruppen)
- rundherum viele kurze, dicke, kegelförmige Stacheln mit runden Spitzen (stumpf, dicht an dicht, keine Nadeln),
  einige Stachelspitzen leuchten türkis
- vorn ein grimmig-lustiges Gesicht: große Augen, dicke Brauen, ein kleines Schmollmaul
- unten vier kurze, runde Stummelfüße
- ein paar Seepocken und eine kleine Koralle fest auf dem Rücken
Körperbau: Kugel mit Stummelfüßen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 9 – Kristallknospe

```text
Feature-Monster 9: „Kristallknospe“ – Planet Kristallplanet · Welt 15 Rosenkristalle (Level 71–75). Rolle: Anführer.
Die Monster des Kristallplaneten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_08_uebersicht.png
Glitzerschlucht (Welt 16) zum Vergleich: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/glitzer_krabbler_welt.png

Fähigkeit im Spiel: Eine riesige geschlossene Rosenknospe aus Kristall. Solange sie zu ist, wird ihre Schale alle
3 s dicker. Schießt man sie rechtzeitig kaputt, zerfällt sie in Blütenblätter. Schafft sie es bis zur Feldmitte,
blüht sie auf und stärkt alle Monster in der Nähe.
Aussehen:
- eine große, geschlossene Rosenknospe aus rosa und pinkem Kristall, die Blütenblätter als dicke, glatte,
  übereinander liegende Kristallschalen mit hellen Facettenkanten (dicht geschlossen, oben spitz zulaufend
  aber stumpf)
- durch die Spalten zwischen den Blättern leuchtet von innen ein warmes Rosa-Gold (sie ist kurz vor dem Aufblühen)
- unten ein Kelch aus dicken, grünen Kristallblättern, darunter kurze, dicke Wurzelfüße (vier bis fünf),
  auf denen sie langsam läuft
- ein kleines, schlafendes oder verschmitztes Gesicht in der unteren Knospe: geschlossene oder halb
  geöffnete Augen, kleines Lächeln
- Rosenritter und Glitzerling sollen daneben wie ihr Gefolge wirken
Bitte zusätzlich ein drittes Bild „C“: dieselbe Knospe aufgeblüht (für einen späteren Effekt), Blütenblätter
dick und fest, weit geöffnet, in der Mitte ein leuchtender Kristallkern.
Körperbau: Knospe auf Wurzelfüßen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 10 – Diamantdieb

```text
Feature-Monster 10: „Diamantdieb“ – Planet Kristallplanet · Welt 16 Glitzerschlucht (Level 76–80). Rolle: Dieb.
Seine Welt (Glitzerwicht, Facettenfalter, Goldbrecher, Edelsteingolem): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/edelstein_golem_welt.png
Glitzerwicht: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/glitzer_krabbler_welt.png

Fähigkeit im Spiel: Gräbt sich bis zur Mauer, klaut Munition und flieht. Wer ihn erwischt, bekommt doppelt zurück.
Aussehen:
- ein kleiner, flinker Maulwurf-Dieb in Dunkelgrau und Gold, mit einer schwarzen Räubermaske um die Augen
- große Grabhände mit kurzen, dicken goldenen Krallen (offen, nicht zur Faust), kurze Beine
- auf dem Rücken ein dicker, prall gefüllter Beutesack, mit zwei Gurten fest am Körper, aus dem oben ein paar
  große, glatte Diamanten und goldene Munitionskugeln herausschauen (fest im Sack)
- eine kleine Stirnlampe aus Kristall, ein Gürtel mit Goldmünzen
- schlauer, frecher Blick, spitze Nase mit rosa Spitze, zwei große Vorderzähne
Körperbau: Zweibeiner (Maulwurf). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 11 – Blitzableiter

```text
Feature-Monster 11: „Blitzableiter“ – Planet Sturmriese · Welten 17–18 (Wolkenwirbel, Blitzfront) (Level 81–90). Rolle: Köder.
Wolkenwirbel (Welt 17): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/sturm_wolke_welt.png
Blitzfront (Welt 18): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/donner_riese_monster_der_welt.png
Die Monster des Sturmriesen: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_09_uebersicht.png

Fähigkeit im Spiel: Zieht alle Blitz- und Kettenschüsse der Helden auf sich.
Aussehen:
- ein kräftiger, kleiner Zweibeiner aus Kupfer und Gewitterwolke, Dunkelblau, Kupfer und Gelb wie die Blitzfront
- aus seinem Rücken ragt ein großer, dicker Blitzableiter: eine kräftige Kupferstange mit einer großen
  Metallkugel oben (dick, kurz genug, fest verankert), daran gelbe Leuchtlinien
- um Arme und Bauch dicke Kupferspulen und Isolatoren aus Porzellan (rund, fest anliegend)
- auf dem Kopf eine kleine Gewitterwolke als Haarbüschel, fest am Kopf
- verdutzt-trotziges Gesicht: große Augen, zu Berge stehende Brauen, schiefes Grinsen
- Hände: vier dicke Finger, offen und leer
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 12 – Mechaniker-Bot

```text
Feature-Monster 12: „Mechaniker-Bot“ – Planet Schrottwelt · Welten 19–20 (Schrotthalden, Robo-Fabrik) (Level 91–100). Rolle: Heiler.
Die Monster der Schrottwelt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_10_uebersicht.png

Fähigkeit im Spiel: Repariert Roboter in seiner Nähe mit einem Schweißstrahl.
Aussehen:
- ein kleiner, runder Werkstatt-Roboter aus Blech mit Nieten, Rost-Orange und Gelb mit Warnstreifen, passend
  zu Schrottwicht und Federbot
- der rechte Unterarm ist ein dicker Schweißbrenner (kräftige Düse mit einer blauen Leuchtspitze, fest am Arm),
  die linke Hand offen und leer mit vier dicken Fingern
- eine Schweißerbrille mit runden, leuchtend grünen Gläsern als Augen, darüber eine Antenne mit dicker Kugel
- ein breiter Werkzeuggürtel mit großem Schraubenschlüssel und Zangen (dick, fest im Gürtel)
- auf dem Rücken ein runder Tank mit Schlauch, der eng am Körper zum Brenner führt
- freundlich-geschäftiger Gesichtsausdruck auf einem Bildschirm-Gesicht oder als Blechmund
Körperbau: Zweibeiner (Roboter). Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 13 – Ballonfahrer

```text
Feature-Monster 13: „Ballonfahrer“ – Planet Wolkenstadt · Welten 21–22 (Himmelsbrücken, Goldene Türme) (Level 101–110). Rolle: Träger.
Goldene Türme (Welt 22): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/wolken_eule_welt.png
Die Monster der Wolkenstadt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_11_uebersicht.png

Fähigkeit im Spiel: Ein Ballon mit drei Monstern im Korb. Platzt er, fallen alle drei heraus.
Aussehen:
- ein dicker, runder Heißluftballon in Weiß, Himmelblau und Gold mit Streifen und einem großen frechen Gesicht
  auf der Ballonhülle (er ist selbst das Monster)
- darunter ein geflochtener Korb, verbunden mit vier dicken, festen Stäben statt dünner Seile
- im Korb drei kleine Monster der Wolkenstadt (wie Federwicht und Glockling), die nur mit Kopf und Armen über
  den Korbrand schauen, fest im Korb
- unten am Korb ein paar dicke Sandsäcke, fest angebunden
- der Korb steht unten auf (das ganze Modell ist ein Stück); nichts schwebt frei
Körperbau: Ballon mit Korb. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 14 – Pilzträger

```text
Feature-Monster 14: „Pilzträger“ – Planet Sporenwelt · Welten 23–24 (Pilzwald, Sporennebel) (Level 111–120). Rolle: Träger.
Sporennebel (Welt 24): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/pilz_riese_monster_der_welt.png
Die Monster der Sporenwelt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_12_uebersicht.png

Fähigkeit im Spiel: Trägt einen riesigen Pilz; fällt er, platzt der Pilz in vier Sporenwichte.
Aussehen:
- ein kleiner, stämmiger Waldkobold in Braun und Moosgrün, passend zu Bovistling und Sporenwicht
- auf dem Rücken trägt er einen riesigen Pilz, fast doppelt so groß wie er selbst: dicker Stiel, breiter,
  roter Hut mit weißen Punkten und leuchtenden Lamellen, mit zwei breiten Gurten fest am Körper
- im Pilzhut sieht man vier kleine, leuchtende Beulen (dort stecken die Sporenwichte)
- er ist gebückt unter der Last, aber gut gelaunt: große Augen, rote Knollennase, Zahnlücken-Grinsen
- Hände: vier dicke Finger, offen und leer; kurze, dicke Beine
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 15 – Poltergeist

```text
Feature-Monster 15: „Poltergeist“ – Planet Geistermond · Welten 25–26 (Mondruinen, Geisterhallen) (Level 121–130). Rolle: Schütze.
Die Monster des Geistermonds: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png

Fähigkeit im Spiel: Wirft Gegenstände auf die Helden – wer getroffen wird, ist 1 s betäubt.
Aussehen:
- ein frecher, halb durchsichtiger Geist in Mintgrün und Mondweiß mit Schweif statt Beinen, passend zu
  Geisterlein und Laternenflatterer
- kräftige Arme; in den Händen hält er fest einen dicken alten Kerzenleuchter oder einen Teekessel zum Werfen
  (der Gegenstand ist dick, kurz und fest in der Hand)
- um seinen Körper hängen eng anliegend ein paar alte Dinge, die er gesammelt hat: ein Bilderrahmen, ein
  Buch, eine Tasse, mit dicken Geisterbändern fest am Körper
- schelmisches Gesicht: große leuchtende Augen, weit aufgerissenes Grinsen, herausgestreckte Zunge
- der Schweif endet unten in einer dicken Rauchwolke, die den Boden berührt (damit er nicht frei schwebt)
Körperbau: Geist mit Schweif. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 16 – Skarabäus-Königin

```text
Feature-Monster 16: „Skarabäus-Königin“ – Planet Tempelplanet · Welten 27–28 (Tempelschlucht, Goldenes Heiligtum) (Level 131–140). Rolle: Brüter.
Die Monster des Tempelplaneten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png

Fähigkeit im Spiel: Legt beim Laufen Eier; nach 4 s schlüpfen Skarabäen, wenn man sie nicht zerschießt.
Aussehen:
- ein großer Skarabäus in glänzendem Türkis und Gold wie die Tempelwelt, deutlich größer als der Skarabäus
- auf dem Kopf eine goldene Pharaonenkrone mit einem leuchtenden Skarabäus-Juwel
- ein langer, dicker Hinterleib wie ein Eiersack, hinten leicht hochgebogen, mit leuchtend goldenen Streifen,
  durch die man drei runde Eier schimmern sieht
- genau sechs kräftige Beine, klar getrennt, mit dicken Gelenken, alle sichtbar
- Hieroglyphen-Gravuren auf dem Panzer, ein goldener Halskragen
- hoheitsvoll-strenges Gesicht mit großen Augen und dicken Fühlern (kurz, dick, rund an der Spitze)
Körperbau: Käfer, GENAU sechs Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 17 – Sternenfresser

```text
Feature-Monster 17: „Sternenfresser“ – Planet Schwarzes Loch · Welten 29–30 (Trümmerfeld, Schlund) (Level 141–150). Rolle: Normal (wächst).
Verbindliche Fassung der letzten Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/schwarzes_loch_effekte_freigegeben.png
Schlundwächter mit seinen Monstern: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Bosse_Nachbessern_v1/bisher/schlund_waechter_monster_der_welt.png

Fähigkeit im Spiel: Frisst andere Monster und wird dabei größer und stärker.
Aussehen:
- ein runder, dicker Vielfraß aus dem All, Tiefschwarz und Violett mit Sternenpunkten auf der Haut
- ein riesiges Maul, das fast den halben Körper einnimmt, geschlossen zu einem breiten Grinsen mit
  kurzen, dicken Zähnen
- auf dem Bauch ein leuchtender Wirbel wie eine kleine Galaxie in Violett und Türkis (fest auf der Haut)
- große, gierige Augen oben, kleine dicke Fühler mit leuchtenden Kugeln
- kurze, kräftige Beine und zwei kleine Ärmchen, die sich den Bauch halten
- passend zur freigegebenen Fassung mit Schattenkugel und Leerenflügler
Körperbau: Kugel mit kurzen Beinen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 18 – Schlangenbeschwörer

```text
Feature-Monster 18: „Schlangenbeschwörer“ – Planet Schlangenhöhle · Welten 31–32 (Schlangennest, Thron der Zauberin) (Level 151–160). Rolle: Werfer.
Schlangennest (Welt 31): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_koenigin_welt.png
Thron der Zauberin (Welt 32): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_zauberin_welt.png

Fähigkeit im Spiel: Flötet und lässt Schlangen aus Körben über die Bahn springen.
Aussehen:
- ein Schlangenwesen mit Oberkörper, Armen und Kobrahaube, unten ein dicker eingerollter Schlangenschwanz,
  Smaragdgrün und Gold wie die Schlangenhöhle
- in beiden Händen hält er fest eine kurze, dicke Schlangenflöte (bauchige Kalebasse mit kurzem Mundstück,
  am Mund angesetzt)
- vor ihm am Schwanz befestigt ein geflochtener Korb, aus dem zwei kleine Schlangenköpfe (wie Schlüpflinge)
  herausschauen, fest im Korb
- ein Turban oder Stirnband mit grünem Juwel, goldene Armreifen
- konzentriertes, verschmitztes Gesicht mit geschlossenen Augen beim Flöten
Körperbau: Schlangenwesen mit Schwanz. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

---

## Prompt 19 – drei Ansichten (nach der Auswahl des Nutzers)

Ein Prompt für alle gewählten Monster; die Liste vor dem Abschicken auf die gewählten kürzen.

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder:
1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten.
Bitte ein Monster nach dem anderen, jedes Bild einzeln (keine Collage), mit diesen Dateinamen:

Schneeball-Roller     – schneeball_roller_vorn.png, schneeball_roller_links.png, schneeball_roller_hinten.png
Lavaball-Roller       – lavaball_roller_vorn.png, lavaball_roller_links.png, lavaball_roller_hinten.png
Giftpfeilschütze      – giftpfeilschuetze_vorn.png, giftpfeilschuetze_links.png, giftpfeilschuetze_hinten.png
Spiegelkristall       – spiegelkristall_vorn.png, spiegelkristall_links.png, spiegelkristall_hinten.png
Meteorreiter          – meteorreiter_vorn.png, meteorreiter_links.png, meteorreiter_hinten.png
Portalwächter         – portalwaechter_vorn.png, portalwaechter_links.png, portalwaechter_hinten.png
Lianenschwinger       – lianenschwinger_vorn.png, lianenschwinger_links.png, lianenschwinger_hinten.png
Seeigel               – seeigel_vorn.png, seeigel_links.png, seeigel_hinten.png
Kristallknospe        – kristallknospe_vorn.png, kristallknospe_links.png, kristallknospe_hinten.png
Diamantdieb           – diamantdieb_vorn.png, diamantdieb_links.png, diamantdieb_hinten.png
Blitzableiter         – blitzableiter_vorn.png, blitzableiter_links.png, blitzableiter_hinten.png
Mechaniker-Bot        – mechaniker_bot_vorn.png, mechaniker_bot_links.png, mechaniker_bot_hinten.png
Ballonfahrer          – ballonfahrer_vorn.png, ballonfahrer_links.png, ballonfahrer_hinten.png
Pilzträger            – pilztraeger_vorn.png, pilztraeger_links.png, pilztraeger_hinten.png
Poltergeist           – poltergeist_vorn.png, poltergeist_links.png, poltergeist_hinten.png
Skarabäus-Königin     – skarabaeus_koenigin_vorn.png, skarabaeus_koenigin_links.png, skarabaeus_koenigin_hinten.png
Sternenfresser        – sternenfresser_vorn.png, sternenfresser_links.png, sternenfresser_hinten.png
Schlangenbeschwörer   – schlangenbeschwoerer_vorn.png, schlangenbeschwoerer_links.png, schlangenbeschwoerer_hinten.png

Für alle Bilder gilt:
- exakt der freigegebene Entwurf: gleiche Figur, gleiche Farben, gleiche Proportionen, gleiche Details in allen
  drei Ansichten; auf dem Rücken nichts erfinden, was vorn nicht angelegt ist (Rucksäcke, Köcher, Portale,
  Säcke und Pilze auf dem Rücken müssen hinten gut sichtbar und vollständig sein)
- ganzer Körper, mittig, gleich groß in allen drei Bildern, schlichter heller Hintergrund, keine Schrift,
  kein Boden, kein Schatten, nichts schwebt frei in der Luft
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten Fingern (außer bei
  gehaltenen Gegenständen), Beine hüftbreit; in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Kugeln (Schneeball-, Lavaball-Roller, Seeigel, Sternenfresser): rund von allen Seiten, Gesicht nur vorn
- Skarabäus-Königin: genau sechs Beine in allen Ansichten

Wenn du nicht alle Bilder auf einmal schaffst, mach nach jedem Monster weiter, sobald ich „weiter“ schreibe.
```

Ablage im Repo: `Vorlage_Raw/Feature_Monster_v1/entwurf/` unter den Dateinamen oben.

## Danach (Claude, Meshy über die Schnittstelle)

Nur für die vom Nutzer gewählten Monster und erst nach seinem Ja zu den Kosten: Mehrfachbild zu 3D aus den drei
Ansichten, ohne Remesh, Texturen an. Zweibeiner mit Meshy-Rigging, alle anderen mit eigenem Skelett von Claude
(Kugeln rollen, Ballon schaukelt, Geist schwebt, Käfer mit sechs Beinen). Säubern, Verkleinern, Prüfbilder,
Einbau nach Freigabe; die Fähigkeiten selbst stehen im Monster-Baukasten (docs/MONSTER_BAUKASTEN.md).
