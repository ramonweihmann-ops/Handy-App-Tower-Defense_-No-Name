# Wüste (Planet 17) – Aufträge für ChatGPT (Stand 09.12.2026)

**Kosten: keine.** Nur die eingebaute Bildgenerierung im bestehenden Konto.

Nach der Schlangenhöhle kommt ein 17. Planet ans Ende des Abenteuers: die **Wüste** (Arbeitstitel, Level 161–170,
Motto Bandagen, Sandstein, Rost und Gold). Die zwei Bosse sind fertig entworfen (`Wuestenbosse_Referenz_v1`):

- Welt 33 (Level 161–165): Boss **Mumie** (kleiner Boss)
- Welt 34 (Level 166–170): Boss **Sandkoloss** (großer Boss)

Es fehlen noch das gemalte Schlachtfeld mit Brücke samt Planetensymbol (Auftrag P17) und je Welt drei Monster
(leicht, mittel, stark; Aufträge M33 und M34). Damit die Bewegungen nicht neu gemacht werden müssen, steht jedes
Monster auf einem der sechs vorhandenen Körpertypen. Welt 33 nutzt Schleimling, Tentakler und Panzerkäfer,
Welt 34 Krabbler, Zombie und Brecher (wie bei der Schlangenhöhle, so kommt jeder Körpertyp einmal vor).
ChatGPT entwirft, Claude baut danach in Blender nach und setzt die Figuren auf die vorhandenen Skelette.

Reihenfolge: P17, M33 und M34 können unabhängig voneinander abgeschickt werden. Kann ChatGPT einen Link nicht öffnen,
das Bild herunterladen und an die Nachricht anhängen.

Lieferung in den Ordner **`Vorlage_Raw/Wueste_v1/`** auf GitHub (Repository `Handy-App-Tower-Defense_-No-Name`,
Branch **`claude/amazing-hypatia-yl59v4`**), dazu wie bisher eine `LIESMICH_CLAUDE.md` mit Hinweisen zum Nachbau.

Direkte Bildlinks:

- Geometrie-Vorlage Schlachtfeld: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
- Schablone der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
- So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
- Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png
- Die vier ähnlichsten Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Referenz/aehnliche_planeten.png
- Monster-Referenzblatt (Bosse, Körpertypen, Stil, vorhandene Wüstenmonster): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Referenz/monster_blatt.png
- Mumie (Original): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/kleiner_boss_ansichten.png
- Sandkoloss (Original): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

---

## P17: Schlachtfeld „Wüste“ mit Brücke und Planetensymbol

~~~~text
Ich entwickle ein Handy-Tower-Defense-Spiel (hochkant, Comic-Stil im Weltraum). Jeder Planet ist ein gemaltes Schlachtfeld: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Verteidigungsplattform. Die Gegner laufen über die Brücke nach unten, die Helden stehen unten auf der Plattform. Gegner, Helden, Mauer und alle Anzeigen legt das Spiel selbst darüber. Du hast mir schon 16 solche Planeten gemalt. Jetzt brauche ich den 17.: die „Wüste“.

Bitte öffne diese Bilder und sieh sie genau an:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Die vier Planeten, die der neuen Welt am ähnlichsten sind: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Referenz/aehnliche_planeten.png
5. Die zwei Bosse dieser Welt (Stimmung und Farben): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/kleiner_boss_ansichten.png und https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Thema „Wüste“, Motto Bandagen, Sandstein, Rost und Gold: die Oberfläche eines heißen Wüstenplaneten bei goldenem Nachmittagslicht. Ein weites Dünenmeer in Ocker und Aprikose, vom Wind geformte Sandsteinbögen und Tafelberge mit waagerechten Gesteinsschichten. Halb im Sand versunken liegen riesige, uralte Steinfiguren, die wie die Bosse in breite beige Bandagen gewickelt sind, dazu umgestürzte Säulen, rostrote Stoffbanner, die im Wind flattern, und goldene Beschläge mit blauen Edelsteinen wie am Stirnreif der Mumie. Am Himmel stehen zwei Sonnen und ein blasser Mond, der Himmel geht von hellem Türkis oben in warmes Apricot am Horizont über. Die Stimmung ist abenteuerlich und sonnig, nicht gruselig (für Kinder ab 6 geeignet).

Wichtig, damit sich die Welt von den anderen unterscheidet (Bild 4):
- Sternenwüste: Sandbrücke vor offenem Weltraum mit Planeten und Nebel. Die Wüste dagegen liegt auf einer Planetenoberfläche unter einem hellen Taghimmel: Dünen bis zum Horizont, kein schwarzer Weltraum, kein Nebel, keine Raumstation.
- Tempelplanet: goldene Klippen, Wasserfälle und Tempel. In der Wüste gibt es kein Wasser, keine Klippen mit Wasserfällen und keine goldenen Tempeltürme, sondern Sand, Sandstein und eingewickelte Steinfiguren.
- Lava-Asteroid und Schrottwelt: Glut, Rost und schwarzes Loch. Hier gibt es kein schwarzes Loch, keinen Lichtwirbel, keine Lava und kein Metall.
- Zweite Farbe neben warmem Sand: ein kräftiges Lapisblau (die Edelsteine) und Türkis im Himmel. So ist die Welt auf einen Blick zu erkennen.

Brücke und Plattform: eine alte Sandsteinbrücke aus großen, rund abgeschliffenen Blöcken in einem dunkleren, kühlen Graubraun. Die Geländer sind niedrige Sandsteinmauern, um die in Abständen breite beige Bandagen gewickelt sind, dazwischen kleine goldene Fassungen mit blauen Steinen, die sanft leuchten. Am unteren Brückenende links und rechts je ein kurzer, dicker Pfeiler mit einem rostroten Tuch. Etwas Flugsand liegt an den Rändern, nicht auf der Fahrbahn. Die Plattform unten ist flacher, dunkler Sandstein mit wenigen breiten Fugen, ruhig und eher dunkel.

Feste Maße (wie bei allen Planeten, Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve, nicht länger oder kürzer. Geländer, Pfeiler und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig (dünne bündige Fugen, feine Materialstruktur, dezente Randlichter in Blau). Keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach.
- y 1410–1688: hier liegen Anzeigen und Knöpfe, darum besonders ruhig und eher dunkel.
- y 0–110: hier liegt die Kopfleiste, dort keine wichtigen Details.
Lage, Form, Perspektive und Kamera der Brücke und der Plattform aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit im Spiel:
- Die Gegner dieser Welt sind hell: beige Bandagen, Sandstein, Rostrot und Gold. Die Fahrbahn muss deshalb deutlich dunkler und kühler sein (mitteldunkles Graubraun, leicht entsättigt), damit sich die Gegner gut abheben. Keine hellen Sandflächen auf der Fahrbahn. Eine dezente Mittelmarkierung ist erlaubt.
- Leuchtende Akzente gehören an Ränder, Geländer und in die Kulisse.
- Keine feinen, sich wiederholenden Muster auf Fahrbahn und Plattform (das Bild wird verkleinert und würde flimmern).
- Die Kulisse darf hell und sonnig sein, soll aber die Brücke nicht überstrahlen: Der Bereich direkt neben der Brücke ist etwas dunkler (Schatten von Felsen und Figuren).
- Keine Figuren, keine Gegner, keine lebenden Wesen, keine Schrift, keine echten Schriftzeichen oder Hieroglyphen, keine Logos, keine Knöpfe, keine Mauer. Keine echten Pyramiden oder bekannten Bauwerke. Nichts von anderen Spielen nachmachen.

Stil wie die bisherigen Planeten: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: das Schlachtfeld `desert_dunes.png`, PNG, genau 780 × 1688 Pixel, RGB ohne Transparenz. Falls die Bildgenerierung ein anderes Format liefert: ohne Verzerren skalieren und so zuschneiden, dass die Brücke wieder genau auf den Maßen liegt. Danach selbst prüfen: Linien der Schablone auf das Ergebnis legen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: das Planetensymbol `icon_desert_dunes.png`, 512 × 512 Pixel, transparenter Hintergrund: ein kleiner ockerfarbener Wüstenplanet mit sichtbaren Dünenstreifen und einem Sandsteinbogen am Rand, darum ein schmales, rostrotes Stoffband wie eine Bandage gewickelt, vorn ein goldener Reif mit blauem Stein. Motiv mittig mit etwa 8 % Rand, gut erkennbar auch bei 60 Punkten Breite. Klar anders als die Symbole von Sternenwüste und Tempelplanet.
~~~~

---

## M33: Drei Monster für Welt 33 (Boss: Mumie)

~~~~text
Referenzblatt „Wüste“ aus meinem 3D-Tower-Defense-Spiel fürs Handy, bitte öffnen und genau ansehen:
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Referenz/monster_blatt.png

Oben siehst du die zwei fertigen Bosse des neuen Planeten „Wüste“ (Motto Bandagen, Sandstein, Rost und Gold). Darunter stehen die sechs Körpertypen, auf denen meine Monster gebaut sind, dann als Stilvorlage umgestaltete Monster anderer Welten. Ganz unten siehst du sechs Wüsten- und Tempelmonster, die es im Spiel schon gibt.

Aufgabe: Entwirf die drei Monster der ersten Wüstenwelt. Ihr Boss ist die Mumie (der kleine Boss mit Bandagen, goldenem Stirnreif mit blauem Stein, rostrotem Schal und gelben Augen). Die Monster sind ihr Gefolge aus der Grabkammer. Jede Welt hat bei mir genau drei Monster: leicht, mittel und stark. Schlage zuerst für jedes Monster 3 unterschiedliche Konzepte in je 2 Sätzen vor und zeichne dann je das stärkste.

Die drei Monster und ihre Körpertypen. Die Bewegungen sind schon fertig und werden übernommen, darum muss jede Figur den Körperbau ihres Körpertyps im Blatt behalten (Anzahl und Lage von Beinen, Flügeln und Rumpf, ungefähre Proportionen). Nur das Aussehen ist frei:
- LEICHT, Körpertyp Schleimling: klein, rundlich, hüpft, keine Arme und keine Beine. Kommt in großen Gruppen, wirkt frech, nicht gefährlich. Idee: ein rundes Bandagen-Knäuel, aus dessen Wicklungen zwei große gelbe Augen gucken, oben ein kurzes, lustig abstehendes Bandagenende.
- MITTEL, Körpertyp Tentakler: fliegt mit genau zwei Flügeln, der Körper hängt darunter. Idee: ein bauchiger Tonkrug mit goldenem Rand und kleinem blauem Stein, aus dem zwei Augen schauen; die Flügel sind zwei breite, rostrote Stoffbahnen.
- STARK, Körpertyp Panzerkäfer: flach, breit, gepanzert, kriecht auf vier kurzen Beinen und ist langsam. Idee: eine wandelnde Schatztruhe oder ein flacher Sargdeckel als Rückenpanzer, mit Goldbeschlägen und blauen Steinen, die Beine kurz und in Bandagen gewickelt.
Die Ideen sind nur Anstöße. Wenn dir etwas Besseres einfällt, das zur Welt passt, nimm das.

Gemeinsamer Stil der Welt (wie die Mumie oben im Blatt):
- Breite, flache beige Bandagen mit weichen Kanten, dunkelbraune Grundfarbe darunter, rostroter Stoff, Gold und kleine lapisblaue Steine. Gelbe, schräge Leuchtaugen in einer dunklen Gesichtsmulde oder großen Comic-Augen.
- Schlichter als der Boss: Monster tragen keinen Stirnreif und keine Krone.
- Die drei Monster gehören sichtbar zusammen und zum Boss, dürfen ihm aber nicht zu ähnlich sehen: Keines ist eine kleine Kopie der Mumie. Jedes hat eine eigene Form und Silhouette.
- Deutlich anders als die vorhandenen Monster ganz unten im Blatt: keine grauen Steinköpfe mit Hörnern wie Hornling und Dünenwächter, kein stacheliger Sandpanzer wie der Nashornkäfer, kein türkisfarbener Käfer oder Steinkopf wie beim Tempelplaneten. Hauptfarben dieser Welt sind Beige, Rostrot, Dunkelbraun, Gold und Lapisblau, kein Türkis und kein Grau.
- Größenverhältnis: leicht ist etwa so groß wie der Kopf des Bosses, mittel etwas größer, stark breit und niedrig. Der Boss ist drei- bis viermal so hoch wie das leichte Monster.

Nachbau in Blender (sehr wichtig, die Figuren werden nachgebaut und auf die vorhandenen Skelette gesetzt):
- Aufbau aus klaren, großen Grundformen und runden Kanten, Detailgrad wie die Stilbeispiele im Blatt. Wenige, klar abgegrenzte Details statt vieler kleiner Teile.
- Bandagen als wenige breite, flache Bänder, nicht als viele dünne Röhren oder Seile. Kurze, breite Stoffenden statt Fransen.
- Nichts schwebt: Bandagen, Schmuck und Stoff sitzen fest am Körper. Keine dünnen, weit abstehenden Teile.
- Keine durchsichtigen oder gläsernen Körperteile, keine Partikel, kein Sand in der Luft, kein Rauch, keine frei fliegende Flüssigkeit.
- Runde, fließende Formen im freundlichen Comic-Stil, nicht eckig-kantig und nicht eklig (für Kinder ab 6 geeignet).

Weitere Vorgaben:
- Im Spiel sind die Monster nur 30 bis 60 Punkte groß und schräg von oben vorn zu sehen. Jedes braucht einen eindeutigen Umriss, ein gut lesbares Gesicht mit großen Augen und 2 bis 3 Hauptfarben plus einen Leuchtakzent.
- Die Fahrbahn dieser Welt ist mitteldunkles, kühles Graubraun. Die Monster müssen sich davon abheben: helle Bandagen, leuchtend gelbe Augen, Rostrot und Gold.
- Eigenständige Figuren, nichts von bekannten Spielen oder Filmen.

Stil: stilisiertes 3D-Spielmodell mit großen, ruhigen Formen, weiche glänzende Comic-Optik, weiches Studiolicht.

Ausgabe:
- Bild 1: Übersicht. Die drei Monster nebeneinander von schräg vorn, daneben klein die Mumie als Größenvergleich. Einfarbig grauer Hintergrund, kein Text.
- Danach je Monster ein Turnaround (Bild 2 leicht, Bild 3 mittel, Bild 4 stark): vorn, schräg vorn, Seite, hinten. Ganze Figur, einfarbig grauer Hintergrund, kein Text. Beim fliegenden Monster die Flügel ausgebreitet.
- Zum Schluss eine kurze Liste mit je einem Namensvorschlag auf Deutsch (ein Wort, kindgerecht) und einem Namensvorschlag für die Welt.
~~~~

---

## M34: Drei Monster für Welt 34 (Boss: Sandkoloss)

~~~~text
Referenzblatt „Wüste“ aus meinem 3D-Tower-Defense-Spiel fürs Handy, bitte öffnen und genau ansehen:
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Referenz/monster_blatt.png

Oben siehst du die zwei fertigen Bosse des neuen Planeten „Wüste“ (Motto Bandagen, Sandstein, Rost und Gold). Darunter stehen die sechs Körpertypen, auf denen meine Monster gebaut sind, dann als Stilvorlage umgestaltete Monster anderer Welten. Ganz unten siehst du sechs Wüsten- und Tempelmonster, die es im Spiel schon gibt.

Aufgabe: Entwirf die drei Monster der zweiten Wüstenwelt. Ihr Boss ist der Sandkoloss (der große Boss aus dunkelbraunem Stein mit sandfarbenen Platten, orangegelb leuchtenden Fugen, Krone mit orangem Stein und rostrotem Schal). Die Monster sind sein Gefolge. Jede Welt hat bei mir genau drei Monster: leicht, mittel und stark. Schlage zuerst für jedes Monster 3 unterschiedliche Konzepte in je 2 Sätzen vor und zeichne dann je das stärkste.

Die drei Monster und ihre Körpertypen. Die Bewegungen sind schon fertig und werden übernommen, darum muss jede Figur den Körperbau ihres Körpertyps im Blatt behalten (zwei Beine, zwei Arme, ungefähre Proportionen). Nur das Aussehen ist frei. Alle drei laufen auf zwei Beinen:
- LEICHT, Körpertyp Krabbler: kleiner, flinker Zweibeiner mit großem Kopf. Kommt in großen Gruppen, wirkt frech. Idee: ein kleiner Kieselwicht aus rundem Sandstein mit einem glimmenden orangen Riss und einem kurzen ockerfarbenen Halstuch.
- MITTEL, Körpertyp Zombie: mittelgroßer Zweibeiner, läuft mit vorgestreckten Armen. Idee: ein Dünenwanderer in rostrotem Kapuzenumhang (kurz, eng anliegend), unter der Kapuze nur zwei gelbe Augen, Unterarme in Bandagen, sandfarbene Schulterplatten.
- STARK, Körpertyp Brecher: großer, breiter Schläger mit dicken Armen, langsam und gepanzert. Idee: ein Riese aus sonnengetrockneten Lehmziegeln, zwischen den Ziegeln orangegelb leuchtende Fugen, ein breiter Ziegelkopf ohne Hals, rostrotes Tuch um die Hüfte.
Die Ideen sind nur Anstöße. Wenn dir etwas Besseres einfällt, das zur Welt passt, nimm das.

Gemeinsamer Stil der Welt (wie der Sandkoloss oben im Blatt):
- Dunkelbrauner Grundkörper, wenige große sandfarbene Platten mit runden Kanten, orangegelb leuchtende Fugen als Leuchtakzent, rostroter und ockerfarbener Stoff, gelbe Augen.
- Schlichter als der Boss: Monster tragen keine Krone.
- Die drei Monster gehören sichtbar zusammen und zum Boss, dürfen ihm aber nicht zu ähnlich sehen: Keines ist eine kleine Kopie des Sandkolosses. Jedes hat eine eigene Form und Silhouette.
- Deutlich anders als die vorhandenen Monster ganz unten im Blatt: keine grauen Steinköpfe mit Hörnern wie Hornling und Dünenwächter, kein türkis-beiger Steinwächter wie beim Tempelplaneten. Hauptfarben dieser Welt sind Dunkelbraun, Sandgelb, Rostrot und leuchtendes Orange, kein Türkis und kein Grau.
- Größenverhältnis: leicht reicht dem Boss etwa bis zum Knie, mittel bis zur Hüfte, stark ist fast so breit wie der Boss, aber niedriger.

Nachbau in Blender (sehr wichtig, die Figuren werden nachgebaut und auf die vorhandenen Skelette gesetzt):
- Jede Figur hat genau zwei Arme und genau zwei Beine mit Füßen.
- Aufbau aus klaren, großen Grundformen und runden Kanten, Detailgrad wie die Stilbeispiele im Blatt. Wenige große Platten statt vieler kleiner Steine.
- Nichts schwebt: Platten, Stoff und Bandagen sitzen fest am Körper. Kleidung liegt eng an oder ist kurz, damit beim Laufen keine Beine durch Stoff rutschen. Keine dünnen, weit abstehenden Teile.
- Leuchtfugen nur als schmale Linien zwischen großen Flächen, damit sie getrennt eingefärbt werden können.
- Keine durchsichtigen oder gläsernen Körperteile, keine Partikel, kein Sand in der Luft, kein Rauch, keine frei fliegende Flüssigkeit, keine Waffen in den Händen.
- Runde, fließende Formen im freundlichen Comic-Stil, nicht eckig-kantig und nicht eklig (für Kinder ab 6 geeignet).

Weitere Vorgaben:
- Im Spiel sind die Monster nur 30 bis 60 Punkte groß und schräg von oben vorn zu sehen. Jedes braucht einen eindeutigen Umriss, ein gut lesbares Gesicht mit großen Augen und 2 bis 3 Hauptfarben plus einen Leuchtakzent.
- Die Fahrbahn dieser Welt ist mitteldunkles, kühles Graubraun. Die Monster müssen sich davon abheben: helle Sandsteinplatten, leuchtende Fugen und Augen, Rostrot.
- Eigenständige Figuren, nichts von bekannten Spielen oder Filmen.

Stil: stilisiertes 3D-Spielmodell mit großen, ruhigen Formen, weiche glänzende Comic-Optik, weiches Studiolicht.

Ausgabe:
- Bild 1: Übersicht. Die drei Monster nebeneinander von schräg vorn, daneben klein der Sandkoloss als Größenvergleich. Einfarbig grauer Hintergrund, kein Text.
- Danach je Monster ein Turnaround (Bild 2 leicht, Bild 3 mittel, Bild 4 stark): vorn, schräg vorn, Seite, hinten. Ganze Figur in neutraler Haltung, Arme leicht vom Körper abgespreizt, einfarbig grauer Hintergrund, kein Text.
- Zum Schluss eine kurze Liste mit je einem Namensvorschlag auf Deutsch (ein Wort, kindgerecht) und einem Namensvorschlag für die Welt.
~~~~
