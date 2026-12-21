# Modus „Challenge“ – Konzept (Entwurf 21.12.2026)

Wunsch des Nutzers vom 21.12.2026: ein neuer Modus **Challenge** mit **drei Kisten pro Planet** (einfach, mittel,
schwer). Belohnung sind Talentsterne, der weitere Inhalt ist noch offen. Erst wer auf einem Planeten mindestens **mittel** geschafft hat, schaltet beim
nächsten Planeten **einfach** frei. Heute nur das Konzept; das Mockup für den Einbau folgt am 22.12.

Verwandt: `docs/TRUHENMODUS.md` (Entwurf 22.11., Stufen leicht/mittel/schwer, nie eingebaut). Die Challenge ersetzt
diesen Entwurf als einfachere, planetengebundene Fassung; Ideen daraus sind unten übernommen und markiert.
Offene Fragen an den Nutzer sind mit **❓** markiert.

---

## 1. Grundidee

- Im Hauptmenü ein eigener Knopf **Challenge** (neben Abenteuer, Überleben, Mehrspieler) ❓
- Der Bildschirm zeigt die **16 Planeten** untereinander, jeder mit **drei Kisten**: Bronze = einfach,
  Silber = mittel, Gold = schwer.
- Jede Kiste ist **ein Kampf** auf dem Schlachtfeld des Planeten, mit seinen Monstern, Feature-Monstern und dem
  Boss des Planeten am Ende.
- Eine Kiste öffnet sich beim **ersten Sieg** und gibt ihre Belohnung einmal. Danach bleibt sie offen und kann zum
  Üben erneut gespielt werden (kleine Wiederholungs-Belohnung ❓).

## 2. Freischaltung (Kette)

| Kiste | wird spielbar, wenn … |
|---|---|
| Planet 1 einfach | der Planet im Abenteuer geschafft ist (Level 10 gewonnen) ❓ |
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

| Kiste | Gegnerleben (Vorschlag) | Wellen | Besonderes |
|---|---|---|---|
| einfach | wie das letzte Level des Planeten (z. B. Level 20 bei der Eiswelt) | 6 | – |
| mittel | +25 % | 7 | Feature-Monster in jeder Welle |
| schwer | +60 % | 8 | Boss mit Wutphase von Anfang an ❓ |

Zielquoten für das Balance-Labor (erster Versuch, beim Erreichen des Planeten im Abenteuer):

| Gruppe | einfach | mittel | schwer |
|---|---|---|---|
| Nichtzahler (`sparsam`) | ≥ 60 % | ≥ 33 % | darf meist scheitern |
| Bezahler (`durchschnitt`) | ≥ 85 % | 55–75 % | 20–40 % |
| Highpayer (`zahlend`) | 100 % | ≥ 85 % | 60–90 % |

- Kein Rückenwind in der Challenge ❓ (Rückenwind gehört zum Abenteuer, damit dort niemand feststeckt).
- Alle spielen nach denselben sichtbaren Regeln. Das Spiel macht nichts heimlich schwerer für Nichtzahler
  (siehe `docs/TRUHENMODUS.md`, Abschnitt 3: Store-Regeln und EU-Recht).

## 4. Kosten je Versuch

Vorschlag: **5 Energie** wie ein Abenteuer-Level ❓. Alternative aus dem Truhenmodus: eigene Schlüssel
(2 am Tag gratis, +1 per Werbung).

## 5. Belohnungen

**Entschieden am 21.12.2026: Die Kisten geben Talentsterne**, gestaffelt mit 1, 2 und 3 Stück. Bisher gibt es sie nur im Alchemielabor der Basis, im Battle Pass, im Event,
am Glücksrad und im Shop, aber in **keinem Kampfmodus**. Die Challenge wäre der erste Modus, in dem man sie
erspielt. Die übrigen Inhalte sind noch Vorschlag ❓:

| Kiste | Inhalt (Vorschlag) |
|---|---|
| Bronze (einfach) | Gold, Heldenkarten, 1 Talentstern |
| Silber (mittel) | mehr Gold, Heldenkarten, 2 Talentsterne, Booster-Teile |
| Gold (schwer) | viel Gold, Karten eines Wunsch-Champions, 3 Talentsterne, Edelsteine |

- Zusammen sind das 6 Talentsterne je Planet, 96 über alle 16 Planeten, jede Kiste nur einmal.
  Zum Vergleich: Alle 12 Talente voll kosten 60 Sterne, ein Gebäude von Stufe 5 auf 25 weitere 190. Die Sterne haben
  also genug Verwendung, machen Spieler aber stärker: vor dem Einbau im Balance-Labor messen.
- Alle drei Kisten eines Planeten geschafft: **Planeten-Abzeichen** am Planeten im Abenteuer ❓
- Bei 16 Planeten × 3 Kisten gibt es zusammen 48 Kisten. Die Gesamtmenge stimmen wir mit `scripts/economy-sim.py` ab,
  damit Heldenkarten und Talentsterne die Balance nicht kippen.

## 6. Bildschirme für das Mockup (22.12.)

1. **Challenge-Übersicht:** Planeten-Liste mit je drei Kisten (zu, spielbar, geschafft), Fortschritt „12 / 48“.
2. **Kisten-Fenster:** Planet, Stufe, Gegner-Vorschau (Monster, Feature-Monster, Boss), Belohnung, Knopf „Starten“.
3. **Sieg:** Kiste springt auf, Belohnung, Hinweis auf die nächste freigeschaltete Kiste.
4. **Gesperrt:** Hinweis, was zuerst zu schaffen ist.

## 7. Offene Fragen ❓

1. Eigener Knopf im Hauptmenü oder als Teil des Abenteuers (Kisten direkt an den Planeten)?
2. Freischaltung von Planet 1 einfach: nach Level 10 im Abenteuer?
3. Kosten: Energie (5) oder eigene Schlüssel?
4. ~~Talentsterne als Belohnung?~~ Ja (21.12.2026). Offen: die übrigen Inhalte der Kisten in Abschnitt 5.
5. Wiederholen nach dem Sieg erlaubt, und mit welcher Belohnung?
6. Rückenwind in der Challenge: nein (Vorschlag) oder ja?
7. Soll „schwer“ eine eigene Rangliste (schnellster Sieg) bekommen? Das bräuchte den Server.
