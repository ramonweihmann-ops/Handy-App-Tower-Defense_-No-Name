# Balance-Lauf 18.12.2026 – Bosse nach Kinderbossen und Boss-Fähigkeiten

Grundlage: `scripts/balance-lab.py`, Profile „durchschnitt“ und „zahlend“. Ziel für Boss-Level ab 31:
durchschnitt 35–55 %, zahlend 70–100 % Siege beim ersten Versuch (`docs/KONZEPT.md`, Abschnitt 9).

## Ablauf

| Lauf | Umfang | Abweichungen von der Zielkurve |
|---|---|---|
| voll (17.12. abends) | alle Boss-Level 25–160 und Stichproben, 4 Startwerte | 33 |
| Bestätigung 1 | 18 Boss-Level, 6 Startwerte, nach Runde 1 von `BOSS_TUNE` | 21 |
| Bestätigung 2 | 18 Boss-Level und 147/149, 6 Startwerte, nach Runde 2 und Welt-30-Fix | 21 (davon 4 Nicht-Boss-Level) |

## Welt 30: Schattenkugeln

Level 150 wurde in beiden Profilen nie gewonnen (0 von 8), unabhängig vom Leben des Bosses: Die Mauer fiel
schon in Welle 3–4 (nach 40–50 s). Gemessen:

- Ohne die Teilung (`--ohne=teilung`) gewannen beide Profile mit fast voller Mauer.
- Kein Schuss ging ins Leere; die Helden zielen richtig. Die Kugel teilte sich zweimal (1 → 2 → 4), jedes Teil
  griff mit vollem Schaden an, und die Teile hatten zusammen mehr als das Doppelte des Lebens der Kugel.
- Nur die Kugel schwächer zu machen oder nur weniger Schaden für die Teile reichte nicht. Erst alles zusammen
  half.

Änderung (`MonsterTraits.WORLD[29]`): Die Schattenkugel teilt sich einmal (`split_n: 1`), hat 40 % Leben
(`body: 0.4`), die Teile machen halben Schaden (`split_dmg: 0.5`). Die neuen Schlüssel gelten nur dort, wo sie
stehen. Teile derselben Art erben die Eigenschaften ihrer Kugel, statt sie neu auszuwürfeln.

Ohne Teilung (zum Vergleich, 3 Startwerte): Level 147 6/6, Level 149 3/6, Level 150 6/6 Siege.
Level 149 war also auch vorher schon schwer, besonders für „zahlend“ (bekannter offener Punkt vom 08.12.).

## Änderungen an `GameData.BOSS_TUNE`

„–“ heißt: vorher kein eigener Wert (1,0).

| Level | 17.12. | Runde 1 | Runde 2 |
|---|---|---|---|
| 35 | 0,92 | 0,82 | 0,87 |
| 60 | – | 1,25 | 1,4 |
| 65 | – | 1,25 | 1,5 |
| 70 | – | 1,25 | 1,6 |
| 75 | – | 1,15 | 1,3 |
| 80 | – | 1,15 | 1,3 |
| 85 | 1,5 | 1,75 | 1,65 |
| 90 | – | 0,88 | 0,95 |
| 95 | 1,2 | 1,05 | 0,98 |
| 105 | – | 0,8 | 0,85 |
| 110, 115 | – | 1,25 | 1,45 |
| 125 | – | – | 0,95 |
| 130 | 1,4 | 1,25 | 1,1 |
| 135 | 1,25 | 1,1 | 1,1 |
| 145 | 1,75 | 1,55 | 1,45 |
| 150 | 1,35 | 1,05 | 1,05 |
| 155 | 1,8 | 1,5 | 1,65 |

## Ergebnis (Bestätigung 2, Siege von 6)

| Level | durchschnitt | zahlend | vorher (Bestätigung 1) |
|---|---|---|---|
| 35 | 67 % ↑ | 67 % ↓ | 67 / 83 |
| 60 | 100 % ↑ | 83 % ✓ | 67 / 83 |
| 65 | 67 % ↑ | 100 % ✓ | 83 / 100 |
| 70 | 100 % ↑ | 100 % ✓ | 100 / 100 |
| 75 | 67 % ↑ | 100 % ✓ | 67 / 100 |
| 80 | 83 % ↑ | 83 % ✓ | 83 / 83 |
| 85 | 50 % ✓ | 100 % ✓ | 33 / 100 |
| 90 | 33 % ↓ | 100 % ✓ | 67 / 83 |
| 95 | 50 % ✓ | 100 % ✓ | 33 / 67 |
| 105 | 33 % ↓ | 67 % ↓ | 83 / 50 |
| 110 | 83 % ↑ | 100 % ✓ | 100 / 100 |
| 115 | 100 % ↑ | 100 % ✓ | 100 / 100 |
| 125 | 83 % ↑ | 100 % ✓ | 33 / 83 |
| 130 | 67 % ↑ | 83 % ✓ | 17 / 83 |
| 135 | 50 % ✓ | 100 % ✓ | 50 / 100 |
| 145 | 67 % ↑ | 83 % ✓ | 33 / 67 |
| 147 | 50 % | 50 % | – |
| 149 | 0 % | 67 % | – |
| 150 | 50 % ✓ | 50 % ↓ | 0 / 0 |
| 155 | 67 % ↑ | 83 % ✓ | 83 / 100 |

Bei 6 Läufen je Level ist ein Lauf mehr oder weniger schon 17 Prozentpunkte. 67 % statt 55 % ist also oft nur
ein Lauf. Klar daneben liegen noch:

- **zu leicht:** 60, 70, 115 (100 %). Mehr Boss-Leben bewegt hier wenig, weil diese Kämpfe in den Wellen
  entschieden werden, nicht am Boss (60: von 1,25 auf 1,4, trotzdem 100 %). Nächster Hebel: die Wellen dieser
  Level, nicht `BOSS_TUNE`.
- **zu schwer:** 90, 105 (33 %) und Level 149 für „durchschnitt“ (0 %).

## Nächste Schritte

1. Level 149 und die Wellen von 147–149 einzeln ansehen (Welt 30 vor dem Endboss).
2. Für 60, 70, 115 die Wellen statt des Boss-Lebens anheben.
3. Den vollen Lauf (alle Level, 4 Startwerte) wiederholen, wenn die Monster-Designs der Welten 25–30 fertig sind.
