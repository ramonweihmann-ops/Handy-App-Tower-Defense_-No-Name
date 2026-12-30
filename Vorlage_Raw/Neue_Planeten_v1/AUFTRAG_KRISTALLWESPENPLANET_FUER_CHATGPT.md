# Kristallwespenplanet – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet 21 im Spiel (Level 201–210). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/`
- ChatGPT lädt die Bilder selbst dorthin hoch (Zweig `claude/monster-agent`) und ergänzt `LIESMICH_CLAUDE.md`.
- Reihenfolge: Schlachtfeld mit Symbol, dann nach dessen Freigabe die Mauer, dann Monster, Highlight, Boss-Ansichten. Der letzte Prompt
  kommt erst nach der Auswahl der Entwürfe. Sitzt die Mauer nicht sauber, wird sie nach dem Bild in Blender gebaut (`tools/mauern/`).
- Portal: kein Bild-Prompt. Das Boss-Porträt entsteht nach dem 3D-Bau aus dem fertigen Modell (Muster `tools/boss_portraits.py`), Vorschau nach
  `Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/`.

## Prompt 0 – Start: einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet heißt „Kristallwespenplanet“. Den Stil geben meine fertigen Boss-Bilder vor. Bitte entwirf dazu Schritt für Schritt Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Kleiner Boss „Wespenprinz“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/wespe_klein.webp
Großer Boss „Kristallwespen-Königin“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/wespe_gross.webp
Stil der vorhandenen Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zum Boss dieser Welt, Farben: Eisblau, Indigo, helles Violett, goldene Ringe, warmer Honigton als Akzent
- keines ist eine kleine Kopie eines Bosses: kein goldener Stirnreif mit Stein, keine zwei langen Kristallfühler, nicht vier große Kristallflügel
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

Jeder Auftrag endet mit einem Abschnitt LIEFERUNG: Du lädst die fertigen Bilder selbst auf GitHub hoch (Repository ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name, Zweig claude/monster-agent, Ordner Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/). Sag mir jetzt kurz, ob du auf dieses Repository schreiben kannst.
```

## Prompt 1 – Schlachtfeld und Planetensymbol

```text
Bitte male das Schlachtfeld „Kristallwespenplanet“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png

Thema: das Innere eines riesigen, schwebenden Wespenstocks aus Kristall. Links und rechts ragen turmhohe Wände aus sechseckigen Waben auf, manche Waben sind mit warm leuchtendem, goldenem Honig gefüllt, andere aus eisblauem Kristall. Dicke Honigfäden hängen zwischen den Wänden, weiter hinten schweben einzelne Kristallwaben vor einem dunklen Indigohimmel. Kühl funkelnd und geheimnisvoll.

Damit sich der Planet unterscheidet: keine rosa Kristallzacken und keine schwebenden Felsen wie beim Kristallplaneten, kein Eis und keine Schneeflächen wie in der Eiswelt, kein Weltraumwirbel. Sechsecke und goldener Honig in Eisblau machen den Planeten aus.

Brücke und Plattform: große, sechseckig geschnittene Platten aus dunklem, mattem Indigo mit breiten, bündigen Fugen. Die Geländer sind goldene Wabenrahmen mit eingesetzten, sanft leuchtenden Honigfeldern. Die Plattform unten ist dasselbe Indigo, flach und ruhig.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind eisblau, violett und golden, die Fahrbahn bleibt deshalb sehr dunkel und entsättigt, ohne blaue Glanzflächen. Keine feinen, sich wiederholenden Muster auf Fahrbahn und Plattform (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von anderen Spielen nachmachen. Für Kinder ab 6 geeignet.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: wespen_planet.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_wespen_planet.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus großen, eisblauen Sechseck-Kristallen, dazwischen leuchtet goldener Honig, darum ein schmaler goldener Ring. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.

WICHTIG – Designstruktur der bestehenden Planeten einhalten: Bild 4 ist der Maßstab. Der neue Planet soll aussehen, als gehöre er schon immer in diese Reihe. Gleicher Aufbau (Brücke mittig, Kulisse links und rechts, Himmel oben, ruhige dunkle Plattform unten), gleiches Raster der Fahrbahn aus wenigen breiten Platten mit Querfugen, gleich breite Geländer mit Lichtern in regelmäßigen Abständen, gleicher Malstil und Detailgrad. Neu sind nur Thema, Material und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: wespen_planet.png, icon_wespen_planet.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 2 – Mauer (erst nach dem abgesegneten Schlachtfeld)

```text
Das Schlachtfeld „Kristallwespenplanet“ ist freigegeben. Jetzt brauche ich die Mauer dazu. Sie steht am unteren Ende der Brücke und wird von den Helden verteidigt. Die Gegner stehen dahinter, die Helden davor.

Bitte öffnen:
1. Das freigegebene Schlachtfeld aus diesem Auftrag: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/wespen_planet.png (Zweig claude/monster-agent)
2. Schablone mit den Maßlinien: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_schablone.png
3. Lage der Mauer im Kampf, gelb ist der Platz: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Mauer_Referenz/mauer_lage.png

Motiv: große, sechseckige Waben in Goldrahmen, abwechselnd mit leuchtendem Honig und dunklem Indigo-Kristall gefüllt. Als Aufbauten sechs kurze, dicke Kristallspitzen in Eisblau auf goldenen Sockeln. Lichtfarbe #f0a530. Material und Licht passen zum Geländer der Brücke.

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: mauer_wespe.png, vorschau_mauer_wespe.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 3 – Wabenlarve

```text
Monster: „Wabenlarve“ – Kristallwespenplanet · Welt 41 Wabenhallen (Level 201–205). Rolle: Gräber mit Schale (leicht).

Fähigkeit im Spiel: Bohrt sich durch die Wabenplatten und taucht weiter vorn wieder auf. Zuerst muss ihre Kristallhülle brechen.
Aussehen:
- eine pummelige, hellblaue Larve aus vier dicken, runden Ringen
- über Kopf und Rücken eine feste Haube aus eisblauem, sechseckigem Kristall
- vorn eine kurze, dicke Bohrspitze aus Violettkristall, darunter ein neugieriges Gesicht mit großen Augen
- goldene, schmale Ringe zwischen den Körperteilen
Körperbau: dicke, kurze Raupe ohne Beine, liegt flach auf. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: wabenlarve_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 4 – Splitterwespe

```text
Monster: „Splitterwespe“ – Kristallwespenplanet · Welt 41 Wabenhallen (Level 201–205). Rolle: Flitzer, fliegend (mittel).

Fähigkeit im Spiel: Fliegt sehr schnell im Zickzack. Ihr Stich vergiftet die Mauer.
Aussehen:
- eine kleine, sportliche Wespe mit spitzem, schrägem Kopf und kantigem Kristallkörper in Indigo und Violett
- genau zwei Flügel, kurz und nach hinten gepfeilt, dick wie Kristallplatten
- ein dicker, kurzer, giftgrün leuchtender Stachel am Hinterleib
- wütende, pink leuchtende Augen, dicke Kristallbrauen
- kurze, runde Stummelfühler, zwei kurze Ärmchen eng am Körper
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: splitterwespe_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 5 – Honigschlepper

```text
Monster: „Honigschlepper“ – Kristallwespenplanet · Welt 41 Wabenhallen (Level 201–205). Rolle: Heiler mit Rüstung (stark).

Fähigkeit im Spiel: Füttert verletzte Monster in seiner Nähe mit Honig.
Aussehen:
- ein runder, gemütlicher, aber finsterer Hummel-Riese mit eisblauem Kristallpanzer und goldenen Streifen
- auf dem Rücken ein großer, bauchiger Honigtopf aus Kristall, aus dem dicker, leuchtender Honig über den Rand läuft, fest anliegend
- über der Brust ein breiter Gurt mit zwei kleinen, runden Honigtöpfen
- müde, grimmige Augen, dicke Brauen, breites Kinn
- keine Flügel, dicke Arme mit offenen Händen, stämmige Beine
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: honigschlepper_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 6 – Funkelhummel

```text
Monster: „Funkelhummel“ – Kristallwespenplanet · Welt 42 Königsstock (Level 206–210). Rolle: Explodierer, fliegend (leicht).

Fähigkeit im Spiel: Platzt an der Mauer in klebrigem Honig. Die Helden schießen dadurch kurz langsamer.
Aussehen:
- eine kugelrunde, prall gefüllte Hummel, der Bauch ist ein glänzender, honiggelb leuchtender Ball mit zwei breiten Rissen
- Kopf und Rücken aus eisblauem Kristall mit dickem, violettem Pelzkragen
- genau zwei winzige, dicke, runde Flügel, viel zu klein für den Körper
- aufgeblähte Backen, schielende Augen, als würde sie gleich platzen
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: funkelhummel_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 7 – Brutwabe

```text
Monster: „Brutwabe“ – Kristallwespenplanet · Welt 42 Königsstock (Level 206–210). Rolle: Brüter (mittel).

Fähigkeit im Spiel: Eine wandelnde Wabe, aus der unterwegs kleine Wabenlarven schlüpfen.
Aussehen:
- eine dicke, aufrechte Platte aus sieben großen Sechseck-Waben als Körper, Rahmen aus Gold, Füllung eisblau
- die mittlere Wabe ist das Gesicht mit großen Augen und breitem Maul
- aus zwei der anderen Waben schauen fest sitzende kleine Larvenköpfe heraus, eine weitere Wabe leuchtet giftgrün
- kurze, dicke Beine und Arme aus dunklem Indigo mit goldenen Ringen
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: brutwabe_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 8 – Stachelgardist

```text
Monster: „Stachelgardist“ – Kristallwespenplanet · Welt 42 Königsstock (Level 206–210). Rolle: Schütze mit Rüstung (stark).

Fähigkeit im Spiel: Bleibt auf Abstand stehen und verschießt giftige Kristallstacheln.
Aussehen:
- ein aufrechter, breitschultriger Wespenkrieger in schwerem Panzer aus Indigo-Kristall mit Goldkanten
- der dicke Hinterleib ist wie bei einem Skorpion nach oben über die Schulter gebogen und zeigt mit einer dicken, giftgrün leuchtenden Stachelspitze nach vorn: das ist seine Waffe
- auf dem Rücken ein kurzer Köcher mit drei dicken Ersatzstacheln
- Helm mit schmalem Sehschlitz, pink leuchtende Augen
- keine Flügel, Hände offen und leer
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: stachelgardist_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 9 – Nestträger (Feature-Monster)

```text
Feature-Monster: „Nestträger“ – Kristallwespenplanet · beide Welten (Level 201–210). Rolle: Träger, fliegend.

Fähigkeit im Spiel: Drei Wespen tragen ein schweres Nest. Fallen sie, kracht das Nest auf die Monster darunter. Schafft es das Nest zur Mauer, schwärmen Larven aus.
Aussehen:
- in der Mitte ein großes, rundes Nest aus Kristallwaben mit Goldbändern, vorn ein runder, honiggelb leuchtender Eingang
- oben sitzen drei kleine, runde, angestrengte Wespen dicht nebeneinander und halten das Nest direkt mit ihren kurzen Armen fest, ohne Seile
- jede Wespe hat zwei kurze, dicke Flügel und ein anderes Gesicht: wütend, erschöpft, ängstlich
- das Nest hat unten einen dicken, stumpfen Kristallzapfen
Körperbau: ein zusammenhängendes, fliegendes Stück aus Nest und drei Wespen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.

WICHTIG – Designstruktur der bestehenden Monster einhalten: Halte dich eng an die Stilbilder vom Anfang. Gleicher Körperaufbau in wenigen großen Formen, gleiche Augen und Brauen, gleiche Kanten, gleicher Detailgrad und gleiche Oberfläche. Neu sind nur Motiv und Farben.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: nesttraeger_AB.png (beide Entwürfe nebeneinander)
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 10 – Highlight: Honigtropfen (Vorschlag)

```text
Der Planet „Kristallwespenplanet“ soll eine Besonderheit auf der Bahn bekommen: „Honigtropfen“. Honig tropft auf die Bahn und bildet klebrige Flecken. Wer am Boden hindurchläuft, wird langsamer. Bitte male die Teile, die man dafür auf der Bahn sieht. (Noch ein Vorschlag, ich entscheide nach den Bildern.)

Bitte öffnen: das freigegebene Schlachtfeld Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/wespen_planet.png (Zweig claude/monster-agent) und so sieht der Kampf aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png

Jedes Teil einzeln, als eigenes Bild:
- honig_tropfen.png: ein großer, dicker, goldener Honigtropfen im Fallen mit einem breiten Glanzlicht
- honig_fleck.png: ein flacher, dickflüssiger Honigfleck mit runden Rändern und leichtem Leuchten
- honig_faeden.png: drei kurze, dicke Honigfäden mit breitem Fuß, die an den Füßen eines Monsters kleben sollen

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
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: honig_tropfen.png, honig_fleck.png, honig_faeden.png, vorschau_highlight_wespe.png
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 11 – Boss-Ansichten für den 3D-Bau

```text
Diese Bosse sind fertig entworfen und werden NICHT neu gestaltet. Ich brauche nur die Ansichten für Meshy (Bild zu 3D).

Kleiner Boss „Wespenprinz“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/wespe_klein.webp
Großer Boss „Kristallwespen-Königin“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/wespe_gross.webp
So sah das bei einem früheren Boss aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Wuestenbosse_Referenz_v1/grosser_boss_ansichten.png

Bitte je Boss drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
wespenprinz_vorn.png, wespenprinz_links.png, wespenprinz_hinten.png
kristallwespen_koenigin_vorn.png, kristallwespen_koenigin_links.png, kristallwespen_koenigin_hinten.png

- gleiche Figur, Farben und Proportionen wie im Original, in allen drei Ansichten gleich groß
- alle frei schwebenden Teile, Strahlen, Funken und Bodenlichter weglassen
- aufrechte, gerade Flughaltung, genau vier Flügel, von vorn alle vier vollständig sichtbar, Flügel etwas dicker und als feste, glänzende Fläche ohne echte Durchsichtigkeit
- Fühler kürzer und deutlich dicker, die Kristalle an den Spitzen bleiben
- Arme etwa 40 Grad abgespreizt, Krallen kräftig und getrennt, der Hinterleib mit Stachel hängt nach unten hinten
- die Zahl der Arme, Beine und Körperringe bleibt genau wie im Original
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```

## Prompt 12 – Letzter Schritt: drei Ansichten der gewählten Figuren

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Eine Figur nach der anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Wabenlarve: _
Splitterwespe: _
Honigschlepper: _
Funkelhummel: _
Brutwabe: _
Stachelgardist: _
Nestträger: _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
wabenlarve, splitterwespe, honigschlepper, funkelhummel, brutwabe, stachelgardist, nesttraeger

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Splitterwespe und Funkelhummel: genau zwei Flügel in allen Ansichten
- Honigtopf und Köcher auf dem Rücken von hinten vollständig zeigen
Wenn du nicht alles auf einmal schaffst, mach nach jeder Figur weiter, sobald ich „weiter“ schreibe.

LIEFERUNG: Bitte lade die fertigen Bilder selbst auf GitHub hoch, damit ich nichts herunterladen muss.
- Repository: ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name
- Zweig: claude/monster-agent
- Ordner: Vorlage_Raw/Neue_Planeten_v1/wespe_entwurf/
- Dateien: die Dateinamen oben
- Dazu LIESMICH_CLAUDE.md ergänzen (nicht überschreiben): je Datei Motiv, Größe, Besonderheiten und der verwendete Bildprompt.
Ändere sonst nichts im Repository. Geht das Hochladen nicht, sag es mir deutlich und gib mir die Bilder einzeln zum Herunterladen.
Zeig mir die Bilder zusätzlich hier im Gespräch. Nur die eingebaute Bildgenerierung im bestehenden Konto verwenden, keine kostenpflichtigen Dienste.
```
