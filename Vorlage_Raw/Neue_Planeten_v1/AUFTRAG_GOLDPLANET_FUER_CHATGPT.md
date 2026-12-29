# Goldplanet – Auftrag für ChatGPT, danach Meshy (29.12.2026)

Planet 20 im Spiel (Level 191–200). Entwurf aller neuen Planeten: `ENTWURF.md`. Diese Datei und die Mockup-Seite entstehen aus
`bauen.py` und `prompts_rest.py`.

- ChatGPT ist kostenlos im bestehenden Konto. Meshy: 9 Figuren zu etwa 30 Credits, dazu Skelette zu je 5, zusammen etwa 300 Credits.
- Jedes Ergebnis (Bild, 3D-Modell, Animation) prüft der Nutzer, bevor der nächste Schritt beginnt. Credits gibt er vorher frei.
- Ablage der Bilder: `Vorlage_Raw/Neue_Planeten_v1/gold_entwurf/`
- Reihenfolge: Prompt 0 bis 9. Prompt 10 erst nach der Auswahl der Entwürfe.

## Prompt 0 – Start: einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Monster laufen über eine Brücke auf eine Mauer zu, Helden schießen sie ab. Der nächste Planet heißt „Goldplanet“. Den Stil geben meine fertigen Boss-Bilder vor. Bitte entwirf dazu Schritt für Schritt Schlachtfeld, sechs Monster und ein besonderes „Feature-Monster“. Die Figuren sind Vorlagen für 3D-Modelle, die danach in Meshy (Bild zu 3D) gebaut werden.

Bitte öffne diese Bilder direkt über die Links. Kannst du eines nicht öffnen, sag es mir, dann hänge ich es an.
Kleiner Boss „Goldgräfin“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gold_klein.webp
Großer Boss „Goldkönigin“: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gold_gross.webp
Stil der vorhandenen Monster: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Stil der vorhandenen Bosse: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v2/bisher/stil_bosse_neu.png

So sollen die neuen Monster aussehen:
- sie gehören sichtbar zum Boss dieser Welt, Farben: sattes Gelbgold, dunkles Gold in den Schatten, kräftiges Violett, violette Edelsteine
- keines ist eine kleine Kopie eines Bosses: keine Frisur aus Goldlocken, kein wehender Umhang, keine große Zackenkrone mit Stein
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
```

## Prompt 1 – Schlachtfeld und Planetensymbol

```text
Bitte male das Schlachtfeld „Goldplanet“. Jeder Planet im Spiel ist ein gemaltes Bild: Eine Brücke führt von oben in der Bildmitte nach unten zu einer Plattform. Gegner, Helden, Mauer und Anzeigen legt das Spiel selbst darüber.

Bitte öffnen:
1. Geometrie-Vorlage (dieses Bild bearbeiten, nicht frei neu erzeugen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Karten_v3/space_dock.png
2. Schablone mit den Maßen der Brücke: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/schablone_bruecke.png
3. So sieht ein Planet im Spiel aus: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Planeten_Referenz/kampf_im_spiel.png
4. Alle bisherigen Planeten: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Gegner_51_150_Referenz/planeten_uebersicht.png

Thema: eine nächtliche Schatzkammer so groß wie ein Planet. Links und rechts ragen Berge aus riesigen Goldmünzen auf, dazwischen stehen glatte Goldsäulen, offene Truhen und mannshohe violette Edelsteine. Ströme aus flüssigem Gold fließen zwischen den Münzbergen hindurch in die Tiefe. Der Himmel ist tiefes Violett mit wenigen goldenen Funken. Prunkvoll und geheimnisvoll.

Damit sich der Planet unterscheidet: keine Felsklippen, keine Wasserfälle, keine Tempel und keine Sandfarben wie beim Tempelplaneten, kein schwarzes Loch, keine weißen Wolkenstädte. Münzberge und flüssiges Gold vor Violett machen den Planeten aus.

Brücke und Plattform: breite Platten aus dunklem, fast schwarzviolettem Marmor mit wenigen, sehr zarten Adern. Die Geländer sind polierte Goldbalken mit gefassten violetten Steinen, die sanft leuchten. Die Plattform unten ist derselbe Marmor, flach und dunkel.

Feste Maße (Koordinaten im Bild 780 × 1688, Ursprung oben links):
- Fahrbahn der Brücke: obere Kante von (280,294) bis (500,294), untere Kante von (64,1158) bis (716,1158), Mitte x = 390. Gerade, kein Knick, keine Kurve. Geländer und Lichter dürfen die Kante außen ein wenig überragen, die Fahrbahn selbst nicht.
- Brückenende genau bei y = 1158. Oben kein Tor, kein Tunnel, nichts, das die Fahrbahn verdeckt.
- Plattform ab y = 1169 bis zum unteren Rand: flach und ruhig, keine Fahrbahnfortsetzung, keine dicken Rahmen, keine hellen Lichtleisten.
- y 1169–1410: Standplatz der Helden, frei und flach. y 1410–1688: hier liegen Knöpfe, besonders ruhig und dunkel.
- y 0–110: hier liegt die Kopfleiste, keine wichtigen Details.
Lage, Form, Perspektive und Kamera aus Bild 1 genau beibehalten. Nur Kulisse, Material und Licht werden neu.

Lesbarkeit: Die Gegner sind goldgelb, die Fahrbahn bleibt deshalb dunkel und violett, ohne goldene Flächen. Keine feinen, sich wiederholenden Muster auf Fahrbahn und Plattform (das Bild wird verkleinert und würde flimmern). Direkt neben der Brücke etwas dunkler.
Keine Figuren, keine Gesichter, keine Schrift, keine Logos, keine Knöpfe, keine Mauer. Nichts von anderen Spielen nachmachen. Für Kinder ab 6 geeignet.
Stil: hochwertiger, stilisierter Comic- und 3D-Spielgrafikstil wie die bisherigen Planeten, kräftige Farben, Licht von oben, kein Fotorealismus.

Ausgabe:
- Bild 1: gold_planet.png, genau 780 × 1688 Pixel, RGB ohne Transparenz. Liefert die Bildgenerierung ein anderes Format: ohne Verzerren skalieren und so zuschneiden, dass die Brücke auf den Maßen liegt. Danach mit der Schablone prüfen, die Fahrbahnkanten müssen auf etwa ±6 Pixel passen.
- Bild 2: icon_gold_planet.png, 512 × 512 Pixel, durchsichtiger Hintergrund: ein kleiner runder Planet aus Gold mit eingeprägten Münzrändern, violetten Edelsteinen und einem schmalen Ring aus Münzen, die dicht aneinanderliegen. Mittig, etwa 8 % Rand, auch bei 60 Punkten Breite gut erkennbar.
```

## Prompt 2 – Sparschweinchen

```text
Monster: „Sparschweinchen“ – Goldplanet · Welt 39 Münzhügel (Level 191–195). Rolle: Ansturm (leicht).

Fähigkeit im Spiel: Nimmt Anlauf und rempelt mit klimperndem Bauch gegen die Mauer.
Aussehen:
- ein kugelrundes, goldenes Sparschwein mit glänzender Oberfläche
- breiter Münzschlitz auf dem Rücken, darin steckt fest eine dicke Goldmünze
- violette Huf-Schuhe und ein violetter Rüsselring
- gesenkter Kopf, wild entschlossene Augen, dicke violette Brauen
- kurzes, dickes Ringelschwänzchen, eng anliegend
Körperbau: Vierbeiner mit genau vier kurzen Beinen. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 3 – Schmuckflatterer

```text
Monster: „Schmuckflatterer“ – Goldplanet · Welt 39 Münzhügel (Level 191–195). Rolle: Anführer, fliegend (mittel).

Fähigkeit im Spiel: Treibt andere Monster an, sie laufen in seiner Nähe schneller.
Aussehen:
- eine große, ovale Brosche mit dickem Goldrand als Körper, in der Mitte ein violetter Edelstein mit Gesicht
- genau zwei Flügel aus breiten, dicken Goldfedern, die wie ein Schmuckfächer angeordnet sind
- hochnäsiger Blick, eine Braue hochgezogen, schmales Grinsen
- unten zwei kurze goldene Greifhaken mit runden Spitzen
- oben eine kleine, dicke Goldschleife
Körperbau: Flieger mit genau zwei Flügeln, keine Beine. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 4 – Tresortrampel

```text
Monster: „Tresortrampel“ – Goldplanet · Welt 39 Münzhügel (Level 191–195). Rolle: Träger mit Rüstung (stark).

Fähigkeit im Spiel: Ein Tresor auf Beinen. Ist er besiegt, geht die Tür auf und zwei Sparschweinchen springen heraus.
Aussehen:
- ein schwerer, würfelförmiger Tresor aus dunklem Violettmetall mit dicken, abgerundeten Goldkanten
- vorn die Tür mit einem großen goldenen Drehrad, darüber zwei Augen in einem breiten Sehschlitz und dicke Goldbrauen
- unter der Tür schaut fest eingeklemmt ein goldener Schweinerüssel heraus, als kleiner Hinweis auf den Inhalt
- dicke Arme und kurze Beine aus Goldringen, große, offene Metallhände
- kräftige runde Nieten an den Ecken
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 5 – Kronenhüpfer

```text
Monster: „Kronenhüpfer“ – Goldplanet · Welt 40 Thronsaal (Level 196–200). Rolle: Springer (leicht).

Fähigkeit im Spiel: Hüpft heran. Ein Held macht danach kurz weniger Schaden.
Aussehen:
- eine kleine, freche Krone, die lebendig ist: runder Goldreif mit fünf kurzen, dicken, runden Zacken
- im Reif sitzt ein violettes Samtkissen, auf dem zwei große Augen und ein breites, freches Maul liegen
- unten ein einziger dicker, gefederter Fuß aus Gold
- zwei kurze Ärmchen, die sich an den Seiten festhalten
- ein paar kleine, violette Steine, fest gefasst
Körperbau: kleiner runder Körper auf einem dicken Sprungfuß. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 6 – Goldgießer

```text
Monster: „Goldgießer“ – Goldplanet · Welt 40 Thronsaal (Level 196–200). Rolle: Schütze (mittel).

Fähigkeit im Spiel: Bleibt vor der Mauer stehen und schleudert glühendes Gold, das die Mauer in Brand setzt.
Aussehen:
- ein stämmiger Schmied aus dunklem Violettstein mit goldener Schürze
- in der rechten Hand hält er eine große, dicke Schöpfkelle mit glühendem Gold (das ist hier gewollt), das Gold liegt fest in der Kelle
- auf dem Rücken ein runder Schmelztopf mit hellgelb leuchtendem Rand
- dicke Handschuhe, Schutzbrille auf der Stirn, grimmiges Gesicht mit goldenem Schnauzbart
- orange glühende Fugen an den Unterarmen
Körperbau: Zweibeiner. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 7 – Prunkgardist

```text
Monster: „Prunkgardist“ – Goldplanet · Welt 40 Thronsaal (Level 196–200). Rolle: Köder mit Schale (stark).

Fähigkeit im Spiel: Sein polierter Goldschild zieht die Schüsse der Helden an, bis er zerbricht.
Aussehen:
- ein breiter Wächter in runder, prunkvoller Goldrüstung
- am linken Unterarm ein riesiger, spiegelblanker, runder Goldschild mit violettem Stein in der Mitte, eng am Arm: das ist der Blickfang
- Helm mit dickem, violettem Federbusch als eine geschlossene Form
- dunkles Gesicht unter dem Helm mit großen, gelb leuchtenden Augen
- rechte Hand offen und leer, kurze Beine in dicken Goldstiefeln
Körperbau: Zweibeiner, breit und schwer. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 8 – Goldhamster (Feature-Monster)

```text
Feature-Monster: „Goldhamster“ – Goldplanet · beide Welten (Level 191–200). Rolle: Dieb.

Fähigkeit im Spiel: Stopft sich die Belohnung gefallener Monster in die Backen, wird dabei dicker und langsamer. Wer ihn erwischt, bekommt alles zurück.
Aussehen:
- ein pummeliger, goldgelber Hamster mit riesigen, prall gefüllten Backen, aus dem Maul schauen fest zwei dicke Goldmünzen
- schlaue, ertappte Augen, dicke violette Brauen
- ein violetter Stoffbeutel auf dem Rücken, randvoll mit Münzen und einem Edelstein, alles fest im Beutel
- violette Räubermaske um die Augen
- kurze Arme und Beine, Hände offen, kleiner Stummelschwanz
Körperbau: Zweibeiner, klein und rund. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

## Prompt 9 – Beide Bosse: Ansichten in zwei Fassungen

```text
Diese zwei Bosse sind fertig entworfen:
Kleiner Boss „Goldgräfin“ (schwebt auf einem Goldwirbel): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gold_klein.webp
Großer Boss „Goldkönigin“ (steht auf zwei Beinen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/monster-agent/Vorlage_Raw/Neue_Planeten_v1/bosse/gold_gross.webp

Sie sollen aber mit keiner bekannten Prinzessin oder Königin aus anderen Spielen verwechselt werden. Bitte zeige zuerst je Boss zwei Fassungen von vorn nebeneinander:
A: das Original, nur ohne die schwebenden Münzen, Edelsteine und Bodenlichter
B: dieselbe Figur mit gleichem Gold, Violett, Gesichtsausdruck und gleicher Kleidung, aber deutlich eigener Frisur und Krone: statt langer Locken mit Stirnlocke eine aufgetürmte Frisur aus dicken, übereinanderliegenden Goldmünzen, statt der schlanken Krone ein breiter Strahlenkranz aus dicken Goldzacken, statt der runden Ohrringe lange, eckige Edelsteinanhänger. Die Königin bekommt den größeren Strahlenkranz.

Dann warte auf meine Wahl. Danach von der gewählten Fassung je drei einzelne Bilder: von vorn, von der linken Seite (Profil, Blick nach links) und von hinten. Dateinamen:
goldgraefin_vorn.png, goldgraefin_links.png, goldgraefin_hinten.png
goldkoenigin_vorn.png, goldkoenigin_links.png, goldkoenigin_hinten.png
- in allen Ansichten gleiche Figur, Farben, Proportionen und Größe
- Arme etwa 40 Grad abgespreizt, Hände offen mit klar getrennten, kräftigen Fingern
- Goldgräfin: der Unterkörper läuft in einem dicken, geschlossenen Goldwirbel aus, keine Beine
- Goldkönigin: Beine hüftbreit, klare Lücke zwischen den Beinen
- Umhang und Rock dick und fest, ohne dünne Zipfel
- schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
```

## Prompt 10 – Letzter Schritt: drei Ansichten der gewählten Figuren

```text
Danke! Jetzt bitte von jedem freigegebenen Entwurf die Vorlage für Meshy (Bild zu 3D), je drei einzelne Bilder: 1. von vorn, 2. von der linken Seite (Profil, Blick nach links), 3. von hinten. Eine Figur nach der anderen, jedes Bild einzeln (keine Collage).

Meine Auswahl (bitte vor dem Abschicken A oder B eintragen):
Sparschweinchen: _
Schmuckflatterer: _
Tresortrampel: _
Kronenhüpfer: _
Goldgießer: _
Prunkgardist: _
Goldhamster: _

Dateinamen jeweils mit _vorn.png, _links.png und _hinten.png:
sparschweinchen, schmuckflatterer, tresortrampel, kronenhuepfer, goldgiesser, prunkgardist, goldhamster

- exakt der freigegebene Entwurf: gleiche Figur, Farben, Proportionen und Details in allen drei Ansichten
- ganzer Körper, mittig, gleich groß, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten, nichts schwebt
- Zweibeiner in A-Pose, Hände offen mit klar getrennten Fingern, in der Seitenansicht Arme und Beine nicht vor dem Körper verdeckt
- Schmuckflatterer: genau zwei Flügel, Sparschweinchen: genau vier Beine
- Beutel und Schmelztopf auf dem Rücken von hinten vollständig zeigen
Wenn du nicht alles auf einmal schaffst, mach nach jeder Figur weiter, sobald ich „weiter“ schreibe.
```
