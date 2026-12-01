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
        "hood": tone("Haube", (0.46, 0.66, 0.68), var=0.05, edge=0.14, ao=0.26, shade=(0.24, 0.40, 0.46)),
        "scarf": tone("Schal", (0.40, 0.60, 0.63), var=0.05, edge=0.16, ao=0.26, shade=(0.22, 0.37, 0.44)),
        "body": tone("Leib", (0.42, 0.62, 0.64), var=0.05, edge=0.14, ao=0.26, shade=(0.22, 0.37, 0.44)),
        "face": tone("Gesicht", (0.66, 0.97, 0.80), kind="haut", var=0.0, edge=0.04, ao=0.22, shade=(0.40, 0.76, 0.63)),
        "ear": tone("Ohr", (0.62, 0.95, 0.78), kind="haut", var=0.09, edge=0.10, ao=0.3, shade=(0.34, 0.68, 0.56)),
        "silver": tone("Silber", (0.74, 0.77, 0.83), kind="metall", var=0.04, edge=0.2, ao=0.32, shade=(0.44, 0.48, 0.58)),
        "nick": tone("Kerbe", (0.56, 0.59, 0.67), kind="metall", var=0.02, edge=0.0, ao=0.1),
        "brow": tone("Braue", (0.47, 0.28, 0.72), var=0.03, edge=0.2, ao=0.2, shade=(0.28, 0.15, 0.48)),
        "membrane": tone("Flughaut", (0.30, 0.46, 0.50), var=0.05, edge=0.12, ao=0.38),
        "frame": tone("Rahmen", (0.25, 0.37, 0.41), var=0.05, edge=0.16, ao=0.38),
        "roof": tone("Dach", (0.46, 0.50, 0.67), var=0.05, edge=0.16, ao=0.38),
        "gem": look("Amethyst", (0.62, 0.40, 0.88), rough=0.16, emit=(0.45, 0.2, 0.8), strength=0.3),
        "eye": look("Augenweiss", (0.82, 0.90, 0.80), rough=0.3),
        "pupil": look("Pupille", (0.10, 0.14, 0.24), rough=0.15),
        "shine": look("Glanzpunkt", (1, 1, 1), rough=0.2, emit=(1, 1, 1), strength=1.5),
        "mouth": look("Mund", (0.20, 0.42, 0.38), rough=0.6),
        "glass": look("Laternenlicht", (0.64, 0.96, 0.79), rough=0.35, emit=(0.45, 0.95, 0.7), strength=0.55),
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


def eye(name, c, n, r, M, look_in=0.36, look_down=0.1, squash=0.5, iris=0.62):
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
                     [(-180, 0.232), (-120, 0.234), (-90, 0.239), (-25, 0.246), (0, 0.264), (25, 0.246), (90, 0.239), (120, 0.234), (180, 0.232)],
                     0.036, step=10, bevel=0.007,
                     lean=[(-180, 0.0), (-120, -0.005), (-90, -0.024), (0, 0.01), (90, -0.024), (120, -0.005), (180, 0.0)],
                     mid=[(-180, (0.5, 0.0)), (-125, (0.5, 0.0)), (-90, (0.53, 0.047)), (-50, (0.5, 0.008)), (0, (0.5, 0.0)),
                          (50, (0.5, 0.008)), (90, (0.53, 0.047)), (125, (0.5, 0.0)), (180, (0.5, 0.0))]), M["silver"]))
    k = 1.0 / math.cos(RAD(27))
    zc = lambda z: 0.5 + (z - 0.5) * k
    crest = ridge_plate("Helmkamm", [(0, 0, zc(0.749)), (-0.092, 0, zc(0.692)), (-0.08, 0, zc(0.585)), (0, 0, 0.5),
                                     (0.08, 0, zc(0.585)), (0.092, 0, zc(0.692))], (0, 3), 0.04, 0.035, bevel=0.007)
    place(crest, loc=(0, -0.222, 0), rot=(-27, 0, 0), pivot=(0, 0, 0.5))
    stone.append(give(crest, M["silver"]))
    k2 = 1.0 / math.cos(RAD(18))
    zg = lambda z: 0.5 + (z - 0.5) * k2
    gem = pyramid_gem("Helmstein", [(0, 0, zg(0.664)), (-0.072, 0, zg(0.592)), (0, 0, 0.497), (0.072, 0, zg(0.592))], (0, -0.045, zg(0.6)), 0.05)
    place(gem, loc=(0, -0.272, 0), rot=(-18, 0, 0), pivot=(0, 0, 0.5))
    plain.append(give(gem, M["gem"]))

    # --- Brauen: dicke violette Balken, innen tief, außen hoch, unter dem Schirm
    brow = arc_slab("Braue_L", [(5, 0.444), (53, 0.522)], [(5, 0.4), (53, 0.472)], 0.24, 0.054, center=(0, -0.008), step=8, bevel=0.007)
    stone += [give(brow, M["brow"]), give(mirror_x(brow, "Braue_R"), M["brow"])]

    # --- Augen, Mund
    for s in (-1, 1):
        p, n = on_face(s * 0.091, 0.403)
        plain += eye("Auge%d" % s, p, n, 0.056, M)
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
    stone.append(give(hull("Schweif", [(-0.168, 0.0, 0.222), (-0.222, 0.0, 0.118), (-0.128, 0.0, 0.003), (-0.07, 0.0, 0.1),
                                       (-0.165, -0.056, 0.17), (-0.145, -0.04, 0.06), (-0.165, 0.056, 0.17), (-0.145, 0.04, 0.06),
                                       (-0.1, -0.06, 0.2), (-0.1, 0.06, 0.2), (-0.05, 0.0, 0.14)], bevel=0.007), M["body"]))

    g = join_parts(stone, "Geisterlein")
    bake_tones(g, light_top=0.12, seed=13)
    g = join_final(g, plain, "Geisterlein")
    flat_normals(g)
    skin_to(g, arm, lambda c: {"Top": smooth01((c.z - 0.16) / 0.2), "Body": 1 - smooth01((c.z - 0.16) / 0.2)})
    dampen_scale(arm, ("Body", "Top"), 0.5)
    g.data.calc_loop_triangles()
    print("GEISTERLEIN", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
