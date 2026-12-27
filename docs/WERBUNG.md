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
| Neu mischen (Starthelden oder Karten) | einmal je Kampf frei, danach höchstens 2 Videos je Kampf; nur Abenteuer und Challenge. Mehrspieler, Überleben und Weltraumschlacht: nur das freie (Rangliste, Liga). Abgebrochenes Video: nichts verbraucht. Ohne Werbung oder ohne beantwortete Altersfrage: nur das freie. Code: `game/scripts/reroll.gd` |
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

## Stand

- 23.12.2026: Bau mit Werbung auf GitHub klappt, Googles Bibliothek ist vollständig enthalten (135 MB statt 129 MB).
- 23.12.2026: Vom Nutzer auf dem Handy mit „Werbetest“ geprüft: Einwilligung, freiwilliges Video und Pflichtwerbung
  funktionieren (Googles Testanzeigen).

## Googles Regeln, geprüft am 23.12.2026

| Regel | Bei uns |
|---|---|
| Vollbildwerbung nur an natürlichen Pausen, z. B. nach einem Level | ja: zwischen Kampfende und Beute |
| nie beim Start der App, beim Beenden oder zu Beginn eines Levels | ja |
| höchstens eine Vollbildanzeige auf zwei Aktionen | ja: nach jedem zweiten Kampf |
| nach 15 Sekunden schließbar (Ausnahme: freiwillige Videos) | Sache von Googles Anzeige |
| Videos gegen Belohnung nur freiwillig, Belohnung vorher genannt | ja |
| Neue Apps brauchen `app-ads.txt` auf der Entwickler-Website | vorbereitet, siehe unten |
| Volle Werbung erst, wenn die App im Store steht, in AdMob verknüpft und geprüft ist (meist 2–3 Tage) | offen |

Folge: Im geschlossenen Test bringt echte Werbung kaum etwas ein, und Tester könnten durch Antippen das Konto gefährden.
Vorschlag: Tester sehen nur Googles Testanzeigen, echte Werbung kommt mit der öffentlichen Veröffentlichung.

## Jugendliche: Altersfrage (Fassung A, freigegeben und eingebaut am 23.12.2026)

Mockup: https://claude.ai/artifact/FDY33fLcjebTq46p1aaYrq. Fenster: `game/scripts/ui/age_board.gd`.

- Pip fragt einmal im Menü, sobald Level 5 frei ist (oder vor dem ersten freiwilligen Video): „Unter 18“ oder „18 oder
  älter“. Beide Knöpfe sehen gleich aus. Gespeichert wird nur diese Antwort, nur auf dem Gerät.
- **Unter 18:** Werbung ohne persönlichen Zuschnitt und ohne Werbe-ID (`tag_for_under_age_of_consent`).
- **Ab 18:** Googles Einwilligungsfenster.
- **Keine Antwort:** keine Werbung; beim nächsten Mal im Menü fragt Pip wieder.
- Ändern: Einstellungen → „Altersangabe“. Schon geladene Anzeigen werden dann verworfen und passend neu geladen.
- Belohnungen und Häufigkeit der Werbung sind für alle gleich.
- Ist im Menü gerade ein Fenster oder eine Belohnungsfeier offen, kommt die Frage gleich danach.

Damit immer eine Anzeige bereitliegt (`AdsGoogle.refresh`): Beim Besuch im Menü und bei der Rückkehr ins Spiel werden fast
verfallene Anzeigen (ab 44 von 55 Minuten) erneuert, und nach einem Fehlschlag wird nach 30 Sekunden neu geladen, statt die
lange Pause (bis 10 Minuten) abzuwarten.

Noch auf dem Handy zu prüfen: Ob Google bei „Unter 18“ in der EU wirklich Anzeigen ausliefert. Meldet Google „Einwilligung
nötig“, zeigt das Spiel vorsichtshalber keine Werbung. Googles neuere Einstellung `AgeRestrictedTreatment.TEEN` reicht unser
Baustein (5.1.0) noch nicht durch.

## Reihenfolge zum Einschalten

1. Altersfrage auf dem Handy prüfen (neue Test-App „Werbetest“), beide Antworten.
2. Datenschutzseite auf Teil C umstellen (`docs/store/DATENSCHUTZ_ENTWURF.md`), am selben Tag wie Schritt 3.
3. Play Console: „Enthält Werbung“, Werbe-ID, Datensicherheit Fassung 3 (`docs/store/DATENSICHERHEIT_UND_ALTER.md`);
   im Store-Text den Satz „Keine Werbung.“ streichen.
4. Ausgabe mit Werbung und Googles Testanzeigen an die Tester.
5. `app-ads.txt` in das Projekt `wormholeheroes.github.io` legen, sodass sie unter
   `https://wormholeheroes.github.io/app-ads.txt` steht, und diese Website im Store-Eintrag als Entwickler-Website
   eintragen. Inhalt vorher in AdMob vergleichen (Apps → Alle Apps → app-ads.txt):
   `google.com, pub-6138969095510032, DIRECT, f08c47fec0942fa0`
6. Nach der öffentlichen Veröffentlichung: App in AdMob mit dem Store verknüpfen und Googles Prüfung abwarten.
7. Erst mit ausdrücklichem OK des Nutzers: `OWN_LIVE` in `ads_google.gd` auf `true`, neue Ausgabe bauen.

## Was in Google AdMob angelegt ist (erledigt 22.12.)

1. **Apps → App hinzufügen → Android.** Ist das Spiel im Play Store noch nicht öffentlich zu finden, „Nein“ wählen und den Namen von Hand eintragen. Mit dem Store verknüpfen lässt es sich später.
2. **Anzeigenblöcke → Anzeigenblock hinzufügen → Interstitial.** Name: `Pflichtwerbung nach dem Kampf`.
3. **Noch einmal hinzufügen → Mit Prämie.** Name: `Freiwilliges Video`. Prämie: Betrag 1, Artikel `Belohnung`. Serverseitige Überprüfung leer lassen.
4. **App-ID und die beiden Block-IDs** notieren (Form `ca-app-pub-…`). Sie sind kein Geheimnis.
5. **Datenschutz und Mitteilungen:** die Mitteilung für Europa (DSGVO) anlegen.

Bis zum Einschalten benutzt das Spiel nur Googles Testanzeigen. Auf echte eigene Anzeigen nie selbst tippen, sonst kann Google das Konto sperren.
