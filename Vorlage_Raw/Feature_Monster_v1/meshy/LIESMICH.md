# Feature-Monster v1 – Meshy-Rohmodelle (20.12.2026)

Fünf Modelle aus den Entwürfen in `../entwurf/` (vorn, links, hinten), erzeugt mit Meshy „Multi-Image to 3D“:
`ai_model latest`, Dreiecke 10.000 (Remesh), Textur ohne PBR, Symmetrie automatisch. Je etwa 30 Credits, zusammen
150 (vom Nutzer freigegeben). Noch ohne Skelett; Skelett und Bewegungen folgen nach `docs/MONSTER_EINBAU.md`.

| Datei | Monster | Welt | Skelett (geplant) |
|---|---|---|---|
| giftpfeilschuetze.glb | Giftpfeilschütze (Frosch, Schütze) | Giftsumpf, L21–25 | Zweibeiner |
| mechaniker_bot.glb | Mechaniker-Bot (Heiler) | Schrottwelt, L91–100 | Zweibeiner |
| schneeball_roller.glb | Schneeball-Roller (Schwarm) | Frostmond, L11–15 | eigenes (Kugel, `build_schleim.py`) |
| ballonfahrer.glb | Ballonfahrer (Träger) | Wolkenstadt, L101–110 | eigenes (Ballon und Korb) |
| skarabaeus_koenigin.glb | Skarabäus-Königin (Brüter, sechs Beine) | Tempelplanet, L131–140 | eigenes (`build_v8.py kaefer`) |

`vorschau_5_modelle.png`: je Modell vorn, Seite, hinten, schräg.

## Skelett und Bewegungen (20.12.2026) → `../skelett/`

- **Giftpfeilschütze, Mechaniker-Bot:** Meshy-Auto-Rigging (je 5 Credits, zusammen 10, vom Nutzer freigegeben),
  dann `meshy_api_knochen.py` und `build_zweibeiner.py` (7.000 Dreiecke), Bewegungen Walk, Run, Attack.
- **Schneeball-Roller:** `build_schleim.py` (5.000 Dreiecke, Schwere 1,2): Hüpfen und Zuschnappen.
- **Ballonfahrer:** neues `tools/monsters/build_ballon.py` (7.000 Dreiecke): Ballon und Korb getrennt, Fly (Schweben,
  Korb pendelt nach) und Attack (Korb schwingt weit nach vorn).
- **Skarabäus-Königin:** `build_v8.py kaefer` (sechs Beine, Dreifuß-Gang, Aufbäumen).
- `feature_bewegung.gif`: Laufen und Angriff aller fünf. Einbau ins Spiel erst nach Freigabe durch den Nutzer.
