# Fähigkeiten – Nerd und Biker, Fassung 1

Acht separat mit der eingebauten Bildgenerierung erzeugte Motive, nicht aus einem Sammelbild ausgeschnitten. Keine weiteren kostenpflichtigen Dienste verwendet. Stilabgleich mit den vorhandenen Kartenmotiven und der Bildanweisung aus Kartenmotive_v4.

## Dateien
- code_special.png – Überlauf: grüne Eins mit drei ausfächernden Nullen.
- code_ult.png – Systemabsturz: drei Ziffernspalten über beschädigtem violett-türkisem Bildschirm.
- code_skill1.png – Hack: violetter Schleim, grüner Ziffernring und Rückwärtspfeil.
- code_skill2.png – Copy & Paste: zwei gestaffelte Zifferngeschosse, blasse gestrichelte Kopie, türkises Plus.
- chain_special.png – Rundumschlag: silberner Kettenhalbkreis mit Lavendelbogen.
- chain_ult.png – Vollgas: diagonal glühende Kette, kleines Auspuffrohr mit zwei Flammenzungen.
- chain_skill1.png – Festgezurrt: erschrockener Schleim mit zwei Kettenwicklungen und Vorhängeschloss.
- chain_skill2.png – Schwungmasse: schweres Kugelende mit drei orangefarbenen Schwungbögen.

## Technische Prüfung
Alle acht Dateien: 512 × 512 Pixel, RGBA, eingebettetes sRGB-Profil. Ecken alpha=0, Motiv mit mindestens rund 8 Prozent Rand. Originale proportional verkleinert und auf transparenter Fläche zentriert; Motive nicht verzerrt. DATEIPRUEFUNG.json enthält die gemessenen Werte und Quellzuordnung.

uebersicht_56px.png zeigt alle acht Motive mit tatsächlich 56 × 56 Pixeln auf #28203F. Untere Reihe: tesla_ult, revolver_special, gravity_ult, cannon_skill2 aus dem Repository. Beschriftungen stehen ausschließlich in der Übersicht, nicht in den einzelnen Spielgrafiken.

## Auffälligkeiten beim Kleinformat
Systemabsturz ist bewusst ein schmales Motiv: drei Spalten sind erkennbar, einzelne Ziffern bei 56 Pixeln klein. Die blasse hintere Kopie von Copy & Paste ist deutlich schwächer als das Vordergeschoss; gestrichelte Kontur und Plus sind die zusätzlichen Erkennungszeichen. Die beiden Schleime sind unterschiedlich emotional dargestellt, keine identischen Figurenkopien. Die Kettenglieder sind illustrative Symbole und keine technische Vorlage für eine mechanisch genaue 3D-Verkettung. Der Halbkreis enthält sechs große Glieder; das Pendel drei Glieder plus Anschluss zur Kugel.

## Einbau durch Claude
Nach Einbau der Champions die acht PNGs auf 320 × 320 verkleinern und mit Alpha unter game/ui/karten/<gleicher_Dateistamm>.webp ablegen. Keine schwarzen Flächen anstelle des Alphakanals einfügen. Dateistämme unverändert lassen. In Heldenaufstellung sowie Kampfkarte (56–70 Punkte) und Fähigkeitenfenster (120 Punkte) prüfen. Noch keine Änderung an den produktiven game/ui/karten-Dateien vorgenommen. Die Übersicht ist eine Bildgrößenprüfung, kein Screenshot aus dem Spiel.
