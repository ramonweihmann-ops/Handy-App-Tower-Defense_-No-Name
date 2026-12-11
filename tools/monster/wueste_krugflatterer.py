# Wüstenwelt 33 „Wickelgruft“, mittleres Monster „Krugflatterer“ (Gefolge der Mumie) – nur Mockup zur Freigabe.
# Vorlage: Vorlage_Raw/Wueste_Monster_v1/03_krugflatterer.png (oben links vorn, oben rechts schräg vorn, unten links
# Seite, unten rechts hinten), 01_uebersicht.png, HINWEISE_CLAUDE.txt (Abschnitte zum mittleren Monster), KONZEPTE.txt.
#
# Aufruf (aus einem beliebigen Ordner, das Skript findet das Repo über REPO):
#   blender -b -P wueste_krugflatterer.py -- wueste_krugflatterer <ziel.glb>
#   KRUG_PRUEFEN=1      zählt zusätzlich die Schnitte in Bildern von Fly und Attack (dauert etwas)
#   STUFE=form          nur die großen Volumen in Grau (Silhouette gegen die Vorlage prüfen)
#
# Aufbau (alle Maße in Metern, Blick −y, Ursprung am Boden wie beim Tentakler):
# - Skelett und Bewegungen (Fly, Attack) des Tentaklers bleiben unverändert: keine Knochen verschoben, keine Clips
#   geändert. Die Hornknochen (Bone_006…013) und Augenknochen (Bone_002…005) tragen keine Geometrie mehr.
# - Maße aus der Vorderansicht der Vorlage abgegriffen (1 Bildpunkt des Blatts = K Meter, Krugboden auf 0,10 m):
#   Krug 1,04 breit und mit Lippe 1,27 hoch, Flügelspanne gut 3,1, Flügelknick 1,70 hoch.
# - Krug: eine Rotationsform (Drehprofil) aus dunkelbraunem Ton, bauchig, oben ein schmaler Hals. Die Öffnung ist
#   eine geschlossene, flache dunkle Innenmulde (Teil desselben Netzes). Gesicht: zwei flache Augenmulden mit kleinen
#   Brauenwülsten werden in die Krugwand gedrückt; darin liegen der orange Augenrand und die gelbe Leuchtfläche
#   (eigene Materialien „Krug_Augen“ und „Krug_Augenrand“, Stärke im Spiel getrennt einstellbar). Gesichtsfeld
#   dunkler gemalt, über der Nase ein kleiner Riss (Farbe je Ecke).
# - Goldlippe: dicker, gerundeter Ring, liegt 2 mm über der Oberkante des Krughalses auf und überragt den Hals
#   nach außen; innen steht sie knapp über der Muldenwand. Fest mit dem Krug (gleicher Knochen), kein schwebender Reif.
# - Zwei breite Bauchbandagen als geschlossene, flache Ringe mit sichtbarer Stärke und runden Kanten, schräg um den
#   Bauch (Binde A fast waagrecht unter den Augen, Binde B steiler, links tief, rechts hoch). B liegt über A: B wird
#   über die Stellen, an denen A darunter liegt, weich angehoben (wie beim Drapieren der Mumie), nirgends Schnitte.
# - Lapisfassung: Rautenrahmen in Gold mit blauem Stein (Funktion setting() der Mumie), vorn unter Binde B,
#   Rückplatte steckt im Krug (gewollter Anbau).
# - Flügel (rechts gebaut, links gespiegelt): kräftiger bandagierter Bogen (Röhre mit Schindelwickeln: jeder Wickel
#   beginnt mit einer Kerbe und wird zum Ende hin etwas schmaler, wie Dachziegel) vom Krugrücken steil hoch zum Knick,
#   dann im Bogen nach außen zur Spitze; Flughaut als eine gewölbte Membran mit Wandstärke, unten drei Bögen
#   (zwei breite Felder außen, ein schmales am Körper), zwei Falten vom Knick zu den Zipfeln. Der Bogen steckt mit der
#   Wurzel im Krugrücken, die Membran ist am Bogen und innen am Krug eingenäht (gewollte Anbauten).
#   Flügelpfeilung: nach außen um PFEIL Grad nach hinten (Seitenansicht der Vorlage).
# - Greifarme an der Stelle der Scheren: kurze, geschwungene Röhre mit drei Schindelwickeln, dann ein glatter,
#   gebogener Haken nach innen. Wurzel steckt im Krug (gewollter Anbau) zwischen den Binden.
# - Gewichte: Krug, Lippe, Binden, Augen, Fassung starr an Bone_001 (Körper). Flügel nach dem Abstand zur Mitte über
#   die Flügelkette verteilt (wie beim Laternenflatterer); was im Krug steckt, bleibt am Körper. Greifarme: Wurzel am
#   Körper, dann Bone_021/017, Haken weich zu Bone_019/015.
# - Farben je Ecke (tone()/bake_tones() aus kantig.py, auf das Kampflicht abgestimmt), keine Textur.
# - Lagenprüfung wie bei den Bossen: vor dem Zusammenfügen werden die sich schneidenden Flächenpaare verschiedener
#   Teile gezählt (BVHTree.overlap); gewollte Anbauten stehen in ANBAU und werden getrennt genannt.
import os, sys
sys.dont_write_bytecode = True                  # keine .pyc-Dateien im Repo hinterlassen
REPO = "/home/user/Handy-App-Tower-Defense_-No-Name"
sys.path.insert(0, os.path.join(REPO, "tools", "monster"))
from kantig import *
from kantig import _outward
from tempelplanet import rigid
from wuestenbosse_mumie import setting, overlaps
from mathutils.bvhtree import BVHTree

STUFE = os.environ.get("STUFE", "voll")
# KRUG_SPIEL=1: gleiche Formen mit weniger Teilungen (Grundlage für die Spiel-Fassung mit tools/modelle_verkleinern.py)
LOW = bool(os.environ.get("KRUG_SPIEL"))
RES = (lambda hi, lo: lo if LOW else hi)
K = 0.0047                 # Meter je Bildpunkt des Vorlagenblatts (Vorderansicht)
PFEIL_INNEN = 20.0         # Flügel von der Wurzel zum Knick nach hinten gepfeilt (Grad, Seitenansicht der Vorlage)
PFEIL = 36.0               # vom Knick zur Spitze stärker nach hinten (Kompromiss zwischen Seiten- und Schrägansicht)
GAP = 0.003                # Abstand einer Lage über der darunter

# ---------------------------------------------------------------- Farben (wie die Bosse: Binden, Gold, Lapis, Rostrot)

def krug_tones():
    return {
        "krug": tone("Krug", (0.45, 0.28, 0.20), kind="haut", var=0.03, edge=0.06, ao=0.45, shade=(0.22, 0.12, 0.08)),
        "mulde": tone("Mulde", (0.17, 0.09, 0.07), kind="haut", var=0.02, edge=0.0, ao=0.3, shade=(0.08, 0.04, 0.03)),
        "bandage": tone("Bandage", (0.74, 0.52, 0.36), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.42, 0.25, 0.16)),
        "bandage_hi": tone("Bandage_hell", (0.78, 0.56, 0.40), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.45, 0.27, 0.18)),
        "gold": tone("Gold", (0.95, 0.66, 0.16), kind="metall", var=0.03, edge=0.2, ao=0.35, shade=(0.6, 0.34, 0.06)),
        "stein": tone("Stein", (0.15, 0.42, 0.96), kind="glanz", var=0.06, edge=0.3, ao=0.2, shade=(0.05, 0.16, 0.5)),
        "membran": tone("Membran", (0.62, 0.19, 0.11), kind="stein", var=0.03, edge=0.08, ao=0.5, shade=(0.32, 0.08, 0.05)),
    }


def smooth(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def sstep(a, b, x):
    t = np.clip((np.asarray(x, np.float64) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- Netze aus Punktrastern

def grid_obj(name, P, wrap_u=False, wrap_v=False, cap0=None, cap1=None, out=None, smooth_=True):
    """Netz aus einem Raster P[i][j] (i entlang, j rundum) aus Vierecken; wrap_* schließt die Richtung,
    cap0/cap1 schließt das erste/letzte Rundum mit einem Fächer um diesen Punkt"""
    bm = bmesh.new()
    n, m = len(P), len(P[0])
    V = [[bm.verts.new(tuple(P[i][j])) for j in range(m)] for i in range(n)]
    for i in range(n - 1 + (1 if wrap_u else 0)):
        a, b = V[i], V[(i + 1) % n]
        for j in range(m - 1 + (1 if wrap_v else 0)):
            j2 = (j + 1) % m
            bm.faces.new([a[j], b[j], b[j2], a[j2]])
    for cap, row in ((cap0, V[0]), (cap1, V[-1])):
        if cap is not None:
            c = bm.verts.new(tuple(cap))
            for j in range(m):
                bm.faces.new([c, row[j], row[(j + 1) % m]])
    if out is None:
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    else:
        _outward(bm, out)
    return finish(name, bm, smooth=smooth_)


def resample(C, step):
    """Linie (Liste von Vector) in gleichmäßige Abstände legen"""
    L = [0.0]
    for a, b in zip(C, C[1:]):
        L.append(L[-1] + (b - a).length)
    n = max(2, int(L[-1] / step) + 1)
    out = []
    k = 0
    for i in range(n):
        s = L[-1] * i / (n - 1)
        while k < len(L) - 2 and L[k + 1] < s:
            k += 1
        t = (s - L[k]) / max(L[k + 1] - L[k], 1e-9)
        out.append(C[k].lerp(C[k + 1], t))
    return out


def sweep_tube(name, C, R, segs=16, up=(0, 0, 1), tip=None):
    """Röhre entlang C mit Radius R[i], Rahmen mitgeführt (keine Verdrehung); Anfang flach geschlossen,
    Ende rund (tip: Länge der Kuppe)"""
    n = len(C)
    T = [(C[min(i + 1, n - 1)] - C[max(i - 1, 0)]).normalized() for i in range(n)]
    N = Vector(up) - T[0] * Vector(up).dot(T[0])
    N = N.normalized() if N.length > 1e-4 else T[0].orthogonal().normalized()
    rings = []
    for i in range(n):
        if i > 0:
            q = T[i - 1].rotation_difference(T[i])
            N = (q @ N); N = (N - T[i] * N.dot(T[i])).normalized()
        B = T[i].cross(N)
        rings.append([C[i] + (N * math.cos(a) + B * math.sin(a)) * R[i] for a in [2 * math.pi * k / segs for k in range(segs)]])
    end = C[-1] + T[-1] * (tip if tip is not None else R[-1] * 0.8)
    return grid_obj(name, rings, wrap_v=True, cap0=C[0] - T[0] * R[0] * 0.3, cap1=end)


def wraps_profile(S, base, bounds, step=0.075):
    """Schindelwickel: jeder Abschnitt zwischen zwei Grenzen ist ein runder Wulst; er beginnt mit einer tiefen Kerbe
    und wird zum Ende leicht schmaler (das Ende liegt über dem Anfang des nächsten wie ein Dachziegel)"""
    f = np.ones_like(S)
    for a, b in zip(bounds, bounds[1:]):
        m = (S >= a) & (S < b)
        u = (S[m] - a) / (b - a)
        f[m] = 1.0 - step * (np.exp(-(u / 0.13) ** 2) + 0.35 * np.exp(-((1 - u) / 0.07) ** 2)) + 0.25 * step * u
    return base * f


# ---------------------------------------------------------------- Krug (Rotationsform)

# Außenprofil (z, r) vom Boden zum Hals: aus Vorder- und Rückansicht abgegriffen
JAR_OUT = [(0.10, 0.0), (0.1015, 0.05), (0.107, 0.11), (0.118, 0.17), (0.135, 0.23), (0.16, 0.285), (0.20, 0.345),
           (0.26, 0.405), (0.33, 0.455), (0.41, 0.494), (0.49, 0.515), (0.57, 0.522), (0.65, 0.516), (0.73, 0.500),
           (0.81, 0.48), (0.89, 0.458), (0.97, 0.432), (1.04, 0.400), (1.10, 0.366), (1.15, 0.338), (1.19, 0.322),
           (1.225, 0.317), (1.250, 0.316)]
JAR_TOP = [(1.2545, 0.312), (1.2565, 0.304), (1.257, 0.294), (1.2555, 0.286)]     # Oberkante unter der Lippe
JAR_IN = [(1.25, 0.281), (1.23, 0.276), (1.19, 0.262), (1.155, 0.232), (1.13, 0.18), (1.116, 0.11), (1.112, 0.05)]
MULDE_POLE = (1.111, 0.0)
LIP = dict(r0=0.283, r1=0.362, z0=1.2595, z1=1.368, rc=0.024)      # Goldlippe: innen, außen, unten, oben, Rundung

_pz = catmull([Vector((r, z, 0)) for z, r in JAR_OUT], 4)
PZ = np.array([p.y for p in _pz]); PR = np.array([p.x for p in _pz])

# Bauchbandagen (c0, c1, s1, c2, s2) für z(φ) = c0 + c1·cos φ + s1·sin φ + c2·cos 2φ + s2·sin 2φ, aus Vorder-,
# Seiten- und Rückansicht: A vorn waagrecht unter den Augen, hinten schräg (links hoch); B vorn tiefer, rechts (+x) hoch, links (−x) tief unter der Armwurzel, hinten
# kreuzen sich beide in der Mitte, vorn rechts kreuzt B über A
BAND_A = (0.86, -0.042, 0.0, 0.0, -0.03)
BAND_B = (0.705, 0.26, 0.07, -0.08, 0.0)
EYE_X, EYE_Z, EYE_W = 0.176, 1.085, 0.113        # Augenmitte (seitlich, Höhe), halbe Augenbreite


def jar_r(z):
    return float(np.interp(z, PZ, PR))


def jar_pt(phi, z, r=None):
    r = jar_r(z) if r is None else r
    return Vector((r * math.cos(phi), r * math.sin(phi), z))


def jar_n(phi, z):
    dr = (jar_r(z + 1e-3) - jar_r(z - 1e-3)) / 2e-3
    return Vector((math.cos(phi), math.sin(phi), -dr)).normalized()


def eye_top(a):
    return 0.047 * a + 0.022 * max(0.0, 1 - a * a) ** 0.8


def eye_bot(a):
    return 0.047 * a - 0.12 * max(0.0, 1 - a * a) ** 0.62


def eye_phi(s):
    return -math.pi / 2 + s * math.asin(EYE_X / jar_r(EYE_Z))


def eye_local(co, s):
    """Lage eines Punktes zum Auge der Seite s: u waagrecht nach außen (Bogenlänge), v senkrecht"""
    phi = math.atan2(co.y, co.x)
    d = (phi - eye_phi(s) + math.pi) % (2 * math.pi) - math.pi
    return s * d * jar_r(co.z), co.z - EYE_Z


def eye_dist(u, v, grow=0.0):
    a = max(-1.0, min(1.0, u / EYE_W))
    du = max(abs(u) - EYE_W - grow, 0.0)
    dv = max(v - eye_top(a) - grow, eye_bot(a) - grow - v, 0.0)
    return math.hypot(du, dv)


def face_relief(co):
    """Eindrückung der Augenmulden und kleine Brauenwülste darüber (nach außen positiv)"""
    h = 0.0
    for s in (1, -1):
        u, v = eye_local(co, s)
        if abs(u) > 0.3 or abs(v) > 0.3:
            continue
        h -= 0.017 * (1 - smooth((eye_dist(u, v) - 0.03) / 0.035))
        a = max(-1.15, min(1.1, u / EYE_W))
        fade = 1 - smooth((abs(u / EYE_W) - 1.0) / 0.25)
        h += 0.011 * math.exp(-((v - eye_top(a) - 0.045) / 0.02) ** 2) * fade
    return h


def jar(M, segs=RES(96, 56)):
    """Krug mit Hals und geschlossener Innenmulde aus einem Drehprofil; Augenmulden eingedrückt"""
    out = catmull([Vector((r, z, 0)) for z, r in JAR_OUT[1:]], RES(3, 2))
    prof = [(p.x, p.y, 0) for p in out] + [(r, z, 0) for z, r in JAR_TOP] + \
           [(p.x, p.y, 1) for p in catmull([Vector((r, z, 0)) for z, r in JAR_IN], 3)]
    rows = []
    for r, z, part in prof:
        rows.append([Vector((r * math.cos(2 * math.pi * k / segs), r * math.sin(2 * math.pi * k / segs), z)) for k in range(segs)])
    o = grid_obj("Krug", rows, wrap_v=True, cap0=(0, 0, JAR_OUT[0][0]), cap1=(0, 0, MULDE_POLE[0]))
    give(o, M["krug"], M["mulde"])
    z_in = JAR_IN[0][0] + 0.004
    for p in o.data.polygons:                        # Innenmulde dunkel (Flächen innerhalb der Oberkante)
        c = p.center
        if c.z > 1.1 and math.hypot(c.x, c.y) < 0.2875 and c.z < z_in + 0.01:
            p.material_index = 1
    for v in o.data.vertices:                        # Gesicht: Augenmulden und Brauen
        co = v.co
        if co.y < -0.1 and 0.8 < co.z < 1.25:
            h = face_relief(co)
            if h != 0.0:
                v.co = co + jar_n(math.atan2(co.y, co.x), co.z) * h
    o.data.update()
    return o


def lip(M, segs=RES(96, 48)):
    """Goldlippe: Ring mit rundem Rechteckquerschnitt"""
    L = LIP; rc = L["rc"]
    loop = []
    corners = [((L["r1"] - rc, L["z0"] + rc), -90), ((L["r1"] - rc, L["z1"] - rc), 0),
               ((L["r0"] + rc, L["z1"] - rc), 90), ((L["r0"] + rc, L["z0"] + rc), 180)]
    for (cr, cz), a0 in corners:
        for k in range(RES(5, 3)):
            a = math.radians(a0 + 90 * k / RES(4, 2))
            loop.append((cr + rc * math.cos(a), cz + rc * math.sin(a)))
    rows = [[Vector((r * math.cos(2 * math.pi * k / segs), r * math.sin(2 * math.pi * k / segs), z)) for r, z in loop] for k in range(segs)]
    o = grid_obj("Lippe", rows, wrap_u=True, wrap_v=True)
    return give(o, M["gold"])


# ---------------------------------------------------------------- Augen (in den Mulden)

def eye_parts(jar_obj):
    eye_m = look("Krug_Augen", (1.0, 0.88, 0.25), rough=0.4, emit=(1.0, 0.82, 0.16), strength=2.4)
    rim_m = look("Krug_Augenrand", (1.0, 0.48, 0.08), rough=0.5, emit=(1.0, 0.4, 0.04), strength=1.2)
    bvh = BVHTree.FromObject(jar_obj, bpy.context.evaluated_depsgraph_get())
    out = []
    for s in (1, -1):
        for nm, grow, off, mat in (("Augenrand", 0.013, 0.008, rim_m), ("Auge", 0.0, 0.0115, eye_m)):
            n = 14
            ring = [(EYE_W * (-1 + 2 * k / n), eye_top(-1 + 2 * k / n)) for k in range(n + 1)] + \
                   [(EYE_W * (1 - 2 * k / n), eye_bot(1 - 2 * k / n)) for k in range(1, n)]
            cu, cv = 0.0, -0.035
            rows = []
            for t in (1.0, 0.86, 0.72, 0.58, 0.44, 0.3, 0.16):
                row = []
                for u, v in ring:
                    du, dv = u - cu, v - cv
                    ln = math.hypot(du, dv)
                    uu = cu + du * t + (du / ln) * grow * t; vv = cv + dv * t + (dv / ln) * grow * t
                    phi = eye_phi(s) + s * uu / jar_r(EYE_Z + vv)
                    z = EYE_Z + vv
                    d = Vector((math.cos(phi), math.sin(phi), 0.0))
                    o_ = Vector((0, 0, z)) + d * 0.8
                    hit, nrm, _i, _d = bvh.ray_cast(o_, -d, 1.0)
                    row.append(hit + nrm * off)
                rows.append(row)
            c = sum(rows[-1], Vector()) / len(rows[-1])
            cap = c + Vector((c.x, c.y, 0)).normalized() * 0.001
            o = grid_obj("%s_%s" % (nm, "L" if s > 0 else "R"), rows, wrap_v=True, cap1=cap, out=(0, -1, 0))
            out.append(give(o, mat))
    return out


# ---------------------------------------------------------------- Bauchbandagen

def shift_w(a, d):
    """quer zur Binde verschieben, am Rand den Randwert wiederholen"""
    r = np.roll(a, d, axis=1)
    if d > 0:
        r[:, :d] = a[:, :1]
    elif d < 0:
        r[:, d:] = a[:, -1:]
    return r


def band(name, coef, hw, T, mat, under=None, nphi=RES(168, 96), ncs=RES(12, 8), seed=0):
    """Binde als geschlossener flacher Ring um den Krug; Mittellinie in der Höhe z(φ) = c0 + c1·cos φ + s1·sin φ +
    c2·cos 2φ + s2·sin 2φ (φ = 0 rechts bei +x, −90° vorn), halbe Breite hw, Stärke T. under: Objekte, über die diese Binde weich
    gelegt wird (Abstand GAP über deren Oberseite)"""
    c0, c1, s1, c2, s2 = coef
    phis = [2 * math.pi * i / nphi for i in range(nphi)]
    zcen = [c0 + c1 * math.cos(p) + s1 * math.sin(p) + c2 * math.cos(2 * p) + s2 * math.sin(2 * p) for p in phis]
    hws = [hw * (1 + 0.05 * math.sin(3 * p + seed) + 0.03 * math.sin(7 * p + 2 * seed)) for p in phis]
    Q = np.linspace(-1.25, 1.25, 21)
    lift = np.zeros((nphi, len(Q)))
    if under:
        trees = []
        for u in under:
            me = u.data
            trees.append(BVHTree.FromPolygons([v.co.copy() for v in me.vertices], [tuple(pl.vertices) for pl in me.polygons]))
        for i, p in enumerate(phis):
            for q, wf in enumerate(Q):
                z = zcen[i] + wf * hws[i]
                S = jar_pt(p, z); n = jar_n(p, z)
                best = 0.0
                for tr in trees:
                    hit = tr.ray_cast(S + n * 0.25, -n, 0.3)
                    if hit[0] is not None:
                        best = max(best, (hit[0] - S).dot(n) + GAP)
                lift[i, q] = best
        raw = lift.copy()
        k = 5                                            # weich auf- und absteigen (entlang), über die Breite steif
        mx = np.max(np.stack([np.roll(raw, d, axis=0) for d in range(-k, k + 1)]), axis=0)
        mx = np.max(np.stack([shift_w(mx, d) for d in range(-2, 3)]), axis=0)
        bl = mx.copy()
        for _ in range(6):
            bl = (np.roll(bl, 1, 0) + np.roll(bl, -1, 0) + 2 * bl) / 4
            bl[:, 1:-1] = (bl[:, :-2] + bl[:, 2:] + 2 * bl[:, 1:-1]) / 4
        lift = np.maximum(bl, raw)
    rows = []
    cs = []
    for k in range(ncs):
        a = 2 * math.pi * k / ncs
        c, s_ = math.cos(a), math.sin(a)
        cs.append((math.copysign(abs(c) ** 0.45, c), 0.5 + 0.5 * math.copysign(abs(s_) ** 0.5, s_)))
    for i, p in enumerate(phis):
        row = []
        for wf, hf in cs:
            z = zcen[i] + wf * hws[i]
            S = jar_pt(p, z); n = jar_n(p, z)
            row.append(S + n * (GAP + float(np.interp(wf, Q, lift[i])) + T * hf))
        rows.append(row)
    o = grid_obj(name, rows, wrap_u=True, wrap_v=True)
    return give(o, mat)


# ---------------------------------------------------------------- Flügel

def sweep_y(x):
    """Tiefe der Flügelebene: innen (Wurzel bis Knick) um PFEIL_INNEN, außen (Knick bis Spitze) um PFEIL nach
    hinten gepfeilt, weich ineinander übergehend"""
    ax = abs(x)
    a = max(0.0, ax - 0.33)
    t = smooth((ax - 0.62) / 0.4)
    k = math.tan(math.radians(PFEIL_INNEN)) * (1 - t) + math.tan(math.radians(PFEIL)) * t
    return 0.18 + a * k

# Bogen des rechten Flügels (x, z) von der Wurzel im Krugrücken hoch zum Knick und hinaus zur Spitze
BOW_XZ = [(0.22, 1.10), (0.36, 1.15), (0.50, 1.23), (0.60, 1.37), (0.67, 1.55), (0.745, 1.665), (0.84, 1.70),
          (1.00, 1.675), (1.20, 1.595), (1.38, 1.465), (1.515, 1.315), (1.585, 1.165)]
BOW_R = [(0.0, 0.088), (0.13, 0.09), (0.45, 0.088), (0.62, 0.082), (0.76, 0.072), (0.84, 0.062), (0.92, 0.04), (1.0, 0.012)]
BOW_WRAPS = [0.13, 0.245, 0.36, 0.475, 0.585, 0.69, 0.79]      # sieben dicke Wickelstücke, Spitze glatt
# Unterkante der Flughaut: von der Spitze über zwei Zipfel zum Körper; Zugpunkte ziehen die Bögen nach oben
TIP = (1.585, 1.165)
# drei Rippen der Flughaut (von, bis) in der Flügelebene (x, z): zu Zipfel A, Zipfel B und zur Spitze
ZIPF_A = (1.18, 0.80)
ZIPF_B = (0.665, 0.745)
BODY_ATT = (0.28, 1.13)
KNICK = (0.80, 1.66)
RIBS = [(KNICK, ZIPF_A), (KNICK, ZIPF_B), ((0.98, 1.585), (1.47, 1.20))]


def bow_line(side):
    C = catmull([Vector((x * side, sweep_y(x), z)) for x, z in BOW_XZ], 8)
    return resample(C, RES(0.013, 0.024))


def bow(M, side):
    C = bow_line(side)
    S = np.linspace(0, 1, len(C))
    R = np.interp(S, [a for a, _ in BOW_R], [b for _, b in BOW_R])
    R = wraps_profile(S, R, BOW_WRAPS + [0.875], step=0.17)
    o = sweep_tube("Bogen_%s" % ("L" if side > 0 else "R"), C, list(R), segs=RES(14, 9), up=(0, -1, 0), tip=0.012)
    return give(o, M["bandage"])


def membrane(M, side):
    """Flughaut: Fächer von einem Punkt unter dem Knick zum Rand (Bogen oben, drei Bögen unten), leicht nach hinten
    gewölbt, zwei Falten vom Knick zu den Zipfeln; Wandstärke nach hinten, Kanten rund"""
    hub = Vector((0.86, 1.36))
    Cb = [Vector((abs(p.x), p.z)) for p in bow_line(1)]
    # Randlinie: Körper → Wurzel → am Bogen hoch → Knick → Spitze (Bogenmitte), dann frei: Spitze → A → B → Körper
    i0 = next(i for i, p in enumerate(Cb) if p.x > 0.26)
    # Haut am Bogen etwas hinter die Bogenmitte (zur Nabe hin) setzen, damit sie beim Schlag nicht heraustritt
    upper = [q + (hub - q).normalized() * 0.022 for q in Cb[i0:-3:RES(2, 2)]]
    V = lambda t: Vector(t)
    free = quad_bezier(V(TIP), V((1.37, 1.17)), V(ZIPF_A), n=12) + quad_bezier(V(ZIPF_A), V((0.93, 1.03)), V(ZIPF_B), n=12) + \
        quad_bezier(V(ZIPF_B), V((0.50, 1.10)), V(BODY_ATT), n=10) + quad_bezier(V(BODY_ATT), V((0.24, 1.13)), upper[0], n=4)
    rim = upper + free
    nr = len(rim)
    on_bow = [True] * len(upper) + [False] * len(free)
    rings = RES(10, 5)
    kn = Vector(KNICK)

    def rib(p, a0, a):
        """Abstand zur Rippe von a0 nach a (in der Fläche) und Lage entlang der Rippe"""
        a0 = Vector(a0); ab = Vector(a) - a0; t = max(0.0, min(1.0, (p - a0).dot(ab) / ab.length_squared))
        return (p - (a0 + ab * t)).length, t

    rows = []
    for r in range(1, rings + 1):
        t = r / rings
        row = []
        for k, q in enumerate(rim):
            p = hub.lerp(q, t)
            y = sweep_y(p.x) + 0.075 * math.sin(math.pi * t) * (0.6 if on_bow[k] else 1.0)
            if not on_bow[k]:
                y -= 0.03 * t ** 3                                    # freie Kante biegt sich leicht nach vorn
            for a0, a in RIBS:
                d, tt = rib(p, a0, a)
                y -= 0.085 * math.exp(-(d / 0.05) ** 2) * math.sin(math.pi * min(1.0, tt * 1.05)) ** 0.5     # am Bogen flach, keine Kerbe
            if on_bow[k] and t > 0.999:
                y = sweep_y(p.x) + 0.004
            row.append(Vector((p.x * side, y, p.y)))
        rows.append(row)
    hub3 = Vector((hub.x * side, sweep_y(hub.x) + 0.0, hub.y))
    bm = bmesh.new()
    hv = bm.verts.new(hub3)
    G = [[bm.verts.new(v) for v in row] for row in rows]
    for k in range(nr):
        k2 = (k + 1) % nr
        bm.faces.new([hv, G[0][k], G[0][k2]])
        for r in range(rings - 1):
            bm.faces.new([G[r][k], G[r + 1][k], G[r + 1][k2], G[r][k2]])
    _outward(bm, (0, -1, 0))
    o = finish("Membran_%s" % ("L" if side > 0 else "R"), bm, smooth=True)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = 0.026; md.offset = -1.0; apply_mod(o, md)
    md = o.modifiers.new("Fase", 'BEVEL'); md.width = 0.009; md.segments = 2; md.limit_method = 'ANGLE'; md.angle_limit = RAD(50)
    apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return give(o, M["membran"])


# ---------------------------------------------------------------- Greifarme

# Wurzel so stark wie es die Binden beim Ausholen erlauben (A rechts oben, B links unten), dick wird der Arm erst im Bogen
ARM_PTS = [(0.36, -0.06, 0.60), (0.53, -0.115, 0.59), (0.71, -0.18, 0.55), (0.82, -0.25, 0.42), (0.80, -0.32, 0.285),
           (0.74, -0.36, 0.195), (0.655, -0.385, 0.165), (0.58, -0.375, 0.19)]
ARM_R = [(0.0, 0.112), (0.14, 0.115), (0.28, 0.145), (0.42, 0.172), (0.55, 0.172), (0.66, 0.155), (0.77, 0.126), (0.87, 0.092), (0.95, 0.058), (1.0, 0.028)]
ARM_WRAPS = [0.15, 0.36, 0.55, 0.72, 0.86]                     # vier dicke Wickelstücke, Haken glatt


def arm_line(side):
    C = catmull([Vector((x * side, y, z)) for x, y, z in ARM_PTS], 8)
    return resample(C, RES(0.009, 0.018))


def grab_arm(M, side):
    C = arm_line(side)
    S = np.linspace(0, 1, len(C))
    R = np.interp(S, [a for a, _ in ARM_R], [b for _, b in ARM_R])
    R = wraps_profile(S, R, ARM_WRAPS, step=0.16)
    o = sweep_tube("Arm_%s" % ("L" if side > 0 else "R"), C, list(R), segs=RES(16, 10), up=(0, 0, 1), tip=0.014)
    return give(o, M["bandage_hi"])


# ---------------------------------------------------------------- Gewichte

WING = {1: ("Bone_001", "Bone_031", "Bone_030", "Bone_029", "Bone_028", "Bone_027"),
        -1: ("Bone_001", "Bone_026", "Bone_025", "Bone_024", "Bone_023", "Bone_022")}
NODES = (0.40, 0.56, 0.84, 1.2, 1.47, 1.6)
ARMB = {1: ("Bone_001", "Bone_021", "Bone_019"), -1: ("Bone_001", "Bone_017", "Bone_015")}


def wing_w(co):
    names = WING[1 if co.x > 0 else -1]
    ax = abs(co.x)
    if ax <= NODES[0]:
        return {names[0]: 1.0}
    for i in range(len(NODES) - 1):
        if ax <= NODES[i + 1]:
            t = smooth((ax - NODES[i]) / (NODES[i + 1] - NODES[i]))
            return {names[i]: 1 - t, names[i + 1]: t}
    return {names[-1]: 1.0}


def arm_weights(side):
    C = arm_line(side)
    S = np.linspace(0, 1, len(C))
    kd = __import__("mathutils").kdtree.KDTree(len(C))
    for i, c in enumerate(C):
        kd.insert(c, i)
    kd.balance()
    b0, b1, b2 = ARMB[side]

    def f(co):
        s = S[kd.find(co)[1]]
        a = smooth((s - 0.08) / 0.1)                 # Wurzel am Körper
        h = smooth((s - 0.6) / 0.14)                 # Haken weich zum unteren Gelenk
        return {k: v for k, v in ((b0, 1 - a), (b1, a * (1 - h)), (b2, a * h)) if v > 1e-4}
    return f


# ---------------------------------------------------------------- Lagenprüfung

# Teile, die bewusst in einem anderen stecken: (Teil, Unterlage, Grund)
ANBAU = [("Bogen", "Krug", "Flügelwurzel steckt im Krugrücken"),
         ("Membran", "Krug", "Flughaut innen am Krug eingenäht"),
         ("Membran", "Bogen", "Flughaut im Flügelbogen eingenäht"),
         ("Arm", "Krug", "Greifarm-Wurzel steckt im Krug"),
         ("Fassung", "Krug", "Rückplatte der Fassung steckt im Krug"),
         ("Fassung", "Fassung", "Fassung in sich (Rahmen, Platte, Stein)")]


def anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            return why
    return None


def layer_report(objs, label="Ruhe"):
    where = {}
    res = overlaps(objs, where=where)
    lage = anb = 0
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = anbau(a, b)
        if why:
            anb += n
        else:
            lage += n
        print("LAGE %-6s %-8s %-18s %-18s %5d %s %s" % (label, "anbau" if why else "SCHNITT", a, b, n, why or "",
                                                       tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Schnitte zwischen Lagen %d, gewollter Anbau %d" % (label, lage, anb))
    return res


def motion_report(objs, arm, rest):
    """alle Teile vorübergehend ans Skelett; je Bild von Fly und Attack die Schnitte zählen. Gemeldet: Schnitte
    zwischen Teilen, die keine gewollte Verbindung sind, und Anbau-Paare, deren Zahl über der Ruhe liegt."""
    for o in objs:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    sc = bpy.context.scene
    ad = arm.animation_data or arm.animation_data_create()
    saved = ad.action
    arm.data.pose_position = 'POSE'
    summary = []
    for act in sorted(bpy.data.actions, key=lambda a: a.name):
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        for f in range(a0, a1 + 1, 2):
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = overlaps(objs, dg, where=where)
            bad = {k: n for k, n in res.items() if not anbau(*k)}
            grow = {k: n - rest.get(k, 0) for k, n in res.items() if anbau(*k) and n > rest.get(k, 0) + 2}
            print("BEWEGUNG %-16s Bild %3d: Schnitte %d, Anbau über Ruhe %d" % (act.name, f, sum(bad.values()), sum(grow.values())))
            for (a, b), n in sorted(list(bad.items()) + list(grow.items()), key=lambda kv: -kv[1])[:6]:
                print("   SCHNITT %-18s %-18s %4d %s" % (a, b, n, tuple(round(x, 2) for x in where[(a, b)])))
            summary.append((act.name, f, sum(bad.values()), sum(grow.values())))
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in objs:
        o.modifiers.remove(o.modifiers["Probe"])
    bpy.context.view_layer.update()
    return summary


# ---------------------------------------------------------------- Bemalung je Ecke

def seg_d(q, a, b):
    a = Vector(a); b = Vector(b); ab = b - a
    t = max(0.0, min(1.0, (q - a).dot(ab) / ab.length_squared))
    return (q - (a + ab * t)).length


# feine Risse im Ton unten am Krug: Linien in (Winkel φ, Höhe z), vorne um den Stein herum
CRACKS = [[(-1.05, 0.50), (-1.12, 0.40), (-1.06, 0.31), (-1.15, 0.22)],
          [(-2.05, 0.46), (-1.98, 0.36), (-2.06, 0.27)],
          [(-0.45, 0.33), (-0.38, 0.25), (-0.46, 0.17)],
          [(0.6, 0.45), (0.68, 0.35), (0.6, 0.26)],
          [(2.5, 0.42), (2.42, 0.32), (2.5, 0.22)],
          [(-2.75, 0.38), (-2.68, 0.28)]]


def paint(P, N, col, name):
    """Gesichtsfeld des Krugs dunkler, kleiner Riss über der Nase, Augenmulden innen dunkel"""
    co = Vector(P)
    if name == "Membran":
        q = Vector((abs(co.x), co.z))
        d = min(seg_d(q, a0, a) for a0, a in RIBS)
        return col * (0.72 + 0.28 * math.exp(-(d / 0.07) ** 2))
    if name != "Krug":
        return col
    col = col * (1 - 0.4 * (1 - smooth((co.z - 0.12) / 0.5)))           # Unterseite dunkler
    phi = math.atan2(co.y, co.x)
    r = max(0.05, jar_r(co.z))
    dc = 9.0
    for cr in CRACKS:
        for (p0, z0), (p1, z1) in zip(cr, cr[1:]):
            a = Vector((p0 * r, z0)); b = Vector((p1 * r, z1))
            q = Vector((((phi - p0 + math.pi) % (2 * math.pi) - math.pi + p0) * r, co.z))
            dc = min(dc, seg_d(q, a, b))
    crack = 1 - smooth((dc - 0.004) / 0.008)
    col = col * (1 - 0.55 * crack)
    if co.y > -0.05 or co.z < 0.86 or co.z > 1.24:
        return col
    k = 0.0
    for s in (1, -1):
        u, v = eye_local(co, s)
        d = eye_dist(u, v)
        k = max(k, 0.6 * (1 - smooth((d - 0.015) / 0.08)))
    # breites Gesichtsfeld zwischen den Augen bis zur Binde
    phi = math.atan2(co.y, co.x)
    da = abs((phi + math.pi / 2 + math.pi) % (2 * math.pi) - math.pi)
    k = max(k, 0.42 * (1 - smooth((da - 0.5) / 0.3)) * (1 - smooth((co.z - 1.13) / 0.06)))
    # Riss über der Nase: kurzer Strich mit zwei Ästen
    q = Vector((co.x, co.z))
    d = min(seg_d(q, (0.0, 1.075), (0.004, 1.115)), seg_d(q, (0.004, 1.115), (-0.022, 1.142)), seg_d(q, (0.004, 1.115), (0.03, 1.138)))
    crack = 1 - smooth((d - 0.003) / 0.006)
    col = col * (1 - 0.45 * k)
    col = col * (1 - 0.6 * crack) + np.asarray((0.12, 0.06, 0.04), np.float32) * 0.6 * crack
    return col


# ---------------------------------------------------------------- Ablauf

@variante("wueste_krugflatterer", "tentakler")
def krugflatterer(arm, body):
    remove_body(body)
    M = krug_tones()
    J = jar(M)
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        parts = [J, lip(M)] + [bow(M, s) for s in (1, -1)] + [membrane(M, s) for s in (1, -1)] + [grab_arm(M, s) for s in (1, -1)]
        for o in parts:
            give(o, grey)
        g = join_parts(parts, "Krugflatterer")
        tag(g, lambda co: {"Bone_001": 1.0}); bind_tagged(g, arm, "Bone_001")
        return
    L = lip(M)
    eyes = eye_parts(J)
    A = band("BindeA", BAND_A, 0.088, 0.042, M["bandage"], seed=0)
    B = band("BindeB", BAND_B, 0.088, 0.042, M["bandage_hi"], under=[A], seed=2)
    # Lapisfassung vorn unter Binde B (Mitte auf der Krugwand)
    fz, fphi = 0.44, -math.pi / 2 + 0.05
    P = jar_pt(fphi, fz); Nn = jar_n(fphi, fz)
    fass = setting("Fassung", P, Nn, Vector((0, 0, 1)), 0.15, 0.158, 0.088, 0.094, M, depth=0.06)
    wings = []
    for s in (1, -1):
        wings += [bow(M, s), membrane(M, s)]
    arms = [grab_arm(M, s) for s in (1, -1)]
    body_parts = [J, L, A, B] + fass
    for o in body_parts + eyes:
        rigid([o], "Bone_001")
    for o in wings:
        tag(o, wing_w)
    for o, s in zip(arms, (1, -1)):
        tag(o, arm_weights(s))
    allp = body_parts + eyes + wings + arms
    rest = layer_report(allp)
    if os.environ.get("KRUG_PRUEFEN"):
        motion_report(allp, arm, rest)
    for o in allp:
        o.data.calc_loop_triangles()
        print("TEIL %-20s %6d" % (o.name, len(o.data.loop_triangles)))
    toned = [o for o in allp if not o.name.startswith(("Auge", "Augenrand"))]
    g = join_parts(toned, "Krugflatterer")
    bake_tones(g, light_top=0.06, seed=23, ao_dist=0.14, extra=paint)
    g = join_final(g, eyes, "Krugflatterer")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "Bone_001")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)   # glTF: höchstens 4 Knochen je Punkt
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("KRUGFLATTERER", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)
