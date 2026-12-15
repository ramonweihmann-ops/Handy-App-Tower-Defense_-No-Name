# Modelltests v8 – Redesign von 14 Monstern und Bossen (Meshy-API)

Stand 15.12.2026. Vorlagen: `Vorlage_Raw/Monster_Neu_v1/entwurf/` (ChatGPT-Entwürfe, vom Nutzer ausgewählt).
Erzeugt direkt über die Meshy-API (nicht über die Oberfläche).

## Einstellungen

Image-to-3D, `ai_model: latest`, Dreiecke, Ziel 10.000 Dreiecke, Remesh an, Textur an, kein PBR,
Symmetrie automatisch. Panzerkäfer und Schlangenzauberin als Multi-Image (vorn, Seite, hinten).
Rigging: Meshy-Auto-Rigging (humanoid, 24 Knochen) plus Angriff aus der Meshy-Bewegungsbibliothek.

## Dateien je Figur

| Datei | Inhalt |
|---|---|
| `<id>_vorlage.png` | Entwurf (Vorderansicht) |
| `<id>_statisch_roh.glb` | Meshy-Ergebnis, unverändert, 10.000 Dreiecke, mit Textur |
| `<id>_vorschau_vorn/seite/oben.png` | Workbench-Render (Texturfarbe, orthografisch) |
| `<id>_rig_roh.glb` | nur Zweibeiner: Skelett mit den Clips `Walking`, `Running`, `Attack` |
| `blatt_1/2/3/4.png` | Vergleich Entwurf / vorn / Seite / oben |
| `blatt_bewegung.png` | Zweibeiner: 4 Bilder Gehen, 4 Bilder Angriff |
| `werkzeug/` | Blender-Skripte für Vorschau, Zusammenführen der Clips und Posenbilder |

## Figuren

| id | Art | Prüfung |
|---|---|---|
| schleimling | Monster | nah am Entwurf |
| panzerkaefer | Monster | Draufsicht: 6 Beine (3 je Seite), Platten sauber |
| schleimmutter_krone | Boss | Krone und Herz da, keine angehängten Babys |
| frost_schleimling | Monster | gut, weißes Fell etwas grau |
| gift_schleimling | Monster | gut, Schwanz vorhanden |
| nebel_schleimling | Monster | gut, Wirbelschwanz |
| glitzer_krabbler | Monster, Zweibeiner | gut, Edelstein auf der Stirn; Rig + Angriff (Aktion 4 „Attack“) |
| glitzer_brecher | Monster, Zweibeiner | gut; Rig + Angriff (Aktion 4 „Attack“) |
| sturm_schleimling | Monster | gut |
| sturm_wolke | Monster | gut, Blitze und Wirbel |
| nest_schleimling | Monster | gut, Eierschale auf dem Kopf, kein Sockel |
| schlangen_koenigin | Boss | Kobraschild, Krone, Schwanz um den Unterkörper gewickelt |
| edelstein_golem | Boss, Zweibeiner | sehr nah an Entwurf B; Rig + Angriff (Aktion 214 „Punch Forward with Both Fists“) |
| schlangen_zauberin | Boss | Multi-Image (vorn, Seite, hinten); 6 Schlangenköpfe, 5 Finger je Hand, Krone, Kragen, Schwanzring. Von der Seite liegen die Schlangenhälse enger am Kopf als im Entwurf |

Farben im Workbench-Render wirken etwas dunkler und weniger satt als im Entwurf.

## Credits

| Posten | Credits |
|---|---|
| 14 Modelle mit Textur (je 30) | 420 |
| 3 Riggings (je 5) | 15 |
| 3 Angriffe (je 3) | 9 |
| Remesh-Versuch Zauberin | 5 |
| Zauberin neu ohne Remesh (15.12.) | 30 |
| **Summe** | **479** |

Stand danach: 731 Credits (abgefragt 15.12.).

## Spielfassungen mit Skelett (Ordner `spiel/`, im Spiel seit 15.12.2026)

Alle mit den Bewegungen `Walk` und `Attack` (Schleife), wie das Spiel sie erwartet, und auf ihr Budget verkleinert
(`tools/modelle_verkleinern.py`). Bilder: `bewegung_monster.png`, `bewegung_zweibeiner_bosse.png` (je 4 × Gehen, 4 × Angriff).

| id | Bau | Dreiecke |
|---|---|---|
| schleimling, frost_, gift_, nebel_, sturm_schleimling | `tools/monsters/build_schleim.py` (Hüpfen, Zuschnappen) | 5.000 |
| schleimmutter_krone | `build_schleim.py`, Schwere 1,6 | 10.000 |
| nest_schleimling | `tools/monsters/build_v8.py schlange` (Welle den Körper hinauf, Biss) | 5.000 |
| panzerkaefer | `build_v8.py kaefer` (sechs Beine, Dreifuß-Gang, Aufbäumen) | 7.000 |
| schlangen_koenigin | `build_v8.py kobra` (Ringe bleiben am Boden, Oberkörper wiegt, Biss) | 10.000 |
| sturm_wolke | `build_v8.py wolke` (schwebt, Fäuste pendeln, Wirbel dreht sich eigenständig, Fausthieb) | 10.000 |
| glitzer_krabbler, glitzer_brecher | Meshy-Rig → `tools/monsters/meshy_api_knochen.py` → `build_zweibeiner.py --meshy-angriff=0.5` | 7.000 / 9.000 |
| edelstein_golem | wie oben, Angriff von `build_zweibeiner.py` (Hammerschlag) | 10.000 |
| schlangen_zauberin | `werkzeug/zauberin_sauber.py` → `build_v8.py zauberin` (gleitet, Hände zaubern, sechs Schlangen wiegen sich und beißen nacheinander, Arme stoßen den Zauber nach vorn) | 14.000 |

Gelernt: Bei der Sturmwolke darf der drehende Wirbel nur den schmalen Kegel tragen, sonst zieht er die Fäuste zu
Spitzen. Die Knochen aus der Meshy-API heißen anders als aus der Oberfläche (ohne `mixamorig:`, Wirbelsäule von oben
gezählt), darum vorher `meshy_api_knochen.py`.

**Schlangenzauberin (15.12.):** Die 10.000-Dreiecke-Fassung (`schlangen_zauberin_statisch_roh.glb`, überholt) hatte
an Schnauzen und Zähnen Zacken, Meshys Remesh 80.000 war beulig. Neu erzeugt ohne Remesh (Aufgabe
01a27a15-1000-7142-965c-6209288af45b, 2,27 Mio. Dreiecke, 69 MB, darum nicht im Repo). Auch dieses feine Modell hatte
kleine Stacheln an den Kopfseiten und helle Farbflecken neben den Augen. `werkzeug/zauberin_sauber.py` verbindet die
Nähte, verkleinert auf 14.000, glättet abstehende Punkte, wickelt mit xatlas neu ab (77 % statt 19 % Bildfläche) und
überträgt die Farbe Punkt für Punkt. Ergebnis `schlangen_zauberin_statisch_sauber.glb`; Vergleich fein/sauber:
`zauberin_kopf_vergleich.png` (oben 2,27 Mio., unten 14.000), Bewegungen: `bewegung_zauberin.png` (Gehen vorn,
Angriff vorn, Angriff seitlich). Gelernt: Blenders Backen lieferte nur Schwarz; gezieltes Sparen am Schwanzring
machte den Ring fleckig.

## Im Spiel (15.12.2026)

Der Nutzer hat nach dem Vergleich „Monster alt gegen neu“ alle 14 freigegeben („ja, bau alle neuen Monster und Bosse
ins Spiel ein“). Die GLBs aus `spiel/` liegen unter `game/models/enemies_v2/` (Schleimling, Panzerkäfer),
`…/monster/` und `…/bosse/`; Höhen in `game/scripts/battle/models.gd`, Porträts `game/ui/bosse/welt_01, 16, 17, 31, 32`.
Einzelheiten: `docs/MONSTER_EINBAU.md`, Abschnitt „Monster und Bosse v8“.

Beim Einbau korrigiert: `glitzer_krabbler`, `glitzer_brecher` und `edelstein_golem` trugen das Zentimeter-Skelett der
Meshy-API (`Armature` Maßstab 0,01); Godot zeigte sie verzerrt. Die Dateien in `spiel/` sind mit
`werkzeug/skelett_masstab.py` umgerechnet (Maßstab 1, Bewegungen unverändert).
