# Neue Erfolgsmeldung nach den freigegebenen Vorlagen (Vorlage_Raw/Neue_Erfolgsmeldung, Stand 03.11.2026).
# Die Vorlagen sind fertige Bilder ohne Ebenen; die angekündigten freigestellten Ebenen kamen bisher nicht. Dieses
# Werkzeug baut die Ebenen selbst nach (Mockup-Punkte 390 × 844, Bilder in dreifacher Auflösung). Maßgeblich für die
# Lage ist „edelsteine.png“, die einzige Vorlage im Handy-Format (852 × 1846 = 390 × 845 Punkte); die drei anderen
# sind gedrungener (977 × 1609) und liefern nur ihr Motiv, über die Plattform eingepasst (gleicher Bildmaßstab).
#   weltraum.webp     Hintergrund: der Weltraum aus „edelsteine.png“ ohne Schild, Texte, Edelstein, Plattform,
#                     Serienkasten und Knopf; die Stellen werden glatt aus der Umgebung aufgefüllt, dazu ein paar Sterne
#   schild.webp       grünes Pillen-Schild mit Goldrand und Metallkappen (Text „ABGEHOLT!“ schreibt das Spiel)
#   plattform.webp    schwebende Plattform: Glasscheibe mit leuchtendem Ring, cremefarbene Platte, Unterteil mit
#                     drei Lichtern
#   knopf.webp        grüner Knopf „SUPER!“ mit dunklerer Unterkante (Text schreibt das Spiel)
#   objekt_gems.webp, objekt_gold.webp, objekt_energy.webp
#                     Edelstein, Goldmünze und Blitz aus den Vorlagen freigestellt (vom Nutzer ausdrücklich
#                     übernommen; Schein und Funkeln zeichnet das Spiel)
#   layout.json       Lage der Texte, des Knopfs, der Bilder, der Motive und der Funkelsterne für SuccessScreen
# Aufruf (im Hauptordner): python3 tools/erfolg/erfolg_bauen.py
import json, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
VORLAGE = os.path.join(ROOT, "Vorlage_Raw/Neue_Erfolgsmeldung")
SRC = os.path.join(VORLAGE, "edelsteine.png")
OUT = os.path.join(ROOT, "game/ui_mock/erfolg")
K = 3            # Bildpunkte je Mockup-Punkt
SS = 2           # Überabtastung beim Zeichnen (Kantenglättung)
PX = 852.0 / 390.0   # Bildpunkte der Vorlagen je Mockup-Punkt (alle vier im gleichen Maßstab)

# Lage der Teile in Mockup-Punkten (gemessen an edelsteine.png)
BANNER = (195.0, 155.2, 291.0, 57.0)        # Mitte x, Mitte y, Breite (Goldrand außen), Höhe
PLATFORM = (193.7, 402.8)                   # Mitte des leuchtenden Rings
RING_FRONT_Y = 413.8                        # vorderster Punkt des Rings (Anker der Motive)
BUTTON = (195.0, 749.4, 258.0, 65.0)        # Mitte x, Mitte y, Breite, Höhe (mit Unterkante)
CHIP = (35.5, 580.0, 319.0, 35.0)           # Serienkasten: links, oben, Breite, Höhe

# Motive der vier Vorlagen: Datei, Ring-Mitte x und vorderster Ringpunkt y (Bildpunkte), Ausschnitt, Regel für die
# Fläche des Motivs (r, g, b) und Funkelsterne (Mitte x, y, Höhe in Bildpunkten)
MOTIVE = {
    "gems": ("edelsteine.png", 423, 904, (200, 520, 660, 880),
             # helle Facetten, dunkleres Pink und der bläuliche Lichtrand rechts (der Schein dahinter bleibt draußen)
             lambda r, g, b: ((np.maximum(np.maximum(r, g), b) > 190) & (r > 170)) | ((b > 200) & (g > 90))
             | ((r > 150) & (g > 60)),
             [(254, 601, 37), (571, 795, 28)]),
    "gold": ("gold.png", 488, 848, (240, 400, 680, 830),
             lambda r, g, b: (r > 185) & (r - b > 60),
             [(305, 527, 48), (654, 732, 39)]),
    "energy": ("energie.png", 487, 826, (260, 380, 700, 800),
               lambda r, g, b: ((g > 150) & (b < 100)) | ((g > 180) & (r > 100) & (b < g - 25)),
               [(351, 521, 39), (605, 718, 29)]),
}
# Held: Funkelsterne aus heldenkarten_iska.png (dort ist der Ring etwas kleiner: Maßstab 50/46)
HERO_SPARKS = ("heldenkarten_iska.png", 488, 832, 50.0 / 46.0, [(297, 568, 26), (665, 533, 16), (350, 703, 12), (612, 705, 12)])
# Held auf der Plattform: Box für PaintedHero (Füße auf der Glasscheibe; in der Vorlage ist Iska etwas größer, dort
# steht die Tageszeile aber höher als im Handy-Format)
HERO_BOX = (75.0, 215.0, 240.0, 192.0)


# --- Hilfen ---------------------------------------------------------------------------------------------------------

def grid(w, h, k):
    """Koordinaten in Mockup-Punkten für ein Bild w × h Punkte bei k Bildpunkten je Punkt"""
    ys, xs = np.mgrid[0:round(h * k), 0:round(w * k)]
    return (xs + 0.5) / k, (ys + 0.5) / k


def cov(d, k):
    """Deckung aus vorzeichenbehaftetem Abstand (Punkte, innen negativ)"""
    return np.clip(0.5 - d * k, 0.0, 1.0)


def sd_rrect(x, y, cx, cy, hw, hh, r):
    qx = np.abs(x - cx) - (hw - r)
    qy = np.abs(y - cy) - (hh - r)
    return np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r


def sd_ellipse(x, y, cx, cy, rx, ry):
    """Näherung des Abstands zur Ellipse (Wert der Ellipsengleichung durch ihr Gefälle; genug für Kantenglättung)"""
    nx, ny = (x - cx) / rx, (y - cy) / ry
    l = np.hypot(nx, ny)
    g = np.hypot(nx / rx, ny / ry)
    return (l - 1.0) * l / np.maximum(g, 1e-6 / min(rx, ry))


def over(dst, col, a):
    """Farbe col (3er, auch je Bildpunkt) mit Deckung a über dst (H × W × 4)"""
    a = np.clip(a, 0, 1)[..., None]
    col = np.broadcast_to(np.asarray(col, dtype=float), dst[..., :3].shape)
    da = dst[..., 3:4]
    out_a = a + da * (1 - a)
    dst[..., :3] = (col * a + dst[..., :3] * da * (1 - a)) / np.maximum(out_a, 1e-6)
    dst[..., 3:4] = out_a


def lerp(a, b, t):
    t = np.clip(t, 0, 1)[..., None] if np.ndim(t) else float(np.clip(t, 0, 1))
    return np.asarray(a, float) * (1 - t) + np.asarray(b, float) * t


def ramp(stops, t):
    """Farbverlauf über mehrere Stützstellen [(t, Farbe), …]"""
    t = np.clip(t, 0, 1)
    out = np.zeros(np.shape(t) + (3,))
    for (t0, c0), (t1, c1) in zip(stops[:-1], stops[1:]):
        m = (t >= t0) & (t <= t1)
        out[m] = lerp(c0, c1, (t[m] - t0) / max(t1 - t0, 1e-6))
    return out


def blur_a(a, px):
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(px)), float) / 255.0


def save(arr, path, size):
    im = Image.fromarray(np.clip(arr * 255, 0, 255).astype(np.uint8), "RGBA")
    im = im.resize(size, Image.LANCZOS)
    im.save(path, "WEBP", quality=90, method=6)
    return im


C = lambda h: tuple(int(h[i:i + 2], 16) / 255.0 for i in (1, 3, 5))


def push_pull(img, known):
    """Unbekannte Stellen glatt aus der Umgebung füllen (Bildpyramide mit Gewichten)"""
    levels = [(img * known[..., None], known.astype(float))]
    while min(levels[-1][1].shape) > 2:
        c, w = levels[-1]
        h2, w2 = c.shape[0] // 2 * 2, c.shape[1] // 2 * 2
        c, w = c[:h2, :w2], w[:h2, :w2]
        cs = c.reshape(h2 // 2, 2, w2 // 2, 2, 3).sum((1, 3))
        ws = w.reshape(h2 // 2, 2, w2 // 2, 2).sum((1, 3))
        levels.append((cs, ws))
    c, w = levels[-1]
    fill = c / np.maximum(w, 1e-6)[..., None]
    # Zellen ohne bekannte Bildpunkte auf der gröbsten Stufe: Mittel aller bekannten (sonst bliebe dort Schwarz)
    hole = w <= 0
    if hole.any():
        fill[hole] = c.sum((0, 1)) / max(w.sum(), 1e-6)
    for c, w in reversed(levels[:-1]):
        up = np.stack([np.asarray(Image.fromarray(fill[..., i].astype(np.float32), "F")
                                  .resize((c.shape[1], c.shape[0]), Image.BILINEAR)) for i in range(3)], -1)
        own = c / np.maximum(w, 1e-6)[..., None]
        a = np.clip(w, 0, 1)[..., None]
        fill = own * a + up * (1 - a)
    return fill


# --- Hintergrund ----------------------------------------------------------------------------------------------------

def background():
    src = Image.open(SRC).convert("RGB")
    k = src.width / 390.0
    img = np.asarray(src, float) / 255.0
    x, y = grid(src.width / k, src.height / k, k)
    m = np.zeros(x.shape, bool)

    def rect(x0, y0, x1, y1):
        nonlocal m
        m |= (x >= x0) & (x <= x1) & (y >= y0) & (y <= y1)
    rect(26, 116, 364, 192)        # Schild mit Kappen und Schein
    rect(66, 193, 324, 224)        # Tag 3 · Tägliche Belohnung
    m |= ((x - 194) / 136) ** 2 + ((y - 322) / 104) ** 2 <= 1.0     # Edelstein, Schein, Funkeln
    rect(92, 378, 298, 446)        # Plattform mit Schein
    rect(120, 452, 270, 542)       # ×10 und Edelsteine
    rect(30, 574, 360, 621)        # Serienkasten
    bx, by, bw, bh = BUTTON        # Knopf mit Schatten: nur seine Form (rechts unten liegt der Planet dicht daneben)
    m |= sd_rrect(x, y, bx, by + 1.0, bw / 2, bh / 2 + 1.0, 24.0) <= 3.0
    m = blur_a(m.astype(float), 1.5 * k) > 0.02
    filled = push_pull(img, ~m)
    a = blur_a(m.astype(float), 1.0 * k)[..., None]
    out = img * (1 - a) + filled * a
    # ein paar Sterne in den aufgefüllten Stellen, so dicht wie ringsum
    rnd = random.Random(7)
    im = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(im, "RGBA")
    ys, xs = np.nonzero(m)
    for _ in range(int(len(xs) / (k * k) / 2600)):
        i = rnd.randrange(len(xs))
        px, py = xs[i], ys[i]
        r = rnd.uniform(0.4, 1.0) * k
        al = rnd.randint(90, 200)
        d.ellipse((px - r, py - r, px + r, py + r), fill=(225, 230, 255, al))
    im.save(os.path.join(OUT, "weltraum.webp"), "WEBP", quality=86, method=6)
    return im


# --- Schild „ABGEHOLT!“ ---------------------------------------------------------------------------------------------

def banner():
    _, _, bw, bh = BANNER
    W, H = 340.0, 72.0               # Bildgröße in Punkten, Mitte des Schilds in der Bildmitte
    k = K * SS
    x, y = grid(W, H, k)
    x, y = x - W / 2, y - H / 2      # Ursprung in der Mitte
    out = np.zeros(x.shape + (4,))
    hw, hh = bw / 2, bh / 2
    # Schatten unter dem Schild
    d = sd_rrect(x, y, 0, 2.5, hw, hh, hh)
    over(out, (0.02, 0.04, 0.16), blur_a(cov(d, k), 2.5 * k) * 0.5)
    # große Metallscheiben hinter den Enden
    for s in (-1, 1):
        cx = s * (hw + 2.3)
        d = sd_ellipse(x, y, cx, 0.4, 13.0, 13.0)
        over(out, C("#4a4560"), cov(d - 0.7, k))
        metal = ramp([(0.0, C("#eceaf3")), (0.45, C("#b9b5c6")), (1.0, C("#7f7a92"))], (y + 12.6) / 26.0)
        over(out, metal, cov(d, k))
    # Goldrand: wie ein Rohr, oben hell, unten orange bis braun, unten etwas breiter
    d = sd_rrect(x, y, 0, 0, hw, hh, hh)
    di = sd_rrect(x, y, 0, -0.9, hw - 4.2, hh - 5.3, hh - 5.3)
    depth = np.clip(-d / np.maximum(di - d, 0.5), 0, 1)               # 0 außen, 1 innen
    top = ramp([(0.0, C("#fbf6c6")), (0.35, C("#f8de62")), (0.75, C("#f0a33a")), (1.0, C("#e18a2a"))], depth)
    bottom = ramp([(0.0, C("#b9772b")), (0.3, C("#d2841f")), (0.55, C("#ffd246")), (0.85, C("#f8f2a8")), (1.0, C("#7f9a35"))], depth)
    tb = np.clip(0.5 + y / (hh * 0.7), 0, 1)[..., None]
    over(out, top * (1 - tb) + bottom * tb, cov(d, k))
    # grüne Fläche mit dunkler Innenkante
    over(out, C("#1c8518"), cov(di, k))
    dg = di + 0.8
    t = (y + hh - 4.2) / (bh - 9.5)
    green = ramp([(0.0, C("#d9fbc0")), (0.06, C("#b4f387")), (0.2, C("#86da6a")), (0.45, C("#4ab83a")),
                  (0.62, C("#3cb032")), (0.82, C("#2fbf22")), (0.95, C("#3ccb2c")), (1.0, C("#2a9f22"))], t)
    over(out, green, cov(dg, k))
    # Glanz: helle Kante oben innen, Streifen links oben, kleiner Stern auf dem Rand
    gl = sd_rrect(x, y, 0, -hh + 6.8, hw - 18, 2.2, 2.2)
    over(out, (1, 1, 1), cov(gl, k) * 0.28)
    for sx, sy, rx, ry, a in ((-hw + 27, -hh + 10.5, 11.0, 3.2, 0.55), (-hw + 15, -hh + 15.5, 3.0, 2.0, 0.35)):
        e = sd_ellipse(x, y, sx, sy, rx, ry)
        over(out, (1, 1, 1), blur_a(cov(e, k), 0.6 * k) * a)
    sx, sy = -hw + 21.0, -hh + 3.2
    star = np.minimum(sd_ellipse(x, y, sx, sy, 3.6, 0.55), sd_ellipse(x, y, sx, sy, 0.55, 3.0))
    over(out, (1, 1, 1), blur_a(cov(star, k), 0.25 * k) * 0.9)
    # Gehäuse mit Licht vorn auf den Enden (überdeckt den Goldrand)
    for s in (-1, 1):
        cx = s * (hw - 2.2)
        g = sd_rrect(x, y, cx, 0.4, 11.5, 7.8, 7.8)
        over(out, (0.05, 0.05, 0.15), blur_a(cov(g, k), 1.0 * k) * 0.4)
        over(out, C("#4b475a"), cov(g, k))
        over(out, ramp([(0.0, C("#d6d4df")), (0.5, C("#a19dae")), (1.0, C("#6e6a7e"))], (y + 7) / 14.5), cov(g + 0.8, k))
        lg = sd_rrect(x, y, cx, 0.8, 6.8, 2.8, 2.8)
        over(out, C("#2be6ff"), blur_a(cov(lg, k), 1.8 * k) * 0.8)
        over(out, C("#16465a"), cov(lg - 0.7, k))
        over(out, ramp([(0.0, C("#e2feff")), (0.5, C("#7ff1ff")), (1.0, C("#25d2f5"))], (y + 2.0) / 5.6), cov(lg, k))
    return save(out, os.path.join(OUT, "schild.webp"), (round(W * K), round(H * K))), (W, H)


# --- Knopf „SUPER!“ -------------------------------------------------------------------------------------------------

def button():
    _, _, bw, bh = BUTTON
    W, H = bw + 16, bh + 16
    k = K * SS
    x, y = grid(W, H, k)
    x, y = x - W / 2, y - H / 2
    out = np.zeros(x.shape + (4,))
    hw, hh = bw / 2, bh / 2
    r = 24.0
    lip = 7.0
    # weicher Schatten
    d = sd_rrect(x, y, 0, 3, hw, hh, r)
    over(out, (0.02, 0.04, 0.14), blur_a(cov(d, k), 3.0 * k) * 0.45)
    # Unterkante (dunkler)
    d = sd_rrect(x, y, 0, 0, hw, hh, r)
    over(out, lerp(C("#2bbd38"), C("#18a62b"), (y - hh + lip * 2) / (lip * 2)), cov(d, k))
    # Oberseite
    dt = sd_rrect(x, y, 0, -lip / 2, hw, hh - lip / 2, r)
    t = (y + hh) / (bh - lip)
    face = ramp([(0.0, C("#f2fbd2")), (0.05, C("#c4f794")), (0.12, C("#b2f485")), (0.5, C("#8ee86a")),
                 (0.85, C("#62e23f")), (1.0, C("#58e036"))], t)
    over(out, face, cov(dt, k))
    # Glanz: heller Streifen oben links, sanfter Schimmer über die Oberkante
    gl = sd_rrect(x, y, 0, -hh + 9, hw - 18, 5.0, 5.0)
    over(out, (1, 1, 1), blur_a(cov(gl, k), 1.0 * k) * 0.16)
    e = sd_ellipse(x, y, -hw + 30, -hh + 7.8, 15.0, 3.2)
    over(out, (1, 1, 1), blur_a(cov(e, k), 0.8 * k) * 0.55)
    e = sd_ellipse(x, y, hw - 26, -hh + 7.5, 7.0, 2.2)
    over(out, (1, 1, 1), blur_a(cov(e, k), 0.8 * k) * 0.35)
    return save(out, os.path.join(OUT, "knopf.webp"), (round(W * K), round(H * K))), (W, H)


# --- schwebende Plattform -------------------------------------------------------------------------------------------

PLAT_W, PLAT_H, PLAT_OX, PLAT_OY = 200.0, 72.0, 100.0, 22.0      # Bild; Mitte des Rings bei (100, 22)


def platform():
    k = K * SS
    x, y = grid(PLAT_W, PLAT_H, k)
    x, y = x - PLAT_OX, y - PLAT_OY
    out = np.zeros(x.shape + (4,))
    # Schein unter der Plattform
    over(out, C("#5a7cff"), blur_a(cov(sd_ellipse(x, y, 0, 26, 78, 11), k), 6 * k) * 0.45)
    # Unterteil: Stapel von Ellipsen von unten nach oben (so entsteht die gewölbte Seitenwand)
    steps = 40
    for i in range(steps, -1, -1):
        t = i / steps                     # 0 oben, 1 unten
        dy = 9.0 + t * 12.0
        rx = 86.0 - 14.0 * t ** 1.5
        ry = 11.5 - 1.5 * t
        side = np.clip(np.abs(x) / rx, 0, 1)
        col = ramp([(0.0, C("#6b4a9e")), (0.5, C("#5c3f92")), (0.85, C("#6a52b0")), (1.0, C("#8a74d0"))], np.full(x.shape, t))
        col = lerp(col, C("#2d2260"), side ** 4 * 0.7)
        over(out, col, cov(sd_ellipse(x, y, 0, dy, rx, ry), k))
    # Unterkante leicht hell (Licht von unten)
    rim = np.abs(sd_ellipse(x, y, 0, 21.0, 72.0, 10.0)) - 0.5
    over(out, C("#9d8be0"), cov(rim, k) * 0.6 * (y > 22.0))
    # Lichter: drei Kapseln, der Wölbung folgend
    for sx, w in ((-58.6, 27.0), (0.0, 28.0), (58.6, 27.0)):
        base = 9.0 + 11.5 * np.sqrt(np.clip(1 - (x / 86.0) ** 2, 0, 1))   # Vorderkante der Platte
        v = y - base
        d = sd_rrect(x, v, sx, 4.4, w / 2, 3.9, 3.9)
        over(out, C("#2ee8ff"), blur_a(cov(d - 0.8, k), 3.0 * k) * 0.9)
        over(out, C("#079fb8"), cov(d, k))
        over(out, ramp([(0.0, C("#d4feff")), (0.4, C("#97fafd")), (1.0, C("#5ef4fb"))], (v - 1.3) / 6.5), cov(d + 0.9, k))
    # Nähte im Unterteil
    for sxn in (-38.0, 38.0):
        yy = 9.0 + 11.5 * np.sqrt(1 - (sxn / 86.0) ** 2)
        d = sd_rrect(x, y, sxn, yy + 6.0, 0.4, 5.5, 0.4)
        over(out, C("#3a2c6e"), cov(d, k) * 0.6)
    # cremefarbene Platte: Seitenfläche (5,5 Punkte), dann Deckfläche
    for i in range(12, -1, -1):
        t = i / 12
        dy = 3.0 + 5.5 * t
        side = np.clip(np.abs(x) / 88.5, 0, 1)
        col = lerp(lerp(C("#f6ecc9"), C("#e6d2ae"), t), lerp(C("#e2b99a"), C("#c99c86"), t), side ** 1.6)
        over(out, col, cov(sd_ellipse(x, y, 0, dy, 88.5, 12.0), k))
    over(out, C("#fdf5d8"), cov(sd_ellipse(x, y, 0, 3.0, 88.5, 12.0), k))
    over(out, C("#f6e7c3"), cov(sd_ellipse(x, y, 0, 3.0, 86.5, 10.8), k))
    # Kerben in der Platte vorn
    for sxn in (-38.0, 38.0):
        yy = 3.0 + 12.0 * np.sqrt(1 - (sxn / 88.5) ** 2)
        d = sd_rrect(x, y, sxn, yy + 2.8, 0.4, 2.9, 0.4)
        over(out, C("#b8987a"), cov(d, k) * 0.8)
    # Glasscheibe: Seitenband (3,5 Punkte) und Fläche, violett, zur Mitte dunkler
    for i in range(8, -1, -1):
        dy = 3.5 * i / 8
        over(out, lerp(C("#7a8ce8"), C("#6a5cc8"), i / 8), cov(sd_ellipse(x, y, 0, dy, 82.5, 11.5), k))
    rr = np.clip(np.hypot(x / 82.5, y / 11.5), 0, 1)
    over(out, ramp([(0.0, C("#58247e")), (0.45, C("#6e3498")), (0.8, C("#9656cc")), (1.0, C("#ac68de"))], rr),
         cov(sd_ellipse(x, y, 0, 0, 82.5, 11.5), k))
    # leuchtender Ring am Rand der Scheibe
    ring = np.abs(sd_ellipse(x, y, 0, 0, 82.0, 11.2)) - 0.5
    over(out, C("#5a8cff"), blur_a(cov(ring - 0.6, k), 1.6 * k) * 0.95)
    over(out, C("#f2f8ff"), cov(ring, k))
    return save(out, os.path.join(OUT, "plattform.webp"), (round(PLAT_W * K), round(PLAT_H * K))), (PLAT_W, PLAT_H)


# --- Motive aus den Vorlagen ----------------------------------------------------------------------------------------

def to_pt(cx, front, px, py, scale=1.0):
    """Bildpunkt einer Vorlage in Mockup-Punkte (über die Mitte und den vordersten Punkt des Rings)"""
    return (PLATFORM[0] + (px - cx) / PX * scale, RING_FRONT_Y + (py - front) / PX * scale)


def cutout(kind):
    """Motiv freistellen: harte Fläche nach Farbregel, Kanten weich aus Vorder- und Hintergrundfarbe"""
    name, cx, front, box, rule, sparks = MOTIVE[kind]
    im = np.asarray(Image.open(os.path.join(VORLAGE, name)).convert("RGB"), float)
    x0, y0, x1, y1 = box
    c = im[y0:y1, x0:x1]
    m = rule(c[..., 0], c[..., 1], c[..., 2])
    lab, n = ndimage.label(m)
    m = lab == (1 + int(np.argmax(ndimage.sum(m, lab, range(1, n + 1)))))
    m = ndimage.binary_fill_holes(ndimage.binary_closing(m, iterations=3))
    fg = ndimage.binary_erosion(m, iterations=2)
    bg = ~ndimage.binary_dilation(m, iterations=2)
    c = c / 255.0
    F = push_pull(c, fg)
    B = push_pull(c, bg)
    d = F - B
    a = ((c - B) * d).sum(-1) / np.maximum((d * d).sum(-1), 1e-4)
    a = np.clip(a, 0, 1)
    a[fg] = 1.0
    a[bg] = 0.0
    col = np.where((a > 0.02)[..., None], B + (c - B) / np.maximum(a, 0.02)[..., None], F)
    col = np.where(fg[..., None], c, np.clip(col, 0, 1))
    ys, xs = np.nonzero(a > 0.01)
    bx0, by0, bx1, by1 = xs.min() - 2, ys.min() - 2, xs.max() + 3, ys.max() + 3
    rgba = np.dstack([col, a])[by0:by1, bx0:bx1]
    img = Image.fromarray((rgba * 255).round().astype(np.uint8), "RGBA")
    # Lage in Mockup-Punkten; Bild in dreifacher Auflösung
    p0 = to_pt(cx, front, bx0 + x0, by0 + y0)
    p1 = to_pt(cx, front, bx1 + x0, by1 + y0)
    w, h = p1[0] - p0[0], p1[1] - p0[1]
    img = img.resize((round(w * K), round(h * K)), Image.LANCZOS)
    img.save(os.path.join(OUT, "objekt_%s.webp" % kind), "WEBP", quality=90, method=6)
    funkeln = []
    for sx, sy, sh in sparks:
        q = to_pt(cx, front, sx, sy)
        funkeln.append([round(q[0], 1), round(q[1], 1), round(sh / PX, 1)])
    return {"img": "objekt_%s.webp" % kind, "rect": [round(p0[0], 1), round(p0[1], 1), round(w, 1), round(h, 1)],
            "funkeln": funkeln}


def hero_sparks():
    _, cx, front, scale, sparks = HERO_SPARKS
    out = []
    for sx, sy, sh in sparks:
        q = to_pt(cx, front, sx, sy, scale)
        out.append([round(q[0], 1), round(q[1], 1), round(sh / PX * scale, 1)])
    return out


# --- Lage für MockView und SuccessScreen ----------------------------------------------------------------------------

def nunito_rect(x, w, baseline, size):
    """Textrechteck, in dem MockView eine Nunito-Zeile mit dieser Grundlinie zeichnet (Oberlänge 1,02, Unterlänge 0,36)"""
    return [x, round(baseline - 1.02 * size, 1), w, round(1.38 * size, 1)]


def fredoka_rect(x, w, baseline, size):
    """dasselbe für Fredoka (Oberlänge 0,98, Unterlänge 0,24)"""
    return [x, round(baseline - 0.98 * size, 1), w, round(1.22 * size, 1)]


def layout(banner_wh, button_wh, plat_wh, objekte):
    def text(i, txt, rect, size, family, weight, color, shadow="none", button=-1):
        return {"i": i, "text": txt, "lines": [{"rect": rect, "text": txt}], "family": family, "weight": weight, "size": size,
                "color": color, "ls": 0, "shadow": shadow, "align": "center", "rot": 0, "opacity": 1, "button": button}
    bx, by, bw, bh = BUTTON
    texts = [
        text(1, "Tag 3 · Tägliche Belohnung", nunito_rect(30, 330, 212.3, 18), 18, "Nunito", 800, "rgb(249, 248, 251)",
             "rgba(10, 8, 40, 0.7) 0px 2px 2px"),
        text(2, "×10", fredoka_rect(60, 270, 491.6, 45), 45, "Fredoka", 700, "rgb(253, 248, 234)",
             "rgba(10, 8, 40, 0.55) 0px 3px 3px"),
        text(3, "Edelsteine", nunito_rect(30, 330, 531.0, 20), 20, "Nunito", 800, "rgb(248, 171, 232)",
             "rgba(10, 8, 40, 0.55) 0px 2px 2px"),
        text(7, "SUPER!", fredoka_rect(bx - bw / 2, bw, 757.6, 31), 31, "Fredoka", 700, "rgb(12, 78, 8)", "none", 0),
    ]
    bww, bhh = button_wh
    btn = {"i": 0, "rect": [bx - bw / 2, by - bh / 2, bw, bh], "href": "", "on": "", "label": "",
           "rot": 0, "img_rect": [bx - bww / 2, by - bhh / 2, bww, bhh], "img": "knopf.webp"}
    cx, cy, _, _ = BANNER
    pw, ph = plat_wh
    schild = [cx - banner_wh[0] / 2, cy - banner_wh[1] / 2, banner_wh[0], banner_wh[1]]
    plattform = [PLATFORM[0] - PLAT_OX, PLATFORM[1] - PLAT_OY, pw, ph]
    live = [
        {"id": "schild", "rect": schild, "img_rect": schild, "rot": 0, "img": "schild.webp", "pad": 0},
        {"id": "plattform", "rect": plattform, "img_rect": plattform, "rot": 0, "img": "plattform.webp", "pad": 0},
        {"id": "chip", "rect": list(CHIP), "rot": 0, "img": "", "pad": 0},
        {"id": "held", "rect": list(HERO_BOX), "rot": 0, "img": "", "pad": 0},
    ]
    objekte["hero"] = {"img": "", "rect": list(HERO_BOX), "funkeln": hero_sparks()}
    lay = {"board": "Vorlage_Raw/Neue_Erfolgsmeldung (tools/erfolg/erfolg_bauen.py)", "size": [390, 844], "scale": K,
           "states": {"main": {"texts": texts, "buttons": [btn], "live": live, "bg": ""}},
           "hintergrund": "weltraum.webp", "ring": list(PLATFORM), "objekte": objekte,
           "transparent": True, "lossy_alpha": True, "overlays": {}}
    json.dump(lay, open(os.path.join(OUT, "layout.json"), "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    background()
    _, bwh = banner()
    _, kwh = button()
    _, pwh = platform()
    objekte = {kind: cutout(kind) for kind in MOTIVE}
    layout(bwh, kwh, pwh, objekte)
    for f in ("main_bg.webp", "main_btn0.webp", "main_live_rays.webp"):
        for g in (f, f + ".import"):
            p = os.path.join(OUT, g)
            if os.path.exists(p):
                os.remove(p)
    print("fertig:", OUT)
