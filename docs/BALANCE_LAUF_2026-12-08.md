# Balance-Lauf 08.12.2026: alle Boss-Level, Bosse 130–155 nachgestimmt

Lauf mit `scripts/balance-lab.py` auf dem Stand von Version 0.10.61 (17 Helden, Monster je Welt, Boss-Namen). Zuerst alle
32 Boss-Level und 16 Level dazwischen mit vier Kämpfen je Profil, dann die auffälligen Stellen mit zwölf, zuletzt die Bosse
130–155 mit neuen Werten und 24 Kämpfen je Profil. Zusammen rund 1.720 Kämpfe.

**Entscheidungen (Ramon, 08.12.):** Bosse 130–155: „Spieler gewinnen zu oft“ → schwerer. Endboss 160 bleibt, „das ist der
finale Boss“. Bosse 45, 50 und 60 bleiben; 4 oder 5 Siege von 12 wären auch recht, „dann haben sie Anreize“.

**Befund (Claude):**
- Im Ganzen liegt das Spiel auf der Zielkurve. Bis Level 30 gewinnen alle Profile jeden Kampf. Danach gewinnt „durchschnitt“
  54 % der Boss-Level (Ziel 35–55 %) und 73 % der normalen Level (Ziel 55–75 %), „zahlend“ 93 % und 92 %.
- Die Bosse 130–155 waren zu leicht: „durchschnitt“ gewann mit zwölf Kämpfen je Level 75–100 %.
- Ein wenig mehr Gegnerleben ändert dort wenig. Die Verteidigung hält entweder fast ohne Schaden (Sieger behalten im Schnitt
  80–90 % Schild) oder sie bricht ganz ein; den Ausschlag gibt die ausgeloste Aufstellung. Nötig waren +25 % bis +110 %.
- Neue Werte in `GameData.BOSS_TUNE`: 130 ×1,4 · 135 ×1,25 · 140 ×2,1 · 145 ×1,75 · 150 ×1,35 (vorher ×0,65) · 155 ×1,8.
  Damit liegt „durchschnitt“ in allen sechs Leveln im Ziel.
- „zahlend“ liegt in fünf der sechs Level im Ziel (71–88 %), in Level 155 mit 67 % einen Sieg darunter (16 von 24).
  Der Abstand der beiden Profile schrumpft am Ende: Ab Level 149 haben beide die höchste Heldenstufe 60
  (`balance_profiles.gd`, `MetaData.HERO_MAX_LEVEL`), „zahlend“ schon ab Level 139. Dem zahlenden Profil bleiben dann nur die
  gekauften Helden und die vierte Karte als Vorteil. In Level 150 und 155 lassen sich beide Ziele mit dem Gegnerleben allein
  nur knapp zugleich treffen (150: ×1,45 und ×1,55 ergaben für „zahlend“ 67 % und 54 %, erst ×1,35 71 %).
  Entschieden (Ramon, 08.12.): „Das passt so. Der zahlende Spieler soll nur schneller auf die Stufe kommen.“ Am Ende
  bekommt das zahlende Profil also keinen zusätzlichen Vorteil; das Ziel von 70 % gilt dort nicht streng.
- Derselbe Kampf mit demselben Startwert geht immer gleich aus (geprüft). Die Schwankung kommt allein aus dem, was der
  Startwert auslost. Mit zwölf Kämpfen je Level ist ein Sieg mehr oder weniger 8 Punkte; die erste Schätzung aus den
  Stufen traf nur zwei von sechs Leveln. Für Feinabstimmung künftig mindestens 24 Kämpfe je Level und Profil.
- Der Test nimmt als Starthelden den ersten von drei ausgelosten, ein Mensch wählt den besten der drei. Starts mit
  Verstärkungs-Helden (Margot 20 %, Volta 28 % in der ersten Nachmessung der Bosse 130–155) drücken die gemessene
  Quote; echte Spieler dürften etwas öfter gewinnen als das Labor.
- Nicht verändert: Endboss 160 (durchschnitt 50 %, zahlend 83 % bei zwölf Kämpfen), Bosse 45, 50, 60 (33 %, 50 %, 58 %).

## Bosse 130–155 mit den neuen Werten (24 Kämpfe je Level und Profil)

Siegquote beim ersten Versuch je Spielerprofil (✓ im Ziel, ↑ zu leicht, ↓ zu schwer, · ohne Vorgabe). Zielkurve und Profile:
`docs/KONZEPT.md` (Abschnitt 9), `game/tests/balance_profiles.gd`.

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 130 (Boss) | 46% ✓ | 88% ✓ | 92% | 0% |
| 135 (Boss) | 42% ✓ | 88% ✓ | 84% | 0% |
| 140 (Boss) | 50% ✓ | 75% ✓ | 86% | 0% |
| 145 (Boss) | 46% ✓ | 75% ✓ | 82% | 0% |
| 150 (Boss) | 50% ✓ | 71% ✓ | 76% | 0% |
| 155 (Boss) | 54% ✓ | 67% ↓ | 83% | 0% |

## Der Weg dorthin: Siege von zwölf Kämpfen, Profil „durchschnitt“, Startwerte 1–12

Faktor gegenüber dem Wert der Formel ohne Sonderwert (Level 150 hatte vorher ×0,65).

| Level | ×1,0 | ×1,15 | ×1,3 | ×1,5 | höher |
|---|---|---|---|---|---|
| 130 | 11 | 8 | 9 | 4 | ×1,4: 5 |
| 135 | 9 | 6 | 4 | 2 | ×1,2: 6 |
| 140 | 12 | 8 | 8 | 8 | ×1,8: 8 · ×2,1: 5 |
| 145 | 8 | 9 | 9 | – | ×1,6: 6 · ×1,9: 5 |
| 150 | 11 | – | – | 7 | ×0,65: 12 · ×0,75: 10 · ×0,85: 11 · ×1,9: 3 |
| 155 | 10 | 8 | 6 | 10 | ×1,7: 5 · ×2,0: 6 |

Erste Nachmessung mit 24 Kämpfen (130 ×1,4 · 135 ×1,1 · 140 ×1,8 · 145 ×1,45 · 150 ×1,55 · 155 ×1,55):

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 130 (Boss) | 46% ✓ | 88% ✓ | 92% | 0% |
| 135 (Boss) | 67% ↑ | 88% ✓ | 82% | 0% |
| 140 (Boss) | 75% ↑ | 83% ✓ | 87% | 0% |
| 145 (Boss) | 71% ↑ | 83% ✓ | 83% | 0% |
| 150 (Boss) | 42% ✓ | 54% ↓ | 73% | 0% |
| 155 (Boss) | 75% ↑ | 75% ✓ | 86% | 0% |

Zweite Nachmessung mit 24 Kämpfen (135 ×1,25 · 140 ×2,1 · 145 ×1,75 · 150 ×1,45 · 155 ×1,8); danach nur noch Level 150 auf ×1,35:

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 135 (Boss) | 42% ✓ | 88% ✓ | 84% | 0% |
| 140 (Boss) | 50% ✓ | 75% ✓ | 86% | 0% |
| 145 (Boss) | 46% ✓ | 75% ✓ | 82% | 0% |
| 150 (Boss) | 42% ✓ | 67% ↓ | 89% | 0% |
| 155 (Boss) | 54% ✓ | 67% ↓ | 83% | 0% |

## Nachmessung der auffälligen Stellen vor der Änderung (12 Kämpfe je Level und Profil)

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 45 (Boss) | 33% ↓ | 100% ✓ | 94% | 0% |
| 50 (Boss) | 50% ✓ | 83% ✓ | 95% | 0% |
| 60 (Boss) | 58% ↑ | 100% ✓ | 95% | 0% |
| 83 | 42% ↓ | 100% ✓ | 73% | 0% |
| 123 | 58% ✓ | 92% ✓ | 74% | 0% |
| 130 (Boss) | 92% ↑ | 100% ✓ | 97% | 0% |
| 135 (Boss) | 75% ↑ | 100% ✓ | 91% | 0% |
| 140 (Boss) | 100% ↑ | 100% ✓ | 90% | 0% |
| 150 (Boss) | 100% ↑ | 100% ✓ | 98% | 0% |
| 155 (Boss) | 83% ↑ | 100% ✓ | 93% | 0% |
| 160 (Boss) | 50% ✓ | 83% ✓ | 83% | 0% |

## Erste Runde: alle Boss-Level und 16 Level dazwischen (4 Kämpfe je Level und Profil)

Vier Kämpfe je Level: Ein Kampf mehr oder weniger sind 25 Punkte, einzelne Zeilen sagen wenig.

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 5 (Boss) | 100% ✓ | 100% ✓ | 100% | 6% |
| 10 (Boss) | 100% ✓ | 100% ✓ | 100% | 2% |
| 15 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 20 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 25 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 30 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 35 (Boss) | 50% ✓ | 100% ✓ | 89% | 0% |
| 40 (Boss) | 75% ↑ | 75% ✓ | 96% | 0% |
| 45 (Boss) | 25% ↓ | 100% ✓ | 99% | 0% |
| 50 (Boss) | 25% ↓ | 100% ✓ | 97% | 0% |
| 55 (Boss) | 75% ↑ | 100% ✓ | 92% | 0% |
| 60 (Boss) | 25% ↓ | 100% ✓ | 97% | 0% |
| 65 (Boss) | 50% ✓ | 75% ✓ | 85% | 0% |
| 70 (Boss) | 50% ✓ | 100% ✓ | 91% | 0% |
| 75 (Boss) | 50% ✓ | 100% ✓ | 100% | 0% |
| 80 (Boss) | 50% ✓ | 100% ✓ | 98% | 0% |
| 85 (Boss) | 50% ✓ | 100% ✓ | 99% | 0% |
| 90 (Boss) | 25% ↓ | 75% ✓ | 96% | 0% |
| 95 (Boss) | 75% ↑ | 75% ✓ | 93% | 0% |
| 100 (Boss) | 75% ↑ | 100% ✓ | 99% | 0% |
| 105 (Boss) | 25% ↓ | 100% ✓ | 98% | 0% |
| 110 (Boss) | 50% ✓ | 100% ✓ | 84% | 0% |
| 115 (Boss) | 25% ↓ | 100% ✓ | 96% | 0% |
| 120 (Boss) | 75% ↑ | 100% ✓ | 98% | 0% |
| 125 (Boss) | 25% ↓ | 75% ✓ | 79% | 0% |
| 130 (Boss) | 75% ↑ | 100% ✓ | 91% | 0% |
| 135 (Boss) | 75% ↑ | 100% ✓ | 99% | 0% |
| 140 (Boss) | 100% ↑ | 100% ✓ | 85% | 0% |
| 145 (Boss) | 50% ✓ | 100% ✓ | 81% | 0% |
| 150 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% |
| 155 (Boss) | 75% ↑ | 100% ✓ | 91% | 0% |
| 160 (Boss) | 25% ↓ | 50% ↓ | 70% | 0% |
| 3 | 100% ✓ | 100% ✓ | 100% | 6% |
| 13 | 100% ✓ | 100% ✓ | 100% | 0% |
| 23 | 100% ✓ | 100% ✓ | 100% | 0% |
| 33 | 100% ↑ | 100% ✓ | 85% | 0% |
| 43 | 50% ↓ | 100% ✓ | 78% | 0% |
| 53 | 100% ↑ | 100% ✓ | 71% | 0% |
| 63 | 75% ✓ | 100% ✓ | 79% | 0% |
| 73 | 100% ↑ | 100% ✓ | 61% | 0% |
| 83 | 25% ↓ | 100% ✓ | 45% | 0% |
| 93 | 75% ✓ | 100% ✓ | 72% | 0% |
| 103 | 50% ↓ | 75% ↓ | 70% | 0% |
| 113 | 100% ↑ | 100% ✓ | 75% | 0% |
| 123 | 25% ↓ | 75% ↓ | 83% | 0% |
| 133 | 75% ✓ | 50% ↓ | 89% | 0% |
| 143 | 75% ✓ | 100% ✓ | 72% | 0% |
| 153 | 100% ↑ | 100% ✓ | 67% | 0% |

Profil „anfaenger“, Level 3–30:

| Level | anfaenger | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|
| 3 | 100% ✓ | 100% | 6% |
| 5 (Boss) | 100% ✓ | 100% | 4% |
| 10 (Boss) | 100% ✓ | 100% | 5% |
| 13 | 100% ✓ | 100% | 9% |
| 15 (Boss) | 100% ✓ | 100% | 4% |
| 20 (Boss) | 100% ✓ | 97% | 4% |
| 23 | 100% ✓ | 100% | 2% |
| 25 (Boss) | 100% ✓ | 93% | 4% |
| 30 (Boss) | 100% ✓ | 86% | 0% |

## Starthelden

Siegquote, wenn der Lauf mit diesem Helden begann (alle Level und Profile). Große Abstände heißen: ein Held ist zu stark oder zu schwach.

| Held | Läufe | Siegquote | Ø Schild übrig | Ø Dauer |
|---|---|---|---|---|
| biker | 3 | 100% | 100% | 98 s |
| agent | 1 | 100% | 100% | 142 s |
| kalle | 3 | 100% | 100% | 148 s |
| brocken | 1 | 100% | 100% | 110 s |
| fuenkchen | 16 | 100% | 92% | 160 s |
| rollo | 17 | 100% | 90% | 175 s |
| dusty | 36 | 97% | 94% | 190 s |
| nerd | 29 | 97% | 94% | 204 s |
| fritzi | 29 | 97% | 93% | 202 s |
| nova | 47 | 91% | 79% | 197 s |
| iska | 32 | 88% | 64% | 171 s |
| volta | 51 | 69% | 54% | 172 s |
| lynx | 29 | 62% | 45% | 167 s |
| margot | 90 | 61% | 57% | 180 s |

## Dazugerufene Helden

Siegquote, wenn der Held im Kampf per Karte dazukam. Verstärkungs-Helden (Volta, Margot, Lynx) sollen hier besser abschneiden als beim Start.

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| biker | 26 | 100% | 92% |
| nova | 16 | 100% | 90% |
| fuenkchen | 20 | 100% | 90% |
| nerd | 24 | 96% | 93% |
| lilli | 24 | 96% | 79% |
| pip | 27 | 93% | 72% |
| lynx | 49 | 88% | 80% |
| fritzi | 60 | 87% | 77% |
| brocken | 86 | 85% | 77% |
| rollo | 72 | 85% | 79% |
| margot | 42 | 83% | 73% |
| jaspa | 29 | 83% | 70% |
| agent | 23 | 83% | 67% |
| volta | 51 | 82% | 74% |
| dusty | 56 | 70% | 60% |
| iska | 77 | 69% | 61% |
| kalle | 77 | 61% | 53% |
