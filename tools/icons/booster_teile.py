# Symbol „Booster-Teile“ (gemalt, Lieferung Vorlage_Raw/Booster_Teile_v1/booster_teile.png) ins Spiel bringen:
#   1. game/ui/icons/booster_parts.webp: Motiv auf seine Ausdehnung zugeschnitten, 256 Pixel, wenig Rand wie die
#      anderen Symbole in game/ui/icons (Preise im Fenster „Booster“, Feier beim Öffnen einer Booster-Truhe)
#   2. game/ui_mock/booster/main_bg.webp: das gezeichnete Zahnrad im Kasten „Booster-Teile“ ist ins Bild des Mockups
#      eingebrannt; es wird mit dem Verlauf des Kastens übermalt und durch das gemalte Symbol ersetzt (mit dem
#      Schlagschatten, den das Mockup allen Booster-Symbolen gibt)
# Aufruf (im Hauptordner): python3 tools/icons/booster_teile.py
# Nur einmal auf das Bild aus dem Mockup-Export anwenden: ein zweiter Lauf findet kein Zahnrad mehr und malt den
# Kasten nur neu aus (das Ergebnis bleibt gleich).
import json, os
from PIL import Image, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "Vorlage_Raw/Booster_Teile_v1/booster_teile.png")
ICON = os.path.join(ROOT, "game/ui/icons/booster_parts.webp")
BG_DIR = os.path.join(ROOT, "game/ui_mock/booster")

# Kasten „Booster-Teile“ im Mockup (Punkte): Zahnrad mit Schatten, Mitte des neuen Symbols, Größe
ERASE = (232.0, 562.0, 292.0, 618.0)     # links, oben, rechts, unten
CENTER = (265.7, 588.0)
SIZE = 54.0
SAMPLE_L, SAMPLE_R = (222.0, 229.0), (296.0, 300.0)   # Spalten links und rechts vom Zahnrad: Verlauf des Kastens


def make_icon(px: int) -> Image.Image:
    im = Image.open(SRC).convert("RGBA")
    bb = im.split()[3].point(lambda a: 255 if a > 8 else 0).getbbox()
    side = max(bb[2] - bb[0], bb[3] - bb[1])
    pad = round(side * 0.04)
    cx, cy = (bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2
    half = side / 2 + pad
    sq = im.crop((round(cx - half), round(cy - half), round(cx + half), round(cy + half)))
    return sq.resize((px, px), Image.LANCZOS)


def patch_bg(icon: Image.Image) -> None:
    lay = json.load(open(os.path.join(BG_DIR, "layout.json")))
    st = lay["states"]["main"]
    k = float(lay["scale"])
    top = float(st["bg_rows"][0][0])
    path = os.path.join(BG_DIR, st["bg"])
    bg = Image.open(path).convert("RGBA")
    px = bg.load()
    X = lambda x: round(x * k)
    Y = lambda y: round((y - top) * k)
    x0, y0, x1, y1 = X(ERASE[0]), Y(ERASE[1]), X(ERASE[2]), Y(ERASE[3])
    for y in range(y0, y1):
        # Farbe links und rechts als Mittel einiger Spalten, dazwischen gleichmäßig überblenden
        cols = []
        for a, b in (SAMPLE_L, SAMPLE_R):
            vals = [px[x, y] for x in range(X(a), X(b))]
            cols.append(tuple(sum(v[i] for v in vals) / len(vals) for i in range(4)))
        for x in range(x0, x1):
            t = (x - X(SAMPLE_L[1])) / max(1, X(SAMPLE_R[0]) - X(SAMPLE_L[1]))
            t = min(max(t, 0.0), 1.0)
            px[x, y] = tuple(round(cols[0][i] * (1 - t) + cols[1][i] * t) for i in range(4))
    s = round(SIZE * k)
    ic = icon.resize((s, s), Image.LANCZOS)
    pos = (round(CENTER[0] * k - s / 2), round((CENTER[1] - top) * k - s / 2))
    # Schlagschatten wie im Mockup: 0 3px 3px rgba(0,0,0,0.4)
    sh = Image.new("RGBA", ic.size, (0, 0, 0, 0))
    sh.putalpha(ic.split()[3].point(lambda a: round(a * 0.4)))
    pad = round(6 * k)
    shl = Image.new("RGBA", (s + pad * 2, s + pad * 2), (0, 0, 0, 0))
    shl.paste(sh, (pad, pad))
    shl = shl.filter(ImageFilter.GaussianBlur(1.5 * k))
    bg.alpha_composite(shl, (pos[0] - pad, pos[1] - pad + round(3 * k)))
    bg.alpha_composite(ic, pos)
    bg.save(path, "WEBP", quality=88, method=6)


if __name__ == "__main__":
    icon = make_icon(512)
    icon.resize((256, 256), Image.LANCZOS).save(ICON, "WEBP", quality=90, method=6)
    patch_bg(icon)
    print("fertig:", ICON, "und", os.path.join(BG_DIR, "main_bg.webp"))
