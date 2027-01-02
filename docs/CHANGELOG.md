# Changelog

Hier steht dauerhaft alles, was am Spiel neu, geändert, repariert oder getestet wurde. **Einträge werden nie gelöscht**,
auch nicht nach einem Update.

So wird er geführt:
- Jede Änderung kommt mit Datum unter „Noch nicht veröffentlicht“, in derselben Sicherung wie die Änderung selbst.
- Jeder Test (Handy oder Labor) kommt mit Datum und Ergebnis ins Testprotokoll, auch wenn etwas nicht geklappt hat.
- Kommt ein Update heraus, wandert der offene Teil als Ganzes unter die neue Versionsnummer.
- Die Kurztexte für das Update-Fenster und Google Play stehen in `docs/store/NAECHSTES_UPDATE.md`.
- Die vollständige Liste aller Arbeitsschritte bis 28.12.2026 steht in `docs/CHANGELOG_VERLAUF.md`.

## Noch nicht veröffentlicht (seit 1.0.8 / 0.10.74)

### Einstieg
- 02.01.2027 – Die ersten zwei Kämpfe führen durch alles (freigegeben). Kampf 1: Schild, Wellen und Plasma (drei Stationen
  statt sieben), Karte 1 sicher mit einem zweiten Helden, Energiekern in Welle 2, Karte 2 gestellt (Superfähigkeit, gleich
  danach antippen), Karte 3 mit Hinweis auf die Stufen-Kästchen, Luftschlag ab Welle 4, Reparatur ab Welle 5. Kampf 2: Volta und
  Kalle helfen für diesen einen Kampf aus, Hinweis auf Pause und Tempo, Karte 1, 3 und 5 gestellt (Kettenblitz,
  Frostsplitter, Symbiose Frostblitz).
- 02.01.2027 – Bei den vier gestellten Karten lässt sich nur die leuchtende nehmen, ohne „Neu mischen“. Die anderen sieben
  sind eine freie Wahl. Nach einer Niederlage kommt derselbe Ablauf noch einmal. „Ohne Hilfe spielen“ beendet alles.
- 02.01.2027 – Im ersten Kampf ist der Energiekern in Welle 2 sicher bereit (von selbst wäre er erst in Welle 4 voll).
- 02.01.2027 – Die Basis wird schon nach dem zweiten Sieg erklärt, direkt nach den Upgrades (vorher nach dem dritten).
- 02.01.2027 – Zehn spätere Einzeltipps entfallen, weil der Einstieg sie abdeckt (Luftangriff, Medipack, Tempo, Munition,
  Talente, Lager, Tagesbelohnung, Glücksrad, Missionen, Battle Pass). Es bleiben „Challenge“ und „weitere Spielmodi“.

### Kampf
- 02.01.2027 – Neuer Kopfbereich (Fassung A, freigegeben): Pause links, Level und Wellenbalken in der Mitte, ein großer
  Tempo-Knopf mit der Beschriftung „Tempo“ rechts, das Gold darunter. Nichts überlappt mehr das Kartensymbol.
- 02.01.2027 – Das gewählte Tempo gilt auch im nächsten Kampf (×3 nur, solange man es hat; nicht im Mehrspieler und nicht in
  der Weltraumschlacht).
- 02.01.2027 – Schadenszahlen: Treffer auf dasselbe Monster zählen in einer Zahl hoch, statt sich zu stapeln. Ein Volltreffer
  lässt die Zahl golden aufleuchten. Nur die Anzeige ist neu, der Schaden bleibt gleich.

### Menüs
- 02.01.2027 – Testphase: großer grüner Knopf „Kostenlos auffüllen“ in den Fenstern „Energie“ und „Kampfzellen“ (freigegeben),
  so oft man möchte, auch in der Ausgabe für Google Play. Bei der Energie ersetzt er das Auffüllen für Edelsteine, bei den
  Kampfzellen steht er unter den Paketen und hebt auch die Tagesgrenze auf. Der Vorrat bleibt unverändert. Beim Start der
  echten Käufe verschwindet er von selbst (`GIFT_PHASE`).
- 02.01.2027 – Kleine Schriften angehoben: aus 10 bis 11,5 Punkt werden meist 12, in engen Feldern 11 oder 10. Felder und
  Bilder bleiben gleich groß.
- 02.01.2027 – Einstellungen: Der Schalter „Kampfeffekte“ heißt jetzt „Alle | Weniger“ statt „Neu | Bisher“. „Weniger Effekte“
  passt nicht auf den schmalen Knopf.

### Behoben
- 02.01.2027 – Rundgang im Hauptmenü, Station „Angebote“: Der Rahmen umfasst jetzt die ganzen Kacheln (seit den neuen
  Kacheln vom 29.12. schnitt er sie an), und der Text nennt den Preis statt einer Laufzeit, die dort nicht mehr steht.
- 02.01.2027 – Kartenwahl in anderen Sprachen: Die Wirkung vieler Karten stand weiter auf Deutsch, auch im Englischen von
  1.0.8 („Schaden +20 %.“). Jetzt sind alle 191 geprüften Karten in allen neun Sprachen übersetzt, das prüft ein Test.

### Eingebaut, aber für Spieler noch unsichtbar
- 28.12.2026 – Monats-Event „Zeitlauf“: startet erst mit dem finalen Release bei Google.
- 28.12.2026 – Sieben weitere Sprachen (Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch,
  Türkisch): warten auf Freigabe.
- 23.12.2026 – Werbung und Altersfrage: bleiben aus, bis sie freigegeben sind.

## Testprotokoll

| Datum | Was getestet | Ergebnis |
|---|---|---|
| 02.01.2027 | Labor: „Kostenlos auffüllen“ leer, voll und bei erreichter Tagesgrenze, mit und ohne Testwerkzeuge, während und nach der Testphase; Bilder auf Deutsch, Französisch, Portugiesisch und Türkisch | Füllt in jedem Fall auf und nimmt nichts weg, nach der Testphase ist der Knopf weg. Volle Testreihe (29 Abschnitte) grün. Auf dem Handy noch nicht getestet |
| 02.01.2027 | Volle Testreihe (29 Abschnitte) mit den zwei geführten Kämpfen und übersetzten Kartentexten | Alle 29 Abschnitte grün, keine Skriptfehler |
| 02.01.2027 | Labor: beide geführten Kämpfe automatisch ganz durchgespielt, dazu alle Starthelden, eine Niederlage mit Neustart, alle Sperren und 191 Kartentexte in neun Sprachen | Jeder Hinweis kommt von selbst und in der geplanten Welle, die Symbiose klappt mit Dusty Jo, Iska und Brocken. Funde, gleich behoben: Der Energiekern war erst in Welle 4 voll, und Kartentexte blieben in anderen Sprachen deutsch. Auf dem Handy noch nicht getestet |
| 02.01.2027 | Prüfbilder aller neuen Hinweise auf Deutsch, einzelne auch auf Englisch, Französisch, Spanisch, Niederländisch, Polnisch, Portugiesisch und Türkisch | Hand und Rahmen verdecken in der Kartenwahl keine Schrift, die Blase steht dort immer unter „Nehmen“ |
| 02.01.2027 | Entwurf „Die ersten zwei Kämpfe führen durch alles“ als Bilder in einer Testkopie (Superfähigkeit, Luftschlag, Volta und Kalle als Verstärkung, Symbiose Frostblitz) | Auf der Seite gezeigt, wartet auf Freigabe. Fund: Dusty Jo, Iska und Brocken haben untereinander keine Symbiose, in den ersten zwei Kämpfen ist sie bisher nicht möglich |
| 02.01.2027 | Volle Testreihe (29 Abschnitte) mit neuem Kopfbereich, zusammengefassten Schadenszahlen und größeren Schriften | Alle 29 Abschnitte grün, keine Skriptfehler. Neu dabei: automatische Prüfung für Kopfbereich, Schadenszahlen und gemerktes Tempo |
| 02.01.2027 | Labor: Textmessung in allen neun Sprachen auf 14 Bildschirmen (rund 7.700 Texte), Kampfbilder in Deutsch, Französisch, Spanisch, Portugiesisch, Polnisch und Türkisch | Kein Text läuft aus dem Bild, keine neue Überlappung durch die größere Schrift. Der längste Titel im Kopfbereich passt. Auf den Heldenkarten war „Gagner le niveau 1“ knapp am Rand und hat jetzt mehr Abstand |
| 02.01.2027 | Labor: Vorschläge zur Tester-Rückmeldung als echte Spielbilder in einer Testkopie (kostenloses Auffüllen, neuer Kopfbereich im Kampf in zwei Fassungen, zusammengefasste Schadenszahlen, drei Karten-Hinweise, größere Schriften) | Kopfbereich ohne Überlappung, längster Titel aller neun Sprachen passt. Schriften: rund 800 deutsche Texte auf 18 Bildschirmen gemessen, keine neue Überlappung, nichts läuft aus dem Bild. Kleinste Texte heute: „TEMPO“ im Kampf und Kartenzahlen im Beute-Fenster mit 8 Punkt. Im Spiel nichts geändert, wartet auf Freigabe |
| 01.01.2027 | Tester-Rückmeldung (12 Punkte und ein Hinweis) am Spielstand 1.0.8 geprüft: Prüfbilder, Regeln und Schriftgrößen | 4 Punkte stimmen (Spielgrenzen, kleine Schrift, viele Währungen, unruhige Effekte), 3 teilweise (Laden, Upgrades, Karten-Tutorial), 1 gibt es schon (Tempo ×2), 4 Lob. Fund: Der Knopf „Testphase: kostenlos auffüllen“ für Energie und Kampfzellen ist in der Google-Ausgabe versteckt; Schadenszahlen stapeln sich bei Strahlwaffen. Ladezeit auf dem Handy nicht gemessen. Im Spiel nichts geändert, Updatekatalog mit 9 Punkten vorgelegt |
| 30.12.2026 | Balance-Labor s2: Level 136, 137, 139 und 140 genauer, 800 Kämpfe auf GitHub (213 davon zusätzlich im Container gerechnet, alle mit gleichem Ausgang), mit s1 und q1 zusammengezählt | Nichtzahler / Bezahler. Heute: 136 49 / 62 %, 137 30 / 62 %, 139 55 / 61 %, 140 65 / 61 % (±11 bis 15). Kraftfeld +14 %: 136 (0,26) 53 / 83 %, 137 (0,28) 60 / 72 %, 139 (0,287) 60 / 72 %, 140 (0,307) 60 / 88 %. Kraftfeld +25 %: 137 (0,307) 48 / 80 %, 139 (0,315) 62 / 80 %, 140 (0,336) 80 / 90 %. Highpayer nicht gemessen. Im Spiel nichts geändert, Vorschlag: 136 auf 0,26, 137 auf 0,307, 139 auf 0,315, 140 auf 0,307 |
| 29.12.2026 | Balance-Labor s1: Level 136 genauer, 448 Kämpfe, dazu drei Varianten und die Nachbarlevel 131–140 für Bezahler | Level 136 heute (mit q1 je 80 Kämpfe): Nichtzahler 49 %, Bezahler 62 % (±11), Highpayer 100 % (16 Kämpfe). Varianten für 136, je 32 Kämpfe, Nichtzahler / Bezahler: Leben −15 % 50 / 50 %, Kraftfeld 0,228 → 0,26 47 / 84 %, beides 56 / 81 %. Nachbarn (Bezahler, nur je 16 Kämpfe): 131 75, 132 81, 133 69, 134 62, 135 88, 137 56, 138 88, 139 38, 140 50 %. Im Spiel nichts geändert, Vorschlag: Kraftfeld auf 136 etwas öffnen, 137, 139 und 140 nachmessen |
| 29.12.2026 | Google prüft 1.0.8 | freigegeben, Update-Hinweis in der App eingeschaltet (`play.json`) |
| 29.12.2026 | Bundle 1.0.8 (522292) und Pilot 0.10.74 auf GitHub gebaut und geprüft | signiert mit Upload-Schlüssel, keine Werbung, In-App-Update dabei; Test auf dem Handy steht aus |
| 29.12.2026 | Fenster „Was ist neu?“ für 1.0.8, Deutsch und Englisch als Bild, Übersetzungen in acht Sprachen, danach voller Testlauf | Bilder in Ordnung, alle 29 Abschnitte bestanden |
| 29.12.2026 | Voller Testlauf vor dem Bundle 1.0.8 (alle 29 Abschnitte, nach der neuen Reihenfolge beim Held der Woche) | alle bestanden, keine Fehlermeldung |
| 29.12.2026 | Balance-Labor q1: 1.024 Kämpfe, alte gegen neue Shop-Preise (12 Level Nichtzahler, 9 Bezahler, 11 Highpayer, je 16 Kämpfe; nur Level, an denen die Heldenstufe abweicht) | Balance hält. Siegquote im ersten Versuch alt → neu: Nichtzahler 57 → 56 %, Bezahler 78 → 83 % (Ziel 75–85 %), Highpayer 97 → 99 %. Alle Unterschiede liegen im Zufallsbereich (±10, ±9, ±3 Punkte). Einzelne Level sind mit 16 Kämpfen nur grob gemessen; Level 136 bleibt für Bezahler schwer (50 → 44 %), schon mit den alten Preisen. |
| 29.12.2026 | Labor p1: neue Angebote, 640 Kämpfe, Käufer vorher und nachher, 20 Level von 12 bis 150 | Siege beim ersten Versuch ab Level 33: 79 % vorher, 84 % nachher (Ziel 75 bis 85 %); bis Level 27 unverändert |
| 29.12.2026 | Labor am Rechner: Antippen und Wischen auf den neuen Angebots-Karten und Kacheln | Wischen kauft nichts, Antippen kauft, gewählter Held kommt an, jede Kachel öffnet ihr Fenster |
| 28.12.2026 | Handy: Testversion 1.0.8-test3 (Nachlade-Hänger) | gebaut, Test auf dem Handy steht aus |
| 28.12.2026 | Labor: Nachlade-Hänger, Level 35, 75 und 125, derselbe Kampf vorher und nachher (ohne Grafikchip) | 10, 15, 12 Hänger vorher, 1, 2, 1 nachher; Laden dauert länger |
| 28.12.2026 | Handy: Testversion 1.0.8-test2, Neu mischen | klappt mit „Alles freigeschaltet“; ohne ersten Sieg und mit nur drei Helden gibt es den Knopf absichtlich nicht |
| 28.12.2026 | Handy: Testversion 1.0.8-test1 | gemeldet: Planet am oberen Rand gespiegelt (behoben) |
| 28.12.2026 | Labor: Zeitlauf-Strecken | 93 von 100 geschafft, knapp 5 Minuten je Lauf |
| 27.12.2026 | Labor: Challenge, 832 + 320 Testkämpfe | „Mittel“ und „Schwer“ nachgestellt |
| 27.12.2026 | Labor: Neu mischen im Abenteuer | ändert die Schwierigkeit nicht messbar |
| 26.12.2026 | Handy: Weltraumschlacht | gemeldet: Fünkchens Beine standen still, 2x-Tempo fehlte, Wunsch nach Fernkämpfern und schnellen Monstern (alles in 1.0.7) |
| 23.12.2026 | Handy: Werbung mit Testanzeigen | alle drei Fälle haben geklappt |

Ältere Balance-Messungen: `docs/BALANCE.md` und `docs/BALANCE_LAUF_*.md`.

## Veröffentlicht

„Play“ ist die Ausgabe bei Google Play, „Pilot“ die Ausgabe zum direkten Herunterladen. Bis zum 27.12.2026 stehen hier
die Texte, die mit der jeweiligen Version herausgingen; das Datum ist der Tag, an dem sie im Projekt eingetragen wurde.
Für Play 1.0.0 bis 1.0.3 (12. bis 15.12.2026) gibt es keinen eigenen Text, sie entsprechen den Pilot-Ausgaben der Tage.

### Play 1.0.8 und Pilot 0.10.74 – 29.12.2026

#### Neu
- 27.12.2026 – **Neu mischen:** Starthelden oder Karten einmal je Kampf frei tauschen, auch im Mehrspieler, in Überleben
  und in der Weltraumschlacht. Mit eingeschalteter Werbung zusätzlich bis zu zwei Videos je Kampf (Abenteuer, Challenge).
- 27.12.2026 – **Weltraumschlacht:** eigene Logos für Flinke Stiefel, Magnet und Reparatur; der Magnet zeigt, wie viel
  weiter er zieht (60, 120, 180 %).
- 27.12.2026 – **Kometen-Liga mit Saisons:** Rangliste gegen alle Kommandanten, alle 4 Wochen Liga-Finale mit Belohnung,
  danach Neustart bei null, Abzeichen im Profil. Ab Kristall kosten Niederlagen Kometen.
- 28.12.2026 – **Englisch:** das ganze Spiel, automatisch nach der Systemsprache, umstellbar in den Einstellungen.
- 28.12.2026 – **Ladebildschirm** mit dem Namen „Wormhole Heroes“.
- 28.12.2026 – **SPIELEN** öffnet die Auswahl mit der Kampagne oben und allen Modi darunter; das Symbol „Modi“ entfällt.

- 29.12.2026 – **Angebots-Seite im Shop** komplett neu: große Karten mit goldenem Rand, Glitzern und den Inhalten auf einen
  Blick. Neue Pakete: Champion-Paket (Held selbst aussuchen; 9,99 € mit Nerd, Biker oder Mister Smoking, 4,99 € mit
  Lilli, Fünkchen oder Bello), Level-Pakete für Level 10, 30 und 60 (4,99 €, 9,99 €, 14,99 €, bleiben danach kaufbar)
  und die Helden-Sammlung mit allen sechs Champions (19,99 €; für Helden, die man schon hat, gibt es den Preis in
  Edelsteinen zurück).
- 29.12.2026 – **Aktionen mit Ende:** Aktion der Woche für 0,99 € (jeden Montag ein neues Thema: Karten, Gold, Energie,
  Sterne), Wochenend-Aktion für 2,99 € (Freitag bis Sonntag, Gold und Sterne im Wechsel) und einmal im Monat der Held der
  Woche für 20 % weniger Edelsteine (Reihenfolge ab Januar: Fünkchen, Lilli, Nerd, Bello, Biker, Mister Smoking).
- 29.12.2026 – **Hauptseite:** links eine große Kachel für die wichtigste Aktion und zwei kleine darunter, statt der vier
  alten Kacheln. Was schon gekauft ist oder nicht läuft, verschwindet.

- 29.12.2026 – **„Was ist neu?“** zeigt die Inhalte von 1.0.8 einmal nach dem Update.

#### Angepasst
- 29.12.2026 – **Preise und Mengen der Angebote:** Mengen wachsen mit dem Level (so viel wie eine feste Zahl Siege) und sind
  überall rund. Starterpaket ohne Brocken, dafür mehr Edelsteine, Gold, Karten und Energie. Tagesangebot, Gold im
  Shop, tägliche Heldenkarten und Heldentruhe nach derselben Regel. Gold-Preise jetzt 60, 200, 500 und 1.000 Edelsteine.
- 29.12.2026 – **Prime-Karte** läuft 30 Tage und endet von selbst. Wer sie vorher schon hatte, behält sie. Beim Öffnen des
  Spiels erscheint jeden dritten Tag sie statt des Tagesangebots, solange sie nicht läuft.
- 29.12.2026 – „3× Tempo für immer“ trägt das Schild „Bester Preis“ statt „Beliebt“. Lynx- und Volta-Angebot,
  Geschenkpaket und das alte Starterpaket-Fenster entfallen.
- 27.12.2026 – Heldenauswahl: Wer zurück ins Menü geht, bekommt die Energie wieder, aber dieselben drei Helden.
- 27.12.2026 – Challenge: „Mittel“ ab Planet 3 leichter; „Schwer“ auf den Planeten 3, 4 und 13 leichter, auf 9 härter.
- 27.12.2026 – Weltraumschlacht: „Mittel“ und „Schwer“ etwas härter, Volta stärker.

#### Repariert
- 28.12.2026 – Nachlade-Hänger im Kampf: Effekte werden beim Laden vorbereitet, Monster während der Heldenwahl, der Boss
  der Weltraumschlacht zu Beginn. Der erste Start nach dem Update lädt dafür länger.
- 28.12.2026 – Schlachtfeld füllt den ganzen Bildschirm, kein gespiegelter Planet mehr; „TIPPEN!“ steht mittig.
- 28.12.2026 – Kartenfenster: „Plätze 0/3“ läuft bei langen Heldennamen nicht mehr in den Namen.

#### Eingebaut, aber für Spieler noch unsichtbar
- 28.12.2026 – Monats-Event „Zeitlauf“: startet erst mit dem finalen Release bei Google.
- 28.12.2026 – Sieben weitere Sprachen (Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch,
  Türkisch): warten auf Freigabe.
- 23.12.2026 – Werbung und Altersfrage: bleiben aus, bis sie freigegeben sind.

### Play 1.0.7 – 27.12.2026

Neu: Weltraumschlacht ab Level 30. Lauf mit dem Finger durch die Arena, Monster kommen von allen Seiten, am Ende wartet der Boss. 11 Helden und 9 Bosse mit eigenen Angriffen, Monster, die aus der Ferne schießen oder auf dich zurasen, 3 Arenen, 3 Schwierigkeiten, Kometen-Liga von Bronze bis Legende, x2-Tempo, 2 Läufe am Tag frei. Angepasst: Startkarte, Basis und Spielmodi füllen den ganzen Bildschirm. Neuer Zurückpfeil, neues Logo für Überleben. Hinweis auf neue Versionen auch bei der Rückkehr ins Spiel. Repariert: Einige Knöpfe im Shop führten zum falschen Angebot, weißer Kasten bei gesperrten Helden.

### Pilot 0.10.73 – 26.12.2026

Neu: Weltraumschlacht ab Level 30. Lauf mit dem Finger durch die Arena, Monster kommen von allen Seiten, am Ende wartet der Boss. 11 Helden und 9 Bosse mit eigenen Angriffen, Monster, die aus der Ferne schießen oder auf dich zurasen, 3 Arenen, 3 Schwierigkeiten, Kometen-Liga von Bronze bis Legende, x2-Tempo, 2 Läufe am Tag frei. Angepasst: Startkarte, Basis und Spielmodi füllen den ganzen Bildschirm. Neuer Zurückpfeil, neues Logo für Überleben. Hinweis auf neue Versionen auch bei der Rückkehr ins Spiel. Repariert: Einige Knöpfe im Shop führten zum falschen Angebot, weißer Kasten bei gesperrten Helden. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Play 1.0.6 – 23.12.2026

Neu: Challenge mit drei Kisten je Planet und bis zu 9 Talentsternen, ab Level 10. Fünf besondere Monster. Neue Plasma-Anzeige. Ziel markieren: Gegner antippen, dann schießen alle Helden auf ihn. In der Basis zeigt ein Fenster alles, was du eingesammelt hast. Angepasst: Doppelt so viele Heldenkarten. Prime-Karte bringt +50 % Gold und Heldenkarten aus Kämpfen. Rückenwind nach Niederlagen. Kraftfelder ab Level 31, Schwierigkeit neu abgestimmt. Heldenstufe im Kampf sichtbar. Repariert: Luftschlag und Bello bei doppeltem Tempo, Talent Lernfreude.

### Pilot 0.10.72 – 23.12.2026

Neu: Challenge mit drei Kisten je Planet und bis zu 9 Talentsternen, ab Level 10. Fünf besondere Monster. Neue Plasma-Anzeige. Ziel markieren: Gegner antippen, dann schießen alle Helden auf ihn. In der Basis zeigt ein Fenster alles, was du eingesammelt hast. Angepasst: Doppelt so viele Heldenkarten. Prime-Karte bringt +50 % Gold und Heldenkarten aus Kämpfen. Rückenwind nach Niederlagen. Kraftfelder ab Level 31, Schwierigkeit neu abgestimmt. Heldenstufe im Kampf sichtbar. Repariert: Luftschlag und Bello bei doppeltem Tempo, Talent Lernfreude. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Play 1.0.5 – 18.12.2026

Neu: Jeder Boss hat jetzt eigene Fähigkeiten (eine Haupt- und eine Wut-Fähigkeit), und Monster bringen Eigenschaften mit – Schützen, Ansturm, Beschützer und mehr. Kinderbosse und neue Monster in den Welten 25, 27 und 29, Boss-Kämpfe neu abgestimmt. Heldenfenster zeigt verbesserbare Fähigkeiten, Basis-Gebäude lassen sich mit Pfeilen durchblättern. Einstellungen: Sprache wählen (Englisch als Vorschau).

### Pilot 0.10.71 – 18.12.2026

Neu: Jeder Boss hat jetzt eigene Fähigkeiten (eine Haupt- und eine Wut-Fähigkeit), und Monster bringen Eigenschaften mit – Schützen, Ansturm, Beschützer und mehr. Kinderbosse und neue Monster in den Welten 25, 27 und 29, Boss-Kämpfe neu abgestimmt. Heldenfenster zeigt verbesserbare Fähigkeiten, Basis-Gebäude lassen sich mit Pfeilen durchblättern. Einstellungen: Sprache wählen (Englisch als Vorschau). Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Play 1.0.4 – 15.12.2026

Neu: Updates direkt im Spiel – gibt es eine neue Version, meldet sich das Spiel selbst und aktualisiert mit einem Tipp. Helden: Oben siehst du jetzt auch hier Energie, Gold und Edelsteine.

### Pilot 0.10.70 – 15.12.2026

Neu: Fünf Bosse in neuer Gestalt – Zombie-Koloss, Frost-Yeti, Magma-Golem, Kristallriese und Wolkeneule, mit neuen Bewegungen und Porträts. Dazu alles aus 0.10.69: Karten blättern sich auf, Kartenton, MAX LEVELN, neuer Boss-Lebensbalken. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.69 – 15.12.2026

Neu: Karten blättern sich bei der Auswahl nacheinander auf, mit neuem Kartenton und kräftigen Farbrändern. Goldener Knopf „MAX LEVELN“ für Helden und Gebäude, neuer Boss-Lebensbalken, Talente zeigen ihr Logo und die nächste Stufe. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.68 – 15.12.2026

Neu: 14 Monster und Bosse in neuer Gestalt – Schleimling, Panzerkäfer, Frostknäuel, Giftkaulquappe, Nebelirrlicht, Gewittertropfen, Schlüpfling, Glitzerwicht, Goldbrecher, Schleimmutter, Sturmwolke, Schlangenkönigin, Schlangenzauberin und Edelsteingolem, mit eigenen Bewegungen und neuen Porträts. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.67 – 15.12.2026

Neu: Fünf Bosse in neuer Gestalt – Giftkröte, Kristallkäfer, Donnerriese, Pilzriese und Schlundwächter, mit eigenen Bewegungen und neuen Porträts im Abenteuer-Pfad. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.66 – 15.12.2026

Verbessert: Voltas Blitz endet jetzt genau am Monster und schießt nicht mehr bis ans Ende der Brücke; auch Bellos Strahl bei „Hütehund“ hört am letzten Monster auf. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.65 – 14.12.2026

Neu: frische Töne – Dusty Jo und Fünkchen schießen mit neuem Klang, nach einem gewonnenen Kampf spielt eine neue Sieg-Melodie, und Belohnungen (Truhen, Glücksrad, „ABGEHOLT!“) haben jetzt ihren eigenen Ton. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.64 – 14.12.2026

Neu: Pip führt dich ausführlicher durch den Einstieg – kurze Rundgänge durch Kampf, Hauptmenü, Upgrades und Basislager, und beim ersten Mal zeigt Pip dir die Superfähigkeit deiner Helden. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.63 – 13.12.2026

Neu: neue Töne und Musik – eigene Schusstöne für jeden Helden, ruhige Menümusik und treibende Kampfmusik. In den Einstellungen lassen sich Musik, Kampftöne, Menütöne und alle Töne einzeln ausschalten. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.62 – 10.12.2026

Neu: Mister Smoking und Bello, der Fliegerhund. Fähigkeiten lassen sich im Heldenmenü verbessern. Das Tagesangebot öffnet sich einmal am Tag – mal für 1,99 €, mal für 2,99 €. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.

### Pilot 0.10.61 – 07.12.2026

Testphase: Alle Käufe sind geschenkt. Tippe im Shop auf einen Preis in Euro und du bekommst das Angebot sofort – manches einmal, Edelstein-Pakete, Talentsterne und die Kartentruhe einmal am Tag.

### Pilot 0.10.60 – 07.12.2026

Iska ist wieder da: Der Agent stand nur zum Ansehen an ihrer Stelle, er kommt später als eigener Held dazu. Jaspas Karten „Prachtstück“ und „Sternenwirbel“ haben neue Bilder.

### Pilot 0.10.59 – 07.12.2026

Neu: Jaspa, die Kristallsammlerin. Du bekommst sie für 2.500 Sternensplitter aus dem Überleben, ihr Sternensplitter springt von Gegner zu Gegner. Zum Ansehen steht außerdem der Agent im Kampf an Iskas Stelle: Iska wählen, dann erscheint er mit ihrem Angriff.

### Pilot 0.10.58 – 06.12.2026

Viele Fenster im neuen Comic-Look: Profil, Einstellungen, Energie, Kampfzellen, Hinweise und die Pause. Im Profil gibst du dir jetzt einen eigenen Kontonamen, und im Mehrspieler triffst du auf Gegner, die ungefähr so stark sind wie du. Im Überleben ist die Werkstatt etwas schwächer, dafür schlägt die Endphase härter zu.

### Pilot 0.10.57 – 03.12.2026

Neu: der Modus Überleben. Gegner ohne Ende, alle 3 Minuten stärker – wie lange hält deine Station? Spielbar ab Level 25, mit eigener Werkstatt, Zeitmedaillen und einer Wochenrangliste. Außerdem zeigen Glücksrad und Belohnungen jetzt immer die richtige Menge, und die Symbiose-Karten leuchten in hellen Farben.

### Pilot 0.10.56 – 02.12.2026

Der Mehrspieler wird größer: sieben Ligen mit Stufen, Abzeichen und Spielerrahmen – und eine eigene Ausdauer, die Kampfzellen (jeden Tag 10 geschenkt, deine Energie gehört jetzt ganz dem Abenteuer). Pip und Nova spielst du im Mehrspieler frei. Dazu zwölf neue Gegner und Bosse auf Geistermond, Tempelplanet und am Schwarzen Loch, außerdem Quallenflieger und Borkenkäfer.

### Pilot 0.10.55 – 01.12.2026

Jede Welt hat jetzt ihre eigenen Monster: Vom Frostmond bis zum Sporennebel begegnen dir neue Gegner im Stil ihres Planeten statt eingefärbter Bekannter. Dazu vier neue Bosse: Donnerriese, Greifenwächter, Wolkeneule und Pilzkönigin.

### Pilot 0.10.54 – 01.12.2026

Die Stahlkette des Bikers ist etwas feiner geworden: kleinere Glieder beim Hieb, beim Rundumschlag und bei Vollgas. Seine Stärke bleibt gleich.

### Pilot 0.10.53 – 01.12.2026

Der Nerd hackt jetzt mit neuen Ziffern: kantiger Terminal-Code mit Glitch-Effekt statt runder Comic-Zahlen, etwas kleiner und klarer. Das gilt auch für den Code-Regen beim Systemabsturz. Seine Stärke bleibt gleich.

### Pilot 0.10.52 – 01.12.2026

Fünkchen ist jetzt ein Premium-Held: neues Aussehen als Sternenschuppen-Drache, mehr Schaden, sein Atem durchschlägt fünf Gegner, und die Superfähigkeit hält länger. Wer Fünkchen schon freigespielt hatte, behält ihn. Neue Spieler bekommen ihn für 550 Edelsteine.

### Pilot 0.10.51 – 30.11.2026

Die App ist deutlich kleiner geworden und lädt schneller herunter. Die Bosse und die Monster der Schlangenhöhle sind schlanker gebaut, damit die Kämpfe flüssig laufen. Am Aussehen ändert sich nichts. Außerdem: Im Portal sieht man den Nebelgeist jetzt ganz und die Juwelenschnecke von der Seite.

### Pilot 0.10.50 – 30.11.2026

Neu: zwei Premium-Helden für je 1.200 Edelsteine. Der Nerd schießt Einsen und Nullen aus dem Laptop und lässt Gegner rückwärts laufen, der Biker schlägt mit seiner Stahlkette zwei Gegner auf einmal. Viele Welten haben jetzt ihren eigenen Boss, vom Frost-Yeti bis zum Schrottkoloss, und das Portal zeigt, wer auf dich wartet. Dazu ein neuer Planet: die Schlangenhöhle mit den Leveln 151 bis 160, Schlangenkönigin und Schlangenzauberin.

### Pilot 0.10.49 – 30.11.2026

Neu: Lilli, die Blütenfee. Sie ist die erste Premium-Heldin (550 Edelsteine in der Heldenliste), wirft je Wurf drei Blütenblätter auf drei Gegner und lässt Goldstaub zurück. Du kannst sie als Start-Heldin aufstellen oder im Kampf dazurufen. Außerdem zeigen die Menüs jetzt überall die gemalten Heldenbilder.

### Pilot 0.10.48 – 26.11.2026

Der zweite Champion kommt wieder früher: Schon nach Welle 3 kannst du einen neuen Champion dazuholen (bisher erst nach Welle 5). Das macht den Einstieg in jeden Kampf entspannter, auch wenn der erste Champion nicht ideal passt. Außerdem: In der Heldenliste ist Brocken samt Raketenwerfer jetzt ganz im Bild.

### Pilot 0.10.47 – 23.11.2026

Oben neben der Selfie-Kamera läuft jetzt einfach der Hintergrund weiter: In den Menüs bleibt der Streifen lila, im Kampf geht der Weltraum nahtlos nach oben weiter. Die doppelte, verschwommene Leiste dahinter ist weg.

### Pilot 0.10.46 – 22.11.2026

Neue Champions kommen jetzt erst ab Welle 5 dazu: Die ersten Karten verbessern dein Startteam, danach rufst du Verstärkung. Solange du allein oder zu zweit kämpfst, sind die Gegner schwächer. Im ersten Kampf mit dem Tutorial kommt der zweite Champion weiter gleich nach Welle 1.

### Pilot 0.10.45 – 22.11.2026

Neue Mauern auf allen 15 Planeten und in beiden Arenen: Jede Mauer ist in den Farben ihrer Brücke gebaut und hat eigene Verzierungen – Leuchtröhren mit Fassungen und Schildsender auf der Raumstation, funkelnde Kristalle im Nebelportal, Ranken über den Zinnen im Dschungel, Rettungsringe und Bullaugen auf der Ozeanwelt, Blitzableiter beim Sturmriesen und vieles mehr. Die Schüsse der Champions fliegen sauber über die Mauer.

### Pilot 0.10.44 – 22.11.2026

Schüsse sauberer: Das Mündungsfeuer beginnt bei allen Champions vor der Waffe, Iskas Kristallgeschosse liegen nach dem Schuss nicht mehr über ihr. Bei doppeltem Tempo mit Energiekern bleiben Strahlen glatt: Wird das Handy zu langsam, fallen zuerst Schatten und Leuchten weg, die Bildauflösung sinkt nur noch zuletzt. Die Grafik wird einmal auf volle Qualität zurückgesetzt.

### Pilot 0.10.43 – 22.11.2026

Die obere Leiste liegt jetzt unterhalb der Selfie-Kamera, Gold und Edelsteine sind immer ganz lesbar. Große Zahlen passen vor das Plus: Sie werden etwas kleiner geschrieben und ab 100.000 abgekürzt (z. B. 123K).

### Pilot 0.10.42 – 22.11.2026

Die Fußleiste ist jetzt überall gleich, auch beim Aufleveln der Champions. Tippen auf die Fußleiste in einem Fenster schließt das Fenster und öffnet den gewählten Reiter.

### Pilot 0.10.41 – 21.11.2026

Kürzere Level: 8 bis 9 Wellen statt bis zu 13, im Boss-Level 7. Die letzte Welle ist die große Schlusswelle, im Boss-Level mit dem Boss. Die nächste Welle kommt schneller (nach 6 statt 10 Sekunden). Bei doppeltem Tempo dauert ein normales Level jetzt etwa 2:30 statt 3:30, ein Boss-Level etwa 3:00 statt 5:30. Weil man weniger Karten bekommt, sind die Gegner etwas schwächer, damit die Level gleich schwer bleiben.

### Pilot 0.10.40 – 20.11.2026

Jeder Planet hat jetzt eine eigene Mauer, passend zu seiner Brücke: Stahl mit Neon auf der Raumstation, Eis mit Kristallen, Sandmetall, Lavagestein, Ranken im Dschungel, Bullaugen auf der Ozeanwelt, Pilze, Geisterlaternen, Feuerschalen und mehr. Schüsse, Raketen, Blitze und Flammen fliegen jetzt sichtbar über die Mauer, statt in ihr zu verschwinden.

### Pilot 0.10.39 – 20.11.2026

Das Portal im Abenteuer-Pfad zeigt jetzt den Boss der gewählten Welt. Wöchentliches Event anspruchsvoller: 250 Punkte je Stufe, Thema-Gegner zählen bis zu 20 je Level. Für die Event-Truhe musst du jeden Tag spielen, etwa 5 Runden und an manchen Tagen 10.

### Pilot 0.10.38 – 20.11.2026

Wöchentliches Event im Shop: Jede Woche ein neues Thema (Schleimflut, Frostwoche, Zombienacht, Lavawoche). Für gewonnene Level, Gegner des Themas, Bosse und Tagesmissionen gibt es Event-Punkte. Sie füllen eine Leiste mit zehn Belohnungen bis zur Event-Truhe.

### Pilot 0.10.37 – 20.11.2026

Symbiosen: Kämpfen zwei passende Champions zusammen, zum Beispiel Volta und Brocken, kann nach einer Welle eine Symbiose-Karte kommen. Sie verbindet ihre Fähigkeiten einmalig zu einer neuen Wirkung, etwa dem Explosiven Kettenblitz. Lange Kartentitel werden jetzt verkleinert statt abgeschnitten.

### Pilot 0.10.36 – 20.11.2026

Neue Trefferanimationen: Brockens Raketen explodieren in aufbrechenden Feuerzungen, Rollos Kanonenkugeln schlagen mit goldenen Splittern ein, und Novas Schwerkraftfeld zeigt einen violetten Energieimpuls. Spielwerte unverändert.

### Pilot 0.10.35 – 20.11.2026

Platzgrenze: Jeder Champion hat im Kampf 3 Plätze für Waffenfähigkeiten. Sind sie belegt, kommen für ihn nur noch Karten dieser drei, bis sie Meisterfähigkeiten sind. Die Karte zeigt „Plätze 2/3“.

### Pilot 0.10.34 – 20.11.2026

Heldenwahl zu Kampfbeginn: Lange Namen wie „Käpt'n Margot“ werden etwas kleiner geschrieben und passen jetzt ganz in die Karte.

### Pilot 0.10.33 – 20.11.2026

Das Talent-Symbol Munitionslager ist 20 % größer und passt jetzt zu den anderen Symbolen auf der Talente-Seite.

### Pilot 0.10.32 – 20.11.2026

Neue gemalte Talent-Symbole: Funkenherz, Werkzeugkiste, Bollwerk und Schwerefeld sowie ein neues Munitionslager. Spielwerte unverändert.

### Pilot 0.10.31 – 20.11.2026

Meisterfähigkeit: Nimmst du eine Waffenfähigkeit zum dritten Mal, wird sie zur Meisterfähigkeit und bekommt einen goldenen Zusatz, zum Beispiel bei Fritzi noch einmal +40 % Flammenbereich. Die Karte zeigt das mit „MEISTER“ und einer goldenen Zeile. Waffenfähigkeiten gehen dafür jetzt bis Stufe 3.

### Pilot 0.10.30 – 19.11.2026

Fünkchen, Pip, Rollo und Nova haben jetzt eigene Talente: Funkenherz (Superfähigkeiten laden schneller), Werkzeugkiste (Booster laden schneller), Bollwerk (mehr Schild) und Schwerefeld (Gegner laufen langsamer). Du findest sie auf der Talente-Seite und auf „Held aufleveln“. Im Testkonto „alles frei“ sind sie gleich auf Stufe 5.

### Pilot 0.10.29 – 19.11.2026

Neues App-Symbol: Schleimmutter und Dusty Jo vor dem Portal (Variante B), auch als rundes Android-Symbol und als einfarbiges Designsymbol ab Android 13.

### Pilot 0.10.28 – 19.11.2026

Unter jedem Champion lädt sich jetzt ein Ring mit der Superfähigkeit auf; ist sie bereit, wird er golden und „TIPPEN!“ erscheint. Der Energiekern zeigt seinen Ladering mit Prozent, voll steht „TIPPEN!“ mitten im Kern. Große Champions werden nicht mehr von der Mauer abgeschnitten, Zahlen bei Plasma und Nachladen überlappen nicht mehr, und die roten Hinweispunkte stehen auf jeder Seite, auch auf der Hauptseite.

### Pilot 0.10.27 – 19.11.2026

Fritzi hat einen neuen, gemalten Flammenstrahl: Er reicht vom Flammenwerfer bis an den Gegner, und beim Treffer züngeln kleine Flammen an seinem Körper, ohne ihn zu verdecken. Auch weitere Gegner im Trefferbereich fangen sichtbar Feuer.

### Pilot 0.10.26 – 18.11.2026

Brockens Rakete ist neu: rund und rot mit Metallringen und türkisem Leuchtstreifen, deutlich kleiner, schneller und auf einer flachen Bahn statt im hohen Bogen. Fritzis Flammen sind jetzt schlanke Flammenzungen mit einem engen Feuerkranz um den Trefferbereich, sodass die Gegner sichtbar bleiben.

### Pilot 0.10.25 – 18.11.2026

Neue Schusseffekte für sechs weitere Champions: Kalles eisblauer Froststrahl, Käpt'n Margots glühende Schrotbündel, Pips grüner Energiebolzen, Fünkchens Drachenatem, dessen Flammen sich beim Aufprall um den Gegner legen, Rollos Kanonenkugel mit flachem Gasstoß und Novas Schwerkraftkugel mit violettem Wirbel.

### Pilot 0.10.24 – 18.11.2026

Neue Schusseffekte für Dusty Jo (goldene Kugeln), Iska (türkise Energiebolzen) und Lynx (hellgrüne Präzisionslinie bis zum Ziel), jeweils mit eigenem Mündungsblitz und Einschlag. Die gemalten Schüsse und Voltas Blitz sind jetzt voll deckend und dadurch kräftiger.

### Pilot 0.10.23 – 17.11.2026

Voltas Kettenblitz in neuer Fassung: kräftiger Blitzbogen mit hellem Kern, der auch auf der Eisbrücke gut zu sehen ist, und ein kleinerer Einschlag, bei dem der Gegner sichtbar bleibt.

### Pilot 0.10.22 – 17.11.2026

Alle zwölf Champions haben jetzt ihre zwei Kampfkarten im Kampf, zum Beispiel Fächerschuss, Leuchtspur, Splitterregen, Frostmantel, Brandspur, Kettenblitz, Enterhaken und Zielfernrohr. Voltas Kettenblitz nutzt testweise die neuen gemalten Blitzbögen.

### Pilot 0.10.21 – 17.11.2026

Fünkchen, Pip, Rollo und Nova haben eigene Seiten bei „Held aufleveln“ und je zwei neue Kampfkarten: Sternenstaub, Kometenschweif, Notreparatur, Ersatzteile, Panzerplatte, Doppelwumms, Mini-Loch und Zeitdehnung.

### Pilot 0.10.20 – 17.11.2026

Held aufleveln ohne lila Podest: Die Champions stehen jetzt frei auf dem Hintergrund.

### Pilot 0.10.19 – 17.11.2026

Held aufleveln: Kalle steht etwas kleiner und weiter rechts, damit seine Eispistole neben den Fähigkeitskarten zu sehen ist.

### Pilot 0.10.18 – 17.11.2026

Held aufleveln: Jetzt haben alle zwölf Champions ein gemaltes Heldenporträt, auch Fünkchen, Pip, Rollo und Nova. Breite Figuren bleiben zwischen den Fähigkeitskarten.

### Pilot 0.10.17 – 17.11.2026

Champions im Kampf: Arme verdrehen sich beim Zielen nicht mehr (kein verdrehter Unterarm), die Waffe sitzt fest in der Hand.

### Pilot 0.10.16 – 17.11.2026

Held aufleveln zeigt für die acht ursprünglichen Champions die neuen gemalten Heldenporträts. Pip, Nova, Fünkchen und Rollo erscheinen dort weiter als 3D-Figur.

### Pilot 0.10.15 – 17.11.2026

Champions: Finger schließen sich um den Griff (wo das Modell Finger hat), Dusty mit neuer Revolverhelden-Pose und sichtbarer linker Hand, das Menü zeigt die Champions von der Waffenseite.

### Pilot 0.10.14 – 17.11.2026

Die Champions halten jetzt die neuen Waffen aus Meshy in der Hand, mit eigener Heldenpose im Menü wie auf dem Heldenbild. Im Kampf ist die Waffe rechts neben dem Körper zu sehen.

### Pilot 0.10.13 – 17.11.2026

Alle zwölf Champions erscheinen jetzt überall mit ihren neuen 3D-Modellen, ohne Entwicklermodus. Die Testkarte steht immer unter Spielmodi bereit. Die Waffen der sieben Menschen sind noch Platzhalter, die echten folgen.

### Pilot 0.10.12 – 17.11.2026

Dschungelmond, Ozeanwelt und Kristallplanet haben jetzt auch eigene Brücken: Lianen und grüne Laternen, eine Schiffsreling mit Rettungsringen und leuchtende rosa Kristalle.

### Pilot 0.10.11 – 17.11.2026

Neue Brücken für die Planeten 6 bis 15: Jeder Planet hat jetzt seine eigene Brücke, vom Sturmriesen-Stahlgerüst bis zur Marmorbalustrade der Wolkenstadt.

### Pilot 0.10.10 – 17.11.2026

Zum Prüfen (nur mit Entwickler-Werkzeugen): neue 3D-Modelle für Iska, Brocken, Volta, Kalle, Margot, Lynx und Fritzi mit eigenen Waffen. Damit haben alle zwölf Champions ein neues Modell. Am besten in der Testkarte ausprobieren.

### Pilot 0.10.9 – 16.11.2026

Held aufleveln zeigt die neuen Fähigkeits-Motive. Zum Prüfen (nur mit Entwickler-Werkzeugen): neue 3D-Modelle für Fünkchen, Pip, Rollo und Nova im Kampf, am besten in der Testkarte ausprobieren.

### Pilot 0.10.8 – 16.11.2026

Testkarte für Entwickler unter Spielmodi: Level, Welle und bis zu drei Champions wählen, die Welle kommt immer wieder (zum Prüfen der neuen Schüsse). Freischalten: in den Einstellungen siebenmal auf die Versionsnummer tippen.

### Pilot 0.10.7 – 16.11.2026

Neue Kartenmotive für Mehr Schaden, Kritische Treffer, Feuer-Plasma und Energiekern. Die Arenen für Mehrspieler und Überleben sind neu: Die Gegner laufen jetzt über den Arenaboden und kommen aus dem Tunnel unter der Tribüne.

### Pilot 0.10.6 – 16.11.2026

Level 21–30 sind jetzt entspannt: Auch ohne Käufe gewinnt man dort fast immer, der große Schwierigkeitssprung kommt erst ab Level 31. Neue Schüsse: Brocken feuert eine echte Rakete mit Feuerstrahl und Rauchfahne, Volta einen gezackten Blitz und Fritzi echte Flammen.

### Pilot 0.10.5 – 11.11.2026

Alle Karten nach der Welle haben jetzt eigene Motive

### Pilot 0.10.4 – 11.11.2026

Kartenwahl verfeinert: Champion-Karte mit Heldenstufe, Stufen immer oben

### Pilot 0.10.3 – 11.11.2026

Neue Gegner in der Ozeanwelt: Blubberfisch, Krabbenpanzer und Tiefseekrake

### Pilot 0.10.2 – 10.11.2026

Neue Kartenwahl nach der Welle: kleine Karten mit Detailfeld

### Pilot 0.10.1 – 10.11.2026

Einheitliche Fußleiste auf allen Reitern, wie im Kampf-Bildschirm

### Pilot 0.10.0 – 10.11.2026

Dschungelmond mit eigenen Gegnern: Rankling, Blütenschnapper und Urwaldriese (Level 51–60)

### Pilot 0.9.9 – 09.11.2026

Booster-Symbole für Zeitlupe, Schutzkuppel und Munitionskiste; Booster-Knöpfe im Kampf zeigen den mitgenommenen Booster

### Pilot 0.9.8 – 09.11.2026

Hauptbildschirm: Ringplanet mit Ring rund um die Kugel

### Pilot 0.9.7 – 09.11.2026

Neuer Planet entdeckt: einmal vor jedem neuen Planeten, mit Entdecker-Geschenk (50 Edelsteine)

### Pilot 0.9.6 – 09.11.2026

Alle 15 Planeten in der neuen, geprüften Gestaltung (auch die ersten fünf), Brücken genau vermessen, kleinere Bilddateien

### Pilot 0.9.5 – 08.11.2026

Alle 10 neuen Planeten für Level 51–150 im Spiel: Dschungelmond, Ozeanwelt, Kristallplanet, Sturmriese, Schrottwelt, Wolkenstadt, Sporenwelt, Geistermond, Tempelplanet, Schwarzes Loch

### Pilot 0.9.4 – 06.11.2026

Level 51–150 auf 10 neuen Planeten (Bilder folgen), Heldenstufe bis 60, Basislager bis Stufe 25, Belohnung verdoppeln nach dem Sieg

### Pilot 0.9.3 – 05.11.2026

Balancing Level 1–50: Kommandozentrale begrenzt die Heldenstufe, Booster-Fenster mit Booster-Teilen, Heldentruhe für die Aufstellung, Kämpfe ab Level 21 neu abgestimmt

### Pilot 0.9.2 – 05.11.2026

Neuer Shop: Seiten zum Scrollen, Tagesangebote, Gratis-Truhe, Gold- und Edelstein-Shop

### Pilot 0.9.1 – 05.11.2026

Freiwillige Tipps (je einmal), kleinerer Link „Ohne Hilfe spielen“

### Pilot 0.9.0 – 05.11.2026

Tutorial für neue Spieler (startet auch nach „Spielstand zurücksetzen“)

### Pilot 0.8.9 – 05.11.2026

Spielen-Knopf mit Energielogo an der Zahl

### Pilot 0.8.8 – 05.11.2026

Energie-Symbol auf dem Spielen-Knopf sauber neben der Zahl

### Pilot 0.8.7 – 04.11.2026

Neues Munition-Fenster: sechs Module mit eigenen Symbolen, Stufen als Segmente, MAX in Gold

### Pilot 0.8.6 – 04.11.2026

Neue Heldenauswahl beim Kampfstart, neue Symbole für Luftangriff und Medipack

### Pilot 0.8.5 – 04.11.2026

MG-Leuchtspur dezenter, Fritzis Feuerkugeln mit anliegendem Flammenschweif

### Pilot 0.8.4 – 04.11.2026

MG-Kugeln von Iska als gut sichtbare Leuchtspur, Fritzi schießt Feuerkugeln statt eines Flammen-Dreiecks

### Pilot 0.8.3 – 04.11.2026

Zurück im Menü zeigt der Abenteuer-Pfad immer das aktuelle Level

### Pilot 0.8.2 – 04.11.2026

Gebäudefenster im Basislager nach dem neuen Entwurf (Knopf im Fenster, Werte mittig); neue Kampfeffekte dezenter als Standard

### Pilot 0.8.1 – 04.11.2026

Neue Kampfeffekte jetzt Standard, dezenter (kleiner, leicht durchsichtig); in den Einstellungen auf „Bisher“ umschaltbar

### Pilot 0.8.0 – 04.11.2026

Neue Kampfeffekte zum Testen (Einstellungen), Straße auf dem Abenteuer-Pfad durchgehend, X in den Spielmodi schließt wieder

### Pilot 0.7.9 – 04.11.2026

Basislager: Lager per Tipp auf die Blase einsammeln, ab 10 Champions alle Lager auf einmal

### Pilot 0.7.8 – 04.11.2026

Neues Fenster für gesperrte Champions: Rolle, Waffe, Stärke, Bedingung und Freischalten auf einen Blick

### Pilot 0.7.7 – 04.11.2026

Alle Gegner der Welten 1 und 2 im neuen Comic-Look: Schleimling, Schleimmutter, Krabbler, Brecher und Zombie-Koloss

### Pilot 0.7.6 – 04.11.2026

Deutlich flüssiger: Menü, Reiterwechsel, Basislager und Kampf

### Pilot 0.7.5 – 03.11.2026

Neue Heldenseite, Tech-Werft mit drei Forschungsbereichen und neues Talente-Raster

### Pilot 0.7.4 – 03.11.2026

Basislager läuft wieder flüssig, neuer Comic-Panzerkäfer mit sechs Beinen

### Pilot 0.7.3 – 03.11.2026

Neuer Battle Pass als Reise durchs All, neue Heldenbilder in den Menüs und auf dem Hauptbildschirm, Heldenköpfe mittig in den Karten

### Pilot 0.7.2 – 03.11.2026

Basislager neu wie im Entwurf: Übersicht mit allen Gebäuden, neues Gebäudefenster zum Bauen, Ausbauen und Abholen; neue Comic-Symbole in allen Menüs

### Pilot 0.7.1 – 03.11.2026

Neuer Abenteuer-Pfad im Comic-Stil, Arenen für Multiplayer, Tempo x1–x3 im Multiplayer, Helden-Seite scrollt, Basislager-Werte abgestimmt

### Pilot 0.7.0 – 03.11.2026

Multiplayer, neue Schlachtfelder, vier neue Champions, Basislager mit 30 Gebäuden, neuer Ladebildschirm und Dusty Jo als Comic-Held

### Pilot 0.6.1 – 02.11.2026

Tägliche Belohnung an die Spielwirtschaft angepasst

### Pilot 0.6.0 – 02.11.2026

Tägliche Belohnung mit 7-Tage-Kalender und Treue-Serie, Erfolgsmeldungen nach jedem Gewinn, neuer Kampf-Knopf

### Pilot 0.5.5 – 02.11.2026

Update-Hinweis im Menü wieder sichtbar

### Pilot 0.5.4 – 02.11.2026

Grafik Sparsam: ohne Stations-Inseln neben der Brücke

### Pilot 0.5.3 – 02.11.2026

Schwebende Stations-Inseln und Felsbrocken neben der Brücke wie im Mockup

### Pilot 0.5.2 – 02.11.2026

Belohnungsfenster nach Sieg und Niederlage wie im Mockup, Level 21-50 neu abgestimmt

### Pilot 0.5.1 – 02.11.2026

Heldenwahl und Karten nach der Welle ohne Überlappen, höchstens 3 Helden, Helden schauen zu den Gegnern

### Pilot 0.5.0 – 01.11.2026

Neues Aussehen wie in den Mockups: Menü, Kampf mit Plasma und Energiekern, Karten nach jeder Welle, animierter Ladebildschirm

### Pilot 0.4.3 – 01.11.2026

Start- und Verstärkungs-Helden, Kurve ab Level 21 nachgeschärft

### Pilot 0.4.2 – 31.10.2026

Belohnungen neu abgestimmt: mehr Gold, Trostpreis bei Niederlage, Heldentruhe wächst mit

### Pilot 0.4.1 – 31.10.2026

Schwierigkeitskurve für Level 11-50 abgestimmt, Heldenstufen stärker

### Pilot 0.4.0 – 31.10.2026

50 Level in 10 Welten, Superfähigkeiten, Belohnungs-Effekte, Testkonten, Aufwertbar-Hinweise, neues Kampf-Menü

### Pilot 0.3.4 – 31.10.2026

Updates kommen jetzt über GitHub Releases
