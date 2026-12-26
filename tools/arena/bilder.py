#!/usr/bin/env python3
"""Baut die Bilder der Weltraumschlacht: python3 tools/arena/bilder.py <Ordner aus figuren.sh>
Ergebnis in game/ui/arena/: Figurenbögen, drei Arenen, Vorschaubilder, Effektblatt, Kartensymbole sowie game/data/arena.json
(Fußpunkt der Figuren, Tore und Laufgrenze aus den Lieferungen von ChatGPT)."""
import json, math, pathlib, sys
from PIL import Image, ImageDraw, ImageFilter

W = pathlib.Path(__file__).resolve().parents[2]
AUS = W / "game/ui/arena"
AUS.mkdir(parents=True, exist_ok=True)
QU = pathlib.Path(sys.argv[1])
MONSTER = ["schleim", "krabbler", "flatterer", "zombie", "brecher", "schlange", "schuetze", "schuetze_los", "komet"]
HELL = {"zombie": 1.55, "flatterer": 1.55}  # dunkle Figuren, sonst auf Lava und Neon kaum zu sehen
fuss = {}
for n in MONSTER:
    if "--nur-figuren" in sys.argv and not (QU / f"{n}.png").exists():
        continue   # nur die gelieferten Bögen erneuern
    im = Image.open(QU / f"{n}.png").convert("RGBA")
    z = im.width // 12
    a = im.getchannel("A")
    hart = a.point(lambda v: 255 if v > 90 else 0)
    e = sorted(hart.crop((f * z, 0, f * z + z, z)).getbbox()[3] / z for f in range(12))
    fuss[n] = round(e[-1] - .075, 3)
    if n in HELL:
        rgb = im.convert("RGB").point(lambda v: min(255, round(v * HELL[n])))
        im = Image.merge("RGBA", (*rgb.split(), a))
    im.save(AUS / f"{n}.webp", quality=88, method=6)

if "--nur-figuren" in sys.argv:
    p = W / "game/data/arena.json"
    alt = json.load(open(p))
    alt["fuss"].update(fuss)
    json.dump(alt, open(p, "w"), ensure_ascii=False, separators=(",", ":"))
    print(fuss)
    sys.exit()

ARENEN = [("neon", "Arena_Komet_v1/arena_komet", "Neonring", "Metall und Neonlicht im Weltall", "ff9d4a"),
          ("frost", "Weltraumschlacht_Arenen_v1/arena_2_frostkrater", "Frostkrater", "Dunkles Eis unter Polarlichtern", "7af5ff"),
          ("lava", "Weltraumschlacht_Arenen_v1/arena_3_lavaschmiede", "Lavaschmiede", "Basalt mitten im Lavasee", "ffd34a")]
daten = {"fuss": fuss, "arenen": {}}
for id_, pfad, name, text, farbe in ARENEN:
    j = json.load(open(W / f"Vorlage_Raw/{pfad}.json"))
    im = Image.open(W / f"Vorlage_Raw/{pfad}.png").convert("RGB")
    k = im.width / 1536  # Koordinaten auf 1536 × 1024 umrechnen, Ursprung ist der Heldenstart
    ox, oy = j["heldenstart"][0] / k, j["heldenstart"][1] / k
    p = lambda q: [round(q[0] / k - ox, 1), round(q[1] / k - oy, 1)]
    tore = [[p(t["markierung"]), p(t["eintritt"])] for t in j["tore"]]
    daten["arenen"][id_] = {"name": name, "text": text, "farbe": farbe, "tore": tore, "start": [ox, oy]}
    if id_ == "neon":
        daten["grenze"] = [p(q) for q in j["empfohlene_laufgrenze"]]
    # oben in den Sternenhimmel auslaufen lassen (7 % der Höhe, dort liegt die Anzeige)
    h = im.height
    m = Image.new("L", (1, h), 255)
    for y in range(int(h * .07)):
        m.putpixel((0, y), round(255 * y / (h * .07)))
    voll = im.copy()
    voll.putalpha(m.resize(im.size))
    voll.save(AUS / f"arena_{id_}.webp", quality=86, method=6)
    im.resize((720, 480), Image.LANCZOS).save(AUS / f"klein_{id_}.webp", quality=84, method=6)
json.dump(daten, open(W / "game/data/arena.json", "w"), ensure_ascii=False, separators=(",", ":"))

# Effektblatt: 8 Felder zu 64 Punkten in einem Bild, damit alles in einem Zug gezeichnet wird
G = 8
blatt = Image.new("RGBA", (512, 64), (0, 0, 0, 0))
def feld(i, malen, weich=0):
    f = Image.new("RGBA", (64 * G, 64 * G), (0, 0, 0, 0))
    malen(ImageDraw.Draw(f))
    if weich:
        f = f.filter(ImageFilter.GaussianBlur(weich * G))
    blatt.paste(f.resize((64, 64), Image.LANCZOS), (64 * i, 0))
P = lambda *q: [(x * G, y * G) for x, y in q]
def kristall(dunkel, mitte, hell):
    def m(d):
        d.polygon(P((32, 2), (53, 32), (32, 62), (11, 32)), fill=(26, 18, 56, 255))
        d.polygon(P((32, 7), (49, 32), (32, 57), (15, 32)), fill=mitte)
        d.polygon(P((32, 57), (49, 32), (32, 32)), fill=dunkel)
        d.polygon(P((32, 7), (32, 30), (15, 32)), fill=hell)
    return m
feld(0, kristall((20, 160, 205, 255), (47, 217, 245, 255), (230, 254, 255, 255)))
feld(1, kristall((214, 140, 24, 255), (255, 197, 61, 255), (255, 241, 191, 255)))
kreis = lambda r, f: (lambda d: d.ellipse([(32 - r) * G, (32 - r) * G, (32 + r) * G, (32 + r) * G], fill=f))
feld(2, kreis(27, (10, 4, 40, 255)), 1.5)
feld(3, kreis(28, (255, 255, 255, 255)))
def boese(d):
    kreis(29, (120, 12, 66, 255))(d); kreis(25, (255, 93, 158, 255))(d)
    d.ellipse([16 * G, 15 * G, 36 * G, 35 * G], fill=(255, 224, 238, 255))
feld(4, boese)
schein = Image.new("RGBA", (64, 64), (255, 255, 255, 0))
for y in range(64):
    for x in range(64):
        d = math.hypot(x - 31.5, y - 31.5) / 31.5
        schein.putpixel((x, y), (255, 255, 255, round(255 * max(0, 1 - d) ** 1.4)))
blatt.paste(schein, (64 * 5, 0))
def spur(d):  # Leuchtspur nach rechts: hinten schmal und durchsichtig, vorn rund
    for x in range(4, 56):
        k = (x - 4) / 52
        d.rectangle([x * G, (32 - 3 - 9 * k) * G, (x + 1) * G, (32 + 3 + 9 * k) * G], fill=(255, 255, 255, round(255 * k)))
    d.ellipse([44 * G, 20 * G, 62 * G, 44 * G], fill=(255, 255, 255, 255))
feld(6, spur)
def rakete(d):
    d.polygon(P((4, 32), (22, 22), (22, 42)), fill=(255, 190, 90, 230))
    d.polygon(P((12, 32), (22, 26), (22, 38)), fill=(255, 245, 200, 255))
    d.polygon(P((18, 14), (32, 22), (32, 42), (18, 50)), fill=(26, 18, 56, 255))
    d.rounded_rectangle([20 * G, 20 * G, 62 * G, 44 * G], 12 * G, fill=(26, 18, 56, 255))
    d.rounded_rectangle([23 * G, 23 * G, 59 * G, 41 * G], 9 * G, fill=(236, 74, 60, 255))
    d.rounded_rectangle([25 * G, 25 * G, 52 * G, 30 * G], 2 * G, fill=(255, 160, 140, 255))
feld(7, rakete)
blatt.save(AUS / "effekte.webp", lossless=True, method=6)

SVG = '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 100 100" fill="none" stroke-linecap="round" stroke-linejoin="round">%s</svg>\n'
for n, i in {
    "flink": '<path d="M34 16h26v36l22 10c6 3 8 8 8 16H34z" fill="#8ff04d" stroke="#1a1238" stroke-width="5"/><path d="M34 78h56v8H34z" fill="#fff4d7" stroke="#1a1238" stroke-width="5"/><path d="M8 34h16M4 52h20M10 70h14" stroke="#7ff4ff" stroke-width="6"/>',
    "magnet": '<path d="M20 22v32a30 30 0 0060 0V22H62v32a12 12 0 01-24 0V22z" fill="#ff5d7a" stroke="#1a1238" stroke-width="5"/><path d="M20 22h18v14H20zM62 22h18v14H62z" fill="#fff" stroke="#1a1238" stroke-width="5"/>',
    "heil": '<path d="M50 86C20 64 12 48 14 34c3-18 26-22 36-4 10-18 33-14 36 4 2 14-6 30-36 52z" fill="#ff5d7a" stroke="#1a1238" stroke-width="5"/><path d="M50 36v26M37 49h26" stroke="#fff" stroke-width="9"/>',
}.items():
    (AUS / f"lauf_{n}.svg").write_text(SVG % i)
print(fuss, sum(f.stat().st_size for f in AUS.iterdir() if f.suffix != ".import") // 1024, "KB")
