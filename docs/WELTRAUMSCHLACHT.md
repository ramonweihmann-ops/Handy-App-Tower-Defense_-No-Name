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

**Liga:** Bronze 0, Silber 200, Gold 500, Diamant 900, Kristall 1.400, Galaxie 2.000, Legende 2.800 Kometen. Sobald
genug Leute spielen, Wechsel auf Wochengruppen (30 Personen, die ersten 7 steigen auf, die letzten 7 ab); dafür wird
der Server gebraucht.

## Aufbau

| Datei | Inhalt |
|---|---|
| `scripts/space_data.gd` | Werte, Karten, Monster, Boss, Stufen, Liga |
| `scripts/arena/space_sim.gd` | Ablauf ohne Darstellung (auch für das Labor) |
| `scripts/arena/space_arms.gd` | Angriffe, Karten und Superfähigkeiten der sieben Helden zum Freischalten |
| `scripts/arena/space_field.gd`, `space_figures.gd`, `space_runner.gd` | Spielfeld; Helden und Boss als 3D-Modelle mit Laufbewegung |
| `scripts/arena/space_hud.gd`, `space_cards.gd`, `space_battle.gd` | Anzeige, Kartenfenster, Ablauf auf dem Bildschirm |
| `scripts/ui/screens/space_board.gd`, `scripts/ui/space_result.gd` | Start, Heldenwahl, Liga, Ergebnis |
| `tools/arena/` | Bilder der Arenen und Monster erzeugen (`figuren.sh`, `bilder.py`) |

**Laufen:** Der Fuß am Boden wandert so schnell nach hinten, wie die Figur vorankommt. Der ganze Körper
dreht sich zum Ziel, der Oberkörper höchstens 35° weiter als die Beine; dabei läuft die Figur schräg, seitwärts oder
rückwärts. Beim Angriff bleibt der Blick kurz auf dem Ziel, damit Atem und Schüsse aus Mund oder Waffe kommen. Monster: 12 Bilder in 16 Richtungen, weitergeschaltet nach Weg.

## Bosse

Drei je Stufe (Vorschlag und Freigabe vom 24.12.2026), beim Start ausgelost, auf derselben Stufe nie zweimal derselbe
hintereinander. Ab der Hälfte seines Lebens ist ein Boss gereizt: Er greift schneller an und legt bei den meisten
Angriffen etwas drauf. Alles, was am Boden einschlägt, wird vorher rot angezeigt. Regeln und Werte sind für alle gleich.

| Stufe | Boss | Angriffe | Siege der Automatik |
|---|---|---|---|
| Einfach | Pilzriese | Sporenwolken, die nachtreiben; ruft Schleimlinge | 91 % |
| Einfach | Giftkröte | Sprung auf den Helden, danach Giftpfütze | 90 % |
| Einfach | Frost-Yeti | Schneebälle, gezielt und im Ring; bremsen 2 s | 91 % |
| Mittel | Schlundwächter | Ansturm, Einschläge, Kugelring | 56 % |
| Mittel | Magma-Golem | Lavabrocken, der Boden brennt 7,5 s | 53 % |
| Mittel | Donnerriese | Blitzbahnen als Stern und als Gitter | 54 % |
| Schwer | Kristallriese | Kristallwand hinter dem Helden, zersplittert; Splitterfächer | 27 % |
| Schwer | Schlangenkönigin | Giftspirale; Schlangen aus allen acht Toren | 28 % |
| Schwer | Schattenwesen | verschwindet, taucht hinter dem Helden auf; Kugelring | 28 % |

Werte je Boss in `SpaceData.BOSSES` (`hp`, `bite` = Leben und Schaden im Vergleich), Angriffe in `SpaceSim._boss_act`.
Die Bosse gehen mit verkleinerten Schritten ihrer Laufbewegung im Takt ihres Tempos (`SpaceRunner._measure`).

## Schwierigkeit messen

`godot --headless --path game --script tests/space_lab.gd -- <Stufe> <Läufe> [erste Zufallszahl]` lässt eine Automatik
mit 0,25 s Reaktionszeit spielen: jeder Lauf einmal bis zum Boss, danach derselbe Stand gegen jeden Boss der Stufe
zweimal. Die Prozente oben zählen ganze Läufe (Stand 24.12.2026; Einfach 64, Mittel und Schwer je 96 Läufe). Ziel etwa
90/50/30 %; Mittel soll nach Wunsch des Nutzers schwer bleiben. Einzelne Läufe streuen, Unterschiede unter 8 Punkten
sagen nichts. Echte Menschen spielen anders, die Testphase entscheidet.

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
`--menushot=bild.png,kampf,raum:<was>`, Boss ab Sekunde 240 mit `raum:kampf:<Arena>:<Sekunde>:<Boss>[:<Held>]`, gesperrter Held mit `raum:schloss:<Held>`.

## Offen

- Test auf dem Handy: Lenkgefühl im echten Tempo (bis 1.0.7-test2 lief der Modus mit der Bremse des Abenteuers, 0,68), Tempo auf schwachen Geräten, Schwierigkeit der Bosse.
