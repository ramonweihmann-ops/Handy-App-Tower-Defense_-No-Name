# Champions im Kampf und Schussanimationen – Konzept (16.11.2026)

Rückmeldung des Nutzers beim Spielen: Viele Champions sehen von hinten noch „komisch“ aus, und nur die
Schussanimation von Dusty Jo gefällt. Die übrigen wirken wie Striche, Brockens Raketen sind durchsichtig.

## 1. Champions von hinten

### Befund

| Champion | Modell im Kampf heute | Zustand |
|---|---|---|
| Dusty Jo | eigenes Comic-Modell (Meshy, `models/heroes_v2/dusty_jo.glb`) | gut, passt zum Bild |
| Iska, Brocken, Volta, Kalle, Käpt'n Margot, Lynx, Fritzi | Standardfiguren aus einem kostenlosen Paket (Quaternius, `models/heroes/`), nur eingefärbt | passen nicht zum Comic-Bild |
| Fünkchen, Pip, Rollo, Nova | **gar kein Modell**, das Spiel baut eine einfache Klötzchenform | sehen am schlechtesten aus |

Ursache: Dusty Jo war der Pilot. Die übrigen elf Champions wurden nie als Comic-Modell gebaut. Das Spiel lädt alles
richtig, es gibt nur noch keine passenden Modelle.

### Weg für neue Figuren (festgelegt 13.12.2026)

1. **Idee und Vorlagen (ChatGPT):** Entwurf, dann Ansichten vorn, links, hinten im Comic-Stil.
2. **3D-Grundform (Meshy, über ChatGPT):** Bild zu 3D aus den drei Ansichten, etwa 30 Credits je Figur. Zuerst
   die vorhandenen Meshy-Credits aufbrauchen; ob danach Meshy oder Tripo, entscheidet der Nutzer.
3. **Feinschliff (Claude, Blender):** Dreiecke aufs Handymaß (10.000–16.000), Fehler korrigieren (Beinzahl, Finger,
   verschmolzene Teile), Skelett, Bewegungen, Waffe mit Mündungspunkt, Änderungswünsche aus den Kommentaren.
4. **Mockup und Freigabe**, erst dann ins Spiel. Einfache Teile (Waffen, Geschosse, Schilde) baut Claude direkt in
   Blender, dafür lohnt Meshy nicht.

Die Premium-Helden vom 27.11. bis 12.12. (Fünkchen, Lilli, Nerd, Biker, Jaspa, Mister Smoking, Bello) sind ganz in
Blender gebaut (`tools/heroes/*_premium.py`).

### Weg (wie bei Dusty Jo)

1. **Vorlagen (ChatGPT, kostenlos):** je Champion drei Ansichten im Comic-Stil der Heldenbilder
   (`game/ui/heroes2d/`): von vorn, links und **hinten**, A-Pose, leere Hände. Die Waffe baut Claude getrennt, damit
   sie beim Bewegen fest in der Hand sitzt.
2. **Modell (Meshy, kostet):** Bild zu 3D aus den drei Ansichten, wie bei Dusty Jo (Meshy 7.1, Multi-View,
   angezeigt **30 Credits je Champion**). Elf Champions zusammen etwa **330 Credits**. Freigabe gruppenweise.
3. **Skelett, Waffe und Bewegungen (Claude, kostenlos):** wie bei Dusty Jo mit `tools/heroes/build_dusty_jo.py`:
   Idle, Shoot, Victory, Waffe mit Mündungspunkt. Fünkchen (Drache), Pip (Roboter) und Rollo (Panzer) bekommen
   eigene einfache Bewegungen (Flügelschlag, Schweben, Kettenrollen).
4. **Prüfbild** im Kampf von hinten, dann Freigabe je Champion.

Vorgeschlagene Reihenfolge: zuerst die vier ohne Modell (Fünkchen, Pip, Rollo, Nova), dann die Start-Champions
(Iska, Brocken, Kalle, Fritzi), dann Volta, Käpt'n Margot, Lynx.

## 2. Schussanimationen

### Befund

- Alle Champions außer Dusty Jo schießen mit **flachen Bildfolgen** von ChatGPT (`game/fx/<name>_geschoss.webp`). Im
  schrägen Kamerablick wirken sie wie Striche. Brockens Rakete ist zusätzlich halb durchsichtig gezeichnet
  (Deckkraft 0,9 im Bild und im Spiel).
- Dusty Jo wirkt gut, weil der Schuss **räumlich** gebaut ist: Mündungsfeuer am echten Mündungspunkt der Waffe, eine
  leuchtende Kugel mit Leuchtspur in 3D, kurzer Rückstoß in der Bewegung.

### Weg: echte 3D-Geschosse und Partikel statt flacher Bilder

Grundsatz: **Was fliegt, ist ein kleines 3D-Objekt** (Kugel, Rakete, Eissplitter, Kanonenkugel). **Was leuchtet, raucht
oder brennt, sind Partikel** in Godot. Die Bildfolgen von ChatGPT bleiben nur für Einschläge und Explosionen, wo sie
gut aussehen. Die kleinen Geschosse baut Claude selbst in Blender (kostenlos). Meshy lohnt sich dafür nicht: Die
Formen sind einfach, und Meshy liefert zu viele Dreiecke.

| Champion | Geschoss | Mündung | Spur | Einschlag |
|---|---|---|---|---|
| Dusty Jo | bleibt wie jetzt (Vorbild) | | | |
| Iska | kurze, helle Leuchtspur-Kugeln in schneller Folge (wie Dusty, schmaler) | Mündungsfeuer im Wechsel, Hülsen fliegen seitlich | kurze Leuchtspur | Funken |
| Brocken | **massive 3D-Rakete** (rot-grau, deckend), dreht sich leicht | Rückstoß-Rauch nach hinten | Feuerstrahl am Heck und Rauchfahne | große Explosion (Bildfolge, freigegeben) |
| Volta | **Blitz als gezackter Leuchtstrahl**, flackert, springt von Gegner zu Gegner | Funkenring am Gerät | Nachglühen | Funkenregen |
| Kalle | **Eissplitter** (3D-Kristall) | Frostwolke | Schneeflocken-Partikel | Eisbruch, Splitter fliegen |
| Käpt'n Margot | 5–7 kleine glühende Schrotkugeln im Fächer | großes Mündungsfeuer mit Rauchwolke | kurze Spuren | kleine Funken |
| Lynx | sehr schnelle, dicke Leuchtspur; kurz vorher ein dünner Ziellaser | heller Blitz | lange Spur | heller Treffer mit Ring |
| Fritzi | **echte Flammen als Partikel** im Kegel (kein Bild) | Zündflamme | | Glut am Gegner |
| Fünkchen | Sternenatem: Band aus kleinen leuchtenden Sternen | Funkeln am Maul | Sternenstaub | Sternregen |
| Pip | grüne Energiebolzen | kleiner Lichtring | | grünes Reparaturfunkeln an der Mauer |
| Rollo | **3D-Kanonenkugel** im Bogen | dicke Rauchwolke | Rauchspur | Staubring und Rückstoß |
| Nova | violette Schwerkraftkugel mit wirbelnden Teilchen | Wirbel | | Sog nach innen |

Andere KI-Werkzeuge: Video-KIs (Runway, Pika und ähnliche) erzeugen Filme, keine Effekte, die sich im Spiel frei
drehen und wiederholen lassen. Für Spieleffekte gibt es Programme wie EmberGen, sie kosten Lizenzgebühren und
liefern am Ende wieder Bildfolgen. Darum ist der Weg oben besser: Er kostet nichts und sieht aus jedem Blickwinkel
räumlich aus.

### Ablauf

1. Claude baut zuerst **Brocken** (Rakete), **Volta** (Blitz) und **Fritzi** (Flammen) neu, weil sie am meisten stören.
2. Ein **Effekt-Labor** im Spiel spielt alle Schüsse nebeneinander ab; der Nutzer bekommt ein kurzes Video (GIF) je
   Champion zur Ansicht.
3. Freigabe je Champion, dann die übrigen.
4. Einstellung „Effekte: bisher / neu“ bleibt, bis alle freigegeben sind.

## Stand 17.11.2026: alle zwölf Champions mit neuem Modell

Alle Champions nutzen die neuen Comic-Modelle (`game/models/heroes_v2/`, Bauskripte in `tools/heroes/`), seit
0.10.13 ohne Schalter für alle sichtbar. Die Waffen der sieben Menschen sind Platzhalter aus Grundformen, bis die
Meshy-Waffen aus Auftrag W2 da sind (Vorlagen: `Vorlage_Raw/Waffen_Roh/`).

**Regel des Nutzers (17.11.2026):** Solange er der einzige Tester ist, wird alles Neue sofort für alle sichtbar
eingebaut, ohne Entwicklermodus oder Prüfschalter. Die Testkarte steht immer unter Spielmodi.

## Stand 18.11.2026: gemalte Schusseffekte von ChatGPT (v2)

Seit 0.10.23 (Volta), 0.10.24 (Dusty Jo, Iska, Lynx) und 0.10.25 (Kalle, Käpt'n Margot, Pip, Fünkchen, Rollo, Nova)
kommen Mündungsblitz, Geschoss und Einschlag dieser Champions als Bildfolgen von ChatGPT
(`Vorlage_Raw/Schusseffekte_<held>_v<n>/`, jeweils die neueste Fassung). Übernahme mit
`tools/effekte/import_schuss_v2.py game/fx <held> …`; das Werkzeug dreht die Bilder (Schussrichtung im Bild nach
rechts → im Spiel nach oben) und trägt die **im Spiel abgestimmten Größen** ein (Tabelle TUNING im Werkzeug).
ChatGPTs eigene Größen passen zu seiner Vorschau, nicht zu unserer Kamera.

| Darstellung (JSON) | Wirkung im Spiel | Champion |
|---|---|---|
| `leuchtspur` | Streifen fliegt mit der Kugel, Spitze vorn, wiederholt nur die hellen Bilder (`schleife_bilder`) | Dusty Jo |
| `bolzen` | wie Leuchtspur, kürzer (Wunsch 18.11.: Iskas Bolzen nicht zu lang gezogen) | Iska |
| `leuchtspur` (Bündel) | drei glühende Schrotkugeln je Geschoss, mehrere Bündel im Fächer | Käpt'n Margot |
| `bolzen` | Energiebolzen, Kanonenkugel, Schwerkraftkugel | Pip, Rollo, Nova |
| `durchschuss` | Linie von der Mündung bis zum Ziel, endet auf dem Bildschirm genau dort (`FxSprite.span`) | Lynx |
| `bogen` | Strahl über die ganze Strecke, auch beim Überspringen auf Nachbarn (battle.fire_chain) | Kalle |
| `bogen` (Atem) | Drachenatem bis unten vorn an den Gegner; Flammenbögen legen sich um ihn (`freie_mitte` je Gegner, `laenge_anteil`), Wunsch 18.11.: den Gegner nicht verdecken | Fünkchen |
| Blitzbogen (`bogen`) | ein Bogen je Sprung der Kette, gespannt wie der Durchschuss (`FxSprite.span`) | Volta |
| Wirbel | Novas Schwerkraftfeld, läuft im Tempo aus der JSON (battle.gravity_well) | Nova |

- Fliegende Geschosse werden nicht in die Tiefe verkürzt, sonst sind sie bei der flachen Kamera nur Punkte.
- **Schüsse enden immer am Gegner (Regel 14.12.2026):** Jede Linie von der Waffe zum Ziel (Strahl, Blitz,
  Durchschuss) wird mit `FxSprite.span` gespannt, nie mittig mit `FxSprite.play` und Länge gesetzt. `play` legt das
  Bild flach an die Mitte der Strecke; bei weit entfernten Gegnern ragt es dann auf dem Bildschirm über sie hinaus
  (Voltas Blitz reichte so bis ans Ende der Brücke). Prüfen mit `--shot-show=<ordner> --shot-far` (Gegner weit hinten).
- **Voll deckend (Entscheidung 18.11.2026):** Gemalte Schusseffekte (`v2` oder `deckend` in der JSON) werden nicht
  mehr auf 80 % gedämpft. Das sieht kräftiger aus; die Explosionen bleiben dafür bewusst klein. Alle übrigen
  Effekte (Explosionen, Fähigkeiten, Strahlen) behalten die Dämpfung (`FxSprite.ALPHA`).
- Abnahme: Aufnahme im Spiel mit fester Bildrate (`--fixed-fps 20`, sonst ruckelt der Film bei langsamem Rechner)
  und `--shot-show=<ordner>`, je Champion Eiswelt (Level 12) und Raumdock (Level 3), dem Nutzer nebeneinander zeigen.
- Alle Champions haben gemalte Schusseffekte, außer Brocken (3D-Rakete) und Fritzi (Flammen als Partikel).

### Brocken und Fritzi (Stand 0.10.26, 18.11.2026)

- **Brockens Rakete:** 3D-Modell `game/models/fx/brocken_rakete.glb`, gebaut mit `tools/effekte/build_rakete.py` genau
  nach ChatGPTs freigegebenem Entwurf (`Vorlage_Raw/Schusseffekte_brocken_v2/`): rotes rundes Gehäuse, runde Spitze,
  zwei Metallringe, türkiser Leuchtstreifen (beidseitig, weil die Rakete sich dreht), abgerundete Flossen.
  Größe `Fx3D.ROCKET_SCALE` 1,25 (2,8 wirkte wie ein Raumschiff). Fluggeschwindigkeit `Battle.ROCKET_SPEED` 24 statt
  11 m/s, flache Bahn statt rundem Bogen (`Projectile._rocket_lift`: kurz steigen, fast gerade, zum Ziel absenken,
  höchstens gut 1 m). Die gemalte Rakete wurde verworfen: ein flaches Bild verkürzt sich nicht in die Tiefe und
  wirkte im Flug wie ein langer Stab.
- **Fritzis Flammen (seit 0.10.27):** ChatGPTs gemalte Fassung v4 (`Vorlage_Raw/Schusseffekte_fritzi_v4/`, Auftrag S5),
  vom Nutzer nach dem Vergleich im Team (Dusty Jo, Fritzi, Kalle) gewählt: schmaler Flammenstrahl von der Düse bis an
  den zugewandten Körperrand unten vorn (`Battle._flame_contact`), dort ein kleiner Flammenkontakt, der in
  Schussrichtung dreht, mit dem Gegner mitwandert und je Gegner skaliert wird (`kontakt`, `laenge_anteil` in der
  JSON, damit das Gesicht frei bleibt); bis zu drei weitere Gegner im Trefferkreis bekommen einen kleineren Kontakt,
  der Trefferkreis selbst wird nicht gezeichnet. Claudes Flammenzungen (`Fx3D.flame_burst`, 0.10.26) bleiben als
  Rückfall, falls die Bilder fehlen.

## Kampfanzeige: Ladekreise, Mauerleiste, Hinweispunkte (19.11.2026)

- **Ring unter jedem Champion** (`BattleHud._charge_ring`, wie im Mockup `Feld-*`): dunkle Spur; der Bogen lädt
  sich in der Farbe des Champions mit der Superfähigkeit auf (`Hero.ult_charge`), voll golden und blinkend, dazu
  „TIPPEN!“ über dem Kopf (liegt es auf dem Schild-Balken, rückt es knapp darüber). Ohne Superfähigkeit nur die Spur.
  Der frühere große Leuchtring in der Szene ist aus (`Hero.SHOW_3D_ULT_RING`), er überdeckte die Nachbarn.
- **Energiekern:** Ladering mit Prozent in einer Ebene vor den Knöpfen (`BattleHud.FrontLayer`), vorher verdeckte
  ihn das Knopfbild. Voll: Leuchten und „TIPPEN!“ mitten im Kern (darüber läge es auf der Plasma-Anzeige).
- **Mauerleiste:** gehört zum Anzeigebild, stand aber über der 3D-Szene und schnitt große Champions ab (Brockens Kopf).
  Sie wird aus den Bildstreifen genommen und als Fläche in der Szene gezeichnet, genau an derselben Stelle, in der
  Tiefe zwischen Mauer und Champions (`BattleHud._split_rail`, `_update_rail`). Geprüft mit allen zwölf Champions
  auf sieben Planeten.
- **Zahlen mit Einheit:** „/s“ bei Nachladen und „/ Vorrat“ beim Plasma rücken hinter die tatsächliche Zahlenbreite
  (`MockView.shift_text`), zweistellige Werte liefen vorher hinein.
- **Rote Punkte der Reiterleiste:** Regeln an einer Stelle (`MockScreen.nav_badges`), auf allen Seiten gleich, auch
  auf der Hauptseite „Kampf“ (dort fehlten sie, weil die Leiste zum Hintergrundbild gehört).
- Mockup: Brett „Kampf · Ladekreise“ neben den Schlachtfeldern zeigt die Zustände aus dem Spiel.

## Talente der vier neueren Champions (19.11.2026)

Auf „Held aufleveln“ zeigt der erste Talent-Platz jedes Champions ein Talent der Talente-Seite. Für Fünkchen, Pip, Rollo
und Nova gab es keins, ihr Platz war gesperrt. Jetzt hat jeder sein eigenes Talent; die Talente-Seite hat damit 12
statt 8 Talente. Wie alle Talente zieht man sie mit Sternen (bis Stufe 5), und sie wirken in jedem Kampf, auch wenn der
Champion nicht dabei ist.

| Champion | Talent | Wirkung je Stufe | Stufe 5 | Stelle im Code |
|---|---|---|---|---|
| Fünkchen | Funkenherz | Superfähigkeiten laden 4 % schneller | +20 % | `Battle.ult_rate_bonus`, `Hero._update_ult` |
| Pip | Werkzeugkiste | Booster laden 4 % schneller | −20 % Wartezeit | Bonus `booster_cd` (wie die Schiffswerft) |
| Rollo | Bollwerk | Schild +4 % | +20 % | Bonus `shield` (wie die Tech-Werft) |
| Nova | Schwerefeld | Gegner laufen 2 % langsamer | −10 % Tempo | `Battle.enemy_slow`, `Enemy._process` |

- Werte: `MetaData.TALENTS`, Boni: `Save.battle_bonus()`.
- Testkonto „alles frei“: fehlende Talente setzt das Spiel beim Laden auf Stufe 5, so sind die neuen sofort testbar.
- Symbole: gemalt von ChatGPT (`Vorlage_Raw/Talente_v3/`, seit 0.10.32), dazu ein neues Munitionslager; ganze Kachel
  256 × 256 mit Rand und eingemaltem Plus, auf der Talente-Seite als 44-Punkte-Feld (verlustfreies WebP).
  Munitionslager auf Wunsch (20.11.2026) 20 % größer: nur der leere Rand ist abgeschnitten (mittlere 213 × 213 der
  Kachel), das Motiv bleibt vollständig; bei 44 Punkten etwa 36 × 35 Punkte wie die anderen Symbole.
- Balance-Labor: `--talente=neu:5` (alle vier) oder `--talente=bollwerk:5,schwerefeld:0` setzt Stufen nach dem Profil;
  `scripts/talent-lab.py` vergleicht die Varianten. Die Profile verteilen ihre Talente reihum auf jetzt 12 statt 8
  Talente, wie beim echten Ziehen.

Erste Labormessung (19.11.2026, `scripts/talent-lab.py`, je Variante dieselben Level und Seeds):

| Profil, Level | Variante | Kämpfe | Siege | übriges Schild | Kampfzeit |
|---|---|---|---|---|---|
| durchschnitt, 36/38/40 | ohne die vier Talente | 6 | 100 % | 96 % | 283 s |
| | alle vier auf Stufe 5 | 6 | 100 % | 100 % | 276 s |
| | nur Funkenherz 5 | 6 | 100 % | 98 % | 280 s |
| | nur Werkzeugkiste 5 | 6 | 100 % | 99 % | 276 s |
| | nur Bollwerk 5 | 6 | 100 % | 97 % | 283 s |
| | nur Schwerefeld 5 | 6 | 100 % | 95 % | 288 s |
| anfaenger, 38/40 | ohne die vier Talente | 4 | 0 % | 0 % | 173 s |
| | alle vier auf Stufe 5 | 4 | 50 % | 43 % | 255 s |

Im Profil „durchschnitt“ gewinnt in diesen Leveln jede Variante, die Unterschiede zeigen sich nur am Schild. Für knappe
Kämpfe (Profil „anfaenger“) sind alle vier zusammen auf Stufe 5 ein großer Schritt; das sind aber auch 20 Sterne, so
viel wie vier andere Talente auf Stufe 5. Einzelwerte stimmen wir nach dem Spieltest ab.

## Trefferanimationen Brocken, Rollo, Nova (Explosionen_v2, 20.11.2026)

ChatGPT-Bildfolgen aus `Vorlage_Raw/Explosionen_v2/`, vom Nutzer im Vergleich auf Eisbrücke und Raumdock freigegeben.
Übernahme mit `tools/effekte/import_explosionen_v2.py` (Blätter unverändert, verlustfreies WebP). Nur die Einschläge
sind ersetzt; Mündungen, Geschosse und Abschussbewegungen bleiben.

| Champion | Effekt | Aufruf | Größe im Spiel |
|---|---|---|---|
| Brocken | `brocken_explosion` | `Battle.explode()` (auch Iskas Leuchtspur, Luftangriff, Explosiver Kettenblitz) | Radius × 1,55, 1,4–3,9 m (Rakete: 3,4 m) |
| Rollo | `rollo_einschlag` | `Projectile.play_impact()` | 2,75 m |
| Nova | `nova_einschlag` | `Battle.gravity_well()`, einmaliger Impuls | Radius × 1,9, 1,6–3,8 m (Feld 1,6: 3,05 m) |

- Einmal mit 24 fps (`tempo` 1.0 statt bisher 1.15 / 1.5 / 0.7), volle Deckkraft (`deckend`), ungedreht zur Kamera,
  kein zusätzliches Ausblenden (`ausblenden_s` 0). Werte stehen in der JSON, `FxSprite.area_opts()` liest sie.
- Maß aus der Vorschau: Brücke auf Höhe der Gegner etwa 300 px = gut 9 m, also etwa 32 px je Meter.
- Andere ungerichtete Treffer (Voltas Blitz) unverändert; Schaden, Radius, Sog und Dauer des Schwerkraftfelds unverändert.
- Geprüft im Spiel mit `--shot-show` (Level 14 Eisbrücke, Level 5 Raumdock), einzeln und alle drei gleichzeitig
  (`--testkarte=14,3,brocken+rollo+nova,god`).

## Lilli, die Blütenfee: erste Premium-Heldin (30.11.2026)

Dreizehnte Heldin, freigegeben am 30.11.2026 (Name, Angriff, Fähigkeiten, Preis, Hybrid). Vorlage
`Vorlage_Raw/Fee_Champion_v1`, Mockups „Weiße Fee“, „Blütenwirbel“ und „Heldenaufstellung“.

| Was | Wo | Inhalt |
|---|---|---|
| Daten | `GameData.HEROES["lilli"]` | Blütenfee, Waffe „Blütenwirbel“, Familie `petal`, 3 × 17 Schaden, Abstand 0,6 s, Magazin 6, Nachladen 1,5 s |
| Typ | `GameData.HERO_TYPE` = `hybrid` | zählt als Start-Heldin (`is_starter`) und bekommt dazugerufen den Verstärkungs-Bonus (`is_reinforcer`: +30 % Schaden, Team +6 %) |
| Preis | `MetaData.HERO_PREMIUM` | 550 Edelsteine (Paket 4,99 €), kein Level schaltet sie frei (`Save.hero_unlocked`); Preis je Held über `MetaData.hero_gems()` |
| Modell | `models/heroes_v2/lilli.glb` | gebaut mit `tools/heroes/fee_premium.py`, 22 600 Dreiecke, Bewegungen Idle (Schweben mit Flügelschlag), Pose, Shoot (Wurf), Victory; im Kampf mit `tint` abgedunkelt, weil ihr Weiß im Spiellicht überstrahlt |
| Menübilder | `ui/portraits`, `ui/heroes2d`, `ui/avatars` | das gemalte Bild aus der Vorlage, freigestellt |
| Logos | `ui/karten/petal_*.webp` | von Claude gezeichnet (`Vorlage_Raw/Faehigkeiten_Fee_v1`) |

**Angriff „Blütenwirbel“** (`battle/petal_shot.gd`, `Hero._throw_petals`): Je Wurf drei Blütenblätter. Sie lösen sich 0,1 s
nach Beginn der Wurfbewegung vor der rechten Hand (Mündung des Modells), jedes fliegt drehend in einem eigenen Bogen zu
einem eigenen Gegner und zieht Goldfunken hinter sich her. Sind weniger als drei Gegner da, treffen mehrere denselben.
Beim Treffer zerplatzt das Blatt, und an der Stelle bleibt 2 Sekunden Goldstaub liegen (`Battle.gold_dust`). Zwischen den
Würfen läuft „Idle“ weiter, Lilli schwebt also sichtbar (Eintrag `idle` in `Models.HEROES`).

| Fähigkeit | Karte | Wirkung (Stufe 1 / 2 / 3) |
|---|---|---|
| Spezial „Blütenregen“ | `lilli:special` | jeder 4. Wurf hat 2 / 3 / 4 Blätter mehr |
| Super „Blütensturm“ | `lilli:ult` | Wirbel fegt 6 / 7 / 8 s über die Bahn (`Battle.petal_storm`): alle 0,5 s nehmen alle Gegner 35 % eines Blatts an Schaden (je Stufe stärker) und sind danach 2 s lang 30 % langsamer |
| Talent „Goldstaub“ | `skill1` | Gegner im Goldstaub sind 25 / 30 / 35 % langsamer |
| Talent „Doppelblüte“ | `skill2` | Blätter machen an Gegnern im Goldstaub +50 / 65 / 80 % Schaden |

Der Goldstaub ist auch ohne Talente zu sehen; die beiden Talente geben ihm erst eine Wirkung. Die „Doppelblüte“ wirkt
dadurch auch allein.

**Stärke:** 3 × 17 Schaden je Wurf, auf dem Papier 60 Schaden pro Sekunde (Dusty Jo als stärkster Gratis-Held: 44).
Die Zahl täuscht, weil sich der Schaden auf drei Gegner verteilt: Der vorderste Gegner fällt langsamer als bei einem
Helden, der alles auf ein Ziel legt. Dazugerufen +30 %.

Stichprobe vom 30.11.2026 (Level 33, 35 und 38, je 6 Kämpfe, Profil „durchschnitt“, Lilli als Start-Heldin):

| Start | Siege | Schild am Ende (Level 33 / 35 / 38) |
|---|---|---|
| Dusty Jo | 18 von 18 | 99 % / 93 % / 82 % |
| Fünkchen | 17 von 18 | 85 % / 97 % / 79 % |
| Lilli mit 3 × 13 (erste Fassung) | 15 von 18 | 67 % / 52 % / 72 % |
| Lilli mit 3 × 17, Blätter fliegen 30 statt 24 | 17 von 18 | 95 % / 82 % / 86 % |

Mit 3 × 17 liegt sie als Start gleichauf mit Dusty Jo und Fünkchen, nicht darüber. Die Stichprobe ist klein (6 Kämpfe je
Level); den Vorsprung der Premium-Helden legt erst das Balance-Labor fest, zusammen mit Nerd, Biker und Fünkchen.

**Nebenwirkung:** Die Champion-Gebäude im Basislager zählen freigeschaltete Helden. Wer Lilli kauft, hat einen Helden
mehr und bekommt das nächste Champion-Gebäude entsprechend früher.

**Geprüft:** `scripts/test.sh` (im Rundgang die Zeile „SMOKE lilli“: gesperrt ohne Edelsteine, Kauf für 550, Hybrid),
`--faehigkeiten=1` (Goldstaub und Doppelblüte wirken), `--ultcheck` (Blütensturm löst aus), Bilder aus Kampf und
Menüs. Auf einem echten Handy noch nicht gemessen.

## Nerd und Biker: Premium-Helden (30.11.2026)

Vierzehnter und fünfzehnter Held, Vorlage `Vorlage_Raw/Nerd_Biker_Premium_v1`, Werte und Fähigkeiten aus dem Mockup
„Heldenaufstellung“. Beide kosten 1.200 Edelsteine (`MetaData.HERO_PREMIUM`), kein Level schaltet sie frei.

| Was | Nerd | Biker |
|---|---|---|
| Daten (`GameData.HEROES`) | Code-Hacker, Waffe „Bitstrom“, Familie `code`, 2 × 15 Schaden, Abstand 0,4 s, Magazin 10, Nachladen 1,4 s | Straßenrocker, Waffe „Stahlkette“, Familie `chain`, 60 Schaden, Abstand 0,75 s, Magazin 4, Nachladen 1,5 s |
| Typ | Verstärkung | Start-Held |
| Modell | `models/heroes_v2/nerd.glb` (`tools/heroes/nerd_premium.py`, 31 700 Dreiecke), Schusspunkt am Zeichen auf dem Laptopdeckel; im Kampf mit `tint` abgedunkelt | `models/heroes_v2/biker.glb` (`tools/heroes/biker_premium.py`, 34 800 Dreiecke), Schusspunkt an der rechten Faust, dort wo die Kette herauskommt |
| Angriff | `battle/code_shot.gd`, `Hero._shoot_bits` | `battle/chain_whip.gd`, `Hero._whip` |
| Menübilder | gemalte Vorlage aus `Vorlage_Raw/Vorderansicht_freigestellt_v1` (`ui/portraits`, `ui/heroes2d`, `ui/avatars`) | ebenso |
| Logos | `ui/karten/code_*.webp` aus `Vorlage_Raw/Faehigkeiten_Nerd_Biker_v1` | `ui/karten/chain_*.webp`, ebenso |

**Bitstrom (Nerd):** Je Schuss eine „1“ und eine „0“ in Matrix-Grün (`fx/nerd_eins.png`, `fx/nerd_null.png`), sie fliegen
nebeneinander geradeaus zum Gegner, lassen eine kurze Spur kleinerer Ziffern stehen und zerspringen in grüne Pixel. Jede
Ziffer trifft den Gegner und mit 60 % noch einen dahinter (`Battle.pierce_behind`).

Aussehen seit 01.12.2026 (Wunsch des Nutzers: „zu süß“, Variante „Glitch“ gewählt, Ziffern etwas kleiner): kantige
Terminal-Ziffern (JetBrains Mono) mit grünem Leuchten, Magenta- und Cyan-Versatz und einem verrutschten Streifen statt
der runden Comic-Ziffern mit Glanzkante. Gezeichnet mit `tools/fx/nerd_ziffern.js`; Größe `CodeShot.SIZE` 0,7 (vorher
0,9), die Ziffern im Code-Regen des Systemabsturzes ebenso kleiner.

| Fähigkeit | Wirkung (Stufe 1 / 2 / 3) |
|---|---|
| Spezial „Überlauf“ | jeder 4. Schuss ist eine große „1“ mit dem Schaden beider Ziffern; beim Treffer platzen 3 / 4 / 5 Nullen heraus und treffen die nächsten Gegner |
| Super „Systemabsturz“ | Code-Regen über dem ganzen Feld für 5 / 6 / 7 s (`Battle.code_rain`): alle 0,5 s nehmen alle Gegner die Hälfte einer Ziffer an Schaden (je Stufe stärker) und laufen 40 % langsamer |
| Talent „Hack“ | jeder 6. / 5. / 4. Treffer lässt den Gegner 2 s rückwärts laufen (`Enemy.hack`) |
| Talent „Copy & Paste“ | jeder 5. / 4. / 3. Schuss wird kopiert und trifft zusätzlich den nächsten Gegner |

**Stahlkette (Biker):** Der Hieb beginnt mit dem Ausholen, 0,1 s später schnellt die Kette aus der Faust in einem flachen
Bogen bis zum Gegner (egal wie weit), klatscht mit Funken auf und reißt zurück. Sie trifft das Ziel und den nächsten
Gegner im Umkreis von 2,4 m, beide voll (`WHIP_GRAZE` = 1,0; zuerst 0,6, siehe Stichprobe). Seit 01.12.2026 sind die Glieder
etwa 15 % kleiner (Ring 0,195 statt 0,23, Abstand 0,39 statt 0,46; Wunsch des Nutzers: „ganz klein wenig kleiner“). Die Glieder sind ein `MultiMesh` aus ovalen Ringen,
abwechselnd um 90 Grad gedreht.

| Fähigkeit | Wirkung (Stufe 1 / 2 / 3) |
|---|---|
| Spezial „Rundumschlag“ | jeder 4. Hieb zieht einen Halbkreis und trifft alle Gegner bis 10 / 12 / 14 m vor der Mauer |
| Super „Vollgas“ | 6 / 7 / 8 s glüht die Kette: dreifach schnelle Hiebe ohne Munition, jeder Getroffene fliegt zurück |
| Talent „Festgezurrt“ | jeder 3. Hieb: der Gegner steht 1,5 / 2 / 2,5 s still und greift nicht an (`Enemy.hold`, zwei Kettenringe um den Körper) |
| Talent „Schwungmasse“ | jeder weitere Hieb auf denselben Gegner +10 / 15 / 20 % Schaden, höchstens fünfmal |

Starke Gegner und Bosse schütteln Hack und Festgezurrt schneller ab (60 % bzw. 30 % der Dauer, wie beim Zurückstoßen).

**Vorsprung der Premium-Helden:** Die Superfähigkeit lädt 20 % schneller (`Hero.ult_cooldown`, gilt auch für Lilli).

Stichprobe vom 30.11.2026 (Level 33, 35 und 38, je 6 Kämpfe, Profil „durchschnitt“, der Held als Start):

| Start | Siege | Schild am Ende (Level 33 / 35 / 38) |
|---|---|---|
| Dusty Jo (stärkster Gratis-Held) | 18 von 18 | 99 % / 93 % / 82 % |
| Biker, zweiter Gegner mit 60 % | 17 von 18 | 74 % / 86 % / 99 % |
| Biker, zweiter Gegner voll | 18 von 18 | 94 % / 95 % / 95 % |
| Nerd (als Start, obwohl Verstärkung) | 17 von 18 | 86 % / 83 % / 100 % |

Der Biker liegt damit vor Dusty Jo. Der Nerd ist als Start gleichauf und bekommt dazugerufen +30 % Schaden, wofür er
gedacht ist. Die Stichprobe ist klein (6 Kämpfe je Level); den genauen Vorsprung legt das Balance-Labor fest.

**Testschalter:** `--spezial=N` und `--super=N` setzen Spezial- und Superfähigkeit aller Champions auf Stufe N (wie
`--faehigkeiten=N` für die Talente); im Autotest löst die Superfähigkeit damit gleich aus.

**Geprüft:** `scripts/test.sh` (Zeilen „SMOKE nerd“ und „SMOKE biker“: gesperrt ohne Edelsteine, Kauf für 1.200, Typ),
`--ultcheck` (Systemabsturz und Vollgas lösen aus), `--faehigkeiten=1` (Hack, Copy & Paste, Festgezurrt, Schwungmasse
wirken), Bilder aus Kampf und Menüs. Auf einem echten Handy noch nicht gemessen; beide Modelle haben mehr Dreiecke als
die bisherigen Helden.

## Fünkchen als Premium-Held (30.11.2026)

Vom Nutzer am 30.11.2026 freigegeben. Fünkchen war gratis ab Level 7 (oder 150 Edelsteine) und ist jetzt Premium-Held.

| Was | bisher | jetzt |
|---|---|---|
| Freischalten | Level 7 gewinnen oder 150 Edelsteine | nur 550 Edelsteine (`MetaData.HERO_PREMIUM`) |
| Modell | Meshy-Modell | „Sternenschuppen“, `tools/heroes/fuenkchen_premium.py`, danach `tools/modelle_verkleinern.py` auf 16 000 Dreiecke |
| Menübilder | gemaltes Porträt P2 | gemalte Premium-Vorlage (`Vorlage_Raw/Vorderansicht_freigestellt_v1/fuenkchen.webp`) |
| Schaden / Abstand | 30 / 0,7 s | 40 / 0,65 s |
| Magazin / Nachladen | 5 / 1,6 s | 6 / 1,4 s |
| Durchschlägt | 4 Gegner | 5 Gegner |
| Sternenstaub (Stufe 1 / 2 / 3) | +15 / 20 / 25 % | +20 / 25 / 30 % |
| Kometenschweif | jeder 5. / 4. / 3. Atemzug | jeder 4. / 3. / 2. |
| Sternenschweif | 6 s | 8 s, lädt als Premium-Held 20 % schneller |

**Wer ihn schon hatte, behält ihn:** Beim Laden eines Spielstands ohne das Zeichen `fk_premium` schreibt
`Save.keep_old_fuenkchen()` ihn gut, wenn Level 7 gewonnen ist. Neue Spielstände tragen das Zeichen von Anfang an.

Zwischen Fritzi (Level 5) und Rollo (Level 10) kommt damit kein neuer Gratis-Held mehr (so entschieden).

Stichprobe vom 30.11.2026 (Level 33, 35 und 38, je 6 Kämpfe, Profil „durchschnitt“, der Held als Start):

| Start | Siege | Schild am Ende (Level 33 / 35 / 38) |
|---|---|---|
| Fünkchen Premium | 18 von 18 | 96 % / 100 % / 99 % |
| Dusty Jo (im selben Lauf) | 17 von 18 | 73 % / 89 % / 91 % |

Dusty Jo schwankt zwischen den Läufen (vorher 18 von 18 mit 91 % im Schnitt): Mit jedem neuen Helden ändert sich, wen
die Testkämpfe dazuziehen. Fünkchen liegt in beiden Vergleichen klar vorn.

**Geprüft:** `scripts/test.sh` (Zeile „SMOKE fuenkchen“: gesperrt ohne Edelsteine, alter Spielstand behält ihn), Bilder
aus Kampf, „Held aufleveln“, Heldenliste und Belohnungsmeldung.

## Helden aus den Spielmodi (01.12.2026)

Wunsch des Nutzers: Manche Helden sollen sich über die Spielmodi freispielen lassen, damit Spieler die Modi spielen.

| Held | bisher | jetzt |
|---|---|---|
| Pip | Level 13 gewinnen | 10 Mehrspieler-Kämpfe gespielt (mit 2 freien Kämpfen am Tag frühestens am fünften Tag; so gewollt, Entscheidung 02.12.2026) |
| Nova | Level 16 gewinnen | im Mehrspieler die Silber-Liga erreicht (400 Pokale, einmal erreicht zählt) |

Sofort freischalten für 150 Edelsteine bleibt. `MetaData.HERO_MODE_UNLOCK` (Bedingung und Texte),
`Save.mode_progress` (Fortschritt), `Save.hero_unlocked`; die beste Pokalzahl steht in `mp.best_trophies`. Wer das
frühere Level schon gewonnen hatte, behält den Helden (`Save.keep_old_heroes`, Zeichen `modus_helden`). Nach dem
Mehrspieler-Kampf, der einen Helden freispielt, kommt ein Hinweis. Ein Held für die Universumsode (eine bestimmte Zeit
durchhalten) folgt, wenn es den Modus gibt. Geprüft: Zeile „SMOKE modus-helden“ in `scripts/test.sh`.

## Jaspa, die Kristallsammlerin: Heldin aus dem Modus Überleben (07.12.2026)

Sechzehnte Heldin, Vorlage `Vorlage_Raw/Jaspa_v1`, Angriff, Fähigkeiten, Symbiosen und Preis aus dem bewegten Mockup
„Jaspa: Angriff“ (vom Nutzer freigegeben am 06.12.2026, Treffer halb so groß wie im ersten Entwurf, ohne Glitzer).
Jaspa kostet **2.500 Sternensplitter** aus dem Modus Überleben (`MetaData.HERO_SHARDS`, `MetaData.SHARD_ONLY`); weder
ein Level noch Edelsteine schalten sie frei.

| Was | Jaspa |
|---|---|
| Daten (`GameData.HEROES`) | Kristallsammlerin, Waffe „Splitterarmbrust“, Familie `crossbow`, 34 Schaden, Abstand 0,75 s, Magazin 4, Nachladen 1,5 s, 1 Sprung mit 60 % Schaden, Sprungweite 3 Felder |
| Typ | Verstärkung |
| Modell | `models/heroes_v2/jaspa.glb` (`tools/heroes/jaspa_premium.py`, höchstens 16 000 Dreiecke), Schusspunkt vorn an der Armbrust |
| Angriff | `battle/star_shot.gd` (`StarShot`), `Hero._shoot_star`, `Hero._prachtstueck` |
| Freischaltung | `Save.unlock_with_shards`, `Save.unlock_now`; Preis mit Sternensplitter-Symbol in der Sammlung (`tab_sammlung.gd`) und im Fenster „Champion noch gesperrt“ (`board_helden-meldung.gd`, eigenes Preisschild über dem Knopfbild) |
| Menübilder | gemalte Vorlage, freigestellt (`ui/portraits`, `ui/heroes2d`, `ui/avatars`) |
| Logos | `ui/karten/crossbow_*.webp` und `ui/karten/sym_polarstern|abpraller|sternenwirbel|funkensprung.webp`: sechs eigene Entwürfe aus `Vorlage_Raw/Faehigkeiten_Jaspa_v1`; `crossbow_ult` (Prachtstück) und `sym_sternenwirbel` seit 07.12.2026 von ChatGPT gemalt, vom Nutzer gewählte Fassung B aus `Vorlage_Raw/Faehigkeiten_Jaspa_v2` (512 px PNG, auf 320 px WebP verkleinert) |

**Sternensplitter:** Ein vierzackiger Kristallstern in kräftigem Cyan mit dunkler Kante und goldener Mitte, 0,55 Felder
breit, als flache Doppelpyramide gebaut (klare Facetten, dreht sich, schaut zur Kamera). Er fliegt mit 32 m/s zum
vordersten Gegner, trifft und springt im Bogen zum nächsten Gegner weiter. Der Sprung trifft mit 60 % des Schadens.
Regeln des Sprungs: nie zweimal nacheinander derselbe Gegner; gibt es in Reichweite Gegner, die der Splitter noch nicht
hatte, nimmt er den nächsten davon, sonst springt er zu einem früheren zurück. Ist das Ziel im Flug besiegt worden,
springt er von dort trotzdem weiter. Hinter ihm eine kurze, feste Spur in Cyan (vier Stäbe, die nach hinten dünner
werden; keine Funken). Am Treffer ein kleiner Stern (`fx/jaspa_treffer.png`, 0,43 Felder beim ersten Treffer, 0,35 beim
Sprung) und zwei Scherben; am Ende zerbricht der Splitter in drei Scherben. Die flachen Bilder zeichnet
`tools/fx/jaspa_stern.py`.

**Felder:** Die Sprungweite misst `Battle.field_dist`. Auf den gemalten Schlachtfeldern ist die Tiefe gestreckt
(`z_scale` 2), ein Feld nach hinten ist dort 2 m lang. Der Splitter reicht also 3 m zur Seite und 6 m nach hinten.
Voltas Kettenblitz misst dagegen 4,5 m in jede Richtung (`Battle.fire_chain`).

| Fähigkeit | Wirkung (Stufe 1 / 2 / 3) |
|---|---|
| Spezial „Querschläger“ | der Splitter springt 2 / 3 / 4 Gegner weit statt 1 (Meister: noch 2 mehr) |
| Super „Prachtstück“ | der größte Splitter (2,5-fach) fliegt im hohen Bogen zum dritten Gegner von vorn, zerspringt, trifft alle im Umkreis von 1,7 Feldern mit 150 % und schickt 8 / 10 / 12 Splitter los, die je dreimal weiterspringen (jeder Treffer 60 %); ohne Gegner bleibt die Superfähigkeit geladen |
| Talent „Scharfe Kanten“ | +10 / 15 / 20 % Schaden je Sprung; der Splitter wird je Sprung 13 % größer und rosa |
| Talent „Zwillingsstern“ | jeder 5. / 4. / 3. Schuss sind zwei Splitter, der zweite nimmt den nächsten Gegner, beide springen getrennt |

| Symbiose (`CardRules.SYMBIOSES`) | mit | Wirkung |
|---|---|---|
| Polarstern | Kalle | jeder vom Splitter getroffene Gegner ist 2,5 s lang 30 % langsamer; der Splitter ist eisweiß |
| Abpraller | Dusty Jo | jede Kugel von Dusty prallt einmal zum nächsten Gegner ab (höchstens 3 Felder) und trifft dort mit halbem Schaden, auch wenn sie ihr Ziel gerade besiegt hat (`Hero._ricochet`) |
| Sternenwirbel | Nova | landet der Splitter in Novas Schwerkraftfeld, kreist er 0,55 s eine Runde durch das Feld und trifft alle Gegner darin mit 60 %, danach springt er weiter. Ein Feld gilt so lange als aktiv, wie es bremst (`Battle._wells`, `Battle.well_at`) |
| Funkensprung | Volta | Jaspas Splitter und Voltas Kettenblitz erreichen je 1 Gegner mehr; der Splitter hat eine violette Kante |

**Testschalter:** `--symbiosen=polarstern,abpraller` lässt Symbiosen vom Start an gelten; `--squad=…` stellt die genannten
Champions im Test bereit, auch wenn das Profil sie noch nicht hätte; `--bildfolge=anzahl,abstand` speichert zu `--shot`
eine Folge von Bildern (mit `--fixed-fps 60` bildgenau).

**Stichprobe (07.12.2026):** Profil „durchschnitt“, automatischer Spieler. Jaspa ist eine Verstärkung, deshalb zwei
Messungen: einmal als Start (wofür sie nicht gedacht ist), einmal dazugerufen neben Dusty Jo.

| Start | Siege | Schild am Ende (Level 33 / 35 / 38) |
|---|---|---|
| Dusty Jo | 7 von 18 | 20 % / 10 % / 36 % |
| Jaspa (als Start, obwohl Verstärkung) | 0 von 18 | 0 % / 0 % / 0 % |

| Dusty Jo als Start, dazu im Kader | Siege (Level 35 und 38, je 4 Kämpfe) | Schild am Ende (35 / 38) |
|---|---|---|
| niemand | 7 von 8 | 94 % / 68 % |
| Jaspa | 3 von 8 | 22 % / 29 % |
| Nova | 3 von 8 | 22 % / 41 % |
| Volta | 2 von 8 | 24 % / 25 % |
| Pip | 2 von 8 | 20 % / 25 % |

Dazugerufen liegt Jaspa gleichauf mit Nova, Volta und Pip; ihre Werte bleiben deshalb, wie sie freigegeben sind. Als
erste Heldin ist sie zu schwach (0 von 18). Die Heldenwahl weist darauf hin („Verstärkungen im Kampf dazurufen“).

Zwei Befunde gehen über Jaspa hinaus und gehören in den nächsten Balance-Lauf: Dusty Jo gewann dieselben drei Level am
30.11. in 18 von 18 Kämpfen, heute in 7 von 18 (dazwischen kamen die Monster je Welt und die stärkeren Gegner ab
Level 36). Und: Mit einer Verstärkung im Kader gewinnt der automatische Spieler seltener als mit Dusty Jo allein, egal
mit welcher. Ob das am Spiel liegt (eine Verstärkung zu rufen kostet eine Karte, die sonst den Starthelden stärkt) oder
an der Kartenwahl des automatischen Spielers, ist nicht untersucht. Die Stichprobe ist klein (4 bis 6 Kämpfe je Level).

**Geprüft:** `scripts/test.sh` vollständig grün (Zeilen „SMOKE jaspa“: gesperrt ohne Sternensplitter, Kauf für 2.500,
Typ Verstärkung), `--ultcheck` (Prachtstück löst aus, sobald ein Ziel da ist), `--faehigkeiten=1` (Querschläger,
Scharfe Kanten, Zwillingsstern wirken), alle vier Symbiosen im Kampf ausgelöst, 82 % der Sprünge finden ein Ziel,
Servertest (Heldenliste wie im Spiel), Bilder aus Kampf, Kartenwahl und Menüs. Auf einem echten Handy noch nicht
gemessen.

## Mister Smoking, der Agent: Premium-Held (07.12.2026)

Siebzehnter Held, Kennung `agent`, Vorlage `Vorlage_Raw/Agent_Fliegerhund_v1`, Modell von Claude
(`Vorlage_Raw/Agent_Modell_Claude`). Angriff und Fähigkeiten aus dem bewegten Mockup „Agent Doppeltipp“ (vom Nutzer
freigegeben am 07.12.2026: „der laser sieht perfekt aus. Die Attacken passen beim Agent.“). Am selben Tag entschieden:
Name „Mister Smoking“, Typ Verstärkung, Preis **1.200 Edelsteine** (`MetaData.HERO_PREMIUM`), vier Symbiosen mit
Kalle, Lynx, Nerd und Lilli. Regel des Nutzers: Kein Held ersetzt einen anderen; er steht als eigener Held in der Liste.

| Was | Mister Smoking |
|---|---|
| Daten (`GameData.HEROES`) | Spezialist für Volltreffer, Waffe „Dienstpistole“, Familie `pistol`, 14 Schaden je Kugel, Abstand 0,8 s, Magazin 4, Nachladen 1,5 s, zweite Kugel nach 0,14 s (`tap_gap`), Fadenkreuz 4 s (`cross_t`), +5 % Volltreffer fürs Team (`cross_crit`) |
| Name | „Mister Smoking“, in kurzen Zeilen und auf der Sammlungskarte „Mr. Smoking“ (Eintrag `kurz`, `GameData.short_name`) |
| Typ | Verstärkung |
| Modell | `models/heroes_v2/agent.glb` (`tools/heroes/agent_premium.py`, 15 777 Dreiecke), Knoten `Muzzle` (Pistole) und `Watch` (Uhr am linken Handgelenk), Bewegung `Watch` für Pfeil und Laser |
| Angriff | `Hero._fire` (Familie `pistol`), `Hero._tap`, `Hero._tap_hit`; Geschoss `battle/projectile.gd` mit Leuchtspur (`tracer`, `tint`, `on_hit`) |
| Fadenkreuz | `Enemy.cross`, `Enemy.in_cross`; Bilder `fx/agent_fadenkreuz.png` und `fx/agent_fadenkreuz_gold.png` (`tools/fx/agent_fadenkreuz.py`) |
| Laser | `battle/agent_fx.gd` (`AgentFx`), Shader `shaders/agent_bild.gdshader` und `shaders/agent_licht.gdshader` |
| Menübilder | gemalte Vorlage mit Uhr `Vorlage_Raw/Faehigkeiten_Agent_v1/AGENT_VORN_UHR.png` (ChatGPT, 08.12.2026), freigestellt mit `tools/heroes/agent_freistellen.py`; daraus `ui/portraits/agent.webp` (800 px hoch), `ui/heroes2d/agent.png` (418 px hoch), `ui/avatars/agent.png` (256 px, Kopfausschnitt) |
| Logos | acht Motive von ChatGPT (08.12.2026) aus `Vorlage_Raw/Faehigkeiten_Agent_v1/`, auf 320 px WebP verkleinert: `ui/karten/pistol_special|ult|skill1|skill2.webp`, `ui/karten/sym_eiskalt|auftragsziel|datenleck|rosenkavalier.webp`. Auftrag: `Vorlage_Raw/FAEHIGKEITEN_AGENT_FUER_CHATGPT.md`. In der Kartenwahl und im Detailfeld im Spiel geprüft |

**Doppeltipp:** Jeder Schuss im Magazin sind zwei Kugeln kurz nacheinander (0,14 s Abstand, 34 m/s). Die erste hat
eine cremefarbene Leuchtspur und trifft normal, die zweite hat eine rote Leuchtspur und ist immer ein Volltreffer
(doppelter Schaden). Fällt das Ziel durch die erste Kugel, nimmt die zweite den nächsten Gegner.

**Fadenkreuz:** Jeder Volltreffer aus seiner Pistole setzt dem Gegner 4 Sekunden lang ein rotes Fadenkreuz auf (dreht
sich langsam, verblasst in der letzten halben Sekunde, höchstens 2,6 Felder groß). Auf Gegner im Fadenkreuz landet
jeder Held des Teams 5 % öfter Volltreffer. Ab Stufe 1 der Spezialfähigkeit hat das Fadenkreuz einen goldenen
Innenring.

| Fähigkeit | Wirkung (Stufe 1 / 2 / 3) |
|---|---|
| Spezial „Im Visier“ | das Fadenkreuz bringt dem Team +10 / +15 / +20 % Volltreffer statt +5 % |
| Super „Zugriff“ | er streckt den linken Arm vor, die Uhr lädt 0,4 s, dann fährt ein roter Laser dreimal von links nach rechts quer über die ganze Brücke (je 0,7 s). Jeder Durchgang trifft jeden Gegner einmal wie ein Volltreffer und setzt das goldene Fadenkreuz für 6 / 7 / 8 s. Ohne Gegner bleibt die Superfähigkeit geladen; solange der Laser läuft, schießt er nicht |
| Talent „Agentenuhr“ | beim Nachladen schießt die Uhr einen grünen Betäubungspfeil: Der vorderste Gegner steht 1 / 1,5 / 2 s still (gelber Ring, „Zzz“); Bosse kürzer, wie bei allen Haltewirkungen |
| Talent „Schwachstelle“ | Gegner im Fadenkreuz verlieren 50 / 75 / 100 % ihrer Panzerung, für alle Helden (`Enemy._armor_now`) |

| Symbiose (`CardRules.SYMBIOSES`) | mit | Wirkung |
|---|---|---|
| Eiskalt erwischt | Kalle | seine Volltreffer treffen verlangsamte Gegner dreifach statt doppelt (auch der Laser); der Treffer blitzt eisblau |
| Auftragsziel | Lynx | Lynx nimmt zuerst den vordersten Gegner im Fadenkreuz und landet dort immer einen Volltreffer |
| Datenleck | Nerd | fällt ein Gegner im Fadenkreuz, springt ein grünes Fadenkreuz in 0,32 s auf den nächsten Gegner ohne Fadenkreuz (höchstens 3 Felder) |
| Rosenkavalier | Lilli | jeder Volltreffer aus seiner Pistole zerplatzt in drei rote Rosenblätter, die Nachbarn im Umkreis von 2,5 Feldern mit 30 % treffen (`PetalShot.rose`). Die Blätter fliegen wie im Mockup mit 7 m/s im hohen Bogen (Scheitel 0,8 m), deutlich langsamer als Lillis eigene Blätter (30 m/s), damit man sie sieht |

**Testschalter:** wie bei Jaspa (`--squad=agent,…`, `--symbiosen=eiskalt,auftragsziel,datenleck,rosenkavalier`,
`--faehigkeiten=3`, `--spezial=1`, `--super=1`, `--bildfolge=anzahl,abstand`). Der automatische Test zählt, wie oft
jede Wirkung ausgelöst hat (Zeile `FAEHIGKEITEN {…}`).

**Stichprobe (07.12.2026):** Profil „durchschnitt“, automatischer Spieler, Level 33, 35 und 38 mit je 6 Kämpfen
(Start) und Level 35 und 38 mit je 4 Kämpfen (dazugerufen neben Dusty Jo). Alle Zeilen stammen aus demselben Lauf
(`--start=…`, für die zweite Tabelle zusätzlich `--squad=dusty,…`).

| Start | Siege | Schild am Ende (Level 33 / 35 / 38) |
|---|---|---|
| Dusty Jo | 16 von 18 | 51 % / 99 % / 88 % |
| Mister Smoking (als Start, obwohl Verstärkung) | 13 von 18 | 32 % / 67 % / 42 % |

| Dusty Jo als Start, dazu im Kader | Siege (Level 35 und 38, je 4 Kämpfe) | Schild am Ende (35 / 38) |
|---|---|---|
| niemand | 7 von 8 | 75 % / 94 % |
| Mister Smoking | 7 von 8 | 36 % / 87 % |
| Jaspa | 8 von 8 | 85 % / 100 % |
| Nova | 8 von 8 | 97 % / 91 % |
| Volta | 7 von 8 | 72 % / 77 % |
| Pip | 6 von 8 | 44 % / 100 % |

Dazugerufen liegt Mister Smoking bei den Siegen gleichauf mit den anderen Verstärkungen, beim Schild auf Level 35
am unteren Rand. Seine Werte bleiben, wie sie freigegeben sind. Die Stichprobe ist klein (4 bis 6 Kämpfe je Level).

Diese Zahlen lassen sich nicht mit der Jaspa-Tabelle vom Vormittag vergleichen: Dort gewann Dusty Jo 7 von 18
Kämpfen, hier 16 von 18. Welcher Unterschied im Aufruf oder bei den Zufallswerten das erklärt, ist nicht geklärt.

**Kurzer Überleben-Testlauf (geklärt am 08.12.2026, kein Fehler):** Der Testlauf im Modus Überleben
(`scripts/test.sh`, Station 30, Seed 1) endete nach rund 90 Sekunden in Stufe 1 mit einem Helden. Das war schon bei der
Abstimmung des Modus so (Commit `ef337cb`: 123 s): Der Aufruf lief ohne Spielerprofil, also mit einem neuen Spielstand
und einem Helden auf Station 30. Mit dem Profil „durchschnitt“ hält der Lauf 443 s (7:23) mit drei Helden, genau wie
am 03.12. gemessen (`docs/WETTBEWERB.md`). Der Test läuft jetzt mit diesem Profil und schlägt unter 300 s an.

**Geprüft:** `scripts/test.sh` vollständig grün (Zeilen „SMOKE agent“: gesperrt ohne Edelsteine, Kauf für 1.200, Typ
Verstärkung; „SMOKE mister smoking“: Name, Karten, Symbiosen, Preis), Servertests 32 von 32 (Heldenliste wie im
Spiel), alle Wirkungen im Kampf ausgelöst (Zähler aus zwei Läufen auf Level 12: Agentenuhr 10, Im Visier 54,
Schwachstelle 82, Eiskalt erwischt 32, Rosenkavalier 26, Datenleck 35, Auftragsziel 21), Bilder aus Kampf (Doppeltipp,
Fadenkreuz, Betäubungspfeil, Laser auf heller und dunkler Brücke, Rosenblätter), aus der Kartenwahl im Kampf
(Fähigkeits- und Symbiosekarten, seit dem 08.12. mit den Logos von ChatGPT) und aus den Menüs (Sammlung, Heldenfenster, „Held aufleveln“).
Auf einem echten Handy noch nicht gemessen.


## Bello, der Fliegerhund: Premium-Held (09.12.2026)

Achtzehnter Held, Kennung `bello`, ein Corgi mit Fliegerbrille. Vom Nutzer am 09.12.2026 freigegeben: Name „Bello“,
Typ Start-Held, Preis **550 Edelsteine** (`MetaData.HERO_PREMIUM`, kein Level schaltet ihn frei), Angriff nach dem
bewegten Mockup „Hundangriff“, vier Fähigkeiten und sieben Symbiosen. Er steht als eigener Held in der Liste.

| Was | Bello |
|---|---|
| Daten (`GameData.HEROES`) | Fliegerhund, Waffe „Bellen“, Familie `bark`, 30 Schaden je Gegner, Abstand 0,7 s, Magazin 6, 1,4 s Luft holen (Nachladen), Trefferkreis 1,5 Felder Halbmesser (`radius`) |
| Typ | Start-Held (`GameData.HERO_TYPE`) |
| Modell | `models/heroes_v2/bello.glb` (Form unverändert übernommen). Es hat nur die Bewegungen `Idle`, `Pose` und `Victory`: im Kampf läuft `Idle` als Schleife, beim Ausraster `Victory` doppelt so schnell. Das Bellen selbst bewegt Kopf und Brust per `BarkFx.Pose` (SkeletonModifier3D nach der Bewegung) und schiebt die Figur kurz nach hinten. Das Maul sitzt als `BoneAttachment3D` am Knochen `Head` (`Hero.MOUTH_OFFSET`) |
| Angriff | `Hero._fire` (Familie `bark`), `Hero._bark`, `Hero.bark_burst`; Bild `battle/bark_fx.gd` (`BarkFx`), Shader `shaders/bello_ring|kante|licht|boden.gdshader` |
| Ton | `audio/bark.wav` (Hundebellen von ElevenLabs, seit 13.12.2026, siehe `docs/TOENE.md`) |
| Bilder | Ringe `fx/bello_ring_norm|wut|eis|feuer|blitz.png` (`tools/fx/bello_ringe.py`), Einschlag `fx/bello_einschlag.webp/.json` aus `Vorlage_Raw/Schusseffekte_fliegerhund_v1/` (ChatGPT) |
| Menübilder | `Vorlage_Raw/Agent_Fliegerhund_v1/FLIEGERHUND_VORN.png`, freigestellt mit `tools/heroes/bello_freistellen.py`; daraus `ui/portraits/bello.webp` (800 px hoch), `ui/heroes2d/bello.png` (418 px hoch), `ui/avatars/bello.png` (256 px, Kopfausschnitt) |
| Logos | elf Motive aus `Vorlage_Raw/Faehigkeiten_Fliegerhund_v1/`, 320 px WebP verlustfrei mit Transparenz: `ui/karten/bark_special|ult|skill1|skill2.webp`, `ui/karten/sym_huetehund|wachdienst|feueralarm|spuernase|schlittenhund|donnerwetter|beifahrer.webp` |

**Bellen:** Aus dem Maul fliegen fünf Schallringe (0,17 s Abstand) mit einem hellen Lichtkegel zum Ziel, am Maul
zucken drei kleine Bögen. Am Ziel breitet sich die Druckwelle aus: Bodenkreis, zwei Wellenringe, eine flache Kuppel
und ein Funkenring, wie im Mockup. Der Kreis ist in der Tiefe gestreckt wie das gemalte Schlachtfeld (`z_scale`), so
sieht er auf dem Bild rund aus und deckt genau den Trefferkreis ab. Getroffen wird jeder Gegner, dessen Rand im Kreis
liegt, jeder mit vollem Schaden. Am Hauptziel spielt zusätzlich der gemalte Einschlag von ChatGPT. Der Strahl fliegt
mit 18 m/s (im Mockup 8,5), höchstens 1,1 s, damit er auf der langen Brücke nicht nachhinkt.

| Fähigkeit | Wirkung (Stufe 1 / 2 / 3) |
|---|---|
| Spezial „Großes Wuff“ | Strahl, Druckwelle und Trefferkreis +20 / +40 / +60 %; ab Stufe 3 reicht die Druckwelle zur Seite 1,6-mal so weit, bis in die Nachbarbahnen (`Hero.bark_wide`). Meisterfähigkeit: noch einmal +40 % |
| Super „Ausraster“ | 6 / 7 / 8 s lang hüpft Bello aufgeregt herum und bellt etwa alle 0,17 s (4,1-mal so schnell), ohne Luft zu holen; zackige Ringe in Gelb und Rot, jedes Bellen auf einen der drei vordersten Gegner |
| Talent „Kläffer“ | jedes Bellen kommt 8 / 10 / 12 % schneller als das davor, bis Bello Luft holt (höchstens halbe Pause; Fähigkeitsstufe bis 20 %) |
| Talent „Wachhund“ | Gegner in den letzten 3 Feldern vor der Mauer schrecken vom Bellen 0,5 / 0,7 / 0,9 Felder zurück (Fähigkeitsstufe bis 1,5 Felder); Bosse bleiben stehen |

| Symbiose (`CardRules.SYMBIOSES`) | mit | Wirkung |
|---|---|---|
| Hütehund | Dusty Jo | die Druckwelle treibt die Gegner zur Mitte zusammen; trifft sie mindestens zwei, durchschlägt Dustys nächste Kugel (innerhalb von 3 s) die ganze Gruppe (goldener Strahl) |
| Wachdienst | Iska | angebellte Gegner tragen 2,5 s einen cyanfarbenen Ring; Iskas Kugeln machen an ihnen +25 % Schaden |
| Feueralarm | Fritzi | alle Gegner im Kreis brennen 2,5 s (35 % des Bellschadens je Sekunde); die Ringe werden orange |
| Spürnase | Lynx | der stärkste Gegner im Kreis ist 4 s gewittert (grüner Ring); Lynx nimmt ihn zuerst, sein nächster Schuss auf ihn trifft doppelt |
| Schlittenhund | Kalle | alle Gegner im Kreis sind 2,5 s lang 30 % langsamer; die Ringe werden eisblau |
| Donnerwetter | Volta | trifft Voltas Blitz einen angebellten Gegner, springt er auf alle anderen im selben Bellkreis über (80 % Schaden); violette Ringe |
| Beifahrer | Biker | nach jedem Kettenschlag bellt Bello sofort hinterher, auf dieselbe Stelle, ohne Wartezeit und ohne Schuss aus dem Magazin |

**Testschalter:** wie bei Mister Smoking (`--start=bello --squad=bello,…`,
`--symbiosen=huetehund,wachdienst,feueralarm,spuernase,schlittenhund,donnerwetter,beifahrer`, `--faehigkeiten=3`,
`--spezial=3`, `--super=1`). Die Zeile `FAEHIGKEITEN {…}` zählt jede Wirkung.

**Geprüft (09.12.2026):** Level 45, Seed 1, Profil „zahlend“, `--start=bello --squad=bello,dusty`: Sieg in 199 s, Schild
voll. Alle Wirkungen im Kampf ausgelöst (Level 45, je ein Lauf mit Stufe 3): Kläffer 306–444, Großes Wuff 697–1054,
Wachhund 43–144, Hütehund 214, Wachdienst 2.747, Feueralarm 1.264, Spürnase 115, Schlittenhund 1.436,
Donnerwetter 41, Beifahrer 359. Auf einem echten Handy noch nicht gemessen; eine Balance-Stichprobe steht noch aus.

## Fähigkeiten-Stufen im Heldenmenü (09.12.2026)

Freigegeben am 09.12. nach dem Mockup „Fähigkeiten-Stufen“ („passt so, gold ist ok, bau es ein“). Jede der drei
Fähigkeiten eines Helden (Superfähigkeit, Spezial 1, Spezial 2) hat eine **Grundstufe**, die man im Fenster
„Held aufleveln“ mit Gold dauerhaft verbessert. Im Kampf wählt man die Karten wie bisher pro Lauf (★1–3); die
Grundstufe macht jede gewählte Karte stärker.

| | bis Stufe 8 (37 Fähigkeiten) | bis Stufe 5 (14 Fähigkeiten) |
|---|---|---|
| Welche | alle 17 Superfähigkeiten, alle Karten mit Prozent- oder Sekundenwert | Karten mit „jeder N.“ oder einer Anzahl |
| Wirkung je Stufe | +6 % auf die hervorgehobene Zahl (bis +42 %) | die Zahl bleibt, der ausgelöste Effekt +10 % (bis +40 %) |

Karten bis Stufe 5 (`MetaData.SKILL_MAX5`): Revolver 1, MG 1, Raketen 1, Tesla 1, Kryo 2, Schrot 1, Scharfschütze 1,
Flammen 2, Strahl 2, Drohne 2, Kanone 2, Code 1 und 2, Armbrust 2.

**Preis und Freischaltung:** Stufe 2: 200 · 3: 500 · 4: 1.500 · 5: 2.500 · 6: 3.500 · 7: 5.000 · 8: 7.000 Gold.
Stufe L gibt es ab Heldenstufe 4·L − 5 (Stufe 2 ab Heldenstufe 3, Stufe 5 ab 15, Stufe 8 ab 27). Gesperrte Helden
können nichts verbessern.

**Obergrenzen**, damit Prozentwerte nicht kippen: Kryo 1 höchstens 60 %, Kanone 1 35 %, Gravitation 2 50 %, Pistole 2
100 %, Blüte 1 60 %.

**Anzeige:** Auf jeder Fähigkeitskarte im Heldenbildschirm ein Abzeichen „3/8“ und darunter der Preis der nächsten
Stufe (oder „MAX“; braucht die nächste Stufe eine höhere Heldenstufe, ein Schloss mit „ab Stufe N“). Im Fenster „STUFE x VON y“ mit Punkten, der Text mit dem Wert der aktuellen Stufe, der Kasten
„STÄRKE +a % ▶ +b %“ und unten der Knopf „VERBESSERN“ mit Preis, grau mit „ab Heldenstufe N“ oder gold „HÖCHSTE STUFE“.

**Kampfkraft (Mehrspieler):** Je 3 Fähigkeitsstufen über Stufe 1 zählen wie eine Heldenstufe. Die Tabelle des
typischen Spielers (`MpData.POWER_TYPICAL`, gleich in `server/src/rules.ts`) ist neu gemessen; „zahlend“ liegt damit bei
etwa 1,5 statt 1,3 (die Prüfung erlaubt 1,2–1,6), die Fairness-Prüfung bleibt grün.

**Code:** Regeln in `game/scripts/meta_data.gd` (`skill_max`, `skill_gold`, `skill_hero_level`, `skill_mult`),
Spielstand in `game/scripts/save_game.gd` (`skill_level`, `skill_block`, `level_skill`), Werte und Texte in
`game/scripts/battle/hero.gd` (`skill_num`, `skill_value`, `skill_parts`, `sm`, `um`, `sval`), Anzeige in
`game/scripts/ui/screens/board_artboard-seqx-c6i2.gd`. Prüfung: Block „SMOKE fähigkeiten-stufen“ in
`game/tests/menu_smoke.gd`. Die Balance-Profile bekommen Fähigkeitsstufen (anfaenger 1, durchschnitt eine unter der
Grenze, zahlend bis zur Grenze der Heldenstufe).

## Neue Symbiosen für Biker, Lilli und Nerd (freigegeben 09.12.2026)

Biker, Lilli und Nerd bekommen je zwei Symbiosen mit Gratis-Helden. Nur Wirkungen, die es im Spiel schon gibt
(Festhalten, Stoß, Brand, Goldstaub, Hack, Verwundbar). Der Vorteil liegt bewusst eher beim Gratis-Partner.

| Symbiose | Paar (Familien) | Wirkung | Code |
|---|---|---|---|
| Ankerkette | Biker + Margot (`chain`/`shotgun`) | jeder 4. Hieb hält den Gegner mindestens 1 s fest (Bosse und starke Gegner kürzer, `Enemy.hold`); Margots Schrot trifft festgehaltene Gegner mit 50 % mehr Schaden | `Hero._whip`, Zweig `shotgun` |
| Brumm-Brumm-Bande | Biker + Rollo (`chain`/`cannon`) | Rollos Wuchtschuss trifft beim Aufprall auch den nächsten Gegner daneben (bis 2 Felder) mit halbem Schaden und halbem Stoß | Zweig `cannon` |
| Feuerlilie | Lilli + Fritzi (`petal`/`flamer`) | normale Blätter werden Feuermunition: Getroffene brennen | Zweig `petal` |
| Eisblume | Lilli + Kalle (`petal`/`cryo`) | der Goldstaub bremst immer mindestens 25 %, auch ohne das Talent „Goldstaub“; steht Kalles Ziel im Goldstaub, springt sein Frost auf 1 Gegner mehr | `Hero._throw_petals`, Zweig `cryo` |
| Bip-Bop-Update | Nerd + Pip (`code`/`drone`) | jeder 5. Schraubentreffer von Pip hackt den Gegner: 1,5 s rückwärts (Bosse und starke Gegner kürzer, `Enemy.hack`) | Zweig `drone` |
| Kurzschluss | Nerd + Volta (`code`/`tesla`) | jeder vom Kettenblitz getroffene Gegner nimmt 2 s lang 15 % mehr Schaden (`Enemy.mark_vulnerable`) | `Battle.fire_chain(…, vulnerable)` |

Motive fehlen noch; bis dahin zeigt die Karte beide Spezialmotive. Auftrag:
`Vorlage_Raw/SYMBIOSEN_BIKER_LILLI_NERD_FUER_CHATGPT.md`. Probekämpfe Level 40 mit `--symbiosen=<id>` und dem
passenden Paar: alle sechs gewonnen, keine Fehler.

## Kalle, Volta und Margot gestärkt (10.12.2026)

Freigegeben am 09.12.2026 („ziehe den Plan durch“). Vorschlag und Rechnung: K1+K2, V1+V2, M1.

| Held | Änderung |
|---|---|
| Kalle | Typ Start-Held → **Start + Verstärkung** (wie Lilli: dazugerufen +30 % eigener Schaden, Team +6 %); Schaden 18 → **22** |
| Volta | Schaden 16 → **19**, Abstand zwischen Schüssen 0,55 → **0,5 s** |
| Käpt'n Margot | Magazin 2 → **3** Schuss (Munitionskosten je Magazin gleich) |

Das Heldenfenster im Hauptmenü zeigt den Typ jetzt über `GameData.hero_type_name` (auch „Start + Verstärkung“).

**Labor** (`scripts/balance-lab.py`, Level 30, 45, 65, 83, 105, 130, Profil durchschnitt, 16 Seeds, Start mit Dusty,
der Held wird im Kampf dazugerufen). Siegquote der Kämpfe, in denen der Held dazukam:

| Held | vorher | nachher | Ø Schild übrig vorher → nachher |
|---|---|---|---|
| Kalle | 66 % | **76 %** | 61 % → 71 % |
| Volta | 78 % | **79 %** | 65 % → 72 % |
| Käpt'n Margot | 74 % | **75 %** | 66 % → 68 % |
| zum Vergleich: Brocken / Fritzi / Biker | 92 % / 90 % / 91 % | – | 84 % / 83 % / 86 % |

Kalle holt deutlich auf; Volta und Margot gewinnen vor allem mehr Schild, ihre Siegquote kaum. Weitere Schritte,
falls der Abstand zu Brocken, Fritzi und Biker kleiner werden soll: V3 (Kette 2 → 3) und M2 (Schaden je Schrotkugel 13 → 15), beide
vorher im Labor messen.

**Entscheidung des Nutzers (10.12.2026):** Über 75 % reicht; V3 und M2 werden nicht eingebaut.
