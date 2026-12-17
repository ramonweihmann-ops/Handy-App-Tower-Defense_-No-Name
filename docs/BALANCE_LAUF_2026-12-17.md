# Balance-Lauf 17.12.2026 – nach Paket 2 (Monster-Eigenschaften und Boss-Fähigkeiten)

## Ausgangslage

Paket 2 hat den Monstern der Welten 5–32 Eigenschaften gegeben (Schütze, Ansturm, Beschützer, Wiederkehr …)
und jedem Boss zwei Fähigkeiten. Das Balance-Labor (`scripts/balance-lab.py`, Profil „durchschnitt“, je 4 Startwerte)
zeigte danach einen starken Einbruch:

| Stand | Siege Boss-Level 35–160 (von 104) |
|---|---|
| vor Paket 2 | 58 |
| nach Paket 2 | 27 |
| nach Paket 2, ohne Monster-Eigenschaften | 47 |
| nach Paket 2, ohne Boss-Fähigkeiten | 32 |
| nach Paket 2, ohne beides | 58 (= vor Paket 2, also nichts sonst verändert) |

Die Monster-Eigenschaften verursachen den größten Teil, die Boss-Fähigkeiten den Rest.

## Neuer Labor-Schalter

`--ohne=…` schaltet Eigenschaften ab: `traits` (alle Monster-Eigenschaften), `skills` (alle Boss-Fähigkeiten),
`welt12` (eine Welt) oder einzelne Werte wie `schuetze`, `ansturm`, `wiederkehr`.
`--ausgleich=0.8,0.6` setzt den Leben-Ausgleich (siehe unten).

## Wer war schuld (je ein Wert abgeschaltet, Siege von 4)

| Level (Welt) | mit allem | ohne … |
|---|---|---|
| 33 (7) | 1 | Ansturm 4, Flitzer 1, Gräber 2 |
| 40 (8) | 0 | Schütze 3, Phase 0, Flug 1, Nebel 1 |
| 75 (15) | 0 | Beschützer 2, Explodierer 0, Teilung 1 |
| 90 (18) | 0 | Flitzer 2, Explodierer 0, Schild 0 |
| 100 (20) | 0 | Störung 2, Schütze 0, Springer 0 |
| 125 (25) | 1 | Wiederkehr 2, Phase 1, Heiler 0 |
| 130 (26) | 0 | Wiederkehr 2, Heiler 0, Beschützer 0 |
| 145 (29) | 0 | keiner allein (Teilung, Phase, Köder, Schild je 0) |
| 155 (31) | 0 | keiner allein; hier wirken die Boss-Fähigkeiten |

## Änderungen

Monster-Eigenschaften (`monster_traits.gd`):

| Wert | vorher | jetzt |
|---|---|---|
| Schütze: bleibt stehen bei Anteil der Bahn | 0,5 | 0,3 (näher an den Helden) |
| Schütze: Schaden je Schuss | 100 % | 60 % (`SHOOT_DMG`) |
| Ansturm: Tempo / Aufprall | 2,6× / 2,5 s Schaden | 1,8× / 1,5 s |
| Beschützer: Schild für Nachbarn | 30 % Leben | 15 % |
| Wiederkehr: kommt zurück mit | 50 % Leben | 25 % |
| Heiler: je Puls | 5 % | 3 % |
| Störung: Fähigkeiten laden langsamer um | 35 % | 20 % |
| Schild-Lebensart | 30 % | 20 % |
| Teilung: Leben der Teile | 45 % | 35 % |
| Flitzer Welt 18 | 2,0× | 1,6× (wie alle Flitzer) |

Boss-Fähigkeiten (`boss_skills.gd`): Abstand 12 → 14 s; Boss-Ansturm (Welt 7) rund 3,6× statt 9× so schnell.

Leben-Ausgleich (`GameData.trait_ease`): Monster haben ab Level 31 nur noch 80 % Leben, ab Level 101 60 %
(nur Abenteuer). Weil sie mehr können, halten sie weniger aus.

## Messreihen (Profil „durchschnitt“, Siege von 4)

| Level | vor P2 | nach P2 | nur Eigenschaften gesenkt | + Leben 1,3 statt 1,5 ab 36 | + Ausgleich 0,8 / 0,7 | + 0,6 ab 101, Heiler/Wiederkehr |
|---|---|---|---|---|---|---|
| 33 | 4 | 1 | 2 | 2 | 4 | |
| 35 | 3 | 0 | 0 | 0 | 1 | 1 |
| 40 | 4 | 0 | 2 | 3 | | |
| 45 | 1 | 0 | 0 | 1 | 3 | |
| 48 | 1 | 0 | 0 | 0 | 1 | |
| 55 | 2 | 1 | 1 | 2 | | |
| 60 | 3 | 1 | 1 | 2 | | |
| 75 | 3 | 0 | 2 | 2 | | |
| 80 | 3 | 2 | 2 | 3 | | |
| 90 | 3 | 0 | 0 | 1 | 1 | 1 |
| 95 | 1 | 0 | 0 | 2 | | |
| 100 | 3 | 0 | 1 | 1 | | |
| 105 | 2 | 0 | 0 | 0 | 2 | |
| 123 | – | 0 | 1 | 0 | 0 | 1 |
| 125 | 3 | 1 | 0 | 1 | 1 | 2 |
| 130 | 2 | 0 | 1 | 0 | 0 | 1 |
| 135 | 3 | 1 | 1 | 0 | 1 | 1 |
| 145 | 2 | 0 | 0 | 0 | 0 | 0 |
| 155 | 2 | 0 | 2 | 1 | 2 | 1 |

Mit nur 4 Startwerten schwankt jede Zelle stark (±1–2). Das Ergebnis des vollen Labors steht unten.

## Volles Labor mit dem neuen Stand (Commit 3cedda4, 296 Läufe, 4 je Level und Profil)

Summen Level 33–160 (Siege):

| | vor Paket 2 | nach Paket 2 | jetzt | Zielkurve |
|---|---|---|---|---|
| durchschnitt, Boss-Level (von 104) | 58 | 27 | 56 (54 %) | 35–55 % |
| durchschnitt, normale Level (von 36) | – | 14 | 25 (69 %) | 55–75 % |
| zahlend, Boss-Level (von 104) | – | 60 | 91 (88 %) | 70–100 % |
| zahlend, normale Level (von 36) | – | 20 | 33 (92 %) | 85–100 % |

Insgesamt liegt das Spiel wieder in der Zielkurve und beim Boss-Stand von vor Paket 2.

Je Level (durchschnitt nach P2 → jetzt / zahlend nach P2 → jetzt), Auswahl:
35: 0→1 / 2→4 · 40: 0→3 / 3→4 · 60: 1→4 / 2→4 · 75: 0→3 / 4→4 · 85: 1→4 / 4→4 · 105: 0→0 / 2→4 ·
125: 1→2 / 1→4 · 140: 1→2 / 0→4 · 145: 0→0 / 1→2 · 150: 0→0 / 0→0 · 155: 0→1 / 0→2.

## Offen

- Einzelne Bosse bleiben für „durchschnitt“ zu schwer: 35, 90, 95, 105, 145, 150 (0–1 von 4). 150 war schon vor
  Paket 2 bei 0. Weniger Leben hilft dort kaum; die Niederlagen kommen vom Schaden an der Mauer. Nächster Schritt:
  diese Bosse einzeln nachstimmen (z. B. über `BOSS_TUNE` oder ihre Fähigkeiten).
- Viele mittlere Bosse (60–85, 110, 115) sind für „durchschnitt“ jetzt eher zu leicht (3–4 von 4).

## Anhang: Bericht des Labors

Stand 17.12.2026 05:08 · 296 Läufe · 4 je Level und Profil · Dauer 49 min

Siegquote beim ersten Versuch je Spielerprofil (✓ im Ziel, ↑ zu leicht, ↓ zu schwer, · ohne Vorgabe). Zielkurve und Profile: `docs/KONZEPT.md` (Abschnitt 9), `game/tests/balance_profiles.gd`.

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 25 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 30 (Boss) | 100% ✓ | 100% ✓ | 94% | 0% |
| 33 | 100% ↑ | 100% ✓ | 89% | 0% |
| 35 (Boss) | 25% ↓ | 100% ✓ | 75% | 0% |
| 40 (Boss) | 75% ↑ | 100% ✓ | 92% | 0% |
| 45 (Boss) | 75% ↑ | 75% ✓ | 88% | 0% |
| 48 | 25% ↓ | 100% ✓ | 64% | 0% |
| 50 (Boss) | 25% ↓ | 100% ✓ | 100% | 0% |
| 55 (Boss) | 75% ↑ | 75% ✓ | 95% | 0% |
| 60 (Boss) | 100% ↑ | 100% ✓ | 92% | 0% |
| 63 | 100% ↑ | 100% ✓ | 88% | 0% |
| 65 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 70 (Boss) | 100% ↑ | 100% ✓ | 92% | 0% |
| 75 (Boss) | 75% ↑ | 100% ✓ | 99% | 0% |
| 78 | 100% ↑ | 100% ✓ | 66% | 0% |
| 80 (Boss) | 75% ↑ | 100% ✓ | 85% | 0% |
| 85 (Boss) | 100% ↑ | 100% ✓ | 96% | 0% |
| 90 (Boss) | 25% ↓ | 100% ✓ | 82% | 0% |
| 93 | 25% ↓ | 75% ↓ | 85% | 0% |
| 95 (Boss) | 25% ↓ | 75% ✓ | 83% | 0% |
| 100 (Boss) | 50% ✓ | 75% ✓ | 100% | 0% |
| 105 (Boss) | 0% ↓ | 100% ✓ | 20% | 0% |
| 108 | 100% ↑ | 100% ✓ | 90% | 0% |
| 110 (Boss) | 100% ↑ | 100% ✓ | 92% | 0% |
| 115 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 120 (Boss) | 50% ✓ | 100% ✓ | 95% | 0% |
| 123 | 25% ↓ | 50% ↓ | 92% | 0% |
| 125 (Boss) | 50% ✓ | 100% ✓ | 93% | 0% |
| 130 (Boss) | 25% ↓ | 100% ✓ | 97% | 0% |
| 135 (Boss) | 25% ↓ | 75% ✓ | 99% | 0% |
| 138 | 75% ✓ | 100% ✓ | 96% | 0% |
| 140 (Boss) | 50% ✓ | 100% ✓ | 99% | 0% |
| 145 (Boss) | 0% ↓ | 50% ↓ | 85% | 0% |
| 150 (Boss) | 0% ↓ | 0% ↓ | – | 0% |
| 153 | 75% ✓ | 100% ✓ | 75% | 0% |
| 155 (Boss) | 25% ↓ | 50% ↓ | 82% | 0% |
| 160 (Boss) | 50% ✓ | 100% ✓ | 97% | 0% |

**Abweichungen von der Zielkurve: 33**

### Starthelden

Siegquote, wenn der Lauf mit diesem Helden begann (alle Level und Profile). Große Abstände heißen: ein Held ist zu stark oder zu schwach.

| Held | Läufe | Siegquote | Ø Schild übrig | Ø Dauer |
|---|---|---|---|---|
| brocken | 9 | 100% | 94% | 174 s |
| biker | 28 | 96% | 90% | 181 s |
| fuenkchen | 28 | 96% | 89% | 179 s |
| dusty | 28 | 89% | 84% | 188 s |
| rollo | 18 | 89% | 76% | 173 s |
| fritzi | 28 | 86% | 82% | 190 s |
| nerd | 9 | 78% | 67% | 167 s |
| iska | 18 | 72% | 55% | 163 s |
| lynx | 18 | 72% | 54% | 165 s |
| agent | 28 | 71% | 62% | 171 s |
| volta | 28 | 50% | 45% | 174 s |
| margot | 56 | 46% | 41% | 157 s |

### Dazugerufene Helden

Siegquote, wenn der Held im Kampf per Karte dazukam. Verstärkungs-Helden (Volta, Margot, Lynx) sollen hier besser abschneiden als beim Start.

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| biker | 13 | 100% | 93% |
| agent | 13 | 100% | 79% |
| nerd | 24 | 96% | 92% |
| lilli | 22 | 95% | 83% |
| fritzi | 45 | 93% | 84% |
| nova | 14 | 93% | 88% |
| fuenkchen | 13 | 92% | 88% |
| bello | 18 | 89% | 76% |
| pip | 12 | 83% | 82% |
| volta | 47 | 81% | 71% |
| jaspa | 19 | 79% | 72% |
| kalle | 47 | 79% | 71% |
| lynx | 39 | 77% | 67% |
| margot | 47 | 72% | 61% |
| brocken | 36 | 72% | 64% |
| dusty | 44 | 68% | 60% |
| rollo | 49 | 63% | 58% |
| iska | 59 | 63% | 57% |
