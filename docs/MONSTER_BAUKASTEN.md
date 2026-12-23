# Monster-Baukasten je Planet (Stand 16.12.2026)

Abgestimmt im Mockup „Monster-Baukasten je Planet“ (Kommentarrunde 16.12.2026).

**Kraftfeld (23.12.2026):** Ab Level 31 tragen alle Monster außer dem Boss ein Kraftfeld, das den Schaden je Sekunde begrenzt
(`GameData.FIELD_*`, `docs/BALANCE_LAUF_2026-12-23.md`).

**Im Spiel (Abenteuer):** Monster-Eigenschaften aller Welten 1–32 (`monster_traits.gd`, geprüft mit
`tests/baukasten_check.gd`) und die Boss-Fähigkeiten aller Welten 1–32 (`boss_skills.gd`, geprüft mit
`tests/boss_check.gd`: jeder Boss benutzt Haupt- und Wut-Fähigkeit, beide müssen wirken). Noch offen: Wüste
(Mumie, Sandkoloss) hat noch keine Welt; Planeten-Ereignisse; Feature-Monster.

Umsetzung der Boss-Fähigkeiten, wo der Text unten Spielraum lässt: Fähigkeiten etwa alle 12 s, ab halbem Leben
abwechselnd mit der Wut-Fähigkeit. Klone haben 8 % des Boss-Lebens und zählen nicht als Boss. Dunkelheit: hinten
(bis 45 % der Strecke) ist nichts zu treffen. Tempelfluch: die Super lädt 5 s lang nicht. Schwarzes Loch: 15 % der
geschluckten Treffer kommen als Welle an die Mauer (höchstens 6 s seines Schadens). Eier schlüpfen wie alle Samen
nach 5 s. Riesenwuchs wächst höchstens zweimal.

Jedes Monster = Stärke (leicht/mittel/stark) + **Rolle** + **Schadensart** + **Lebensart**. „Mauer“ = die Mauer vor den Helden, die heute schon Schaden nimmt.

## Katalog

### Rollen

| Name | Wirkung | Tipp |
|---|---|---|
| Normal | Läuft zur Mauer und greift an. |  |
| Schwarm | Kommt in kleinen Gruppen von 3, jedes Tier mit wenig Leben. | Flächenschaden lohnt sich. |
| Flitzer | Sehr schnell, läuft im Zickzack. | Schnelle Schüsse, Verlangsamen. |
| Explodierer | Leuchtet rot und explodiert an der Mauer. Wird er vorher abgeschossen, trifft die Explosion seine Nachbarn. | Früh abschießen – dann hilft er dir. |
| Träger | Trägt ein kleines Monster auf dem Rücken. Fällt er, springen zwei herunter. | Nicht zu nah an die Mauer kommen lassen. |
| Brüter | Bei 75 %, 50 % und 25 % Leben platzt ein kleines Monster aus Rücken oder Bauch. | Mit großem Schaden schnell durchbrechen. |
| Schütze | Bleibt etwa 5 m vor der Mauer stehen und schießt aus der Ferne. | Zuerst erledigen. |
| Werfer | Schleudert kleine Monster über die Bahn bis kurz vor die Mauer. | Zuerst erledigen. |
| Heiler | Heilt Monster in seiner Nähe (grüner Ring). | Zuerst erledigen. |
| Beschützer | Gibt Monstern in seiner Nähe einen Schild. | Zuerst erledigen. |
| Anführer | Monster in seiner Nähe laufen schneller. | Zuerst erledigen. |
| Wüterich | Unter halbem Leben doppelt so schnell. | Nicht halb angeschossen stehen lassen. |
| Ansturm | Rennt die letzten Meter, harter Aufprall an der Mauer. | Vorher abfangen. |
| Gräber | Gräbt sich ein (nicht angreifbar) und taucht weiter vorn wieder auf. | Erwischen, solange er oben ist. |
| Springer | Hüpft immer wieder ein Stück nach vorn. |  |
| Portalspringer | Verschwindet und taucht 5 m weiter vorn wieder auf. |  |
| Dieb | Klaut an der Mauer Munition aus dem Lager und läuft damit weg. Wer ihn erwischt, bekommt sie zurück. | Erwischen, bevor er flieht. |
| Köder | Zieht die Schüsse der Helden auf sich. | Flächenschaden trifft die anderen trotzdem. |

### Schadensarten

| Name | Wirkung | Tipp |
|---|---|---|
| Nahkampf | Schaden an der Mauer, solange er davor steht. |  |
| Fernschuss | Schaden aus der Ferne, ohne die Mauer zu erreichen. |  |
| Explosion | Einmal großer Schaden auf einen Schlag. |  |
| Gift | Trifft die Mauer (aus der Nähe oder per Schuss, je nach Monster); sie verliert danach noch einige Sekunden lang Leben, mehrere Treffer stapeln sich. |  |
| Brand | Setzt die Mauer in Brand und lässt vor ihr eine Feuerfläche zurück. |  |
| Frost | Die Helden schießen kurz langsamer: weniger Schüsse pro Sekunde und längeres Nachladen. Fähigkeiten und Super laden normal weiter. |  |
| Blitz | Betäubt einen Helden kurz (Sterne über dem Kopf, er schießt nicht). |  |
| Störung | Solange er lebt, laden Fähigkeiten und Super langsamer. |  |
| Fluch | Ein Held macht ein paar Sekunden weniger Schaden. |  |
| Munitionsraub | Nimmt Munition aus dem Lager. |  |

### Lebensarten

| Name | Wirkung | Tipp |
|---|---|---|
| Normal | Eine Lebensleiste. |  |
| Rüstung | Nimmt weniger Schaden (gibt es schon bei starken Monstern). | Durchschlagende Waffen. |
| Schale | Eigener blauer Balken über dem Lebensbalken, etwa halb so groß wie das Leben. Zuerst geht nur die Schale kaputt, erst danach sinkt das Leben. |  |
| Schild | Blockt Schaden und lädt sich nach einiger Zeit wieder auf. | Dauerfeuer. |
| Selbstheilung | Heilt sich langsam. | Nicht zwischendurch in Ruhe lassen. |
| Wiederkehr | Steht einmal mit halbem Leben wieder auf. |  |
| Teilung | Zerfällt beim Tod in zwei kleinere Monster. |  |
| Phase | Flackert und ist zeitweise nicht angreifbar. |  |
| Fliegend | Schwebt: Feuerflächen, Goldstaub und Schwerkraftfelder wirken nicht. | Direkte Schüsse. |
| Schwamm | Explosionen und Feuer machen nur halben Schaden. |  |

### Festlegungen aus der Abstimmung

- **Schale:** eigener (blauer) Balken über dem Lebensbalken mit etwa 50 % des Lebens; geht einmal kaputt, erst danach sinkt das Leben. **Schild** lädt sich wieder auf, **Rüstung** senkt dauerhaft jeden Treffer (normal etwa 35 %).
- **„Langsamer“** heißt immer: weniger Schüsse pro Sekunde und längeres Nachladen; Fähigkeiten und Super laden normal weiter (die bremst nur „Störung“).
- **Schwärme** kommen zu dritt.
- Viele Bosse betäuben schon – neue Boss-Fähigkeiten möglichst ohne Betäuben.

## Raumstation (Level 1–10)

**Eigenheit – Lernplanet:** Hier lernt man die Typen kennen: Jede neue Art kommt zuerst einzeln, mit kurzer Infokarte („Neu: Explodierer!“).

### Welt 1 · Schleim-Welt

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Schleimling | leicht | Normal | Nahkampf | Normal | Bleibt wie bisher – Einstieg. |
| Tentakler | mittel | Normal | Nahkampf | Normal | Bleibt wie bisher. |
| Panzerkäfer | stark | Normal | Nahkampf | Rüstung | Erste Rüstung, wie bisher. |

**Boss Schleimmutter:** Schleimteilung – Bei halbem Leben spaltet sie zwei große Schleime ab.  
**Wutphase ab halbem Leben:** Brut (sichtbar) – Spuckt alle paar Sekunden 3 Schleimlinge aus dem Mund – heute passiert das schon, aber man sieht es kaum.

### Welt 2 · Zombie-Kolonie

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Krabbler | leicht | Explodierer | Explosion | Normal | „Zünd-Krabbler“: jeder dritte leuchtet rot – erster Typ im Spiel. |
| Zombie | mittel | Träger | Nahkampf | Normal | Trägt einen Krabbler auf dem Rücken. |
| Brecher | stark | Wüterich | Nahkampf | Rüstung | Unter halbem Leben rennt er los. |

**Boss Zombie-Koloss:** Stampfer – Holt mit dem Fuß aus (roter Ring), stampft: Boden bebt, alle Helden 1,5 s betäubt.  
**Wutphase ab halbem Leben:** Zombiewelle – Reißt den Boden auf, 6 Krabbler kriechen heraus.

## Eiswelt (Level 11–20)

**Eigenheit – Feuer und Eis:** Frost-Monster lassen die Helden langsamer schießen, Lava-Monster setzen die Mauer in Brand.

### Welt 3 · Frostmond

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Frostknäuel | leicht | Schwarm | Nahkampf | Normal | Rollen zu dritt heran. |
| Eisschwinge | mittel | Schütze | Frost | Fliegend | Schießt Eiszapfen aus der Luft. |
| Gletscherpanzer | stark | Normal | Nahkampf | Schale | Eispanzer als Schale: blauer Balken mit etwa 50 % seines Lebens. Erst wenn das Eis zerbrochen ist, sinkt sein Leben. |

**Boss Frost-Yeti:** Eisatem – Atmet über einen Helden: 2,5 s im Eisblock eingefroren.  
**Wutphase ab halbem Leben:** Schneesturm – Alle Helden schießen 4 s lang 30 % langsamer.

### Welt 4 · Lava-Kolonie

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Glutwicht | leicht | Explodierer | Brand | Normal | Explodiert und lässt eine Feuerfläche vor der Mauer. |
| Schlackenwandler | mittel | Brüter | Brand | Normal | Aus seinen Rissen platzen Glutwichte. |
| Magmabrecher | stark | Normal | Nahkampf | Wiederkehr | Erstarrt zu Stein und bricht mit halbem Leben wieder auf. |

**Boss Magma-Golem:** Lavabrocken – Wirft aus der Ferne glühende Brocken auf die Mauer (Brand).  
**Wutphase ab halbem Leben:** Magmapanzer – Glüht 5 s lang auf und nimmt nur halben Schaden.

**Feature-Monster Schneeball-Roller** (Schwarm): Rollt über die Bahn und wird dabei größer – je weiter er kommt, desto mehr Leben und Schaden. Neues Modell.

**Feature-Monster Lavaball-Roller** (Schwarm): Das Gegenstück aus Lava (Welt 4): Rollt über die Bahn, wird dabei größer und hinterlässt eine glühende Spur. An der Mauer setzt er sie in Brand. Neues Modell.

## Wüstenaußenposten (Level 21–30)

**Eigenheit – Gift und Kristall:** Gift stapelt sich an der Mauer; Kristall-Monster tragen Schalen und Schilde.

### Welt 5 · Giftsumpf

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Giftkaulquappe | leicht | Schwarm | Gift | Normal | Kommen zu sechst aus dem Sumpf. |
| Moorschlurfer | mittel | Normal | Gift | Normal | Kein Fernangriff: Er läuft bis zur Mauer und schlägt zu. Jeder Schlag hinterlässt Säure, die die Mauer noch einige Sekunden weiter beschädigt – auch wenn er schon besiegt ist. |
| Pilzpanzer | stark | Brüter | Nahkampf | Rüstung | Sporen platzen auf – heraus kommen Kaulquappen. |

**Boss Giftkröte:** Giftwolke – Grüne Wolke über den Helden: 4 s lang 40 % weniger Schüsse pro Sekunde, auch das Nachladen dauert länger. Fähigkeiten und Super laden normal weiter.  
**Wutphase ab halbem Leben:** Froschsprung – Springt weit nach vorn, der Aufprall betäubt alle Helden 2 s.

### Welt 6 · Kristallhöhlen

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Splitterwicht | leicht | Explodierer | Explosion | Normal | Zerspringt in Kristallsplitter, die die Mauer treffen. |
| Glimmerflügler | mittel | Beschützer | Nahkampf | Fliegend | Gibt Monstern in der Nähe einen Kristallschild. |
| Drusenbrecher | stark | Normal | Nahkampf | Schale | Kristallschale als Schale: eigener Balken mit etwa 50 % seines Lebens. Erst wenn der Kristall zersplittert ist, sinkt sein Leben. |

**Boss Kristallkäfer:** Kristallpanzer – 4 s fast unverwundbar, sichtbare Kristallhülle.  
**Wutphase ab halbem Leben:** Splitterregen – Schießt einen Fächer aus Splittern auf die Mauer.

**Feature-Monster Giftpfeilschütze** (Schütze): Welt 5: Bleibt etwa 5 m vor der Mauer stehen und schießt Giftpfeile. Jeder Treffer vergiftet die Mauer einige Sekunden lang, mehrere Treffer stapeln sich. Neues Modell.

**Feature-Monster Spiegelkristall** (Köder): Welt 6: Lenkt jeden dritten Schuss auf sich und wirft ihn als Splitter zurück auf die Mauer. Neues Modell.

## Lava-Asteroid (Level 31–40)

**Eigenheit – Meteorschauer:** Ab und zu fallen Meteore auf die Bahn (Warnkreis vorher). Sie treffen Monster – mit Glück hilft dir der Planet.

### Welt 7 · Sternenwüste

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Hornling | leicht | Flitzer | Nahkampf | Normal | Flitzt im Zickzack. |
| Dünenwächter | mittel | Gräber | Nahkampf | Normal | Gräbt sich in den Sand und taucht weiter vorn wieder auf. |
| Nashornkäfer | stark | Ansturm | Nahkampf | Rüstung | Nimmt Anlauf und rammt die Mauer. |

**Boss Nashorn-Krieger:** Ansturm – Stürmt mit gesenktem Horn zur Mauer, harter Treffer.  
**Wutphase ab halbem Leben:** Kriegsruf – Alle Monster laufen 5 s schneller.

### Welt 8 · Nebelfelder

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Nebelirrlicht | leicht | Normal | Nahkampf | Phase | Flackert – jede fünfte Sekunde nicht angreifbar. |
| Geisterflatterer | mittel | Schütze | Fernschuss | Fliegend | Wirft Geisterkugeln aus der Luft. |
| Nebelhüne | stark | Beschützer | Nahkampf | Rüstung | Hüllt Monster hinter sich in Nebel: nicht zielbar, bis sie nah sind. |

**Boss Nebelgeist:** Nebelschleier – 2,5 s unsichtbar und nicht angreifbar.  
**Wutphase ab halbem Leben:** Spukgestalten – Ruft 3 Irrlichter, die sich auf die Helden stürzen (Frost).

**Feature-Monster Meteorreiter** (Explodierer): Taucht auf, wenn gerade eine große Gruppe Monster auf dem Feld ist, und rast auf seinem kleinen Meteor besonders schnell heran. Die Helden können ihn ganz normal abschießen. Schafft er es bis zur Mauer, explodiert er dort. Neues Modell.

## Nebelportal (Level 41–50)

**Eigenheit – Portale:** Kleine Portale öffnen sich mitten auf der Bahn: Monster tauchen nicht nur hinten auf.

### Welt 9 · Schattenreich

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Schattenwicht | leicht | Schwarm | Nahkampf | Phase | Schwarm, der kurz im Schatten verschwindet. |
| Schattenschleicher | mittel | Portalspringer | Nahkampf | Normal | Springt durch Schatten 5 m nach vorn. |
| Dornenbrecher | stark | Wüterich | Nahkampf | Rüstung | Unter halbem Leben doppelt so schnell. |

**Boss Schattenwesen:** Schattenklone – Zwei Schattenkopien mit wenig Leben – nur das echte Schattenwesen zählt.  
**Wutphase ab halbem Leben:** Dunkelheit – 3 s lang wird es dunkel, man sieht nur Monster nah an der Mauer.

### Welt 10 · Herz des Wurmlochs

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Sternenflatterer | leicht | Flitzer | Nahkampf | Fliegend | Fliegt schnell im Bogen. |
| Leerenwandler | mittel | Brüter | Nahkampf | Normal | Öffnet beim Treffer ein Mini-Portal, aus dem ein Monster fällt. |
| Sternenpanzer | stark | Normal | Nahkampf | Schild | Sternenschild, der sich wieder auflädt. |

**Boss Kristallriese:** Kristallregen – Kristalle fallen auf die Helden (Warnkreise) – wer getroffen wird, ist kurz betäubt.  
**Wutphase ab halbem Leben:** Wurmloch – Zieht alle Monster 3 m nach vorn.

**Feature-Monster Portalwächter** (Brüter): Trägt ein Portal auf dem Rücken; solange er lebt, kommt alle 2–3 s ein Monster daraus. Neues Modell.

## Dschungelmond (Level 51–60)

**Eigenheit – Wildwuchs:** Besiegte Ranklinge lassen einen Samen fallen. Wird er nicht weggeschossen, keimt nach 5 s ein neuer Rankling.

### Welt 11 · Rankendickicht

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Rankling | leicht | Schwarm | Nahkampf | Normal | Kommen in Büscheln. |
| Blütenschnapper | mittel | Schütze | Fernschuss | Normal | Spuckt Samen an die Mauer. Jeder Samen hat eigene Lebenspunkte und kann abgeschossen werden. Wird er nicht zerstört, wächst daraus nach 5 s ein Rankling. |
| Borkenkäfer | stark | Normal | Nahkampf | Schale | Rindenschale als Schale: eigener Balken mit etwa 50 % seines Lebens. Erst wenn sie zerbrochen ist, sinkt sein Leben. |

**Boss Urwaldriese:** Wurzelgriff – Wurzeln schießen aus dem Boden und halten einen Helden 3 s fest.  
**Wutphase ab halbem Leben:** Rankenschutz – Ranken wachsen um ihn: Schild für 5 s.

### Welt 12 · Blütenwipfel

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Rankling | leicht | Schwarm | Nahkampf | Normal | Wie in Welt 11. |
| Blütenschnapper | mittel | Heiler | Nahkampf | Normal | Blütenstaub heilt Monster in der Nähe. |
| Borkenkäfer | stark | Normal | Nahkampf | Selbstheilung | Heilt sich langsam. |

**Boss Urwaldriese:** Wurzelgriff – Wie in Welt 11, aber zwei Helden gleichzeitig.  
**Wutphase ab halbem Leben:** Wildwuchs – Heilt sich um 15 % und lässt 4 Ranklinge und 2 Blütenschnapper erscheinen.

**Feature-Monster Lianenschwinger** (Springer): Schwingt sich an Lianen in großen Sätzen über die Bahn. Neues Modell.

## Ozeanwelt (Level 61–70)

**Eigenheit – Flutwelle:** Alle 30 s rollt eine Welle über die Bahn: alle Monster sind 3 s schneller.

### Welt 13 · Korallenriff

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Blubberfisch | leicht | Explodierer | Explosion | Schwamm | Kugelfisch: bläst sich bei Treffern auf und platzt an der Mauer. |
| Quallenflieger | mittel | Normal | Blitz | Fliegend | Berührt die Mauer und betäubt den nächsten Helden 1 s. |
| Krabbenpanzer | stark | Normal | Nahkampf | Schale | Krebsschale als Schale: eigener Balken mit etwa 50 % seines Lebens. Erst wenn sie zerbrochen ist, sinkt sein Leben. |

**Boss Tiefseekrake:** Tentakelgriff – Ein Tentakel packt einen Helden: 2 s betäubt.  
**Wutphase ab halbem Leben:** Tintenwolke – Hinterer Teil der Bahn 4 s verdeckt – Schüsse dort machen halben Schaden.

### Welt 14 · Tiefseegraben

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Blubberfisch | leicht | Explodierer | Explosion | Schwamm | Wie in Welt 13. |
| Quallenflieger | mittel | Normal | Blitz | Fliegend | Wie in Welt 13. |
| Krakenschläger | stark | Werfer | Nahkampf | Rüstung | Schleudert Blubberfische bis kurz vor die Mauer. |

**Boss Tiefseekrake:** Tentakelgriff – Packt zwei Helden nacheinander.  
**Wutphase ab halbem Leben:** Tiefenruf – Ruft 4 Quallenflieger aus dem Wasser.

**Feature-Monster Seeigel** (Schwarm): Stachelkugel: wer sie trifft, bekommt kurz Stacheln zurück – der Held schießt 2 s langsamer. Neues Modell.

## Kristallplanet (Level 71–80)

**Eigenheit – Glanz:** Glitzernde Monster lenken Schüsse ab; Schalen und Schilde sind hier am häufigsten.

### Welt 15 · Rosenkristalle

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Glitzerling | leicht | Explodierer | Explosion | Normal | Glitzerbombe. |
| Rosenritter | mittel | Beschützer | Nahkampf | Rüstung | Rosenschild für Monster in der Nähe. |
| Juwelenkäfer | stark | Normal | Nahkampf | Teilung | Zerfällt in zwei Glitzerlinge. |

**Boss Juwelenschnecke:** Glitzerspur – Monster auf ihrer Spur laufen 30 % schneller.  
**Wutphase ab halbem Leben:** Juwelenhaus – Zieht sich ins Haus zurück: 5 s unverwundbar, heilt 10 %.

### Welt 16 · Glitzerschlucht

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Glitzerwicht | leicht | Dieb | Munitionsraub | Normal | Elster-Wicht: klaut Munition aus dem Lager. |
| Facettenfalter | mittel | Köder | Nahkampf | Fliegend | Spiegelflügel ziehen die Schüsse auf sich. |
| Goldbrecher | stark | Normal | Nahkampf | Rüstung | Schwere Goldrüstung: nimmt etwa 50 % weniger Schaden (normale Rüstung etwa 35 %). Lässt beim Tod extra Gold fallen. |

**Boss Edelsteingolem:** Splitterschuss – Schießt Edelsteinsplitter auf die Mauer.  
**Wutphase ab halbem Leben:** Edelsteinpanzer – Bekommt eine Schale aus Edelsteinen.

**Feature-Monster Kristallknospe** (Anführer): Welt 15: Eine riesige geschlossene Rosenknospe aus Kristall. Solange sie zu ist, wird ihre Schale alle 3 s etwas dicker. Schießt man sie rechtzeitig kaputt, zerfällt sie in harmlose Blütenblätter. Schafft sie es bis zur Feldmitte, blüht sie auf: Alle Monster in der Nähe bekommen einen Rosenschild und laufen 5 s lang schneller. Neues Modell.

**Feature-Monster Diamantdieb** (Dieb): Welt 16: Gräbt sich bis zur Mauer, klaut Munition und flieht. Wer ihn erwischt, bekommt doppelt zurück. Neues Modell.

## Sturmriese (Level 81–90)

**Eigenheit – Gewitter:** Blitze schlagen zufällig ein (Warnkreis). Sie treffen Monster und manchmal einen Helden.

### Welt 17 · Wolkenwirbel

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Gewittertropfen | leicht | Schwarm | Blitz | Normal | Gewittertropfen: kleiner Blitz an der Mauer. |
| Sturmflügler | mittel | Flitzer | Nahkampf | Fliegend | Fliegt schnell im Wind. |
| Donnerbrecher | stark | Normal | Blitz | Rüstung | Aufprall an der Mauer betäubt einen Helden. |

**Boss Sturmwolke:** Blitzschlag – Ein Blitz trifft einen Helden (Warnkreis): 1,5 s betäubt.  
**Wutphase ab halbem Leben:** Wirbelsturm – Schiebt alle Monster 3 m nach vorn und lässt zusätzlich 3 Gewittertropfen erscheinen.

### Welt 18 · Blitzfront

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Funkenwicht | leicht | Explodierer | Blitz | Normal | Kurzschluss: Explosion betäubt den nächsten Helden 1 s. |
| Blitzläufer | mittel | Flitzer | Nahkampf | Normal | Der schnellste Läufer im Spiel. |
| Donnerpanzer | stark | Normal | Nahkampf | Schild | Schild lädt sich im Gewitter wieder auf. |

**Boss Donnerriese:** Donnerladung – Lädt 3 s lang einen Riesenblitz auf, ein wachsender Ring zeigt die Ladung. Schaffen die Helden in der Zeit 10 % seines Lebens an Schaden, bricht die Ladung ab und er taumelt 2 s. Sonst schlägt der Blitz mit großem Schaden in die Mauer.  
**Wutphase ab halbem Leben:** Gewitterwolke – 6 s lang schlägt alle 2 s ein Blitz neben einem Helden ein.

**Feature-Monster Blitzableiter** (Köder): Zieht alle Blitz- und Kettenschüsse auf sich. Neues Modell.

## Schrottwelt (Level 91–100)

**Eigenheit – Reparatur:** Roboter und Schrottwesen reparieren sich gegenseitig, wenn sie nebeneinander laufen.

### Welt 19 · Schrotthalden

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Schrottwicht | leicht | Schwarm | Nahkampf | Normal | Schrotthaufen auf Beinen. |
| Rostschlurfer | mittel | Normal | Nahkampf | Teilung | Zerfällt in zwei Schrottwichte. |
| Schrottbrecher | stark | Normal | Nahkampf | Wiederkehr | Baut sich einmal wieder zusammen. |

**Boss Schrottkoloss:** Notreparatur – Bei 75 %, 50 % und 25 % Leben repariert er sich um 10 %.  
**Wutphase ab halbem Leben:** Schrottregen – Wirft Schrottwichte über die Bahn.

### Welt 20 · Robo-Fabrik

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Federbot | leicht | Springer | Nahkampf | Normal | Federbot: hüpft in großen Sätzen. |
| Drohnenflügler | mittel | Schütze | Fernschuss | Fliegend | Drohne schießt aus der Luft. |
| Panzerroboter | stark | Normal | Störung | Rüstung | Funkstörung: Fähigkeiten laden langsamer, solange er lebt. |

**Boss Fabrikmutter:** Fließband – Baut laufend Federbots.  
**Wutphase ab halbem Leben:** Überladung – Alle Roboter bekommen 5 s einen Schild.

**Feature-Monster Mechaniker-Bot** (Heiler): Repariert Roboter in seiner Nähe mit einem Schweißstrahl. Neues Modell.

## Wolkenstadt (Level 101–110)

**Eigenheit – Höhenwind:** Fliegende Monster sind hier besonders häufig – Feuerflächen und Bodenfallen helfen wenig.

### Welt 21 · Himmelsbrücken

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Federwicht | leicht | Schwarm | Nahkampf | Fliegend | Fliegen zu dritt heran, jedes mit wenig Leben. |
| Himmelsflatterer | mittel | Träger | Nahkampf | Fliegend | Trägt einen Federwicht in den Krallen und lässt ihn vor der Mauer fallen. |
| Wolkenwächter | stark | Normal | Nahkampf | Schild | Wolkenschild. |

**Boss Greifenwächter:** Sturzflug – Fliegt auf (nicht angreifbar) und landet 6 m vor der Mauer.  
**Wutphase ab halbem Leben:** Federsturm – Schießt einen Fächer aus Federn auf die Mauer.

### Welt 22 · Goldene Türme

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Glockling | leicht | Anführer | Nahkampf | Normal | Glockenklang: Monster in der Nähe laufen schneller. |
| Turmwächter | mittel | Schütze | Fernschuss | Normal | Schießt mit dem Bogen. |
| Turmpanzer | stark | Normal | Nahkampf | Schale | Turmschale als Schale: eigener Balken mit etwa 50 % seines Lebens. Erst wenn sie zerbrochen ist, sinkt sein Leben. |

**Boss Wolkeneule:** Schlafgesang – „Huhu“ – die Helden schlafen 2 s ein.  
**Wutphase ab halbem Leben:** Nachtflug – 3 s unsichtbar, taucht weiter vorn wieder auf und lässt dabei 2 Glocklinge erscheinen.

**Feature-Monster Ballonfahrer** (Träger): Ein Ballon mit drei Monstern im Korb. Platzt er, fallen alle drei herunter. Neues Modell.

## Sporenwelt (Level 111–120)

**Eigenheit – Sporen:** Besiegte Monster hinterlassen Pilze. Werden sie nicht weggeschossen, schlüpft nach 6 s ein Sporenwicht.

### Welt 23 · Pilzwald

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Bovistling | leicht | Explodierer | Frost | Normal | Platzt in eine Sporenwolke: Helden schießen 3 s langsamer. |
| Sporenflatterer | mittel | Brüter | Nahkampf | Fliegend | Lässt Sporen fallen, aus denen Bovistlinge wachsen. |
| Morchelpanzer | stark | Normal | Nahkampf | Selbstheilung | Heilt sich langsam. |

**Boss Pilzkönigin:** Sporenflug – Sporen landen überall auf der Bahn und werden zu Pilzmonstern.  
**Wutphase ab halbem Leben:** Pilzkrone – Heilt alle Pilzmonster auf dem Feld.

### Welt 24 · Sporennebel

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Sporenwicht | leicht | Schwarm | Gift | Normal | Giftige Sporenwolke an der Mauer. |
| Myzelwandler | mittel | Gräber | Nahkampf | Normal | Wächst unterirdisch und taucht vorn wieder auf. |
| Schwammbrecher | stark | Normal | Nahkampf | Schwamm | Saugt Explosionen und Feuer auf. |

**Boss Pilzriese:** Sporenstampfer – Beben (Helden 1 s betäubt) plus Giftwolke.  
**Wutphase ab halbem Leben:** Riesenwuchs – Wächst sichtbar und bekommt mehr Rüstung.

**Feature-Monster Pilzträger** (Träger): Trägt einen riesigen Pilz; fällt er, platzt der Pilz in 4 Sporenwichte. Neues Modell.

## Geistermond (Level 121–130)

**Eigenheit – Mondfinsternis:** Alle 40 s wird es dunkel: Geister sind 3 s unsichtbar.

### Welt 25 · Mondruinen (Kinderboss, seit 17.12.2026)

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Kerzenwicht | leicht | Explodierer | Brand | Normal | Läuft zur Mauer und zerplatzt dort; die Flamme leuchtet. |
| Mondmotte | mittel | Normal | Störung | Fliegend | Flattert über die Bahn und stört einen Helden. |
| Wasserspeier | stark | Springer | Nahkampf | Schale | Springt vor; Steinschale schützt erst sein Leben. |

**Kinderboss Mondgeistchen** (60 % Leben): Kleiner Mondsegen – heilt alle Monster um 5 %.  
**Wutphase ab halbem Leben:** Spukchen – die 3 zuletzt besiegten Monster kehren zurück.

### Welt 26 · Geisterhallen

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Geisterlein | leicht | Schwarm | Nahkampf | Wiederkehr | Geisterlein kommen einmal zurück. |
| Laternenflatterer | mittel | Heiler | Fluch | Fliegend | Heilt und verflucht einen Helden. |
| Steinritter | stark | Beschützer | Nahkampf | Rüstung | Hält den Schild vor die Monster hinter ihm. |

**Boss Mondgeist:** Mondsegen – Wie in Welt 25, plus Schild für 3 s.  
**Wutphase ab halbem Leben:** Spukheer – Wie in Welt 25.

**Feature-Monster Poltergeist** (Schütze): Wirft Gegenstände auf die Helden – wer getroffen wird, ist 1 s betäubt. Neues Modell.

## Tempelplanet (Level 131–140)

**Eigenheit – Tempelsäulen:** Säulen auf der Bahn decken Monster dahinter, bis sie vorbei sind.

### Welt 27 · Tempelschlucht (Kinderboss, seit 17.12.2026)

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Goldmünzling | leicht | Flitzer | Nahkampf | Teilung | Rollt schnell; zerfällt einmal in eine kleinere Münze. |
| Sphinxkätzchen | mittel | Anführer | Nahkampf | Normal | Macht Monster in der Nähe schneller. |
| Fackelwächter | stark | Normal | Brand | Rüstung | Fackel brennt Helden an; Rüstung schluckt Schaden. |

**Kinderboss Tempelkolösschen** (60 % Leben): Steinhaut – 2 s Schale, dann Beben: Helden 0,75 s betäubt.  
**Wutphase ab halbem Leben:** Tempelwache – ruft 1 Wächter (sieht in dieser Welt aus wie ein Fackelwächter).

### Welt 28 · Goldenes Heiligtum

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Skarabäus | leicht | Schwarm | Nahkampf | Normal | Wie in Welt 27. |
| Maskenflieger | mittel | Schütze | Fluch | Fliegend | Schießt Fluchpfeile. |
| Steinwächter | stark | Beschützer | Nahkampf | Schale | Schützt Monster hinter sich. |

**Boss Tempelkoloss:** Steinhaut + Beben – Wie in Welt 27.  
**Wutphase ab halbem Leben:** Tempelfluch – Die Super der Helden ist 5 s gesperrt.

**Feature-Monster Skarabäus-Königin** (Brüter): Legt beim Laufen Eier; nach 4 s schlüpfen Skarabäen, wenn man sie nicht zerschießt. Neues Modell.

## Schwarzes Loch (Level 141–150)

**Eigenheit – Schwerkraftwellen:** Alle 30 s laufen alle Monster 3 s doppelt so schnell.

### Welt 29 · Trümmerfeld (Kinderboss, seit 17.12.2026)

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Kometling | leicht | Explodierer | Nahkampf | Normal | Schlägt an der Mauer ein und zerplatzt in Eissplitter; der Schweif leuchtet. |
| Trümmerkrabbe | mittel | Ansturm | Nahkampf | Schale | Stürmt los; Schrottpanzer als Schale. |
| Sternenstaub-Golem | stark | Heiler | Nahkampf | Schwamm | Heilt Monster in der Nähe und saugt Schaden auf. |

**Kinderboss Schlundwächterchen** (60 % Leben): Schwarzes Löchlein – schluckt 1,5 s alle Schüsse und gibt die Hälfte als Welle an die Mauer weiter.  
**Wutphase ab halbem Leben:** Mini-Horizont – zieht alle Monster nach vorn, ohne sie schneller zu machen.

### Welt 30 · Schlund des Schwarzen Lochs

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Schattenkugel | leicht | Normal | Nahkampf | Teilung | Teilt sich einmal: groß → 2 klein (18.12.2026 von zweimal gesenkt, Level 147–150 waren sonst kaum zu gewinnen; die Kugel hat 40 % Leben, die Teile halben Schaden). |
| Leerenflügler | mittel | Portalspringer | Nahkampf | Fliegend | Springt durch die Leere. |
| Sternenpanzer | stark | Köder | Nahkampf | Schild | Wie in Welt 29. |

**Boss Schlundwächter:** Schwarzes Loch – Wie in Welt 29.  
**Wutphase ab halbem Leben:** Sternenfresser – Verschlingt 3 Monster in der Nähe und heilt sich dabei.

**Feature-Monster Sternenfresser** (Normal): Frisst andere Monster und wird dabei größer und stärker. Neues Modell.

## Schlangenhöhle (Level 151–160)

**Eigenheit – Gift überall:** Gift stapelt sich an der Mauer hier doppelt so schnell.

### Welt 31 · Schlangennest

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Schlüpfling | leicht | Schwarm | Gift | Normal | Frisch geschlüpft. |
| Haubenflatterer | mittel | Schütze | Gift | Fliegend | Spuckt Gift aus der Luft. |
| Schuppenpanzer | stark | Normal | Nahkampf | Wiederkehr | Häutung: streift die Haut ab und steht mit halbem Leben, aber ohne Rüstung wieder auf. |

**Boss Schlangenkönigin:** Giftspucke – Spuckt auf die Mauer (Gift stapelt sich).  
**Wutphase ab halbem Leben:** Eier legen – Legt 4 Eier; nach 4 s schlüpfen Schlüpflinge, wenn man sie nicht zerschießt.

### Welt 32 · Thron der Zauberin

| Monster | Stärke | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|---|
| Haubenwicht | leicht | Explodierer | Gift | Normal | Giftblase. |
| Zirkelzischer | mittel | Beschützer | Nahkampf | Normal | Zauberkreis gibt Monstern einen Schild. |
| Thronwächter | stark | Wüterich | Nahkampf | Rüstung | Unter halbem Leben doppelt so schnell. |

**Boss Schlangenzauberin:** Hypnose – Ein Held ist 3 s gebannt.  
**Wutphase ab halbem Leben:** Spiegelbilder – Zwei Kopien der Zauberin – nur eine ist echt.

**Feature-Monster Schlangenbeschwörer** (Werfer): Flötet und lässt Schlangen aus Körben über die Bahn springen. Neues Modell.

## Wüste (Planet 17, Level 161–170, Modelle gebaut, noch nicht im Spiel)

**Eigenheit – Sandsturm:** Im Sandsturm sind Monster im hinteren Teil der Bahn nicht angreifbar.

| Monster | Rolle | Schaden | Leben | Verhalten |
|---|---|---|---|---|
| Dünenflitzer | Flitzer | Nahkampf | Normal | Flitzt über die Dünen. |
| Schatzkrabbler | Dieb | Munitionsraub | Normal | Klaut Munition – oder lässt einen Schatz fallen. |
| Wickelwuschel | Normal | Nahkampf | Wiederkehr | Kleine Mumie, steht einmal wieder auf. |
| Krugflatterer | Träger | Nahkampf | Fliegend | Trägt einen Krug; zerbricht er, kommen 3 Skarabäen. |
| Siegelwandler | Beschützer | Nahkampf | Schild | Siegel-Schild für Monster in der Nähe. |
| Stampfwächter | Normal | Blitz | Rüstung | Stampft an der Mauer: ein Held kurz betäubt. |

**Boss Mumie:** Bandagenfessel – Wickelt einen Helden 3 s ein.  
**Wutphase:** Wiederkehr – Steht einmal mit halbem Leben wieder auf.

**Boss Sandkoloss:** Eingraben – Verschwindet im Sand und taucht weiter vorn auf.  
**Wutphase:** Sandsturm – Bahn 4 s verdeckt, Schüsse dort machen halben Schaden.

## Merkzettel für später (16.12.2026)

- **Welten 25/27/29 haben dieselben Monster und denselben Boss wie die jeweils folgende Welt** (25 = 26 Mondruinen/Geisterhallen, 27 = 28 Tempelschlucht/Goldenes Heiligtum, 29 = 30 Trümmerfeld/Schlund). Idee: In 25, 27 und 29 einen **„Kinderboss“** bauen, also eine kleinere, schwächere Form des Bosses der folgenden Welt, dazu einige andere Monster-Varianten. Hängt vom Meshy-Budget ab; später entscheiden.
- **Entschieden 17.12.2026** (Planungsseite „Kinderbosse und neue Monster · Welten 25, 27, 29“ freigegeben):
  - Welt 25: Kinderboss **Mondgeistchen** (Mondsegen 5 %, Wutphase: 3 zuletzt besiegte Monster kehren zurück) + Kerzenwicht (Explodierer · Brand · Normal), Mondmotte (Normal · Störung · Fliegend), Wasserspeier (Springer · Nahkampf · Schale).
  - Welt 27: Kinderboss **Tempelkolösschen** (Steinhaut 2 s + Beben 0,75 s, Wutphase: 1 Steinwächter) + Goldmünzling (Flitzer · Nahkampf · Teilung), Sphinxkätzchen (Anführer · Nahkampf · Normal), Fackelwächter (Normal · Brand · Rüstung).
  - Welt 29: Kinderboss **Schlundwächterchen** (Schwarzes Löchlein 1,5 s, halbe Welle; Wutphase: zieht Monster nach vorn, ohne Tempo) + Kometling (Explodierer · Nahkampf · Normal, schlägt an der Mauer ein und zerplatzt in Eissplitter), Trümmerkrabbe (Ansturm · Nahkampf · Schale), Sternenstaub-Golem (Heiler · Nahkampf · Schwamm).
  - Kinderbosse etwa 60 % Leben und 70 % Größe des großen Bosses. Welten 26/28/30 bleiben unverändert.
  - **Im Spiel seit 17.12.2026** (Skelette, Bewegungen, Einbau: `Vorlage_Raw/Kinderbosse_v1/bau/LIESMICH_CLAUDE.md`).
  - ChatGPT-Auftrag: `Vorlage_Raw/Kinderbosse_v1/AUFTRAG_FUER_CHATGPT.md`. Meshy etwa 360 Credits für 12 Figuren, erst nach Freigabe von Menge und Reihenfolge.

## Meshy-Budget

- Stand 16.12.2026: 561 Credits (351 monatlich, 210 dauerhaft).
- 17.12.2026: 12 Kinderboss-/Monster-Modelle für Welten 25/27/29 erzeugt (360 Credits, Rohmodelle in `Vorlage_Raw/Kinderbosse_v1/meshy_roh/`). Stand danach 201 Credits (dauerhaft); nächste Monats-Credits am 14.01.2027.
- 17.12.2026: Skelett aus der Meshy-API für 7 Zweibeiner (je 5 Credits, 35 Credits). Stand danach 166 Credits.
- 18 Feature-Monster × ca. 30 Credits ≈ 540 Credits. Für Kinderbosse und weitere Varianten in den Welten 25/27/29 reicht das erst mit den nächsten Monats-Credits.
- 20.12.2026: 5 Feature-Monster erzeugt (150 Credits) und 2 Zweibeiner per API geriggt (10 Credits); Stand danach 6 Credits.
  Die übrigen 13 Feature-Monster warten auf die neuen Credits (laut Nutzer am 14.01.2027 rund 1.000).

## Feature-Monster im Spiel (seit 20.12.2026)

| Welt | Feature-Monster | Stärke | Was es kann |
|---|---|---|---|
| 3 Frostmond | Schneeball-Roller | mittel | wird auf dem Weg größer: an der Mauer 1,8-faches Leben und 1,8-facher Schaden (`roller`) |
| 5 Giftsumpf | Giftpfeilschütze | mittel | bleibt vor der Mauer stehen und schießt Giftpfeile; Gift stapelt sich (`schuetze`, `gift`) |
| 19/20 Schrotthalden, Robo-Fabrik | Mechaniker-Bot | mittel | repariert Roboter in der Nähe mit Schweißstrahl (`heiler`, `weld`) |
| 21/22 Himmelsbrücken, Goldene Türme | Ballonfahrer | mittel | fliegt; platzt der Ballon, fallen drei leichte Monster der Welt heraus (`traeger`, `carry_n: 3`) |
| 27/28 Tempelschlucht, Goldenes Heiligtum | Skarabäus-Königin | stark | legt alle 4 s ein Ei (höchstens 4); nach 4 s schlüpft ein Skarabäus, wenn es nicht zerschossen wird (`eierleger`) |

Einbau: `GameData.WORLDS[…]["feature"]`, `GameData.world_feature`, `wave_spawns` (ersetzt ab Welle 2 einen
mittleren bzw. ab Welle 3 einen starken Gegner, in der letzten Welle der Level 4 und 5 einer Welt zwei; die Welle wird
nicht größer), Eigenschaften in `MonsterTraits.FEATURE`. Balance-Labor ohne Feature-Monster: `--ohne=feature`.

## Noch offene Fragen

- Sollen auch normale Monster Helden betäuben dürfen oder nur Bosse?
- Planeten-Ereignisse (Meteorschauer, Gewitter, Flutwelle, Mondfinsternis): ja oder nein?
- Dieb (Munitionsraub): passt das, oder ist es zu gemein?
- Welche Feature-Monster zuerst mit Meshy bauen: entschieden, fünf (siehe oben); der Rest ab 14.01.2027.
- Reihenfolge beim Einbau: Planet für Planet oder zuerst alle Bosse?
- Offene Rückfragen aus den Kommentaren: blauer Balken für alle Schalen; Lavaball-Roller; Schwärme später größer; Donnerladung (Welt 18); Kristallknospe (Welt 15); Keimzeit der Samen (5 s); Goldrüstung 50 %.
