# Nächstes Update: Texte (Stand 26.12.2026)

Noch nicht veröffentlicht. Der ausführliche Text steht im Spiel: `game/scripts/ui/screens/news_board.gd` („Was ist neu?“).
Kommt bis zum Bundle noch etwas dazu, alle drei Texte ergänzen. Danach diese Datei für das übernächste Update leeren.

## Google Play, Versionshinweise (499 von 500 Zeichen)

```
Neu: Weltraumschlacht ab Level 30. Lauf mit dem Finger durch die Arena, Monster kommen von allen Seiten, am Ende wartet der Boss.
• 11 Helden, 9 Bosse, jeder mit eigenen Angriffen
• Monster, die schießen oder losrasen
• 3 Arenen, 3 Schwierigkeiten
• Kometen-Liga von Bronze bis Legende
• x2-Tempo, 2 Läufe am Tag frei

Angepasst: Bilder bis zum Bildschirmrand, neuer Zurückpfeil, neues Logo für Überleben.

Repariert: Knöpfe im Shop führten zum falschen Angebot, weißer Kasten bei gesperrten Helden.
```

## Hinweis in der App (`docs/pilot/play.json` erst nach der Freigabe bei Google; `release.json` erst zum Bau, startet ihn)

```
Neu: Weltraumschlacht ab Level 30. Lauf mit dem Finger durch die Arena, Monster kommen von allen Seiten, am Ende wartet der Boss. 11 Helden und 9 Bosse mit eigenen Angriffen, Monster, die aus der Ferne schießen oder auf dich zurasen, 3 Arenen, 3 Schwierigkeiten, Kometen-Liga von Bronze bis Legende, x2-Tempo, 2 Läufe am Tag frei. Angepasst: Startkarte, Basis und Spielmodi füllen den ganzen Bildschirm. Neuer Zurückpfeil, neues Logo für Überleben. Hinweis auf neue Versionen auch bei der Rückkehr ins Spiel. Repariert: Einige Knöpfe im Shop führten zum falschen Angebot, weißer Kasten bei gesperrten Helden.
```

Im Pilot dazu wie bisher: „Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro.“

## Nicht erwähnt

- Werbung und Altersfrage: bleiben in der Ausgabe für Spieler aus, bis der Nutzer sie freigibt. Wird vorher
  eingeschaltet, gehört beides in alle drei Texte (und „Keine Werbung.“ aus dem Store-Text).

## Gebaut am 26.12.2026 (Pilot 0.10.73, Google Play 1.0.7)

Pilot 0.10.73 (Code 518067) ist veröffentlicht. Bundle 1.0.7 (Code 518066) liegt am Lauf 51989517662 bis 09.01.2027,
mit dem Upload-Schlüssel signiert, ohne Werbung. Schritte 1 und 2 sind erledigt, offen sind 3 und 4:

1. `release.json` durch diese Zeile ersetzen und hochladen (startet „Android-Release“ für den Pilot):

```
{"name": "0.10.73", "notes": "Neu: Weltraumschlacht ab Level 30. Lauf mit dem Finger durch die Arena, Monster kommen von allen Seiten, am Ende wartet der Boss. 11 Helden und 9 Bosse mit eigenen Angriffen, Monster, die aus der Ferne schießen oder auf dich zurasen, 3 Arenen, 3 Schwierigkeiten, Kometen-Liga von Bronze bis Legende, x2-Tempo, 2 Läufe am Tag frei. Angepasst: Startkarte, Basis und Spielmodi füllen den ganzen Bildschirm. Neuer Zurückpfeil, neues Logo für Überleben. Hinweis auf neue Versionen auch bei der Rückkehr ins Spiel. Repariert: Einige Knöpfe im Shop führten zum falschen Angebot, weißer Kasten bei gesperrten Helden. Testphase: Alle Käufe sind geschenkt, tippe im Shop einfach auf einen Preis in Euro."}
```

2. „Android-Play“ mit `version` = `1.0.7` starten, ohne `app_id` und ohne `werbung`; Bundle prüfen lassen.
3. Bundle hochladen (Nutzer), Versionshinweise von oben einfügen, Beschreibung aus `STORE_TEXTE.md` übernehmen.
4. Nach der Freigabe bei Google: `docs/pilot/play.json` mit Code, `1.0.7` und dem Hinweis von oben, Eintrag in
   `docs/GOOGLE_PLAY.md`, danach diese Datei leeren.

## Schon für das Update danach (nach 1.0.7, nicht im Bundle vom 26.12.2026)

- Heldenauswahl beim Kampfstart: Die drei angebotenen Helden bleiben gleich, bis ein Kampf wirklich beginnt. Wer
  zurück ins Menü geht, bekommt die Energie wieder, aber keine neuen Helden.
  Textvorschlag: „Angepasst: Gehst du in der Heldenauswahl zurück ins Menü, warten dieselben Helden auf dich.“
- Repariert: Im Kartenfenster lief bei langen Heldennamen „Plätze 0/3“ in den Namen hinein.
