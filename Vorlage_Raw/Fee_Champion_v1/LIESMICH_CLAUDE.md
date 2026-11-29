# Weiße Fee – Bildvorlagen und Blender-Bauanleitung

## Auftrag und verbindliche Referenzen

Neue Heldin für „Station am Wurmloch“, schlank, kompakt, freundlich, in der vorhandenen Comicgrafik. Dieses Paket enthält Bildentwürfe und eine Bauanleitung, **kein fertiges Blender-Modell und keine bereits geprüfte Spielintegration**.

1. `01_gesamtbild_freigegeben.png`: vom Nutzer freigegebene Hauptreferenz für Proportionen, Charakter und Farben. Frühere langbeinige oder besonders gedrungene Fassungen nicht verwenden.
2. `02_ansichten_vorn_seite_hinten.png`: ergänzende Vorder-, Seiten- und Rückansicht auf einem Blatt.
3. `03_haare_und_haarbluete_details.png`: separates Haarblatt mit Kopfansichten, Dutt und Haarblüte.
4. `04_kleid_schmuck_fluegel_details.png`: Brustblüte, Armreif, Kleid, einzelnes Rockblatt, Schuh und Flügelansatz.

Die ergänzenden Bilder sind generierte Konstruktionshilfen, keine geometrisch synchronisierten Renderansichten. Bei Widersprüchen hat Bild 01 Vorrang für die Silhouette; die unten festgelegten Stückzahlen und Befestigungen gelten für den Bau. Rückseite und verdeckte Bauteile sind gestalterisch ergänzt, nicht aus einem bestehenden Modell vermessen. Die seitliche Darstellung zeigt die Flügelflächen zur Lesbarkeit zu breit: in Blender echte dünne Flügel mit korrekter seitlicher Projektion bauen.

## 1. Maßsystem und Proportionen zuerst

Blender: Z oben, Blick nach -Y, X seitlich. Ausgangsmaß H = 2,00 Einheiten vom Schuhboden bis zum höchsten Haarpunkt einschließlich Dutt; das ist eine Modellierkonvention, keine festgelegte Größe im Spiel. Schwebende Höhe später über die Figurwurzel animieren, nicht in das Netz einbauen. Vor dem Bau vorhandenes Heldenskelett und Exportkonventionen im Repository prüfen.

Die folgenden Werte sind **empfohlene Startmaße**, keine Messwerte eines fertigen Modells. Sie bilden die freigegebene kompakte Silhouette näherungsweise ab. Nicht für jede Ansicht getrennt skalieren.

| Landmarke | Höhe relativ zu H | bei H=2,00 |
| --- | --- | --- |
| Schuhboden | 0,00 | 0,00 |
| Knöchel | 0,09–0,11 | 0,18–0,22 |
| Knie | 0,28–0,31 | 0,56–0,62 |
| Hüftgelenke, unter dem Rock verborgen | 0,49–0,52 | 0,98–1,04 |
| unterster Rockblattrand | 0,40–0,43 | 0,80–0,86 |
| natürliche Taille | 0,57–0,60 | 1,14–1,20 |
| Schultergelenke | 0,72–0,74 | 1,44–1,48 |
| Kinn | 0,77–0,79 | 1,54–1,58 |
| Schädeloberkante ohne Dutt | 0,95–0,97 | 1,90–1,94 |
| höchster Haarpunkt | 1,00 | 2,00 |

Kopfbreite ohne Ohren etwa 0,23–0,25 H, Schulterbreite etwa 0,21–0,23 H, Hüftbreite etwa 0,14–0,16 H, Rockbreite etwa 0,28–0,31 H. Diese stilisierte Fee darf einen größeren Kopf als eine reale Erwachsene haben, aber nicht erneut Kopf und Dutt vergrößern. Der Dutt bleibt kompakt. Schlanke gerundete Gliedmaßen statt extrem dünner Stäbchen; Ober- und Unterschenkel ähnlich lang. Arme so abstimmen, dass entspannte Fingerspitzen ungefähr den oberen bis mittleren Oberschenkel erreichen.

**Erster Prüfschritt:** graue Figur ohne Schmuck, neutrale Haltung, orthografisch von vorn und von der Seite. Gegen Bild 01 vergleichen. Noch keine Detailarbeit, solange Kopf, Torso, Rock und Beine nicht zusammenpassen. Die bisherige Schleife aus isoliertem Beinkürzen und anschließend riesigem Kopf vermeiden: alle Längen gemeinsam abstimmen.

## 2. Objektaufbau

Empfohlene getrennte Bauteile: `Body`, `Head`, `Eyes`, `Brows`, `HairCap`, `HairFringe_01..03`, `HairSide_L/R`, `HairBun`, `HairFlower`, `DressBase`, `DressPetal_01..06`, `ChestFlower`, `Cuff_L/R`, `Shoe_L/R`, `WingUpper_L/R`, `WingLower_L/R`.

Körper und Kleidung mit sauberen Gelenkschleifen bauen. Verdeckte Körperflächen unter geschlossenem Oberteil können entfernt werden; an Rocköffnung und Gelenken genügend Reserve lassen. Einzelteile dürfen in ihrer Befestigungszone kontrolliert ineinanderlaufen, aber keine sichtbaren schwebenden Ansätze haben. Keine unzähligen kleinen Kugeln und kein globales Remesh über alle Details.

## 3. Kopf, Gesicht und Comicaugen

Kopf aus rundlichem Schädel und weich anschließender kurzer Kinnpartie, kleine plastische Nase, freundlicher geschlossener Mund. Ohren seitlich mit breiter Wurzel, kurzer gerundeter Spitze und einer flachen inneren Mulde. Keine spitzen langen Elfenohren.

Augen: zwei dunkelviolette vertikale Ovale direkt auf dem Gesicht. Kein großes weißes Anime-Augenfeld, keine realistische Iris. Größe pro Auge ungefähr 0,13–0,16 Kopfbreiten breit und 0,25–0,30 Kopfhöhen hoch; im Bildvergleich anpassen. Als leicht gewölbte flache Geometrie oder sauber auf die Gesichtsoberfläche gelegte Maske bauen. Kleiner violetter Helligkeitsverlauf und ein großer plus ein sehr kleiner Glanzpunkt reichen. Glanzpunkte als Textur ausführen, nicht als frei schwebende Kugeln. Obere Lidkante dunkel, ein kurzer äußerer Wimpernansatz; Brauen als zwei kleine weiße/lavendelfarbene flache Bögen. Keine Haarfasern.

## 4. Haare – besonders sorgfältig nach Bild 03

### Anordnung und Seitenfestlegung

Dutt und Haarblüte sitzen **anatomisch rechts oben hinten**: in der Vorderansicht links im Bild, in der Rückansicht rechts. Bei Blender-Blick -Y entspricht das der negativen X-Seite. Diese Seite nicht versehentlich zwischen Ansichten spiegeln.

### Haarkappe

Eine zusammenhängende, geschlossene Kappe folgt dem Schädel. Untere Kante hinter den Ohren bis zum oberen Nacken, vorn unter dem Pony verborgen. Mit wenigen großen Flächen und gerundeten Kanten beginnen. Im Hinterkopf zwei bis drei breite flache Strähnenzüge zum Dutt hin formen; sie sind ruhige Rinnen/Erhebungen und keine einzelnen dicken aufgelegten Würste. Die Kappe muss unter allen Strähnen geschlossen bleiben.

### Pony und Seitensträhnen

Drei breite Vordersträhnen: eine dominante seitlich verlaufende Ponyfläche und zwei kleinere überlappende Begleitflächen. Breite, im Ansatz eingesenkte Wurzeln; mittig leicht gewölbter Rücken; zum Ende flacher und schmaler, aber stumpf gerundet. Keine Hakenhörner, keine gleichförmigen Rundschläuche, keine messerscharfen Spitzen. Den Schwung zunächst als breite Bandfläche mit wenigen Querschnitten bauen, anschließend Dicke geben und glätten. Vorderkante des Ponys läuft über der Brauenlinie und lässt beide Augen frei.

Je eine kurze seitliche Strähne vor dem Ohr endet ungefähr am Kinn. In der Seitenansicht etwas Abstand zum Gesicht lassen, ohne einen frei schwebenden Ansatz. Diese Strähnen bleiben starr am Kopf und dürfen bei Kopfneigung nicht in Hals oder Schulter stechen. Keine zusätzliche freie Antennenlocke hinzufügen.

### Dutt

Kompakter schräger Ellipsoid, Durchmesser ungefähr 0,43–0,50 Kopfbreiten, Dicke ungefähr 0,25–0,32 Kopfbreiten. Er überlappt die Haarkappe sichtbar am Ansatz. Aus einem zusammenhängenden Grundvolumen mit drei bis vier breiten schräg gedrehten Wülsten modellieren. Die Trennrillen sind breit und flach; keine einzelnen Seile, keine filigranen Haarstränge. Die größte Erhebung bleibt innerhalb der festgelegten Gesamthöhe H. Erst den Dutt bauen, dann die Blüte an seiner vorderen äußeren Seite befestigen.

### Umsetzung

Quads, großzügige Kontrollschleifen und eine moderate Unterteilung. Kleine Rundungen mit Bevel, nicht durch sehr viele primitive Kugeln erzeugen. Haarform zuerst unter neutralem Material prüfen; Lichtkanten nicht als Ersatz für Geometrie aufmalen. Material perlweiß, Schatten nur blasslavendel. Keine echte Fell-/Haarsimulation nötig.

## 5. Haar-Blumenstecker

Exakt **fünf** breite rundliche weiße Blütenblätter, radial um eine ovale goldene Mitte. Ein Blatt leicht nach oben orientiert, die anderen gleichmäßig verteilt; kleine Abweichungen in Drehung vermeiden mechanische Perfektion. Blätter als flache konvexe Tropfen mit stumpfer Spitze und eingezogenem Ansatz modellieren, keine kugelförmigen Perlen. Alle fünf Ansätze verschwinden unter der Mitte.

Blütendurchmesser ungefähr 0,42–0,48 Kopfbreiten. Blattdicke ungefähr 6–10 Prozent des Blütendurchmessers. Zentraler Stein ungefähr ein Viertel bis ein Drittel des Blütendurchmessers: glatt gewölbtes goldgelbes Oval, kein facettierter Kristall. Darum ein schmaler geschlossener Goldrand. Hinter der Blüte eine kleine flache verdeckte Rückplatte, direkt in den Dutt eingesetzt. Der Stecker hat keinen sichtbaren Stiel oder schwebenden Abstand. Alle Teile starr an `Head`.

## 6. Brust-Blumenstecker

Ebenfalls **fünf** weiße rundliche Blütenblätter, dieselbe Formfamilie wie im Haar, aber etwas flacher und kleiner. Durchmesser ungefähr 0,10–0,12 H. Mitte auf dem oberen Brustbein, unterhalb der Trägeransätze, oberhalb der Taille. Blätter liegen als geschlossene dekorative Rosette auf dem Oberteil und reichen nicht in Hals oder Achsel.

Fassung und gewölbter goldgelber Stein wie bei der Haarblüte. Eine flache verdeckte Rückplatte folgt der Brustoberfläche. An die Brustbewegung binden, nicht an Hals oder Kopf. Keine Broschennadel oder Drahtmechanik modellieren. In der Seitenansicht darf die ganze Rosette nur wenig auftragen; Gesamttiefe als Startwert 0,012–0,020 H. Schmuck nicht in den Körper schieben, aber auch nicht frei davor schweben lassen.

## 7. Armreife

Pro Handgelenk ein geschlossener weißer Ring mit ovaler Innenöffnung und **zwei** breiten Blütenblattlappen außen auf dem Handrücken/Unterarm. Der Ring ist ein echtes Band mit Dicke, kein kugeliger Torus. Innenweite an das tatsächliche Handgelenk anpassen, ungefähr 5–8 Prozent Reserve. Bandbreite etwa 0,018–0,025 H; Dicke etwa 0,003–0,005 H. Lappen jeweils etwa 0,035–0,045 H lang, mit breitem festem Ansatz und gerundeter Spitze.

Die Lappen zeigen Richtung Unterarm, nicht zwischen die Finger. Ring und Lappen starr dem Unterarm zuordnen; Gelenkspalt zur Hand freihalten. Bei Handbeugung kontrollieren, dass Handrücken und Handfläche nirgends durch den Reif gehen. Links und rechts spiegeln, gleiche Form und Material.

## 8. Kleid: geschlossenes Grundkleid und sechs Rockblätter

Das Grundkleid ist ein zusammenhängendes blickdichtes Oberteil mit zwei schmalen Schulterträgern, einer weichen Taille und einem kurzen geschlossenen Innenrock. Vorne und hinten geschlossen. Keine sichtbare Unterhose/Shorts, keine offenen Spalten im Schritt. Auch von schräg unten und während der Animation muss die innere Abdeckung funktionieren; dafür eine zurückgesetzte blickdichte Innenfläche modellieren. Nicht bloß lose Blätter über einen nackten Körper hängen.

Träger als flache breite Bänder entlang der Schulter, ungefähr 0,018–0,025 H breit. Sie laufen vom oberen Vorderteil über die Schulter zum Rücken. Kein dünner Faden und keine tief einschneidende Kante. Weiße Brustblüte sitzt vor dem Vorderteil.

**Sechs** große Rockblätter: eines vorn, eines hinten, je zwei seitlich. Je ein breiter Ansatz an der Taille, unten stumpf-rund zulaufend. Zwischen Nachbarblättern etwa 10–20 Prozent Überdeckung; keine zusätzliche zweite Reihe kleiner Blätter. Im Detailbild können durch die Überdeckung mehr Konturen sichtbar erscheinen: nicht jede Kontur als zusätzliches Blatt interpretieren.

Die Blätter folgen einer leicht aufgefächerten Glockenform, sind als flache gewölbte Schalen ausgeführt und besitzen eine dünne abgerundete Kante. Startdicke 0,004–0,007 H. Keine schweren massiven Blöcke. Vorder- und Hinterblatt können minimal tiefer reichen als Seitenblätter. Der Rocksaum bleibt deutlich oberhalb der Knie und folgt der freigegebenen Gesamtansicht.

Oberteil an Torso, Rockbasis überwiegend an Becken binden. Seitliche Blätter bei Bedarf mit geringer Oberschenkelgewichtung oder je einem einfachen Rockknochen führen. Keine Stoffsimulation voraussetzen. Hüftbeugung begrenzen oder Rock mitführen, sodass die Oberschenkel nicht durch die Blätter stoßen. Übergang an der Taille bleibt geschlossen.

## 9. Schuhe

Geschlossene kleine weiße Feenschuhe mit runder Spitze, flacher Sohle und dezenter Ferse. Keine hohen Absätze; die seitliche Keilwirkung im Detailbild ist nicht als hoher Absatz zu übernehmen. Am oberen Spann zwei kleine Blattlappen als Wiederholung der Armreife. Alle Teile an den jeweiligen Fuß binden. Kein freier schwebender Knöchelring.

## 10. Flügel

Exakt vier Lappen: oben zwei größere, unten zwei kleinere. Je Körperseite ein gemeinsamer fester Wurzelbereich hinter dem Schulterblatt. Gesamtspannweite als Startwert 0,52–0,58 H, entsprechend Bild 01 im Gesamtbild prüfen. Oberer Flügel rundlich länglich, unterer kürzer und breiter. Die Wurzeln liegen am Rücken, nicht an den Oberarmen. Arme können unabhängig bewegt werden.

Flügel als opake dünne leicht gewölbte Platten mit geschlossener gerundeter Kante bauen, Startdicke 0,003–0,006 H. Keine gläsernen oder transparenten Materialien erforderlich. Je Lappen wenige helle geschwungene Adern als Textur; sie müssen nicht als separate Röhren modelliert werden. Die Kontur darf etwas heller sein. Kein starker Emissionsschein.

Für den Flügelschlag je Seite eine Wurzel, bei Bedarf obere und untere Lappen separat. Kleine gegenläufige Bewegungen der unteren Lappen erlauben; niemals in Kopf, Dutt, Arme oder Kleid schlagen. Den sichtbaren Spalt zwischen Flügel und Kopf erhalten. Von hinten oben besonders prüfen, da dies im Spiel wichtig ist.

## 11. Materialvorgaben

Richtwerte für Grundfarben, unter neutralem Licht an Bild 01 abstimmen:

| Teil | Grundfarbe | Ausführung |
| --- | --- | --- |
| Haar und Blüten | #F5F0FA | perlweiß, sehr sanfte Lavendelschatten |
| Kleid und Schuhe | #F2EDF7 | weiß, wenig Glanz, keine flächig violette Farbe |
| Flügel | #EAE5F7 | opakes Perlmutt, helle Adern |
| Schattenakzent | #C9BDDF | sparsam als Vertiefung, kein Vollflächenlack |
| Augen | #382052 | dunkles Oval mit leichtem Verlauf und Glanzpunkten |
| Goldrand | #DDA52B | Metall, gerundete Kanten |
| Goldgelbe Mitte | #F4C34F | gewölbter Stein, weicher Glanz |

Rauheit als Startwert Haar 0,40–0,55, Stoff 0,60–0,75, Blüten 0,45–0,60, Gold 0,25–0,35. Metallwert nur für Fassung, nicht für weiße Teile. Kein starkes Bloom; die Figur soll auch ohne Nachbearbeitung funktionieren. Hautfarbe aus dem freigegebenen Bild übernehmen. Spielbeleuchtung separat gegenprüfen.

## 12. Bewegungen, Export und Prüfungen

Zuerst vorhandene Knochenbenennung und Exportabläufe des Projekts übernehmen. Die Fee braucht Kopf, Torso, zwei Arme mit Händen, zwei Beine mit Füßen sowie Flügelwurzeln. Keine automatisch erzeugte Bezeichnung als verbindlich annehmen. Haar und Haarblüte komplett starr am Kopf; Brustblüte starr an Brust; Armreife an Unterarme; Schuhe an Füße.

Schweben als kleine Bewegung der Wurzel, dezente Beinbeugung und ruhiger Flügelschlag. Eine konkrete Waffe oder Fähigkeit ist hier noch nicht festgelegt: keinen Schussmechanismus, keine Muzzle-Position oder Spezialeffekte erfinden. Aktionen nach Rücksprache mit bestehender Spiellogik ergänzen.

Als Arbeitsziel ca. 12.000–18.000 Dreiecke für die ganze Figur und möglichst wenige Materialplätze, anschließend auf das aktuelle Projektbudget abstimmen. Das ist ein Ziel, kein bereits geprüftes Ergebnis. Flügeladern, Augenverlauf und kleine Schatten als Textur; Konturen und große Blätter als Geometrie. Eine Texturgröße von 1024² ist ein sinnvoller Ausgangspunkt, sofern die aktuelle Pipeline nichts anderes verlangt.

Vor Übergabe echte Blender-Renderansichten anfertigen: vorne, Seite, hinten und hinten oben, jeweils neutral beleuchtet. Außerdem Kopf-/Dutt-Nahaufnahme, Brustblüte und Handgelenk mit angewinkelter Hand. Erst im Graumodell Proportionen prüfen, dann Materialfarben, zuletzt Animation.

Abnahmecheck:
- Zwei Arme, zwei Beine, fünf Finger je Hand, vier Flügellappen.
- Kopf und Dutt wirken nicht übergroß; Beine kompakt, aber nicht erneut verkürzt bis zu Babyproportionen.
- Beide Blüten besitzen fünf Blätter; beide Armreife zwei Blattlappen; Rock sechs große Blätter.
- Keine sichtbaren Shorts, keine offenen Rockspalten, kein Körperdurchtritt beim Beugen.
- Keine schwebenden Haaransätze, kein Dutt auf wechselnden Seiten.
- Hände berühren die Armreife nicht bei maximaler vorgesehener Beugung.
- Flügel berühren Kopf, Arme und Kleid in keiner Animationsphase.
- Weiß bleibt unter Eiswelt- und Raumdockbeleuchtung als Weiß lesbar.
- Figur bei Handygröße betrachten: Gesicht, Blüten und Silhouette bleiben erkennbar.
- GLB erneut importieren, Texturen, Achsen, Maßstab, Aktionen und Gewichtung prüfen; Ergebnisse dokumentieren.

## Übergabestatus

Bild 01 ist gestalterisch freigegeben. Bilder 02–04 sind neu ergänzte Bauhilfen. Noch kein Blender-Modell gebaut, keine Dreiecke gemessen, keine Rigging- oder Animationsprüfung durchgeführt. Claude soll zunächst ein neutrales Proportionsmodell zum Vergleich rendern, bevor er die Einzelteile detailliert ausarbeitet.
