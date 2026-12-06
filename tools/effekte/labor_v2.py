#!/usr/bin/env python3
"""Gemalte Explosionen aus Vorlage_Raw/Effekte_ChatGPT_v2 ins Labor übernehmen: game/fx_labor/<name>.webp + .json.
Nur zum Vergleich im echten Kampf (Schalter --fx-labor, game/tests/fx_show.gd Modus „vergleich“); das Spiel zeigt
weiter die Bildfolgen aus game/fx/. game/fx_labor/ ist von der Ausfuhr ausgenommen (export_presets.cfg).

Raster, Bildrate, Anker und Schleife kommen aus der Lieferung. Die Abspielwerte, mit denen der heutige Effekt im
Spiel kalibriert ist (Kachelgröße je Radius, Tempo, Ausblenden, deckend, Weltgröße), werden übernommen, damit sich
im Vergleich nur die Malerei unterscheidet. Aufruf aus dem Hauptordner: python3 tools/effekte/labor_v2.py"""
import json
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "Vorlage_Raw", "Effekte_ChatGPT_v2")
GAME = os.path.join(ROOT, "game", "fx")
DST = os.path.join(ROOT, "game", "fx_labor")
NAMES = ["brocken_explosion", "luftangriff_explosionsreihe", "rollo_einschlag"]
# Abspielwerte des heutigen Effekts, die im Labor gleich bleiben sollen
KALIBRIERUNG = ("groesse_m", "deckend", "gerichtet", "tempo", "ausblenden_s", "kachel_je_radius", "kachel_min_m",
                "kachel_max_m")


def main():
    os.makedirs(DST, exist_ok=True)
    for name in NAMES:
        meta = json.load(open(os.path.join(SRC, name, name + ".json")))
        im = Image.open(os.path.join(SRC, name, name + "_sheet.png")).convert("RGBA")
        cols, rows = int(meta["cols"]), int(meta["rows"])
        im.save(os.path.join(DST, name + ".webp"), "WEBP", quality=90, method=6)
        info = {k: meta[k] for k in ("frames", "cols", "rows", "fps", "loop", "anker", "groesse_m") if k in meta}
        info["frame_px"] = im.width // cols
        heute = os.path.join(GAME, name + ".json")
        if os.path.isfile(heute):
            alt = json.load(open(heute))
            info.update({k: alt[k] for k in KALIBRIERUNG if k in alt})
        info["quelle"] = "Vorlage_Raw/Effekte_ChatGPT_v2/" + name
        json.dump(info, open(os.path.join(DST, name + ".json"), "w"), ensure_ascii=False)
        print(name, info)


if __name__ == "__main__":
    main()
