#!/usr/bin/env python3
"""Gemalte Beschriftungen aus dem Startbild und der Reiterleiste entfernen.

Im Mockup „Abenteuer-Pfad“ sind einige Wörter Teil des Bildes (SPIELEN, Täglich, Glücksrad, …, Reiterleiste). Auf Deutsch
bleibt das Bild, wie es ist; in anderen Sprachen legt das Spiel diese textfreien Flicken darüber und schreibt das Wort
selbst (scripts/ui/mock/painted_labels.gd). Braucht OpenCV:  pip install opencv-python-headless

    python3 tools/i18n/textfrei.py        # schreibt game/ui_mock/home/textfrei.webp und game/ui/nav_textfrei.webp

Beide Bilder sind Bögen: Die Flicken stehen untereinander, die Lage steht unten in PATCHES und in painted_labels.gd.
"""
import os
import cv2
import numpy as np
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..", "..", "game")
K = 3  # Bildpunkte je Mockup-Punkt
# (x, y, Breite, Höhe) in Mockup-Punkten, dazu die Schriftfarbe im Bild: hell oder dunkel
HOME = [(56, 71, 140, 19, "dunkel"), (164, 660, 92, 26, "dunkel"),
        (322, 242, 60, 16, "hell"), (322, 301, 60, 16, "hell"), (322, 360, 60, 16, "hell"), (322, 419, 60, 16, "hell"), (322, 479, 60, 16, "hell")]
NAV = [(14, 820, 60, 18, "hell"), (87, 820, 60, 18, "hell"), (163, 817, 64, 20, "gelb"), (243, 820, 62, 18, "hell"), (320, 820, 60, 18, "hell")]


def clean(bgr, r):
    x, y, w, h = [v * K for v in r[:4]]
    pad = 12
    y1 = min(bgr.shape[0], y + h + pad)
    part = bgr[y - pad:y1, x - pad:x + w + pad].copy()
    hsv = cv2.cvtColor(part, cv2.COLOR_BGR2HSV)
    v, s = hsv[..., 2].astype(int), hsv[..., 1].astype(int)
    if r[4] == "dunkel":
        m = v < 190
    elif r[4] == "gelb":
        m = v > 120
    else:
        m = (v > 130) & (s < 110)
    m = m.astype(np.uint8) * 255
    m[:pad] = 0
    m[pad + h:] = 0
    m[:, :pad] = 0
    m[:, pad + w:] = 0
    m = cv2.dilate(m, np.ones((9, 9), np.uint8))
    out = cv2.inpaint(part, m, 7, cv2.INPAINT_TELEA)
    return out[pad:pad + h, pad:pad + w]


def sheet(src, rects, dst, dy=0):
    im = Image.open(src).convert("RGBA")
    a = np.array(im)
    bgr = cv2.cvtColor(a[..., :3], cv2.COLOR_RGB2BGR)
    W = max(r[2] for r in rects) * K
    H = sum(r[3] for r in rects) * K
    out = np.zeros((H, W, 3), np.uint8)
    y = 0
    for r in rects:
        r = (r[0], r[1] - dy, *r[2:])
        c = clean(bgr, r)
        out[y:y + c.shape[0], :c.shape[1]] = c
        y += r[3] * K
    Image.fromarray(cv2.cvtColor(out, cv2.COLOR_BGR2RGB)).save(dst, lossless=True)
    print(dst, out.shape)


sheet(f"{ROOT}/ui_mock/home/main_bg.webp", HOME, f"{ROOT}/ui_mock/home/textfrei.webp")
sheet(f"{ROOT}/ui/nav_bar.webp", NAV, f"{ROOT}/ui/nav_textfrei.webp", 750)
