# Balance-Lauf 22./23.12.2026 – Kraftfelder ab Level 31, neue Schwierigkeit ab Level 11

Freigegeben vom Nutzer am 23.12.2026 anhand der Gesamttabelle. Gruppen: Nichtzahler = `sparsam`, Bezahler = `kaeufer`
(Prime-Karte mit +50 % Gold und Heldenkarten, kein gekaufter Champion), Highpayer = `zahlend`.

## Ziele (Siegquote erster Versuch, je Planet ±10 Punkte)

| Level | Nichtzahler | Bezahler | Highpayer |
|---|---|---|---|
| 11–20 | 95–100 % | 95–100 % | 95–100 % |
| 21–30 | langsam auf 85–90 % | etwas darüber | etwas darüber |
| 31–130 | 50 % (31–35 leichter) | um 75 % | um 90 % |
| 131–140 | 48 % sinkt auf 38 % | um 75 % | um 90 % |
| 141–160 | 35 % | um 75 % | um 90 % |

Auf jedem Level gilt Nichtzahler < Bezahler < Highpayer. Boss-Level dürfen mehrere Versuche brauchen.

## Kraftfeld

Mehr Gegnerleben allein trifft zuerst die Schwachen, denn der Vorsprung der Heldenstufen beträgt etwa das Vierfache an
Schaden. Deshalb tragen ab Level 31 alle Monster außer dem Boss ein sichtbares Kraftfeld:

- `GameData.FIELD_RATES[level]`: Anteil des Lebens, den ein Monster höchstens je Sekunde verliert
- `FIELD_BURST` 1,54: auf einmal höchstens das 1,54-Fache der Rate, danach lädt es mit der Rate je Sekunde nach
- `FIELD_HP` 0,4: dafür haben die Monster weniger Leben; `BOSS_TUNE` gilt jetzt für jedes Level ab 31 (absolut)
- gilt für alle Spieler gleich, der abgeprallte Schaden ist im Kampf zu sehen
- Labor: `--kraftfeld=ab,rate,stoß,leben`, `--bosstune=Level:Wert`, `--anfang=Faktor` (Level 11–30)

## Auswertung

5.685 Kämpfe gemeinsam ausgewertet (logistisches Modell: Level, Gruppe je Planet, Leben, Rate), statt einzelne Level
aus wenigen Würfen zu lesen. Gemessen wurde zuletzt auf GitHub (Zweig `labor-test`, 80 Kämpfe gleichzeitig).
Berechnete Quoten der Endwerte, je Planet:

| Level | Nichtzahler | Bezahler | Highpayer |
|---|---|---|---|
| 31–40 | 55 % | 82 % | 86 % |
| 41–50 | 50 % | 81 % | 89 % |
| 51–60 | 50 % | 80 % | 85 % |
| 61–70 | 50 % | 85 % | 94 % |
| 71–80 | 50 % | 77 % | 94 % |
| 81–90 | 50 % | 77 % | 89 % |
| 91–100 | 50 % | 75 % | 90 % |
| 101–110 | 50 % | 79 % | 98 % |
| 111–120 | 52 % | 67 % | 98 % |
| 121–130 | 52 % | 67 % | 99 % |
| 131–140 | 43 % | 61 % | 94 % |
| 141–150 | 35 % | 63 % | 98 % |
| 151–160 | 35 % | 57 % | 94 % |

## Kontrolle mit den eingebauten Werten

| Bereich | Gruppe | gewonnen | berechnet |
|---|---|---|---|
| 31–160 | Nichtzahler | 57 % (147/260) | 48 % |
| 31–160 | Bezahler mit Prime | 74 % (96/130) | 73 % |
| 31–160 | Nichtzahler mit vollem Rückenwind | 80 % (104/130) | – |
| 11–20 | Nichtzahler / Bezahler / Highpayer | 30/30, 10/10, 10/10 | fast 100 % |
| 21–25 | Nichtzahler / Bezahler / Highpayer | 38/40, 20/20, 20/20 | 95 % (Nichtzahler) |
| 26–30 | Nichtzahler / Bezahler / Highpayer | 32/40, 17/20, 19/20 | 89 % (Nichtzahler) |

Die 26 Level, die Nichtzahler dabei mit vollem Rückenwind verloren hatten, liefen danach noch einmal mit vollem Rückenwind:
94 von 128 Kämpfen gewonnen, jedes Level mindestens einmal. Am härtesten war Level 138 (3 von 10), dort ist
deshalb das Gegnerleben von 1,16 auf 0,88 gesenkt und das Kraftfeld von 0,217 auf 0,25 geöffnet worden. Nachgemessen:
Nichtzahler 4 von 6, mit vollem Rückenwind 8 von 8, Bezahler 6 von 6.


## Was ein gekaufter Champion bringt (Level 131–160, 390 Kämpfe)

Gemessen mit etwas härteren Werten als den Endwerten. Profil-Endung `+<held>`, z. B. `kaeufer+lilli`.

| | ohne Champion | 1 Champion | 2 Champions |
|---|---|---|---|
| Nichtzahler | 28 % (17/60) | 50 % (45/90) | – |
| Bezahler mit Prime | 52 % (31/60) | 67 % (60/90) | 71 % (64/90) |

Ein schwächeres Kraftfeld auf den letzten Planeten wurde geprüft und hat den Bezahlern nicht geholfen.


## Nachtrag 27.12.2026: „Neu mischen“ ändert die Schwierigkeit nicht messbar

1.482 Kämpfe im Abenteuer (26 Level von 31 bis 160, Lauf `m2`), jeweils dieselben Startbedingungen ohne, mit einmal und mit
dreimal Mischen. Der Autopilot mischt, wenn keine gute Karte dabei ist. Alle Werte ± 6 bis 7 Punkte.

| Gruppe | ohne | 1× (frei) | 3× (frei + 2 Videos) | Ziel |
|---|---|---|---|---|
| Nichtzahler | 50 % | 51 % | 49 % | um 50 % |
| Bezahler mit Prime | 71 % | 69 % | 77 % | um 75 % |

Deshalb bleiben die Werte im Abenteuer unverändert.
