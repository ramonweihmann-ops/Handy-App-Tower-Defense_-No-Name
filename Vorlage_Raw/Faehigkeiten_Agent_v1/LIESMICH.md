# Mister Smoking – Kartenlogos und Vorderansicht mit Uhr

## Verbindliche Freigabe vom 08.12.2026

Der Nutzer hat alle acht Kartenlogos nach Ansicht der getrennten Übersichten ausdrücklich freigegeben. Claude soll die vier `pistol_*.png` und die vier `sym_*.png` dieser Lieferung verwenden. Die getrennten Ansichten liegen als UEBERSICHT_FAEHIGKEITEN.png und UEBERSICHT_SYMBIOSEN.png bei; sie dienen nur zur Kontrolle, nicht als Spielressourcen.

Beim Einbau die entsprechenden Ersatzsymbole unter `game/ui/karten/` ersetzen, Dateistämme und Fähigkeitszuordnungen beibehalten, PNGs vorzugsweise verlustfrei nach WebP konvertieren und Transparenz erhalten. Danach Importcache erneuern und Kartenansicht prüfen. Diese Freigabe betrifft die acht Logos; sie behauptet keine bereits erfolgte Integration ins Spiel.


Geliefert: pistol_special.png (Im Visier), pistol_ult.png (Zugriff), pistol_skill1.png (Agentenuhr), pistol_skill2.png (Schwachstelle), sym_eiskalt.png, sym_auftragsziel.png, sym_datenleck.png, sym_rosenkavalier.png. Alle acht Icons: 512 × 512 Pixel, RGBA, sRGB, mindestens 41 Pixel Rand, transparente Ecken. Übersicht in 56 Pixeln und Maßprüfung liegen bei.

AGENT_VORN_UHR.png hat dieselbe Bildgröße wie AGENT_VORN.png. Die Uhr sitzt am linken Handgelenk (rechts im Bild), mit schwarzem Band, Goldrand und rotem Zifferblatt. Haltung und Bildausschnitt wurden beibehalten; generative Bearbeitung kann kleine Oberflächenabweichungen erzeugen. Der violette Studiogrund der Vorlage bleibt erhalten und ist vor Verwendung im Spiel wie bisher freizustellen.

Einbau: Die Karten-PNGs unter ihren exakten Namen in die entsprechenden Spielressourcen übernehmen, bei WebP-Export Alpha erhalten. Keine Änderung an Fähigkeitskennungen oder Mechanik. Die Uhr gehört an ForeArm.L; der vorhandene Watch-Knoten bleibt für Laser und Pfeil maßgeblich. Das Porträt ist kein neues 3D-Modell.

Gestalterische Abweichungen: Die Fadenkreuze verwenden durchgehend den goldenen Innenring der starken Referenz. Beim Laser sitzt der vierstrahlige Lichtstern an der Strahlspitze statt direkt auf dem Zifferblatt. Der Betäubungspfeil wurde ausdrücklich auf Flugrichtung von der Uhr nach rechts oben korrigiert. Datenleck enthält ausschließlich zwei Fadenkreuze und die verbindende Pixelbahn. Rosenkavalier hat zusätzlich kleine grüne Blätter an der Rose. Die exakten Hexfarben werden durch Licht, Schatten und Kantenglättung ergänzt.

Nur eingebaute Bildgenerierung; technische Skalierung und Alpha-Bereinigung lokal. Die Lieferung ist noch kein Laufzeittest im Spiel.
