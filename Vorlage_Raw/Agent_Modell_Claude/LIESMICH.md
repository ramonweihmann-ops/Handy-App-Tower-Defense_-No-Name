# Agent: Modell von Claude, Stand 07.12.2026

`agent.glb` ist der Nachbau des Agenten (Vorlage `Vorlage_Raw/Agent_Fliegerhund_v1/`), gebaut mit
`tools/heroes/agent_premium.py`: 15 777 Dreiecke, Skelett, Bewegungen Idle, Pose, Shoot, Victory.

**Noch nicht im Spiel.** Name, Fähigkeiten und Preis sind offen. Die Datei liegt hier, damit eine Pilot-Version ihn zum
Ansehen vorübergehend an Iskas Stelle setzen kann: `release.json` nennt unter `"tausch"`, welche Datei im Bau ersetzt
wird (`.github/workflows/android-release.yml`). Im Spielordner `game/` wird dafür nichts geändert; die nächste Version
ohne `"tausch"` zeigt wieder Iska.
