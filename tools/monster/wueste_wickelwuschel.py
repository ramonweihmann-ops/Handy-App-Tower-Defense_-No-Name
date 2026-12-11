# Wüstenwelt 33 „Wickelgruft“, leichter Gegner „Wickelwuschel“ (Gefolge der Mumie; Mockup zur Freigabe, nicht im Spiel).
# Vorlage: Vorlage_Raw/Wueste_Monster_v1/02_wickelwuschel.png (vorn, schräg vorn, seitlich, hinten), 01_uebersicht.png
# (Größe neben der Mumie), HINWEISE_CLAUDE.txt (Abschnitte zum leichten Monster), KONZEPTE.txt.
# Aufruf (im Repo-Hauptordner oder von überall):
#   blender -b -P wueste_wickelwuschel.py -- wueste_wickelwuschel <ziel.glb>
#   WUSCHEL_BEWEGUNG=1 …   zählt zusätzlich die Schnitte in Walk und Attack
#
# Aufbau (Runde 4, „dick und polsterig gewickelt“): Skelett und Bewegungen des Schleimlings (Root, Body, Top; Walk =
# Hüpfen/Quetschen, Attack = Vorschnellen), keine Arme, Beine oder Füße.
# - Kern: Kugel (Mitte KUGEL_Z, Radius R0), unten abgeflacht (flatten: nur die Höhe wird gestaucht, streng steigend,
#   darum bleibt alles schnittfrei). Wo Binden ihn tief bedecken, wird er weggelassen; übrig bleiben die Mulde hinter
#   dem Sehschlitz (größer als der Schlitz, die Wände liegen unter den Binden) und die Öffnung oben.
# - Binden: zehn Bänder konstanter Winkelbreite (22–40 Grad) um gekippte Achsen, 3 cm dick, Querschnitt wie ein flaches
#   Kissen (PROF_BAND). Die Höhe wird berechnet (base_radius): jede Binde liegt GAP über allen früheren Binden, die sie
#   überdeckt, und läuft an deren Kante mit RAMPE weich herunter; so liegen die Binden direkt aufeinander, und die Lagen
#   können sich per Bauweise nicht schneiden (gemessen wird trotzdem, layer_report/motion_check). Ab der dritten Lage
#   wächst der Umriss nur noch mit STAPEL_K (gleich für alle Richtungen, also ebenfalls schnittfrei).
#   Gelegt mit work/tools/opt_schlitz.py (Binden über und unter den Augen) und work/tools/opt_rest.py (übrige Binden:
#   außerhalb von Schlitz und Öffnung alles bedeckt), geprüft mit work/tools/kugelplan4.py.
#   Oben drei schräge Kuppelbinden (Achse 25 Grad gekippt), die sich überkreuzen; die kleine Öffnung leicht hinten hat
#   nur einen niedrigen Wulst (Rand, unter den Kuppelbinden). Hinten das große X aus zwei Bögen, unten Fuß- und
#   Bauchband bis zum Boden (alles wird so verschoben, dass die unterste Binde auf 0 steht).
# - Sehschlitz: mandelförmiger Zwischenraum zwischen der Binde über den Augen (vorn hoch, hinten tief) und der Binde
#   darunter (vorn tief, steigt zu den Seiten); links laufen beide spitz zusammen, rechts deckt der Flicken das Ende.
#   Innen einheitlich dunkelbraun; zwei flache gelbe Leuchtaugen (Umriss aus der Vorlage) mit schmalem orangem Rand.
# - Dreiecke: Binden alle 4 Grad, Kern 40 x 24 (ausgedünnt), damit tools/modelle_verkleinern.py nur auf ein Drittel
#   sparen muss (bei 29 000 Dreiecken stachen die Lagen nach dem Verkleinern durch).
# - Flicken (anatomisch links, +x): flach, fast quadratisch, leicht gedreht, rostrot; sechs flache Fadenstiche.
# - Zipfel: kurzer, dicker, umgeknickter Stoffzipfel aus der Öffnung (Metaballs), starr am Knochen Top.
# - Bewegung ohne Schnitte: Gewicht Body/Top hängt nur von der Richtung ab dem Drehpunkt von Top ab (top_w); ein
#   Gürtel um Gesicht, Flicken und Rücken hat festes Gewicht.
# - Farben je Ecke (bake_tones), Augen mit eigenem Leuchtmaterial; Kampflicht wie bei den Bossen (kantig.variante).
import os, sys
sys.path.insert(0, "/home/user/Handy-App-Tower-Defense_-No-Name/tools/monster")
from kantig import *
from kantig import _outward
from mathutils.bvhtree import BVHTree
from wuestenbosse_mumie import sweep_path, mumie_tones, world_tree, decimate_to

# ---------------------------------------------------------------- Maße

PX = 1.0 / 425.0                        # Vorlage vorn: 425 px Figurhöhe = 1,0
VX, VBASE = 234.0, 640.0                # Mitte und Boden der Vorderansicht (Bildpunkte im Blatt 02)


def front_xz(px, py):
    return (px - VX) * PX, (VBASE - py) * PX


KUGEL_Z = 0.40                          # Mitte der Kugel (vor dem Abflachen)
R0 = 0.35                               # Radius des Kerns; mit ein bis zwei Lagen außen etwa 0,40–0,43 (Vorlage 0,43)
T_BAND = 0.03                           # Dicke einer Binde (polsterig wie in der Vorlage, 3–3,5 cm)
GAP_KERN = 0.006                        # Luft über dem Kern
GAP = 0.006                             # Luft über der Lage darunter: nur so viel, wie für 0 Schnitte nötig ist
RAMPE = 0.45                            # Anstieg einer Binde über die Kante einer anderen (Meter je Meter): weiche Stufe
R_STAPEL = R0 + GAP_KERN + 2 * (T_BAND + GAP)   # bis zur zweiten Lage volle Dicke
STAPEL_K = 0.55                         # darüber wächst der Umriss nur noch mit diesem Anteil
KUPPEL_BREITE = 0.05                    # Verbreiterung der oberen Kugelhälfte
OEFFNUNG = (180.0, 86.0, 20.0)          # Öffnung oben: Mitte (Azimut, Höhe; leicht nach hinten), Halbmesser in Grad
OEFFNUNG_T = 0.06                       # Tiefe der Öffnung
SCHLITZ_T = 0.012                       # Tiefe der Mulde hinter dem Schlitz (reicht 7 Grad unter die Binden)

# Augen: Umriss aus der Vorderansicht (Bildpunkte), Bildauge links / rechts
EYE_L = [(122, 446), (140, 458), (160, 472), (178, 484), (187, 492), (182, 500), (170, 507), (154, 510), (139, 506),
         (128, 496), (122, 482), (120, 464)]
EYE_R = [(222, 490), (238, 484), (258, 477), (276, 470), (290, 466), (292, 480), (288, 498), (278, 512), (262, 521),
         (246, 519), (232, 510), (224, 500)]

# Binden von innen nach außen: Name, Ton, Achse (Azimut, Höhe; az 0 = vorn, +90 = +x = anatomisch links), Winkel c
# der Bandmitte zur Achse, Breite w (Grad), Bogen (Azimut-Bereich der Bandmitte durch hinten; None = ganzer Ring),
# Dicke. Gelegt mit work/tools/opt_schlitz.py (Binden über und unter den Augen: geschlossener, mandelförmiger Schlitz)
# und work/tools/opt_rest.py (übrige Binden: außerhalb von Schlitz und Öffnung alles mindestens 3 Grad tief bedeckt),
# geprüft mit work/tools/kugelplan4.py.
BANDS = [
    ("Rand", "bandage_hi", 180.0, 86.0, 25.0, 10.0, None, 0.022),                 # niedriger Wulst um die Öffnung
    ("Fussband", "bandage_lo", 55.8, 60.2, 136.3, 40.0, None, T_BAND),            # unten bis zum Boden
    ("Bauchband", "bandage_lo", 301.2, 56.7, 139.8, 34.8, None, T_BAND),          # zweite untere Binde, schräg
    ("Kuppel1", "bandage", -116.0, 64.9, 55.1, 25.1, None, T_BAND),               # drei schräge Kuppelbinden (Achse
    ("Kuppel2", "bandage", 170.2, 65.0, 56.9, 33.0, None, T_BAND),                # 25 Grad gekippt), oben gekreuzt
    ("Kuppel3", "bandage", 104.7, 63.7, 57.0, 25.6, None, T_BAND),
    ("Kreuzband1", "bandage", 304.6, 48.8, 111.5, 28.0, (75.0, 285.0), T_BAND),   # hinten das große X (Bögen, die
    ("Kreuzband2", "bandage", 55.4, 48.8, 111.5, 28.0, (75.0, 285.0), T_BAND),    # an den Seiten auslaufen)
    ("Augenband_oben", "bandage_hi", 160.1, 50.0, 103.0, 22.0, None, T_BAND),     # über den Augen: vorn hoch, hinten tief
    ("Augenband_unten", "bandage_hi", 10.1, 43.0, 81.0, 24.0, None, T_BAND),      # unter den Augen: steigt zu den Seiten
]

STUFE = os.environ.get("STUFE", "voll")


# ---------------------------------------------------------------- Kugelgeometrie

def vdir(az, e):
    a, b = math.radians(az), math.radians(e)
    return np.array([math.cos(b) * math.sin(a), -math.cos(b) * math.cos(a), math.sin(b)])


def ring_axis(e0, a, b):
    """Achse und Winkel c eines Rings, dessen Mitte etwa bei e0 + a·cos(az) + b·sin(az) liegt (höher auf der
    Gegenseite der Achsneigung)"""
    be = math.hypot(a, b); ph = math.degrees(math.atan2(b, a)) + 180.0
    return vdir(ph, 90.0 - be), 90.0 - e0


class Item:
    """eine Lage (Binde oder Flicken) mit Bereich auf der Kugel: dist(U) = Winkelabstand außerhalb (Bogenmaß, 0 innen)"""
    def __init__(self, name, T):
        self.name, self.T = name, T


class BandItem(Item):
    def __init__(self, name, az, el, c, w, arc, T):
        super().__init__(name, T)
        self.n, self.c, self.w, self.rng = vdir(az, el), c, w, None
        ref = vdir(0.0, 0.0) if abs(vdir(0.0, 0.0) @ self.n) < 0.9 else vdir(0.0, 90.0)
        r0 = ref - self.n * (ref @ self.n); self.r0 = r0 / np.linalg.norm(r0)
        self.r1 = np.cross(self.n, self.r0)
        if arc:                                   # Bogen: Winkelbereich um die Achse, in dem die Bandmitte im Azimut-Bereich liegt
            ths = np.arange(0.0, 360.0, 0.5)
            P_ = np.array([self.point(t, 0.0) for t in ths])
            m = np.isin(np.arange(len(ths)), np.where(((np.degrees(np.arctan2(P_[:, 0], -P_[:, 1])) % 360) >= arc[0]) &
                                                         ((np.degrees(np.arctan2(P_[:, 0], -P_[:, 1])) % 360) <= arc[1]))[0])
            k0 = int(np.argmax(~m)); ins = [(k0 + i) % len(ths) for i in range(len(ths)) if m[(k0 + i) % len(ths)]]
            lo = float(ths[ins[0]]); self.rng = (lo, lo + 0.5 * (len(ins) - 1))

    def depth(self, U):
        """wie tief U in der Binde liegt (Grad, positiv innen; auslaufende Bogenenden zählen nicht)"""
        ang, th = self.coords(U)
        d = self.w / 2 - np.abs(ang - self.c)
        if self.rng:
            lo, hi = self.rng; span = hi - lo; t = np.mod(th - lo, 360.0)
            da = np.where(t <= span, np.minimum(t, span - t) - 14.0, -np.minimum(t - span, 360.0 - t))
            d = np.minimum(d, da * math.sin(math.radians(self.c)))
        return d

    def coords(self, U):
        ang = np.degrees(np.arccos(np.clip(U @ self.n, -1, 1)))
        th = np.degrees(np.arctan2(U @ self.r1, U @ self.r0))
        return ang, th

    def dist(self, U):
        ang, th = self.coords(U)
        d = np.maximum(0.0, np.abs(ang - self.c) - self.w / 2)
        if self.rng:
            lo, hi = self.rng; span = hi - lo
            t = np.mod(th - lo, 360.0)
            dt = np.where(t <= span, 0.0, np.minimum(t - span, 360.0 - t)) * math.sin(math.radians(self.c))
            d = np.hypot(d, dt)
        return np.radians(d)

    def point(self, th, s, wscale=1.0):
        """Richtung bei Winkel th um die Achse und Querlage s (-1 … 1)"""
        ang = math.radians(self.c + s * self.w / 2 * wscale); t = math.radians(th)
        return math.cos(ang) * self.n + math.sin(ang) * (math.cos(t) * self.r0 + math.sin(t) * self.r1)


class PatchItem(Item):
    """flaches, fast quadratisches Stück: Rahmen in der Tangentialebene an der Mitte q, halbe Seiten a × b (Meter),
    gedreht um spin"""
    def __init__(self, name, q, a, b, spin, T):
        super().__init__(name, T)
        self.q = q / np.linalg.norm(q)
        eh = np.cross(np.array([0, 0, 1.0]), self.q); eh /= np.linalg.norm(eh)       # waagrecht nach hinten
        ev = np.cross(self.q, eh)                                                       # nach oben
        s, c = math.sin(math.radians(spin)), math.cos(math.radians(spin))
        self.e1, self.e2 = eh * c - ev * s, eh * s + ev * c
        self.a, self.b = a, b

    def local(self, U):
        P = U / np.maximum(U @ self.q, 1e-6)[:, None] * R0                             # auf die Tangentialebene
        return P @ self.e1 / self.a, P @ self.e2 / self.b

    def dist(self, U):
        u, v = self.local(U)
        du = np.maximum(0.0, np.abs(u) - 1.0) * self.a; dv = np.maximum(0.0, np.abs(v) - 1.0) * self.b
        return np.hypot(du, dv) / R0 + np.where(U @ self.q < 0.2, 10.0, 0.0)

    def point(self, u, v):
        k = 1.0 - 0.07 * (u * u) * (v * v)                                             # Ecken leicht abgerundet
        P = self.q * R0 + self.e1 * (self.a * u * k) + self.e2 * (self.b * v * k)
        return P / np.linalg.norm(P)


def base_radius(items, i, U):
    """Radius, auf dem Lage i an den Richtungen U aufliegt: GAP über jeder früheren Lage, die dort liegt, mit
    Anstieg RAMPE an deren Rand; sonst direkt auf dem Kern. Rekursiv über alle früheren Lagen."""
    bases = []
    for j in range(i + 1):
        b = np.full(len(U), R0 + GAP_KERN)
        for k in range(j):
            b = np.maximum(b, bases[k] + items[k].T + GAP + getattr(items[j], 'extra', 0.0) - RAMPE * R0 * items[k].dist(U))
        bases.append(b)
    return bases[i]


def surface_top(items, U):
    """höchster Punkt aller Lagen an U (für die Stiche): Lage k bedeckt U, wenn dist = 0"""
    top = np.full(len(U), R0)
    for k in range(len(items)):
        b = base_radius(items, k, U)
        top = np.maximum(top, np.where(items[k].dist(U) <= 1e-9, b + items[k].T, top))
    return top


def flatten(z):
    """unten leicht abgeflacht: Höhe unter A wird weich auf K gestaucht (streng steigend)"""
    A, K = KUGEL_Z - 0.29, 0.15
    if z >= A:
        return z
    if z >= 0.0:
        return A - (K * (A - z) + (1 - K) * (A * A - z * z) / (2 * A))
    return A - (K * A + (1 - K) * A / 2) + K * z


Z_SHIFT = flatten(KUGEL_Z - R0)                                   # so steht der Kern unten auf 0


def place(U, r):
    """Richtung U (von der Kugelmitte) und Radius r -> Punkt (abgeflacht, Boden auf 0)"""
    if r > R_STAPEL:                    # ab der dritten Lage flacher stapeln (gleich für alle Richtungen: bleibt schnittfrei)
        r = R_STAPEL + (r - R_STAPEL) * STAPEL_K
    p = np.array([0.0, 0.0, KUGEL_Z]) + np.asarray(U) * r
    # oben etwas breiter (Kuppel runder statt spitz); nur von der Höhe abhängig, bleibt umkehrbar
    w = 1.0 + KUPPEL_BREITE * smooth01((p[2] - KUGEL_Z - 0.08) / 0.3)
    return Vector((p[0] * w, p[1] * w, flatten(p[2]) - Z_SHIFT))


SLIT = []                                # (Binde über, Binde unter den Augen), wird in main gesetzt


def slit_inside(U):
    """wie weit U im Schlitz liegt (Grad; positiv zwischen den Binden über und unter den Augen, negativ darunter)"""
    u, l = SLIT
    U = np.asarray(U, float).reshape(-1, 3)
    au = np.degrees(np.arccos(np.clip(U @ u.n, -1, 1))); al = np.degrees(np.arccos(np.clip(U @ l.n, -1, 1)))
    ins = np.minimum(au - (u.c + u.w / 2), (l.c - l.w / 2) - al)
    az = np.degrees(np.arctan2(U[:, 0], -U[:, 1])); e = np.degrees(np.arcsin(np.clip(U[:, 2], -1, 1)))
    return np.where((az > -80) & (az < 90) & (np.abs(e) < 50), ins, -99.0)


def slit_depth(U):
    """Tiefe der Mulde: voll im Schlitz, weich auslaufend bis 7 Grad unter den Bindenkanten (Wände bleiben verdeckt)"""
    return SCHLITZ_T * smooth01((float(slit_inside(U)[0]) + 7.0) / 6.0)


def opening_angle(U):
    return math.degrees(math.acos(max(-1.0, min(1.0, float(np.dot(U, vdir(OEFFNUNG[0], OEFFNUNG[1])))))))


def opening_depth(U):
    return OEFFNUNG_T * smooth01((OEFFNUNG[2] + 4.0 - opening_angle(U)) / 10.0) ** 0.8


def core_mesh(items):
    """sichtbarer Kern: Kugel mit Mulde hinter dem Schlitz und Öffnung oben. Wo Binden ihn mindestens 7 Grad tief
    bedecken, wird er weggelassen (unsichtbar; so kann er beim Verkleinern nicht durch die Binden stechen)."""
    nu, nv = 40, 24
    bm = bmesh.new(); rows = []; dirs = []
    for j in range(1, nv):
        e = -90.0 + 180.0 * j / nv
        row = []
        for i in range(nu):
            U = vdir(360.0 * i / nu, e)
            row.append(bm.verts.new(place(U, R0 - slit_depth(U) - opening_depth(U)))); dirs.append(U)
        rows.append(row)
    Ub, Ut = vdir(0, -90), vdir(0, 90)
    bot = bm.verts.new(place(Ub, R0)); top = bm.verts.new(place(Ut, R0 - opening_depth(Ut))); dirs += [Ub, Ut]
    for j in range(len(rows) - 1):
        a, b = rows[j], rows[j + 1]
        for i in range(nu):
            bm.faces.new([a[i], a[(i + 1) % nu], b[(i + 1) % nu], b[i]])
    for i in range(nu):
        bm.faces.new([bot, rows[0][(i + 1) % nu], rows[0][i]])
        bm.faces.new([top, rows[-1][i], rows[-1][(i + 1) % nu]])
    D = np.array(dirs)
    cov = np.max(np.stack([it.depth(D) for it in items if isinstance(it, BandItem)]), axis=0)
    keep = (cov < 7.0) | (slit_inside(D) > -9.0) | (np.array([opening_angle(u) for u in D]) < OEFFNUNG[2] + 10.0)
    bm.verts.index_update(); bm.verts.ensure_lookup_table()
    gone = [f for f in bm.faces if not any(keep[v.index] for v in f.verts)]
    bmesh.ops.delete(bm, geom=gone, context='FACES_ONLY')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    _outward(bm)
    return finish("Koerper", bm, smooth=True)


# ---------------------------------------------------------------- Binden, Flicken, Stiche

# Querschnitt einer Binde: flaches Kissen, kräftig gerundete Kanten
PROF_BAND = [(-1.0, 0.0), (-0.9, 0.6), (-0.6, 0.97), (-0.2, 1.0), (0.2, 1.0), (0.6, 0.97), (0.9, 0.6), (1.0, 0.0)]
# Rand der Öffnung: innen dick gerollt (s = +1 liegt zur Öffnung hin)
PROF_LIP = [(-1.0, 0.0), (-0.85, 0.6), (-0.5, 0.9), (0.0, 1.0), (0.4, 1.25), (0.7, 1.35), (0.9, 1.0), (1.0, 0.0)]


def sheet(name, grid, closed):
    """Fläche aus Punktreihen (Reihe = Querschnitt), Normalen nach außen"""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in row] for row in grid]
    n = len(V)
    for i in range(n if closed else n - 1):
        a, b = V[i], V[(i + 1) % n]
        for k in range(len(a) - 1):
            bm.faces.new([a[k], a[k + 1], b[k + 1], b[k]])
    _outward(bm)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def lay_band(items, i, prof=PROF_BAND, step=4.0):
    """Binde i als Streifen um ihre Achse; Bögen laufen an den Enden schmaler und flach aus"""
    it = items[i]
    if it.rng:
        lo, hi = it.rng; n = int(round((hi - lo) / step)); ths = [lo + (hi - lo) * k / n for k in range(n + 1)]
    else:
        ths = [k * step for k in range(int(round(360.0 / step)))]
    rows = []
    for th in ths:
        ws, hk = 1.0, 1.0
        if it.rng:
            e = smooth01(min(th - it.rng[0], it.rng[1] - th) / 14.0)
            ws, hk = 0.45 + 0.55 * e ** 0.5, e ** 0.5
        rows.append([(it.point(th, s, ws), h * hk) for s, h in prof])
    U = np.array([u for row in rows for u, _h in row])
    base = base_radius(items, i, U)
    grid, k = [], 0
    for row in rows:
        g = []
        for u, h in row:
            g.append(place(u, base[k] + it.T * h)); k += 1
        grid.append(g)
    return sheet(it.name, grid, closed=not it.rng)


def lay_patch(items, i):
    """Flicken: flaches Stück mit kurzer runder Kante, über alle Binden gelegt"""
    it = items[i]
    S_ = [-1.0, -0.97, -0.9, -0.62, -0.32, 0.0, 0.32, 0.62, 0.9, 0.97, 1.0]
    Hh = [0.0, 0.7, 0.97, 1.0, 1.0, 1.0, 1.0, 1.0, 0.97, 0.7, 0.0]
    dirs = [[it.point(u, v) for v in S_] for u in S_]
    U = np.array([d for row in dirs for d in row])
    base = base_radius(items, i, U)
    grid, k = [], 0
    for a, hu in zip(range(len(S_)), Hh):
        g = []
        for b, hv in zip(range(len(S_)), Hh):
            g.append(place(dirs[a][b], base[k] + it.T * min(hu, hv))); k += 1
        grid.append(g)
    return sheet(it.name, grid, closed=False)


def stitch(items, name, p_in, p_out, r=0.011):
    """kurzer Fadenstich von p_in (auf dem Flicken) nach p_out (auf der Binde), flach anliegend: jede Stelle liegt
    über der höchsten Lage unter ihrer ganzen Grundfläche"""
    n = 13
    along = p_out - p_in; along /= np.linalg.norm(along)
    pts, ws, ds, ups = [], [], [], []
    for i in range(n):
        t = i / (n - 1)
        u = p_in * (1 - t) + p_out * t; u /= np.linalg.norm(u)
        side = np.cross(along, u); side /= np.linalg.norm(side)
        tip = min(t, 1 - t) * (n - 1)
        rr = r * (0.7 + 0.3 * smooth01(tip / 2.0)); dd = rr * 0.5
        foot = [u + (side * s + along * w) * rr / R0 for s in (-1, -0.5, 0, 0.5, 1) for w in (-1, 0, 1)]
        foot = np.array([f / np.linalg.norm(f) for f in foot])
        need = float(np.max(surface_top(items, foot)))
        pts.append(place(u, need + GAP + dd)); ws.append(rr); ds.append(dd)
        ups.append(Vector(place(u, 1.0)) - Vector(place(u, 0.0)))
    return sweep_path(name, pts, ws, ds, lambda k: ups[k], round_=0.9, segs=6)


# ---------------------------------------------------------------- Zipfel, Augen

ZIPFEL = [(0.0, 0.0, 0.60), (0.0, 0.01, 0.70), (0.005, 0.02, 0.80), (0.0, 0.02, 0.895), (-0.04, 0.0, 0.955),
          (-0.1, -0.04, 0.985), (-0.16, -0.08, 0.98), (-0.205, -0.11, 0.955), (-0.235, -0.13, 0.92), (-0.245, -0.14, 0.885)]


def tuft(M):
    """kurzer, dicker Stoffzipfel: flacher Bogen aus der Öffnung nach links vorn, die Spitze hängt; darunter ein
    kleiner umgeschlagener Lappen. Weich verschmolzen (Metaballs)."""
    R = mb_family("Zipfel")
    raw = catmull([Vector(p) for p in ZIPFEL], 8)
    pts, acc = [raw[0]], 0.0                                            # gleichmäßig nach Bogenlänge (keine Einschnürung)
    for a_, b_ in zip(raw, raw[1:]):
        acc += (b_ - a_).length
        if acc >= 0.012:
            pts.append(b_); acc = 0.0
    n = len(pts)
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        side = t.cross(Vector((0.78, -0.62, 0.0))).normalized()          # quer zur Bogenebene
        if side.length < 0.1:
            side = Vector((0.89, 0.45, 0))
        nrm = t.cross(side).normalized()
        f = i / (n - 1)
        w = (0.095 - 0.02 * smooth01(f / 0.4)) * (1 - 0.12 * f)          # am Ansatz dick                                       # Breite (flache Seite)
        d = 0.075 * (1 - 0.3 * smooth01(f / 0.4))                                      # Stärke
        rot = Matrix((t, side, nrm)).transposed().to_quaternion()
        mb_ell(R, tuple(p), (0.03, w, d), rot=rot)
    tip = pts[-1]
    mb_ell(R, tuple(tip + Vector((0.0, 0.0, -0.012))), (0.055, 0.062, 0.05))     # dicke runde Spitze
    mb_ell(R, (-0.165, -0.09, 0.935), (0.03, 0.034, 0.04))                   # umgeschlagener Lappen unter dem Bogen
    o = mb_to_mesh(R)
    remesh(o, 0.008)
    md = o.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 4; apply_mod(o, md)
    decimate_to(o, 900)
    o.name = "Zipfel"
    return give(o, M["zipfel"])


def eyes(body):
    """zwei flache Leuchtaugen in der Mulde, Umriss aus der Vorlage, mit schmalem orangem Rand dahinter"""
    eye_m = look("Wuschel_Augen", (1.0, 0.86, 0.25), rough=0.4, emit=(1.0, 0.8, 0.16), strength=2.4)
    rim_m = look("Wuschel_Augenrand", (1.0, 0.5, 0.08), rough=0.5, emit=(1.0, 0.42, 0.04), strength=1.2)
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    out = []
    for nm, pts in (("L", EYE_L), ("R", EYE_R)):
        P = [Vector(front_xz(x, y)) - Vector((0.0, 0.03)) for x, y in pts]   # Runde 3: 3 cm tiefer (Schlitz)
        c = sum(P, Vector((0.0, 0.0))) / len(P)
        ring = [Vector(p) for p in catmull([Vector((p.x, p.y, 0)) for p in P], 3, closed=True)]
        def proj(p, grow, off):
            q = Vector((c.x, c.y)) + (Vector((p.x, p.y)) - Vector((c.x, c.y))) * (1 + grow / 0.06)
            hit = bvh.ray_cast(Vector((q.x, -1.5, q.y)), Vector((0, 1, 0)), 3.0)
            base = hit[0] if hit[0] is not None else Vector((q.x, -0.3, q.y))
            return base - Vector((0, off, 0))
        # Rand: schmaler Ring (innen etwas unter das Auge, außen 5,5 mm breiter), hinter dem Auge; Auge: Fächer davor
        bm = bmesh.new()
        inner = [bm.verts.new(proj(p, -0.004, 0.011)) for p in ring]
        outer = [bm.verts.new(proj(p, 0.0055, 0.011)) for p in ring]
        for k in range(len(ring)):
            k2 = (k + 1) % len(ring)
            bm.faces.new([inner[k], outer[k], outer[k2], inner[k2]])
        _outward(bm, (0, -1, 0))
        out.append(give(finish("Augenrand_%s" % nm, bm, smooth=True), rim_m))
        bm = bmesh.new()
        bv = [bm.verts.new(proj(p, 0.0, 0.016)) for p in ring]
        cv = bm.verts.new(proj(Vector((c.x, c.y, 0)), 0.0, 0.016))
        for k in range(len(bv)):
            bm.faces.new([cv, bv[k], bv[(k + 1) % len(bv)]])
        _outward(bm, (0, -1, 0))
        out.append(give(finish("Auge_%s" % nm, bm, smooth=True), eye_m))
    return out


# ---------------------------------------------------------------- Lagen zählen

ANBAU = [("Zipfel", "Koerper", "Zipfel steckt in der Öffnung (Gelenk Stoff/Kern)")]


def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            return why
    return None


def overlaps(objs, dg=None, pairs=None):
    T = {o.name: world_tree(o, dg) for o in objs}
    names = [o.name for o in objs]
    out = {}
    for a, b in (pairs if pairs is not None else [(a, b) for i, a in enumerate(names) for b in names[i + 1:]]):
        ta, la, ha, ca = T[a]; tb, lb, hb, cb = T[b]
        if any(ha[k] < lb[k] or hb[k] < la[k] for k in range(3)):
            continue
        ov = ta.overlap(tb)
        if ov:
            out[(a, b)] = (len(ov), ca[ov[0][0]])
    return out


def layer_report(objs, label="Ruhe"):
    res = overlaps(objs)
    lagen, anbau = 0, 0
    for (a, b), (n, w) in sorted(res.items(), key=lambda kv: -kv[1][0]):
        why = _anbau(a, b)
        if why:
            anbau += n
        else:
            lagen += n
        print("LAGE %-6s %-20s %-20s %5d %s %s" % (label, a, b, n, why or "", tuple(round(x, 3) for x in w)))
    print("LAGEN %s: Schnitte zwischen Teilen %d, gewollter Anbau %d" % (label, lagen, anbau))
    return lagen, anbau


def motion_check(objs, arm, frames):
    """alle Teile vorübergehend ans Skelett, je Bild die Schnitte zählen, die in Ruhe nicht da sind"""
    for o in objs:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in objs]
    rest = set(overlaps(objs).keys())
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:] if (a, b) not in rest and not _anbau(a, b)]
    sc = bpy.context.scene
    if arm.animation_data is None:
        arm.animation_data_create()
    ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    result = []
    for act_name, fl in frames:
        act = next(a for a in bpy.data.actions if a.name.startswith(act_name))
        ad.action = act
        for f in fl:
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            res = overlaps(objs, dg, pairs)
            tot = sum(n for n, _w in res.values())
            print("BEWEGUNG %-8s Bild %3d: neue Schnitte %d" % (act_name, f, tot))
            for (a, b), (n, w) in sorted(res.items(), key=lambda kv: -kv[1][0])[:8]:
                print("   SCHNITT %-20s %-20s %4d %s" % (a, b, n, tuple(round(x, 3) for x in w)))
            result.append((act_name, f, tot))
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in objs:
        o.modifiers.remove(o.modifiers["Probe"])
    bpy.context.view_layer.update()
    return result



# ---------------------------------------------------------------- Ablauf

def wuschel_tones():
    M = mumie_tones()
    M["kern"] = tone("Kern", (0.76, 0.55, 0.42), kind="haut", var=0.03, edge=0.06, ao=0.45, shade=(0.36, 0.22, 0.17))
    M["mulde_c"] = (0.21, 0.125, 0.085)         # Schlitz innen einheitlich dunkelbraun (Vorlage)
    M["innen_c"] = (0.40, 0.29, 0.245)          # Öffnung innen
    M["flicken"] = tone("Flicken", (0.72, 0.30, 0.20), kind="stein", var=0.03, edge=0.1, ao=0.45, shade=(0.42, 0.13, 0.09))
    M["bandage"] = tone("Bandage_warm", (0.88, 0.64, 0.48), kind="haut", var=0.025, edge=0.08, ao=0.4, shade=(0.52, 0.31, 0.23))
    M["bandage_hi"] = tone("Bandage_warm_hell", (0.92, 0.69, 0.53), kind="haut", var=0.025, edge=0.08, ao=0.4, shade=(0.55, 0.34, 0.25))
    M["bandage_lo"] = tone("Bandage_warm_dunkel", (0.84, 0.59, 0.44), kind="haut", var=0.025, edge=0.08, ao=0.4, shade=(0.48, 0.28, 0.21))
    M["stich"] = tone("Stich", (0.95, 0.79, 0.64), kind="haut", var=0.02, edge=0.08, ao=0.35, shade=(0.55, 0.38, 0.3))
    M["zipfel"] = tone("Zipfel", (0.89, 0.64, 0.48), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.53, 0.35, 0.28))
    return M


@variante("wueste_wickelwuschel", "schleimling")
def wickelwuschel(arm, body):
    remove_body(body)
    H = arm.matrix_world @ arm.data.bones["Top"].head_local          # Drehpunkt von Top
    M = wuschel_tones()

    def top_w(co):
        """Gewicht nur nach der Richtung ab H: alle Lagen an einer Stelle bewegen sich gleich"""
        d = (Vector(co) - H)
        if d.length < 1e-6:
            return {"Body": 1.0}
        dz = d.normalized().z
        # Gürtel um Gesicht, Flicken und Rücken (dz -0,25 … 0,3) mit festem Anteil 0,2; darüber und darunter weich
        if dz > 0.3:
            t = 0.2 + 0.8 * smooth01((dz - 0.3) / 0.7)
        elif dz < -0.25:
            t = 0.2 * smooth01((dz + 0.8) / 0.55)
        else:
            t = 0.2
        return {"Top": t, "Body": 1.0 - t}

    items = [BandItem(nm, az, el, c, w, arc, T) for nm, tn, az, el, c, w, arc, T in BANDS]
    tones_of = {nm: tn for nm, tn, *_r in BANDS}
    SLIT[:] = [next(it for it in items if it.name == "Augenband_oben"), next(it for it in items if it.name == "Augenband_unten")]
    # Flicken: anatomisch links, etwa 58 Grad aus der Blickrichtung, leicht gedreht wie in der Seitenansicht
    items.append(PatchItem("Flicken", vdir(58.0, 3.0), 0.12, 0.115, 20.0, 0.016))
    items[-1].extra = 0.003                     # liegt über Rampen mit grobem Raster: etwas mehr Luft
    core_vis = core_mesh(items)
    give(core_vis, M["kern"])
    zb = [0.0]
    MUL = np.asarray(M["mulde_c"], np.float32); INN = np.asarray(M["innen_c"], np.float32)

    def core_paint(P, N, col, name):
        """Kern: Mulde und Öffnung weich dunkel (nach der Richtung von der Kugelmitte)"""
        if name != "Kern":
            return col
        z = P[2] + Z_SHIFT + zb[0]
        U = np.array([P[0], P[1], max(-0.4, z - KUGEL_Z)]); U /= np.linalg.norm(U)
        m = smooth01((slit_depth(U) / SCHLITZ_T - 0.05) / 0.3)
        k = smooth01((OEFFNUNG[2] + 4.0 - opening_angle(U)) / 6.0)
        col = col * (1 - m) + MUL * m
        return col * (1 - k) + INN * k
    if STUFE == "form":
        tag(core_vis, top_w); bind_tagged(core_vis, arm, "Body")
        return

    parts = []
    for i, it in enumerate(items):
        if isinstance(it, PatchItem):
            o = give(lay_patch(items, i), M["flicken"])
        else:
            o = give(lay_band(items, i), M[tones_of[it.name]])
        parts.append(o)
    # sechs kurze Fadenstiche, flach über die Kante vom Flicken auf die Binde
    fl = items[-1]
    for i, (u, v) in enumerate(((-1.0, 0.5), (-1.0, -0.35), (-0.3, -1.0), (0.45, -1.0), (1.0, 0.4), (1.0, -0.35))):
        edge = fl.point(u, v); inner = fl.point(u * 0.72, v * 0.72)
        dvec = inner - edge; dvec /= np.linalg.norm(dvec)
        a = edge + dvec * (0.026 / R0); b = edge - dvec * (0.022 / R0)
        parts.append(give(stitch(items, "Stich%d" % i, a, b), M["stich"]))
    if os.environ.get("DEBUG_LAGEN"):
        # Prüfung: Radius jeder Ecke von Lage i gegen die Grundhöhe jeder späteren Lage j an derselben Richtung
        def unflat(v):
            P = np.array(v); z = P[2] + Z_SHIFT
            # Umkehrung von flatten durch Bisektion
            lo, hi = -0.5, 1.5
            for _ in range(50):
                m = (lo + hi) / 2
                if flatten(m) < z: lo = m
                else: hi = m
            w = 1.0 + KUPPEL_BREITE * smooth01((lo - KUGEL_Z - 0.08) / 0.3)
            q = np.array([P[0] / w, P[1] / w, lo - KUGEL_Z]); r = np.linalg.norm(q); return q / r, r
        for a_ in (6, 5):
            o = parts[a_]; D, Rr = zip(*[unflat(v.co) for v in o.data.vertices]); D = np.array(D); Rr = np.array(Rr)
            for b_ in range(a_ + 1, len(items)):
                bb = base_radius(items, b_, D); inside = items[b_].dist(D) <= 1e-9
                bad = (Rr > bb - 1e-4) & inside
                print("DEBUG", items[a_].name, "unter", items[b_].name, "Ecken darüber:", int(bad.sum()), "max", float(np.max(np.where(inside, Rr - bb, -1))))
    z = tuft(M)
    eye_parts = eyes(core_vis)
    zb[0] = min((o.matrix_world @ v.co).z for o in [core_vis] + parts for v in o.data.vertices)
    for o in [core_vis] + parts + [z] + eye_parts:          # unterste Binde steht bündig auf dem Boden
        o.data.transform(Matrix.Translation((0.0, 0.0, -zb[0])))
    print("BODEN verschoben um %.3f" % -zb[0])
    zs = [ (o.matrix_world @ v.co).z for o in [core_vis] + parts for v in o.data.vertices]
    xs = [ abs((o.matrix_world @ v.co).x) for o in [core_vis] + parts for v in o.data.vertices]
    print("MASSE Höhe %.3f, halbe Breite %.3f" % (max(zs), max(xs)))

    toned = [core_vis] + parts + [z]
    plain = eye_parts
    allp = toned + plain
    layer_report(allp)
    for o in allp:
        if o.name.startswith("Zipfel"):
            tag(o, lambda co: {"Top": 1.0})
        elif o.name.startswith("Auge"):                 # Augen: Gewicht des Muldenpunkts dahinter (gleiche Bewegung)
            tag(o, lambda co: top_w(Vector((co.x, co.y + 0.014, co.z))))
        else:
            tag(o, top_w)
    if os.environ.get("WUSCHEL_BEWEGUNG"):
        walk = [a for a in bpy.data.actions if a.name.startswith("Walk")][0]
        att = [a for a in bpy.data.actions if a.name.startswith("Attack")][0]
        fw = [int(round(walk.frame_range[0] + k * (walk.frame_range[1] - walk.frame_range[0]) / 8)) for k in range(8)]
        fa = [int(round(att.frame_range[0] + k * (att.frame_range[1] - att.frame_range[0]) / 10)) for k in range(10)]
        motion_check(allp, arm, [("Walk", fw), ("Attack", fa)])
    for o in allp:
        o.data.calc_loop_triangles()
        print("TEIL %-20s %5d" % (o.name, len(o.data.loop_triangles)))
    g = join_parts(toned, "Wickelwuschel")
    bake_tones(g, light_top=0.06, seed=33, ao_dist=0.12, extra=core_paint)
    g = join_final(g, plain, "Wickelwuschel")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "Body")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("WICKELWUSCHEL", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)

