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

Die Zahlen der Messungen oben sind noch ohne diese Wirkung. Der Vergleichslauf steht im Nachtrag vom 22.12.

## Nachtrag 22.12.: Gesamtlauf 31–160 je Planet

900 Kämpfe für 31–90, 111–130 und 141–160 (Commit `8aac261`), dazu die Werte für 91–110 und 131–140 von oben (Level 134 und
135 mit den endgültigen Werten, Durchlauf 1–3). Je Level 3 Durchläufe pro Gruppe, noch ohne die reparierte Lernfreude.
Angaben: Siegquote erster Versuch · Ø Dauer aller Kämpfe · Ø Dauer der Siege.

| Planet | Nichtzahler | Bezahler | Highpayer |
|---|---|---|---|
| Lava-Asteroid (31–40) | 90 % · 2:56 · 2:56 | 87 % · 2:59 · 3:00 | 97 % · 2:53 · 2:52 |
| Nebelportal (41–50) | 63 % · 2:32 · 2:58 | 63 % · 2:35 · 3:01 | 97 % · 2:54 · 2:55 |
| Dschungelmond (51–60) | 87 % · 2:54 · 3:02 | 90 % · 2:55 · 3:06 | 93 % · 2:50 · 2:56 |
| Ozeanwelt (61–70) | 90 % · 2:57 · 3:01 | 93 % · 2:59 · 3:01 | 100 % · 2:52 · 2:52 |
| Kristallplanet (71–80) | 80 % · 3:02 · 3:05 | 93 % · 3:08 · 3:09 | 97 % · 2:58 · 2:56 |
| Sturmriese (81–90) | 73 % · 2:47 · 3:04 | 83 % · 2:55 · 3:01 | 100 % · 2:55 · 2:55 |
| Schrottwelt (91–100) | **27 %** · 2:18 · 3:09 | 63 % · 2:53 · 3:07 | 77 % · 2:54 · 3:01 |
| Wolkenstadt (101–110) | 47 % · 2:25 · 2:58 | 87 % · 2:55 · 3:00 | 87 % · 2:51 · 2:53 |
| Sporenwelt (111–120) | 83 % · 2:52 · 3:05 | 90 % · 2:58 · 3:02 | 100 % · 2:49 · 2:49 |
| Geistermond (121–130) | **23 %** · 2:14 · 2:59 | 73 % · 2:55 · 3:04 | 83 % · 2:53 · 2:56 |
| Tempelplanet (131–140) | **27 %** · 2:00 · 3:00 | 93 % · 2:58 · 3:01 | 100 % · 2:57 · 2:57 |
| Schwarzes Loch (141–150) | **23 %** · 2:06 · 3:21 | 53 % · 2:39 · 3:11 | **67 %** · 2:43 · 2:59 |
| Schlangenhöhle (151–160) | 63 % · 2:34 · 3:10 | 83 % · 2:58 · 3:07 | 90 % · 3:03 · 3:05 |
| **alle 130 Level** | 60 % · 2:35 · 3:03 | 81 % · 2:54 · 3:04 | 91 % · 2:53 · 2:56 |
| normale Level | 65 % | 85 % (Quote 55–75 %) | 92 % (Quote 85–100 %) |
| Boss-Level | 40 % | 67 % (Quote 35–55 %) | 87 % (Quote 70–100 %) |

Bezahler liegen über ihrer Quote, das Spiel ist für sie im Schnitt also eher zu leicht.

**0 von 3 Siegen beim ersten Versuch:**

- Nichtzahler: 93, 94, 97, 99, 104, 122–125, 128, 129, 131, 133–135, 138, 139, 144, 146–150, 153, 154
- Bezahler: 94, 143, 149
- Highpayer: keins

**Nichtzahler mit vollem Rückenwind (−40 %)** an den 14 neu gefundenen Stellen, je 3 Durchläufe:

| Level | 122 | 123 | 124 | 125 | 128 | 129 | 144 | 146 | 147 | 148 | 149 | 150 | 153 | 154 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Siege | 1 | 2 | 1 | 1 | 3 | 2 | 2 | 1 | **0** | **0** | **0** | **0** | 1 | **0** |

**Sperren sind damit 147–150 (Welt 30, Schlund des Schwarzen Lochs) und 154 (Welt 31, Schlangennest).** Dort gab es auch
mit der stärksten Hilfe keinen Sieg in drei Versuchen. In Welt 30 fallen auch Highpayer ab (147, 148, 150: 1 von 3).

### Vergleich Lernfreude

20 Level (34, 40, 47, 50, 56, 60, 64, 70, 77, 80, 86, 90, 114, 120, 127, 130, 144, 150, 157, 160), dieselben Startwerte,
Commit `4fb47e0`:

| Gruppe | vorher | mit Lernfreude |
|---|---|---|
| Nichtzahler | 67 % (40/60) | 72 % (43/60) |
| Bezahler | 82 % (49/60) | 87 % (52/60) |
| Highpayer | 90 % (54/60) | 93 % (56/60) |

18 Kämpfe gingen besser aus, 10 schlechter. Der Unterschied ist klein und liegt noch im Rahmen des Zufalls; er zeigt aber
bei allen drei Gruppen in dieselbe Richtung. Die Balance kippt dadurch nicht.

### Ursachensuche

Nichtzahler ohne Rückenwind, mit reparierter Lernfreude, jeweils eine Monster-Eigenschaft abgeschaltet (`--ohne=…`), je
3 Durchläufe. Angaben: Siege von 3 und Ø Dauer. Nur messen, am Spiel wurde nichts geändert.

| Level | unverändert | größte Wirkung | übrige Eigenschaften |
|---|---|---|---|
| 147 (Welt 30) | 0 · 1:32 | ohne Teilung **2** · 2:52 | Köder 1, Portal 0, Schild 0 |
| 149 (Welt 30) | 0 · 1:23 | ohne Köder **3** · 3:15 | Teilung 1, Portal 1, Schild 0 |
| 124 (Welt 25) | 0 · 2:19 | ohne Springer **2** · 2:59 | Explodierer 0, Schale 0 |
| 129 (Welt 26) | 0 · 2:25 | keine klare | Heiler 1, Wiederkehr 1, Schwarm 0, Beschützer 0 |
| 144 (Welt 29) | 2 · 3:35 | ohne Ansturm 3 · 3:42 | Schale 2, Schwamm 2, Heiler 2, Explodierer 1 |
| 153 (Welt 31) | 0 · 1:53 | keine klare | Schwarm 1, Schütze 1, Wiederkehr 1 |
| 154 (Welt 31) | 0 · 1:03 | keine | Schwarm 0, Schütze 0, Wiederkehr 0 |

- **Welt 30:** Der Köder (Sternenpanzer zieht das Feuer auf sich) und die Teilung der Schattenkugeln sind die Bremsen.
- **Welt 25:** Der Springer (Wasserspeier) überspringt zu viel Weg.
- **Level 153 und 154:** Keine einzelne Eigenschaft ist schuld, die Gegner sind dort insgesamt zu stark. Hier hilft nur
  weniger Leben über `BOSS_TUNE`.

Vorschlag (noch nicht umgesetzt, Entscheidung des Nutzers): Köder und Teilung in Welt 30 abschwächen, Springer in Welt 25
seltener springen lassen, 153 und 154 über `BOSS_TUNE` senken; danach 121–125 und 146–155 mit allen drei Gruppen neu messen.

## Offen

- Entscheidung des Nutzers: Welt 30, Welt 25 und Level 153/154 entschärfen (siehe Ursachensuche).
- Highpayer unter der Quote: Schrottwelt 77 % (Level 94 und 99) und Schwarzes Loch 67 %.
- Bezahler über der Quote (normale Level 85 % statt 55–75 %, Bosse 67 % statt 35–55 %).
