# Balance-Lauf 09.12.2026: alle Boss-Level mit Fähigkeitsstufen

Lauf mit `scripts/balance-lab.py` auf dem Stand nach dem Einbau der Fähigkeitsstufen (Commit 81c5c3f): Die
Balance-Profile verbessern jetzt auch die Fähigkeiten ihrer Helden – „anfaenger“ bleibt auf Stufe 1, „durchschnitt“
liegt eine Stufe hinter dem, was die Heldenstufe erlaubt, „zahlend“ genau daran (`game/tests/balance_profiles.gd`).
Alle 32 Boss-Level und die 16 Level dazwischen (3, 13 … 153), **acht Kämpfe je Level und Profil**, „anfaenger“ bis
Level 30, „durchschnitt“ und „zahlend“ ab Level 30. Zusammen 712 Kämpfe in acht Teilen, rund 2 ¾ Stunden Rechenzeit.
Gegnerwerte unverändert seit dem 08.12. (Bosse 130–155 schwerer, `GameData.BOSS_TUNE`).

**Befund (Claude):**
- Bis Level 30 gewinnen alle Profile jeden Kampf, auch „anfaenger“ (wie am 08.12.).
- Ab Level 33 gewinnt „durchschnitt“ 57 % der Boss-Level (Ziel 35–55 %, 08.12.: 54 %) und 76 % der normalen Level
  (Ziel 55–75 %, 08.12.: 73 %), „zahlend“ 85 % und 91 % (08.12.: 93 % und 92 %). Im Ganzen also weiter nah an der
  Zielkurve, „durchschnitt“ eine Spur leichter, „zahlend“ an den Bossen eine Spur schwerer.
- Die Mitte ist eher zu leicht: Bosse 35–125 gewinnt „durchschnitt“ zu 64 %; zu leicht (↑) sind 35, 40, 55, 60, 70, 80,
  85, 95, 110, 115, 120, 125 sowie die normalen Level 33, 53, 73, 113, 153. Die Fähigkeitsstufen machen die Helden des
  durchschnittlichen Profils stärker, das passt dazu.
- Das Ende ist eher zu schwer: Bosse 130–160 gewinnt „durchschnitt“ zu 39 %, „zahlend“ zu 69 %. Unter dem Ziel liegen
  130 (1 von 8) und 135 (2 von 8) für „durchschnitt“, 135, 140, 145 und 155 (je 5 von 8) für „zahlend“. Am 08.12. lagen
  130 und 135 mit 24 Kämpfen bei 46 % und 42 %. Mit acht Kämpfen ist ein Sieg 12,5 Punkte; der Abstand bei 130 ist aber
  größer als der Zufall gut erklärt. Vor einer Änderung dort lohnt eine Nachmessung mit 24 Kämpfen.
- Einzelne Ausreißer nach unten: Level 43 und Boss 45 (durchschnitt 38 % und 25 %; Entscheidung 08.12.: 45 bleibt,
  „dann haben sie Anreize“), Level 83 (50 %, am 08.12. 42 %), für „zahlend“ Boss 50 (62 %), Boss 90 und 95 (je 50 %) und
  Level 103 (62 %).
- Zum zahlenden Profil am Ende gilt die Entscheidung vom 08.12.: „Das passt so. Der zahlende Spieler soll nur schneller
  auf die Stufe kommen.“
- Starthelden: Margot (53 %), Volta (66 %) und Lynx (67 %) als erster Held drücken die Quote am stärksten, wie am 08.12.
  Als dazugerufene Helden liegen sie bei 74–83 %. Kalle schneidet in beiden Rollen am schwächsten ab (72 % / 62 %).
  Die Tabelle der Starthelden enthält auch die Kämpfe von „anfaenger“ bis Level 30, die alle gewonnen werden.

**Nachmessung mit 24 Kämpfen (09.12. abends, Entscheidung Ramon):**
- Das Ende ist doch im Ziel: Boss 130 und 135 gewinnt „durchschnitt“ wie am 08.12. zu 46 % und 42 %, 145 zu 46 %,
  155 zu 54 %. Die schlechten Werte aus acht Kämpfen waren Zufall der ersten acht Startwerte. Nur Boss 140 liegt mit
  62 % (15 von 24) einen Sieg über dem Ziel. „zahlend“ liegt bei 67–88 %, Boss 145 mit 67 % knapp darunter (gilt am
  Ende nicht streng, Entscheidung 08.12.).
- Die Mitte ist wirklich zu leicht: Boss 55 (88 %), 85 (83 %), 95 (70 %) und 120 (96 %) für „durchschnitt“, Ziel
  35–55 %. Hier lohnt es, die Bosse schwerer zu machen (`GameData.BOSS_TUNE`, heute 55/85/95 ohne Eintrag = ×1,0,
  120 ×0,85).
- In der Nachmessung der Mitte fehlt ein Kampf (191 statt 192): Während des Laufs war das Spiel einige Minuten wegen
  eines Fehlers in neuem Code nicht startbar.

**Entschieden und umgesetzt (09.12.2026):** Bosse 55, 85, 95 und 120 schwerer, erst in einer Kopie des Spiels gemessen
(`GAME_DIR`), dann nach Freigabe übernommen. 24 Kämpfe je Level und Profil:

| Boss | Faktor vorher | 1. Probe | Ergebnis 1. Probe (durchschnitt / zahlend) | übernommen | Ergebnis (durchschnitt / zahlend) |
|---|---|---|---|---|---|
| 55 | 1,0 | 1,6 | 33 % ↓ / 71 % | **1,45** | 46 % ✓ / 88 % ✓ |
| 85 | 1,0 | 1,5 | 42 % ✓ / 92 % ✓ | **1,5** | 42 % ✓ / 92 % ✓ |
| 95 | 1,0 | 1,3 | 33 % ↓ / 88 % | **1,2** | 42 % ✓ / 88 % ✓ |
| 120 | 0,85 | 1,5 | 21 % ↓ / 54 % ↓ | **1,25** | 46 % ✓ / 79 % ✓ |

Boss 140 (62 % bei „durchschnitt“) bleibt, die Abweichung liegt in der Streuung von 24 Kämpfen.

## Nachmessung: 24 Kämpfe je Level und Profil

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|---|
| 55 (Boss) | 88% ↑ | 100% ✓ | 93% | 0% |
| 85 (Boss) | 83% ↑ | 96% ✓ | 95% | 0% |
| 95 (Boss) | 70% ↑ | 75% ✓ | 95% | 0% |
| 120 (Boss) | 96% ↑ | 100% ✓ | 90% | 0% |
| 130 (Boss) | 46% ✓ | 88% ✓ | 93% | 0% |
| 135 (Boss) | 42% ✓ | 83% ✓ | 88% | 0% |
| 140 (Boss) | 62% ↑ | 71% ✓ | 88% | 0% |
| 145 (Boss) | 46% ✓ | 67% ↓ | 83% | 0% |
| 155 (Boss) | 54% ✓ | 71% ✓ | 87% | 0% |

## Alle Level, Profile „durchschnitt“ und „zahlend“ (8 Kämpfe je Level und Profil)

Siegquote beim ersten Versuch je Spielerprofil (✓ im Ziel, ↑ zu leicht, ↓ zu schwer). Zielkurve und Profile:
`docs/KONZEPT.md` (Abschnitt 9), `game/tests/balance_profiles.gd`. Spalte „08.12.“: durchschnitt / zahlend aus dem
Lauf vom 08.12., in Klammern die Zahl der Kämpfe je Profil (bei 130–155 schon mit den neuen Werten).

| Level | durchschnitt | zahlend | Ø Schild übrig (Sieg) | Ø Warten auf Munition | 08.12. |
|---|---|---|---|---|---|
| 33 | 100% ↑ | 100% ✓ | 88% | 0% | 100 / 100 % (4) |
| 35 (Boss) | 62% ↑ | 100% ✓ | 94% | 0% | 50 / 100 % (4) |
| 40 (Boss) | 62% ↑ | 88% ✓ | 96% | 0% | 75 / 75 % (4) |
| 43 | 38% ↓ | 100% ✓ | 74% | 0% | 50 / 100 % (4) |
| 45 (Boss) | 25% ↓ | 88% ✓ | 84% | 0% | 33 / 100 % (12) |
| 50 (Boss) | 38% ✓ | 62% ↓ | 94% | 0% | 50 / 83 % (12) |
| 53 | 100% ↑ | 100% ✓ | 82% | 0% | 100 / 100 % (4) |
| 55 (Boss) | 88% ↑ | 100% ✓ | 82% | 0% | 75 / 100 % (4) |
| 60 (Boss) | 62% ↑ | 100% ✓ | 94% | 0% | 58 / 100 % (12) |
| 63 | 62% ✓ | 100% ✓ | 75% | 0% | 75 / 100 % (4) |
| 65 (Boss) | 50% ✓ | 88% ✓ | 90% | 0% | 50 / 75 % (4) |
| 70 (Boss) | 75% ↑ | 100% ✓ | 95% | 0% | 50 / 100 % (4) |
| 73 | 88% ↑ | 88% ✓ | 73% | 0% | 100 / 100 % (4) |
| 75 (Boss) | 50% ✓ | 100% ✓ | 100% | 0% | 50 / 100 % (4) |
| 80 (Boss) | 62% ↑ | 100% ✓ | 98% | 0% | 50 / 100 % (4) |
| 83 | 50% ↓ | 88% ✓ | 85% | 0% | 42 / 100 % (12) |
| 85 (Boss) | 88% ↑ | 100% ✓ | 91% | 0% | 50 / 100 % (4) |
| 90 (Boss) | 50% ✓ | 50% ↓ | 92% | 0% | 25 / 75 % (4) |
| 93 | 75% ✓ | 88% ✓ | 73% | 0% | 75 / 100 % (4) |
| 95 (Boss) | 88% ↑ | 50% ↓ | 94% | 0% | 75 / 75 % (4) |
| 100 (Boss) | 50% ✓ | 100% ✓ | 92% | 0% | 75 / 100 % (4) |
| 103 | 75% ✓ | 62% ↓ | 57% | 0% | 50 / 75 % (4) |
| 105 (Boss) | 50% ✓ | 100% ✓ | 95% | 0% | 25 / 100 % (4) |
| 110 (Boss) | 75% ↑ | 100% ✓ | 93% | 0% | 50 / 100 % (4) |
| 113 | 100% ↑ | 100% ✓ | 76% | 0% | 100 / 100 % (4) |
| 115 (Boss) | 62% ↑ | 88% ✓ | 98% | 0% | 25 / 100 % (4) |
| 120 (Boss) | 100% ↑ | 100% ✓ | 97% | 0% | 75 / 100 % (4) |
| 123 | 62% ✓ | 100% ✓ | 78% | 0% | 58 / 92 % (12) |
| 125 (Boss) | 75% ↑ | 100% ✓ | 90% | 0% | 25 / 75 % (4) |
| 130 (Boss) | 12% ↓ | 75% ✓ | 99% | 0% | 46 / 88 % (24) |
| 133 | 62% ✓ | 75% ↓ | 82% | 0% | 75 / 50 % (4) |
| 135 (Boss) | 25% ↓ | 62% ↓ | 84% | 0% | 42 / 88 % (24) |
| 140 (Boss) | 50% ✓ | 62% ↓ | 89% | 0% | 50 / 75 % (24) |
| 143 | 75% ✓ | 88% ✓ | 71% | 0% | 75 / 100 % (4) |
| 145 (Boss) | 38% ✓ | 62% ↓ | 79% | 0% | 46 / 75 % (24) |
| 150 (Boss) | 62% ↑ | 75% ✓ | 89% | 0% | 50 / 71 % (24) |
| 153 | 100% ↑ | 100% ✓ | 79% | 0% | 100 / 100 % (4) |
| 155 (Boss) | 50% ✓ | 62% ↓ | 87% | 0% | 54 / 67 % (24) |
| 160 (Boss) | 38% ✓ | 88% ✓ | 95% | 0% | 50 / 83 % (12) |

Profil „anfaenger“, Level 3–30:

| Level | anfaenger | Ø Schild übrig (Sieg) | Ø Warten auf Munition |
|---|---|---|---|
| 3 | 100% ✓ | 100% | 5% |
| 5 (Boss) | 100% ✓ | 100% | 6% |
| 10 (Boss) | 100% ✓ | 97% | 6% |
| 13 | 100% ✓ | 100% | 8% |
| 15 (Boss) | 100% ✓ | 100% | 5% |
| 20 (Boss) | 100% ✓ | 99% | 3% |
| 23 | 100% ✓ | 100% | 1% |
| 25 (Boss) | 100% ✓ | 96% | 5% |
| 30 (Boss) | 100% ✓ | 93% | 0% |

## Starthelden

Siegquote, wenn der Lauf mit diesem Helden begann (alle Level und Profile).

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| nerd | 27 | 100% | 95% |
| fuenkchen | 26 | 100% | 94% |
| rollo | 44 | 98% | 92% |
| fritzi | 75 | 96% | 88% |
| dusty | 33 | 94% | 91% |
| brocken | 29 | 86% | 68% |
| pip | 27 | 85% | 82% |
| nova | 40 | 85% | 74% |
| agent | 27 | 82% | 69% |
| iska | 89 | 81% | 66% |
| kalle | 18 | 72% | 65% |
| lynx | 91 | 67% | 55% |
| volta | 68 | 66% | 56% |
| margot | 118 | 53% | 48% |

## Dazugerufene Helden

Siegquote, wenn der Held im Kampf per Karte dazukam. Verstärkungs-Helden (Volta, Margot, Lynx) sollen hier besser
abschneiden als beim Start.

| Held | Läufe | Siegquote | Ø Schild übrig |
|---|---|---|---|
| biker | 42 | 98% | 87% |
| fuenkchen | 42 | 98% | 90% |
| nerd | 38 | 95% | 90% |
| lilli | 40 | 92% | 84% |
| nova | 36 | 92% | 81% |
| brocken | 129 | 86% | 76% |
| fritzi | 115 | 84% | 75% |
| jaspa | 41 | 83% | 69% |
| lynx | 103 | 83% | 74% |
| pip | 33 | 82% | 70% |
| rollo | 120 | 82% | 74% |
| margot | 106 | 75% | 63% |
| agent | 36 | 75% | 61% |
| volta | 107 | 74% | 64% |
| dusty | 132 | 73% | 63% |
| iska | 129 | 68% | 60% |
| kalle | 158 | 62% | 55% |
