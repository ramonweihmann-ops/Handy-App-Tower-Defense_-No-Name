"""Freigestellte Bilder der fünf Feature-Monster für das Fenster „Was ist neu?“ (game/ui/neu/).
Aufruf aus dem Hauptordner: python3 tools/challenge/neuigkeiten_monster.py"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
QUELLE = ROOT / "Vorlage_Raw/Feature_Monster_v1/entwurf"
ZIEL = ROOT / "game/ui/neu"
NAMEN = ["schneeball_roller", "giftpfeilschuetze", "mechaniker_bot", "ballonfahrer", "skarabaeus_koenigin"]
N = 800


def frei(pfad):
    im = Image.open(pfad).convert("RGB").resize((N, N), Image.LANCZOS)
    m = im.copy()
    for ecke in [(1, 1), (N - 2, 1), (1, N - 2), (N - 2, N - 2)]:
        ImageDraw.floodfill(m, ecke, (255, 0, 255), thresh=36)
    al = Image.new("L", im.size, 255)
    al.putdata([0 if p == (255, 0, 255) else 255 for p in m.getdata()])
    al = al.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.2))
    im.putalpha(al)
    im = im.crop(al.getbbox())
    im.thumbnail((240, 200), Image.LANCZOS)
    return im


ZIEL.mkdir(parents=True, exist_ok=True)
for n in NAMEN:
    frei(QUELLE / f"{n}_vorn.png").save(ZIEL / f"{n}.webp", quality=90, method=6)
