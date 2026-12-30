# Gurkenwahnsinn – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet 19 im Spiel (Level 181–190). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/`
- ChatGPT lädt die Bilder selbst dorthin hoch (Zweig `claude/monster-agent`) und ergänzt `LIESMICH_CLAUDE.md`.
- Reihenfolge: Schlachtfeld mit Symbol, dann nach dessen Freigabe die Mauer, dann Monster, Highlight, Boss-Ansichten. Der letzte Prompt
  kommt erst nach der Auswahl der Entwürfe. Sitzt die Mauer nicht sauber, wird sie nach dem Bild in Blender gebaut (`tools/mauern/`).
- Portal: kein Bild-Prompt. Das Boss-Porträt entsteht nach dem 3D-Bau aus dem fertigen Modell (Muster `tools/boss_portraits.py`), Vorschau nach
  `Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/`.

## Prompt 0 – Start: einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet heißt „Gurkenwahnsinn“. Den Stil geben meine fertigen Boss-Bilder vor. Bitte entwirf dazu Schritt für Schritt Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Kleiner Boss „Gurkengöre“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gurke_klein.webp
Großer Boss „Gurken-Kommandant“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gurke_gross.webp
Stil der vorhandenen Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zum Boss dieser Welt, Farben: Neongrün, dunkles Gurkengrün, kräftiges Lila, helles Gelbgrün als Leuchten
- keines ist eine kleine Kopie eines Bosses: keine Zöpfe, keine Armkanonen, kein Gürtel mit runder Leuchtschnalle
- handmodellierter 3D-Comic-Look, satte Farben, klare große Formen, darauf gezielte Details
- freches, lustiges oder grimmiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror, nichts Ekliges
- die Fähigkeit muss man an der Figur sofort sehen
- völlig eigenständig: keine Ähnlichkeit mit Figuren aus anderen Spielen, Filmen oder von Marken

Regeln für jedes Figurenbild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft; Tropfen, Kristalle und Funken sitzen dick und fest am Körper
- keine dünnen, frei abstehenden Teile, die beim 3D-Bau abbrechen; lieber dick, kurz und fest
- keine wirklich durchsichtigen Teile: Glas und Kristall als feste, glänzende Fläche malen
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern (außer der Prompt sagt, dass etwas gehalten wird), Beine hüftbreit, klare Lücken zwischen Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Monster bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (eher schlicht), rechts „B“ (mutiger, mehr Details). Fang noch nicht an, ich schicke die Aufträge einzeln.

Jeder Auftrag endet mit einem Abschnitt LIEFERUNG: Du lädst die fertigen Bilder selbst auf GitHub hoch (Repository ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name, Zweig claude/monster-agent, Ordner Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/). Sag mir jetzt kurz, ob du auf dieses Repository schreiben kannst.
```

## Prompt 1 – Schlachtfeld und Planetensymbol

```text
Bitte male das Schlachtfeld „Gurkenwahnsinn“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png

Thema: das geheime Labor eines Gurkenvolks. Haushohe Einmachgläser mit leuchtend gelbgrünem Gurkenwasser stehen links und rechts wie Türme, darin schweben riesige Gurken und Dillzweige. Dazwischen dicke lila Rohre, runde Kessel und Holzfässer. Tief unter der Brücke liegt ein glimmendes grünes Becken. Der Hintergrund ist dunkles Pflaumenlila. Durchgeknallt und lustig, nicht gruselig.

Damit sich der Planet unterscheidet: kein Urwald, keine Ranken und keine Wasserfälle wie beim Dschungelmond, keine Pilze wie in der Sporenwelt, kein violetter Weltraumwirbel wie beim Nebelportal. Glas, Labor und Gurkenwasser machen den Planeten aus.

Brücke und Plattform: breite, ruhige Metallplatten in dunklem, mattem Pflaumenlila. Die Geländer sind lila Metallrahmen mit eingesetzten Glasröhren, in denen gelbgrünes Gurkenwasser sanft leuchtet. Die Plattform unten ist dieselbe Metallplatte, flach und dunkel.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind hell- und neongrün, die Fahrbahn bleibt deshalb dunkles, entsättigtes Lila ohne grüne Flächen. Keine feinen, sich wiederholenden Muster auf Fahrbahn und Plattform (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von anderen Spielen nachmachen. Für Kinder ab 6 geeignet.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: gurken_labor.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_gurken_labor.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus grünem Gurkenmuster mit dicken Noppen, der in einem runden Einmachglas mit lila Deckel steckt. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.

WICHTIG – Designstruktur der bestehenden Planeten einhalten: Bild 4 ist der Maßstab. Der neue Planet soll aussehen, als gehöre er schon immer in diese Reihe. Gleicher Aufbau (Brücke mittig, Kulisse links und rechts, Himmel oben, ruhige dunkle Plattform unten), gleiches Raster der Fahrbahn aus wenigen breiten Platten mit Querfugen, gleich breite Geländer mit Lichtern in regelmäßigen Abständen, gleicher Malstil und Detailgrad. Neu sind nur Thema, Material und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: gurken_labor.png, icon_gurken_labor.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 2 – Mauer (erst nach dem abgesegneten Schlachtfeld)

```text
Das Schlachtfeld „Gurkenwahnsinn“ ist freigegeben. Jetzt brauche ich die Mauer dazu. Sie steht am unteren Ende der Brücke und wird von den Helden verteidigt. Die Gegner stehen dahinter, die Helden davor.

Bitte öffnen:
1. Das freigegebene Schlachtfeld aus diesem Auftrag: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/gurken_labor.png (Zweig claude/monster-agent)
2. Schablone mit den Maßlinien: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_schablone.png
3. Lage der Mauer im Kampf, gelb ist der Platz: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_lage.png

Motiv: Glastanks in kräftigen lila Metallrahmen, innen leuchtet gelbgrünes Gurkenwasser mit wenigen großen Blasen (das Glas als feste, glänzende Fläche malen). Als Aufbauten sechs lila Metallpfosten mit runden, grün leuchtenden Kappen. Lichtfarbe #a6dc1f. Material und Licht passen zum Geländer der Brücke.

Format (genau einhalten, sonst passt die Mauer nicht auf die Brücke):
- 780 × 260 Pixel, PNG mit durchsichtigem Hintergrund. Geht das nicht sauber, dann einfarbig Magenta #ff00ff ohne Verlauf und ohne Schatten darauf.
- Das Bild ist der Ausschnitt y 940 bis 1200 des Schlachtfelds.
- Fuß der Mauer bei y = 228, gerade und waagerecht über die ganze Breite von 0 bis 780.
- Oberkante des Mauerkörpers etwa bei y = 160.
- Nur schmale Aufbauten, höchstens 6 bis 8 Stück, dürfen bis y = 110 reichen, damit man die Gegner dahinter noch sieht. Darüber ist alles durchsichtig.
- Unter y = 228 höchstens ein weicher Schatten bis 12 Pixel.
- Blick wie im Spiel: von vorn und leicht von oben, die Oberseite ist ein wenig zu sehen.

Stil: gleicher Malstil wie das Schlachtfeld, kräftige Formen, klare Kanten, Comic, nicht fotorealistisch. Mitteldunkel mit Leuchtakzenten, stabil und wertig, nicht überladen, damit Helden und Gegner klar hervorstechen. Keine Schrift, keine Logos, keine Figuren, keine Gesichter. Nichts von Marken oder anderen Spielen nachmachen.

Dazu eine Vorschau: die Mauer auf das ganze Schlachtfeld gelegt (780 × 1688, Mauerbild ab y = 940).

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: mauer_gurke.png, vorschau_mauer_gurke.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 3 – Gürkchen

```text
Monster: „Gürkchen“ – Gurkenwahnsinn · Welt 37 Einmachkeller (Level 181–185). Rolle: Flitzer (leicht).

Fähigkeit im Spiel: Flutscht sehr schnell im Zickzack heran und hinterlässt Säure an der Mauer.
Aussehen:
- ein winziges, krummes Gürkchen mit dicken Noppen, der Körper nach vorn geneigt wie beim Rutschen
- freches Grinsen, große gelbe Augen, dicke dunkelgrüne Brauen
- oben ein kurzes, dickes Stielende wie eine Haarspitze nach hinten
- glänzende, nasse Haut mit einem dicken, fest anliegenden Schleimklecks im Nacken
- zwei kurze Beine mit lila Rutschschuhen, kurze Ärmchen
Körperbau: Zweibeiner, klein. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: guerkchen_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 4 – Dillflatterer

```text
Monster: „Dillflatterer“ – Gurkenwahnsinn · Welt 37 Einmachkeller (Level 181–185). Rolle: Heiler, fliegend (mittel).

Fähigkeit im Spiel: Schüttelt Dill aus den Flügeln und heilt Monster in seiner Nähe.
Aussehen:
- eine kleine, runde Knubbelgurke als Körper
- genau zwei Flügel aus dichten, dicken Dillwedeln, jeder Flügel eine geschlossene, kräftige Form ohne feine Fäden
- ein breiter lila Halsring mit einem hellgrün leuchtenden runden Stein: so erkennt man den Heiler
- sanftes, aber verschlagenes Gesicht mit schweren Lidern
- unten zwei kurze, dicke Greifärmchen
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: dillflatterer_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 5 – Einmachpanzer

```text
Monster: „Einmachpanzer“ – Gurkenwahnsinn · Welt 37 Einmachkeller (Level 181–185). Rolle: Normal mit Schale (stark).

Fähigkeit im Spiel: Steckt in einem Einmachglas. Erst muss das Glas brechen, dann ist die Gurke dran. Seine Schläge hinterlassen Säure.
Aussehen:
- eine mürrische, dicke Gurke, die vom Hals bis zur Hüfte in einem bauchigen Einmachglas steckt
- das Glas als feste, glänzende, hellgrüne Hülle mit kräftigen Kanten und zwei breiten Sprüngen
- ein großer lila Schraubdeckel sitzt als Helm auf dem Kopf, Gesicht mit dicken Brauen darunter
- dicke grüne Arme durch zwei runde lila Metallringe im Glas, offene Hände
- kurze, stämmige Beine in lila Metallstiefeln
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: einmachpanzer_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 6 – Scheibling

```text
Monster: „Scheibling“ – Gurkenwahnsinn · Welt 38 Schleimlabor (Level 186–190). Rolle: Springer mit Teilung (leicht).

Fähigkeit im Spiel: Hüpft heran und zerfällt beim Besiegen in zwei Gurkenscheiben.
Aussehen:
- eine Gurke, die schon in vier dicke Scheiben geschnitten ist und wie ein wackeliger Stapel aufeinander sitzt, die Scheiben leicht versetzt, aber fest verbunden
- an den Schnittflächen sieht man hellgrünes Fruchtfleisch mit ein paar dicken Kernen
- aufgeregtes Gesicht auf der obersten dicken Scheibe, schielender Blick, breites Grinsen
- zwei kräftige, gebeugte Sprungbeine mit lila Schuhen, kurze Ärmchen
Körperbau: Zweibeiner, klein. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: scheibling_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 7 – Pipettenschütze

```text
Monster: „Pipettenschütze“ – Gurkenwahnsinn · Welt 38 Schleimlabor (Level 186–190). Rolle: Schütze (mittel).

Fähigkeit im Spiel: Bleibt vor der Mauer stehen und spritzt aus der Ferne. Fähigkeiten der Helden laden dadurch langsamer.
Aussehen:
- ein schmaler, aufrechter Gurken-Laborant mit dicker lila Schutzbrille
- sein Mund ist eine lange, dicke, gerade Pipette nach vorn, mit lila Metallring und grün leuchtender Spitze: so sieht man sofort, dass er schießt
- auf dem Rücken ein runder Tank mit Gurkenwasser, fest angeschnallt, mit einem dicken Schlauch eng am Körper
- kurzer lila Laborkittel mit wenigen großen Knöpfen
- Hände offen und leer
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: pipettenschuetze_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 8 – Fassgurke

```text
Monster: „Fassgurke“ – Gurkenwahnsinn · Welt 38 Schleimlabor (Level 186–190). Rolle: Ansturm mit Schwamm (stark).

Fähigkeit im Spiel: Rennt im Holzfass die letzten Meter los und rammt die Mauer. Das Fass dämpft Explosionen und Feuer.
Aussehen:
- eine bullige Gurke, die in einem dicken Holzfass steckt; oben schauen Kopf und Schultern heraus, unten die Beine
- das Fass aus breiten Holzbrettern mit zwei kräftigen lila Metallreifen, vorn eine dicke, runde Rammplatte
- aus dem Fassrand quillt gelbgrüner Schleim, dick und fest anliegend
- gesenkter Kopf, wütender Blick, dicke Brauen, breiter Unterkiefer
- kurze, sehr kräftige Beine, dicke Arme mit offenen Händen
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: fassgurke_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 9 – Schleimkanone (Feature-Monster)

```text
Feature-Monster: „Schleimkanone“ – Gurkenwahnsinn · beide Welten (Level 181–190). Rolle: Werfer.

Fähigkeit im Spiel: Zwei Gürkchen schieben eine Kanone und schießen kleine Monster nach vorn. Sind die Schieber besiegt, dreht sich die Kanone um und feuert nach hinten.
Aussehen:
- eine dicke, kurze Kanone aus lila Metall mit weiter Öffnung, innen gelbgrünes Leuchten, auf zwei breiten, dicken Rädern
- das Kanonenrohr ist wie ein aufgerissenes, freches Maul gestaltet, oben zwei runde Augenlampen
- links und rechts dahinter je ein kleines, angestrengtes Gürkchen, das mit beiden Händen fest an der Kanone schiebt (die Hände berühren die Kanone, das ist hier gewollt)
- ein runder Schleimtank oben auf dem Rohr, fest verbaut
Körperbau: Kanone auf zwei Rädern mit zwei Figuren, ein zusammenhängendes Stück. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: schleimkanone_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 10 – Highlight: Gurkenfässer (Vorschlag)

```text
Der Planet „Gurkenwahnsinn“ soll eine Besonderheit auf der Bahn bekommen: „Gurkenfässer“. Auf der Bahn stehen Fässer. Werden sie getroffen, spült das Gurkenwasser Monster ein Stück zurück. Bitte male die Teile, die man dafür auf der Bahn sieht. (Noch ein Vorschlag, ich entscheide nach den Bildern.)

Bitte öffnen: das freigegebene Schlachtfeld Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/gurken_labor.png (Zweig claude/monster-agent) und so sieht der Kampf aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png

Jedes Teil einzeln, als eigenes Bild:
- gurkenfass_ganz.png: ein dickes, stehendes Holzfass mit lila Metallreifen, oben schaut leuchtend gelbgrünes Gurkenwasser über den Rand
- gurkenfass_kaputt.png: dasselbe Fass aufgebrochen: auseinandergefallene Bretter, die Reifen am Boden, eine flache Pfütze Gurkenwasser
- gurkenwelle.png: eine breite, niedrige, dicke Welle aus gelbgrünem Gurkenwasser, die nach oben von der Mauer weg rollt, mit zwei Gurkenscheiben darin

Regeln:
- je 512 × 512 Pixel, PNG mit durchsichtigem Hintergrund, Teil mittig mit etwa 8 % Rand
- Blick schräg von oben wie im Spiel; flache Teile liegen perspektivisch richtig auf der Bahn
- Farben passen zum Planeten, heben sich aber klar von der dunklen Fahrbahn und von den Monstern ab
- große, einfache Formen: im Spiel nur etwa 40 bis 90 Punkte breit
- kein Boden, kein Schlagschatten, keine Schrift, keine Logos, keine Figuren, keine Gesichter
- gleicher gemalter Comic-Stil wie das Schlachtfeld

Dazu eine Vorschau: die Teile in Spielgröße auf das Schlachtfeld gelegt.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: gurkenfass_ganz.png, gurkenfass_kaputt.png, gurkenwelle.png, vorschau_highlight_gurke.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 11 – Boss-Ansichten für den 3D-Bau

```text
Diese Bosse sind fertig entworfen und werden NICHT neu gestaltet. Ich brauche nur die Ansichten für Meshy (Bild zu 3D).

Kleiner Boss „Gurkengöre“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gurke_klein.webp
Großer Boss „Gurken-Kommandant“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gurke_gross.webp
So sah das bei einem früheren Boss aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Bitte je Boss drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
gurkengoere_vorn.png, gurkengoere_links.png, gurkengoere_hinten.png
gurken_kommandant_vorn.png, gurken_kommandant_links.png, gurken_kommandant_hinten.png

- gleiche Figur, Farben und Proportionen wie im Original, in allen drei Ansichten gleich groß
- alle frei schwebenden Teile, Strahlen, Funken und Bodenlichter weglassen
- Gurkengöre in A-Pose: Kanone fest in der einen Hand am abgespreizten Arm, die andere Hand offen; Zöpfe dick und kompakt
- Gurken-Kommandant in A-Pose: beide Armkanonen schräg nach unten vom Körper weg, ohne Laserstrahl
- Schleimtropfen nur dort, wo sie dick und fest am Körper hängen
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 12 – Letzter Schritt: drei Ansichten der gewählten Figuren

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Eine Figur nach der anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Gürkchen: _
Dillflatterer: _
Einmachpanzer: _
Scheibling: _
Pipettenschütze: _
Fassgurke: _
Schleimkanone: _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
guerkchen, dillflatterer, einmachpanzer, scheibling, pipettenschuetze, fassgurke, schleimkanone

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Dillflatterer: genau zwei Flügel in allen Ansichten
- Tanks und Fässer auch von hinten vollständig zeigen
Wenn du nicht alles auf einmal schaffst, mach nach jeder Figur weiter, sobald ich „weiter“ schreibe.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/gurke_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```
