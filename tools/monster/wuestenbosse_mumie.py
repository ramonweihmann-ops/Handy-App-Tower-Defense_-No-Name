# Wüstenwelt, kleiner Boss „Mumie“ (Mockup, noch nicht im Spiel). Vorlage: Vorlage_Raw/Wuestenbosse_Referenz_v1/
# kleiner_boss_ansichten.png (große Hauptansicht links bestimmt Silhouette, Proportionen und Farben; rechts vorn, oben,
# Seite, hinten), kleiner_boss_details.png und BLENDER_HINWEISE.txt (Abschnitte GEMEINSAMER AUFBAU, KLEINER BOSS,
# MATERIALIEN, MODELLIERREIHENFOLGE, ANIMATION, KAMERAS UND ABNAHME).
# Aufruf: blender -b -P tools/monster/wuestenbosse_mumie.py -- wueste_mumie <ziel.glb>
#         STUFE=form …  nur die großen Volumen in Grau (Silhouette gegen die Hauptansicht prüfen)
#
# Entscheidungen:
# - Skelett und Bewegungen (Walk, Attack, Run) vom Brecher: seine Arme stehen in Ruhehaltung schräg nach außen wie in
#   der Vorlage (der Koloss lässt sie nach vorn hängen). Im Ruheskelett nur verschoben bzw. als Ganzes gedreht, nicht
#   neu aufgebaut: Beine um BEIN_DX nach außen (Platz für die breiten Füße), Oberarme um ARM_HEBEN weiter abgespreizt,
#   Unterarme um ELLENBOGEN nach vorn gebeugt (die Hände greifen nach vorn wie in der Hauptansicht). Die lokalen
#   Drehungen der Bewegungen bleiben, die Clips passen also weiter.
# - Der Kopf ist so groß wie in der Vorlage (etwa 0,45 der Höhe). Beim Angriff reißt der Brecher die Arme über den
#   Kopf; damit Arme und Hände nicht durch Kopf und Schal fahren, werden die Oberarme in diesen Bildern so weit nach
#   außen gedreht, bis sie frei sind (keep_arms_clear, rechnet die Schlüsselbilder neu).
# - Maße aus der Vorderansicht der Vorlage (VORN, px_map): Figur 2,2 hoch, kurze kräftige Beine, breite Füße.
# - Weiche Formen (Clay/Vinyl): dunkler Grundkörper aus Metaballs, mit Bone Heat auf das Skelett gewichtet. Darauf
#   liegen die Bandagen als flache, breite Bänder (flacher Querschnitt, Ränder weich in den Körper gezogen, keine
#   Röhren); sie übernehmen die Gewichte des Körpers darunter und dehnen so mit.
# - Starr an ihren Knochen: Kopf mit Stirnreif, Stein und Bandenenden (Head), Gürtel mit Schnalle (Hips), Armreifen
#   (ForeArm), Hände (Hand), Fußreifen (Leg), Füße (Foot). Schal am Brustkorb (oben mit dem Hals), Umhang mit weichem
#   Übergang den Rücken hinunter, Lendenschurz unten halb mit den Oberschenkeln (ohne Hilfsknochen, ohne Simulation).
# - Farben je Ecke (tone()/bake_tones() aus kantig.py, auf das Kampflicht abgestimmt), keine Textur. Augen leuchten
#   über ein eigenes Material „Mumie_Augen“ (Stärke im Spiel getrennt einstellbar).
# - Die zwei Bandenenden sitzen links hinten am Kopf, so wie die Vorlage sie von vorn zeigt (Bildseite links = rechte
#   Körperseite, −x). Der Stirnreif ist geschlossen; hinten läuft eine Bandage darüber (die Rückansicht zeigt dort
#   kein Gold). Der Umhang folgt Haupt- und Seitenansicht (kurz, bis zur Mitte der Oberschenkel), die Rückansicht
#   zeigt ihn nicht.
# - Budget Boss: höchstens 14 000 Dreiecke.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *
from kantig import _outward
from tempelplanet import rigid, finish_armor     # starre Teile und Zusammenbau wie beim Tempelkoloss
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils import Quaternion

STUFE = os.environ.get("STUFE", "voll")
H = 2.2                   # Höhe der Figur (Scheitel)
BEIN_DX = 0.08            # Beine im Skelett nach außen versetzt
ARM_HEBEN = 10.0          # Oberarme im Skelett weiter abgespreizt (Grad)
ELLENBOGEN = 35.0         # Unterarme im Skelett nach vorn gebeugt (Grad)

# Vorderansicht der Vorlage (Ausschnitt 750..1140 × 60..450, doppelt vergrößert): Mitte x 383, Boden y 755, Höhe 737 px
VORN = px_map(383, 755, H / 737.0)

HEAD_C = Vector((0.0, -0.02, 1.70))       # Mitte des Kopfes (der untere Teil steckt im Schal)
HEAD_R = Vector((0.5, 0.46, 0.47))        # Halbachsen der Kopfkugel ohne Bandagen: etwas breiter als hoch
MULDE_Z = 1.565                           # Mitte der Gesichtsöffnung


# ---------------------------------------------------------------- Skelett

def widen_legs(arm, dx):
    """Beinketten im Ruheskelett seitlich verschieben (Richtungen bleiben, die Bewegungen passen weiter)"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        root = eb["mixamorig:%sUpLeg" % side]
        root.use_connect = False
        for b in [root] + list(root.children_recursive):
            b.head.x += s * dx; b.tail.x += s * dx
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def rotate_chain(arm, root_name, pivot, axis, deg):
    """Knochen ab root_name (mit allen Kindern) im Ruheskelett um pivot drehen. Die Bewegungen (lokale Drehungen)
    bleiben gleich; die Haltung ändert sich in jedem Bild um dieselbe Drehung im Elternraum."""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    root = eb[root_name]
    M = Matrix.Translation(pivot) @ Matrix.Rotation(RAD(deg), 4, Vector(axis).normalized()) @ Matrix.Translation(-Vector(pivot))
    for b in [root] + list(root.children_recursive):
        b.transform(M, scale=False, roll=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def shape_arms(arm, raise_deg, elbow_deg):
    """Arme wie in der Vorlage: Oberarm etwas weiter abgespreizt, Unterarm im Ellenbogen nach vorn gebeugt
    (die Hände greifen nach vorn). Drehachse am Ellenbogen ist die Beugeachse (Oberarm × vorn)."""
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        sh = BP(arm, side + "Arm")
        rotate_chain(arm, "mixamorig:%sArm" % side, sh, (0, 1, 0), -s * raise_deg)
        sh, el = BP(arm, side + "Arm"), BP(arm, side + "ForeArm")
        h = (el - sh).normalized().cross(Vector((0, -1, 0))).normalized()
        rotate_chain(arm, "mixamorig:%sForeArm" % side, el, h, elbow_deg)


def BP(arm, name, t=0.0):
    b = arm.data.bones["mixamorig:" + name]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Farben

def mumie_tones():
    return {
        "bandage": tone("Bandage", (0.86, 0.67, 0.53), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.52, 0.34, 0.27)),
        "bandage_hi": tone("Bandage_hell", (0.9, 0.72, 0.58), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.55, 0.37, 0.29)),
        "bandage_lo": tone("Bandage_dunkel", (0.81, 0.62, 0.49), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.48, 0.31, 0.25)),
        "koerper": tone("Koerper", (0.40, 0.27, 0.25), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.20, 0.12, 0.12)),
        "kopf": tone("Kopf", (0.47, 0.33, 0.29), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.24, 0.15, 0.14)),
        "mulde": tone("Mulde", (0.17, 0.10, 0.10), kind="haut", var=0.02, edge=0.04, ao=0.3, shade=(0.08, 0.05, 0.05)),
        "gold": tone("Gold", (0.95, 0.66, 0.16), kind="metall", var=0.03, edge=0.2, ao=0.35, shade=(0.6, 0.34, 0.06)),
        "gold_matt": tone("Gold_matt", (0.9, 0.62, 0.16), kind="haut", var=0.03, edge=0.16, ao=0.35, shade=(0.55, 0.32, 0.06)),
        "stein": tone("Stein", (0.15, 0.42, 0.96), kind="glanz", var=0.06, edge=0.3, ao=0.2, shade=(0.05, 0.16, 0.5)),
        "schal": tone("Schal", (0.71, 0.27, 0.18), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.40, 0.12, 0.09)),
        "schal_lo": tone("Schal_dunkel", (0.62, 0.22, 0.15), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.34, 0.10, 0.08)),
        "guertel": tone("Guertel", (0.50, 0.28, 0.16), kind="haut", var=0.03, edge=0.14, ao=0.35, shade=(0.28, 0.14, 0.07)),
        "loch": tone("Loch", (0.17, 0.09, 0.06), kind="haut", var=0.0, edge=0.0, ao=0.1),
        "zehen": tone("Zehen", (0.47, 0.32, 0.32), kind="haut", var=0.03, edge=0.14, ao=0.4, shade=(0.24, 0.14, 0.15)),
    }


# ---------------------------------------------------------------- große Volumen

def body_shape(arm):
    """dunkler Grundkörper: Rumpf, Hals, Arme, Beine (ohne Kopf, Hände, Füße) aus Metaballs, zu einer Hülle vereint"""
    R = mb_family("Rumpf")
    mb_ell(R, (0, 0.04, 0.70), (0.29, 0.21, 0.17))              # Becken
    mb_ell(R, (0, 0.03, 0.87), (0.285, 0.2, 0.15))              # Taille
    mb_ell(R, (0, 0.04, 1.02), (0.32, 0.22, 0.16))              # Brust
    mb_ell(R, (0, 0.05, 1.12), (0.36, 0.2, 0.1))                # Schulterpartie
    mb_caps(R, (0, 0.05, 1.12), (0, 0.03, 1.36), 0.12)          # Hals (verschwindet im Schal)
    for s in (1, -1):
        mb_ell(R, (0.39 * s, 0.03, 1.14), (0.15, 0.145, 0.14))  # Schulterkugel
    parts = [R]
    for side, s in (("Left", 1), ("Right", -1)):
        A_ = mb_family("Arm" + side)
        sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        mb_caps(A_, sh, el, 0.125)
        mb_caps(A_, el, wr, 0.12)
        c, semi, q = along(el, wr, 0.135, 0.14, 0.6); mb_ell(A_, c, semi, q)       # Unterarm zum Handgelenk hin kräftig
        parts.append(A_)
        L_ = mb_family("Bein" + side)
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        mb_ell(L_, (hp.x + 0.02 * s, 0.03, 0.54), (0.235, 0.225, 0.19))               # Oberschenkel
        mb_caps(L_, kn, an + Vector((0, 0, 0.05)), 0.185)                             # Schienbein
        mb_ell(L_, tuple(kn.lerp(an, 0.35)), (0.2, 0.195, 0.15))                    # Wade
        parts.append(L_)
    meshes = [mb_to_mesh(o) for o in parts]
    body = join_parts(meshes, "Mumie_Koerper")
    remesh(body, 0.014)
    md = body.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 4; apply_mod(body, md)
    decimate_to(body, 1100)
    return body


def decimate_to(o, tris):
    o.data.calc_loop_triangles()
    n = len(o.data.loop_triangles)
    if n > tris:
        md = o.modifiers.new("Weniger", 'DECIMATE'); md.ratio = tris / n; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o


def head_shape():
    """große glatte Kopfkugel (etwas breiter als hoch) mit breiter, runder Gesichtsöffnung (negatives Metaball).
    Die Flächen in der Öffnung werden ein eigenes, dunkleres Teil (Mulde). Liefert (Kopf, Mulde, BVH beider)."""
    R = mb_family("Kopf")
    mb_ell(R, tuple(HEAD_C), tuple(HEAD_R * 0.965))                      # etwas kleiner: die Binden liegen sicher darüber
    mb_ell(R, (0, HEAD_C.y - HEAD_R.y * 0.95, MULDE_Z), (0.37, 0.13, 0.14), neg=True)
    o = mb_to_mesh(R)
    remesh(o, 0.016)
    md = o.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 3; apply_mod(o, md)
    decimate_to(o, 640)
    bvh = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())

    def in_mulde(c):
        q = c - HEAD_C
        return q.y < -0.15 and (q.x / HEAD_R.x) ** 2 + (q.y / HEAD_R.y) ** 2 + (q.z / HEAD_R.z) ** 2 < 0.875
    mulde = o.copy(); mulde.data = o.data.copy(); mulde.name = "Mulde"; link(mulde)
    for ob, keep in ((o, False), (mulde, True)):
        bm = bmesh.new(); bm.from_mesh(ob.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if in_mulde(f.calc_center_median()) != keep], context='FACES')
        bm.to_mesh(ob.data); bm.free()
    return o, mulde, bvh


def head_pt(q):
    """Punkt und Flächenrichtung auf dem Kopf-Ellipsoid in Richtung q (Einheitsvektor im Kugelraum)"""
    P = HEAD_C + Vector((q.x * HEAD_R.x, q.y * HEAD_R.y, q.z * HEAD_R.z))
    N = Vector((q.x / HEAD_R.x, q.y / HEAD_R.y, q.z / HEAD_R.z)).normalized()
    return P, N


def head_S(n, u):
    """Abtaster für Bänder auf dem Kopf: Band um die Achse n, Winkel 0 in Richtung u; t = Breitengrad (Grad)"""
    n = Vector(n).normalized(); u = Vector(u); u = (u - n * u.dot(n)).normalized(); v = n.cross(u)

    def S(th, phi):
        a, f = RAD(th), RAD(phi)
        return head_pt(math.cos(f) * (math.cos(a) * u + math.sin(a) * v) + math.sin(f) * n)
    return S


class Axis:
    """Abtaster für Bänder um Glieder und Rumpf: Strahlen von einer Achse nach außen auf den Grundkörper.
    th = Winkel um die Achse (0 in Richtung ref), t = Lage entlang der Achse (Länge ab a)."""
    def __init__(self, bvh, a, b, ref=(0, -1, 0), mirror=False):
        self.bvh = bvh; self.a = Vector(a); d = Vector(b) - self.a; self.L = d.length; self.ax = d / self.L
        r = Vector(ref); u = r - self.ax * r.dot(self.ax)
        if u.length < 1e-3:
            u = Vector((0, 0, 1)) - self.ax * self.ax.z
        self.u = u.normalized(); self.v = self.ax.cross(self.u); self.m = -1.0 if mirror else 1.0

    def __call__(self, th, t):
        a = RAD(th * self.m)
        p = self.a + self.ax * t; r = math.cos(a) * self.u + math.sin(a) * self.v
        hit = self.bvh.ray_cast(p, r, 1.2)
        if hit[0] is None:
            return p + r * 0.1, r
        n = hit[1] if hit[1].dot(r) > 0 else -hit[1]
        return hit[0], (n * 0.5 + r * 0.5).normalized()


PROF_FLAT = [(-1.0, -0.15), (-0.55, 0.95), (0.55, 0.95), (1.0, -0.15)]       # flaches Band, Ränder im Körper
PROF_SOFT = [(-1.0, -0.15), (-0.6, 0.9), (0.0, 1.0), (0.6, 0.9), (1.0, -0.15)]
PROF_RING = [(-1.0, -0.4), (-1.0, 0.55), (-0.72, 1.0), (0.72, 1.0), (1.0, 0.55), (1.0, -0.4)]  # Reif mit sichtbarer Kante
PROF_HEAD = [(-1.0, -0.5), (-0.8, 0.6), (-0.4, 1.0), (0.4, 1.0), (0.8, 0.6), (1.0, -0.5)]     # dünnes Kopfband, weich gefast
PROF_LIMB = [(-1.0, 0.15), (-0.94, 0.8), (-0.82, 1.0), (0.82, 1.0), (0.94, 0.8), (1.0, 0.15)]  # Binde, Rand liegt auf
PROF_THIN = [(-1.0, -0.1), (-0.94, 0.75), (-0.82, 1.0), (0.82, 1.0), (0.94, 0.75), (1.0, -0.1)]   # flach, nur feine Fase


def band(name, S, thetas, center, hw, thick, lift, prof=PROF_FLAT, closed=False, taper=0.18, flare=0.0, ring=False):
    """Bandage als flaches, breites Band über einen Abtaster S(th, t) -> (Punkt, Richtung nach außen).
    thetas: Winkel entlang des Bandes; center(th)/hw(th): Mitte und halbe Breite (in t); thick: Stärke; lift: Abstand
    zur Unterlage (spätere Lagen liegen höher). Offene Bänder laufen an den Enden flach und schmal aus (taper).
    flare: Unterkante (s = −1) steht um diesen Betrag weiter ab (Stoffschürzen). ring: geschlossener Querschnitt."""
    n = len(thetas)
    rows = []
    for i, th in enumerate(thetas):
        e = 1.0
        if not closed and taper > 0:
            e = smooth01(min(i, n - 1 - i) / max((n - 1) * taper, 1e-6))
        c = center(th) if callable(center) else center
        w = hw(th) if callable(hw) else hw
        row = []
        for s, h in prof:
            P, N = S(th, c + s * w * (0.6 + 0.4 * e))
            off = lift + flare * (1 - s) * 0.5 + thick * (h * (0.25 + 0.75 * e) if h > 0 else h)
            row.append(P + N * off)
        rows.append((row, N))
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in row] for row, _ in rows]
    m = len(prof)
    pairs = list(range(n if closed else n - 1))
    flip = None
    for i in pairs:
        a, b = V[i], V[(i + 1) % n]
        ks = list(range(m - 1)) + ([m - 1] if ring else [])
        for k in ks:
            k2 = (k + 1) % m
            f = bm.faces.new([a[k], a[k2], b[k2], b[k]])
            if flip is None and k == m // 2 - 1 + (0 if m % 2 else 0):
                f.normal_update()
                flip = f.normal.dot(rows[i][1]) < 0
    if not closed:
        if ring:
            bm.faces.new(V[0]); bm.faces.new(list(reversed(V[-1])))
    if flip:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def degs(a, b, step):
    k = max(1, int(round(abs(b - a) / step)))
    return [a + (b - a) * i / k for i in range(k + 1)]


def ring_degs(step):
    k = int(round(360 / step))
    return [i * 360.0 / k for i in range(k)]


def sweep_path(name, pts, widths, depths, up_hint, closed=False, round_=0.6, segs=8, cap=True):
    """flacher Strang entlang einer Linie (Bandenenden, Fassungsrahmen): Querschnitt flaches Rund (Breite quer zur
    Fläche, Tiefe entlang up_hint); up_hint(i) oder Vektor gibt die Richtung der flachen Seite"""
    P = [Vector(p) for p in pts]
    n = len(P)
    frames = []
    for i in range(n):
        if closed:
            t = (P[(i + 1) % n] - P[(i - 1) % n]).normalized()
        else:
            t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        f = Vector(up_hint(i) if callable(up_hint) else up_hint)
        w = t.cross(f).normalized(); f = w.cross(t).normalized()
        fr = []
        for k in range(segs):
            a = 2 * math.pi * (k + 0.5) / segs
            ca, sa = math.cos(a), math.sin(a)
            fr.append(P[i] + w * widths[i] * math.copysign(abs(ca) ** round_, ca) + f * depths[i] * math.copysign(abs(sa) ** round_, sa))
        frames.append(fr)
    o = sweep(name, frames, closed=closed, caps=cap, bevel=0.0)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


# ---------------------------------------------------------------- Kopf

def head_parts(M, bvh):
    """breite, flache Binden, die fast den ganzen Kopf bedecken (je etwa ein Fünftel der Kopfhöhe breit, tragen kaum
    auf): quer über den Mund, hinten um den Kopf, ein breites Stirnband mit schmalem Goldreif, darüber schräg
    gekreuzte Scheitelbänder. Dunkel bleiben nur das Gesicht und wenige schmale Spalten. Alles starr am Kopf."""
    parts, plain = [], []
    T = 0.005                                                          # Stärke einer Binde
    step = 0.0022                                                      # jede Binde liegt etwas höher als die vorige

    def tilted(bx, gy):
        """Band um eine geneigte Achse: bx > 0 vorn höher als hinten, gy > 0 links (+x) höher als rechts"""
        n = Matrix.Rotation(RAD(-gy), 3, 'Y') @ Matrix.Rotation(RAD(-bx), 3, 'X') @ Vector((0, 0, 1))
        return head_S(n, (0, -1, 0))
    full = ring_degs(18)
    # Lagen von unten nach oben. Vorn: Mund z 1,35–1,49, Gesicht bis 1,69, Stirnband 1,71–1,92 mit dem Reif bei 1,86
    k = 0
    parts.append(give(band("Hinterkopfband", head_S((0, 0, 1), (0, -1, 0)), degs(52, 308, 16), -6, 13.0, T, 0.0, prof=PROF_THIN,
                           taper=0.1), M["bandage_lo"]))
    lay = [("Mundband", ("t", -12, -4), -25, 9.5, "bandage"),
           ("Scheitelband1", ("m", 30), 0, 12.0, "bandage_hi"),
           ("Scheitelband2", ("m", -40), 0, 12.0, "bandage"),
           ("Seitenband", ("t", -10, 15), 45, 12.0, "bandage_lo"),
           ("Stirnband", ("t", -2, 2), 15, 13.0, "bandage_hi"),
           ("Oberband", ("t", 8, -16), 40, 12.0, "bandage")]
    for i, (nm, ax, phi, hw, tn) in enumerate(lay):
        lift = step * (i + 1)
        if ax[0] == "m":                                               # Meridian über den Scheitel
            n = Matrix.Rotation(RAD(ax[1]), 3, 'Z') @ Vector((1, 0, 0))
            o = band(nm, head_S(n, (0, 0, 1)), degs(-68, 68, 8.5), 0, hw, T, lift, prof=PROF_THIN, taper=0.1)
        else:
            o = band(nm, tilted(ax[1], ax[2]), full, phi, hw, T, lift, prof=PROF_THIN, closed=True)
        parts.append(give(o, M[tn]))
    # schmaler Goldreif auf dem Stirnband (läuft seitlich flach aus), große Rautenfassung vorn
    gold_S = tilted(-2, 2)
    parts.append(give(band("Stirnreif", gold_S, degs(-100, 100, 12.5), 19.5, 4.0, 0.014, step * 7 + 0.004, prof=PROF_RING, ring=True,
                           taper=0.1), M["gold_matt"]))
    P, N = gold_S(0, 19.5)
    parts += setting("Stirn", P + N * 0.034, N, Vector((0, 0, 1)), 0.14, 0.18, 0.09, 0.11, M)
    plain += eye_parts(bvh)
    parts += head_tails(M)
    return parts, plain


def eye_parts(bvh):
    """zwei große, runde Mandelaugen in der Mulde (außen hoch, innen tief, oben flacher, unten rund), leicht vertieft,
    leuchtend gelb mit orangem Rand"""
    eye_m = look("Mumie_Augen", (1.0, 0.88, 0.25), rough=0.4, emit=(1.0, 0.82, 0.16), strength=2.4)
    rim_m = look("Mumie_Augenrand", (1.0, 0.48, 0.08), rough=0.5, emit=(1.0, 0.4, 0.04), strength=1.2)
    out = []
    for s in (1, -1):
        cx, cz = 0.165 * s, 1.6

        def pt(a, top, g):
            e = (1 - a * a)
            line = 0.04 * a                                            # Ecken: innen tief, außen hoch
            z = line + 0.022 * e ** 0.8 + g if top else line - 0.088 * e ** 0.62 - g
            return cx + s * a * (0.112 + g * 0.8), cz + z

        for nm, g, off, mat in (("Augenrand", 0.011, 0.005, rim_m), ("Auge", 0.0, 0.010, eye_m)):
            n = 10
            ring = [pt(-1 + 2 * k / n, True, g) for k in range(n + 1)] + [pt(1 - 2 * k / n, False, g) for k in range(1, n)]
            vs = []
            for x, z in ring + [(cx + s * 0.01, cz - 0.015)]:
                hit = bvh.ray_cast(Vector((x, HEAD_C.y - 1.0, z)), Vector((0, 1, 0)), 2.0)
                vs.append((hit[0] if hit[0] is not None else Vector((x, -0.4, z))) - Vector((0, off, 0)))
            bm = bmesh.new()
            bv = [bm.verts.new(v) for v in vs]
            c = bv[-1]; bv = bv[:-1]
            for k in range(len(bv)):
                bm.faces.new([c, bv[k], bv[(k + 1) % len(bv)]])
            _outward(bm, (0, -1, 0))
            out.append(give(finish("%s%d" % (nm, s), bm, smooth=True), mat))
    return out


def setting(name, P, N, up, hw, hh, gw, gh, M, depth=0.05):
    """Rautenfassung (dicker Goldrahmen, Rückplatte) mit geschliffenem blauem Stein: P Mitte vorn auf der Unterlage,
    N nach außen, up nach oben; hw/hh halbe Breite/Höhe der Raute, gw/gh des Steins"""
    N = N.normalized(); r = up.cross(N).normalized(); u = N.cross(r).normalized()
    Q = lambda x, z, y=0.0: P + r * x + u * z + N * y
    rim = []
    for k in range(4):                                                 # Raute mit gerundeten Ecken
        a = k * math.pi / 2
        corner = Vector((math.cos(a) * hw * 0.82, math.sin(a) * hh * 0.82))
        nxt = Vector((math.cos(a + math.pi / 2) * hw * 0.82, math.sin(a + math.pi / 2) * hh * 0.82))
        for t in (0.0, 0.18, 0.5, 0.82):
            q = corner.lerp(nxt, t)
            rim.append(q)
    pts = [Q(q.x, q.y, 0.028) for q in rim]
    frame = sweep_path(name + "_Rahmen", pts, [0.042] * len(pts), [0.032] * len(pts), lambda i: N, closed=True, round_=0.5, segs=6)
    plate = hull(name + "_Platte", [Q(x, z, y) for x, z in ((hw * 0.84, 0), (0, hh * 0.84), (-hw * 0.84, 0), (0, -hh * 0.84)) for y in (-depth, 0.012)], bevel=0.0)
    outline = [Q(gw, 0, 0.012), Q(0, gh, 0.012), Q(-gw, 0, 0.012), Q(0, -gh, 0.012)]
    mid = [Q(gw * 0.5, gh * 0.5, 0.042), Q(-gw * 0.5, gh * 0.5, 0.042), Q(-gw * 0.5, -gh * 0.5, 0.042), Q(gw * 0.5, -gh * 0.5, 0.042)]
    gem = hull(name + "_Stein", outline + mid + [Q(0, 0, 0.056)], bevel=0.0)
    for p in gem.data.polygons:
        p.use_smooth = False
    return [give(frame, M["gold"]), give(plate, M["gold"]), give(gem, M["stein"])]


def head_tails(M):
    """zwei breite, flache Bandenenden (so breit wie die Kopfbänder) links hinten aus dem Kopf: erst nach außen und
    oben, am Ende abgeknickt nach unten (Vorlage vorn: obere Lasche bis x −0,72 / z 2,04, dann herab bis z 1,92;
    untere bis x −0,95 / z 1,7, herab bis 1,55)"""
    S = head_S((0, 0, 1), (0, -1, 0))
    K, KN = S(-118, 24)                                                # Knoten hinten an der rechten Seite
    out = [give(sphere("Bandenknoten", tuple(K + KN * 0.035), 1.0, (0.09, 0.09, 0.075), segs=(8, 5)), M["bandage_lo"])]
    paths = [[K, Vector((-0.52, 0.2, 1.97)), Vector((-0.64, 0.23, 2.05)), Vector((-0.74, 0.25, 2.06)), Vector((-0.8, 0.26, 2.0)),
              Vector((-0.81, 0.26, 1.9))],
             [K, Vector((-0.55, 0.21, 1.85)), Vector((-0.71, 0.26, 1.8)), Vector((-0.86, 0.3, 1.75)), Vector((-0.95, 0.31, 1.66)),
              Vector((-0.97, 0.31, 1.55))]]
    for i, pth in enumerate(paths):
        pts = catmull(pth, 2)
        n = len(pts)
        w = [0.085 * (0.8 + 0.2 * min(1.0, j / 2)) for j in range(n)]
        d = [0.03] * n
        o = sweep_path("Bandenende%d" % i, pts, w, d, (0.1, 1, 0.25), round_=0.3, segs=8)
        out.append(give(o, M["bandage_hi" if i == 0 else "bandage"]))
    return out


# ---------------------------------------------------------------- Bandagen auf Rumpf, Armen und Beinen

def wraps(prefix, S, t0, t1, n, part, tones, steps, M, tilt=0.025, overlap=0.86, T=0.018, phase=0.0):
    """Wicklung entlang eines Glieds: n breite, flache Binden von t0 bis t1, leicht schräg (abwechselnd), glatt
    anliegend; dazwischen nur eine schmale Fuge, in der der dunkle Körper sichtbar ist"""
    out = []
    step = (t1 - t0) / n
    for i in range(n):
        c = t0 + step * (i + 0.5); sl = tilt if i % 2 == 0 else -tilt
        o = band("%s%d" % (prefix, i), S, steps, lambda th, c=c, sl=sl: c + sl * math.sin(RAD(th + phase)), step * overlap / 2, T,
                 0.012 + 0.004 * (i % 2), prof=PROF_LIMB, closed=True)
        out.append((give(o, M[tones[i % len(tones)]]), part))
    return out


def body_bands(M, body, arm):
    """breite, ruhige Binden auf dem Grundkörper (Rumpf mit zwei über der Brust gekreuzten, Arme 2 + 2, Beine 3 + 2),
    die etwa vier Fünftel der Fläche bedecken; liefert (Teil, Körperseite) für die Gewichte"""
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    out = []
    T = 0.018
    tor = Axis(bvh, (0, 0.04, 0.0), (0, 0.04, 1.0))
    rb = ring_degs(18)
    out += wraps("Rumpf", tor, 0.58, 1.08, 3, "torso", ("bandage_lo", "bandage", "bandage_hi"), rb, M, tilt=0.03, overlap=0.92)
    for k, sl in ((2, 1), (3, -1)):
        out.append((give(band("Brustkreuz%d" % k, tor, degs(-80, 80, 10), lambda th, sl=sl: 1.05 + sl * 0.1 * RAD(th), 0.06, T,
                              0.035 + 0.005 * k, prof=PROF_LIMB, taper=0.12), M["bandage_hi" if sl > 0 else "bandage"]), "torso"))
    for side, s in (("Left", 1), ("Right", -1)):
        sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        up_ = Axis(bvh, sh + (sh - el).normalized() * 0.1, el, ref=(0, -1, 0), mirror=s < 0)
        fo_ = Axis(bvh, el, wr, ref=(0, 0, 1), mirror=s < 0)
        ra = ring_degs(30)
        out += wraps("Oberarm" + side, up_, 0.09, up_.L + 0.04, 2, "arm" + side, ("bandage", "bandage_hi"), ra, M)
        out += wraps("Unterarm" + side, fo_, 0.0, fo_.L - 0.06, 2, "arm" + side, ("bandage_hi", "bandage"), ra, M, phase=90)
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        top = Vector((hp.x + 0.02 * s, 0.03, 0.7))
        th_ = Axis(bvh, top, kn, ref=(0, -1, 0), mirror=s < 0)
        sn_ = Axis(bvh, kn, an, ref=(0, -1, 0), mirror=s < 0)
        rl = ring_degs(24)
        out += wraps("Schenkel" + side, th_, 0.06, th_.L + 0.03, 2, "leg" + side, ("bandage", "bandage_hi"), rl, M, overlap=0.82)
        out += wraps("Schienbein" + side, sn_, 0.0, sn_.L - 0.09, 2, "leg" + side, ("bandage_hi", "bandage"), rl, M, phase=60)
    return out, bvh


def ring_S(c, ax, r, ref=(0, -1, 0)):
    """Abtaster für einen runden Reif um die Achse ax durch c mit Radius r (t entlang der Achse)"""
    ax = Vector(ax).normalized(); u = Vector(ref) - ax * Vector(ref).dot(ax); u.normalize(); v = ax.cross(u)

    def S(th, t):
        d = math.cos(RAD(th)) * u + math.sin(RAD(th)) * v
        return Vector(c) + ax * t + d * r, d
    return S


def limb_rings(M, bvh, arm):
    """breite Goldreifen an den Handgelenken (starr am Unterarm) und über den Knöcheln (starr am Schienbein)"""
    out = []
    for side, s in (("Left", 1), ("Right", -1)):
        el, wr = BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        d = (wr - el).normalized()
        out.append((give(band("Armreif" + side, ring_S(wr - d * 0.05, d, 0.165), ring_degs(24), 0.0, 0.065, 0.04, 0.0, prof=PROF_RING,
                              closed=True, ring=True), M["gold"]), "mixamorig:%sForeArm" % side))
        kn, an = BP(arm, side + "Leg"), BP(arm, side + "Foot")
        c = kn.lerp(an, (kn.z - 0.27) / (kn.z - an.z))
        out.append((give(band("Fussreif" + side, ring_S(c, (0, 0, 1), 0.215), ring_degs(24), 0.0, 0.055, 0.04, 0.0, prof=PROF_RING,
                              closed=True, ring=True), M["gold"]), "mixamorig:%sLeg" % side))
    return out


# ---------------------------------------------------------------- Hände und Füße

def rbox(name, c, axes, half, p=0.38, segs=(8, 6)):
    """kantig-runder Quader (Superellipsoid): Mitte c, Achsen axes (3 Vektoren), halbe Maße half"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs[0], v_segments=segs[1], radius=1.0)
    for v in bm.verts:
        q = [math.copysign(abs(x) ** p, x) for x in v.co]
        v.co = Vector(c) + sum((Vector(axes[i]) * half[i] * q[i] for i in range(3)), Vector())
    return finish(name, bm, smooth=True)


def hand_parts(M, arm, side):
    """Kralle wie in der Vorlage: flacher, breiter dunkler Handteller (Fäustling), daran drei dicke Finger und ein
    Daumen, gespreizt; jeder Finger etwa ein Drittel der Handbreite dick und fast so lang wie der Teller, ab dem
    Mittelgelenk beige mit großer, kantig-runder Kuppe, vorn wie eine Kralle nach vorn gebogen"""
    s = 1.0 if side == "Left" else -1.0
    w = BP(arm, side + "Hand"); t = BP(arm, side + "Hand", 1.0)
    ax = (t - w).normalized()
    fwd = Vector((0, -1, 0)); out_ = Vector((s, 0, 0)); up = Vector((0, 0, 1))
    c = w + ax * 0.09 + fwd * 0.02                                     # Mitte des Handtellers
    core = [sphere("Teller", tuple(c), 1.0, (0.18, 0.075, 0.165), segs=(16, 10)),
            sphere("Gelenk", tuple(w + ax * 0.01), 1.0, (0.12, 0.11, 0.12), segs=(12, 8))]
    tips = []
    for i, a in enumerate((-55, -12, 30, 110)):                        # Winkel ab waagerecht nach außen; letzter = Daumen
        thumb = i == 3
        d = (out_ * math.cos(RAD(a)) + up * math.sin(RAD(a))).normalized()
        k0 = c + d * (0.17 if not thumb else 0.15)                     # Mittelgelenk
        core += roll("Finger%d" % i, c + d * 0.08, k0, 0.058)
        dd = (d * 0.85 + fwd * 0.55).normalized()                      # Kuppe nach vorn gebogen
        e = fwd.cross(dd).normalized(); f = dd.cross(e).normalized()
        L = 0.085 if not thumb else 0.075
        tips.append(give(rbox("Kuppe%d" % i, k0 + dd * (L * 0.7), (dd, e, f), (L, 0.07, 0.065)), M["bandage_hi"]))
    palm = give(soft_union("Hand" + side, core, voxel=0.012, smooth=3, tris=360), M["koerper"])
    return [palm] + tips


def foot_parts(M, arm, side):
    """breiter, kurzer Blockfuß mit ebener Sohle: beige gewickelte Ferse, vorn die dunkle Zehenpartie als ein Block
    mit zwei flachen Rillen, beiges Band über den Fußrücken (Vorlage: Fuß 0,46 breit, 0,19 hoch)"""
    s = 1.0 if side == "Left" else -1.0
    an = BP(arm, side + "Foot")
    fx = an.x + 0.05 * s
    base = [sphere("Ferse", (fx, 0.06, 0.1), 1.0, (0.21, 0.16, 0.12), segs=(14, 9)),
            sphere("Mitte", (fx, -0.07, 0.1), 1.0, (0.23, 0.17, 0.115), segs=(14, 9)),
            sphere("Knoechel", (an.x, 0.04, 0.2), 1.0, (0.18, 0.17, 0.12), segs=(12, 8))]
    foot = give(soft_union("Fuss" + side, base, voxel=0.014, smooth=3, tris=300, floor=0.0), M["bandage"])
    toes = [sphere("Block", (fx, -0.17, 0.085), 1.0, (0.235, 0.13, 0.09), segs=(14, 9))]
    for i in range(3):
        toes.append(sphere("Zehe%d" % i, (fx + (i - 1) * 0.118, -0.215, 0.083), 1.0, (0.088, 0.115, 0.085), segs=(10, 7)))
    cap = give(soft_union("Zehen" + side, toes, voxel=0.012, smooth=2, tris=260, floor=0.0), M["zehen"])
    fb = BVHTree.FromObject(foot, bpy.context.evaluated_depsgraph_get())
    ax = Axis(fb, (fx, 0.25, 0.06), (fx, -0.4, 0.06), ref=(0, 0, 1), mirror=s < 0)
    over = give(band("Spannband" + side, ax, degs(-100, 100, 14), 0.4, 0.065, 0.024, 0.004, prof=PROF_HEAD, taper=0.12), M["bandage_hi"])
    return [foot, cap, over]


# ---------------------------------------------------------------- Schal, Umhang, Gürtel, Lendenschurz

# Querschnitt des Schals (nach außen ρ, nach oben ζ) von der Innenseite oben über drei breite Falten bis unten innen
def scarf(M, bvh):
    """gewickelter Schal: ein dicker runder Wulst eng um den Hals (der Kopf sitzt darin, links hinten steigt er am Kopf
    hoch), davor ein zweiter, schräg laufender Wulst, darunter ein dünnes Tuch über den Schultern und vorn, etwas zur
    Seite versetzt, ein dreieckiger Zipfel bis zur Brustmitte mit tiefen schrägen Falten und gezackter Unterkante"""
    out = []
    up = (0, 0, 1)

    def loop(name, rx, ry, zf, wf, df, tn, step=15):
        pts, w, d = [], [], []
        for th in ring_degs(step):
            t = RAD(th)
            pts.append(Vector((rx * math.sin(t), -ry * math.cos(t), zf(th))))
            w.append(wf(th)); d.append(df(th))
        o = sweep_path(name, pts, w, d, up, closed=True, round_=1.0, segs=10, cap=False)
        return give(o, M[tn])
    rise = lambda th: math.exp(-((((th - 222) + 180) % 360 - 180) / 38.0) ** 2)     # links hinten (−x) am Kopf hoch
    out.append(loop("Halswulst", 0.36, 0.33, lambda th: 1.3 + 0.015 * math.cos(RAD(th)) + 0.11 * rise(th),
                    lambda th: 0.1 + 0.01 * rise(th), lambda th: 0.088 + 0.035 * rise(th), "schal"))
    out.append(loop("Schalwulst", 0.41, 0.385, lambda th: 1.235 + 0.045 * math.sin(RAD(th)) - 0.045 * math.cos(RAD(th)),
                    lambda th: 0.085, lambda th: 0.07, "schal_lo", step=24))
    # Tuch über den Schultern: liegt auf dem Körper (Strahlen von oben), unten leicht gezackt
    bm = bmesh.new()
    rows, ths = 3, ring_degs(20)
    grid = []
    for th in ths:
        t = RAD(th); c = math.cos(t); sn = math.sin(t)
        col = []
        r_out = 0.43 + 0.07 * abs(sn) + 0.02 * (1 if int(th / 20) % 2 else -1)
        last = 1.3
        for j in range(rows + 1):
            v = j / rows
            r = 0.33 + (r_out - 0.33) * v
            x, y = r * sn, 0.03 - r * c * (0.92 if c > 0 else 0.95)
            hit = bvh.ray_cast(Vector((x, y, 1.6)), Vector((0, 0, -1)), 0.6)
            ok = hit[0] is not None and last - 0.07 < hit[0].z + 0.03 < last + 0.02
            z = min(hit[0].z + 0.03 if ok else last - 0.03, last); last = z
            col.append(bm.verts.new((x, y, z)))
        grid.append(col)
    n = len(ths)
    for i in range(n):
        a, b = grid[i], grid[(i + 1) % n]
        for j in range(rows):
            bm.faces.new([a[j], b[j], b[j + 1], a[j + 1]])
    _outward(bm, (0, 0, 1))
    o = finish("Schultertuch", bm, smooth=True)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = 0.02; md.offset = -1.0; md.use_even_offset = True; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    out.append(give(o, M["schal_lo"]))
    # Zipfel vorn, etwas zur Seite (+x) versetzt
    bm = bmesh.new()
    cols, rws = 8, 6
    grid = []
    for i in range(cols + 1):
        u = -1 + 2 * i / cols
        col = []
        for j in range(rws + 1):
            v = j / rws
            hw = 0.2 * (1 - v) ** 0.85 + 0.02
            x = 0.07 + u * hw + 0.05 * v
            z = 1.24 - 0.27 * v
            if j == rws:
                z += 0.05 * abs(u) + (0.03 if i % 2 else -0.01)               # gezackte Unterkante
            fold = 0.022 * (1 + math.cos(2 * math.pi * 1.5 * (0.75 * u + 1.1 * v)))  # tiefe schräge Falten (nach vorn)
            y = -0.39 + 0.1 * v + 0.9 * (x - 0.08) ** 2 - fold * (0.4 + 0.6 * math.sin(math.pi * min(1.0, v * 1.15)))
            col.append(bm.verts.new((x, y, z)))
        grid.append(col)
    for i in range(cols):
        for j in range(rws):
            bm.faces.new([grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]])
    _outward(bm, (0, -1, 0))
    o = finish("Schalzipfel", bm, smooth=True)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = 0.024; md.offset = -1.0; md.use_even_offset = True; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    out.append(give(o, M["schal"]))
    return out


def cloth_sheet(name, bottom, top_z, yfun, thick, cols=14, rows=4):
    """dünnes Stofftuch von vorn gesehen: Oberkante waagerecht bei top_z, Unterkante als gezackte Linie bottom
    [(x, z)…] (Spitzen liegen auf Spalten), Tiefe y = yfun(x, z); Stärke nach hinten"""
    xs = sorted({round(x, 5) for x, _ in bottom} | {round(bottom[0][0] + (bottom[-1][0] - bottom[0][0]) * k / cols, 5) for k in range(cols + 1)})
    bx = [p[0] for p in bottom]; bz = [p[1] for p in bottom]
    bm = bmesh.new()
    grid = []
    for x in xs:
        zb = float(np.interp(x, bx, bz))
        col = []
        for j in range(rows + 1):
            z = top_z + (zb - top_z) * j / rows
            col.append(bm.verts.new((x, yfun(x, z), z)))
        grid.append(col)
    for i in range(len(xs) - 1):
        for j in range(rows):
            bm.faces.new([grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]])
    _outward(bm, (0, -1, 0))
    o = finish(name, bm, smooth=True)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; md.use_even_offset = True; apply_mod(o, md)
    md = o.modifiers.new("Fase", 'BEVEL'); md.width = thick * 0.45; md.segments = 1; md.limit_method = 'ANGLE'; md.angle_limit = RAD(50); apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def cape(M):
    """Umhang in zwei Bahnen von den Schultern bis etwa Kniehöhe, seitlich hinter den Armen sichtbar (Vorderansicht);
    hinten in der Mitte offen, damit die Rückansicht wie in der Vorlage Schal, Rücken, Gürtel und Rock zeigt"""
    out = []
    for side in (1, -1):
        bm = bmesh.new()
        nc, nr = 7, 5
        grid = []
        for i in range(nc + 1):
            u = i / nc
            col = []
            for j in range(nr + 1):
                v = j / nr
                a0, a1 = 52 + 4 * v, 108 + 20 * v ** 1.2                   # Winkel ab hinten Mitte
                th = RAD(180 - side * (a0 + (a1 - a0) * u))
                notch = 0.07 * max(0.0, math.cos(u * math.pi * 2.0)) ** 0.7
                z_bot = 0.46 + notch + 0.08 * (1 - u)
                z = 1.16 + (z_bot - 1.16) * v
                r = 0.35 + 0.2 * v ** 1.1
                col.append(bm.verts.new((r * math.sin(th), 0.05 - r * math.cos(th), z)))
            grid.append(col)
        for i in range(nc):
            for j in range(nr):
                bm.faces.new([grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]])
        _outward(bm, (0, 1, 0))
        o = finish("Umhang%d" % side, bm, smooth=True)
        md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = 0.022; md.offset = -1.0; md.use_even_offset = True; apply_mod(o, md)
        for p in o.data.polygons:
            p.use_smooth = True
        out.append(give(o, M["schal_lo"]))
    return out


def belt_parts(M, bvh):
    """braunes flaches Gürtelband mit wenigen Löchern, goldene Rautenschnalle mit blauem Stein (starr am Becken)"""
    tor = Axis(bvh, (0, 0.04, 0.0), (0, 0.04, 1.0))
    out = [give(band("Guertel", tor, ring_degs(15), 0.83, 0.064, 0.03, 0.028, prof=PROF_RING, closed=True, ring=True), M["guertel"])]
    P, N = tor(0, 0.825)
    out += setting("Schnalle", P + N * 0.062, Vector((0, -1, 0)), Vector((0, 0, 1)), 0.135, 0.145, 0.078, 0.088, M)
    for x in (-0.25, -0.19, 0.19, 0.25):
        th = math.degrees(math.atan2(x, 0.22))
        P, N = tor(th, 0.83)
        out.append(give(sphere("Loch", tuple(P + N * 0.056), 1.0, (0.018, 0.018, 0.018), segs=(6, 4)), M["loch"]))
    return out


def loin_parts(M, bvh):
    """rostroter Lendenschurz vorn (lang, gezackt) und hinten (breit), seitlich beige Bandagenlappen am Becken"""
    front = [(-0.19, 0.56), (-0.13, 0.41), (-0.075, 0.51), (-0.02, 0.36), (0.035, 0.49), (0.095, 0.39), (0.15, 0.5), (0.19, 0.56)]
    back = [(-0.36, 0.6), (-0.27, 0.45), (-0.19, 0.55), (-0.1, 0.42), (-0.02, 0.53), (0.07, 0.41), (0.16, 0.53), (0.25, 0.44),
            (0.36, 0.6)]
    f = cloth_sheet("Schurz_vorn", front, 0.8, lambda x, z: -0.235 + 0.9 * x * x - 0.06 * (0.8 - z), 0.022, cols=7, rows=2)
    b = cloth_sheet("Schurz_hinten", back, 0.8, lambda x, z: 0.29 - 0.9 * x * x + 0.05 * (0.8 - z), 0.022, cols=7, rows=2)
    out = [give(f, M["schal"]), give(b, M["schal"])]
    tor = Axis(bvh, (0, 0.04, 0.0), (0, 0.04, 1.0))
    for s_ in (1, -1):
        for k, (a0, a1, zc, tn) in enumerate(((22, 100, 0.72, "bandage_hi"), (32, 112, 0.645, "bandage"))):
            th = degs(a0 * s_, a1 * s_, 7)
            out.append(give(band("Hueftlappen%d_%d" % (s_, k), tor, th, zc, 0.05, 0.026, 0.03 + 0.012 * k, prof=PROF_SOFT, taper=0.12,
                                 flare=0.02), M[tn]))
    return out


# ---------------------------------------------------------------- Gewichte

HEAT_BONES = ["Hips", "Spine", "Spine1", "Spine2", "Neck"] + \
    ["%s%s" % (s, b) for s in ("Left", "Right") for b in ("Shoulder", "Arm", "ForeArm", "UpLeg", "Leg")]

PART_BONES = {"torso": {"Hips", "Spine", "Spine1", "Spine2", "Neck", "LeftShoulder", "RightShoulder"}}
for _s in ("Left", "Right"):
    PART_BONES["arm" + _s] = {_s + "Shoulder", _s + "Arm", _s + "ForeArm"}
    PART_BONES["leg" + _s] = {"Hips", _s + "UpLeg", _s + "Leg"}


def heat_weights(body, arm):
    """Grundkörper mit Bone Heat gewichten (nur Hauptknochen; Hand und Fuß sind eigene starre Teile, Handgelenk und
    Knöchel bleiben am Unterarm bzw. Schienbein). Danach wie ein Einzelteil behandeln (bind_tagged am Ende)."""
    keep = {"mixamorig:" + b for b in HEAT_BONES}
    saved = {b.name: b.use_deform for b in arm.data.bones}
    for b in arm.data.bones:
        b.use_deform = b.name in keep
    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    for b in arm.data.bones:
        b.use_deform = saved[b.name]
    mw = body.matrix_world.copy()
    for md in list(body.modifiers):
        body.modifiers.remove(md)
    body.parent = None; body.matrix_world = mw
    print("GEWICHTE", len(body.vertex_groups), "Gruppen,", sum(1 for v in body.data.vertices if not v.groups), "Punkte ohne Gewicht")


class WeightSource:
    """Gewichte des Grundkörpers; Bandagen übernehmen sie von den nächsten Körperpunkten ihrer Körperseite"""
    def __init__(self, body):
        names = {g.index: g.name[len("mixamorig:"):] for g in body.vertex_groups}
        self.w = []
        for v in body.data.vertices:
            self.w.append({names[g.group]: g.weight for g in v.groups if g.weight > 1e-4})
        self.co = [v.co.copy() for v in body.data.vertices]
        self.trees = {}
        for part, bones in PART_BONES.items():
            idx = [i for i, ws in enumerate(self.w) if ws and max(ws, key=ws.get) in bones]
            kd = KDTree(len(idx))
            for j, i in enumerate(idx):
                kd.insert(self.co[i], j)
            kd.balance()
            self.trees[part] = (kd, idx)

    def __call__(self, part):
        kd, idx = self.trees[part]

        def wf(co):
            acc = {}
            tot = 0.0
            for p, j, d in kd.find_n(co, 4):
                k = 1.0 / max(d, 0.004) ** 2
                tot += k
                for b, w in self.w[idx[j]].items():
                    acc[b] = acc.get(b, 0.0) + w * k
            s = sum(acc.values()) or 1.0
            return {"mixamorig:" + b: w / s for b, w in acc.items()}
        return wf


def blend_w(pairs):
    s = sum(w for _, w in pairs) or 1.0
    out = {}
    for b, w in pairs:
        if w > 0:
            out["mixamorig:" + b] = out.get("mixamorig:" + b, 0.0) + w / s
    return out


# ---------------------------------------------------------------- Bewegungen: Arme weg vom Kopf

def keep_arms_clear(arm, margin=0.035):
    """In allen Bildern, in denen Arm oder Hand in den großen Kopf (samt Schal) fahren würden, den Oberarm im Schultergelenk
    so weit nach außen und hinten drehen, bis alles frei ist; Schlüsselbilder werden neu gesetzt (wie pose_hands)."""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    hb = arm.data.bones["mixamorig:Head"]
    head_rest_inv = hb.matrix_local.inverted()
    zones = [(HEAD_C, HEAD_R + Vector((margin, margin, margin)), "h"),
             (HEAD_C + Vector((0, -0.7, -0.1)), Vector((0.56, 0.6, 0.4)), "h"),         # vor dem Gesicht: Augen frei halten
             (Vector((0, 0.0, 1.28)), Vector((0.6, 0.5, 0.21)), "s")]              # Schal (am Brustkorb)
    sp_rest_inv = arm.data.bones["mixamorig:Spine2"].matrix_local.inverted()

    def samples(side):
        pts = []
        a = PB["mixamorig:%sArm" % side]; f = PB["mixamorig:%sForeArm" % side]; h = PB["mixamorig:%sHand" % side]
        for t in (0.55, 1.0):
            pts.append((a.head.lerp(a.tail, t), 0.13))
        for t in (0.5, 1.0):
            pts.append((f.head.lerp(f.tail, t), 0.15))
        hd = (h.tail - h.head).normalized()
        for d in (0.06, 0.18):
            pts.append((h.head + hd * d, 0.17))
        return pts

    def depth(side):
        """wie tief die Arm-Punkte in Kopf/Schal stecken (> 0: Berührung)"""
        Mh = PB["mixamorig:Head"].matrix @ head_rest_inv
        Ms = PB["mixamorig:Spine2"].matrix @ sp_rest_inv
        worst = 0.0
        for p, r in samples(side):
            for C, Rr, k in zones:
                q = (Mh if k == "h" else Ms).inverted() @ p - C
                e = math.sqrt((q.x / (Rr.x + r)) ** 2 + (q.y / (Rr.y + r)) ** 2 + (q.z / (Rr.z + r)) ** 2)
                worst = max(worst, 1.0 - e)
        return worst

    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        fixed = 0
        last = {"Left": 0, "Right": 0}
        for f in range(a0, a1 + 1):
            sc.frame_set(f)
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sArm" % side]
                base = pb.matrix.copy()
                best = pb.rotation_quaternion.copy()
                if depth(side) > 0:
                    sh = base.translation.copy()
                    turn = PB["mixamorig:Spine2"].matrix.to_3x3() @ sp_rest_inv.to_3x3()
                    fwd_axis = (turn @ Vector((0, -1, 0))).normalized()          # vorn des Oberkörpers in diesem Bild
                    up_axis = (turn @ Vector((0, 0, 1))).normalized()
                    # Drehungen: im Schultergelenk nach außen-oben (um vorn) oder nach außen schwenken (um oben),
                    # je in beide Richtungen; die kleinste, die frei macht, gewinnt (zuerst die vom letzten Bild)
                    cands = [(fwd_axis, -s), (up_axis, s), (fwd_axis, s), (up_axis, -s)]
                    cands = cands[last[side]:] + cands[:last[side]]
                    order = [(deg, k) for deg in range(4, 116, 4) for k in range(4)]
                    least = (depth(side), None)
                    for deg, k in order:
                        ax_, sg = cands[k]
                        R = Matrix.Translation(sh) @ Matrix.Rotation(RAD(sg * deg), 4, ax_) @ Matrix.Translation(-sh)
                        pb.matrix = R @ base
                        bpy.context.view_layer.update()
                        dd = depth(side)
                        if dd < least[0]:
                            least = (dd, pb.rotation_quaternion.copy())
                        if dd <= 0:
                            last[side] = (last[side] + k) % 4
                            break
                    best = least[1] if least[1] is not None else best
                    fixed += 1
                if keys[side] and keys[side][-1][1].dot(best) < 0:
                    best.negate()
                keys[side].append((f, best))
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sArm"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sArm" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
        print("ARME FREI", act.name, fixed, "Bild-Seiten korrigiert")
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- Ablauf

@variante("wueste_mumie", "brecher")
def mumie(arm, body):
    remove_body(body)
    widen_legs(arm, BEIN_DX)
    shape_arms(arm, ARM_HEBEN, ELLENBOGEN)
    M = mumie_tones()
    body = body_shape(arm)
    head, mulde, head_bvh = head_shape()
    heat_weights(body, arm)
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        for o in [body, head, mulde]:
            give(o, grey)
        tag(body, lambda co: {}); bind_tagged(body, arm, "mixamorig:Spine1")
        for o in (head, mulde):
            tag(o, lambda co: {"mixamorig:Head": 1.0}); bind_tagged(o, arm, "mixamorig:Head")
        return
    give(body, M["koerper"]); give(head, M["kopf"]); give(mulde, M["mulde"])
    ws = WeightSource(body)
    tag(body, lambda co: {})                                               # Gewichte aus Bone Heat bleiben
    toned, plain = [body], []
    # Kopf (starr)
    hp, hplain = head_parts(M, head_bvh)
    toned += rigid([head, mulde] + hp, "mixamorig:Head")
    plain += rigid(hplain, "mixamorig:Head")
    # Bandagen auf dem Körper (dehnen mit)
    bands, bvh = body_bands(M, body, arm)
    for o, part in bands:
        tag(o, ws(part)); toned.append(o)
    for o, bone in limb_rings(M, bvh, arm):
        toned += rigid([o], bone)
    for side in ("Left", "Right"):
        toned += rigid(hand_parts(M, arm, side), "mixamorig:%sHand" % side)
        toned += rigid(foot_parts(M, arm, side), "mixamorig:%sFoot" % side)
    # Schal: oben mit dem Hals, sonst am Brustkorb
    for o in scarf(M, bvh):
        tag(o, lambda co: blend_w([("Spine2", 1.0), ("Neck", max(0.0, min(1.0, (co.z - 1.3) / 0.12)) * 0.6)]))
        toned.append(o)
    def cape_w(co):
        a = smooth01((co.z - 0.9) / 0.25)                                    # oben ganz am Brustkorb
        b = smooth01((co.z - 0.62) / 0.3)
        return blend_w([("Spine2", a), ("Spine1", b * (1 - a)), ("Spine", 1 - b)])
    for cp in cape(M):
        tag(cp, cape_w)
        toned.append(cp)
    toned += rigid(belt_parts(M, bvh), "mixamorig:Hips")
    for o in loin_parts(M, bvh):
        if o.name.startswith("Schurz"):
            tag(o, lambda co: blend_w([("Hips", 1.0 - 0.6 * smooth01((0.72 - co.z) / 0.3)),
                                       ("LeftUpLeg", 0.3 * smooth01((0.72 - co.z) / 0.3)), ("RightUpLeg", 0.3 * smooth01((0.72 - co.z) / 0.3))]))
            toned.append(o)
        else:
            toned += rigid([o], "mixamorig:Hips")
    keep_arms_clear(arm)
    for o in toned + plain:                                                # doppelte Flächen (Verschmelzen) entfernen
        if o.data.validate():
            print("BEREINIGT", o.name)
    for o in toned + plain:
        o.data.calc_loop_triangles()
        print("TEIL %-22s %5d" % (o.name, len(o.data.loop_triangles)))
    g = join_parts(toned, "Mumie")                                         # wie finish_armor, aber weich schattiert:
    bake_tones(g, light_top=0.06, seed=23, ao_dist=0.14)                   # nur Stein und Rautenplatten bleiben eben
    g = join_final(g, plain, "Mumie")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "mixamorig:Spine1")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)   # glTF: höchstens 4 Knochen je Punkt
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("MUMIE", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)
