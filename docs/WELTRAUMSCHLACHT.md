# Weltraumschlacht – Arena-Modus (eingebaut 24.12.2026)

Ein Held läuft mit dem Finger gelenkt durch eine große Arena, Monster kommen durch acht Tore von allen Seiten. Keine
Wellen, nur Zeit. Vom Nutzer am 23. und 24.12.2026 am Mockup abgenommen. Der frühere Entwurf „Flottenschlacht“ vom
22.11.2026 ist damit hinfällig (steht in der Git-Geschichte dieser Datei).

## Regeln (`game/scripts/space_data.gd`)

- **Dauer:** 4 Minuten, danach der Boss; zusammen etwa 5 Minuten.
- **Helden:** Dusty Jo, Iska, Brocken und Volta für alle; Fünkchen, Bello, Lilli, Nerd, Biker, Mister Smoking und Jaspa
  nur, wenn sie im Spiel freigeschaltet sind (`Save.space_hero`). Einer am Start, der zweite kommt bei 2:00, der dritte
  bei 3:00 (Auswahl aus drei eigenen, ein freigeschalteter ist immer dabei). Tippen auf einen gesperrten zeigt sein Fenster.
  Heldenstufen zählen nicht, alle haben dieselben Bedingungen.
- **Karten:** Besiegte Monster lassen Kristalle fallen. Voller Balken = neue Stufe = eine von drei Karten.
- **Arenen:** Neonring, Frostkrater, Lavaschmiede; ausgelost, nie zweimal dieselbe hintereinander. Monster hängen nicht
  von der Arena ab.
- **Zugang:** ab Level 30. Zwei freie Läufe am Tag, danach Kampfzellen wie bei „Überleben“. Keine Werbung im Modus.
- **Lenken:** Der Lenkkreis bleibt, wo der Finger aufgesetzt hat.

| | Einfach | Mittel | Schwer |
|---|---|---|---|
| Boss besiegt | +20 Kometen | +40 | +60 |
| länger als 3:00 | +5 | +10 | +15 |
| 2:00 bis 3:00 | 0 | 0 | 0 |
| unter 2:00 | −10 | −10 | −10 |
| zählt in der Liga | bis Silber (500) | bis Diamant (1.400) | immer |

Die Zeilen unter „Boss besiegt“ gelten bis Gold. Ab Diamant hängt eine Niederlage nur noch von der Liga ab.

**Liga:** Bronze 0, Silber 200, Gold 500, Diamant 900, Kristall 1.400, Galaxie 2.000, Legende 2.800 Kometen.

**Niederlage ab Diamant:** Diamant 0, Kristall −15, Galaxie −25, Legende −35 und je 300 Kometen darüber 10 mehr. Eine
Stufe, die in der eigenen Liga nicht mehr zählt, bringt nichts und kostet nichts. Aufgeben ist eine Niederlage. Wird das
Spiel mitten im Lauf geschlossen, zählt das ab Kristall wie Aufgeben (`Save.space_aborted`), darunter kostet es nichts.

**Saison** (`scripts/space_league.gd`, freigegeben und eingebaut am 27.12.2026): 28 Tage, Saison 1 endet am 25.01.2027
um 0 Uhr Weltzeit. Danach Liga-Finale mit der Saisontruhe des Mehrspielers nach der höchsten Liga der Saison (nur, wer
gespielt hat), ein Abzeichen im Profil, und alle starten bei null. Spielstände von vorher werden einmal auf null
gestellt, ihre Liga bleibt als Abzeichen „Vorsaison“.

**Rangliste:** gegen alle Kommandanten, gezeigt wird die eigene Liga: Kometen, dann der bessere Sieg der Saison (höhere
Schwierigkeit, dann kürzere Zeit), dann wer den Stand zuerst hatte. Bis zum Livegang sind die anderen 400
Computergegner, deren Stand über die Saison ohne Zutun wächst; danach kommen die Plätze vom Server auf dem Mini-PC.

## Aufbau

| Datei | Inhalt |
|---|---|
| `scripts/space_data.gd` | Werte, Karten, Monster, Boss, Stufen, Liga |
| `scripts/space_league.gd` | Saison, Niederlagen je Liga, Rangliste, Computergegner |
| `scripts/arena/space_sim.gd` | Ablauf ohne Darstellung (auch für das Labor) |
| `scripts/arena/space_arms.gd` | Angriffe, Karten und Superfähigkeiten der sieben Helden zum Freischalten |
| `scripts/arena/space_field.gd`, `space_figures.gd`, `space_runner.gd` | Spielfeld; Helden und Boss als 3D-Modelle mit Laufbewegung |
| `scripts/arena/space_hud.gd`, `space_cards.gd`, `space_battle.gd` | Anzeige, Kartenfenster, Ablauf auf dem Bildschirm |
| `scripts/ui/screens/space_board.gd`, `scripts/ui/space_result.gd` | Start, Heldenwahl, Liga, Ergebnis |
| `scripts/ui/screens/space_season_board.gd` | Hinweis zur neuen Liga, Liga-Finale, neue Saison |
| `tools/arena/` | Bilder der Arenen und Monster erzeugen (`figuren.sh`, `bilder.py`) |

**Laufen:** Der Fuß am Boden wandert so schnell nach hinten, wie die Figur vorankommt. Der ganze Körper
dreht sich zum Ziel, der Oberkörper höchstens 35° weiter als die Beine; dabei läuft die Figur schräg, seitwärts oder
rückwärts. Beim Angriff bleibt der Blick kurz auf dem Ziel, damit Atem und Schüsse aus Mund oder Waffe kommen. Monster: 12 Bilder in 16 Richtungen, weitergeschaltet nach Weg.

## Besondere Monster (26.12.2026)

Vom Nutzer nach dem Handytest gewünscht. Beide kommen nur vor dem Boss und sind für alle Spieler gleich.

| Monster | Ab | Höchstens gleichzeitig | Verhalten |
|---|---|---|---|
| Giftpfeilschütze | 1:15 | 3 | hält Abstand, holt 0,7 s aus, schießt einen Pfeil auf die Stelle, an der der Held steht |
| Kometling | 2:15 | 2 | leuchtet 0,95 s, seine Bahn wird rot angezeigt, dann rast er sie entlang (400, Helden laufen 138) |

Werte: `SpaceData.MOBS`, `ARROW`, `DIVE`; Verhalten: `SpaceSim._skill`. Wer quer zur Bahn läuft, wird nicht getroffen
(Prüfung in `--raumcheck`). Ihr Schaden rechnet ohne den Zuschlag der Bosse.

## Bosse

Drei je Stufe (Vorschlag und Freigabe vom 24.12.2026), beim Start ausgelost, auf derselben Stufe nie zweimal derselbe
hintereinander. Ab der Hälfte seines Lebens ist ein Boss gereizt: Er greift schneller an und legt bei den meisten
Angriffen etwas drauf. Alles, was am Boden einschlägt, wird vorher rot angezeigt. Regeln und Werte sind für alle gleich.

| Stufe | Boss | Angriffe | Siege der Automatik |
|---|---|---|---|
| Einfach | Pilzriese | Sporenwolken, die nachtreiben; ruft Schleimlinge | 97 % |
| Einfach | Giftkröte | Sprung auf den Helden, danach Giftpfütze | 89 % |
| Einfach | Frost-Yeti | Schneebälle, gezielt und im Ring; bremsen 2 s | 92 % |
| Mittel | Schlundwächter | Ansturm, Einschläge, Kugelring | 53 % |
| Mittel | Magma-Golem | Lavabrocken, der Boden brennt 7,5 s | 47 % |
| Mittel | Donnerriese | Blitzbahnen als Stern und als Gitter | 56 % |
| Schwer | Kristallriese | Kristallwand hinter dem Helden, zersplittert; Splitterfächer | 27 % |
| Schwer | Schlangenkönigin | Giftspirale; Schlangen aus allen acht Toren | 40 % |
| Schwer | Schattenwesen | verschwindet, taucht hinter dem Helden auf; Kugelring | 19 % |

Werte je Boss in `SpaceData.BOSSES` (`hp`, `bite` = Leben und Schaden im Vergleich), Angriffe in `SpaceSim._boss_act`.
Die Bosse gehen mit verkleinerten Schritten ihrer Laufbewegung im Takt ihres Tempos (`SpaceRunner._measure`).

## Schwierigkeit messen

`godot --headless --path game --script tests/space_lab.gd -- <Stufe> <Läufe> [erste Zufallszahl]` lässt eine Automatik
mit 0,25 s Reaktionszeit spielen: jeder Lauf einmal bis zum Boss, danach derselbe Stand gegen jeden Boss der Stufe
zweimal. Die Prozente oben zählen ganze Läufe (Stand 26.12.2026, je Boss 36, auf Schwer 48; ±10 bis ±16). Ziel etwa
90/50/30 %; Mittel soll nach Wunsch des Nutzers schwer bleiben. Einzelne Läufe streuen, Unterschiede unter 8 Punkten
sagen nichts. Echte Menschen spielen anders, die Testphase entscheidet.

**Stand 27.12.2026 (gilt):** Die Automatik oben nimmt zufällige Karten. Mit sinnvoller Kartenwahl gewann sie viel öfter
(Mittel 59 %, Schwer 47 % bei 0,45 s Reaktionszeit). Deshalb stiegen Mittel von Leben 1,28 / Schaden 1,27 auf 1,39 / 1,38
und Schwer von 1,37 / 1,35 auf 1,48 / 1,47; Volta bekam Schaden 45 statt 35. Vom Nutzer freigegeben. Gemessen mit den
eingebauten Werten, je 96 Läufe (±10):

| Reaktionszeit | Mittel | Schwer |
|---|---|---|
| 0,45 s (normal) | 53 % | 32 % |
| 0,25 s (sehr schnell) | 77 % | 60 % |

Volta bleibt bei 0,45 s die schwächste (Mittel 25 %, Schwer 21 %, je 24 Läufe, ±17); bei 0,25 s hält sie mit. Alle Zahlen
weiter unten und in der Boss-Tabelle stammen von vor dieser Änderung.

**Mit den besonderen Monstern (26.12.2026):** Einfach 93 %, Mittel 52 % (je 108 Läufe), Schwer 28 % (144 Läufe). Dafür stieg
Schwer von Leben 1,36 / Schaden 1,33 auf 1,37 / 1,35; mit den alten Werten und schwächeren Pfeilen waren es 41 %. Startheld:

| | Dusty Jo | Brocken | Iska | Volta |
|---|---|---|---|---|
| Einfach | 93 % | 93 % | 93 % | 93 % |
| Mittel | 63 % | 48 % | 52 % | 44 % |
| Schwer | 39 % | 33 % | 17 % | 25 % |

Mittel ±19, Schwer ±15. Die sieben Helden zum Freischalten zusammen: Mittel 56 %, Schwer 27 % (je 126 Läufe), also nicht stärker.

Die folgenden Zahlen stammen von vor den besonderen Monstern.

**Helden (25.12.2026):** `tests/space_heroes_lab.gd -- <Stufe> <Held> <Läufe> <erste Zufallszahl> <Reaktionszeit>` spielt ganze
Läufe mit einem festen Starthelden. 1.296 Läufe zeigten Dusty Jo zu stark und Volta zu schwach; danach Schaden Dusty Jo
24 → 22, Volta 31 → 35, Iska 8 → 8,5 (Brocken bleibt 58), vom Nutzer freigegeben. Siege vorher → nachher:

| Startheld | Einfach | Mittel | Schwer |
|---|---|---|---|
| Dusty Jo | 89 → 94 % | 68 → 55 % | 43 → 39 % |
| Brocken | 96 → 93 % | 51 → 58 % | 28 → 34 % |
| Iska | 90 → 92 % | 49 → 46 % | 21 → 27 % |
| Volta | 92 → 89 % | 44 → 46 % | 14 → 30 % |
| alle | 92 → 92 % | 53 → 51 % | 26 → 32 % |

Vorher je 72 Läufe, nachher 72 (Einfach) und 108 (Mittel, Schwer); ein einzelner Wert streut um etwa ±10. Mit 0,45 s
Reaktionszeit (langsame Spieler, alte Werte): Einfach 96 %, Mittel 36 %, Schwer 14 %.

**Helden zum Freischalten (25.12.2026):** Sie sollen sich anders spielen, aber nicht stärker sein. Siege als Startheld, mit
den vier anderen als Verstärkung:

| Startheld | Einfach | Mittel | Schwer |
|---|---|---|---|
| Fünkchen | 83 % | 53 % | 30 % |
| Bello | 100 % | 47 % | 26 % |
| Lilli | 89 % | 47 % | 28 % |
| Nerd | 94 % | 49 % | 28 % |
| Biker | 94 % | 53 % | 30 % |
| Mister Smoking | 100 % | 51 % | 28 % |
| Jaspa | 100 % | 44 % | 22 % |
| die vier vom Anfang, gleiche Zufallszahlen | – | 50 % | 28 % |

Einfach 18 Läufe, Mittel und Schwer mindestens 72 je Held (±11; Biker 108, Fünkchen 180; Einfach beim Biker mit 140 statt 144
Reichweite gemessen). Die Stahlkette trifft Bosse 1,4-mal so hart (`SpaceArms.CHAIN_BOSS`, steht in der Beschreibung):
Ohne das kam der Biker fast immer zum Boss und verlor dort. Wer alle elf besitzt (letzter Wert `alle` beim Labor), gewann
in 684 Läufen quer über die Helden auf Mittel 50 %, auf Schwer 33 %.

Prüfung der Regeln, aller Helden, aller Bosse und eines ganzen Laufs: `--raumcheck` (in `scripts/test.sh`). Bilder:
`--menushot=bild.png,kampf,raum:<was>`, Boss ab Sekunde 240 mit `raum:kampf:<Arena>:<Sekunde>:<Boss>[:<Held>]`, gesperrter Held mit `raum:schloss:<Held>`,
Liga mit `raum:liga:<Kometen>:rang:<Tag der Saison>`, dazu `raum:hinweis`, `raum:finale`, `raum:saison`, `raum:abzeichen` und
`raum:ergebnis:<Kometen vorher>:<Stufe>:<Sekunden>:<0|1>`.

## Offen

- Test auf dem Handy: Lenkgefühl im echten Tempo (bis 1.0.7-test2 lief der Modus mit der Bremse des Abenteuers, 0,68), Tempo auf schwachen Geräten, Schwierigkeit der Bosse.
- Monats-Event mit Rangliste: ja, aber niemals zweimal dasselbe. Die ersten sechs Ideen (Kometenflug, Licht aus, Goldrausch,
  Du bist der Boss, Turmbau, Heldenkanone) hat der Nutzer verworfen: Minispiele wirken billig.
- Mehrspieler-Rangliste (Nutzer, 27.12.2026): großer Neustart zusammen mit jedem großen Update, zum Beispiel einem Redesign
  oder neuen Event; am Anfang etwa alle 3 Monate, später alle 6. Vorschlag im Mockup, noch nicht freigegeben: Name „Ära“, alle
  bei null Pokalen, doppelte Saisontruhe und Abzeichen; der Saisonwechsel alle 2 Wochen bleibt.
- Logos der Laufkarten (`game/ui/karten/lauf_*.webp`, aus `Vorlage_Raw/Laufkarten_Logos_v1`) sind freigegeben und eingebaut
  (27.12.2026), der Magnet nennt seine Reichweite in Prozent. Die Liga ist seit demselben Tag eingebaut.
- Monats-Events (Nutzer, 27.12.2026): keine Minispiele. Nur auf Basis der zwei vorhandenen Spielabläufe (Helden schießen auf
  Monster in der Bahn, Weltraumschlacht), zum Beispiel andere Zeitläufe, eine neue Kartenart oder eine Planetengruppe mit
  mindestens 20 Planeten. Im Mockup zur Auswahl, noch nicht freigegeben: Expedition Nebelgürtel (20 Planeten),
  Zeitlauf (Vorschlag für den Anfang), Boss-Ansturm, Endlose Arena, Doppelbahn, Gleiche Truppe. Eine Rangliste für alle,
  Belohnung nach Bereich (beste 1, 5, 10, 25, 50 %), alle Helden im Event auf derselben Stufe.
- Leitlinie des Nutzers (27.12.2026) für alle Ranglisten, auch bei Events: Langzeitspaß im Blick behalten. Spieler sollen
  sich immer wieder beweisen müssen, und Neue müssen mithalten können oder wenigstens das Gefühl haben.
