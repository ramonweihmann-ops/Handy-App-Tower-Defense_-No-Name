# Minotauruswelt – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet 22 im Spiel (Level 211–220). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/`
- ChatGPT lädt die Bilder selbst dorthin hoch (Zweig `claude/monster-agent`) und ergänzt `LIESMICH_CLAUDE.md`.
- Reihenfolge: Schlachtfeld mit Symbol, dann nach dessen Freigabe die Mauer, dann Monster, Highlight, Boss-Ansichten. Der letzte Prompt
  kommt erst nach der Auswahl der Entwürfe. Sitzt die Mauer nicht sauber, wird sie nach dem Bild in Blender gebaut (`tools/mauern/`).
- Portal: kein Bild-Prompt. Das Boss-Porträt entsteht nach dem 3D-Bau aus dem fertigen Modell (Muster `tools/boss_portraits.py`), Vorschau nach
  `Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/`.

## Prompt 0 – Start: einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet heißt „Minotauruswelt“. Den Stil geben meine fertigen Boss-Bilder vor. Bitte entwirf dazu Schritt für Schritt Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Großer Boss „Minotaurus“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/minotaurus_gross.webp
Stil der vorhandenen Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zum Boss dieser Welt, Farben: heller, warmer Stein, kräftiges Magenta, dunkles Purpur, goldene Ringe, rosa Leuchten
- keines ist eine kleine Kopie eines Bosses: keine großen geschwungenen Kristallhörner, kein Muskelkörper mit leuchtender Brust, kein Nasenring als Hauptmerkmal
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

Jeder Auftrag endet mit einem Abschnitt LIEFERUNG: Du lädst die fertigen Bilder selbst auf GitHub hoch (Repository ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name, Zweig claude/monster-agent, Ordner Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/). Sag mir jetzt kurz, ob du auf dieses Repository schreiben kannst.
```

## Prompt 1 – Schlachtfeld und Planetensymbol

```text
Bitte male das Schlachtfeld „Minotauruswelt“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png

Thema: ein uraltes Steinlabyrinth, das bis zum Horizont reicht. Links und rechts sieht man von schräg oben in endlose, verwinkelte Gänge aus hellen, warmgrauen Steinmauern, manche Mauern sind eingestürzt, in den Ritzen glimmt Magenta. Vereinzelt stehen runde Steintürme mit goldenen Ringen und Schalen mit rosa Licht. Der Himmel ist eine pinke bis purpurne Dämmerung mit einem großen, blassen Mond. Wuchtig und geheimnisvoll.

Damit sich der Planet unterscheidet: keine rosa Kristallzacken und keine schwebenden Inseln wie beim Kristallplaneten, keine goldenen Klippen und Wasserfälle wie beim Tempelplaneten, keine grünen Ruinen wie beim Geistermond, kein Lichtwirbel. Die Gänge des Labyrinths machen den Planeten aus.

Brücke und Plattform: große, glatt getretene Steinplatten in dunklem, kühlem Purpurgrau. Die Geländer sind niedrige, helle Labyrinthmauern mit dicken goldenen Ringen, in den Fugen ein schmales Magentaleuchten. Die Plattform unten ist derselbe dunkle Stein, flach und ruhig.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind hell und magenta, die Fahrbahn bleibt deshalb dunkel, kühl und ohne Magentaflächen. Keine feinen, sich wiederholenden Muster auf Fahrbahn und Plattform (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von anderen Spielen nachmachen. Für Kinder ab 6 geeignet.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: minotaurus_welt.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_minotaurus_welt.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus hellem Stein, in dessen Oberfläche ein einfaches, breites Labyrinthmuster geschnitten ist, die Gänge leuchten magenta, darum ein dicker Goldring. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.

WICHTIG – Designstruktur der bestehenden Planeten einhalten: Bild 4 ist der Maßstab. Der neue Planet soll aussehen, als gehöre er schon immer in diese Reihe. Gleicher Aufbau (Brücke mittig, Kulisse links und rechts, Himmel oben, ruhige dunkle Plattform unten), gleiches Raster der Fahrbahn aus wenigen breiten Platten mit Querfugen, gleich breite Geländer mit Lichtern in regelmäßigen Abständen, gleicher Malstil und Detailgrad. Neu sind nur Thema, Material und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: minotaurus_welt.png, icon_minotaurus_welt.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 2 – Mauer (erst nach dem abgesegneten Schlachtfeld)

```text
Das Schlachtfeld „Minotauruswelt“ ist freigegeben. Jetzt brauche ich die Mauer dazu. Sie steht am unteren Ende der Brücke und wird von den Helden verteidigt. Die Gegner stehen dahinter, die Helden davor.

Bitte öffnen:
1. Das freigegebene Schlachtfeld aus diesem Auftrag: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/minotaurus_welt.png (Zweig claude/monster-agent)
2. Schablone mit den Maßlinien: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_schablone.png
3. Lage der Mauer im Kampf, gelb ist der Platz: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_lage.png

Motiv: große, helle, abgerundete Felsblöcke mit schmalen, magenta glühenden Rissen, davor eng anliegende dicke Goldringe. Als Aufbauten sechs stumpfe Steinzinnen mit goldenem Band. Lichtfarbe #ff7be0. Material und Licht passen zum Geländer der Brücke.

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: mauer_mino.png, vorschau_mauer_mino.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 3 – Rempelkalb

```text
Monster: „Rempelkalb“ – Minotauruswelt · Welt 43 Irrgarten (Level 211–215). Rolle: Ansturm mit Wiederkehr (leicht).

Fähigkeit im Spiel: Rennt los und rempelt die Mauer. Wird es besiegt, steht es einmal wieder auf.
Aussehen:
- ein kleines, tapsiges Stierkalb aus runden, hellen Steinen mit magentafarbenen Flecken
- viel zu großer Kopf, zwei winzige, stumpfe Hörnchen
- ein Verband aus dickem, hellem Stoff um die Stirn und eine Beule: es ist schon oft gegen Wände gelaufen
- trotziger Blick, dicke Brauen, kurzer dicker Schwanz
- ein goldener Fußring
Körperbau: Vierbeiner mit genau vier kurzen Beinen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: rempelkalb_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 4 – Fadenflatterer

```text
Monster: „Fadenflatterer“ – Minotauruswelt · Welt 43 Irrgarten (Level 211–215). Rolle: Köder, fliegend (mittel).

Fähigkeit im Spiel: In seinem Garn verheddern sich die Schüsse der Helden. Solange er lebt, laden Fähigkeiten langsamer.
Aussehen:
- ein großes, rundes Garnknäuel aus dicken, magentafarbenen Fäden als Körper, die Fäden als breite, feste Wülste
- genau zwei Flügel aus hellem Stein wie kleine, dicke Mauerstücke
- mitten im Knäuel ein freches Gesicht mit großen Augen
- oben steckt eine dicke, kurze goldene Spule
- ein einziges kurzes, dickes Fadenende unten, eng am Körper
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: fadenflatterer_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 5 – Wandwandler

```text
Monster: „Wandwandler“ – Minotauruswelt · Welt 43 Irrgarten (Level 211–215). Rolle: Beschützer mit Wiederkehr (stark).

Fähigkeit im Spiel: Ein Stück Labyrinthmauer auf Beinen. Er schützt Monster hinter sich und baut sich einmal wieder auf.
Aussehen:
- ein breites, hohes Mauerstück aus großen, hellen Steinblöcken mit abgerundeten Kanten, oben zwei stumpfe Zinnen
- in der Mitte ein grimmiges Steingesicht, Augen magenta leuchtend, dicke Brauen aus Steinbalken
- zwischen den Blöcken breite, magenta leuchtende Fugen
- zwei sehr dicke Arme aus Steinblöcken mit offenen Händen, kurze, breite Beine
- ein großer goldener Eisenring hängt eng anliegend an der Seite
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: wandwandler_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 6 – Disteling

```text
Monster: „Disteling“ – Minotauruswelt · Welt 44 Stierarena (Level 216–220). Rolle: Schwarm (leicht).

Fähigkeit im Spiel: Kommt zu dritt. Wen er pikst, der macht kurz weniger Schaden.
Aussehen:
- eine kugelige, freche Distel: runder, dunkelpurpurner Körper mit kurzen, dicken, stumpfen Stacheln
- oben ein dicker, dichter, magentafarbener Blütenschopf wie eine Sturmfrisur
- zwei dicke, gezackte helle Blätter als Arme
- breites Grinsen mit einem Zahn, große Augen, dicke Brauen
- kurze Steinfüße mit kleinen Goldringen
Körperbau: Zweibeiner, klein. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: disteling_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 7 – Hornbläser

```text
Monster: „Hornbläser“ – Minotauruswelt · Welt 44 Stierarena (Level 216–220). Rolle: Anführer (mittel).

Fähigkeit im Spiel: Sein Horn macht Monster in der Nähe schneller und verunsichert einen Helden.
Aussehen:
- ein drahtiger Widder aus hellem Stein mit eng eingerollten, dicken Hörnern
- sein Mund ist fest an einem großen, dicken, gebogenen Blashorn aus Gold, das er mit einer Hand hält (das ist hier gewollt), die Öffnung zeigt nach vorn und leuchtet magenta
- aufgeblähte Backen, zusammengekniffene Augen
- kurzer magentafarbener Umhang als dicke, feste Form, breiter Goldgürtel
- die andere Hand offen und leer, Hufe als Füße
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: hornblaeser_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 8 – Arenastier

```text
Monster: „Arenastier“ – Minotauruswelt · Welt 44 Stierarena (Level 216–220). Rolle: Wüterich mit Rüstung (stark).

Fähigkeit im Spiel: Unter halbem Leben wird er wild und doppelt so schnell. Sein Aufprall betäubt kurz einen Helden.
Aussehen:
- ein bulliger Büffelkrieger mit tief sitzendem Kopf und breitem Nacken, Körper aus dunklem Purpurstein
- kurze, dicke, nach unten gebogene helle Hörner, eines davon abgebrochen
- goldene Arena-Rüstung: eine große Schulterplatte, runder Brustpanzer mit Labyrinthmuster in wenigen breiten Linien
- dampfende Nüstern nur durch rosa Leuchten angedeutet, wilde Augen
- offene, leere Hände, breite Hufe
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: arenastier_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 9 – Wegweiser (Feature-Monster)

```text
Feature-Monster: „Wegweiser“ – Minotauruswelt · beide Welten (Level 211–220). Rolle: Anführer.

Fähigkeit im Spiel: Schickt Monster auf die andere Seite der Bahn. Trifft man ihn hart genug, zeigt sein Pfeil nach hinten und alle laufen kurz zurück.
Aussehen:
- ein lebendiger, alter Wegweiser: dicker, heller Steinpfosten als Körper
- oben ein großer, dicker Holzpfeil als Kopf, der zur Seite zeigt, vorn darauf ein verwirrtes, schlaues Gesicht mit einer hochgezogenen Braue; keine Schrift auf dem Pfeil
- darunter zwei kleinere, dicke Pfeilbretter als Arme, die in verschiedene Richtungen zeigen
- dicker Goldring um den Pfosten, magenta leuchtende Risse
- zwei kurze, stämmige Steinfüße
Körperbau: Zweibeiner, schmal. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: wegweiser_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 10 – Kleiner Boss: Labyrinthling

```text
Kleiner Boss: „Labyrinthling“ – Minotauruswelt · Welt 43 Irrgarten (Level 211–215).
Er gehört zum großen Boss dieses Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/minotaurus_gross.webp
Bitte genau im Stil dieses Bildes: gleiche Farben, gleiche Materialien, gleiches Leuchten, aber eine eigene, kleinere und jüngere Figur, keine verkleinerte Kopie.

Fähigkeiten im Spiel: Er lässt eine Hälfte der Bahn zumauern, sodass sich alle Monster auf der anderen drängen. In der Wut prallt er wie eine Kugel zwischen den Geländern hin und her, jeder Aufprall kostet ihn selbst Leben.
Aussehen:
- ein junger, stämmiger Minotaurus aus hellen Steinen und Magenta, runder und kompakter als der große, etwa halb so hoch
- Stummelhörner aus rosa Kristall, noch kurz und dick
- ein zu großer Goldhelm aus einem halben Ring, der ihm in die Stirn rutscht
- über den Schultern ein dicker, runder Steinpanzer wie ein Schneckenhaus mit breitem Labyrinthmuster, die Gänge leuchten magenta: damit rollt er
- frecher, übermütiger Blick, magenta leuchtende Augen, dicke Steinbrauen
- goldene Armreifen, große offene Hände, breite Hufe
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden. Nichts schwebt frei.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: labyrinthling_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 11 – Highlight: Abzweigungen (Vorschlag)

```text
Der Planet „Minotauruswelt“ soll eine Besonderheit auf der Bahn bekommen: „Abzweigungen“. Manche Monster verschwinden in Seitengängen und kommen weiter vorn oder weiter hinten wieder heraus. Bitte male die Teile, die man dafür auf der Bahn sieht. (Noch ein Vorschlag, ich entscheide nach den Bildern.)

Bitte öffnen: das freigegebene Schlachtfeld Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/minotaurus_welt.png (Zweig claude/monster-agent) und so sieht der Kampf aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png

Jedes Teil einzeln, als eigenes Bild:
- gang_eingang.png: ein niedriger, breiter Torbogen aus hellen Steinblöcken mit Goldring, der Eingang innen dunkel mit magentafarbenem Leuchten
- gang_ausgang.png: derselbe Torbogen, innen hell magenta leuchtend, als Zeichen, dass gleich ein Monster herauskommt
- gang_staub.png: eine flache, runde Wolke aus hellem Steinstaub mit wenigen dicken Steinbröckchen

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: gang_eingang.png, gang_ausgang.png, gang_staub.png, vorschau_highlight_mino.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 12 – Boss-Ansichten für den 3D-Bau

```text
Diese Bosse sind fertig entworfen und werden NICHT neu gestaltet. Ich brauche nur die Ansichten für Meshy (Bild zu 3D).

Großer Boss „Minotaurus“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/minotaurus_gross.webp
So sah das bei einem früheren Boss aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Bitte je Boss drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
minotaurus_vorn.png, minotaurus_links.png, minotaurus_hinten.png

- gleiche Figur, Farben und Proportionen wie im Original, in allen drei Ansichten gleich groß
- alle frei schwebenden Teile, Strahlen, Funken und Bodenlichter weglassen
- A-Pose: Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten Fingern, Beine hüftbreit; in der Seitenansicht verdeckt der Arm nicht den Körper
- Hornspitzen etwas dicker und stumpfer, Nasenring dick und fest an der Nase
- Ringe an Armen und Beinen liegen eng an
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 13 – Letzter Schritt: drei Ansichten der gewählten Figuren

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Eine Figur nach der anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Rempelkalb: _
Fadenflatterer: _
Wandwandler: _
Disteling: _
Hornbläser: _
Arenastier: _
Wegweiser: _
Labyrinthling (kleiner Boss): _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
rempelkalb, fadenflatterer, wandwandler, disteling, hornblaeser, arenastier, wegweiser, labyrinthling

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Fadenflatterer: genau zwei Flügel, Rempelkalb: genau vier Beine
- Rückenpanzer des Labyrinthlings von hinten vollständig zeigen
Wenn du nicht alles auf einmal schaffst, mach nach jeder Figur weiter, sobald ich „weiter“ schreibe.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/mino_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```
