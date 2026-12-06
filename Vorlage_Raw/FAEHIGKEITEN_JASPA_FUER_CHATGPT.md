# Jaspa: Fähigkeiten-Logos und Symbiose-Motive – Auftrag für ChatGPT (Stand 06.12.2026)

**Kosten: keine** (eingebaute Bildgenerierung im Konto).

**Stand:** Angriff, die vier Fähigkeiten, die vier Symbiosen und alle Namen sind am 06.12.2026 im Mockup
freigegeben. Offen ist nur, wer die Logos macht: Claude hat eigene gezeichnete Entwürfe vorgelegt
(`Vorlage_Raw/Faehigkeiten_Jaspa_v1/`). Dieser Auftrag ist für den Fall, dass die Motive lieber gemalt sein sollen.
Die Schusseffekte im Kampf baut Claude selbst wie im Mockup, dafür braucht es keine Bilder.

**Zum Kopieren:** alles ab der Zeile „Bitte für mein Handyspiel …“ bis zum Ende der Datei.

---

Bitte für mein Handyspiel „Station am Wurmloch“ (Tower Defense, Space-Comic-Stil) die Bilder für eine neue
Heldin erzeugen: Jaspa. Sie ist die Heldin aus deinem Paket `Vorlage_Raw/Jaspa_v1/`
(`01_JASPA_VORN_ARMBRUST.png`): rosa Bob, Fliegerbrille im Haar, rote Jacke, goldene Splitterarmbrust.
Repository Handy-App-Tower-Defense_-No-Name, Branch claude/amazing-hypatia-yl59v4.

SO KÄMPFT SIE (damit die Motive stimmen)
- Ihre Armbrust verschießt Sternensplitter: einen vierzackigen Kristallstern in kräftigem Cyan mit kleiner goldener
  Mitte, so wie das Sternensplitter-Symbol der Währung im Modus „Überleben“.
- Der Splitter trifft den vordersten Gegner, prallt ab und springt sichtbar im flachen Bogen zum nächsten Gegner.
- Ruhig und klar: eine kurze Leuchtspur in Cyan, kein Glitzer, keine Funkenwolken, kein Regenbogen.

FARBWELT (gilt für alle Teile)
Kristall in Cyan: Fläche #25BDF2, Licht #E2FBFF, Schatten #0B5C9C. Mitte Gold (#FFD24A). Als einziger Akzent Rosa
wie ihr Haar (#F080AD), und nur dort, wo unten ausdrücklich Rosa steht. Bitte kein Lila und kein Gelb als Hauptfarbe (das
haben schon andere Champions, siehe `gravity_special` und `beam_ult`).

GEMEINSAME VORGABE FÜR TEIL A UND B (wie bei den bisherigen Motiven)
Ein einzelnes freigestelltes quadratisches Spiel-Icon. Kräftige farbige Comic-Umrisse (dunkellila), satte Farben,
weiche plastische Volumen, dezente Glanzlichter links oben, Licht von oben links, leichte Aufsicht von vorn oben.
Klare Silhouette mit wenigen großen Formen, auch bei 56 Pixeln erkennbar. Mittig mit etwa 8 Prozent freiem Rand,
echter transparenter Hintergrund. Keine Menschen, keine Hand, keine Schrift, keine Buchstaben, keine Karte, kein
Rahmen, kein Boden, kein äußerer Schatten und kein Leuchten nach außen.

STILVORLAGE (nur Stil, nicht abmalen)
- Fähigkeiten: `game/ui/karten/`, zum Beispiel `tesla_special.webp`, `cryo_special.webp`, `beam_ult.webp`,
  `revolver_special.webp`
- Symbiosen: `Vorlage_Raw/Kartenmotive_v5/` (`sym_frostblitz.png`, `sym_brandschrot.png`, …)
- Anordnung der Motive: Claudes Entwürfe in `Vorlage_Raw/Faehigkeiten_Jaspa_v1/` (gleiche Dateinamen). Die
  Bildidee darf gern so bleiben, gemalt statt gezeichnet.

FORMAT
- je 512 × 512 Pixel, PNG mit echter Transparenz (RGBA), Farbraum sRGB
- ein Bild je Datei, nicht aus einem Sammelbild ausschneiden
- Dateinamen genau wie unten (das Spiel ordnet über den Namen zu)

## Teil A: vier Fähigkeiten-Logos

- `crossbow_special.png` – **Querschläger** (Spezialfähigkeit: der Splitter springt je Stufe einen Gegner weiter):
  Ein Sternensplitter fliegt im Zickzack nach rechts oben. Die Leuchtspur knickt zweimal scharf ab; an jedem Knick
  ein kleiner weißer Aufprallstern mit drei kurzen Strichen. Der Splitter selbst groß am Ende der Spur.
- `crossbow_ult.png` – **Prachtstück** (Superfähigkeit: ihr größter Splitter fliegt in die Gegner, zerspringt und
  schickt acht Splitter los, die weiterspringen): Ein einzelner sehr großer Sternensplitter genau von vorn, mit
  einer goldenen, sternförmigen Fassung um einen runden Kristall in der Mitte. In den vier Kehlen zwischen den
  Zacken fliegt je ein kleiner Splitter nach außen, mit kurzer Spur. Klar mächtiger als die anderen drei Motive.
- `crossbow_skill1.png` – **Scharfe Kanten** (Talent: mit jedem Sprung macht der Splitter mehr Schaden): Drei
  Sternensplitter in einer Reihe von links unten nach rechts oben, jeder deutlich größer als der davor, verbunden
  durch eine Leuchtspur. Der erste ganz in Cyan, beim zweiten ist die Außenkante schmal rosa geschliffen, beim
  dritten breit rosa. An der obersten Spitze des größten ein weißer Lichtblitz.
- `crossbow_skill2.png` – **Zwillingsstern** (Talent: jeder dritte bis fünfte Schuss sind zwei Splitter auf
  einmal): Zwei gleich große Sternensplitter fliegen nebeneinander nach rechts oben. Ihre zwei Leuchtspuren
  kommen aus demselben Punkt links unten und fächern wie ein V auf.

## Teil B: vier Symbiose-Motive

Zwei Champions verbinden ihre Fähigkeiten zu einer neuen Wirkung. Jedes Motiv verschmilzt den Sternensplitter mit
dem Erkennungszeichen des Partners zu **einem** neuen Effekt. Ein feiner mintgrüner Schimmer (#7cf2c2) um den
Effekt kennzeichnet alle Symbiosen als Familie, wie in `Kartenmotive_v5`. Keine Personen, die Porträts setzt das
Spiel selbst daneben.

- `sym_polarstern.png` – **Polarstern** (Jaspa + Kalle, Kühltechniker mit Eisblaster: jeder getroffene Gegner wird
  langsamer): Ein großer Sternensplitter aus Eis, weiß bis hellblau, genau von vorn. Aus den vier Kehlen zwischen
  den Zacken wachsen Eiskristall-Äste wie bei einer Schneeflocke. Partnermotiv: `cryo_special`.
- `sym_abpraller.png` – **Abpraller** (Jaspa + Dusty Jo, Cowboy mit Revolver: Dustys Kugeln prallen einmal zum
  nächsten Gegner ab): Eine goldene Revolverkugel mit Kupferspitze fliegt von links unten heran, prallt oben in
  der Mitte an einem cyanfarbenen Sternensplitter ab und fliegt nach rechts unten weiter. Die goldene Spur zeigt
  den Knick wie ein umgedrehtes V, die Kugel sitzt groß am Ende. Partnermotiv: `revolver_special`.
- `sym_sternenwirbel.png` – **Sternenwirbel** (Jaspa + Nova, Schwerkraftfeld: der Splitter kreist eine Runde durch
  das Feld und trifft alle Gegner darin): Ein lila Schwerkraftstrudel mit dunkler Mitte, darum eine cyanfarbene
  Leuchtspur fast als ganzer Kreis, die zum Splitter hin breiter wird. Der Sternensplitter sitzt rechts oben am
  Ende der Spur. Partnermotiv: `gravity_special`.
- `sym_funkensprung.png` – **Funkensprung** (Jaspa + Volta, Tesla-Tüftlerin: Splitter und Kettenblitz springen
  beide einen Gegner weiter): Links unten ein cyanfarbener Sternensplitter. Von ihm springt ein Zickzack-Blitz in
  Cyan-Weiß mit blau-violetter Kante nach rechts oben und endet in einem kleineren, blau-violetten Stern mit drei
  kurzen Strichen. Partnermotiv: `tesla_special`.

## Lieferung

Ordner `Vorlage_Raw/Faehigkeiten_Jaspa_v2/` mit den acht PNG-Dateien und einer kurzen `LIESMICH.md` (was geliefert
wurde, was abweicht). Bitte direkt in den Branch `claude/amazing-hypatia-yl59v4` legen.
