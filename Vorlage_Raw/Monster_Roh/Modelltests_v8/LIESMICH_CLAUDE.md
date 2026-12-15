# Modelltests v8 – Redesign von 14 Monstern und Bossen (Meshy-API)

Stand 15.12.2026. Vorlagen: `Vorlage_Raw/Monster_Neu_v1/entwurf/` (ChatGPT-Entwürfe, vom Nutzer ausgewählt).
Erzeugt direkt über die Meshy-API (nicht über die Oberfläche).

## Einstellungen

Image-to-3D, `ai_model: latest`, Dreiecke, Ziel 10.000 Dreiecke, Remesh an, Textur an, kein PBR,
Symmetrie automatisch. Panzerkäfer als Multi-Image (vorn, links, hinten).
Rigging: Meshy-Auto-Rigging (humanoid, 24 Knochen) plus Angriff aus der Meshy-Bewegungsbibliothek.

## Dateien je Figur

| Datei | Inhalt |
|---|---|
| `<id>_vorlage.png` | Entwurf (Vorderansicht) |
| `<id>_statisch_roh.glb` | Meshy-Ergebnis, unverändert, 10.000 Dreiecke, mit Textur |
| `<id>_vorschau_vorn/seite/oben.png` | Workbench-Render (Texturfarbe, orthografisch) |
| `<id>_rig_roh.glb` | nur Zweibeiner: Skelett mit den Clips `Walking`, `Running`, `Attack` |
| `blatt_1/2/3.png` | Vergleich Entwurf / vorn / Seite / oben |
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
| schlangen_zauberin | Boss | **offen**: wartet auf die Seiten- und Rückansicht von ChatGPT, dann Multi-Image |

Farben im Workbench-Render wirken etwas dunkler und weniger satt als im Entwurf.

## Credits

| Posten | Credits |
|---|---|
| 13 Modelle mit Textur (je 30) | 390 |
| 3 Riggings (je 5) | 15 |
| 3 Angriffe (je 3) | 9 |
| **Summe** | **414** |

Stand danach: 796 Credits (586 Monatsguthaben + 210 dauerhaft). Für die Zauberin sind noch 30 eingeplant.

## Nächste Schritte (Claude)

- Zauberin erzeugen, sobald die Ansichten da sind.
- Eigene Skelette und Bewegungen für alle Nicht-Zweibeiner, Zweibeiner-Clips prüfen und anpassen.
- Auf das Budget reduzieren: Monster 5.000–9.000 Dreiecke, Bosse 14.000.
- Spielbilder machen, dem Nutzer zeigen und erst nach Freigabe einbauen.
