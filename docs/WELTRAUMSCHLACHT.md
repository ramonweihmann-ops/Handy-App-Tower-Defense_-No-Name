# Weltraumschlacht – Arena-Modus (eingebaut 24.12.2026)

Ein Held läuft mit dem Finger gelenkt durch eine große Arena, Monster kommen durch acht Tore von allen Seiten. Keine
Wellen, nur Zeit. Vom Nutzer am 23. und 24.12.2026 am Mockup abgenommen. Der frühere Entwurf „Flottenschlacht“ vom
22.11.2026 ist damit hinfällig (steht in der Git-Geschichte dieser Datei).

## Regeln (`game/scripts/space_data.gd`)

- **Dauer:** 4 Minuten, danach der Boss; zusammen etwa 5 Minuten.
- **Helden:** Dusty Jo, Iska, Brocken, Volta. Einer am Start, der zweite kommt bei 2:00, der dritte bei 3:00 (Auswahl).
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
| `scripts/arena/space_field.gd`, `space_figures.gd`, `space_runner.gd` | Spielfeld; Helden und Boss als 3D-Modelle mit Laufbewegung |
| `scripts/arena/space_hud.gd`, `space_cards.gd`, `space_battle.gd` | Anzeige, Kartenfenster, Ablauf auf dem Bildschirm |
| `scripts/ui/screens/space_board.gd`, `scripts/ui/space_result.gd` | Start, Heldenwahl, Liga, Ergebnis |
| `tools/arena/` | Bilder der Arenen und Monster erzeugen (`figuren.sh`, `bilder.py`) |

**Laufen:** Der Fuß am Boden wandert so schnell nach hinten, wie die Figur vorankommt. Der Körper zeigt in
Laufrichtung, der Oberkörper dreht sich zum Ziel. Monster: 12 Bilder in 16 Richtungen, weitergeschaltet nach Weg.

## Schwierigkeit messen

`godot --headless --path game --script tests/space_lab.gd -- <Stufe> <Läufe> [erste Zufallszahl]` lässt eine Automatik
mit 0,25 s Reaktionszeit spielen. Stand 24.12.2026 mit dem Schlundwächter: Einfach 56 von 64, Mittel
80 von 160, Schwer 62 von 192 Läufen gewonnen, also 88/50/32 %. Ziel etwa 90/50/30 %; Mittel soll nach Wunsch des
Nutzers vom 24.12.2026 schwer bleiben und liegt deshalb bei 50 statt 60 %. Echte Menschen spielen anders, die Testphase entscheidet.

Prüfung der Regeln und eines ganzen Laufs: `--raumcheck` (in `scripts/test.sh`). Bilder: `--menushot=bild.png,kampf,raum:<was>`.

## Offen

- Bossauswahl je Stufe (Vorschlag: drei je Stufe), danach jeden Boss im Labor messen.
- Test auf dem Handy: Lenkgefühl, Tempo auf schwachen Geräten.
