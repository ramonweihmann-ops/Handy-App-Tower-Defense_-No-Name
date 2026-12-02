# Planet 15 „Schwarzes Loch“ (Welten 29 und 30), Neubau nach den Kommentaren vom 01.12.2026 zu den Planeten 13–15
# („komplett überarbeiten … die Detailtiefe ist nicht ausreichend“; alle Figuren näher an die Vorlage).
# Vorlage: Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_15_uebersicht.png (Effektfassung; gebaut werden
# die Körper, die Auren bleiben weg). Gemeinsame Formensprache der Welt: dunkler indigoblauer Kern, darauf violette
# Panzerplatten mit hellen Kanten, cyan leuchtende Fugen und Risse, Gold als Akzent; das Gesicht sitzt dunkel unter
# einem V-förmigen Visier, weiße Augen mit cyanfarbener Iris, vor dem Kinn eine Platte wie ein Schnabel.
# Aufruf: blender -b -P tools/monster/schlund.py -- <variante> <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *


def schlund_tones():
    return {
        "plate": tone("Platte", (0.62, 0.43, 0.87), var=0.06, edge=0.26, ao=0.3, shade=(0.32, 0.19, 0.57)),
        "plate2": tone("Platte_dunkel", (0.47, 0.31, 0.75), var=0.06, edge=0.26, ao=0.3, shade=(0.24, 0.14, 0.47)),
        "chin": tone("Kinn", (0.52, 0.34, 0.80), var=0.05, edge=0.3, ao=0.3, shade=(0.26, 0.15, 0.50)),
        "core": tone("Kern", (0.15, 0.10, 0.40), var=0.10, edge=0.22, ao=0.35, shade=(0.06, 0.04, 0.20)),
        "arm": tone("Fluegelarm", (0.22, 0.16, 0.56), var=0.08, edge=0.3, ao=0.3, shade=(0.10, 0.07, 0.32)),
        "gold": tone("Gold", (0.96, 0.66, 0.20), kind="metall", var=0.08, edge=0.22, ao=0.3, shade=(0.62, 0.32, 0.10)),
        "glow": look("Fugenlicht", (0.25, 0.90, 1.0), rough=0.3, emit=(0.05, 0.8, 1.0), strength=2.6),
        "eye": look("Augenweiss", (0.93, 0.95, 1.0), rough=0.3),
        "iris": look("Iris", (0.10, 0.72, 0.92), rough=0.25, emit=(0.05, 0.7, 0.95), strength=1.2),
        "goldglow": look("Goldglut", (1.0, 0.72, 0.22), rough=0.2, metal=0.5, emit=(1.0, 0.55, 0.1), strength=0.55),
        "pupil": look("Pupille", (0.03, 0.03, 0.10), rough=0.15),
        "shine": look("Glanzpunkt", (1, 1, 1), rough=0.2, emit=(1, 1, 1), strength=1.5),
    }


def sphere_plate(name, outline, c, R, thick=0.045, ridge=None, peak=0.02, width=0.07, cuts=2, bevel=0.007, back=False, lift=None):
    """Panzerplatte, die auf einer Kugel liegt. outline: Umriss in der Ansicht von vorn als (x, z) (Modellmaße);
    jeder Punkt wird nach vorn auf die Kugel um c mit Radius R gelegt, die Platte bekommt Wandstärke nach innen.
    ridge: ((x0, z0), (x1, z1)) – entlang dieser Linie steht die Platte als Grat um peak weiter heraus.
    back: dieselbe Platte auf der Rückseite (um die Hochachse gedreht). lift(x, z) -> zusätzlicher Abstand."""
    c = Vector(c)
    bm0 = bmesh.new()
    f = bm0.faces.new([bm0.verts.new((x, 0.0, z)) for x, z in outline])
    f.normal_update()                                  # ohne Flächenrichtung zerlegt Blender eingezogene Umrisse falsch
    bmesh.ops.triangulate(bm0, faces=[f])
    pts = [v.co.copy() for v in bm0.verts]; tris = [[v.index for v in fc.verts] for fc in bm0.faces]
    bm0.free()
    for _ in range(cuts):                              # jedes Dreieck in vier teilen (gemeinsame Kantenmitten, keine Löcher)
        mids = {}; new = []
        def mid(i, j):
            key = (min(i, j), max(i, j))
            if key not in mids:
                pts.append((pts[i] + pts[j]) / 2); mids[key] = len(pts) - 1
            return mids[key]
        for a_, b_, c_ in tris:
            ab_, bc_, ca_ = mid(a_, b_), mid(b_, c_), mid(c_, a_)
            new += [[a_, ab_, ca_], [ab_, b_, bc_], [ca_, bc_, c_], [ab_, bc_, ca_]]
        tris = new
    bm = bmesh.new()
    bv = [bm.verts.new(q) for q in pts]
    for t in tris:
        bm.faces.new([bv[i] for i in t])
    if ridge is not None:
        a = Vector((ridge[0][0], ridge[0][1])); b = Vector((ridge[1][0], ridge[1][1])); ab = b - a
    for v in bm.verts:
        dx, dz = v.co.x - c.x, v.co.z - c.z
        r = R
        if ridge is not None:
            p = Vector((v.co.x, v.co.z)); t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
            d = (p - (a + ab * t)).length
            r += peak * max(0.0, 1.0 - d / width)
        if lift is not None:
            r += lift(v.co.x, v.co.z)
        rr = math.hypot(dx, dz)
        if rr > r * 0.995:
            dx *= r * 0.995 / rr; dz *= r * 0.995 / rr
        y = -math.sqrt(max(r * r - dx * dx - dz * dz, 1e-8))
        v.co = Vector((c.x + dx, c.y + (-y if back else y), c.z + dz))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(fc.normal.dot(fc.calc_center_median() - c) for fc in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; apply_mod(o, md)
    return harden(o, bevel, 1, angle=40)


def ridge_lift(ridge, peak=0.02, width=0.07):
    """Zusatzhöhe entlang einer Gratlinie (dieselbe Formel wie in sphere_plate), z. B. für Risse auf der Platte"""
    a = Vector(ridge[0]); b = Vector(ridge[1]); ab = b - a
    def f(x, z):
        p = Vector((x, z)); t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
        return peak * max(0.0, 1.0 - (p - (a + ab * t)).length / width)
    return f


def crack(name, pts, c, R, w=0.007, mat=None, lift=None):
    """leuchtender Riss: schmales Band entlang einer Linie (x, z von vorn), liegt knapp über der Kugel mit Radius R
    (lift(x, z): Zusatzhöhe, damit der Riss einem Grat folgt)"""
    c = Vector(c)
    def on(x, z, r):
        if lift is not None:
            r += lift(x, z)
        dx, dz = x - c.x, z - c.z
        return Vector((x, c.y - math.sqrt(max(r * r - dx * dx - dz * dz, 1e-8)), z))
    frames = []
    for i, (x, z) in enumerate(pts):
        a = Vector(pts[max(i - 1, 0)]); b = Vector(pts[min(i + 1, len(pts) - 1)])
        t = (b - a).normalized(); n = Vector((-t.y, t.x))
        k = w * (0.35 if i in (0, len(pts) - 1) else 1.0)
        p0 = on(x + n.x * k, z + n.y * k, R); p1 = on(x - n.x * k, z - n.y * k, R)
        q0 = on(x + n.x * k, z + n.y * k, R - 0.012); q1 = on(x - n.x * k, z - n.y * k, R - 0.012)
        frames.append([p0, p1, q1, q0])
    o = sweep(name, frames, bevel=0.0)
    return give(o, mat) if mat else o


def cap_on(name, c, R, center_xz, radius, grow, mat, rings=4, segs=18, ell=(1.0, 1.0)):
    """runde (oder ovale) Scheibe auf der Kugel um c: Auge, Iris, Pupille; grow = Abstand über der Kugel"""
    c = Vector(c)
    bm = bmesh.new()
    def on(x, z):
        dx, dz = x - c.x, z - c.z
        return Vector((x, c.y - math.sqrt(max((R + grow) ** 2 - dx * dx - dz * dz, 1e-8)), z))
    mid = bm.verts.new(on(*center_xz)); prev = None
    for i in range(1, rings + 1):
        r = radius * i / rings
        ring = [bm.verts.new(on(center_xz[0] + r * ell[0] * math.cos(t), center_xz[1] + r * ell[1] * math.sin(t))) for t in [k * 2 * math.pi / segs for k in range(segs)]]
        for k in range(segs):
            j = (k + 1) % segs
            if prev is None:
                bm.faces.new([mid, ring[k], ring[j]])
            else:
                bm.faces.new([prev[k], ring[k], ring[j], prev[j]])
        prev = ring
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median() - c) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return give(o, mat)


def schlund_eyes(c, R, ex, ez, r, M, look_in=0.3):
    """weiße Augen mit cyanfarbener Iris und dunkler Pupille, flach auf dem dunklen Gesicht"""
    parts = []
    for s_ in (-1, 1):
        x = s_ * ex
        parts.append(cap_on("Auge%d" % s_, c, R, (x, ez), r, 0.004, M["eye"], ell=(1.15, 0.82)))
        ix = x - s_ * r * look_in
        parts.append(cap_on("Iris%d" % s_, c, R, (ix, ez - r * 0.05), r * 0.62, 0.007, M["iris"]))
        parts.append(cap_on("Pupille%d" % s_, c, R, (ix, ez - r * 0.05), r * 0.33, 0.010, M["pupil"], rings=2, segs=12))
        parts.append(cap_on("Glanz%d" % s_, c, R, (ix + r * 0.22, ez + r * 0.2), r * 0.13, 0.013, M["shine"], rings=1, segs=8))
    return parts


@variante("schlund_kugel", "schleimling")
def schattenkugel(arm, body):
    """Schattenkugel: dunkler, kantiger Kern; oben ein Helm aus drei Platten mit Mittelgrat, darunter das V-förmige
    Visier über den Augen, goldene Ecken, cyan leuchtende Wangenfugen mit Platten davor, vor dem Kinn der Schnabel;
    leuchtende Risse in den Platten. Hinten Platten wie vorn (rundum gepanzert)."""
    remove_body(body)
    M = schlund_tones()
    K = 0.001
    L = px_map(540, 945, K)                      # Bildpunkte der Vorlage (Ausschnitt 1050 × 1050) -> Modell
    xz = lambda px, py: (L(px, py).x, L(px, py).z)
    mx = lambda pts: [(-x, z) for x, z in reversed(pts)]
    C = Vector((0.0, 0.0, 0.41)); R = 0.40
    stone, plain = [], []

    # --- Kern: kantige dunkle Kugel
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=R - 0.02)
    for v in bm.verts:
        v.co += C
    core = finish("Kern", bm, smooth=False)
    stone.append(give(harden(core, 0.006, 1, angle=10), M["core"]))

    # --- Helm: Mittelplatte mit Grat, zwei Seitenplatten, goldene Ecken; hinten dasselbe
    helm_mid = [xz(545, 122), xz(425, 195), xz(452, 470), xz(548, 592), xz(642, 470), xz(668, 195)]
    helm_side = [xz(668, 195), xz(642, 470), xz(600, 525), xz(800, 392), xz(770, 240)]
    gold = [xz(770, 240), xz(800, 392), xz(868, 335), xz(835, 262)]
    # (Kommentar 02.12.2026: die Blitze sollen nicht aufliegen, sondern in den Rillen sitzen – die Mittelplatte ist
    # entlang der zwei Risse in drei Stücke geteilt, darunter liegt eine leuchtende Lage: das Licht kommt aus den Fugen)
    ck1 = [xz(478, 163), xz(468, 300), xz(486, 372), xz(472, 420), xz(498, 500), xz(506, 539)]
    ck2 = [xz(612, 163), xz(630, 255), xz(610, 330), xz(622, 392), xz(596, 470), xz(590, 538)]
    mid_parts = ([xz(425, 195), xz(452, 470)] + list(reversed(ck1)),
                 [xz(545, 122)] + ck1 + [xz(548, 592)] + list(reversed(ck2)),
                 [xz(668, 195)] + ck2 + [xz(642, 470)])
    mid_ridge = (xz(545, 122), xz(548, 592))
    for back in (False, True):
        sfx = "_hinten" if back else ""
        for nm, pts in (("Helm_R", helm_side), ("Helm_L", mx(helm_side))):
            stone.append(give(sphere_plate(nm + sfx, pts, C, R + 0.012, 0.045, cuts=1, back=back), M["plate2"]))
        for nm, pts in (("Gold_R", gold), ("Gold_L", mx(gold))):
            stone.append(give(sphere_plate(nm + sfx, pts, C, R + 0.03, 0.06, cuts=1, bevel=0.009, back=back), M["gold"]))
        if back:                                           # hinten eine ganze Platte (spart Dreiecke, man sieht sie kaum)
            stone.append(give(sphere_plate("Helm_Mitte" + sfx, helm_mid, C, R + 0.03, 0.05, ridge=mid_ridge, peak=0.022, cuts=1, back=True), M["plate"]))
            continue
        for k, pts in enumerate(mid_parts):
            stone.append(give(sphere_plate("Helm_Mitte%d" % k, shrink(pts, 0.011), C, R + 0.03, 0.05, ridge=mid_ridge, peak=0.022, cuts=1, bevel=0.005), M["plate"]))
        plain.append(give(sphere_plate("Helmlicht", shrink(helm_mid, 0.014), C, R + 0.02, 0.02, cuts=2, bevel=0.0, lift=ridge_lift(mid_ridge, 0.022)), M["glow"]))

    # --- Visier: zwei Brauenplatten, die sich über der Nase zum V treffen und über den Augen vorstehen
    brow = [xz(548, 578), xz(800, 388), xz(858, 428), xz(842, 478), xz(562, 628)]
    for nm, pts in (("Visier_R", brow), ("Visier_L", mx(brow))):
        stone.append(give(sphere_plate(nm, pts, C, R + 0.04, 0.05, cuts=2, bevel=0.008), M["plate"]))

    # --- Augen im dunklen Gesicht, kleiner Mund
    plain += schlund_eyes(C, R - 0.022, 0.108, L(0, 603).z, 0.062, M)
    mouth = [xz(505, 688), xz(525, 676), xz(545, 684), xz(565, 676), xz(585, 688)]
    plain.append(crack("Mund", mouth, C, R - 0.012, w=0.006, mat=M["pupil"]))

    # --- Wangen: cyan leuchtende Fuge, davor eine Platte; Kinnschnabel mit Grat
    slot = [xz(860, 522), xz(895, 560), xz(850, 700), xz(790, 665), xz(800, 570)]
    cheek = [xz(900, 585), xz(950, 598), xz(912, 722), xz(800, 856), xz(738, 806), xz(765, 712), xz(838, 690)]
    for nm, a, b in (("R", slot, cheek), ("L", mx(slot), mx(cheek))):
        plain.append(give(sphere_plate("Wangenlicht_" + nm, a, C, R + 0.004, 0.02, cuts=1, bevel=0.0), M["glow"]))
        stone.append(give(sphere_plate("Wange_" + nm, b, C, R + 0.04, 0.055, cuts=1, bevel=0.008), M["plate2"]))
    chin = [xz(545, 690), xz(455, 705), xz(385, 742), xz(432, 862), xz(545, 945), xz(660, 862), xz(705, 742), xz(640, 705)]
    kk1 = [xz(420, 724), xz(455, 765), xz(470, 812), xz(452, 880)]
    kk2 = [xz(672, 724), xz(630, 760), xz(642, 806), xz(622, 850), xz(602, 903)]
    chin_parts = ([xz(385, 742), xz(432, 862)] + list(reversed(kk1)),
                  [xz(545, 690), xz(455, 705)] + kk1 + [xz(545, 945)] + list(reversed(kk2)) + [xz(640, 705)],
                  [xz(705, 742)] + kk2 + [xz(660, 862)])
    for k, pts in enumerate(chin_parts):
        stone.append(give(sphere_plate("Kinn%d" % k, shrink(pts, 0.011), C, R + 0.03, 0.05, ridge=(xz(545, 690), xz(545, 945)), peak=0.022, cuts=1, bevel=0.005), M["chin"]))
    plain.append(give(sphere_plate("Kinnlicht", shrink(chin, 0.014), C, R + 0.02, 0.02, cuts=2, bevel=0.0, lift=ridge_lift((xz(545, 690), xz(545, 945)), 0.022)), M["glow"]))
    low = [xz(545, 945), xz(432, 862), xz(385, 742), xz(300, 800), xz(400, 905)]
    for back in (False, True):
        for nm, pts in (("Unten_L", low), ("Unten_R", mx(low))):
            stone.append(give(sphere_plate(nm + ("_hinten" if back else ""), pts, C, R + 0.008, 0.04, cuts=1, back=back), M["plate2"]))
    chin_back = [(x, z) for x, z in chin]
    stone.append(give(sphere_plate("Kinn_hinten", chin_back, C, R + 0.02, 0.05, cuts=1, back=True), M["chin"]))

    g = join_parts(stone, "Schattenkugel")
    bake_tones(g, light_top=0.14, seed=31)
    g = join_final(g, plain, "Schattenkugel")
    flat_normals(g)
    skin_to(g, arm, lambda c: {"Top": smooth01((c.z - 0.2) / 0.3), "Body": 1 - smooth01((c.z - 0.2) / 0.3)})
    dampen_scale(arm, ("Body", "Top"), 0.5)
    g.data.calc_loop_triangles()
    print("SCHATTENKUGEL", len(g.data.loop_triangles), "Dreiecke")


WING_NODES = (0.5, 0.62, 0.84, 1.2, 1.47, 1.6)

def wing_weights(co, names):
    """Gewichte entlang des Flügels (nach Abstand von der Mitte) auf Körper und die fünf Flügelknochen"""
    ax = abs(co.x)
    if ax <= WING_NODES[0]:
        return {names[0]: 1.0}
    for i in range(len(WING_NODES) - 1):
        if ax <= WING_NODES[i + 1]:
            t = (ax - WING_NODES[i]) / (WING_NODES[i + 1] - WING_NODES[i])
            return {names[i]: 1 - t, names[i + 1]: t}
    return {names[-1]: 1.0}


def shrink(pts, d):
    """Umriss um d nach innen ziehen (zur Mitte hin), damit zwischen Platten eine Fuge bleibt"""
    cx = sum(p[0] for p in pts) / len(pts); cz = sum(p[1] for p in pts) / len(pts)
    out = []
    for x, z in pts:
        v = Vector((cx - x, cz - z)); l = v.length
        out.append((x + v.x / l * d, z + v.y / l * d) if l > d else (x, z))
    return out


def schlund_head(M, lines=False, eyes="rund", helm_cuts=2, helm_peak=0.03, helm_bevel=0.01):
    """Kopf der Schlund-Figuren (Leerenflügler, Schlundwächter): dunkler kantiger Kern, Helm aus Mittelplatte und zwei
    Visierplatten, die sich über den Augen zum V treffen, goldener Kamm, weiße Augen mit cyan Iris, cyan Wangenfugen,
    Kinnschnabel; zwischen den Helmplatten leuchtet es von innen. Gebaut in den Maßen des Leerenflüglers (Breite etwa
    1,2); liefert (bemalte Teile, Teile mit fester Farbe, Mitte). Mit place() auf die gewünschte Größe bringen."""
    K = 0.002867
    L = px_map(600, 360 + 1.0 / K, K)
    mx = lambda pts: [(-x, z) for x, z in reversed(pts)]
    C = Vector((0.0, 0.0, L(0, 335).z)); R = 0.6
    TALL = 1.15                                   # der Kopf ist höher als breit: Teile auf der Kugel bauen, dann strecken
    wxz = lambda px, py: (L(px, py).x, L(px, py).z)                                  # Maße für die Flügel
    xz = lambda px, py: (L(px, py).x, C.z + (L(px, py).z - C.z) / TALL)              # Maße für den Kopf (vor dem Strecken)
    mx = lambda pts: [(-x, z) for x, z in reversed(pts)]
    stone, plain = [], []

    # --- Kopf: dunkler kantiger Kern, Helmplatten, goldener Kamm
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=R - 0.03)
    for v in bm.verts:
        v.co = Vector((v.co.x, v.co.y * 0.92, v.co.z)) + C
    stone.append(give(harden(finish("Kern", bm, smooth=False), 0.008, 1, angle=10), M["core"]))
    mid = [xz(600, 62), xz(468, 128), xz(470, 192), xz(600, 302), xz(730, 192), xz(732, 128)]
    brow = [xz(600, 300), xz(730, 190), xz(808, 178), xz(814, 250), xz(735, 302), xz(602, 356)]
    crest = [xz(600, 46), xz(540, 85), xz(550, 180), xz(600, 216), xz(650, 180), xz(660, 85)]
    for back in (False, True):
        sfx = "_hinten" if back else ""
        stone.append(give(sphere_plate("Helm_Mitte" + sfx, shrink(mid, 0.005), C, R + 0.045, 0.06, ridge=(xz(600, 62), xz(600, 302)), peak=helm_peak, width=0.12, back=back, bevel=helm_bevel, cuts=helm_cuts), M["plate"]))
        for nm, pts in (("Visier_R", brow), ("Visier_L", mx(brow))):
            stone.append(give(sphere_plate(nm + sfx, shrink(pts, 0.005), C, R + 0.02, 0.06, back=back, bevel=helm_bevel, cuts=helm_cuts), M["plate2" if back else "plate"]))
        # leuchtende Lage unter dem Helm: das Licht kommt aus den Fugen zwischen den Platten (Kommentar 02.12.2026)
        under = [xz(600, 62), xz(468, 128), xz(392, 178), xz(388, 250), xz(602, 356), xz(812, 250), xz(808, 178), xz(732, 128)]
        plain.append(give(sphere_plate("Helmlicht" + sfx, shrink(under, 0.012), C, R + 0.004, 0.02, cuts=2, bevel=0.0, back=back), M["glow"]))
    # goldener Kamm: geschliffen, glänzt und glüht leicht
    plain.append(give(sphere_plate("Kamm", crest, C, R + 0.1, 0.07, ridge=(xz(600, 46), xz(600, 216)), peak=0.05, width=0.09, cuts=1, bevel=0.01), M["goldglow"]))

    # --- Gesicht: Augen, Wangenfugen, Kinnschnabel
    if eyes == "schlitz":
        # schmale, schräg gestellte Leuchtaugen (innen tief, außen hoch) direkt unter dem Visier: böser Blick
        slit = [xz(616, 354), xz(676, 322), xz(690, 343), xz(642, 371)]
        for nm, pts in (("R", slit), ("L", mx(slit))):
            plain.append(give(sphere_plate("Augenschlitz_" + nm, pts, C, R - 0.018, 0.02, cuts=1, bevel=0.0), M["glow"]))
    else:
        plain += schlund_eyes(C, R - 0.034, abs(L(538, 0).x), xz(0, 350)[1], 0.092, M, look_in=0.28)
    slot = [xz(802, 318), xz(760, 330), xz(730, 432), xz(752, 442), xz(800, 362)]
    for nm, pts in (("R", slot), ("L", mx(slot))):
        plain.append(give(sphere_plate("Wangenlicht_" + nm, pts, C, R - 0.012, 0.02, cuts=1, bevel=0.0), M["glow"]))
    chin = [xz(600, 405), xz(540, 415), xz(505, 442), xz(545, 522), xz(600, 555), xz(655, 522), xz(695, 442), xz(660, 415)]
    stone.append(give(sphere_plate("Kinn", chin, C, R + 0.03, 0.06, ridge=(xz(600, 405), xz(600, 555)), peak=0.03, width=0.1, bevel=0.01), M["chin"]))
    mouth = [xz(572, 402), xz(586, 394), xz(600, 400), xz(614, 394), xz(628, 402)]
    plain.append(crack("Mund", mouth, C, R - 0.02, w=0.008, mat=M["pupil"]))

    if lines:
        # (Kommentar 02.12.2026: mehr Kanten und dunkle Linien, damit die Kopfform plastisch wirkt – gravierte Linien
        # auf Helmplatte, Visier und Kinn, wie die Fugen der Vorlage)
        both_ = lambda pts: (pts, [(-x, z) for x, z in pts])
        mid_l = ridge_lift((xz(600, 62), xz(600, 302)), helm_peak, 0.12)
        chin_l = ridge_lift((xz(600, 405), xz(600, 555)), 0.03, 0.1)
        n = 0
        for raw, Rr, lf in (([xz(652, 150), xz(700, 138), xz(728, 130)], R + 0.045, mid_l), ([xz(648, 188), xz(700, 190), xz(727, 190)], R + 0.045, mid_l),
                            ([xz(626, 334), xz(736, 284), xz(802, 242)], R + 0.02, None), ([xz(762, 204), xz(768, 262)], R + 0.02, None)):   # (Kinn ohne Linien, Kommentar 02.12.2026)
            for pts in both_(raw):
                n += 1
                plain.append(crack("Linie%d" % n, pts, C, Rr + 0.006, w=0.0055, mat=M["line"], lift=lf))
    for o in stone + plain:                        # Kopf in die Höhe strecken
        place(o, scale=(1, 1, TALL), pivot=C)
    return stone, plain, C


@variante("schlund_fluegler", "tentakler")
def leerenfluegler(arm, body):
    """Leerenflügler: Kopf wie ein Helm (Mittelplatte mit goldenem Kamm, V-Visier über den Augen, Kinnschnabel, cyan
    leuchtende Wangenfugen), daran zwei breite Klingenflügel: dunkler Arm mit goldenen Blöcken an der Oberkante,
    darunter vier violette Federplatten mit Fugen, unten eine cyan leuchtende Schneide. Keine Beine, keine Arme."""
    remove_body(body)
    M = schlund_tones()
    K = 0.002867
    L = px_map(600, 360 + 1.0 / K, K)             # Bildpunkte der Vorlage (Ausschnitt 1200 × 720) -> Modell
    # (Kommentar 02.12.2026: mehr Kanten, Schraffuren und dunkle Linien an Kopf und Flügeln – kräftigere helle Kanten
    # und dunklere Ecken in der Bemalung, dazu gravierte dunkle Linien)
    M["plate"] = tone("Fluegler_Platte", (0.62, 0.43, 0.87), var=0.07, edge=0.5, ao=0.5, shade=(0.26, 0.15, 0.5))
    M["plate2"] = tone("Fluegler_Platte_dunkel", (0.47, 0.31, 0.75), var=0.07, edge=0.5, ao=0.5, shade=(0.2, 0.11, 0.42))
    M["chin"] = tone("Fluegler_Kinn", (0.52, 0.34, 0.80), var=0.06, edge=0.5, ao=0.5, shade=(0.22, 0.12, 0.44))
    M["arm"] = tone("Fluegler_Arm", (0.22, 0.16, 0.56), var=0.08, edge=0.48, ao=0.4, shade=(0.09, 0.06, 0.28))
    M["line"] = look("Linie", (0.07, 0.04, 0.2), rough=0.6)
    hs, hp, C = schlund_head(M, lines=True)
    stone, plain = list(hs), list(hp)
    wxz = lambda px, py: (L(px, py).x, L(px, py).z)                                  # Maße für die Flügel

    # --- Flügel (links aus der Vorlage abgegriffen, rechts gespiegelt)
    xz = wxz
    yw = 0.16
    wing = []
    arm_pts = [xz(420, 200), xz(340, 205), xz(105, 335), xz(30, 512), xz(84, 496), xz(200, 402), xz(285, 372), xz(352, 382), xz(425, 450)]
    wing.append((from_faces("Fluegelarm", [(x, yw - 0.05, z) for x, z in arm_pts], [list(range(len(arm_pts)))], thick=0.16, bevel=0.02, segs=1, out=(0, -1, 0)), "arm"))
    for i, pts in enumerate(([xz(338, 200), xz(232, 246), xz(226, 292), xz(336, 240)], [xz(224, 250), xz(122, 298), xz(100, 338), xz(112, 362), xz(222, 296)])):
        cx_ = sum(q[0] for q in pts) / len(pts); cz_ = sum(q[1] for q in pts) / len(pts)          # geschliffener Stein: Grat in der Mitte
        wing.append((hull("Fluegelgold%d" % i, [(x, yw - 0.07, z) for x, z in pts] + [(x, yw + 0.06, z) for x, z in pts] + [(cx_, yw - 0.115, cz_)], bevel=0.008), "goldglow"))
    U = [xz(80, 478), xz(200, 385), xz(285, 352), xz(352, 362), xz(420, 432)]
    A = [xz(34, 510), xz(170, 478), xz(275, 492), xz(385, 540), xz(518, 630)]
    for i in range(4):                                                     # vier Federplatten mit Fugen
        quad = shrink([U[i], A[i], A[i + 1], U[i + 1]], 0.011)
        qx = sum(q[0] for q in quad) / 4; qz = sum(q[1] for q in quad) / 4; yf_ = yw - 0.03 - 0.008 * i                 # gewölbte Federplatte
        wing.append((hull("Feder%d" % i, [(x, yf_, z) for x, z in quad] + [(x, yw + 0.045, z) for x, z in quad] + [(qx, yf_ - 0.03, qz)]
                          + [(qx + (x - qx) * 0.55, yf_ - 0.02, qz + (z - qz) * 0.55) for x, z in quad], bevel=0.012), "plate" if i % 2 == 0 else "plate2"))
    # leuchtende Lage unter den Federn: die Linien zwischen den Platten glühen von innen
    lay = [U[0], A[0], A[1], A[2], A[3], A[4], U[4], U[3], U[2], U[1]]
    wing.append((from_faces("Federlicht", [(x, yw - 0.008, z) for x, z in shrink(lay, 0.014)], [list(range(len(lay)))], thick=0.03, bevel=0.0, out=(0, -1, 0)), "glow"))
    for i in range(4):                                                     # leuchtende Schneide unter den Federn
        a, b = Vector(A[i]), Vector(A[i + 1]); d = Vector((0.0, -0.048))
        wing.append((slab_xz("Schneide%d" % i, [tuple(a), tuple(b), tuple(b + d * 0.6), tuple(a + d * (1.0 if i else 0.3))], yw - 0.02, yw + 0.03, bevel=0.0), "glow"))
    # dunkle Linien: Kiel auf jeder Federplatte, Kerben quer über den Flügelarm; helle Kante an der Armoberseite
    def bar(nm, p0, p1, w, y0, y1, tn):
        a_, b_ = Vector(p0), Vector(p1); nn = (b_ - a_).normalized(); nn = Vector((-nn.y, nn.x)) * w
        wing.append((slab_xz(nm, [tuple(a_ + nn), tuple(a_ - nn), tuple(b_ - nn), tuple(b_ + nn)], y0, y1, bevel=0.0), tn))
    for i in range(4):
        m0 = (Vector(U[i]) + Vector(U[i + 1])) / 2; m1 = (Vector(A[i]) + Vector(A[i + 1])) / 2; yf_ = yw - 0.03 - 0.008 * i
        bar("Federkiel%d" % i, m0.lerp(m1, 0.16), m0.lerp(m1, 0.86), 0.006, yf_ - 0.038, yf_, "line")
    for i, (p0, p1) in enumerate(((xz(352, 372), xz(338, 246)), (xz(285, 362), xz(240, 292)), (xz(200, 395), xz(152, 325)), (xz(122, 462), xz(80, 400)))):
        bar("Armkerbe%d" % i, p0, p1, 0.006, yw - 0.058, yw - 0.03, "line")
    for i, (p0, p1) in enumerate(((xz(338, 214), xz(110, 342)), (xz(108, 346), xz(42, 500)))):
        bar("Armkante%d" % i, p0, p1, 0.007, yw - 0.062, yw - 0.03, "plate")
    slot_w = [xz(245, 345), xz(300, 318), xz(345, 340), xz(350, 385), xz(290, 375)]
    wing.append((slab_xz("Fluegellicht", slot_w, yw - 0.06, yw, bevel=0.0), "glow"))
    LEFT = ("Bone_001", "Bone_026", "Bone_025", "Bone_024", "Bone_023", "Bone_022")
    RIGHT = ("Bone_001", "Bone_031", "Bone_030", "Bone_029", "Bone_028", "Bone_027")
    # (Kommentar 02.12.2026: die Flügel müssen nach hinten gehen, wenn er nach vorn fliegt – die Flügel sind nach
    # hinten gepfeilt und leicht nach unten gewölbt, die Vorderkante (Arm mit Gold) steht plastisch vor)
    for o, tn in wing:
        for v in o.data.vertices:
            d = max(0.0, abs(v.co.x) - 0.5)
            v.co.y += 0.42 * d + 0.12 * d * d
            v.co.z -= 0.06 * d * d
        o.data.update()
    for o, tn in wing:
        o2 = mirror_x(o, o.name + "_R")
        tag(o, lambda co: wing_weights(co, LEFT)); tag(o2, lambda co: wing_weights(co, RIGHT))
        for q in (o, o2):
            (plain if tn in ("glow", "goldglow", "line") else stone).append(give(q, M[tn]))

    g = join_parts(stone, "Leerenfluegler")
    bake_tones(g, light_top=0.1, seed=37, ao_dist=0.25)
    g = join_final(g, plain, "Leerenfluegler")
    flat_normals(g)
    bind_tagged(g, arm, "Bone_001")
    g.data.calc_loop_triangles()
    print("LEERENFLUEGLER", len(g.data.loop_triangles), "Dreiecke")


def star_solid(name, Ro, Ri, peak, droop, depth, phase=90.0, n=5, bevel=0.008):
    """liegender Stern: Zacken mit Grat von der erhöhten Mitte zu den Spitzen, unten flach. phase: Richtung der ersten Zacke"""
    vs = [Vector((0, 0, peak))]
    for k in range(2 * n):
        a = RAD(phase + k * 180.0 / n); r = Ro if k % 2 == 0 else Ri
        vs.append(Vector((r * math.cos(a), r * math.sin(a), -droop if k % 2 == 0 else 0.0)))
    m = len(vs)
    vs.append(Vector((0, 0, -depth)))
    faces = [[0, 1 + k, 1 + (k + 1) % (2 * n)] for k in range(2 * n)] + [[m, 1 + (k + 1) % (2 * n), 1 + k] for k in range(2 * n)]
    return from_faces(name, vs, faces, thick=0.0, bevel=bevel, segs=1)


def star_draped(name, Ro, Ri, peak, depth, C, R, lift, center=(0.0, 0.0), phase=90.0, n=5, bevel=0.008, cuts=4):
    """Stern, der sich über einen gewölbten Leib legt (Mitte C, Halbachsen R): Grat von der Mitte zu den Spitzen, die
    Zacken folgen der Wölbung nach unten statt gerade abzustehen; lift = Abstand der Unterkante vom Leib"""
    bm = bmesh.new()
    top = bm.verts.new((0, 0, peak)); bot = bm.verts.new((0, 0, -depth)); rim = []
    for k in range(2 * n):
        a = RAD(phase + k * 180.0 / n); r = Ro if k % 2 == 0 else Ri
        rim.append(bm.verts.new((r * math.cos(a), r * math.sin(a), 0.0)))
    for k in range(2 * n):
        bm.faces.new((top, rim[k], rim[(k + 1) % (2 * n)])); bm.faces.new((bot, rim[(k + 1) % (2 * n)], rim[k]))
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=cuts, use_grid_fill=True)
    q0 = 0.88
    for v in bm.verts:
        v.co.x += center[0]; v.co.y += center[1]
        u = (v.co.x - C[0]) / R[0]; w = (v.co.y - C[1]) / R[1]; q = u * u + w * w
        s = math.sqrt(1 - q) if q < q0 else math.sqrt(1 - q0) - (math.sqrt(q) - math.sqrt(q0)) * math.sqrt(q0 / (1 - q0))
        v.co.z += C[2] + R[2] * s + lift
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm, smooth=False)
    return harden(o, bevel, 1, angle=24) if bevel else o


@variante("schlund_panzer", "panzerkaefer")
def sternenpanzer(arm, body):
    """Sternenpanzer: dunkler Leib auf sechs dicken, gegliederten Beinen mit goldenen Krallen; darauf ein großer
    Stern aus Panzerplatten mit goldenem Stern in der Mitte und cyan leuchtendem Rand, seitlich je eine spitze
    Schulterplatte; vorn der Kopf mit Fächerhelm, V-Visier, Augen, Wangenfugen und Kinnschnabel."""
    remove_body(body)
    M = schlund_tones()
    K = 0.00083
    L = px_map(630, 920, K)                       # Bildpunkte der Vorlage (Ausschnitt 1320 × 990) -> Modell
    xz = lambda px, py: (L(px, py).x, L(px, py).z)
    mx = lambda pts: [(-x, z) for x, z in reversed(pts)]
    stone, plain = [], []
    def add(o, tn, bone):
        tag(o, lambda co: {bone: 1.0})
        (plain if tn in ("glow", "eye", "iris", "pupil", "shine") else stone).append(give(o, M[tn]) if tn in M and not o.data.materials else o)
        return o

    # --- Leib: dunkler kantiger Kern
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    for v in bm.verts:
        v.co = Vector((v.co.x * 0.36, v.co.y * 0.33, v.co.z * 0.19)) + Vector((0, 0.03, 0.33))
    add(give(harden(finish("Leib", bm, smooth=False), 0.008, 1, angle=10), M["core"]), "core", "Body")

    # --- Stern auf dem Rücken (nach vorn geneigt, damit man ihn von vorn oben sieht), darunter der leuchtende Rand
    # (Kommentar 02.12.2026: der Stern soll sich glatter in die Körperform einfügen – flacher geneigt, die Zacken
    # fallen nach unten ab und legen sich über Leib und Schulterplatten)
    LC = (0.0, 0.03, 0.33); LR = (0.375, 0.345, 0.2)                          # Wölbung des Leibs (knapp darüber)
    add(give(star_draped("Stern", 0.34, 0.145, 0.05, 0.05, LC, LR, 0.028, center=(0, 0.0), bevel=0.012), M["plate"]), "plate", "Body")
    add(give(star_draped("Sternlicht", 0.385, 0.185, 0.02, 0.03, LC, LR, 0.004, center=(0, 0.0), bevel=0.0), M["glow"]), "glow", "Body")
    add(give(star_draped("Goldstern", 0.098, 0.043, 0.04, 0.02, LC, LR, 0.082, center=(0, -0.01), bevel=0.004, cuts=1), M["gold"]), "gold", "Body")

    # --- Schulterplatten: je eine große spitze Platte mit Grat und eine kleinere davor
    def P(px, py, y):
        v = L(px, py); return (v.x, y, v.z)
    nrm = Vector((-0.25, -0.62, 0.74)).normalized()                         # die Platten liegen schräg: oben hinten, unten vorn
    def lens(nm, outline, ridge_pt, rise, under):
        c = Vector(ridge_pt)
        return hull(nm, [Vector(q) for q in outline] + [c + nrm * rise, c - nrm * under], bevel=0.009)
    big = lens("Schulter_L", [P(45, 415, 0.04), P(245, 226, 0.14), P(425, 285, 0.06), P(440, 425, -0.08), P(295, 488, -0.1)], P(250, 350, 0.02), 0.045, 0.035)
    small = lens("Schulter_vorn_L", [P(272, 388, -0.12), P(382, 318, -0.06), P(445, 420, -0.14), P(402, 522, -0.2), P(300, 482, -0.19)], P(362, 425, -0.15), 0.035, 0.03)
    for o, tn in ((big, "plate2"), (small, "plate")):
        add(give(o, M[tn]), tn, "Body"); add(give(mirror_x(o, o.name[:-1] + "R"), M[tn]), tn, "Body")
    for s_ in (-1, 1):                                                      # cyan Fuge unter den Schulterplatten
        o = hull("Schulterlicht%d" % s_, [(s_ * x, y, z) for x, y, z in (P(815, 300, -0.06), P(1010, 420, -0.02), P(1150, 440, 0.06), P(1000, 455, -0.02), P(830, 440, -0.1))] + [(s_ * 0.2, 0.05, 0.36)], bevel=0.0)
        add(give(o, M["glow"]), "glow", "Body")

    # --- Kopf: Fächerhelm aus fünf Platten, V-Visier, Augen, Wangenfugen, Kinnschnabel
    HC = Vector((0.0, -0.2, L(0, 590).z)); HR = 0.185
    fan = [(xz(630, 335), xz(548, 372), xz(590, 560), xz(630, 598), xz(670, 560), xz(712, 372)),
           (xz(712, 372), xz(670, 560), xz(700, 555), xz(790, 470), xz(775, 420)),
           (xz(775, 420), xz(790, 470), xz(848, 492), xz(820, 452))]
    add(give(sphere_plate("Helm_Mitte", list(fan[0]), HC, HR + 0.03, 0.04, ridge=(xz(630, 335), xz(630, 598)), peak=0.015, width=0.05, cuts=1), M["plate"]), "plate", "Head")
    for k, pts in enumerate(fan[1:]):
        tn = "plate2" if k == 0 else "plate"
        add(give(sphere_plate("Helm_R%d" % k, list(pts), HC, HR + 0.02 - 0.006 * k, 0.04, cuts=1), M[tn]), tn, "Head")
        add(give(sphere_plate("Helm_L%d" % k, mx(list(pts)), HC, HR + 0.02 - 0.006 * k, 0.04, cuts=1), M[tn]), tn, "Head")
    brow = [xz(632, 598), xz(700, 556), xz(850, 492), xz(858, 520), xz(725, 600), xz(645, 632)]
    for nm, pts in (("Visier_R", brow), ("Visier_L", mx(brow))):
        add(give(sphere_plate(nm, pts, HC, HR + 0.036, 0.04, cuts=1), M["plate"]), "plate", "Head")
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=HR - 0.01)
    for v in bm.verts:
        v.co += HC
    add(give(harden(finish("Kopfkern", bm, smooth=False), 0.005, 1, angle=10), M["core"]), "core", "Head")
    for o in schlund_eyes(HC, HR - 0.012, abs(L(558, 0).x), L(0, 612).z, 0.036, M, look_in=0.25):
        tag(o, lambda co: {"Head": 1.0}); plain.append(o)
    slot = [xz(790, 572), xz(815, 590), xz(775, 668), xz(752, 650)]
    for nm, pts in (("R", slot), ("L", mx(slot))):
        add(give(sphere_plate("Wangenlicht_" + nm, pts, HC, HR + 0.004, 0.015, cuts=1, bevel=0.0), M["glow"]), "glow", "Head")
    chin = [xz(630, 660), xz(565, 668), xz(540, 690), xz(575, 745), xz(630, 765), xz(685, 745), xz(720, 690), xz(695, 668)]
    add(give(sphere_plate("Kinn", chin, HC, HR + 0.02, 0.04, ridge=(xz(630, 660), xz(630, 765)), peak=0.012, width=0.04, cuts=1), M["chin"]), "chin", "Head")

    # --- sechs Beine: dunkles Gelenk, violette Glieder, goldene Kralle
    B = lambda n, tail=False: arm.matrix_world @ (arm.data.bones[n].tail_local if tail else arm.data.bones[n].head_local)
    for leg in ("LegFL", "LegFR", "LegML", "LegMR", "LegBL", "LegBR"):
        hip, knee0, foot = B(leg + "_Up"), B(leg + "_Up", True), B(leg + "_Lo", True)
        out = Vector((foot.x - hip.x, foot.y - hip.y, 0)).normalized()
        big_ = 1.0 if leg[3] != "B" else 0.85
        knee = knee0 + out * 0.05 + Vector((0, 0, 0.2))
        foot = Vector((foot.x, foot.y, 0.0)) + out * 0.1
        hip = hip - out * 0.05 + Vector((0, 0, 0.06))
        add(give(limb(leg + "_Gelenk", [hip, hip.lerp(knee, 0.5) + Vector((0, 0, 0.02)), knee], [0.07 * big_, 0.072 * big_, 0.066 * big_], segs=8, bevel=0.0), M["core"]), "core", leg + "_Up")
        top = hip.lerp(knee, 0.55) + Vector((0, 0, 0.045))
        side = out.cross(Vector((0, 0, 1)))
        add(give(hull(leg + "_Oberplatte", [hip.lerp(knee, 0.15) + Vector((0, 0, 0.06)) + side * 0.055, hip.lerp(knee, 0.15) + Vector((0, 0, 0.06)) - side * 0.055,
                                           knee + Vector((0, 0, 0.065)) + side * 0.06, knee + Vector((0, 0, 0.065)) - side * 0.06, top + Vector((0, 0, 0.04)),
                                           knee + out * 0.07 + Vector((0, 0, 0.01)), hip.lerp(knee, 0.3), knee - Vector((0, 0, 0.01))], bevel=0.008), M["plate2"]), "plate2", leg + "_Up")
        ankle = Vector((foot.x, foot.y, 0.095))
        pts = [knee + out * 0.03 + Vector((0, 0, 0.01)), knee.lerp(ankle, 0.34) + out * 0.085, knee.lerp(ankle, 0.67) + out * 0.07, ankle]
        rad = [0.078 * big_, 0.074 * big_, 0.066 * big_, 0.058 * big_]
        for k in range(3):                                                  # drei Glieder mit Fugen
            a, b = pts[k], pts[k + 1]; d = (b - a).normalized() * 0.011
            mid_r = (rad[k] + rad[k + 1]) / 2 * 1.06                                # bauchige, runde Glieder statt Stapel aus Scheiben
            add(give(limb("%s_Glied%d" % (leg, k), [a + d, a.lerp(b, 0.5), b - d], [rad[k] * 0.9, mid_r, rad[k + 1] * 0.9], segs=8, roll=0, bevel=0.012), M["plate" if k != 1 else "plate2"]), "plate", leg + "_Lo")
        add(give(limb(leg + "_Licht", [pts[0], pts[1], pts[2], pts[3]], [rad[0] * 0.78, rad[1] * 0.78, rad[2] * 0.78, rad[3] * 0.78], segs=8, roll=0, bevel=0.0), M["glow"]), "glow", leg + "_Lo")
        r = 0.052 * big_
        add(give(hull(leg + "_Kralle", [ankle + side * r + Vector((0, 0, 0.012)), ankle - side * r + Vector((0, 0, 0.012)), ankle - out * r + Vector((0, 0, 0.012)), ankle + out * r + Vector((0, 0, 0.012)),
                                        foot + out * 0.03 + side * r * 0.6, foot + out * 0.03 - side * r * 0.6, foot - out * 0.025 + side * r * 0.7, foot - out * 0.025 - side * r * 0.7], bevel=0.008), M["gold"]), "gold", leg + "_Lo")

    g = join_parts(stone, "Sternenpanzer")
    bake_tones(g, light_top=0.12, seed=41, ao_dist=0.1)
    g = join_final(g, plain, "Sternenpanzer")
    flat_normals(g)
    bind_tagged(g, arm, "Body")
    g.data.calc_loop_triangles()
    print("STERNENPANZER", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
