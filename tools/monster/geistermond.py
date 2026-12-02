# Planet 13 „Geistermond“ (Welten 25 und 26), Neubau nach den Kommentaren vom 01.12.2026 („komplett überarbeiten,
# alle Komponenten haben nur geringe Ähnlichkeit mit der Vorlage, die Detailtiefe ist nicht ausreichend“).
# Vorlage: Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png. Jede Figur ist ein eigener
# Körper aus klar geschnittenen Teilen (tools/monster/kantig.py), Maße aus der Vorlage abgegriffen (px_map).
# Skelett und Bewegungen kommen vom Grundmodell (Schleimling hüpft, Tentakler fliegt).
# Aufruf: blender -b -P tools/monster/geistermond.py -- <variante> <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *
from kantig import _ang_u


def mond_tones():
    return {
        "hood": tone("Haube", (0.40, 0.58, 0.60), var=0.05, edge=0.14, ao=0.26, shade=(0.20, 0.33, 0.38)),
        "scarf": tone("Schal", (0.33, 0.50, 0.53), var=0.05, edge=0.16, ao=0.26, shade=(0.17, 0.29, 0.34)),
        "body": tone("Leib", (0.36, 0.54, 0.56), var=0.05, edge=0.14, ao=0.26, shade=(0.18, 0.30, 0.35)),
        "face": tone("Gesicht", (0.63, 0.95, 0.78), kind="haut", var=0.0, edge=0.04, ao=0.22, shade=(0.36, 0.72, 0.58)),
        "ear": tone("Ohr", (0.60, 0.93, 0.76), kind="haut", var=0.09, edge=0.10, ao=0.3, shade=(0.33, 0.66, 0.54)),
        "silver": tone("Silber", (0.70, 0.73, 0.79), kind="metall", var=0.05, edge=0.4, ao=0.38, shade=(0.38, 0.42, 0.52)),
        "nick": tone("Kerbe", (0.56, 0.59, 0.67), kind="metall", var=0.02, edge=0.0, ao=0.1),
        "brow": tone("Braue", (0.43, 0.25, 0.66), var=0.03, edge=0.2, ao=0.2, shade=(0.25, 0.13, 0.44)),
        "membrane": tone("Flughaut", (0.29, 0.44, 0.48), var=0.05, edge=0.14, ao=0.22, shade=(0.16, 0.27, 0.32)),
        "frame": tone("Rahmen", (0.24, 0.35, 0.39), var=0.04, edge=0.18, ao=0.22, shade=(0.12, 0.19, 0.24)),
        "roof": tone("Dach", (0.47, 0.51, 0.68), var=0.04, edge=0.16, ao=0.22, shade=(0.27, 0.30, 0.47)),
        "gem": look("Amethyst", (0.62, 0.40, 0.88), rough=0.16, emit=(0.45, 0.2, 0.8), strength=0.3),
        "eye": look("Augenweiss", (0.82, 0.90, 0.80), rough=0.3),
        "pupil": look("Pupille", (0.10, 0.14, 0.24), rough=0.15),
        "shine": look("Glanzpunkt", (1, 1, 1), rough=0.2, emit=(1, 1, 1), strength=1.5),
        "mouth": look("Mund", (0.20, 0.42, 0.38), rough=0.6),
        "glass": look("Laternenlicht", (0.62, 0.95, 0.77), rough=0.35, emit=(0.35, 0.9, 0.62), strength=0.08),
    }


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


def eye(name, c, n, r, M, look_in=0.4, look_down=0.06, squash=0.5, iris=0.68):
    """großes rundes Auge auf der Haut: heller Augapfel, große dunkle Pupille (blickt nach innen), Glanzpunkt"""
    n = Vector(n).normalized()
    q = (-n).to_track_quat('Y', 'Z')
    e = sphere(name, (0, 0, 0), r, (1, squash, 1), segs=(18, 10))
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


@variante("mond_geisterlein", "schleimling")
def geisterlein(arm, body):
    """Geisterlein: mintgrünes Gesicht in einer Steinkapuze, Silberhelm (V-förmiger Schirm, Kamm, großer Amethyst),
    dicke violette Brauen über großen Augen, kantige Ohren, Steinschal vor dem Kinn, Schweif als gebogene Flosse."""
    remove_body(body)
    M = mond_tones()
    HC = Vector((0.0, 0.0, 0.46))
    stone, plain = [], []

    # --- Kapuze: Kugelschale mit Gesichtsöffnung (echter Rand durch Wandstärke)
    def face_hole(c):
        return abs(math.degrees(math.atan2(c.x, -c.y))) < 51.5 and 0.27 < c.z < 0.53 and c.y < 0
    hood = open_shell("Kapuze", (0.212, 0.21, 0.226), HC, face_hole, segs=(28, 14), rim=0.026)
    stone.append(give(hood, M["hood"]))

    # --- Gesicht: Kugel in der Kapuze (nur die Vorderseite, der Rest wäre nie zu sehen)
    FC = Vector((0.0, -0.008, 0.455)); FR = 0.197
    face = cap_sphere("Gesicht", FC, FR, (1, 1, 1.02), segs=(28, 16), keep=lambda c: c.y < -0.03 and c.z < 0.58)
    stone.append(give(face, M["face"]))
    def on_face(x, z, lift=0.0):
        dx, dz = x - FC.x, (z - FC.z) / 1.02
        y = -math.sqrt(max(FR * FR - dx * dx - dz * dz, 1e-6))
        n = Vector((dx, y, dz)).normalized()
        return Vector((x, FC.y + y, z)) + n * lift, n

    # --- Helm: Band rund um den Kopf, vorn der V-förmige Schirm mit spitzen Enden, Kamm und Amethyst
    # (von vorn: zwei gerade Schenkel; an den Seiten läuft das Band als Keil nach außen in die Spitzen aus)
    cut = lambda keys, a, b: [(a, lerp_keys([(_ang_u(k), v) for k, v in keys], _ang_u(a)))] + [(k, v) for k, v in keys if a < k < b] + \
                             [(b, lerp_keys([(_ang_u(k), v) for k, v in keys], _ang_u(b)))]
    v_top = [(-180, 0.598), (-120, 0.60), (-90, 0.603), (0, 0.514), (90, 0.603), (120, 0.60), (180, 0.598)]
    v_bot = [(-180, 0.528), (-120, 0.52), (-90, 0.503), (0, 0.434), (90, 0.503), (120, 0.52), (180, 0.528)]
    for name, a, b in (("Helmschirm_Mitte", -37.6, 37.6), ("Helmschirm_R", 38.4, 127.6), ("Helmschirm_L", -127.6, -38.4),
                       ("Helmband_R", 128.4, 179.6), ("Helmband_L", -179.6, -128.4)):          # aus Steinstücken gefügt, mit Fugen
        stone.append(give(arc_slab(name, cut(v_top, a, b), cut(v_bot, a, b),
                     [(-180, 0.232), (-120, 0.24), (-90, 0.253), (-25, 0.262), (0, 0.278), (25, 0.262), (90, 0.253), (120, 0.24), (180, 0.232)],
                     0.036, step=10, bevel=0.007,
                     lean=[(-180, 0.0), (-120, -0.005), (-90, -0.024), (0, 0.01), (90, -0.024), (120, -0.005), (180, 0.0)],
                     mid=[(-180, (0.5, 0.0)), (-125, (0.5, 0.0)), (-90, (0.53, 0.036)), (-50, (0.5, 0.006)), (0, (0.5, 0.0)),
                          (50, (0.5, 0.006)), (90, (0.53, 0.036)), (125, (0.5, 0.0)), (180, (0.5, 0.0))]), M["silver"]))
    k = 1.0 / math.cos(RAD(27))
    zc = lambda z: 0.5 + (z - 0.5) * k
    crest = ridge_plate("Helmkamm", [(0, 0, zc(0.742)), (-0.09, 0, zc(0.688)), (-0.078, 0, zc(0.585)), (0, 0, 0.5),
                                     (0.078, 0, zc(0.585)), (0.09, 0, zc(0.688))], (0, 3), 0.04, 0.035, bevel=0.007)
    place(crest, loc=(0, -0.222, 0), rot=(-27, 0, 0), pivot=(0, 0, 0.5))
    stone.append(give(crest, M["silver"]))
    k2 = 1.0 / math.cos(RAD(18))
    zg = lambda z: 0.5 + (z - 0.5) * k2
    gem = pyramid_gem("Helmstein", [(0, 0, zg(0.664)), (-0.072, 0, zg(0.592)), (0, 0, 0.497), (0.072, 0, zg(0.592))], (0, -0.045, zg(0.6)), 0.05)
    place(gem, loc=(0, -0.286, 0), rot=(-18, 0, 0), pivot=(0, 0, 0.5))
    plain.append(give(gem, M["gem"]))

    # --- Brauen: dicke violette Balken, innen tief, außen hoch, unter dem Schirm
    # (Kommentar 02.12.2026: mehr unter die Krone, nicht schneiden – die Brauen liegen ganz innerhalb des Schirms und
    # laufen unter seiner Unterkante vorbei: von vorn verdeckt der Schirm nur ihren oberen Rand)
    brow = arc_slab("Braue_L", [(5, 0.452), (53, 0.501)], [(5, 0.405), (53, 0.455)], 0.212, 0.042, center=(0, -0.008), step=8, bevel=0.007)
    stone += [give(brow, M["brow"]), give(mirror_x(brow, "Braue_R"), M["brow"])]

    # --- Augen, Mund
    for s in (-1, 1):
        p, n = on_face(s * 0.091, 0.403)
        plain += eye("Auge%d" % s, p, n, 0.056, M, squash=0.22)
    mp = [on_face(x, z, 0.002)[0] for x, z in ((-0.024, 0.332), (-0.012, 0.339), (0.0, 0.341), (0.012, 0.339), (0.024, 0.332))]
    plain.append(give(tube("Mund", [tuple(q) for q in mp], [0.0, 0.0055, 0.006, 0.0055, 0.0], segs=8), M["mouth"]))

    # --- Ohren: groß, spitz, kantig mit Grat
    ear = hull("Ohr_L", [(0.338, 0.123, 0.502), (0.17, 0.02, 0.487), (0.17, -0.02, 0.365), (0.208, 0.056, 0.366),
                         (0.18, -0.07, 0.43), (0.17, 0.09, 0.43)], bevel=0.006)
    stone += [give(ear, M["ear"]), give(mirror_x(ear, "Ohr_R"), M["ear"])]

    # --- Schal: dicker Steinkragen, vorn als Spitze nach unten, darunter eine zweite Lage
    sc_top = [(-180, 0.365), (-75, 0.352), (-35, 0.33), (0, 0.277), (35, 0.33), (75, 0.352), (180, 0.365)]
    sc_bot = [(-180, 0.29), (-80, 0.285), (-40, 0.25), (0, 0.195), (40, 0.25), (80, 0.285), (180, 0.29)]
    sc_R = [(-180, 0.224), (-90, 0.229), (-25, 0.229), (0, 0.24), (25, 0.229), (90, 0.229), (180, 0.224)]
    for name, a, b in (("Schal_vorn", -64.5, 64.5), ("Schal_rechts", 65.5, 179.5), ("Schal_links", -179.5, -65.5)):   # drei Steinblöcke mit Fugen
        stone.append(give(arc_slab(name, cut(sc_top, a, b), cut(sc_bot, a, b), sc_R, 0.05, step=9, bevel=0.008), M["scarf"]))
    stone.append(give(arc_slab("Schal_unten",
                               [(-180, 0.28), (180, 0.28)],
                               [(-180, 0.262), (-80, 0.255), (-30, 0.2), (0, 0.166), (30, 0.2), (80, 0.255), (180, 0.262)],
                               [(-180, 0.204), (-90, 0.208), (0, 0.218), (90, 0.208), (180, 0.204)], 0.05, step=11.25, bevel=0.007), M["body"]))

    # --- Leib: kantige Schale unter dem Schal; Schweif als große gebogene Flosse mit Grat, Spitze am Boden
    stone.append(give(limb("Leib", [(0, 0, 0.30), (-0.008, 0, 0.215), (-0.02, 0, 0.14), (-0.028, 0, 0.094)],
                           [(0.185, 0.178), (0.176, 0.166), (0.125, 0.116), 0.0], segs=10, roll=18, bevel=0.006), M["body"]))
    # Schweif: geschwungen wie ein Komma (Umriss aus der Vorlage), mit Grat vorn und hinten, Spitze am Boden
    tx = lambda px: (px - 525) * 0.000843 / 0.97; tz = lambda py: (1000 - py) * 0.000843
    chain = [((360, 735), (470, 845), 0.06), ((345, 757), (435, 862), 0.056), ((305, 812), (408, 878), 0.05), ((292, 870), (386, 908), 0.04),
             ((312, 932), (379, 950), 0.028), ((352, 977), (383, 975), 0.014), ((386, 997), (386, 997), 0.0)]
    frames = []
    for (ox, oy), (ix, iy), t in chain:
        o = Vector((tx(ox), 0, tz(oy))); n_ = Vector((tx(ix), 0, tz(iy))); m = (o + n_) / 2
        frames.append([o, m + Vector((0, -t, 0)), n_, m + Vector((0, t, 0))])
    stone.append(give(sweep("Schweif", frames, bevel=0.006), M["body"]))

    g = join_parts(stone, "Geisterlein")
    bake_tones(g, light_top=0.12, seed=13)
    g = join_final(g, plain, "Geisterlein")
    flat_normals(g)
    skin_to(g, arm, lambda c: {"Top": smooth01((c.z - 0.16) / 0.2), "Body": 1 - smooth01((c.z - 0.16) / 0.2)})
    dampen_scale(arm, ("Body", "Top"), 0.5)
    g.data.calc_loop_triangles()
    print("GEISTERLEIN", len(g.data.loop_triangles), "Dreiecke")


@variante("mond_flatterer", "tentakler")
def laternenflatterer(arm, body):
    """Laternenflatterer: Steinlaterne mit mint leuchtenden Scheiben, auf der Frontscheibe das Gesicht (Augen unter
    dicken violetten Brauen), breite Silberringe oben und unten, Dach mit Amethyst und Silberknauf, unten ein
    violetter Sockel mit Silberspitze; große Steinflügel: Silberbogen aus einzelnen Blöcken, Flughaut mit Falten."""
    remove_body(body)
    M = mond_tones()
    K = 0.00257
    L = px_map(680, 460 + 1.05 / K, K)                 # Bildpunkte der Vorlage (Ausschnitt 1350 × 900) -> Modell
    zt = lambda py: L(0, py).z
    xz = lambda px, py: (L(px, py).x, L(px, py).z)
    hw, hd, c = 0.475, 0.40, 0.11
    OCT = [(hw - c, -hd), (hw, -hd + c), (hw, hd - c), (hw - c, hd), (-hw + c, hd), (-hw, hd - c), (-hw, -hd + c), (-hw + c, -hd)]
    stone, plain = [], []

    # --- Scheiben (leuchten) und Rahmenstäbe an den acht Kanten
    z0, z1 = zt(640), zt(355)
    plain.append(give(hull("Scheiben", [(x * 0.975, y * 0.975, z) for x, y in OCT for z in (z0, z1)], bevel=0.0), M["glass"]))
    # (Kommentar 02.12.2026: das Grün der Laterne mit einem kleinen Effekt hinterlegen – auf den vier großen Scheiben
    # liegt ein heller Lichtschein, in der Mitte am hellsten, wie das Licht einer Flamme hinter Glas)
    GL = [look("Laternenschein%d" % i_, c_, rough=0.3, emit=e_, strength=st_) for i_, (c_, e_, st_) in enumerate((
        ((0.69, 0.97, 0.81), (0.42, 0.95, 0.68), 0.22), ((0.76, 0.99, 0.86), (0.5, 0.98, 0.74), 0.36), ((0.84, 1.0, 0.9), (0.6, 1.0, 0.8), 0.5)))]
    zm = (z0 + z1) / 2; zh = (z1 - z0) / 2
    sgn = lambda v: (1.0 if v >= 0 else -1.0)
    for nx, ny, half in ((0, -1, hw - c), (0, 1, hw - c), (1, 0, hd - c), (-1, 0, hd - c)):
        base = Vector((nx * hw * 0.975, ny * hd * 0.975, 0.0)); side_ = Vector((-ny, nx, 0.0)); out_ = Vector((nx, ny, 0.0))
        for k_, (fw_, fz_) in enumerate(((0.7, 0.86), (0.54, 0.68), (0.36, 0.48))):     # drei sanfte Stufen, abgerundetes Rechteck; schmal genug, dass die Stangen frei bleiben
            pts = []
            for t_ in range(24):
                ct, st_ = math.cos(t_ * math.pi / 12), math.sin(t_ * math.pi / 12)
                p_ = base + side_ * (half * fw_ * sgn(ct) * abs(ct) ** 0.45) + Vector((0, 0, zm + zh * fz_ * sgn(st_) * abs(st_) ** 0.45))
                pts += [p_ + out_ * (0.003 * (k_ + 1)), p_ - out_ * 0.01]
            plain.append(give(hull("Schein%d_%d%d" % (k_, nx, ny), pts, bevel=0.0), GL[k_]))
    # Rahmenstäbe an den acht Kanten: die dunkelgrünen Stangen zwischen den Scheiben, wie in der Vorlage (waren beim
    # Einbau des Lichtscheins versehentlich entfallen; Kommentar 02.12.2026) – sie stehen deutlich vor dem Glas
    for i, (x, y) in enumerate(OCT):
        P = Vector((x, y)); pts = []
        for Q in (Vector(OCT[i - 1]), Vector(OCT[(i + 1) % 8])):
            e = Q - P
            pts.append(P + e.normalized() * (0.045 if e.length < 0.2 else 0.09))
        ring = [P * 1.06, pts[0] * 1.05, pts[1] * 1.05, P * 0.86]
        stone.append(give(hull("Stab%d" % i, [(q.x, q.y, z) for q in ring for z in (z0, z1)], bevel=0.012, segs=3), M["frame"]))

    # --- Silberringe oben und unten (breiter als die Laterne, Kanten abgeschrägt)
    for name, a, b in (("Ring_oben", zt(366), zt(287)), ("Ring_unten", zt(706), zt(627))):
        stone.append(give(ngon_ring(name, OCT, [(0.8, a), (1.05, a), (1.2, a + 0.05), (1.2, b - 0.05), (1.05, b), (0.8, b)], bevel=0.016, segs=3), M["silver"]))
        m_ = (a + b) / 2                                                   # umlaufende Nut als Detailkante im Silber
        stone.append(give(ngon_ring(name + "_Nut", OCT, [(1.1, m_ - 0.008), (1.208, m_ - 0.008), (1.208, m_ + 0.008), (1.1, m_ + 0.008)], bevel=0.0, segs=1), M["nick"]))

    # --- Dach mit Rippen, vorn der Amethyst; Hals und Knauf mit zwei kleinen Kristallen
    zr0, zr1 = zt(290), zt(186)
    stone.append(give(frustum("Dach", OCT, 1.02, zr0, 0.3, zr1, bevel=0.012), M["roof"]))
    for i, (x, y) in enumerate(OCT):
        P = Vector((x, y, 0)); t = Vector((-y, x, 0)).normalized() * 0.03
        lo, hi = P * 1.05 + Vector((0, 0, zr0)), P * 0.32 + Vector((0, 0, zr1))
        up = Vector((0, 0, 0.03)) + P.normalized() * 0.012
        stone.append(give(hull("Rippe%d" % i, [lo + t, lo - t, lo + up, hi + t * 0.5, hi - t * 0.5, hi + up, lo * 0.9 + Vector((0, 0, zr0 * 0.1)), hi * 0.9 + Vector((0, 0, zr1 * 0.1))], bevel=0.004), M["frame"]))
    slope = math.degrees(math.atan2(hd * (1.02 - 0.3), zr1 - zr0))
    kk = 1.0 / math.cos(RAD(slope))
    gz0 = zt(286); gh = (zt(196) - gz0) * kk
    gem = pyramid_gem("Dachstein", [(0, 0, gz0 + gh), (-0.16, 0, gz0 + gh * 0.5), (0, 0, gz0), (0.16, 0, gz0 + gh * 0.5)], (0, -0.055, gz0 + gh * 0.5), 0.04)
    place(gem, loc=(0, -hd * 1.02 - 0.012, 0), rot=(-slope, 0, 0), pivot=(0, 0, gz0))
    plain.append(give(gem, M["gem"]))
    stone.append(give(frustum("Hals", OCT, 0.3, zr1 - 0.01, 0.24, zt(150), bevel=0.004), M["frame"]))
    ring6 = lambda r, z, ph=0.0: [(r * math.cos(ph + k * math.pi / 3), r * math.sin(ph + k * math.pi / 3), z) for k in range(6)]
    stone.append(give(hull("Knauf", ring6(0.12, zt(152)) + ring6(0.185, zt(108), 0.3) + ring6(0.12, zt(66)) + [(0, 0, zt(55))], bevel=0.007), M["silver"]))
    for s_ in (-1, 1):
        stone.append(give(hull("Knaufkristall%d" % s_, [(s_ * 0.07, -0.05, zt(172)), (s_ * 0.07, 0.05, zt(172)), (s_ * 0.215, -0.06, zt(150)), (s_ * 0.215, 0.06, zt(150)),
                                                         (s_ * 0.235, 0.0, zt(118)), (s_ * 0.12, -0.05, zt(112)), (s_ * 0.12, 0.05, zt(112))], bevel=0.006), M["silver"]))

    # --- Sockel: violette Felder zwischen Rippen, unten die Silberspitze
    zb0, zb1 = zt(704), zt(800)
    # (Kommentar 02.12.2026: unterer Rahmen detailreicher und fließender – Silberkranz als Übergang vom unteren Ring
    # zum Sockel, weich gebrochene Kanten, ein Silberbund über der Spitze)
    stone.append(give(frustum("Sockel", OCT, 0.9, zb0, 0.33, zb1, bevel=0.014), M["brow"]))
    stone.append(give(ngon_ring("Sockelkranz", OCT, [(0.8, zb0 + 0.012), (0.98, zb0 + 0.012), (1.02, zb0 - 0.012), (0.95, zb0 - 0.04), (0.8, zb0 - 0.04)], bevel=0.01, segs=2), M["silver"]))
    stone.append(give(hull("Spitzenbund", [(r_ * math.cos(k * math.pi / 4 + 0.39), r_ * 0.92 * math.sin(k * math.pi / 4 + 0.39), z_) for k in range(8)
                                           for r_, z_ in ((0.2, zt(776)), (0.215, zt(788)), (0.19, zt(802)))], bevel=0.008), M["silver"]))
    for i, (x, y) in enumerate(OCT):
        P = Vector((x, y, 0)); t = Vector((-y, x, 0)).normalized() * 0.028
        hi, lo = P * 0.93 + Vector((0, 0, zb0)), P * 0.35 + Vector((0, 0, zb1))
        dn = Vector((0, 0, -0.028)) + P.normalized() * 0.012
        stone.append(give(hull("Sockelrippe%d" % i, [hi + t, hi - t, hi + dn, lo + t * 0.5, lo - t * 0.5, lo + dn, hi * 0.9 + Vector((0, 0, zb0 * 0.1)), lo * 0.9 + Vector((0, 0, zb1 * 0.1))], bevel=0.004), M["frame"]))
    stone.append(give(hull("Spitze", [(0.165 * math.cos(k * math.pi / 4 + 0.39), 0.15 * math.sin(k * math.pi / 4 + 0.39), zt(795)) for k in range(8)] + [(0, 0, zt(865)), (0, 0, zt(770))], bevel=0.012), M["silver"]))

    # --- Gesicht auf der Frontscheibe: dicke violette Brauen (außen hoch), darunter die Augen
    yf = -hd * 0.975
    brow = slab_xz("Braue_L", [xz(680 + 14, 508), xz(680 + 30, 455), xz(680 + 142, 413), xz(680 + 128, 476)], yf - 0.09, yf + 0.02, bevel=0.009)
    stone += [give(brow, M["brow"]), give(mirror_x(brow, "Braue_R"), M["brow"])]
    for s_ in (-1, 1):
        plain += eye("Auge%d" % s_, Vector((s_ * 0.15, yf, zt(506))), (0, -1, 0), 0.11, M, look_in=0.22, look_down=0.12, squash=0.4, iris=0.66)

    # --- Flügel (rechts gebaut, links gespiegelt): Silberbogen aus Blöcken, Flughaut mit zwei Falten
    WING = ("Bone_001", "Bone_031", "Bone_030", "Bone_029", "Bone_028", "Bone_027")
    NODES = (0.5, 0.62, 0.84, 1.2, 1.47, 1.6)
    def wing_w(co, names):
        ax = abs(co.x)
        if ax <= NODES[0]:
            return {names[0]: 1.0}
        for i in range(len(NODES) - 1):
            if ax <= NODES[i + 1]:
                t = (ax - NODES[i]) / (NODES[i + 1] - NODES[i])
                return {names[i]: 1 - t, names[i + 1]: t}
        return {names[-1]: 1.0}
    yw = 0.2
    # (Kommentar 02.12.2026: „zu viele Lücken und Abstände, Schwünge nicht ausreichend, 3D-Effekt falsch, Flügel und
    # Kanten sanfter“ – der Bogen ist jetzt ein durchgehender runder Strang mit Fugen als Rillen, die Flughaut eine
    # weiche Fläche mit sanften Wellen: Grate zu den Zipfeln, dazwischen leicht eingezogen)
    arm_line = [xz(852, 420), xz(925, 330), xz(962, 272), xz(1004, 236), xz(1082, 220), xz(1178, 266), xz(1252, 343), xz(1296, 438), xz(1311, 530)]
    arm_w = [0.058, 0.062, 0.074, 0.112, 0.082, 0.078, 0.072, 0.058, 0.008]
    wing = [(soft_band("Fluegelbogen", arm_line, arm_w, 0.085, yw, seams=(0.13, 0.25, 0.44, 0.57, 0.7, 0.83, 0.93), groove=0.78), "silver")]
    V2 = lambda px, py: Vector(xz(px, py))
    edge = quad_bezier(V2(858, 548), V2(935, 566), V2(1020, 650)) + quad_bezier(V2(1020, 650), V2(1118, 548), V2(1255, 704)) \
        + quad_bezier(V2(1255, 704), V2(1268, 600), V2(1308, 524), end=True)
    rel_keys = [(0, 0.012), (8, -0.024), (12, 0.0), (16, -0.024), (20, 0.0), (24, 0.0)]          # Grate an den Zipfeln, Mulde im Bogen
    rel = []
    for k in range(len(edge)):
        a = max(q for q in rel_keys if q[0] <= k); b = min(q for q in rel_keys if q[0] >= k)
        t = 0.0 if a[0] == b[0] else (k - a[0]) / (b[0] - a[0])
        t = t * t * (3 - 2 * t)
        rel.append(a[1] + (b[1] - a[1]) * t)
    for k in (9, 10, 11):                                                                          # Mulde zwischen den Zipfeln
        rel[k] += 0.018
    top = [V2(px, py) for px, py in ((1296, 438), (1252, 343), (1178, 266), (1082, 222), (1004, 240), (962, 276), (925, 332), (858, 412))]
    rim = [tuple(v) for v in edge] + [tuple(v) for v in top] + [tuple(edge[0])]
    rel += [0.0] * len(top) + [rel[0]]
    haut = soft_fan("Flughaut", xz(1004, 300), rim, rel, yw + 0.01, rings=5, thick=0.035, bevel=0.012)
    wing.append((haut, "membrane"))
    # (Kommentar 02.12.2026: etwas Kanten an den Flügeln – feine dunkle Faltenlinien vom Gelenk zu den Zipfeln und
    # eine Linie entlang des Bogens)
    from geistermond_ritter import engrave
    for i_, q_ in enumerate(([xz(1004, 318), xz(1012, 480), xz(1020, 632)], [xz(1020, 316), xz(1140, 500), xz(1248, 686)],
                             [xz(900, 430), xz(960, 330), xz(1010, 290), xz(1090, 276), xz(1170, 312), xz(1238, 380), xz(1280, 470)])):
        ln = engrave("Fluegellinie%d" % i_, haut, q_, 0.004, M["frame"], n=6, rise=0.003)
        if ln is not None:
            wing.append((ln, "frame"))
    for o, tn in wing:
        o2 = mirror_x(o, o.name + "_L")
        tag(o, lambda co: wing_w(co, WING)); tag(o2, lambda co: wing_w(co, ("Bone_001", "Bone_026", "Bone_025", "Bone_024", "Bone_023", "Bone_022")))
        stone += [give(o, M[tn]), give(o2, M[tn])]

    g = join_parts(stone, "Laternenflatterer")
    bake_tones(g, light_top=0.08, seed=17, ao_dist=0.2)
    g = join_final(g, plain, "Laternenflatterer")
    flat_normals(g)
    bind_tagged(g, arm, "Bone_001")
    g.data.calc_loop_triangles()
    print("LATERNENFLATTERER", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
