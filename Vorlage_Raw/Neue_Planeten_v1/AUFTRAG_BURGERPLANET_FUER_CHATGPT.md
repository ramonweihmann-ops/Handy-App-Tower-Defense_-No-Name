# Burgerplanet – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet 18 im Spiel (Level 171–180). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/`
- ChatGPT lädt die Bilder selbst dorthin hoch (Zweig `claude/monster-agent`) und ergänzt `LIESMICH_CLAUDE.md`.
- Reihenfolge: Schlachtfeld mit Symbol, dann nach dessen Freigabe die Mauer, dann Monster, Highlight, Boss-Ansichten. Der letzte Prompt
  kommt erst nach der Auswahl der Entwürfe. Sitzt die Mauer nicht sauber, wird sie nach dem Bild in Blender gebaut (`tools/mauern/`).
- Portal: kein Bild-Prompt. Das Boss-Porträt entsteht nach dem 3D-Bau aus dem fertigen Modell (Muster `tools/boss_portraits.py`), Vorschau nach
  `Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/`.

## Prompt 0 – Start: einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet ist der „Burgerplanet“. Die zwei Bosse sind fertig entworfen. Bitte entwirf dazu das Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Kleiner Boss „Burger-Bengel“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/burger_klein.webp
Großer Boss „Burgergigant“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/burger_gross.webp
Stil der vorhandenen Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zu den zwei Bossen: Brötchenorange, Käsegelb, Tomatenrot, Salatgrün, dunkles Rotbraun
- keines ist eine kleine Kopie der Bosse: kein ganzer Burger als Körper, keine Fahne, keine karierte Serviette
- handmodellierter 3D-Comic-Look, satte Farben, klare große runde Formen, darauf gezielte Details
- freches, lustiges oder grimmiges Comic-Gesicht mit großen Augen und dicken Brauen, kein Horror, nichts Ekliges
- die Fähigkeit muss man an der Figur sofort sehen
- völlig eigenständig: keine Ähnlichkeit mit Figuren, Logos oder Maskottchen von Restaurants, Marken, Filmen oder anderen Spielen
- keine Gurken (die bekommen einen eigenen Planeten)

Regeln für jedes Figurenbild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft, keine Tropfen, die sich lösen; Soße und Käse sitzen dick und fest am Körper
- keine dünnen, frei abstehenden Teile, die beim 3D-Bau abbrechen; lieber dick, kurz, rund und fest
- Zweibeiner in A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen und leer mit klar getrennten Fingern (außer der Prompt sagt, dass etwas gehalten wird), Beine hüftbreit, klare Lücken zwischen Armen, Beinen und Körper
- Maul geschlossen oder offen mit kräftigen, kurzen Zähnen

Pro Monster bitte zwei Entwürfe nebeneinander auf einem Bild, links „A“ (eher schlicht), rechts „B“ (mutiger, mehr Details). Fang noch nicht an, ich schicke die Aufträge einzeln.

Jeder Auftrag endet mit einem Abschnitt LIEFERUNG: Du lädst die fertigen Bilder selbst auf GitHub hoch (Repository ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name, Zweig claude/monster-agent, Ordner Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/). Sag mir jetzt kurz, ob du auf dieses Repository schreiben kannst.
```

## Prompt 1 – Schlachtfeld und Planetensymbol

```text
Bitte male das Schlachtfeld „Burgerplanet“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png
5. Der letzte neue Planet, die Wüste: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wueste_Planet_v1/desert_dunes.png

Thema: ein verrückter Imbiss-Planet bei warmem Abendlicht. Links und rechts liegen Hügel aus riesigen goldbraunen Brötchen mit Sesam, Felder aus dicken Pommes, die wie Getreide aus dem Boden wachsen, gewellte Salatwiesen und runde Tomatenfelsen. Dazwischen fließt ein breiter, zäher Käsefluss. Am Himmel, der von hellem Gelb am Horizont nach Pfirsichrosa übergeht, steht ein Mond, der wie eine Zwiebelscheibe geringelt ist. Fröhlich und appetitlich, nicht eklig (für Kinder ab 6 geeignet).

Damit sich der Planet unterscheidet: kein Sand und keine Felsen wie in der Wüste, keine Lava und keine Glut wie beim Lava-Asteroiden, kein Weltraumwirbel, kein schwarzes Loch. Salatgrün und Tomatenrot sind die zweiten Farben neben dem warmen Gelb.

Brücke und Plattform: breite, ruhige Platten aus dunklem Gusseisen wie eine Grillplatte, kühles Anthrazit mit leichtem Braunton. Die Geländer sind dicke goldbraune Brotkrusten mit einer schmalen Käsekante, in Abständen stecken kurze Holzspieße mit kleinen warmen Lampen. Die Plattform unten ist dieselbe Eisenplatte, flach und eher dunkel.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind hell und bunt (Orange, Gelb, Rot, Grün), die Fahrbahn muss deutlich dunkler und kühler sein. Keine feinen, sich wiederholenden Muster und keine dünnen Roststäbe (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von Marken, Restaurants oder anderen Spielen nachmachen.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: burger_planet.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_burger_planet.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus goldbraunem Brötchen mit Sesam, um die Mitte ein Ring aus Salat, Käse und Tomate. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.

WICHTIG – Designstruktur der bestehenden Planeten einhalten: Bild 4 ist der Maßstab. Der neue Planet soll aussehen, als gehöre er schon immer in diese Reihe. Gleicher Aufbau (Brücke mittig, Kulisse links und rechts, Himmel oben, ruhige dunkle Plattform unten), gleiches Raster der Fahrbahn aus wenigen breiten Platten mit Querfugen, gleich breite Geländer mit Lichtern in regelmäßigen Abständen, gleicher Malstil und Detailgrad. Neu sind nur Thema, Material und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: burger_planet.png, icon_burger_planet.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 2 – Mauer (erst nach dem abgesegneten Schlachtfeld)

```text
Das Schlachtfeld „Burgerplanet“ ist freigegeben. Jetzt brauche ich die Mauer dazu. Sie steht am unteren Ende der Brücke und wird von den Helden verteidigt. Die Gegner stehen dahinter, die Helden davor.

Bitte öffnen:
1. Das freigegebene Schlachtfeld aus diesem Auftrag: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/burger_planet.png (Zweig claude/monster-agent)
2. Schablone mit den Maßlinien: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_schablone.png
3. Lage der Mauer im Kampf, gelb ist der Platz: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_lage.png

Motiv: gestapelte, dicke Brötchenhälften als Mauerkörper, dazwischen je eine Lage Salat, Käse und dunkles Hacksteak, unten eine Kante aus dunklem Gusseisen. Als Aufbauten sechs kurze, dicke Holzspieße mit kleinen, warm leuchtenden Lampen. Lichtfarbe #ffc45a. Material und Licht passen zum Geländer der Brücke.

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: mauer_burger.png, vorschau_mauer_burger.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 3 – Frittling

```text
Monster 1: „Frittling“ – Burgerplanet · Welt 35 Frittenfelder (Level 171–175). Rolle: Schwarm (leicht).

Fähigkeit im Spiel: Kommt zu dritt angerannt. Er ist heiß aus der Fritteuse und setzt die Mauer in Brand.
Aussehen:
- eine einzelne, dicke, kurze Pommes als Körper: ein leicht gebogener, oben abgerundeter Klotz in Goldgelb mit knusprig braunen Kanten
- großes freches Gesicht in der oberen Hälfte, dicke braune Brauen, breites Grinsen
- auf dem Kopf ein dicker Klecks Ketchup wie eine Haartolle, fest angewachsen
- zwei kurze, dicke Ärmchen und Beinchen aus kleineren Pommes-Stücken
- an den Kanten schmale, orange glühende Streifen, damit man die Hitze sieht; keine Flammen
Körperbau: Zweibeiner, klein. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: frittling_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 4 – Zwiebelflatterer

```text
Monster 2: „Zwiebelflatterer“ – Burgerplanet · Welt 35 Frittenfelder (Level 171–175). Rolle: Normal, fliegend (mittel).

Fähigkeit im Spiel: Fliegt über die Bahn. Bei ihm muss ein Held weinen und macht kurz weniger Schaden.
Aussehen:
- ein dicker, goldbraun panierter Zwiebelring als Körper; die Mitte ist mit einer hellen Zwiebelscheibe gefüllt, darauf sitzt das Gesicht
- große, schadenfrohe Augen, dicke dunkelrote Brauen, schiefes Grinsen
- genau zwei Flügel aus dicken, gewellten Salatblättern, kräftig am Ansatz, weit ausgebreitet
- unten zwei kurze, dicke Greifärmchen aus Zwiebelstücken
- oben ein kleines, dickes Büschel Zwiebelgrün
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: zwiebelflatterer_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 5 – Käseklotz

```text
Monster 3: „Käseklotz“ – Burgerplanet · Welt 35 Frittenfelder (Level 171–175). Rolle: Beschützer (stark).

Fähigkeit im Spiel: Gibt Monstern in seiner Nähe einen Käseschild. Seine eigenen Löcher schmelzen langsam wieder zu.
Aussehen:
- ein breiter, schwerer Block aus gelbem Käse mit abgerundeten Kanten und wenigen großen, runden Löchern
- grimmiges Gesicht in der Mitte, dicke orangebraune Brauen, kräftiger Unterkiefer
- von oben läuft eine dicke Schicht geschmolzener Käse wie ein Umhang über die Schultern, fest am Körper
- dicke Arme, an beiden Unterarmen je eine große Käsescheibe wie ein Schild, eng anliegend
- kurze, stämmige Beine mit Füßen aus dunklem Brot
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: kaeseklotz_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 6 – Platztomate

```text
Monster 4: „Platztomate“ – Burgerplanet · Welt 36 Grillburg (Level 176–180). Rolle: Explodierer (leicht).

Fähigkeit im Spiel: Läuft zur Mauer und zerplatzt. Die Soße lässt die Fähigkeiten der Helden kurz langsamer laden.
Aussehen:
- eine pralle, runde Tomate, oben ein dicker grüner Blätterstern wie eine Strubbelfrisur
- aufgeblähte Backen und weit aufgerissene Augen, als würde sie gleich platzen, dicke dunkelrote Brauen
- zwei bis drei breite Risse in der Haut, die innen hell orange leuchten
- zwei kurze, dicke Beinchen, zwei winzige Stummelärmchen
- glänzende, glatte Haut in kräftigem Rot, unten etwas dunkler
Körperbau: runder Körper auf zwei kurzen Beinen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: platztomate_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 7 – Würstchenrenner

```text
Monster 5: „Würstchenrenner“ – Burgerplanet · Welt 36 Grillburg (Level 176–180). Rolle: Ansturm (mittel).

Fähigkeit im Spiel: Rennt die letzten Meter los und rammt die Mauer. Sein scharfer Senf setzt sie in Brand.
Aussehen:
- ein aufrechtes, dickes Würstchen, das in einem aufgeklappten Brötchen steckt wie in einer offenen Jacke
- entschlossenes Gesicht oben am Würstchen, Kopf leicht gesenkt, dicke Brauen, zusammengebissene Zähne
- ein breiter, wellenförmiger Streifen leuchtend orangegelber Senf von der Stirn bis zum Bauch, fest aufgelegt
- um die Stirn ein dickes Schweißband aus rotem Paprika
- kräftige Beine zum Rennen, große runde Füße aus Brotkruste, Arme aus Wurstgliedern
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: wuerstchenrenner_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 8 – Pfannenpanzer

```text
Monster 6: „Pfannenpanzer“ – Burgerplanet · Welt 36 Grillburg (Level 176–180). Rolle: Köder (stark).

Fähigkeit im Spiel: Hält viel aus und zieht mit seiner Pfanne die Schüsse der Helden auf sich.
Aussehen:
- ein massiger Kerl aus dunklem, gegrilltem Hacksteak mit breiten Grillstreifen
- er trägt vor Brust und Bauch eine große, runde, blank polierte Eisenpfanne, fest wie ein Brustpanzer angeschnallt; sie glänzt deutlich und ist der Blickfang
- als Helm ein umgedrehter kleiner Kochtopf mit zwei dicken Griffen
- grimmiges Gesicht unter dem Topfrand, große helle Augen, dicke Brauen
- Schulterplatten aus Topfdeckeln, Gürtel aus Salat, dicke Arme mit offenen, leeren Händen
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: pfannenpanzer_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 9 – Limobläser (Feature-Monster)

```text
Feature-Monster: „Limobläser“ – Burgerplanet, beide Welten (Level 171–180). Rolle: Beschützer.

Fähigkeit im Spiel: Er pustet mit seinem Strohhalm eine große Limoblase um das Monster vor ihm. Platzt die Blase, kleben alle Nachbarn kurz fest. (Die Blase macht das Spiel, bitte nicht mitzeichnen.)
Aussehen:
- ein lebendiger, dicker Getränkebecher in Rot und Creme mit breiten senkrechten Streifen, unten etwas schmaler als oben, ohne Schrift und ohne Logo
- oben ein runder, fester Deckel, aus dem ein sehr dicker, geknickter Strohhalm nach vorn ragt; er ist kurz und stabil wie ein Blasrohr und endet in einem breiten Ring
- aufgeblähte Backen, spitzer Mund, große schlaue Augen, dicke dunkelrote Brauen
- am Rand unter dem Deckel ein dicker Kranz aus orangefarbenem Limoschaum, fest am Becher
- auf dem Rücken eine dicke Zitronenscheibe wie ein Rucksack
- kurze Beine, dicke Arme, Hände offen und leer
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: limoblaeser_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 10 – Highlight: Ketchup-Rutsche (Vorschlag)

```text
Der Planet „Burgerplanet“ soll eine Besonderheit auf der Bahn bekommen: „Ketchup-Rutsche“. Auf der Bahn liegen Ketchup-Pfützen. Monster rutschen darauf ein Stück vor und liegen dann kurz auf dem Rücken. Bitte male die Teile, die man dafür auf der Bahn sieht. (Noch ein Vorschlag, ich entscheide nach den Bildern.)

Bitte öffnen: das freigegebene Schlachtfeld Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/burger_planet.png (Zweig claude/monster-agent) und so sieht der Kampf aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png

Jedes Teil einzeln, als eigenes Bild:
- ketchup_pfuetze.png: eine flache, dickflüssige Ketchup-Pfütze mit runden, welligen Rändern und zwei breiten Glanzlichtern
- ketchup_flasche.png: eine umgekippte, dicke rote Quetschflasche ohne Etikett und ohne Schrift, aus deren Öffnung ein dicker Klecks Ketchup liegt
- ketchup_spritzer.png: ein kleiner, runder Ketchup-Klecks mit drei dicken Ausläufern, für den Moment, in dem ein Monster ausrutscht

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: ketchup_pfuetze.png, ketchup_flasche.png, ketchup_spritzer.png, vorschau_highlight_burger.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 11 – Beide Bosse: Ansichten für den 3D-Bau

```text
Die zwei Bosse sind fertig entworfen und werden NICHT neu gestaltet. Ich brauche nur die Ansichten für Meshy (Bild zu 3D).

Kleiner Boss „Burger-Bengel“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/burger_klein.webp
Großer Boss „Burgergigant“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/burger_gross.webp
So sah das bei einem früheren Boss aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Bitte je Boss drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
burger_bengel_vorn.png, burger_bengel_links.png, burger_bengel_hinten.png
burger_gigant_vorn.png, burger_gigant_links.png, burger_gigant_hinten.png

- gleiche Figur, Farben, Schichten und Proportionen wie im Original, in allen drei Ansichten gleich groß
- A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten Fingern, Beine hüftbreit; in der Seitenansicht verdeckt der Arm nicht den Körper
- alle frei schwebenden Zutaten, Krümel und Lichter weglassen; Käse und Salat sitzen dick und fest am Körper
- die Fahnenstange kürzer und deutlich dicker, die Fahne dick wie eine feste Platte
- das Burgerzeichen auf Fahne und Gürtelschnalle bleibt so schlicht wie im Original und darf keinem Logo einer Restaurantkette ähneln
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 12 – Letzter Schritt: drei Ansichten der gewählten Monster

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Ein Monster nach dem anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Frittling: _
Zwiebelflatterer: _
Käseklotz: _
Platztomate: _
Würstchenrenner: _
Pfannenpanzer: _
Limobläser: _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
frittling, zwiebelflatterer, kaeseklotz, platztomate, wuerstchenrenner, pfannenpanzer, limoblaeser

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Zwiebelflatterer: genau zwei Flügel in allen Ansichten
Wenn du nicht alles auf einmal schaffst, mach nach jedem Monster weiter, sobald ich „weiter“ schreibe.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/burger_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```
