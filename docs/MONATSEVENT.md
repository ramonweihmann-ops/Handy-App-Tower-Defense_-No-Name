# Monats-Events

Leitlinie des Nutzers (27.12.2026): Jeden Monat ein Event, niemals zweimal dasselbe, keine Minispiele, nur auf Basis der
vorhandenen Spielabläufe (Bahn, Weltraumschlacht). Eine Rangliste für alle, Neue müssen mithalten können, Langzeitspaß im
Blick behalten. Das wöchentliche Shop-Event ist etwas anderes (`docs/EVENT.md`).

## Zeitlauf (eingebaut am 28.12.2026, in Reserve)

**In Reserve bis zum Release:** Der Zeitlauf ist das erste Event und startet zusammen mit dem finalen Release bei Google
(Nutzer, 28.12.2026). Bis dahin sieht der Spieler nichts davon und kann nichts starten, weil `TimeRun.start` 0 ist.
Zum Release dort den Release-Tag eintragen (0 Uhr Weltzeit). Endet das Event dann in derselben Woche wie das Liga-Finale,
`TimeRun.DAYS` um ein bis zwei Wochen verlängern (die Prüfung meldet es). Danach den Text ins Update aufnehmen:
„Neu: Das erste Monats-Event! Im Zeitlauf jagst du auf fünf Strecken die schnellste Zeit. Alle Helden kämpfen auf derselben
Stufe, drei Versuche hast du jeden Tag.“

Freigegeben als Fenster 12 im Mockup https://claude.ai/artifact/L3r5UkaJTH8EmTaY3u7Hwq; die Hinweise zu Zeiten und
Strecken im Mockup https://claude.ai/artifact/4pFMDkpoLTTpGLzwGdrbFb (28.12.2026). Regeln in `game/scripts/time_run.gd`.

- Fünf Strecken: Eiswelt, Lava-Asteroid, Ozeanwelt, Kristallplanet, Schwarzes Loch, jeweils mit dem Boss des Planeten.
  Je zehn Wellen; die nächste startet, sobald die letzte besiegt ist. Kein Kraftfeld.
- Gewertet wird die Spielzeit des Kampfes (`battle.elapsed`): Tempo 2× oder 3× bringt keinen Vorteil.
- Ein Versuch ist eine Strecke. Je Strecke zählt die beste Zeit, die Summe aller fünf ist die Gesamtzeit. Eine offene
  Strecke zählt 10:00, darum steht man ab der ersten geschafften Strecke in der Rangliste.
- Drei Versuche am Tag für alle, nicht nachkaufbar, keine Energie. Wer in der Heldenauswahl zurückgeht, bekommt den Versuch
  wieder. Keine Werbung, „Neu mischen“ nur einmal frei.
- Für alle gleich: Helden auf Stufe 20 mit den dort möglichen Fähigkeiten, Booster Luftangriff und Medipack auf Stufe 4,
  feste Boni statt Basis und Talente (`TimeRun.BONUS`), drei Karten auch mit Prime, kein Rückenwind. Welche Helden man
  besitzt, bleibt wie im Abenteuer.
- Spielbar, sobald Level 10 gewonnen ist. Dauer vier Wochen.
- Rangliste gegen alle; bis zum Livegang 400 Computergegner, die nach und nach einsteigen und schneller werden. Bei gleicher
  Zeit steht oben, wer sie zuerst geschafft hat.
- Belohnung am Ende nach Bereich (`REWARDS`): beste 1, 5, 10, 25, 50 % und alle, die mitgemacht haben. Beste 5 % bekommen
  ein Abzeichen fürs Profil. Das Fenster kommt nach dem Ende von selbst, bis abgeholt ist (`TimeReward`).
- Gold je Kampf wie im Abenteuer auf dem Stand des Spielers, ohne Fortschritt im Abenteuer.

Fenster: `TimeRunBoard` (Rangliste und Wahl der Strecke), `TimeResult`, `TimeReward`; Zugang als Karte in „Spielmodi“, sobald ein Beginn eingetragen ist.
Speicherstand: `Save.run_state()`, Abzeichen `Save.event_badges()`.

Prüfung: `--zeitlaufcheck`. Bilder: `--menushot=bild.png,kampf,zeit:<was>` mit `kachel`, `start`, `strecken`, `neu`, `ende`,
`abzeichen`, `kampf`, `ergebnis:<Sekunden>:<0|1>`. Labor: `--autotest --zeitlauf=<1–5> [--zeitlauf-werte=Leben,Schaden] --seed=S
--profile=<name> --profil-level=N`.

### Messung (28.12.2026, 100 Kämpfe, automatischer Spieler)

| Strecke | Leben, Schaden | geschafft | mittlere Zeit Nichtzahler (Level 40) | Highpayer (Level 160) |
|---|---|---|---|---|
| Eiswelt | 3,9 / 11 | 18 von 20 | 4:23 | 5:04 |
| Lava-Asteroid | 6,5 / 85 | 19 von 20 | 4:46 | 5:07 |
| Ozeanwelt | 8,5 / 115 | 20 von 20 | 4:35 | 4:53 |
| Kristallplanet | 5,2 / 14 | 19 von 20 | 4:34 | 4:44 |
| Schwarzes Loch | 8 / 20 | 17 von 20 | 4:30 | 4:57 |

Zusammen 93 von 100. Ausbau und Käufe bringen keinen Vorteil; der Highpayer war sogar gut 20 Sekunden langsamer. Vermuteter
Grund: Ihm werden mehr verschiedene Helden angeboten, er verstärkt darum seltener denselben.

## Nächstes Event

Nach dem Ende zeigt die Karte „Das nächste Event kommt bald“. Ideen im Mockup, noch nicht freigegeben: Expedition Nebelgürtel
(20 Planeten), Boss-Ansturm, Endlose Arena, Doppelbahn, Gleiche Truppe.
