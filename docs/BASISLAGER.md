# Basislager: 30 Gebäude (Vorschlag zur Prüfung)

Stand 02.11.2026. Vorlage: `Vorlage_Raw/Raumbasis_30` (Gestaltung freigegeben). Werte mit `scripts/economy-sim.py`
geprüft (Abschnitt „Wirtschafts-Simulation“); die Kampf-Boni prüft noch das Balance-Labor.

## Grundregeln

- **Gebäude 01–12 gehören zu den Champions** (12 Champions, Stand 03.11.2026): 01–05 hat jeder von
  Anfang an, 06–12 kommen mit dem 6. bis 12. freigeschalteten Champion dazu.
- **Gebäude 13–30 baut man:** Jedes wird ab einem bestimmten Abenteuer-Level baubar und kostet
  dann Gold, etwa alle zwei Level ein neues (Level 13 bis 47). Die Tabelle unten nennt für 09–12 noch
  Level und Gold aus dem ersten Entwurf; die gelten jetzt nicht mehr, sie kommen mit dem 9.–12. Champion.
- **Ausbau:** Jedes Gebäude hat Stufe 1–10. Ausbauen kostet Gold, ab Stufe 6 zusätzlich Sterne.
- **Zwei Arten:** *Erzeuger* sammeln mit der Zeit etwas, das man abholt (Lager läuft voll und stoppt).
  *Verstärker* wirken dauerhaft im Kampf (kleine Prozentwerte, wachsen mit der Stufe).
- Die Basis wächst nach oben: Neue Reihen erscheinen über den alten, nichts wird verschoben.
  Gesperrte Plätze zeigen eine Baustelle mit Schloss und dem Level, ab dem gebaut werden kann.

## Die 30 Gebäude

| Nr. | Gebäude | frei ab | Art | Wirkung (Stufe 1 → Stufe 10) |
|---|---|---|---|---|
| 01 | Kommandozentrale | Start | Erzeuger | Gold 40 → 400 pro Stunde; Stufe der Zentrale begrenzt alle anderen Stufen |
| 02 | Sanitätsstation | Start | Verstärker | Schild heilt nach jeder Welle 1 % → 3 % |
| 03 | Werkstatt | Start | Erzeuger | Heldenkarten 0,5 → 5 pro Stunde (wie die heutigen Quartiere) |
| 04 | Hologrammakademie | Start | Verstärker | Chance auf eine Zusatzkarte nach jeder Welle +0,75 % → +3,75 % (bis 21.12.2026 „Erfahrung im Kampf“, wirkungslos) |
| 05 | Reaktorturm | Start | Erzeuger | Energie: 1 Punkt alle 3 Std. → alle 1 Std. |
| 06 | Kommunikationsstation | 6. Champion | Verstärker | Pass-Punkte je Sieg +2 → +10 |
| 07 | Gewächshaus | 7. Champion | Erzeuger | Gold 60 → 600 pro Stunde |
| 08 | Roboterlabor | 8. Champion | Verstärker | Plasma lädt +1 % → +5 % schneller |
| 09 | Sternwarte | Level 5 · 1.000 Gold | Verstärker | Krit-Chance +0,5 % → +2,5 % |
| 10 | Schiffswerft | Level 7 · 1.400 Gold | Verstärker | Booster laden 2 % → 8 % schneller |
| 11 | Schildgenerator | Level 9 · 1.800 Gold | Verstärker | Schild +1 % → +5 % |
| 12 | Trainingshalle | Level 11 · 2.200 Gold | Verstärker | Schaden aller Helden +0,5 % → +3 % |
| 13 | Kristallforschung | Level 13 · 2.600 Gold | Erzeuger | Edelsteine 2 → 10 pro Tag |
| 14 | Panzerwerkstatt | Level 15 · 3.000 Gold | Verstärker | Schaden gegen starke Gegner und Bosse +1 % → +5 % |
| 15 | Drohnenhangar | Level 17 · 3.400 Gold | Verstärker | Start-Plasma +1 → +5 |
| 16 | Alchemielabor | Level 19 · 3.800 Gold | Erzeuger | Talent-Sterne: 1 alle 24 Std. → alle 8 Std. |
| 17 | Energiespeicher | Level 21 · 4.200 Gold | Verstärker | Energie-Maximum +2 → +10 |
| 18 | Navigationszentrale | Level 23 · 4.600 Gold | Verstärker | Gold aus Kämpfen +3 % → +15 % |
| 19 | Eisforschung | Level 25 · 5.000 Gold | Verstärker | Frost (Kalle) verlangsamt 3 % → 12 % stärker |
| 20 | Feuerforschung | Level 27 · 5.400 Gold | Verstärker | Brand (Fritzi) 3 % → 12 % stärker |
| 21 | Waffenwerkstatt | Level 29 · 5.800 Gold | Verstärker | Schaden aller Helden +0,5 % → +3 % |
| 22 | Bibliotheksarchiv | Level 31 · 6.200 Gold | Verstärker | Heldenkarten aus Kämpfen +5 % → +25 % |
| 23 | Biolabor | Level 33 · 6.600 Gold | Verstärker | Medipack-Booster heilt 3 % → 12 % mehr |
| 24 | Teleportstation | Level 35 · 7.000 Gold | Verstärker | Plasma-Speicher +2 → +8 |
| 25 | Versorgungsdepot | Level 37 · 7.400 Gold | Erzeuger | Gold 100 → 1.000 pro Stunde |
| 26 | Veredelungsanlage | Level 39 · 7.800 Gold | Erzeuger | Heldenkarten 1 → 8 pro Stunde |
| 27 | Reparaturdock | Level 41 · 8.200 Gold | Verstärker | Schild-Reparatur (Karte) 3 % → 12 % stärker |
| 28 | Kommandantenresidenz | Level 43 · 8.600 Gold | Verstärker | Lager aller Erzeuger +10 % → +50 % |
| 29 | Satellitenkontrolle | Level 45 · 9.000 Gold | Verstärker | Luftschlag-Booster 3 % → 12 % stärker |
| 30 | Heldenmonument | Level 47 · 9.400 Gold | Verstärker | Schaden aller Helden +1 % → +5 % |

Kampfstärke aus allen Verstärkern zusammen bei voller Stufe: Schaden etwa +5,5 %, Schild +2,5 %,
Krit +1,25 % (am 03.11.2026 zweimal halbiert, siehe Balance-Labor unten). Grundsatz: Die Basis ist ein Bonus
für alle; sie ersetzt weder das Aufwerten der Helden noch das Sammeln der Karten, und Käufe lohnen sich
weiter.

## Entschieden (03.11.2026)

- Wirkungen wie in der Tabelle. Die früheren Quartiere je Held gehen in der **Werkstatt (03)** auf
  (ein alter Spielstand übernimmt die höchste Quartier-Stufe und die gesammelten Karten).
- Gebäude 09–12 kommen mit dem 9. bis 12. Champion (Level/Gold in der Tabelle gelten dafür nicht).
- Im Spiel: `scripts/base_data.gd` (Werte), `save_game.gd` (`base_*`), Wirkungen über
  `Save.battle_bonus()`. Ausbaukosten: Gold 150 × Stufe × (1 + 0,1 × Nummer), ab Stufe 6 dazu
  Sterne; kein Gebäude höher als die Kommandozentrale. Erzeuger speichern 8 Stunden Ertrag,
  Kristallforschung und Alchemielabor einen ganzen Tag (sonst passt dort auf den ersten Stufen nicht
  einmal eins hinein); die Kommandantenresidenz vergrößert alle Lager. Werte und Kosten werden noch mit der Wirtschafts-Simulation geprüft.

## Wirtschafts-Simulation (03.11.2026)

`python3 scripts/economy-sim.py` (Basislager) bzw. `--alt` (frühere Quartiere je Held), `--battles 4`
für Gelegenheitsspieler. Annahmen: Erzeuger laufen 16 Stunden am Tag (Lager 8 Std., 2–3× abgeholt),
Gold geht zuerst in Helden, Tech und Munition, der Rest ins Basislager (erst neue Gebäude, dann der
billigste Ausbau). Sterne für Stufe 6+ sind gezählt, aber nicht begrenzt.

| | 10 Kämpfe/Tag (7 Tage bis Level 50) | 4 Kämpfe/Tag (18 Tage) |
|---|---|---|
| Heldenstufe bei Level 50 (Ziel 20) | 21, wie ohne Basislager | 22, wie ohne Basislager |
| Gebäude bei Level 50 / Ø Stufe | 28 / 4,2 | 30 / 7,2 |
| Gold aus der Basis / aus Kämpfen | 59.000 / 192.000 | 230.000 / 196.000 |
| ins Basislager gesteckt | 149.000 Gold | 322.000 Gold |
| übriges Gold bei Level 50 | 6.400 (vorher 90.600) | 6.700 (vorher 89.200) |
| Sterne für die Ausbauten | 5 | 98 |

Ergebnis: Die Werte passen. Das Basislager verschiebt die Heldenkurve nicht (Karten kommen weiter
vor allem aus den Kämpfen; die Werkstatt verteilt ihre Karten auf alle Helden), und es nimmt den
bisherigen Goldüberschuss auf. Bei wenigen Kämpfen am Tag bringt die Basis mehr Gold als die Kämpfe;
das ist gewollt (wer selten spielt, holt auf) und fließt wieder in die Basis. Ab Stufe 6 bremsen die
Sterne den Ausbau (insgesamt 300 Sterne für alles auf Stufe 10); das ist das Langzeitziel.

## Balance-Labor (03.11.2026)

Profile mit „+basis“ (`game/tests/balance_profiles.gd`) bekommen das großzügige Basislager aus der
Simulation (alle baubaren Gebäude auf Stufe 3 + (Level − 1) / 12). Erster Lauf mit den alten Werten,
Boss-Level 25–50, 6 Läufe je Level und Profil, Ø Siegquote:

| | ohne Basis | mit Basis |
|---|---|---|
| Anfänger | 0 % | 0 % |
| Durchschnitt (Ziel 35–55 %) | 50 % | 72 % |
| Zahlend | 75 % | 94 % |

Die Basis ersetzte das Leveln nicht (Anfänger mit Basis gewinnt trotzdem nicht), hob aber den
Durchschnittsspieler um gut 20 Punkte über das Ziel, fast auf Höhe der Zahlenden ohne Basis. Darum
sind alle Kampfwerte halbiert, auch die Erfahrung im Kampf (sie bringt mehr Kartenwahlen); Komfort-Boni
wie Gold, Karten, Pass, Energie und Lager nicht.

Auch halbiert brachte die Basis noch etwa +25 Punkte (38 % → 63 %, 10 Läufe je Level, Level 25–50): zusammen
rund 7 % Kampfkraft, etwa eine Heldenstufe, und die späten Level stehen auf der Kippe. Darum noch einmal
halbiert (Schaden aus allen Gebäuden zusammen höchstens etwa +5,5 %). Ergebnis (Level 25, 30, 34, 40, 44, 50,
je 10 Läufe):

| | ohne Basis | mit Basis |
|---|---|---|
| Durchschnitt | 32 % | 28 % |
| Zahlend | 65 % | 78 % |

Die Basis hebt den Durchschnittsspieler nicht mehr messbar (Unterschied im Zufallsrauschen), Zahlende liegen
mit und ohne Basis klar vorn. Offen: Die Schwierigkeit ab Level 21 ist auch ohne Basis zu hoch (Durchschnitt
etwa 30 % statt 35–75 %) und wird neu abgestimmt.

## Grafik

Wie im abgenommenen Mockup „Basislager · Übersicht“: Hintergrund ist das ganze Bild mit allen 30
Gebäuden und Nummernschildern (`Vorlage_Raw/Raumbasis_30`, im Spiel `ui/base/basis_voll.webp`). Nicht
gebaute Plätze sind abgedunkelt und zeigen Schloss und Bedingung („ab Level 19“, „mit 7. Champion“) oder
den goldenen Knopf „BAUEN“; gebaute zeigen das Stufen-Schild und, wenn ihr Lager etwas bereit hat, eine
Blase mit dem Symbol (`scripts/ui/screens/base_map.gd`). Die Lage der Plätze kommt weiter aus
`ui/base/layout.json` (`tools/base_cutout.py`); die freigestellten Einzelbilder braucht das Spiel nicht mehr. Antippen öffnet das
Gebäudefenster nach den abgenommenen Mockups „Basislager · Gebäude“ und „Basislager · Bauplatz“
(`scripts/ui/screens/building_window.gd`, Export `tools/mock2game/cfg/gebaeude.json` und `bauplatz.json`):
Name, Art und Stufe, Bild (noch nicht gebaut: grau mit Schloss), Wertezeile jetzt → nächste Stufe,
bei Erzeugern das Lager mit Balken und „Abholen“, bei Bauplätzen der Hinweis (grün: baubar, rot: was
noch fehlt), Beschreibung und der große Knopf „Ausbauen“ bzw. „Bauen“ mit Preis. Geht der Ausbau wegen
der Kommandozentrale nicht, steht der Grund über dem Knopf. Champion-Gebäude (06–12) führen zu den Helden.
