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
         clav=(0.06, 0, 1.27), shoulder=(0.225, 0, 1.265), elbow=(0.33, 0.01, 1.03), wrist=(0.435, 0, 0.775), palm=(0.475, -0.01, 0.685),
         hip=(0.118, 0, 0.74), knee=(0.165, -0.01, 0.47), ankle=(0.215, 0, 0.2), toe=(0.235, -0.3, 0.05))
HAND_K = 1.2
HEM_Z = 0.905                                   # Saum der kurzen Jacke, knapp über dem Gürtel
BELT_Z = 0.855
SLEEVE_END = 0.165                              # roter Ärmel endet so weit die Oberarmachse hinab, darunter der dicke Aufschlag

T_SKIN, T_SHIRT, T_PANTS, T_JACKET, T_CREAM, T_HAIR, T_LEATHER, T_BOOT, T_SOLE, T_BRASS, T_CYAN, T_PINK, T_LENS, T_BROW, \
    T_WOOD, T_STRING, T_GLASS, T_DARK, T_RIM = range(19)
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_WEAPON = range(5)
T_EYE, T_MOUTHD = 30, 31                        # eigene Materialien (Augen, Mund), werden nach der Bemalung angefügt

FLAT = {T_SKIN: (1.0, 0.78, 0.62), T_SHIRT: (0.97, 0.9, 0.78), T_PANTS: (0.25, 0.23, 0.34), T_JACKET: (0.64, 0.17, 0.14),
        T_CREAM: (0.95, 0.86, 0.7), T_HAIR: (0.92, 0.37, 0.48), T_LEATHER: (0.48, 0.27, 0.17), T_BOOT: (0.55, 0.3, 0.2),
        T_SOLE: (0.33, 0.17, 0.11), T_BRASS: (0.9, 0.66, 0.24), T_CYAN: (0.4, 0.88, 0.95), T_PINK: (0.95, 0.52, 0.68),
        T_LENS: (0.8, 0.26, 0.42), T_BROW: (0.25, 0.13, 0.09), T_WOOD: (0.42, 0.22, 0.14), T_STRING: (0.95, 0.88, 0.72),
        T_GLASS: (0.55, 0.92, 0.97), T_DARK: (0.16, 0.1, 0.12), T_RIM: (0.3, 0.15, 0.09)}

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
        parts += [("c", hp + V((0.004 * s, 0.005, 0.02)), kn, 0.099), ("c", kn, an + V((0, 0, 0.16)), 0.093),   # zwei getrennte Hosenbeine
                  ("e", an + V((-0.004 * s, 0.0, 0.212)), (0.101, 0.106, 0.046))]                          # kleiner Bausch über der Stulpe
        # (die Beine laufen vom Schritt an getrennt nach außen zu den Stiefeln wie in der Vorlage; unten taucht das Bein
        # mit Abstand in die offene Stulpe, so entsteht keine zackige Schnittkante)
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

def ear(s, nr=6, nt=16):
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

def strand(name, c, W, thick=0.35, root=0.7, peak=0.3, hold=0.45, tip=1.0, n=20, segs=14, sq=2.6, blunt=0.35, center=None, wdir=None):
    """Breite Strähne als gewölbtes, verjüngtes Volumen (wie bei der Fee): Wurzel breit und in der Haube versenkt,
    Rücken gewölbt, zum Ende schmaler, aber stumpf gerundet (blunt: Restbreite am Ende). wdir: feste Breitenrichtung
    (für Strähnen, die vom Kopf abstehen; sonst liegt die Breite quer zur Richtung vom Kopfmittelpunkt)"""
    HCc = center if center is not None else HC
    frame = []
    for t in np.linspace(0.0, 1.0, n):
        P = spline(c, t); tan = (spline(c, min(t + 0.02, 1.0)) - spline(c, max(t - 0.02, 0.0))).normalized()
        if wdir is not None:
            acr = (V(wdir) - tan * V(wdir).dot(tan)).normalized()
            frame.append((t, P, acr.cross(tan), acr)); continue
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

def hair_pt(az, el, r):
    return HC + dirv(az, el) * r

def front(x, z, off):
    """Punkt vorn auf dem Schädel bei Breite x und Höhe z, off weiter außen (Stirn und Schläfen)"""
    q = 1.0 - (x / SKULL[0]) ** 2 - ((z - HC.z) / SKULL[2]) ** 2
    p = V((x, -SKULL[1] * math.sqrt(max(q, 0.04)), z))
    return p + (p - HC).normalized() * off

def hair_shape():
    """Rosa asymmetrischer Bob aus klar getrennten, breiten Strähnen mit spitz zulaufenden Enden über einer kleinen Haube.
    Vorn läuft die große Ponysträhne vom Scheitel links schräg über die Stirn nach rechts und an der rechten Wange hinab
    bis unter das Kinn; über ihrer linken Braue bleibt die Stirn frei. Hinter dem rechten Ohr stehen zwei Strähnen keck
    nach außen und biegen sich hoch. Links fallen drei Strähnen glatt bis zum Kiefer. Am Hinterkopf laufen sieben Strähnen
    vom Wirbel bis in den Nacken und enden dort gestuft (Bogenkante über dem Kragen)."""
    cap = blob("Haarkappe", [("e", HC + V((0, 0.04, 0.06)), (0.25, 0.256, 0.255)),
                             ("e", HC + V((0, 0.085, -0.06)), (0.222, 0.172, 0.17))], voxel=0.01, smooth=4)
    bvh = BVHTree.FromObject(cap, bpy.context.evaluated_depsgraph_get())
    def pt(az, el, off):                                                              # Punkt auf der Haube plus Abstand
        d = dirv(az, el); hit = bvh.ray_cast(HC + d * 1.5, -d, 1.5)[0]
        return HC + d * (max((hit - HC).length if hit else 0.0, 0.24) + off)
    tipped = dict(root=0.55, peak=0.3, blunt=0.18, tip=1.0, sq=1.75)
    up = HC + V((0, 0, 0.3))                                                          # Bezug für die abstehenden Strähnen
    locks = [
        # Pony: vom Scheitel links schräg über die Stirn (Unterkante etwa z = 1,70 + 0,55 x), an der rechten Wange hinab
        strand("Pony", [pt(40, 74, -0.02), front(0.1, 1.9, 0.03), front(-0.02, 1.81, 0.034), front(-0.12, 1.73, 0.034),
                        front(-0.19, 1.65, 0.03), V((-0.222, -0.115, 1.56)), V((-0.218, -0.1, 1.46)), V((-0.19, -0.1, 1.37))],
               0.088, thick=0.5, hold=0.72, n=30, **tipped),
        strand("Pony2", [pt(18, 76, -0.02), front(0.04, 1.93, 0.03), front(-0.08, 1.87, 0.036), front(-0.19, 1.77, 0.034),
                         V((-0.25, -0.07, 1.66)), V((-0.258, -0.04, 1.58))], 0.072, thick=0.4, hold=0.6, **tipped),
        # links (+x): drei Strähnen fallen glatt bis zum Kiefer, die vorderen lassen die Stirn frei
        strand("VornL", [pt(62, 64, -0.02), front(0.205, 1.76, 0.022), V((0.234, -0.1, 1.64)), V((0.252, -0.09, 1.53)), V((0.285, -0.075, 1.43))],
               0.06, thick=0.5, hold=0.6, **tipped),
        strand("SeiteL", [pt(82, 60, -0.02), pt(92, 28, 0.016), V((0.276, -0.02, 1.59)), V((0.295, 0.0, 1.52)), V((0.318, 0.02, 1.47))],
               0.075, thick=0.5, hold=0.6, **tipped),
        # rechts (-x): zwei Strähnen hinter dem Ohr stehen nach außen und biegen sich an der Spitze hoch
        strand("FlickR1", [pt(-100, 50, -0.02), pt(-106, 22, 0.02), hair_pt(-112, -2, 0.31), hair_pt(-116, -10, 0.38), hair_pt(-119, -6, 0.44),
                           hair_pt(-121, 6, 0.48)], 0.082, thick=0.5, hold=0.5, n=26, wdir=(0, 0.45, 1), **dict(tipped, sq=2.1)),
        strand("FlickR2", [pt(-124, 48, -0.02), pt(-132, 18, 0.02), hair_pt(-136, -12, 0.31), hair_pt(-139, -24, 0.37), hair_pt(-141, -24, 0.43),
                           hair_pt(-143, -14, 0.46)], 0.078, thick=0.5, hold=0.5, n=26, wdir=(0, 0.45, 1), **dict(tipped, sq=2.1)),
    ]
    # Hinterkopf in zwei Lagen wie in der Vorlage: oben fünf breite Bahnen, die vom Wirbel aus leicht im Kreis schwingen und
    # unter dem Brillenband enden; darunter sechs Strähnen bis in den Nacken, deren Spitzen nach außen schwingen
    for k, az in enumerate((110, 145, 180, -145, -110)):
        az0 = 180 + (az - (180 if az > 0 else -180)) * 0.25
        locks.append(strand("Oben%d" % k, [pt(az0, 84, -0.025), pt(az + 18, 58, 0.012), pt(az + 8, 30, 0.024), pt(az, 0, 0.024),
                                            pt(az - 2, -8, 0.022)],
                            0.112, thick=0.32, root=0.6, peak=0.3, hold=0.7, blunt=0.4, sq=2.3, n=24))
    for k, (az, tip_el, curl) in enumerate(((104, -26, -12), (134, -47, -9), (164, -54, -5), (-166, -61, 5), (-136, -56, 9), (-106, -50, 12))):
        locks.append(strand("Nacken%d" % k, [pt(az + 6, 30, -0.012), pt(az + 4, 8, 0.022), pt(az + 1, -16, 0.03), pt(az + curl * 0.4, -36, 0.03),
                                              hair_pt(az + curl, tip_el, 0.304)],
                            0.094, thick=0.34, root=0.6, peak=0.3, hold=0.5, blunt=0.14, tip=1.0, sq=2.0, n=24))
    if os.environ.get("HAARDEBUG"):
        for i, o in enumerate([cap] + locks):
            o.data.materials.append(look("D%d" % i, [(0.95, 0.5, 0.6), (0.5, 0.8, 0.9), (0.9, 0.8, 0.4), (0.6, 0.9, 0.5), (0.8, 0.6, 0.95)][i % 5] if i else (0.7, 0.7, 0.7)))
        return join_parts([cap] + locks, "Haare")
    g = join_parts([cap] + locks, "Haare")
    finish_skin(g, 0.0055, 1.0, smooth_it=2)
    return keep_largest(g)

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
        brows.append(sweep("Braue%d" % s, pts, [0.016, 0.02, 0.021, 0.02, 0.017, 0.011], segs=8, flat=0.5))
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
        n = V((0.17 * s, -0.8, 0.56)).normalized()
        hit = bvh_hair.ray_cast(V((0.12 * s, -1.5, GOG_Z)), V((0, 1, 0)), 3.0)[0]
        c = V((0.12 * s, hit.y - 0.04, GOG_Z))
        u, v, _ = frame_of(n)
        brass.append(drum("Becher%d" % s, c - n * 0.004, n, 0.08, 0.028, bevel=0.01, R2=0.073))
        brass.append(torus("Fassung%d" % s, c + n * 0.026, n, 0.08, 0.022, n=24, m=8))
        lens.append(ellip("Glas%d" % s, c + n * 0.022, (0.068, 0.068, 0.022), (u, v, n), segs=(18, 8)))
        blk = c + u * (0.102 * s) + v * 0.0
        brass.append(oriented_box("Beschlag%d" % s, blk - n * 0.005, (u, v, n), (0.016, 0.024, 0.02), 0.006, segs=2))
        centers.append((c, n, u, v))
    (cl, nl, ul, vl), (cr, nr, ur, vr) = centers
    a = cl - ul * 0.074 + nl * 0.01; b = cr + ur * 0.074 + nr * 0.01
    leather.append(sweep("Steg", [a, (a + b) / 2 + V((0, -0.006, 0.014)), b], [0.012] * 3, segs=8, flat=0.6))
    # Band: rundum über das Haar, vorn auf Höhe der Beschläge, hinten tiefer
    pts, nrm = [], []
    ends = [cl + ul * 0.115, cr - ur * 0.115]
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
    """rosa Kristallspange mit Messingring über dem rechten Ohr, schräg nach oben hinten gerichtet"""
    d0 = dirv(-96, 16)
    hit, n, _, _ = bvh_hair.ray_cast(HC + d0 * 1.0, -d0, 1.0)
    base = hit + n * 0.024
    d = V((-0.65, 0.2, 0.75)); d = (d - n * d.dot(n) * 0.75).normalized()
    cr = prism("Spange", base - d * 0.07, d, 0.1, 0.034, tip=1.3, sides=6, sink=0.0, both=True)
    ring = torus("Spangenring", base - d * 0.026, d, 0.04, 0.013, n=18, m=8)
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
            az = a0 + (2 * math.pi - 2 * a0) * i / (na - 1)
            hit, n = cast(O, el, az)
            row.append((hit, n, V((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el))), O))
        grid.append(row)
    # glatte Schale: der Abstand entlang der Strahlen wird über die Fläche geglättet (Rücken und Schultern ohne Dellen);
    # wo der Rumpf danach zu nah käme, hebt sich die Schale weich an
    T = np.array([[(h - O).length for h, _, _, O in row] for row in grid])
    def blur(a, ni, nj):
        a = a.copy()
        for _ in range(ni):
            a[:, 1:-1] = 0.25 * a[:, :-2] + 0.5 * a[:, 1:-1] + 0.25 * a[:, 2:]
        for _ in range(nj):
            a[1:-1, :] = 0.25 * a[:-2, :] + 0.5 * a[1:-1, :] + 0.25 * a[2:, :]
        return a
    Ts = blur(T, 10, 5)
    need = np.maximum(0.0, T + 0.011 - (Ts + lift))
    for _ in range(3):                                   # Fehlbetrag ausweiten, dann glätten
        m = need.copy()
        m[:, 1:] = np.maximum(m[:, 1:], need[:, :-1]); m[:, :-1] = np.maximum(m[:, :-1], need[:, 1:])
        m[1:, :] = np.maximum(m[1:, :], need[:-1, :]); m[:-1, :] = np.maximum(m[:-1, :], need[1:, :])
        need = m
    Ts = Ts + lift + blur(need, 3, 2)
    print("JACKE Abstand zum Rumpf min %.4f" % float((Ts - T).min()))
    P = [[grid[j][i][3] + grid[j][i][2] * float(Ts[j, i]) for i in range(na)] for j in range(len(grid))]
    def normal(j, i):
        a, b = P[j][min(i + 1, na - 1)] - P[j][max(i - 1, 0)], P[min(j + 1, len(P) - 1)][i] - P[max(j - 1, 0)][i]
        n = a.cross(b).normalized()
        return n if n.dot(grid[j][i][2]) > 0 else -n
    grid = [[(P[j][i], normal(j, i), grid[j][i][0] + grid[j][i][1] * 0.002) for i in range(na)] for j in range(len(grid))]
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

def collar_band(name, bot, top, th, segs=10):
    """Stehkragen als rundes Band zwischen zwei Linien: unten sitzt es bündig in der Jackenkante, oben läuft es ruhig um
    den Hals; die Höhe darf sich entlang des Kragens ändern"""
    n = len(bot); bm = bmesh.new(); rings = []
    for i in range(n):
        c = (bot[i] + top[i]) * 0.5; h = (top[i] - bot[i]) * 0.5
        t = (bot[min(i + 1, n - 1)] + top[min(i + 1, n - 1)] - bot[max(i - 1, 0)] - top[max(i - 1, 0)]).normalized()
        nn = h.cross(t).normalized(); nn = nn if nn.dot(V((c.x, c.y - 0.01, 0))) > 0 else -nn
        rings.append([bm.verts.new(c + h * math.cos(a) + nn * (th * math.sin(a))) for a in [k * 2 * math.pi / segs for k in range(segs)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(segs):
            bm.faces.new([a[k], a[(k + 1) % segs], b[(k + 1) % segs], b[k]])
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(name, bm)

def jacket_parts(grid, bvh_j):
    """Hochgestellter Kragen (vorn offen), schmaler Saum, zwei senkrechte Lederriemen vorn mit großen Messingringen auf
    Brusthöhe. Hinten bleibt die Jacke ruhig, der Kragen sitzt niedrig und bündig auf der Jackenkante. Liefert (Jackenstoff, Leder, Messing)."""
    cloth, leather, brass = [], [], []
    top = grid[-1]
    pts, nrm = [], []
    up = V((0, 0, 1)); ax = V((0, 0.01, 0))
    zs = np.array([p.z for p, _ in top[1:-1]]); rs = np.array([math.hypot(p.x, p.y - 0.01) for p, _ in top[1:-1]])
    for a_ in (zs, rs):                                  # ruhige Linie: Höhe und Abstand entlang des Kragens glätten
        for _ in range(6):
            a_[1:-1] = 0.25 * a_[:-2] + 0.5 * a_[1:-1] + 0.25 * a_[2:]
    z_top = 0.3 * zs + 0.7 * float(zs.max()) + 0.036    # Oberkante fast waagerecht, auch wo die Jackenkante im Nacken tiefer liegt
    r_top = 0.5 * rs + 0.5 * float(rs.mean()) + 0.004
    print("KRAGEN Kante z %.3f..%.3f, Oberkante %.3f..%.3f" % (zs.min(), zs.max(), z_top.min(), z_top.max()))
    bot, tp = [], []
    for (p, n), z, r, zt, rt in zip(top[1:-1], zs, rs, z_top, r_top):
        nh = V((p.x, p.y - 0.01, 0)).normalized()
        bot.append(ax + nh * (r - 0.011) + up * (z - 0.008)); tp.append(ax + nh * rt + up * zt)
    cloth.append(collar_band("Kragen", bot, tp, 0.0125))
    hem = grid[0]
    cloth.append(ribbon("Saum", [p - n * 0.002 + up * 0.004 for p, n in hem], [n for _, n in hem], 0.017, 0.0105, segs=8))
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
    red = blob("Aermel", [("e", sh + V((0.01 * s, 0, -0.03)), (0.09, 0.095, 0.078)), ("c", sh, sh + u * SLEEVE_END, 0.088)], voxel=0.011, smooth=5)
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
        glass.append(drum("Glas%d" % i, c, (0, 0, 1), 0.02, 0.046, bevel=0.006, n=10))
        brass += [drum("KappeO%d" % i, c + V((0, 0, 0.054)), (0, 0, 1), 0.023, 0.012, bevel=0.004, n=14),
                  drum("KappeU%d" % i, c - V((0, 0, 0.052)), (0, 0, 1), 0.022, 0.009, bevel=0.004, n=14),
                  drum("Stopfen%d" % i, c + V((0, 0, 0.072)), (0, 0, 1), 0.011, 0.008, bevel=0.0, n=8)]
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

def sole_outline(cx, cy, wf, lf, wb, lb, n=40, e=2.6, ths=None):
    """Umriss der Sohle von oben: vorn (-y) breit und rund wie die Zehenkappe, hinten etwas schmaler um die Ferse;
    ths: eigene Winkel statt n gleichmäßiger"""
    pw = lambda v: math.copysign(abs(v) ** (2.0 / e), v)
    pts = []
    for th in (ths if ths is not None else [2 * math.pi * k / n for k in range(n)]):
        sx, cy_ = math.sin(th), -math.cos(th)
        w = wb + (wf - wb) * (1 - smoothstep(-0.35, 0.35, cy_))
        pts.append(V((cx + w * pw(sx), cy + (lf if cy_ < 0 else lb) * pw(cy_), 0.0)))
    return pts

def round_slab(name, outline, c, h, rb, rt, nb=3, nt=2):
    """flache Platte nach Umriss, unten kräftig gerundet (rb), oben weich abgekantet (rt): Sohle ohne Ecken (Schuhe des Agenten)"""
    n = len(outline); c = V((c[0], c[1], 0.0))
    nrm = []
    for i in range(n):
        t = outline[(i + 1) % n] - outline[i - 1]; t.z = 0; t.normalize()
        nn = V((t.y, -t.x, 0.0))
        nrm.append(nn if nn.dot(outline[i] - c) > 0 else -nn)
    prof = [(rb * (1 - math.cos(a)), rb * (1 - math.sin(a))) for a in np.linspace(0, math.pi / 2, nb + 1)]
    prof += [(h - rt + rt * math.sin(a), rt * (1 - math.cos(a))) for a in np.linspace(0, math.pi / 2, nt + 1)]
    bm = bmesh.new()
    rings = [[bm.verts.new(V((p.x, p.y, z)) - nrm[i] * ins) for i, p in enumerate(outline)] for z, ins in prof]
    bot, top = bm.verts.new(c), bm.verts.new(c + V((0, 0, h)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([bot, rings[0][j], rings[0][i]]); bm.faces.new([top, rings[-1][i], rings[-1][j]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[i], r0[j], r1[j], r1[i]])
    return finish(name, bm)

# Stiefel (linker Fuß, x = Knöchel): Sohle 0..SOLE_H; die Kristallkappe ist eine facettierte Halbschale, die vorn den Zeh
# bildet und unten auf der Sohle steht; hinten schneidet sie eine schräg nach hinten geneigte Ebene ab, über diese Kante
# läuft das Messingband von Sohle zu Sohle
SOLE_H = 0.062
TOE_C, TOE_R = V((0.0, -0.15, SOLE_H - 0.004)), V((0.114, 0.142, 0.13))
BAND_B0 = V((0.0, -0.125, SOLE_H - 0.004))             # Band am Fuß der Kappe
BAND_E2 = V((0.0, 0.12, 1.0)).normalized()             # in der Bandebene nach oben (neigt sich leicht nach hinten)
BAND_N = V((1, 0, 0)).cross(BAND_E2) * -1              # Normale der Bandebene, zeigt nach hinten

def toe_cap(x, seed):
    """facettierte Kristallkappe: Ikosaeder-Kugel als Ellipsoid, leicht unregelmäßig, unten und hinten glatt geschnitten"""
    C = TOE_C + V((x, 0, 0)); B0 = BAND_B0 + V((x, 0, 0))
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    rng = np.random.default_rng(seed)
    for v in bm.verts:
        d = V(v.co).normalized()
        v.co = C + V((d.x * TOE_R.x, d.y * TOE_R.y, d.z * TOE_R.z)) * (1.0 + rng.uniform(-0.02, 0.02))
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=C, plane_no=(0, 0, 1), clear_inner=True)
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=B0, plane_no=BAND_N, clear_outer=True)
    bmesh.ops.dissolve_degenerate(bm, dist=0.002, edges=bm.edges[:])
    me = bpy.data.meshes.new("Zehenkappe"); bm.to_mesh(me); bm.free()      # offene Schale: Flächen zeigen wie die Kugel nach außen
    for pl in me.polygons:
        pl.use_smooth = False
    return link(bpy.data.objects.new("Zehenkappe", me))

def toe_band(x):
    """Messingband über die Hinterkante der Kappe: flaches Band mit runden Kanten, beide Enden stecken in der Sohle"""
    C = TOE_C + V((x, 0, 0)); B0 = BAND_B0 + V((x, 0, 0)); Rb = TOE_R + V((0.007, 0.007, 0.007))
    e1 = V((1, 0, 0))
    def hit(d):
        q = V(((B0 - C).x / Rb.x, (B0 - C).y / Rb.y, (B0 - C).z / Rb.z)); dd = V((d.x / Rb.x, d.y / Rb.y, d.z / Rb.z))
        a, b, c = dd.dot(dd), 2 * q.dot(dd), q.dot(q) - 1
        return B0 + d * ((-b + math.sqrt(b * b - 4 * a * c)) / (2 * a))
    cen = [hit((e1 * math.sin(math.radians(p)) + BAND_E2 * math.cos(math.radians(p))).normalized()) for p in np.linspace(-90, 90, 21)]
    cen = [cen[0] + V((0, 0, -0.026))] + cen + [cen[-1] + V((0, 0, -0.026))]
    hw, ht, segs = 0.019, 0.0085, 12
    pw = lambda v: math.copysign(abs(v) ** (2.0 / 3.2), v)
    bm = bmesh.new(); rings = []
    for i, P in enumerate(cen):
        T = (cen[min(i + 1, len(cen) - 1)] - cen[max(i - 1, 0)]).normalized()
        W = (BAND_N - T * BAND_N.dot(T)).normalized(); No = T.cross(W)
        g = V(((P - C).x / Rb.x ** 2, (P - C).y / Rb.y ** 2, (P - C).z / Rb.z ** 2))
        if No.dot(g) < 0:
            No = -No
        rings.append([bm.verts.new(P + W * (hw * pw(math.cos(a))) + No * (ht * pw(math.sin(a))))
                      for a in [k * 2 * math.pi / segs for k in range(segs)]])
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(segs):
            bm.faces.new([r0[k], r0[(k + 1) % segs], r1[(k + 1) % segs], r1[k]])
    for r, sgn in ((rings[0], 1), (rings[-1], -1)):
        cc = bm.verts.new(sum((v.co for v in r), Vector((0, 0, 0))) / segs)
        for k in range(segs):
            bm.faces.new([cc, r[(k + 1) % segs], r[k]] if sgn > 0 else [cc, r[k], r[(k + 1) % segs]])
    return finish("Kappenfassung", bm)

SOLE_O = dict(cy=-0.078, wf=0.138, lf=0.233, wb=0.128, lb=0.227)     # Umriss der Sohle
TREAD_Z = 0.036                                        # bis hier reicht die Laufsohle mit Profil, darüber die glatte Zwischensohle
ARCH = (-0.072, -0.05, 0.016, 0.036)                    # Fußgewölbe: zwischen Ballen und Absatz ist die Laufsohle ausgespart
SHAFT_C, SHAFT_R = 0.011, (0.108, 0.111)               # Schaft: Mitte (y) und Halbmesser quer/längs
CUFF_ZB, CUFF_ZT = 0.262, 0.392                        # Stulpe: Unter- und Oberkante
CUFF_KY = 1.07                                         # die Stulpe ist längs etwas tiefer als breit (wie Schaft und Fuß)
CUFF_RI = (0.098, 0.109)                               # innen: unten am Schaft, oben die Öffnung um das Hosenbein
CUFF_RO = (0.130, 0.139)                               # außen: unten, oben (leicht ausgestellt wie umgeschlagenes Leder)
CUFF_LAP = (135.0, 0.011)                              # Überschlag der Stulpe vorn außen: Winkel und Stufe

def boot_sole(x, teeth=16):
    """Sohle aus einem Stück, flach und bündig mit dem Leder: unten die Laufsohle mit weichem Profil (flache Zähne rundum,
    unter dem Fußgewölbe ausgespart, so steht hinten ein Absatz), die Unterkante weich gerundet, darüber die glatte Zwischensohle"""
    ths = [2 * math.pi * (k + f) / teeth for k in range(teeth) for f in (0.0, 0.58, 0.68, 0.9)]      # Zahn, Flanke, Rille, Flanke
    groove = [i % 4 in (2, 3) for i in range(len(ths))]
    o_ = SOLE_O; outline = sole_outline(x, o_["cy"], o_["wf"], o_["lf"], o_["wb"], o_["lb"], ths=ths)
    n = len(outline); c = V((x, o_["cy"], 0.0))
    nrm = []
    for i in range(n):
        t = outline[(i + 1) % n] - outline[i - 1]; t.z = 0; t.normalize()
        nn = V((t.y, -t.x, 0.0))
        nrm.append(nn if nn.dot(outline[i] - c) > 0 else -nn)
    arch = [smoothstep(ARCH[0], ARCH[1], p.y) * (1.0 - smoothstep(ARCH[2], ARCH[3], p.y)) for p in outline]
    prof = [(0.0, 0.021, True), (0.004, 0.012, True), (0.011, 0.007, True), (TREAD_Z - 0.003, 0.0055, True),
            (TREAD_Z + 0.002, 0.005, False), (0.5 * (TREAD_Z + SOLE_H) + 0.002, 0.0055, False), (SOLE_H, 0.009, False)]            # (Höhe, Einzug, Profil): unten weich gerundet, oben bündig am Leder
    bm = bmesh.new(); rings = []
    for z, ins, tread in prof:
        ring = []
        for i, p in enumerate(outline):
            d = ins + (0.005 * (1.0 - arch[i]) if tread and groove[i] else 0.0)
            zz = z + (TREAD_Z - 0.006 - z) * arch[i] if tread and z < TREAD_Z - 0.006 else z
            ring.append(bm.verts.new(V((p.x, p.y, zz)) - nrm[i] * d))
        rings.append(ring)
    bot, top = bm.verts.new(c), bm.verts.new(c + V((0, 0, SOLE_H)))
    flat = []
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([bot, rings[0][j], rings[0][i]]); bm.faces.new([top, rings[-1][i], rings[-1][j]])
        for k, (r0, r1) in enumerate(zip(rings, rings[1:])):
            f = bm.faces.new([r0[i], r0[j], r1[j], r1[i]])
            if k < 0:
                flat.append(f)
    me = bpy.data.meshes.new("Sohle"); fl = set(flat); smooth = [f not in fl for f in bm.faces]
    bm.to_mesh(me); bm.free()
    for pl, sm in zip(me.polygons, smooth):
        pl.use_smooth = sm
    return link(bpy.data.objects.new("Sohle", me))

def boot_upper(x, ns=30):
    """Leder des Stiefels als eine glatte Form: unten folgt es dem Umriss der Sohle (rundum ein schmaler Rand der Sohle
    bleibt frei), hinten eine runde Ferse, vorn steigt der Spann hinter dem Messingband zum Schaft; der Schaft läuft gerade
    hoch und endet verdeckt in der Stulpe"""
    o_ = SOLE_O; h = SOLE_H - 0.01
    keys = [  # Höhe, halbe Breite vorn/hinten, Vorderkante, Hinterkante, Mitte, Rundung
        (SOLE_H - 0.008, o_["wf"] - 0.013, o_["wb"] - 0.012, o_["cy"] - o_["lf"] + 0.014, o_["cy"] + o_["lb"] - 0.013, o_["cy"], 2.6),
        (h + 0.031, 0.119, 0.112, -0.288, 0.135, -0.074, 2.6),
        (h + 0.066, 0.117, 0.112, -0.270, 0.135, -0.058, 2.55),
        (h + 0.096, 0.114, 0.111, -0.232, 0.132, -0.036, 2.45),
        (h + 0.121, 0.111, 0.110, -0.176, 0.129, -0.014, 2.35),
        (h + 0.144, 0.109, 0.109, -0.122, 0.125, 0.003, 2.2),
        (h + 0.168, SHAFT_R[0], SHAFT_R[0], SHAFT_C - SHAFT_R[1] - 0.004, SHAFT_C + SHAFT_R[1] + 0.002, SHAFT_C, 2.1),
        (0.262, SHAFT_R[0], SHAFT_R[0], SHAFT_C - SHAFT_R[1], SHAFT_C + SHAFT_R[1], SHAFT_C, 2.05),
        (CUFF_ZB + 0.045, SHAFT_R[0], SHAFT_R[0], SHAFT_C - SHAFT_R[1], SHAFT_C + SHAFT_R[1], SHAFT_C, 2.05)]
    K = np.array(keys); zs = np.concatenate([np.linspace(K[0, 0], K[6, 0], 11), [K[7, 0], K[-1, 0]]])
    col = [np.interp(zs, K[:, 0], K[:, j]) for j in range(1, 7)]
    for a in col:                                        # Knicke zwischen den Stützstellen glätten
        for _ in range(2):
            a[1:-3] = 0.25 * a[:-4] + 0.5 * a[1:-3] + 0.25 * a[2:-2]
    wf, wb, yf, yb, yc, ex = col
    bm = bmesh.new(); rings = []
    for i, z in enumerate(zs):
        ring = []
        for k in range(ns):
            th = 2 * math.pi * k / ns; sx, cy_ = math.sin(th), -math.cos(th)
            fr = 1 - smoothstep(-0.35, 0.35, cy_)                     # 1 vorn, 0 hinten
            e = min(ex[i], 2.25) + (ex[i] - min(ex[i], 2.25)) * fr      # die Ferse ist runder als die Fußspitze
            pw = lambda v: math.copysign(abs(v) ** (2.0 / e), v)
            w = wb[i] + (wf[i] - wb[i]) * fr
            ring.append(bm.verts.new(V((x + w * pw(sx), yc[i] + ((yc[i] - yf[i]) if cy_ < 0 else (yb[i] - yc[i])) * pw(cy_), z))))
        rings.append(ring)
    bot = bm.verts.new(V((x, yc[0], zs[0]))); top = bm.verts.new(V((x, yc[-1], zs[-1])))
    for k in range(ns):
        j = (k + 1) % ns
        bm.faces.new([bot, rings[0][j], rings[0][k]]); bm.faces.new([top, rings[-1][k], rings[-1][j]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[k], r0[j], r1[j], r1[k]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish("Stiefel", bm)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def rounded_profile(corners, radii, n=5):
    """geschlossener Umriss (r, z) durch Ecken, jede Ecke mit eigenem Rundungshalbmesser"""
    out = []; m = len(corners)
    for i, (c, rr) in enumerate(zip(corners, radii)):
        a, b = np.array(corners[i - 1], float), np.array(corners[(i + 1) % m], float); c = np.array(c, float)
        da, db = (a - c) / np.linalg.norm(a - c), (b - c) / np.linalg.norm(b - c)
        p0, p1 = c + da * rr, c + db * rr
        for t in np.linspace(0, 1, n):                 # quadratischer Bogen von p0 über die Ecke nach p1
            out.append(tuple((1 - t) ** 2 * p0 + 2 * (1 - t) * t * c + t ** 2 * p1))
    return out

def boot_cuff(x, ns=36):
    """umgeschlagene Stulpe als offener Lederring mit Wandstärke: oben taucht das Hosenbein mit Abstand hinein (dahinter
    ist es dunkel, keine Schnittkante), unten schmiegt sich der Ring an den Schaft; alle Kanten weich gerundet. Vorn
    außen liegt ein Ende der Stulpe über dem anderen (kleine Stufe wie in der Vorlage)."""
    prof = rounded_profile([(CUFF_RI[0], CUFF_ZB), (CUFF_RO[0], CUFF_ZB), (CUFF_RO[1], CUFF_ZT), (CUFF_RI[1], CUFF_ZT)],
                           [0.008, 0.02, 0.016, 0.01])
    a0 = CUFF_LAP[0]
    angs = sorted([360.0 * k / ns for k in range(ns)] + [a0 + 1.2])
    lap = lambda a: CUFF_LAP[1] * smoothstep(a0 - 75.0, a0 - 10.0, a) * (1.0 if a <= a0 + 0.1 else 0.0)
    bm = bmesh.new(); rings = []
    for ad in angs:
        a = math.radians(ad); ca, sa = math.cos(a), math.sin(a)
        ring = []
        for r, z in prof:
            out = smoothstep(CUFF_RI[0] + 0.006, CUFF_RO[0] - 0.004, r)                 # nur die Außenwand trägt den Überschlag
            rr = r + lap(ad) * out
            ring.append(bm.verts.new(V((x + rr * sa, SHAFT_C + rr * ca * CUFF_KY, z))))
        rings.append(ring)
    m = len(prof)
    for k in range(len(angs)):
        r0, r1 = rings[k], rings[(k + 1) % len(angs)]
        for i in range(m):
            bm.faces.new([r0[i], r1[i], r1[(i + 1) % m], r0[(i + 1) % m]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish("Stulpe", bm)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def boot(s):
    """kräftiger brauner Stiefel nach der Vorlage, aus klaren Formen: Sohle mit Profil und Absatz, das Leder als eine
    glatte Form von der Ferse über den Spann in den geraden Schaft, breite umgeschlagene Stulpe; vorn bildet eine
    facettierte Kristallkappe den Zeh, hinter ihr läuft ein sauberes Messingband von Sohle zu Sohle über den Fuß"""
    x = J["ankle"][0]
    up_ = boot_upper(x)
    # vor dem Band liegt das Leder ganz unter dem Kristall (sonst stäche es zwischen den Facetten durch)
    C = TOE_C + V((x, 0, 0)); B0 = BAND_B0 + V((x, 0, 0))
    for v in up_.data.vertices:
        p = V(v.co)
        if (p - B0).dot(BAND_N) < 0.012 and p.z > SOLE_H - 0.01:
            d = p - C; rho = math.sqrt((d.x / TOE_R.x) ** 2 + (d.y / TOE_R.y) ** 2 + (d.z / TOE_R.z) ** 2)
            if 0.86 < rho < 1.3:
                v.co = C + d * (0.86 / rho)
    up_.data.update()
    out = [up_, boot_sole(x), boot_cuff(x), toe_cap(x, 7), toe_band(x)]
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out

# ---------------------------------------------------------------- Schulterpolster mit drei Kristallen (links)

def shoulder_pad(bvh_j, bvh_s):
    """ovales braunes Lederpolster oben auf der linken Schulter (liegt auf Jacke und Ärmel, was höher ist), leicht erhöhter
    dunkler Lederrand, drei Kristalle; etwas nach außen gesetzt, damit es aus der Spielkamera neben dem Haar zu sehen ist"""
    hits = [b.ray_cast(V((0.29, 0.015, 2.0)), V((0, 0, -1)), 3.0)[0] for b in (bvh_j, bvh_s)]
    hit = max([h for h in hits if h is not None], key=lambda h: h.z)
    n = V((0.52, -0.12, 0.85)).normalized()          # nach oben und etwas nach vorn: von vorn eine Kappe, von hinten oben sichtbar
    v = V((0, 1, 0)); u = v.cross(n).normalized(); v = n.cross(u).normalized()
    c = hit + n * 0.03                              # über dem Ärmel: im Anschlag hebt sich die Schulterkugel an
    pad = ellip("Polster", c, (0.125, 0.108, 0.062), (u, v, n), segs=(24, 14))    # gewölbte Kappe wie in der Vorlage
    rim = loop_frame("Polsterrand", [c + (u * (0.12 * math.cos(a)) + v * (0.103 * math.sin(a))) + n * 0.006 for a in np.linspace(0, 2 * math.pi, 33)[:-1]],
                     n, 0.016, 0.02)
    top = c + n * 0.05
    cyan = [prism("KristallC", top + v * 0.004 - u * 0.012, (n + u * 0.12 - v * 0.04).normalized(), 0.1, 0.042, tip=1.05, twist=0.3)]
    pink = [prism("KristallP1", top - v * 0.066 + u * 0.004, (n - v * 0.42 + u * 0.08).normalized(), 0.058, 0.032, tip=1.0, twist=0.8),
            prism("KristallP2", top + v * 0.068 + u * 0.01, (n + v * 0.45 + u * 0.12).normalized(), 0.064, 0.032, tip=1.0, twist=0.1)]
    return [pad], [rim], cyan, pink

# ---------------------------------------------------------------- Dreiecks-Budget

# Wie Nerd, Biker und Lilli im Spiel (docs/MONSTER_EINBAU.md, tools/modelle_verkleinern.py): Jaspa wird gleich im Skript
# auf dieses Maß gebracht, weil das Werkzeug an den vielen aufliegenden Teilen (Riemen, Schnallen, Strähnen) zu viel
# schonen müsste. Davon bekommt die Armbrust WEAPON_TRIS, der Rest gehört Körper, Kopf und Gesicht.
TRI_BUDGET = 15900
WEAPON_TRIS = 2400
# Teile, an denen man Verlust zuerst sähe, bekommen anteilig mehr: Gesicht, Haarsträhnen, Finger und alles Runde
# (Brillenfassungen würden sonst eckig, Aufschläge und Stulpen zackig, die Hose stäche durch die Stulpe)
TRI_WEIGHT = {"Kopf_Netz": 1.8, "Haare": 1.3, "Hand.R_Netz": 1.3, "Hand.L_Netz": 1.3, "Ohr": 1.2, "Fassung": 3.0, "Becher": 3.0,
              "Glas": 2.0, "Stulpe": 2.4, "Aufschlag": 2.2, "Bund": 2.2, "Kappenfassung": 2.0, "Polsterrand": 2.0,
              "Spangenring": 2.0, "Polster": 1.5, "Jacke": 1.7, "Kragen": 1.6, "Saum": 1.6}
TRI_KEEP = ("Kristall", "Spange", "Braue", "Zehenkappe", "Dorn", "Steg", "Stern", "Vorrat", "Mitnehmer", "Sohle", "Stulpe")

def tri_count(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)

def budget(objs, total, floor=64):
    """große Teile anteilig verringern, bis alle zusammen höchstens total Dreiecke haben; Kleinteile (bis floor) und
    TRI_KEEP bleiben ganz"""
    fixed, items = 0, []
    for o in objs:
        n = tri_count(o); key = o.name.rstrip(".0123456789-")
        if n <= floor or key.startswith(TRI_KEEP):
            fixed += n
        else:
            items.append((o, n, TRI_WEIGHT.get(key, 1.0)))
    room = total - fixed
    want = lambda f: sum(min(n, max(floor, n * f * w)) for _, n, w in items)
    if want(1.0) <= room:
        return
    lo, hi = 0.0, 1.0
    for _ in range(40):
        f = (lo + hi) / 2
        lo, hi = (f, hi) if want(f) < room else (lo, f)
    for o, n, w in items:
        to_tris(o, int(min(n, max(floor, n * lo * w))))

# ---------------------------------------------------------------- Splitterarmbrust

CB_K = 1.3                                      # Maßstab der Armbrust
# im eigenen Maß (vor CB_K): x nach rechts außen (Schützensicht), y nach vorn = Schussrichtung, z nach oben; Ursprung im
# Schaft über dem Griff. Bogen und Sehne liegen waagerecht in der Ebene z = BOW_Z knapp über der Schiene: die Bogenarme
# gehen links und rechts vom Schaft ab, die Sehne läuft von beiden Endkappen zum Mitnehmer auf der Schiene.
BOW_Z, BOW_C, BOW_R = 0.058, 0.19, 0.18
NOCK = V((0.0, 0.072, BOW_Z))                   # gespannter Sehnenpunkt auf der Schiene
NOCK_FREE = BOW_C + BOW_R * math.cos(math.radians(98))   # entspannt: Sehne gerade zwischen den Endkappen
STAR_C = V((0.0, 0.114, 0.052))                 # eingelegter Stern, liegt flach auf der Schiene vor dem Mitnehmer
MUZZLE_L = V((0.0, 0.39, 0.04))
GRIP_C = V((0.0, -0.026, -0.09))                # Mitte des Pistolengriffs

def bow_pt(p):
    """Punkt auf dem Bogen (Winkel p in Grad, 0 = vorderster Punkt mitten im Bogenblock, ±98 = Endkappen links und rechts)"""
    return V((BOW_R * math.sin(math.radians(p)), BOW_C + BOW_R * math.cos(math.radians(p)), BOW_Z))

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
    P["brass"] += [rounded_box("Bogenblock", (0.0, 0.364, 0.02), (0.05, 0.036, 0.054), 0.012),
                   rounded_box("Band", (0.0, 0.268, -0.005), (0.036, 0.01, 0.038), 0.006)]
    arc = [bow_pt(p) for p in np.linspace(-98, 98, 23)]
    rad = [0.017 + 0.011 * math.cos(math.radians(p) * 0.92) for p in np.linspace(-98, 98, 23)]
    P["cyan"].append(sweep("Bogen", arc, rad, segs=6, flat=0.62, flat_axis=(0, 0, 1)))
    for p in (arc[0], arc[-1]):
        P["brass"].append(rounded_box("Endkappe", tuple(p + V((0, -0.006, 0))), (0.02, 0.02, 0.02), 0.007))
    # Mitnehmer: Messingdreieck auf der Schiene, die Spitze zeigt zum Schützen, die Sehne greift an seiner Mitte
    bm = bmesh.new()
    tri = [V((-0.024, NOCK.y + 0.012, 0.036)), V((0.024, NOCK.y + 0.012, 0.036)), V((0.0, NOCK.y - 0.026, 0.036))]
    vs = [bm.verts.new(p + V((0, 0, dz))) for dz in (0.0, 0.026) for p in tri]
    bm.faces.new(vs[:3]); bm.faces.new(vs[3:][::-1])
    for k in range(3):
        bm.faces.new([vs[k], vs[(k + 1) % 3], vs[3 + (k + 1) % 3], vs[3 + k]])
    P["nock"].append(finish("Mitnehmer", bm, smooth=False))
    for e in (arc[0], arc[-1]):
        P["string"].append(sweep("Sehne", [e.lerp(NOCK, t) for t in np.linspace(0, 1, 9)], [0.0055] * 9, segs=6))
    st, mid = star4("Stern", STAR_C, (0, 0, 1), (0, 1, 0), 0.028, 0.0095, 0.008)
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

AIM_O = V((-0.33, -0.28, 1.2))                  # Ursprung der Armbrust im Anschlag (Welt): rechts neben der Brust wie in der
AIM_YAW = -22.0                                 # Spielansicht der Vorlage, Mündung eine Spur nach außen
AIM_KW = dict(twist=-3.0, lean=4.0)             # Oberkörper dreht sich zur Armbrust und neigt sich leicht vor
SUPPORT_L = V((-0.045, 0.052, -0.032))          # hier stützt die linke Hand den Schaft (innen, unter der Schiene, vor dem Abzug)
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
    sc = M @ (SUPPORT_L * CB_K)
    F2 = (R3 @ V((0, 0.6, -0.8))).normalized(); B2 = (R3 @ V((-1, 0, 0))).normalized()
    wl = sc + B2 * (0.034 * k + 0.004) - F2 * (0.06 * k)                 # Handfläche innen am Schaft, Finger greifen darunter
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
    reach(arm, ".L", wl, (0.5, -0.35, -0.8)); turn_hand(arm, ".L", F2, B2)
    return M

def reach_report(arm, M):
    """Prüfung: wie weit die Arme im Anschlag gestreckt sind (über 0,97 erreicht die Hand den Griff nicht mehr sicher)"""
    (wr, _, _), (wl, _, _) = grip_targets(M)
    out = []
    for sfx, w in ((".R", wr), (".L", wl)):
        a = arm.data.bones["UpperArm" + sfx].length + arm.data.bones["ForeArm" + sfx].length
        out.append("%s %.2f" % (sfx, (w - bone_head(arm, "UpperArm" + sfx)).length / a))
    return " ".join(out)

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
    sleeves = {sg: sleeve(sg) for sg in (1, -1)}
    pd, pr, pc, pp = shoulder_pad(bvh_j, BVHTree.FromObject(sleeves[1][0], bpy.context.evaluated_depsgraph_get()))
    parts += [mark(o, T_LEATHER, G_BODY, "Shoulder.L") for o in pd] + [mark(o, T_RIM, G_BODY, "Shoulder.L") for o in pr]
    parts += [mark(o, T_CYAN, G_BODY, "Shoulder.L") for o in pc] + [mark(o, T_PINK, G_BODY, "Shoulder.L") for o in pp]
    for s, sfx in ((1, ".L"), (-1, ".R")):
        red, cuff = sleeves[s]
        red = to_tris(red, 700)
        parts += [mark(red, T_JACKET, G_BODY, "UpperArm" + sfx), mark(cuff, T_CREAM, G_BODY, "UpperArm" + sfx)]
        parts.append(mark(to_tris(forearm(s), 500), T_SKIN, G_BODY))
        b_up, b_sole, b_cuff, b_cap, b_rim = boot(s)
        parts += [mark(to_tris(b_up, 900), T_BOOT, G_BODY, "Foot" + sfx), mark(b_sole, T_SOLE, G_BODY, "Foot" + sfx),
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
    if os.environ.get("TEILE"):
        cnt = {}
        for o in parts:
            key = o.name.rstrip(".0123456789")
            cnt[key] = cnt.get(key, 0) + sum(len(p.vertices) - 2 for p in o.data.polygons)
        print("TEILE", sorted(cnt.items(), key=lambda kv: -kv[1]))
    budget(parts, TRI_BUDGET - WEAPON_TRIS - sum(tri_count(o) for o in eyes + [mouth]))
    g = join_parts(parts, "Jaspa")
    # Armbrust: im Anschlag bauen und in die Ruhelage der rechten Hand zurückrechnen (hängt starr an ihr)
    bpy.context.scene.render.fps = FPS
    reset_pose(arm)
    M = aim_pose(arm, **AIM_KW)
    print("STRECKUNG", reach_report(arm, M))
    rest = rest_of(arm, M)
    W = weapon_parts()
    wparts = []
    for key, t in (("wood", T_WOOD), ("brass", T_BRASS), ("cyan", T_CYAN), ("dark", T_DARK), ("nock", T_BRASS), ("star", T_CYAN), ("starmid", T_BRASS)):
        for o in W[key]:
            o.data.transform(rest); o.data.update()
            bone = {"nock": "Nock", "star": "Stern", "starmid": "Stern"}.get(key, "Hand.R")
            wparts.append((o, t, bone))
    caps = [rest @ (bow_pt(p) * CB_K) for p in (-98, 98)]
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
    budget([o for o, _, _ in wparts], WEAPON_TRIS - sum(tri_count(o) for o in W["string"]), floor=48)
    if os.environ.get("TEILE"):
        print("WAFFE", sum(len(p.vertices) - 2 for o, _, _ in wparts for p in o.data.polygons), sorted(((o.name, len(o.data.polygons)) for o, _, _ in wparts), key=lambda kv: -kv[1])[:12])
    wobj = join_parts([o for o, _, _ in wparts] + W["string"], "Armbrust")
    # Kristalle bleiben facettiert, alles andere weich
    for o in (g, wobj):
        tg = np.rint(part_tags(o)).astype(int)
        for p in o.data.polygons:
            p.use_smooth = tg[p.vertices[0]] not in (T_CYAN, T_PINK)
    if form:
        flat_materials(g); flat_materials(wobj)
        g = join_parts([g, wobj], "Jaspa")
    else:
        # Verdeckung getrennt: in der Ruhelage hängt die Armbrust neben dem Bein, das soll keine Schatten auf beide werfen
        ao = np.concatenate([vertex_ao(g, rays=16, dist=0.26), vertex_ao(wobj, rays=12, dist=0.12)])
        g = join_parts([g, wobj], "Jaspa")
        g.data.materials.clear()
        g.data.materials.append(image_material("Jaspa", int(os.environ.get("TEXTUR", "2048")), color=(0.8, 0.5, 0.5), rough=0.6))
        bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(34), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
        paint(g, ao, rest, M)
        split_materials(g)
    g = join_parts([g] + [mark(o, T_EYE, G_HEAD, "Head") for o in eyes] + [mark(mouth, T_MOUTHD, G_HEAD, "Head")], "Jaspa")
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
        aim_pose(arm, M, lean=AIM_KW["lean"] - 2.5 * recoil + kw.pop("lean", 0.0), twist=AIM_KW["twist"] + kw.pop("twist", 0.0), **kw)
        set_string(arm, drawn, star)
    idle = [(i * 4, (lambda t=i / 12.0: aim(breathe=1.2 * S(t), sway=S(t, 0.2), nod=0.8 * S(t, 0.1)))) for i in range(13)]
    # Menü-Haltung: der Blick wandert nur zur rechten Seite (0,5° bis 4,5°); ab etwa 0° zur Polsterseite berühren die
    # Haarspitzen das Schulterpolster (Abnahme Punkt 5)
    pose = [(i * 6, (lambda t=i / 8.0: aim(breathe=1.0 * S(t), sway=0.6 * S(t, 0.2), look=2.5 + 2.0 * S(t, 0.3)))) for i in range(9)]
    # Schuss (0,4 s): Bild 0 im Anschlag gespannt; Bild 1 schnellt die Sehne vor, der Stern ist fort; kleiner Rückstoß;
    # ab Bild 9 wird nachgeladen, Bild 11 wieder gespannt mit Stern, Bild 12 = Bild 0
    shoot = [(0, lambda: aim()), (1, lambda: aim(recoil=0.35, drawn=0.0, star=False)), (3, lambda: aim(recoil=1.0, drawn=0.0, star=False)),
             (6, lambda: aim(recoil=0.45, drawn=0.0, star=False)), (9, lambda: aim(recoil=0.1, drawn=0.0, star=False)),
             (10, lambda: aim(recoil=0.05, drawn=0.5, star=False)), (11, lambda: aim(drawn=1.0, star=True)), (12, lambda: aim())]
    def cheer(t):
        up = 0.5 + 0.5 * S(t * 2); h = 0.08 * abs(S(t))
        pose_base(arm, hop=h, lean=-4, twist=4, nod=-4, look=10.0)          # Blick zur Armbrust, weg vom Polster (Haube berührt es sonst)
        # hochgehaltene Armbrust auf der Seite (Bogenarme vorn und hinten, nicht zum Kopf), Griff nach außen
        M = weapon_matrix(V((-0.47, -0.12, 1.47 + 0.06 * up + h)), yaw=-4.0, pitch=62.0, roll=-90.0)
        (wr, F, B), _ = grip_targets(M)
        reach(arm, ".R", wr, (-0.8, 0.3, -0.2)); turn_hand(arm, ".R", F, B)
        wl = V((0.36, -0.22, 1.2 + 0.1 * up + h))
        reach(arm, ".L", wl, (0.8, 0.2, -0.6)); turn_hand(arm, ".L", V((0.15, -0.3, 1.0)), V((0.3, 0.9, 0.0)))
        set_string(arm, 1.0, True)
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    make_actions_scale(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Bemalung

# Farben aus dem Referenzblatt (je dunkel, mittel, hell): Rosenquarz-Rosa, Jaspis-Rot, Creme, Schieferblaugrau, Messing,
# Kristall-Cyan, braunes Leder
SKIN = ((0.8, 0.47, 0.37), (0.97, 0.71, 0.56), (1.0, 0.86, 0.73))
HAIR = ((0.6, 0.14, 0.27), (0.92, 0.37, 0.48), (1.0, 0.6, 0.65))
JACK = ((0.36, 0.07, 0.07), (0.64, 0.17, 0.14), (0.84, 0.33, 0.25))
CREAM = ((0.72, 0.6, 0.46), (0.93, 0.84, 0.68), (1.0, 0.97, 0.88))
PANTS = ((0.12, 0.11, 0.17), (0.25, 0.23, 0.34), (0.4, 0.38, 0.5))
LEATH = ((0.24, 0.11, 0.06), (0.46, 0.25, 0.14), (0.67, 0.43, 0.27))
BOOT = ((0.32, 0.15, 0.08), (0.6, 0.32, 0.19), (0.82, 0.53, 0.35))
SOLE = ((0.2, 0.1, 0.06), (0.37, 0.2, 0.115), (0.52, 0.31, 0.19))
BRASS = ((0.46, 0.26, 0.05), (0.86, 0.61, 0.2), (1.0, 0.89, 0.52))
CYAN = ((0.1, 0.45, 0.66), (0.3, 0.82, 0.94), (0.82, 1.0, 1.0))
PINK = ((0.62, 0.22, 0.4), (0.94, 0.5, 0.68), (1.0, 0.81, 0.89))
WOOD = ((0.2, 0.09, 0.05), (0.41, 0.21, 0.12), (0.62, 0.36, 0.22))

def bleed(col, cov, n=8):
    """Farbe über die Ränder der Abwicklungsstücke hinauslaufen lassen, damit an den Nähten keine Grundfarbe durchblitzt"""
    col = np.array(col, dtype=np.float32); cov = cov.copy()
    for _ in range(n):
        acc = np.zeros_like(col); cnt = np.zeros(cov.shape, dtype=np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (1, -1), (-1, 1), (-1, -1)):
            c = np.roll(cov, (dy, dx), (0, 1)); acc += np.roll(col, (dy, dx), (0, 1)) * c[..., None]; cnt += c
        new = (~cov) & (cnt > 0)
        col[new] = acc[new] / cnt[new][:, None]; cov = cov | new
    return col, cov

def part_groups(g):
    v = np.zeros(len(g.data.vertices), np.float32)
    g.data.attributes["gruppe"].data.foreach_get("value", v)
    return v

def paint(g, ao, wrest, waim):
    """Comic-Bemalung im Raum: drei Töne je Farbe nach der Lichtrichtung, Verdeckung in den Fugen (Haarsträhnen, Kanten),
    wenige gemalte Einzelheiten (Knopfleiste am Hemd, Rückennaht, Wangenröte, Holzmaserung, Sohlenprofil). Die Armbrust
    wird in ihrem eigenen Maß und mit dem Licht aus dem Anschlag bemalt."""
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    AO = texel_values(T, ao)
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    weapon = np.rint(texel_values(T, part_groups(g))).astype(int) == G_WEAPON
    Wi = wrest.inverted(); A = np.array(Wi.to_3x3(), np.float32); t0 = np.array(tuple(Wi.translation), np.float32)
    PL = (P @ A.T + t0) / CB_K                                                       # Lage im Maß der Armbrust
    Rn = np.array(waim.to_3x3() @ wrest.to_3x3().inverted(), np.float32)
    N = np.where(weapon[..., None], N @ Rn.T, N)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x)
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    tone = lambda c3, dark, k=0.45: mix(three(c3[0], c3[1], c3[2], lit), dark, k * occ)
    skin = tone(SKIN, (0.62, 0.32, 0.26), 0.4)
    # ---- Rumpf: Hemd (Knopfleiste mit drei Knöpfen), Hals, Hose
    bd = sel(T_PANTS)
    rxy = np.hypot(x, y - 0.005)
    neck = ((z > 1.305) & (rxy < 0.085)).astype(np.float32) * bd
    pants = (z < BELT_Z + 0.02).astype(np.float32) * bd
    sh = tone(CREAM, (0.5, 0.38, 0.27))
    front = (N[..., 1] < -0.3) & (y < 0)
    sh = mix(sh, CREAM[0], 0.6 * smoothstep(0.005, 0.002, ax) * front * (z > 1.13) * (z < 1.3))                       # Knopfleiste
    for bz in (1.27, 1.22, 1.17):
        sh = mix(sh, (0.42, 0.25, 0.15), 0.95 * smoothstep(0.011, 0.007, np.hypot(x, z - bz)) * front)
    sh = mix(sh, CREAM[0], 0.5 * smoothstep(0.006, 0.002, np.abs(z + 0.08 * rxy - 1.3)) * (rxy < 0.1))                    # Kragensteg
    lay(bd, sh)
    pc = tone(PANTS, (0.07, 0.06, 0.1))
    pc = mix(pc, PANTS[0], 0.3 * smoothstep(0.5, 0.75, fbm3(P * f3((1.0, 1.0, 2.6)), 5.0, 21, 3)))                       # weiche Falten
    lz = [J["ankle"][2], J["knee"][2], J["hip"][2] + 0.02]                                  # Beinachse: Knöchel, Knie, Hüfte
    leg_x = np.interp(z, lz, [J["ankle"][0], J["knee"][0], J["hip"][0]]); leg_y = np.interp(z, lz, [J["ankle"][1], J["knee"][1], 0.005])
    pc = mix(pc, PANTS[0], 0.5 * smoothstep(0.0055, 0.002, np.abs(y - leg_y)) * (np.sign(x) * N[..., 0] > 0.5) * (ax > leg_x) * (z < 0.72))   # Seitennaht außen am Bein
    lay(pants, pc)
    lay(neck, skin)
    # ---- Haut: Kopf, Ohren, Unterarme; Wangen leicht gerötet
    sk = sel(T_SKIN)
    blush = smoothstep(0.055, 0.0, np.hypot(ax - 0.125, (z - 1.5) * 1.3)) * (y < -0.1)
    lay(sk, mix(skin, (0.98, 0.5, 0.5), 0.32 * blush))
    lay(sel(T_BROW), tone(((0.12, 0.06, 0.04), (0.25, 0.13, 0.09), (0.4, 0.23, 0.16)), (0.08, 0.04, 0.03), 0.3))
    # ---- Haare: rosa, tiefe Fugen zwischen den Strähnen, oben ein heller Glanz
    hc = tone(HAIR, (0.55, 0.14, 0.25), 0.5)                                       # Fugen dunkler Rosaton, nicht lila
    hc = mix(hc, HAIR[2], 0.35 * smoothstep(0.55, 0.85, lit) * smoothstep(0.6, 0.75, fbm3(P * f3((3.0, 3.0, 1.0)), 9.0, 5, 3)))
    lay(sel(T_HAIR), hc)
    # ---- Jacke: Jaspis-Rot, Mittelnaht am Rücken
    jc = tone(JACK, (0.22, 0.03, 0.04), 0.16)                                      # ruhige Fläche: Fugen nur leicht abgedunkelt
    back = (N[..., 1] > 0.3) & (z < 1.25) & (ax < 0.2)
    jc = mix(jc, JACK[0], 0.7 * smoothstep(0.006, 0.002, ax) * back)
    lay(sel(T_JACKET), jc)
    lay(sel(T_CREAM), tone(CREAM, (0.5, 0.38, 0.27)))
    lay(sel(T_SHIRT), tone(CREAM, (0.5, 0.38, 0.27)))
    # ---- Leder, Stiefel, Sohle
    lc = tone(LEATH, (0.14, 0.06, 0.03), 0.5)
    lc = mix(lc, LEATH[0], 0.2 * smoothstep(0.5, 0.75, fbm3(P * f3((1.0, 1.0, 1.6)), 7.0, 3, 3)))
    lay(sel(T_LEATHER), lc)
    lay(sel(T_RIM), tone(((0.13, 0.06, 0.03), (0.27, 0.13, 0.07), (0.42, 0.24, 0.14)), (0.08, 0.03, 0.02), 0.4))   # Polsterrand
    bt = tone(BOOT, (0.18, 0.08, 0.04), 0.5)
    # Fersenkappe: etwas dunkleres Lederfeld hinten, oben rund begrenzt (hinten am höchsten, fällt zu den Seiten zur Sohle),
    # mit einer Naht am Rand; darüber die Mittelnaht des Schafts
    arc = 0.215 - 7.5 * (SHAFT_C + SHAFT_R[1] + 0.012 - y) ** 2
    low = (y > -0.03) * (z < CUFF_ZB)
    bt = mix(bt, BOOT[0], 0.3 * smoothstep(0.004, -0.004, z - arc) * low)
    bt = mix(bt, (0.2, 0.09, 0.05), 0.65 * smoothstep(0.0055, 0.002, np.abs(z - arc)) * low)
    bt = mix(bt, (0.2, 0.09, 0.05), 0.5 * smoothstep(0.0045, 0.0015, np.abs(ax - J["ankle"][0])) * (N[..., 1] > 0.6) * (z > arc + 0.004) * (z < CUFF_ZB))
    lay(sel(T_BOOT), bt)
    so = tone(SOLE, (0.08, 0.03, 0.02), 0.4)
    so = mix(so, SOLE[0], 0.45 * (z < TREAD_Z).astype(np.float32))                              # Laufsohle dunkler als die Zwischensohle
    lay(sel(T_SOLE), so)
    # ---- Messing, Kristalle, Gläser
    lay(sel(T_BRASS), tone(BRASS, (0.3, 0.16, 0.03), 0.35))
    cy = sel(T_CYAN); cc = three(CYAN[0], CYAN[1], CYAN[2], lit)
    lay(cy, cc); em += cc * (0.22 * cy)[..., None]
    pk = sel(T_PINK); pcol = three(PINK[0], PINK[1], PINK[2], lit)
    lay(pk, pcol); em += pcol * (0.1 * pk)[..., None]
    ln = sel(T_LENS)
    lc2 = gradient((0.46, 0.08, 0.2), (0.86, 0.3, 0.46), np.clip(N[..., 2] * 0.6 + 0.4, 0, 1))
    lc2 = mix(lc2, (1.0, 0.9, 0.94), 0.75 * smoothstep(0.72, 0.9, N[..., 2] - 0.4 * N[..., 1]) * smoothstep(0.6, 0.9, lit))   # kleiner Glanzpunkt
    lay(ln, lc2)
    gl = sel(T_GLASS); gc = three((0.2, 0.6, 0.72), (0.5, 0.88, 0.95), (0.86, 1.0, 1.0), lit)
    gc = mix(gc, (0.9, 1.0, 1.0), 0.5 * smoothstep(0.6, 0.8, fbm3(P * f3((1.0, 1.0, 0.4)), 40.0, 8, 2)))                  # Splitter im Glas
    lay(gl, gc); em += gc * (0.18 * gl)[..., None]
    # ---- Armbrust: Holz mit Maserung längs des Schafts, dunkles Fenster, helle Sehne
    wd = sel(T_WOOD)
    grain = fbm3(PL * f3((7.0, 1.0, 7.0)), 9.0, 13, 3)
    wc = tone(WOOD, (0.12, 0.05, 0.03), 0.45)
    wc = mix(wc, WOOD[0], 0.35 * smoothstep(0.52, 0.7, grain)); wc = mix(wc, WOOD[2], 0.15 * smoothstep(0.35, 0.2, grain))
    lay(wd, wc)
    dk = sel(T_DARK); dc = gradient((0.05, 0.1, 0.14), (0.1, 0.24, 0.3), np.clip(lit, 0, 1))
    lay(dk, dc); em += dc * (0.2 * dk)[..., None]
    lay(sel(T_STRING), tone(((0.7, 0.62, 0.48), (0.95, 0.89, 0.74), (1.0, 0.98, 0.9)), (0.5, 0.42, 0.3), 0.3))
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

def split_materials(g):
    """nach der Bemalung: dasselbe Bild, aber Messing metallisch, Kristalle und Gläser glatt, Leder etwas glänzend"""
    base = g.data.materials[0]
    def variant(name, rough, metal=0.0):
        m = base.copy(); m.name = name
        pr = m.node_tree.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = rough; pr.inputs["Metallic"].default_value = metal
        g.data.materials.append(m)
        return len(g.data.materials) - 1
    i_metal, i_crys, i_lea = variant("Metall", 0.34, 0.6), variant("Kristall", 0.12), variant("Leder", 0.56)
    tags = np.rint(part_tags(g)).astype(int)
    for p in g.data.polygons:
        t = tags[p.vertices[0]]
        p.material_index = i_metal if t == T_BRASS else i_crys if t in (T_CYAN, T_PINK, T_LENS, T_GLASS) else i_lea if t in (T_LEATHER, T_BOOT, T_RIM) else 0

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
