# Wettbewerb: Mehrspieler, Ligen, Ranglisten, Überleben – Gesamtkonzept (Entwurf 16.11.2026)

Grundlage für die Anpassungen des Nutzers. Danach folgen Mockups, erst dann der Einbau.
Bestehender Pilot (Computergegner, Wertung, Pokale, Saison): `docs/MULTIPLAYER.md`.

Leitgedanke des Nutzers: „Wer ist der Beste?“ begeistert die Spieler am meisten, hier wird das Geld ausgegeben.
Darum muss es ansprechend und fair sein, vor allem die Gegnersuche.

Offene Fragen an den Nutzer sind mit **❓** markiert.

---

## 1. Gegnersuche (Matchmaking)

Ziel: vier Kommandanten mit ähnlicher Stärke, kurze Wartezeit, keine unfairen Paarungen.

**Zwei Werte je Spieler:**
- **Pokale** (sichtbar): bestimmen die Liga, steigen und fallen nach jedem Kampf.
- **Kampfkraft** (verdeckt): Stand der Station und der Champions (Heldenstufen, Upgrades, Booster). So trifft ein
  Spieler mit starken Champions nicht auf Neulinge, nur weil er wenige Pokale hat.

**Suche in Stufen** (Werte zum Abstimmen):

| Wartezeit | Pokale höchstens entfernt | Kampfkraft höchstens entfernt |
|---|---|---|
| 0–5 s | ±100 | ±10 % |
| 5–10 s | ±250 | ±15 % |
| 10–15 s | ±500 | ±20 % |
| ab 15 s | freie Plätze füllen Computergegner mit passender Stärke | |

- **Höchstens 15 Sekunden Wartezeit** (Entscheidung 16.11.2026). Die Suche zeigt die gefundenen Kommandanten
  nacheinander (wie jetzt).
- Nicht zweimal hintereinander dieselben Gegner.
- **Computergegner** bekommen einen zufälligen Namen aus den Wortlisten und ein zufälliges Spielerbild mit passendem
  Rahmen. **Keine Kennzeichnung als Computergegner** (Entscheidung 16.11.2026).

**Fairness im Kampf:** Alle vier spielen dieselben Wellen mit demselben Startwert (gleiche Gegner zur gleichen
Zeit). Gegnerleben richtet sich nach der Kampfkraft der Gruppe, nicht nach der des Einzelnen.

**So ist es gebaut (Stufe C, 03.12.2026, noch ohne Server):**

- **Kampfkraft** (`Save.power`, Formel `MpData.power`): gerechnet in Heldenstufen, weil eine Heldenstufe +7 % Schaden
  bringt. Dazu zählen die mittlere Stufe der drei stärksten Champions der Aufstellung, Schaden und Volltreffer aus
  Technik, Talenten und Basislager voll, Feuertempo und Nachladen halb, Schild zu 30 %, Plasma-Ausbau und Booster
  anteilig. Ein neuer Spielstand hat 100, ein typischer Spieler (Profil „durchschnitt“) auf Station 25 etwa 380, auf
  Station 100 etwa 3.600 (`MpData.POWER_TYPICAL`). Im Spiel nicht zu sehen.
- Im Verhältnis zum typischen Spieler derselben Station liegt das Profil „zahlend“ überall bei 1,31–1,34 (passt zur
  Annahme des Mehrspieler-Labors, 1,3), „anfaenger“ bei 0,95 auf Station 5 und 0,54 auf Station 45.
- **Gegnersuche:** Die drei Kommandanten haben Pokale ±100 um die eigenen und eine Kampfkraft ±10 % um die eigene
  (erste Stufe der Tabelle oben; die weiteren Stufen braucht es erst mit echten Spielern). Nicht zweimal hintereinander
  dieselben Gegner (`mp.last_opp` im Spielstand). Namen wie bei echten Spielern: teils selbst gewählt
  (`MpData.NAMES`, halten sich an die Namensregeln), teils Zufallsnamen aus den Wortlisten.
- **Wie stark die Kampfkraft durchschlägt** (`MpData.POWER_PULL`, `POWER_PULL_WEAK`), gemessen mit den echten
  Läufen aus dem Labor (`game/tests/mp_power_lab.gd`), mittlerer Platz:

  | Einstellung | Anfänger | Durchschnitt | Zahlend |
  |---|---|---|---|
  | bisher (Gegner wie ein typischer Spieler) | 3,25 | 2,33 | 1,58 |
  | voll (gleich starke Gegner für alle) | 1,94 | 2,31 | 2,45 |
  | **gewählt: Schwächere 0,65, Stärkere 0,5** | **2,51** | **2,31** | **1,99** |

  Schwächere Spieler werden nicht mehr in 60 % der Kämpfe Letzter, sondern landen im Mittel auf Platz 2,5. Stärkere
  treffen auf stärkere Gegner, gewinnen aber weiter fast jeden zweiten Kampf (47 % Platz 1): Aufwerten lohnt sich.
  „Voll“ würde den Vorteil von Käufen im Mehrspieler ganz aufheben. **Vom Nutzer bestätigt am 03.12.2026.**
- Gegnerleben richtet sich weiter nach der eigenen Station; mit echten Spielern (Stufe D) nach der Gruppe.
- Prüfung: `--kkcheck` (`game/tests/power_check.gd`: jede Aufwertung hebt die Kampfkraft, Tabelle passt zur
  Formel, Profile im Ziel) und `tests/mp_fairness.gd` (Plätze je Profil mit Gegnersuche nach Kampfkraft), beide in
  `scripts/test.sh`.

## 2. Ligen und Stufen (bestätigt 16.11.2026, Namen geändert: Diamant als 4., Kristall als 5. Liga)

| Liga | Stufen (III · II · I) ab Pokalen | Farbe |
|---|---|---|
| Bronze | 0 · 130 · 260 | Kupfer |
| Silber | 400 · 600 · 800 | Silber |
| Gold | 1.000 · 1.270 · 1.540 | Gold |
| Diamant | 1.800 · 2.130 · 2.460 | Eisblau |
| Kristall | 2.800 · 3.200 · 3.600 | Violett |
| Galaxie | 4.000 · 4.500 · 5.000 | Pink |
| **Legende** | ab 5.500, keine Stufen, dafür Platz in der Weltrangliste | Gold-Regenbogen |

- **Namen (Entscheidung 16.11.2026):** Bronze, Silber, Gold, **Diamant**, **Kristall**, Galaxie, Legende. Die
  bisherige Sternen-Liga entfällt, damit es bei sieben Ligen bleibt.
- Pokale je Platz wie im Pilot (`MpData.TROPHIES`), in Legende +25 / +5 / −10 / −25.
- **Aufstieg** in eine neue Stufe oder Liga wird gefeiert (Abzeichen fliegt ein). **Abstieg** nur innerhalb einer
  Liga; aus einer Liga fällt man erst, wenn man 50 Pokale unter ihre Grenze rutscht (Schutz gegen Hin und Her).
- **Saison:** 2 Wochen wie bisher. Zum Saisonende werden Pokale über 1.000 um ein Viertel des Überschusses gesenkt
  (aus 3.000 werden 2.500). So bleibt Bewegung in den Ligen, ohne dass jemand ganz unten anfängt.
- **Saisonbelohnung** nach der höchsten erreichten Liga: Truhe in der Farbe der Liga (Bronze klein … Legende groß).
  Dazu für Legende: Platz 1 / Top 10 / Top 100 je ein Spielerrahmen für die nächste Saison.

**Im Spiel seit 02.12.2026 (ohne Server, gegen Computergegner):**

- Daten: `MpData.LEAGUES` (sieben Ligen, `tiers` = Beginn der Stufen III · II · I), `league_held` (Abstiegsschutz,
  `LEAGUE_GUARD` = 50), `tier_index`, `rank_name` („Silber-Liga II“), `tier_range`, `season_reset`; Pokale je Platz
  in `TROPHIES` (letzte Zeile = Legende).
- Spielstand: `mp.league` (gehaltene Liga), `mp.best_league`, `mp.season_best`; `Save.mp_league()`,
  `Save.mp_rank_name()`. `Save.mp_record()` meldet in `mp.rank_up` einen Aufstieg (1 = Stufe, 2 = Liga).
- Anzeige: Rangliste mit Abzeichen und „Liga + Stufe“ auf dem Schild, Gruppe aus 30 Kommandanten derselben Stufe;
  Spielerrahmen der Liga um die Rundbilder in Rangliste, Gegnersuche und Ergebnis (`MpPaint.badge`, `MpPaint.frame`,
  Bilder in `game/ui/liga/` aus `Vorlage_Raw/Ranglisten_v1`).
- Aufstieg: Über dem Ergebnis fliegt das Abzeichen ein (`scripts/ui/league_up.gd`). Kampfzellen gibt es dafür nicht
  (Entscheidung des Nutzers vom 02.12.2026).
- Saison: `Save.mp_season_check()` läuft beim Öffnen des Menüs. Es gibt die Truhe der höchsten Liga der Saison
  (`MetaData.MP_SEASON_CHEST`: Edelsteine, Gold, Heldenkarten – keine Kampfzellen; Mengen vom Nutzer am 02.12.2026 bestätigt), danach sinken Pokale über 1.000 um
  ein Viertel des Überschusses. Bisher wurde die Saisontruhe nie ausgelöst (der Aufruf fehlte).
- Prüfung: `godot --headless --path game -- --ligacheck` (`game/tests/league_check.gd`, in `scripts/test.sh`);
  Prüfbilder: `--menushot=bild.png,kampf,liga:<pokale>[:suche|:ergebnis|:aufstieg|:neu]`.
- Noch nicht gebaut: Weltrangliste der Legende, Rahmen für Platz 1 / Top 10 / Top 100, Truhenbild in der Farbe der
  Liga, die Linie „Aufstiegszone“ in der Rangliste ist noch das Bild aus dem Mockup.

## 3. Ranglisten

| Liste | Wer steht drin | Sortiert nach |
|---|---|---|
| **Liga-Gruppe** | 30 Kommandanten der eigenen Stufe (wie jetzt) | Pokale |
| **Weltrangliste** | die besten 100 in Legende | Pokale |
| **Freunde** (später) | eigene Freunde | Pokale |
| **Überleben – Woche** | alle, gruppiert in Gruppen zu 50 mit ähnlicher Kampfkraft | längste Zeit dieser Woche |
| **Überleben – Bestzeit** | die besten 100 weltweit | längste Zeit aller Zeiten |

- Eigener Platz immer unten fest sichtbar (wie im Mockup „Rangliste“).
- **Spielerrahmen:** je Liga ein Rahmen um das Spielerbild, dazu Platz 1 / Top 10 / Top 100. Sie zeigen den Erfolg
  in allen Listen und im Kampf.
- **Kontoname (Entscheidung 16.11.2026):** Jeder wählt im Profil einen eigenen Namen. Er muss für Kinder ab 6
  geeignet sein und wird **auf dem Server geprüft**, nicht nur im Spiel:
  - 3–16 Zeichen, Buchstaben (auch Umlaute), Ziffern, Leerzeichen, Bindestrich; keine Sonderzeichen-Ketten
  - Sperrliste (Schimpfwörter, Beleidigungen, Gewalt, Drogen, Erwachsenes, extremistische Begriffe; deutsch und
    englisch, auch mit Ziffern statt Buchstaben wie „4“ für „a“)
  - keine persönlichen Daten: keine Telefonnummern, E-Mail-Adressen, Internetadressen, Ortsangaben mit Hausnummer
  - keine Namen, die wie das Spiel oder ein Mitarbeiter wirken („Admin“, „Support“, „Moderator“ …)
  - abgelehnte Namen mit freundlichem Hinweis („Dieser Name geht leider nicht. Probier einen anderen!“)
  - Wer noch keinen Namen gewählt hat, bekommt einen zufälligen aus Wortlisten (z. B. „Flinker Komet 27“).
  - Namen ändern: der erste Wechsel frei, danach höchstens einmal in 30 Tagen.
  - Melden: Andere Spieler können einen Namen in der Rangliste melden; nach mehreren Meldungen wird er bis zur
    Prüfung durch einen zufälligen Namen ersetzt.
- **Kein Chat und keine Emotes** (Entscheidung 16.11.2026).

**Kontoname, so ist es gebaut (Stufe C, 03.12.2026):**

- Tippen auf das Spielerbild („Profil“) öffnet das Profil: Name, Liga und Pokale, Mehrspieler-Kämpfe und Siege,
  Überleben-Bestzeit, „Namen ändern“ und der Weg zu den Einstellungen (`MainMenu.open_profile`). „Namen ändern“ hat ein
  Eingabefeld, einen Knopf „Zufallsname“ und zeigt beim Tippen gleich, was nicht passt (`open_name_edit`).
- Regeln in `game/scripts/mp_names.gd` (`MpNames.check`): 3–16 Zeichen; Buchstaben (auch Umlaute und Akzente),
  Ziffern, Leerzeichen, Bindestrich; Bindestrich und Leerzeichen nur einzeln zwischen Wörtern; mindestens zwei
  Buchstaben; höchstens vier Ziffern (keine Telefonnummern). Sperrliste deutsch und englisch (Beleidigungen,
  Erwachsenes, Gewalt, Drogen und Alkohol, Extremismus, Namen wie Spiel oder Mitarbeiter, Kontaktwege wie Instagram
  oder „www“, Straße mit Hausnummer). Verglichen wird auch mit Ziffern als Buchstaben („H1tler“, „N4zi“) und mit
  gestreckten Buchstaben („Fuuuck“). Harmlose Wörter, die nur ähnlich aussehen, bleiben erlaubt („Barsch“,
  „Badminton“, „Heroine“, „Analyse“, „Twix“, „Kilian“, „Pik As“). Abgelehnt mit dem freundlichen Hinweis von oben, bei
  Formfehlern mit einem genauen Hinweis („Der Name braucht 3 bis 16 Zeichen.“).
- Zufallsnamen aus Wortlisten mit richtiger Endung („Flinker Komet 27“, „Fröhliche Eule 9“, „Frohes Ufo 12“), immer
  höchstens 16 Zeichen, ohne die Zahlen 18, 69 und 88. Neue Spielstände bekommen gleich einen, ältere („Kommandant“)
  beim nächsten Start.
- Wechsel: der erste eigene Name ist frei, danach einmal in 30 Tagen („Deinen Namen kannst du ab dem … wieder
  ändern.“).
- In Ranglisten und im Kampf steht für den Spieler selbst weiter „DU“ (wie in den Mockups); den Namen sehen die
  anderen, sobald es echte Spieler gibt.
- Mit echten Spielern (Stufe D) prüft der Server dieselben Regeln noch einmal; Melden kommt erst dann.
- Prüfung: `--namenscheck` (`game/tests/names_check.gd`: rund 90 erlaubte und gesperrte Beispiele, 4.000
  Zufallsnamen, alle Wortkombinationen, Namen der Computergegner, Wechsel-Regel), in `scripts/test.sh`. Prüfbilder:
  `--menushot=bild.png,profil` und `--menushot=bild.png,name[:Text]`.

## 4. Überleben (endloses Level)

**Ablauf:** Ein eigenes Schlachtfeld (Vorschlag: der fertige, bisher ungenutzte **Ringplanet**). Die Gegner kommen
ohne Ende. Man spielt, bis die Station fällt. Gewertet wird die **Zeit**.

**Schwierigkeit in Stufen alle 3 Minuten:**

| Zeit | Stufe | Was sich ändert |
|---|---|---|
| 0–3 min | 1 | Gegner des eigenen Fortschritts, ruhiger Einstieg |
| 3 min | 2 | Gegnerleben +30 %, mehr Gegner gleichzeitig |
| 6 min | 3 | +30 %, erster Boss |
| 9 min | 4 | +30 %, schnellere Gegner (+10 %) |
| 12 min | 5 | +30 %, zwei Bosse |
| 15 min | 6 | +30 %, Gegner aller Welten gemischt |
| ab 18 min | 7, 8 … | je Stufe +30 %, Boss alle 3 min |

Kurz vor jeder Stufe eine Ansage („In 10 Sekunden: Stufe 4!“). Zeitmedaillen bei 3, 6, 9, 12, 15 und 20 Minuten.

**Geändert am 02.12.2026 (Kommentar des Nutzers am Mockup): „18 Minuten ist zu lang. Die maximale Dauer ist 12
Minuten und dann nur Extreme mit perfekter Auswahl, die länger schaffen.“** Die Tabelle oben ist damit überholt.
Neuer Stand (Prozentwerte beim Bauen mit Probeläufen nachmessen, bis ein guter Lauf zwischen 9 und 12 Minuten endet):

| Zeit | Stufe | Was sich ändert |
|---|---|---|
| 0–3 min | 1 | Gegner des eigenen Fortschritts, ruhiger Einstieg |
| 3 min | 2 | Gegnerleben +40 %, mehr Gegner gleichzeitig |
| 6 min | 3 | +40 %, erster Boss |
| 9 min | 4 | +40 %, Gegner 10 % schneller, zwei Bosse |
| ab 12 min | Endphase | Gegner aller Welten gemischt; jede Minute ein Boss, Gegnerleben ×3,4 und Schaden am Schild ×1,8 je Minute |

Die Medaillen für 15 und 20 Minuten bleiben als Ziel für perfekte Läufe.

**Wege, sich zu verbessern** (damit man immer weiterkommen kann und die Rangliste spannend bleibt):
1. **Im Lauf:** Kartenwahl nach jeder Minute (wie nach jeder Welle), Champions kommen dazu (ab der 3. Minute,
   passend zu „Held ab Welle 5“), Meisterfähigkeiten und Symbiosen zählen hier besonders.
2. **Sternensplitter (neu, nur für diesen Modus, Name vom Nutzer gewählt 16.11.2026):** Jede überlebte Minute, jeder Boss und jede Medaille bringt
   Punkte. Sie werden in der **Überlebens-Werkstatt** ausgegeben und wirken **nur im Modus Überleben**:

   | Verbesserung | Stufen | Wirkung je Stufe |
   |---|---|---|
   | Verstärktes Schild | 10 | Schild +3 % |
   | Plasma-Vorrat | 10 | Start-Plasma +4 |
   | Schnellere Karten | 5 | Kartenwahl 5 s früher |
   | Zweiter Atem | 3 | einmal pro Lauf: Schild füllt sich zu 15 / 25 / 35 % wieder auf |
   | Startkarte | 3 | 1 / 2 / 3 Karten schon zu Beginn |
   | Bossjäger | 5 | +4 % Schaden gegen Bosse |

   Preise steigen je Stufe. Abgeschwächt am 03.12.2026 (vorher Schild +8 %, Plasma +10, Karten 10 s, Zweiter Atem
   25 / 40 / 60 %, Bossjäger +6 %), zusammen mit dem steigenden Schaden in der Endphase (Variante B, siehe unten).
3. **Allgemein:** Heldenstufen und Upgrades aus dem Abenteuer zählen mit.

**Fairness der Rangliste:** Die Wochenliste vergleicht nur Spieler mit ähnlicher Kampfkraft (Gruppen zu 50). So
haben auch Neulinge eine Chance auf Platz 1 ihrer Gruppe. Belohnung am Wochenende nach Platz in der Gruppe.

**Kosten (Entscheidung 16.11.2026):** **2 Läufe am Tag frei.** Danach kostet ein Lauf Energie wie ein Kampf im
Abenteuer (5 Energie); Energie lädt wie immer nach oder wird gekauft.

**Geld (Entscheidung 16.11.2026):** Sternensplitter sind **nicht kaufbar**, damit die Rangliste glaubwürdig bleibt.

**Mockups (02.12.2026):** https://claude.ai/artifact/MagRtGpRa2Senu6WSCg6Qc – fünf Bildschirme (Start, Kampf mit
Stufenanzeige, Ergebnis mit Medaille, Werkstatt, Rangliste Woche/Bestzeit) mit den gelieferten Bildern aus
`Vorlage_Raw/Ranglisten_v1`. Kosten je Lauf seit 02.12.2026: 2 Läufe frei, danach 5 Kampfzellen (E6 in
`docs/MULTIPLAYER.md`, statt Energie). **Vom Nutzer am 03.12.2026 entschieden (U1–U8):**

| Punkt | Entscheidung |
|---|---|
| U1 Name | „Überleben“; die Kachel „Universumsode“ in den Spielmodi wird umbenannt und zeigt die Bestzeit |
| U2 Freischaltung | **„ab Planet 2,5 (also Planet 2 und ein Boss geschafft)“:** Planet 2 endet mit Level 20, der nächste Boss steht in Level 25 – spielbar, sobald Level 25 gewonnen ist (Vorschlag „ab Level 10“ abgelehnt) |
| U3 Sternensplitter | 10 je überlebter Minute, 25 je Boss, Medaillen 20 / 40 / 60 / 90 / 120 / 200 (in jedem Lauf, in dem man sie erreicht) |
| U4 Werkstatt | Schild 100 … 550 (+50 je Stufe), Plasma 80 … 440 (+40), Karten 200 / 350 / 500 / 700 / 900, Zweiter Atem 800 / 1.800 / 3.200, Startkarte 1.000 / 2.200 / 3.800, Bossjäger 250 / 400 / 600 / 850 / 1.100; zusammen 24.500 |
| U5 Kosten | entschieden (E6); die 10 geschenkten Kampfzellen am Tag teilen sich Mehrspieler und Überleben |
| U6 Wochenbelohnung | nach Platz in der 50er-Gruppe: 1 → 60 Edelsteine, 15 Karten, 500 Splitter; 2–3 → 40 / 10 / 350; 4–10 → 25 / 6 / 200; 11–25 → 10 / 3 / 100; 26–50 → 50 Splitter; keine Kampfzellen |
| U7 Held aus dem Modus | **Neue Heldin Jaspa** (Name vom Nutzer gewählt am 03.12.2026): Kristallsammlerin, deren Sternensplitter einen Gegner treffen und zum nächsten weiterspringen. **Im Spiel seit 07.12.2026**, freigeschaltet mit **2.500 Sternensplittern** (vom Nutzer freigegeben am 06.12.2026), nicht mit Edelsteinen. Einzelheiten: `docs/HELDEN_UND_SCHUESSE.md`, Abschnitt „Jaspa“ |
| U8 Symbol Sternensplitter | gemaltes Symbol bei ChatGPT bestellen, zusammen mit sechs Werkstatt-Symbolen (`Vorlage_Raw/UEBERLEBEN_BILDER_FUER_CHATGPT.md`); bis dahin der gezeichnete Stern |

**Im Spiel seit 03.12.2026 (ohne Server, Listen gegen Computergegner):**

- Regeln an einer Stelle: `game/scripts/survival_data.gd` (Stufen, Endphase, Bosse, Medaillen, Sternensplitter,
  Werkstatt, Wochenbelohnung). Kampf: `Battle.setup_survival` / `_update_survival` (Gegner nach Zeit wie im
  Mehrspieler, eine Kartenwahl je Minute, in der Endphase Gegner aller erreichten Welten). Schlachtfeld: Ringplanet.
- Spielstand unter `survival` (`Save.surv()`): Bestzeit, Läufe heute, Sternensplitter, Werkstatt-Stufen, Woche.
  `Save.survival_pay()` (2 frei, dann 5 Kampfzellen), `survival_record()`, `survival_week_board()` (50 in der Gruppe),
  `survival_best_board()` (100 beste), `survival_week_check()` (Belohnung am Montag, beim Öffnen des Menüs).
- Werkstatt-Wirkungen beim Start (`main.gd`): Schild, Plasma-Vorrat (Vorrat und Startmenge), Kartenwahl früher,
  Bossjäger (`Battle.boss_bonus`), Zweiter Atem (`Battle.second_wind`), Startkarten.
- Bildschirme: Kachel „Überleben“ in „Spielmodi“ (im Mockup noch „Universumsode“), `SurvivalBoard` (Start, Werkstatt,
  Rangliste), `SurvivalResult`, gemeinsame Grundlage `SurvivalView`. Kampfanzeige: Stufe und Zeit statt Welle.
  Bilder in `game/ui/ueberleben/`: Titel, Modussymbol und Medaillen aus `Ranglisten_v1`, Sternensplitter und die
  sechs Werkstatt-Symbole aus `Ueberleben_Bilder_v1` (Auftrag `Vorlage_Raw/UEBERLEBEN_BILDER_FUER_CHATGPT.md`,
  geliefert 03.12.2026, verlustfrei als WebP).
- **Abstimmung (Probeläufe 03.12.2026, automatischer Spieler):** Endphase steil (×3,4 Gegnerleben je Minute), weil
  starke Spieler mit ×1,35 je Minute 27–30 Minuten durchhielten. Danach: Profil „durchschnitt“ meist 10:10 (die zwei
  Bosse bei 9 Minuten sind die Hürde), im besten Lauf 14:33; „zahlend“ 14:39–16:02; „anfaenger“ etwa 3:30; Station 30
  „durchschnitt“ 7:23. Die Werkstatt war dabei leer.
- **Volle Werkstatt (Messung 03.12.2026, Stationen 60 und 100, je 3–4 Läufe):** Mit den alten Werten hielten
  „durchschnitt“ 16 bis 23 Minuten durch, „zahlend“ oft über 30 Minuten. Grund: In der Endphase wuchs nur das
  Gegnerleben, nicht der Schaden am Schild; fast unbesiegbare Gegner standen am Schild und machten gleichbleibenden
  Schaden, die Dauer hing nur noch an Schild, Zweitem Atem und Startkarte (einzeln je 2 bis 3½ Minuten mehr). Nur die
  Werkstatt abzuschwächen reichte nicht (Ausreißer bis 25 und über 30 Minuten). **Entscheidung des Nutzers: Variante
  B** = abgeschwächte Werkstatt und Schaden am Schild ×1,8 je Minute Endphase. Gemessen damit: ohne Werkstatt
  „durchschnitt“ 10:08–13:19, „zahlend“ 13:12–14:23; volle Werkstatt „durchschnitt“ 13:29–13:59, „zahlend“
  13:52–15:36. Labor: `--werkstatt=N|voll` setzt alle Werkstatt-Stufen für den Lauf.
- Prüfung: `godot --headless --path game -- --ueberlebencheck` (`game/tests/survival_check.gd`) und ein Lauf
  `--autotest --survival --level=N`, beide in `scripts/test.sh`. Prüfbilder:
  `--menushot=bild.png,kampf,ueberleben:start|werkstatt|rangliste|beste|ergebnis|kachel`.
- Jaspa, die Heldin, die man hier freispielt (U7), ist seit 07.12.2026 im Spiel: 2.500 Sternensplitter in der Sammlung
  oder im Fenster „Champion noch gesperrt“ (`MetaData.HERO_SHARDS`, `Save.unlock_with_shards`). Die Splitter dafür gehen
  vom selben Vorrat ab wie die Werkstatt.

## 5. Server und Kosten

**Was der Server tut** (schlank, das Spiel rechnet jeder auf seinem Handy):
- Gegnersuche (Warteschlange), Startwert für den Kampf verteilen
- während des Kampfes: Punkte der vier Kommandanten etwa einmal pro Sekunde weiterreichen (Live-Rangliste links oben)
- Ergebnis prüfen (Plausibilität: Punkte pro Sekunde, Zeit, Kampfkraft) und Pokale buchen
- Ranglisten, Ligen, Saisonwechsel, Überlebens-Bestzeiten speichern
- Spielerkonto (anonym über die Geräte-Kennung, später Google Play Spiele / Apple Game Center)

**Datenmenge:** etwa 100 Byte je Spieler und Sekunde im Kampf. 1.000 Spieler gleichzeitig ≈ 100 kB/s. Das schafft
ein kleiner Rechner gut.

**Varianten:**

| Variante | Laufende Kosten | Vorteile | Nachteile |
|---|---|---|---|
| **Mini-PC des Nutzers** zu Hause, erreichbar über Cloudflare Tunnel (kostenlos, kein offener Port am Router) | nur Strom, etwa 2–5 € im Monat | keine Mietkosten, volle Kontrolle | hängt am Heimanschluss (Upload, Stromausfall, Zwangstrennung), Datensicherung selbst, Ausfall = kein Mehrspieler |
| Kleiner gemieteter Server (z. B. in Deutschland) | etwa 5–10 € im Monat | Rechenzentrum, feste Adresse, Sicherungen | kleine Monatskosten |
| Cloudflare (Workers und Durable Objects, wie beim Love Diary) | ab etwa 5 $ im Monat | wächst automatisch mit | Kosten steigen mit den Spielern, Architektur anders |

**Empfehlung:** Pilot und erste Monate auf dem **Mini-PC** über Cloudflare Tunnel. Daten jede Nacht verschlüsselt
sichern. Wenn es mehr als einige hundert Spieler gleichzeitig werden oder Ausfälle stören, auf einen gemieteten
Server umziehen (der Server-Code bleibt gleich, Docker).

**Mini-PC des Nutzers: ACEMAGIC F5A** (Produktseite acemagic.de/products/f5a-270-minipc; laut Testberichten
AMD Ryzen AI 9 mit 12 Kernen / 24 Threads, zwei 2,5-Gbit-LAN-Anschlüsse, PCIe-4.0-SSD). Für unseren Server ist das
weit mehr als genug: Rechenleistung und Speicher reichen für Zehntausende Spieler gleichzeitig. Der Engpass ist
nicht der Rechner, sondern der **Upload des Heimanschlusses** und seine Verfügbarkeit. Stromverbrauch im Leerlauf
etwa 10–15 W, also rund 3–4 € im Monat.
- Betrieb: Linux (z. B. Ubuntu Server) oder Windows mit Docker; Server-Programm und Datenbank als Container.
- Erreichbarkeit über Cloudflare Tunnel (kostenlos, kein offener Port, feste Adresse trotz wechselnder IP).
- Sicherung: Datenbank nachts verschlüsselt auf einen externen Speicher kopieren.
- Anschluss: **49 Mbit/s Upload**, 744 Mbit/s Download. Bei etwa 1 kbit/s je Spieler im Kampf reicht das
  rechnerisch für über 20.000 Spieler gleichzeitig; praktisch ist bis zu einigen Tausend gut machbar.
- Auf dem Mini-PC läuft bisher nur ein Worker, belegt sind 10 von 24 GB Arbeitsspeicher. Das Spiel bekommt einen
  eigenen Container daneben; Server und Datenbank brauchen anfangs unter 1 GB.

**So ist es gebaut (Stufe D, Serverprogramm, 03.12.2026):** `server/` (Anleitung für den Mini-PC:
`server/README.md`). Node.js 22 mit TypeScript, Datenbank SQLite (eingebaut), WebSocket für Suche und Kampf, alles
in Docker zusammen mit dem Cloudflare Tunnel (`server/docker-compose.yml`).

- **Konto:** anonym; das Spiel bekommt beim Anlegen einen Schlüssel (gespeichert wird nur seine Prüfsumme). Aus dem
  Spielstand kommen ein gültiger Name, der Held fürs Spielerbild und die Pokale mit, höchstens 1.000
  (`IMPORT_TROPHIES_MAX`, vom Nutzer bestätigt am 04.12.2026: so kann niemand mit einem veränderten Spielstand gleich
  in Legende starten). Löschen auf Wunsch (`DELETE /api/me`).
- **Namen:** dieselben Regeln wie im Spiel aus einer gemeinsamen Datei (`game/data/namensregeln.json`, mit den
  Testbeispielen für beide Seiten). Wechsel einmal in 30 Tagen. Melden: Nach Meldungen von 3 verschiedenen Spielern
  bekommt der Spieler bis zur Prüfung einen Zufallsnamen (und darf sich gleich einen neuen aussuchen); die Prüfung
  gibt den Namen frei oder sperrt ihn für alle (eigene Sperrliste des Servers, wächst mit).
- **Gegnersuche** genau nach der Tabelle in Abschnitt 1 (0–5 s ±100 / ±10 %, bis 10 s ±250 / ±15 %, bis 15 s
  ±500 / ±20 %, danach Computergegner). Wer am längsten wartet, wird zuerst bedient. Die Gegner des letzten Kampfes
  kommen in den ersten 10 Sekunden nicht noch einmal (danach doch, damit bei wenigen Spielern niemand ewig wartet).
  Gegnerstufe der Gruppe: der mittlere Stand der echten Spieler (bei zweien der niedrigere).
- **Kampf:** gleicher Startwert für alle, 3 Sekunden Vorstellung, dann meldet jedes Handy etwa einmal pro Sekunde
  Zeit, besiegte Gegner und Boss; der Server schickt jede Sekunde die Live-Rangliste. Prüfung: Zeit nicht vor der Uhr
  des Servers, nicht mehr besiegte Gegner, als auf die Bahn kommen können, Boss erst ab Welle 5. Unplausibles wird
  gekappt und beim Spieler vermerkt. Wer die Verbindung verliert, kommt mit einer neuen Verbindung in den Kampf
  zurück. Wertung und Pokale wie im Spiel.
- **Computergegner** mit demselben Modell wie im Spiel (`MpMatch`), mit Godot nachgemessen: 21 % halten durch,
  245 besiegte Gegner, 54 % schaffen den Boss (Server 21 % / 248 / 56 %). Ohne Kennzeichnung (Name, Bild und
  Kennung wie bei echten Spielern).
- **Ranglisten:** Liga-Gruppe (30 derselben Stufe), Weltrangliste (die besten 100 in Legende, nur echte Spieler),
  Überleben Woche (Gruppen zu 50 mit ähnlicher Kampfkraft) und Bestzeit (100). Solange es wenige echte Spieler gibt,
  füllen Computergegner die Listen auf (`BOTS_IN_LISTS`).
- **Saison- und Wochenwechsel** beim nächsten Besuch: Saisontruhe der besten Liga, Pokale über 1.000 sinken,
  Wochenbelohnung im Überleben nach Platz; das Spiel holt sie ab (jede genau einmal).
- **Betrieb:** jede Nacht verschlüsselte Sicherung (AES-256-GCM) in einen Ordner nach Wahl, Wiederherstellen mit
  einem Befehl, Mengenbegrenzung je Gerät, Protokoll ohne persönliche Daten, Gesundheitsprüfung für Docker.
- **Prüfung:** 32 Tests (`server/test/`, in `scripts/test.sh`): dieselben Regeln wie im Spiel (liest die
  GDScript-Dateien), Schnittstelle, Kampf mit echten WebSocket-Verbindungen, Sicherung. Im Docker-Container
  ausprobiert: Bauen, Start, Sicherung, Einspielen, ganzer Kampf mit Computergegnern.
- **Adresse:** `https://spiel.rwtesting-environment.de` (Domain des Nutzers bei Cloudflare, für den Pilot
  freigegeben am 03.12.2026; keine zusätzlichen Kosten). Der Tunnel braucht eine eigene Domain für eine feste Adresse.
- Offen: Das Spiel spricht noch nicht mit dem Server (Online-Modus im Spiel ist der nächste Schritt).

**Rechtliches (vor dem Start mit echten Spielern):** Spielernamen und Ergebnisse sind personenbezogene Daten →
Datenschutzerklärung ergänzen, Löschung auf Wunsch. Für Kinder: keine freien Texte, kein Chat (siehe oben).

## 6. Reihenfolge

1. Nutzer passt dieses Konzept an (❓-Punkte).
2. Mockups: Gegnersuche, Liga-Aufstieg, Ranglisten (Gruppe, Welt, Überleben), Überleben (Kampf mit Stufenanzeige,
   Werkstatt, Ergebnis mit Medaille). Bilder kommen aus Auftrag 1 von ChatGPT.
3. Einbau ohne Server: Ligen mit Stufen, Legende, Rahmen, Überleben mit Werkstatt und Computer-Ranglisten
   (gebaut), Gegnersuche nach Kampfkraft und Kontoname (Stufe C, gebaut am 03.12.2026).
4. Server auf dem Mini-PC: Konto, Gegnersuche, Live-Punkte, Ranglisten (Serverprogramm gebaut am 03.12.2026,
   `server/`; offen: Einrichten auf dem Mini-PC, Online-Modus im Spiel). Test mit wenigen echten Spielern.
