# Balance-Lauf 18./19.12.2026 – Kommt man ohne Käufe bis Level 160?

Nachtlabor über alle 160 Level, je 3 Durchläufe pro Level und Gruppe, insgesamt 2.205 Kämpfe.
Spielstand: Commit `8a2684e` (BOSS_TUNE vom 18.12. mit Welt 10 entschärft).

## Regel und Quoten (18.12.2026)

Wer nichts bezahlt, muss jedes Level schaffen können und darf nie stecken bleiben (Werbegeld).

| Gruppe | Quote (Siege beim ersten Versuch) |
|---|---|
| ohne Käufe (`sparsam`) | ab Level 31 mindestens 33 % |
| `durchschnitt` | normale Level 55–75 %, Bosse 35–55 % (bis Level 30: 85–100 % bzw. 88–100 %) |
| `zahlend` | normale Level 85–100 %, Bosse 70–100 % |

Umgesetzt in `target()` in `scripts/balance-lab.py`.

## Profile

- `sparsam`: realistische Heldenstufe, Gebäudezahl und Gebäudestufe je Level aus
  `scripts/economy-sim.py` (Stand 18.12. mit den echten Grenzen: Helden bis 60, Gebäude bis 25,
  Heldenstufe höchstens 2 × Kommandozentrale + 10).
- `sparsam2x`: wie `sparsam`, aber doppelte Heldenkarten pro Sieg und ohne die Kürzung vom 05.11.
  (`economy-sim.py --cards-mult 2 --no-card-cut`), also Vorschlag A.

| Level | gebaut für (`durchschnitt`) | ohne Käufe | mit A |
|---|---|---|---|
| 31 | 13 | 10 | 14 |
| 50 | 21 | 14 | 20 |
| 75 | 31 | 18 | 26 |
| 100 | 41 | 22 | 32 |
| 130 | 53 | 27 | 38 |
| 160 | 60 | 31 | 43 |

Bis etwa Level 90 fehlen Heldenkarten, danach bremsen Gold und die Kommandozentrale.

## Hauptlauf

- **Ohne Käufe:** 60 von 130 Leveln (31–160) unter 33 %, alle mit 0 von 3. Einzelne Sperren bis
  Level 89 (35, 46–50, 53, 55, 60, 81, 84, 85), ab Level 90 fast jede Welt.
- **Mit A:** Level 31–90 alle offen. Unter 33 % bleiben 28 Level: 91, 97–99, 103–105, 122–125,
  128–129, 131–135, 139–140, 144, 146–150, 153–154.
- **`durchschnitt`:** 24 Level unter, 81 über der Quote (3 Läufe, also grob). Kein Sieg an
  105, 133, 134, 135, 143 und 149.
- **`zahlend`:** 20 Level unter der Quote, meist 2 von 3. Klar daneben (1 von 3): 128, 133, 144,
  147, 148, 150.

## Tests der Vorschläge

Nachgespielt an den Leveln, die ohne Käufe unter 33 % liegen, mit `LAB_ARGS="--bosstune=…"`
(ersetzt den Wert in `BOSS_TUNE`, also Leben aller Gegner dieses Levels).

| Variante | Level unter 33 % (von 130) |
|---|---|
| heute | 60 |
| nur C, Rückenwind volle Stufe (Leben ×0,6) | 35 |
| A | 28 |
| A + B (Leben ×0,7 an den 28 Leveln) | 14 (99, 123, 129, 131–135, 146–150, 154) |
| A + C | 11 (131–135, 146–150, 153) |
| A + B + C (Leben ×0,42) | 5 (131, 134, 146, 147, 148) |

- B macht die Level für `durchschnitt` zu leicht: 15 von 28 über der Quote.
- **Welt 27 (131–135) und Welt 30 (146–150) hängen nicht am Gegnerleben.** Auch mit 42 % Leben
  fällt die Basis in Welt 27 oft nach 30–50 Sekunden, in Welt 30 nach 85–130 Sekunden.
  `durchschnitt` verliert an 134 ebenfalls nach gut 30 Sekunden. Ursache liegt in den Wellen
  (Menge, Schaden oder eine Fähigkeit), muss einzeln untersucht werden.
- Rückenwind ist im Labor nur als feste Lebenssenkung nachgestellt (Stufe nach vier Niederlagen).

## Vorschläge (Entscheidung offen)

- **A** Heldenkarten pro Sieg verdoppeln, Kürzung vom 05.11. zurücknehmen. Öffnet Level 31–90.
- **B** Leben an den 28 Restleveln ×0,7. Nicht pauschal empfohlen (zu leicht für `durchschnitt`).
- **C** Rückenwind: nach jeder Niederlage im selben Level −10 % Gegnerleben, höchstens −40 %,
  ein Sieg setzt zurück. Gibt es im Spiel noch nicht.
- **D** Später Werbung, z. B. „Video ansehen → doppelte Karten“.
- **E** Welt 27 und 30 einzeln ansehen (Kämpfe aufnehmen) und die Wellen entschärfen; hilft allen
  Gruppen.

Empfehlung: A + C + E, danach Welten 26–31 mit allen Gruppen neu messen.
Bis zur Entscheidung ist am Spiel nichts geändert.
