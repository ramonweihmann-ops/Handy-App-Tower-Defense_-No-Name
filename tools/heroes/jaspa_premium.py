# Jaspa (Wunsch 06.12.2026): Kristallsammlerin mit Splitterarmbrust, nachgebaut nach Vorlage_Raw/Jaspa_v1.
# 01_JASPA_VORN_ARMBRUST.png ist verbindlich für Gesicht, Proportionen und Farben, 02_JASPA_RUECKEN_SPIELANSICHT_DETAILS.png
# für Rücken und Seitenregeln (BLENDER_BAUANLEITUNG.md, ABNAHME.md). Aufruf:
#   blender -b -P tools/heroes/jaspa_premium.py -- jaspa <ziel.glb>
# Umgebung STUFE=form: Figur mit einer festen Farbe je Teil statt Bemalung (Formprüfung gegen die Vorlage);
# BLEND=<datei>: zusätzlich die bearbeitbare .blend speichern.
# Figur 2,0 hoch, Füße auf z = 0, Blick nach -Y, links der Figur ist +X. „Links/rechts“ meint immer Jaspas Körperseite:
# Kristallpolster mit genau drei Kristallen auf der LINKEN Schulter (+X); Haarspange und lange vordere Haarpartie RECHTS (-X);
# drei Röhrchen vorn an der RECHTEN Hüfte; Kristallkappen nur auf den Zehen; Rücken ruhig (keine Taschen, keine Gurte).
# Aufbau wie beim Biker: Rumpf mit Hemd, Hals und Hose ist eine Haut; die kurze rote Jacke ist eine eigene Schale darüber;
# Ärmel, Unterarme und Hände sind eigene Teile; Kopf mit Haaren, Brille und Gesicht ist starr.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *

STUFE = os.environ.get("STUFE", "voll")
V = lambda p: Vector(p)
side = lambda p, s: Vector((p[0] * s, p[1], p[2]))

# ---------------------------------------------------------------- Maße (an der Vorderansicht abgelesen: 622 Bildpunkte je Einheit)
# Haar oben 2,0 · Brille 1,84–1,94 · Brauen 1,62–1,67 · Augen 1,52–1,62 · Mund 1,47 · Kinn 1,415 · Schultern 1,27 ·
# Brustschnallen 1,24 · Ärmelaufschlag 1,06–1,17 · Jackensaum 0,9 · Gürtel 0,82–0,89 · Kniepolster 0,42–0,6 ·
# Stiefelstulpe 0,24–0,38 · Sohle 0–0,07
HC = V((0.0, 0.0, 1.665))                       # Schädelmitte
SKULL = (0.235, 0.232, 0.25)
J = dict(hips=(0, 0, 0.78), spine=(0, 0, 0.92), chest=(0, 0, 1.07), neck=(0, 0.005, 1.34), head=(0, 0.005, 1.43), top=(0, 0.005, 2.0),
         clav=(0.06, 0, 1.27), shoulder=(0.225, 0, 1.265), elbow=(0.33, 0.01, 1.03), wrist=(0.43, 0, 0.79), palm=(0.47, -0.01, 0.7),
         hip=(0.11, 0, 0.74), knee=(0.145, -0.01, 0.47), ankle=(0.18, 0, 0.2), toe=(0.2, -0.3, 0.05))
HAND_K = 1.2
HEM_Z = 0.905                                   # Saum der kurzen Jacke, knapp über dem Gürtel
BELT_Z = 0.855
SLEEVE_END = 0.165                              # roter Ärmel endet so weit die Oberarmachse hinab, darunter der dicke Aufschlag

T_SKIN, T_SHIRT, T_PANTS, T_JACKET, T_CREAM, T_HAIR, T_LEATHER, T_BOOT, T_SOLE, T_BRASS, T_CYAN, T_PINK, T_LENS, T_BROW, \
    T_WOOD, T_STRING, T_GLASS, T_DARK = range(18)
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_WEAPON = range(5)
T_EYE, T_MOUTHD = 30, 31                        # eigene Materialien (Augen, Mund), werden nach der Bemalung angefügt

FLAT = {T_SKIN: (1.0, 0.78, 0.62), T_SHIRT: (0.97, 0.9, 0.78), T_PANTS: (0.3, 0.3, 0.46), T_JACKET: (0.78, 0.24, 0.22),
        T_CREAM: (0.95, 0.86, 0.7), T_HAIR: (0.95, 0.45, 0.58), T_LEATHER: (0.48, 0.27, 0.17), T_BOOT: (0.55, 0.3, 0.2),
        T_SOLE: (0.33, 0.17, 0.11), T_BRASS: (0.9, 0.66, 0.24), T_CYAN: (0.4, 0.88, 0.95), T_PINK: (0.95, 0.52, 0.68),
        T_LENS: (0.9, 0.4, 0.6), T_BROW: (0.25, 0.13, 0.09), T_WOOD: (0.42, 0.22, 0.14), T_STRING: (0.95, 0.88, 0.72),
        T_GLASS: (0.55, 0.92, 0.97), T_DARK: (0.16, 0.1, 0.12)}

# ---------------------------------------------------------------- kleine Bausteine

def frame_of(n, up=(0, 0, 1)):
    """Achsen (u, v, n) zu einer Flächenrichtung n; v zeigt möglichst nach up"""
    n = V(n).normalized(); up = V(up)
    if abs(up.dot(n)) > 0.95:
        up = V((0, 1, 0))
    v = (up - n * up.dot(n)).normalized(); u = v.cross(n)
    return u, v, n

def ellip(name, c, radii, axes=None, segs=(20, 12), smooth=True):
    """Ellipsoid mit Halbachsen radii entlang der Achsen axes (Spalten u, v, w; sonst Welt)"""
    o = sphere(name, (0, 0, 0), 1.0, segs=segs)
    A = Matrix(axes).transposed() if axes is not None else Matrix.Identity(3)
    M = (A @ Matrix.Diagonal(V(radii))).to_4x4(); M.translation = V(c)
    o.data.transform(M); o.data.update()
    for p in o.data.polygons:
        p.use_smooth = smooth
    return o

def drum(name, c, axis, R, h, bevel=0.012, n=22, R2=None):
    """kurzer runder Zylinder mit weich gerundeten Kanten (Ärmelaufschlag, Stiefelstulpe, Handschuhbund, Röhrchen);
    h = halbe Höhe, R2 = Halbmesser am Ende in Achsrichtung"""
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=n, radius1=R, radius2=R2 if R2 else R, depth=2 * h)
    o = finish(name, bm)
    if bevel > 0:
        md = o.modifiers.new("Rund", 'BEVEL'); md.width = bevel; md.segments = 3; md.limit_method = 'ANGLE'; apply_mod(o, md)
    M = V((0, 0, 1)).rotation_difference(V(axis).normalized()).to_matrix().to_4x4(); M.translation = V(c)
    o.data.transform(M); o.data.update()
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def oriented_box(name, c, axes, half, r, segs=3):
    """runder Kasten mit eigenen Achsen (Spalten u, v, w)"""
    o = rounded_box(name, (0, 0, 0), half, r, None, segs)
    M = Matrix(axes).transposed().to_4x4(); M.translation = V(c)
    o.data.transform(M); o.data.update()
    return o

def prism(name, base, d, h, r, tip=1.0, sides=6, twist=0.0, sink=0.03, both=False):
    """kurzes breites Kristallprisma mit wenigen großen Facetten und stumpfer Spitze; der Fuß steckt sink tief im Träger.
    both: an beiden Enden spitz (Haarspange)."""
    d = V(d).normalized(); u, v, _ = frame_of(d, (0.3, 0.2, 1.0))
    bm = bmesh.new()
    ring = lambda z, rr, a0: [bm.verts.new(V(base) + d * z + (u * math.cos(a0 + k * 2 * math.pi / sides) + v * math.sin(a0 + k * 2 * math.pi / sides)) * rr)
                              for k in range(sides)]
    lo = ring(-sink, r * (0.92 if not both else 1.0), twist); hi = ring(h, r, twist + 0.12)
    top = bm.verts.new(V(base) + d * (h + r * tip) + u * (r * 0.08))
    if both:
        bot = bm.verts.new(V(base) + d * (-sink - r * tip))
        for k in range(sides):
            bm.faces.new([bot, lo[(k + 1) % sides], lo[k]])
    else:
        bm.faces.new(lo[::-1])
    for k in range(sides):
        j = (k + 1) % sides
        bm.faces.new([lo[k], lo[j], hi[j], hi[k]]); bm.faces.new([hi[k], hi[j], top])
    return finish(name, bm, smooth=False)

def star4(name, c, n, up, R, r, depth):
    """vierzackiger Stern (Munition): flache Doppelpyramide mit klaren Facetten; dazu die goldene Mitte"""
    n = V(n).normalized(); up = V(up); up = (up - n * up.dot(n)).normalized(); sd = up.cross(n)
    bm = bmesh.new(); ring = []
    for k in range(8):
        a = k * math.pi / 4; rr = R if k % 2 == 0 else r
        ring.append(bm.verts.new(V(c) + (up * math.cos(a) + sd * math.sin(a)) * rr))
    f = bm.verts.new(V(c) + n * depth); b = bm.verts.new(V(c) - n * depth)
    for k in range(8):
        bm.faces.new([f, ring[k], ring[(k + 1) % 8]]); bm.faces.new([b, ring[(k + 1) % 8], ring[k]])
    star = finish(name, bm, smooth=False)
    mid = ellip(name + "Mitte", c, (r * 0.75, r * 0.75, depth * 0.95), (sd, up, n), segs=(10, 6))
    return star, mid

def rect_loop(c, u, v, a, b, rad, n=6):
    """Umriss eines Rechtecks mit runden Ecken (halbe Seiten a, b; Eckhalbmesser rad) in der Ebene u, v"""
    pts = []
    for cx, cy, a0 in ((a - rad, b - rad, 0), (-a + rad, b - rad, 90), (-a + rad, -b + rad, 180), (a - rad, -b + rad, 270)):
        for k in range(n):
            t = math.radians(a0 + 90 * k / (n - 1))
            pts.append(V(c) + u * (cx + rad * math.cos(t)) + v * (cy + rad * math.sin(t)))
    return pts

def hit_from(bvh, origin, d, lift=0.0):
    hit, n, _, _ = bvh.ray_cast(V(origin), V(d).normalized(), 6.0)
    if hit is None:
        raise RuntimeError("nicht getroffen: %s %s" % (tuple(origin), tuple(d)))
    return hit + n * lift, n

def arm_weights(o, s, top="UpperArm", bottom="ForeArm", width=0.05):
    """Gewichte entlang des Arms: über dem Ellbogen Oberarm, darunter Unterarm, weicher Übergang"""
    sfx = ".L" if s > 0 else ".R"
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    ax = (wr - sh).normalized()
    gu, gf = o.vertex_groups.new(name=top + sfx), o.vertex_groups.new(name=bottom + sfx)
    for v in o.data.vertices:
        t = min(max(((v.co - el).dot(ax) + width) / (2 * width), 0.0), 1.0); w = t * t * (3 - 2 * t)
        if w < 0.999:
            gu.add([v.index], 1 - w, 'REPLACE')
        if w > 0.001:
            gf.add([v.index], w, 'REPLACE')
    return o

# ---------------------------------------------------------------- Rumpf, Hose, Kopf

def body_shape():
    """Rumpf im Hemd, Hals, weite Hose bis in die Stiefelstulpe: eine Haut (die Arme gehören nicht dazu)"""
    parts = [("e", (0, 0, 1.13), (0.2, 0.145, 0.15)), ("e", (0, 0, 0.99), (0.18, 0.135, 0.11)),          # Brust, Taille
             ("e", (0, 0.005, 0.815), (0.205, 0.155, 0.125)),                                            # Becken
             ("c", (0, 0.005, 1.2), (0, 0.005, 1.45), 0.058)]                                            # Hals
    for s in (1, -1):
        parts.append(("e", (0.165 * s, 0, 1.215), (0.095, 0.105, 0.085)))                                # Schulterpartie
        hp, kn, an = side(J["hip"], s), side(J["knee"], s), side(J["ankle"], s)
        parts += [("c", hp + V((0, 0, 0.02)), kn, 0.118), ("c", kn, an + V((0, 0, 0.13)), 0.112),        # weite Hosenbeine
                  ("e", kn + V((0.008 * s, 0.0, -0.09)), (0.128, 0.13, 0.1))]                             # Bausch über der Stulpe
    return blob("Koerper", parts, voxel=0.012, smooth=6)

def head_shape():
    parts = [("e", HC, SKULL), ("e", HC + V((0, -0.035, -0.1)), (0.2, 0.19, 0.155)),                   # Schädel, volle Wangen
             ("e", HC + V((0, -0.222, -0.148)), (0.026, 0.026, 0.024)),                                  # kleine Nase
             ("c", (0, 0.005, 1.3), (0, 0.005, 1.5), 0.058)]                                             # Hals
    return blob("Kopf", parts, voxel=0.01, smooth=6)

# Ohr (wie beim Nerd, kleiner): EAR_A zeigt nach hinten außen, EAR_U nach oben, EAR_N aus der Ohrmuschel heraus
EAR_P0 = HC + Vector((0.198, -0.01, -0.115))
EAR_A = Vector((0.55, 0.835, 0.0)).normalized(); EAR_U = Vector((0.0, 0.0, 1.0)); EAR_N = EAR_A.cross(EAR_U)
EAR_RA, EAR_RZ, EAR_H = 0.042, 0.058, 0.6

def ear_height(rho, th, back=False):
    if back:
        return (-0.006 - 0.012 * (1 - rho * rho)) * EAR_H
    ca, sa = rho * math.cos(th), rho * math.sin(th)
    front = min(max((math.cos(th) + 0.86) / 0.5, 0.0), 1.0)
    lobe = 1.0 - 0.45 * math.exp(-((th + math.pi / 2) / 0.6) ** 2)
    h = 0.012 * (1 - rho ** 4)
    h += 0.03 * front * lobe * math.exp(-((rho - 0.83) / 0.115) ** 2)
    h -= 0.02 * math.exp(-((ca + 0.12) / 0.36) ** 2 - ((sa + 0.08) / 0.42) ** 2)
    h += 0.017 * math.exp(-((rho - 0.5) / 0.09) ** 2) * math.exp(-((th - 0.5) / 0.9) ** 2)
    h += 0.014 * math.exp(-((ca + 0.5) / 0.16) ** 2 - ((sa + 0.12) / 0.24) ** 2)
    h -= 0.045 * min(max((-ca - 0.66) / 0.3, 0.0), 1.0) ** 1.5
    return h * EAR_H

def ear(s, nr=8, nt=22):
    C = EAR_P0 + EAR_A * EAR_RA
    def pt(rho, th, back=False):
        rz = EAR_RZ * (1.0 if math.sin(th) > 0 else 0.86)
        a = rho * EAR_RA * math.cos(th) + 0.006 * rho * max(math.sin(th), 0.0)
        return C + EAR_A * a + EAR_U * (rho * rz * math.sin(th)) + EAR_N * ear_height(rho, th, back)
    bm = bmesh.new(); sides = []
    for back in (False, True):
        mid = bm.verts.new(pt(0.0, 0.0, back)); rings = [[bm.verts.new(pt(i / nr, k * 2 * math.pi / nt, back)) for k in range(nt)] for i in range(1, nr + 1)]
        for k in range(nt):
            bm.faces.new([mid, rings[0][k], rings[0][(k + 1) % nt]])
            for r0, r1 in zip(rings, rings[1:]):
                bm.faces.new([r0[k], r1[k], r1[(k + 1) % nt], r0[(k + 1) % nt]])
        sides.append(rings[-1])
    for k in range(nt):
        bm.faces.new([sides[0][k], sides[1][k], sides[1][(k + 1) % nt], sides[0][(k + 1) % nt]])
    o = finish("Ohr", bm)
    return o if s > 0 else mirror_x(o)

# ---------------------------------------------------------------- Haare: geschlossene Haube, breite gewölbte Strähnen

def spline(c, t):
    n = len(c) - 1; u = min(max(t, 0.0), 1.0) * n; i = min(int(u), n - 1); f = u - i
    p0, p1, p2, p3 = c[max(i - 1, 0)], c[i], c[i + 1], c[min(i + 2, n)]
    return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)

def strand(name, c, W, thick=0.35, root=0.7, peak=0.3, hold=0.45, tip=1.0, n=20, segs=14, sq=2.6, blunt=0.35, center=None):
    """Breite Strähne als gewölbtes, verjüngtes Volumen (wie bei der Fee): Wurzel breit und in der Haube versenkt,
    Rücken gewölbt, zum Ende schmaler, aber stumpf gerundet (blunt: Restbreite am Ende)"""
    HCc = center if center is not None else HC
    frame = []
    for t in np.linspace(0.0, 1.0, n):
        P = spline(c, t); tan = (spline(c, min(t + 0.02, 1.0)) - spline(c, max(t - 0.02, 0.0))).normalized()
        rad = (P - HCc); rad = (rad - tan * rad.dot(tan)).normalized()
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

def keep_largest(g):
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

def dirv(az, el):
    a_, e_ = math.radians(az), math.radians(el)
    return V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_)))

def hair_shape():
    """Rosa asymmetrischer Bob: geschlossene Haube (hinten bis zum Nacken, Ohren frei), darauf breite Strähnen.
    Vorn läuft die große Ponysträhne vom Scheitel links über die Stirn nach rechts und an der rechten Wange hinab bis
    zum Kiefer; hinter dem rechten Ohr stehen zwei Strähnen keck nach außen. Links fällt das Haar glatt bis zum Kiefer,
    hinten links ist es kürzer und liegt enger an, damit die Schulterkristalle aus der Spielkamera frei bleiben.
    Am Hinterkopf laufen sieben breite, gewölbte Bahnen vom Wirbel bis knapp über den Kragen."""
    cap = blob("Haarkappe", [("e", HC + V((0, 0.045, 0.065)), (0.262, 0.265, 0.262)),
                             ("e", HC + V((0, 0.1, -0.075)), (0.236, 0.182, 0.2))], voxel=0.012, smooth=4)
    bvh = BVHTree.FromObject(cap, bpy.context.evaluated_depsgraph_get())
    def pt(az, el, off):                                                              # Punkt auf der Haube plus Abstand
        d = dirv(az, el); hit = bvh.ray_cast(HC + d * 1.5, -d, 1.5)[0]
        return HC + d * (max((hit - HC).length if hit else 0.0, 0.24) + off)
    def sk(az, el, off):                                                              # über dem Schädel (Stirn, Schläfe)
        d = dirv(az, el)
        r = 1.0 / math.sqrt((d.x / SKULL[0]) ** 2 + (d.y / SKULL[1]) ** 2 + (d.z / SKULL[2]) ** 2)
        return HC + d * (r + off)
    back = dict(thick=0.3, root=0.6, peak=0.35, hold=0.62, blunt=0.5, sq=2.2)
    locks = [
        # Pony: große Strähne vom Scheitel links über die Stirn zur rechten Schläfe, dann an der Wange hinab
        strand("Pony", [pt(34, 74, -0.02), pt(12, 62, 0.012), sk(-14, 44, 0.03), sk(-40, 26, 0.034), V((-0.205, -0.128, 1.62)),
                        V((-0.218, -0.11, 1.52)), V((-0.212, -0.1, 1.44))], 0.082, thick=0.36, root=0.45, peak=0.3, hold=0.62, blunt=0.55, sq=2.2, n=26),
        strand("Pony2", [pt(44, 70, -0.02), pt(20, 60, 0.014), sk(-4, 50, 0.032), sk(-26, 40, 0.036)], 0.058, thick=0.34, hold=0.45, blunt=0.45, sq=2.2),
        # links: fällt glatt an der Wange vorbei bis zum Kiefer und über das Ohr
        strand("VornL", [pt(56, 62, -0.02), sk(62, 40, 0.026), V((0.205, -0.085, 1.6)), V((0.214, -0.075, 1.5)), V((0.206, -0.065, 1.435))],
               0.06, thick=0.42, hold=0.6, blunt=0.55, sq=2.2),
        strand("SeiteL", [pt(80, 56, -0.02), pt(92, 30, 0.012), V((0.25, 0.0, 1.56)), V((0.245, 0.02, 1.47))], 0.085, thick=0.36, hold=0.6, blunt=0.55, sq=2.2),
        strand("HintenL", [pt(118, 60, -0.02), pt(126, 28, 0.012), pt(134, -2, 0.014), pt(138, -18, 0.012)], 0.09, **back),
        # rechts: zwei Strähnen hinter dem Ohr stehen nach außen
        strand("FlickR1", [pt(-84, 52, -0.02), pt(-98, 26, 0.012), pt(-110, 6, 0.03), hair_pt(-121, -2, 0.34)], 0.06, thick=0.4, hold=0.4, blunt=0.4, sq=2.2),
        strand("FlickR2", [pt(-108, 46, -0.02), pt(-120, 20, 0.012), pt(-130, 2, 0.03), hair_pt(-142, -8, 0.335)], 0.064, thick=0.4, hold=0.4, blunt=0.4, sq=2.2),
        # Hinterkopf: breite Bahnen vom Wirbel bis knapp über den Kragen
        strand("Rueck1", [pt(150, 70, -0.02), pt(150, 35, 0.01), pt(152, 0, 0.014), pt(152, -30, 0.012), pt(150, -42, 0.006)], 0.1, **back),
        strand("Rueck2", [pt(172, 74, -0.02), pt(170, 38, 0.012), pt(170, 0, 0.016), pt(170, -32, 0.014), pt(169, -45, 0.006)], 0.1, **back),
        strand("Rueck3", [pt(-170, 72, -0.02), pt(-168, 36, 0.012), pt(-166, 0, 0.016), pt(-165, -32, 0.014), pt(-164, -45, 0.006)], 0.1, **back),
        strand("Rueck4", [pt(-148, 68, -0.02), pt(-146, 34, 0.012), pt(-144, 0, 0.014), pt(-143, -30, 0.012), pt(-142, -42, 0.006)], 0.1, **back),
        strand("Rueck5", [pt(-128, 62, -0.02), pt(-130, 30, 0.012), pt(-132, 2, 0.014), pt(-132, -24, 0.012)], 0.09, **back),
        # Scheitel: Volumen von der Stirn nach hinten
        strand("Oben1", [pt(10, 66, -0.02), pt(40, 80, 0.012), pt(130, 82, 0.014), pt(160, 70, 0.0)], 0.1, thick=0.3, hold=0.7, blunt=0.6, sq=2.0),
        strand("Oben2", [pt(-30, 62, -0.02), pt(-60, 76, 0.012), pt(-150, 80, 0.014), pt(-170, 66, 0.0)], 0.1, thick=0.3, hold=0.7, blunt=0.6, sq=2.0),
    ]
    g = join_parts([cap] + locks, "Haare")
    finish_skin(g, 0.009, 1.0, smooth_it=3)
    return keep_largest(g)

def hair_pt(az, el, r):
    return HC + dirv(az, el) * r

# ---------------------------------------------------------------- Gesicht

def face_parts(bvh, eye_m, mouth_m):
    """dunkle, längliche Comicaugen mit kleinem Glanzpunkt, kräftige schräge Brauen (innen tiefer: entschlossen), freches
    Grinsen mit Zahnreihe (eigenes kleines Bild)"""
    eyes, brows = [], []
    def on(x, z, lift):
        hit, n, _, _ = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)
        return hit + n * lift
    for s in (1, -1):
        cx, cz, a, b = 0.09 * s, 1.568, 0.025, 0.046
        bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); uv = {}
        c = bm.verts.new(on(cx, cz, 0.004)); uv[c] = (0.5, 0.5); rings = []; n = 22
        for t in (0.4, 0.75, 1.0):
            ring = []
            for k in range(n):
                ph = k * 2 * math.pi / n
                v = bm.verts.new(on(cx + a * t * math.cos(ph), cz + b * t * math.sin(ph), 0.004 - 0.002 * t))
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
        pts = [on((0.035 + 0.12 * t) * s, 1.622 + 0.05 * t - 0.012 * t * t + (0.004 if s > 0 else 0.0), 0.012) for t in np.linspace(0, 1, 6)]
        brows.append(sweep("Braue%d" % s, pts, [0.013, 0.0165, 0.0165, 0.0155, 0.0135, 0.009], segs=8, flat=0.55))
    # Grinsen: oben fast gerade, unten ein runder Bogen; ihr linker Mundwinkel (+x) sitzt etwas höher (frech)
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); grid = []; nu, nv = 14, 6
    for i in range(nu + 1):
        u = -1 + 2 * i / nu; x = 0.012 + 0.068 * u
        top = 1.478 + 0.011 * max(u, 0.0) ** 1.6 + 0.004 * u * u - 0.003 * (1 - u * u)
        h = 0.038 * (1 - u * u) ** 0.75 + 0.002
        col = []
        for j in range(nv + 1):
            v = j / nv
            p = on(x, top - h * v, 0.003)
            q = bm.verts.new(p); col.append((q, ((u + 1) / 2, 1 - v)))
        grid.append(col)
    for i in range(nu):
        for j in range(nv):
            f = bm.faces.new([grid[i][j][0], grid[i + 1][j][0], grid[i + 1][j + 1][0], grid[i][j + 1][0]])
            for l, (_, uvv) in zip(f.loops, (grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1])):
                l[uvl].uv = uvv
    mouth = give(finish("Mund", bm), mouth_m)
    return eyes, brows, mouth

def eye_material():
    """dunkles Braunschwarz, unten eine Spur wärmer, großer Glanzpunkt oben außen, kleiner unten"""
    n = 96
    ax = np.linspace(-1, 1, n, dtype=np.float32); x, y = np.meshgrid(ax, ax)
    col = np.zeros((n, n, 3), np.float32) + f3((0.12, 0.07, 0.06))
    col = mix(col, (0.26, 0.15, 0.11), 0.55 * smoothstep(0.1, -1.0, y))
    col = mix(col, (0.05, 0.03, 0.03), 0.6 * smoothstep(0.2, 0.95, y))
    col = mix(col, (1.0, 1.0, 1.0), smoothstep(0.3, 0.2, np.hypot((x - 0.28) / 1.05, (y - 0.42) / 1.25)))
    col = mix(col, (1.0, 1.0, 1.0), 0.85 * smoothstep(0.11, 0.07, np.hypot(x + 0.28, y + 0.5)))
    arr = np.ones((n, n, 4), np.float32); arr[..., :3] = col
    m = bpy.data.materials.new("Auge"); m.use_nodes = True
    nt = m.node_tree; pr = nt.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = 0.25
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = new_image("Auge_Farbe", arr)
    nt.links.new(tex.outputs["Color"], pr.inputs["Base Color"])
    return m

def mouth_material():
    """Grinsen: dunkle Mundhöhle, oben eine helle Zahnreihe mit feinen Fugen, unten eine Spur Zunge, Rand dunkel"""
    n = 128
    u = np.linspace(0, 1, n, dtype=np.float32); x, y = np.meshgrid(u, u)          # x quer, y = 1 oben
    v = 1 - y
    col = np.zeros((n, n, 3), np.float32) + f3((0.36, 0.08, 0.1))
    col = mix(col, (0.86, 0.38, 0.42), smoothstep(0.62, 0.95, v) * smoothstep(0.42, 0.15, np.abs(x - 0.52)))
    teeth = smoothstep(0.5, 0.42, v) * smoothstep(0.02, 0.1, v)
    col = mix(col, (0.99, 0.97, 0.94), teeth)
    gaps = smoothstep(0.012, 0.004, np.abs(((x - 0.5) * 7.0 + 0.5) % 1.0 - 0.5) / 7.0) * smoothstep(0.42, 0.2, v) * smoothstep(0.08, 0.2, v)
    col = mix(col, (0.82, 0.76, 0.72), 0.7 * gaps)
    rim = np.maximum(smoothstep(0.09, 0.0, v), np.maximum(smoothstep(0.88, 1.0, v), smoothstep(0.08, 0.0, np.minimum(x, 1 - x))))
    col = mix(col, (0.3, 0.1, 0.08), 0.85 * rim)
    arr = np.ones((n, n, 4), np.float32); arr[..., :3] = col
    m = bpy.data.materials.new("Mund"); m.use_nodes = True
    nt = m.node_tree; pr = nt.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = 0.4
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = new_image("Mund_Farbe", arr)
    nt.links.new(tex.outputs["Color"], pr.inputs["Base Color"])
    return m

# ---------------------------------------------------------------- Brille, Band, Haarspange

GOG_Z = 1.875
def goggles(bvh_hair):
    """Fliegerbrille auf der Stirn: zwei kräftige Messingfassungen mit rosa Gläsern, kurzer Ledersteg, seitlich Messing-
    beschläge, das braune Band läuft flach über das Haar nach hinten (dort tiefer) zur kleinen Messingschnalle"""
    brass, lens, leather = [], [], []
    centers = []
    for s in (1, -1):
        n = V((0.16 * s, -0.84, 0.52)).normalized()
        hit = bvh_hair.ray_cast(V((0.1 * s, -1.5, GOG_Z)), V((0, 1, 0)), 3.0)[0]
        c = V((0.1 * s, hit.y - 0.036, GOG_Z))
        u, v, _ = frame_of(n)
        brass.append(drum("Becher%d" % s, c - n * 0.004, n, 0.07, 0.026, bevel=0.01, R2=0.064))
        brass.append(torus("Fassung%d" % s, c + n * 0.024, n, 0.07, 0.019, n=24, m=8))
        lens.append(ellip("Glas%d" % s, c + n * 0.02, (0.06, 0.06, 0.02), (u, v, n), segs=(24, 10)))
        blk = c + u * (0.088 * s) + v * 0.0
        brass.append(oriented_box("Beschlag%d" % s, blk - n * 0.005, (u, v, n), (0.016, 0.024, 0.02), 0.006, segs=2))
        centers.append((c, n, u, v))
    (cl, nl, ul, vl), (cr, nr, ur, vr) = centers
    a = cl - ul * 0.064 + nl * 0.01; b = cr + ur * 0.064 + nr * 0.01
    leather.append(sweep("Steg", [a, (a + b) / 2 + V((0, -0.006, 0.014)), b], [0.012] * 3, segs=8, flat=0.6))
    # Band: rundum über das Haar, vorn auf Höhe der Beschläge, hinten tiefer
    pts, nrm = [], []
    ends = [cl + ul * 0.1, cr - ur * 0.1]
    a0 = math.degrees(math.atan2(ends[0].x, -ends[0].y)); a1 = 360 - a0
    for az in np.linspace(a0, a1, 34):
        z = 1.72 + (ends[0].z - 1.72) * (1 + math.cos(math.radians(az))) / (1 + math.cos(math.radians(a0)))   # hinten 1,72
        d = V((math.sin(math.radians(az)), -math.cos(math.radians(az)), 0.0))
        hit, nn, _, _ = bvh_hair.ray_cast(V((0, 0.04, z)) + d * 0.8, -d, 1.0)
        pts.append(hit + nn * 0.009); nrm.append(nn)
    leather.append(ribbon("Band", pts, nrm, 0.023, 0.009, segs=8))
    k = len(pts) // 2; bc, bn = pts[k] + nrm[k] * 0.01, nrm[k]
    u, v, _ = frame_of(bn)
    brass.append(loop_frame("Schnalle", rect_loop(bc, u, v, 0.032, 0.03, 0.008), bn, 0.0075, 0.007))
    brass.append(sweep("Dorn", [bc - v * 0.022, bc + v * 0.022], [0.005, 0.005], segs=6))
    return brass, lens, leather, pts, nrm

def hair_clip(bvh_hair):
    """kleine rosa Kristallspange mit Messingring über dem rechten Ohr, schräg nach oben gerichtet"""
    d0 = dirv(-102, 14)
    hit, n, _, _ = bvh_hair.ray_cast(HC + d0 * 1.0, -d0, 1.0)
    base = hit + n * 0.012
    d = V((0.12, 0.28, 1.0)); d = (d - n * d.dot(n)).normalized()
    cr = prism("Spange", base - d * 0.045, d, 0.06, 0.022, tip=1.3, sides=6, sink=0.0, both=True)
    ring = torus("Spangenring", base - d * 0.012, d, 0.028, 0.009, n=16, m=6)
    return cr, ring

# ---------------------------------------------------------------- Jacke

def open_width(z):
    """halbe Breite der offenen Jacke: vorn sieht man das cremefarbene Hemd vom Hals bis zum Saum"""
    t = min(max((z - HEM_Z) / (1.3 - HEM_Z), 0.0), 1.0)
    return 0.055 + 0.03 * t

def jacket_shell(bvh, lift=0.018, na=40):
    """Kurze rote Jacke als eigene Schale über dem Rumpf, vorn offen (wie beim Biker). grid[j][i] = (Punkt, Richtung)"""
    rows = [(V((0, 0, z)), 0.0) for z in np.linspace(HEM_Z, 1.1, 9)] + [(V((0, 0, 1.1)), math.radians(e)) for e in (6, 12, 18, 24, 30, 36, 42, 47, 52)]
    def cast(O, el, az):
        d = V((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
        hit, n, _, _ = bvh.ray_cast(O, d, 3.0)
        return hit, n
    grid = []
    for j, (O, el) in enumerate(rows):
        lo, hi = 0.0, math.radians(75)
        for _ in range(24):
            mid = (lo + hi) / 2; hit, _ = cast(O, el, mid)
            lo, hi = (mid, hi) if hit.x < open_width(hit.z) else (lo, mid)
        a0 = (lo + hi) / 2; row = []
        for i in range(na):
            hit, n = cast(O, el, a0 + (2 * math.pi - 2 * a0) * i / (na - 1))
            flare = 0.008 * max(0.0, 1 - j / 2.0)
            row.append((hit + n * (lift + flare), n, hit + n * 0.002))
        grid.append(row)
    bm = bmesh.new(); nj = len(grid)
    vo = [[bm.verts.new(p) for p, _, _ in row] for row in grid]
    for j in range(nj - 1):
        for i in range(na - 1):
            bm.faces.new([vo[j][i], vo[j][i + 1], vo[j + 1][i + 1], vo[j + 1][i]])
    border = [(0, i) for i in range(na)] + [(j, na - 1) for j in range(1, nj)] + [(nj - 1, i) for i in range(na - 2, -1, -1)] + [(j, 0) for j in range(nj - 2, 0, -1)]
    vi = [bm.verts.new(grid[j][i][2]) for j, i in border]
    for k in range(len(border)):
        (j0, i0), (j1, i1) = border[k], border[(k + 1) % len(border)]
        bm.faces.new([vo[j0][i0], vi[k], vi[(k + 1) % len(border)], vo[j1][i1]])
    return finish("Jacke", bm), [[(p, n) for p, n, _ in row] for row in grid]

def jacket_parts(grid, bvh_j):
    """Hochgestellter Kragen (vorn offen), schmaler Saum, zwei senkrechte Lederriemen vorn mit großen Messingringen auf
    Brusthöhe. Hinten bleibt die Jacke ruhig. Liefert (Jackenstoff, Leder, Messing)."""
    cloth, leather, brass = [], [], []
    top = grid[-1]
    pts, nrm = [], []
    for p, n in top[1:-1]:
        nh = V((n.x, n.y, 0)).normalized(); up = V((0, 0, 1))
        tilt = (nh * math.cos(math.radians(30)) - up * math.sin(math.radians(30))).normalized()   # steht auf, oben nach außen
        pts.append(p + nh * 0.004 + up * 0.04); nrm.append(tilt)
    cloth.append(ribbon("Kragen", pts, nrm, 0.042, 0.011, segs=8))
    hem = grid[0]
    cloth.append(ribbon("Saum", [p + n * 0.003 for p, n in hem], [n for _, n in hem], 0.016, 0.009, segs=6))
    for s in (1, -1):
        sp, sn = [], []
        for z in np.linspace(1.34, HEM_Z + 0.02, 16):                       # beginnt oben, wo die Jacke über die Schulter geht
            hit, n, _, _ = bvh_j.ray_cast(V((0.135 * s, -1.0, z)), V((0, 1, 0)), 3.0)
            if hit is not None and n.y < -0.2:
                sp.append(hit + n * 0.005); sn.append(n)
        leather.append(ribbon("Riemen%d" % s, sp, sn, 0.022, 0.007, segs=6))
        c, n = hit_from(bvh_j, V((0.135 * s, -1.0, 1.235)), (0, 1, 0), 0.014)
        u, v, _ = frame_of(n)
        brass.append(loop_frame("Ring%d" % s, rect_loop(c, u, v, 0.046, 0.042, 0.01), n, 0.011, 0.009))
    return cloth, leather, brass

def sleeve(s):
    """kurzer roter Ärmel ab der Schulter bis zum dicken cremefarbenen Aufschlag über dem Ellbogen"""
    sh, el = side(J["shoulder"], s), side(J["elbow"], s); u = (el - sh).normalized()
    red = blob("Aermel", [("e", sh + V((0.005 * s, 0, 0.0)), (0.1, 0.104, 0.1)), ("c", sh, sh + u * SLEEVE_END, 0.088)], voxel=0.011, smooth=5)
    cuff = drum("Aufschlag", sh + u * (SLEEVE_END + 0.03), u, 0.096, 0.042, bevel=0.03)
    return red, cuff

def forearm(s):
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    d = (wr - el).normalized()
    o = blob("Unterarm", [("c", el + (sh - el) * 0.2, el, 0.05), ("c", el, wr - d * 0.02, 0.046),
                          ("e", el + d * 0.08, (0.053, 0.053, 0.075), V((0, 0, 1)).rotation_difference(d))], voxel=0.009, smooth=5)
    return arm_weights(o, s)

# ---------------------------------------------------------------- Gürtel, Taschen, Röhrchen, Kniepolster, Stiefel

def belt_parts(bvh):
    leather, brass, glass = [], [], []
    pts, nrm = [], []
    for k in range(49):
        a = k * 2 * math.pi / 48; d = V((math.sin(a), -math.cos(a), 0))
        hit, n = hit_from(bvh, V((0, 0.005, BELT_Z)) + d * 0.6, -d, 0.012)
        pts.append(hit); nrm.append(n)
    leather.append(ribbon("Guertel", pts, nrm, 0.034, 0.012, segs=8))
    c, n = hit_from(bvh, V((0, -1.0, BELT_Z)), (0, 1, 0), 0.028)
    u, v, _ = frame_of(n)
    brass.append(loop_frame("Schnalle", rect_loop(c, u, v, 0.052, 0.042, 0.012), n, 0.012, 0.011))
    brass.append(sweep("Dorn", [c - u * 0.04, c + u * 0.006], [0.006, 0.006], segs=6))
    leather.append(oriented_box("Lasche", c + u * 0.07 - n * 0.006, (u, v, n), (0.03, 0.03, 0.008), 0.008))
    # Taschen an beiden Hüften, schräg nach vorn außen
    for s in (1, -1):
        a = math.radians(68 * s); d = V((math.sin(a), -math.cos(a), 0))
        hit, n = hit_from(bvh, V((0, 0.0, 0.79)) + d * 0.6, -d, 0.0)
        n = V((n.x, n.y, 0)).normalized(); up = V((0, 0, 1)); t = up.cross(n)
        c = hit + n * 0.04
        leather.append(oriented_box("Tasche%d" % s, c, (n, t, up), (0.038, 0.068, 0.068), 0.02))
        leather.append(oriented_box("Klappe%d" % s, c + n * 0.012 + up * 0.05, (n, t, up), (0.042, 0.074, 0.032), 0.014))
        brass.append(sphere("Knopf%d" % s, tuple(c + n * 0.056 + up * 0.03), 0.014, segs=(10, 6)))
    # drei Röhrchen vorn an der rechten Hüfte: Messingkappen, Glas mit gesammelten Kristallsplittern
    for i, x in enumerate((-0.082, -0.126, -0.17)):
        hit, n = hit_from(bvh, V((x, -1.0, 0.77)), (0, 1, 0), 0.0)
        c = hit + n * 0.026 + V((0, 0, 0.0))
        glass.append(drum("Glas%d" % i, c, (0, 0, 1), 0.02, 0.046, bevel=0.006, n=14))
        brass += [drum("KappeO%d" % i, c + V((0, 0, 0.054)), (0, 0, 1), 0.023, 0.012, bevel=0.004, n=14),
                  drum("KappeU%d" % i, c - V((0, 0, 0.052)), (0, 0, 1), 0.022, 0.009, bevel=0.004, n=14),
                  drum("Stopfen%d" % i, c + V((0, 0, 0.072)), (0, 0, 1), 0.011, 0.008, bevel=0.003, n=10)]
    return leather, brass, glass

def knee_pad(s, bvh):
    """Kniepolster nur vorn: braunes, rund-eckiges Polster mit breiter Messingfassung"""
    kn = side(J["knee"], s); hp = side(J["hip"], s); an = side(J["ankle"], s)
    up = (hp - an).normalized()
    c, n = hit_from(bvh, V((kn.x, -1.0, 0.5)), (0, 1, 0), 0.0)
    n = (V((0, -1, 0)) * 0.7 + n * 0.3).normalized()
    v = (up - n * up.dot(n)).normalized(); u = v.cross(n)
    pad = oriented_box("Knie", c + n * 0.014, (u, v, n), (0.07, 0.08, 0.016), 0.03)
    rim = loop_frame("Kniefassung", rect_loop(c + n * 0.022, u, v, 0.074, 0.084, 0.032, n=7), n, 0.012, 0.013)
    return pad, rim

def boot(s):
    """kräftiger brauner Stiefel: dicke Sohle mit Absatz, Fersenkörper, breite umgeschlagene Stulpe; vorn auf den Zehen eine
    facettierte cyanfarbene Kristallkappe mit breiter Messingfassung"""
    x = J["ankle"][0]
    up_ = blob("Stiefel", [("e", (x, -0.11, 0.13), (0.118, 0.17, 0.085)), ("e", (x, -0.2, 0.105), (0.112, 0.11, 0.07)),
                          ("e", (x, 0.035, 0.16), (0.108, 0.1, 0.11)), ("c", (x, 0.0, 0.15), (x, 0.0, 0.3), 0.104)], voxel=0.011, smooth=5, ground=True)
    sole = rounded_box("Sohle", (x, -0.12, 0.036), (0.126, 0.19, 0.036), 0.024)
    heel = rounded_box("Absatz", (x, 0.055, 0.042), (0.118, 0.075, 0.042), 0.022)
    cuff = drum("Stulpe", (x, 0.005, 0.31), (0, 0, 1), 0.126, 0.068, bevel=0.024, R2=0.138)
    # Kristallkappe: niedrige facettierte Kuppel nach vorn, hinten offen an der Messingfassung
    c = V((x, -0.175, 0.085)); bm = bmesh.new(); rings = []
    for i, t in enumerate((0.0, 0.42, 0.78)):
        ring = []
        for k in range(9):
            a = math.radians(-20 + 220 * k / 8)
            rr = math.cos(t * math.pi / 2)
            ring.append(bm.verts.new(c + V((0.122 * rr * math.cos(a), -0.15 * math.sin(t * math.pi / 2), 0.088 * rr * math.sin(a)))))
        rings.append(ring)
    tipv = bm.verts.new(c + V((0, -0.155, 0.03)))
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(8):
            bm.faces.new([r0[k], r0[k + 1], r1[k + 1], r1[k]])
    for k in range(8):
        bm.faces.new([rings[-1][k], rings[-1][k + 1], tipv])
    bm.faces.new([rings[0][k] for k in range(9)][::-1] + [])
    cap = finish("Zehenkappe", bm, smooth=False)
    pts = [c + V((0.124 * math.cos(math.radians(a)), 0.0, 0.09 * math.sin(math.radians(a)))) for a in np.linspace(-20, 200, 16)]
    rim = sweep("Kappenfassung", pts, [0.017] * len(pts), segs=8, flat=0.7, flat_axis=(0, 1, 0))
    out = [up_, sole, heel, cuff, cap, rim]
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out

# ---------------------------------------------------------------- Schulterpolster mit drei Kristallen (links)

def shoulder_pad(bvh_j):
    hit, n0, _, _ = bvh_j.ray_cast(V((0.205, 0.0, 2.0)), V((0, 0, -1)), 3.0)
    n = V((0.5, 0.0, 0.87)).normalized()
    v = V((0, 1, 0)); u = v.cross(n).normalized(); v = n.cross(u)
    c = hit + n * 0.012
    pad = ellip("Polster", c, (0.11, 0.098, 0.034), (u, v, n), segs=(24, 12))
    rim = loop_frame("Polsterrand", [c + (u * (0.104 * math.cos(a)) + v * (0.092 * math.sin(a))) + n * 0.006 for a in np.linspace(0, 2 * math.pi, 33)[:-1]],
                     n, 0.014, 0.016)
    top = c + n * 0.03
    cyan = [prism("KristallC", top + v * 0.004 - u * 0.012, (n + u * 0.12 - v * 0.04).normalized(), 0.085, 0.034, tip=1.05, twist=0.3)]
    pink = [prism("KristallP1", top - v * 0.058 + u * 0.004, (n - v * 0.42 + u * 0.08).normalized(), 0.045, 0.027, tip=1.0, twist=0.8),
            prism("KristallP2", top + v * 0.06 + u * 0.01, (n + v * 0.45 + u * 0.12).normalized(), 0.052, 0.027, tip=1.0, twist=0.1)]
    return [pad], [rim], cyan, pink

# ---------------------------------------------------------------- Splitterarmbrust

CB_K = 1.2                                      # Maßstab der Armbrust
# im eigenen Maß (vor CB_K): x nach rechts außen (Schützensicht), y nach vorn = Schussrichtung, z nach oben; Ursprung im
# Schaft über dem Griff. Bogen und Sehne liegen in der Ebene x = BOW_X (außen), damit die untere Sehne nicht durch den
# Schaft läuft und die Stützhand frei bleibt.
BOW_X, BOW_C, BOW_R = 0.066, 0.2, 0.18
NOCK = V((BOW_X, 0.072, 0.04))                  # gespannter Sehnenpunkt auf der Schiene
NOCK_FREE = 0.2 + BOW_R * math.cos(math.radians(98))   # entspannt: Sehne gerade zwischen den Endkappen
STAR_C = V((0.0, 0.112, 0.064))                 # eingelegter Stern, steht in der Schiene vor dem Mitnehmer
MUZZLE_L = V((0.0, 0.39, 0.04))
GRIP_C = V((0.0, -0.026, -0.09))                # Mitte des Pistolengriffs
SUPPORT_C = V((-0.006, 0.272, -0.034))          # hier liegt der Schaft in der linken Hand

def weapon_parts():
    """Brauner kompakter Schaft, Pistolengriff, Messingschiene, versetzte Munitionskassette mit Sichtfenster und drei
    Sternen, Messingbeschläge, zwei cyanfarbene Kristall-Bogenarme (ein Bogen, der sich nach vorn wölbt), cremefarbene
    Sehne über den gespannten Mitnehmer, eingelegter Stern. Liefert dict Teil -> Objekte (Sehne und Stern getrennt)."""
    P = {"wood": [], "brass": [], "cyan": [], "dark": [], "string": [], "nock": [], "star": [], "starmid": []}
    ax = (V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1)))
    P["wood"] += [rounded_box("Schaft", (0, 0.14, -0.005), (0.031, 0.2, 0.031), 0.014),
                  rounded_box("Kolben", (0, -0.05, -0.016), (0.029, 0.03, 0.042), 0.016)]
    g = Euler((math.radians(-22), 0, 0))
    P["wood"].append(rounded_box("Griff", tuple(GRIP_C), (0.026, 0.027, 0.06), 0.016, g))
    P["brass"].append(torus("Abzugsbuegel", (0, 0.035, -0.062), (1, 0, 0), 0.026, 0.0065, n=16, m=6))
    P["brass"] += [rounded_box("SchieneL", (-0.017, 0.17, 0.033), (0.007, 0.19, 0.008), 0.004),
                   rounded_box("SchieneR", (0.017, 0.17, 0.033), (0.007, 0.19, 0.008), 0.004)]
    # Munitionskassette hinten über dem Griff, leicht nach innen versetzt
    mc = V((-0.012, -0.005, 0.088))
    P["brass"].append(rounded_box("Kassette", tuple(mc), (0.03, 0.058, 0.046), 0.012))
    P["wood"].append(rounded_box("Deckel", tuple(mc + V((0, 0, 0.048))), (0.026, 0.05, 0.008), 0.006))
    for sx in (1, -1):
        P["dark"].append(rounded_box("Fenster%d" % sx, tuple(mc + V((0.029 * sx, 0, 0.0))), (0.004, 0.046, 0.022), 0.003))
        for k in (-1, 0, 1):
            st, mid = star4("Vorrat", mc + V((0.034 * sx, k * 0.031, 0.0)), (sx, 0, 0), (0, 0, 1), 0.016, 0.006, 0.005)
            P["cyan"].append(st); P["brass"].append(mid)
    P["brass"] += [rounded_box("Bogenblock", (0.03, 0.345, 0.0), (0.058, 0.026, 0.05), 0.012),
                   rounded_box("Band", (0.0, 0.268, -0.005), (0.036, 0.01, 0.038), 0.006)]
    arc = [V((BOW_X, BOW_C + BOW_R * math.cos(math.radians(p)), BOW_R * math.sin(math.radians(p)))) for p in np.linspace(-98, 98, 23)]
    rad = [0.017 + 0.011 * math.cos(math.radians(p) * 0.92) for p in np.linspace(-98, 98, 23)]
    P["cyan"].append(sweep("Bogen", arc, rad, segs=6, flat=0.62, flat_axis=(1, 0, 0)))
    for p in (arc[0], arc[-1]):
        P["brass"].append(rounded_box("Endkappe", tuple(p + V((0, -0.006, 0))), (0.02, 0.02, 0.02), 0.007))
    # Mitnehmer (Messingdreieck) verbindet die Schiene mit der Sehnenebene
    bm = bmesh.new()
    tri = [V((0.004, NOCK.y + 0.016, 0.03)), V((BOW_X + 0.008, NOCK.y - 0.002, 0.042)), V((0.004, NOCK.y - 0.016, 0.03))]
    vs = [bm.verts.new(p + V((0, 0, dz))) for dz in (0.0, 0.016) for p in tri]
    bm.faces.new(vs[:3]); bm.faces.new(vs[3:][::-1])
    for k in range(3):
        bm.faces.new([vs[k], vs[(k + 1) % 3], vs[3 + (k + 1) % 3], vs[3 + k]])
    P["nock"].append(finish("Mitnehmer", bm, smooth=False))
    for e in (arc[0], arc[-1]):
        P["string"].append(sweep("Sehne", [e.lerp(NOCK, t) for t in np.linspace(0, 1, 9)], [0.0055] * 9, segs=6))
    st, mid = star4("Stern", STAR_C, (1, 0, 0), (0, 0, 1), 0.028, 0.0095, 0.008)
    P["star"].append(st); P["starmid"].append(mid)
    for objs in P.values():
        for o in objs:
            o.data.transform(Matrix.Scale(CB_K, 4)); o.data.update()
    return P

def string_weights(o, cap, nock):
    """Sehne: Punkte an der Endkappe folgen der Hand, am Mitnehmer dem Knochen „Nock“, dazwischen linear (bleibt gerade)"""
    gh, gn = o.vertex_groups.new(name="Hand.R"), o.vertex_groups.new(name="Nock")
    L = (nock - cap).length
    for v in o.data.vertices:
        t = min(max((v.co - cap).dot((nock - cap).normalized()) / L, 0.0), 1.0)
        gh.add([v.index], 1 - t, 'REPLACE'); gn.add([v.index], t, 'REPLACE')

# ---------------------------------------------------------------- Haltung

AIM_O = V((-0.1, -0.215, 1.045))                # Ursprung der Armbrust im Anschlag (Welt)
AIM_YAW = 9.0                                   # Mündung leicht nach innen
HAND_FRAMES_REST = {}

def weapon_matrix(o=None, yaw=AIM_YAW, pitch=0.0, roll=0.0):
    """Lage der Armbrust (eigenes Maß -> Welt)"""
    R = Matrix.Rotation(math.radians(180 + yaw), 3, 'Z') @ Matrix.Rotation(math.radians(pitch), 3, 'X') @ Matrix.Rotation(math.radians(roll), 3, 'Y')
    M = R.to_4x4(); M.translation = V(o) if o is not None else AIM_O
    return M

def grip_targets(M):
    """Handgelenke und Handrichtungen für die Armbrust in Lage M. Rechts: Pistolengriff, Daumen oben, Handrücken außen,
    Finger umschließen den Griff. Links: Schaft liegt in der offenen Hand, Finger nach vorn, Daumen innen."""
    R3 = M.to_3x3(); k = HAND_K
    gc = M @ (GRIP_C * CB_K)
    F = (R3 @ V((0, math.cos(math.radians(22)), -math.sin(math.radians(22))))).normalized()
    B = (R3 @ V((1, 0, 0))).normalized()
    wr = gc - F * (0.082 * k) + B * (0.034 * k + 0.03)
    sc = M @ (SUPPORT_C * CB_K)
    F2 = (R3 @ V((0.22, 1.0, 0.0))).normalized(); B2 = (R3 @ V((0, 0, -1))).normalized()
    wl = sc - F2 * (0.07 * k) + B2 * (0.034 * k + 0.006)                 # Handfläche liegt unter dem Schaft
    return (wr, F, B), (wl, F2, B2)

def pose_base(arm, breathe=0.0, lean=0.0, twist=0.0, hop=0.0, sway=0.0, nod=0.0, look=0.0):
    reset_pose(arm)
    pb = arm.pose.bones.get("Stern")
    if pb:
        pb.scale = (1, 1, 1)
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (1, 0, 0), 4 + lean); rot_world(arm, "Chest", (1, 0, 0), 4 + breathe + lean * 0.5)
    rot_world(arm, "Spine", (0, 0, 1), -6 + twist); rot_world(arm, "Chest", (0, 0, 1), -8 + twist)
    rot_world(arm, "Spine", (0, 1, 0), sway * 1.2)                  # kleine Gewichtsverlagerung, die Füße bleiben stehen
    rot_world(arm, "Neck", (0, 0, 1), 7 - twist); rot_world(arm, "Head", (0, 0, 1), 7 + look - twist)
    rot_world(arm, "Neck", (1, 0, 0), -3 + nod); rot_world(arm, "Head", (1, 0, 0), -5 + nod)
    update()

def aim_pose(arm, M=None, **kw):
    """Anschlag: beide Hände an der Armbrust. Liefert die Lage der Armbrust (Welt) und ihre Ruhelage an der rechten Hand."""
    pose_base(arm, **kw)
    M = M if M is not None else weapon_matrix()
    (wr, F, B), (wl, F2, B2) = grip_targets(M)
    reach(arm, ".R", wr, (-0.7, 0.55, -0.45)); turn_hand(arm, ".R", F, B)
    reach(arm, ".L", wl, (0.85, 0.1, -0.5)); turn_hand(arm, ".L", F2, B2)
    return M

def rest_of(arm, M):
    """Ruhelage (an Hand.R starr) eines Teils, das in der jetzigen Haltung bei M liegt"""
    B0 = arm.data.bones["Hand.R"].matrix_local; Bp = arm.pose.bones["Hand.R"].matrix
    return B0 @ Bp.inverted() @ M

def add_bones(arm, bones):
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    for name, h, t, parent in bones:
        b = arm.data.edit_bones.new(name); b.head, b.tail = V(h), V(t); b.parent = arm.data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')

def add_muzzle_dir(arm, bone, pos, fwd, up):
    """Muzzle starr am Knochen; +Y des Knotens zeigt in Schussrichtung fwd (Ruhelage, Welt), wird im glTF zu -Z"""
    m = bpy.data.objects.new("Muzzle", None); bpy.context.scene.collection.objects.link(m)
    m.parent = arm; m.parent_type = 'BONE'; m.parent_bone = bone
    pb = arm.pose.bones[bone]
    tail = arm.matrix_world @ pb.matrix @ Matrix.Translation((0, pb.bone.length, 0))
    m.matrix_parent_inverse = Matrix.Identity(4)
    f = V(fwd).normalized(); u = V(up); u = (u - f * u.dot(f)).normalized()
    rot = Matrix((f.cross(u), f, u)).transposed()
    m.matrix_basis = tail.inverted() @ (Matrix.Translation(pos) @ rot.to_4x4())
    update()
    return m

# ---------------------------------------------------------------- Ablauf

def flat_materials(g):
    mats = {}
    tags = np.rint(part_tags(g)).astype(int)
    g.data.materials.clear()
    order = sorted(FLAT)
    for t in order:
        g.data.materials.append(look("F%d" % t, FLAT[t], rough=0.55 if t not in (T_BRASS,) else 0.35, metal=0.6 if t == T_BRASS else 0.0))
    for p in g.data.polygons:
        p.material_index = order.index(tags[p.vertices[0]]) if tags[p.vertices[0]] in FLAT else 0

def build(out):
    form = STUFE == "form"
    body = to_tris(body_shape(), 4200); head = to_tris(head_shape(), 2400); hair = to_tris(hair_shape(), 7000)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(head, dg); bvh_hair = BVHTree.FromObject(hair, dg)
    arm = biped(J)
    mark(body, T_PANTS, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(head, T_SKIN, G_HEAD, "Head"), mark(hair, T_HAIR, G_HEAD, "Head")]
    parts += [mark(ear(sg), T_SKIN, G_HEAD, "Head") for sg in (1, -1)]
    gb, gl, gle, band_pts, band_n = goggles(bvh_hair)
    parts += [mark(o, T_BRASS, G_HEAD, "Head") for o in gb] + [mark(o, T_LENS, G_HEAD, "Head") for o in gl] + [mark(o, T_LEATHER, G_HEAD, "Head") for o in gle]
    cr, ring = hair_clip(bvh_hair)
    parts += [mark(cr, T_PINK, G_HEAD, "Head"), mark(ring, T_BRASS, G_HEAD, "Head")]
    eye_m, mouth_m = eye_material(), mouth_material()
    eyes, brows, mouth = face_parts(bvh_h, eye_m, mouth_m)
    parts += [mark(o, T_BROW, G_HEAD, "Head") for o in brows]
    # Jacke und was darauf liegt: bewegt sich mit dem Rumpf
    follow = []
    shell, grid = jacket_shell(bvh_b)
    bvh_j = BVHTree.FromObject(shell, bpy.context.evaluated_depsgraph_get())
    follow.append((shell, T_JACKET))
    jc, jl, jb = jacket_parts(grid, bvh_j)
    follow += [(o, T_JACKET) for o in jc] + [(o, T_LEATHER) for o in jl] + [(o, T_BRASS) for o in jb]
    bl, bb, bg = belt_parts(bvh_b)
    follow.append((bl[0], T_LEATHER))
    parts += [mark(o, T_LEATHER, G_BODY, "Hips") for o in bl[1:]] + [mark(o, T_BRASS, G_BODY, "Hips") for o in bb] + [mark(o, T_GLASS, G_BODY, "Hips") for o in bg]
    for s in (1, -1):
        pad, rim = knee_pad(s, bvh_b)
        follow += [(pad, T_LEATHER), (rim, T_BRASS)]
    for o, t in follow:
        mark(o, t, G_BODY); copy_weights(o, body); parts.append(o)
    pd, pr, pc, pp = shoulder_pad(bvh_j)
    parts += [mark(o, T_LEATHER, G_BODY, "Shoulder.L") for o in pd] + [mark(o, T_BRASS, G_BODY, "Shoulder.L") for o in pr]
    parts += [mark(o, T_CYAN, G_BODY, "Shoulder.L") for o in pc] + [mark(o, T_PINK, G_BODY, "Shoulder.L") for o in pp]
    for s, sfx in ((1, ".L"), (-1, ".R")):
        red, cuff = sleeve(s)
        parts += [mark(red, T_JACKET, G_BODY, "UpperArm" + sfx), mark(cuff, T_CREAM, G_BODY, "UpperArm" + sfx)]
        parts.append(mark(forearm(s), T_SKIN, G_BODY))
        b_up, b_sole, b_heel, b_cuff, b_cap, b_rim = boot(s)
        parts += [mark(to_tris(b_up, 900), T_BOOT, G_BODY, "Foot" + sfx), mark(b_sole, T_SOLE, G_BODY, "Foot" + sfx), mark(b_heel, T_SOLE, G_BODY, "Foot" + sfx),
                  mark(b_cuff, T_BOOT, G_BODY, "Leg" + sfx), mark(b_cap, T_CYAN, G_BODY, "Foot" + sfx), mark(b_rim, T_BRASS, G_BODY, "Foot" + sfx)]
    # Hände in cremefarbenen Handschuhen: rechts um den Griff geschlossen, links offen (Schaft liegt darin)
    for s, sfx, curls, th in ((-1, ".R", (0.86, 0.9, 0.92, 0.94), 0.55), (1, ".L", (0.42, 0.48, 0.52, 0.58), 0.25)):
        h = to_tris(hand_mesh("Hand" + sfx, HAND_K, curls, thumb=th), 1000)
        wr, el = side(J["wrist"], s), side(J["elbow"], s)
        Y = (wr - el).normalized()
        if s > 0:
            mirror_x(h); X = V((0, -1, 0))
        else:
            X = V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        place(h, wr - Y * 0.01, X, Y, Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        grp = G_HANDL if s > 0 else G_HANDR
        parts.append(mark(h, T_CREAM, grp, "Hand" + sfx))
        parts.append(mark(drum("Bund", wr - Y * 0.012, Y, 0.058, 0.026, bevel=0.012, R2=0.064), T_CREAM, grp, "ForeArm" + sfx))
    g = join_parts(parts, "Jaspa")
    for p in g.data.polygons:
        p.use_smooth = True
    if form:
        flat_materials(g)
    else:
        g.data.materials.clear()
        g.data.materials.append(image_material("Jaspa", int(os.environ.get("TEXTUR", "2048")), color=(0.8, 0.5, 0.5), rough=0.6))
        bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(34), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
        paint(g)
    g = join_parts([g] + [mark(o, T_EYE, G_HEAD, "Head") for o in eyes] + [mark(mouth, T_MOUTHD, G_HEAD, "Head")], "Jaspa")
    # Armbrust: im Anschlag bauen und in die Ruhelage der rechten Hand zurückrechnen (hängt starr an ihr)
    bpy.context.scene.render.fps = FPS
    reset_pose(arm)
    M = aim_pose(arm)
    rest = rest_of(arm, M)
    W = weapon_parts()
    wparts = []
    for key, t in (("wood", T_WOOD), ("brass", T_BRASS), ("cyan", T_CYAN), ("dark", T_DARK), ("nock", T_BRASS), ("star", T_CYAN), ("starmid", T_BRASS)):
        for o in W[key]:
            o.data.transform(rest); o.data.update()
            bone = {"nock": "Nock", "star": "Stern", "starmid": "Stern"}.get(key, "Hand.R")
            wparts.append((o, t, bone))
    caps = [rest @ (V((BOW_X, BOW_C + BOW_R * math.cos(math.radians(p)), BOW_R * math.sin(math.radians(p)))) * CB_K) for p in (-98, 98)]
    nock_rest = rest @ (NOCK * CB_K)
    reset_pose(arm)
    R3 = rest.to_3x3()
    rail = (R3 @ V((0, 1, 0))).normalized()
    add_bones(arm, [("Nock", nock_rest, nock_rest + rail * 0.05, "Hand.R"),
                    ("Stern", rest @ (STAR_C * CB_K), rest @ (STAR_C * CB_K) + rail * 0.04, "Hand.R")])
    for o, t, bone in wparts:
        mark(o, t, G_WEAPON, bone)
    for o, cap in zip(W["string"], caps):
        o.data.transform(rest); o.data.update()
        mark(o, T_STRING, G_WEAPON); string_weights(o, cap, nock_rest)
    wobj = join_parts([o for o, _, _ in wparts] + W["string"], "Armbrust")
    if form:
        flat_materials(wobj)
    else:
        paint_weapon(wobj)
    g = join_parts([g, wobj], "Jaspa")
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    animate(arm)
    reset_pose(arm)
    add_muzzle_dir(arm, "Hand.R", rest @ (MUZZLE_L * CB_K), R3 @ V((0, 1, 0)), R3 @ V((0, 0, 1)))
    co = np.array([tuple(v.co) for v in g.data.vertices])
    print("MASSE x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (co[:, 0].min(), co[:, 0].max(), co[:, 1].min(), co[:, 1].max(), co[:, 2].min(), co[:, 2].max()))
    print("DREIECKE", sum(len(p.vertices) - 2 for p in g.data.polygons), "AKTIONEN", [(a_.name, int(a_.frame_range[1])) for a_ in bpy.data.actions])
    if os.environ.get("BLEND"):
        bpy.ops.wm.save_as_mainfile(filepath=os.environ["BLEND"])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='JPEG', export_jpeg_quality=90)

# ---------------------------------------------------------------- Bewegungen

def make_actions_scale(arm, clips):
    """wie make_actions, dazu die Größe des Knochens „Stern“ (eingelegter Stern wird beim Schuss ausgeblendet)"""
    arm.animation_data_create()
    for name, frames in clips:
        act = bpy.data.actions.new(name); act.use_fake_user = True
        arm.animation_data.action = act
        for f, fn in frames:
            fn(); update()
            for pb in arm.pose.bones:
                pb.keyframe_insert("rotation_quaternion", frame=f); pb.keyframe_insert("location", frame=f)
                if pb.name == "Stern":
                    pb.keyframe_insert("scale", frame=f)
    arm.animation_data.action = None
    reset_pose(arm)
    arm.pose.bones["Stern"].scale = (1, 1, 1)

def set_string(arm, drawn=1.0, star=True):
    """Sehne: drawn = 1 gespannt (Mitnehmer hinten), 0 entspannt (vorn); star: eingelegter Stern sichtbar"""
    free = (NOCK_FREE - NOCK.y) * CB_K
    arm.pose.bones["Nock"].location = (0, free * (1 - drawn), 0)
    arm.pose.bones["Stern"].scale = (1, 1, 1) if star else (0.001, 0.001, 0.001)

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    def aim(recoil=0.0, drawn=1.0, star=True, **kw):
        M = weapon_matrix(AIM_O + V((0.0, 0.05 * recoil, 0.012 * recoil)), pitch=7.0 * recoil)
        aim_pose(arm, M, lean=-2.5 * recoil + kw.pop("lean", 0.0), **kw)
        set_string(arm, drawn, star)
    idle = [(i * 4, (lambda t=i / 12.0: aim(breathe=1.2 * S(t), sway=S(t, 0.2), nod=0.8 * S(t, 0.1)))) for i in range(13)]
    pose = [(i * 6, (lambda t=i / 8.0: aim(breathe=1.0 * S(t), sway=0.6 * S(t, 0.2), look=4 * S(t, 0.3)))) for i in range(9)]
    # Schuss (0,4 s): Bild 0 im Anschlag gespannt; Bild 1 schnellt die Sehne vor, der Stern ist fort; kleiner Rückstoß;
    # ab Bild 9 wird nachgeladen, Bild 11 wieder gespannt mit Stern, Bild 12 = Bild 0
    shoot = [(0, lambda: aim()), (1, lambda: aim(recoil=0.35, drawn=0.0, star=False)), (3, lambda: aim(recoil=1.0, drawn=0.0, star=False)),
             (6, lambda: aim(recoil=0.45, drawn=0.0, star=False)), (9, lambda: aim(recoil=0.1, drawn=0.0, star=False)),
             (10, lambda: aim(recoil=0.05, drawn=0.5, star=False)), (11, lambda: aim(drawn=1.0, star=True)), (12, lambda: aim())]
    def cheer(t):
        up = 0.5 + 0.5 * S(t * 2); h = 0.08 * abs(S(t))
        pose_base(arm, hop=h, lean=-4, twist=4, nod=-4)
        M = weapon_matrix(V((-0.3, -0.1, 1.5 + 0.06 * up + h)), yaw=-4.0, pitch=62.0)
        (wr, F, B), _ = grip_targets(M)
        reach(arm, ".R", wr, (-0.8, 0.3, -0.2)); turn_hand(arm, ".R", F, B)
        wl = V((0.36, -0.22, 1.2 + 0.1 * up + h))
        reach(arm, ".L", wl, (0.8, 0.2, -0.6)); turn_hand(arm, ".L", V((0.15, -0.3, 1.0)), V((0.3, 0.9, 0.0)))
        set_string(arm, 1.0, True)
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    make_actions_scale(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Bemalung (folgt nach der Formprüfung)

def paint(g):
    raise RuntimeError("Bemalung noch nicht gebaut: STUFE=form verwenden")

def paint_weapon(o):
    raise RuntimeError("Bemalung noch nicht gebaut: STUFE=form verwenden")

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
