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

## Volles Labor mit dem neuen Stand

(folgt)

## Offen

- Boss-Level 35, 90 und 145 bleiben unter dem Stand vor Paket 2. Weniger Leben hilft dort kaum; die Niederlagen kommen
  vom Schaden an der Mauer (Boss-Ansturm, Donnerladung, Welt 29 mit Teilung + Phase + Köder + Schild).
  Nächster Schritt: diese drei Bosse einzeln nachstimmen.
