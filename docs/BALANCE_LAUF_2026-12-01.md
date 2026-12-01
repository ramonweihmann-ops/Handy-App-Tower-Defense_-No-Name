# Balance-Lauf 01.12.2026: Level 21–160 mit Premium-Helden

Lauf mit `scripts/balance-lab.py --levels 21,25,33,40,50,60,75,90,100,120,135,145,150,151,153,155,158,160 --seeds 6
--profiles durchschnitt,zahlend` auf dem Stand nach Version 0.10.54 (Lilli, Nerd, Biker, Fünkchen Premium, Bosse je
Welt, Schlangenhöhle). Monster je Welt waren dabei noch aus; sie ändern nur das Aussehen, nicht die Werte.

**Befund (Claude):**
- Ab Level 40 gewinnt das Profil „durchschnitt“ fast immer (83–100 %), auch in Boss-Leveln. Ziel laut Zielkurve:
  normale Level 55–75 %, Boss-Level 35–55 %. Die Abstimmung von November (docs/BALANCE.md, Stand 02.11.) ist damit
  überholt; vermutlich machen spätere Änderungen (z. B. zweiter Champion schon nach Welle 3 seit 0.10.48) das Spiel
  leichter. Ursache nicht einzeln gemessen.
- Die Schlangenhöhle (151–160) schließt ohne Bruch an; Level 158 und 160 sind die schwersten Stellen des Laufs.
- Premium-Helden als Start: Biker, Nerd, Lilli, Fünkchen gewinnen alle ihre Läufe mit 94–100 % Schild; die
  Gratis-Helden liegen bei 81–100 % Siegen (Kalle am schwächsten). Kleine Zahlen je Held (2–31 Läufe).

Stand 01.12.2026 18:53 · 216 Läufe · 6 je Level und Profil · Dauer 45 min

Siegquote beim ersten Versuch je Spielerprofil (✓ im Ziel, ↑ zu leicht, ↓ zu schwer, · ohne Vorgabe). Zielkurve und Profile: `docs/KONZEPT.md` (Abschnitt 9), `game/tests/balance_profiles.gd`.

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 21 | 100% ✓ | 100% ✓ | 100% | 0% |
| 25 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 33 | 67% ✓ | 100% ✓ | 84% | 0% |
| 40 (Boss) | 67% ↑ | 100% ✓ | 100% | 0% |
| 50 (Boss) | 83% ↑ | 100% ✓ | 99% | 0% |
| 60 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 75 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% |
| 90 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% |
| 100 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 120 (Boss) | 100% ↑ | 100% ✓ | 95% | 0% |
| 135 (Boss) | 83% ↑ | 100% ✓ | 92% | 0% |
| 145 (Boss) | 100% ↑ | 100% ✓ | 90% | 0% |
| 150 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 151 | 100% ↑ | 100% ✓ | 95% | 0% |
| 153 | 100% ↑ | 100% ✓ | 86% | 0% |
| 155 (Boss) | 100% ↑ | 100% ✓ | 92% | 0% |
| 158 | 50% ↓ | 100% ✓ | 81% | 0% |
| 160 (Boss) | 67% ↑ | 67% ↓ | 84% | 0% |

**Abweichungen von der Zielkurve: 16**

## Starthelden

Siegquote, wenn der Lauf mit diesem Helden begann (alle Level und Profile). Große Abstände heißen: ein Held ist zu stark oder zu schwach.

| Held | Läufe | Siegquote | Ø Schild übrig | Ø Dauer |
|---|---|---|---|---|
| fuenkchen | 2 | 100% | 100% | 122 s |
| biker | 13 | 100% | 100% | 183 s |
| iska | 15 | 100% | 98% | 191 s |
| brocken | 17 | 100% | 97% | 189 s |
| nerd | 13 | 100% | 97% | 204 s |
| lilli | 5 | 100% | 94% | 160 s |
| fritzi | 6 | 100% | 93% | 181 s |
| pip | 15 | 100% | 92% | 200 s |
| margot | 16 | 100% | 84% | 209 s |
| volta | 8 | 100% | 80% | 169 s |
| nova | 15 | 93% | 91% | 199 s |
| rollo | 22 | 91% | 90% | 204 s |
| lynx | 22 | 91% | 83% | 183 s |
| dusty | 16 | 88% | 83% | 189 s |
| kalle | 31 | 81% | 77% | 188 s |

## Dazugerufene Helden

Siegquote, wenn der Held im Kampf per Karte dazukam. Verstärkungs-Helden (Volta, Margot, Lynx) sollen hier besser abschneiden als beim Start.

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| fuenkchen | 14 | 100% | 100% |
| biker | 10 | 100% | 98% |
| fritzi | 34 | 100% | 96% |
| lynx | 34 | 100% | 93% |
| dusty | 35 | 100% | 93% |
| brocken | 45 | 98% | 89% |
| pip | 37 | 97% | 90% |
| rollo | 24 | 96% | 93% |
| lilli | 17 | 94% | 90% |
| nerd | 16 | 94% | 88% |
| margot | 38 | 89% | 85% |
| iska | 35 | 89% | 83% |
| volta | 33 | 88% | 85% |
| nova | 29 | 86% | 82% |
| kalle | 30 | 83% | 76% |
# Balance-Lauf 01.12.2026: Level 21–160 mit Premium-Helden

Lauf mit `scripts/balance-lab.py --levels 21,25,33,40,50,60,75,90,100,120,135,145,150,151,153,155,158,160 --seeds 6
--profiles durchschnitt,zahlend` auf dem Stand nach Version 0.10.54 (Lilli, Nerd, Biker, Fünkchen Premium, Bosse je
Welt, Schlangenhöhle). Monster je Welt waren dabei noch aus; sie ändern nur das Aussehen, nicht die Werte.

**Befund (Claude):**
- Ab Level 40 gewinnt das Profil „durchschnitt“ fast immer (83–100 %), auch in Boss-Leveln. Ziel laut Zielkurve:
  normale Level 55–75 %, Boss-Level 35–55 %. Die Abstimmung von November (docs/BALANCE.md, Stand 02.11.) ist damit
  überholt; vermutlich machen spätere Änderungen (z. B. zweiter Champion schon nach Welle 3 seit 0.10.48) das Spiel
  leichter. Ursache nicht einzeln gemessen.
- Die Schlangenhöhle (151–160) schließt ohne Bruch an; Level 158 und 160 sind die schwersten Stellen des Laufs.
- Premium-Helden als Start: Biker, Nerd, Lilli, Fünkchen gewinnen alle ihre Läufe mit 94–100 % Schild; die
  Gratis-Helden liegen bei 81–100 % Siegen (Kalle am schwächsten). Kleine Zahlen je Held (2–31 Läufe).

Stand 01.12.2026 18:53 · 216 Läufe · 6 je Level und Profil · Dauer 45 min

Siegquote beim ersten Versuch je Spielerprofil (✓ im Ziel, ↑ zu leicht, ↓ zu schwer, · ohne Vorgabe). Zielkurve und Profile: `docs/KONZEPT.md` (Abschnitt 9), `game/tests/balance_profiles.gd`.

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 21 | 100% ✓ | 100% ✓ | 100% | 0% |
| 25 (Boss) | 100% ✓ | 100% ✓ | 100% | 0% |
| 33 | 67% ✓ | 100% ✓ | 84% | 0% |
| 40 (Boss) | 67% ↑ | 100% ✓ | 100% | 0% |
| 50 (Boss) | 83% ↑ | 100% ✓ | 99% | 0% |
| 60 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 75 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% |
| 90 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% |
| 100 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 120 (Boss) | 100% ↑ | 100% ✓ | 95% | 0% |
| 135 (Boss) | 83% ↑ | 100% ✓ | 92% | 0% |
| 145 (Boss) | 100% ↑ | 100% ✓ | 90% | 0% |
| 150 (Boss) | 100% ↑ | 100% ✓ | 100% | 0% |
| 151 | 100% ↑ | 100% ✓ | 95% | 0% |
| 153 | 100% ↑ | 100% ✓ | 86% | 0% |
| 155 (Boss) | 100% ↑ | 100% ✓ | 92% | 0% |
| 158 | 50% ↓ | 100% ✓ | 81% | 0% |
| 160 (Boss) | 67% ↑ | 67% ↓ | 84% | 0% |

**Abweichungen von der Zielkurve: 16**

## Starthelden

Siegquote, wenn der Lauf mit diesem Helden begann (alle Level und Profile). Große Abstände heißen: ein Held ist zu stark oder zu schwach.

| Held | Läufe | Siegquote | Ø Schild übrig | Ø Dauer |
|---|---|---|---|---|
| fuenkchen | 2 | 100% | 100% | 122 s |
| biker | 13 | 100% | 100% | 183 s |
| iska | 15 | 100% | 98% | 191 s |
| brocken | 17 | 100% | 97% | 189 s |
| nerd | 13 | 100% | 97% | 204 s |
| lilli | 5 | 100% | 94% | 160 s |
| fritzi | 6 | 100% | 93% | 181 s |
| pip | 15 | 100% | 92% | 200 s |
| margot | 16 | 100% | 84% | 209 s |
| volta | 8 | 100% | 80% | 169 s |
| nova | 15 | 93% | 91% | 199 s |
| rollo | 22 | 91% | 90% | 204 s |
| lynx | 22 | 91% | 83% | 183 s |
| dusty | 16 | 88% | 83% | 189 s |
| kalle | 31 | 81% | 77% | 188 s |

## Dazugerufene Helden

Siegquote, wenn der Held im Kampf per Karte dazukam. Verstärkungs-Helden (Volta, Margot, Lynx) sollen hier besser abschneiden als beim Start.

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| fuenkchen | 14 | 100% | 100% |
| biker | 10 | 100% | 98% |
| fritzi | 34 | 100% | 96% |
| lynx | 34 | 100% | 93% |
| dusty | 35 | 100% | 93% |
| brocken | 45 | 98% | 89% |
| pip | 37 | 97% | 90% |
| rollo | 24 | 96% | 93% |
| lilli | 17 | 94% | 90% |
| nerd | 16 | 94% | 88% |
| margot | 38 | 89% | 85% |
| iska | 35 | 89% | 83% |
| volta | 33 | 88% | 85% |
| nova | 29 | 86% | 82% |
| kalle | 30 | 83% | 76% |


## Nachtrag: etwas schwerer ab Level 36 (01.12.2026)

Wunsch des Nutzers: „es soll ruhig etwas schwerer werden“. Neuer Regler `GameData.HARDEN`: Gegnerleben im Abenteuer
steigt von Level 36 bis 45 auf das HARDEN-fache (Multiplayer unverändert). Labor mit `--haerter=x`, Profil
„durchschnitt“, je 6 Kämpfe auf 13 Leveln zwischen 40 und 150 (Monster je Welt schon an):

| HARDEN | Siegquote im Schnitt | Abweichungen von der Zielkurve |
|---|---|---|
| 1,0 (bisher) | etwa 95 % | 16 (fast alles zu leicht) |
| 1,5 (gewählt) | etwa 74 % | 12 |
| 2,0 | etwa 46 % | 9 (Ziel fast erreicht, aber deutlich schwerer) |

Gewählt: 1,5, also „etwas schwerer“. Die volle Zielkurve (normale Level 55–75 %, Boss-Level 35–55 %) läge bei
etwa 2,0. Einzelne Level schwanken bei 6 Kämpfen stark (ein Kampf mehr oder weniger sind 17 %).

### HARDEN 1,5

| Level | durchschnitt | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|
| 40 (Boss) | 33% ↓ | 99% | 0% |
| 43 | 100% ↑ | 85% | 0% |
| 50 (Boss) | 33% ↓ | 90% | 0% |
| 60 (Boss) | 100% ↑ | 91% | 0% |
| 66 | 83% ↑ | 83% | 0% |
| 75 (Boss) | 83% ↑ | 98% | 0% |
| 88 | 50% ↓ | 79% | 0% |
| 100 (Boss) | 67% ↑ | 85% | 0% |
| 112 | 100% ↑ | 72% | 0% |
| 120 (Boss) | 83% ↑ | 95% | 0% |
| 135 (Boss) | 50% ✓ | 75% | 0% |
| 143 | 83% ↑ | 81% | 0% |
| 150 (Boss) | 100% ↑ | 96% | 0% |


### HARDEN 2,0

| Level | durchschnitt | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|
| 40 (Boss) | 33% ↓ | 87% | 0% |
| 43 | 33% ↓ | 87% | 0% |
| 50 (Boss) | 17% ↓ | 100% | 0% |
| 60 (Boss) | 50% ✓ | 100% | 0% |
| 66 | 83% ↑ | 77% | 0% |
| 75 (Boss) | 17% ↓ | 95% | 0% |
| 88 | 33% ↓ | 76% | 0% |
| 100 (Boss) | 67% ↑ | 97% | 0% |
| 112 | 67% ✓ | 63% | 0% |
| 120 (Boss) | 67% ↑ | 87% | 0% |
| 135 (Boss) | 17% ↓ | 98% | 0% |
| 143 | 67% ✓ | 92% | 0% |
| 150 (Boss) | 50% ✓ | 99% | 0% |

