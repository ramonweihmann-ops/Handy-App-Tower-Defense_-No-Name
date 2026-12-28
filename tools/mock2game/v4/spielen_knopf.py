#!/usr/bin/env python3
"""Startbild ohne Symbol „Modi“ und ohne Beschriftung auf dem Spielen-Knopf (freigegeben 28.12.2026, Fassung A).

Die Modi öffnen sich seitdem über SPIELEN; die Beschriftung zeichnet das Spiel genau mittig (HomeScreen, PlayLabel).
Einmal nach dem Export des Mockups laufen lassen, danach tools/i18n/textfrei.py:

    python3 tools/mock2game/v4/spielen_knopf.py     # ändert game/ui_mock/home/main_bg.webp und layout.json,
                                                    # schreibt game/ui/spielen_knopf.webp
"""
import json
import os
import numpy as np
from PIL import Image

HOME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "game", "ui_mock", "home")
K = 3  # Bildpunkte je Mockup-Punkt


def fill_row(a, x0, x1, y0, y1, soft):
    """Rechteck zeilenweise aus den Farben links und rechts daneben füllen, mit weichem Rand"""
    left = a[y0:y1, x0 - 12:x0 - 2].mean(1, keepdims=True)
    right = a[y0:y1, x1 + 2:x1 + 12].mean(1, keepdims=True)
    if soft:
        ker = np.ones(13) / 13
        for side in (left, right):
            for c in range(3):
                side[:, 0, c] = np.convolve(np.pad(side[:, 0, c], 6, mode="edge"), ker, "valid")
    t = np.linspace(0, 1, x1 - x0)[None, :, None]
    f = left * (1 - t) + right * t + np.random.default_rng(1).normal(0, 1.0, (y1 - y0, x1 - x0, 1))
    m = np.ones((y1 - y0, x1 - x0, 1))
    if soft:
        ramp = np.linspace(0, 1, 9)[1:]
        m[:8, :, 0] *= ramp[:, None]
        m[-8:, :, 0] *= ramp[::-1, None]
    a[y0:y1, x0:x1] = a[y0:y1, x0:x1] * (1 - m) + f * m


p = os.path.join(HOME, "main_bg.webp")
a = np.array(Image.open(p).convert("RGB")).astype(float)
fill_row(a, 322 * K, 382 * K, 435 * K, 499 * K, True)      # Symbol „Modi“
fill_row(a, 140 * K, 262 * K, 660 * K, 702 * K, False)     # Dreieck und SPIELEN
Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(p, quality=93, method=6)

p = os.path.join(HOME, "layout.json")
d = json.load(open(p, encoding="utf-8"))
main = d["states"]["main"]
main["buttons"] = [b for b in main["buttons"] if b["label"] != "Spielmodi"]
main["live"] = [e for e in main["live"] if e.get("button") != 16]
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))

# Derselbe Knopf freigestellt mit Schatten: game/ui/spielen_knopf.webp, für die Auswahl „Spielmodi“ (ModesBoard).
# Ausschnitt in Mockup-Punkten: BOX; Umriss: zwei Pillen (Goldfläche und dunkle Unterkante), vierfach geglättet.
from PIL import ImageChops, ImageDraw, ImageFilter  # noqa: E402

BOX = (60, 648, 270, 76)
Q = 4
im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
mask = Image.new("L", (BOX[2] * K * Q, BOX[3] * K * Q), 0)
dr = ImageDraw.Draw(mask)
for dy in (0.0, 5.6):
    x0, y0, x1, y1 = [v * K * Q for v in (68.9 - BOX[0], 653.9 + dy - BOX[1], 319.5 - BOX[0], 705.1 + dy - BOX[1])]
    dr.rounded_rectangle((x0, y0, x1, y1), (y1 - y0) / 2, fill=255)
mask = mask.resize((BOX[2] * K, BOX[3] * K), Image.LANCZOS)
part = im.crop((BOX[0] * K, BOX[1] * K, (BOX[0] + BOX[2]) * K, (BOX[1] + BOX[3]) * K)).convert("RGBA")
part.putalpha(mask)
shade = Image.new("RGBA", part.size, (8, 3, 30, 255))
shade.putalpha(ImageChops.offset(mask, 0, 4 * K).filter(ImageFilter.GaussianBlur(4 * K)).point(lambda v: v * 0.5))
Image.alpha_composite(shade, part).save(os.path.join(HOME, "..", "..", "ui", "spielen_knopf.webp"), quality=95, method=6)
