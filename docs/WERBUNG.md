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
| Gratis-Heldenkarte im Shop | 1× am Tag; solange keine Werbung eingebaut ist, gibt es die Karte ohne Video |

Geschenkte Käufe der Testphase schalten die Pflichtwerbung ebenfalls ab, aber nur solange `MetaData.GIFT_PHASE` gilt.

## Aufbau

- `game/scripts/ad_rules.gd`: Regeln und Spielstand (`Save.data["ads"]`), ohne Anzeige.
- `game/scripts/ads.gd`: Ablauf. `Ads.on` ist aus; an geht es mit dem Export-Merkmal `werbung` oder dem Startschalter `--werbung`.
- `game/scripts/ui/ad_window.gd`: Ankündigung und Testanzeige ohne Netz. `ui/ad_button.gd`: gelber Videoknopf.
- `game/scripts/ads_google.gd`: echte Anzeigen von Google. Fragt zuerst die Einwilligung ab (im Menü, sobald Level 5 frei
  ist), lädt dann je eine Anzeige vor. Bleibt etwas aus, geht das Spiel spätestens nach 8 Sekunden weiter. Inhalte
  höchstens Stufe „PG“. Ist eine Einwilligung nötig, steht in den Einstellungen die Zeile „Einwilligung für Werbung“.
- `game/addons/ads_google/`: Googles Bibliothek für Android, nur in Bauten mit Werbung. Die beiden `.aar`-Dateien stammen
  aus github.com/poingstudios/godot-admob-plugin, Version 5.1.0 (Paket `android-template-v4.7.2.zip`, SHA-256
  `f7fdf644d50c0e231d8f02ae044057e489d0bcafcf50e908a4858477e7ee05ee`, MIT). Der Rest jenes Moduls fehlt mit Absicht, weil er
  beim Öffnen des Projekts selbst Dateien nachlädt.
- Bau mit Werbung: GitHub Actions „Android-Play“ mit Haken „Mit Werbung“ (oder `ADS_LIB=1 scripts/build-play.sh`). Ohne
  den Haken prüft `scripts/check-play-build.sh`, dass nichts von Googles Werbung enthalten ist.
- Test auf dem Handy: denselben Bau mit `app_id` = `com.wormholeheroes.game.werbetest` starten. Am Lauf liegt dann
  „werbetest-apk“: eine eigene App „Werbetest“, die neben dem richtigen Spiel installiert wird und nichts daran ändert.
- Prüfung: `--werbungcheck` (in `scripts/test.sh`). Bilder: `--werbung --menushot=bild.png,niederlage|werbung|werbung:anzeige|energie`.

## Noch offen

1. ~~Erster Bau mit Werbung auf GitHub.~~ Erledigt am 23.12.2026: Der Bau klappt, Googles Bibliothek ist vollständig
   enthalten (135 MB statt 129 MB).
2. Googles Testanzeigen und das Einwilligungsfenster auf einem echten Handy prüfen.
3. Erst zum Einschalten: `OWN_LIVE` in `ads_google.gd` auf `true`. Die eigenen Kennungen sind eingetragen (22.12.), bis
   dahin lädt das Spiel nur Googles Testanzeigen.
4. Datenschutztext, Angaben zur Datensicherheit, Werbe-ID und „Enthält Werbung“ in der Play Console anpassen.
5. Werberegeln von Google vor dem Einschalten noch einmal lesen.

## Was in Google AdMob angelegt ist (erledigt 22.12.)

1. **Apps → App hinzufügen → Android.** Ist das Spiel im Play Store noch nicht öffentlich zu finden, „Nein“ wählen und den Namen von Hand eintragen. Mit dem Store verknüpfen lässt es sich später.
2. **Anzeigenblöcke → Anzeigenblock hinzufügen → Interstitial.** Name: `Pflichtwerbung nach dem Kampf`.
3. **Noch einmal hinzufügen → Mit Prämie.** Name: `Freiwilliges Video`. Prämie: Betrag 1, Artikel `Belohnung`. Serverseitige Überprüfung leer lassen.
4. **App-ID und die beiden Block-IDs** notieren (Form `ca-app-pub-…`). Sie sind kein Geheimnis.
5. **Datenschutz und Mitteilungen:** die Mitteilung für Europa (DSGVO) anlegen.

Bis zum Einschalten benutzt das Spiel nur Googles Testanzeigen. Auf echte eigene Anzeigen nie selbst tippen, sonst kann Google das Konto sperren.
