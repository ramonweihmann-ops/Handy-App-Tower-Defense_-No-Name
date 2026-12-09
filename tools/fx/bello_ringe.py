"""Bilder für Bellos Bellen (freigegebenes Mockup „Hundeangriff“, 06.12.2026, Funktion ringTex):
  game/fx/bello_ring_<art>.png  Kreis am Boden unter der Druckwelle, Ansicht genau von oben, Mitte frei.
      Ein schmales Band in drei Tönen (dunkle Kante, Farbe, helle Mitte), dazu je Art ein Schmuck:
      norm  cremeweiß und korallrot (Grundangriff)
      wut   zackig, cremeweiß und rot, mit acht gelben Sternchen (Superfähigkeit „Ausraster“)
      eis   hellblau mit zwölf Eiskristallen (Symbiose „Schlittenhund“ mit Kalle)
      feuer cremeweiß und rot mit vierzehn Flammen außen (Symbiose „Feueralarm“ mit Fritzi)
      blitz cremeweiß und rot mit einem violetten Zickzack-Blitz rundum (Symbiose „Donnerwetter“ mit Volta)
  game/fx/bello_einschlag.webp + .json  Treffer am Ziel aus Vorlage_Raw/Schusseffekte_fliegerhund_v1 (ChatGPT,
      12 Bilder, 24 je Sekunde), verlustfrei mit Alpha übernommen.
Aufruf: python3 tools/fx/bello_ringe.py
"""
import json, math, os
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
OUT = os.path.join(ROOT, "game", "fx")
SS = 4                     # Überabtastung für weiche Kanten
N = 256 * SS
C = N / 2

## Farben je Art: helle Mitte, Farbe, dunkle Kante (wie RCOL im Mockup; das Band am Boden nutzt nur norm und eis)
PAL = {"norm": ("#FFF3D6", "#E8483C", "#A3261F"), "eis": ("#F1FCFF", "#6CC8FF", "#2A6FC4"),
       "feuer": ("#FFE27A", "#FF8A1E", "#B8401A"), "blitz": ("#F0EAFF", "#8A6CF5", "#4A32B8"),
       "wut": ("#FFC928", "#E8483C", "#8A1C17")}


def pt(r, a):
    return (C + math.cos(a) * r * SS, C + math.sin(a) * r * SS)


def ring_path(r, jag, n):
    return [pt(r + ((jag if i % 2 else -jag) if jag else 0.0), i / n * math.tau) for i in range(n + 1)]


def band(dr, pal, r, w, jag):
    path = ring_path(r, jag, 44 if jag else 144)
    for width, col in ((w + 8, pal[2]), (w + 4, pal[1]), (max(2, w - 3), pal[0])):
        dr.line(path, fill=col, width=int(width * SS), joint="curve")


def star(dr, cx, cy, rot, outer, inner, n, fill, edge):
    p = []
    for q in range(n * 2):
        rr = (outer if q % 2 == 0 else inner) * SS
        a = rot + q * math.pi / n
        p.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    dr.polygon(p, fill=fill, outline=edge, width=int(1.5 * SS))


def rotated(points, a):
    ca, sa = math.cos(a), math.sin(a)
    return [(C + (x * ca - y * sa) * SS, C + (x * sa + y * ca) * SS) for x, y in points]


def quad(p0, p1, p2, steps=8):
    out = []
    for i in range(steps + 1):
        t = i / steps
        out.append(((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0],
                    (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]))
    return out


def ring(kind):
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    dr = ImageDraw.Draw(im)
    pal = PAL[kind] if kind in ("norm", "eis") else PAL["norm"]   # wie im Mockup: das Band nur bei Eis in Blau
    band(dr, pal, 106, 5, 7 if kind == "wut" else 0)
    if kind == "wut":
        for i in range(8):
            a = i / 8 * math.tau + 0.2
            x, y = pt(119, a)
            star(dr, x, y, a, 8, 3, 4, "#FFC928", "#A3261F")
    elif kind == "feuer":
        for i in range(14):
            a = i / 14 * math.tau
            outer = quad((110, -9), (122, -4), (127, 5)) + quad((127, 5), (118, 4), (110, 9))
            inner = quad((110, -5), (117, -2), (120, 3)) + quad((120, 3), (114, 3), (110, 5))
            dr.polygon(rotated(outer, a), fill="#FF8A1E")
            dr.polygon(rotated(inner, a), fill="#FFD84A")
    elif kind == "blitz":
        zig = [pt(98 + (8 if i % 2 else -8), i / 40 * math.tau) for i in range(41)]
        dr.line(zig, fill="#5B3FD9", width=7 * SS, joint="curve")
        dr.line(zig, fill="#E9E2FF", width=3 * SS, joint="curve")
    elif kind == "eis":
        for i in range(12):
            a = i / 12 * math.tau
            dr.polygon(rotated([(113, 0), (119, -5), (127, 0), (119, 5)], a), fill="#F1FCFF", outline="#2A6FC4", width=int(1.5 * SS))
    im = im.resize((256, 256), Image.LANCZOS)
    im.save(os.path.join(OUT, "bello_ring_%s.png" % kind), optimize=True)


def einschlag():
    src = os.path.join(ROOT, "Vorlage_Raw/Schusseffekte_fliegerhund_v1/fliegerhund_einschlag/")
    sheet = Image.open(src + "fliegerhund_einschlag_sheet.png").convert("RGBA")
    sheet.save(os.path.join(OUT, "bello_einschlag.webp"), "WEBP", lossless=True, quality=100, method=6, exact=True)
    d = json.load(open(src + "fliegerhund_einschlag.json"))
    info = {"frames": d["frames"], "cols": d["cols"], "rows": d["rows"], "fps": d["fps"], "loop": False,
            "anker": d["anker"], "groesse_m": 1.5, "frame_px": d["frame_px"][0], "v2": True, "tempo": 1.0}
    with open(os.path.join(OUT, "bello_einschlag.json"), "w") as f:
        json.dump(info, f)


if __name__ == "__main__":
    for k in PAL:
        ring(k)
    einschlag()
    print("fertig")
