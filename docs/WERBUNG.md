# Werbung

Stand: 22.12.2026. Vorbereitet und **für Spieler aus**. Eingeschaltet wird sie erst nach Freigabe durch den Nutzer.

## Regeln (vom Nutzer am 22.12.2026 entschieden)

| Punkt | Regel |
|---|---|
| Pflichtwerbung | ab Level 25, nach jedem zweiten Kampf; Siege, Niederlagen und Challenge zählen |
| Zeitpunkt | zwischen Kampfende und Belohnung, nie vor einem Level und nie beim Öffnen der App |
| Abbruch | zählt mit, wenn der Kampf mindestens 60 Sekunden lief; gezeigt wird erst nach dem nächsten beendeten Kampf |
| Ohne Werbung | Mehrspieler, Überleben, Testkarte |
| Abschalten | jeder Kauf ab 1,99 € schaltet die Pflichtwerbung dauerhaft ab |
| Kein Netz | es geht sofort weiter, ohne Strafe |

Freiwillige Videos bleiben für alle, auch nach einem Kauf, und setzen den Zähler der Pflichtwerbung zurück:

| Video | Menge |
|---|---|
| Belohnung verdoppeln (Sieg) | 5× am Tag, mit Prime ohne Video |
| Energie zurück (Niederlage) und Energie auffüllen | zusammen 3× am Tag, je +5 Energie |
| Talent ohne Stern | 3× am Tag |

Geschenkte Käufe der Testphase schalten die Pflichtwerbung ebenfalls ab, aber nur solange `MetaData.GIFT_PHASE` gilt.

## Aufbau

- `game/scripts/ad_rules.gd`: Regeln und Spielstand (`Save.data["ads"]`), ohne Anzeige.
- `game/scripts/ads.gd`: Ablauf. `Ads.on` ist aus; an geht es mit dem Export-Merkmal `werbung` oder dem Startschalter `--werbung`.
- `game/scripts/ui/ad_window.gd`: Ankündigung und Testanzeige ohne Netz. `ui/ad_button.gd`: gelber Videoknopf.
- Eine echte Anzeigenquelle ersetzt `Ads.inst.source` und braucht `ready(art)` und `show_ad(art, fertig)`.
- Prüfung: `--werbungcheck` (in `scripts/test.sh`). Bilder: `--werbung --menushot=bild.png,niederlage|werbung|werbung:anzeige|energie`.

## Noch offen

1. Google-Modul für Godot einbinden, nur in Bauten mit Werbung. Die normalen Ausgaben dürfen es nicht enthalten.
2. Google-Testanzeigen auf einem echten Handy prüfen.
3. Einwilligung (EU) vor der ersten Anzeige abfragen und in den Einstellungen änderbar machen.
4. Datenschutztext, Angaben zur Datensicherheit und „Enthält Werbung“ in der Play Console anpassen.
5. Werberegeln von Google vor dem Einschalten noch einmal lesen.

## Was in Google AdMob anzulegen ist

1. **Apps → App hinzufügen → Android.** Ist das Spiel im Play Store noch nicht öffentlich zu finden, „Nein“ wählen und den Namen von Hand eintragen. Mit dem Store verknüpfen lässt es sich später.
2. **Anzeigenblöcke → Anzeigenblock hinzufügen → Interstitial.** Name: `Pflichtwerbung nach dem Kampf`.
3. **Noch einmal hinzufügen → Mit Prämie.** Name: `Freiwilliges Video`. Prämie: Betrag 1, Artikel `Belohnung`.
4. **App-ID und die beiden Block-IDs** notieren (Form `ca-app-pub-…`). Sie sind kein Geheimnis, stehen aber erst beim Einschalten im Spiel.
5. **Datenschutz und Mitteilungen:** die Mitteilung für Europa (DSGVO) anlegen.

Bis zum Einschalten benutzt das Spiel nur Googles Testanzeigen. Auf echte eigene Anzeigen nie selbst tippen, sonst kann Google das Konto sperren.
