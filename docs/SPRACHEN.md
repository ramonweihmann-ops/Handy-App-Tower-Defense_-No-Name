# Sprachen – Regeln, Glossar, Stand

Quelltexte im Code und in den Mockups sind **deutsch**. Je Sprache gibt es eine Datei `game/data/lang_<code>.json`
der Form `{"deutscher Text": "Übersetzung"}`. Die Liste aller Texte schreibt `tools/i18n_extract.py` nach
`game/data/lang_quelle.json` (Text → Fundstelle); `python3 tools/i18n_extract.py --offen` zeigt je Sprache, was fehlt.
Technik: `game/scripts/i18n/lang.gd` (Klasse `L`) und `game_translation.gd`.

Sprachen der Stufe 1: de (Quelle), en (Rückfall für alle), fr, es, it, pt_BR, nl, pl, tr.

> **Wichtig:** Sobald `game/data/lang_en.json` im Spiel liegt, spielen alle Handys, deren Sprache nicht Deutsch ist,
> auf Englisch (Englisch ist der Rückfall). Übersetzungen deshalb erst nach Freigabe in `game/data/` legen; Entwürfe
> liegen bis dahin in `tools/i18n/entwurf/`.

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

Angepasst (Vorschlag, **offen**): „Käpt'n Margot“ → „Cap'n Margot“ (en), sonst je Sprache der übliche Kapitänstitel;
„Fünkchen“ → „Sparky“ (en), weil „ü“ und die Verkleinerung im Ausland nicht trägt.

## Stand (18.12.2026)

- Grundgerüst fertig (Klasse `L`, Rückfallkette Sprache → Englisch → Deutsch, Vorlagen mit Zahlen).
- 2573 Texte gesammelt (`lang_quelle.json`).
- Englisch: Entwurf aller 2573 Texte (+7 Satzteile von Hand) in `tools/i18n/entwurf/lang_en.json`, Platzhalter geprüft;
  noch nicht im Spiel (siehe oben).
- **Schriften:** Nunito (Fließtext) hat alle Zeichen der neun Sprachen. Fredoka (Überschriften, Knöpfe) fehlen
  polnische und türkische Buchstaben (ś ź ż ć ń ą ę ğ ş İ). Vor Polnisch/Türkisch: Fredoka in voller Fassung
  (Latin Extended) einbinden oder für diese Sprachen auf Nunito ausweichen (Godot: Ersatzschrift `fallbacks`).
- **Vor dem Umschalten im Code anpassen** (Funde beim Übersetzen, 18.12.):
  - `battle_hud.gd` (um Zeile 100–107) prüft Beschriftungen mit `begins_with("Reparatur")` – nach der Übersetzung
    greift das nicht mehr; auf eine Kennung statt Text umstellen.
  - `save_game.gd` (um Zeile 1681) vergleicht den Spielernamen mit dem deutschen Standard „Kommandant“.
  - Monsternamen mit gleicher Ein- und Mehrzahl („Krabbler“, „Steinritter“ …) haben nur einen Schlüssel; die
    Wellenvorschau „%d %s“ zeigt englisch dann die Einzahl („3 Magma Smasher“). Besser getrennte Texte für Mehrzahl.
  - Vorsilben der Welten („Frost-“, „Himmels-“ …) werden im Code an den Monsternamen gehängt; englisch mit
    Leerzeichen übersetzt („Frost “), Ergebnis in Prüfbildern ansehen.
  - Ordnungszahlen („%d. PLATZ“, „jeder %s. Schuss“) sind englisch umschrieben („RANK %d“, „Every %s shots“).
  - Das Sammelwerkzeug findet Wert-Teile der Fähigkeitstexte nicht (z. B. „ lang.“, „ still.“, „zusammengezogen“,
    Wörter aus `hero.gd`); sie stehen von Hand im Entwurf, `i18n_extract.py` sollte sie künftig mitnehmen.
- Offen:
  - Fenster „Sprache“ in den Einstellungen (erst Mockup, dann Einbau),
  - Freigabe der Heldennamen oben,
  - die anderen sieben Sprachen (aus Deutsch, mit Englisch und diesem Glossar als Hilfe),
  - Prüfbilder je Sprache (Überläufe in Knöpfen), Store-Texte je Sprache.
