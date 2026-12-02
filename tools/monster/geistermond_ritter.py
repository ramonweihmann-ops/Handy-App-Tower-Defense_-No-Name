# Planet 13 „Geistermond“ (Welten 25 und 26): die zwei Zweibeiner, neu nach den Kommentaren vom 01.12.2026.
#   mond_ritter  Steinritter (stark, Grundmodell Brecher): „hier passt die Form, nur die Details nicht sauber. Rüstung
#                an den Schultern und Handgelenken ausweiten, Detailtiefe erhöhen, Details mehr an die Vorlage anpassen“
#   mond_geist   Mondgeist (Boss, Grundmodell Koloss): „komplett überarbeiten“
# Vorlage: Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png. Der Grundkörper mit Skelett und
# Bewegungen bleibt (Haut als Mondstein neu bemalt); Kopf, Fäuste und alle Rüstungsteile sind eigene, kantig geschnittene
# Teile aus dem Baukasten (tools/monster/kantig.py), Farben je Ecke gemalt, je Knochen angehängt.
# Aufruf: blender -b -P tools/monster/geistermond_ritter.py -- <variante> <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *


def ritter_tones():
    return {
        "stone": tone("Mondstein", (0.35, 0.51, 0.55), var=0.06, edge=0.16, ao=0.26, shade=(0.17, 0.28, 0.34)),
        "stone_l": tone("Mondstein_hell", (0.42, 0.61, 0.63), var=0.05, edge=0.16, ao=0.24, shade=(0.21, 0.35, 0.41)),
        "stone_d": tone("Mondstein_dunkel", (0.25, 0.38, 0.43), var=0.05, edge=0.18, ao=0.24, shade=(0.12, 0.20, 0.26)),
        "socket": tone("Augenhoehle", (0.09, 0.15, 0.19), var=0.0, edge=0.0, ao=0.1),
        "face": tone("Steingesicht", (0.66, 0.69, 0.75), var=0.04, edge=0.16, ao=0.26, shade=(0.36, 0.40, 0.50)),
        "face_d": tone("Steingesicht_dunkel", (0.47, 0.52, 0.61), var=0.04, edge=0.16, ao=0.24, shade=(0.26, 0.30, 0.40)),
        "silver": tone("Silber", (0.73, 0.76, 0.82), kind="metall", var=0.04, edge=0.2, ao=0.3, shade=(0.42, 0.46, 0.57)),
        "silver_d": tone("Silber_dunkel", (0.55, 0.58, 0.67), kind="metall", var=0.04, edge=0.2, ao=0.3, shade=(0.32, 0.35, 0.46)),
        "violet": tone("Violett", (0.47, 0.29, 0.71), var=0.04, edge=0.2, ao=0.22, shade=(0.27, 0.15, 0.47)),
        "mint": tone("Mintstein", (0.61, 0.93, 0.77), kind="haut", var=0.06, edge=0.1, ao=0.22, shade=(0.34, 0.66, 0.55)),
        "glow": look("Mondlicht", (0.62, 0.96, 0.78), rough=0.3, emit=(0.4, 0.95, 0.68), strength=0.5),
        "gem": look("Amethyst", (0.60, 0.38, 0.86), rough=0.16, emit=(0.45, 0.2, 0.8), strength=0.3),
        "mouth": look("Mundfuge", (0.10, 0.17, 0.21), rough=0.7),
    }


# ---------------------------------------------------------------- Bausteine

def stone_skin(body, base, seed, freq=3.3, line=(0.2, 0.31, 0.36), var=0.16, width=0.0045):
    """ganze Haut des Grundkörpers als Mondstein: große ruhige Blöcke mit dunklen Fugen (im Raum gerechnet)"""
    T = texels(body)
    mask = T["cov"].astype(np.float32)
    P = T["P"]
    edge, cid = worley3(P, freq, seed)
    col = np.asarray(base, np.float32) * ((1 - var / 2) + var * cid)[..., None] * (0.95 + (fbm3(P, 22.0, seed + 3, 2)[..., None] - 0.5) * 0.1)
    paint(T, mask, col, keep_shading=0.25)
    paint(T, mask * np.clip(1 - edge / width, 0, 1), line, keep_shading=0.0)
    commit(T, strength=1.0)


def block_xz(name, pts, y0, y1, taper=0.12, bevel=0.007, segs=1):
    """Steinblock: Umriss von vorn (x, z), Tiefe y0 bis y1; Vorder- und Rückseite etwas eingezogen"""
    cx = sum(p[0] for p in pts) / len(pts); cz = sum(p[1] for p in pts) / len(pts)
    d = y1 - y0
    f = lambda s_, y: [(cx + (x - cx) * s_, y, cz + (z - cz) * s_) for x, z in pts]
    return hull(name, f(1 - taper, y0) + f(1.0, y0 + d * 0.2) + f(1.0, y1 - d * 0.2) + f(1 - taper, y1), bevel, segs)


def ring_pts(c, axis, r, n=8, roll=22.5, squash=1.0, ref=(0, -1, 0)):
    """n Punkte im Kreis um c, senkrecht zu axis; squash staucht quer zur Bezugsrichtung ref"""
    axis = Vector(axis).normalized()
    u = Vector(ref) - axis * Vector(ref).dot(axis)
    if u.length < 0.1:
        u = Vector((1, 0, 0)) - axis * axis.x
    u.normalize(); w = axis.cross(u).normalized()
    return [Vector(c) + u * (r * math.cos(RAD(roll) + k * 2 * math.pi / n)) + w * (r * squash * math.sin(RAD(roll) + k * 2 * math.pi / n)) for k in range(n)]


def prism_between(name, p0, p1, r0, r1, n=8, roll=22.5, bevel=0.007, squash=1.0, ref=(0, -1, 0), segs=1):
    """vieleckiger Ring/Block zwischen zwei Punkten (Armschiene, Band um ein Glied)"""
    ax = Vector(p1) - Vector(p0)
    return hull(name, ring_pts(p0, ax, r0, n, roll, squash, ref) + ring_pts(p1, ax, r1, n, roll, squash, ref), bevel, segs)


def crescent_xz(name, c, R, r, off, thick, y=0.0, n=14, bevel=0.004, segs=1):
    """Mondsichel von vorn gesehen: Kreis R um c ohne den Kreis r um c + off; Vorderseite bei y, Stärke nach hinten"""
    cx, cz = c; d = math.hypot(off[0], off[1]); ux, uz = off[0] / d, off[1] / d
    a = (R * R - r * r + d * d) / (2 * d); h = math.sqrt(max(R * R - a * a, 1e-9))
    mx, mz = cx + ux * a, cz + uz * a
    t1, t2 = (mx - uz * h, mz + ux * h), (mx + uz * h, mz - ux * h)
    away = math.atan2(-uz, -ux)

    def arc(center, rad):
        a1 = math.atan2(t1[1] - center[1], t1[0] - center[0]); a2 = math.atan2(t2[1] - center[1], t2[0] - center[0])
        best = None
        for k in (-1, 0, 1):
            b = a2 + 2 * math.pi * k
            if abs(b - a1) >= 2 * math.pi:
                continue
            mid = (a1 + b) / 2
            sc = math.cos(mid - away)
            if best is None or sc > best[0]:
                best = (sc, b)
        return [(center[0] + rad * math.cos(a1 + (best[1] - a1) * i / n), center[1] + rad * math.sin(a1 + (best[1] - a1) * i / n)) for i in range(n + 1)]
    outer = arc((cx, cz), R); inner = arc((cx + off[0], cz + off[1]), r)
    verts = [(x, y, z) for x, z in outer] + [(x, y, z) for x, z in inner[1:-1]]
    idx_in = lambda i: 0 if i == 0 else (n if i == n else n + i)
    faces = []
    for i in range(n):
        f = [i, i + 1, idx_in(i + 1), idx_in(i)]
        f = [v for k, v in enumerate(f) if v not in f[:k]]
        if len(f) >= 3:
            faces.append(f)
    return from_faces(name, verts, faces, thick=thick, bevel=bevel, segs=segs, out=(0, -1, 0))


COUNT = [0]

def fix(stone, plain, name, arm, bone, seed=3, ao_dist=0.12):
    """Teile eines Knochens verbinden, bemalen und anhängen"""
    g = join_parts(stone, name)
    bake_tones(g, light_top=0.08, seed=seed, ao_dist=ao_dist)
    g = join_final(g, plain, name)
    flat_normals(g)
    g.data.calc_loop_triangles()
    COUNT[0] += len(g.data.loop_triangles)
    return attach(g, arm, bone)


def engrave(name, target, pts, w, mat, n=5, rise=0.003):
    """feine Linie auf einer Fläche (Steinfuge, Detail): Punkte (x, z) in der Ansicht von vorn; die Linie folgt der
    Oberfläche von target und steht nur um rise hervor – wirkt als sanfte Kante, nicht als Balken"""
    P = [Vector(q) for q in pts]
    path = [a.lerp(b, i / n) for a, b in zip(P[:-1], P[1:]) for i in range(n)] + [P[-1]]
    pos = []
    for q in path:
        hit, nrm = surface(target, (q.x, -3.0, q.y), (0, 1, 0))
        if hit is not None:
            pos.append(Vector((q.x, hit.y, q.y)))
    parts = []
    for i in range(len(pos) - 1):
        a, b = pos[i], pos[i + 1]
        t = Vector((b.x - a.x, 0.0, b.z - a.z)).normalized(); sv = Vector((-t.z, 0.0, t.x)) * w
        parts.append(hull("%s_%d" % (name, i), [q + sv * k + Vector((0, dy, 0)) for q in (a - t * w * 0.5, b + t * w * 0.5) for k in (-1, 1) for dy in (-rise, 0.012)], bevel=0.0))
    if not parts:
        return None
    return give(join_parts(parts, name) if len(parts) > 1 else parts[0], mat)


def glow_eye(name, c, w, h, y, s_, slant, M, depth=0.02):
    """schmales, schräg gestelltes Leuchtauge (innen tief, außen hoch) in dunkler Höhle; c = (x, z) Mitte"""
    x, z = c
    pts = [(x - s_ * w / 2, z - slant - h * 0.25), (x - s_ * w * 0.1, z - slant * 0.6 - h / 2), (x + s_ * w / 2, z + slant - h * 0.15),
           (x + s_ * w * 0.42, z + slant + h / 2), (x - s_ * w * 0.3, z - slant * 0.4 + h * 0.42)]
    eye = give(slab_xz(name, pts, y - depth, y + 0.02, bevel=0.003), M["glow"])
    grow = [(x + (px - x) * 1.45, z + (pz - z) * 1.6) for px, pz in pts]
    sock = give(slab_xz(name + "_Hoehle", grow, y - depth * 0.45, y + 0.03, bevel=0.003), M["socket"])
    return eye, sock


# ---------------------------------------------------------------- Steinritter

@variante("mond_ritter", "brecher")
def steinritter(arm, body):
    """Steinritter: Körper aus Mondstein-Blöcken; kantiger Steinkopf mit Silberhelm (hoher Kamm, zwei Seitenflügel),
    violette Brauen über mint leuchtenden Augen; breite Schulterplatten (Silberrahmen, Steinfüllung, mintgrüner Block),
    sechseckiger Brustschild mit Mondsichel, Silbergürtel mit violettem Schildstein, breite Armschienen in Silber und
    Violett, Steinfäuste, Knieplatten und silberne Fußkappen."""
    M = ritter_tones()
    stone_skin(body, (0.34, 0.50, 0.54), 271)
    cut_head(body)
    cut_hands(body)
    # (Kommentar 02.12.2026: die Arme standen beim Laufen nach außen – Unterarme in allen Bewegungen nach vorn und
    # zur Körpermitte beugen, die Fäuste kommen vor den Körper)
    fix_elbows(arm, extra=22.0, lo=38.0, hi=88.0, inward=38.0)
    B = lambda n, t=0.0: bone_pt(arm, "mixamorig:" + n, t)

    # --- Kopf: Steinblock mit Schnauze und Wangenplatten, Augen in dunklen Höhlen, Brauen, Helm
    st, pl = [], []
    yf = -0.235
    st.append(give(hull("Schaedel", [(s_ * x, y, z) for s_ in (-1, 1) for x, y, z in (
        (0.13, yf + 0.02, 1.215), (0.205, yf + 0.03, 1.30), (0.215, yf + 0.02, 1.44), (0.18, yf + 0.04, 1.56), (0.12, -0.12, 1.645),
        (0.20, 0.20, 1.26), (0.215, 0.22, 1.46), (0.15, 0.18, 1.60), (0.14, 0.0, 1.20))], bevel=0.012), M["stone_d"]))
    st.append(give(block_xz("Schnauze", [(-0.07, 1.385), (0.07, 1.385), (0.098, 1.31), (0.085, 1.222), (-0.085, 1.222), (-0.098, 1.31)], yf - 0.035, yf + 0.06, taper=0.1), M["stone_d"]))
    pl.append(give(slab_xz("Mund", [(-0.062, 1.292), (0.0, 1.306), (0.062, 1.292), (0.058, 1.283), (0.0, 1.297), (-0.058, 1.283)], yf - 0.04, yf, bevel=0.0), M["mouth"]))
    for s_ in (-1, 1):
        st.append(give(block_xz("Wange%d" % s_, [(s_ * 0.108, 1.37), (s_ * 0.205, 1.385), (s_ * 0.2, 1.3), (s_ * 0.14, 1.232), (s_ * 0.1, 1.24)], yf - 0.012, yf + 0.06, taper=0.1), M["stone"]))
        # (Kommentar 02.12.2026: böser Blick wie in der Vorlage – dicke Brauen, steil zur Nase hin abfallend, sie
        # schneiden die Augen oben an; die Augen sitzen tief und nah an der Nase in dunklen Höhlen)
        eye, sock = glow_eye("Auge%d" % s_, (s_ * 0.094, 1.408), 0.074, 0.05, yf + 0.012, s_, 0.013, M)
        pl.append(eye); st.append(sock)
        st.append(give(slab_xz("Braue%d" % s_, [(s_ * 0.018, 1.39), (s_ * 0.028, 1.456), (s_ * 0.205, 1.568), (s_ * 0.226, 1.5)], yf - 0.075, yf + 0.03, bevel=0.01), M["violet"]))
        # Seitenflügel des Helms: von der Schläfe nach oben außen
        st.append(give(block_xz("Helmfluegel%d" % s_, [(s_ * 0.285, 1.605), (s_ * 0.205, 1.64), (s_ * 0.118, 1.535), (s_ * 0.075, 1.455), (s_ * 0.2, 1.47), (s_ * 0.27, 1.53)],
                                yf - 0.04, yf + 0.2, taper=0.16, bevel=0.009), M["silver"]))
    crest = ridge_plate("Helmkamm", [(0, 0, 1.775), (-0.112, 0, 1.685), (-0.092, 0, 1.53), (0, 0, 1.415), (0.092, 0, 1.53), (0.112, 0, 1.685)], (0, 3), 0.05, 0.09, bevel=0.009)
    place(crest, loc=(0, yf - 0.03, 0), rot=(-9, 0, 0), pivot=(0, 0, 1.415))
    st.append(give(crest, M["silver"]))
    fix(st, pl, "Ritterkopf", arm, "mixamorig:Head", seed=5)

    # --- Schulterplatten (am Schlüsselbein, schwingen nicht mit dem Arm): Steinkern, mintgrüner Block außen oben,
    #     Silberbügel innen über die Schulter und Silberleiste außen unten
    for s_, side in ((1, "Left"), (-1, "Right")):
        st, pl = [], []
        X = lambda pts: [(s_ * x, z) for x, z in pts]
        st.append(give(block_xz("Schulterkern" + side, X([(0.36, 1.46), (0.6, 1.44), (0.76, 1.27), (0.74, 1.13), (0.45, 1.12), (0.34, 1.2)]), -0.24, 0.24, taper=0.3, bevel=0.012), M["stone_l"]))
        st.append(give(block_xz("Schultermint" + side, X([(0.555, 1.455), (0.675, 1.40), (0.785, 1.245), (0.765, 1.2), (0.6, 1.27), (0.52, 1.39)]), -0.15, 0.15, taper=0.4, bevel=0.01), M["mint"]))
        st.append(give(block_xz("Schulterbuegel" + side, X([(0.315, 1.49), (0.40, 1.50), (0.44, 1.47), (0.455, 1.16), (0.33, 1.11), (0.305, 1.2)]), -0.27, 0.27, taper=0.14, bevel=0.012), M["silver"]))
        st.append(give(block_xz("Schulterleiste" + side, X([(0.44, 1.215), (0.5, 1.2), (0.79, 1.2), (0.82, 1.11), (0.56, 1.06), (0.43, 1.13)]), -0.265, 0.265, taper=0.14, bevel=0.012), M["silver"]))
        fix(st, pl, "Schulterplatte" + side, arm, "mixamorig:%sShoulder" % side, seed=7)

    # --- Brustschild: sechseckige Silberplatte mit mint leuchtender Mondsichel
    p, n = front_pt(body, 0.0, 1.02)
    yb = (p.y if p is not None else -0.3) - 0.012
    st, pl = [], []
    hexa = [(-0.125, 1.185), (0.125, 1.185), (0.232, 1.02), (0.125, 0.86), (-0.125, 0.86), (-0.232, 1.02)]
    st.append(give(block_xz("Brustschild", hexa, yb - 0.05, yb + 0.07, taper=0.1, bevel=0.01), M["silver"]))
    pl.append(give(crescent_xz("Brustmond", (-0.012, 1.02), 0.092, 0.07, (0.042, 0.022), 0.03, y=yb - 0.066), M["glow"]))
    fix(st, pl, "Brustschild", arm, "mixamorig:Spine2", seed=9)

    # --- Gürtel mit Schildstein
    st, pl = [], []
    st.append(give(arc_slab("Guertel", [(-180, 0.80), (180, 0.80)], [(-180, 0.725), (180, 0.725)], [(-180, 0.30), (-90, 0.315), (0, 0.325), (90, 0.315), (180, 0.30)], 0.06,
                            center=(0.0, 0.0), ey=0.95, step=30, bevel=0.007, segs=1), M["silver_d"]))
    p, n = front_pt(body, 0.0, 0.72)
    yg = (p.y if p is not None else -0.28) - 0.03
    st.append(give(block_xz("Schildfassung", [(-0.125, 0.835), (0.125, 0.835), (0.162, 0.735), (0.1, 0.59), (0.0, 0.525), (-0.1, 0.59), (-0.162, 0.735)], yg - 0.045, yg + 0.08, taper=0.1, bevel=0.009), M["silver"]))
    pl.append(give(pyramid_gem("Schildstein", [(0, yg - 0.05, 0.808), (-0.098, yg - 0.05, 0.73), (-0.062, yg - 0.05, 0.615), (0, yg - 0.05, 0.565), (0.062, yg - 0.05, 0.615), (0.098, yg - 0.05, 0.73)],
                               (0, yg - 0.085, 0.705), 0.03), M["gem"]))
    fix(st, pl, "Guertel", arm, "mixamorig:Hips", seed=11)

    # --- Oberarmblöcke, Armschienen (breit am Handgelenk), Fäuste
    for s_, side in ((1, "Left"), (-1, "Right")):
        ua, ub = B(side + "Arm"), B(side + "Arm", 1.0)
        fix([give(prism_between("Oberarm" + side, ua.lerp(ub, 0.3), ua.lerp(ub, 0.92), 0.132, 0.122, n=6, roll=0, bevel=0.012), M["stone"])], [],
            "Oberarmblock" + side, arm, "mixamorig:%sArm" % side, seed=12)
        a, b = B(side + "ForeArm"), B(side + "ForeArm", 1.0)
        ax = (b - a).normalized()
        st, pl = [], []
        st.append(give(prism_between("Schiene_oben" + side, a + ax * 0.04, a + ax * 0.15, 0.17, 0.192, bevel=0.011), M["silver"]))
        st.append(give(prism_between("Schiene_mitte" + side, a + ax * 0.145, a + ax * 0.225, 0.168, 0.168, bevel=0.008), M["violet"]))
        st.append(give(prism_between("Schiene_unten" + side, a + ax * 0.22, a + ax * 0.315, 0.208, 0.19, bevel=0.011), M["silver"]))
        fix(st, pl, "Armschiene" + side, arm, "mixamorig:%sForeArm" % side, seed=13)
        h = B(side + "Hand")
        side_v, fwd, inner_sign = fist_frame(ax, s_)                              # Daumen vorn, Handfläche zum Körper
        # (Kommentar 02.12.2026: dieselbe Handform, aber steinig wie beim Mondgeist – kantige Faust aus Steinblöcken)
        fix(stone_fist_parts("Faust" + side, h + ax * 0.02, ax, side_v, fwd, inner_sign, 0.158, M["stone"], M["stone_l"]), [],
            "Faust" + side, arm, "mixamorig:%sHand" % side, seed=15)

    # --- Beine: Oberschenkel- und Schienbeinblöcke
    for s_, side in ((1, "Left"), (-1, "Right")):
        ta, tb = B(side + "UpLeg"), B(side + "UpLeg", 1.0)
        fix([give(prism_between("Oberschenkel" + side, ta.lerp(tb, 0.1), ta.lerp(tb, 1.0), 0.135, 0.145, n=6, roll=0, bevel=0.012), M["stone"])], [],
            "Oberschenkelblock" + side, arm, "mixamorig:%sUpLeg" % side, seed=16)
        la, lb = B(side + "Leg"), B(side + "Leg", 1.0)
        fix([give(prism_between("Schienbein" + side, la.lerp(lb, 0.3), la.lerp(lb, 0.98), 0.125, 0.155, n=6, roll=0, bevel=0.012), M["stone"])], [],
            "Schienbeinblock" + side, arm, "mixamorig:%sLeg" % side, seed=18)

    # --- Knieplatten und Fußkappen
    for s_, side in ((1, "Left"), (-1, "Right")):
        k = B(side + "Leg")
        p, n = surface(body, (k.x, -1.5, k.z - 0.02), (0, 1, 0))
        yk = (p.y if p is not None else -0.1)
        st = [give(block_xz("Knie" + side, [(k.x - 0.1, k.z + 0.1), (k.x + 0.1, k.z + 0.1), (k.x + 0.125, k.z - 0.02), (k.x, k.z - 0.15), (k.x - 0.125, k.z - 0.02)],
                            yk - 0.045, yk + 0.06, taper=0.15, bevel=0.009), M["stone_l"])]
        fix(st, [], "Knieplatte" + side, arm, "mixamorig:%sLeg" % side, seed=17)
        f = B(side + "Foot", 1.0)
        # (Kommentar 02.12.2026: der Fuß ist aus dem Stein des Körpers, nur die Zehenspitzen sind aus Silber)
        st = [soft_foot("Fuss" + side, f.x, M["stone"])]
        for i in range(3):
            x0 = f.x + (i - 1) * 0.118
            # kantige Kappe mit Grat, vorn schmal und flach (wie die Zehenplatten der Vorlage)
            st.append(give(hull("Zehenkappe%s%d" % (side, i), [(x0 - 0.056, -0.2, 0.0), (x0 + 0.056, -0.2, 0.0), (x0 - 0.05, -0.2, 0.125), (x0 + 0.05, -0.2, 0.125), (x0, -0.21, 0.158),
                                                              (x0 - 0.046, -0.425, 0.0), (x0 + 0.046, -0.425, 0.0), (x0 - 0.034, -0.42, 0.05), (x0 + 0.034, -0.42, 0.05), (x0, -0.415, 0.072)],
                                bevel=0.005, segs=1), M["silver_d"]))
        fix(st, [], "Fusskappe" + side, arm, "mixamorig:%sFoot" % side, seed=19)
    body.data.calc_loop_triangles()
    print("STEINRITTER", COUNT[0] + len(body.data.loop_triangles), "Dreiecke, davon Grundkörper", len(body.data.loop_triangles))


# ---------------------------------------------------------------- Mondgeist

def cut_legs(body):
    """Beine des Grundkörpers entfernen (der Mondgeist schwebt auf seinem Schildleib); Reste folgen der Hüfte"""
    gn = {g.index: g.name for g in body.vertex_groups}
    is_leg = lambda n: any(k in n for k in ("UpLeg", "Leg", "Foot", "Toe")) or n in ("Bone_005", "Bone_011")
    hips = body.vertex_groups["mixamorig:Hips"]
    kill = []
    for v in body.data.vertices:
        lw = sum(g.weight for g in v.groups if is_leg(gn[g.group]))
        if lw > 0.5:
            kill.append(v.index)
        elif lw > 0:
            hw = sum(g.weight for g in v.groups if gn[g.group] == "mixamorig:Hips")
            hips.add([v.index], hw + lw, 'REPLACE')
            for g in list(v.groups):
                if is_leg(gn[g.group]):
                    body.vertex_groups[g.group].remove([v.index])
    bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in kill], context='VERTS')
    bm.to_mesh(body.data); bm.free(); body.data.update()


def taper_below(body, z_top, z_bot, s_bot, yc):
    """Rumpf unterhalb von z_top zur Achse (x = 0, y = yc) hin verjüngen: bei z_bot auf s_bot der Breite"""
    mw = body.matrix_world; inv = mw.inverted()
    for v in body.data.vertices:
        p = mw @ v.co
        if p.z < z_top:
            t = min(1.0, (z_top - p.z) / (z_top - z_bot))
            f = 1.0 + (s_bot - 1.0) * t
            p.x *= f; p.y = yc + (p.y - yc) * f
            v.co = inv @ p
    body.data.update()


def front_y(body, zs, x=0.0, default=-0.4):
    """vorderste Stelle des Körpers auf den Höhen zs (für flache Platten, die nirgends einsinken sollen)"""
    ys = []
    for z in zs:
        p, n = surface(body, (x, -2.0, z), (0, 1, 0))
        if p is not None:
            ys.append(p.y)
    return min(ys) if ys else default


@variante("mond_geist", "koloss")
def mondgeist(arm, body):
    """Mondgeist: schwebender Wächter aus Mondstein. Riesige mintgrüne Mondsichel fest im Hinterkopf, hellgraues
    Steingesicht mit spitzen Ohren, violetten Brauen, mint leuchtenden Augen und Amethyst auf der Stirn; große
    Schulterplatten (violett, Silberrand) mit mintgrünem Dorn; Silberschild auf der Brust mit Amethyst; der Leib läuft
    statt der Beine als langer Steinschild spitz nach unten (zwei leuchtende Mondsicheln, silberne Spitzenplatte);
    Silber-/Violett-Armschienen und Steinfäuste."""
    M = ritter_tones()
    reshape_arms(arm, body)
    fix_elbows(arm)
    cut_hands(body)
    cut_legs(body)
    cut_head(body)
    YC = 0.05
    taper_below(body, 0.98, 0.45, 0.5, YC)
    stone_skin(body, (0.33, 0.48, 0.52), 281, freq=3.6, line=(0.25, 0.38, 0.43))
    B = lambda n, t=0.0: bone_pt(arm, "mixamorig:" + n, t)

    # --- Kopf
    st, pl = [], []
    yf = -0.3
    ME = dict(M)
    ME["glow"] = look("Augenlicht", (0.72, 1.0, 0.86), rough=0.25, emit=(0.45, 1.0, 0.72), strength=2.6)
    ME["core"] = look("Augenkern", (0.95, 1.0, 0.97), rough=0.2, emit=(0.9, 1.0, 0.95), strength=3.2)
    # (Kommentar 02.12.2026: die Elemente sollen sanfter ineinander übergehen – Schädel, Nase, Kinn und Wangen sind zu
    # einer weich geformten Fläche verschmolzen)
    face_parts = [hull("Schaedel", [(s_ * x, y, z) for s_ in (-1, 1) for x, y, z in (
        (0.07, yf + 0.01, 1.215), (0.155, yf + 0.03, 1.31), (0.205, yf + 0.02, 1.48), (0.2, yf + 0.03, 1.63), (0.16, -0.08, 1.72),
        (0.2, 0.26, 1.28), (0.21, 0.28, 1.6), (0.15, 0.22, 1.72), (0.12, 0.05, 1.18))], bevel=0.014),
        block_xz("Nase", [(-0.03, 1.535), (0.03, 1.535), (0.05, 1.42), (0.035, 1.395), (-0.035, 1.395), (-0.05, 1.42)], yf - 0.05, yf + 0.05, taper=0.2, bevel=0.008),
        block_xz("Kinn", [(-0.1, 1.325), (0.1, 1.325), (0.112, 1.28), (0.072, 1.212), (-0.072, 1.212), (-0.112, 1.28)], yf - 0.03, yf + 0.06, taper=0.12, bevel=0.009)]
    for s_ in (-1, 1):
        face_parts.append(block_xz("Wange%d" % s_, [(s_ * 0.118, 1.47), (s_ * 0.208, 1.475), (s_ * 0.196, 1.345), (s_ * 0.14, 1.27), (s_ * 0.108, 1.345)], yf - 0.006, yf + 0.07, taper=0.1, bevel=0.008))
    face = soft_merge("Gesicht", face_parts, M["face"], voxel=0.012, smooth=5, tris=2200)
    st.append(face)
    # (Kommentar 02.12.2026: überall ein paar sanfte Steinlinien als Detail – feine Fugen, die der Fläche folgen)
    lines = lambda nm, target, sets, mat, w=0.0035: [o for o in (engrave("%s%d" % (nm, i), target, q, w, mat) for i, q in enumerate(sets)) if o is not None]
    sym = lambda sets: [q for l_ in sets for q in (l_, [(-x, z) for x, z in l_])]
    st += lines("Gesichtslinie", face, sym([[(0.105, 1.445), (0.15, 1.432), (0.192, 1.438)], [(0.118, 1.36), (0.15, 1.335), (0.165, 1.3)]]), M["face_d"])
    # (Kommentar 02.12.2026: der Mund ist geschlossen wie in der Vorlage – keine gezeichnete Linie, sondern eine Kante:
    # der Kieferblock steht vor, seine Oberkante zieht zu den Seiten nach unten)
    st.append(give(block_xz("Kiefer", [(-0.046, 1.35), (0.046, 1.35), (0.092, 1.318), (0.074, 1.222), (-0.074, 1.222), (-0.092, 1.318)], yf - 0.052, yf + 0.03, taper=0.06, bevel=0.004), M["face"]))
    st.append(give(hull("Hinterkopf", [(s_ * x, y, z) for s_ in (-1, 1) for x, y, z in (
        (0.213, -0.06, 1.27), (0.218, -0.06, 1.64), (0.15, -0.12, 1.735), (0.215, 0.3, 1.25), (0.222, 0.32, 1.61), (0.15, 0.26, 1.735))], bevel=0.016), M["stone"]))
    st.append(give(block_xz("Stirnband_Mitte", [(-0.2, 1.648), (0.0, 1.612), (0.2, 1.648), (0.2, 1.718), (0.0, 1.735), (-0.2, 1.718)], yf - 0.03, yf + 0.14, taper=0.08, bevel=0.01), M["silver_d"]))
    for s_ in (-1, 1):
        eye, sock = glow_eye("Auge%d" % s_, (s_ * 0.098, 1.5), 0.094, 0.044, yf + 0.012, s_, 0.008, ME)       # (Kommentar 02.12.2026: Lichteffekt der Augen kräftiger)
        pl.append(give(slab_xz("Augenkern%d" % s_, [(s_ * 0.07, 1.494), (s_ * 0.1, 1.512), (s_ * 0.128, 1.508), (s_ * 0.1, 1.49)], yf - 0.012, yf + 0.01, bevel=0.0), ME["core"]))
        pl.append(eye); st.append(sock)
        st.append(give(slab_xz("Braue%d" % s_, [(s_ * 0.022, 1.515), (s_ * 0.03, 1.562), (s_ * 0.212, 1.64), (s_ * 0.22, 1.578)], yf - 0.06, yf + 0.03, bevel=0.009), M["violet"]))
        st.append(give(block_xz("Stirnband%d" % s_, [(s_ * 0.2, 1.648), (s_ * 0.275, 1.628), (s_ * 0.29, 1.7), (s_ * 0.2, 1.718)], yf - 0.02, yf + 0.16, taper=0.1, bevel=0.01), M["silver_d"]))
        # (Kommentar 02.12.2026: Ohren spitzer und kantiger, „steiniger“ – längere Klinge mit scharfem Grat, Kanten kaum gebrochen)
        st.append(give(hull("Ohr%d" % s_, [(s_ * 0.6, -0.07, 1.83), (s_ * 0.3, -0.13, 1.72), (s_ * 0.245, -0.15, 1.46), (s_ * 0.39, -0.11, 1.5),
                                          (s_ * 0.33, -0.23, 1.6), (s_ * 0.3, 0.0, 1.6), (s_ * 0.19, -0.1, 1.56)], bevel=0.003, segs=1), M["face"]))
    pl.append(give(pyramid_gem("Stirnstein", [(0, yf - 0.035, 1.785), (-0.105, yf - 0.035, 1.71), (-0.066, yf - 0.035, 1.612), (0, yf - 0.035, 1.562), (0.066, yf - 0.035, 1.612), (0.105, yf - 0.035, 1.71)],
                               (0, yf - 0.095, 1.675), 0.06), M["gem"]))
    # (Kommentar 02.12.2026: „der Mond sitzt nicht sauber“ – mittig über der Stirn, der dicke Teil sitzt tief im
    # Oberkopf, die Sichel steht frei und ganz sichtbar über dem Kopf)
    moon = crescent_xz("Mondsichel", (0.0, 2.085), 0.437, 0.355, (0.1155, 0.1155), 0.15, y=0.03, n=32, bevel=0.03, segs=2)
    st.append(give(moon, M["mint"]))
    # (Kommentar 02.12.2026: der Kopf sitzt etwas höher auf einem kurzen Hals – Abstand zwischen Brustrüstung und Kopf)
    for o in st + pl:
        place(o, loc=(0, 0, 0.055))
    st.append(give(hull("Hals", [(sx * 0.115, y, z) for sx in (-1, 1) for y in (-0.2, 0.22) for z in (1.1, 1.3)] + [(0, -0.24, 1.12), (0, -0.24, 1.3)], bevel=0.012), M["stone_d"]))
    fix(st, pl, "Geistkopf", arm, "mixamorig:Head", seed=5, ao_dist=0.2)

    # --- Schulterplatten: violette Platte, Silberrand unten, innen die Silberklaue zur Brust, außen der mintgrüne Dorn
    for s_, side in ((1, "Left"), (-1, "Right")):
        st = []
        X = lambda pts: [(s_ * x, z) for x, z in pts]
        # (Kommentar 02.12.2026: nicht drei Blöcke nebeneinander – geschichtet wie in der Vorlage: unten die Silberplatte,
        # die bis an den Brustschild reicht, darüber die violette Platte, darauf das mintgrüne Horn, das nach außen
        # schwingt und in einer Spitze nach oben ausläuft)
        # (Kommentar 02.12.2026, zweiter: die Silberplatten zwischen Schulter und Brust an die geschichtete Form anpassen –
        # statt eines Fünfecks ein Silberband, das der Unterkante der violetten Platte folgt und als Rand vorsteht, innen
        # eine Klaue, die zum Brustschild greift)
        sil = give(block_xz("Schulter_Silber" + side, X([(0.3, 1.24), (0.5, 1.21), (0.72, 1.215), (0.8, 1.16), (0.7, 1.085), (0.46, 1.075), (0.28, 1.11)]), -0.35, 0.35, taper=0.22, bevel=0.014, segs=2), M["silver"])
        st.append(sil)
        st += lines("Schulterlinie" + side, sil, [X([(0.4, 1.14), (0.55, 1.125), (0.68, 1.135)])], M["silver_d"])
        st.append(give(block_xz("Schulter_Klaue" + side, X([(0.135, 1.1), (0.185, 1.275), (0.3, 1.31), (0.35, 1.2), (0.3, 1.07), (0.2, 1.035)]), -0.37, -0.05, taper=0.3, bevel=0.012, segs=2), M["silver"]))
        st.append(give(block_xz("Schulter_Violett" + side, X([(0.26, 1.285), (0.43, 1.385), (0.64, 1.345), (0.735, 1.225), (0.62, 1.165), (0.36, 1.2)]), -0.3, 0.31, taper=0.32, bevel=0.022, segs=2), M["violet"]))
        # breite Klinge: sitzt mit breitem Fuß auf dem äußeren Drittel der Schulter und läuft kurz und kräftig in die Spitze
        horn = [Vector((s_ * x, 0.0, z)) for x, z in ((0.44, 1.3), (0.56, 1.345), (0.67, 1.375), (0.765, 1.43), (0.83, 1.51), (0.86, 1.6))]
        hr = [(0.11, 0.2), (0.115, 0.21), (0.105, 0.18), (0.08, 0.13), (0.045, 0.07), (0.0, 0.0)]
        hp = catmull(horn, 3); hq = catmull([Vector((a_, b_, 0)) for a_, b_ in hr], 3)
        st.append(give(limb("Schulterhorn" + side, [tuple(q) for q in hp], [(max(q.x, 0.0), max(q.y, 0.0)) for q in hq], segs=6, roll=0, bevel=0.0), M["mint"]))
        fix(st, [], "Schulterplatte" + side, arm, "mixamorig:%sShoulder" % side, seed=7, ao_dist=0.2)

    # --- Brust: Silberschild (breit oben, als Keil nach unten) mit Amethyst
    yb = front_y(body, (1.2, 1.1, 1.0, 0.9, 0.8, 0.7)) - 0.015
    st, pl = [], []
    shield = ridge_plate("Brustschild", [(0, yb, 1.235), (-0.135, yb, 1.14), (-0.245, yb, 1.045), (-0.115, yb, 0.93), (0, yb, 0.56), (0.115, yb, 0.93), (0.245, yb, 1.045), (0.135, yb, 1.14)],
                         (0, 4), 0.045, 0.07, bevel=0.011)
    st.append(give(shield, M["silver"]))
    st += lines("Schildlinie", shield, sym([[(0.055, 1.085), (0.1, 1.11), (0.14, 1.1)], [(0.06, 0.93), (0.1, 0.945)], [(0.03, 0.78), (0.06, 0.74)]]), M["silver_d"])
    pl.append(give(pyramid_gem("Bruststein", [(0, yb - 0.05, 1.125), (-0.085, yb - 0.03, 0.995), (0, yb - 0.05, 0.825), (0.085, yb - 0.03, 0.995)], (0, yb - 0.1, 0.99), 0.05), M["gem"]))
    fix(st, pl, "Brustschild", arm, "mixamorig:Spine", seed=9, ao_dist=0.2)       # unterer Rücken: bleibt in der Bewegung über dem Schildleib

    # --- Schildleib statt der Beine: Steinkeil bis zur Spitze am Boden, vorn zwei Mondsicheln und die Silberplatte
    yl = front_y(body, (0.8, 0.7, 0.6, 0.5)) - 0.005
    ybk = 0.44
    ring = lambda z, hw: [(-hw, YC, z), (hw, YC, z), (-hw * 0.6, yl + (YC - yl) * (1 - z / 0.86), z), (hw * 0.6, yl + (YC - yl) * (1 - z / 0.86), z),
                          (-hw * 0.6, ybk + (YC - ybk) * (1 - z / 0.86), z), (hw * 0.6, ybk + (YC - ybk) * (1 - z / 0.86), z)]
    st, pl = [], []
    leib = give(hull("Schildleib", ring(0.86, 0.41) + ring(0.80, 0.42) + [(0, YC, 0.0)], bevel=0.016), M["stone"])
    st.append(leib)
    st += lines("Leiblinie", leib, sym([[(0.33, 0.8), (0.3, 0.7), (0.32, 0.62)], [(0.2, 0.47), (0.17, 0.38), (0.19, 0.3)]]) + [[(-0.05, 0.16), (0.0, 0.11), (0.04, 0.15)]], M["stone_d"], w=0.004)
    lean = math.degrees(math.atan2(YC - yl, 0.86))
    kk = 1.0 / math.cos(RAD(lean))
    plate = ridge_plate("Schildplatte", [(0, 0, 0.74 * kk), (-0.2, 0, 0.6 * kk), (-0.095, 0, 0.39 * kk), (0, 0, 0.2 * kk), (0.095, 0, 0.39 * kk), (0.2, 0, 0.6 * kk)], (0, 3), 0.04, 0.05, bevel=0.01)
    place(plate, loc=(0, YC - 0.012, 0), rot=(lean, 0, 0), pivot=(0, 0, 0))
    st.append(give(plate, M["silver"]))
    for s_ in (-1, 1):
        cm = crescent_xz("Schildmond%d" % s_, (s_ * 0.262, 0.72 * kk), 0.104, 0.086, (-s_ * 0.056, 0.0), 0.03, y=0.0, n=16)      # weiter außen: flankiert die verbundene Rüstung
        place(cm, loc=(0, YC - 0.014, 0), rot=(lean, 0, 0), pivot=(0, 0, 0))
        pl.append(give(cm, M["glow"]))
    fix(st, pl, "Schildleib", arm, "mixamorig:Hips", seed=11, ao_dist=0.25)

    # --- Arme: Oberarmblock, Silberschiene, violettes Band am Handgelenk, Steinfaust (starr am Unterarm)
    for s_, side in ((1, "Left"), (-1, "Right")):
        ua, ub = B(side + "Arm"), B(side + "Arm", 1.0)
        fix([give(prism_between("Oberarm" + side, ua.lerp(ub, 0.25), ua.lerp(ub, 0.95), 0.185, 0.165, n=6, roll=0, bevel=0.014), M["stone"])], [],
            "Oberarmblock" + side, arm, "mixamorig:%sArm" % side, seed=12)
        a, b = B(side + "ForeArm"), B(side + "ForeArm", 1.0)
        ax = (b - a).normalized(); L = (b - a).length
        st = []
        # (Kommentar 02.12.2026: nicht nur ein Silberring – geschichtet wie in der Vorlage: violettes Band am
        # Handgelenk, darunter eine Silberlage, darüber eine Silberplatte, die spitz zum Ellbogen zeigt)
        st.append(give(prism_between("Schiene" + side, a + ax * (L * 0.3), a + ax * (L * 0.68), 0.175, 0.195, bevel=0.016), M["silver_d"]))
        st.append(give(prism_between("Handband" + side, a + ax * (L * 0.62), a + ax * (L * 1.0), 0.215, 0.2, bevel=0.018), M["violet"]))
        sv0 = ax.cross(Vector((0, 0, 1))).normalized(); fw0 = sv0.cross(ax).normalized()
        if fw0.z < 0:
            fw0 = -fw0
        pt = lambda t, sx, out_: a + ax * (L * t) + sv0 * sx + fw0 * out_
        st.append(give(hull("Schienenplatte" + side, [pt(0.8, -0.15, 0.2), pt(0.8, 0.15, 0.2), pt(0.42, -0.13, 0.215), pt(0.42, 0.13, 0.215), pt(0.06, 0.0, 0.2),
                                                      pt(0.8, -0.13, 0.1), pt(0.8, 0.13, 0.1), pt(0.3, 0.0, 0.1), pt(0.5, 0.0, 0.245)], bevel=0.014), M["silver"]))
        side_v, fwd, inner_sign = fist_frame(ax, s_, front=(0, 0, 1))             # Unterarm zeigt in Ruhe nach vorn: „vorn“ beim Hängen ist hier oben
        # (Kommentar 02.12.2026: Hände steiniger, nicht menschlich – kantige Faust aus Steinblöcken wie in der Vorlage)
        st += stone_fist_parts("Faust" + side, b - ax * 0.01, ax, side_v, fwd, inner_sign, 0.178, M["stone"], M["stone_l"])
        fix(st, [], "Unterarm" + side, arm, "mixamorig:%sForeArm" % side, seed=13, ao_dist=0.2)
    body.data.calc_loop_triangles()
    print("MONDGEIST", COUNT[0] + len(body.data.loop_triangles), "Dreiecke, davon Grundkörper", len(body.data.loop_triangles))


if __name__ == "__main__":
    run(VAR, OUT)
