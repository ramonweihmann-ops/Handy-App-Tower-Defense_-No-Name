# Balance-Lauf 20./21.12.2026 – Doppelte Heldenkarten, Rückenwind, Feature-Monster sanfter

Spielstand: Commit `872f8fe` (A + C + Entschärfung der Feature-Monster), Banner-Fix `d3d695a`.
Je Level 3 Durchläufe pro Gruppe. Gruppen: Nichtzahler = `sparsam`, Bezahler = `durchschnitt`,
Highpayer = `zahlend`. Quoten siehe `docs/BALANCE_LAUF_2026-12-19.md`.

## Was geändert wurde (20.12.)

- **A – doppelte Heldenkarten:** `MetaData.win_cards(level) = (5 + 0,55 × Level) × 2`, ohne die
  Kürzung ab Level 21/51 vom 05.11. Das Profil `sparsam` nutzt jetzt diese Wirtschaft
  (früher `sparsam2x`).
- **C – Rückenwind:** Jede Niederlage im selben Level (Abenteuer, normal und schwer getrennt)
  macht die Gegner beim nächsten Versuch um 10 % schwächer, höchstens 4 Stufen = 40 %. Ein Sieg
  setzt zurück. Hinweis „Rückenwind: Gegner 20 % schwächer“ beim Start von Welle 1.
  Labor: `--rueckenwind=N`.
- **Feature-Monster sanfter:** Mechaniker-Bot heilt halb so stark, Skarabäus-Königin legt
  höchstens 2 statt 4 Eier, in jeder Welle höchstens ein Feature-Monster.

## Ergebnis erster Versuch (270 Kämpfe)

Siegquote, Ø Dauer aller Kämpfe, Ø Dauer der Siege.

| Planet | Nichtzahler | Bezahler | Highpayer |
|---|---|---|---|
| Schrottwelt (91–100) | **27 %** · 2:17 · 3:08 | 63 % · 2:53 · 3:07 | 77 % · 2:53 · 3:00 |
| Wolkenstadt (101–110) | **47 %** · 2:24 · 2:57 | 87 % · 2:55 · 2:59 | 87 % · 2:51 · 2:52 |
| Tempelplanet (131–140) | **17 %** · 1:17 · 3:03 | 60 % · 2:18 · 3:00 | 90 % · 2:52 · 2:59 |

Vorher (19./20.12., mit Feature-Monstern, ohne A + C):

| Planet | Nichtzahler | Bezahler | Highpayer |
|---|---|---|---|
| Schrottwelt | 0 % | 50 % | 87 % |
| Wolkenstadt | 3 % | 87 % | 90 % |
| Tempelplanet | 10 % | 53 % | 87 % |

Bis Level 25 (Eiswelt, Wüstenaußenposten) gewinnen alle drei Gruppen weiterhin 100 %.

## Nichtzahler mit Rückenwind (120 Kämpfe)

| Planet | 1. Versuch | nach 2 Niederlagen (−20 %) | ab 4 Niederlagen (−40 %) |
|---|---|---|---|
| Schrottwelt (91–100) | 27 % | 57 % | **87 %** |
| Tempelplanet (131–140) | 17 % | 30 % | **37 %** |

Schrottwelt: Mit Rückenwind kommt jeder Nichtzahler nach wenigen Versuchen durch
(jedes Level mit −40 % mindestens 1 von 3, die meisten 3 von 3).

**Tempelplanet bleibt eine Sperre:** Level 131–134 und 139 bleiben auch mit −40 % bei 0 von 3.
Das ist Welt 27 (131–135, mit Kinderbossen), die schon am 19.12. als Vorschlag E auffiel. Dort
verlieren auch Bezahler (133 und 134: 0 von 3) und Highpayer (133: 1 von 3).

## Je Level (1. Versuch, Siege von 3)

| Level | Nichtz. | Bez. | High | | Level | Nichtz. | Bez. | High |
|---|---|---|---|---|---|---|---|---|
| 91 | 1 | 3 | 3 | | 131 | 0 | 2 | 3 |
| 92 | 2 | 3 | 2 | | 132 | 0 | 1 | 3 |
| 93 | 0 | 2 | 2 | | 133 | 0 | 0 | 1 |
| 94 | 0 | 0 | 1 | | 134 | 0 | 0 | 3 |
| 95 | 1 | 1 | 2 | | 135 | 0 | 2 | 3 |
| 96 | 2 | 3 | 3 | | 136 | 3 | 3 | 3 |
| 97 | 0 | 1 | 3 | | 137 | 1 | 3 | 3 |
| 98 | 1 | 3 | 3 | | 138 | 0 | 3 | 3 |
| 99 | 0 | 1 | 1 | | 139 | 0 | 3 | 3 |
| 100 | 1 | 2 | 3 | | 140 | 1 | 1 | 2 |
| 101–110 | 14/30 | 26/30 | 26/30 | | | | | |

## Nachtrag 21.12.2026: Tempelplanet entschärft

Ursachensuche (`--ohne=…`, nur `sparsam`): In Welt 27 fielen die Kämpfe ohne die **Teilung** der Goldmünzlinge erst
nach etwa 2:00 statt 0:50, ohne Flitzer oder Anführer änderte sich nichts. In Level 139 war es der **Schwarm**.

- Goldmünzlinge (Welt 27): 60 % Leben, die Teile schlagen halb so stark zu (wie die Schattenkugeln in Welt 30).
- Skarabäen (Welt 28): Schwarm aus 4 statt 6.
- `BOSS_TUNE`: Level 134 neu 0,75; Boss 135 von 1,1 auf 1,0 (0,85 war zu weich; ein Boss darf ein paar Versuche kosten).

| Tempelplanet (131–140) | Nichtzahler | mit −40 % Rückenwind | Bezahler | Highpayer |
|---|---|---|---|---|
| vorher | 17 % | 37 % | 60 % | 90 % |
| Monster entschärft (noch ohne `BOSS_TUNE`) | 27 % | 77 % | 83 % | 97 % |

Level 134 und 135 mit den endgültigen Werten (je 6 Durchläufe):

| Level | Nichtzahler | mit −40 % Rückenwind | Bezahler | Highpayer |
|---|---|---|---|---|
| 134 | 1 von 6 | 5 von 6 | 5 von 6 | 6 von 6 |
| 135 (Boss) | 0 von 6 | 4 von 6 | 6 von 6 | 6 von 6 |

Nichtzahler bleiben in 131–135 beim ersten Versuch unter 33 %, kommen mit Rückenwind aber durch. Bezahler liegen auf dem
Tempelplaneten jetzt über der Quote (normale Level 55–75 %, Bosse 35–55 %).

## Nachtrag 21.12.: Lernfreude und Erfahrungsboni repariert

Seit es die Karte nach jeder Welle gibt, löste gesammelte Erfahrung nichts mehr aus. Vier Boni waren dadurch wirkungslos:
das Talent Lernfreude, die Techniken Kampfsimulator und Gefechtsübung und das Gebäude Hologrammakademie. Sie geben jetzt
zusammen eine **Chance auf eine Zusatzkarte nach jeder Welle**; die Werte sind gleich geblieben (Lernfreude 5 % je Stufe,
Techniken je 10 %, Gebäude 0,75 bis 3,75 %, zusammen also höchstens rund 49 % mit Gebäude auf Stufe 10). Die Zusatzkarte
kommt als zweites Kartenfenster mit der Zeile „Glück gehabt: Zusatzkarte!“ und gilt in allen Modi.

Die Zahlen der Messungen oben sind noch ohne diese Wirkung. Vergleichslauf (20 Level, je 3 Durchläufe, 3 Gruppen) folgt.

## Offen

- Messung mit A + C für 31–90, 111–130 und 141–160 (gestartet 21.12.; am 19.12. unter 33 %: 146–150, 153).
- Highpayer Schrottwelt 77 % liegt unter der Quote 85 % (Level 94 und 99).
