#!/usr/bin/env python3
"""Vergleich der Kampfeffekte heute | gemalt aus zwei Läufen von game/tests/fx_show.gd (Modus „vergleich“).
Aufruf: python3 tools/effekte/vergleich_bilder.py <ordner>   (mit Unterordnern heute/ und gemalt/)
Schreibt <ordner>/effekte_vergleich.png (vier Zeitpunkte, je heute links und gemalt rechts) und
<ordner>/effekte_vergleich.gif (beide nebeneinander, 30 Bilder je Sekunde, wie im Spiel jedes zweite Bild bei 60)."""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

d = sys.argv[1]
n = len([f for f in os.listdir(os.path.join(d, "heute")) if f.endswith(".png")])
try:
    FONT = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
except OSError:
    FONT = None


def bild(run, i):
    return Image.open(os.path.join(d, run, "vergleich_%02d.png" % i)).convert("RGB")


w, h = bild("heute", 0).size
# nur der Teil der Brücke, auf dem die Effekte ausgelöst werden, vergrößert
box = (round(w * 0.15), round(h * 0.17), round(w * 0.85), round(h * 0.44))
ZOOM = 1.6
cw, ch = round((box[2] - box[0]) * ZOOM), round((box[3] - box[1]) * ZOOM)


def ausschnitt(run, i):
    return bild(run, i).crop(box).resize((cw, ch), Image.LANCZOS)


# Zeitpunkte in Sekunden nach dem Auslösen (ein gespeichertes Bild = 2/60 s)
MOMENTE = [0.1, 0.23, 0.4, 0.6]
pad, head = 12, 34
sheet = Image.new("RGB", (2 * cw + pad * 3, len(MOMENTE) * (ch + head) + pad), (238, 236, 244))
dr = ImageDraw.Draw(sheet)
y = 0
for t in MOMENTE:
    i = min(n - 1, round(t * 30))
    for k, run in enumerate(("heute", "gemalt")):
        x = pad + k * (cw + pad)
        sheet.paste(ausschnitt(run, i), (x, y + head))
        dr.text((x + 4, y + 8), "%s · %.2f s nach dem Auslösen" % (run, i / 30.0), fill=(40, 30, 70), font=FONT)
    y += ch + head
sheet.save(os.path.join(d, "effekte_vergleich.png"))

frames = []
for i in range(n):
    f = Image.new("RGB", (2 * cw + pad, ch + head), (238, 236, 244))
    fd = ImageDraw.Draw(f)
    for k, run in enumerate(("heute", "gemalt")):
        f.paste(ausschnitt(run, i), (k * (cw + pad), head))
        fd.text((k * (cw + pad) + 6, 8), run, fill=(40, 30, 70), font=FONT)
    frames.append(f.resize((f.width * 3 // 4, f.height * 3 // 4), Image.LANCZOS))
frames[0].save(os.path.join(d, "effekte_vergleich.gif"), save_all=True, append_images=frames[1:],
               duration=[66] * (n - 1) + [900], loop=0)
print("fertig", n, "Bilder")
