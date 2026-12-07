"""Zeichnet die zwei flachen Bilder für Jaspas Sternensplitter (freigegebenes Mockup vom 06.12.2026):
  game/fx/jaspa_treffer.png  Blitzlicht am Treffer: vierzackiger Stern, dunkle Kante, Cyan, helle Mitte
  game/fx/jaspa_ring.png     Zackenring am Boden, wo das Prachtstück zerspringt
Aufruf: python3 tools/fx/jaspa_stern.py
"""
import math
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "game", "fx")
K = 4  # Überabtastung für glatte Kanten


def star(cx, cy, R, r, n, rot=0.0):
    return [(cx + math.cos(rot + i * math.pi / n) * (r if i % 2 else R),
             cy + math.sin(rot + i * math.pi / n) * (r if i % 2 else R)) for i in range(n * 2)]


def outline(d, pts, width, color):
    d.line(pts + [pts[0], pts[1]], fill=color, width=width, joint="curve")
    for p in pts:
        d.ellipse([p[0] - width / 2, p[1] - width / 2, p[0] + width / 2, p[1] + width / 2], fill=color)


def treffer():
    s = 128 * K
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = s / 2
    big = star(c, c, 58 * K, 15 * K, 4)
    outline(d, big, 7 * K, (14, 79, 122, 255))
    d.polygon(big, fill=(47, 192, 242, 255))
    d.polygon(star(c, c, 30 * K, 7 * K, 4), fill=(209, 255, 255, 255))
    im.resize((128, 128), Image.LANCZOS).save(os.path.join(OUT, "jaspa_treffer.png"))


def ring():
    s = 256 * K
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = s / 2
    pts = star(c, c, 118 * K, 84 * K, 8)
    outline(d, pts, 12 * K, (14, 79, 122, 255))
    outline(d, pts, 7 * K, (47, 192, 242, 255))
    im.resize((256, 256), Image.LANCZOS).save(os.path.join(OUT, "jaspa_ring.png"))


treffer()
ring()
