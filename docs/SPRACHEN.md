# Sprachen – Regeln, Glossar, Stand

Quelltexte im Code und in den Mockups sind **deutsch**. Je Sprache gibt es eine Datei `game/data/lang_<code>.json`
der Form `{"deutscher Text": "Übersetzung"}`. Die Liste aller Texte schreibt `tools/i18n_extract.py` nach
`game/data/lang_quelle.json` (Text → Fundstelle); `python3 tools/i18n_extract.py --offen` zeigt je Sprache, was fehlt.
Technik: `game/scripts/i18n/lang.gd` (Klasse `L`) und `game_translation.gd`.

Sprachen der Stufe 1: de (Quelle), en (Rückfall für alle), fr, es, it, pt_BR, nl, pl, tr.

> **Vorschau und fertig:** Von selbst wählt das Spiel die Systemsprache des Handys, wenn sie in `L.READY` steht (seit
> 28.12.2026 Deutsch und **Englisch**, vom Nutzer freigegeben). Jedes Handy in einer anderen Sprache spielt Englisch.
> Eine von Hand gewählte Sprache (Einstellungen → Sprache) hat Vorrang. Sprachen mit Datei in `game/data/`, aber nicht
> in `READY`, sind nur von Hand wählbar und tragen die Unterzeile „Vorschau“; in `READY` erst nach Prüfbildern aller
> Bildschirme und Freigabe. Den Entwurf `tools/i18n/entwurf/lang_<code>.json` nach jeder Änderung nach `game/data/`
> kopieren. Test der Zuordnung: `menu_smoke.gd` (`_check_language`).

## Regeln für Übersetzungen

1. **Platzhalter unverändert lassen:** `%d`, `%s`, `%.1f`, `%%` usw. in **derselben Reihenfolge** wie im deutschen Text
   (Godot setzt sie der Reihe nach ein). Ebenso `\n`, BBCode (`[b]`, `[color=…]`, `[img]…`) und `**`.
2. **Technische Namen bleiben gleich** (das Werkzeug findet manchmal Knoten- oder Bewegungsnamen wie „Head“, „Idle“,
   „Victory“, „GeodesicDome“, „Skin“, „Zzz“): Übersetzung = Original.
3. **Zahlen nach Landessitte:** deutsch „2,5 Sekunden“ / „1.200“ / „30 %“ → englisch „2.5 seconds“ / „1,200“ / „30%“.
4. **Ton:** warm, verspielt, kindgerecht wie im Deutschen; Spieler werden geduzt (englisch „you“), kurze Sätze,
   Befehle im Imperativ („Tippe …“ → „Tap …“).
5. **Länge:** Knöpfe und Reiter höchstens etwa 20 % länger als das Deutsche; lieber ein kürzeres Wort wählen.
6. **Eigennamen der Helden bleiben** (siehe Glossar); Namen von Welten, Planeten, Monstern, Bossen, Leveln,
   Fähigkeiten, Talenten und Symbiosen werden übersetzt – gern mit Wortspiel, aber kindgerecht.
7. Gleicher Begriff → immer dieselbe Übersetzung (Glossar).

## Glossar Deutsch → Englisch

| Deutsch | Englisch | Hinweis |
|---|---|---|
| Station am Wurmloch (Spielname) | Wormhole Heroes | Store-Name seit 09.12.2026 |
| Wurmloch | Wormhole | |
| Station, Basis, Basislager | Station, Base, Base Camp | |
| Kommandozentrale | Command Center | |
| Kommandant | Commander | |
| Gebäude, Erzeuger, Lager | Building, Producers, Storage | |
| Edelsteine | Gems | |
| Gold | Gold | |
| Energie, Energie-Maximum | Energy, Max Energy | |
| Heldenkarten, Karten | Hero Cards, Cards | |
| Talent-Sterne | Talent Stars | |
| Sternensplitter | Star Shards | Währung für Jaspa |
| Booster-Teile | Booster Parts | |
| Kampfzellen, Zellen | Battle Cells, Cells | |
| Pass-Punkte | Pass Points | |
| Pokale | Trophies | |
| Plasma, Plasma-Vorrat, Plasma-Speicher | Plasma, Plasma supply, Plasma tank | |
| Energiekern | Energy Core | |
| Medipack | Medipack | |
| Schild, Mauer | Shield, Wall | |
| Welle | Wave | |
| Level, Welt, Planet | Level, World, Planet | |
| Boss, Kinderboss | Boss, Mini Boss | |
| Held, Helden | Hero, Heroes | |
| Start-Held, Verstärkung | Starter Hero, Reinforcement | |
| Aufstellung, Team | Lineup, Team | |
| Champion | Champion | |
| Fähigkeit, Spezialfähigkeit, Superfähigkeit, Meisterfähigkeit | Ability, Special Ability, Super Ability, Master Ability | |
| Talent(e) | Talent(s) | |
| Symbiose | Synergy | |
| Stufe | Level (bei Gebäuden/Fähigkeiten), Tier (bei Liga) | |
| Volltreffer, kritischer Treffer, Krit-Chance | Critical hit, critical hit, Crit chance | |
| Fadenkreuz | Crosshair | |
| Nachladen, Magazin, Munition | Reload, Magazine, Ammo | |
| Luftschlag | Airstrike | |
| Luftangriff | Air Raid | |
| Frost, Brand, Betäubung, Verlangsamung | Frost, Burn, Stun, Slow | |
| Truhe, Treue-Truhe, Event-Truhe | Chest, Loyalty Chest, Event Chest | |
| Tagesangebot, Erstkauf | Daily Deal, First Purchase | |
| Glücksrad | Lucky Wheel | |
| Missionen, Tägliche Belohnung | Missions, Daily Reward | |
| Liga (Bronze-, Silber-, Gold-Liga), Saison | League (Bronze, Silver, Gold League), Season | |
| Abenteuer, Überleben, Mehrspieler, Arena | Adventure, Survival, Multiplayer, Arena | |
| Testphase, Testkarte | Test phase, Test Map | |
| Werbung | Ad(s) | |
| Tippe … | Tap … | |

## Heldennamen

Bleiben in allen Sprachen gleich: Dusty Jo, Iska, Brocken, Volta, Kalle, Lynx, Fritzi, Pip, Rollo, Nova, Lilli, Nerd,
Biker, Jaspa, Mister Smoking, Bello.

Angepasst (freigegeben am 18.12.2026): „Käpt'n Margot“ → „Cap'n Margot“ (en), sonst je Sprache der übliche Kapitänstitel;
„Fünkchen“ → „Sparky“ (en), weil „ü“ und die Verkleinerung im Ausland nicht trägt.

## Stand (28.12.2026)

- Grundgerüst fertig (Klasse `L`, Rückfallkette Sprache → Englisch → Deutsch, Vorlagen mit Zahlen).
- 2896 Texte gesammelt (`lang_quelle.json`), alle in alle acht Sprachen übersetzt; Entwurf und Spieldatei sind gleich. Englisch
  startet ab der nächsten Version automatisch.
- **Fenster „Sprache“** eingebaut (18.12.): Zeile „Sprache“ über „Konto“ in den Einstellungen (nur wenn es mehr als
  eine Sprache gibt), Fenster mit allen Sprachen mit Datei, „Übernehmen“ baut das Spiel in der neuen Sprache neu auf
  und meldet „Sprache: English“. Test: `menu_smoke.gd` (`_check_language`). Prüfbild:
  `--menushot=bild.png,kampf,board:Sprache.dc.html` (mit `--sprache=en` englisch).
- **Englisch angeschlossen (28.12.):** alle Reiter, Fenster, Kampf, Kartenwahl, Heldenwahl, Einführung und Ergebnisse
  in Prüfbildern angesehen.
  - Vorlagen mit eingesetzten Wörtern laufen über `L.f(vorlage, werte)`: übersetzt Vorlage und eingesetzte Texte.
    Selbst gezeichneter Text braucht `L.t()` **vor** dem Messen, Umbrechen oder Großschreiben.
  - Zahlen: `L.sep()`, `L.dec()`, `L.percent()`; Schreibweise je Sprache in `L.NUMBERS`.
  - **Gemalte Wörter** im Startbild und in der Reiterleiste: `painted_labels.gd` legt außer im Deutschen Flicken ohne
    Schrift darüber (`ui_mock/home/textfrei.webp`, `ui/nav_textfrei.webp`, gebaut mit `tools/i18n/textfrei.py`) und
    schreibt die Übersetzung. Ändert sich das Startbild, die Flicken neu bauen.
  - Zufallsnamen: außer im Deutschen englische Wörter (`namensregeln.json`: `eigenschaften_en`, `hauptwoerter_en`).
  - **Lücken finden:** Spiel mit `--sprache=en --sprachlog=datei.json` und einem Rundgang (`--deadends`, `--smoke`,
    `--raumcheck`, `--challengecheck`) starten, dann `python3 tools/i18n_luecken.py datei.json …`. Übrig bleiben
    zusammengesetzte englische Texte, Namen und Testtexte. `--smoke` und `--raumcheck` melden mit `--sprache=en`
    Fehler, weil sie deutsche Wörter vergleichen; maßgeblich ist der deutsche Lauf.
- **Sieben Sprachen (28.12.):** fr, es, it, pt_BR, nl, pl, tr sind vollständig übersetzt und als „Vorschau“ von Hand
  wählbar. In `L.READY` kommen sie erst, wenn der Nutzer die Übersichtsseite „Übersetzungen Wormhole Heroes“ freigibt.
  - **Prüfen:** `python3 tools/i18n_pruefen.py <code>` vergleicht Vollständigkeit, Platzhalter, Zeilen und Zahlen.
  - **Breite:** `--sprachlog=datei.json` schreibt auch `datei.json.breite`; `python3 tools/i18n_breite.py <code>
    datei.json.breite …` nennt Texte, die überstehen (ÜBER) oder stark verkleinert sind (KLEIN). Stand: kein ÜBER.
  - Eng stehende Beschriftungen haben in `mock_view.gd` eine feste Höchstbreite (`TRANSLATED_ROOM`).
  - Vorsilben („Frost {}“) und Ligen („-Liga“) setzt `game_translation.gd` je Sprache zusammen (`RULES`).
  - `L.upper()` schreibt groß wie in der Sprache üblich (türkisch i → İ).
  - Kontonamen dürfen polnische und türkische Buchstaben enthalten (Spiel und Server gleich).
- **Schriften:** Nunito (Fließtext) hat alle Zeichen der neun Sprachen. Für Fredoka (Überschriften, Knöpfe) liefert
  `fonts/fredoka-ext-*.woff2` die polnischen und türkischen Buchstaben (gebaut mit `tools/i18n/fredoka_ext.py`,
  Ersatzschrift in `mock_fonts.gd`).
- **Vor dem Umschalten im Code anpassen** (Funde beim Übersetzen, 18.12.):
  - Geprüft und unkritisch: `battle_hud.gd` vergleicht „Reparatur“ mit dem Knopfnamen aus dem Layout, `save_game.gd`
    „Kommandant“ mit dem gespeicherten Namen – beides sind Daten, nicht der angezeigte Text.
  - Monsternamen mit gleicher Ein- und Mehrzahl („Krabbler“, „Steinritter“ …) haben nur einen Schlüssel; die
    Wellenvorschau „%d %s“ zeigt englisch dann die Einzahl („3 Magma Smasher“). Besser getrennte Texte für Mehrzahl.
  - Vorsilben der Welten („Frost-“, „Himmels-“ …) werden im Code an den Monsternamen gehängt; englisch mit
    Leerzeichen übersetzt („Frost “), Ergebnis in Prüfbildern ansehen.
  - Ordnungszahlen („%d. PLATZ“, „jeder %s. Schuss“) sind englisch umschrieben („RANK %d“, „Every %s shots“).
  - Das Sammelwerkzeug findet Wert-Teile der Fähigkeitstexte nicht (z. B. „ lang.“, „ still.“, „zusammengezogen“,
    Wörter aus `hero.gd`); sie stehen von Hand im Entwurf, `i18n_extract.py` sollte sie künftig mitnehmen.
- Offen: Freigabe der sieben Sprachen, danach `READY` und Store-Texte je Sprache.
