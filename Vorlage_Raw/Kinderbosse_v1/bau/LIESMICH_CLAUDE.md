# Kinderbosse und neue Monster (Welten 25/27/29) – Skelett, Bewegungen, Einbau

Freigabe des Nutzers am 17.12.2026 („Freigabe und Einbau“), Rohmodelle in `../meshy_roh/`.
Im Spiel seit 17.12.2026: `game/models/enemies_v2/bosse/` (3 Kinderbosse) und `game/models/enemies_v2/monster/` (9 Monster).

## Zwei Wege

**Zweibeiner (7 Figuren) – Skelett aus der Meshy-API**, je 5 Credits (zusammen 35, Stand danach 166 Credits):
`POST /openapi/v1/rigging {"input_task_id": <Mehrbild-Aufgabe>, "height_meters": 1.7}`, danach Gehen und Laufen
aus `basic_animations` laden und `kette.sh <id> <dreiecke> [optionen]` (rig_zusammen → meshy_api_knochen →
build_zweibeiner → skelett_masstab). Danach `tools/monsters/modelle_verkleinern.py` aufs Budget.

| Figur | Mehrbild-Aufgabe (Meshy) | Dreiecke | Besonderheit |
|---|---|---|---|
| Kerzenwicht | 01a285e4-9898-775d-b6dc-aa5ce3d9dac4 | 5 000 | Leuchtknochen an `mixamorig:HeadTop_End` (Flamme) |
| Goldmünzling | 01a285e5-2b93-7696-860f-06afc514d03c | 5 000 | |
| Wasserspeier | 01a285e5-0884-716c-9ad4-647b5b53a16d | 9 000 | |
| Fackelwächter | 01a285e5-3b55-73da-aca8-8a5319407d11 | 9 000 | Leuchtknochen an `mixamorig:LeftHand` (Fackel) |
| Sternenstaub-Golem | 01a285e5-5bef-75e7-a9ec-688292657d1e | 9 000 | |
| Tempelkolösschen | 01a285e5-1af1-730a-8fc3-230190467fa4 | 10 080 | `--angriff-unter-hut` (Hände nicht in den Kopfschmuck) |
| Schlundwächterchen | 01a285e5-4be5-76fd-904f-ce2b5b6aa5a4 | 10 080 | |

**Eigene Skelette (5 Figuren)** – `tools/monsters/build_v8.py` mit neuen Arten, dann verkleinern:

| Figur | Art | Knochen | Bewegungen |
|---|---|---|---|
| Mondgeistchen | `geist` | Root, Body, Head, Tail, FistL/R | Walk (Schweben), Attack (Fausthieb) |
| Mondmotte | `motte` | Body, WingL/R | Fly, Attack |
| Sphinxkätzchen | `katze` | Body, Head, Tail, vier Beine | Walk (Trab), Attack (Sprung) |
| Kometling | `komet` | Body, Tail1, Tail2 | Fly, Attack; Leuchtknochen an `Tail2` |
| Trümmerkrabbe | `krabbe8` | Body, 4 Beine je Seite, ClawL/R | Walk, Attack |

Aufruf: `blender -b -P tools/monsters/build_v8.py -- <art> roh.glb out.glb`.

## Lehren

- **Ungewichtete Punkte** (Gewicht 0) blieben in der Bewegung stehen und zogen lange Spitzen: Fallback auf `Body`.
- **Sphinx:** Die Grenze zwischen Vorder- und Hinterpfoten per Median schnitt durch eine Pfote; jetzt 2-Means auf die
  Fußpunkte und weicher Übergang zwischen den vier Bein-Vierteln (größte Dehnung 54 → 3,7). `gewichte_sphinx_krabbe.jpg`.
- **Flamme, Fackel, Schweif** bleiben im Modell; das Leuchten kommt im Spiel dazu: `tools/monsters/leuchtknochen.py`
  setzt einen Knochen „Leuchten“ (ohne Gewichte) an die Stelle, `Models.add_glow` hängt dort Kern, Schein und Flackern an
  (`glow` in `Models.LOOK_DATA`).
- Der Knoten `Armature` darf im GLB keinen Maßstab tragen (siehe Modelltests_v8).

## Bilder

`bewegung_zweibeiner_1/2.jpg`, `bewegung_tempelkoloesschen.jpg`, `bewegung_eigene_skelette.jpg`: je 4 × Gehen/Fliegen
und 4 × Angriff.

## Abweichung

Die Wutphase „Tempelwache“ des Tempelkolösschens ruft einen Panzerkäfer. In Welt 27 sieht der jetzt aus wie ein
Fackelwächter (die Monster der Welt), nicht wie ein Steinwächter.
