# Planet 14 „Tempelplanet“ (Welten 27 und 28), Neubau nach den Kommentaren vom 01.12.2026 im Mockup
# „Planeten 13–15 Abstimmung“. Vorlage: Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_14_uebersicht.png.
#   tempel_skarabaeus  „Beinform sauberer, Oberschale mehr Detailgrad, Gesichtsform nachschärfen“
#   tempel_maske       „komplett überarbeiten“ – eigene Figur: Maske als Körper, gestufte Blockflügel
#   tempel_waechter    „Form passt; Rüstung an Schultern und Handgelenken ausweiten, Details an die Vorlage“
#   tempel_koloss      „Form passt nicht ganz, Kopf nicht sauber, Krone und Details an die Vorlage, Rüstung ausweiten“
# Gebaut mit dem Baukasten für kantige Steinfiguren (tools/monster/kantig.py): klar geschnittene Blöcke, Farben je
# Ecke. Skelett und Bewegungen kommen vom Grundmodell (Panzerkäfer, Tentakler, Brecher, Koloss).
# Aufruf: blender -b -P tools/monster/tempelplanet.py -- <variante> <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *


def tempel_tones():
    return {
        "sand": tone("Sandstein", (0.86, 0.68, 0.44), var=0.05, edge=0.16, ao=0.26, shade=(0.55, 0.40, 0.26)),
        "sand_hi": tone("Sandstein_hell", (0.94, 0.78, 0.53), var=0.04, edge=0.14, ao=0.24, shade=(0.62, 0.46, 0.30)),
        "sand_lo": tone("Sandstein_dunkel", (0.76, 0.57, 0.36), var=0.05, edge=0.16, ao=0.26, shade=(0.48, 0.34, 0.21)),
        "gold": tone("Gold", (0.94, 0.66, 0.2), kind="haut", var=0.04, edge=0.22, ao=0.28, shade=(0.62, 0.38, 0.10)),
        "teal": tone("Tuerkis", (0.11, 0.61, 0.59), kind="haut", var=0.04, edge=0.2, ao=0.26, shade=(0.05, 0.34, 0.36)),
        "brow": tone("Braue", (0.27, 0.25, 0.66), var=0.03, edge=0.2, ao=0.2, shade=(0.14, 0.12, 0.42)),
        "joint": tone("Gelenk", (0.31, 0.30, 0.33), var=0.04, edge=0.1, ao=0.2),
        "teal_lo": tone("Tuerkis_dunkel", (0.07, 0.36, 0.37), kind="haut", var=0.03, edge=0.1, ao=0.2),
        "eye": look("Augenweiss", (0.86, 0.81, 0.70), rough=0.3),
        "pupil": look("Pupille", (0.09, 0.07, 0.13), rough=0.15),
        "shine": look("Glanzpunkt", (1, 1, 1), rough=0.2, emit=(1, 1, 1), strength=1.5),
        "mouth": look("Mund", (0.42, 0.28, 0.16), rough=0.7),
    }


# ---------------------------------------------------------------- Helfer

def eye_cap(name, r, squash, d, half_angle, grow, mat, rings=5, segs=20):
    """runde Kappe auf dem Augapfel (Pupille, Glanzpunkt): Ausschnitt derselben gestauchten Kugel, liegt genau auf"""
    d = Vector(d).normalized()
    u = d.cross(Vector((0, 0, 1))).normalized(); w = d.cross(u).normalized()
    bm = bmesh.new()
    sq = lambda p: Vector((p.x * r * grow, p.y * r * squash * grow, p.z * r * grow))
    mid = bm.verts.new(sq(d)); prev = None
    for i in range(1, rings + 1):
        a = half_angle * i / rings
        ring = [bm.verts.new(sq(d * math.cos(a) + (u * math.cos(t) + w * math.sin(t)) * math.sin(a))) for t in [k * 2 * math.pi / segs for k in range(segs)]]
        for k in range(segs):
            j = (k + 1) % segs
            if prev is None:
                bm.faces.new([mid, ring[k], ring[j]])
            else:
                bm.faces.new([prev[k], ring[k], ring[j], prev[j]])
        prev = ring
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median()) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return give(o, mat)


def eye(name, c, n, r, M, look_in=0.3, look_down=0.05, squash=0.4, iris=0.6, segs=(18, 10)):
    """rundes Auge auf einer Fläche: heller Augapfel, große dunkle Pupille (blickt nach innen), Glanzpunkt"""
    c = Vector(c); n = Vector(n).normalized()
    q = (-n).to_track_quat('Y', 'Z')
    e = sphere(name, (0, 0, 0), r, (1, squash, 1), segs=segs)
    side = -1.0 if c.x > 0 else 1.0
    dx, dz = side * look_in, -look_down
    d = Vector((dx, -math.sqrt(max(0.05, 1 - dx * dx - dz * dz)), dz))
    pupil = eye_cap(name + "_Pupille", r, squash, d, math.asin(iris), 1.03, M["pupil"])
    g = Vector((dx + 0.24, 0, dz + 0.26)); g.y = -math.sqrt(max(0.05, 1 - g.x * g.x - g.z * g.z))
    shine = eye_cap(name + "_Glanz", r, squash, g, math.asin(0.16), 1.06, M["shine"], rings=2, segs=10)
    parts = [give(e, M["eye"]), pupil, shine]
    for o in parts:
        o.rotation_euler = q.to_euler(); o.location = c
    return parts


def tslab(name, pts, y0, y1, taper=1.0, bevel=0.007, segs=1, lift=None, dome=0.0, dome_back=0.0):
    """Block mit Umriss in der Ansicht von vorn (x, z), Tiefe y0 (vorn) bis y1 (hinten); hinten um taper verkleinert.
    lift: {Index: dy} – einzelne Ecken der Vorderseite weiter nach vorn (negativ) oder hinten setzen (Grat, Schräge).
    dome / dome_back: Mitte der Vorder- bzw. Rückseite um diesen Betrag herausgewölbt (bombierte statt plane Fläche)."""
    cx = sum(p[0] for p in pts) / len(pts); cz = sum(p[1] for p in pts) / len(pts)
    lift = lift or {}
    front = [(x, y0 + lift.get(i, 0.0), z) for i, (x, z) in enumerate(pts)]
    back = [(cx + (x - cx) * taper, y1, cz + (z - cz) * taper) for x, z in pts]
    extra = []
    if dome:
        ym = sum(p[1] for p in front) / len(front)
        extra += [(cx, ym - dome, cz)] + [(cx + (x - cx) * 0.5, ym - dome * 0.72, cz + (z - cz) * 0.5) for x, z in pts]
    if dome_back:
        extra += [(cx, y1 + dome_back, cz)] + [(cx + (x - cx) * 0.5 * taper, y1 + dome_back * 0.72, cz + (z - cz) * 0.5 * taper) for x, z in pts]
    return hull(name, front + back + extra, bevel, segs)


def spline(pts, n=6):
    """weiche Kurve durch Stützpunkte (Catmull-Rom); pts: Listen gleicher Länge (Ort, dazu beliebige weitere Werte)"""
    P = [np.asarray(p, np.float64) for p in pts]
    P = [P[0] * 2 - P[1]] + P + [P[-1] * 2 - P[-2]]
    out = []
    for i in range(1, len(P) - 2):
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * P[i]) + (-P[i - 1] + P[i + 1]) * t + (2 * P[i - 1] - 5 * P[i] + 4 * P[i + 1] - P[i + 2]) * t * t
                              + (-P[i - 1] + 3 * P[i] - 3 * P[i + 1] + P[i + 2]) * t ** 3))
    out.append(P[-2])
    return out


def soft_strand(name, ctrl, segs=10, n=5):
    """weich gerundeter Strang ohne Kanten (z. B. Braue): ctrl = (x, y, z, Halbmesser in der Fläche, Halbmesser in die
    Tiefe) je Stützpunkt; der Strang folgt einer weichen Kurve, die Enden laufen rund aus."""
    S_ = spline(ctrl, n)
    pts = [tuple(v[:3]) for v in S_]; rad = [(max(v[3], 0.002), max(v[4], 0.002)) for v in S_]
    d0 = (Vector(pts[0]) - Vector(pts[1])).normalized(); d1 = (Vector(pts[-1]) - Vector(pts[-2])).normalized()
    cap = lambda p, d, r, k: (tuple(Vector(p) + d * r[0] * k), (r[0] * math.sqrt(max(0.02, 1 - k * k)), r[1] * math.sqrt(max(0.02, 1 - k * k))))
    head_ = [cap(pts[0], d0, rad[0], k) for k in (0.97, 0.8, 0.45)]
    tail_ = [cap(pts[-1], d1, rad[-1], k) for k in (0.45, 0.8, 0.97)]
    pts = [h[0] for h in head_] + pts + [t[0] for t in tail_]
    rad = [h[1] for h in head_] + rad + [t[1] for t in tail_]
    return limb(name, pts, rad, segs=segs, roll=0.0, bevel=0.0)


def ball(name, c, r, squash=(1, 1, 1), segs=(12, 7)):
    """weich schattierte Kugel (runde Gelenke, Unterleib)"""
    o = sphere(name, tuple(c), r, squash, segs=segs)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o


def both(o, name=None):
    """Teil und sein Spiegelbild (andere Körperseite)"""
    return [o, mirror_x(o, name or (o.name + "_Sp"))]


def rigid(parts, bone):
    """Teile starr an einen Knochen hängen (Gewicht 1), bevor alles zu einem Netz verbunden wird"""
    for o in parts:
        tag(o, lambda co, b=bone: {b: 1.0})
    return parts


def finish_armor(stone, plain, arm, name, rest_bone, seed=5, ao_dist=0.15):
    """bemalte Teile und Teile mit fester Farbe zu einem Netz am Skelett verbinden (Gewichte sind schon gesetzt)"""
    g = join_parts(stone, name)
    bake_tones(g, light_top=0.06, seed=seed, ao_dist=ao_dist)
    g = join_final(g, plain, name)
    flat_normals(g)
    bind_tagged(g, arm, rest_bone)
    g.data.calc_loop_triangles()
    return g


# ---------------------------------------------------------------- Maskenflieger

@variante("tempel_maske", "tentakler")
def maskenflieger(arm, body):
    """Maskenflieger (Kommentar 02.12.2026: wie eine Figur aus einem Guss im Comic-Stil – Kanten glatter, lückenlos,
    die Flügel liegen direkt am Kopf an, Flächen gewölbt): Tempelmaske aus Sandstein – Stirnband als breiter Winkel, hoher goldener Stirnaufsatz mit
    türkisem Feld, dicke indigoblaue Brauen über den Augen, Blocknase, Kinnblock, goldene Wangenrahmen mit Türkis;
    Flügel aus einem goldenen Balken und drei gestuften türkisen Blöcken, nach oben geschwungen."""
    remove_body(body)
    M = tempel_tones()
    K = 0.00277
    L = px_map(640, 450 + 1.0 / K, K)                  # Bildpunkte der Vorlage (Ausschnitt 1245 × 810) -> Modell
    xz = lambda p: (L(p[0], p[1]).x, L(p[0], p[1]).z)
    P = lambda pts: [xz(p) for p in pts]
    stone, plain = [], []
    YF = -0.27                                          # Vorderseite des Maskenkerns

    # --- Kern: Oberkopf und Untergesicht
    stone.append(give(tslab("Oberkopf", P([(500, 205), (780, 205), (842, 272), (842, 402), (438, 402), (438, 272)]), YF, 0.24, 0.88, dome_back=0.04, bevel=0.016), M["sand_lo"]))
    stone.append(give(tslab("Untergesicht", P([(436, 398), (844, 398), (836, 660), (742, 718), (538, 718), (444, 660)]), YF, 0.22, 0.85, dome=0.02, dome_back=0.04, bevel=0.016), M["sand"]))
    # --- Stirnband: zwei Schenkel, außen hoch und breit, zur Mitte vorgezogen
    r = [(825, 262), (897, 385), (862, 457), (640, 472), (640, 328)]
    pts = []
    for i, p in enumerate(P(r)):
        yf = -0.31 if i < 3 else -0.39
        pts += [(p[0], yf, p[1]), (p[0], 0.12 if i < 3 else 0.0, p[1])]
    band = hull("Stirnband_R", pts, bevel=0.016)
    stone += [give(o, M["sand_hi"]) for o in both(band, "Stirnband_L")]
    # --- Stirnaufsatz: Goldrahmen mit türkisem Feld
    stone.append(give(tslab("Stirnaufsatz", P([(562, 113), (716, 113), (750, 152), (703, 386), (640, 416), (577, 386), (528, 152)]), -0.45, -0.02, 0.9, dome=0.02, bevel=0.016), M["gold"]))
    stone.append(give(tslab("Stirnfeld", P([(584, 160), (694, 160), (685, 328), (640, 350), (595, 328)]), -0.47, -0.42, 1.0, bevel=0.008), M["teal"]))
    # --- Brauen und Augen
    brow = tslab("Braue_R", P([(815, 350), (842, 392), (682, 484), (668, 442)]), -0.47, -0.3, 1.0, bevel=0.014)
    stone += [give(o, M["brow"]) for o in both(brow, "Braue_L")]
    for s_ in (-1, 1):
        c = L(640 + s_ * 102, 481); c.y = YF
        plain += eye("Auge%d" % s_, c, (0, -1, 0), 0.12, M, look_in=0.28, look_down=0.12, squash=0.36, iris=0.68)
    # --- Gesichtsmitte (Kommentar 02.12.2026: Mund nicht aus Blöcken, sondern flüssig wie in der Vorlage – ein Streifen
    #     läuft von der Nasenwurzel über Nase und Oberlippe bis zum Kinn; kleiner Abstand unter der Nase, der Mund ist
    #     ein Strich mit nach unten gezogenen Winkeln, darunter ein eigenes Kinn; unter den Augen liegen Lidkanten)
    n_ = P([(612, 462), (668, 462), (696, 584), (584, 584)])
    nose = hull("Nase", [(x, -0.3, z) for x, z in n_] + [(x, -0.2, z) for x, z in n_] + [(0.0, -0.36, n_[0][1]), (-0.07, -0.43, n_[2][1] + 0.03), (0.07, -0.43, n_[2][1] + 0.03),
                         (-0.1, -0.4, n_[2][1]), (0.1, -0.4, n_[2][1])], bevel=0.012)
    stone.append(give(nose, M["sand_hi"]))
    stone.append(give(tslab("Mittelstreifen", P([(588, 580), (692, 580), (716, 704), (564, 704)]), -0.345, -0.2, 0.97, dome=0.012, bevel=0.012), M["sand_hi"]))
    for o in both(tslab("Lidkante_R", P([(690, 506), (812, 530), (808, 556), (700, 566)]), -0.335, -0.22, 0.98, bevel=0.01)):
        stone.append(give(o, M["sand_hi"]))
    for o in both(tslab("Wangenflaeche_R", P([(700, 566), (736, 574), (732, 700), (716, 704)]), -0.33, -0.2, 0.98, bevel=0.01)):
        stone.append(give(o, M["sand"]))
    stone.append(give(tslab("Mund", P([(598, 634), (682, 634), (682, 639), (598, 639)]), -0.372, -0.3, 1.0, bevel=0.0015), M["joint"]))      # (Kommentar 02.12.2026: viel dünner)
    for o in both(tslab("Mundwinkel_R", P([(682, 634), (711, 663), (707, 667), (682, 639)]), -0.366, -0.3, 1.0, bevel=0.0015)):
        stone.append(give(o, M["joint"]))
    stone.append(give(tslab("Kinn", P([(600, 650), (680, 650), (716, 712), (698, 768), (582, 768), (564, 712)]), -0.41, -0.05, 0.9, dome=0.022, bevel=0.016), M["sand"]))
    # --- Wangen: Goldrahmen mit türkisem Feld, als schräge Flächen am Gesicht
    ch = tslab("Wangenrahmen_R", P([(840, 530), (734, 578), (730, 716), (835, 658)]), -0.355, -0.2, 1.0, dome=0.012, bevel=0.011)
    ci = tslab("Wangenfeld_R", P([(818, 560), (754, 590), (752, 674), (818, 640)]), -0.385, -0.3, 1.0, dome=0.01, bevel=0.007)
    stone += [give(o, M["gold"]) for o in both(ch, "Wangenrahmen_L")] + [give(o, M["teal"]) for o in both(ci, "Wangenfeld_L")]

    # --- Rückseite: Goldrahmen mit türkisem Feld (damit die Maske auch von hinten gearbeitet ist)
    stone.append(give(tslab("Rueckenrahmen", P([(520, 250), (760, 250), (800, 400), (780, 640), (700, 700), (580, 700), (500, 640), (480, 400)]), 0.2, 0.275, 0.92, bevel=0.014), M["gold"]))
    stone.append(give(tslab("Rueckenfeld", P([(560, 300), (720, 300), (750, 410), (735, 610), (680, 650), (600, 650), (545, 610), (530, 410)]), 0.26, 0.295, 0.94, bevel=0.011), M["teal"]))

    # --- Flügel (rechts gebaut, links gespiegelt): Goldbalken, Goldschenkel an der Maske, drei gestufte türkise Blöcke
    NODES = (0.5, 0.64, 0.84, 1.2, 1.47, 1.6)
    def wing_w(co, names):
        ax = abs(co.x)
        if ax <= NODES[0]:
            return {names[0]: 1.0}
        for i in range(len(NODES) - 1):
            if ax <= NODES[i + 1]:
                t = (ax - NODES[i]) / (NODES[i + 1] - NODES[i])
                return {names[i]: 1 - t, names[i + 1]: t}
        return {names[-1]: 1.0}
    wing = [(tslab("Fluegelbalken", P([(790, 262), (1207, 66), (1233, 93), (1228, 214), (955, 322)]), 0.04, 0.3, 0.96, dome=0.02, bevel=0.019, segs=2), "gold"),
            (tslab("Fluegelschenkel", P([(790, 250), (958, 318), (944, 390), (892, 446), (790, 420)]), 0.05, 0.29, 0.96, bevel=0.016), "gold"),
            (tslab("Fluegelstufe1", P([(930, 318), (1180, 238), (1118, 398), (880, 462)]), 0.075, 0.27, 0.97, dome=0.022, bevel=0.019, segs=2), "teal"),
            (tslab("Fluegelstufe2", P([(880, 420), (1112, 374), (1043, 528), (790, 556)]), 0.11, 0.26, 0.97, dome=0.022, bevel=0.019, segs=2), "teal"),
            (tslab("Fluegelstufe3", P([(790, 512), (1036, 504), (982, 615), (780, 660)]), 0.145, 0.25, 0.97, dome=0.02, bevel=0.019, segs=2), "teal")]
    for o, tn in wing:
        o2 = mirror_x(o, o.name + "_L")
        tag(o, lambda co: wing_w(co, ("Bone_001", "Bone_031", "Bone_030", "Bone_029", "Bone_028", "Bone_027")))
        tag(o2, lambda co: wing_w(co, ("Bone_001", "Bone_026", "Bone_025", "Bone_024", "Bone_023", "Bone_022")))
        stone += [give(o, M[tn]), give(o2, M[tn])]

    g = finish_armor(stone, plain, arm, "Maskenflieger", "Bone_001", seed=23, ao_dist=0.2)
    print("MASKENFLIEGER", len(g.data.loop_triangles), "Dreiecke")


# ---------------------------------------------------------------- Skarabäus-Krabbler

def ell_patch(name, C, R, x0, x1, a0, a1, nx=2, na=3, grow=0.0, thick=0.03, bevel=0.007, segs=1):
    """Platte auf einem Ellipsoid (Panzer): Streifen von x0 bis x1, Winkel a0..a1 in Grad von oben (positiv nach vorn);
    wenige Unterteilungen = kantige Flächen. grow: Abstand über der Fläche, thick: Stärke nach innen."""
    def pt(x, a):
        s_ = math.sqrt(max(0.0, 1 - (x / R[0]) ** 2))
        p = Vector((x, -R[1] * s_ * math.sin(RAD(a)), R[2] * s_ * math.cos(RAD(a))))
        n = Vector((p.x / R[0] ** 2, p.y / R[1] ** 2, p.z / R[2] ** 2)).normalized()
        return Vector(C) + p + n * grow
    verts, faces = [], []
    for i in range(nx + 1):
        for j in range(na + 1):
            verts.append(pt(x0 + (x1 - x0) * i / nx, a0 + (a1 - a0) * j / na))
    for i in range(nx):
        for j in range(na):
            a = i * (na + 1) + j
            faces.append([a, a + 1, a + na + 2, a + na + 1])
    bm = bmesh.new()
    vs = [bm.verts.new(v) for v in verts]
    for f in faces:
        bm.faces.new([vs[k] for k in f])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median() - Vector(C)) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    o = finish(name, bm, smooth=False)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; apply_mod(o, md)
    return harden(o, bevel, segs)


def box_along(name, a, b, w, h, taper=1.0, up=(0, 0, 1), bevel=0.006, shift=(0, 0), segs=1):
    """Block von a nach b: Breite w quer, Höhe h (entlang up), am Ende um taper verjüngt; shift verschiebt das Ende"""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector(up)).normalized(); upv = side.cross(d).normalized()
    pts = []
    for p, k, sh in ((a, 1.0, (0, 0)), (b, taper, shift)):
        for sx in (-1, 1):
            for sz in (-1, 1):
                pts.append(p + side * (sx * w / 2 * k + sh[0]) + upv * (sz * h / 2 * k + sh[1]))
    return hull(name, pts, bevel, segs)


@variante("tempel_skarabaeus", "panzerkaefer")
def skarabaeus(arm, body):
    """Skarabäus-Krabbler als eigene Figur auf dem Käferskelett: Panzer aus türkisen Platten mit goldenem Mittelsteg
    und Goldrand, vorn der goldene Kragen mit Stirnplatte; Sandsteinkopf mit geschwungenen indigoblauen Brauen und
    Kieferplatte; sechs gegliederte Beine (Sandstein mit türkiser Platte, goldene Spitze, rundes dunkles Gelenk).
    Kommentar 02.12.2026: Brauen nicht aus Blöcken, alles sanfter ineinander, Panzer etwas flacher – deshalb weite,
    runde Fasen, Teile ineinander eingelassen, Brauen als ein weicher Strang je Seite."""
    remove_body(body)
    M = tempel_tones()
    stone, plain = [], []
    C = (0.0, -0.02, 0.235); R = (0.305, 0.335, 0.365)
    B = lambda n, t=0.0: arm.matrix_world @ (arm.data.bones[n].head_local.lerp(arm.data.bones[n].tail_local, t))

    # --- Panzer: Grund knapp unter den Platten (flache Fugen statt Spalten), Goldsteg, je Seite vier türkise Platten, Goldrand
    shell = []
    under = ball("Panzergrund", C, 1.0, (R[0] * 0.985, R[1] * 0.985, R[2] * 0.985), segs=(24, 12))
    bm = bmesh.new(); bm.from_mesh(under.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z < C[2] - 0.03], context='VERTS')
    bm.to_mesh(under.data); bm.free()
    shell.append(give(under, M["teal_lo"]))
    shell.append(give(ell_patch("Mittelsteg", C, R, -0.052, 0.052, -100, 78, nx=2, na=9, grow=0.016, thick=0.035, bevel=0.014, segs=2), M["gold"]))
    for s_ in (-1, 1):
        for k, (x0, x1, a0, a1, na) in enumerate(((0.06, 0.175, -98, -21, 3), (0.06, 0.175, -19.5, 80, 4), (0.183, 0.298, -96, -21, 3), (0.183, 0.298, -19.5, 76, 4))):
            shell.append(give(ell_patch("Panzerplatte%d_%d" % (s_, k), C, R, s_ * x0, s_ * x1, a0, a1, nx=1, na=na, grow=0.009, thick=0.03, bevel=0.013, segs=2), M["teal"]))
    shell.append(give(arc_slab("Panzerrand", [(-180, C[2] + 0.04), (180, C[2] + 0.04)], [(-180, C[2] - 0.035), (180, C[2] - 0.035)], R[0] + 0.016, 0.06,
                               center=(C[0], C[1]), ey=R[1] / R[0], step=12, bevel=0.02, segs=2, straight=False), M["gold"]))
    # Unterleib: rund, die Beine wachsen ohne Spalt heraus
    shell.append(give(ball("Unterleib", (C[0], C[1], 0.16), 1.0, (0.275, 0.31, 0.115), segs=(18, 9)), M["sand_lo"]))
    # goldener Kragen vorn: zwei Schenkel, außen hoch, und die Stirnplatte mit Grat – weit gerundet, liegt am Panzer an
    fy = C[1] - R[1]                                                       # vorderster Punkt des Panzers
    collar = arc_slab("Kragen", [(-88, 0.4), (-62, 0.432), (0, 0.335), (62, 0.432), (88, 0.4)], [(-88, 0.27), (-60, 0.3), (0, 0.215), (60, 0.3), (88, 0.27)],
                      [(-88, R[0] + 0.012), (0, R[0] + 0.03), (88, R[0] + 0.012)], 0.075, center=(C[0], C[1]), ey=R[1] / R[0], step=9, bevel=0.022, segs=2, lean=-0.04,
                      mid=[(-88, (0.45, 0.022)), (0, (0.45, 0.012)), (88, (0.45, 0.022))])
    shell.append(give(collar, M["gold"]))
    plate = ridge_plate("Stirnplatte", [(0, 0, 0.395), (-0.118, 0, 0.352), (-0.1, 0, 0.255), (0, 0, 0.205), (0.1, 0, 0.255), (0.118, 0, 0.352)], (0, 3), 0.028, 0.06, bevel=0.018, segs=2)
    place(plate, loc=(0, fy - 0.036, 0), rot=(-16, 0, 0), pivot=(0, 0, 0.205))
    shell.append(give(plate, M["gold"]))
    stone += rigid(shell, "Body")

    # --- Kopf: weich gerundeter Block, Stirn unter dem Kragen; Nacken schließt zum Panzer; Brauen, Augen, Kieferplatte
    head = []
    HY = -0.475                                                           # Vorderseite des Gesichts
    outline = [(-0.17, 0.275), (0.17, 0.275), (0.208, 0.2), (0.162, 0.075), (0.078, 0.012), (-0.078, 0.012), (-0.162, 0.075), (-0.208, 0.2)]
    kopf = tslab("Kopf", outline, HY, -0.24, 1.0, bevel=0.034, segs=2, lift={0: 0.05, 1: 0.05, 2: 0.02, 7: 0.02, 4: 0.03, 5: 0.03}, dome=0.022)
    head.append(give(kopf, M["sand"]))
    head.append(give(tslab("Nacken", [(-0.2, 0.31), (0.2, 0.31), (0.23, 0.2), (0.17, 0.06), (-0.17, 0.06), (-0.23, 0.2)], -0.3, -0.12, 1.0, bevel=0.03, segs=2), M["sand_lo"]))
    head.append(give(tslab("Nasenruecken", [(-0.034, 0.2), (0.034, 0.2), (0.05, 0.098), (-0.05, 0.098)], HY - 0.03, HY + 0.05, 1.0, bevel=0.016, segs=2, lift={0: 0.022, 1: 0.022}), M["sand_hi"]))
    # (Kommentar 02.12.2026: der Mundzug deutlicher, mit Rändern wie eine Steinrüstung im Gesicht – Kieferplatte vor
    # einem breiteren Rahmen, darüber der Mund als dunkler Strich mit nach unten gezogenen Winkeln)
    head.append(give(tslab("Kieferrahmen", [(-0.088, 0.108), (0.088, 0.108), (0.112, 0.056), (0.076, -0.006), (-0.076, -0.006), (-0.112, 0.056)], HY - 0.016, HY + 0.06, 0.95, bevel=0.01, segs=2, lift={3: 0.02, 4: 0.02}), M["sand_hi"]))
    head.append(give(tslab("Kieferplatte", [(-0.066, 0.086), (0.066, 0.086), (0.088, 0.052), (0.06, 0.008), (-0.06, 0.008), (-0.088, 0.052)], HY - 0.05, HY + 0.06, 0.95, bevel=0.008, segs=2, lift={3: 0.02, 4: 0.02}), M["sand"]))
    # (Kommentar 02.12.2026, dritter: keine gezogene graue Linie, die wie ein Bart wirkt – der Mund ist nur die Kante,
    # an der die vorstehende Kieferplatte oben endet)
    bpy.context.view_layer.update()
    bvh = BVHTree.FromObject(kopf, bpy.context.evaluated_depsgraph_get())
    def on_head(x, z, last=[HY]):
        hit = bvh.ray_cast(Vector((x, -2.0, z)), Vector((0, 1, 0)))[0]
        if hit is not None:
            last[0] = hit.y
        return last[0]
    # (Kommentar 02.12.2026: Wangen glatt und gleichmäßig – die kleinen Wangenstücke sind weg; Brauen höher, damit die
    # Augen ganz zu sehen sind, und kantig wie aus Stein gehauen: ein schräger Balken, außen ein Haken nach oben)
    yb_ = on_head(0.1, 0.24)
    SK = {"socket": look("Augenhoehle", (0.1, 0.07, 0.17), rough=0.6),
          "eyeglow": look("Augenglut", (0.72, 0.46, 1.0), rough=0.25, emit=(0.6, 0.3, 1.0), strength=2.6),
          "eyecore": look("Augenkern", (0.97, 0.9, 1.0), rough=0.2, emit=(0.95, 0.85, 1.0), strength=3.2)}
    for s_ in (-1, 1):
        head.append(give(tslab("Braue%d" % s_, [(s_ * 0.022, 0.238), (s_ * 0.205, 0.312), (s_ * 0.228, 0.262), (s_ * 0.034, 0.19)], yb_ - 0.05, yb_ + 0.05, 1.0, bevel=0.006), M["brow"]))
        head.append(give(tslab("Brauenhaken%d" % s_, [(s_ * 0.166, 0.268), (s_ * 0.23, 0.258), (s_ * 0.216, 0.356), (s_ * 0.172, 0.342)], yb_ - 0.046, yb_ + 0.05, 1.0, bevel=0.006), M["brow"]))
        # (Kommentar 02.12.2026, vierter: die Augen wirkten immer noch menschlich – jetzt Steinwesen-Augen: dunkle,
        # kantige Höhle mit violett leuchtendem Stein und hellem Kern; unter der Braue liegt ein violetter Schein)
        ey = on_head(s_ * 0.105, 0.176) - 0.008
        loz = [(s_ * 0.046, 0.164), (s_ * 0.104, 0.208), (s_ * 0.168, 0.202), (s_ * 0.118, 0.138)]
        ecx = sum(q[0] for q in loz) / 4; ecz = sum(q[1] for q in loz) / 4
        inner = lambda k: [(ecx + (x - ecx) * k, ecz + (z - ecz) * k) for x, z in loz]
        eyes = [give(tslab("Augenhoehle%d" % s_, loz, ey, ey + 0.06, 1.0, bevel=0.004), SK["socket"]),
                give(tslab("Augenstein%d" % s_, inner(0.7), ey - 0.008, ey + 0.03, 1.0, bevel=0.003, dome=0.006), SK["eyeglow"]),
                give(tslab("Augenkern%d" % s_, [(x - s_ * 0.012, z) for x, z in inner(0.26)], ey - 0.017, ey + 0.01, 1.0, bevel=0.0), SK["eyecore"]),
                give(tslab("Brauenschein%d" % s_, [(s_ * 0.03, 0.2), (s_ * 0.222, 0.272), (s_ * 0.226, 0.256), (s_ * 0.036, 0.183)], yb_ - 0.034, yb_ + 0.03, 1.0, bevel=0.0), SK["eyeglow"])]
        plain += rigid(eyes, "Head")
    stone += rigid(head, "Head")

    # --- Beine: Oberteil Sandstein mit eingelassener türkiser Platte, runde dunkle Gelenke, Unterteil mit goldener Spitze
    for leg in ("FL", "FR", "ML", "MR", "BL", "BR"):
        up, lo = "Leg%s_Up" % leg, "Leg%s_Lo" % leg
        hip, knee, foot = B(up), B(up, 1.0), B(lo, 1.0)
        out = Vector((knee.x - C[0], knee.y - C[1], 0)).normalized()
        knee2 = knee + out * 0.07 + Vector((0, 0, 0.06))                    # Knie weiter außen und höher: klarer Knick, kräftige Beine
        foot2 = Vector((foot.x, foot.y, 0.0)) + out * 0.1
        d_up = (knee2 - hip).normalized(); d_lo = (foot2 - knee2).normalized()
        # (Kommentar 02.12.2026: kein Braun an den Beinen – das ganze Bein ist golden, darauf die türkise Platte)
        a = [give(box_along("Bein_oben" + leg, hip - d_up * 0.03, knee2 + d_up * 0.03, 0.118, 0.104, taper=0.95, bevel=0.026, segs=2), M["gold"]),
             give(box_along("Beinplatte" + leg, hip.lerp(knee2, 0.22) + Vector((0, 0, 0.04)), knee2 - d_up * 0.002 + Vector((0, 0, 0.04)), 0.126, 0.07, taper=0.95, bevel=0.016, segs=2), M["teal"]),
             give(ball("Knie" + leg, knee2, 0.058), M["gold"]),
             give(ball("Huefte" + leg, hip, 0.062), M["gold"])]
        stone += rigid(a, up)
        mid = knee2.lerp(foot2, 0.42)
        b = [give(box_along("Bein_unten" + leg, knee2 - d_lo * 0.02, mid + d_lo * 0.02, 0.104, 0.096, taper=0.94, up=out, bevel=0.024, segs=2), M["gold"]),
             give(box_along("Beinplatte_unten" + leg, knee2 + d_lo * 0.03 + out * 0.034, mid - d_lo * 0.002 + out * 0.034, 0.112, 0.06, taper=0.94, up=out, bevel=0.014, segs=2), M["teal"]),
             give(box_along("Fuss" + leg, mid - d_lo * 0.02, foot2, 0.112, 0.104, taper=0.5, up=out, bevel=0.024, segs=2), M["gold"])]
        stone += rigid(b, lo)

    g = finish_armor(stone, plain, arm, "Skarabaeus", "Body", seed=29, ao_dist=0.1)
    print("SKARABAEUS", len(g.data.loop_triangles), "Dreiecke")


# ---------------------------------------------------------------- Zweibeiner: Steinwächter und Tempelkoloss

def ring_along(name, a, b, r0, r1, segs=8, roll=22.5, bevel=0.008, squash=1.0):
    """kantiger Ring um eine Gliedmaße: Vieleck bei a (Radius r0) bis Vieleck bei b (Radius r1), als fester Block"""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector((0, 1, 0)))
    if side.length < 0.2:
        side = d.cross(Vector((1, 0, 0)))
    side.normalize(); dep = d.cross(side).normalized()
    pts = []
    for p, r in ((a, r0), (b, r1)):
        for k in range(segs):
            t = RAD(roll) + k * 2 * math.pi / segs
            pts.append(p + side * (r * math.cos(t)) + dep * (r * squash * math.sin(t)))
    return hull(name, pts, bevel)


def stone(T, mask, base, seed, freq=7.0, line=(0.2, 0.26, 0.28), var=0.25, keep=0.4):
    """Stein in großen, ruhigen Blöcken mit feinen dunklen Fugen (kein Leuchten); keep: Anteil der alten Schattierung"""
    Pw = T["P"]
    edge, cid = worley3(Pw, freq, seed)
    col = np.asarray(base, np.float32) * ((1 - var / 2) + var * cid)[..., None] * (0.94 + (fbm3(Pw, 25.0, seed + 3, 2)[..., None] - 0.5) * 0.12)
    paint(T, mask, col, keep_shading=keep)
    paint(T, mask * np.clip(1 - edge / 0.006, 0, 1), line, keep_shading=0.0)


def sand_body(T, R, seed):
    """Haut des Grundkörpers als Sandstein in großen, ruhigen Blöcken (wenige Fugen), ohne Flecken und Leuchten"""
    everything = np.ones(T["P"].shape[:2], np.float32)
    stone(T, everything, (0.9, 0.71, 0.46), seed, freq=3.2, line=(0.6, 0.43, 0.26), var=0.1, keep=0.12)


def part_bbox(body, prefixes):
    """Ausdehnung (Welt) der Körperteile, die überwiegend an Knochen mit diesen Namensanfängen hängen"""
    gn = {g.index: g.name for g in body.vertex_groups}
    mw = body.matrix_world
    pts = [mw @ v.co for v in body.data.vertices if sum(g.weight for g in v.groups if gn[g.group].startswith(tuple(prefixes))) > 0.5]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return lo, hi


def cut_part(body, prefixes):
    """Körperteile entfernen, die überwiegend an Knochen mit diesen Namensanfängen hängen (ein eigener Block ersetzt sie)"""
    gn = {g.index: g.name for g in body.vertex_groups}
    kill = [v.index for v in body.data.vertices if sum(g.weight for g in v.groups if gn[g.group].startswith(tuple(prefixes))) > 0.5]
    bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in kill], context='VERTS')
    bm.to_mesh(body.data); bm.free(); body.data.update()


def block_fist(name, wrist, d, M, size=0.2):
    """Faust (Kommentar 02.12.2026: plastisch statt Block): gewölbter Handrücken, runde Fingerglieder mit Knöcheln,
    Daumen zur Körpermitte; d = Richtung der Hand, size = Breite über die Knöchel"""
    ax = Vector(d).normalized()
    side_v, fwd, inner_sign = fist_frame(ax, 1.0 if wrist.x > 0 else -1.0)   # Daumen vorn, Handfläche zum Körper
    # (Kommentar 02.12.2026: kleiner und kantig wie in der Vorlage, nicht menschlich – Steinfaust aus Blöcken)
    return stone_fist_parts(name, wrist - ax * size * 0.1, ax, side_v, fwd, inner_sign, size * 0.56, M["sand"], M["sand_hi"])


def block_boot(name, lo, hi, M, grow=0.02):
    """Fuß (Kommentar 02.12.2026: plastisch statt Block): runde Kappe mit drei gewölbten Zehen über dem alten Fuß"""
    g = Vector((grow, grow * 1.5, 0))
    return [soft_boot(name, Vector(lo) - g, Vector(hi) + Vector((grow, grow, grow)), M["sand"])]


@variante("tempel_waechter", "brecher")
def steinwaechter(arm, body):
    """Steinwächter: der Körper bleibt (Form passt laut Kommentar), die Rüstung ist neu und breiter: große
    Schulterplatten (Türkis auf Goldrahmen), Brustschild als türkises T mit Goldrahmen, Goldgürtel mit Schurz,
    breite Armschienen (Sandstein, Türkis, Gold), Knieblock, Schienbeinplatte und Knöchelband; eigener kantiger Kopf
    mit Goldkamm, türkisen Helmfeldern, indigoblauen Brauen und Blockschnauze."""
    M = tempel_tones()
    T = texels(body); R = regions(T, arm)
    sand_body(T, R, 321)
    commit(T, strength=1.0)
    cut_head(body)
    fix_elbows(arm, extra=22.0, lo=38.0, hi=88.0, inward=38.0)             # Arme beim Laufen nach vorn innen statt nach außen (Kommentar 02.12.2026)
    foot_box = {side: part_bbox(body, ("mixamorig:%sFoot" % side, "mixamorig:%sToe" % side)) for side in ("Left", "Right")}
    cut_hands(body)
    cut_part(body, ("mixamorig:LeftFoot", "mixamorig:LeftToe", "mixamorig:RightFoot", "mixamorig:RightToe"))
    W = px_map(645, 1290, 0.00141)                      # Bildpunkte der Vorlage (Ausschnitt 1290 × 1350) -> Modell
    xz = lambda p: (W(p[0], p[1]).x, W(p[0], p[1]).z)
    P = lambda pts: [xz(p) for p in pts]
    B = lambda n, t=0.0: arm.matrix_world @ (arm.data.bones["mixamorig:" + n].head_local.lerp(arm.data.bones["mixamorig:" + n].tail_local, t))
    stone_, plain = [], []

    # --- Kopf (Kommentar 02.12.2026: der Kopf sitzt auf einem kleinen Hals und kommt nach vorn heraus; Steinform mit
    #     klaren Kanten: Gesichtsblock, Wangenkanten, Nasenrücken, Schnauze mit Kinn; Mund als Strich mit nach unten
    #     gezogenen Winkeln; Helmseiten straff am Kopf)
    head = []
    HF = -0.25
    head.append(give(tslab("Gesicht", [(-0.15, 1.58), (0.15, 1.58), (0.175, 1.47), (0.14, 1.39), (-0.14, 1.39), (-0.175, 1.47)], HF, 0.2, 0.9, bevel=0.012, lift={0: 0.04, 1: 0.04}), M["sand"]))
    # (Kommentar 02.12.2026: Mund nicht rund wie bei einem Affen, sondern Steinform mit Ecken – flache Oberlippe und
    # ein kantiger Kieferblock wie in der Vorlage, ohne Wölbung, Kanten nur knapp gebrochen)
    head.append(give(tslab("Oberlippe", [(-0.048, 1.452), (0.048, 1.452), (0.07, 1.412), (-0.07, 1.412)], HF - 0.04, HF + 0.03, 0.97, bevel=0.004), M["sand"]))
    # (Kommentar 02.12.2026, dritter: keine gezogene Linie – der Mund ist die Kante, an der der vorstehende Kiefer oben
    # endet: in der Mitte waagerecht, zu den Seiten kantig nach unten)
    head.append(give(tslab("Kiefer", [(-0.05, 1.404), (0.05, 1.404), (0.1, 1.364), (0.072, 1.312), (-0.072, 1.312), (-0.1, 1.364)], HF - 0.07, HF + 0.03, 0.96, bevel=0.003,
                           lift={3: 0.022, 4: 0.022}), M["sand_hi"]))
    head.append(give(tslab("Nasenruecken", [(-0.026, 1.505), (0.026, 1.505), (0.042, 1.452), (-0.042, 1.452)], HF - 0.09, HF + 0.02, 0.95, bevel=0.008, lift={0: 0.03, 1: 0.03}), M["sand_hi"]))
    for o in both(tslab("Wangenkante_R", [(0.05, 1.45), (0.168, 1.462), (0.16, 1.408), (0.1, 1.4)], HF - 0.03, HF + 0.04, 0.97, bevel=0.008)):
        head.append(give(o, M["sand_hi"]))
    for o in both(tslab("Helmseite_R", [(0.135, 1.625), (0.225, 1.6), (0.255, 1.51), (0.225, 1.43), (0.15, 1.45)], HF + 0.04, 0.22, 0.92, bevel=0.008)):
        head.append(give(o, M["sand_hi"]))
    for o in both(hull("Helmfeld_R", [(0.065, HF + 0.02, 1.6), (0.19, HF + 0.07, 1.585), (0.215, 0.16, 1.6), (0.065, 0.2, 1.62), (0.065, HF + 0.04, 1.685), (0.15, HF + 0.09, 1.665), (0.16, 0.15, 1.68), (0.065, 0.18, 1.71)], bevel=0.01)):
        head.append(give(o, M["teal"]))
    crest = [(-0.09, HF - 0.03, 1.775), (0.09, HF - 0.03, 1.775), (0.056, HF - 0.045, 1.5), (-0.056, HF - 0.045, 1.5), (0, HF - 0.075, 1.79), (0, HF - 0.08, 1.49),
             (-0.075, 0.22, 1.74), (0.075, 0.22, 1.74), (-0.05, 0.24, 1.5), (0.05, 0.24, 1.5), (0, 0.0, 1.81)]
    head.append(give(hull("Helmkamm", crest, bevel=0.012), M["gold"]))
    for o in both(tslab("Braue_R", [(0.02, 1.512), (0.036, 1.468), (0.18, 1.535), (0.168, 1.585)], HF - 0.055, HF + 0.03, 1.0, bevel=0.007)):
        head.append(give(o, M["brow"]))
    for s_ in (-1, 1):
        head += eye("Auge%d" % s_, (s_ * 0.09, HF + 0.004, 1.468), (0, -1, 0), 0.043, M, look_in=0.3, look_down=0.05, squash=0.4, iris=0.66, segs=(14, 8))
    bpy.context.view_layer.update()
    for o in head:                                                         # Kopf nach vorn und oben: Kinn vor dem Kragen, darunter der Hals
        o.data.transform(o.matrix_world); o.matrix_world = Matrix()
        place(o, loc=(0, -0.095, 0.055), pivot=(0, 0.0, 1.3), scale=(1.0, 1.0, 1.0))
    head.append(give(tslab("Hals", [(-0.125, 1.47), (0.125, 1.47), (0.15, 1.24), (-0.15, 1.24)], -0.25, 0.2, 1.0, bevel=0.012), M["joint"]))
    plain += rigid([o for o in head if not o.data.materials[0].name.startswith("Ton_")], "mixamorig:Head")
    stone_ += rigid([o for o in head if o.data.materials[0].name.startswith("Ton_")], "mixamorig:Head")

    # --- Schulterplatten: Goldblock, darauf und außen der türkise Block, unten und innen goldene Bänder
    yc = B("LeftArm").y
    for s_, side in ((1, "Left"), (-1, "Right")):
        pieces = [(tslab("Schulter_Gold", P([(815, 312), (890, 187), (968, 202), (1175, 386), (1175, 456), (965, 522)]), yc - 0.235, yc + 0.27, 0.94, bevel=0.014), "gold"),
                  (tslab("Schulter_Tuerkis", P([(922, 326), (966, 204), (1130, 232), (1178, 376), (1050, 400), (986, 440)]), yc - 0.27, yc + 0.3, 0.95, bevel=0.03, segs=2, dome=0.03, dome_back=0.03), "teal"),
                  (tslab("Schulter_Band", P([(962, 442), (1050, 402), (1186, 376), (1186, 462), (966, 530)]), yc - 0.285, yc + 0.31, 0.97, bevel=0.012), "gold"),
                  (tslab("Schulter_Innen", P([(806, 314), (886, 178), (972, 196), (912, 336)]), yc - 0.26, yc + 0.29, 0.95, bevel=0.012), "gold")]
        for o, tn in pieces:
            place(o, loc=(-0.015, 0, -0.035), pivot=tuple(B("LeftArm")), scale=(0.82, 0.84, 0.8))      # kleiner: liegt auf der Schulter auf
            if s_ < 0:
                q = mirror_x(o, o.name + "_R"); bpy.data.objects.remove(o, do_unlink=True); o = q
            stone_ += rigid([give(o, M[tn])], "mixamorig:%sShoulder" % side)

    # --- Brust: Sandsteinkragen, türkises T mit Goldrahmen um den Steg; Rückenplatte
    chest = [give(tslab("Kragen", P([(468, 316), (822, 316), (882, 396), (645, 448), (408, 396)]), -0.335, 0.05, 0.92, bevel=0.014, lift={3: -0.03}), M["sand"]),
             give(tslab("Brust_Balken", P([(424, 404), (645, 452), (866, 404), (854, 474), (738, 524), (552, 524), (436, 474)]), -0.365, 0.0, 0.92, bevel=0.012, lift={1: -0.03, 4: 0.02, 5: 0.02}), M["teal"]),
             give(tslab("Brust_Steg", P([(574, 500), (716, 500), (708, 644), (582, 644)]), -0.35, 0.0, 0.95, bevel=0.01, lift={2: 0.055, 3: 0.055}), M["teal"]),
             give(tslab("Brustrahmen_unten", P([(560, 628), (730, 628), (742, 694), (548, 694)]), -0.325, 0.0, 0.95, bevel=0.01, lift={2: 0.03, 3: 0.03}), M["gold"]),
             give(tslab("Ruecken_Rahmen", P([(450, 400), (840, 400), (800, 600), (490, 600)]), 0.26, 0.345, 0.93, bevel=0.012), M["gold"]),
             give(tslab("Ruecken_Feld", P([(490, 430), (800, 430), (770, 570), (520, 570)]), 0.33, 0.365, 0.95, bevel=0.01), M["teal"])]
    for o in both(tslab("Brustrahmen_R", P([(768, 536), (712, 516), (700, 640), (748, 692)]), -0.375, 0.0, 0.95, bevel=0.01, lift={2: 0.045, 3: 0.05})):
        chest.append(give(o, M["gold"]))
    # Bogen vom Brustpanzer hinauf zu den Schultern (Kommentar 02.12.2026): ein durchgehender goldener Schwung
    chest.append(give(soft_band("Brustbogen", [(-0.4, 1.47), (-0.33, 1.36), (-0.2, 1.27), (0.0, 1.225), (0.2, 1.27), (0.33, 1.36), (0.4, 1.47)],
                                [0.03, 0.045, 0.05, 0.055, 0.05, 0.045, 0.03], 0.07, -0.3), M["gold"]))
    stone_ += rigid(chest, "mixamorig:Spine2")

    # --- Gürtel und Schurz
    belt = [give(arc_slab("Guertel", [(-180, 0.875), (180, 0.875)], [(-180, 0.785), (180, 0.785)], [(-180, 0.27), (-90, 0.3), (0, 0.285), (90, 0.3), (180, 0.27)], 0.06,
                          center=(0, 0.0), ey=1.0, step=22.5, bevel=0.01, straight=False), M["gold"]),
            give(tslab("Schurz", P([(580, 700), (710, 700), (726, 872), (645, 950), (564, 872)]), -0.31, -0.2, 0.96, bevel=0.012, lift={2: 0.03, 3: 0.05, 4: 0.03}), M["gold"]),
            give(tslab("Schurzfeld", P([(600, 722), (690, 722), (702, 862), (645, 916), (588, 862)]), -0.325, -0.25, 0.97, bevel=0.008, lift={2: 0.03, 3: 0.048, 4: 0.03}), M["teal"])]
    stone_ += rigid(belt, "mixamorig:Hips")

    # --- Armschienen und Beinschienen
    for side in ("Left", "Right"):
        e, w = B(side + "ForeArm"), B(side + "ForeArm", 1.0)
        # (Kommentar 02.12.2026: Armschienen wie in der Vorlage – ein kantiger Steinblock, der zum Handgelenk breiter
        # wird, davor ein türkises und ein goldenes Band als Stulpe; die Faust ist größer)
        fa = [give(box_along("Armschiene_Stein" + side, e.lerp(w, -0.04), e.lerp(w, 0.52), 0.25, 0.25, taper=1.22, bevel=0.02, segs=2), M["sand"]),
              give(box_along("Armschiene_Tuerkis" + side, e.lerp(w, 0.46), e.lerp(w, 0.76), 0.33, 0.33, taper=1.02, bevel=0.022, segs=2), M["teal"]),
              give(box_along("Armschiene_Gold" + side, e.lerp(w, 0.72), e.lerp(w, 1.04), 0.36, 0.36, taper=0.97, bevel=0.022, segs=2), M["gold"]),
              give(ring_along("Ellbogen" + side, e.lerp(w, -0.12), e.lerp(w, 0.08), 0.13, 0.15, bevel=0.01), M["joint"])]
        stone_ += rigid(fa, "mixamorig:%sForeArm" % side)
        hd = B(side + "HandMiddle1") - w
        stone_ += rigid(block_fist("Faust" + side, w + hd.normalized() * 0.03, hd, M, size=0.3), "mixamorig:%sHand" % side)
        stone_ += rigid(block_boot("Fuss" + side, foot_box[side][0], foot_box[side][1], M), "mixamorig:%sFoot" % side)
        k, a = B(side + "Leg"), B(side + "Leg", 1.0)
        lg = [give(ring_along("Schienbein_Tuerkis" + side, k.lerp(a, 0.1), k.lerp(a, 0.62), 0.165, 0.175, bevel=0.012), M["teal"]),
              give(ring_along("Knoechel_Gold" + side, k.lerp(a, 0.62), k.lerp(a, 0.9), 0.19, 0.19, bevel=0.012), M["gold"]),
              give(hull("Knieblock" + side, [k + Vector(v) for v in ((-0.1, -0.2, 0.07), (0.1, -0.2, 0.07), (-0.075, -0.215, -0.03), (0.075, -0.215, -0.03),
                                                                    (-0.11, -0.06, 0.085), (0.11, -0.06, 0.085), (-0.1, -0.06, -0.05), (0.1, -0.06, -0.05))], bevel=0.012), M["gold"])]
        stone_ += rigid(lg, "mixamorig:%sLeg" % side)

    g = finish_armor(stone_, plain, arm, "Waechter_Ruestung", "mixamorig:Spine2", seed=31, ao_dist=0.15)
    print("STEINWAECHTER Rüstung", len(g.data.loop_triangles), "Dreiecke, Körper", sum(len(p.vertices) - 2 for p in body.data.polygons))


def narrow_waist(body, z_lo, z_mid, z_hi, scale, yc=0.1):
    """Rumpf um die Taille enger machen (dicke Brust, schlankere Hüfte): bei z_mid auf scale der Breite, zu z_lo und
    z_hi hin weich auslaufend; Arme bleiben, wie sie sind"""
    keep = {g.index for g in body.vertex_groups if "Arm" in g.name or "Hand" in g.name}
    mw = body.matrix_world; inv = mw.inverted()
    for v in body.data.vertices:
        p = mw @ v.co
        if not (z_lo < p.z < z_hi):
            continue
        w_arm = sum(g.weight for g in v.groups if g.group in keep)
        t = (p.z - z_lo) / (z_mid - z_lo) if p.z < z_mid else (z_hi - p.z) / (z_hi - z_mid)
        t = t * t * (3 - 2 * t)
        f = 1.0 - (1.0 - scale) * t * max(0.0, 1.0 - w_arm)
        p.x *= f; p.y = yc + (p.y - yc) * f
        v.co = inv @ p
    body.data.update()


def stone_fist(name, wrist, d, M, size=0.2):
    """kantige Steinfaust mit weich gebrochenen Kanten (für den Tempelkoloss: Steinblöcke wie in der Vorlage):
    Handblock, drei Fingerglieder mit Fugen, Daumenblock"""
    d = Vector(d).normalized()
    parts = [give(box_along(name + "_Hand", wrist - d * 0.02, wrist + d * size * 0.62, size, size * 0.95, taper=1.05, up=(0, 1, 0), bevel=0.024, segs=2), M["sand"])]
    for k in range(2):
        a0 = wrist + d * size * (0.6 + 0.2 * k)
        parts.append(give(box_along("%s_Finger%d" % (name, k), a0, a0 + d * size * 0.2, size * (1.08 - 0.03 * k), size * (1.03 - 0.05 * k), taper=0.97, up=(0, 1, 0), bevel=0.016, segs=2), M["sand_hi"]))
    inner = Vector((-1.0 if wrist.x > 0 else 1.0, -0.6, 0.0))              # Daumen innen vorn an der Faust, liegt an
    inner = (inner - d * inner.dot(d)).normalized()
    th = wrist + d * size * 0.42 + inner * size * 0.5
    parts.append(give(box_along(name + "_Daumen", th - d * size * 0.26, th + d * size * 0.42, size * 0.4, size * 0.34, taper=0.85, up=tuple(inner), bevel=0.02, segs=2), M["sand_hi"]))
    return parts


def stone_boot(name, lo, hi, M, grow=0.02):
    """kantiger Steinfuß mit weich gebrochenen Kanten: hinten hoch, vorn flach abgeschrägt, breite Sohle"""
    x0, x1 = lo.x - grow, hi.x + grow; y0, y1 = lo.y - grow * 1.5, hi.y + grow
    zt = min(hi.z, 0.2) + grow; ym = y1 - (y1 - y0) * 0.42
    pts = [(x0, y0, 0.0), (x1, y0, 0.0), (x0, y1, 0.0), (x1, y1, 0.0), (x0 + 0.02, y1 - 0.01, zt), (x1 - 0.02, y1 - 0.01, zt), (x0 + 0.02, ym, zt), (x1 - 0.02, ym, zt),
           (x0 + 0.01, y0, zt * 0.4), (x1 - 0.01, y0, zt * 0.4)]
    sole = [(x, y, z) for x in (x0 - grow, x1 + grow) for y in (y0 - grow, y1 + grow) for z in (0.0, 0.05)]
    return [give(hull(name, pts, bevel=0.024), M["sand"]), give(hull(name + "_Sohle", sole, bevel=0.016), M["sand_lo"])]


@variante("tempel_koloss", "koloss")
def tempelkoloss(arm, body):
    """Tempelkoloss (Boss): breiter und blockiger als bisher. Eigener kantiger Kopf mit goldener Krone (breiter Balken,
    Fächer mit Grat in der Mitte), indigoblauen Brauen, Wangenblöcken und Blockschnauze; große Schulterplatten (Türkis
    auf Gold), türkises Halsband, goldener Brustblock, türkiser Steg, Goldgürtel mit Schurz; dicke Armschienen (Gold
    und Türkis), Blockfäuste, Schienbeinblöcke mit türkisem Band, Blockfüße."""
    M = tempel_tones()
    T = texels(body); R = regions(T, arm)
    sand_body(T, R, 331)
    commit(T, strength=1.0)
    reshape_arms(arm, body)
    fix_elbows(arm)
    cut_hands(body)
    cut_head(body)
    # (Kommentar 02.12.2026: dicke Brust, schlankere Hüfte wie in der Vorlage; Arme, Beine und Armschienen kantig
    # wie Steinblöcke statt rund; der Gürtel sticht heraus)
    def waist_size():
        gn = {g.index: g.name for g in body.vertex_groups}
        pts = [body.matrix_world @ v.co for v in body.data.vertices
               if sum(g.weight for g in v.groups if any(k in gn[g.group] for k in ("Arm", "Hand"))) < 0.3]      # (die Schulterknochen halten beim Koloss auch den Rumpf)
        pts = [q for q in pts if 0.66 < q.z < 1.0]                       # der Rumpf hat wenige, große Flächen
        return max(abs(q.x) for q in pts), min(q.y for q in pts), max(q.y for q in pts)
    hx0 = waist_size()[0]
    narrow_waist(body, 0.5, 0.86, 1.15, min(1.0, 0.27 / hx0))               # Taille auf die Breite der Vorlage
    hx, wy0, wy1 = waist_size()
    print("TAILLE vorher %.3f, jetzt %.3f, Tiefe %.3f..%.3f" % (hx0, hx, wy0, wy1))
    foot_box = {"Left": part_bbox(body, ("mixamorig:LeftFoot", "mixamorig:LeftToe", "Bone_005")), "Right": part_bbox(body, ("mixamorig:RightFoot", "mixamorig:RightToe", "Bone_011"))}
    cut_part(body, ("mixamorig:LeftFoot", "mixamorig:LeftToe", "mixamorig:RightFoot", "mixamorig:RightToe", "Bone_005", "Bone_011"))
    W = px_map(740, 1380, 0.0013)                       # Bildpunkte der Vorlage (Ausschnitt 1287 × 1400) -> Modell
    xz = lambda p: (W(p[0], p[1]).x, W(p[0], p[1]).z)
    P = lambda pts: [xz(p) for p in pts]
    B = lambda n, t=0.0: arm.matrix_world @ (arm.data.bones["mixamorig:" + n].head_local.lerp(arm.data.bones["mixamorig:" + n].tail_local, t))
    stone_, plain = [], []

    # --- Kopf mit Krone
    head = []
    HF = -0.34
    # (Kommentar 02.12.2026: die Gesichtszüge wirkten wie zusammengesetzte Blöcke – Gesicht, Wangen, Schnauze und
    # Brauenwulst sind jetzt zu einer weich geformten Fläche verschmolzen)
    face_parts = [tslab("Gesicht", [(-0.2, 1.54), (0.2, 1.54), (0.218, 1.45), (0.165, 1.34), (-0.165, 1.34), (-0.218, 1.45)], HF, 0.28, 0.92, bevel=0.014, lift={0: 0.03, 1: 0.03}),
                  tslab("Schnauze", [(-0.05, 1.462), (0.05, 1.462), (0.09, 1.42), (0.08, 1.338), (-0.08, 1.338), (-0.09, 1.42)], HF - 0.065, HF + 0.05, 0.95, bevel=0.01, lift={0: 0.025, 1: 0.025}),
                  tslab("Brauenwulst", [(-0.19, 1.555), (0.19, 1.555), (0.17, 1.5), (0.0, 1.47), (-0.17, 1.5)], HF - 0.03, HF + 0.06, 0.96, bevel=0.012)]
    face_parts += both(tslab("Wange_R", [(0.118, 1.49), (0.225, 1.475), (0.22, 1.385), (0.13, 1.395)], HF - 0.035, HF + 0.08, 0.97, bevel=0.01))
    head.append(soft_merge("Gesicht", face_parts, M["sand"], voxel=0.012, smooth=5, tris=2000))
    # (Kommentar 02.12.2026: Mund nicht als gezogene Linie, sondern als Kante im Stein – der Kieferblock steht vor,
    # seine Oberkante ist in der Mitte waagerecht und zieht zu den Seiten kantig nach unten)
    head.append(give(tslab("Kiefer", [(-0.05, 1.398), (0.05, 1.398), (0.096, 1.356), (0.074, 1.326), (-0.074, 1.326), (-0.096, 1.356)], HF - 0.082, HF, 0.96, bevel=0.004,
                           lift={3: 0.02, 4: 0.02}), M["sand"]))
    for o in both(tslab("Braue_R", [(0.012, 1.508), (0.03, 1.47), (0.175, 1.522), (0.165, 1.565)], HF - 0.055, HF + 0.03, 1.0, bevel=0.009)):
        head.append(give(o, M["brow"]))
    head.append(give(tslab("Kronenbalken", [(-0.335, 1.66), (0.335, 1.66), (0.345, 1.61), (0.255, 1.535), (-0.255, 1.535), (-0.345, 1.61)], HF - 0.04, 0.3, 0.94, bevel=0.016, segs=2), M["gold"]))
    fan = [(-0.135, HF - 0.07, 1.755), (0.135, HF - 0.07, 1.755), (0.055, HF - 0.075, 1.505), (-0.055, HF - 0.075, 1.505), (0, HF - 0.115, 1.77), (0, HF - 0.11, 1.5),
           (-0.11, 0.12, 1.74), (0.11, 0.12, 1.74), (-0.08, 0.12, 1.6), (0.08, 0.12, 1.6), (0, 0.02, 1.785)]
    head.append(give(hull("Kronenfaecher", fan, bevel=0.014), M["gold"]))
    head.append(give(tslab("Hals", [(-0.19, 1.36), (0.19, 1.36), (0.22, 1.22), (-0.22, 1.22)], -0.2, 0.3, 1.0, bevel=0.012), M["joint"]))
    for s_ in (-1, 1):
        head += eye("Auge%d" % s_, (s_ * 0.078, HF + 0.004, 1.476), (0, -1, 0), 0.038, M, look_in=0.3, look_down=0.05, squash=0.4, iris=0.66, segs=(14, 8))
    bpy.context.view_layer.update()
    for o in head:                                                         # Kopf im Ganzen etwas größer und höher (Kinn frei über dem Kragen)
        o.data.transform(o.matrix_world); o.matrix_world = Matrix()
        place(o, loc=(0, 0, 0.015), pivot=(0, 0.0, 1.3), scale=(1.14, 1.1, 1.14))
    plain += rigid([o for o in head if not o.data.materials[0].name.startswith("Ton_")], "mixamorig:Head")
    stone_ += rigid([o for o in head if o.data.materials[0].name.startswith("Ton_")], "mixamorig:Head")

    # --- Schulterplatten (in der Vorlage links im Bild = rechte Körperseite; gespiegelt für links)
    yc = B("LeftArm").y
    for s_, side in ((-1, "Right"), (1, "Left")):
        pieces = [(tslab("Schulter_Gold", P([(66, 352), (118, 296), (326, 176), (472, 202), (554, 246), (558, 312), (390, 550), (226, 470)]), yc - 0.3, yc + 0.34, 0.94, bevel=0.016, segs=2), "gold"),
                  (tslab("Schulter_Tuerkis", P([(96, 298), (318, 168), (466, 250), (362, 434), (268, 408), (160, 332)]), yc - 0.335, yc + 0.375, 0.95, bevel=0.018, segs=2), "teal"),
                  (tslab("Schulter_Band", P([(60, 352), (166, 330), (268, 410), (362, 436), (394, 556), (222, 474)]), yc - 0.35, yc + 0.39, 0.97, bevel=0.014), "gold")]
        for o, tn in pieces:
            place(o, loc=(0.03, 0, -0.04), pivot=tuple(B("RightArm")), scale=(0.8, 0.84, 0.8))            # kleiner: liegt am Körper an
            if s_ > 0:
                q = mirror_x(o, o.name + "_L"); bpy.data.objects.remove(o, do_unlink=True); o = q
            stone_ += rigid([give(o, M[tn])], "mixamorig:%sShoulder" % side)

    # --- Brust: türkises Halsband, goldener Brustblock, Steg mit Sandsteinrahmen; Rückenplatte
    cy = 0.1                                                               # Körperachse (der Koloss ist nach hinten ausladend)
    chest = [give(arc_slab("Halsband", [(-80, 1.37), (0, 1.3), (80, 1.37)], [(-80, 1.28), (0, 1.205), (80, 1.28)], [(-80, 0.4), (0, 0.5), (80, 0.4)], 0.08,
                           center=(0, cy), step=10, bevel=0.012), M["teal"]),
             give(arc_slab("Kragenstein", [(-80, 1.46), (0, 1.4), (80, 1.46)], [(-80, 1.36), (0, 1.29), (80, 1.36)], [(-80, 0.37), (0, 0.46), (80, 0.37)], 0.1,
                           center=(0, cy), step=10, bevel=0.012), M["sand_hi"]),
             give(tslab("Brustblock", P([(664, 378), (812, 378), (808, 548), (668, 548)]), -0.5, -0.2, 0.96, bevel=0.014, segs=2, lift={2: 0.03, 3: 0.03}), M["gold"]),
             give(tslab("Stegrahmen", P([(618, 548), (866, 548), (822, 772), (662, 772)]), -0.46, -0.1, 0.96, bevel=0.012, lift={2: 0.2, 3: 0.2}), M["sand_hi"]),
             give(tslab("Steg", P([(684, 558), (800, 558), (786, 770), (698, 770)]), -0.475, -0.2, 0.97, bevel=0.01, lift={2: 0.2, 3: 0.2}), M["teal"]),
             give(tslab("Ruecken_Rahmen", P([(520, 380), (960, 380), (900, 640), (580, 640)]), 0.5, 0.63, 0.93, bevel=0.014), M["gold"]),
             give(tslab("Ruecken_Feld", P([(570, 420), (910, 420), (860, 600), (620, 600)]), 0.6, 0.655, 0.95, bevel=0.012), M["teal"])]
    stone_ += rigid(chest, "mixamorig:Spine2")

    # --- Gürtel mit Schließe und Schurz
    rs, rf, rb = hx + 0.04, (cy - wy0) + 0.04, (wy1 - cy) + 0.04          # Gürtel liegt rundum knapp über der Taille
    belt = [give(arc_slab("Guertel", [(-180, 0.93), (180, 0.93)], [(-180, 0.76), (180, 0.76)], [(-180, rb), (-90, rs), (0, rf), (90, rs), (180, rb)], 0.1,
                          center=(0, cy), step=22.5, bevel=0.014, straight=False), M["gold"])]
    yb = cy - rf - 0.045                                                    # Vorderseite des Gürtels
    belt += [give(tslab("Schliesse", P([(634, 752), (846, 752), (856, 836), (800, 878), (680, 878), (624, 836)]), yb - 0.05, yb + 0.12, 0.96, bevel=0.014), M["gold"]),
             give(tslab("Schurz", P([(642, 830), (838, 830), (792, 1068), (688, 1068)]), yb - 0.02, yb + 0.1, 0.96, bevel=0.014, lift={2: 0.06, 3: 0.06}), M["gold"]),
             give(tslab("Schurzfeld", P([(690, 866), (790, 866), (766, 1022), (714, 1022)]), yb - 0.038, yb + 0.04, 0.97, bevel=0.008, lift={2: 0.05, 3: 0.05}), M["teal"])]
    stone_ += rigid(belt, "mixamorig:Hips")

    # --- Armschienen, Blockfäuste, Schienbeinblöcke, Blockfüße
    for side in ("Left", "Right"):
        e, w = B(side + "ForeArm"), B(side + "ForeArm", 1.0)
        # (Kommentar 02.12.2026: nicht rund, sondern Steinblöcke wie in der Vorlage – der Unterarm ist ein kantiger
        # Block, der zum Handgelenk breiter wird; darum liegen ein goldenes und ein türkises Band als Stulpe)
        # (Kommentar 02.12.2026: Armschienen kleiner – die Bänder sind nur wenig breiter als die Faust und überragen sie nicht)
        fa = [give(box_along("Armschiene_Stein" + side, e.lerp(w, -0.12), e.lerp(w, 0.6), 0.3, 0.3, taper=1.22, bevel=0.022, segs=2), M["sand"]),
              give(box_along("Armschiene_Gold" + side, e.lerp(w, 0.56), e.lerp(w, 0.8), 0.405, 0.405, taper=1.0, bevel=0.022, segs=2), M["gold"]),
              give(box_along("Armschiene_Tuerkis" + side, e.lerp(w, 0.78), e.lerp(w, 1.0), 0.385, 0.385, taper=0.96, bevel=0.022, segs=2), M["teal"])]
        stone_ += rigid(fa, "mixamorig:%sForeArm" % side)
        hd = (w - e).normalized()
        # (Kommentar 02.12.2026: nicht nur Blöcke, sondern eine Steinfaust – Handblock, vier eingeklappte Fingerblöcke, Daumen)
        fsv, ffw, fin = fist_frame(hd, 1.0 if side == "Left" else -1.0, front=(0, 0, 1))
        stone_ += rigid(stone_fist_parts("Faust" + side, w + hd * 0.02, hd, fsv, ffw, fin, 0.19, M["sand"], M["sand_hi"]), "mixamorig:%sHand" % side)
        # Beine: Schienbeinblock (unten breiter), Knieblock obenauf, türkises Band unten herum, großer Blockfuß mit Schräge
        sx = 1.0 if side == "Left" else -1.0
        Q = lambda pts: [(sx * x, y, z) for x, y, z in pts]
        def frustum_pts(z0, z1, grow=0.0):
            out = []
            for z in (z0, z1):
                t = (0.47 - z) / 0.39
                xa, xb = 0.1 + (0.085 - 0.1) * t - grow, 0.45 + (0.58 - 0.45) * t + grow
                ya, yb_ = -0.19 + (-0.27 + 0.19) * t - grow, 0.24 + (0.30 - 0.24) * t + grow
                out += [(xa, ya, z), (xb, ya, z), (xa, yb_, z), (xb, yb_, z)]
            return out
        lg = [give(hull("Schienbein_Stein" + side, Q(frustum_pts(0.47, 0.08)), bevel=0.02, segs=2), M["sand"]),
              give(hull("Schienbein_Tuerkis" + side, Q(frustum_pts(0.31, 0.17, grow=0.022)), bevel=0.016, segs=2), M["teal"]),
              give(hull("Knieblock" + side, Q([(0.15, -0.29, 0.35), (0.4, -0.29, 0.35), (0.18, -0.27, 0.56), (0.37, -0.27, 0.56),
                                               (0.15, -0.02, 0.35), (0.4, -0.02, 0.35), (0.18, -0.04, 0.57), (0.37, -0.04, 0.57)]), bevel=0.02, segs=2), M["sand_hi"])]
        stone_ += rigid(lg, "mixamorig:%sLeg" % side)
        # Oberschenkelblock: kommt schräg unter dem Gürtel hervor und sitzt auf dem Schienbeinblock
        th_ = [give(hull("Schenkelblock" + side, Q([(0.05, -0.2, 0.66), (0.3, -0.2, 0.66), (0.05, 0.3, 0.66), (0.3, 0.3, 0.66),
                                                   (0.11, -0.24, 0.42), (0.44, -0.24, 0.42), (0.11, 0.3, 0.42), (0.44, 0.3, 0.42)]), bevel=0.02, segs=2), M["sand"])]
        stone_ += rigid(th_, "mixamorig:%sUpLeg" % side)
        ft = [give(hull("Fuss" + side, Q([(0.1, -0.58, 0.0), (0.62, -0.58, 0.0), (0.1, 0.27, 0.0), (0.62, 0.27, 0.0),
                                          (0.14, -0.56, 0.1), (0.58, -0.56, 0.1), (0.16, -0.2, 0.215), (0.56, -0.2, 0.215),
                                          (0.16, 0.23, 0.215), (0.56, 0.23, 0.215)]), bevel=0.022, segs=2), M["sand_hi"])]
        # (Kommentar 02.12.2026: kleine Stufen am Fuß – Zehenstufe vorn, Sockelstufe innen und an der Ferse, Spannplatte)
        ft += [give(hull("Zehenstufe" + side, Q([(0.085, -0.64, 0.0), (0.635, -0.64, 0.0), (0.085, -0.4, 0.0), (0.635, -0.4, 0.0),
                                                 (0.1, -0.63, 0.06), (0.62, -0.63, 0.06), (0.1, -0.4, 0.075), (0.62, -0.4, 0.075)]), bevel=0.014, segs=2), M["sand"]),
               give(hull("Sockelstufe" + side, Q([(0.045, -0.36, 0.0), (0.2, -0.36, 0.0), (0.045, 0.32, 0.0), (0.2, 0.32, 0.0),
                                                  (0.06, -0.34, 0.11), (0.2, -0.34, 0.11), (0.06, 0.3, 0.11), (0.2, 0.3, 0.11)]), bevel=0.014, segs=2), M["sand"]),
               give(hull("Fersenstufe" + side, Q([(0.14, 0.2, 0.0), (0.58, 0.2, 0.0), (0.14, 0.33, 0.0), (0.58, 0.33, 0.0),
                                                  (0.16, 0.2, 0.13), (0.56, 0.2, 0.13), (0.16, 0.31, 0.13), (0.56, 0.31, 0.13)]), bevel=0.014, segs=2), M["sand"]),
               give(hull("Spannplatte" + side, Q([(0.21, -0.5, 0.115), (0.51, -0.5, 0.115), (0.23, -0.24, 0.205), (0.49, -0.24, 0.205),
                                                  (0.22, -0.5, 0.15), (0.5, -0.5, 0.15), (0.24, -0.26, 0.245), (0.48, -0.26, 0.245)]), bevel=0.012, segs=2), M["sand"])]
        stone_ += rigid(ft, "mixamorig:%sFoot" % side)
    pose_hands(arm)

    g = finish_armor(stone_, plain, arm, "Koloss_Ruestung", "mixamorig:Spine2", seed=37, ao_dist=0.2)
    print("TEMPELKOLOSS Rüstung", len(g.data.loop_triangles), "Dreiecke, Körper", sum(len(p.vertices) - 2 for p in body.data.polygons))


if __name__ == "__main__":
    run(VAR, OUT)
