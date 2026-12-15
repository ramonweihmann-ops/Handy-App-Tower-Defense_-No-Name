# Bosse v9 (Meshy, 15.12.2026)

Fünf Bosse neu aus den Vorlagen `Vorlage_Raw/Monster_Neu_v2/entwurf/<id>_{vorn,links,hinten}.png` (vom Nutzer
hochgeladen, Magma-Golem mit korrigiertem Seitenprofil). Freigabe der Kosten: „ja, 180 Credits sind freigegeben“.

| Boss | Welt / Level | Meshy-Auftrag (multi-image-to-3d) | Bewegungen |
|---|---|---|---|
| Zombie-Koloss | 2 / 10 | 01a27b24-c898-7597-92bb-ea5b3f78aea0 | Meshy-Skelett: Walk, Run, Attack |
| Frost-Yeti | 3 / 15 | 01a27b24-f9d7-76fc-9c36-78f6b5e78f5f | Meshy-Skelett: Walk, Run, Attack |
| Magma-Golem | 4 / 20 | 01a27b25-0a6a-73ca-9cc4-67c5a460e248 | Meshy-Skelett: Walk, Run, Attack |
| Kristallriese | 10 / 50 | 01a27b24-d98e-77c5-8c0f-12142e4cc5d4 | Meshy-Skelett: Walk, Run, Attack |
| Wolkeneule | 22 / 110 | 01a27b24-ea3b-7503-954d-fb41010bf39c | eigenes Skelett `eule` (tools/monsters/build_v8.py): Walk, Attack |

**Credits:** 5 × 30 (Modelle) + 4 × 5 (Skelett für die Zweibeiner) = 170 von 180 freigegebenen; Stand danach 561.
Die Roh-GLBs von Meshy (47–79 MB) liegen nicht im Repository; sie lassen sich über die Auftragsnummern 3 Tage lang
erneut laden, danach nur neu erzeugen.

## Ablauf

1. **Säubern:** `blender -b -P werkzeug/meshy_sauber.py -- <roh.glb> <id>_statisch_sauber.glb 14000 2048`
   (auf 14 000 Dreiecke, neue UV mit xatlas, Farbe je Texel übertragen; Texturname = Dateiname). Ergebnis-Bilder
   `<id>_vorschau_*.png`, Vergleich mit den Vorlagen `blatt_vergleich.png`.
2. **Zweibeiner:** Meshy-Rigging (`POST /openapi/v1/rigging`, `height_meters` 2,5) mit dem gesäuberten GLB;
   `werkzeug/rig_zusammen.py` legt Walking und Running zu `<id>_rig_roh.glb` zusammen. Danach wie in v8:
   `meshy_api_knochen` → `build_zweibeiner` (über `blender -b --python-expr` mit runpy, es gibt kein pip-bpy) →
   `skelett_masstab` (Knoten `Armature` ohne Maßstab). Ergebnis `spiel/<id>.glb` mit Walk, Run, Attack (Hammerschlag).
3. **Eule:** `tools/monsters/build_v8.py` mit der Art `eule` (Körper, zwei Flügel, zwei Füße): Watscheln mit
   Flügelschlag, Angriff = Flügel hoch, dann Vorstoß.
4. **Prüfen:** `werkzeug/posen.py` → `bewegung_zweibeiner_bosse.png`, `bewegung_wolken_eule.png`.

Offen (Idee): Magma-Adern und Kristalle leuchten nicht selbst (die alten Modelle hatten eine Leuchttextur).
