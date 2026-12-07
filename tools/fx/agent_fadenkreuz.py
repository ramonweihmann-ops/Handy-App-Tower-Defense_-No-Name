"""Zeichnet die flachen Bilder für Mister Smoking (freigegebenes Mockup „Agent Doppeltipp“ vom 07.12.2026):
  game/fx/agent_fadenkreuz.png       rotes Fadenkreuz: Ring mit vier Strichen, dunkle Kante, roter Punkt
  game/fx/agent_fadenkreuz_gold.png  starke Fassung (Spezialfähigkeit „Im Visier“, Superfähigkeit „Zugriff“): goldener Innenring
  game/fx/agent_blitz.png            Blitzlicht an der Uhr: heller Kern, roter Schein, vier Strahlen
  game/fx/agent_schein.png           weicher runder Schein (Brandfleck am Ende des Lasers)
Maße wie im Mockup (dort 128 Pixel), hier doppelt so groß. Aufruf: python3 tools/fx/agent_fadenkreuz.py
"""
import math
import os
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), "..", "..", "game", "fx")
K = 4          # Überabtastung für glatte Kanten
S = 256        # Kantenlänge der fertigen Bilder
F = S / 128.0  # Maßstab gegenüber dem Mockup
DARK = (42, 10, 20, 255)
RED = (255, 77, 94, 255)
GOLD = (255, 211, 77, 255)


def ring(d, c, r, w, col):
    d.ellipse([c - r - w / 2, c - r - w / 2, c + r + w / 2, c + r + w / 2], outline=col, width=int(round(w)))


def tick(d, c, a, r0, r1, w, col):
    p0 = (c + math.cos(a) * r0, c + math.sin(a) * r0)
    p1 = (c + math.cos(a) * r1, c + math.sin(a) * r1)
    d.line([p0, p1], fill=col, width=int(round(w)))
    for p in (p0, p1):   # runde Enden
        d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=col)


def dot(d, c, r, col):
    d.ellipse([c - r, c - r, c + r, c + r], fill=col)


def fadenkreuz(strong):
    s = S * K
    u = F * K
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = s / 2
    for w, col in ((15, DARK), (8, RED)):
        ring(d, c, 40 * u, w * u, col)
        for k in range(4):
            tick(d, c, k * math.pi / 2, 26 * u, 56 * u, w * u, col)
    if strong:
        ring(d, c, 22 * u, 7 * u, DARK)
        ring(d, c, 22 * u, 3.5 * u, GOLD)
    dot(d, c, 8 * u, DARK)
    dot(d, c, 5 * u, GOLD if strong else RED)
    return im.resize((S, S), Image.LANCZOS)


def blitz():
    """Heller Kern, rosa Übergang, roter Schein nach außen, dazu vier schmale weiße Strahlen (für additive Darstellung)."""
    im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    px = im.load()
    c = (S - 1) / 2.0
    stops = [(0.0, (255, 255, 255, 1.0)), (0.18, (255, 170, 180, 0.95)), (0.5, (255, 40, 70, 0.45)), (1.0, (255, 40, 70, 0.0))]
    for y in range(S):
        for x in range(S):
            dx, dy = x - c, y - c
            t = min(1.0, math.hypot(dx, dy) / (c * 0.97))
            for (t0, c0), (t1, c1) in zip(stops, stops[1:]):
                if t <= t1:
                    f = (t - t0) / (t1 - t0)
                    col = [c0[i] + (c1[i] - c0[i]) * f for i in range(4)]
                    break
            # vier Strahlen: schmale Rauten entlang der Achsen
            a = col[3]
            r, g, b = col[0], col[1], col[2]
            for ax, ay in ((abs(dx), abs(dy)), (abs(dy), abs(dx))):
                half = 10.0 * (1.0 - ax / (c * 0.97))
                if half > 0 and ay < half:
                    k = min(1.0, (half - ay) / 1.5) * 0.95
                    r, g, b = r + (255 - r) * k, g + (255 - g) * k, b + (255 - b) * k
                    a = a + (1.0 - a) * k
            px[x, y] = (int(r), int(g), int(b), int(a * 255))
    return im


def schein():
    im = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
    px = im.load()
    c = 63.5
    for y in range(128):
        for x in range(128):
            t = min(1.0, math.hypot(x - c, y - c) / 62.0)
            px[x, y] = (255, 255, 255, int(255 * (1.0 - t) ** 2))
    return im


if __name__ == "__main__":
    fadenkreuz(False).save(os.path.join(OUT, "agent_fadenkreuz.png"), optimize=True)
    fadenkreuz(True).save(os.path.join(OUT, "agent_fadenkreuz_gold.png"), optimize=True)
    blitz().save(os.path.join(OUT, "agent_blitz.png"), optimize=True)
    schein().save(os.path.join(OUT, "agent_schein.png"), optimize=True)
    print("fertig")
