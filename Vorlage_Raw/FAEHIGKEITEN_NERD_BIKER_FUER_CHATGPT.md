# Fähigkeiten-Logos für Nerd und Biker – Auftrag für ChatGPT (Stand 29.11.2026)

Nerd und Biker sind zwei neue Premium-Champions. Jeder Champion hat im Spiel vier Fähigkeiten mit eigenem Bild:
Spezialfähigkeit, Superfähigkeit und zwei Talente. Für die bisherigen zwölf Champions gibt es diese Bilder schon
(`game/ui/karten/<familie>_special.webp`, `_ult`, `_skill1`, `_skill2`). Dieser Auftrag liefert die acht Bilder für die
beiden Neuen. Kosten: keine (eigene Bildgenerierung im Konto).

Übersicht aller Helden mit den geplanten Fähigkeiten: Mockup „Heldenaufstellung“.

---

Bitte für mein Handyspiel „Station am Wurmloch“ (Tower Defense, Space-Comic-Stil) acht Fähigkeiten-Logos erzeugen,
bestehend auf dem Stil der anderen Heldenfähigkeiten. Sie erscheinen klein auf den Kampfkarten (56 bis 70 Punkte)
und groß im Fähigkeiten-Fenster (120 Punkte).

STILVORLAGE (nur Stil und Abgrenzung, nicht abmalen): die vorhandenen Fähigkeiten-Bilder im Repository
Handy-App-Tower-Defense_-No-Name, Branch claude/amazing-hypatia-yl59v4:
- `game/ui/karten/` – zum Beispiel `tesla_ult.webp`, `revolver_special.webp`, `gravity_ult.webp`, `cannon_skill2.webp`
- `Vorlage_Raw/Kartenmotive_v4/` mit der Bildanweisung `BILDANWEISUNG.txt` (so wurden die letzten Motive beschrieben)

Gemeinsame Vorgabe für jedes Bild (wie bei den bisherigen Motiven):
Ein einzelnes freigestelltes quadratisches Spiel-Icon für das fiktive Space-Comic-Tower-Defense-Spiel Station am
Wurmloch. Kräftige farbige Comic-Umrisse (dunkellila), satte Farben, weiche plastische Volumen, dezente Glanzlichter
links oben, Licht von oben links, leichte Aufsicht von vorn oben. Klare Silhouette mit wenigen großen Formen, auch bei
56 Pixeln erkennbar. Mittig mit etwa 8 Prozent freiem Rand, echter transparenter Hintergrund. Keine Menschen, keine
Hand, keine Schrift, keine Buchstaben, keine Karte, kein Rahmen, kein Boden, kein äußerer Schatten und kein Leuchten
nach außen. Ausnahme beim Nerd: Die Ziffern „1“ und „0“ sind ausdrücklich erlaubt, sie sind sein Erkennungszeichen.

FORMAT
- je 512 × 512 Pixel, PNG mit echter Transparenz (RGBA), Farbraum sRGB
- ein Bild je Datei, nicht aus einem Sammelbild ausschneiden
- Dateinamen genau wie unten (das Spiel ordnet über den Namen zu)

## Nerd (Code-Hacker, greift mit Einsen und Nullen an)

Farbwelt: Matrix-Grün wie der Code im Film (helle Kante #B6FFC8, Fläche #00FF41, Tiefe #00A82B), dazu das helle
Lila und Türkis seines Laptops. Ziffern als dicke, runde Comic-Ziffern in Blockform, nicht dünn wie Schrift auf
einem Bildschirm. Keine Filmfiguren, keine schwarzen Sonnenbrillen, keine Logos.

- `code_special.png` – **Überlauf:** Eine große, dicke grüne „1“ diagonal nach rechts oben, aus ihrer Spitze platzen
  drei kleinere grüne „0“ fächerförmig nach vorn. Kurze Bewegungsstriche, kein Leuchthof.
- `code_ult.png` – **Systemabsturz:** Drei senkrechte Bahnen aus fallenden grünen Ziffern (je vier bis fünf, nach unten
  heller werdend) über einem kleinen, leicht schief gekippten lila Bildschirm mit einem gezackten Riss. Eindeutig „Regen
  aus Code“, nicht ein einzelner Strahl.
- `code_skill1.png` – **Hack:** Ein kleiner violetter Comic-Schleim (rund, zwei Glubschaugen) mit einem grünen
  Ziffernring „1 0 1“ um den Körper, darüber ein runder Pfeil, der nach hinten zeigt (er läuft rückwärts).
- `code_skill2.png` – **Copy & Paste:** Zwei gleiche grüne Ziffern-Geschosse („1“ mit kurzer Ziffernspur) übereinander
  gestaffelt, das hintere als halb durchsichtige Kopie mit gestrichelter Kontur; ein kleines türkises Plus zwischen ihnen.

## Biker (Straßenrocker, greift mit einer schweren Kette an)

Farbwelt: blankes Silber mit blauvioletten Schatten für die Kette (wie die Schnallen an seiner Lederjacke), dunkles
Pflaumen-Leder, als Akzent warmes Orange für Funken und Glut. Kettenglieder groß und oval, abwechselnd um 90 Grad
gedreht, wenige Glieder, damit sie klein erkennbar bleiben.

- `chain_special.png` – **Rundumschlag:** Ein Kettenstück aus fünf bis sechs Gliedern, das einen weiten Halbkreis
  beschreibt, dahinter ein breiter, heller Schwungbogen in hellem Lila. Kein Griff, keine Hand.
- `chain_ult.png` – **Vollgas:** Ein glühendes Kettenstück (Silber geht zur Spitze hin in Orange über) diagonal nach
  rechts oben, dahinter ein kleines verchromtes Motorrad-Auspuffrohr mit zwei orangen Flammenzungen. Klar heißer und
  mächtiger als der Rundumschlag.
- `chain_skill1.png` – **Festgezurrt:** Ein kleiner violetter Comic-Schleim, um den eine Kette zweimal fest gewickelt
  ist, vorn ein großes Vorhängeschloss in Silber. Der Schleim schaut erschrocken, keine Gewalt darüber hinaus.
- `chain_skill2.png` – **Schwungmasse:** Ein einzelnes schweres Kettenende mit einer dicken silbernen Kugel am Ende
  (wie ein Pendel) im Schwung, dahinter drei gestaffelte orange Bögen, die von klein nach groß werden (Schaden steigt).

PRÜFEN VOR DEM HOCHLADEN
- Alle acht Dateien da, Namen genau wie oben, 512 × 512, Ecken wirklich durchsichtig.
- Ein Übersichtsbild aller acht Motive klein (56 Pixel) auf dunkellila Grund (#28203F) neben vier vorhandenen Motiven
  (`tesla_ult`, `revolver_special`, `gravity_ult`, `cannon_skill2`): passen sie dazu, ist jedes erkennbar?
- Keine Schrift im Bild (die Ziffern beim Nerd sind Motiv, keine Schrift).

ABLAGE: `Vorlage_Raw/Faehigkeiten_Nerd_Biker_v1/` mit den acht PNGs, dem Übersichtsbild `uebersicht_56px.png` und einer
kurzen `LIESMICH_CLAUDE.md` (was erzeugt wurde, Auffälligkeiten).

## Danach (Claude)

Claude verkleinert die Motive auf 320 × 320, legt sie als `game/ui/karten/<Name>.webp` ab, sobald Nerd und Biker im
Spiel sind, setzt sie in die Heldenaufstellung ein und schickt ein Prüfbild.
