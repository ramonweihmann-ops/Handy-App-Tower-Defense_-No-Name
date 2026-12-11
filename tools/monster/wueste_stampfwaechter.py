# Wüstenwelt 34 „Sonnengruft“, starker Gegner „Stampfwächter“ (Gefolge des Sandkolosses; Mockup zur Freigabe, nicht im
# Spiel). Vorlage: Vorlage_Raw/Wueste_Zweite_Welt_Monster_v1/04_stampfwaechter_ansichten_details.png (oben vorn,
# Dreiviertel, Seite, hinten; unten Kopf, Brust/Gürtel, Hand, Fuß), 01_uebersicht.png, 05_spielansicht_vorne_oben.png,
# BLENDER_HINWEISE_CLAUDE.txt (Abschnitt „STAMPFWÄCHTER – BAUTEILE“, Materialstartwerte, Abnahme) und KONZEPT.txt.
#
# Aufruf (aus dem Repo-Hauptordner oder von überall):
#   blender -b -P wueste_stampfwaechter.py -- wueste_stampfwaechter <ziel.glb>
#   PRUEFEN=1 …   zählt zusätzlich die sich schneidenden Flächenpaare in Walk und Attack (dauert einige Minuten)
#   STUFE=form …  nur die großen Volumen in Grau (Silhouette gegen die Vorderansicht prüfen)
# Danach fürs Spiel: blender -b -P tools/modelle_verkleinern.py -- <ziel.glb> <ziel_spiel.glb> 9000
#
# Aufbau (Skelett und Bewegungen Walk, Attack, Run vom Brecher, wie bei der Mumie):
# - Skelett nur verschoben bzw. als Ganzes gedreht, nicht neu aufgebaut: Beine um BEIN_DX nach außen (breiter Stand, breite
#   Füße), Arme um ARM_SENKEN näher an den Körper (die Fäuste hängen wie in der Vorlage neben der Hüfte), Unterarme um
#   ELLENBOGEN leicht nach vorn gebeugt. Die lokalen Drehungen der Clips bleiben, die Bewegungen passen also weiter.
# - Maße aus der Vorderansicht der Vorlage (Figur 360 px hoch, Mitte x 245, Boden y 426) mit px_map auf H = 1,55 (Scheitel).
# - Dunkelbrauner Grundkörper aus Metaballs (Rumpf, Hals, dicke Ober- und Unterarme, kurze dicke Beine), mit Bone Heat
#   gewichtet; der rostrote Hüftstoff unter dem Gürtel ist auf den Körper gemalt und leicht erhaben (eine Lage weniger,
#   die in der Bewegung schneiden könnte).
# - Kopf: kleiner dunkelbrauner Rundkopf, vorn leicht abgeflacht, tief im runden Kragen; zwei große schräge gelbe
#   Leuchtaugen (gerade schräge Oberkante, runde Unterkante) mit orangem Rand, dunkle Brauenkehle darüber. Kein Helm.
# - Rüstung aus Sandstein, starr am Brustkorb: breiter flacher Brustschild (Superellipse, breit gerundete Kante) bis kurz
#   über den Gürtel mit erhabenem Sonnenzeichen (Scheibe, Ring, acht kurze breite Strahlen), große schlichte Rückenplatte
#   im selben Ton, darüber der hohe dicke Kragenring (vorn tief, hinten hoch), in dem der Kopf halb sitzt; zwei braune
#   Riemen von der Rückenplatte über die Flanken bis unter die Arme.
# - Schulterkappen (Runde 2): kantige Platten wie in der Vorlage – flache Oberseite, breite Fase, abgesetzte Randstufe,
#   hohes Randband, Grundriss fast rechteckig (Drehkörper mit Superellipse), nach außen geneigt, eng über der Schulter
#   mit kleinem Spalt zu Kragen und Brustplatte; sie hängen zu CAP_SCHULTER am Schlüsselbein, sonst am Oberarm.
# - Unterarme: zwei breite flache sandbeige Bänder (dünn, gerundete Kanten, leicht schräg, das obere liegt wie eine
#   Schindel auf dem unteren), starr am Unterarm. Fäuste: massive Sandsteinfäuste aus einem Guss (Handrücken, vier
#   runde Finger, Daumen vorn seitlich), Größe FAUST, starr an der Hand.
# - Hüfte: breiter brauner Gürtel (starr am Becken) über den Lappen; kurzer rostroter Lappen vorn und hinten mit stumpfen
#   Saumkerben und Spitze in der Mitte, unten weich mit den Oberschenkeln.
# - Beine: zwei breite flache Schienbeinbänder (starr am Unterschenkel), große breite Füße aus brauner Ferse und
#   Sandsteinkappe, die eine tiefe Mittelkerbe in zwei Zehen teilt (starr am Fuß).
# - Lagenregel: Mit layer_report() werden vor dem Zusammenfügen je Teilepaar die sich schneidenden Flächen gezählt
#   (BVHTree.overlap); gewollte Verbindungen (ANBAU) werden getrennt genannt. PRUEFEN=1 zählt dasselbe in Bildern von Walk
#   und Attack (und Run). Bewegungen (animate): im Angriff stehen Hals, Kopf und Schlüsselbeine still, Rumpfbeugung,
#   Ellenbogen, Handgelenke, Hüfte, Knie und Füße sind gedämpft; in Walk/Run schwingen Arme, Knie, Hüfte, Füße und
#   Handgelenke weniger. Danach dreht keep_clear in jedem Bild den Oberarm im Schultergelenk um die kleinste Drehung
#   weg, wo Schulterkappe, Armwicklung, brauner Arm oder Faust an Brust-/Rückenplatte, Kragen, Riemen, Kopf, Gürtel,
#   Lappen, Beinwickel oder die andere Faust kämen (echte Flächen geprüft, Schlüsselbilder neu); stößt die eigene
#   Unterarmwicklung oder Faust an die eigene Kappe, wird der Unterarm in diesem Bild weniger gebeugt.
# - Farben je Ecke (tone()/bake_tones() aus kantig.py, Kampflicht), Töne aus dem Vorlagenblatt abgenommen; Augen leuchten
#   über ein eigenes Material „Stampf_Augen“.
import os, sys
sys.dont_write_bytecode = True                  # keine .pyc-Dateien im Repo hinterlassen
REPO = "/home/user/Handy-App-Tower-Defense_-No-Name"
sys.path.insert(0, os.path.join(REPO, "tools/monster"))
from kantig import *
from kantig import _outward
from tempelplanet import rigid
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils import Quaternion
import wuestenbosse_mumie as MU                  # Skelett-Helfer (rotate_chain, widen_legs, damp_bones) der Mumie

STUFE = os.environ.get("STUFE", "voll")
PRUEFEN = os.environ.get("PRUEFEN", "")
H = 1.55                  # Scheitelhöhe
BEIN_DX = 0.10            # Beine im Skelett nach außen
WICKEL_DICK = 0.025      # Wandstärke der flachen Bänder
FAUST = 0.185            # halbe Faustbreite über die Knöchel (Runde 2: kleiner, Unterarm mit Wickeln + ein Drittel)
ARM_SENKEN = 3.0          # Arme im Skelett näher an den Körper (Grad)
ELLENBOGEN = 10.0         # Unterarme nach vorn gebeugt (Grad)
VORN = px_map(245, 426, H / 360.0)              # Vorderansicht der Vorlage (Bildpunkte -> Modell)

HEAD_C = Vector((0.0, -0.035, 1.35))           # Kopfmitte
HEAD_R = Vector((0.205, 0.19, 0.20))
COLLAR_C = Vector((0.0, -0.02, 1.27))          # Runde 3: Halsrand des Panzers – niedriger, breiter, liegt auf den Platten
COLLAR_R = (0.272, 0.285)                      # Ringradius (x, y)
COLLAR_T = 0.068                               # Wulst: halbe Stärke quer
COLLAR_H = 0.06                                # Wulst: halbe Höhe
COLLAR_TILT = 10.0


def sgnpow(v, p):
    return math.copysign(abs(v) ** p, v)


def BP(arm, name, t=0.0):
    b = arm.data.bones["mixamorig:" + name]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Farben (wie im Kampf; Töne von Mumie und Sandkoloss)

def stampf_tones():
    return {
        # Runde 2: Töne aus dem Vorlagenblatt (vorn, beleuchtete Stellen) und im Kampflicht gegen die Renderings geglichen
        "koerper": tone("Koerper", (0.36, 0.20, 0.18), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.19, 0.10, 0.09)),
        "kopf": tone("Kopf", (0.44, 0.28, 0.26), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.23, 0.13, 0.12)),
        "sand": tone("Sandstein", (0.97, 0.56, 0.19), kind="haut", var=0.035, edge=0.12, ao=0.25, shade=(0.74, 0.40, 0.14)),
        "sand_hell": tone("Sandstein_hell", (0.99, 0.62, 0.24), kind="haut", var=0.03, edge=0.12, ao=0.22, shade=(0.78, 0.44, 0.16)),
        "binde": tone("Bandage", (0.88, 0.71, 0.50), kind="haut", var=0.03, edge=0.1, ao=0.3, shade=(0.64, 0.47, 0.31)),
        "binde_hell": tone("Bandage_hell", (0.92, 0.76, 0.55), kind="haut", var=0.03, edge=0.1, ao=0.3, shade=(0.67, 0.5, 0.33)),
        "rost": tone("Rost", (0.70, 0.25, 0.16), kind="stein", var=0.04, edge=0.1, ao=0.4, shade=(0.40, 0.12, 0.08)),
        "leder": tone("Guertel", (0.38, 0.20, 0.11), kind="haut", var=0.03, edge=0.14, ao=0.3, shade=(0.22, 0.11, 0.06)),
        "brauen": tone("Brauen", (0.26, 0.16, 0.15), kind="haut", var=0.02, edge=0.04, ao=0.3, shade=(0.14, 0.08, 0.08)),
    }


# ---------------------------------------------------------------- Skelett

def shape_skeleton(arm):
    """Beine nach außen, Arme näher an den Körper, Unterarme leicht gebeugt (Ruheskelett, Clips passen weiter)"""
    MU.widen_legs(arm, BEIN_DX)
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        sh = BP(arm, side + "Arm")
        MU.rotate_chain(arm, "mixamorig:%sArm" % side, sh, (0, 1, 0), s * ARM_SENKEN)
        sh, el = BP(arm, side + "Arm"), BP(arm, side + "ForeArm")
        h = (el - sh).normalized().cross(Vector((0, -1, 0))).normalized()
        MU.rotate_chain(arm, "mixamorig:%sForeArm" % side, el, h, ELLENBOGEN)
    for n in ("LeftArm", "LeftForeArm", "LeftHand", "LeftUpLeg", "LeftLeg", "LeftFoot"):
        print("KNOCHEN %-12s %s -> %s" % (n, tuple(round(x, 3) for x in BP(arm, n)), tuple(round(x, 3) for x in BP(arm, n, 1.0))))


# ---------------------------------------------------------------- Grundformen

def catmull2(pts, n=6):
    """geschlossene weiche Kurve (Catmull-Rom) durch 2D-Punkte"""
    P = [Vector(p) for p in pts]
    out = []
    m = len(P)
    for i in range(m):
        p0, p1, p2, p3 = P[i - 1], P[i], P[(i + 1) % m], P[(i + 2) % m]
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    return out


def bevel_obj(o, width, segs=3, angle=40.0):
    md = o.modifiers.new("Fase", 'BEVEL'); md.width = width; md.segments = segs
    md.limit_method = 'ANGLE'; md.angle_limit = RAD(angle); md.miter_outer = 'MITER_ARC'; md.harden_normals = False
    apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def lathe(name, prof, segs, M4, sx=1.0, sy=1.0, sup=2.0):
    """Drehkörper: prof = geschlossener Querschnitt [(r, h)], r = 0 an den Enden wird zum Pol; der Grundriss ist eine
    Superellipse (sup = 2 Ellipse, größer = eckiger) mit den Halbachsen sx, sy (r = 1 liegt auf ihr). M4: lokaler Raum."""
    bm = bmesh.new()
    n = len(prof)
    ring = prof[0][0] > 0 and prof[-1][0] > 0
    poles = {}
    V = []
    for i in range(segs):
        a = 2 * math.pi * i / segs
        dx, dy = sx * sgnpow(math.cos(a), 2.0 / sup), sy * sgnpow(math.sin(a), 2.0 / sup)
        row = []
        for j, (r, h) in enumerate(prof):
            if r <= 0:
                if j not in poles:
                    poles[j] = bm.verts.new(M4 @ Vector((0, 0, h)))
                row.append(poles[j])
            else:
                row.append(bm.verts.new(M4 @ Vector((dx * r, dy * r, h))))
        V.append(row)
    for i in range(segs):
        a, b = V[i], V[(i + 1) % segs]
        for j in (range(n) if ring else range(n - 1)):
            k = (j + 1) % n
            q = []
            for v in (a[j], b[j], b[k], a[k]):
                if v not in q:
                    q.append(v)
            if len(q) >= 3:
                bm.faces.new(q)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(name, bm)


class Ell:
    """Ellipsoid (Mitte c, Halbachsen s); side = -1: Fläche vorn (−y), +1: hinten. Punkt und Richtung zu (x, z)."""
    def __init__(self, c, s, side=-1):
        self.c, self.s, self.side = Vector(c), Vector(s), side

    def at(self, x, z):
        u, w = (x - self.c.x) / self.s.x, (z - self.c.z) / self.s.z
        q = max(1.0 - u * u - w * w, 0.004)
        y = self.c.y + self.side * self.s.y * math.sqrt(q)
        P = Vector((x, y, z))
        d = P - self.c
        N = Vector((d.x / self.s.x ** 2, d.y / self.s.y ** 2, d.z / self.s.z ** 2)).normalized()
        return P, N


def dome_plate(name, outline, c2, surf, thick, rings=7, n=5, bevel=0.022, bsegs=3):
    """gewölbte Platte: Umriss (x, z) in der Ansicht, auf die Fläche surf gelegt, Stärke thick nach innen, alle Kanten
    breit gerundet"""
    rim = catmull2(outline, n)
    c2 = Vector(c2)
    bm = bmesh.new()
    P0, N0 = surf.at(c2.x, c2.y)
    cf, cb = bm.verts.new(P0), bm.verts.new(P0 - N0 * thick)
    F, Bk = [], []
    for k in range(1, rings + 1):
        s = (k / rings) ** 0.85
        rf, rb = [], []
        for q in rim:
            p = c2 + (q - c2) * s
            P, N = surf.at(p.x, p.y)
            rf.append(bm.verts.new(P)); rb.append(bm.verts.new(P - N * thick))
        F.append(rf); Bk.append(rb)
    m = len(rim)
    for i in range(m):
        j = (i + 1) % m
        bm.faces.new([cf, F[0][i], F[0][j]]); bm.faces.new([cb, Bk[0][j], Bk[0][i]])
        for k in range(rings - 1):
            bm.faces.new([F[k][i], F[k + 1][i], F[k + 1][j], F[k][j]])
            bm.faces.new([Bk[k][j], Bk[k + 1][j], Bk[k + 1][i], Bk[k][i]])
        bm.faces.new([F[-1][j], F[-1][i], Bk[-1][i], Bk[-1][j]])
    bm.normal_update()
    o = finish(name, bm)
    _fix_out(o, P0 - N0 * thick * 0.5)
    return bevel_obj(o, bevel, bsegs, angle=35.0)


def _fix_out(o, inside):
    """Flächen nach außen (geschlossene Teile)"""
    me = o.data
    s = sum((p.center - inside).dot(p.normal) * p.area for p in me.polygons)
    if s < 0:
        me.flip_normals(); me.update()


def prism_on(name, loops, surf, h, sink, bevel=0.007, bsegs=2):
    """erhabenes Relief auf einer Fläche: loops = [Umriss] (voll) oder [außen, innen] (Ring) als (x, z)-Punkte,
    h über der Fläche, sink in die Fläche hinein (verankert)"""
    bm = bmesh.new()
    T, Bt = [], []
    for L in loops:
        t_, b_ = [], []
        for x, z in L:
            P, N = surf.at(x, z)
            t_.append(bm.verts.new(P + N * h)); b_.append(bm.verts.new(P - N * sink))
        T.append(t_); Bt.append(b_)
    m = len(loops[0])
    if len(loops) == 1:
        bm.faces.new(T[0]); bm.faces.new(list(reversed(Bt[0])))
    else:
        for i in range(m):
            j = (i + 1) % m
            bm.faces.new([T[0][i], T[0][j], T[1][j], T[1][i]])
            bm.faces.new([Bt[0][j], Bt[0][i], Bt[1][i], Bt[1][j]])
            bm.faces.new([T[1][j], T[1][i], Bt[1][i], Bt[1][j]])
    for i in range(m):
        j = (i + 1) % m
        bm.faces.new([T[0][j], T[0][i], Bt[0][i], Bt[0][j]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm)
    md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel; md.segments = bsegs; md.limit_method = 'ANGLE'
    md.angle_limit = RAD(40); md.miter_outer = 'MITER_ARC'
    apply_mod(o, md)
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
    bm.to_mesh(o.data); bm.free()
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def circle2(c, r, n=24, a0=0.0):
    return [(c[0] + r * math.cos(a0 + 2 * math.pi * k / n), c[1] + r * math.sin(a0 + 2 * math.pi * k / n)) for k in range(n)]


def stadium2(p0, p1, r, n=6):
    """länglicher Strahl mit runden Enden von p0 nach p1 (2D)"""
    p0, p1 = Vector(p0), Vector(p1)
    d = (p1 - p0).normalized(); nv = Vector((-d.y, d.x))
    out = []
    for c, a0 in ((p1, -math.pi / 2), (p0, math.pi / 2)):
        for k in range(n + 1):
            a = a0 + math.pi * k / n
            v = c + (d * math.cos(a) + nv * math.sin(a)) * r
            out.append((v.x, v.y))
    return out


class Stack:
    """bereits liegende Teile: top(c, d, reach) = Abstand der äußersten Fläche von c in Richtung d"""
    def __init__(self, objs):
        self.objs = list(objs); self._t = None

    def add(self, o):
        self.objs.append(o); self._t = None

    def tree(self):
        if self._t is None:
            vs, fs = [], []
            for o in self.objs:
                mw = o.matrix_world; b = len(vs)
                vs += [mw @ v.co for v in o.data.vertices]
                fs += [[b + i for i in p.vertices] for p in o.data.polygons]
            self._t = BVHTree.FromPolygons(vs, fs)
        return self._t

    def top(self, c, d, reach):
        hit = self.tree().ray_cast(c + d * reach, -d, reach)
        return reach - hit[3] if hit[0] is not None else 0.0


def band(name, c, ax, ref, hh, stack, thick, gap=0.006, segs=32, reach=0.4, a0=None, a1=None, ends=0.18, hh_fn=None,
         sample=5, smooth=2):
    """flaches geschlossenes Band (Binde, Gürtel, Riemen) um die Achse ax durch c, halbe Breite hh entlang der Achse:
    innen auf jeder Höhe und in jeder Richtung knapp (gap) über der äußersten Lage darunter (stack), außen glatt,
    Wandstärke thick, Querschnitt gerundetes Rechteck. a0/a1 (Grad, um die Achse, 0 = ref): offenes Stück mit runden Enden."""
    ax = Vector(ax).normalized(); u = Vector(ref) - ax * Vector(ref).dot(ax); u.normalize(); v = ax.cross(u)
    c = Vector(c)
    closed = a0 is None
    if closed:
        angs = [2 * math.pi * i / segs for i in range(segs)]
    else:
        angs = [RAD(a0 + (a1 - a0) * i / (segs - 1)) for i in range(segs)]
    dirs = [math.cos(a) * u + math.sin(a) * v for a in angs]
    ts = [-1.0 + 2.0 * k / (sample - 1) for k in range(sample)]
    R = []
    for i, d in enumerate(dirs):
        row = []
        for t in ts:
            r = 0.0
            for da in (-0.06, 0.0, 0.06):
                dd = (math.cos(angs[i] + da) * u + math.sin(angs[i] + da) * v)
                for dt in (-0.12, 0.0, 0.12):
                    r = max(r, stack.top(c + ax * ((t + dt) * hh), dd, reach))
            row.append(r)
        R.append(row)
    flat = [r for row in R for r in row if r > 0]
    rmin = min(flat) if flat else 0.1
    R = [[r if r > 0 else rmin for r in row] for row in R]
    nR, nT = len(R), len(ts)
    R = [[max(R[i][k], R[i - 1][k] if (closed or i > 0) else 0, R[(i + 1) % nR][k] if (closed or i < nR - 1) else 0)
          for k in range(nT)] for i in range(nR)]                         # erst weiten: Sehnen schneiden keine Kante
    R = [[max(R[i][max(k - 1, 0):k + 2]) for k in range(nT)] for i in range(nR)]
    for _ in range(smooth):                                               # Nachbarn: nie enger als die Lage darunter
        R2 = []
        for i in range(len(R)):
            nb = [R[i]] + ([R[i - 1], R[(i + 1) % len(R)]] if closed else [R[max(i - 1, 0)], R[min(i + 1, len(R) - 1)]])
            R2.append([max(0.5 * R[i][k] + 0.25 * (nb[1][k] + nb[2][k]), R[i][k]) for k in range(len(ts))])
        R = R2
    k_in = 1.0 / math.cos(math.pi / segs) if closed else 1.0
    prof = []
    for j in range(10):
        w = 2 * math.pi * (j + 0.5) / 10
        cw, sw = math.cos(w), math.sin(w)
        prof.append((sgnpow(cw, 0.35), 0.5 + 0.5 * sgnpow(sw, 0.35)))
    bm = bmesh.new()
    rows = []
    for i, d in enumerate(dirs):
        f_end = 1.0
        if not closed:
            e = min(i, len(dirs) - 1 - i) / max((len(dirs) - 1) * ends, 1e-6)
            f_end = math.sqrt(max(min(e, 1.0), 0.0)) * 0.75 + 0.25 if e < 1 else 1.0
        hhi = (hh_fn(angs[i]) if hh_fn else hh) * f_end
        rin_max = max(R[i]) + gap
        row = []
        for t, f in prof:
            tt = t * hhi / hh
            x = min(max((tt + 1.0) / 2.0 * (len(ts) - 1), 0.0), len(ts) - 1.0)
            k = min(int(x), len(ts) - 2)
            rin = R[i][k] + (R[i][k + 1] - R[i][k]) * (x - k) + gap
            rout = rin_max + thick * (1.0 if closed or f_end >= 1 else (0.55 + 0.45 * f_end))
            row.append(bm.verts.new(c + ax * (t * hhi) + d * (rin * k_in + (rout * k_in - rin * k_in) * f)))
        rows.append(row)
    n = len(rows)
    for i in range(n if closed else n - 1):
        r0, r1 = rows[i], rows[(i + 1) % n]
        for j in range(len(prof)):
            bm.faces.new([r0[j], r0[(j + 1) % len(prof)], r1[(j + 1) % len(prof)], r1[j]])
    if not closed:
        bm.faces.new(rows[0]); bm.faces.new(list(reversed(rows[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm)
    _fix_out(o, c)
    return o


# ---------------------------------------------------------------- Grundkörper

def body_shape(arm):
    """dunkler Grundkörper aus Metaballs: Rumpf (unter der Rüstung schmal), Hals, dicke Arme, kurze dicke Beine"""
    R = mb_family("Rumpf")
    mb_ell(R, (0, 0.03, 0.62), (0.27, 0.19, 0.13))              # Becken (unter Gürtel und Hüftstoff)
    mb_ell(R, (0, 0.03, 0.76), (0.25, 0.175, 0.12))             # Taille
    mb_ell(R, (0, 0.04, 0.97), (0.33, 0.22, 0.2))               # Brustkorb (vorn unter der Platte, Flanken sichtbar)
    mb_ell(R, (0, 0.035, 1.11), (0.34, 0.165, 0.1))             # Schulterpartie (schmal: unter Kappen und Rückenplatte)
    mb_caps(R, (0, 0.04, 1.1), (0, 0.0, 1.27), 0.1)             # Hals (endet im Kopf)
    parts = [R]
    for side, s in (("Left", 1), ("Right", -1)):
        A_ = mb_family("Arm" + side)
        sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        mb_caps(A_, sh + (el - sh).normalized() * 0.03, el, 0.105)              # Oberarm dick
        mb_caps(A_, el, wr - (wr - el).normalized() * 0.03, 0.11)               # Unterarm dick
        mb_ell(A_, tuple(sh.lerp(el, 0.6)), (0.112, 0.112, 0.12))               # Oberarmmuskel
        parts.append(A_)
        L_ = mb_family("Bein" + side)
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        mb_caps(L_, Vector((hp.x - s * 0.03, hp.y, 0.5)), kn, 0.15)            # Oberschenkel (oben im Becken)
        mb_caps(L_, kn, an + Vector((0, 0, 0.03)), 0.135)                       # Unterschenkel (Runde 2 kräftiger)
        mb_ell(L_, tuple(kn.lerp(an, 0.3) + Vector((0, 0.02, 0))), (0.15, 0.15, 0.12))   # Wade
        parts.append(L_)
    meshes = [mb_to_mesh(o) for o in parts]
    body = join_parts(meshes, "Koerper")
    remesh(body, 0.014)
    md = body.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 4; apply_mod(body, md)
    MU.decimate_to(body, 2600)
    return body


HEAT_BONES = ["Hips", "Spine", "Spine1", "Spine2", "Neck"] + \
    ["%s%s" % (s, b) for s in ("Left", "Right") for b in ("Shoulder", "Arm", "ForeArm", "UpLeg", "Leg")]


def heat_weights(body, arm):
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


def clean_weights(body):
    """Rumpf unter der Rüstung geht mit dem Brustkorb (keine Arm- und Schulteranteile innerhalb der Flanken), unter dem
    Gürtel ohne Oberschenkel bis knapp über das Hüftgelenk"""
    gi = {g.index: g.name for g in body.vertex_groups}
    vg = {g.name: g for g in body.vertex_groups}
    n = 0
    for v in body.data.vertices:
        w = {gi[g.group]: g.weight for g in v.groups}
        co = v.co
        arm_k = smooth01((abs(co.x) - 0.3) / 0.1) if co.z < 1.2 else smooth01((abs(co.x) - 0.24) / 0.12)
        leg_k = smooth01((0.62 - co.z) / 0.1)
        new = {}
        for b, x in w.items():
            if any(t in b for t in ("Shoulder", "Arm", "Hand")):
                if "Shoulder" in b:
                    new["mixamorig:Spine2"] = new.get("mixamorig:Spine2", 0.0) + x * (1 - arm_k)
                else:
                    new["mixamorig:Spine2"] = new.get("mixamorig:Spine2", 0.0) + x * (1 - arm_k)
                x *= arm_k
            elif "UpLeg" in b:
                new["mixamorig:Hips"] = new.get("mixamorig:Hips", 0.0) + x * (1 - leg_k)
                x *= leg_k
            new[b] = new.get(b, 0.0) + x
        tot = sum(new.values())
        if tot < 1e-6 or all(abs(new.get(b, 0) - w.get(b, 0)) < 1e-4 for b in set(new) | set(w)):
            continue
        n += 1
        for b, x in new.items():
            if b not in vg:
                vg[b] = body.vertex_groups.new(name=b)
            if x / tot > 1e-4:
                vg[b].add([v.index], x / tot, 'REPLACE')
            else:
                vg[b].remove([v.index])
    print("GEWICHTE bereinigt an %d Punkten" % n)


def brief_edge(x):
    """Unterkante des rostroten Hüftstoffs (vorn und hinten gleich): seitlich höher, zur Mitte tiefer"""
    return 0.47 + 0.11 * smooth01((abs(x) - 0.1) / 0.24)


def paint_brief(body, M):
    """Hüftstoff: Flächen unter dem Gürtel bis zur Beinöffnung rostrot und 6 mm erhaben (Stoffkante sichtbar)"""
    me = body.data
    if len(me.materials) < 2:
        me.materials.append(M["rost"])
    sel = set()
    for p in me.polygons:
        c = p.center
        if brief_edge(c.x) < c.z < 0.74 and abs(c.x) < 0.45:             # nur Hüfte und Beine, nie die Arme
            p.material_index = 1; sel.update(p.vertices)
    bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
    edge = set()
    for e in bm.edges:                                                   # Rand des Hüftstoffs auf die Linie legen
        fs = [f.material_index for f in e.link_faces]
        if len(set(fs)) == 2:
            edge.update(v.index for v in e.verts)
    for i in edge:
        v = me.vertices[i]
        if v.co.z < 0.7 and abs(v.co.x) < 0.47:
            v.co.z = brief_edge(v.co.x)
    bm.free()
    for i in sel:
        v = me.vertices[i]
        k = smooth01((v.co.z - brief_edge(v.co.x)) / 0.02)
        v.co += v.normal * 0.006 * k
    me.update()
    print("HUEFTSTOFF", len(sel), "Punkte")


def body_piece(body, keep, name="Stueck"):
    """Kopie des Körpers mit den Flächen, für die keep(Gewichte, Mitte) gilt (Unterlage für Bänder: nur das eigene Glied)"""
    gi = {g.index: g.name[len("mixamorig:"):] for g in body.vertex_groups}
    c = body.copy(); c.data = body.data.copy(); c.name = name; link(c)
    W = [{gi[g.group]: g.weight for g in v.groups} for v in c.data.vertices]
    bm = bmesh.new(); bm.from_mesh(c.data)
    drop = []
    for f in bm.faces:
        w = {}
        for v in f.verts:
            for b, x in W[v.index].items():
                w[b] = w.get(b, 0.0) + x / len(f.verts)
        if not keep(w, f.calc_center_median()):
            drop.append(f)
    bmesh.ops.delete(bm, geom=drop, context='FACES')
    bm.to_mesh(c.data); bm.free()
    return c


def wsum(w, keys):
    return sum(x for b, x in w.items() if any(k in b for k in keys))


# ---------------------------------------------------------------- Kopf

def head_parts(M):
    """Rundkopf (vorn leicht abgeflacht, unten im Kragen schmaler), Augen mit Rand, Brauenkehle"""
    o = sphere("Kopf", tuple(HEAD_C), 1.0, tuple(HEAD_R), segs=(32, 20))
    for v in o.data.vertices:
        q = v.co - HEAD_C
        if q.y < 0:                                                        # Gesicht vorn flacher
            q.y *= 1.0 - 0.16 * (min(1.0, -q.y / HEAD_R.y)) ** 2
        if q.z < 0:                                                        # unten (im Kragen) schmaler
            k = 1.0 - 0.12 * smooth01(-q.z / HEAD_R.z)
            q.x *= k; q.y *= k
        v.co = HEAD_C + q
    # Brauenkehle: über jedem Auge eine weiche Vertiefung, innen tiefer (böser Blick)
    for v in o.data.vertices:
        q = v.co - HEAD_C
        if q.y > -0.05:
            continue
        for s in (1, -1):
            xb = q.x * s
            zl = 0.045 + 0.32 * (xb - 0.02)                                # Linie über der Augenoberkante
            d = abs(q.z - zl)
            if 0.0 < xb < 0.17 and d < 0.03:
                v.co.y += 0.012 * (1 - d / 0.03) * smooth01((0.17 - xb) / 0.05)
    o.data.update()
    give(o, M["kopf"])
    bvh = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())
    eye_m = look("Stampf_Augen", (1.0, 0.86, 0.22), rough=0.4, emit=(1.0, 0.8, 0.12), strength=2.4)
    rim_m = look("Stampf_Augenrand", (1.0, 0.5, 0.08), rough=0.5, emit=(1.0, 0.42, 0.04), strength=1.0)
    plain = []
    for s in (1, -1):
        def outline(g):
            pts = []
            # Oberkante gerade schräg (innen tief), Unterkante rund
            xi, zi = 0.03 - g * 0.6, 1.350 - g * 0.3                       # innen
            xo, zo = 0.138 + g, 1.383 + g * 0.6                             # außen
            for k in range(9):
                t = k / 8
                pts.append((xi + (xo - xi) * t, zi + (zo - zi) * t + g))
            for k in range(1, 12):
                t = k / 12
                a = math.pi * t
                x = xo + (xi - xo) * t
                z = (zo + (zi - zo) * t) - (0.048 + g) * math.sin(a) ** 0.8 - 0.01 * math.sin(a * 2)
                pts.append((x, z))
            return [(s * x, z) for x, z in pts]
        for nm, g, lift, m in (("Augenrand", 0.007, 0.004, rim_m), ("Auge", 0.0, 0.007, eye_m)):
            L = outline(g)
            bm = bmesh.new()
            top, bot = [], []
            cx = sum(p[0] for p in L) / len(L); cz = sum(p[1] for p in L) / len(L)
            for x, z in L + [(cx, cz)]:
                hit = bvh.ray_cast(Vector((x, HEAD_C.y - 1.0, z)), Vector((0, 1, 0)), 2.0)
                P = hit[0] if hit[0] is not None else Vector((x, HEAD_C.y - HEAD_R.y, z))
                Nn = (P - HEAD_C).normalized()
                top.append(bm.verts.new(P - Vector((0, lift, 0)))); bot.append(bm.verts.new(P + Nn * 0.012))
            ct, cb = top[-1], bot[-1]; top, bot = top[:-1], bot[:-1]
            k = len(top)
            for i in range(k):
                j = (i + 1) % k
                bm.faces.new([ct, top[i], top[j]]); bm.faces.new([cb, bot[j], bot[i]])
                bm.faces.new([top[j], top[i], bot[i], bot[j]])
            e = finish("%s%d" % (nm, s), bm)
            _fix_out(e, HEAD_C + Vector((s * 0.08, -0.12, 0.02)))
            plain.append(give(e, m))
    return o, plain


# ---------------------------------------------------------------- Rüstung: Kragen, Brust- und Rückenplatte, Riemen

def collar_matrix():
    return Matrix.Translation(COLLAR_C) @ Matrix.Rotation(RAD(COLLAR_TILT), 4, 'X')


def collar(M):
    """hoher dicker Kragenring (Wulst, höher als breit), vorn unten, hinten höher; der Kopf sitzt halb darin"""
    t = COLLAR_T
    prof = []
    for k in range(14):
        a = 2 * math.pi * k / 14
        prof.append((1.0 + (t / COLLAR_R[0]) * math.cos(a), COLLAR_H * math.sin(a)))
    o = lathe("Kragen", prof, 40, collar_matrix(), sx=COLLAR_R[0], sy=COLLAR_R[1])
    return give(o, M["sand"])


def seat_collar(col, plates, step=0.004, rounds=40, segs=40):
    """Runde 3: Kragen auf die Platten setzen – je Spalte des Rings so weit anheben, bis kein Dreieck mehr eine
    Platte schneidet (Nachbarn ziehen weich mit); die Plattenoberkanten verschwinden so unter dem Wulst"""
    Mi = collar_matrix().inverted()
    me = col.data
    col_of = []
    for v in me.vertices:
        q = Mi @ v.co
        col_of.append(int(round((math.atan2(q.y, q.x) % (2 * math.pi)) / (2 * math.pi) * segs)) % segs)
    verts, polys = [], []
    for o in plates:
        b = len(verts)
        verts += [o.matrix_world @ v.co for v in o.data.vertices]
        polys += [[b + i for i in p.vertices] for p in o.data.polygons]
    ptree = BVHTree.FromPolygons(verts, polys)
    base = [v.co.copy() for v in me.vertices]
    lift = [0.0] * segs
    for it in range(rounds):
        tc = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
        hits = {col_of[i] for fa, fb in tc.overlap(ptree) for i in me.polygons[fa].vertices}
        if not hits:
            break
        for c in hits:
            lift[c] += step
        for _ in range(4):
            lift = [max(lift[c], 0.7 * max(lift[(c - 1) % segs], lift[(c + 1) % segs])) for c in range(segs)]
        for v, b0, c in zip(me.vertices, base, col_of):
            v.co = b0 + Vector((0, 0, lift[c]))
        me.update()
    print("KRAGEN angehoben: max %.3f, Runden %d" % (max(lift), it))


class Bent(Ell):
    """Ellipsoid, oben (über z0) zusätzlich nach hinten gezogen: die Platte läuft unter den Kragen"""
    def __init__(self, c, s, side, z0, k, p=2.0):
        Ell.__init__(self, c, s, side); self.z0, self.k, self.p = z0, k, p

    def y(self, x, z):
        u, w = abs(x - self.c.x) / self.s.x, abs(z - self.c.z) / self.s.z
        q = max(1.0 - u ** self.p - w ** self.p, 0.004)                  # p > 2: vorn flacher, Kanten voller
        return self.c.y + self.side * self.s.y * q ** (1.0 / self.p) - self.side * self.k * max(0.0, z - self.z0) ** 2

    def at(self, x, z):
        e = 0.002
        P = Vector((x, self.y(x, z), z))
        dx = Vector((2 * e, self.y(x + e, z) - self.y(x - e, z), 0))
        dz = Vector((0, self.y(x, z + e) - self.y(x, z - e), 2 * e))
        N = dx.cross(dz).normalized() if self.side < 0 else dz.cross(dx).normalized()
        return P, N


CHEST = Bent((0, 0.06, 0.99), (0.45, 0.46, 0.42), -1, 1.06, 2.6, p=2.8)   # flacher Schild
BACK = Ell((0, 0.0, 0.99), (0.44, 0.35, 0.42), 1)
# Umriss der Brustplatte (rechte Hälfte als x > 0, gespiegelt), aus der Vorderansicht: oben unter dem Kragen,
# Schulterecken unter den Kappen frei, Flanken bis 0,405, unten abgeschrägte Ecken über dem Gürtel
CHEST_OUT = [(0.0, 1.16), (0.12, 1.17), (0.22, 1.21), (0.3, 1.26), (0.36, 1.26), (0.39, 1.2), (0.405, 1.12), (0.41, 1.05), (0.39, 0.95),
             (0.345, 0.855), (0.26, 0.778), (0.0, 0.765)]   # Trapez: oben schulterbreit, zum Gürtel schmaler
BACK_OUT = [(0.0, 1.27), (0.14, 1.275), (0.25, 1.265), (0.32, 1.255), (0.37, 1.2), (0.39, 1.1), (0.385, 1.0), (0.36, 0.88), (0.25, 0.79), (0.0, 0.785)]


def mirror_outline(half):
    right = list(half)
    left = [(-x, z) for x, z in reversed(half) if x > 1e-6]
    pts = right + left
    return pts


def armor(M):
    parts = []
    out = mirror_outline(CHEST_OUT)
    parts.append(give(dome_plate("Brustplatte", out, (0.0, 1.0), CHEST, 0.05, rings=8, n=4, bevel=0.024), M["sand"]))
    back = [(x, z) for x, z in reversed(mirror_outline(BACK_OUT))]
    parts.append(give(dome_plate("Rueckenplatte", back, (0.0, 1.0), BACK, 0.045, rings=7, n=4, bevel=0.022), M["sand"]))
    # Sonnenzeichen: Scheibe, Ring, acht kurze breite Strahlen (flach erhaben)
    sc = (0.0, 0.99)
    parts.append(give(prism_on("Sonne_Scheibe", [circle2(sc, 0.058, 28)], CHEST, 0.02, 0.012, bevel=0.009, bsegs=3), M["sand_hell"]))
    parts.append(give(prism_on("Sonne_Ring", [circle2(sc, 0.092, 32), circle2(sc, 0.074, 32)], CHEST, 0.014, 0.012,
                               bevel=0.005, bsegs=2), M["sand_hell"]))
    for k in range(8):
        a = math.pi / 2 + k * math.pi / 4
        d = Vector((math.cos(a), math.sin(a)))
        p0 = Vector(sc) + d * 0.123; p1 = Vector(sc) + d * 0.168
        parts.append(give(prism_on("Sonne_Strahl%d" % k, [stadium2(p0, p1, 0.018, 5)], CHEST, 0.016, 0.012, bevel=0.007, bsegs=2), M["sand_hell"]))
    return parts


def straps(M, stack):
    """zwei breite braune Riemen: von der Rückenplatte über die Flanke bis unter die Arme (über Körper und Plattenrand)"""
    out = []
    for s in (1, -1):
        a0, a1 = (64.0, 16.0) if s > 0 else (116.0, 164.0)
        o = band("Riemen%d" % s, Vector((0, 0.03, 0.975)), (0, 0, 1), (1, 0, 0), 0.042, stack, 0.016, gap=0.006, segs=18,
                 reach=0.6, a0=a0, a1=a1, ends=0.12)
        out.append(give(o, M["leder"]))
    return out


# ---------------------------------------------------------------- Schulterkappen

CAP_TILT = 34.0       # Runde 3: Dachziegel, nach außen abwärts geneigt
CAP_O = (0.55, 0.0, 1.215)   # Mitte der Grundebene (x nach außen gespiegelt)
CAP_SIZE = (0.235, 0.28)    # Halbachsen des Grundrisses (entlang der Neigung, vorn-hinten)
CAP_GAP = 0.006            # Luft über Platten, Schulter und Oberarm
CAP_DICK = 0.09            # Stärke der Platte
CAP_WOELB = 0.04           # Wölbung: Rand liegt so viel tiefer als die Mitte
CAP_WOELB_V = 0.14         # vorn und hinten hängt die Kappe tiefer über die Schulter (von vorn ein dicker Block)
CAP_ARM = 0.25             # mittlerer Anteil des Oberarms (Rest Brustkorb): hebt der Arm stark, gibt die Kappe nach
CAP_ARM_IN, CAP_ARM_OUT = 0.03, 0.6   # innen am Kragen fast starr, die überhängende Außenkante folgt dem Oberarm mehr


def cap_arm_w(sd, co):
    """Anteil des Oberarms an einem Kappenpunkt: wächst von der Innenkante (Kragen) zur Außenkante (Oberarm)"""
    s = 1.0 if sd == "Left" else -1.0
    t = RAD(CAP_TILT)
    u = Vector((s * math.cos(t), 0, -math.sin(t)))
    x = (Vector(co) - Vector((s * CAP_O[0], CAP_O[1], CAP_O[2]))).dot(u) / CAP_SIZE[0]
    return CAP_ARM_IN + (CAP_ARM_OUT - CAP_ARM_IN) * smooth01((x + 0.6) / 1.6)


def shoulder_cap(arm, side, M, stack):
    """Runde 3: dicke, leicht gewölbte Schulterplatte, die wie ein Dachziegel auf der Schulter liegt. In einer um
    CAP_TILT nach außen abwärts geneigten Ebene wird über einem fast rechteckigen Grundriss nach unten auf Körper,
    Brust- und Rückenplatte gezielt; die Unterseite ist die flachste Kuppel (Wölbung CAP_WOELB), die überall CAP_GAP
    über allem darunter liegt. Oberseite = Unterseite + Stärke, außen mit Fase und Randstufe, dann rundes Randband."""
    s = 1.0 if side == "Left" else -1.0
    t = RAD(CAP_TILT)
    n = Vector((s * math.sin(t), 0, math.cos(t)))
    u = Vector((s * math.cos(t), 0, -math.sin(t)))
    v = Vector((0, 1, 0))
    O = Vector((s * CAP_O[0], CAP_O[1], CAP_O[2]))
    a, b = CAP_SIZE
    NR, NA = 8, 44
    tree = stack.tree()

    def plan(r, k):
        w = 2 * math.pi * k / NA
        return Vector((a * r * sgnpow(math.cos(w), 0.5), b * r * sgnpow(math.sin(w), 0.5), 0))
    def drop(q):                                                      # vorn/hinten stärker gewölbt: von vorn ein Block
        return CAP_WOELB * (q.x / a) ** 2 + CAP_WOELB_V * (q.y / b) ** 2
    H = 0.0
    for kr in range(0, NR + 3):                                       # etwas über den Rand hinaus abtasten
        r = kr / NR
        for k in range(NA if kr else 1):
            for dx, dy in ((0, 0), (0.012, 0), (-0.012, 0), (0, 0.012), (0, -0.012)):
                q = plan(r, k) + Vector((dx, dy, 0))
                P = O + u * q.x + v * q.y
                hit = tree.ray_cast(P + n * 0.6, -n, 1.2)
                if hit[0] is not None:
                    h = 0.6 - hit[3]
                    H = max(H, h + CAP_GAP + drop(plan(min(r, 1.0), k)))
    bm = bmesh.new()

    def under(q):
        return H - drop(q)

    def top(q, r):
        f = smooth01((r - 0.78) / 0.08) * 0.017 + smooth01((r - 0.9) / 0.03) * 0.006   # Fase, dann Randstufe
        return under(q) + CAP_DICK - f
    rings_t, rings_u = [], []
    rs = [k / NR for k in range(1, NR + 1)]
    for r in rs:
        rt, ru = [], []
        for k in range(NA):
            q = plan(r, k)
            P = O + u * q.x + v * q.y
            rt.append(bm.verts.new(P + n * top(q, r)))
            ru.append(bm.verts.new(P + n * under(q)))
        rings_t.append(rt); rings_u.append(ru)
    # Randband: rund vom oberen Rand zur Unterkante (etwas über den Grundriss hinaus)
    band_rings = []
    for f, dz in ((1.025, 0.6), (1.04, 0.3), (1.035, 0.08)):
        ring = []
        for k in range(NA):
            q1 = plan(1.0, k); q = q1 * f
            P = O + u * q.x + v * q.y
            ring.append(bm.verts.new(P + n * (under(q1) + (top(q1, 1.0) - under(q1)) * dz)))
        band_rings.append(ring)
    q0 = Vector((0, 0, 0))
    ct, cu = bm.verts.new(O + n * top(q0, 0.0)), bm.verts.new(O + n * under(q0))
    for k in range(NA):
        k1 = (k + 1) % NA
        bm.faces.new([ct, rings_t[0][k], rings_t[0][k1]])
        bm.faces.new([cu, rings_u[0][k1], rings_u[0][k]])
        for j in range(NR - 1):
            bm.faces.new([rings_t[j][k], rings_t[j + 1][k], rings_t[j + 1][k1], rings_t[j][k1]])
            bm.faces.new([rings_u[j][k], rings_u[j][k1], rings_u[j + 1][k1], rings_u[j + 1][k]])
        seq = [rings_t[-1]] + band_rings + [rings_u[-1]]
        for j in range(len(seq) - 1):
            bm.faces.new([seq[j][k], seq[j + 1][k], seq[j + 1][k1], seq[j][k1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish("Schulterkappe" + side, bm)
    _fix_out(o, O + n * (under(q0) + CAP_DICK * 0.5))
    for pl in o.data.polygons:
        pl.use_smooth = True
    return give(o, M["sand"])


# ---------------------------------------------------------------- Unterarm-Wicklungen und Fäuste

def arm_wraps(arm, side, stack, M):
    """Runde 2: wenige breite flache Bänder (dünn, gerundete Kanten), eng auf der Haut, leicht schräg, überlappend wie
    Schindeln (das nächste liegt auf dem vorigen): zwei am Unterarm. Am Oberarm keines: dort hängt die große Kappe,
    ein Band stieße beim Armheben an ihren Rand (die Vorlage zeigt den Oberarm vorn braun)."""
    sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
    out = []
    ax = (wr - el).normalized()
    # (Mitte entlang des Unterarms, halbe Breite, Neigung, Ton) – vom Handgelenk zum Ellenbogen, damit jedes höhere
    # Band über dem tieferen liegt
    for k, (d, hh, tilt, tn) in enumerate(((0.217, 0.032, -5.0, "binde"), (0.162, 0.033, 4.0, "binde_hell"),
                                            (0.107, 0.033, -4.0, "binde"))):
        a = Matrix.Rotation(RAD(tilt), 3, Vector((0, -1, 0))) @ ax
        o = band("Armwickel%s%d" % (side, k), el + ax * d, a, (0, -1, 0), hh, stack, WICKEL_DICK, gap=0.003, segs=28,
                 reach=0.3, sample=7)
        give(o, M[tn]); stack.add(o); out.append(o)
    return out


def fist(arm, side, M):
    """massive Sandsteinfaust: Handrücken, vier runde Finger (eingerollt zum Körper), Daumen vorn seitlich"""
    s = 1.0 if side == "Left" else -1.0
    wr = BP(arm, side + "Hand"); tip = BP(arm, side + "HandMiddle1")
    ax = (tip - wr).normalized()
    side_v, fwd, inner = fist_frame(ax, s)
    g = soft_fist("Faust" + side, wr + ax * 0.05, ax, side_v, fwd, inner, FAUST, M["sand"], tris=2400)
    # etwas gedrungener (Vorlage: fast würfelig): entlang des Arms kürzer, quer breiter
    M4 = Matrix.Translation(wr) @ (Matrix.Identity(4) + (Matrix.Scale(0.9, 4, ax) - Matrix.Identity(4)) +
                                   (Matrix.Scale(1.12, 4, fwd) - Matrix.Identity(4))) @ Matrix.Translation(-wr)
    g.data.transform(M4); g.data.update()
    return g


# ---------------------------------------------------------------- Hüfte: Lappen und Gürtel

def flap(name, side, stack, M, w=0.17, z_top=0.69, z_corner=0.35, z_tip=0.29, thick=0.02, gap=0.01):
    """kurzer rostroter Lappen (vorn side = -1, hinten +1): oben unter dem Gürtel am Hüftstoff, unten gerade hängend,
    Saum mit zwei stumpfen Kerben und Spitze in der Mitte"""
    tree = stack.tree()
    nx, nz = 9, 14
    xs = [-w + 2 * w * i / (nx - 1) for i in range(nx)]

    def hem(x):
        a = abs(x) / w
        z = z_tip + (z_corner - z_tip) * a                                  # Spitze in der Mitte
        z += 0.022 * smooth01(1 - abs(a - 0.74) / 0.1)                      # stumpfe Kerben
        return z
    rows = []
    prev = None
    for j in range(nz):
        row = []
        for x in xs:
            z = z_top + (hem(x) - z_top) * j / (nz - 1)
            yb = None                                                       # mehrere Strahlen: keine Wulst dazwischen
            for ex in (-0.014, 0.0, 0.014):
                for ez in (-0.014, 0.0, 0.014):
                    hit = tree.ray_cast(Vector((x + ex, side * 2.0, z + ez)), Vector((0, -side, 0)), 4.0)
                    if hit[0] is not None:
                        yb = hit[0].y if yb is None else (min(yb, hit[0].y) if side < 0 else max(yb, hit[0].y))
            yb = 0.0 if yb is None else yb
            row.append([x, yb, z])
        rows.append(row)
    # hängend: nach unten nie wieder zum Körper hin; quer glatt; immer vor dem Körper
    for j in range(nz):
        for i in range(nx):
            yb = rows[j][i][1]
            if side < 0:
                env = min(r[1] for r in rows[j]) + 0.5 * rows[j][i][0] ** 2
                y = min(yb, env) - gap
                if j > 0:
                    y = min(y, rows[j - 1][i][1])
            else:
                env = max(r[1] for r in rows[j]) - 0.5 * rows[j][i][0] ** 2
                y = max(yb, env) + gap
                if j > 0:
                    y = max(y, rows[j - 1][i][1])
            rows[j][i][1] = y
    bm = bmesh.new()
    F = [[bm.verts.new(Vector(p)) for p in row] for row in rows]
    Bk = [[bm.verts.new(Vector(p) + Vector((0, side * thick, 0))) for p in row] for row in rows]    # Stärke nach außen
    for j in range(nz - 1):
        for i in range(nx - 1):
            bm.faces.new([F[j][i], F[j][i + 1], F[j + 1][i + 1], F[j + 1][i]])
            bm.faces.new([Bk[j][i], Bk[j + 1][i], Bk[j + 1][i + 1], Bk[j][i + 1]])
    for j in range(nz - 1):
        for i in (0, nx - 1):
            bm.faces.new([F[j][i], F[j + 1][i], Bk[j + 1][i], Bk[j][i]])
    for i in range(nx - 1):
        for j in (0, nz - 1):
            bm.faces.new([F[j][i], Bk[j][i], Bk[j][i + 1], F[j][i + 1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm)
    _fix_out(o, Vector((0, rows[nz // 2][nx // 2][1] + side * thick * 0.5, rows[nz // 2][nx // 2][2])))
    bevel_obj(o, 0.006, 2, angle=50.0)
    return give(o, M["rost"])


def belt(stack, M):
    o = band("Guertel", Vector((0, 0.03, 0.70)), (0, 0, 1), (1, 0, 0), 0.048, stack, 0.034, gap=0.008, segs=64, reach=0.6, sample=7)
    return give(o, M["leder"])


# ---------------------------------------------------------------- Beine und Füße

def leg_wraps(arm, side, stack, M):
    """zwei breite flache Schienbeinbänder zwischen Knöchel und Knie, das obere liegt mit dem Unterrand auf dem unteren"""
    kn, an = BP(arm, side + "Leg"), BP(arm, side + "Foot")
    ax = (kn - an).normalized()
    out = []
    for k, (d, hh, tilt, tn) in enumerate(((0.086, 0.035, -4.0, "binde_hell"), (0.146, 0.036, 4.0, "binde"),
                                            (0.204, 0.034, -3.5, "binde_hell"))):
        a = Matrix.Rotation(RAD(tilt), 3, Vector((0, -1, 0))) @ ax
        o = band("Beinwickel%s%d" % (side, k), an + ax * d, a, (0, -1, 0), hh, stack, WICKEL_DICK, gap=0.003, segs=28,
                 reach=0.35, sample=7)
        give(o, M[tn]); stack.add(o); out.append(o)
    return out


def skin_tag(parts, body):
    """Teile mit den Hautgewichten des Glieds darunter mitführen (Mittel der drei nächsten Körperpunkte)"""
    gi = {g.index: g.name for g in body.vertex_groups}
    kd = KDTree(len(body.data.vertices))
    for v in body.data.vertices:
        kd.insert(body.matrix_world @ v.co, v.index)
    kd.balance()
    vw = [{gi[g.group]: g.weight for g in v.groups if g.weight > 0.01} for v in body.data.vertices]

    def fn(co):
        w = {}
        for _, i, d in kd.find_n(co, 3):
            for b, x in vw[i].items():
                w[b] = w.get(b, 0.0) + x
        t = sum(w.values()) or 1.0
        return {b: x / t for b, x in w.items()}
    for o in parts:
        tag(o, fn)
    return fn


def foot(arm, side, M):
    """breiter Fuß: braune Ferse hinten, vorn eine Sandsteinkappe aus einem Guss mit zwei flachen Längsrillen"""
    s = 1.0 if side == "Left" else -1.0
    an = BP(arm, side + "Foot")
    fx = an.x + s * 0.035
    heel = sphere("Fuss_Ferse" + side, (fx, an.y + 0.06, 0.09), 1.0, (0.165, 0.16, 0.095), segs=(20, 12))
    for v in heel.data.vertices:
        v.co.z = max(v.co.z, 0.0)
    give(heel, M["koerper"])
    C = Vector((fx, an.y - 0.12, 0.0))
    cap = sphere("Fuss_Kappe" + side, tuple(C), 1.0, (1, 1, 1), segs=(56, 28))
    for v in cap.data.vertices:
        q = v.co - C
        x, y, z = sgnpow(q.x, 0.6), sgnpow(q.y, 0.6), sgnpow(q.z, 0.8)       # eckiger Block, runde Kanten
        z = max(z, 0.0)
        p = Vector((x * 0.25, y * (0.24 if y < 0 else 0.1), z * 0.165))
        p.z *= 1.0 - 0.3 * smooth01(-y)                                      # vorn flacher (Zehenkappe)
        d = abs(p.x)                                                         # eine tiefe Kerbe in der Mitte: zwei Zehen
        if d < 0.032 and y < 0.25:
            k = (1 - d / 0.032) ** 1.3 * smooth01((0.25 - y) / 0.35)
            p -= Vector((0, y * 0.9, z)).normalized() * 0.045 * k
        v.co = C + p
    cap.data.update()
    return [heel, give(cap, M["sand"])]


def shrink_under(body, covers, axes, clear=0.012, reach=0.12):
    """Grundkörper unter Rüstung, Wicklungen, Gürtel und Lappen einziehen: wo eine Lage näher als clear über der Haut
    liegt oder die Haut schon durchsticht, liegt die Haut tiefer (weicher Rand); freie Stellen bleiben"""
    verts, polys = [], []
    for o in covers:
        mw = o.matrix_world; b = len(verts)
        verts += [mw @ v.co for v in o.data.vertices]
        polys += [[b + i for i in p.vertices] for p in o.data.polygons]
    tree = BVHTree.FromPolygons(verts, polys)
    me = body.data
    push = []
    for v in me.vertices:
        n = v.normal
        hit = tree.ray_cast(v.co + n * 0.001, n, reach)
        back = tree.ray_cast(v.co, -n, 0.08)
        d = 0.0
        if back[0] is not None:
            d = back[3] + clear
        elif hit[0] is not None and hit[3] < clear:
            d = clear - hit[3]
        push.append(d)
    nb = [[] for _ in me.vertices]
    for e in me.edges:
        a, b = e.vertices
        nb[a].append(b); nb[b].append(a)
    for _ in range(2):
        push = [max(p, 0.6 * max((push[j] for j in nb[i]), default=0.0)) for i, p in enumerate(push)]
    for v, p in zip(me.vertices, push):
        v.co -= v.normal * p
    me.update()
    for it in range(14):
        tb = BVHTree.FromPolygons([v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
        hit = {i for fa, fb in tb.overlap(tree) for i in me.polygons[fa].vertices}
        print("EINZIEHEN Runde", it, len(hit))
        if not hit:
            break
        for i in hit:                                                    # zur nächsten Knochenachse hin
            co = me.vertices[i].co
            best = None
            for a, b in axes:
                ab = b - a
                t = max(0.0, min(1.0, (co - a).dot(ab) / max(ab.length_squared, 1e-9)))
                q = a + ab * t
                if best is None or (co - q).length < (co - best).length:
                    best = q
            d = best - co
            if d.length > 0.02:
                me.vertices[i].co = co + d.normalized() * 0.006
        me.update()
    print("EINGEZOGEN %d von %d Punkten" % (sum(1 for p in push if p > 0), len(push)))


# ---------------------------------------------------------------- Lagenprüfung

SOLID = ("Koerper", "Kopf", "Auge", "Faust", "Fuss_", "BeinLeft", "BeinRight", "ArmLeft", "ArmRight")
ANBAU = [("Sonne_", "Brustplatte", "Sonnenzeichen ist erhaben auf der Brustplatte"),
         ("Auge", "Kopf", "Augen liegen im Kopf"), ("Augenrand", "Auge", "Rand und Auge"),
         ("Kopf", "Koerper", "Kopf sitzt auf dem Hals (Gelenk)"),
         ("Faust", "Koerper", "Faust sitzt am Handgelenk (Gelenk)"),
         ("Fuss_", "Koerper", "Fuß sitzt am Knöchel (Gelenk)"),
         ("Fuss_Kappe", "Fuss_Ferse", "Kappe sitzt auf der Ferse")]


def _kind(name):
    return "fest" if name.startswith(SOLID) else "lage"


def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            return why
    return None


def layer_report(objs, label="Ruhe"):
    where = {}
    res = MU.overlaps(objs, where=where)
    sums = {"lage/lage": 0, "lage/fest": 0, "fest/fest": 0, "anbau": 0}
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = _anbau(a, b)
        if why:
            cat = "anbau"
        else:
            ka, kb = sorted((_kind(a), _kind(b)), reverse=True)
            cat = "%s/%s" % (ka, kb)
        sums[cat] += n
        print("LAGE %-6s %-9s %-22s %-22s %5d %s %s" % (label, cat, a, b, n, why or "", tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Lage/Lage %d, Lage/Körper %d, fest/fest %d, gewollter Anbau %d" %
          (label, sums["lage/lage"], sums["lage/fest"], sums["fest/fest"], sums["anbau"]))
    return sums


def motion_report(objs, arm, frames):
    """alle Teile vorübergehend ans Skelett, je Bild die neuen Schnitte zählen (Paare, die in Ruhe nicht schneiden;
    Anbau ausgenommen); der Grundkörper wird dafür in Beine, Arme und Rumpf geteilt"""
    body = next(o for o in objs if o.name == "Koerper")
    gi = {g.index: g.name for g in body.vertex_groups}
    extra = []
    for nm, keys in (("BeinLeft", ("LeftUpLeg", "LeftLeg")), ("BeinRight", ("RightUpLeg", "RightLeg")),
                     ("ArmLeft", ("LeftArm", "LeftForeArm")), ("ArmRight", ("RightArm", "RightForeArm"))):
        c = body.copy(); c.data = body.data.copy(); c.name = "Bein" + nm if False else nm; link(c)
        w = [sum(g.weight for g in v.groups if any(gi[g.group] == "mixamorig:" + k for k in keys)) for v in c.data.vertices]
        bm = bmesh.new(); bm.from_mesh(c.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(w[v.index] for v in f.verts) / len(f.verts) < 0.5], context='FACES')
        bm.to_mesh(c.data); bm.free()
        extra.append(c)
    test = [o for o in objs if o is not body] + extra
    for o in test:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in test]
    rest = set(MU.overlaps(test).keys())

    def ok(a, b):
        if (a, b) in rest or _anbau(a, b):
            return False
        for x, y in ((a, b), (b, a)):                                   # Körperteile nur gegen fremde Teile
            if x.startswith(("Bein", "Arm")) and x[:3] in ("Bei", "Arm") and x in ("BeinLeft", "BeinRight", "ArmLeft", "ArmRight"):
                side = "Left" if "Left" in x else "Right"
                if side in y and (y.startswith(("Armwickel", "Beinwickel", "Faust", "Fuss_", "Schulterkappe"))):
                    return False                                       # eigene Glieder: Gelenk-Nachbarn (Körper darunter)
        return True
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:] if ok(a, b)]
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    total = {}
    per = []
    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        for f in frames(act.name, a0, a1):
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = MU.overlaps(test, dg, pairs, where)
            n = sum(res.values())
            per.append((act.name, f, n))
            print("BEWEGUNG %-10s Bild %3d: neue Schnitte %d" % (act.name, f, n))
            for (a, b), k in sorted(res.items(), key=lambda kv: -kv[1])[:8]:
                print("   SCHNITT %-20s %-20s %4d %s" % (a, b, k, tuple(round(x, 2) for x in where[(a, b)])))
                total[(a, b)] = max(total.get((a, b), 0), k)
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in test:
        o.modifiers.remove(o.modifiers["Probe"])
    for c in extra:
        bpy.data.objects.remove(c, do_unlink=True)
    bpy.context.view_layer.update()
    return total, per


# ---------------------------------------------------------------- Bewegungen

# Angriff: der kleine Kopf bleibt fest im Kragen, Schultern und Rumpf beugen sich weniger (Kappen bleiben vom Kragen weg)
ATTACK_DAEMPFEN = {"Neck": 0.0, "Head": 0.0, "LeftShoulder": 0.0, "RightShoulder": 0.0, "Spine": 0.25, "Spine1": 0.25,
                   "Spine2": 0.25, "LeftForeArm": 0.35, "RightForeArm": 0.35, "LeftHand": 0.3, "RightHand": 0.3,
                   "LeftUpLeg": 0.5, "RightUpLeg": 0.5, "LeftLeg": 0.6, "RightLeg": 0.6, "LeftFoot": 0.4, "RightFoot": 0.4}
KNIE_DAEMPFEN = {"Walk": 0.45, "Run": 0.6}    # stampfender, steifer Gang: Beinwickel und Lappen bleiben getrennt
HUEFT_DAEMPFEN = {"Walk": 0.75, "Run": 0.8}
ARM_DAEMPFEN = {"Walk": 0.6, "Run": 0.7}      # Arme schwingen weniger: Kappen und Fäuste bleiben von Brust und Gürtel weg
SCHULTER_DAEMPFEN = {"Walk": 0.0, "Run": 0.0}
FUSS_DAEMPFEN = 0.4                            # Fuß knickt weniger: Ferse bleibt unter der untersten Wicklung


def animate(arm):
    MU.damp_bones(arm, ATTACK_DAEMPFEN)
    for pre in ("Walk", "Run"):
        MU.damp_bones(arm, {"LeftLeg": KNIE_DAEMPFEN[pre], "RightLeg": KNIE_DAEMPFEN[pre]}, prefix=pre)
        MU.damp_bones(arm, {"LeftUpLeg": HUEFT_DAEMPFEN[pre], "RightUpLeg": HUEFT_DAEMPFEN[pre]}, prefix=pre)
        MU.damp_bones(arm, {"LeftArm": ARM_DAEMPFEN[pre], "RightArm": ARM_DAEMPFEN[pre],
                            "LeftShoulder": SCHULTER_DAEMPFEN[pre], "RightShoulder": SCHULTER_DAEMPFEN[pre]}, prefix=pre)
        MU.damp_bones(arm, {"LeftFoot": FUSS_DAEMPFEN, "RightFoot": FUSS_DAEMPFEN, "LeftHand": 0.3, "RightHand": 0.3}, prefix=pre)


def keep_clear(arm, objs, margin=0.012, max_deg=72):
    """In jedem Bild jeder Bewegung prüfen, ob Schulterkappe, Armwicklungen oder Faust einer Seite in Brustplatte,
    Rückenplatte, Kragen, Riemen, Kopf, Gürtel, Lappen, Beinwickel oder die andere Faust fahren (echte Flächen: nächster
    Punkt und Außenseite, in der Ruhelage des jeweiligen Knochens); wenn ja, den Oberarm im Schultergelenk um die
    kleinste Drehung (nach außen, hinten/vorn oder heben) wegdrehen, die frei macht. Schlüsselbilder werden neu gesetzt."""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones; B = arm.data.bones
    W = arm.matrix_world; Wi = W.inverted()
    by = lambda pre: [o for o in objs if o.name.startswith(pre)]

    def tree(parts):
        vs, fs = [], []
        for o in parts:
            b = len(vs); vs += [o.matrix_world @ v.co for v in o.data.vertices]
            fs += [[b + i for i in p.vertices] for p in o.data.polygons]
        return BVHTree.FromPolygons(vs, fs)

    def pts(parts, n):
        P = [o.matrix_world @ v.co for o in parts for v in o.data.vertices]
        step = max(1, len(P) // n)
        return P[::step]
    statics = [("Spine2", tree(by("Brustplatte") + by("Rueckenplatte") + by("Kragen") + by("Riemen"))),
               ("Head", tree(by("Kopf"))), ("Hips", tree(by("Guertel") + by("Lappen")))]
    statics += [(sd + "Leg", tree(by("Beinwickel" + sd))) for sd in ("Left", "Right")]
    fist_tree = {sd: tree(by("Faust" + sd)) for sd in ("Left", "Right")}
    body = next(o for o in objs if o.name == "Koerper")
    gi = {g.index: g.name[len("mixamorig:"):] for g in body.vertex_groups}
    skin = skin_tag([], body)
    movers = {}
    for sd in ("Left", "Right"):
        P = [(p, (("Spine2", 1.0 - cap_arm_w(sd, p)), (sd + "Arm", cap_arm_w(sd, p))))
             for p in pts(by("Schulterkappe" + sd), 400)]
        P += [(p, ((sd + "ForeArm", 1.0),)) for p in pts(by("Armwickel" + sd), 360)]
        P += [(p, ((sd + "Hand", 1.0),)) for p in pts(by("Faust" + sd), 320)]
        bw = []                                                            # brauner Arm: Punkte mit ihren Hautgewichten
        for v in body.data.vertices:
            ws = tuple((gi[g.group], g.weight) for g in v.groups if g.weight > 0.02)
            if sum(w for b, w in ws if b in (sd + "Arm", sd + "ForeArm")) > 0.6:
                tw = sum(w for _, w in ws)
                bw.append((body.matrix_world @ v.co, tuple((b, w / tw) for b, w in ws)))
        P += bw[::max(1, len(bw) // 400)]
        movers[sd] = P

    def D(b):
        return W @ PB["mixamorig:" + b].matrix @ B["mixamorig:" + b].matrix_local.inverted() @ Wi

    def sdist(t, p):
        loc, nrm, _, d = t.find_nearest(p, 0.5)
        if loc is None:
            return 0.5
        return d if (p - loc).dot(nrm) >= 0 else -d

    def checks(sd):
        other = "Right" if sd == "Left" else "Left"
        return statics + [(other + "Hand", fist_tree[other])]
    base_sd = {}                                                          # Ruhelage: je Punkt der Abstand (Grenze)
    for sd in ("Left", "Right"):
        for k, (sb, t) in enumerate(checks(sd)):
            base_sd[(sd, k)] = [min(margin, sdist(t, p) - 0.002) for p, _ in movers[sd]]

    def posed(sd):
        Dc = {}
        out = []
        for p, ws in movers[sd]:
            q = Vector((0, 0, 0))
            for b, w in ws:
                if b not in Dc:
                    Dc[b] = D(b)
                q += (Dc[b] @ p) * w
            out.append(q)
        return out

    def bad(sd):
        tot = 0.0
        Q = posed(sd)
        for k, (sb, t) in enumerate(checks(sd)):
            Ds = D(sb).inverted(); lim = base_sd[(sd, k)]
            for q, l in zip(Q, lim):
                dd = sdist(t, Ds @ q)
                if dd < l:
                    tot += l - dd
        return tot
    sp_inv = B["mixamorig:Spine2"].matrix_local.to_3x3().inverted()
    def udist(t, p):                                                      # ohne Vorzeichen: die Kappe ist eine
        hit = t.find_nearest(p, 0.5)                                       # Schale mit Höhlung, innen/außen ist
        return hit[3] if hit[0] is not None else 0.5                      # an ihrem Rand nicht eindeutig

    # eigene Kappe gegen eigene Unterarmwicklungen und Faust (Ellenbogen stark gebeugt): die Kappe hängt an Schlüsselbein
    # und Oberarm, daher wird ihre Fläche je Bild aus beiden Knochen gestellt; wenn nötig, Unterarm weniger beugen
    own = {}
    for sd in ("Left", "Right"):
        cap = by("Schulterkappe" + sd)[0]
        cv = [cap.matrix_world @ v.co for v in cap.data.vertices]
        cf = [list(p.vertices) for p in cap.data.polygons]
        op = [(p, sd + "ForeArm") for p in pts(by("Armwickel" + sd), 700)] + [(p, sd + "Hand") for p in pts(by("Faust" + sd), 200)]
        bwa = []                                                          # brauner Oberarm unter der Kappe
        for vv in body.data.vertices:
            if any(gi[g.group] == sd + "Arm" and g.weight > 0.6 for g in vv.groups):
                bwa.append(body.matrix_world @ vv.co)
        op += [(p, sd + "Arm") for p in bwa[::max(1, len(bwa) // 150)]]
        t0 = BVHTree.FromPolygons(cv, cf)
        own[sd] = (cv, cf, op, [min(margin, udist(t0, p) - 0.002) for p, _ in op], [cap_arm_w(sd, p) for p in cv])

    def own_bad(sd):
        cv, cf, op, lim, cw = own[sd]
        Ds, Da = D("Spine2"), D(sd + "Arm")
        t = BVHTree.FromPolygons([(Ds @ p) * (1.0 - w) + (Da @ p) * w for p, w in zip(cv, cw)], cf)
        Dc = {}
        tot = 0.0
        for (p, b), l in zip(op, lim):
            if b not in Dc:
                Dc[b] = D(b)
            dd = udist(t, Dc[b] @ p)
            if dd < l:
                tot += l - dd
        return tot
    report = {}
    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        keys_f = {"Left": [], "Right": []}
        opened = 0
        fixed, left_over = 0, 0
        last = {"Left": 0, "Right": 0}
        for f in range(a0, a1 + 1):
            sc.frame_set(f)
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sArm" % side]
                best = pb.rotation_quaternion.copy()
                b0 = bad(side) + own_bad(side)
                if b0 > 0:
                    base = pb.matrix.copy(); sh = base.translation.copy()
                    turn = PB["mixamorig:Spine2"].matrix.to_3x3() @ sp_inv
                    fwd_axis = (turn @ Vector((0, -1, 0))).normalized()
                    up_axis = (turn @ Vector((0, 0, 1))).normalized()
                    side_axis = (turn @ Vector((1, 0, 0))).normalized()
                    cands = [(fwd_axis, -s), (up_axis, s), (side_axis, 1), (side_axis, -1), (up_axis, -s), (fwd_axis, s)]
                    cands = cands[last[side]:] + cands[:last[side]]
                    least = (b0, None)
                    for deg in range(4, max_deg + 1, 4):
                        done = False
                        for k, (ax_, sg) in enumerate(cands):
                            pb.matrix = Matrix.Translation(sh) @ Matrix.Rotation(RAD(sg * deg), 4, ax_) @ Matrix.Translation(-sh) @ base
                            bpy.context.view_layer.update()
                            dd = bad(side) + own_bad(side)
                            if dd < least[0]:
                                least = (dd, pb.rotation_quaternion.copy())
                            if dd <= 0:
                                last[side] = (last[side] + k) % len(cands); done = True
                                break
                        if done:
                            break
                    if least[1] is not None:
                        best = least[1]
                    pb.rotation_quaternion = best
                    bpy.context.view_layer.update()
                    fixed += 1
                    left_over += least[0] > 0
                pf = PB["mixamorig:%sForeArm" % side]
                qf = pf.rotation_quaternion.copy()
                ob = own_bad(side)
                if ob > 0:
                    pick = (ob, qf)
                    for k in (0.8, 0.6, 0.45, 0.3):                         # höchstens bis 30 % der Beugung
                        pf.rotation_quaternion = Quaternion().slerp(qf, k)
                        bpy.context.view_layer.update()
                        ok_ = own_bad(side)
                        if ok_ < pick[0]:
                            pick = (ok_, pf.rotation_quaternion.copy())
                        if ok_ <= 0:
                            break
                    pf.rotation_quaternion = pick[1]
                    bpy.context.view_layer.update()
                    qf = pick[1].copy()
                    opened += 1
                if keys_f[side] and keys_f[side][-1][1].dot(qf) < 0:
                    qf.negate()
                keys_f[side].append((f, qf))
                if keys[side] and keys[side][-1][1].dot(best) < 0:
                    best.negate()
                keys[side].append((f, best))
        for side, kk in list(keys.items()) + [(sd + "ForeArm", v) for sd, v in keys_f.items()]:
            bone = side if side.endswith("ForeArm") else side + "Arm"
            path = 'pose.bones["mixamorig:%s"].rotation_quaternion' % bone
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:" + bone)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
        print("ARME FREI %s: %d Bild-Seiten gedreht, %d nicht ganz frei, %d Unterarme gestreckt" % (act.name, fixed, left_over, opened))
        report[act.name] = (fixed, left_over)
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    bpy.context.view_layer.update()
    return report


# ---------------------------------------------------------------- Ablauf

@variante("wueste_stampfwaechter", "brecher")
def stampfwaechter(arm, body):
    remove_body(body)
    shape_skeleton(arm)
    M = stampf_tones()
    body = body_shape(arm)
    heat_weights(body, arm)
    clean_weights(body)
    give(body, M["koerper"])
    paint_brief(body, M)
    head, eyes = head_parts(M)
    tr0 = body_piece(body, lambda w, c: wsum(w, ("Arm", "Shoulder")) < 0.3, "Stk_Rumpf0")
    stack = Stack([tr0])
    arm_parts = armor(M)
    kragen = collar(M)
    seat_collar(kragen, [o for o in arm_parts if not o.name.startswith("Sonne_")])
    for o in arm_parts:
        if not o.name.startswith("Sonne_"):
            stack.add(o)
    rie = straps(M, stack)
    cap_stack = Stack([body, kragen] + [o for o in arm_parts if not o.name.startswith("Sonne_")])   # Innenkante liegt am Kragen
    caps = [shoulder_cap(arm, sd, M, cap_stack) for sd in ("Left", "Right")]
    bpy.data.objects.remove(tr0, do_unlink=True)
    toned = [body, head, kragen] + arm_parts + rie + caps
    rigid([head], "mixamorig:Head"); rigid(eyes, "mixamorig:Head")
    rigid([kragen] + arm_parts + rie, "mixamorig:Spine2")
    for c_, sd in zip(caps, ("Left", "Right")):                             # Kappe hängt am Brustkorb wie der Panzer,
        tag(c_, lambda co, sd=sd: blend_w([("Spine2", 1.0 - cap_arm_w(sd, co)), (sd + "Arm", cap_arm_w(sd, co))]))
    pieces = []
    for sd in ("Left", "Right"):
        fa = body_piece(body, lambda w, c, sd=sd: wsum(w, (sd + "ForeArm", sd + "Arm")) > 0.5, "Stk_Arm" + sd)
        lg = body_piece(body, lambda w, c, sd=sd: wsum(w, (sd + "Leg", sd + "UpLeg")) > 0.5, "Stk_Bein" + sd)
        pieces += [fa, lg]
        st = Stack([fa])
        wr = arm_wraps(arm, sd, st, M)
        rigid(wr, "mixamorig:%sForeArm" % sd)                           # ganz am Unterarm: keine Scherung am Ellenbogen
        f = fist(arm, sd, M)
        rigid([f], "mixamorig:%sHand" % sd)
        toned += wr + [f]
        st = Stack([lg])
        lw = leg_wraps(arm, sd, st, M)
        rigid(lw, "mixamorig:%sLeg" % sd)                               # ganz am Unterschenkel: Bänder bleiben aufeinander
        ft = foot(arm, sd, M)
        rigid(ft, "mixamorig:%sFoot" % sd)
        toned += lw + ft
    trunk = body_piece(body, lambda w, c: wsum(w, ("Arm", "Shoulder")) < 0.3, "Stk_Rumpf")
    pieces.append(trunk)
    hip = Stack([trunk] + [o for o in toned if o.name.startswith("Beinwickel")])
    flaps = [flap("Lappen_vorn", -1, hip, M, z_corner=0.42, z_tip=0.365),
             flap("Lappen_hinten", 1, hip, M, w=0.16, z_corner=0.43, z_tip=0.375)]

    def flap_w(co):                                                        # unten mit dem Bein der eigenen Seite
        L = 0.7 * smooth01((0.6 - co.z) / 0.22)
        f = smooth01((co.x + 0.08) / 0.16)
        return blend_w([("Hips", 1.0 - L), ("LeftUpLeg", L * f), ("RightUpLeg", L * (1 - f))])
    for o in flaps:
        tag(o, flap_w); hip.add(o)
    g_ = belt(hip, M)
    rigid([g_], "mixamorig:Hips")
    toned += flaps + [g_]
    for o in pieces:
        bpy.data.objects.remove(o, do_unlink=True)
    axes = [(BP(arm, "Hips"), BP(arm, "Neck", 1.0))] + [(BP(arm, sd + b), BP(arm, sd + b, 1.0)) for sd in ("Left", "Right")
                                                        for b in ("Arm", "ForeArm", "UpLeg", "Leg")]
    axes += [(BP(arm, "Spine2"), BP(arm, sd + "Arm")) for sd in ("Left", "Right")]
    shrink_under(body, [o for o in toned if o is not body and not o.name.startswith(("Kopf", "Fuss_", "Faust"))], axes)
    tag(body, lambda co: {})
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        for o in toned + eyes:
            give(o, grey)
    layer_report(toned + eyes)
    animate(arm)
    keep_clear(arm, toned)
    if PRUEFEN:                                                            # Prüfung in Bewegung (dauert, nur auf Wunsch)
        motion_report(toned + eyes, arm, lambda n, a0, a1: range(a0, a1 + 1, 3 if n.startswith("Attack") else 4))
    for o in toned + eyes:
        if o.data.validate():
            print("BEREINIGT", o.name)
    for o in toned + eyes:
        o.data.calc_loop_triangles()
        print("TEIL %-22s %5d  x bis %.3f" % (o.name, len(o.data.loop_triangles), max(abs((o.matrix_world @ v.co).x) for v in o.data.vertices)))
    g = join_parts(toned, "Stampfwaechter")
    bake_tones(g, light_top=0.06, seed=29, ao_dist=0.14)
    g = join_final(g, eyes, "Stampfwaechter")
    g.name = "Stampfwaechter"; g.data.name = "Stampfwaechter"
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "mixamorig:Spine1")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("STAMPFWAECHTER", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


def blend_w(pairs):
    s = sum(w for _, w in pairs) or 1.0
    out = {}
    for b, w in pairs:
        if w > 0:
            out["mixamorig:" + b] = out.get("mixamorig:" + b, 0.0) + w / s
    return out


if __name__ == "__main__":
    run(VAR, OUT)
