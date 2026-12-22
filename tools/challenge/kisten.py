#!/usr/bin/env python3
"""Bilder für den Modus Challenge: drei Kisten (zu und offen) und 16 Planeten-Abzeichen aus den ChatGPT-Bildern in
Vorlage_Raw/Challenge_Kisten_v1/entwurf und drei Ausschnitte für das Fenster „Spielmodi“.  python3 tools/challenge/kisten.py

Alle Kisten werden gleich beschnitten (CROP), damit zu und offen beim Aufspringen am selben Ort bleiben; die Lage der
runden Fassung darin steht in ChallengeBoard.SOCKET."""
import os
from PIL import Image

R = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "game")
O = os.path.join(R, "ui/challenge")


def ablegen(im, name, seite):
    im = im.copy()
    im.thumbnail((seite, seite), Image.LANCZOS)
    im.save(os.path.join(O, name + ".webp"), quality=90)


CROP = (36, 18, 1218, 1104)   # gemeinsamer Ausschnitt aller sechs Kisten (1254 x 1254)
E = os.path.join(os.path.dirname(R), "Vorlage_Raw/Challenge_Kisten_v1/entwurf")
for i, art in enumerate(["einfach", "mittel", "schwer"], 1):
    for zustand, endung in (("zu", ""), ("offen", "_offen")):
        ablegen(Image.open(os.path.join(E, f"kiste_{art}_{zustand}.png")).convert("RGBA").crop(CROP), f"kiste_{i}{endung}", 480)
for n in sorted(os.listdir(os.path.join(E, "einzel"))):
    ablegen(Image.open(os.path.join(E, "einzel", n)).convert("RGBA"), "abzeichen_" + n[3:-4], 160)
modi = Image.open(os.path.join(R, "ui_mock/spielmodi/main_bg.webp")).convert("RGB")
for name, r in {"modus_mehrspieler": (87, 440, 1083, 886), "modus_ueberleben": (90, 1416, 366, 1692),
                "modus_raumschlacht": (90, 1944, 366, 2220)}.items():
    ablegen(modi.crop(r), name, 760)
