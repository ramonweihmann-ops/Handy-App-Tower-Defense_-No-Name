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

## Offen

- Welt 27 (131–135) und Level 139 einzeln entschärfen (Vorschlag E), dann erneut messen.
- Nicht gemessen mit A + C: 31–90, 111–130, 141–160 (am 19.12. unter 33 %: 146–150, 153).
  Vor dem Bundle ein Gesamtlauf 31–160 (mehrere Stunden).
- Highpayer Schrottwelt 77 % liegt unter der Quote 85 % (Level 94 und 99).
