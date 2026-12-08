# Aufträge für ChatGPT – Reihenfolge (Stand 08.12.2026)

Seit 30.11.2026 im Spiel: alle neu entworfenen Bosse (B1–B10), die Schlangenhöhle als Planet 16 und die Premium-Helden Lilli, Nerd und Biker (`docs/MONSTER_EINBAU.md`, `docs/HELDEN_UND_SCHUESSE.md`).

Bitte nacheinander abschicken, jeweils erst den nächsten, wenn der vorige geliefert und von Claude geprüft ist.

| Nr. | Auftrag | Datei | Kosten | Voraussetzung |
|---|---|---|---|---|
| 1 | Ranglisten, Ligen, Spielerrahmen, Überleben, Gegnersuche (31 Bilder) | `RANGLISTEN_FUER_CHATGPT.md` | keine | **geliefert und geprüft 16.11.2026** (`Ranglisten_v1`), in den Wettbewerb-Mockups eingesetzt |
| 1c | Arenen neu: Bahn flach auf dem Arenaboden, Tribünen ringsum, Tunnel für die Gegner | `ARENEN_V2_FUER_CHATGPT.md` | keine | **geliefert (Arena_Karten_v2), im Spiel seit 0.10.7** |
| 2 | Brücken der Planeten 06–15 neu gestalten (bisher überall dieselbe schlichte Brücke) | `BRUECKEN_06_15_FUER_CHATGPT.md` | keine | **geliefert 17.11.2026, im Spiel seit 0.10.11** (Dschungelmond, Kristallplanet, Ozeanwelt nachgebessert in v2, im Spiel seit 0.10.12) |
| 3 | Quallenflieger: fehlerhaftes Modell mit acht Armen nachreichen | `Monster_Roh/QUALLE_FEHLMODELL_FUER_CHATGPT.md` | keine | **geliefert und eingebaut 02.12.2026** (`Monster_Roh/Modelltests_v6/quallenflieger_statisch_roh_8arme.glb`; vier der acht Arme entfernt, Skelett, Schweben und Angriff: `tools/monsters/build_qualle.py`), läuft in beiden Welten der Ozeanwelt als mittlerer Gegner |
| 4 | Kartenmotive für die sieben Symbiosen und das Meister-Abzeichen (acht Bilder) | `SYMBIOSE_MEISTER_MOTIVE_FUER_CHATGPT.md` | keine | **geliefert am 02.12.2026** (`Kartenmotive_v5`, acht Motive, geprüft: 512 × 512, durchsichtiger Grund, in 70 Punkten lesbar) und eingebaut: `game/ui/karten/sym_<id>.webp` und `meister_abzeichen.webp` (320 × 320); **helle Farbfassung mit korrigierten Geometrien geliefert und eingebaut am 03.12.2026** (sieben `sym_*.webp` ersetzt, Meister-Abzeichen unverändert, alle sieben auf echten Karten geprüft) |
| 7 | Modus Überleben: Symbol „Sternensplitter“ und sechs Werkstatt-Symbole (sieben Bilder) | `UEBERLEBEN_BILDER_FUER_CHATGPT.md` | keine | **geliefert und eingebaut 03.12.2026** (`Ueberleben_Bilder_v1`, sieben Motive, geprüft: 512 × 512, durchsichtig; im Spiel `game/ui/ueberleben/sternensplitter.webp` und `werkstatt_<id>.webp`) |
| 8 | Jaspa: neue Heldin aus dem Modus Überleben (Gesamtbild J1, danach Ansichten und Details J2) | `JASPA_FUER_CHATGPT.md` | keine | Referenzblatt in `Jaspa_Referenz/`; **offen**, Lieferung nach `Jaspa_v1/` |
| 4b | Fähigkeiten der Champions (19) und fehlende Kartenlogos (4) im neuen Stil | `TALENTE_LOGOS_FUER_CHATGPT.md` | keine | **geliefert** (`Kartenmotive_v4`, 23 Motive), im Spiel unter `game/ui/karten/` |
| 5 | 3D-Modelle der Gegner für die Planeten 08–15 (Level 71–150), Planet für Planet | `Monster_Roh/PLANETEN_08_15_MESHY_FUER_CHATGPT.md` | je Planet etwa 60 Meshy-Credits, zusammen etwa 480 | eigene Freigabe je Planet |
| 6 | Mauern je Planet (bisher überall dieselbe graue Leiste), Teil 1: Planeten 01–05, danach 06–10 und 11–15 + Arenen | `MAUERN_FUER_CHATGPT.md` | keine | **nicht mehr nötig:** Mauern in Blender gebaut (`tools/mauern/`), im Spiel seit 0.10.40 |

| H1 | Champion-Vorlagen (vorn, links, hinten) für elf Champions | `HELDEN_VORLAGEN_MESHY_FUER_CHATGPT.md` Teil A | keine | **geliefert und geprüft 16.11.2026** |
| H2 | Meshy-Modelle Fünkchen, Pip, Rollo, Nova | dieselbe Datei, Teil B | etwa 120 Credits, **freigegeben 16.11.2026** | **geliefert und geprüft 16.11.2026**, als 0.10.9 zur Prüfung im Spiel |
| H3 | Meshy-Modelle Iska, Brocken, Volta, Kalle, Margot, Lynx, Fritzi | `CHATGPT_PROMPTS.md`, Prompt H3 | etwa 210 Credits, **freigegeben 16.11.2026** | **geliefert 17.11.2026**, Einbau durch Claude |
| W1 | Vorlagen für acht Champion-Waffen (seite, oben, vorn) | `CHATGPT_PROMPTS.md`, Prompt W1 | keine | **geliefert und geprüft 17.11.2026** |
| W2 | Meshy-Modelle der acht Waffen | `CHATGPT_PROMPTS.md`, Prompt W2 | etwa 240 Credits, **freigegeben 17.11.2026** | **geliefert 17.11.2026**, im Spiel seit 0.10.14 |
| H4 | Heldenposen mit Waffe in der Hand (Vergleich zu Claudes Fassung) | `CHATGPT_PROMPTS.md`, Prompt H4 | keine Credits | **geliefert als gemalte Porträts (Champion_Portraets_v1)**, in „Held aufleveln“ seit 0.10.16 |
| P2 | Porträts für Fünkchen, Pip, Rollo, Nova (Auflevel-Bildschirm) | `CHATGPT_PROMPTS.md`, Prompt P2 | keine | **geliefert 17.11.2026, im Spiel seit 0.10.18** |
| S1 | Schusseffekt Volta (Mündung, Blitzbogen, Einschlag) | Schusseffekte_Volta_v1/v2 | keine | **v2 im Spiel seit 0.10.23** |
| S2 | Schusseffekte Dusty, Iska, Lynx | `CHATGPT_PROMPTS.md`, Prompt S2 | keine | **im Spiel seit 0.10.24** (Größen im Spiel abgestimmt, voll deckend) |
| S3 | Schusseffekte Kalle, Margot, Pip | `CHATGPT_PROMPTS.md`, Prompt S3 | keine | **im Spiel seit 0.10.25** |
| S4 | Schusseffekte Fünkchen, Rollo, Nova | `CHATGPT_PROMPTS.md`, Prompt S4 | keine | **im Spiel seit 0.10.25** (Fünkchen v3, Rollo v2, Nova v1) |
| R1 | Alternative Rakete für Brocken (gemalt, rund statt kantig) | `CHATGPT_PROMPTS.md`, Prompt R1 | keine | Entwurf v2 freigegeben, im Spiel als 3D-Modell danach (0.10.26); gemalt verworfen |
| S5 | Fritzis Flammenstrahl (gemalt, Gegner bleiben sichtbar) | `CHATGPT_PROMPTS.md`, Prompt S5 | keine | **v4 im Spiel seit 0.10.27** (ersetzt Claudes Flammenzungen) |
| L1 | Neues App-Logo auf Basis des Ladebildschirms (drei Varianten) | `CHATGPT_PROMPTS.md`, Prompt L1 | keine | Variante B geliefert (App_Logo_v2), eingebaut in 0.10.29 mit einfarbigem Android-Symbol (`tools/app_symbol.py`) |
| T1 | Talent-Symbole Funkenherz, Werkzeugkiste, Bollwerk, Schwerefeld (gemalt) | `CHATGPT_PROMPTS.md`, Prompt T1 | keine | **geliefert als Talente_v3** (mit neuem Munitionslager), im Spiel seit 0.10.32 |
| M1 | Meister-Abzeichen | steckt in Auftrag 4 (`SYMBIOSE_MEISTER_MOTIVE_FUER_CHATGPT.md`) | keine | **geliefert und eingebaut 02.12.2026**, zusammen mit Auftrag 4 |
| B1–B4 | Bosse neu entwerfen: Kristallriese, Fabrikmutter, Schrottkoloss, Pilzriese (Blätter in `Bosse_Neu_Referenz/`) | `BOSSE_NEU_FUER_CHATGPT.md` | keine | B1 Kristallriese **geliefert 25.11.2026** (`Kristallriese_Neuentwurf_v1`), in Blender nachgebaut (`tools/monster/kristallriese.py`), Mockup zur Prüfung; B2 Fabrikmutter geliefert (`Fabrikmutter_Neuentwurf_v2`), nachgebaut (`tools/monster/fabrikmutter.py`); B3 Schrottkoloss nachgebaut (`tools/monster/schrottkoloss.py`, Vorlage nur im Chat); B4 Pilzriese **geliefert 25.11.2026** (`Pilzriese_Neuentwurf_v2`), in Blender nachgebaut (`tools/monster/pilzriese.py`, Kommentare vom 25. und 26.11. umgesetzt), **vom Nutzer freigegeben 26.11.2026**; kommt mit den anderen neuen Bossen ins Spiel |
| B5 | Edelsteingolem neu entwerfen (Farben, Kristallformen, Krone, Augen, Maul gefallen nicht) | `BOSSE_NEU_FUER_CHATGPT.md`, B5 | keine | **geliefert 25.11.2026** (`Edelsteingolem_Neuentwurf_v1`), 1:1 in Blender nachgebaut (`tools/monster/edelsteingolem.py`), Mockup zur Prüfung |
| B6 | Magma-Golem komplett neu entwerfen | `BOSSE_NEU_FUER_CHATGPT.md`, B6 | keine | **geliefert 26.11.2026** (`Magmagolem_Neuentwurf_v1`), in Blender nachgebaut (`tools/monster/magmagolem.py`), Mockup zur Prüfung |
| B7 | Schleimmutter überarbeiten: neue, klar lesbare Krone (Kommentar 26.11.) | `BOSSE_NEU_FUER_CHATGPT.md`, B7 | keine | **geliefert 26.11.2026** (`Schleimmutter_Neuentwurf_v1`), Krone in Blender übernommen (`tools/bosse/boss_aufsatz.py`), **vom Nutzer freigegeben 26.11.2026**; kommt mit den anderen neuen Bossen ins Spiel |
| B8 | Juwelenschnecke neu entwerfen (Schnecke bleibt, wirkt billig und unsauber; in Blender sauber nachbaubar) | `BOSSE_NEU_FUER_CHATGPT.md`, B8 | keine | **geliefert 26.11.2026** (`Juwelenschnecke_Neuentwurf_v1`), in Blender nachgebaut (`tools/monster/juwelenschnecke.py`), Mockup zur gemeinsamen Prüfung |
| B9 | Schlangenkönigin (violette gekrönte Schlange, Vorlage vom Nutzer) | – | keine | **geliefert 26.11.2026** (`Schlangenkoenigin_Vorlage_v1`), in Blender nachgebaut (`tools/monster/schlangenkoenigin.py`) mit eigener Kriech- und Angriffsbewegung, Mockup zur Prüfung; **Boss Welt 31 „Schlangennest“ auf Planet 16 Schlangenhöhle** (Entscheidung 27.11.) |
| B10 | Schlangenzauberin (Oberkörper mit Armen, Haarschlangen, Schlangenschwanz) | – | keine | **geliefert 26.11.2026** (`Schlangenzauberin_Vorlage_v1`), in Blender nachgebaut (`tools/monster/schlangenzauberin.py`) mit eigenen Bewegungen, Mockup zur Prüfung; **Boss Welt 32 „Thron der Zauberin“ auf Planet 16 Schlangenhöhle** (Entscheidung 27.11.) |
| P16 | Schlangenhöhle (Planet 16, Level 151–160): Schlachtfeld mit Brücke + Planetensymbol | `SCHLANGENHOEHLE_FUER_CHATGPT.md`, P16 | keine | **geliefert 27.11.2026, als Planet 16 im Spiel seit 30.11.2026** |
| M31 | Schlangenhöhle, Welt 31 „Schlangennest“: drei Monster (leicht, mittel, stark) | `SCHLANGENHOEHLE_FUER_CHATGPT.md`, M31 | keine | **geliefert und freigegeben 27.11.2026, im Spiel seit 30.11.2026** |
| M32 | Schlangenhöhle, Welt 32 „Thron der Zauberin“: drei Monster (leicht, mittel, stark) | `SCHLANGENHOEHLE_FUER_CHATGPT.md`, M32 | keine | **geliefert 27.11.2026, im Spiel seit 30.11.2026** |
| F1 | Fliegerhund: vier Fähigkeiten-Logos, sieben Symbiose-Motive, Bell-Effekt (Schallring) | `FAEHIGKEITEN_FLIEGERHUND_FUER_CHATGPT.md` | keine | Auftrag geschrieben 06.12.2026; dritte Fähigkeit und Symbiosen sind Vorschläge von Claude, Freigabe im Mockup steht noch aus |
| A1 | Mister Smoking: vier Fähigkeiten-Logos, vier Symbiose-Motive, gemalte Vorderansicht mit Uhr | `FAEHIGKEITEN_AGENT_FUER_CHATGPT.md` | keine | **geliefert 08.12.2026** (`Faehigkeiten_Agent_v1`), geprüft und im Spiel (`game/ui/karten/pistol_*.webp`, `sym_eiskalt|auftragsziel|datenleck|rosenkavalier.webp`, Menübilder aus `AGENT_VORN_UHR.png`) |
| S1 | Titelbild für den Eintrag bei Google Play (1024 × 500, ohne Schrift, zwei Fassungen) | `STORE_TITELBILD_FUER_CHATGPT.md` | keine | Auftrag geschrieben 08.12.2026, **offen**, Lieferung nach `Store_Titelbild_v1/` |

| P13–15 | Planeten Geistermond, Tempelplanet, Schwarzes Loch (Welten 25–30): Turnaround je Monster und Boss nach den Entwürfen vom 09.11. | `PLANETEN_13_15_FUER_CHATGPT.md` | keine | nur noch bei Bedarf: Claude hat alle zwölf Figuren am 01.12.2026 direkt nach den Entwürfen neu gebaut (`tools/monster/geistermond*.py`, `tempelplanet.py`, `schlund*.py`), Abstimmung im Mockup läuft; noch nicht im Spiel |

## Gemerkt für später (noch kein Auftrag)

- Spiel: Fähigkeiten von Fünkchen, Pip, Rollo und Nova: **erledigt** (alle acht im Kampf, `battle/hero.gd`, mit Logos auf „Held aufleveln“; dazu ihre Talente seit 19.11.2026, `docs/HELDEN_UND_SCHUESSE.md`)

- Borkenkäfer (zweiter Versuch, `Monster_Roh/Modelltests_v5`): eingebaut am 02.12.2026 (`tools/monsters/build_borkenkaefer.py`), starker Gegner im Dschungelmond
- Booster-Teile: **erledigt** am 06.12.2026 (Commit 8c7947e): gemaltes Symbol (`tools/icons/booster_teile.py`, `ui/icons/booster_parts.webp`) an der Booster-Seite, im Shop-Jubel und im Hinweis
- Kampfeffekte (`Effekte_ChatGPT_v2`): Vergleich im echten Kampf gemacht am 06.12.2026 (Labor-Schalter `--fx-labor`, aus; `tools/effekte/labor_v2.py`, `tests/fx_show.gd` Modus „vergleich“, `tools/effekte/vergleich_bilder.py`). Das Spiel zeigt weiter die heutigen Explosionen (`Explosionen_v2`); **Entscheidung des Nutzers offen**
- Boss-Symbol: **erledigt** am 30.11.2026 mit den Boss-Bildern für das Portal
- Neue Erfolgsmeldung (`Neue_Erfolgsmeldung`, freigegeben 03.11.2026): **erledigt** am 06.12.2026 (Commit 4c6d36e): Weltraum-Hintergrund, grünes Schild, schwebende Plattform, gemalte Motive, Kasten „Serie“, Kartenfortschritt beim Helden; alle Bilder baut `tools/erfolg/erfolg_bauen.py` aus der Vorlage. Offen: Drehfolgen der Motive (angekündigt)
- Event-Reiter: **erledigt**, im Shop seit 0.10.38
- Mehrspieler, Ranglisten und Überleben: Konzept und Mockups durch Claude (`docs/MULTIPLAYER.md`), danach Einbau
- **Vorgemerkt am 08.12.2026 (Entwürfe des Nutzers, bisher nur im Gespräch mit Claude gezeigt, noch nicht im Repository):**
  zwei neue Karten (Planeten) und ein neuer Held. Zurückgestellt bis nach den offenen Punkten für den Livegang;
  danach zuerst die Sand-Karte, dann die Spinnen-Karte, der Held als Letztes.
  - Sand-Karte, beide gehören zusammen: Mumie (Leinenbinden, roter Schal, goldene Reife, blauer Stein an Stirn und
    Gürtel, gelb leuchtende Augen) und Sandkoloss (Felsbrocken mit Binden, Steinkrone mit gelbem Kristall, glühende
    Fäuste, Sandwirbel). **Vorlagen geliefert am 08.12.2026:**
    `Wuestenbosse_Referenz_v1/` (je Figur Hauptansicht, vorn, Seite, hinten, oben und ein Detailblatt, dazu
    `BLENDER_HINWEISE.txt`; „kleiner Boss“ = Mumie, „großer Boss“ = Sandkoloss). Von Claude gesichtet, noch nicht gebaut.
  - Spinnen-Karte: Kristallspinne (dunkler Fels, violette Kristalle auf dem Rücken, leuchtendes Netzmuster, sechs Augen,
    helle Klauen, Totenkopf im Netz an der Seite) und eine zweite, kleinere Spinne (Entwurf liegt Claude noch nicht vor).
  - Held: Wikinger (Hörnerhelm, blonder Zopfbart, Fellkragen, blaues Hemd, Rundschild, Axt).
  - Die Entwürfe stammen von außen, deshalb werden alle erst in den eigenen Comic-Stil umgezeichnet (dabei Herkunft und
    Bildrechte klären). Für den Bau gebraucht: je Figur vorn, Seite, hinten wie bei `PLANETEN_13_15_FUER_CHATGPT.md` und
    `JASPA_FUER_CHATGPT.md`; je Karte außerdem Schlachtfeld mit Brücke, Planetensymbol und die kleineren Gegner je Welt
    wie bei `SCHLANGENHOEHLE_FUER_CHATGPT.md`. Von Claude ist dafür noch kein Auftrag geschrieben.
  - Zu beachten: Sand und Stein gibt es schon zweimal: die Sternenwüste (Welt 7, Boss Nashorn-Krieger) und den
    Tempelplaneten (Planet 14 mit Steinwächter, Skarabäus und Tempelkoloss). Sand-Karte und Sandkoloss müssen sich davon
    klar unterscheiden.
  - **Richtung der Sand-Karte (Entscheidung des Nutzers 08.12.2026):** Grabkammer und Pyramiden passen. Sand mit etwas
    mehr „Ägypten“ im Stil, aber nicht direkt Ägypten: nur einzelne Facetten (Formen, Farben, Stimmung), keine
    echten Bauwerke, Götter, Schriftzeichen oder Namen. Namen, Werte, Fähigkeiten und Preise legt der Nutzer später fest.
