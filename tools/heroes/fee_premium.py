# Weiße Fee „Lilli“ (Wunsch 29.11.2026, im Spiel seit 30.11.2026 als game/models/heroes_v2/lilli.glb): neue Heldin, nachgebaut nach Vorlage_Raw/Fee_Champion_v1 (LIESMICH_CLAUDE.md,
# Bild 01 hat Vorrang für die Silhouette). Aufruf: blender -b -P tools/heroes/fee_premium.py -- fee <ziel.glb>
# Umgebung STUFE=form: nur die graue Figur ohne Bemalung (erster Prüfschritt der Vorlage).
# Die Vorderansicht zeigen die Menüs als gemaltes Bild; das Modell ist trotzdem rundum vollständig, die meiste Arbeit
# steckt aber in Rücken, Flügeln und Silhouette, weil man die Figur im Kampf schräg von hinten oben sieht.
# Maße an Bild 02 abgelesen (Raster: 1,0 = halbe Figurhöhe), Figur 2,0 hoch einschließlich Dutt, Füße auf z = 0,
# Blick nach -Y, links der Figur ist +X. Dutt und Haarblüte sitzen anatomisch rechts (Blender -X).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *

STUFE = os.environ.get("STUFE", "voll")
V = lambda p: Vector(p)
mir = lambda p: Vector((-p[0], p[1], p[2]))

HC = V((0.0, 0.035, 1.69))                      # Schädelmitte
SKULL = (0.178, 0.19, 0.19)                     # Halbachsen des Schädels (Haare legen 2–3 cm darauf)
J = dict(hips=(0, 0.01, 1.0), spine=(0, 0.01, 1.1), chest=(0, 0.01, 1.22), neck=(0, 0.01, 1.4), head=(0, 0.02, 1.5), top=(0, 0.03, 1.92),
         clav=(0.035, 0.0, 1.38), shoulder=(0.13, 0.01, 1.35), elbow=(0.215, 0.02, 1.17), wrist=(0.3, 0.0, 1.02), palm=(0.345, -0.02, 0.955),
         hip=(0.092, 0.0, 0.97), knee=(0.072, 0.0, 0.52), ankle=(0.072, 0.008, 0.165), toe=(0.075, -0.12, 0.03))
HAND_K = 0.6
WAIST_Z, HEM_Z = 1.13, 0.82                     # Ansatz der Rockblätter, unterster Rand

T_SKIN, T_DRESS, T_HAIR, T_PETAL, T_GOLD, T_GEM, T_WING, T_BROW, T_MOUTH, T_SHOE, T_LID = range(11)
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_WL, G_WR = range(6)

def ell(name, c, radii, rot=None, segs=(24, 14)):
    """glattes Ellipsoid (Blütenblätter, Steine); rot: Matrix 3x3 mit den Achsen als Spalten"""
    o = sphere(name, (0, 0, 0), 1.0, segs=segs)
    M = (rot if rot is not None else Matrix.Identity(3)) @ Matrix.Diagonal(Vector(radii))
    M = M.to_4x4(); M.translation = Vector(c)
    o.data.transform(M); o.data.update()
    return o

def frame_from(n, up):
    """Achsen (rechts, oben, n) zu einer Blickrichtung n"""
    n = Vector(n).normalized(); u = Vector(up); u = (u - n * u.dot(n)).normalized(); r = u.cross(n)
    return Matrix((r, u, n)).transposed()

def shell(name, f, nr=8, nt=40, th=0.01, edge=0.35):
    """Dünne, geschlossene Platte mit runder Kante. f(r, t) liefert Punkt und Flächenrichtung der Mittelfläche auf der
    Einheitsscheibe (r 0..1, t Winkel). Die Dicke läuft zur Kante weich auf edge·th aus (runder, geschlossener Rand)."""
    bm = bmesh.new(); top, bot = [], []
    for side, store in ((1, top), (-1, bot)):
        P, N = f(0.0, 0.0)
        store.append([bm.verts.new(P + N * (side * th * 0.5))])
        for i in range(1, nr + 1):
            r = i / nr; ring = []
            for k in range(nt):
                t = k * 2 * math.pi / nt; P, N = f(r, t)
                h = th * 0.5 * (edge + (1 - edge) * math.sqrt(max(0.0, 1 - r ** 4)))
                ring.append(bm.verts.new(P + N * (side * h)))
            store.append(ring)
    for store, flip in ((top, False), (bot, True)):
        c = store[0][0]
        for k in range(nt):
            q = [c, store[1][k], store[1][(k + 1) % nt]]
            bm.faces.new(q[::-1] if flip else q)
        for r0, r1 in zip(store[1:], store[2:]):
            for k in range(nt):
                q = [r0[k], r1[k], r1[(k + 1) % nt], r0[(k + 1) % nt]]
                bm.faces.new(q[::-1] if flip else q)
    a, b = top[-1], bot[-1]
    for k in range(nt):
        bm.faces.new([a[k], b[k], b[(k + 1) % nt], a[(k + 1) % nt]])
    return finish(name, bm)

# ---------------------------------------------------------------- Körper (Haut), Kopf

def body_shape():
    parts = [("e", (0, 0.005, 1.27), (0.108, 0.076, 0.1)), ("e", (0, 0.012, 1.335), (0.115, 0.07, 0.05)),       # Brustkorb, Schulterlinie
             ("e", (0.044, -0.045, 1.262), (0.044, 0.034, 0.038)), ("e", (-0.044, -0.045, 1.262), (0.044, 0.034, 0.038)),   # ganz geringe Brust
             ("e", (0, 0.012, 1.15), (0.07, 0.058, 0.085)), ("e", (0, 0.018, 1.0), (0.142, 0.1, 0.09)),         # schmale Taille, weibliche Hüfte
             ("c", (0, 0.012, 1.34), (0, 0.022, 1.55), 0.041)]                                                  # Hals
    for s in (1, -1):
        sh, el, wr = [V((p[0] * s, p[1], p[2])) for p in (J["shoulder"], J["elbow"], J["wrist"])]
        d = (wr - el).normalized()
        parts += [("e", sh + V((-0.008 * s, 0, 0.004)), (0.043, 0.042, 0.042)), ("c", sh, el, 0.031), ("e", el, (0.028, 0.028, 0.028)),
                  ("c", el, el.lerp(wr, 0.5), 0.028), ("c", el.lerp(wr, 0.5), wr + d * 0.012, 0.022)]
        hp, kn, an = [V((p[0] * s, p[1], p[2])) for p in (J["hip"], J["knee"], J["ankle"])]
        parts.append(("e", hp + V((0, 0.0, 0.035)), (0.074, 0.074, 0.06)))                                  # Ansatz der Beine (eigene Röhren, siehe leg)
    return blob("Koerper", parts, voxel=0.0085, smooth=7)

# Beinprofil (Wunsch 29.11.: weiblich und schlank, nicht geradlinig, aber ohne Knubbel): Halbmesser entlang des Beins,
# t 0 Beckenansatz, 0,5 Knie, 1 im Schuh. Voller Oberschenkel, der zum Knie schlank zuläuft, darunter eine sanfte
# Wade etwas hinten, schmale Fessel. Die Kurve läuft weich durch alle Punkte (keine Kanten, keine Kugeln).
LEG_R = [(0.0, 0.086), (0.13, 0.084), (0.27, 0.076), (0.4, 0.06), (0.5, 0.048), (0.58, 0.052), (0.66, 0.06),
         (0.75, 0.052), (0.86, 0.035), (0.93, 0.03), (1.0, 0.033)]
LEG_BACK = [(0.0, 0.0), (0.3, -0.006), (0.5, 0.0), (0.66, 0.017), (0.86, 0.005), (1.0, 0.0)]       # Schenkel leicht nach vorn, Wade nach hinten
LEG_OUT = [(0.0, 0.0), (0.22, 0.007), (0.5, 0.0), (0.66, 0.005), (0.86, 0.0), (1.0, 0.0)]          # Schwung außen an Schenkel und Wade (trainiert, sportlich)

def prof(tab, t):
    xs = [a for a, _ in tab]; ys = [b for _, b in tab]
    i = max(0, min(len(xs) - 2, int(np.searchsorted(xs, t)) - 1)); f = (t - xs[i]) / (xs[i + 1] - xs[i])
    c = [V((ys[max(i - 1, 0)], 0, 0)), V((ys[i], 0, 0)), V((ys[i + 1], 0, 0)), V((ys[min(i + 2, len(ys) - 1)], 0, 0))]
    p0, p1, p2, p3 = c
    return (0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)).x

def leg(s):
    """Bein als eigene, glatte Röhre vom Becken bis in den Schuh mit weiblich-schlankem Profil (LEG_R). Die
    Oberschenkel laufen leicht zur Mitte zum Knie hin. Gewichte gehen am Knie und am Knöchel weich über."""
    sfx = ".L" if s > 0 else ".R"
    hp, kn, an = [V((p[0] * s, p[1], p[2])) for p in (J["hip"], J["knee"], J["ankle"])]
    pts, rad = [], []
    for t in np.linspace(0.0, 1.0, 34):
        P = hp.lerp(kn, t / 0.5) if t <= 0.5 else kn.lerp(an + V((0, 0, -0.06)), (t - 0.5) / 0.5)
        P = P + V((s * prof(LEG_OUT, t), prof(LEG_BACK, t), 0.06 * max(0.0, 1 - 2 * t)))
        pts.append(P); rad.append(prof(LEG_R, t))
    o = sweep("Bein", pts, rad, segs=14)
    gu, gl, gf = o.vertex_groups.new(name="UpLeg" + sfx), o.vertex_groups.new(name="Leg" + sfx), o.vertex_groups.new(name="Foot" + sfx)
    for v in o.data.vertices:
        z = v.co.z
        wk = smooth01((kn.z + 0.06 - z) / 0.12)                                                          # 0 über dem Knie, 1 darunter
        wf = smooth01((an.z + 0.01 - z) / 0.05)
        if 1 - wk > 0.001: gu.add([v.index], (1 - wk), 'REPLACE')
        if wk * (1 - wf) > 0.001: gl.add([v.index], wk * (1 - wf), 'REPLACE')
        if wf > 0.001: gf.add([v.index], wf, 'REPLACE')
    return o

def smooth01(x):
    x = min(max(x, 0.0), 1.0)
    return x * x * (3 - 2 * x)

def head_shape():
    parts = [("e", HC, SKULL), ("e", HC + V((0, -0.045, -0.1)), (0.138, 0.135, 0.1)),                          # Schädel, Wangen und Kinn
             ("e", HC + V((0, -0.06, -0.06)), (0.15, 0.11, 0.085)),
             ("e", HC + V((0, -0.172, -0.078)), (0.017, 0.016, 0.015)),                                         # kleine Nase
             ("c", (0, 0.015, 1.45), (0, 0.03, 1.62), 0.04)]                                                    # Hals (steckt im Körperhals)
    return blob("Kopf", parts, voxel=0.008, smooth=6)

EAR_ROOT = HC + V((0.158, 0.03, -0.085))         # Ansatz vor der Ohrmitte, knapp im Kopf
EAR_DIR = V((0.9, 0.2, 0.36)).normalized()     # zur Spitze: nach außen, etwas nach hinten und oben

def ear(s):
    """Spitzohr mit kurzer, runder Spitze: breite Wurzel, flache Mulde vorn"""
    up = V((0, 0, 1)); n = V((0.25, -1.0, 0.1)).normalized()                                               # Muschel zeigt nach vorn
    a = EAR_DIR; b = (n.cross(a)).normalized(); n = a.cross(b).normalized()
    L, W = 0.165, 0.058
    def f(r, t):
        x, y = r * math.cos(t), r * math.sin(t)                                                           # x entlang zur Spitze (−1 Wurzel, +1 Spitze)
        u = 0.5 * (x + 1.0)
        w = W * (1.0 - 0.75 * u ** 1.6) * (1.0 + 0.25 * (1 - u))
        cup = -0.012 * (1 - r * r) * (1 - u) ** 0.5                                                        # flache Mulde
        P = EAR_ROOT + a * (u * L) + b * (y * w) + n * cup
        return P, n
    o = shell("Ohr", f, nr=4, nt=20, th=0.022, edge=0.45)
    return o if s > 0 else mirror_x(o)

# ---------------------------------------------------------------- Haare

def hair_pt(az, el, r):
    a_, e_ = math.radians(az), math.radians(el)
    return HC + V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_))) * r

def spline(c, t):
    n = len(c) - 1; u = min(max(t, 0.0), 1.0) * n; i = min(int(u), n - 1); f = u - i
    p0, p1, p2, p3 = c[max(i - 1, 0)], c[i], c[i + 1], c[min(i + 2, n)]
    return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)

def band(name, c, W, thick=0.35, root=0.7, peak=0.3, hold=0.45, tip=1.0, n=20, segs=14, sq=2.6, blunt=0.35):
    """Breite Haarsträhne als gewölbtes Band auf dem Kopf (Pony, Seitensträhnen, Rückenbahnen): im Ansatz breit und
    eingesenkt, Rücken gewölbt, zum Ende flacher und schmaler, aber stumpf gerundet (blunt: Restbreite am Ende)."""
    frame = []
    for t in np.linspace(0.0, 1.0, n):
        P = spline(c, t); tan = (spline(c, min(t + 0.02, 1.0)) - spline(c, max(t - 0.02, 0.0))).normalized()
        rad = (P - HC); rad = (rad - tan * rad.dot(tan)).normalized()
        frame.append((t, P, rad, tan.cross(rad)))
    pw = lambda v: math.copysign(abs(v) ** (2.0 / sq), v)
    bm = bmesh.new(); rings = []
    for t, P, rad, acr in frame:
        rise = root + (1 - root) * math.sin(math.pi / 2 * min(t / peak, 1.0))
        fall = math.cos(math.pi / 2 * max(t - hold, 0.0) / (1.0 - hold))
        w = W * rise * (blunt + (1 - blunt) * fall ** tip); th = thick * W * rise * (0.45 + 0.55 * fall)
        rings.append([bm.verts.new(P + acr * (w * pw(math.cos(a_))) + rad * (th * pw(math.sin(a_)) + 0.25 * th))
                      for a_ in [k * 2 * math.pi / segs for k in range(segs)]])
    first = bm.verts.new(frame[0][1] - frame[0][2].cross(frame[0][3]) * (W * 0.25))
    tt = frame[-1]; last = bm.verts.new(tt[1] + tt[2].cross(tt[3]) * (-W * 0.3 * blunt) + tt[2] * (0.2 * thick * W))
    for k in range(segs):
        bm.faces.new([first, rings[0][(k + 1) % segs], rings[0][k]]); bm.faces.new([last, rings[-1][k], rings[-1][(k + 1) % segs]])
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(segs):
            bm.faces.new([r0[k], r0[(k + 1) % segs], r1[(k + 1) % segs], r1[k]])
    return finish(name, bm)

BUN_C = V((-0.198, 0.12, 1.885))                 # Dutt: anatomisch rechts oben hinten
BUN_N = V((-0.6, -0.62, 0.5)).normalized()        # flache Seite (mit der Blüte) zeigt nach vorn außen, die Wülste liegen quer darüber
BUN_R, BUN_T = 0.116, 0.078                      # Halbmesser, halbe Dicke

def bun():
    """Kompakter, schräger Dutt aus einem Grundvolumen mit vier breiten, schräg gedrehten Wülsten (flache Rillen)"""
    F = frame_from(BUN_N, (0.0, 0.3, 1.0))
    o = sphere("Dutt", (0, 0, 0), 1.0, segs=(32, 18))
    d = V((math.sin(0.35), math.cos(0.35), 0.0))                                                          # quer zu den Wülsten: von unten nach oben
    for v in o.data.vertices:
        p = v.co.copy()
        t = p.dot(d)                                                                                       # −1..1 über den Dutt
        groove = 0.5 - 0.5 * math.cos((t + 1.0) * 2.0 * math.pi)                                           # vier Wülste
        k = 1.0 - 0.1 * (1 - groove) ** 2 * max(0.0, p.z + 0.2)                                           # Rillen nur außen
        tw = 0.18 * p.z                                                                                    # leicht gedreht
        q = V((p.x * math.cos(tw) - p.y * math.sin(tw), p.x * math.sin(tw) + p.y * math.cos(tw), p.z))
        v.co = F @ V((q.x * BUN_R * k, q.y * BUN_R * k, q.z * BUN_T * (0.92 + 0.08 * k))) + BUN_C - BUN_N * 0.012
    o.data.update()
    return o

def keep_largest(g):
    """nur die größte zusammenhängende Hülle behalten (eingeschlossene Hohlräume beim Verschmelzen fallen weg)"""
    bm = bmesh.new(); bm.from_mesh(g.data); bm.verts.ensure_lookup_table()
    seen, groups = set(), []
    for v in bm.verts:
        if v.index in seen:
            continue
        stack, grp = [v], []
        seen.add(v.index)
        while stack:
            u = stack.pop(); grp.append(u)
            for e in u.link_edges:
                w = e.other_vert(u)
                if w.index not in seen:
                    seen.add(w.index); stack.append(w)
        groups.append(grp)
    groups.sort(key=len, reverse=True)
    bmesh.ops.delete(bm, geom=[v for grp in groups[1:] for v in grp], context='VERTS')
    bm.to_mesh(g.data); bm.free(); g.data.update()
    return g

def hair_shape():
    """Geschlossene Kappe, die dem Schädel folgt (hinten bis zum Nacken), darauf drei Ponysträhnen, je eine Seiten-
    strähne vor dem Ohr bis zum Kinn und drei breite, flache Bahnen vom Nacken zum Dutt."""
    cap = blob("Haarkappe", [("e", HC + V((0, 0.02, 0.035)), (0.206, 0.214, 0.198)),
                             ("e", HC + V((0, 0.075, -0.06)), (0.182, 0.172, 0.17)),                       # Hinterkopf bis zum Nacken
                             ("e", HC + V((0, 0.11, -0.16)), (0.13, 0.1, 0.07))], voxel=0.009, smooth=5)
    bvh = BVHTree.FromObject(cap, bpy.context.evaluated_depsgraph_get())
    def pt(az, el, off):
        a_, e_ = math.radians(az), math.radians(el); d = V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_)))
        hit = bvh.ray_cast(HC + d * 1.5, -d, 1.5)[0]
        return HC + d * (max((hit - HC).length if hit else 0.0, 0.19) + off)
    def sk(az, el, off):                                                              # Punkt über dem Schädel (Ellipsoid) plus Abstand
        a_, e_ = math.radians(az), math.radians(el); d = V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_)))
        r = 1.0 / math.sqrt((d.x / SKULL[0]) ** 2 + (d.y / SKULL[1]) ** 2 + (d.z / SKULL[2]) ** 2)
        return HC + d * (r + off)
    locks = [
        # Pony: eine dominante Fläche vom Scheitel links über die Stirn nach rechts zur Schläfe, zwei kleinere Begleiter
        # (Stirn: Punkte über dem Schädel statt auf der Kappe, die dort noch nicht so weit herunterreicht)
        band("Pony1", [pt(48, 66, -0.02), pt(28, 52, 0.006), sk(4, 30, 0.024), sk(-24, 16, 0.024), sk(-50, 7, 0.022)], 0.095, thick=0.3, hold=0.5, blunt=0.45, sq=2.0, root=0.4, peak=0.42),
        band("Pony2", [pt(30, 74, -0.02), pt(8, 62, 0.014), sk(-16, 44, 0.03), sk(-40, 32, 0.028)], 0.065, thick=0.3, hold=0.4, sq=2.0, root=0.35, peak=0.45),
        band("Pony3", [pt(64, 56, -0.02), sk(58, 40, 0.02), sk(50, 28, 0.024), sk(44, 20, 0.024)], 0.055, thick=0.32, hold=0.35, blunt=0.45, sq=2.0, root=0.35, peak=0.45),
        # Seitensträhnen vor dem Ohr bis ungefähr zum Kinn, mit etwas Abstand zum Gesicht
        band("SeiteL", [pt(54, 34, -0.02), V((0.165, -0.07, 1.70)), V((0.182, -0.074, 1.6)), V((0.186, -0.07, 1.52)), V((0.196, -0.06, 1.46))], 0.03, thick=0.5, hold=0.6, blunt=0.5),
        band("SeiteR", [pt(-54, 34, -0.02), V((-0.165, -0.07, 1.70)), V((-0.182, -0.074, 1.6)), V((-0.186, -0.07, 1.52)), V((-0.196, -0.06, 1.46))], 0.03, thick=0.5, hold=0.6, blunt=0.5),
        # Hinterkopf: breite, flache Züge vom Nacken schräg hoch zum Dutt (ruhige Erhebungen, keine Würste)
        band("Rueck1", [pt(150, -38, -0.015), pt(160, -5, 0.004), pt(175, 30, 0.006), pt(-160, 55, -0.01)], 0.1, thick=0.2, root=0.6, peak=0.4, hold=0.7, blunt=0.5, sq=2.0),
        band("Rueck2", [pt(-165, -40, -0.015), pt(-160, -5, 0.004), pt(-150, 28, 0.006), pt(-140, 50, -0.01)], 0.1, thick=0.2, root=0.6, peak=0.4, hold=0.7, blunt=0.5, sq=2.0),
        band("Rueck3", [pt(115, -25, -0.015), pt(130, 10, 0.004), pt(150, 45, 0.006), pt(-175, 64, -0.01)], 0.09, thick=0.2, root=0.6, peak=0.4, hold=0.7, blunt=0.5, sq=2.0),
        band("Rueck4", [pt(-110, -20, -0.015), pt(-118, 10, 0.004), pt(-128, 35, 0.006), pt(-135, 48, -0.01)], 0.085, thick=0.2, root=0.6, peak=0.4, hold=0.7, blunt=0.5, sq=2.0),
    ]
    g = join_parts([cap] + locks, "Haare")
    finish_skin(g, 0.0075, 1.0, smooth_it=3)
    # Oberkopf und Hinterkopf zusätzlich weich glätten (Wunsch 29.11.: sanfte Übergänge, keine harten Stufen zwischen den
    # Strähnen); die Unterkante des Ponys und die Seitensträhnen vorn bleiben, wie sie sind
    vg = g.vertex_groups.new(name="weich")
    for v in g.data.vertices:
        w = max(smooth01((v.co.z - (HC.z + 0.075)) / 0.08), smooth01((v.co.y - (HC.y + 0.02)) / 0.09))
        if w > 0.001:
            vg.add([v.index], w, 'REPLACE')
    md = g.modifiers.new("Weich", 'SMOOTH'); md.factor = 0.5; md.iterations = 22; md.vertex_group = "weich"; apply_mod(g, md)
    if g.vertex_groups.get("weich"):
        g.vertex_groups.remove(g.vertex_groups["weich"])
    return keep_largest(g)

# ---------------------------------------------------------------- Blüten, Schmuck

def flower(name, c, n, up, D, depth, flat=1.0):
    """Blüte mit genau fünf breiten, rundlichen Blättern um eine ovale goldene Mitte mit schmalem Goldrand.
    Liefert (Blätter, Goldrand, Stein, Rückplatte). D Durchmesser, depth Gesamttiefe; flat < 1: flachere Blätter."""
    F = frame_from(n, up); r_, u_, n_ = F.col[0], F.col[1], F.col[2]
    petals = []
    for k in range(5):
        a = math.radians(90 + 72 * k + (4 if k % 2 else -3))                                             # ein Blatt nach oben
        d = r_ * math.cos(a) + u_ * math.sin(a); side = n_.cross(d)
        L = D * 0.27; Wd = D * 0.2 * (1.0 + 0.04 * (k % 2)); T = D * 0.075 * flat
        R = Matrix((side, d, n_)).transposed()
        petals.append(ell("%sBlatt%d" % (name, k), c + d * (D * 0.22) + n_ * (T * 0.2), (Wd, L, T), R, segs=(12, 6)))
    stone = ell(name + "Stein", c + n_ * (D * 0.07 * flat), (D * 0.13, D * 0.155, D * 0.07), F, segs=(14, 8))
    rim = torus(name + "Rand", c + n_ * (D * 0.065 * flat), n_, D * 0.142, D * 0.022, n=20, m=6, squash=1.16)
    plate = ell(name + "Platte", c - n_ * (D * 0.04), (D * 0.3, D * 0.3, D * 0.035), F, segs=(12, 5))
    return petals, rim, stone, plate

def lobe(name, base, d, n, L, W, T):
    """Blütenblattlappen (Armreif, Schuh): breiter fester Ansatz, runde Spitze"""
    d = Vector(d).normalized(); n = Vector(n); n = (n - d * n.dot(d)).normalized(); side = n.cross(d)
    R = Matrix((side, d, n)).transposed()
    return ell(name, base + d * (L * 0.55), (W, L * 0.6, T), R, segs=(10, 6))

def cuff(s):
    """Armreif: geschlossenes Band mit ovaler Öffnung, zwei Blütenlappen außen, die zum Unterarm zeigen"""
    el, wr = V((J["elbow"][0] * s, J["elbow"][1], J["elbow"][2])), V((J["wrist"][0] * s, J["wrist"][1], J["wrist"][2]))
    d = (wr - el).normalized(); c = wr - d * 0.022
    ring = []
    n = 24; e1 = d.cross(V((0, 1, 0))).normalized(); e2 = d.cross(e1).normalized()
    bm = bmesh.new(); rings = []
    for i in range(n):
        a = i * 2 * math.pi / n; out = e1 * math.cos(a) + e2 * math.sin(a) * 1.12
        rows = []
        for (rr, hh) in ((0.0235, -0.021), (0.0305, -0.019), (0.0315, 0.0), (0.0305, 0.019), (0.0235, 0.021)):
            rows.append(bm.verts.new(c + out * rr + d * hh))
        rings.append(rows)
    for i in range(n):
        r0, r1 = rings[i], rings[(i + 1) % n]
        for j in range(5):
            bm.faces.new([r0[j], r0[(j + 1) % 5], r1[(j + 1) % 5], r1[j]])
    band_o = finish("Armreif", bm)
    top = (V((0, 0.55, 0.85)) - d * V((0, 0.55, 0.85)).dot(d)).normalized()                             # außen oben am Handgelenk
    side = d.cross(top)
    lobes = [lobe("ReifLappen%d" % k, c + top * 0.027 + side * (0.014 * sg) - d * 0.006, -d + side * (0.45 * sg), top, 0.08, 0.021, 0.0085)
             for k, sg in enumerate((1, -1))]
    return band_o, lobes

def shoe(s):
    x = J["ankle"][0]
    parts = [("e", (x, -0.03, 0.05), (0.043, 0.085, 0.048)), ("e", (x, -0.098, 0.04), (0.039, 0.045, 0.039)),    # zierlicher Schuh, runde Spitze
             ("e", (x, 0.026, 0.056), (0.037, 0.04, 0.052)), ("e", (x, 0.008, 0.115), (0.037, 0.039, 0.032))]        # Ferse, Rand
    g = blob("Schuh", parts, voxel=0.0065, smooth=5, ground=True)
    an = V((x, J["ankle"][1], 0.17))
    lobes = [lobe("SchuhLappen%d" % k, an + V((0.016 * sg, -0.034, 0.0)), V((0.55 * sg, -0.25, 1.0)), V((0, -1, 0.1)), 0.078, 0.027, 0.011)
             for k, sg in enumerate((1, -1))]
    strap = torus("Fessel", (x, 0.008, 0.152), (0, 0, 1), 0.035, 0.0075, n=16, m=5, squash=1.05)
    out = [g, strap] + lobes
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out[0], out[1:]

# ---------------------------------------------------------------- Kleid

def skirt_r(v, phi):
    """Radius der Glocke in Höhe v (0 Taille .. 1 Saum) und Richtung phi (0 vorn): etwas tiefer als breit"""
    r = 0.084 + 0.171 * min(v / 0.86, 1.0) ** 0.7 - 0.022 * max(0.0, v - 0.86) / 0.14
    return r * (1.0 - 0.16 * math.cos(phi) ** 2)

def petal(name, phi0, layer, W=0.15, drop=0.0):
    """Rockblatt: breiter Ansatz an der Taille, unten stumpf-rund zulaufend, flache gewölbte Schale"""
    z0, z1 = WAIST_Z + 0.01, HEM_Z - drop
    def f(r, t):
        x, y = r * math.cos(t), r * math.sin(t)
        v = (1.0 - y) * 0.5                                                                              # y = +1 Taille, −1 Spitze
        u = x / max(math.sqrt(max(1 - y * y, 0.0)), 1e-4)
        u = max(-1.0, min(1.0, u))
        w = W * (0.48 + 0.52 * math.sin(math.pi * min(v / 0.42, 1.0) * 0.5)) * (1.0 - max(0.0, (v - 0.45) / 0.55) ** 1.5) ** 0.85
        lat = u * w
        R = skirt_r(v, phi0) + layer + 0.008 * (1 - u * u) * math.sin(math.pi * min(v * 1.2, 1.0))     # gewölbt
        phi = phi0 + lat / max(R, 0.05)
        z = z0 + (z1 - z0) * v
        P = V((R * math.sin(phi) * 1.0, -R * math.cos(phi) * 0.86, z))
        dv = 0.001; R2 = skirt_r(min(v + dv, 1.0), phi0) + layer
        tz = V((math.sin(phi) * (R2 - skirt_r(v, phi0) - layer) / dv, -math.cos(phi) * 0.86 * (R2 - skirt_r(v, phi0) - layer) / dv, (z1 - z0)))
        tphi = V((math.cos(phi), math.sin(phi) * 0.86, 0.0))
        N = tphi.cross(tz).normalized()
        if N.dot(V((math.sin(phi), -math.cos(phi), 0))) < 0:
            N = -N
        return P, N
    return shell(name, f, nr=4, nt=24, th=0.011, edge=0.4)

def under_skirt():
    """Kurzer geschlossener Innenrock unter den Blättern: blickdicht, auch von schräg unten"""
    prof = [(0.078, 1.16), (0.1, 1.1), (0.145, 1.02), (0.168, 0.96), (0.176, 0.92), (0.168, 0.9), (0.13, 0.893), (0.06, 0.89), (0.0, 0.889)]
    bm = bmesh.new(); n = 28; rows = []
    for (r, z) in prof:
        rows.append([bm.verts.new((r * math.sin(a) * 0.98, -r * math.cos(a) * 0.84 + 0.012, z)) for a in [k * 2 * math.pi / n for k in range(n)]])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            bm.faces.new([r0[k], r1[k], r1[(k + 1) % n], r0[(k + 1) % n]])
    bm.faces.new(rows[0][::-1])
    o = finish("Innenrock", bm)
    bmesh_merge(o)
    return o

def bmesh_merge(o, d=1e-5):
    bm = bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=d); bm.to_mesh(o.data); bm.free(); o.data.update()

# ---------------------------------------------------------------- Flügel

WING_ROOT = V((0.045, 0.085, 1.29))             # hinter dem Schulterblatt
WING_A = V((0.84, 0.54, 0.0)).normalized()      # nach außen und etwas nach hinten
WING_B = V((0.0, -0.08, 1.0)).normalized()
WING_N = WING_A.cross(WING_B).normalized()
WING_LOBES = {"Oben": dict(c=(0.26, 0.11), ax=(0.26, 0.145), rot=28.0), "Unten": dict(c=(0.19, -0.14), ax=(0.175, 0.1), rot=-30.0)}

def wing(side, part):
    """Opake, dünne, leicht gewölbte Flügelplatte mit runder Kante, gemeinsamer Wurzelbereich am Rücken"""
    L = WING_LOBES[part]; cx, cy = L["c"]; ax, ay = L["ax"]; ro = math.radians(L["rot"])
    def f(r, t):
        x, y = r * math.cos(t), r * math.sin(t)
        lx = ax * x * (1.0 + 0.12 * x); ly = ay * y * (1.0 - 0.18 * x)                                    # zur Wurzel hin schmaler
        a = cx + lx * math.cos(ro) - ly * math.sin(ro); b = cy + lx * math.sin(ro) + ly * math.cos(ro)
        a_root = max(a, 0.0)
        P = WING_ROOT + WING_A * a + WING_B * b + WING_N * (0.025 * (1 - r * r) + 0.06 * a_root * a_root)
        return P, WING_N
    o = shell("Fluegel" + part, f, nr=4, nt=28, th=0.011, edge=0.45)
    return o if side > 0 else mirror_x(o)

# ---------------------------------------------------------------- Gesicht

def face_parts(bvh, eye_m):
    eyes, brows, mouth = [], [], []
    def on(x, z, lift):
        hit, n, _, _ = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)
        return hit + n * lift
    for s in (1, -1):
        cx, cz, a, b = 0.07 * s, HC.z - 0.072, 0.037, 0.057
        bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); uv = {}
        c = bm.verts.new(on(cx, cz, 0.0035)); uv[c] = (0.5, 0.5); rings = []; n = 24
        for t in (0.4, 0.75, 1.0):
            ring = []
            for k in range(n):
                ph = k * 2 * math.pi / n
                v = bm.verts.new(on(cx + a * t * math.cos(ph), cz + b * t * math.sin(ph), 0.0035 - 0.0015 * t))
                uv[v] = (0.5 + 0.5 * t * math.cos(ph) * s, 0.5 + 0.5 * t * math.sin(ph)); ring.append(v)
            rings.append(ring)
        for k in range(n):
            bm.faces.new([c, rings[0][k], rings[0][(k + 1) % n]] if s > 0 else [c, rings[0][(k + 1) % n], rings[0][k]])
        for r0, r1 in zip(rings, rings[1:]):
            for k in range(n):
                q = [r0[k], r1[k], r1[(k + 1) % n], r0[(k + 1) % n]]
                bm.faces.new(q if s > 0 else q[::-1])
        for f in bm.faces:
            for l in f.loops:
                l[uvl].uv = uv[l.vert]
        eyes.append(give(finish("Auge%d" % s, bm), eye_m))
        # obere Lidkante mit kurzem äußerem Wimpernansatz
        lid = [on(cx + a * 1.05 * math.cos(ph) * s, cz + b * 1.02 * math.sin(ph) + 0.002, 0.005) for ph in np.linspace(math.radians(160), math.radians(15), 9)]
        lid.append(on(cx + (a * 1.32) * s, cz + b * 0.62, 0.005))
        brows.append(("lid", sweep("Lid%d" % s, lid, [0.003, 0.0045, 0.0055, 0.006, 0.006, 0.006, 0.0058, 0.0055, 0.005, 0.0028], segs=6, flat=0.55)))
        pts = [on((0.03 + 0.085 * t) * s, HC.z + 0.0 + 0.016 * math.sin(t * 2.6) - 0.006 * (1 - t), 0.006) for t in np.linspace(0, 1, 6)]
        brows.append(("brow", sweep("Braue%d" % s, pts, [0.004, 0.0075, 0.0085, 0.008, 0.0065, 0.004], segs=8, flat=0.45)))
    pts = [on(x, HC.z - 0.158 + 0.012 * (abs(x) / 0.032) ** 2, 0.002) for x in np.linspace(-0.032, 0.032, 7)]
    mouth.append(sweep("Mund", pts, [0.0025, 0.004, 0.0048, 0.005, 0.0048, 0.004, 0.0025], segs=6))
    return eyes, brows, mouth

def eye_material():
    """dunkelviolettes Oval mit leichtem Verlauf, ein großer und ein sehr kleiner Glanzpunkt (als Textur)"""
    n = 96
    ax = np.linspace(-1, 1, n, dtype=np.float32); x, y = np.meshgrid(ax, ax)
    col = np.zeros((n, n, 3), np.float32) + f3((0.22, 0.125, 0.32))
    col = mix(col, (0.42, 0.28, 0.6), 0.6 * smoothstep(0.0, -1.0, y))                                   # unten heller
    col = mix(col, (0.1, 0.05, 0.16), 0.7 * smoothstep(0.1, 0.95, y))                                  # oben dunkler
    col = mix(col, (1.0, 1.0, 1.0), smoothstep(0.3, 0.2, np.hypot((x - 0.3) / 1.2, y - 0.38)))         # großer Glanzpunkt
    col = mix(col, (1.0, 1.0, 1.0), smoothstep(0.12, 0.07, np.hypot(x + 0.3, y + 0.42)))               # sehr kleiner
    arr = np.ones((n, n, 4), np.float32); arr[..., :3] = col
    m = bpy.data.materials.new("Auge"); m.use_nodes = True
    nt = m.node_tree; pr = nt.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = 0.25
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = new_image("Auge_Farbe", arr)
    nt.links.new(tex.outputs["Color"], pr.inputs["Base Color"])
    return m

# ---------------------------------------------------------------- Aufbau

def strap(bvh, s):
    """Träger als flaches breites Band vom Vorderteil über die Schulter zum Rücken"""
    pts, nrm = [], []
    for t in np.linspace(0, 1, 11):
        a = math.pi * t                                                                                   # 0 vorn, pi hinten
        x = (0.072 + 0.012 * math.sin(a)) * s; y0 = -math.cos(a) * 0.3; z = 1.37 + 0.075 * math.sin(a) - 0.035 * t
        d = V((0, math.cos(a), -math.sin(a))).normalized()
        hit, n, _, _ = bvh.ray_cast(V((x, y0, z + 0.3 * math.sin(a))), (V((x, 0.012, 1.36)) - V((x, y0, z + 0.3 * math.sin(a)))).normalized(), 2.0)
        if hit is None:
            continue
        pts.append(hit + n * 0.004); nrm.append(n)
    return ribbon("Traeger%d" % s, pts, nrm, 0.02, 0.006)

def neckline(bvh):
    """Oberkante des Oberteils: schmaler, runder Saum rundum (vorn gerade, hinten etwas tiefer)"""
    pts, nrm = [], []
    for k in range(48):
        a = k * 2 * math.pi / 48
        z = 1.365 - 0.025 * (0.5 - 0.5 * math.cos(a)) + 0.006 * math.cos(2 * a)
        d = V((math.sin(a), -math.cos(a), 0))
        hit, n, _, _ = bvh.ray_cast(V((0, 0.012, z)) + d * 0.4, -d, 0.5)
        if hit is not None:
            pts.append(hit + n * 0.002); nrm.append(n)
    pts.append(pts[0]); nrm.append(nrm[0])
    return ribbon("Saum", pts, nrm, 0.008, 0.005)

def build(out):
    form = STUFE == "form"
    body = to_tris(body_shape(), 3000); head = to_tris(head_shape(), 1300)
    hair = to_tris(hair_shape(), 3600)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(head, dg)
    wing_bones = []
    for sfx, s in ((".L", 1), (".R", -1)):
        r = V((WING_ROOT.x * s, WING_ROOT.y, WING_ROOT.z))
        wing_bones += [("Wing" + sfx, tuple(r), tuple(r + V((0.12 * s, 0.08, 0.06))), "Chest"),
                       ("WingLow" + sfx, tuple(r + V((0, 0, -0.01))), tuple(r + V((0.1 * s, 0.07, -0.07))), "Chest")]
    arm = biped(J, wing_bones)
    mark(body, T_SKIN, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("Shoulder", "UpperArm", "ForeArm", "UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [mark(to_tris(leg(sg), 600), T_SKIN, G_BODY) for sg in (1, -1)]
    parts += [body, mark(head, T_SKIN, G_HEAD, "Head"), mark(hair, T_HAIR, G_HEAD, "Head"), mark(to_tris(bun(), 900), T_HAIR, G_HEAD, "Head")]
    parts += [mark(ear(sg), T_SKIN, G_HEAD, "Head") for sg in (1, -1)]
    # Haarblüte vorn außen am Dutt, Brustblüte auf dem oberen Brustbein
    fn = BUN_N
    fc = BUN_C + fn * (BUN_T * 1.0 + 0.002) + V((0.012, 0.0, -0.012))
    for nm, c, n, D, dep, fl, bone, grp in (("Haarbluete", fc, fn, 0.17, 0.03, 1.0, "Head", G_HEAD),
                                             ("Brustbluete", None, V((0, -1, 0.12)), 0.17, 0.03, 0.75, "Chest", G_BODY)):
        if c is None:
            hit, nn, _, _ = bvh_b.ray_cast(V((0, -1.0, 1.3)), V((0, 1, 0)), 2.0)
            c = hit + nn * 0.016; n = (nn + V((0, 0, 0.1))).normalized()
        pet, rim, stone, plate = flower(nm, c, n, V((0, 0, 1)), D, dep, fl)
        parts += [mark(o, T_PETAL, grp, bone) for o in pet + [plate]] + [mark(rim, T_GOLD, grp, bone), mark(stone, T_GEM, grp, bone)]
    # Hände: offen, Handflächen nach vorn wie in der Vorlage
    for s, sfx in ((1, ".L"), (-1, ".R")):
        h = to_tris(hand_mesh("Hand" + sfx, HAND_K, (0.18, 0.14, 0.18, 0.24), thumb=0.15, spread=0.7), 450)
        wr, el = V((J["wrist"][0] * s, J["wrist"][1], J["wrist"][2])), V((J["elbow"][0] * s, J["elbow"][1], J["elbow"][2]))
        Y = (wr - el).normalized(); Z = V((0, 1, 0)); Z = (Z - Y * Z.dot(Y)).normalized()
        if s > 0:
            mirror_x(h)
        X = Y.cross(Z)
        place(h, wr - Y * 0.006, X, Y, Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        parts.append(mark(h, T_SKIN, G_HANDL if s > 0 else G_HANDR, "Hand" + sfx))
        band_o, lobes = cuff(s)
        parts += [mark(o, T_PETAL, G_BODY, "ForeArm" + sfx) for o in [band_o] + lobes]
        sh, rest = shoe(s)
        parts += [mark(to_tris(sh, 400), T_SHOE, G_BODY, "Foot" + sfx)] + [mark(o, T_PETAL, G_BODY, "Foot" + sfx) for o in rest]
    # Kleid: Innenrock, sechs Rockblätter (vorn, hinten, je zwei seitlich), Träger, Saum
    us = mark(under_skirt(), T_DRESS, G_BODY, "Hips"); parts.append(us)
    for k in range(6):
        phi = math.radians(60 * k); side = k not in (0, 3)
        p = petal("Rockblatt%d" % k, phi, 0.014 if side else 0.0, W=0.152, drop=0.0 if side else 0.012)
        parts.append(mark(p, T_DRESS, G_BODY, "Hips"))
    for o in (strap(bvh_b, 1), strap(bvh_b, -1), neckline(bvh_b)):
        mark(o, T_DRESS, G_BODY); copy_weights(o, body); parts.append(o)
    for sfx, s in ((".L", 1), (".R", -1)):
        parts += [mark(wing(s, "Oben"), T_WING, G_WL if s > 0 else G_WR, "Wing" + sfx), mark(wing(s, "Unten"), T_WING, G_WL if s > 0 else G_WR, "WingLow" + sfx)]
    eye_m = eye_material()
    eyes, brows, mouth = face_parts(bvh_h, eye_m)
    parts += [mark(o, T_LID if k == "lid" else T_BROW, G_HEAD, "Head") for k, o in brows] + [mark(o, T_MOUTH, G_HEAD, "Head") for o in mouth]
    g = join_parts(parts, "Fee")
    for p in g.data.polygons:
        p.use_smooth = True
    g.data.materials.clear()
    if form:
        g.data.materials.append(grey("Grau", (0.62, 0.6, 0.66)))
    else:
        g.data.materials.append(image_material("Fee", int(os.environ.get("TEXTUR", "2048")), color=(0.95, 0.93, 0.97), rough=0.55))
        bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(35), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
        paint(g)
    g = join_parts([g] + [mark(o, 20, G_HEAD, "Head") for o in eyes], "Fee")
    bpy.context.scene.render.fps = FPS
    reset_pose(arm)
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    animate(arm)
    # Schusspunkt: vor der rechten Handfläche, knapp hinter den Fingerspitzen (wandert mit der Hand: beim Wurf vorn)
    Fr = HAND_FRAMES[".R"]; wr_r = V((-J["wrist"][0], J["wrist"][1], J["wrist"][2]))
    add_muzzle(arm, "Hand.R", wr_r + Fr.col[1] * 0.1 - Fr.col[2] * 0.035)
    co = np.array([tuple(v.co) for v in g.data.vertices])
    print("MASSE x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (co[:, 0].min(), co[:, 0].max(), co[:, 1].min(), co[:, 1].max(), co[:, 2].min(), co[:, 2].max()))
    print("DREIECKE", sum(len(p.vertices) - 2 for p in g.data.polygons), "AKTIONEN", [(a_.name, int(a_.frame_range[1])) for a_ in bpy.data.actions])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='JPEG', export_jpeg_quality=90)

# ---------------------------------------------------------------- Bewegungen

def float_pose(arm, t=0.0, lift=0.0, flap=0.0, arms=0.0, nod=0.0, sway=0.0, kick=0.0):
    """Schweben wie in Bild 01: Füße gestreckt, Knie ganz leicht gebeugt, Arme offen; flap −1..1 Flügelschlag"""
    reset_pose(arm)
    move_world(arm, "Root", (0, 0, lift))
    rot_world(arm, "Spine", (0, 1, 0), sway); rot_world(arm, "Head", (1, 0, 0), nod); rot_world(arm, "Head", (0, 1, 0), -sway * 0.6)
    for sfx, sg in ((".L", 1), (".R", -1)):
        rot_world(arm, "UpLeg" + sfx, (1, 0, 0), -4 + kick * sg)
        rot_world(arm, "Leg" + sfx, (1, 0, 0), 9 - kick * sg * 0.5)
        rot_world(arm, "Foot" + sfx, (1, 0, 0), 28)                                                         # Spitze nach unten
        rot_world(arm, "UpperArm" + sfx, (0, 1, 0), -sg * arms)
        rot_world(arm, "Wing" + sfx, (0, 0, 1), sg * 16 * flap); rot_world(arm, "WingLow" + sfx, (0, 0, 1), sg * 11 * flap)
    update()

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    idle = [(i * 4, (lambda t=i / 16.0: float_pose(arm, t, lift=0.03 * S(t), flap=S(t * 4), arms=2 * S(t, 0.2), nod=1.5 * S(t, 0.15), kick=3 * S(t, 0.3)))) for i in range(17)]
    pose = [(i * 6, (lambda t=i / 8.0: float_pose(arm, t, lift=0.025 * S(t), flap=S(t * 2), arms=4 + 2 * S(t), nod=-2 + S(t)))) for i in range(9)]
    def cheer(t):
        float_pose(arm, t, lift=0.06 + 0.05 * abs(S(t)), flap=S(t * 4), nod=-6, sway=4 * S(t))
        for sfx, sg in ((".L", 1), (".R", -1)):
            rot_world(arm, "UpperArm" + sfx, (0, 1, 0), -sg * (98 + 10 * S(t * 2)))                         # beide Arme hoch, mit Abstand zum Kopf
            rot_world(arm, "UpperArm" + sfx, (1, 0, 0), 12)                                                  # etwas nach vorn, nicht in die Flügel
            rot_world(arm, "ForeArm" + sfx, (0, 1, 0), -sg * 22)
        update()
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    # Angriff „Blütenwirbel“ (Entscheidung 29.11.): Sie holt mit der rechten Hand neben dem Kopf aus und wirft die Blüten-
    # blätter mit offener Hand nach vorn; der Oberkörper dreht mit, die Flügel schlagen einmal kräftig. Kurz wie bei den
    # anderen Helden (12 Bilder), beginnt und endet im Schweben.
    def throw(wr, fin, back, twist, lean, flap, lift=0.0):
        float_pose(arm, lift=lift, flap=flap, nod=-0.5 * lean)
        rot_world(arm, "Chest", (0, 0, 1), twist); rot_world(arm, "Spine", (1, 0, 0), lean); update()
        reach(arm, ".R", wr, (-0.7, 0.3, -0.6)); turn_hand(arm, ".R", fin, back)
    shoot = [(0, lambda: float_pose(arm)),
             (2, lambda: throw((-0.3, 0.06, 1.5), (-0.15, 0.25, 0.95), (0, 1, -0.1), -14, -2, -0.7, 0.01)),      # ausholen
             (5, lambda: throw((-0.14, -0.31, 1.36), (0.1, -0.8, 0.55), (0, 0.55, 0.8), 10, 7, 1.0, 0.03)),      # werfen: Handfläche nach vorn
             (8, lambda: throw((-0.2, -0.25, 1.2), (0.1, -0.9, -0.2), (0, -0.2, 1.0), 5, 4, 0.3, 0.01)),         # ausschwingen
             (12, lambda: float_pose(arm))]
    make_actions(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Bemalung (Stufe voll)

SKIN_L, SKIN_M, SKIN_D = (1.0, 0.91, 0.83), (1.0, 0.84, 0.74), (0.94, 0.7, 0.61)
WHITE_L, WHITE_M, WHITE_D = (1.0, 1.0, 1.0), (0.98, 0.97, 1.0), (0.85, 0.82, 0.93)     # #F5F0FA mit Lavendelschatten (#C9BDDF): Blüten, Reife, Schuhe
HAIR_L, HAIR_M, HAIR_D = (0.88, 0.85, 0.97), (0.76, 0.71, 0.9), (0.56, 0.5, 0.75)        # Haare: perlweiß mit deutlichem Lavendel wie in Bild 01
DRESS_L, DRESS_M, DRESS_D = (0.92, 0.9, 0.99), (0.82, 0.78, 0.94), (0.62, 0.56, 0.8)
WING_L, WING_M, WING_D = (0.88, 0.86, 0.99), (0.76, 0.72, 0.94), (0.58, 0.52, 0.82)
LAV = (0.66, 0.58, 0.82)

def bleed(col, cov, n=8):
    col = np.array(col, dtype=np.float32); cov = cov.copy()
    for _ in range(n):
        acc = np.zeros_like(col); cnt = np.zeros(cov.shape, dtype=np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            c = np.roll(cov, (dy, dx), (0, 1)); acc += np.roll(col, (dy, dx), (0, 1)) * c[..., None]; cnt += c
        new = (~cov) & (cnt > 0)
        col[new] = acc[new] / cnt[new][:, None]; cov = cov | new
    return col, cov

def neck_z(a):
    """Höhe der Oberkante des Oberteils in Richtung a (0 vorn): vorn gerade, hinten etwas tiefer"""
    return 1.365 - 0.025 * (0.5 - 0.5 * np.cos(a)) + 0.006 * np.cos(2 * a)

def wing_rho(P, side):
    """Lage auf den Flügellappen: normierter Abstand von der Mitte je Lappen (oben, unten), Winkel zur Wurzel"""
    Q = P * f3((side, 1, 1)) - f3(WING_ROOT)
    a = Q @ f3(WING_A); b = Q @ f3(WING_B); out = {}
    for name, L in WING_LOBES.items():
        cx, cy = L["c"]; ax, ay = L["ax"]; ro = math.radians(L["rot"])
        da, db = a - cx, b - cy
        lx = da * math.cos(ro) + db * math.sin(ro); ly = -da * math.sin(ro) + db * math.cos(ro)
        out[name] = (np.sqrt((lx / ax) ** 2 + (ly / ay) ** 2), lx / ax, ly / ay)
    return a, b, out

def paint(g):
    ao = vertex_ao(g, rays=16, dist=0.18)
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    AO = texel_values(T, ao)
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x)
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    # ---- Haut und Oberteil (eine Haut): Oberteil zwischen Taille und Ausschnitt, ohne Arme
    sk = sel(T_SKIN)
    ang = np.arctan2(x, -(y - 0.012))
    bod = (z < neck_z(ang)) & (z > 0.95) & (ax < 0.122 + 0.02 * smoothstep(1.3, 1.1, z))
    bod = bod.astype(np.float32) * sk * (np.abs(x) < 0.3)
    sc = three(SKIN_D, SKIN_M, SKIN_L, lit)
    for s_ in (1, -1):
        sc = mix(sc, (1.0, 0.6, 0.6), 0.38 * np.exp(-(((x - 0.1 * s_) / 0.04) ** 2 + ((z - (HC.z - 0.125)) / 0.026) ** 2)) * (y < -0.08))   # Wangen
    er = (P - f3(EAR_ROOT) * f3((1, 1, 1))) * f3((1, 1, 1))
    Pe = np.stack([ax, y, z], -1) - f3(EAR_ROOT)
    along = Pe @ f3(EAR_DIR)
    in_ear = (along > 0.01) & (along < 0.16) & (np.linalg.norm(Pe - along[..., None] * f3(EAR_DIR), axis=-1) < 0.05) & (N[..., 1] < 0.0)
    sc = mix(sc, (0.95, 0.62, 0.55), 0.45 * in_ear * smoothstep(0.16, 0.04, along))                      # Mulde im Ohr
    lay(sk * (1 - bod), mix(sc, (0.86, 0.58, 0.52), 0.26 * occ))
    dc = three(DRESS_D, DRESS_M, DRESS_L, lit)
    seam = np.minimum(np.abs(ax - 0.055 - 0.02 * smoothstep(1.3, 1.05, z)), 1.0)                         # Teilungsnähte vorn und hinten
    dc = mix(dc, DRESS_D, 0.35 * smoothstep(0.005, 0.0015, seam) * (z < 1.33))
    dc = mix(dc, DRESS_D, 0.3 * smoothstep(0.012, 0.0, np.abs(z - neck_z(ang) + 0.004)))                  # Schatten unter dem Saum
    lay(bod, mix(dc, LAV, 0.4 * occ))
    # ---- Kleid: Innenrock, Rockblätter, Träger, Saum
    dr = sel(T_DRESS)
    dc = three(DRESS_D, DRESS_M, DRESS_L, lit)
    phi = np.arctan2(x, -y); fr = (phi % (math.pi / 3)) / (math.pi / 3)                                   # Mittelrippe je Blatt
    vein = smoothstep(0.018, 0.004, np.abs(fr - 0.5) * (np.hypot(x, y) + 0.05)) * (z < 1.1) * (z > 0.84)
    dc = mix(dc, DRESS_D, 0.18 * vein)
    dc = mix(dc, DRESS_L, 0.4 * smoothstep(0.88, 0.83, z) * (z > 0.8))                                    # helle Blattkante unten
    lay(dr, mix(dc, LAV, 0.55 * occ))
    # ---- Haare: perlweiß, Schatten nur blasslavendel; feine Rillen, die zum Dutt laufen
    hr = sel(T_HAIR)
    hc = three(HAIR_D, HAIR_M, HAIR_L, smoothstep(0.1, 0.95, 0.75 * lit + 0.25 * (1 - occ)))
    axis = (BUN_C - HC).normalized(); rel = P - f3(HC)
    e1 = axis.cross(V((0, -1, 0))).normalized(); e2 = axis.cross(e1)
    th = np.arctan2(rel @ f3(e2), rel @ f3(e1))
    hc = mix(hc, HAIR_D, 0.13 * smoothstep(0.3, 1.0, 0.5 + 0.5 * np.cos(th * 9)) * smoothstep(-0.08, 0.02, y))     # sehr weiche Bahnen, die zum Dutt laufen
    dB = P - f3(BUN_C); F = frame_from(BUN_N, (0.0, 0.3, 1.0))
    tb = (dB @ f3(F @ V((math.sin(0.35), math.cos(0.35), 0.0)))) / BUN_R
    onbun = np.linalg.norm(dB, axis=-1) < BUN_R * 1.08
    hc = mix(hc, HAIR_D, 0.45 * onbun * smoothstep(0.75, 0.98, 0.5 + 0.5 * np.cos((tb + 1.0) * 2.0 * math.pi)))
    lay(hr, mix(hc, LAV, (0.5 * onbun + 0.3 * (1 - onbun)) * occ))                                     # Schatten auf dem Kopf zarter als am Dutt
    # ---- Blüten, Reifen, Schuhe (weiß), Gold, Stein
    for t_ in (T_PETAL, T_SHOE):
        pc = three(WHITE_D, WHITE_M, WHITE_L, smoothstep(0.0, 0.8, lit))
        lay(sel(t_), mix(pc, LAV, 0.18 * occ))                                                      # Blüten: das Weißeste an der Figur
    gc = three((0.62, 0.4, 0.08), (0.87, 0.65, 0.17), (1.0, 0.9, 0.55), lit)
    lay(sel(T_GOLD), gc)
    st = sel(T_GEM)
    gm = three((0.85, 0.55, 0.12), (0.96, 0.76, 0.31), (1.0, 0.95, 0.7), smoothstep(0.2, 0.95, lit + 0.25 * N[..., 0] * 0))
    lay(st, gm); em += gm * (0.12 * st)[..., None]
    # ---- Flügel: opakes Perlmutt, helle Kante, wenige helle geschwungene Adern
    wg = sel(T_WING)
    wc = three(WING_D, WING_M, WING_L, lit)
    a_, b_, lob = wing_rho(np.stack([ax, y, z], -1), 1)
    rho = np.minimum(lob["Oben"][0], lob["Unten"][0])
    upper = lob["Oben"][0] < lob["Unten"][0]
    wc = mix(wc, (0.82, 0.78, 0.95), 0.35 * smoothstep(0.2, 0.85, rho))                                   # zur Kante etwas kräftiger lila
    wc = mix(wc, (1.0, 1.0, 1.0), 0.75 * smoothstep(0.86, 0.94, rho))                                     # helle Kontur
    ang_w = np.arctan2(b_, np.maximum(a_, 1e-3))
    rr = np.hypot(a_, b_)
    veins = np.zeros_like(rho)
    for k, base in enumerate((0.85, 0.42, 0.05) if True else ()):
        lines = np.abs(np.where(upper, ang_w - (base - 0.15 * rr), ang_w + (base - 0.15 * rr) * 0.9))
        veins = np.maximum(veins, smoothstep(0.035, 0.012, lines * (0.35 + rr)) * smoothstep(0.03, 0.08, rr) * (rho < 0.86))
    wc = mix(wc, (1.0, 1.0, 1.0), 0.7 * veins)
    lay(wg, mix(wc, LAV, 0.25 * occ))
    # ---- Gesicht
    lay(sel(T_BROW), three((0.72, 0.64, 0.88), (0.82, 0.76, 0.95), (0.92, 0.88, 1.0), lit))
    lay(sel(T_LID), np.zeros(P.shape, np.float32) + f3((0.16, 0.08, 0.24)))
    lay(sel(T_MOUTH), np.zeros(P.shape, np.float32) + f3((0.62, 0.3, 0.34)))
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
