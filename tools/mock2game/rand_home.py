#!/usr/bin/env python3
"""Randstreifen für den Hauptbildschirm: setzt das Bild links und rechts über den Mockup-Rand hinaus fort.

Handys mit Kamera-Aussparung zeigen neben dem Mockup schmale Streifen. Den Bildrand dort nur zu spiegeln
(MockView.FillBands) knickt die Planeten und den Horizont (Meldung 23.12.2026). Hier entstehen deshalb echte
Fortsetzungen: rechts der Ringplanet aus seinem Einzelbild, links die Erde als Kugel weitergeführt, dazu Himmel,
Nebel und Horizont in ihrer Neigung. Aufruf im Hauptordner: python3 tools/mock2game/rand_home.py
"""
import sys
import cv2, numpy as np
from scipy.ndimage import map_coordinates

V = "Vorlage_Raw/Hauptbildschirm_Comic_v5/"
D = "game/ui_mock/home/"
ZIEL = sys.argv[1] if len(sys.argv) > 1 else D   # zum Ausprobieren ein anderer Ordner (mit / am Ende)
BREIT = 102          # 34 Mockup-Punkte zu je 3 Bildpunkten
SAUM = 22            # so nah am Rand liegen keine Knöpfe
K = 1170 / 852.0     # Entwurf (852 breit) -> Spielbild

bg = cv2.imread(D + "main_bg.webp").astype(np.float32)
H, W = bg.shape[:2]


def hole(img, x, y):
    return np.stack([map_coordinates(img[..., c], [y, x], order=1, mode="nearest") for c in range(3)], -1)


def stufe(a, b, v):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def neigung(y, stellen):
    """Steigung (nach unten positiv, je Bildpunkt nach außen) an bestimmten Höhen, dazwischen null"""
    s = np.zeros_like(y)
    for mitte, halb, wert in stellen:
        s += wert * (1 - stufe(halb * 0.55, halb, np.abs(y - mitte)))
    return s


yy, dd = np.mgrid[0:H, 0:BREIT].astype(np.float32)
dd += 1.0            # Abstand vom letzten Bildpunkt des Mockups


def himmel(img, rechts, stellen):
    """Himmel, Nebel und Horizont laufen in ihrer Neigung einfach weiter (nichts gespiegelt)"""
    rand = (img[:, W - 3:] if rechts else img[:, :3]).mean(1)
    y = yy - neigung(yy, stellen) * dd
    s = np.stack([map_coordinates(rand[:, c], [y], order=1, mode="nearest") for c in range(3)], -1)
    weich = cv2.GaussianBlur(s, (1, 41), 0)
    return s + (weich - s) * (0.6 * stufe(0, 60, dd))[..., None]


# --- rechts: planetenfreier Himmel, darüber der Ringplanet an seiner Stelle -------------------------------------
frei = cv2.resize(cv2.imread(V + "hauptbildschirm_ohne_ringplanet.png"), (W, H), interpolation=cv2.INTER_CUBIC).astype(np.float32)
quelle = bg.copy()
quelle[480:1120] = frei[480:1120]
r = himmel(quelle, True, [(1980, 190, 0.30), (1540, 110, -0.42)])
p = cv2.imread(V + "ringplanet_einzeln.png", cv2.IMREAD_UNCHANGED).astype(np.float32)
p[..., :3] *= p[..., 3:] / 255.0


def planet(x, y, lage):
    sk = 0.4903078677309008 * K * lage[2]
    ort = [(y - 335 * K - lage[1]) / sk, (x - 398 * K - lage[0]) / sk]
    return np.stack([map_coordinates(p[..., c], ort, order=1, mode="constant") for c in range(4)], -1)


# genaue Lage: so verschieben, dass der Planet im Randstück des Spielbilds deckungsgleich liegt
ry, rx = np.mgrid[500:1100:2, W - 26:W].astype(np.float32)
soll = bg[500:1100:2, W - 26:W]
himm = quelle[500:1100:2, W - 26:W]


def fehler(lage):
    q = planet(rx, ry, lage)
    return np.abs(himm * (1 - q[..., 3:] / 255.0) + q[..., :3] - soll).mean()


lage, weite = [0.0, 0.0, 1.0], [8.0, 8.0, 0.02]
for _ in range(12):
    for i in range(3):
        lage = min(([*lage[:i], lage[i] + f * weite[i], *lage[i + 1:]] for f in np.linspace(-1, 1, 9)), key=fehler)
    weite = [w * 0.6 for w in weite]
print("Lage des Planeten:", [round(v, 4) for v in lage], "Abweichung", round(float(fehler(lage)), 2))
pl = planet(W - 1 + dd, yy, lage)
r = r * (1 - pl[..., 3:] / 255.0) + pl[..., :3]

# --- links: in der Vorlage endet die Erde am Bildrand; hier wird der fehlende Teil der Kugel dazugemalt ----------
CX, CY, R = 44.0, 1652.0, 116.5
l = himmel(bg, False, [(1990, 170, 0.30), (520, 130, 0.75)])
oben, unten = bg[1492:1500, 0:SAUM].mean((0, 1)), bg[1835:1845, 0:SAUM].mean((0, 1))
mix = np.clip((yy - 1496) / (1840 - 1496), 0, 1)[..., None]
l += (oben + (unten - oben) * mix - l) * (stufe(1488, 1506, yy) * (1 - stufe(1826, 1848, yy)))[..., None]

x = 1.0 - dd
rad = np.hypot(x - CX, yy - CY)
spalte0 = bg[:, 0:3].mean(1)
zeilen = np.arange(H, dtype=np.float32)
meer_z = np.r_[1553:1558, 1614:1619, 1673:1683, 1706:1728]           # hier ist am Bildrand freies Meer
meer = np.stack([np.interp(yy, meer_z, spalte0[meer_z, c]) for c in range(3)], -1)


def ring(winkel):
    """Farbe über den Abstand zur Kugelmitte, gemessen an einer Stelle ohne Wolken"""
    a = np.radians(np.linspace(winkel - 3, winkel + 3, 7))[:, None]
    q = np.arange(60, 160, 0.5)[None]
    f = hole(bg, CX + q * np.sin(a), CY - q * np.cos(a)).mean(0)
    return np.stack([np.interp(rad, q[0], f[:, c]) for c in range(3)], -1)


auf = np.clip((yy - (CY - R)) / (2 * R), 0, 1)[..., None]
saum = ring(8) * (1 - auf) + ring(172) * auf
kugel = meer + (saum - meer) * stufe(84, 112, rad)[..., None]
l += (kugel - l) * (1 - stufe(R + 16, R + 40, rad))[..., None]
# am Bildrand genau auf die Farben des Bildes, der Unterschied läuft nach außen aus
frei_z = np.r_[1490:1524, 1553:1558, 1614:1619, 1673:1683, 1706:1730, 1757:1840]
diff = np.stack([np.interp(zeilen, frei_z, (spalte0 - l[:, 0])[frei_z, c]) for c in range(3)], -1)
diff[:1490] = diff[1840:] = 0
l += diff[:, None] * np.exp(-dd / 16.0)[..., None]


def lege(form, farbe, weich=1.4):
    """Form mit weicher Kante auflegen; form ist der Abstand zur Kante (innen positiv)"""
    global l
    l = l + (farbe - l) * stufe(-weich, weich, form)[..., None]


def farbe_bei(y):
    return np.stack([map_coordinates(spalte0[:, c], [y], order=1, mode="nearest") for c in range(3)], -1)


def ballen(liste, bis):
    """oben rund, unten bis zum Boden der Wolke hinuntergezogen"""
    return np.max([r0 - np.hypot(dd - d0, np.where(yy > bis - 5, yy - (bis - 5), np.minimum(yy - y0, 0))) for d0, y0, r0 in liste], 0)


def wolke(liste, von, bis):
    """Wolke aus Ballen mit flachem Boden; jede Stelle bekommt die Farbe ihrer Höhe in der Wolke"""
    form = np.minimum(ballen(liste, bis), bis - yy + 0.8 * np.sin(dd * 0.45))
    kopf = np.min([np.where(np.abs(dd - d0) < r0, y0 - np.sqrt(np.maximum(r0 ** 2 - (dd - d0) ** 2, 0)), bis - 2) for d0, y0, r0 in liste], 0)
    u = np.clip((yy - kopf) / np.maximum(bis - kopf, 1), 0, 1)
    lege(form, farbe_bei(von + 2 + u * (bis - von - 4)))


land = 1585.5 - yy
lege(np.minimum(25 - np.abs(land), 25 * np.sqrt(np.clip(1 - (land / 26) ** 2, 0, 1)) + 2.5 * np.sin(yy * 0.21) - dd + 1), farbe_bei(yy), 3.0)
lege(np.minimum(6.5 - np.abs(yy - 1692 + dd * 0.25) - 5 * stufe(4, 16, dd), 16 - dd), farbe_bei(np.clip(yy + dd * 0.25, 1687, 1698)), 2.2)
wolke([(-6, 1640, 18), (10, 1645, 17), (25, 1655, 12), (37, 1662, 7)], 1622, 1670)
wolke([(-3, 1744, 10), (9, 1747, 8), (19, 1749, 5)], 1734, 1753)
# Wolke oben auf dem Rand der Kugel: folgt der Rundung und läuft aus
bogen = CY - np.sqrt(np.maximum(R ** 2 - (x - CX) ** 2, 0))
hoehe = 16 * np.sqrt(np.clip(1 - dd / 34, 0, 1)) + 1.6 * np.abs(np.sin(dd * 0.24 + 0.6)) * (1 - stufe(20, 34, dd))
kante = bogen - hoehe + 1.0
u = np.clip((yy - kante) / np.maximum(hoehe + 7, 1), 0, 1)
deck = stufe(-1.4, 1.4, np.where(dd < 34, yy - kante, -9)) * (1 - stufe(0.55, 1.0, u))
l += (farbe_bei(1529 + u * 21) - l) * deck[..., None]


def leiste(s, rechts):
    """Reiterleiste unten: gerade bis zum Bildschirmrand, ohne die runde Ecke des Mockups"""
    def spalte(n):
        return bg[:, W - n - 6:W - n].mean(1) if rechts else bg[:, n:n + 6].mean(1)
    glatt = spalte(50)
    glatt += (spalte(6) - glatt) * stufe(2344, 2362, np.arange(H, dtype=np.float32))[:, None]
    return s + (glatt[:, None] - s) * stufe(2306, 2314, yy)[..., None]


r, l = leiste(r, True), leiste(l, False)
l = l[:, ::-1]

# UNTER Bildpunkte des Bilds selbst liegen mit im Streifen: Er wird unter das Bild geschoben, damit keine Naht aufgeht
UNTER = 3
for name, s in (("main_rand_l", np.concatenate([l, bg[:, :UNTER]], 1)), ("main_rand_r", np.concatenate([bg[:, -UNTER:], r], 1))):
    cv2.imwrite(ZIEL + name + ".webp", np.clip(s, 0, 255).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 92])
v = np.concatenate([l, bg, r], 1)
if ZIEL != D:
    cv2.imwrite(ZIEL + "pruefbild.png", np.clip(v, 0, 255).astype(np.uint8))
