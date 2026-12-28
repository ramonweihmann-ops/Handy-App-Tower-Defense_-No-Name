# Modus „Challenge“ – Konzept (Entwurf 21.12.2026, eingebaut 22.12.2026)

**Stand 22.12.2026:** Mockup und Talentsterne 3/6/9 sind vom Nutzer freigegeben, der Modus ist im Spiel
(`game/scripts/challenge_data.gd`, `Save.challenge_*`, `ui/screens/challenge_board.gd`, `ui/challenge_result.gd`,
`main.start_challenge`; Prüfung `--challengecheck`). Das Gegnerleben je Planet ist im Labor
abgestimmt und vom Nutzer am 23.12.2026 freigegeben (Abschnitt 3, <https://claude.ai/artifact/LB7ACdsf6DUmbmmCyBeYmJ>, privat).
Die Abschnitte 1 bis 6 beschreiben den gebauten Stand, Entscheidungen stehen in Abschnitt 7.

Wunsch des Nutzers vom 21.12.2026: ein neuer Modus **Challenge** mit **drei Kisten pro Planet** (einfach, mittel,
schwer). Belohnung sind Talentsterne und mehr. Erst wer auf einem Planeten mindestens **mittel** geschafft hat, schaltet beim
nächsten Planeten **einfach** frei.

Verwandt: `docs/TRUHENMODUS.md` (Entwurf 22.11., Stufen leicht/mittel/schwer, nie eingebaut). Die Challenge ersetzt
diesen Entwurf als einfachere, planetengebundene Fassung; Ideen daraus sind unten übernommen und markiert.

---

## 1. Grundidee

- Einstieg ist die Karte **Challenge** im Fenster „Spielmodi“ (zwischen Multiplayer und Überleben).
- Der Bildschirm zeigt die **16 Planeten** untereinander, jeder mit **drei Kisten**: Bronze = einfach,
  Silber = mittel, Gold = schwer.
- Jede Kiste ist **ein Kampf** auf dem Schlachtfeld des Planeten, mit seinen Monstern, Feature-Monstern und dem
  Boss des Planeten am Ende.
- Eine Kiste öffnet sich beim **ersten Sieg** und gibt ihre Belohnung einmal. Danach bleibt sie offen und kann
  erneut gespielt werden; dann gibt es nur Gold wie nach einem gewöhnlichen Sieg.

## 2. Freischaltung (Kette)

| Kiste | wird spielbar, wenn … |
|---|---|
| Planet 1 einfach | der Planet im Abenteuer geschafft ist (Level 10 gewonnen) |
| mittel | einfach auf demselben Planeten geschafft |
| schwer | mittel auf demselben Planeten geschafft |
| Planet N+1 einfach | **mittel auf Planet N geschafft** und Planet N+1 im Abenteuer geschafft |

- Damit läuft die Challenge immer hinter dem Abenteuer her und nimmt niemandem die Neugier auf neue Planeten.
- „Schwer“ ist für den Fortschritt **nie Pflicht**: Wer nur einfach und mittel schafft, kommt trotzdem bis Planet 16.
  So bleibt die Regel vom 18.12. gewahrt (Nichtzahler dürfen nie feststecken).
- Gesperrte Kisten zeigen ein Schloss und den Grund („Schaffe zuerst *mittel* auf der Eiswelt“).

## 3. Schwierigkeit

Die Gegner richten sich nach dem **Planeten**, nicht nach dem eigenen Fortschritt: So ist eine Kiste eine echte
Herausforderung, die man später mit stärkeren Helden leichter schafft.

| Kiste | Wellen | Gegnerleben | Besonderes |
|---|---|---|---|
| einfach | 6 | je Planet aus dem Labor (`ChallengeData.HP` × `TUNE`) | – |
| mittel | 7 | höher als einfach | bis zu zwei Feature-Monster je Welle |
| schwer | 8 | höher als der Boss des Planeten im Abenteuer | Boss mit Wutphase von Anfang an |

Vorgaben des Nutzers vom 22.12.2026, gemessen mit Helden, die gerade auf diesem Planeten sind:

- **einfach:** gut schaffbar, auch für Nichtzahler.
- **mittel:** für Nichtzahler beim zweiten oder dritten Versuch, nicht unbedingt beim ersten.
- **schwer:** wirklich schwer. Auch Bezahler und Highpayer schaffen höchstens 40 bis 50 %; schwerer als das
  Boss-Level, mit dem der Planet im Abenteuer endet.
- **überlevelt:** Wer im Abenteuer schon auf Planet 8 ist und Planet 1 spielt, soll auch mittel und schwer schaffen.

Zielwerte im Labor (erster Versuch): einfach 80 % und mittel 45 % für `sparsam`, schwer 42 % für `zahlend`.

Ergebnis vom 23.12.2026 (1.803 Kämpfe mit Helden, die gerade auf dem Planeten sind; Werte in `ChallengeData.TUNE`):

| Kiste | Nichtzahler | Bezahler mit Prime | Highpayer |
|---|---|---|---|
| einfach | 80 % | 91 % | 97 % |
| mittel | 46 % | 67 % | 93 % |
| schwer | 5 % | 12 % | 43 % |

Das sind berechnete Quoten über alle 16 Planeten. Der letzte Kontrolllauf (576 dieser Kämpfe) lief noch mit etwas niedrigeren
Werten für schwer: Highpayer gewannen dort 58 %, deshalb ist schwer auf acht Planeten danach um 6 bis 24 % angehoben worden.
Mit Helden, die 60 Level weiter sind, gewannen Nichtzahler 63 von 66 Kämpfen auf mittel und schwer.

**Nachgestellt am 27.12.2026:** Eine Nachmessung mit 512 Kämpfen auf allen 16 Planeten ergab für mittel nur 34 % (Nichtzahler)
statt der berechneten 46 %; schwer lag mit 41 % (Highpayer) richtig. Seitdem ist das Gegnerleben auf mittel ab Planet 3 um 2 bis
18 % niedriger, auf schwer bei Planet 3, 4 und 13 um 9 bis 15 % niedriger und bei Planet 9 um 10 % höher. Gegenprobe mit 320 Kämpfen: mittel
46 % (118/256), die vier geänderten schweren Kisten 45 % (29/64). Planet 6, 10 und 12 sind auf mittel eher hart (25 bis 31 %).
„Neu mischen“ macht die Challenge nicht messbar leichter.

- Kein Rückenwind in der Challenge; er gehört zum Abenteuer, damit dort niemand feststeckt.
- Alle spielen nach denselben sichtbaren Regeln. Das Spiel macht nichts heimlich schwerer für Nichtzahler
  (siehe `docs/TRUHENMODUS.md`, Abschnitt 3: Store-Regeln und EU-Recht).

## 4. Kosten je Versuch

**5 Energie** wie ein Abenteuer-Level, keine neue Währung.

## 5. Belohnungen

**Entschieden am 22.12.2026: 3, 6 und 9 Talentsterne.** Einmalig beim ersten Sieg, L = letztes Level des Planeten:

| Kiste | Talentsterne | Gold | Heldenkarten | dazu |
|---|---|---|---|---|
| einfach | 3 | 2 × Sieg-Gold (800 + 80 L) | 1 × Sieg-Karten | – |
| mittel | 6 | 3 × | 2 × | 10 Booster-Teile |
| schwer | 9 | 5 × | 3 × | 25 Edelsteine |

- Die Karten gehen gleichmäßig an die Champions des Kampfes.
- Zusammen 18 Talentsterne je Planet und 288 über alle 16 Planeten. Das Abenteuer gibt für die ersten Siege in
  160 Leveln 480 (3 beim ersten Sieg, 1 bei jedem weiteren). Alle 12 Talente voll kosten 60 Sterne, ein Gebäude von
  Stufe 5 auf 25 weitere 190.

## 6. Bildschirme

Freigegebenes Mockup: <https://claude.ai/artifact/3qVZBkjqbE1SX4Ud1jCZPi> (privat).

1. **Challenge-Übersicht:** Planeten-Liste mit je drei Kisten (zu, spielbar, geschafft), Fortschritt „12 / 48“.
2. **Kisten-Fenster:** Planet, Stufe, Gegner-Vorschau (Monster, Feature-Monster, Boss), Belohnung, Knopf „Starten“.
3. **Sieg:** Kiste springt auf, Belohnung, Hinweis auf die nächste freigeschaltete Kiste.
4. **Gesperrt:** Hinweis, was zuerst zu schaffen ist.

## 7. Entscheidungen und Offenes

| Frage | Stand |
|---|---|
| Einstieg | Karte im Fenster „Spielmodi“ (Mockup freigegeben 22.12.) |
| Erste Kiste | nach Level 10 im Abenteuer |
| Kosten | 5 Energie je Versuch |
| Wiederholen | erlaubt, dann nur Gold |
| Rückenwind | nein |
| Planeten-Abzeichen für alle drei Kisten | im Spiel seit 22.12.2026, vom Nutzer am Prüfbild freigegeben. Bilder von ChatGPT (`Vorlage_Raw/Challenge_Kisten_v1/entwurf`), eingelesen mit `tools/challenge/kisten.py`, gezeichnet mit `ChallengeBoard.draw_chest` |
| Rangliste für „schwer“ | nicht gebaut, bräuchte den Server |
| „Was ist neu?“ und Hinweis auf die Challenge | freigegeben und eingebaut am 22.12. (Abschnitt 8) |

## 8. „Was ist neu?“ und der Hinweis

Freigegebenes Mockup: <https://claude.ai/artifact/FYHignf7a8cWsXLryk4Tku> (privat).

- **Update-Fenster** (`NewsBoard`): einmal je Update beim ersten Öffnen des Menüs, nur für Spieler, die das Spiel schon
  vorher hatten. Das Tagesangebot kommt an diesem Start nicht, sondern bei der nächsten Rückkehr ins Menü. Noch einmal
  lesen: Einstellungen, Zeile „Was ist neu?“.
- **Hinweis** (Tutorial-Tipp `challenge`): zeigt auf „Modi“, sobald Level 10 gewonnen ist und noch keine Kiste gespielt
  wurde. Höchstens zweimal, wegtippbar mit „Alles klar“. Wer „Ohne Hilfe spielen“ gewählt hat, bekommt ihn nicht.
- **Spielmodi:** Die Karte „Challenge“ trägt das Schild „NEU“, bis die erste Kiste gespielt wurde.
- **Beim nächsten Update:** in `game/scripts/ui/screens/news_board.gd` `ID` ändern und `ENTRIES` neu schreiben.
- Prüfung: `--newscheck` (in `scripts/test.sh`).
