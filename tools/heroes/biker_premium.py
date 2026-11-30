# Biker (Wunsch 28.11.2026, Überarbeitung nach Kommentar 29.11.): bezahlter Held in der Detailtiefe des neuen Fünkchen,
# nachgebaut nach Vorlage_Raw/Nerd_Biker_Premium_v1/biker.png (LIESMICH_CLAUDE.md). Aufruf:
#   blender -b -P tools/heroes/biker_premium.py -- biker <ziel.glb>
# Aufbau wie eine Gliederfigur, damit alles sauber getrennt bleibt: Rumpf mit Hemd, Hals und Hose ist eine Haut; die
# Lederjacke ist eine eigene Schale darüber (echte Kanten am Ausschnitt und am Saum); Ärmel, Unterarme und Fäuste sind
# eigene starre Teile mit Kugelgelenk in Schulter, Ellbogen und Handgelenk. Helm mit geschlossenem Visier ist starr
# (kein Gesicht dahinter) und sitzt nur auf dem Kopf, darunter bleibt ein kurzer Hals sichtbar.
# Waffe (Wunsch 29.11.): eine Kette in der rechten Hand; beim Angriff („Shoot“) schwingt er sie nach vorn.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *
_rounded_box = rounded_box
rounded_box = lambda name, c, half, r, rot=None: _rounded_box(name, c, half, r, rot, segs=2)   # kleine Beschläge: zwei Stufen an den Kanten genügen

HC = Vector((0.0, -0.01, 1.76))                 # Helmmitte
HELM_R = (0.41, 0.44, 0.40)   
J = dict(hips=(0, 0, 0.8), spine=(0, 0, 0.93), chest=(0, 0, 1.07), neck=(0, 0.005, 1.27), head=(0, 0.005, 1.37), top=(0, 0.005, 2.0),
         clav=(0.07, 0, 1.25), shoulder=(0.285, 0, 1.215), elbow=(0.41, 0, 0.985), wrist=(0.51, -0.01, 0.765), palm=(0.55, -0.02, 0.67),
         hip=(0.125, 0, 0.78), knee=(0.168, -0.008, 0.52), ankle=(0.21, 0, 0.26), toe=(0.235, -0.3, 0.06))        # breiter Stand wie in der Vorlage
HAND_K = 1.55
BELT_Z = 0.895
V_Z = 1.115                                     # hier öffnet sich die Jacke zum Ausschnitt
HEM_Z = 0.94                                    # Saum der kurzen Jacke, knapp über dem Gürtel
TOE_OUT = 9.0                                   # Fußspitzen leicht nach außen
V = lambda p: Vector(p)
HAND_ORIGIN = {}                                # Ansatzpunkt der Hände in der Ruhelage
side = lambda p, s: Vector((p[0] * s, p[1], p[2]))

T_BODY, T_JACKET, T_ARM, T_GLOVE, T_HELM, T_VISOR, T_RIM, T_BOOT, T_METAL, T_LEATHER, T_TEAL, T_PAD, T_SOLE, T_FINGER, T_THUMB = range(15)
G_BODY, G_HEAD, G_HANDL, G_HANDR = range(4)

# ---------------------------------------------------------------- Rumpf, Jacke

def body_shape():
    """Rumpf im Hemd, kurzer Hals, Hose: eine Haut. Die Arme gehören nicht dazu."""
    parts = [("e", (0, 0, 1.09), (0.24, 0.182, 0.17)), ("e", (0, 0, 0.97), (0.222, 0.172, 0.12)),        # Brust, Taille
             ("e", (0, 0, 0.83), (0.232, 0.18, 0.115)),                                                  # Becken
             ("c", (0, 0.005, 1.18), (0, 0.005, 1.42), 0.094)]                                           # kurzer, kräftiger Hals
    for s in (1, -1):
        parts.append(("e", (0.185 * s, 0, 1.21), (0.105, 0.125, 0.085)))                                # Schulterpartie
        hp, kn, an = side(J["hip"], s), side(J["knee"], s), side(J["ankle"], s)
        parts += [("c", hp, kn, 0.128), ("c", kn, an + V((0, 0, 0.12)), 0.124)]                              # weite Hosenbeine: füllen den Stiefelschaft
    return blob("Koerper", parts, voxel=0.012, smooth=6)

def open_width(z):
    """halbe Breite der offenen Jacke in der Höhe z: wie in der Vorlage steht sie von oben bis zum Saum weit offen, das
    Hemd ist bis zum Gürtel zu sehen"""
    t = min(max((z - HEM_Z) / (1.3 - HEM_Z), 0.0), 1.0)
    return 0.1 - 0.014 * t

def jacket_shell(bvh, lift=0.02, na=38):
    """Kurze Lederjacke als eigene Schale über dem Rumpf, vorn offen. Liefert die Schale und ihr Gitter:
    grid[j][i] = (Punkt außen, Flächenrichtung), Reihen j vom Saum zum Kragen, i rundum von der linken Kante über den
    Rücken zur rechten Kante (die Kanten liegen exakt am Ausschnitt, dort setzen Reißverschluss und Aufschläge an)."""
    rows = [(V((0, 0, z)), 0.0) for z in np.linspace(HEM_Z, 1.08, 10)] + [(V((0, 0, 1.08)), math.radians(e)) for e in (6, 12, 18, 24, 30, 36, 42, 47, 52, 56)]
    def cast(O, el, az):
        d = V((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
        hit, n, _, _ = bvh.ray_cast(O, d, 3.0)
        return hit, n
    grid = []
    for j, (O, el) in enumerate(rows):
        lo, hi = 0.0, math.radians(75)
        for _ in range(24):                                                                              # Winkel der Ausschnittkante suchen
            mid = (lo + hi) / 2; hit, _ = cast(O, el, mid)
            lo, hi = (mid, hi) if hit.x < open_width(hit.z) else (lo, mid)
        a0 = (lo + hi) / 2; row = []
        for i in range(na):
            hit, n = cast(O, el, a0 + (2 * math.pi - 2 * a0) * i / (na - 1))
            flare = 0.01 * max(0.0, 1 - j / 2.0)                                                         # am Saum steht die Jacke leicht ab
            row.append((hit + n * (lift + flare), n, hit + n * 0.002))
        grid.append(row)
    bm = bmesh.new(); nj = len(grid)
    vo = [[bm.verts.new(p) for p, _, _ in row] for row in grid]
    for j in range(nj - 1):
        for i in range(na - 1):
            bm.faces.new([vo[j][i], vo[j][i + 1], vo[j + 1][i + 1], vo[j + 1][i]])
    border = [(0, i) for i in range(na)] + [(j, na - 1) for j in range(1, nj)] + [(nj - 1, i) for i in range(na - 2, -1, -1)] + [(j, 0) for j in range(nj - 2, 0, -1)]
    vi = [bm.verts.new(grid[j][i][2]) for j, i in border]                                                # Kanten: zurück bis auf den Rumpf, so hat das Leder Dicke
    for k in range(len(border)):
        (j0, i0), (j1, i1) = border[k], border[(k + 1) % len(border)]
        bm.faces.new([vo[j0][i0], vi[k], vi[(k + 1) % len(border)], vo[j1][i1]])
    return finish("Jacke", bm), [[(p, n) for p, n, _ in row] for row in grid]

def smooth_line(P, m=3, extra=()):
    """Linie durch die Punkte weich nachzeichnen (Catmull-Rom), m Stücke je Abschnitt; extra: Listen gleicher Länge
    (Richtungen, Breiten), die mit gestreckt werden. So gibt es an Ecken runde Bögen statt Knicke."""
    n = len(P)
    def cr(Q, i, f):
        p0, p1, p2, p3 = Q[max(i - 1, 0)], Q[i], Q[i + 1], Q[min(i + 2, n - 1)]
        return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)
    out = [[] for _ in range(1 + len(extra))]
    for i in range(n - 1):
        for k in range(m):
            f = k / float(m)
            out[0].append(cr(P, i, f))
            for q, E in enumerate(extra):
                out[q + 1].append(E[i] * (1 - f) + E[i + 1] * f)
    out[0].append(P[-1])
    for q, E in enumerate(extra):
        out[q + 1].append(E[-1])
    return out if extra else out[0]

def band(name, pts, normals, widths, th, segs=8):
    """wie ribbon, aber mit eigener Breite je Punkt (Aufschlag: oben breit, läuft unten aus)"""
    P = [Vector(p) for p in pts]; n = len(P); bm = bmesh.new(); rings = []
    for i in range(n):
        t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        nn = Vector(normals[i]); nn = (nn - t * nn.dot(t)).normalized(); c = t.cross(nn)
        rings.append([bm.verts.new(P[i] + c * (widths[i] * math.cos(a)) + nn * (th * math.sin(a))) for a in [k * 2 * math.pi / segs for k in range(segs)]])
    for a, b in zip(rings, rings[1:]):
        for k in range(segs):
            bm.faces.new([a[k], a[(k + 1) % segs], b[(k + 1) % segs], b[k]])
    bm.faces.new(rings[0][::-1]); bm.faces.new(rings[-1])
    return finish(name, bm)

LAPEL = ((0.086, 1.272), (0.234, 1.204), (0.104, 1.03))         # Aufschlag (x, z): Ecke am Hals, äußere obere Ecke, Knickpunkt an der Jackenkante

def jacket_parts(grid, bvh):
    """Was auf der offenen Jacke liegt, an beiden Vorlagenbildern abgelesen: Der Aufschlag ist ein großes Dreieck (vom
    Hals zur äußeren oberen Ecke und hinab zum Knickpunkt an der Jackenkante). Der Reißverschluss sitzt an der
    Jackenkante: als kräftige silberne Kante läuft er von der äußeren Ecke des Aufschlags schräg zur Brust und dann
    senkrecht an der Kante hinab bis zum Saum; rechts endet er im großen Schieber. Darüber liegt der Kragen als eigenes,
    deutlich abgesetztes Stück um den Nacken, mit je einer Spitze samt Niete auf der Schulter. Dazu die schräge
    Taschenklappe mit Niete rechts und der Bund am Saum. Liefert (Leder, Metall)."""
    leather, metal = [], []
    nj, na = len(grid), len(grid[0])
    def on(x, z, lift):
        for dz in (0.0, -0.01, -0.02, -0.035, -0.05):
            hit, n, _, _ = bvh.ray_cast(V((x, -1.5, z + dz)), V((0, 1, 0)), 4.0)
            if hit is not None and n.y < -0.05:
                return hit + n * lift, n
        raise RuntimeError("Jacke nicht getroffen bei %.3f %.3f" % (x, z))
    for s in (1, -1):
        N_, C_, B_ = [V((x * s, 0, z)) for x, z in LAPEL]
        tri = [N_, C_, B_]; outline = []
        for k in range(3):                                                                                # Dreieck mit weich gerundeten Ecken
            P, prev, nxt = tri[k], tri[k - 1], tri[(k + 1) % 3]
            outline += [P + (prev - P) * 0.14, P * 0.84 + (prev + nxt) * 0.08, P + (nxt - P) * 0.14, P + (nxt - P) * 0.38, P + (nxt - P) * 0.62]
        cen = (N_ + C_ + B_) / 3.0
        bm = bmesh.new(); m = len(outline)
        top = [[bm.verts.new(on(q.x, q.z, 0.017 * min(1.0, 2.2 * (1 - r) + 0.55))[0]) for q in [cen + (o - cen) * r for o in outline]] for r in (1.0, 0.72, 0.4)]
        mid = bm.verts.new(on(cen.x, cen.z, 0.017)[0]); skirt = [bm.verts.new(on(o.x, o.z, 0.0)[0]) for o in outline]
        order = (lambda q: q) if s > 0 else (lambda q: q[::-1])
        for k in range(m):
            k1 = (k + 1) % m
            bm.faces.new(order([skirt[k], skirt[k1], top[0][k1], top[0][k]]))
            for r0, r1 in zip(top, top[1:]):
                bm.faces.new(order([r0[k], r0[k1], r1[k1], r1[k]]))
            bm.faces.new(order([top[-1][k], top[-1][k1], mid]))
        leather.append(finish("Aufschlag%d" % s, bm))
        # Reißverschluss: sitzt an der Jackenkante. Auf dem Aufschlag ist das die schräge untere Kante, darunter die Vorderkante.
        e = (B_ - C_).normalized(); inw = V((-e.z, 0, e.x)) * s; inw = inw if (cen - C_).dot(inw) > 0 else -inw
        zl = [on(*(lambda q: (q.x, q.z))(C_ + e * ((B_ - C_).length * t) + inw * 0.02), 0.028)[0] for t in (0.08, 0.3, 0.5, 0.7, 0.88)]
        xb = B_.x + 0.012 * s
        zl += [on(xb, z, 0.012)[0] for z in (B_.z - 0.03, B_.z - 0.055, 0.985, HEM_Z + 0.012)]
        zl = smooth_line(zl, 3)
        metal.append(sweep("Zipper%d" % s, zl, [0.0135] * len(zl), segs=8))
        end, n_end = on(xb, HEM_Z + 0.004, 0.014)
        if s < 0:                                                                                         # rechts: großer Schieber mit Öse, wie in der Vorlage
            metal += [rounded_box("Schieber", end + V((0, -0.004, -0.02)), (0.022, 0.011, 0.04), 0.008),
                      rounded_box("Schieberkopf", end + V((0, -0.004, 0.03)), (0.016, 0.012, 0.016), 0.007)]
        else:
            metal.append(sphere("Zipperende", tuple(end), 0.015, segs=(8, 5)))
    # schräge Taschenklappe mit großer Niete, rechts unten auf der Brust (wie in der Vorlage nur auf dieser Seite)
    pk, pn = on(-0.19, 1.0, 0.007); e1 = V((1, 0, 0.32)).normalized(); e1 = (e1 - pn * e1.dot(pn)).normalized(); e2 = e1.cross(pn)
    leather.append(rounded_box("Klappe", pk, (0.066, 0.011, 0.03), 0.01, Matrix((e1, pn, e2)).transposed().to_euler()))
    metal.append(sphere("Niete", tuple(pk + pn * 0.014 - e1 * 0.012), 0.021, segs=(10, 6)))
    hem = grid[0]                                                                                         # Bund am Saum der kurzen Jacke
    leather.append(ribbon("Bund", [p + n * 0.004 for p, n in hem], [n for _, n in hem], 0.02, 0.011, segs=6))
    # Kragen: deutlich abgesetztes Stück um den Nacken, vorn läuft es auf jeder Schulter in eine Spitze mit Niete aus
    top = grid[nj - 1]; i0 = 2
    side_pt = lambda j, s: min((c for c in grid[j] if c[0].x * s > 0), key=lambda c: abs(c[0].y + 0.085))
    wing = lambda s: [side_pt(j, s) for j in (nj - 7, nj - 6, nj - 5, nj - 4, nj - 3, nj - 2)]                    # von der Spitze vorn auf der Schulter hinauf zum Hals
    pts = [q[0] + q[1] * 0.02 for q in wing(1)] + [p + n * 0.02 + V((0, 0, 0.006)) for p, n in top[i0 + 3:na - i0 - 3]] + [q[0] + q[1] * 0.02 for q in wing(-1)[::-1]]
    nrm = [q[1] for q in wing(1)] + [n for _, n in top[i0 + 3:na - i0 - 3]] + [q[1] for q in wing(-1)[::-1]]
    nw = len(pts); wd = [0.024 + 0.022 * min(k, nw - 1 - k, 3) / 3.0 for k in range(nw)]                    # an den Spitzen schmal, im Nacken breit
    pts, nrm, wd = smooth_line(pts, 2, (nrm, wd))
    leather.append(band("Kragen", pts, nrm, wd, 0.016, segs=8))
    for s in (1, -1):
        q = side_pt(nj - 6, s); metal.append(sphere("Niete", tuple(q[0] + q[1] * 0.038), 0.022, segs=(10, 6)))
    return leather, metal

# ---------------------------------------------------------------- Kette

CHAIN_BONES = ("Chain1", "Chain2", "Chain3")
CHAIN_SEG, CHAIN_PITCH, CHAIN_LINKS = 0.2, 0.0758, 8        # kräftige Glieder wie in der Vorlage

def hand_frame(s):
    """Ruhelage einer Hand: Ansatzpunkt und Achsen (Daumenseite, Finger, Handrücken)"""
    wr, el = side(J["wrist"], s), side(J["elbow"], s)
    Y = (wr - el).normalized(); X = V((0, -1, 0)) if s > 0 else V((0, 1, 0))
    Z = X.cross(Y).normalized(); X = Y.cross(Z)
    return wr - Y * 0.012, X, Y, Z

def chain_start():
    """Wo die Kette aus der rechten Faust kommt: an der Seite des kleinen Fingers, außen (Ruhelage, Welt)"""
    o, X, Y, Z = hand_frame(-1)
    return o + (X * 0.096 + Y * 0.08 + Z * -0.03) * HAND_K

def chain_bones():
    e = chain_start(); out = []
    for i, nm in enumerate(CHAIN_BONES):
        out.append((nm, e - V((0, 0, CHAIN_SEG * i)), e - V((0, 0, CHAIN_SEG * (i + 1))), CHAIN_BONES[i - 1] if i else "Hand.R"))
    return out

def chain_parts():
    """Kette wie in der Vorlage: große ovale Glieder, abwechselnd um 90 Grad gedreht, greifen ineinander. Das erste
    Glied steckt in der Faust. Liefert Liste (Glied, Knochen)."""
    e = chain_start(); out = []
    for i in range(CHAIN_LINKS):
        c = e - V((0, 0, CHAIN_PITCH * i))
        o = torus("Glied%d" % i, c, (1, 0, 0) if i % 2 else (0, 1, 0), 0.034, 0.0165, n=14, m=6, squash=1.6)
        out.append((o, CHAIN_BONES[min(int(CHAIN_PITCH * i / CHAIN_SEG), len(CHAIN_BONES) - 1)]))
    return out

def hang_chain(arm, dirs=None, sway=(0.0, 0.0)):
    """Kette ausrichten: ohne Angabe hängt sie senkrecht nach unten, ganz leicht nach außen; sway lässt sie pendeln"""
    for k, nm in enumerate(CHAIN_BONES):
        d = dirs[k] if dirs else V((-0.05 + sway[0] * (k + 1) * 0.5, sway[1] * (k + 1) * 0.5, -1.0))
        point_bone(arm, nm, d)

# ---------------------------------------------------------------- Arme, Fäuste

def arm_parts(s):
    """Ärmel mit aufgekrempelter Kante, nackter Unterarm, Handschuhband: getrennte runde Teile, die in Schulter und
    Ellbogen ineinanderstecken. Liefert Liste (Teil, Farbe, Knochen)."""
    sfx = ".L" if s > 0 else ".R"
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    u = (el - sh).normalized(); f = (wr - el).normalized()
    sleeve = to_tris(blob("Aermel", [("e", sh + V((0.012 * s, 0, -0.012)), (0.112, 0.116, 0.108)), ("c", sh, el - u * 0.07, 0.106)], voxel=0.011, smooth=6), 620)     # Ärmelkugel sitzt unter der Jackenschulter und tritt seitlich weich hervor
    roll = torus("Krempe", el - u * 0.055, u, 0.106, 0.042, n=22, m=10, flat=0.72)                        # dicke umgeschlagene Kante
    roll2 = torus("Krempe2", el - u * 0.118, u, 0.108, 0.017, n=22, m=6, flat=0.6)
    fore = to_tris(blob("Unterarm", [("e", el, (0.086, 0.086, 0.086)), ("c", el, el + f * 0.09, 0.086), ("c", el, wr - f * 0.07, 0.078), ("c", el, wr, 0.058)], voxel=0.01, smooth=5), 460)
    wband = torus("Band", wr - f * 0.035, f, 0.084, 0.044, n=20, m=8, flat=0.4)
    out = [(sleeve, T_JACKET, "UpperArm" + sfx), (roll, T_JACKET, "UpperArm" + sfx), (roll2, T_JACKET, "UpperArm" + sfx),
           (fore, T_ARM, "ForeArm" + sfx), (wband, T_LEATHER, "ForeArm" + sfx)]
    back = (V((0, -1, 0)) if s > 0 else V((0, 1, 0))).cross(f).normalized(); sidew = f.cross(back)            # Richtung des Handrückens: dort sitzen die Nieten gut sichtbar
    for a in (-0.5, 0.5):
        out.append((sphere("Niete", tuple(wr - f * 0.035 + (back * math.cos(a) + sidew * math.sin(a)) * 0.104), 0.019, segs=(8, 5)), T_METAL, "ForeArm" + sfx))
    return out

FIST_THUMB_TIP = Vector((-0.03, 0.088, -0.068))                                                         # Daumenspitze im Maß der Hand

THUMB_TIP_NOW = [FIST_THUMB_TIP]

def fist_parts(k):
    """Faust wie in der Vorlage, im eigenen Maß der Hand (Finger nach +y, Handrücken nach +z, Daumen bei -x):
    Handteil mit glattem Handrücken und Stulpe; vier kräftige Finger, dicht an dicht, jeder mit drei Gliedern: das erste
    zeigt vom Knöchel nach unten, das zweite läuft zurück zur Handfläche, das dritte rollt sich ein. Der Daumen liegt
    außen an der Seite des Zeigefingers an und zeigt zu den Knöcheln; er kreuzt keinen Finger.
    Liefert (Handteil, Finger, Daumen)."""
    palm = blob("Handteil", [("e", (0, 0.052 * k, -0.002 * k), (0.078 * k, 0.062 * k, 0.035 * k)), ("e", (0, 0.0, 0), (0.058 * k, 0.05 * k, 0.043 * k)),
                              ("e", (-0.05 * k, 0.034 * k, -0.03 * k), (0.034 * k, 0.046 * k, 0.036 * k))], voxel=0.0068, smooth=4)     # Daumenballen: der Daumen wächst aus der Hand
    S_, A_ = [0, 0.06, 0.3, 0.56, 0.74, 0.94, 1.0], [35, 78, 86, 170, 180, 252, 264]                    # Winkel entlang des Fingers: gerade Glieder, klare Gelenke
    fingers, lines = [], []
    for x, L, r in zip((-0.0545, -0.018, 0.018, 0.0525), (0.088, 0.094, 0.089, 0.078), (0.0205, 0.021, 0.0204, 0.0188)):     # kompakt eingerollt: die Faust bleibt flach
        p = Vector((x * k, 0.09 * k, 0.005 * k)); pts = [p.copy()]; n = 18
        for i in range(n):
            a = math.radians(float(np.interp((i + 0.5) / n, S_, A_)))
            p = p + Vector((0, math.cos(a), -math.sin(a))) * (L * k / n); pts.append(p.copy())
        fingers.append(sweep("Finger", pts, [r * k] * len(pts), segs=10)); lines.append((pts, r * k))
    th = smooth_line([Vector(q) * k for q in ((-0.05, 0.034, -0.035), (-0.066, 0.06, -0.05), (-0.058, 0.08, -0.064), tuple(FIST_THUMB_TIP))], 4)
    tr = [k * (0.0215 - 0.003 * i / (len(th) - 1)) for i in range(len(th))]                              # klein und kurz: liegt eng vorn quer über Zeige- und Mittelfinger
    clear = lambda: min((q - f).length - r - rf for q, r in zip(th[3:], tr[3:]) for pts, rf in lines for f in pts)
    gap = clear()
    for _ in range(3):                                                                                    # Daumen an die Finger anschmiegen: jeder Punkt rückt von seinem
        for i in range(3, len(th)):                                                                       # nächsten Finger weg, bis er gerade aufliegt (berühren ja, durchdringen nein)
            for _ in range(60):
                d, f, rf = min(((th[i] - f).length - tr[i] - rf, f, rf) for pts, rf in lines for f in pts)
                if d >= 0.0005 * k:
                    break
                th[i] += (th[i] - f).normalized() * (0.0006 * k)
        for i in range(3, len(th) - 1):                                                                   # Linie glätten, danach noch einmal freirücken
            th[i] = th[i] * 0.5 + (th[i - 1] + th[i + 1]) * 0.25
    for i in range(3, len(th)):
        for _ in range(60):
            d, f, rf = min(((th[i] - f).length - tr[i] - rf, f, rf) for pts, rf in lines for f in pts)
            if d >= 0.0005 * k:
                break
            th[i] += (th[i] - f).normalized() * (0.0006 * k)
    print("FAUST Abstand Daumen-Finger vorher %.4f, jetzt %.4f" % (gap, clear()))
    THUMB_TIP_NOW[0] = th[-1] / k                                                                         # wo die Spitze nach dem Freirücken liegt (für die Bemalung)
    thumb = sweep("Daumen", th, tr, segs=10)
    return palm, fingers, thumb

# ---------------------------------------------------------------- Helm

VIS_PH, VIS_ZH, VIS_Z0 = math.radians(68), 0.105, -0.07         # Visierfenster: halbe Breite (Winkel), halbe Höhe, Mitte (sitzt in der unteren Helmhälfte)

def helmet_shape():
    """Motorradhelm: große glatte Schale, vorn unten ein kräftiges Kinnteil, das etwas vorspringt. Das Sichtfenster ist
    in die Schale eingelassen (die Fläche dahinter liegt tiefer), nicht aufgesetzt."""
    parts = [("e", HC, HELM_R), ("e", HC + V((0, -0.085, -0.21)), (0.33, 0.37, 0.19))]
    g = blob("Helm", parts, voxel=0.011, smooth=8)
    for v in g.data.vertices:
        d = v.co - V((0, HC.y, v.co.z))
        if d.y < 0.05:
            ph = math.atan2(d.x, -d.y)
            rho = (abs(ph / VIS_PH) ** 4 + abs((v.co.z - HC.z - VIS_Z0) / VIS_ZH) ** 4) ** 0.25
            if rho < 1.0:
                t = min((1.0 - rho) / 0.22, 1.0)
                v.co += (HC - v.co).normalized() * (0.03 * t * t * (3 - 2 * t))                           # Mulde mit weicher Schräge am Rand
    g.data.update()
    return g


def loop_band(name, pts, normals, w, th, segs=10, sq=2.8):
    """Geschlossener, flacher Rahmen auf einer gewölbten Fläche: Breite w in der Fläche, Höhe th von ihr weg"""
    n = len(pts); bm = bmesh.new(); rings = []
    pw = lambda v: math.copysign(abs(v) ** (2.0 / sq), v)
    for i in range(n):
        t = (pts[(i + 1) % n] - pts[i - 1]).normalized(); nn = normals[i]; nn = (nn - t * nn.dot(t)).normalized(); c = t.cross(nn)
        rings.append([bm.verts.new(pts[i] + c * (w * pw(math.cos(a))) + nn * (th * (0.4 + pw(math.sin(a))))) for a in [k * 2 * math.pi / segs for k in range(segs)]])
    for i in range(n):
        r0, r1 = rings[i], rings[(i + 1) % n]
        for k in range(segs):
            bm.faces.new([r0[k], r0[(k + 1) % segs], r1[(k + 1) % segs], r1[k]])
    return finish(name, bm)

def helmet_parts(bvh):
    """Großes, breites Visierfenster in einem breiten flachen Rahmen, das Glas liegt tiefer als der Rahmen; große runde
    Seitenteile mit abgesetzter Scheibe; Leuchte unter dem rechten Seitenteil. Liefert Liste (Teil, Farbe)."""
    out = []
    def on(ph, z, lift):
        d = V((math.sin(ph), -math.cos(ph), 0))
        hit, n, _, _ = bvh.ray_cast(V((0, HC.y, z)) + d * 1.5, -d, 3.0)
        return hit + n * lift, n
    pw = lambda v: math.copysign(abs(v) ** 0.5, v)
    def vis(rho, th, lift, grow=0.0):
        return on(rho * (VIS_PH + grow / 0.4) * pw(math.cos(th)), HC.z + VIS_Z0 + rho * (VIS_ZH + grow) * pw(math.sin(th)), lift)
    nr, nt = 6, 48
    bm = bmesh.new(); mid = bm.verts.new(vis(0, 0, 0.008)[0])
    rings = [[bm.verts.new(vis(0.9 * i / nr, k * 2 * math.pi / nt, 0.008)[0]) for k in range(nt)] for i in range(1, nr + 1)]   # Glas liegt in der Mulde
    for k in range(nt):
        bm.faces.new([mid, rings[0][k], rings[0][(k + 1) % nt]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[k], r1[k], r1[(k + 1) % nt], r0[(k + 1) % nt]])
    out.append((finish("Visier", bm), T_VISOR))
    fr = [vis(1.0, k * 2 * math.pi / nt, 0.004, grow=0.01) for k in range(nt)]                            # schmale Einfassung auf der Kante der Mulde; etwas angehoben,
    out.append((loop_band("Visierrahmen", [q[0] for q in fr], [q[1] for q in fr], 0.022, 0.011), T_RIM))  # damit die Schale nirgends durch sie hindurchstößt
    for s in (1, -1):
        c = bvh.ray_cast(HC + V((1.5 * s, 0.04, -0.06)), V((-s, 0, 0)), 3.0)[0]                             # große runde Seitenteile auf Höhe der Helmmitte
        out += [(sphere("Seitenteil", tuple(c - V((0.02 * s, 0, 0))), 0.098, squash=(0.3, 1, 1), segs=(18, 10)), T_RIM),                     # Drehpunkt des Visiers, klein
                (sphere("Seitenscheibe", tuple(c + V((0.004 * s, 0, 0))), 0.066, squash=(0.36, 1, 1), segs=(16, 8)), T_HELM)]
    lp, ln = on(math.radians(-80), HC.z - 0.21, 0.0)
    out.append((sphere("Leuchte", tuple(lp + ln * 0.002), 0.04, squash=(0.6, 0.6, 1.0), segs=(12, 8)), T_TEAL))
    return out

# ---------------------------------------------------------------- Gürtel, Knie, Stiefel

def square_frame(name, c, ex, ez, n_out, a, w=0.015, th=0.013):
    """viereckiger Schnallenrahmen mit runden Ecken und Dorn in der Mitte; ex/ez spannen seine Ebene auf"""
    pw = lambda v: math.copysign(abs(v) ** 0.45, v)
    pts = [V(c) + V(ex) * (a[0] * pw(math.cos(t))) + V(ez) * (a[1] * pw(math.sin(t))) for t in [k * 2 * math.pi / 28 for k in range(28)]]
    fr = loop_frame(name, pts, n_out, w, th)
    prong = sweep(name + "Dorn", [V(c) - V(ex) * a[0] + V(n_out) * 0.004, V(c) + V(n_out) * 0.009, V(c) + V(ex) * a[0] + V(n_out) * 0.004], [0.0085] * 3, segs=6)
    return [fr, prong]

def belt_parts(bvh):
    """Gürtel rundum frei unter dem Jackensaum, große Schnalle, Schlaufen, Karabiner. Liefert (Leder, Metall)."""
    n = 32; pts, nrm = [], []
    for k in range(n + 1):
        a = k * 2 * math.pi / n; d = V((math.sin(a), -math.cos(a), 0))
        hit = bvh.ray_cast(V((0, 0, BELT_Z)), d, 3.0)[0]                                 # von innen: trifft die Hüfte
        pts.append(hit + d * 0.012); nrm.append(d)
    leather = [ribbon("Guertel", pts, nrm, 0.04, 0.017, segs=8)]
    metal = square_frame("Schnalle", pts[0] + V((0, -0.022, 0)), (1, 0, 0), (0, 0, 1), (0, -1, 0), (0.07, 0.05), w=0.016, th=0.014)
    for k in (4, 12, 20, 28):                                                            # Gürtelschlaufen
        rot = Matrix((nrm[k].cross(V((0, 0, 1))), nrm[k], V((0, 0, 1)))).transposed().to_euler()
        leather.append(rounded_box("Schlaufe", pts[k] + nrm[k] * 0.014, (0.013, 0.009, 0.052), 0.007, rot))
    cl = pts[29] + nrm[29] * 0.026                                                       # Karabiner rechts vorn (von der Figur aus)
    metal += [rounded_box("Clip", cl + V((0, 0, -0.045)), (0.02, 0.011, 0.05), 0.009, Matrix((nrm[29].cross(V((0, 0, 1))), nrm[29], V((0, 0, 1)))).transposed().to_euler()),
              torus("Clipring", cl + V((0, 0, 0.012)), nrm[29], 0.02, 0.007, n=12, m=6), sphere("Clipknopf", tuple(cl + nrm[29] * 0.012 + V((0, 0, -0.075))), 0.021, segs=(8, 5))]
    return leather, metal

def knee_pad(bvh, s, nr=6, nt=24):
    """Knieschützer, in die Hose eingearbeitet: folgt der Form des Beins, mit eingelassener Fläche und Wulst am Rand"""
    K = V((J["knee"][0] * s + 0.004 * s, 0, J["knee"][2] + 0.125)); a, b = 0.058, 0.064
    pw = lambda v: math.copysign(abs(v) ** 0.5, v)
    def pt(rho, th):
        u_, v_ = rho * a * pw(math.cos(th)), rho * b * pw(math.sin(th))
        hit, n, _, _ = bvh.ray_cast(V((K.x + u_, -1.5, K.z + v_)), V((0, 1, 0)), 4.0)
        h = 0.011 * (1 - rho ** 8) + 0.01 * math.exp(-((rho - 0.84) / 0.09) ** 2) - 0.004 * rho ** 10
        return hit + V((0, -1, 0)) * h
    bm = bmesh.new(); mid = bm.verts.new(pt(0, 0))
    rings = [[bm.verts.new(pt(i / nr, k * 2 * math.pi / nt)) for k in range(nt)] for i in range(1, nr + 1)]
    for k in range(nt):
        bm.faces.new([mid, rings[0][k], rings[0][(k + 1) % nt]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[k], r1[k], r1[(k + 1) % nt], r0[(k + 1) % nt]])
    return finish("Knie%d" % s, bm)

def boot(s):
    """Stiefel: runde Kappe, kräftige Sohle, breiter Riemen um den Schaft mit großer freistehender Schnalle, schmaler
    Riemen mit Beschlag über dem Spann. Liefert (Stiefel, Leder, Metall), Fußspitze leicht nach außen."""
    x = J["ankle"][0]
    lean = (J["ankle"][0] - J["hip"][0]) / (J["hip"][2] - J["ankle"][2])                                          # Neigung des Beins: der Schaft folgt ihr, das Bein knickt am Knöchel nicht ab
    sx = lambda z: x - lean * (z - 0.22)
    parts = [("e", (x, -0.09, 0.135), (0.14, 0.238, 0.116)), ("e", (x, -0.25, 0.123), (0.134, 0.142, 0.104)),         # Fuß, runde Kappe
             ("e", (x, 0.07, 0.155), (0.136, 0.124, 0.14)), ("c", (x, 0.0, 0.2), (sx(0.39), 0.0, 0.39), 0.138)]    # Ferse, kurzer Schaft: endet deutlich unter dem Knieschützer
    g = blob("Stiefel", parts, voxel=0.011, smooth=5)
    sole = blob("Sohle", [("e", (x, -0.095, 0.02), (0.15, 0.27, 0.042)), ("e", (x, 0.07, 0.025), (0.14, 0.13, 0.05))], voxel=0.011, smooth=3, ground=True)   # flache, schmale Sohle: tritt zurück
    bvh = BVHTree.FromObject(g, bpy.context.evaluated_depsgraph_get())
    leather, metal = [], []
    leather.append(torus("Schaftrand", (sx(0.4), 0, 0.4), (-lean, 0, 1), 0.14, 0.02, n=22, m=8, flat=0.8))             # klarer Rand oben: hier endet der Stiefel, darüber beginnt die Hose
    pts, nrm = [], []
    for k in range(33):                                                                                           # breiter Riemen um den Schaft, vorn die große Schnalle
        a = k * 2 * math.pi / 32; d = V((math.sin(a), -math.cos(a), 0))
        hit = bvh.ray_cast(V((sx(0.31), 0, 0.31)), d, 2.0)[0]
        pts.append(hit + d * 0.012); nrm.append(d)
    leather.append(ribbon("Riemen", pts, nrm, 0.046, 0.012, segs=8))
    metal += square_frame("Stiefelschnalle", pts[0] + V((0, -0.022, 0)), (1, 0, 0), (0, 0, 1), (0, -1, 0), (0.054, 0.046), w=0.015, th=0.014)
    pts, nrm = [], []
    for dx in np.linspace(-0.118, 0.118, 11):                                                                     # helles Metallband über dem Spann zur Fußspitze hin, wie in der Vorlage
        hit, n, _, _ = bvh.ray_cast(V((x + dx, -0.25, 1.0)), V((0, 0, -1)), 2.0)
        pts.append(hit + n * 0.008); nrm.append(n)
    metal.append(ribbon("Spannband", pts, nrm, 0.03, 0.01, segs=8))
    out = [[g, to_tris(sole, 360)], leather, metal]
    R = Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(TOE_OUT), 4, 'Z') @ Matrix.Translation((-x, 0, 0))
    for grp in out:
        for o in grp:
            o.data.transform(R)
            if s < 0:
                mirror_x(o)
    return out[0], out[1], out[2]

# ---------------------------------------------------------------- Bemalung

LEA_L, LEA_M, LEA_D = (0.31, 0.23, 0.42), (0.13, 0.09, 0.2), (0.05, 0.03, 0.09)       # dunkles Leder mit violettem Stich wie in der Vorlage
SKIN_L, SKIN_M, SKIN_D = (1.0, 0.84, 0.7), (0.99, 0.76, 0.6), (0.86, 0.58, 0.45)
SIL_L, SIL_M, SIL_D = (0.98, 0.97, 1.0), (0.8, 0.78, 0.88), (0.5, 0.47, 0.6)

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

def paint(g):
    ao = vertex_ao(g, rays=16, dist=0.26)
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    AO = texel_values(T, ao)
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x)
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    leather = three(LEA_D, LEA_M, LEA_L, lit)
    leather = mix(leather, LEA_D, 0.22 * smoothstep(0.5, 0.72, fbm3(P * f3((1.0, 1.0, 2.4)), 5.0, 4, 3)))
    skin = three(SKIN_D, SKIN_M, SKIN_L, lit)
    Pa = np.stack([ax, y, z], -1)
    # ---- Rumpf: Hemd, Hals, Hose
    bd = sel(T_BODY)
    neck = smoothstep(1.262, 1.272, z + 0.1 * np.hypot(x, y - 0.005)) * (np.hypot(x, y - 0.005) < 0.14) * bd
    tro = smoothstep(BELT_Z + 0.03, BELT_Z + 0.024, z) * bd
    sh = three((0.66, 0.6, 0.84), (0.84, 0.8, 0.96), (0.96, 0.94, 1.0), lit)
    sh = mix(sh, (0.62, 0.56, 0.82), 0.55 * smoothstep(0.012, 0.004, np.abs(z + 0.1 * np.hypot(x, y - 0.005) - 1.25)))   # Bündchen am Hals
    lay(bd, mix(sh, (0.44, 0.38, 0.66), 0.4 * occ))
    tc = three((0.085, 0.06, 0.15), (0.185, 0.135, 0.3), (0.37, 0.29, 0.53), lit)
    tc = mix(tc, (0.1, 0.06, 0.17), 0.3 * smoothstep(0.5, 0.72, fbm3(P * f3((1.0, 1.0, 2.2)), 5.5, 9, 3)))
    tc = mix(tc, (0.07, 0.04, 0.12), 0.5 * smoothstep(0.006, 0.002, ax) * (N[..., 1] < -0.2) * (z > 0.62))             # Naht vorn
    hx = np.interp(z, [0.3, 0.52, 0.78, 0.9], [0.322, 0.288, 0.25, 0.235]).astype(np.float32)
    tc = mix(tc, (0.07, 0.04, 0.12), 0.4 * smoothstep(0.006, 0.002, np.abs(ax - hx + 0.012)) * (np.abs(N[..., 1]) < 0.5))  # Seitennaht
    lay(tro, mix(tc, (0.04, 0.02, 0.08), 0.45 * occ))
    lay(neck, mix(skin, (0.72, 0.42, 0.34), 0.38 * occ))
    # ---- Jacke und Ärmel: Leder mit abgesetzten Nähten
    jk = sel(T_JACKET)
    jc = mix(leather, (0.05, 0.03, 0.1), 0.45 * occ)
    sh_, el_ = V(J["shoulder"]), V(J["elbow"]); u = (el_ - sh_); L = u.length; u = u / L
    ta = ((Pa - f3(sh_)) @ f3(u)) / L; arm_zone = (ax > 0.3) & (z < 1.33)
    for t0 in (0.18, 0.47):                                                                                           # zwei Quernähte am Oberarm
        ln = smoothstep(0.012, 0.004, np.abs(ta - t0) * L) * arm_zone
        jc = mix(jc, LEA_D, 0.75 * ln); jc = mix(jc, LEA_L, 0.35 * smoothstep(0.02, 0.008, np.abs(ta - t0 - 0.05) * L) * arm_zone)
    back = (N[..., 1] > 0.3) & ~arm_zone
    jc = mix(jc, LEA_D, 0.7 * smoothstep(0.008, 0.003, np.abs(z - 1.165 - 0.12 * ax)) * back)                           # Passe am Rücken
    jc = mix(jc, LEA_D, 0.6 * smoothstep(0.006, 0.002, ax) * back * (z < 1.16))                                         # Rückennaht
    jc = mix(jc, LEA_D, 0.6 * smoothstep(0.007, 0.003, np.abs(z - (HEM_Z + 0.045))) * ~arm_zone)                        # Bund am Saum
    lay(jk, jc)
    # ---- Unterarme
    lay(sel(T_ARM), mix(skin, (0.72, 0.42, 0.34), 0.38 * occ))
    # ---- Helm: zwei breite helle Längsstreifen bis zum Rahmen, Fuge unter den Seitenteilen, zwei Lüftungsrillen am Kinn
    hm = sel(T_HELM)
    hc = three((0.07, 0.05, 0.12), (0.17, 0.13, 0.26), (0.42, 0.35, 0.56), lit)
    bandx = smoothstep(0.05, 0.06, ax) * smoothstep(0.185, 0.175, ax)
    stripe = bandx * ((z > HC.z + VIS_Z0 + VIS_ZH + 0.05) | ((y > HC.y + 0.05) & (z > HC.z - 0.24)))
    hc = hc * (1 - stripe[..., None]) + three((0.62, 0.58, 0.8), (0.86, 0.83, 0.96), (1.0, 1.0, 1.0), lit) * stripe[..., None]
    for dz in (-0.262, -0.296, -0.33):                                                                   # drei Lüftungsschlitze im Kinnteil
        hc = mix(hc, (0.02, 0.01, 0.05), 0.9 * smoothstep(0.009, 0.005, np.abs(z - (HC.z + dz))) * smoothstep(0.14 + 0.25 * dz + 0.07, 0.12 + 0.25 * dz + 0.07, ax) * (y < HC.y - 0.12))
    lay(hm, mix(hc, (0.04, 0.02, 0.08), 0.4 * occ))
    lay(sel(T_RIM), mix(three((0.09, 0.06, 0.15), (0.21, 0.16, 0.31), (0.46, 0.39, 0.6), lit), (0.03, 0.02, 0.06), 0.4 * occ))
    vs = sel(T_VISOR)
    vc = gradient((0.025, 0.015, 0.06), (0.1, 0.07, 0.18), smoothstep(HC.z + VIS_Z0 - VIS_ZH, HC.z + VIS_Z0 + VIS_ZH, z))    # unten tief, oben heller
    bars = smoothstep(0.045, 0.03, np.abs(x + 0.19)) + 0.7 * smoothstep(0.04, 0.025, np.abs(x + 0.07)) + 0.5 * smoothstep(0.03, 0.02, np.abs(x - 0.3))
    vc = mix(vc, (0.3, 0.24, 0.46), 0.5 * np.clip(bars, 0, 1))                                             # ruhige senkrechte Spiegelstreifen wie in der Vorlage
    lay(vs, vc)
    # ---- Handschuhe: fingerlos, die Finger bleiben Haut; Fugen zwischen den Fingern, Naht am Handrücken
    gl, fg, tb = sel(T_GLOVE), sel(T_FINGER), sel(T_THUMB)
    gcol = mix(leather, (0.05, 0.03, 0.1), 0.4 * occ); sk = mix(skin, (0.72, 0.42, 0.34), 0.42 * occ)
    fcol = gcol.copy(); tcol_ = gcol.copy()
    for sfx, sg in ((".L", 1), (".R", -1)):
        F0 = np.array(HAND_FRAMES[sfx], np.float32)
        loc = ((P - f3(HAND_ORIGIN[sfx])) @ F0) / HAND_K; here = (x * sg > 0)                             # Lage im Maß der Hand
        lx = loc[..., 0] * (1 if sfx == ".R" else -1)
        bare = here.astype(np.float32)                                                                    # Finger: der Handschuh endet vor den Knöcheln, die Finger sind ganz Haut
        fcol = np.where(here[..., None], gcol * (1 - bare[..., None]) + sk * bare[..., None], fcol)
        fcol = mix(fcol, (0.62, 0.34, 0.27), 0.4 * smoothstep(0.005, 0.002, np.abs(loc[..., 2] + 0.052)) * (loc[..., 1] > 0.1) * here)    # Falte am Mittelgelenk
        tip = np.array(THUMB_TIP_NOW[0], np.float32) * f3((1 if sfx == ".R" else -1, 1, 1))
        dtip = np.linalg.norm(loc - tip, axis=-1)
        tbare = smoothstep(0.05, 0.042, dtip) * here                                                      # Daumen: nur das vordere Glied ist Haut
        tcol_ = np.where(here[..., None], gcol * (1 - tbare[..., None]) + sk * tbare[..., None], tcol_)
        tcol_ = mix(tcol_, LEA_L, 0.55 * smoothstep(0.004, 0.0015, np.abs(dtip - 0.046)) * here)
        backh = (loc[..., 2] > 0.012) * here                                                              # Handrücken: drei feine Ziernähte und eine Quernaht
        for gx in (-0.03, 0.0, 0.03):
            gcol = mix(gcol, LEA_D, 0.4 * smoothstep(0.003, 0.001, np.abs(lx - gx * (0.6 + 4.0 * loc[..., 1]))) * backh * (loc[..., 1] > 0.03) * (loc[..., 1] < 0.09))
        gcol = mix(gcol, LEA_L, 0.4 * smoothstep(0.004, 0.0015, np.abs(loc[..., 1] - 0.02)) * backh)
    lay(gl, gcol); lay(fg, fcol); lay(tb, tcol_)
    # ---- Stiefel, Leder, Knieschützer, Metall, Leuchte
    bt = sel(T_BOOT)
    bc = three((0.03, 0.02, 0.055), (0.085, 0.06, 0.135), (0.23, 0.18, 0.33), lit)                           # deutlich dunkler als die Hose
    bc = mix(bc, LEA_L, 0.3 * smoothstep(0.006, 0.003, np.abs(z - 0.085)) * (z > 0.06))                    # Rahmennaht über der Sohle
    lay(bt, mix(bc, (0.03, 0.02, 0.06), 0.45 * occ))
    so = three((0.03, 0.02, 0.06), (0.08, 0.06, 0.13), (0.2, 0.16, 0.3), lit)
    so = mix(so, (0.015, 0.01, 0.04), 0.85 * (z < 0.04) * smoothstep(0.5, 0.85, 0.5 + 0.5 * np.sin((y + 0.3 * ax) * 52)) * (np.abs(N[..., 2]) < 0.6))   # Profilkerben
    lay(sel(T_SOLE), mix(so, (0.01, 0.01, 0.03), 0.4 * occ))
    lay(sel(T_LEATHER), mix(three((0.1, 0.07, 0.16), (0.23, 0.18, 0.32), (0.44, 0.37, 0.57), lit), (0.04, 0.03, 0.08), 0.45 * occ))
    lay(sel(T_PAD), mix(three((0.12, 0.09, 0.19), (0.25, 0.2, 0.36), (0.45, 0.38, 0.6), lit), (0.04, 0.03, 0.08), 0.6 * occ))
    lay(sel(T_METAL), mix(three(SIL_D, SIL_M, SIL_L, lit), (0.3, 0.27, 0.42), 0.4 * occ))
    tl = sel(T_TEAL); tcol = three((0.08, 0.6, 0.66), (0.2, 0.9, 0.9), (0.7, 1.0, 0.98), lit)
    lay(tl, tcol); em += tcol * (0.9 * tl)[..., None]
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

# ---------------------------------------------------------------- Haltung und Bewegungen

def stand(arm, breathe=0.0, lean=0.0, hop=0.0, twist=0.0, right=None, left=None, nod=0.0, chain=None, sway=(0.0, 0.0)):
    """Haltung der Vorlage: breiter, ruhiger Stand, die Arme hängen locker herab, rechte Faust mit der Kette vor der
    Hüfte, linke seitlich; Oberkörper nur leicht gedreht. Die Kette hängt aus der rechten Faust nach unten."""
    reset_pose(arm)
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (0, 0, 1), 3 + twist); rot_world(arm, "Chest", (0, 0, 1), 4 + twist)
    rot_world(arm, "Chest", (1, 0, 0), breathe + lean); rot_world(arm, "Head", (0, 0, 1), -8 - 2 * twist); rot_world(arm, "Head", (1, 0, 0), nod)
    update()
    wr = right or (V((-0.385, -0.16, 0.86 + hop)), V((0.22, -0.2, -0.95)), V((-0.55, -0.8, 0.1)))
    wl = left or (V((0.46, -0.02, 0.81 + hop)), V((-0.06, -0.12, -1.0)), V((0.96, -0.25, 0.0)))
    reach(arm, ".R", wr[0], (-0.8, 0.55, 0.0)); turn_hand(arm, ".R", wr[1], wr[2])
    reach(arm, ".L", wl[0], (0.8, 0.5, 0.1)); turn_hand(arm, ".L", wl[1], wl[2])
    hang_chain(arm, chain, sway)

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    idle = [(i * 8, (lambda t=i / 8.0: stand(arm, breathe=1.5 * S(t), twist=1.0 * S(t, 0.1), sway=(0.05 * S(t, 0.2), 0.04 * S(t, 0.45))))) for i in range(9)]
    pose = [(i * 6, (lambda t=i / 8.0: stand(arm, breathe=1.2 * S(t), twist=0.8 * S(t, 0.1), sway=(0.06 * S(t, 0.2), 0.05 * S(t, 0.45))))) for i in range(9)]
    # Angriff wie im Vorlagenbild: ausholen, dann die Kette nach vorn schwingen; Bild 0 ist die ruhige Haltung
    fwd = (V((0, -1, -0.25)), V((0, 0.25, 1)))                                                            # Faust zeigt nach vorn, Handrücken oben
    shoot = [(0, lambda: stand(arm)),
             (3, lambda: stand(arm, lean=-3, twist=-10, right=(V((-0.5, 0.12, 1.02)), V((-0.3, 0.3, -0.9)), V((-0.8, -0.5, 0.2))),
                               chain=[V((-0.1, 0.9, -0.5)), V((-0.1, 1.0, -0.2)), V((0.0, 1.0, 0.1))])),
             (6, lambda: stand(arm, lean=7, twist=12, right=(V((-0.24, -0.47, 1.06)), fwd[0], fwd[1]),
                               chain=[V((0.12, -1.0, 0.1)), V((0.08, -1.0, 0.0)), V((0.0, -1.0, -0.12))])),
             (9, lambda: stand(arm, lean=4, twist=6, right=(V((-0.28, -0.42, 0.98)), fwd[0], fwd[1]),
                               chain=[V((0.05, -0.8, -0.6)), V((0.0, -0.4, -1.0)), V((0.0, 0.0, -1.0))])),
             (12, lambda: stand(arm))]
    def cheer(t):
        up = 0.5 + 0.5 * S(t * 2); h = 0.1 * abs(S(t))
        stand(arm, hop=h, lean=-3, nod=-6,
              right=(V((-0.66, -0.1, 1.5 + 0.1 * up + h)), V((-0.1, 0.0, 1.0)), V((-1, 0.2, 0))),
              chain=[V((-0.5 - 0.2 * up, -0.1, -1.0)), V((-0.35 - 0.3 * up, -0.05, -1.0)), V((-0.2 - 0.3 * up, 0.0, -1.0))])
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    make_actions(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Ablauf

def build(out):
    body = to_tris(body_shape(), 3700); helm = to_tris(helmet_shape(), 4800)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(helm, dg)
    arm = biped(J, chain_bones())
    mark(body, T_BODY, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(helm, T_HELM, G_HEAD, "Head")]
    parts += [mark(o, t, G_HEAD, "Head") for o, t in helmet_parts(bvh_h)]
    follow = []                                                                                          # liegt auf Rumpf oder Hose und bewegt sich mit ihnen
    shell, grid = jacket_shell(bvh_b)
    follow.append((shell, T_JACKET))
    leather, metal = jacket_parts(grid, BVHTree.FromObject(shell, bpy.context.evaluated_depsgraph_get()))
    follow += [(o, T_JACKET) for o in leather] + [(o, T_METAL) for o in metal]             # Aufschläge, Kragen, Klappe und Bund haben dieselbe Lederfarbe wie die Jacke
    b_leather, b_metal = belt_parts(bvh_b)
    follow.append((b_leather[0], T_LEATHER))
    parts += [mark(o, T_LEATHER, G_BODY, "Hips") for o in b_leather[1:]] + [mark(o, T_METAL, G_BODY, "Hips") for o in b_metal]
    follow += [(knee_pad(bvh_b, s), T_PAD) for s in (1, -1)]
    for o, t in follow:
        mark(o, t, G_BODY); copy_weights(o, body); parts.append(o)
    for s in (1, -1):
        parts += [mark(o, t, G_BODY, bone) for o, t, bone in arm_parts(s)]
    parts += [mark(o, T_METAL, G_HANDR, bone) for o, bone in chain_parts()]
    for s, sfx in ((-1, ".R"), (1, ".L")):                                                               # Fäuste
        palm, fingers, thumb = fist_parts(HAND_K); to_tris(palm, 520)
        wr, el = side(J["wrist"], s), side(J["elbow"], s)
        Y = (wr - el).normalized()
        X = V((0, -1, 0)) if s > 0 else V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed(); HAND_ORIGIN[sfx] = wr - Y * 0.012
        grp = G_HANDL if s > 0 else G_HANDR
        for o, t in [(palm, T_GLOVE), (thumb, T_THUMB)] + [(f_, T_FINGER) for f_ in fingers]:
            if s > 0:
                mirror_x(o)
            place(o, HAND_ORIGIN[sfx], X, Y, Z)
            parts.append(mark(o, t, grp, "Hand" + sfx))
    for s, sfx in ((1, ".L"), (-1, ".R")):
        (bt, sole), straps, bmetal = boot(s)
        parts += [mark(to_tris(bt, 1000), T_BOOT, G_BODY, "Foot" + sfx), mark(sole, T_SOLE, G_BODY, "Foot" + sfx)]
        parts += [mark(o, T_LEATHER, G_BODY, "Foot" + sfx) for o in straps] + [mark(o, T_METAL, G_BODY, "Foot" + sfx) for o in bmetal]
    g = join_parts(parts, "Biker")
    for p in g.data.polygons:
        p.use_smooth = True
    g.data.materials.clear(); g.data.materials.append(image_material("Biker", int(os.environ.get("TEXTUR", "2048")), color=(0.22, 0.17, 0.3), rough=0.5))
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(40), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
    paint(g)
    base = g.data.materials[0]
    gloss = base.copy(); gloss.name = "Lack"; gloss.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.18
    metal_m = base.copy(); metal_m.name = "Metall"
    pr = metal_m.node_tree.nodes["Principled BSDF"]; pr.inputs["Metallic"].default_value = 0.85; pr.inputs["Roughness"].default_value = 0.28
    g.data.materials.append(gloss); g.data.materials.append(metal_m)
    tags = np.rint(part_tags(g)).astype(int)
    for p in g.data.polygons:
        t = tags[p.vertices[0]]
        p.material_index = 1 if t in (T_HELM, T_VISOR, T_RIM) else 2 if t == T_METAL else 0
    bpy.context.scene.render.fps = FPS
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    reset_pose(arm)
    animate(arm)
    add_muzzle(arm, "Hand.R", chain_start())                                         # Schusspunkt an der rechten Faust, dort wo die Kette herauskommt: im Spiel schnellt die lange Kette von hier zum Gegner
    co = np.array([tuple(v.co) for v in g.data.vertices])
    print("MASSE x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (co[:, 0].min(), co[:, 0].max(), co[:, 1].min(), co[:, 1].max(), co[:, 2].min(), co[:, 2].max()))
    print("DREIECKE", sum(len(p.vertices) - 2 for p in g.data.polygons), "AKTIONEN", [(a_.name, int(a_.frame_range[1])) for a_ in bpy.data.actions])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='JPEG', export_jpeg_quality=90)

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
