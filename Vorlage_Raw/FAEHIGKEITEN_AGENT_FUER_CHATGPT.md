# Mister Smoking: Fähigkeiten-Logos, Symbiose-Motive und Vorderansicht mit Uhr – Auftrag für ChatGPT (Stand 07.12.2026)

**Kosten: keine** (eingebaute Bildgenerierung im Konto).

**Stand:** Angriff, die vier Fähigkeiten, die vier Symbiosen, Name („Mister Smoking“), Typ (Verstärkung) und Preis
(1.200 Edelsteine) sind am 07.12.2026 freigegeben. Der Held ist im Spiel eingebaut (Kennung `agent`, Waffenfamilie
`pistol`). Es fehlen nur noch die acht Motive für die Karten; bis sie da sind, zeigt das Spiel dort ein einfaches
Ersatzsymbol. Die Schusseffekte im Kampf (Leuchtspur, Fadenkreuz, Laser) hat Claude selbst wie im Mockup gebaut,
dafür braucht es keine Bilder.

**Zum Kopieren:** alles ab der Zeile „Bitte für mein Handyspiel …“ bis zum Ende der Datei.

---

Bitte für mein Handyspiel „Station am Wurmloch“ (Tower Defense, Space-Comic-Stil) die Bilder für einen neuen
Helden erzeugen: Mister Smoking. Er ist der Agent aus deinem Paket `Vorlage_Raw/Agent_Fliegerhund_v1/`
(`AGENT_VORN.png`): rotbraune Tolle, schwarzer Smoking mit Fliege, Dienstpistole in der rechten Hand. Neu ist eine
Geheimagenten-Uhr am linken Handgelenk (siehe Teil C).
Repository Handy-App-Tower-Defense_-No-Name, Branch claude/amazing-hypatia-yl59v4.

SO KÄMPFT ER (damit die Motive stimmen)
- Doppeltipp: Er schießt immer zweimal kurz nacheinander. Die erste Kugel hat eine helle, cremefarbene Leuchtspur,
  die zweite eine rote. Die zweite ist immer ein Volltreffer.
- Jeder Volltreffer setzt dem Gegner ein rotes Fadenkreuz auf: ein roter Ring mit vier kurzen Strichen nach außen
  und einem Punkt in der Mitte, dunkel umrandet. Auf Gegner im Fadenkreuz landet das ganze Team öfter Volltreffer.
- Aus der Uhr am linken Handgelenk kommen ein grüner Betäubungspfeil und, als Superfähigkeit, ein roter Laser.

FARBWELT (gilt für alle Teile)
Fadenkreuz und Laser in Signalrot: Fläche #FF4D5E, Licht #FFF3D6, dunkle Kante #2A0A14. Gold (#FFD34D) nur für den
Innenring des starken Fadenkreuzes und für Metall an Uhr und Pistole. Smoking-Schwarz (#1B1B26) für Uhr und
Pistole. Der Betäubungspfeil ist hellgrün (#C8F26A). Bitte kein Lila und kein Cyan als Hauptfarbe (das haben schon
andere Champions).

GEMEINSAME VORGABE FÜR TEIL A UND B (wie bei den bisherigen Motiven)
Ein einzelnes freigestelltes quadratisches Spiel-Icon. Kräftige farbige Comic-Umrisse (dunkellila), satte Farben,
weiche plastische Volumen, dezente Glanzlichter links oben, Licht von oben links, leichte Aufsicht von vorn oben.
Klare Silhouette mit wenigen großen Formen, auch bei 56 Pixeln erkennbar. Mittig mit etwa 8 Prozent freiem Rand,
echter transparenter Hintergrund. Keine Menschen, keine Hand, keine Schrift, keine Buchstaben, keine Ziffern, keine
Karte, kein Rahmen, kein Boden, kein äußerer Schatten und kein Leuchten nach außen.

STILVORLAGE (nur Stil, nicht abmalen)
- Fähigkeiten: `game/ui/karten/`, zum Beispiel `sniper_special.webp`, `revolver_special.webp`, `code_ult.webp`,
  `cryo_special.webp`
- Symbiosen: `Vorlage_Raw/Kartenmotive_v5/` (`sym_frostblitz.png`, `sym_brandschrot.png`, …) und
  `Vorlage_Raw/Faehigkeiten_Jaspa_v2/`
- Das Fadenkreuz selbst: `game/fx/agent_fadenkreuz.png` (einfach) und `game/fx/agent_fadenkreuz_gold.png` (stark)

FORMAT
- je 512 × 512 Pixel, PNG mit echter Transparenz (RGBA), Farbraum sRGB
- ein Bild je Datei, nicht aus einem Sammelbild ausschneiden
- Dateinamen genau wie unten (das Spiel ordnet über den Namen zu)

## Teil A: vier Fähigkeiten-Logos

- `pistol_special.png` – **Im Visier** (Spezialfähigkeit: das Fadenkreuz bringt dem Team je Stufe mehr
  Volltreffer): Ein großes rotes Fadenkreuz genau von vorn, mit goldenem Innenring. In seiner Mitte sitzt ein
  goldener Volltreffer-Stern mit acht Zacken und weißem Kern. Drei kleine goldene Funken fliegen aus der Mitte.
- `pistol_ult.png` – **Zugriff** (Superfähigkeit: ein Laser aus seiner Uhr fährt dreimal quer über die ganze
  Brücke und trifft alle Gegner): Eine schwarze Agentenuhr mit goldenem Rand, schräg von links unten. Aus dem
  Zifferblatt schießt ein kräftiger roter Laserstrahl mit weißem Kern nach rechts oben. Hinter dem Strahl zwei
  schwächere rote Bögen als Fächer, die zeigen, dass er quer schwenkt. Am Zifferblatt ein weißer Lichtstern mit
  vier Strahlen. Klar mächtiger als die anderen drei Motive.
- `pistol_skill1.png` – **Agentenuhr** (Talent: beim Nachladen schießt die Uhr einen Betäubungspfeil, der
  vorderste Gegner steht kurz still): Dieselbe Uhr von vorn oben, etwas kleiner. Aus ihrer Seite fliegt ein
  kleiner hellgrüner Pfeil mit Federbüschel nach rechts oben, mit kurzer grüner Spur. Rechts oben, am Ziel des
  Pfeils, drei kleine gelbe Schlafbögen, die nach oben kleiner werden (geschwungene Linien wie Atemwölkchen,
  ausdrücklich keine Buchstaben).
- `pistol_skill2.png` – **Schwachstelle** (Talent: Gegner im Fadenkreuz verlieren Panzerung): Eine graue
  Panzerplatte mit Nieten, in der Mitte von einem roten Fadenkreuz getroffen und sternförmig aufgeplatzt. Zwei
  oder drei graue Bruchstücke fliegen nach außen. Das Fadenkreuz liegt über dem Riss.

## Teil B: vier Symbiose-Motive

Zwei Champions verbinden ihre Fähigkeiten zu einer neuen Wirkung. Jedes Motiv verschmilzt das rote Fadenkreuz
mit dem Erkennungszeichen des Partners zu **einem** neuen Effekt. Ein feiner mintgrüner Schimmer (#7cf2c2) um den
Effekt kennzeichnet alle Symbiosen als Familie, wie in `Kartenmotive_v5`. Keine Personen, die Porträts setzt das
Spiel selbst daneben.

- `sym_eiskalt.png` – **Eiskalt erwischt** (Mister Smoking + Kalle, Kühltechniker mit Eisblaster: seine
  Volltreffer treffen verlangsamte Gegner dreifach statt doppelt): Ein rotes Fadenkreuz, an dessen vier Strichen
  Eiszapfen und Reif sitzen. In der Mitte ein hellblauer Eiskristall, der vom Treffer in drei Stücke zerspringt.
  Partnermotiv: `cryo_special`.
- `sym_auftragsziel.png` – **Auftragsziel** (Mister Smoking + Lynx, Scharfschützin: sie nimmt zuerst Gegner im
  Fadenkreuz aufs Korn und landet dort immer einen Volltreffer): Ein rotes Fadenkreuz genau von vorn. Von links
  unten kommt eine lange, schlanke Scharfschützenkugel mit heller violett-weißer Leuchtspur und trifft genau den
  Punkt in der Mitte; dort ein goldener Volltreffer-Stern. Partnermotiv: `sniper_special`.
- `sym_datenleck.png` – **Datenleck** (Mister Smoking + Nerd, Hacker mit Laptop: fällt ein Gegner im Fadenkreuz,
  springt das Fadenkreuz auf den nächsten): Links unten ein blasses, zerbröselndes rotes Fadenkreuz aus kleinen
  Pixelquadraten. Von dort springt ein Bogen aus grünen Pixelquadraten (#6DFF8A) nach rechts oben und setzt sich
  dort zu einem frischen, kräftigen Fadenkreuz zusammen. Ausdrücklich keine Ziffern. Partnermotiv:
  `code_special`.
- `sym_rosenkavalier.png` – **Rosenkavalier** (Mister Smoking + Lilli, Blütenfee: jeder Volltreffer aus seiner
  Pistole zerplatzt in drei Rosenblätter, die die Nachbarn treffen): Ein rotes Fadenkreuz, aus dessen Mitte eine
  rote Rose aufblüht. Drei rote Rosenblätter fliegen im Bogen nach außen, jedes mit kurzer rosa Spur.
  Partnermotiv: `petal_special`.

## Teil C: Vorderansicht mit Uhr (für die Menüs)

Das Spiel zeigt in Sammlung und Heldenfenster die gemalte Vorderansicht `AGENT_VORN.png`. Im Kampf trägt er
inzwischen eine Geheimagenten-Uhr am linken Handgelenk; auf dem gemalten Bild fehlt sie noch.

- `AGENT_VORN_UHR.png` – dieselbe Figur, dieselbe Haltung, derselbe Stil und derselbe Bildausschnitt wie
  `AGENT_VORN.png`, aber am linken Handgelenk (im Bild rechts) sitzt gut sichtbar eine schwarze Uhr mit goldenem
  Rand und kleinem rot leuchtendem Zifferblatt. Der linke Ärmel darf dafür ein Stück zurückgerutscht sein.
  Hintergrund einfarbig wie in der Vorlage (er wird im Spiel freigestellt), gleiche Bildgröße wie die Vorlage.
  So sieht die Uhr am 3D-Modell aus: `Vorlage_Raw/Agent_Modell_Claude/LIESMICH.md`.

## Lieferung

Ordner `Vorlage_Raw/Faehigkeiten_Agent_v1/` mit den acht PNG-Dateien aus Teil A und B, `AGENT_VORN_UHR.png` aus
Teil C und einer kurzen `LIESMICH.md` (was geliefert wurde, was abweicht). Bitte direkt in den Branch
`claude/amazing-hypatia-yl59v4` legen.
