# Agent: Modell von Claude, Stand 07.12.2026

`agent.glb` ist der Nachbau des Agenten (Vorlage `Vorlage_Raw/Agent_Fliegerhund_v1/`), gebaut mit
`tools/heroes/agent_premium.py`: 15 777 Dreiecke, Skelett, fünf Bewegungen: Idle, Pose, Shoot, Victory, Watch.

**Watch** (neu am 07.12.2026): Der linke Arm mit der Uhr ist gestreckt nach vorn, etwas nach außen, damit die Uhr aus der
Spielkamera neben dem Kopf zu sehen ist. Der Handrücken mit dem Zifferblatt zeigt nach oben. Gedacht für die Superfähigkeit
„Zugriff“ (Laser aus der Uhr) und das Talent „Agentenuhr“ (Betäubungspfeil). Die Richtung steht im Skript in `UHR_ZIEL`.

**Knoten:** `Muzzle` an der Pistolenmündung, `Watch` auf dem Zifferblatt der Uhr (am Knochen `ForeArm.L`). Von dort gehen
Laser und Pfeil aus.

**Geprüft:** In allen fünf Bewegungen sticht nichts durch die Jacke. Die Datei lädt in Godot 4.7.2 mit fünf Bewegungen und
beiden Knoten.

**Bearbeitbare Blender-Datei:** entsteht beim Bau, wenn `BLEND=<Pfad>/agent.blend` gesetzt ist:
`BLEND=agent.blend blender -b -P tools/heroes/agent_premium.py -- agent agent.glb`

**Im Spiel seit 07.12.2026** als eigener Held „Mister Smoking“ (Kennung `agent`, Waffenfamilie `pistol`): Verstärkung,
Premium-Held für 1.200 Edelsteine. Angriff „Doppeltipp“, die vier Fähigkeiten (Im Visier, Zugriff, Agentenuhr,
Schwachstelle) und die vier Symbiosen (Eiskalt erwischt, Auftragsziel, Datenleck, Rosenkavalier) hat der Nutzer am
07.12.2026 freigegeben. Beschreibung: `docs/HELDEN_UND_SCHUESSE.md`, Abschnitt „Mister Smoking“.

**Logos und Menübild (08.12.2026):** Die acht Logos und die gemalte Vorderansicht mit Uhr von ChatGPT liegen in
`Vorlage_Raw/Faehigkeiten_Agent_v1/` und sind im Spiel (Karten 320 px WebP, Menübilder aus `AGENT_VORN_UHR.png`).

In der Pilot-Version 0.10.59 stand er einmalig zum Ansehen an Iskas Stelle; das ist seit 0.10.60 zurückgenommen.
Entscheidung des Nutzers vom 07.12.2026: Kein Held ersetzt einen anderen.
