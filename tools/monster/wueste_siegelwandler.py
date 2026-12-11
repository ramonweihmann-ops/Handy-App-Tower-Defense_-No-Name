# Wüstenwelt 34 „Sonnengruft“, mittlerer Gegner „Siegelwandler“ (Gefolge des Sandkolosses) – Mockup zur Freigabe.
# Vorlage: Vorlage_Raw/Wueste_Zweite_Welt_Monster_v1/03_siegelwandler_ansichten_details.png (oben vorn, Dreiviertel,
# Seite, hinten; unten Kopf, Brust/Gürtel, Hand, Fuß), 01_uebersicht.png, 05_spielansicht_vorne_oben.png und
# BLENDER_HINWEISE_CLAUDE.txt (Abschnitt „SIEGELWANDLER – BAUTEILE“, Materialstartwerte, Abnahme).
#
# Aufruf (Blender 4.0, im Hintergrund):
#   blender -b -P wueste_siegelwandler.py -- wueste_siegelwandler <ziel.glb>
#   STUFE=form …        nur die großen Volumen in Grau (Silhouette gegen die Vorderansicht prüfen)
#   SW_BEWEGUNG=1 …     zusätzlich Lagenprüfung in Walk und Attack (je vierte bzw. jedes zweite Bild)
#
# Aufbau (alles hängt am Skelett des Grundmodells „zombie“, Clips Walk, Attack, Run, Death bleiben):
# - Skelett: nur im Ruheskelett verschoben bzw. als Kette gedreht, keine neuen Gelenke. Die Arme sitzen ARM_DX weiter
#   außen (breite Schultern wie in der Vorlage) und hängen ARM_SENKEN tiefer, die Unterarme ELLE tiefer; die Beine
#   stehen BEIN_DX weiter außen. Die lokalen Drehungen der Clips bleiben, die Bewegungen passen weiter.
# - Grundkörper (dunkelbraun) aus Metaballs: schlanker Rumpf, kurzer Hals, Arme, Beine; Bone-Heat-Gewichte, an Taille
#   und Hüfte bereinigt. Unter Tunika, Gürtel und Wicklungen wird er eingezogen (shrink_under), damit er in der
#   Bewegung nicht durchkommt.
# - Kopf: ovaler dunkelbrauner Grundkopf. Davor die Maske: vordere Kappe eines Ellipsoids aus Sandstein mit sichtbarer
#   Stärke (MASK_T, etwa 6 % der Kopfbreite), weich gerundetem Rand und hohler Rückseite, in der der Kopf sitzt. Die
#   Vorderseite ist ein Dreiecksnetz mit festen Kanten (delaunay_2d_cdt) entlang der Augenmulden und der Mundrille:
#   so sind die Mulden sauber vertieft, ohne das ganze Netz zu verdichten. In jeder Mulde liegt ein leuchtend gelber
#   Einsatz (eigenes Material „Siegel_Augen“). Ein breites braunes Maskenband läuft auf halber Kopfhöhe um den
#   Hinterkopf und endet hinter dem Maskenrand. Alles starr am Kopf.
# - Tunika (rostrot, ärmellos, eng): Fläche über dem Rumpf, abgetastet mit Strahlen von einer Achse (unten waagerecht,
#   oben fächerförmig über die Schultern). Halsausschnitt mit kleinem V und runde Armlöcher sind Ränder des
#   Dreiecksnetzes (Löcher im Parameterraum), daher glatt. Ockerfarbene Borten liegen als flache Streifen auf den Rändern.
#   Der Rock darunter (bis zum oberen Oberschenkel) mit vier Schlitzen; er liegt über dem unteren Rand der Tunika.
# - Darüber der glatte dunkelbraune Gürtel (starr an der Hüfte), dann die breite beige Schärpe als geschlossene
#   Schlaufe von der anatomisch linken Schulter (+x) zur rechten Hüfte (−x), vorn und hinten; auf ihr oben links der
#   goldene Siegelknopf (Scheibe mit erhöhtem Rand, keine Gravur). Reihenfolge der Lagen von innen nach außen:
#   Körper, Tunika, Borten, Rock, Gürtel, Schärpe, Siegel. Jede Lage wird mit drape() (aus wuestenbosse_mumie) über
#   die schon liegenden gelegt.
# - Wicklungen: geschlossene flache Ringe mit gerundeten Kanten, je starr an einem Glied (Oberarm eine, Unterarm und
#   Schienbein je zwei beige und ein schmaler ockerfarbener Abschluss), leicht schräg, mit Abstand zu Ellbogen und Knie.
# - Hände (vier Finger und Daumen, comic_hand aus zauberthron) starr an der Hand; Füße: dunkelbrauner Hufschuh mit
#   vorderer Sandsteinkappe aus zwei Hälften mit Rille dazwischen, starr am Fuß.
# - Farben je Ecke (tone/bake_tones aus kantig.py, auf das Kampflicht abgestimmt), Töne aus den Boss-Skripten.
# - Lagenprüfung: layer_report() zählt je Teilepaar die sich schneidenden Flächen (BVHTree.overlap) vor dem
#   Zusammenfügen; gewollte Verbindungen (ANBAU) werden getrennt genannt. motion_report() misst dasselbe in Bewegung.
# - Budget im Spiel: ≤ 7.000 Dreiecke (zweite Fassung mit tools/modelle_verkleinern.py).
import os, sys
sys.dont_write_bytecode = True
REPO = "/home/user/Handy-App-Tower-Defense_-No-Name"
sys.path.insert(0, os.path.join(REPO, "tools", "monster"))
from kantig import *                             # bpy, bmesh, math, np, Vector, Matrix, tone, bake_tones, tag, …
from mathutils import geometry
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
import wuestenbosse_mumie as MU                  # drape, Stack, band_grid, Gewichte, Lagenprüfung
from zauberthron import comic_hand, HAND_ROLL     # glatte Comic-Hand mit vier Fingern und Daumen
from schlangenkoenigin import mb_ball

STUFE = os.environ.get("STUFE", "voll")
# SW_LEICHT=1: gröbere Netze für die Spielfassung (danach tools/modelle_verkleinern.py auf 7000 Dreiecke)
LEICHT = bool(os.environ.get("SW_LEICHT"))
Q = (lambda voll, leicht: leicht if LEICHT else voll)

# ---------------------------------------------------------------- Maße (Skelett „zombie“, Höhe etwa 1,70, vorn ist −y)
ARM_DX = 0.1              # Arme im Ruheskelett nach außen versetzt (breite Schultern)
ARM_SENKEN = 0.0          # Oberarme hängen steiler (Grad)
ELLE = 6.0                # Unterarme zusätzlich etwas tiefer (Grad)
BEIN_DX = 0.06            # Beine nach außen (breiterer Stand wie in der Vorlage)
CY = 0.015                # Körperachse (y)

HC = Vector((0.0, 0.05, 1.45))          # Mitte des Grundkopfs
HR = Vector((0.172, 0.18, 0.245))       # Halbachsen des Grundkopfs
MASK_Y = -0.085                         # Ebene des Maskenrands (hinten); davor wölbt sich die Maske
MASK_Z = 1.43                           # Mitte der Maske (Höhe)
MASK_A, MASK_B = 0.19, 0.28             # halbe Breite und halbe Höhe des Maskenrands
MASK_D = 0.115                          # Wölbung: so weit steht die Maskenmitte vor der Randebene
MASK_T = 0.021                          # Stärke der Schale (etwa 6 % der Kopfbreite)
MASK_R = 0.011                          # Rundung der Kante
EGG = 0.06                              # oben etwas breiter als unten (Ei)
EYE_C = (0.083, -0.012)                 # Mitte des linken Auges (x, z relativ zur Maskenmitte)
EYE_S = (0.058, 0.05)                   # halbe Breite und Höhe des Auges
EYE_DEPTH, EYE_LIP = 0.02, 0.013        # Tiefe der Augenmulde, Breite ihres schrägen Rands
MOUTH_Z, MOUTH_L, MOUTH_H = -0.16, 0.09, 0.0062   # Mundrille: Höhe, halbe Länge, halbe Höhe
MOUTH_DEPTH, MOUTH_LIP = 0.0075, 0.0075
BAND_Z, BAND_HW, BAND_T = 1.45, 0.043, 0.017       # Maskenband: Mitte, halbe Breite, Stärke


def P_(arm, name, t=0.0):
    b = arm.data.bones["mixamorig:" + name]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Skelett (nur Ruhehaltung, Clips bleiben)

def shift_chain(arm, root_name, d):
    """Knochen ab root_name samt Kindern im Ruheskelett verschieben; der Elternknochen endet am neuen Ansatz"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    root = eb[root_name]
    root.use_connect = False
    for b in [root] + list(root.children_recursive):
        b.head += d; b.tail += d
    if root.parent is not None:
        root.parent.tail = root.head.copy()
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


# Bewegungen: der Zombie-Gang schwingt die Arme vor den Bauch und in die Beine; der Siegelwandler geht aufrechter,
# die Arme pendeln ruhiger neben dem Körper (Hand frei von Rock und Bein). Beim Angriff beugt sich der Ellbogen etwas
# weniger (Wicklungen an Ober- und Unterarm berühren sich nicht).
GANG_DAEMPFEN = {"LeftArm": 0.3, "RightArm": 0.2, "LeftForeArm": 0.45, "RightForeArm": 0.3, "LeftShoulder": 0.4,
                 "RightShoulder": 0.4, "LeftHand": 0.3, "RightHand": 0.3, "LeftFoot": 0.35, "RightFoot": 0.35,
                 "Spine": 0.5, "Spine1": 0.5, "Spine2": 0.5}
BEIN_AUS = 4.0            # im Gang die Oberschenkel etwas nach außen: die großen Hufschuhe streifen sich nicht
ANGRIFF_DAEMPFEN = {"LeftForeArm": 0.75, "RightForeArm": 0.75, "LeftHand": 0.5, "RightHand": 0.5}


def calm_motions(arm):
    MU.damp_bones(arm, GANG_DAEMPFEN, prefix="Walk")
    MU.damp_bones(arm, GANG_DAEMPFEN, prefix="Run")
    MU.damp_bones(arm, ANGRIFF_DAEMPFEN, prefix="Attack")
    MU.legs_apart(arm, BEIN_AUS, prefixes=("Walk", "Run"))


def shape_skeleton(arm):
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        shift_chain(arm, "mixamorig:%sArm" % side, Vector((s * ARM_DX, 0, 0)))
        MU.rotate_chain(arm, "mixamorig:%sArm" % side, P_(arm, side + "Arm"), (0, 1, 0), s * ARM_SENKEN)
        MU.rotate_chain(arm, "mixamorig:%sForeArm" % side, P_(arm, side + "ForeArm"), (0, 1, 0), s * ELLE)
    MU.widen_legs(arm, BEIN_DX)
    for n in ("Arm", "ForeArm", "Hand", "UpLeg", "Leg", "Foot", "ToeBase"):
        print("KNOCHEN %-8s" % n, tuple(round(x, 3) for x in P_(arm, "Left" + n)))


# ---------------------------------------------------------------- Farben (so, wie sie im Kampf aussehen sollen)

def siegel_tones():
    """Töne aus den Boss-Skripten (Mumie: Körper, Binde, Gürtel, Gold; Sandkoloss: Ocker, Rost), Sandstein nach den
    Materialstartwerten (#DFAB61), leicht wärmer wie in der Vorlage"""
    return {
        "koerper": tone("Koerper", (0.31, 0.165, 0.135), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.20, 0.12, 0.11)),
        "sandstein": tone("Sandstein", (0.86, 0.46, 0.21), kind="haut", var=0.03, edge=0.10, ao=0.35, shade=(0.58, 0.36, 0.18)),
        "binde": tone("Bandage", (0.75, 0.565, 0.39), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.56, 0.40, 0.30)),
        "ocker": tone("Ocker", (0.92, 0.47, 0.11), kind="haut", var=0.03, edge=0.12, ao=0.4, shade=(0.6, 0.34, 0.11)),
        "rost": tone("Rost", (0.61, 0.22, 0.14), kind="haut", var=0.03, edge=0.10, ao=0.45, shade=(0.40, 0.12, 0.08)),
        "guertel": tone("Guertel", (0.31, 0.13, 0.055), kind="haut", var=0.03, edge=0.14, ao=0.35, shade=(0.26, 0.13, 0.07)),
        "band": tone("Maskenband", (0.49, 0.235, 0.123), kind="haut", var=0.03, edge=0.12, ao=0.35, shade=(0.33, 0.17, 0.09)),
        "gold": tone("Gold", (0.95, 0.66, 0.16), kind="metall", var=0.03, edge=0.2, ao=0.35, shade=(0.6, 0.34, 0.06)),
        "gold_hell": tone("Gold_hell", (1.0, 0.80, 0.22), kind="metall", var=0.02, edge=0.15, ao=0.25, shade=(0.75, 0.46, 0.08)),
    }


# ---------------------------------------------------------------- große Volumen

def mb_trunk(R):
    mb_ell(R, (0, CY, 0.70), (0.185, 0.13, 0.10))              # Becken
    mb_ell(R, (0, CY, 0.83), (0.162, 0.115, 0.11))             # Taille
    mb_ell(R, (0, CY, 0.985), (0.2, 0.13, 0.13))            # Brust
    mb_ell(R, (0, CY + 0.008, 1.075), (0.22, 0.11, 0.07))      # Schulterpartie
    mb_caps(R, (0, CY, 1.08), (0, CY - 0.012, 1.27), 0.06)     # kurzer Hals (steckt oben im Kopf)


def mb_shoulders(R, arm):
    for side in ("Left", "Right"):
        sh = P_(arm, side + "Arm")
        mb_ball(R, tuple(sh), 0.085)


def mb_arm(R, arm, side):
    sh, el, wr = P_(arm, side + "Arm"), P_(arm, side + "ForeArm"), P_(arm, side + "Hand")
    mb_caps(R, sh, el, 0.074)
    mb_caps(R, el, wr + (wr - el).normalized() * 0.015, 0.08)


def mb_leg(R, arm, side):
    hp, kn, an = P_(arm, side + "UpLeg"), P_(arm, side + "Leg"), P_(arm, side + "Foot")
    mb_caps(R, hp + Vector((0, 0, 0.03)), kn, 0.1)
    mb_caps(R, kn, an + Vector((0, 0, 0.02)), 0.098)
    mb_ell(R, tuple(kn.lerp(an, 0.75)), (0.1, 0.1, 0.06))  # nach unten etwas kräftiger (Huf)


def mesh_of(fam, voxel=0.011, smooth=4, tris=None, name=None):
    o = mb_to_mesh(fam)
    remesh(o, voxel)
    md = o.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = smooth; apply_mod(o, md)
    if tris:
        MU.decimate_to(o, tris)
    for pl in o.data.polygons:
        pl.use_smooth = True
    if name:
        o.name = name; o.data.name = name
    return o


def body_shapes(arm):
    """Grundkörper und Tastkörper (Rumpf allein, Rumpf mit Beinen, einzelne Glieder) aus denselben Metaballs"""
    R = mb_family("Koerper"); mb_trunk(R); mb_shoulders(R, arm)
    for side in ("Left", "Right"):
        mb_arm(R, arm, side); mb_leg(R, arm, side)
    body = mesh_of(R, 0.011, 4, Q(2200, 1150), "Siegel_Koerper")
    T = mb_family("Rumpf"); mb_trunk(T); mb_shoulders(T, arm)
    trunk = mesh_of(T, 0.01, 4, None, "Tast_Rumpf")
    L = mb_family("RumpfBeine"); mb_trunk(L)
    for side in ("Left", "Right"):
        mb_leg(L, arm, side)
    trunk_legs = mesh_of(L, 0.011, 4, None, "Tast_RumpfBeine")
    limbs = {}
    for side in ("Left", "Right"):
        A = mb_family("Arm" + side); mb_arm(A, arm, side); limbs["arm" + side] = mesh_of(A, 0.008, 3, None, "Tast_Arm" + side)
        Lg = mb_family("Bein" + side); mb_leg(Lg, arm, side); limbs["leg" + side] = mesh_of(Lg, 0.008, 3, None, "Tast_Bein" + side)
    return body, trunk, trunk_legs, limbs


def head_shape():
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=Q(32, 20), v_segments=Q(18, 12), radius=1.0)
    for v in bm.verts:
        v.co = HC + Vector((v.co.x * HR.x, v.co.y * HR.y, v.co.z * HR.z))
    return finish("Kopf", bm)


# ---------------------------------------------------------------- Maske

MQ = 0.5                                             # Randebene schneidet das Masken-Ellipsoid bei halber Tiefe
M_AY = MASK_D / (1 - MQ); M_S = MQ * M_AY            # Tiefe des Ellipsoids, Abstand Mitte–Randebene
M_AX = MASK_A / math.sqrt(1 - MQ * MQ); M_AZ = MASK_B / math.sqrt(1 - MQ * MQ)
M_YC = MASK_Y + M_S                                  # Mitte des Ellipsoids (hinter der Randebene)


def mask_out(x, zl, inner=0.0):
    """Punkt und Richtung auf der Außenseite der Maske (inner > 0: Innenseite, Ellipsoid um inner kleiner)"""
    ax, ay, az = M_AX - inner, M_AY - inner, M_AZ - inner
    q = max(0.0, 1.0 - (x / ax) ** 2 - (zl / az) ** 2)
    y = M_YC - ay * math.sqrt(q)
    n = Vector((x / ax ** 2, (y - M_YC) / ay ** 2, zl / az ** 2)).normalized()
    return Vector((x, y, MASK_Z + zl)), n


def egg(p):
    """Ei-Form: oben etwas breiter, unten etwas schmaler"""
    return Vector((p.x * (1.0 + EGG * (p.z - MASK_Z) / MASK_B), p.y, p.z))


def closed_smooth(pts, n):
    """weiche geschlossene Kurve (Catmull-Rom) mit n gleich verteilten Punkten"""
    P = [Vector((p[0], p[1])) for p in pts]
    m = len(P); dense = []
    for i in range(m):
        p0, p1, p2, p3 = P[(i - 1) % m], P[i], P[(i + 1) % m], P[(i + 2) % m]
        for t in [k / 24 for k in range(24)]:
            dense.append(0.5 * (2 * p1 + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    L = [0.0]
    for a, b in zip(dense, dense[1:] + dense[:1]):
        L.append(L[-1] + (b - a).length)
    out = []
    j = 0
    for k in range(n):
        s = L[-1] * k / n
        while L[j + 1] < s:
            j += 1
        t = (s - L[j]) / max(L[j + 1] - L[j], 1e-9)
        out.append(dense[j].lerp(dense[(j + 1) % len(dense)], t))
    return out


def offset_loop(loop, d):
    """geschlossene Linie um d nach außen versetzen (Linie gegen den Uhrzeigersinn: außen = rechts der Laufrichtung)"""
    n = len(loop); out = []
    area = sum(loop[i].x * loop[(i + 1) % n].y - loop[(i + 1) % n].x * loop[i].y for i in range(n))
    sgn = 1.0 if area > 0 else -1.0
    for i in range(n):
        t = (loop[(i + 1) % n] - loop[i - 1]).normalized()
        nrm = Vector((t.y, -t.x)) * sgn
        out.append(loop[i] + nrm * d)
    return out


def inside(pt, loop):
    c = False
    n = len(loop)
    for i in range(n):
        a, b = loop[i], loop[(i + 1) % n]
        if (a.y > pt.y) != (b.y > pt.y) and pt.x < (b.x - a.x) * (pt.y - a.y) / (b.y - a.y + 1e-12) + a.x:
            c = not c
    return c


def loop_dist(pt, loop):
    best = 9.0
    n = len(loop)
    for i in range(n):
        a, b = loop[i], loop[(i + 1) % n]
        ab = b - a
        t = min(1.0, max(0.0, (pt - a).dot(ab) / max(ab.dot(ab), 1e-12)))
        best = min(best, (pt - (a + ab * t)).length)
    return best


# Augenform (u nach außen, v nach oben, in halben Augenmaßen): schräge, gerade Oberkante (innen tief, außen hoch),
# unten rund, innen eine weiche Spitze – der böse Blick der Vorlage
EYE_PTS = [(-1.0, -0.42), (-0.55, -0.02), (0.0, 0.34), (0.5, 0.62), (0.88, 0.74), (1.05, 0.5), (0.98, -0.02), (0.68, -0.5),
           (0.15, -0.78), (-0.42, -0.74), (-0.8, -0.6)]


def eye_loop(s, scale=1.0):
    """Umriss eines Auges in Maskenkoordinaten (x, z relativ zur Maskenmitte); s = +1 linkes, −1 rechtes Auge"""
    pts = [(EYE_C[0] * s + u * EYE_S[0] * scale * s, EYE_C[1] + v * EYE_S[1] * scale) for u, v in EYE_PTS]
    if s < 0:
        pts = pts[::-1]
    return closed_smooth(pts, 34)


def mouth_loop():
    """Mundrille: gerade Kanten, halbrunde Enden; direkt gleichmäßig verteilt (die Enden brauchen genug Punkte,
    sonst knicken die versetzten Linien dort ein)"""
    pts = []
    nl = 14
    for k in range(nl):                                            # Unterkante von links nach rechts
        pts.append(Vector((-MOUTH_L + 2 * MOUTH_L * k / nl, MOUTH_Z - MOUTH_H)))
    for k in range(9):                                             # rechtes Ende
        a = -math.pi / 2 + math.pi * k / 9
        pts.append(Vector((MOUTH_L + MOUTH_H * math.cos(a), MOUTH_Z + MOUTH_H * math.sin(a))))
    for k in range(nl):                                            # Oberkante von rechts nach links
        pts.append(Vector((MOUTH_L - 2 * MOUTH_L * k / nl, MOUTH_Z + MOUTH_H)))
    for k in range(9):                                             # linkes Ende
        a = math.pi / 2 + math.pi * k / 9
        pts.append(Vector((-MOUTH_L + MOUTH_H * math.cos(a), MOUTH_Z + MOUTH_H * math.sin(a))))
    return pts


def cdt_mesh(name, outer, loops, fill, depth_of, lift, face_ok=None):
    """Dreiecksnetz über einem 2D-Gebiet (outer: Randlinie als Fläche, loops: feste Kantenzüge, fill: weitere Punkte).
    depth_of(Punkt 2D) -> Tiefe; lift(x, z, Tiefe) -> 3D-Punkt. Liefert Objekt und die 3D-Punkte des Randes."""
    verts = list(outer)
    face = list(range(len(outer)))
    edges = []
    for lp in loops:
        b = len(verts); verts += lp
        edges += [(b + i, b + (i + 1) % len(lp)) for i in range(len(lp))]
    verts += fill
    res = geometry.delaunay_2d_cdt([Vector((p.x, p.y)) for p in verts], edges, [face], 1, 1e-7, True)
    V, E, F, orig_v = res[0], res[1], res[2], res[3]
    bm = bmesh.new()
    bv = [bm.verts.new(lift(v.x, v.y, depth_of(v))) for v in V]
    for f in F:
        if face_ok is not None and not face_ok(sum((Vector(V[i]) for i in f), Vector((0, 0))) / len(f)):
            continue
        try:
            bm.faces.new([bv[i] for i in f])
        except ValueError:
            pass
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def mask_parts(M, eye_m):
    """Maske (Sandstein) als geschlossene Schale und zwei Augeneinsätze. Vorn ein Dreiecksnetz mit festen Kanten an
    Augenmulden und Mundrille, am Rand eine gerundete Kante (quadratische Kurve über die Ecke), hinten die Innenseite
    eines um MASK_T kleineren Ellipsoids."""
    N = Q(64, 44)
    rho_a = 1.0 - ((M_S + MASK_R) / M_AY) ** 2                     # Ring, an dem die Rundung der Kante beginnt
    ring_a = [Vector((M_AX * math.sqrt(rho_a) * math.cos(2 * math.pi * k / N), M_AZ * math.sqrt(rho_a) * math.sin(2 * math.pi * k / N)))
              for k in range(N)]
    eyes = []
    loops = []
    for s in (1, -1):
        e0 = eye_loop(s)
        eyes.append((e0, offset_loop(e0, EYE_LIP)))
        # Zwischenlinie (runde Lippe) und eine Linie knapp außerhalb: die Schattierung der Mulde bleibt am Rand
        loops += [e0, offset_loop(e0, EYE_LIP * 0.45), eyes[-1][1], offset_loop(e0, EYE_LIP + 0.008)]
    m0 = mouth_loop(); m1 = offset_loop(m0, MOUTH_LIP)
    loops += [m0, offset_loop(m0, MOUTH_LIP * 0.45), m1, offset_loop(m0, MOUTH_LIP + 0.006)]
    fill = []
    for f in (0.93, 0.82, 0.68):                                   # Ringe zur Kante hin (runde Wölbung)
        n = int(N * f)
        fill += [Vector((M_AX * math.sqrt(rho_a) * f * math.cos(2 * math.pi * (k + 0.5) / n),
                         M_AZ * math.sqrt(rho_a) * f * math.sin(2 * math.pi * (k + 0.5) / n))) for k in range(n)]
    step = Q(0.023, 0.032)
    feats = [offset_loop(e[0], EYE_LIP + 0.008) for e in eyes] + [offset_loop(m0, MOUTH_LIP + 0.006)]
    for i in range(-10, 11):
        for j in range(-14, 15):
            p = Vector((i * step + (0.5 * step if j % 2 else 0.0), j * step * 0.87))
            if (p.x / (M_AX * math.sqrt(rho_a))) ** 2 + (p.y / (M_AZ * math.sqrt(rho_a))) ** 2 > 0.58:
                continue
            fill.append(p)
    # keine Füllpunkte in oder dicht an Augen und Mund (auch nicht aus den Randringen): sonst entstehen Splitter
    fill = [p for p in fill if not any(inside(p, lp) or loop_dist(p, lp) < 0.55 * step for lp in feats)]
    for e0, e1 in eyes:                                            # Boden der Mulde
        c = sum(e0, Vector((0, 0))) / len(e0)
        for f in (0.35, 0.7):
            fill += [c + (q - c) * f for q in e0[::3]]
        fill.append(c)

    def depth(p):
        # in der Mulde volle Tiefe, zur Lippe hin weich ansteigend (runde Kante oben, steile Wand unten)
        for c0, lip, dmax in [(e0, EYE_LIP, EYE_DEPTH) for e0, e1 in eyes] + [(m0, MOUTH_LIP, MOUTH_DEPTH)]:
            if inside(p, c0):
                return dmax
            dd = loop_dist(p, c0)
            if dd < lip - 1e-6:
                return dmax * (1.0 - dd / lip) ** 2
        return 0.0

    def lift(x, z, d):
        P, n = mask_out(x, z)
        return egg(P - n * d)
    front = cdt_mesh("Maske", ring_a, loops, fill, depth, lift)
    # Kante und Innenseite: Ringe um den Rand, dann die Innenseite bis zur Mitte
    rings = []
    for k in range(N):
        a = 2 * math.pi * k / N
        A, _ = mask_out(ring_a[k].x, ring_a[k].y)
        O = Vector((MASK_A * math.cos(a), MASK_Y, MASK_Z + MASK_B * math.sin(a)))
        ri = 1.0 - ((M_S) / (M_AY - MASK_T)) ** 2                   # Innenseite trifft die Randebene
        C = Vector(((M_AX - MASK_T) * math.sqrt(ri) * math.cos(a), MASK_Y, MASK_Z + (M_AZ - MASK_T) * math.sqrt(ri) * math.sin(a)))
        col = [(1 - t) ** 2 * A + 2 * (1 - t) * t * O + t * t * C for t in (0.3, 0.6, 0.85, 1.0)]
        for f in (0.92, 0.75, 0.5, 0.22):
            P, _ = mask_out(C.x * f, (C.z - MASK_Z) * f, inner=MASK_T)
            col.append(P)
        rings.append([egg(p) for p in col])
    bm = bmesh.new(); bm.from_mesh(front.data)
    bm.verts.ensure_lookup_table()
    # Randpunkte der Vorderseite in der Reihenfolge von ring_a finden
    edge = {}
    for v in bm.verts:
        if v.is_boundary:
            edge[v.index] = v
    first = []
    for k in range(N):
        A = egg(mask_out(ring_a[k].x, ring_a[k].y)[0])
        first.append(min(edge.values(), key=lambda v: (v.co - A).length))
    R = [first] + [[bm.verts.new(rings[k][j]) for k in range(N)] for j in range(len(rings[0]))]
    for a_, b_ in zip(R, R[1:]):
        for k in range(N):
            bm.faces.new([a_[k], a_[(k + 1) % N], b_[(k + 1) % N], b_[k]])
    ctr = bm.verts.new(egg(mask_out(0.0, 0.0, inner=MASK_T)[0]))
    for k in range(N):
        bm.faces.new([R[-1][k], R[-1][(k + 1) % N], ctr])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(front.data); bm.free()
    front.data.update()
    for p in front.data.polygons:
        p.use_smooth = True
    give(front, M["sandstein"])
    # Augeneinsätze: etwas kleiner als die Mulde, flach gewölbt, liegen knapp über ihrem Boden
    out = [front]
    for (e0, e1), s in zip(eyes, (1, -1)):
        ins = offset_loop(e0, -0.0035)
        c = sum(ins, Vector((0, 0))) / len(ins)
        fill = [c] + [c + (q - c) * f for f in (0.4, 0.72) for q in ins[::2]]

        def dep(p, c=c, ins=ins):
            r = min(1.0, (p - c).length / max(0.001, max((q - c).length for q in ins)))
            return EYE_DEPTH - 0.003 - 0.004 * (1 - r * r)
        o = cdt_mesh("Auge%s" % ("Left" if s > 0 else "Right"), ins, [], fill, dep, lift)
        give(o, eye_m)
        out.append(o)
    return out


def mask_band(M, stack):
    """breites braunes Band um den Hinterkopf auf halber Kopfhöhe; endet hinter dem Maskenrand"""
    def S(th, z):
        a = RAD(th)
        q = max(0.02, 1 - ((z - HC.z) / HR.z) ** 2)
        rx, ry = HR.x * math.sqrt(q), HR.y * math.sqrt(q)
        P = Vector((rx * math.sin(a), HC.y - ry * math.cos(a), z))
        N = Vector((P.x / HR.x ** 2, (P.y - HC.y) / HR.y ** 2, (z - HC.z) / HR.z ** 2)).normalized()
        return P, N
    q = 1 - ((BAND_Z - HC.z) / HR.z) ** 2
    ry = HR.y * math.sqrt(q)
    th0 = math.degrees(math.acos(min(1.0, (HC.y - MASK_Y - 0.012) / ry)))
    G = MU.band_grid(S, MU.degs(th0, 360 - th0, 9.0), BAND_Z, BAND_HW, MU.PROF_CLOTH, closed=False, taper=0.0)
    o = MU.drape("Maskenband", G, stack, BAND_T, gap=0.002, reach=0.1)
    return give(o, M["band"])


# ---------------------------------------------------------------- Tunika (Oberteil), Borten

Z_BOT, Z_MID, S1, E_MAX = 0.745, 1.0, 0.5, 90.0   # Abtastung: unten waagerecht bis Z_MID, darüber Fächer bis E_MAX
U_K, V_K = 0.0031, 0.55                           # Parameter -> etwa Meter (für gleichmäßige Dreiecke)
TUNIC_GAP, TUNIC_T = 0.006, 0.010                 # Abstand zur Haut, Stoffstärke
ARMHOLE = (20.0, 0.945, 35.0)                     # Armloch: halbe Breite (Grad), Unterkante (Höhe), Oberkante (Winkel)


def neck_e(phi):
    """Halsausschnitt als Winkel über der Waagerechten (Fächermitte bei Z_MID): hinten und seitlich am Halsansatz,
    vorn ein kleines V bis auf die Brust"""
    a = abs(((phi + 180.0) % 360.0) - 180.0)                       # 0 vorn … 180 hinten
    v = max(0.0, 1.0 - a / 26.0)
    return 57.0 + 2.0 * a / 180.0 - 31.0 * v


def s_of_e(e):
    return S1 + (1 - S1) * e / E_MAX


def s_of_z(z):
    return S1 * (z - Z_BOT) / (Z_MID - Z_BOT)


class TunicMap:
    """(phi, s) -> Punkt über dem Rumpf: unten waagerechte Strahlen von der Körperachse, oben ein Fächer über die
    Schultern zum Hals; der äußerste Treffer auf dem Rumpf plus Abstand"""
    def __init__(self, trunk):
        self.bvh = BVHTree.FromObject(trunk, bpy.context.evaluated_depsgraph_get())

    def ray(self, phi, s):
        a = RAD(phi)
        if s <= S1:
            z = Z_BOT + (Z_MID - Z_BOT) * s / S1
            return Vector((0, CY, z)), Vector((math.sin(a), -math.cos(a), 0))
        e = RAD(E_MAX * (s - S1) / (1 - S1))
        return Vector((0, CY, Z_MID)), Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))

    def __call__(self, phi, s, gap=TUNIC_GAP):
        o, d = self.ray(phi, s)
        hit = self.bvh.ray_cast(o + d * 0.6, -d, 0.6)
        if hit[0] is None:
            return o + d * 0.15, d
        n = hit[1] if hit[1].dot(d) > 0 else -hit[1]
        return hit[0] + n * gap, n


def armhole_loop(side_deg, n=30):
    """Armloch im Parameterraum (Metermaß): Oval um phi = ±90"""
    sb, st = s_of_z(ARMHOLE[1]), s_of_e(ARMHOLE[2])
    sc, hs = (sb + st) / 2, (st - sb) / 2
    pts = [Vector(((side_deg + ARMHOLE[0] * math.cos(2 * math.pi * k / n)) * U_K, (sc + hs * math.sin(2 * math.pi * k / n)) * V_K))
           for k in range(n)]
    return pts, Vector((side_deg * U_K, sc * V_K))


def tunic_parts(M, trunk, stack):
    """Tunika als Fläche im Parameterraum (phi, s), Ränder: unten (unter dem Gürtel), Halsausschnitt, zwei Armlöcher.
    Liefert Tunika und die drei Borten (flache Streifen auf den Rändern)."""
    F = TunicMap(trunk)
    ph_b = [-180.0 + 10.0 * k for k in range(37)]                  # unten
    s_side = [0.057 * k for k in range(1, 30) if 0.057 * k < s_of_e(neck_e(180.0)) - 0.02]
    top = sorted(set([180.0 - 6.0 * k for k in range(61)] + [26.0, -26.0, 13.0, -13.0]), reverse=True)   # Halsausschnitt mit den Ecken des V
    outer = [Vector((p * U_K, 0.0)) for p in ph_b]
    outer += [Vector((180.0 * U_K, s * V_K)) for s in s_side]
    outer += [Vector((p * U_K, s_of_e(neck_e(p)) * V_K)) for p in top]
    outer += [Vector((-180.0 * U_K, s * V_K)) for s in reversed(s_side)]
    holes = [armhole_loop(90.0)[0], armhole_loop(-90.0)[0]]
    fill = []
    for i in range(-18, 19):
        for j in range(1, 22):
            p = Vector((i * 10.0 * U_K + (5.0 * U_K if j % 2 else 0.0), j * 0.057 * V_K))
            if p.y > s_of_e(neck_e(p.x / U_K)) * V_K - 0.012:
                continue
            if any(inside(p, h) or loop_dist(p, h) < 0.012 for h in holes):
                continue
            if abs(abs(p.x) - 180 * U_K) < 0.01 or p.y < 0.01:
                continue
            fill.append(p)
    verts = outer + holes[0] + holes[1] + fill
    faces = [list(range(len(outer))), list(range(len(outer), len(outer) + len(holes[0]))),
             list(range(len(outer) + len(holes[0]), len(outer) + 2 * len(holes[0])))]
    V, E, Fc = geometry.delaunay_2d_cdt(verts, [], faces, 2, 1e-7)[:3]
    bm = bmesh.new()
    bv = [bm.verts.new(F(v.x / U_K, v.y / V_K)[0]) for v in V]
    for f in Fc:
        try:
            bm.faces.new([bv[i] for i in f])
        except ValueError:
            pass
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)        # Naht hinten in der Mitte schließen
    bm.normal_update()
    out = sum(f.normal.dot(f.calc_center_median() - Vector((0, CY, f.calc_center_median().z))) * f.calc_area() for f in bm.faces)
    if out < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Tunika"); bm.to_mesh(me); bm.free()
    tun = link(bpy.data.objects.new("Tunika", me))
    md = tun.modifiers.new("Staerke", 'SOLIDIFY'); md.thickness = TUNIC_T; md.offset = 1.0; md.use_even_offset = True
    apply_mod(tun, md)
    for p in tun.data.polygons:
        p.use_smooth = True
    give(tun, M["rost"])
    stack.add(tun)
    # Borten: flache ockerfarbene Streifen auf den Rändern (stehen 2 mm über die Stoffkante hinaus)
    trims = []
    W = 0.026
    prof = [(-1.0, 0.0), (-0.8, 0.85), (-0.4, 1.0), (0.4, 1.0), (0.8, 0.85), (1.0, 0.0)]
    own = MU.Stack([tun])

    def strip(name, pts2, nrm2):
        G = []
        for p, n in zip(pts2, nrm2):
            row = []
            for s, h in prof:
                q = p + n * (-0.002 + (s + 1) / 2 * (W + 0.002))
                P, N = F(q.x / U_K, q.y / V_K)
                row.append((P, N, h, 0.0))
            G.append(row)
        o = MU.drape(name, G, own, 0.007, gap=0.0015, reach=0.06, closed=True)
        return give(o, M["ocker"])
    phis = sorted(set([-180.0 + 5.0 * k for k in range(72)] + [26.0, -26.0]))
    pts, nrm = [], []
    for p in phis:
        d = 0.5
        a = Vector((2 * d * U_K, (s_of_e(neck_e(p + d)) - s_of_e(neck_e(p - d))) * V_K)).normalized()
        pts.append(Vector((p * U_K, s_of_e(neck_e(p)) * V_K))); nrm.append(Vector((a.y, -a.x)))   # nach innen (unten)
    trims.append(strip("Borte_Hals", pts, nrm))
    for side_deg, nm in ((90.0, "Left"), (-90.0, "Right")):
        lp, c = armhole_loop(side_deg, 40)
        hs = (s_of_e(ARMHOLE[2]) - s_of_z(ARMHOLE[1])) / 2 * V_K
        nr = [Vector(((q - c).x / (ARMHOLE[0] * U_K) ** 2, (q - c).y / hs ** 2)).normalized() for q in lp]
        trims.append(strip("Borte_Arm" + nm, lp, nr))
    for t in trims:
        stack.add(t)
    return tun, trims


# ---------------------------------------------------------------- Rock, Gürtel, Schärpe, Siegel

SKIRT_TOP, HEM_SIDE, HEM_PANEL, NOTCH_TOP = 0.778, 0.57, 0.552, 0.625
SLITS = (28.0, -28.0, 152.0, -152.0)
PROF_SKIRT = [(-1.0, 0.0), (-0.94, 0.75), (-0.84, 1.0), (-0.6, 1.0), (-0.3, 1.0), (0.0, 1.0), (0.3, 1.0), (0.6, 1.0), (0.84, 1.0),
              (0.94, 0.75), (1.0, 0.0)]


def skirt(M, stack):
    """Rock bis zum oberen Oberschenkel: vorn und hinten ein etwas längeres Mittelteil, dazwischen vier schmale
    Schlitze (Kerben bis NOTCH_TOP); liegt oben unter dem Gürtel über dem Tunikarand, unten leicht ausgestellt"""
    ths = set(ring := [k * 7.5 - 180.0 for k in range(48)])
    for s in SLITS:
        for d in (-4.0, -0.7, 0.7, 4.0):
            ths.add(s + d)
    ths = sorted(((t + 180.0) % 360.0) - 180.0 for t in ths)

    def hem(th):
        for s in SLITS:
            d = abs(((th - s + 180.0) % 360.0) - 180.0)
            if d <= 0.71:
                return NOTCH_TOP
            if d < 4.0:
                panel = HEM_PANEL if (abs(th) < abs(s) if abs(s) < 90 else abs(th) > abs(s)) else HEM_SIDE
                return NOTCH_TOP + (panel - NOTCH_TOP) * (d - 0.7) / 3.3
        return HEM_PANEL if (abs(th) < 28.0 or abs(th) > 152.0) else HEM_SIDE

    def S(th, z):
        a = RAD(th)
        t = smooth01((SKIRT_TOP - z) / (SKIRT_TOP - 0.55))
        rx, ry = 0.158 + 0.06 * t, 0.115 + 0.045 * t
        return Vector((rx * math.sin(a), CY - ry * math.cos(a), z)), Vector((math.sin(a) / rx, -math.cos(a) / ry, -0.25)).normalized()
    G = MU.band_grid(S, ths, lambda th: (SKIRT_TOP + hem(th)) / 2, lambda th: (SKIRT_TOP - hem(th)) / 2, PROF_SKIRT, closed=True, taper=0.0)
    o = give(MU.drape("Rock", G, stack, 0.011, gap=0.003, reach=0.16, closed=True, ring=True), M["rost"])
    stack.add(o)
    return o


PROF_BELT = [(-1.0, 0.0), (-1.0, 0.6), (-0.8, 1.0), (0.8, 1.0), (1.0, 0.6), (1.0, 0.0)]


def belt(M, stack):
    def S(th, z):
        a = RAD(th)
        return Vector((0.14 * math.sin(a), CY - 0.1 * math.cos(a), z)), Vector((math.sin(a) / 0.14, -math.cos(a) / 0.1, 0)).normalized()
    G = MU.band_grid(S, MU.ring_degs(6.0), 0.782, 0.034, PROF_BELT, closed=True, taper=0.0)
    o = give(MU.drape("Guertel", G, stack, 0.02, gap=0.003, reach=0.2, closed=True, ring=True, rigid=True), M["guertel"])
    stack.add(o)
    return o


SASH_A = Vector((0.17, CY, 1.13))                 # auf der linken Schulter, außen zum Armloch hin
SASH_B = Vector((-0.16, CY, 0.87))                 # rechte Hüfte (auf dem Gürtel)
SASH_HW, SASH_T = 0.066, 0.011


def sash_frame():
    n = (SASH_B - SASH_A).cross(Vector((0, 1, 0))).normalized()
    c = (SASH_A + SASH_B) / 2
    u = Vector((0, -1, 0)); v = n.cross(u)
    return c, n, u, v


def sash(M, stack):
    """breite Schärpe als geschlossene Schlaufe in einer schrägen Ebene durch linke Schulter und rechte Hüfte"""
    c, n, u, v = sash_frame()

    def S(th, t):
        a = RAD(th)
        d = u * math.cos(a) + v * math.sin(a)
        if d.z < -0.58:                                            # an der Hüftseite flacher: bleibt auf dem Gürtel, nicht auf dem Rock
            d = Vector((d.x, d.y, -0.58)); d.normalize()
        return c + n * t + d * 0.03, d
    G = MU.band_grid(S, MU.ring_degs(5.0), 0.0, SASH_HW, MU.PROF_CLOTH, closed=True, taper=0.0)
    o = give(MU.drape("Schaerpe", G, stack, SASH_T, gap=0.0025, reach=0.33, closed=True), M["binde"])
    stack.add(o)
    return o


SEAL_R, SEAL_Z = 0.078, 1.07
SEAL_X = 0.1                                       # Siegel oben links auf der Brust (Mitte der Schärpe vorn)


def seal(M, stack):
    """runder Siegelknopf auf der Schärpe (anatomisch links, oben auf der Brust): flache Scheibe, darum ein erhöhter
    Rand; die Rückseite folgt den Lagen darunter (kein Luftspalt), die Vorderseite ist eben und glatt"""
    c, n, u, v = sash_frame()
    best = None
    for k in range(-60, 61):                                       # Punkt der Schärpenmitte vorn in der gewünschten Höhe
        a = RAD(k * 0.5)
        d = u * math.cos(a) + v * math.sin(a)
        p = c + d * 0.03
        top = stack.top(p, d, 0.4)
        q = p + d * top
        if q.x > 0 and q.z > 0.95 and (best is None or abs(q.x - SEAL_X) < abs(best[0].x - SEAL_X)):
            best = (q, d)
    q0, d0 = best
    hit = BVHTree.FromPolygons(*_tris(stack.objs)).ray_cast(q0 + d0 * 0.2, -d0, 0.4)
    ax = (hit[1] if hit[1].dot(d0) > 0 else -hit[1]).normalized()
    ax = (ax + Vector((0, -1, 0)) * 0.6).normalized()              # eher nach vorn gerichtet
    e1 = Vector((0, 0, 1)) - ax * ax.z; e1.normalize(); e2 = ax.cross(e1)
    segs = Q(28, 20)
    back = []
    rs = [0.0, 0.25, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0]
    top_max = -1.0
    for j, r in enumerate(rs):
        # Höhe je Punkt = höchste Lage im ganzen Nachbarfeld (radial bis zu den Nachbarringen, seitlich bis zur
        # halben Teilung): so schneidet auch keine Fläche zwischen zwei Punkten die Schärpenkante
        r_lo, r_hi = rs[max(0, j - 1)], rs[min(len(rs) - 1, j + 1)]
        row = []
        for k in range(segs):
            h = -1.0
            for rr in [r_lo + (r_hi - r_lo) * t / 4 for t in range(5)]:
                for dw in (-0.5, 0.0, 0.5):
                    w = 2 * math.pi * (k + dw) / segs
                    p = q0 + (e1 * math.cos(w) + e2 * math.sin(w)) * (rr * SEAL_R * 1.02)
                    h = max(h, stack.top(p, ax, 0.15))
            row.append(h); top_max = max(top_max, h)
        back.append(row)
    H0 = top_max + 0.003
    prof = [(0.0, 0.016), (0.4, 0.0148), (0.64, 0.012), (0.7, 0.0125), (0.75, 0.02), (0.82, 0.022), (0.92, 0.0215), (0.98, 0.018),
            (1.0, 0.01), (1.0, 0.004)]
    bm = bmesh.new()
    rows = []
    for r, hgt in prof:
        rows.append([bm.verts.new(q0 + (e1 * math.cos(2 * math.pi * k / segs) + e2 * math.sin(2 * math.pi * k / segs)) * (r * SEAL_R) + ax * (H0 + hgt))
                     for k in range(segs)])
    for j in range(len(rs) - 1, -1, -1):                            # Rückseite: folgt den Lagen darunter
        r = rs[j]
        rows.append([bm.verts.new(q0 + (e1 * math.cos(2 * math.pi * k / segs) + e2 * math.sin(2 * math.pi * k / segs)) * (r * SEAL_R) + ax * (back[j][k] + 0.004))
                     for k in range(segs)])
    ctr_f = bm.verts.new(q0 + ax * (H0 + 0.0162))
    for k in range(segs):
        bm.faces.new([ctr_f, rows[0][k], rows[0][(k + 1) % segs]])
    plate = []
    for j, (a_, b_) in enumerate(zip(rows, rows[1:])):
        for k in range(segs):
            f = bm.faces.new([a_[k], b_[k], b_[(k + 1) % segs], a_[(k + 1) % segs]])
            f.material_index = 0
    ctr_b = bm.verts.new(q0 + ax * (back[0][0] + 0.004))
    for k in range(segs):
        bm.faces.new([ctr_b, rows[-1][(k + 1) % segs], rows[-1][k]])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    for f in bm.faces:
        if f.calc_center_median().__sub__(q0).dot(ax) > H0 + 0.012 and (f.calc_center_median() - q0 - ax * ax.dot(f.calc_center_median() - q0)).length < 0.66 * SEAL_R:
            f.material_index = 1
        else:
            f.material_index = 0
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Siegel"); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new("Siegel", me))
    o.data.materials.append(M["gold"]); o.data.materials.append(M["gold_hell"])
    for p in o.data.polygons:
        p.use_smooth = True
    print("SIEGEL Mitte", tuple(round(x, 3) for x in q0), "Achse", tuple(round(x, 2) for x in ax))
    return o


def _tris(objs):
    vs, fs = [], []
    for o in objs:
        b = len(vs); mw = o.matrix_world
        o.data.calc_loop_triangles()
        vs += [mw @ v.co for v in o.data.vertices]
        fs += [[b + i for i in lt.vertices] for lt in o.data.loop_triangles]
    return vs, fs


# ---------------------------------------------------------------- Wicklungen, Hände, Füße

# Bänder: wenige breite, flache Bänder (rechteckiger Querschnitt, gerundete Kanten), eng am Glied, wenig Haut dazwischen.
# je Band: (Name, Knochen, Mitte als Anteil der Gliedlänge, halbe Breite, Stärke, Ton)
ARM_WRAPS = [("Wickel_Oberarm", "Arm", 0.6, 0.032, 0.014, "binde"),
             ("Wickel_Unterarm1", "ForeArm", 0.18, 0.021, 0.014, "binde"),
             ("Wickel_Unterarm2", "ForeArm", 0.44, 0.021, 0.014, "binde"),
             ("Abschluss_Arm", "ForeArm", 0.68, 0.019, 0.015, "ocker")]
LEG_WRAPS = [("Wickel_Schien1", "Leg", 0.23, 0.034, 0.015, "binde"),
             ("Wickel_Schien2", "Leg", 0.45, 0.034, 0.015, "binde"),
             ("Abschluss_Bein", "Leg", 0.66, 0.026, 0.016, "ocker")]
PROF_BAND = [(-1.0, 0.0), (-1.0, 0.55), (-0.86, 0.95), (-0.7, 1.0), (0.7, 1.0), (0.86, 0.95), (1.0, 0.55), (1.0, 0.0)]


def limb_wraps(M, arm, limbs):
    """Bänder um das Glied gelegt (wie die Schärpe: je Strahl knapp über der Haut des Tastkörpers), starr am Knochen"""
    out = []
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        for spec, probe in ((ARM_WRAPS, limbs["arm" + side]), (LEG_WRAPS, limbs["leg" + side])):
            own = MU.Stack([probe])
            for name, bone, t, hh, thick, tn in spec:
                a = P_(arm, side + bone)
                b = P_(arm, side + {"Arm": "ForeArm", "ForeArm": "Hand", "Leg": "Foot"}[bone])
                ax = (b - a).normalized()
                u = Vector((0, -1, 0)) - ax * ax.y * -1; u = (Vector((0, -1, 0)) - ax * Vector((0, -1, 0)).dot(ax)).normalized()
                v = ax.cross(u)
                c = a.lerp(b, t)

                def S(th, z, c=c, ax=ax, u=u, v=v):
                    d = u * math.cos(RAD(th)) + v * math.sin(RAD(th))
                    return c + ax * z + d * 0.02, d
                G = MU.band_grid(S, MU.ring_degs(Q(10.0, 15.0)), 0.0, hh, PROF_BAND, closed=True, taper=0.0)
                o = give(MU.drape(name + side, G, own, thick, gap=0.003, reach=0.2, closed=True, ring=True, rigid=True), M[tn])
                out.append((o, "mixamorig:%s%s" % (side, bone)))
    return out


def hand(M, arm, side):
    h = comic_hand("Hand" + side, arm, side, k=1.3, n=3, curl=0.52, slim=1.12, reach=0.8, roll=math.radians(HAND_ROLL["zombie"]))
    h.vertex_groups.clear()
    MU.decimate_to(h, Q(1100, 400))
    return give(h, M["koerper"])


# Huf: glatter, nach unten breiter Kegelstumpf (flache Sohle, Kante gerundet); vorn eine Steinkappe als Schale, die
# der Fußoberfläche mit kleinem Abstand folgt, oben im Bogen endet und durch eine senkrechte Kerbe in zwei Zehen
# geteilt ist. Halbachsen unten (vorn, seitlich, hinten) und oben; die Höhe ergibt sich aus dem orangen Band darüber.
HUF_UNTEN = (0.175, 0.15, 0.125)
HUF_OBEN = (0.125, 0.118, 0.105)
HUF_VOR = 0.03            # Mitte des Hufs liegt etwas vor dem Knöchel
KAPPE_W = 72.0            # halbe Breite der Kappe (Grad um die Fußachse, 0 = vorn)
KAPPE_T = 0.02            # Stärke der Schale


def hoof_height(arm, side):
    """Oberkante des Hufs knapp unter dem orangen Band (das Band sitzt direkt auf dem Fußansatz)"""
    band = bpy.data.objects.get(LEG_WRAPS[-1][0] + side)
    if band is not None:
        return min((band.matrix_world @ v.co).z for v in band.data.vertices) - 0.003
    name, bone, t, hh, thick, tn = LEG_WRAPS[-1]
    kn, an = P_(arm, side + "Leg"), P_(arm, side + "Foot")
    return kn.lerp(an, t).z - hh - 0.02


def foot(M, arm, side):
    an = P_(arm, side + "Foot")
    H = hoof_height(arm, side)
    f = Vector((0, -1, 0)); l = Vector((1, 0, 0))
    c = Vector((an.x, an.y, 0.0)) + f * HUF_VOR

    def radius(a, z):
        """Abstand der Oberfläche von der Achse unter dem Winkel a (0 = vorn) in der Höhe z"""
        u = z / H
        lo = [x + (y - x) * u for x, y in zip(HUF_UNTEN, HUF_OBEN)]
        fr = lo[0] if math.cos(a) > 0 else lo[2]
        cx, sx = math.cos(a), math.sin(a)
        return 1.0 / math.sqrt((cx / fr) ** 2 + (sx / lo[1]) ** 2)

    def point(a, z, off=0.0):
        r = radius(a, z)
        d = f * math.cos(a) + l * math.sin(a)
        # Richtung nach außen: waagerecht, etwas nach oben geneigt (der Stumpf wird nach oben schmaler)
        slope = (radius(a, 0.0) - radius(a, H)) / H
        n = (d + Vector((0, 0, slope))).normalized()
        return c + d * r + Vector((0, 0, z)) + n * off

    seg = Q(32, 20)
    bev = 0.014                                                    # gerundete Sohlenkante
    zs = [0.0, bev * 0.25, bev] + [bev + (H - bev) * k / Q(5, 3) for k in range(1, Q(5, 3) + 1)]
    bm = bmesh.new()
    rings = []
    for z in zs:
        ins = 0.0 if z >= bev else bev * (1 - math.sqrt(max(0.0, 1 - ((bev - z) / bev) ** 2)))
        rings.append([bm.verts.new(point(2 * math.pi * k / seg, z, -ins)) for k in range(seg)])
    for a_, b_ in zip(rings, rings[1:]):
        for k in range(seg):
            bm.faces.new([a_[k], a_[(k + 1) % seg], b_[(k + 1) % seg], b_[k]])
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.triangulate(bm, faces=[fc for fc in bm.faces if len(fc.verts) > 4])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Fuss" + side); bm.to_mesh(me); bm.free()
    fo = link(bpy.data.objects.new("Fuss" + side, me))
    for pl in me.polygons:
        pl.use_smooth = True
    give(fo, M["koerper"])

    # Kappe: Schale über dem vorderen Teil (Winkel ±KAPPE_W), oben je Zehe ein Bogen, in der Mitte eine Kerbe
    def top(a):
        g = abs(math.degrees(a)) / KAPPE_W                          # 0 Mitte … 1 Rand
        toe = math.sin(math.pi * min(1.0, max(0.0, g)))            # Bogen je Zehe (höchste Stelle in der Zehenmitte)
        return H * (0.5 + 0.38 * toe ** 0.6)

    def thick(a, s):
        g = abs(math.degrees(a)) / KAPPE_W
        notch = 1.0 - 0.8 * math.exp(-(math.degrees(a) / 5.0) ** 2)   # senkrechte Kerbe zwischen den Zehen
        edge = min(1.0, (1.0 - g) / 0.12, (1.0 - s) / 0.12 + 0.25)  # zum Rand hin runder
        return KAPPE_T * notch * (0.35 + 0.65 * math.sqrt(max(0.0, edge)))
    na, nz = Q(36, 22), Q(7, 4)
    A = [math.radians(-KAPPE_W + 2 * KAPPE_W * i / na) for i in range(na + 1)]
    S = [k / nz for k in range(nz + 1)]
    gap = 0.003
    bm = bmesh.new()
    O = [[bm.verts.new(point(a, max(0.0015, s * top(a)), gap + thick(a, s))) for s in S] for a in A]
    I = [[bm.verts.new(point(a, max(0.0015, s * top(a)), gap)) for s in S] for a in A]
    for i in range(na):
        for j in range(nz):
            bm.faces.new([O[i][j], O[i + 1][j], O[i + 1][j + 1], O[i][j + 1]])
            bm.faces.new([I[i][j], I[i][j + 1], I[i + 1][j + 1], I[i + 1][j]])
    for i in range(na):                                            # Unterkante und Oberkante schließen
        bm.faces.new([O[i][0], I[i][0], I[i + 1][0], O[i + 1][0]])
        bm.faces.new([O[i][nz], O[i + 1][nz], I[i + 1][nz], I[i][nz]])
    for j in range(nz):                                            # Seitenkanten schließen
        bm.faces.new([O[0][j], O[0][j + 1], I[0][j + 1], I[0][j]])
        bm.faces.new([O[na][j], I[na][j], I[na][j + 1], O[na][j + 1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Zehenkappe" + side); bm.to_mesh(me); bm.free()
    cap = link(bpy.data.objects.new("Zehenkappe" + side, me))
    for pl in me.polygons:
        pl.use_smooth = True
    give(cap, M["sandstein"])
    return [fo, cap]


# ---------------------------------------------------------------- Gewichte

def clean_body_weights(body):
    """Bone Heat gibt der Taille etwas Schulter und Arm, der Hüfte etwas Oberschenkel mit: unter der Brust und innerhalb
    der Schultern zählen Schulter und Arm nicht, über dem Hüftgelenk geht der Oberschenkel weich in die Hüfte über"""
    gi = {g.index: g.name for g in body.vertex_groups}
    vg = {g.name: g for g in body.vertex_groups}
    for v in body.data.vertices:
        w = {gi[g.group]: g.weight for g in v.groups}
        co = v.co
        arm_k = smooth01((co.z - 0.97) / 0.08) if abs(co.x) < 0.17 else 1.0
        leg_k = smooth01((0.72 - co.z) / 0.1) if abs(co.x) < 0.2 else 1.0
        new = {}
        for b, x in w.items():
            if any(t in b for t in ("Shoulder", "Arm", "Hand")):
                new["mixamorig:Spine2"] = new.get("mixamorig:Spine2", 0.0) + x * (1 - arm_k)
                x *= arm_k
            elif "UpLeg" in b:
                new["mixamorig:Hips"] = new.get("mixamorig:Hips", 0.0) + x * (1 - leg_k)
                x *= leg_k
            new[b] = new.get(b, 0.0) + x
        tot = sum(new.values())
        if tot < 1e-6:
            continue
        for b, x in new.items():
            if b not in vg:
                vg[b] = body.vertex_groups.new(name=b)
            if x / tot > 1e-4:
                vg[b].add([v.index], x / tot, 'REPLACE')
            else:
                vg[b].remove([v.index])


def all_tree(ws):
    """zusätzlicher Suchbaum über alle Körperpunkte: eng anliegende Kleidung folgt der Haut darunter samt Schulter
    und Oberarm (sonst sticht die Schulter beim Armheben durch Träger und Borte)"""
    idx = [i for i, w in enumerate(ws.w) if w]
    kd = KDTree(len(idx))
    for j, i in enumerate(idx):
        kd.insert(ws.co[i], j)
    kd.balance()
    ws.trees["alle"] = (kd, idx)


def torso_w(ws, part="alle"):
    """Kleidung am Rumpf: Gewichte des Körpers darunter, unterhalb der Taille weich ganz an die Hüfte (dort liegen
    Gürtel und Rock, die an der Hüfte hängen)"""
    wt = ws(part)

    def f(co):
        lo = smooth01((co.z - 0.86) / 0.12)
        w = {b: x * lo for b, x in wt(co).items()}
        w["mixamorig:Hips"] = w.get("mixamorig:Hips", 0.0) + 1.0 - lo
        return w
    return f


def follow_w(src, wf, k=3):
    """Gewichte einer Lage von der Lage darunter übernehmen (nächste Punkte von src mit deren Gewichten wf): Borte,
    Schärpe und Siegel bewegen sich so genau wie der Stoff, auf dem sie liegen"""
    pts = [src.matrix_world @ v.co for v in src.data.vertices]
    ws = [wf(p) for p in pts]
    kd = KDTree(len(pts))
    for i, p in enumerate(pts):
        kd.insert(p, i)
    kd.balance()

    def f(co):
        acc, tot = {}, 0.0
        for _, i, d in kd.find_n(co, k):
            g = 1.0 / max(d, 0.003) ** 2
            tot += g
            for b, w in ws[i].items():
                acc[b] = acc.get(b, 0.0) + w * g
        return {b: w / tot for b, w in acc.items()}
    return f


def skirt_w(co):
    """Rock: oben an der Hüfte, nach unten zunehmend mit dem Oberschenkel der eigenen Seite (vorn und hinten beide)"""
    L = 0.45 * smooth01((0.68 - co.z) / 0.12)
    fl = smooth01((co.x + 0.07) / 0.14)
    return MU.blend_w([("Hips", 1.0 - L), ("LeftUpLeg", L * fl), ("RightUpLeg", L * (1 - fl))])


def shrink_under(body, covers, depth=0.02, reach=0.12):
    """wie wuestenbosse_mumie.shrink_under, ohne den Zuschlag an Mumienschultern: der Grundkörper liegt unter dicht
    deckenden Lagen bis zu depth tiefer (weicher Übergang), sichtbare Haut bleibt, wie sie ist"""
    verts, polys = [], []
    for o in covers:
        mw = o.matrix_world; base = len(verts)
        verts += [mw @ v.co for v in o.data.vertices]
        polys += [[base + i for i in p.vertices] for p in o.data.polygons]
    tree = BVHTree.FromPolygons(verts, polys)
    me = body.data
    mask, poke = [], []
    for v in me.vertices:
        co, n = v.co, v.normal
        hit = tree.ray_cast(co + n * 0.002, n, reach)
        back = tree.ray_cast(co, -n, 0.07)
        poke.append(back[3] + 0.02 if back[0] is not None else 0.0)
        mask.append(1.0 if hit[0] is not None or poke[-1] > 0 else 0.0)
    nb = [[] for _ in me.vertices]
    for e in me.edges:
        a, b = e.vertices
        nb[a].append(b); nb[b].append(a)
    for _ in range(2):
        mask = [min(m, sum(mask[j] for j in nb[i]) / max(len(nb[i]), 1)) if m > 0 else 0.0 for i, m in enumerate(mask)]
    for _ in range(2):
        mask = [0.5 * m + 0.5 * sum(mask[j] for j in nb[i]) / max(len(nb[i]), 1) for i, m in enumerate(mask)]
    for v, m, pk in zip(me.vertices, mask, poke):
        v.co -= v.normal * max(depth * m, pk)
    me.update()
    for _ in range(6):
        tb = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
        hit = {i for fa, fb in tb.overlap(tree) for i in me.polygons[fa].vertices}
        if not hit:
            break
        for i in hit:
            me.vertices[i].co -= me.vertices[i].normal * 0.005
        me.update()
    print("EINGEZOGEN %d von %d Punkten des Körpers (bis %.3f)" % (sum(1 for m in mask if m > 0.5), len(mask), depth))


# ---------------------------------------------------------------- Lagenprüfung

SOLID = ("Siegel_Koerper", "Kopf", "Maske", "Auge", "Hand", "Fuss", "Zehenkappe", "Bein", "Arm")
ANBAU = [("Kopf", "Siegel_Koerper", "Kopf sitzt auf dem Hals (Gelenk)"),
         ("Hand", "Siegel_Koerper", "Hand sitzt am Handgelenk (Gelenk)"),
         ("Fuss", "Siegel_Koerper", "Fuß sitzt am Knöchel (Gelenk)"),
         ("Fuss", "Bein", "Fuß sitzt am Knöchel (Gelenk)"),
         ("Hand", "Arm", "Hand sitzt am Handgelenk (Gelenk)"),
         ("Zehenkappe", "Fuss", "Steinkappe sitzt vorn im Fuß"),
         ("Auge", "Maske", "Leuchteinsatz liegt in der Augenmulde")]


def _kind(name):
    return "fest" if name.startswith(SOLID) else "lage"


def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            sided = lambda n: ("Left" in n) or ("Right" in n)
            if sided(a) and sided(b) and ("Left" in a) != ("Left" in b):
                return None
            return why
    return None


def layer_report(objs, label="Ruhe"):
    where = {}
    res = MU.overlaps(objs, where=where)
    sums = {"lage/lage": 0, "lage/fest": 0, "fest/fest": 0, "anbau": 0}
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = _anbau(a, b)
        cat = "anbau" if why else "%s/%s" % tuple(sorted((_kind(a), _kind(b)), reverse=True))
        sums[cat] += n
        print("LAGE %-6s %-9s %-20s %-20s %5d %s %s" % (label, cat, a, b, n, why or "", tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Lage/Lage %d, Lage/fest %d, fest/fest %d, gewollter Anbau %d" %
          (label, sums["lage/lage"], sums["lage/fest"], sums["fest/fest"], sums["anbau"]))
    return sums


def split_body(body):
    """Grundkörper für die Prüfung in Bewegung in Teile nach Gewicht zerlegen: Beine, Arme, Rumpf"""
    gi = {g.index: g.name for g in body.vertex_groups}
    parts = []
    for nm, keys in (("BeinLeft", ("LeftUpLeg", "LeftLeg")), ("BeinRight", ("RightUpLeg", "RightLeg")),
                     ("ArmLeft", ("LeftArm", "LeftForeArm")), ("ArmRight", ("RightArm", "RightForeArm"))):
        c = body.copy(); c.data = body.data.copy(); c.name = nm; link(c)
        w = [sum(g.weight for g in v.groups if gi[g.group].split(":")[-1] in keys) for v in c.data.vertices]
        bm = bmesh.new(); bm.from_mesh(c.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(w[v.index] for v in f.verts) / len(f.verts) < 0.5], context='FACES')
        bm.to_mesh(c.data); bm.free()
        parts.append(c)
    return parts


def motion_report(objs, arm, frames):
    """Lagenprüfung in Bewegung: alle Teile vorübergehend ans Skelett; je Bild die Flächenpaare verschiedener Teile,
    die sich schneiden und in Ruhe nicht geschnitten haben (ohne gewollten Anbau). Der Grundkörper ist für Bein gegen
    Bein und Arm gegen Kleidung in Beine und Arme zerlegt. Liefert {Clip: [(Bild, Anzahl, wichtigste Paare)]}."""
    extra = split_body(objs[0])
    test = [o for o in objs[1:]] + extra
    for o in test:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in test]
    rest = set(MU.overlaps(test).keys())
    same_side_limb = lambda a, b: a.startswith(("Bein", "Arm")) and (("Left" in a) == ("Left" in b)) and \
        b.startswith(("Bein", "Arm", "Wickel", "Abschluss", "Hand", "Fuss", "Zehenkappe"))
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:]
             if (a, b) not in rest and not _anbau(a, b) and not same_side_limb(a, b) and not same_side_limb(b, a)]
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    result = {}
    for act in [a for a in bpy.data.actions if a.name.split("_")[0] in frames]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        for f in frames[act.name.split("_")[0]](a0, a1):
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = MU.overlaps(test, dg, pairs, where)
            n = sum(res.values())
            top = sorted(res.items(), key=lambda kv: -kv[1])[:6]
            print("BEWEGUNG %-8s Bild %3d: %4d neue Schnitte  %s" % (act.name, f, n, "; ".join("%s/%s %d %s" % (a, b, k, tuple(round(x, 2) for x in where[(a, b)])) for (a, b), k in top)))
            result.setdefault(act.name, []).append((f, n, top))
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in test:
        o.modifiers.remove(o.modifiers["Probe"])
    for c in extra:
        bpy.data.objects.remove(c, do_unlink=True)
    bpy.context.view_layer.update()
    return result


# ---------------------------------------------------------------- Ablauf

# Spielfassung: Dreiecke je Teil (Namensanfang), zusammen knapp unter 7000; die Maske behält am meisten (sie macht die
# Figur aus der Spielkamera erkennbar), Reifen und Borten werden am stärksten vereinfacht
LIGHT = [("Maskenband", 120), ("Maske", 680), ("Kopf", 220), ("Siegel_Koerper", 620), ("Tunika", 600), ("Rock", 620),
         ("Borte_Hals", 170), ("Borte_Arm", 150), ("Guertel", 300), ("Schaerpe", 230), ("Siegel", 190), ("Wickel", 110),
         ("Abschluss", 110), ("Hand", 270), ("Fuss", 200), ("Zehenkappe", 120)]


def light_budget(objs):
    for o in objs:
        for pre, n in LIGHT:
            if o.name.startswith(pre):
                MU.decimate_to(o, n)
                break
        if o.name == "Tunika":                                     # vergröberter Saum bleibt unter Rock und Gürtel
            for v in o.data.vertices:
                if v.co.z < 0.81:
                    v.co -= v.normal * 0.006 * smooth01((0.81 - v.co.z) / 0.02)
            o.data.update()
        if o.name == "Siegel":                                     # Siegel als Ganzes mit der Schärpe nach außen
            for v in o.data.vertices:
                v.co += Vector((0.1, -0.99, 0.08)).normalized() * 0.006
            o.data.update()
        lift = 0.003 if o.name.startswith("Borte") else 0.006 if o.name == "Schaerpe" else 0.0
        if lift:                                                   # vergröberte Borten, Schärpe und Siegel liegen etwas höher auf
            for v in o.data.vertices:
                v.co += v.normal * lift
            o.data.update()


def rigid_to(objs, bone):
    for o in objs:
        tag(o, lambda co, b=bone: {b: 1.0})
    return objs


@variante("wueste_siegelwandler", "zombie")
def siegelwandler(arm, base_body):
    remove_body(base_body)
    shape_skeleton(arm)
    calm_motions(arm)
    M = siegel_tones()
    eye_m = look("Siegel_Augen", (1.0, 0.86, 0.22), rough=0.4, emit=(1.0, 0.8, 0.14), strength=2.2)
    body, trunk, trunk_legs, limbs = body_shapes(arm)
    head = head_shape()
    head_stack = MU.Stack([head])
    mask = mask_parts(M, eye_m)
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        for o in [body, head] + mask:
            o.data.materials.clear(); give(o, grey)
        MU.heat_weights(body, arm)
        tag(body, lambda co: {}); bind_tagged(body, arm, "mixamorig:Spine1")
        for o in [head] + mask:
            tag(o, lambda co: {"mixamorig:Head": 1.0}); bind_tagged(o, arm, "mixamorig:Head")
        for o in [trunk, trunk_legs] + list(limbs.values()):
            bpy.data.objects.remove(o, do_unlink=True)
        return
    give(head, M["koerper"]); give(body, M["koerper"])
    band = mask_band(M, head_stack)
    MU.heat_weights(body, arm)
    clean_body_weights(body)
    ws = MU.WeightSource(body)
    all_tree(ws)
    toned, plain = [body], []
    tag(body, lambda co: {})
    toned += rigid_to([head, mask[0], band], "mixamorig:Head")
    plain += rigid_to(mask[1:], "mixamorig:Head")
    # Kleidung von innen nach außen
    stack = MU.Stack([trunk])
    tun, trims = tunic_parts(M, trunk, stack)
    tw = torso_w(ws)
    tag(tun, tw); toned.append(tun)
    on_tunic = follow_w(tun, tw)
    for o in trims:
        tag(o, on_tunic); toned.append(o)
    skirt_stack = MU.Stack([trunk_legs, tun] + trims)
    sk = skirt(M, skirt_stack)
    tag(sk, skirt_w); toned.append(sk)
    stack.add(sk)
    bt = belt(M, stack)
    toned += rigid_to([bt], "mixamorig:Hips")
    sa = sash(M, MU.Stack([trunk, tun, sk] + trims + [bt]))       # kurze Reichweite: liegt auf dem Gürtel, nicht auf dem Rocksaum
    stack.add(sa)
    tag(sa, on_tunic); toned.append(sa)
    se = seal(M, MU.Stack([sa, tun] + trims))
    tag(se, follow_w(sa, on_tunic)); toned.append(se)              # gleiche Gewichte wie die Schärpe darunter
    # Glieder
    for o, bone in limb_wraps(M, arm, limbs):                      # Bänder gehen mit der Haut darunter mit
        sd = "Left" if "Left" in bone else "Right"
        tag(o, ws(("leg" if "Leg" in bone else "arm") + sd)); toned.append(o)
    for side in ("Left", "Right"):
        toned += rigid_to([hand(M, arm, side)], "mixamorig:%sHand" % side)
        toned += rigid_to(foot(M, arm, side), "mixamorig:%sFoot" % side)
    for o in [trunk, trunk_legs] + list(limbs.values()):
        bpy.data.objects.remove(o, do_unlink=True)
    if LEICHT:
        light_budget(toned + plain)
    for o in toned:                                                # Schärpe und Siegel liegen etwas höher auf (Rockbund, Unterarm)
        if o.name == "Schaerpe":                                   # am Rockbund (unterster Teil an der Hüfte) noch etwas mehr
            for v in o.data.vertices:
                v.co += v.normal * (0.004 + 0.008 * smooth01((0.8 - v.co.z) / 0.04))
            o.data.update()
        if o.name == "Siegel":                                     # als Ganzes mit der Schärpe nach außen
            for v in o.data.vertices:
                v.co += Vector((0.1, -0.99, 0.08)).normalized() * 0.004
            o.data.update()
    covers = [o for o in toned[1:] if not o.name.startswith(("Kopf", "Maske", "Maskenband", "Hand", "Fuss", "Zehenkappe", "Wickel", "Abschluss"))]
    shrink_under(body, covers, depth=0.03)
    shrink_under(body, [o for o in toned if o.name.startswith(("Wickel", "Abschluss"))], depth=0.0)   # Bänder: Haut knapp darunter
    layer_report(toned + plain)
    if os.environ.get("SW_BEWEGUNG"):
        motion_report(toned + plain, arm, {"Walk": lambda a0, a1: range(a0, a1 + 1, 3), "Attack": lambda a0, a1: range(a0, a1 + 1, 2)})
    for o in toned + plain:
        o.data.validate()
        o.data.calc_loop_triangles()
        print("TEIL %-22s %5d" % (o.name, len(o.data.loop_triangles)))
    g = join_parts(toned, "Siegelwandler")
    bake_tones(g, light_top=0.06, seed=31, ao_dist=0.12)
    g = join_final(g, plain, "Siegelwandler")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "mixamorig:Spine1")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("SIEGELWANDLER", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)
