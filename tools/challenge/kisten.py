#!/usr/bin/env python3
"""Bilder für den Modus Challenge: drei Kisten (Bronze, Silber, Gold; zu und offen), umgefärbt aus der Shop-Truhe und
der Saison-Truhe, und drei Ausschnitte für das Fenster „Spielmodi“.  python3 tools/challenge/kisten.py"""
import os
import numpy as np
from PIL import Image

R = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game")
O = os.path.join(R, "ui/challenge")
grad = lambda g: g / 360 * 255


def teile(im):
    a = np.asarray(im.convert("RGBA")).astype(float)
    return np.asarray(Image.fromarray(a[..., :3].astype("uint8")).convert("HSV")).astype(float), a[..., 3]


def faerbe(im, koerper, art):
    h, al = teile(im)
    H, S, V = h[..., 0].copy(), h[..., 1].copy(), h[..., 2].copy()
    band = (H > grad(24)) & (H < grad(66)) & (S > 70) & (V > 95)
    b = koerper(H, S) & ~band
    farbe = lambda n, ton, satt, hell: np.stack([np.full(n, grad(ton)), np.full(n, satt), np.clip(hell, 0, 255)], -1)
    if art == "bronze":
        h[b] = farbe(b.sum(), 14, 175, V[b])
    elif art == "silber":
        h[b] = farbe(b.sum(), 215, 32, V[b] * 1.05 + 75)
        h[band] = farbe(band.sum(), 203, 150, V[band])
    elif art == "gold":
        h[b] = farbe(b.sum(), 42, 205, V[b] * 1.05 + 75)
        h[band] = farbe(band.sum(), 278, 190, V[band] * 0.88)
    out = Image.fromarray(np.clip(h, 0, 255).astype("uint8"), "HSV").convert("RGB")
    out.putalpha(Image.fromarray(al.astype("uint8")))
    return out


def ablegen(im, name, seite):
    im = im.copy()
    im.thumbnail((seite, seite), Image.LANCZOS)
    im.save(os.path.join(O, name + ".webp"), quality=90)


zu = Image.open(os.path.join(R, "ui_mock/shop_angebote/main_live_chest.webp")).convert("RGBA")
zu = zu.crop(zu.getbbox())
auf = Image.open(os.path.join(R, "ui/liga/saison_truhe.webp")).convert("RGBA")
auf = auf.crop(auf.getbbox())
braun = lambda H, S: ((H < grad(25)) | (H > grad(300))) & (S > 25)
violett = lambda H, S: (H > grad(262)) & (H < grad(320)) & (S > 60)
for i, art in enumerate(["bronze", "silber", "gold"], 1):
    ablegen(faerbe(zu, braun, art) if i > 1 else zu, f"kiste_{i}", 320)
    ablegen(faerbe(auf, violett, art), f"kiste_{i}_offen", 420)
modi = Image.open(os.path.join(R, "ui_mock/spielmodi/main_bg.webp")).convert("RGB")
for name, r in {"modus_mehrspieler": (87, 440, 1083, 886), "modus_ueberleben": (90, 1416, 366, 1692),
                "modus_raumschlacht": (90, 1944, 366, 2220)}.items():
    ablegen(modi.crop(r), name, 760)
