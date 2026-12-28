# Multiplayer „4 Kommandanten“

Stand: Pilot (November 2026). Im Pilot sind die drei anderen Kommandanten **Computergegner**, die wie
echte Spieler auftreten (Name, Held, Pokale). Das kostet nichts und braucht keinen Server. Zum Release
sollen echte Spieler gegeneinander antreten, ohne Chat und ohne Emotes (Entscheidung 16.11.2026) (braucht einen Server, verursacht
laufende Kosten; vorher abstimmen).

## Ablauf

1. Hauptbildschirm → **SPIELEN** → Auswahl **Spielmodi** → Karte Multiplayer antippen → **SPIELEN** (5 Kampfzellen).
2. **Gegnersuche**: drei Kommandanten werden nacheinander gefunden („VS“), dann der erste Held.
3. **Kampf** (5:00 Minuten, festes Tempo für alle, kein Tempo-Knopf): Links oben die Live-Rangliste
   der vier Kommandanten mit besiegten Gegnern, rechts die Restzeit und der Hinweis auf den Boss.
   Wer fällt, wird in der Liste grau mit „RAUS · Zeit“. Pause ist möglich; „Aufgeben“ zählt wie
   das Fallen der Station.
4. **Ergebnis**: Platz 1–4 mit besiegten Gegnern, Zeit, Punkten und Pokalen, darunter die Belohnung.
5. **Rangliste**: Liga mit 30 Kommandanten, Siegertreppchen, Aufstiegszone, eigener Platz unten.

## Wellen

| Wert | | Code |
|---|---|---|
| Dauer | 300 s, 7 Wellen à ≈43 s (Karte nach jeder Welle) | `MpData.MATCH_TIME`, `WAVES` |
| Nachschub | Gegner kommen, sobald Platz auf der Bahn ist: 8 gleichzeitig in Welle 1, +2 je Welle. Wer schneller besiegt, bekommt schneller neue Gegner und kann Punkte sammeln. | `ALIVE_BASE`, `ALIVE_PER_WAVE`, `SPAWN_GAP` |
| Gegnerleben | Grundleben der Station × Abstimmung je Levelbereich × 1,22 je Welle (kurz und heftig) | `HP_WAVE`, `HP_TUNE` |
| Boss | schon in Welle 5, angepasst an die Station: schaffbar mit guter Aufstellung und etwas Kartenglück, aber nicht immer | `BOSS_WAVE`, `BOSS_HP`, `BOSS_TUNE` |
| Station | richtet sich nach dem Fortschritt im Abenteuer (höchstes freies Level) | `station_level()` |

## Wertung

- **10 Punkte je besiegtem Gegner** (Boss **100**) und **2 Punkte je Sekunde**, die die Station hält.
  Wer bis zum Schluss durchhält, bekommt die volle Zeit.
- Rangfolge nach Punkten, bei Gleichstand längere Zeit, dann mehr besiegte Gegner.
- **Feste Regel:** Wer früher fällt **und** weniger Gegner besiegt hat, steht immer hinter dem anderen,
  auch wenn ihn ein Boss nach Punkten nach vorn gebracht hätte. Damit ist sicher: **Wer zuerst fällt
  und am wenigsten besiegt hat, wird Letzter.** Wer früher fällt, aber mehr besiegt hat, kann trotzdem
  gewinnen (Punkte farmen lohnt sich), und wer die Mauer länger hält, sammelt Zeitpunkte.
- Geprüft in `game/tests/mp_fairness.gd` an 50.000 zufälligen Kämpfen (läuft in `scripts/test.sh`).

## Liga, Pokale, Belohnung

| Liga | ab Pokalen | Pokale Platz 1 / 2 / 3 / 4 |
|---|---|---|
| Bronze | 0 | +30 / +15 / +5 / −5 |
| Silber | 400 | +30 / +12 / 0 / −10 |
| Gold | 1.000 | +30 / +10 / −5 / −15 |
| Kristall, Sternen, Galaxie | 1.800 / 2.800 / 4.000 | +30 / +8 / −10 / −20 |

Nie unter 0 Pokale. Belohnung je Platz: Gold = Siegesgold eines Levels × 1,0 / 0,75 / 0,55 / 0,4,
Heldenkarten für die Helden im Kampf = Karten eines Siegs × 1,5 / 1,25 / 1,0 / 0,8 (mehr Erfahrung als
im Abenteuer), Pass-Punkte 30 / 20 / 15 / 10.

**Saison:** zwei Wochen. Wer gespielt hat, bekommt zum Saisonwechsel eine Truhe: golden bis Platz 5
(40 Edelsteine, 1.500 Gold, 12 Heldenkarten), sonst silbern (15 Edelsteine, 600 Gold, 5 Heldenkarten).

## Computergegner (Pilot)

Die Gegner sind aus echten Kämpfen des Spiels gemessen (`scripts/mp-lab.py` spielt Multiplayer-Kämpfe
mit den Spielerprofilen aus `game/tests/balance_profiles.gd`): besiegte Gegner je Sekunde und
Ausscheiden je Sekunde für jede Welle, Boss-Quote. Jeder Gegner bekommt eine Stärke um 1,0 (typischer
Spieler auf demselben Stand), die mit der Liga steigt (Bronze 0,96 … Galaxie 1,16) und um ±0,1 streut;
dazu schwankt jede Welle (Kartenglück). Stärke wirkt auf Tempo (Stärke^RATE_POW), Ausscheiden
(Stärke^−HAZARD_POW) und Boss (Stärke^BOSS_POW). Alles hängt nur vom Startwert ab (nachprüfbar).

**Seit Stufe C (03.12.2026)** richtet sich die Stärke außerdem nach der Kampfkraft des Spielers (Gegnersuche nach
Kampfkraft, `docs/WETTBEWERB.md`, Abschnitt 1): mittlerer Platz Anfänger 2,51, Durchschnitt 2,31, Zahlend 1,99
(vorher 3,25 / 2,33 / 1,58, Tabelle unten).

**Fairness-Prüfung** (`tests/mp_fairness.gd`): Jeder gemessene echte Lauf tritt 300-mal gegen neu
gewürfelte Computergegner an. Ziel: Ein typischer Spieler landet im Mittel auf Platz 2,2–2,8; ein
stärkerer schneidet besser, ein schwächerer schlechter ab.

## Abstimmung (Messung 02.11.2026, gemaltes Schlachtfeld, 6 Läufe je Feld)

| Station | Anfänger: hält durch / Boss / besiegt | Durchschnitt | Zahlend |
|---|---|---|---|
| 5 | 0 % / 67 % / 331 | 67 % / 67 % / 354 | 83 % / 100 % / 406 |
| 15 | 0 % / 0 % / 207 | 50 % / 83 % / 304 | 100 % / 100 % / 350 |
| 25 | 0 % / 0 % / 153 | 0 % / 33 % / 214 | 17 % / 83 % / 266 |
| 35 | 0 % / 0 % / 143 | 0 % / 67 % / 226 | 67 % / 83 % / 286 |
| 45 | 0 % / 0 % / 116 | 0 % / 67 % / 239 | 50 % / 67 % / 284 |

Ab Station 25 fällt ein typischer Spieler meist in den letzten beiden Wellen (≈4:15), den Boss schafft
er in jedem zweiten Kampf. Die Profile liegen klar getrennt: Aufwerten lohnt sich.

**Fairness** (`tests/mp_fairness.gd`, 300 Kämpfe je echtem Lauf, Bronze-Liga):

| Profil | Platz 1 | 2 | 3 | 4 | Mittel |
|---|---|---|---|---|---|
| Anfänger | 15 % | 6 % | 19 % | 60 % | 3,23 |
| Durchschnitt | 31 % | 22 % | 27 % | 19 % | 2,35 |
| Zahlend | 64 % | 17 % | 13 % | 6 % | 1,60 |

Rangregel: in 12.105 Fällen „zuerst gefallen und am wenigsten besiegt“ immer Letzter, keine verletzten Paare.

## Nächste Überarbeitung (Wunsch des Nutzers, 16.11.2026)

Mehrspieler und Ranglisten begeistern die Spieler am meisten („Wer ist der Beste?“), hier wird das Geld
ausgegeben. Deshalb wird das ganze Konzept als Nächstes überarbeitet, erst als Mockup und Konzept, dann gebaut:

- **Mehrspieler und Ranglisten** ansprechend und sauber machen, vor allem die Gegnersuche: faire Gegner nach
  Stärke, kurze Wartezeit, keine unfairen Paarungen
- **Überleben (endloses Level) mit eigener Rangliste:** Gezeigt wird, wer am längsten durchhält. Zu festen Zeitpunkten
  (3 min, 6 min …) zieht die Schwierigkeit an. Es muss immer Wege geben, sich zu verbessern und weiterzukommen, damit
  die Rangliste spannend bleibt.
- Leitlinie Balancing: Bis Level 30 spielen die Spieler ganz entspannt (erst binden), danach darf es anziehen.

### Eigene Ausdauer für den Mehrspieler: Kampfzellen (Idee des Nutzers, 02.12.2026 – gebaut am 02.12.2026)

Der Mehrspieler bekommt eine eigene Ausdauer-Währung, getrennt von der Energie des Abenteuers:

| | Wert |
|---|---|
| Kostenlose Aufladungen | 15 am Tag |
| Kosten je Mehrspieler-Kampf | 5 |
| Kostenlose Kämpfe | höchstens 3 am Tag |
| Mehr Kämpfe | Ausdauer nachkaufen (gegen Geld) |

Stand heute zum Vergleich: Ein Mehrspieler-Kampf kostet 5 der gemeinsamen Energie (höchstens 30, lädt alle 4 Minuten
einen Punkt nach, `MetaData.ENERGY_MAX`, `ENERGY_COST`, `ENERGY_REGEN`). Damit sind heute weit mehr als 3 Kämpfe am
Tag kostenlos möglich.

**Vorschlag von Claude (02.12.2026)** – Konzeptseite mit Mockup:
https://claude.ai/artifact/Ty9zFL7SUdZUJSW1GS22TM

**Entschieden vom Nutzer am 02.12.2026** (alle acht Punkte); so ist es gebaut. Die Werte stehen in `MetaData`
(`CELL_*`, `HERO_MODE_UNLOCK`, `MP_SEASON_CHEST`).

| Punkt | Entscheidung |
|---|---|
| E1 Name | Kampfzellen (mintgrüne Energiezelle mit Blitz) |
| E2 Bezahlweg | mit Edelsteinen, nicht direkt mit Euro |
| E3 Pakete | **entschieden 02.12.2026:** 5 Zellen = 40, 15 Zellen = 90, 50 Zellen = 270 Edelsteine (Kommentar des Nutzers: erster Vorschlag 25 / 60 / 180 um 50 % angehoben) |
| E4 Obergrenze | höchstens 10 gekaufte Kämpfe am Tag; Vorrat gekaufter Zellen höchstens 100 |
| E5 Pip | **bleibt bei 10** Mehrspieler-Kämpfen (Vorschlag 9 abgelehnt: „Pip soll etwas dauern, bis man ihn bekommt“); Nova bleibt |
| E6 Überleben | nach den 2 freien Läufen 5 Kampfzellen statt Energie (kommt mit Stufe B) |
| Nachtrag | **Am 02.12.2026 abends gesenkt: höchstens 10 kostenlose Kampfzellen am Tag** (2 freie Kämpfe statt 3, „sonst wird die Fightquote zu hoch“). `CELL_DAILY = 10`; die Kampfzelle aus der Tagesmission ist deshalb ausgeschaltet (`CELL_MISSION_CHANCE = 0`), die Mechanik bleibt im Code |
| E7 Belohnung | **Vorschlag abgelehnt („zu viele Kampfzellen“):** keine Zellen beim Aufstieg, keine in der Saisontruhe. Nur die Tagesmissionen können per Zufall eine bereitstellen, sonst gibt es Zellen nur geschenkt (täglich) oder gekauft. Gebaut: An der Hälfte der Tage trägt eine der drei Tagesmissionen 1 Kampfzelle (Anteil und Menge von Claude gewählt, `CELL_MISSION_CHANCE`, `CELL_MISSION_AMOUNT`); die Mission zeigt dann die Zelle an ihrem Belohnungsfeld |
| E8 Start | einmalig 30 Kampfzellen für vorhandene Spieler; Computergegner im Pilot kosten dasselbe |

Geschenkte Zellen kommen um Mitternacht (wie die Gratis-Pakete im Shop) und verfallen, gekaufte nicht. Die Energie
bleibt allein für das Abenteuer. Fahrplan danach: A Kampfzellen und Ligen mit Stufen, B Überleben, C Gegnersuche
nach Kampfkraft und Kontoname (alles ohne Server; C gebaut am 03.12.2026, siehe `docs/WETTBEWERB.md`, Abschnitte 1
und 3), D echte Spieler (Server, laufende Kosten, eigene Freigabe; Serverprogramm gebaut am 03.12.2026, `server/`,
`docs/WETTBEWERB.md` Abschnitt 5).

**So ist es gebaut (02.12.2026):**

- Regeln: `MetaData.CELL_*`; Stand im Spielstand unter `cells` (`date`, `free`, `stock`, `used`), Logik in
  `save_game.gd` (`cells()`, `use_cells()`, `cells_buy()`, `cells_block()` …). Mit einem neuen Tag (Datum des Geräts)
  gibt es die geschenkten Zellen neu, nicht genutzte verfallen. Verbraucht werden zuerst die geschenkten, dann der
  Vorrat. Aus dem Vorrat gehen höchstens 50 Zellen am Tag (10 Kämpfe), kaufen lässt sich bis 100 Zellen Vorrat;
  gewonnene Zellen dürfen darüber hinausgehen.
- Der Mehrspieler zieht Kampfzellen ab, das Abenteuer weiter Energie (`main.gd`, `_start`).
- Anzeige: In „Spielmodi“ und „Rangliste“ steht in der Kopfleiste statt der Energie die Kampfzelle mit
  „geschenkt+Vorrat“ (z. B. „15+30“), am Knopf die Kosten mit Zelle. Der Blitz gehört in den Mockups zum Bild und wird
  zur Laufzeit ersetzt (`MockScreen.use_cells_top`, `cells_on_button`). Antippen der Kopfleiste oder ein Start ohne
  Zellen öffnet das Fenster „Kampfzellen“ (`MainMenu._open_cells`): Stand, Regeln, drei Pakete, in der Testphase
  zusätzlich „kostenlos auffüllen“.
- Symbol: `game/ui/icons/cells.webp`, gerendert mit `tools/icons/kampfzelle.py` (mintgrüne Zelle, gelber Blitz).
- Spielstände von vor den Kampfzellen bekommen einmal 30 Zellen in den Vorrat und beim nächsten Öffnen des Menüs eine
  kurze Erklärung (`cells_notice`).
- Pip bleibt bei 10 Mehrspieler-Kämpfen (`HERO_MODE_UNLOCK`), mit 2 freien Kämpfen am Tag also frühestens am fünften Tag.
- Tagesmission mit Kampfzelle: `Save.missions()` lost sie mit dem Tag aus (`cell`), `Save.mission_cells()`,
  Anzeige in `board_missionen.gd`; Prüfbild `--menushot=bild.png,kampf,mission-zelle`.
- Prüfung: `godot --headless --path game -- --zellencheck` (`game/tests/cells_check.gd`, läuft in `scripts/test.sh`);
  Prüfbilder: `--menushot=bild.png,kampf,zellen[:leer|:hinweis]`.

Noch offen:

- E6 Überleben (5 Kampfzellen nach den 2 freien Läufen) kommt mit dem Überleben-Modus (Stufe B).
- Ligen mit Stufen (zweiter Teil von Stufe A) sind seit 02.12.2026 gebaut, siehe `docs/WETTBEWERB.md`, Abschnitt 2;
  dabei wird auch die Saisontruhe erstmals ausgelöst.
- Die Kopfleiste des Hauptbildschirms zeigt weiter nur die Energie; die Kampfzellen stehen in den
  Mehrspieler-Bildschirmen.
