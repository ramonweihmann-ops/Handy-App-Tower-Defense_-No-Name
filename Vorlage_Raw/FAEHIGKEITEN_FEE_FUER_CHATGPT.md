# Fähigkeiten-Logos für die Fee – Auftrag für ChatGPT (Stand 29.11.2026)

Die Fee ist eine neue Premium-Heldin (Preis wie Fünkchen). Sie greift mit dem „Blütenwirbel“ an: drei weiße
Blütenblätter, die sich drehend zum Gegner fliegen und dort in goldenem Staub zerplatzen. Wie jeder Champion braucht
sie vier Fähigkeiten-Bilder: Spezialfähigkeit, Superfähigkeit und zwei Talente. Kosten: keine (eigene Bildgenerierung
im Konto).

Übersicht mit den Fähigkeiten und einer Vorschau des Angriffs: Mockup „Heldenaufstellung“, Abschnitt „Neue Angriffe“.

---

Bitte für mein Handyspiel „Station am Wurmloch“ (Tower Defense, Space-Comic-Stil) vier Fähigkeiten-Logos für die Fee
erzeugen, bestehend auf dem Stil der anderen Heldenfähigkeiten. Sie erscheinen klein auf den Kampfkarten (56 bis 70
Punkte) und groß im Fähigkeiten-Fenster (120 Punkte).

STILVORLAGE (nur Stil und Abgrenzung, nicht abmalen), Repository Handy-App-Tower-Defense_-No-Name, Branch
claude/amazing-hypatia-yl59v4:
- `game/ui/karten/` – zum Beispiel `beam_ult.webp`, `tesla_ult.webp`, `gravity_ult.webp`, `cryo_special.webp`
- `Vorlage_Raw/Faehigkeiten_Nerd_Biker_v1/` – die zuletzt gelieferten acht Motive (gleiche Machart, gleiche Prüfung)
- `Vorlage_Raw/Fee_Champion_v1/` – die Fee selbst; ihre Blüten haben genau fünf runde weiße Blätter und eine goldene Mitte

Gemeinsame Vorgabe für jedes Bild (wie bei den bisherigen Motiven):
Ein einzelnes freigestelltes quadratisches Spiel-Icon für das fiktive Space-Comic-Tower-Defense-Spiel Station am
Wurmloch. Kräftige farbige Comic-Umrisse (dunkellila), satte Farben, weiche plastische Volumen, dezente Glanzlichter
links oben, Licht von oben links, leichte Aufsicht von vorn oben. Klare Silhouette mit wenigen großen Formen, auch bei
56 Pixeln erkennbar. Mittig mit etwa 8 Prozent freiem Rand, echter transparenter Hintergrund. Keine Menschen, keine
Fee, keine Hand, keine Schrift, keine Buchstaben, keine Karte, kein Rahmen, kein Boden, kein äußerer Schatten und kein
Leuchten nach außen.

Farbwelt der Fee: Blütenblätter weiß mit blasslavendelfarbenen Schatten (hell #FFFFFF, Schatten #C9BDDF), Gold für
Staub und Blütenmitte (#F4C34F, Rand #DDA52B), dazu das Lila der Gegner als Kontrast. Weil Weiß auf hellem Grund
verschwindet: jedes weiße Blatt bekommt den dunkellila Comic-Umriss und einen klaren Lavendelschatten. Blütenblätter
als dicke, runde Tropfenform mit stumpfer Spitze, nicht dünn und spitz.

FORMAT
- je 512 × 512 Pixel, PNG mit echter Transparenz (RGBA), Farbraum sRGB
- ein Bild je Datei, nicht aus einem Sammelbild ausschneiden
- Dateinamen genau wie unten (das Spiel ordnet über den Namen zu)

- `petal_special.png` – **Blütenregen:** Fünf weiße Blütenblätter, die fächerförmig nach rechts oben auseinanderfliegen,
  jedes leicht anders gedreht, mit kurzen goldenen Bewegungsstrichen dahinter. Eindeutig „mehr Blätter als sonst“.
- `petal_ult.png` – **Blütensturm:** Ein kräftiger Wirbel (Trichter, unten schmal, oben breit) aus vielen weißen
  Blütenblättern, in der Mitte goldener Staub. Klar mächtiger als der Blütenregen, die Drehrichtung ist an zwei
  geschwungenen Lavendelbändern zu erkennen.
- `petal_skill1.png` – **Goldstaub:** Ein kleiner violetter Comic-Schleim (rund, zwei Glubschaugen, müder Blick) in
  einer flachen Wolke aus goldenen Funken und Staubkörnern; ein einzelnes weißes Blütenblatt liegt vor ihm. Er ist
  gebremst, nicht verletzt.
- `petal_skill2.png` – **Doppelblüte:** Zwei weiße Fünf-Blatt-Blüten mit goldener Mitte, die eine groß vorn, die zweite
  kleiner schräg dahinter, dazwischen ein goldener Funkenstern. Beide Blüten wie die Brustblüte der Fee.

PRÜFEN VOR DEM HOCHLADEN
- Alle vier Dateien da, Namen genau wie oben, 512 × 512, Ecken wirklich durchsichtig.
- Ein Übersichtsbild aller vier Motive klein (56 Pixel) auf dunkellila Grund (#28203F) neben vier vorhandenen Motiven
  (`beam_ult`, `tesla_ult`, `code_special`, `chain_ult`): passen sie dazu, ist jedes erkennbar, verschwindet nirgends
  das Weiß?
- Keine Schrift im Bild.

ABLAGE: `Vorlage_Raw/Faehigkeiten_Fee_v1/` mit den vier PNGs, dem Übersichtsbild `uebersicht_56px.png` und einer kurzen
`LIESMICH_CLAUDE.md` (was erzeugt wurde, Auffälligkeiten).

## Danach (Claude)

Claude verkleinert die Motive auf 320 × 320, legt sie als `game/ui/karten/<Name>.webp` ab, sobald die Fee im Spiel
ist, setzt sie in die Heldenaufstellung ein und schickt ein Prüfbild.
