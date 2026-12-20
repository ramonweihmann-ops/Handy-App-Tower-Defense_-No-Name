# Comic-Monster ins Spiel bringen (Plan, Stand 03.11.2026)

Grundlage: `Vorlage_Raw/Monster_Roh/Modelltests_v1` (Zombie, Tentakler, Panzerkäfer aus Meshy, Prüfung von
ChatGPT in `LIESMICH_CLAUDE.md`). Gleicher Weg wie bei Dusty Jo: Rohmodell → Blender-Nacharbeit per Skript
(`tools/monsters/build_<id>.py`, Blender als Python-Baustein, kostenlos) → GLB in `game/models/enemies_v2/` →
Godot-Test → **Prüfbild für die Freigabe** → erst dann im Spiel aktiv.

## Was das Spiel von einem Gegner braucht

| Punkt | heute im Code | Vorgabe für die Comic-Monster |
|---|---|---|
| Bewegungen | `walk` (Schleife) und `attack` (Schleife an der Mauer), `models.gd` | `Walk` oder `Fly` (auf der Stelle, Schleife), `Attack` (0,6–1,2 s, Schleife). `Hit` und `Death` vorerst nicht nötig: Treffer blinken, besiegte Gegner zerplatzen mit Effekt |
| Größe | `height` je Gegner (Schleimling 0,95 … Koloss 3,0) | Modell auf 1 Einheit normieren, das Spiel skaliert je Gegnertyp |
| Ausrichtung | Blick zu den Helden | Blick +Z (glTF), Ursprung zwischen den Füßen, Flieger mit fester Schwebehöhe (`lift`) |
| Leistung | bis über 20 Gegner gleichzeitig auf älteren Handys | **leicht ≤ 5.000, mittel ≤ 7.000, stark ≤ 9.000, Boss ≤ 14.000 Dreiecke** (Stand 30.11.2026, siehe „App-Größe“ unten; verkleinern mit `tools/modelle_verkleinern.py`) |
| Textur | – | eine Textur, höchstens 1024 × 1024 (heute 2048) |

## Ablauf

**Schritt 1 – Zombie (Welt 2, mittel):** bereit für den Einbau.
- Hilfsobjekt `Icosphere` und die überzähligen Knochen ohne Gewicht entfernen (`Bone_053`, `Bone_054`,
  `headfront` nur nach Gewichtsprüfung), Textur 1024, auf ≤ 5.000 Dreiecke verkleinern.
- Clips umbenennen: `Walking` → `Walk`, `Attack` bleibt (auf eine Schlagschleife kürzen), `Hit_Reaction` →
  `Hit`, `Dead` → `Death` (für später). Vorwärtsbewegung aus den Clips nehmen (Gegner laufen per Code).
- In Godot: Lauf- und Angriffsschleife, Fußkontakt, Größe neben den Helden, Leistung mit 25 Zombies.
- **Prüfbild für dich** (Laufen, Angriff, Seite, im Kampf auf der Brücke), dann aktiv.

**Schritt 2 – Tentakler (Welt 1, mittel):** Modell gut, aber ohne Bewegungen.
- Bewegungen per Skript selbst erzeugen (wie bei Dusty Jo): `Fly` (Flügelschlag über die Ketten ab
  `Bone_026`/`Bone_031`, leichtes Auf und Ab), `Attack` (Greifarme ab `Bone_017`/`Bone_021` schnellen nach
  vorn). Hörner bleiben starr. Auf ≤ 5.000 Dreiecke.
- **Prüfbild für dich**, dann aktiv.

**Schritt 3 – Panzerkäfer (Welt 1, stark):** Test nicht bestanden, Meshy hat acht statt sechs Beine erzeugt.
- Empfehlung: **eine neue Erzeugung** mit der korrigierten Sechsbeiner-Vorlage und ausdrücklich „genau sechs
  Beine“, dazu die Draufsicht als Kontrolle. Kosten: etwa 15 Meshy-Credits (bezahltes Konto, braucht deine
  Freigabe). Ein Beinpaar in Blender zu entfernen geht, hinterlässt aber leicht Löcher und schiefe Gewichte.
- Danach rigge ich die sechs Beine selbst und erzeuge einen Dreifuß-Gang (`Walk`) und einen Biss (`Attack`).

**Stand 04.11.2026:** Alle acht Gegner der Welten 1 und 2 sind Comic-Modelle und aktiv (Version 0.7.7): Zombie, Tentakler, Panzerkäfer (0.7.4), dazu Schleimling, Schleimmutter, Krabbler, Brecher und Zombie-Koloss (Rohmodelle Modelltests_v3, gebaut mit `tools/monsters/build_schleim.py` und `build_zweibeiner.py`). Die alten Quaternius-Gegner sind entfernt. Ab Welt 3 färbt das Spiel dieselben Modelle je Welt ein. Auftrag für die
übrigen fünf: `Vorlage_Raw/Monster_Roh/NAECHSTE_MONSTER_FUER_CHATGPT.md` (etwa 75 Meshy-Credits, freigegeben am 03.11.2026).

**Schritt 4 – restliche Gegner**, wenn die drei laufen: Schleimling, Schleimmutter (Boss), Krabbler, Brecher,
Zombie-Koloss (Boss). Je Gegner: Bildvorlage (ChatGPT) → Meshy → mein Skript → Prüfbild → Einbau.
Planetenversionen (Welt 3–10) erst danach; bis dahin färbt das Spiel die Gegner je Welt ein wie heute.

Umstellung im Code: Eintrag je Gegner in `game/scripts/battle/models.gd` (`ENEMIES`) auf das neue Modell mit
Kennzeichen `v2`; die alten Modelle bleiben als Rückfall, solange ein neues fehlt. Kampfwerte (Leben, Tempo,
Schaden) ändern sich nicht; nur Aussehen und Bewegung.

## Mockups, die dazukommen

1. **Gegner-Übersicht (neu):** alle Monster je Welt und Stärke (leicht, mittel, stark, Boss) mit den neuen
   Comic-Bildern, Name, Stärke und in welchen Welten sie auftreten. Vorlage für Prüfung und für den
   Gegner-Atlas.
2. **Schlachtfelder:** die Boards „Schlachtfeld · …“ zeigen statt der alten Figuren die neuen Monster
   (Bilder aus Godot gerendert), damit Größe und Wirkung auf der Brücke geprüft werden können.
3. **Abenteuer-Pfad:** Boss-Marker je Welt mit dem Comic-Boss der Welt (heute für alle Welten derselbe).
4. **Kampf · Boss-Warnung:** kurzer Hinweis „Boss kommt“ mit Bild des Bosses (heute nur Text).

## Reihenfolge der Freigaben

Zombie-Prüfbild → Tentakler-Prüfbild → Entscheidung Panzerkäfer (neue Erzeugung ja/nein) → Gegner-Übersicht
als Mockup → Rest. Kein Modell geht ohne dein OK ins Spiel.

**Stand 10.11.2026:** Dschungelmond (Level 51–60) hat eigene Gegner: Rankling (leicht, `build_schleim.py`),
Blütenschnapper (mittel, neues `build_flieger.py`), Urwaldriese (Boss, `build_zweibeiner.py`), Rohmodelle
`Vorlage_Raw/Monster_Roh/Modelltests_v4`, freigegeben und aktiv. Neue Gegnerarten mit eigenem Aussehen tragen
`own_look` (keine Färbung, keine Vorsilbe der Welt). Borkenkäfer (stark): zweiter Meshy-Versuch mit Draufsicht
beauftragt (`BORKENKAEFER_NEU_FUER_CHATGPT.md`, etwa 15 Credits, freigegeben); bis dahin eingefärbter Panzerkäfer
bzw. Brecher. Nahaufnahmen eines Modells in Bewegung: `game/tests/model_frames.gd`.

**Stand 02.12.2026:** Borkenkäfer und Quallenflieger sind im Spiel.

- **Borkenkäfer** (starker Gegner im Dschungelmond, beide Welten; `tools/monsters/build_borkenkaefer.py`,
  Rohmodell `Modelltests_v5`): Das Rohmodell ist aus der Draufsicht entstanden, der Körper um 48° nach vorn gekippt,
  die Beine stehen steif ab. Das Skript richtet den Körper auf (14° Neigung bleiben, damit man von schräg oben das
  Gesicht sieht), stellt jedes Bein neu (Knick am Knie, Füße auf dem Boden) und vergrößert die Beine um 28 %, weil
  der Bauch sonst tiefer hängt, als sie reichen. 9.000 Dreiecke, Dreifuß-Gang und Aufbäumen als Angriff.
- **Quallenflieger** (mittlerer Gegner der Ozeanwelt, beide Welten; `tools/monsters/build_qualle.py`, Rohmodell
  `Modelltests_v6`, der Fehlversuch mit acht Armen): Jeder zweite Arm ist entfernt; die Arme sind im Rohmodell eigene
  Netzteile, es entsteht kein Loch. Von vorn stehen die vier Arme wie in der Vorlage in vier Spalten. 7.000 Dreiecke,
  Schweben mit pulsierendem Schirm, Angriff mit peitschenden Armen. Er ersetzt den Rochenflieger
  (`ozean_tentakler`), dessen Modell noch im Projekt liegt.
- Beide laufen als Aussehen (`monster_looks`) auf den bisherigen Gegnerarten der Welten, die Kampfwerte bleiben.
- Gelernt: Beim Verkleinern die Nähte der Abwicklung schonen (Punkte mit mehreren Texturkoordinaten), sonst
  entstehen dunkle Splitter. Die Skripte laufen mit `blender -b -P <skript> -- …` und brauchen kein scipy.


## Boss im Portal (Abenteuer-Pfad, seit 0.10.39)

Das Portal auf dem Abenteuer-Pfad zeigt den Boss der gewählten Welt als rundes Porträt (Mockups „Boss je Welt“ und
„Abenteuer-Pfad · Boss Welt 2/4“, freigegeben 20.11.2026). Bilder: `game/ui/bosse/welt_NN.webp`, erzeugt mit
`tools/boss_portraits.py` (Färbung der Welt, eigene Bosse wie Urwaldriese und Tiefseekrake ungefärbt). Gezeichnet in
`HomeScreen.PathLayer` über dem gemalten Portal. Kommt ein neuer Boss dazu, das Skript erneut laufen lassen.

Später (Wunsch des Nutzers 20.11.2026): Welt 1–10 und die eingefärbten Planeten-Bosse haben nur zwei Grundmodelle
(Schleimmutter, Koloss) mit anderer Farbe. Das wirkt zu schwach; eigene Bosse je Welt kommen später (Wege: Aufsätze
in Blender ohne Kosten oder neue Modelle über ChatGPT-Vorlagen und Meshy-Credits).

## Bosse je Welt und Schlangenhöhle im Spiel (30.11.2026)

Auf Wunsch des Nutzers vom 30.11.2026 („die aktualisierten Bosse, die Logos für die Karte im Reiter Kampf und die
Schlangenhöhle schon mit drin“) sind die eigenen Bosse je Welt freigeschaltet: `GameData.BOSS_LOOKS_LIVE = true`.

| Welt | Boss | gebaut mit |
|---|---|---|
| 1 Schleim-Welt | Schleimmutter mit Krone | `tools/bosse/boss_aufsatz.py schleimmutter_krone` |
| 2 Zombie-Kolonie | Zombie-Koloss | `boss_aufsatz.py zombie_koloss` |
| 3 Frostmond | Frost-Yeti | `boss_aufsatz.py frost_yeti` |
| 4 Lava-Kolonie | Magma-Golem (Neuentwurf) | `tools/monster/magmagolem.py` |
| 5 Giftsumpf | Giftkröte | `boss_aufsatz.py gift_kroete` |
| 6 Kristallhöhlen | Kristallkäfer | `boss_aufsatz.py kristall_kaefer` |
| 7 Sternenwüste | Nashorn-Krieger | `boss_aufsatz.py nashorn_krieger` |
| 8 Nebelfelder | Nebelgeist | `boss_aufsatz.py nebel_geist` |
| 9 Schattenreich | Schattenwesen | `boss_aufsatz.py schatten_wesen` |
| 10 Herz des Wurmlochs | Kristallriese (Neuentwurf) | `tools/monster/kristallriese.py` |
| 15 Rosenkristalle | Juwelenschnecke (Neuentwurf) | `tools/monster/juwelenschnecke.py` |
| 16 Glitzerschlucht | Edelsteingolem (Neuentwurf) | `tools/monster/edelsteingolem.py` |
| 17 Wolkenwirbel | Sturmwolke (Neuentwurf) | `tools/monster/sturmwolke.py` |
| 19 Schrotthalden | Schrottkoloss (Neuentwurf) | `tools/monster/schrottkoloss.py` |
| 20 Robo-Fabrik | Fabrikmutter (Neuentwurf) | `tools/monster/fabrikmutter.py` |
| 24 Sporennebel | Pilzriese (Neuentwurf) | `tools/monster/pilzriese.py` |
| 31 Schlangennest | Schlangenkönigin | `tools/monster/schlangenkoenigin.py` |
| 32 Thron der Zauberin | Schlangenzauberin | `tools/monster/schlangenzauberin.py` |

Die Modelle liegen unter `game/models/enemies_v2/bosse/<look>.glb`. Welten 11–14 haben schon länger eigene Bosse
(Urwaldriese, Tiefseekrake). Nachtrag 01.12.2026: Donnerriese (Welt 18), Greifenwächter (21), Wolkeneule (22) und
Pilzkönigin (23) waren am 30.11. versehentlich nicht gebaut worden (sie stehen in `tools/monster/monster_aufsatz.py`,
nicht in den Boss-Skripten) und sind jetzt ebenfalls im Spiel. Die Welten 25–30 (Planeten Geistermond, Tempelplanet,
Schwarzes Loch) haben seit 02.12.2026 eigene Figuren, siehe „Planeten 13–15“ unten.

- **Namen:** Ein Boss mit eigenem Modell trägt seinen eigenen Namen (`boss_name` bzw. `monster_names` der Welt in
  `GameData.WORLDS`, `GameData.enemy_name`); die Namen der Boss-Level in `LEVEL_NAMES` sind angepasst
  („Der Frost-Yeti“ statt „Die Frostmutter“ und so weiter).
- **Boss-Bilder im Portal (Reiter „Kampf“):** `game/ui/bosse/welt_01…32.webp`, neu erzeugt mit `tools/boss_portraits.py`.
  Das Skript nimmt jetzt das eigene Boss-Modell der Welt, wenn es eines gibt (Ausschnitt je Boss in `LOOK_FRAME`).
- **Monster je Welt** (leicht, mittel, stark) für die Welten 3–24 sind seit 01.12.2026 im Spiel
  (`MONSTER_LOOKS_LIVE = true`): 56 Modelle aus `tools/monster/monster_aufsatz.py` (Glitzerling aus `glitzerling.py`),
  mit `tools/modelle_verkleinern.py` auf 5 000 / 7 000 / 9 000 Dreiecke, Texturen höchstens 512 Pixel
  (`tools/app_groesse.py`). Jedes Modell vorher und nachher gerendert, je Welt ein Kampfbild (`--monster-vorschau`).
- **Fehler behoben:** `boss_aufsatz.py kristall_kaefer` brach mit einer aus der Schleimmutter übernommenen
  Kronen-Prüfung ab und baut wieder.

### Schlangenhöhle: Planet 16, Level 151–160

`Battlefields.ADVENTURE` hat 16 Planeten, `GameData.LEVEL_COUNT` ist 160. Zwei neue Welten:

| Welt | Monster (leicht, mittel, stark) | Boss |
|---|---|---|
| 31 Schlangennest (Level 151–155) | Schlüpfling, Haubenflatterer, Schuppenpanzer (`tools/monster/schlangennest.py`) | Schlangenkönigin |
| 32 Thron der Zauberin (Level 156–160) | Haubenwicht, Zirkelzischer, Thronwächter (`tools/monster/zauberthron.py`) | Schlangenzauberin |

Werte (Leben, Tempo, Schaden) sind die der Grundarten (Schleimling, Tentakler, Panzerkäfer, Schleimmutter bzw. Krabbler,
Zombie, Brecher, Koloss); die Stärke der Level folgt der bisherigen Kurve ab Level 51 ohne eigene Feinabstimmung.

Probe vom 30.11.2026 (Profil „durchschnitt“, je 4 Kämpfe): Level 143 3/4, 146 4/4, 150 4/4 · Level 151 4/4, 153 4/4,
155 4/4, 158 4/4, 160 3/4. Die neuen Level schließen damit ohne Bruch an; das Balance-Labor hat sie noch nicht gesehen.

Die Meldung „Neuer Planet entdeckt“ zeigt 16 Planeten; die Reihe passt die Größe der kleinen Planeten an die Breite an.
Lange Weltnamen ohne Bindestrich („Thron der Zauberin“, „Schlund des Schwarzen Lochs“) brechen im Reiter „Kampf“ am
Leerzeichen um. Prüfbild eines Spielstands: `--menushot=bild.png,kampf,stand:155` (mit `:planet` die Planetenmeldung).

**Geprüft:** `scripts/test.sh`, je ein Kampfbild aller 18 Bosse (`--boss-vorschau`) und der sechs Schlangen-Monster
(`--monster-vorschau`), Menübilder. Auf einem echten Handy noch nicht gemessen; die App wird durch die Modelle größer.

## App-Größe: Texturen und Dreiecke (30.11.2026)

Version 0.10.50 war 243 MB groß (0.10.49: 168 MB). Zwei Ursachen, beide behoben:

1. **Texturen der 3D-Modelle** lagen verlustfrei und in voller Größe in der App (rund 119 MB). Jetzt verlustbehaftet
   (Qualität 0,85, Normalen 0,9) und höchstens 1024 Pixel Kantenlänge. Die Regeln stehen in `tools/app_groesse.py`
   (`setzen` schreibt sie in die `.import`-Dateien, `bericht` zeigt die Größe der importierten Dateien nach Gruppen).
   Neue Modelltexturen bekommen die Regel erst nach `python3 tools/app_groesse.py setzen`.
2. **Dreiecke:** Die Boss- und Monster-Skripte bauen für Nahaufnahmen (Magma-Golem 121 000, Schleimmutter mit Krone
   114 000, Schlangen-Monster bis 34 000). `tools/modelle_verkleinern.py` bringt ein fertiges GLB auf ein Budget und
   behält Skelett, Gewichte, Abwicklung, Materialien, Bewegungen und den Schusspunkt.

| Modelle | Budget |
|---|---|
| Bosse | 14 000 (Schleimmutter mit Krone 22 000, Schrottkoloss 20 000 mit dem Zusatz `kleinteile`) |
| Monster leicht / mittel / stark (Schlangenhöhle, Planeten 13–15) | 5 000 / 7 000 / 9 000 |
| Nerd, Biker, Lilli | 16 000 (die übrigen Helden haben rund 13 000) |

So verkleinert das Werkzeug (seit 02.12.2026): Es verbindet zuerst die Flächen wieder (im GLB hängt jede Fläche mit
eigener Farbe oder harter Kante einzeln – verkleinert man so, reißen die Kanten auf, beim Tempelkoloss war das Gesicht
zerfranst). Dann schont es Kleinteile (Augen, Brauen, Zähne; unter 200 Dreiecken), Stellen, an denen ein anderes Teil
dicht aufliegt (eingelegte Linien, Fugen, Nähte), und aufgemalte Muster auf glatten Flächen (Schwarzes Loch des
Schlundwächters). Gespart wird an den freien großen Flächen und am Grundkörper unter der Rüstung.

Reicht das nicht (Figur liegt mehr als etwa das Doppelte über dem Budget und besteht fast nur aus Details): die Figur
mit `KANTEN_SEGS=1` neu bauen (jede Kante mit einer statt zwei oder drei Flächen gebrochen, `tools/monster/kantig.py`),
dann verkleinern. So gebaut: Skarabäus (10 900 → 6 400 → 5 000) und Laternenflatterer (15 400 → 10 200 → 7 000).

**Immer vorher/nachher ansehen**, von vorn und nah am Gesicht (`game/tests/boss_portrait.gd`, letzter Wert `kampf`),
nicht nur im Kampfbild: Dort sind die Figuren so klein, dass Schäden nicht auffallen.

**Nach jedem Neubau** eines Bosses, Monsters oder Premium-Helden: das GLB mit `modelle_verkleinern.py` auf sein Budget
bringen, bevor es nach `game/models/` kommt. Die großen Fassungen sind für Mockup-Seiten gedacht, nicht fürs Spiel.

Ergebnis: importierte Dateien 225 MB → 104 MB, die App damit etwa 130 MB (gemessen wird beim nächsten Bau).
Geprüft: jedes der 27 Modelle vorher und nachher von vorn gerendert, Kampfbilder vorher/nachher, `scripts/test.sh`.

## Planeten 13–15: kantige Steinfiguren (01.12.2026, im Spiel seit 02.12.2026)

Die Welten 25–30 (Geistermond, Tempelplanet, Schwarzes Loch) bekommen je vier eigene Figuren nach den Entwürfen vom
09.11. (`Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13…15_uebersicht.png`). Der erste Nachbau
(Aufsätze auf den Grundmodellen, `tools/monster/planeten_13_15.py`, inzwischen entfernt) fiel im Mockup durch: „komplett überarbeiten,
alle Komponenten haben nur geringe Ähnlichkeit mit der Vorlage, die Detailtiefe ist nicht ausreichend“. Seitdem wird
jede Figur aus klar geschnittenen Teilen gebaut, mit Maßen, die aus der Vorlage abgegriffen sind.

| Datei | Figuren |
|---|---|
| `tools/monster/kantig.py` | Baukasten: `hull`, `slab_xz`, `from_faces`, `sweep`, `arc_slab`, `limb`, `ngon_ring`, `frustum`, `chain_blocks`, `ridge_plate`, `pyramid_gem`, `open_shell`, `tone`/`bake_tones`, `tag`/`bind_tagged`, `guard_first`, `join_final` |
| `tools/monster/geistermond.py` | Geisterlein (Schleimling-Skelett), Laternenflatterer (Tentakler-Skelett) |
| `tools/monster/geistermond_ritter.py` | Steinritter (Brecher), Mondgeist (Koloss, ohne Beine: Schildleib) |
| `tools/monster/tempelplanet.py` | Skarabäus-Krabbler (Panzerkäfer), Maskenflieger (Tentakler), Steinwächter (Brecher), Tempelkoloss (Koloss) |
| `tools/monster/schlund.py` | Schattenkugel (Schleimling), Leerenflügler (Tentakler), Sternenpanzer (Panzerkäfer); Platten auf der Kugel mit `sphere_plate` |
| `tools/monster/schlund_waechter.py` | Schlundwächter (Koloss); braucht `schlund.py` und Helfer aus `geistermond_ritter.py` |

Regeln, die sich dabei ergeben haben:

- **Maße aus der Vorlage:** Ausschnitt der Figur vergrößern, mit `px_map` Bildpunkte in Modellmaße umrechnen. Ist die
  Figur im Entwurf leicht gedreht (Geisterlein: 14°), die Drehung herausrechnen und im selben Winkel vergleichen.
- **Farbe je Ecke statt Textur:** `tone()` gibt jedem Teil einen Ton, `bake_tones()` malt ihn je Ecke ins Netz (ruhige
  Maserung, Ecken dunkler, gebrochene Kanten heller). Scharf in jeder Größe, keine Bilddateien.
- **Godot und die Farbe je Ecke (geprüft 01.12.2026):** Godot behandelt die Werte wie sRGB und rechnet sie selbst nach
  linear um; `bake_tones()` legt sie deshalb als sRGB ab. Und: Für das erste Material eines Netzes setzt Godot die
  Farbe je Ecke nicht. `join_final()` stellt deshalb ein Teil mit fester Farbe nach vorn, `guard_first()` setzt bei
  Netzen ohne solches Teil ein winziges verstecktes Dreieck davor.
- **Licht im Kampf (gemessen 01.12.2026 mit Würfeln in zwei Welten):** Flächen erscheinen im Kampf etwa 2,85- /
  2,35- / 2,7-mal (Rot / Grün / Blau, linear) so hell wie ihre Grundfarbe. Helle Steintöne bleichen dadurch zu Weiß
  aus. `kantig.py` legt deshalb alle Grundfarben entsprechend dunkler ab (`GAME_LIGHT`, `game_color`,
  `fit_game_light` am Ende jedes Baus: Farbe je Ecke, feste Materialfarben, bemalte Haut). Die Töne in `tone()` sind
  die Farben, die man im Kampf sehen soll. Zum Prüfen: `game/tests/boss_portrait.gd` mit Helligkeit 2,5 als letztem
  Wert (entspricht etwa dem Kampf) und Kampfbilder.
- **Eingezogene Umrisse:** vor `bmesh.ops.triangulate` die Flächenrichtung berechnen (`face.normal_update()`), sonst
  zerlegt Blender sie falsch.
- **Flügel und Beine:** Gewichte schon am Einzelteil setzen (`tag`), am Ende `bind_tagged`. Flügel nach Abstand von
  der Mitte auf die fünf Flügelknochen verteilt, Beine starr je Knochen.
- **Prüfen:** Vergleich deckungsgleich zur Vorlage (Blender), dazu ein Bild aus Godot (`game/tests/boss_portrait.gd`)
  und Kampfbilder mit `--monster-aussehen=` / `--boss-aussehen=`. Für Farben gilt das Kampfbild.
- **Lagen immer prüfen (Regel seit 10.12.2026):** Wo Teile übereinander liegen (Binden, Tücher, Bänder, Riemen,
  Rüstungsplatten), liegt jedes Teil klar über dem darunter. Keines sticht durch ein anderes, auch nicht an
  Kreuzungen. Vor jedem Prüfbild für die Freigabe zählen, wie viele Flächen verschiedener Teile sich schneiden
  (zum Beispiel mit `mathutils.bvhtree.BVHTree.overlap` je Teilepaar, vor dem Zusammenfügen): Das muss 0 sein,
  Ausnahmen ausdrücklich nennen. Dazu Nahbilder aus mehreren Richtungen ansehen, auch in den Bewegungen.

**Im Spiel (02.12.2026):** Nach neun Abstimmungsrunden im Mockup sind alle zwölf Figuren den Welten zugeordnet
(`GameData.WORLDS`: `boss_looks`, `monster_looks`, `monster_names`; `Models.LOOK_DATA`). Die zwei Welten eines Planeten
teilen sich die Figuren, sie sitzen aber je Welt auf anderen Gegnerarten:

| Planet | Welten | leicht | mittel | stark | Boss |
|---|---|---|---|---|---|
| Geistermond | 25, 26 | Geisterlein | Laternenflatterer | Steinritter | Mondgeist |
| Tempelplanet | 27, 28 | Skarabäus | Maskenflieger | Steinwächter | Tempelkoloss |
| Schwarzes Loch | 29, 30 | Schattenkugel | Leerenflügler | Sternenpanzer | Schlundwächter |

Modelle unter `game/models/enemies_v2/monster/` und `…/bosse/` (`mond_*`, `tempel_*`, `schlund_*`), auf Budget
verkleinert (5 000 / 7 000 / 9 000 / Boss 14 000; Maskenflieger liegt mit 5 600 schon darunter). Portal-Bilder
`game/ui/bosse/welt_25…30.webp` mit Kampflicht (`tools/boss_portraits.py`, `LOOK_FRAME`). Geprüft: jede Figur
vorher/nachher von vorn, Kampfbilder aller sechs Welten (Monster- und Boss-Level), `scripts/test.sh`.

## Meshy-Bosse v7 (15.12.2026)

Fünf Bosse neu aus Meshy v7 (ChatGPT-Vorlagen im Stil der Monster), je 14 000 Dreiecke, im Spiel seit 15.12.2026:

| Boss | Level | Skript | Skelett und Bewegung |
|---|---|---|---|
| Giftkröte | 21–25 | `tools/monsters/build_giftkroete.py` | eigenes Skelett: Arme, Hinterbeine, Kopf; Gehen = Hüpfen, Angriff = Aufblähen und Bauchstoß |
| Kristallkäfer | 26–30 | `tools/monsters/build_kristallkaefer.py` | sechs Beine, Dreifuß-Gang; Angriff = Aufbäumen und Zuschnappen |
| Donnerriese | 86–90 | `tools/monsters/build_zweibeiner.py` | Zweibeiner |
| Pilzriese | 116–120 | `tools/monsters/build_zweibeiner.py --angriff-unter-hut` | Zweibeiner, Arme bleiben unter dem Hut |
| Schlundwächter | 141–150 | `tools/monsters/build_zweibeiner.py` | Zweibeiner |

Wichtig bei Meshy-Modellen ohne Skelett: Drehung des Elternknotens in das Netz übernehmen, Nähte der Textur mit
`remove_doubles` schließen und beim Verkleinern schützen (Gruppe „DEC“, Faktor 50), Teile vor dem Verkleinern in
Gruppen `P_*` merken. Höhen in `models.gd`: Giftkröte 2.2 und Pilzriese 4.0 (so groß wie die alten Bosse).
Porträts: `NUR=5,6,18,24,29,30 python3 tools/boss_portraits.py`; Kristallkäfer mit Ausschnitt (0.75, 0.75, 0.25),
damit das Gesicht unter den Kristallen zu sehen ist.

## Monster und Bosse v8 (15.12.2026)

Nach dem Vergleich „Monster alt gegen neu“ hat der Nutzer alle 14 neuen Figuren freigegeben („ja, bau alle neuen
Monster und Bosse ins Spiel ein“). Rohmodelle, Bau und Spielfassungen: `Vorlage_Raw/Monster_Roh/Modelltests_v8`
(`LIESMICH_CLAUDE.md`, Ordner `spiel/`). Die GLBs ersetzen die bisherigen Dateien gleichen Namens:

| Figur | Datei | Höhe vorher → jetzt |
|---|---|---|
| Schleimling (Welt 1, Grundmodell aller eingefärbten Schleimlinge) | `enemies_v2/schleimling.glb` | 0,85 → 1,05 |
| Panzerkäfer (Welt 1, Grundmodell) | `enemies_v2/panzerkaefer.glb` | 0,85 → 0,95 |
| Frostknäuel, Giftkaulquappe, Nebelirrlicht, Gewittertropfen, Schlüpfling | `monster/{frost,gift,nebel,sturm,nest}_schleimling.glb` | 1,0 → 1,13 · 0,55 → 0,68 · 0,94 → 0,83 · 1,03 → 0,86 · 1,15 → 1,39 |
| Glitzerwicht, Goldbrecher | `monster/glitzer_krabbler.glb`, `glitzer_brecher.glb` | 1,6 → 1,65 · 2,26 → 2,05 |
| Schleimmutter, Sturmwolke, Schlangenkönigin, Schlangenzauberin, Edelsteingolem | `bosse/…` | 1,6 → 2,45 · 2,9 → 2,85 · 3,0 → 2,75 · 3,4 → 3,35 · 3,3 → 3,6 |

- **Höhen:** Das Spiel skaliert auf die Höhe. Die neuen Figuren haben andere Proportionen (die Schleimlinge sind höher
  als breit, die alte Schleimmutter war doppelt so breit wie hoch). Neue Höhe = alte Höhe × √(Breite/Höhe alt ÷
  Breite/Höhe neu), damit die Figur im Kampf etwa gleich viel Platz einnimmt; danach im Kampfbild nachgeprüft
  (Giftkaulquappe etwas größer gesetzt).
- **Fehler und Regel:** Glitzerwicht, Goldbrecher und Edelsteingolem haben das Skelett aus der Meshy-API. Es ist in
  Zentimetern gebaut (Knoten `Armature` mit Maßstab 0,01, Knochen ×100). Blender zeigt das richtig, Godot nicht: Im
  Kampf erschienen riesige blaue Flächen, der Golem fehlte. Behoben, indem der Maßstab in Knochen und Bewegungen
  übernommen wird (`Armature` Maßstab 1, Ortsschlüssel ×0,01), Skript
  `Vorlage_Raw/Monster_Roh/Modelltests_v8/werkzeug/skelett_masstab.py`. **Vor dem Einbau prüfen:** Der Knoten
  `Armature` im GLB darf keinen Maßstab tragen.
- **Texturen:** Godot packt die eingebettete Textur als `<id>_Image_0.png` (Zauberin `…_Zauberin.jpg`) aus; die alten
  ausgepackten Texturen sind entfernt. Danach `python3 tools/app_groesse.py setzen` und neu importieren.
- **Porträts** Welt 1, 16, 17, 31, 32 neu (`NUR=1,16,17,31,32 python3 tools/boss_portraits.py`), Ausschnitt
  Schleimmutter (1,0, 1,0), Zauberin (0,5, 0,5).
- **Geprüft:** Kampfbilder vorher/nachher der Monster-Level 3, 13, 23, 38, 78, 83, 153 (`--monster-vorschau`) und der
  Boss-Level 5, 80, 85, 155, 160 (`--boss-vorschau`), Porträts, `scripts/test.sh`.

## Bosse v9: Zombie-Koloss, Frost-Yeti, Magma-Golem, Kristallriese, Wolkeneule (15.12.2026)

Neu mit Meshy aus den Vorlagen `Vorlage_Raw/Monster_Neu_v2/entwurf/` (je vorn, links, hinten), Bau und Credits:
`Vorlage_Raw/Monster_Roh/Modelltests_v9/LIESMICH_CLAUDE.md`. Die GLBs ersetzen `enemies_v2/bosse/<id>.glb`.

| Boss | Welt / Level | Höhe vorher → jetzt |
|---|---|---|
| Zombie-Koloss | 2 / 10 | 3,0 (Grundmodell Koloss) → 3,45 |
| Frost-Yeti | 3 / 15 | 2,7 → 2,9 |
| Magma-Golem | 4 / 20 | 3,3 → 3,6 |
| Kristallriese | 10 / 50 | 3,2 (bleibt) |
| Wolkeneule | 22 / 110 | 2,4 (bleibt) |

- Höhen nach derselben Regel wie v8 (Breite/Höhe in Ruhehaltung), im Kampfbild nachgeprüft
  (`Modelltests_v9/kampf_alt_neu.png`).
- Texturen: Godot packt sie als `<id>_<id>_statisch_sauber.jpg` aus; die alten ausgepackten Texturen (Farbe,
  Leuchten, Galaxie, Augen) sind entfernt. `tools/app_groesse.py setzen`, neu importiert.
- Porträts Welt 2, 3, 4, 10, 22 neu (`NUR=2,3,4,10,22 python3 tools/boss_portraits.py`); Zombie-Koloss mit weiterem
  Ausschnitt (0,68), damit er das Logo nicht ganz füllt (Wunsch des Nutzers).
- Im Kampfbild wirkt ein Boss während Dauerbeschuss heller: Das ist das Treffer-Aufblitzen, nicht das Material.

## Kinderbosse und neue Monster, Welten 25/27/29 (17.12.2026)

Bisher hatten die Welten 25/27/29 dieselben Monster und denselben Boss wie die jeweils folgende Welt. Seit 17.12.2026
haben sie eigene Monster und einen **Kinderboss** (kleinere Form des großen Bosses, 60 % Leben über
`"boss_hp": 0.6` in `GameData.WORLDS`, nur im Abenteuer; `GameData.world_boss_hp`). Entwürfe von ChatGPT, Modelle
von Meshy (`Vorlage_Raw/Kinderbosse_v1/`), Skelette und Bewegungen: `Vorlage_Raw/Kinderbosse_v1/bau/LIESMICH_CLAUDE.md`.

| Welt | Kinderboss | leicht | mittel | stark |
|---|---|---|---|---|
| 25 Mondruinen | Mondgeistchen (h 2,3) | Kerzenwicht (1,0) | Mondmotte (1,1, fliegt) | Wasserspeier (1,8) |
| 27 Tempelschlucht | Tempelkolösschen (2,4) | Goldmünzling (0,95) | Sphinxkätzchen (1,25) | Fackelwächter (1,9) |
| 29 Trümmerfeld | Schlundwächterchen (2,45) | Kometling (0,95, fliegt) | Trümmerkrabbe (1,15) | Sternenstaub-Golem (2,0) |

- Dateien: `enemies_v2/bosse/<id>.glb` (Kinderbosse, 10 080 Dreiecke), `enemies_v2/monster/<id>.glb` (5 000 / 7 000 /
  9 000). Godot packt die Textur als `<id>_Image_0.png` aus; `tools/app_groesse.py setzen` begrenzt Monster auf 512.
  Achtung: `setzen` stellte dabei auch App-Icon und Kopfleiste um – diese Änderungen nicht übernehmen.
- **Leuchten:** Flamme (Kerzenwicht), Fackel (Fackelwächter) und Schweif (Kometling) bekommen im Spiel einen Leuchtkern
  mit Schein und Flackern: Knochen „Leuchten“ (`tools/monsters/leuchtknochen.py`), `glow` in `Models.LOOK_DATA`,
  `Models.add_glow`.
- Eigenschaften und Kinderboss-Fähigkeiten: `MonsterTraits.WORLD`/`BOSS` 24, 26, 28 (0-basiert), `BossSkills`
  (`mondsegen_klein`, `spukchen`, `steinhaut_klein`, `tempelwache`, `schwarzes_loechlein`, `mini_horizont`).
  Kometling zerplatzt an der Mauer in Eissplitter (`burst: eis`).
- Namen der Level 121–125, 131–135, 141–145 an die neuen Monster angepasst; Boss-Level heißen „Das Mondgeistchen“,
  „Das Tempelkolösschen“, „Das Schlundwächterchen“.
- Porträts Welt 25, 27, 29 neu; Welt 28 (Tempelkoloss) weiter herausgezoomt, damit Krone, Gesicht und Schultern zu sehen
  sind (Wunsch des Nutzers, `NUR=25,27,28,29 python3 tools/boss_portraits.py`).
- Geprüft: `scripts/test.sh` (Baukasten-Prüfung W25/27/29 auf die neuen Eigenschaften umgestellt), Kampfbilder der
  Level 121, 125, 131, 135, 141, 145.

## Feature-Monster (20.12.2026)

Fünf eigene Gegnerarten (nicht nur Aussehen): Schneeball-Roller, Giftpfeilschütze, Mechaniker-Bot, Ballonfahrer,
Skarabäus-Königin. Rohmodelle von Meshy, Skelett und Bewegungen: `Vorlage_Raw/Feature_Monster_v1/LIESMICH.md`.
Regeln und Welten: `docs/MONSTER_BAUKASTEN.md`, Abschnitt „Feature-Monster im Spiel“.

- Dateien: `enemies_v2/monster/<id>.glb` (5 000 / 7 000 / 7 000 / 7 000 / 9 000 Dreiecke; die Königin mit
  `tools/modelle_verkleinern.py` von 10 080 auf 9 000). Textur als `<id>_Image_0.png`, 512 Pixel über
  `tools/app_groesse.py setzen` (die dabei mit umgestellten fremden `.import`-Dateien zurückgesetzt).
- Daten: `GameData.ENEMIES` (eigene Art, `own_look`), `Models.ENEMIES` (eigene Datei, Höhe, Schrittlänge; der
  Ballonfahrer fliegt mit „Fly“), `MonsterTraits.FEATURE`.
- Neu im Kampf: `roller` (Wachsen, Schneestaub), `eierleger` (Ei statt verkleinertem Monster, `Enemy.make_egg`;
  Skarabäen im Aussehen von Welt 28 über `look_level`), Schweißstrahl (`weld`), drei Passagiere fallen im Bogen aus
  dem platzenden Ballon (`carry_n`, `balloon`). Die Wellenvorschau nennt das Feature-Monster mit.
- Prüfung: `scripts/test.sh` (Level 15: „rollt“; Baukasten Welten 5, 19–22, 27, 28: „schuss“, „schweissen“,
  „ballon_geplatzt“, „ei_gelegt“), Prüfbilder mit `--monster-vorschau` (stellt das Feature-Monster vor die Mauer).
