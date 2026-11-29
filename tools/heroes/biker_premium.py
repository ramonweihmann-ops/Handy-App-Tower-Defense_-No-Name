# Biker (Wunsch 28.11.2026, Überarbeitung nach Kommentar 29.11.): bezahlter Held in der Detailtiefe des neuen Fünkchen,
# nachgebaut nach Vorlage_Raw/Nerd_Biker_Premium_v1/biker.png (LIESMICH_CLAUDE.md). Aufruf:
#   blender -b -P tools/heroes/biker_premium.py -- biker <ziel.glb>
# Aufbau wie eine Gliederfigur, damit alles sauber getrennt bleibt: Rumpf mit Hemd, Hals und Hose ist eine Haut; die
# Lederjacke ist eine eigene Schale darüber (echte Kanten am Ausschnitt und am Saum); Ärmel, Unterarme und Fäuste sind
# eigene starre Teile mit Kugelgelenk in Schulter, Ellbogen und Handgelenk. Helm mit geschlossenem Visier ist starr
# (kein Gesicht dahinter) und sitzt nur auf dem Kopf, darunter bleibt ein kurzer Hals sichtbar.
# Keine Waffe: Die Vorlage legt keine Kampfmechanik fest, „Shoot“ ist nur ein Platzhalter.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *
_rounded_box = rounded_box
rounded_box = lambda name, c, half, r, rot=None: _rounded_box(name, c, half, r, rot, segs=2)   # kleine Beschläge: zwei Stufen an den Kanten genügen

HC = Vector((0.0, -0.005, 1.688))                # Helmmitte
HELM_R = (0.315, 0.338, 0.312)
J = dict(hips=(0, 0, 0.8), spine=(0, 0, 0.93), chest=(0, 0, 1.07), neck=(0, 0.005, 1.27), head=(0, 0.005, 1.37), top=(0, 0.005, 2.0),
         clav=(0.07, 0, 1.25), shoulder=(0.285, 0, 1.215), elbow=(0.41, 0, 0.985), wrist=(0.51, -0.01, 0.765), palm=(0.55, -0.02, 0.67),
         hip=(0.14, 0, 0.78), knee=(0.2, -0.01, 0.53), ankle=(0.25, 0, 0.26), toe=(0.275, -0.3, 0.06))        # breiter Stand wie in der Vorlage
HAND_K = 1.55
BELT_Z = 0.895
HEM_Z = 0.94                                    # Saum der kurzen Jacke, knapp über dem Gürtel
TOE_OUT = 9.0                                   # Fußspitzen leicht nach außen
V = lambda p: Vector(p)
side = lambda p, s: Vector((p[0] * s, p[1], p[2]))

T_BODY, T_JACKET, T_ARM, T_GLOVE, T_HELM, T_VISOR, T_RIM, T_BOOT, T_METAL, T_LEATHER, T_TEAL, T_PAD, T_SOLE = range(13)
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
        parts += [("c", hp, kn, 0.124), ("c", kn, an + V((0, 0, 0.12)), 0.112)]
    return blob("Koerper", parts, voxel=0.012, smooth=6)

def open_width(z):
    """halbe Breite des Jackenausschnitts in der Höhe z: unten schmal, zum Kragen hin weit"""
    return float(np.interp(z, [0.93, 1.0, 1.1, 1.2, 1.3], [0.03, 0.045, 0.074, 0.102, 0.118]))

def jacket_shell(bvh, lift=0.02, na=44):
    """Kurze Lederjacke als eigene Schale über dem Rumpf, vorn offen. Liefert die Schale und ihr Gitter:
    grid[j][i] = (Punkt außen, Flächenrichtung), Reihen j vom Saum zum Kragen, i rundum von der linken Kante über den
    Rücken zur rechten Kante (die Kanten liegen exakt am Ausschnitt, dort setzen Reißverschluss und Aufschläge an)."""
    rows = [(V((0, 0, z)), 0.0) for z in np.linspace(HEM_Z, 1.08, 8)] + [(V((0, 0, 1.08)), math.radians(e)) for e in (8, 16, 24, 32, 40, 47, 53, 57)]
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

def jacket_parts(grid):
    """Was auf der Jacke liegt: der Umschlag (beide Aufschläge und der Kragen sind ein durchgehendes, umgeschlagenes Stück
    ohne Lücke), der Reißverschluss exakt an beiden Ausschnittkanten mit Schieber, Taschenklappen, Nieten.
    Liefert (Leder, Metall)."""
    leather, metal = [], []
    nj, na = len(grid), len(grid[0]); j0 = 6                                                              # ab dieser Reihe ist die Jacke umgeschlagen
    L = list(range(na)); R = L[::-1]
    def lap_w(j):                                                                                         # halbe Breite des Umschlags: unten schmal, an der Brust breit, zum Kragen etwas schmaler
        t = (j - j0) / float(nj - 1 - j0)
        return 0.012 + 0.064 * math.sin(math.pi / 2 * min(t / 0.7, 1.0)) ** 0.8 - 0.026 * max(t - 0.7, 0.0) / 0.3
    def at(j, cols, dist):                                                                                # Punkt in Reihe j im Abstand dist von der Ausschnittkante
        e = grid[j][cols[0]][0]; c = dist / (grid[j][cols[1]][0] - e).length; i0 = int(c)
        return grid[j][cols[i0]][0].lerp(grid[j][cols[i0 + 1]][0], c - i0), grid[j][cols[i0]][1]
    wt = lap_w(nj - 1); sp = (grid[nj - 1][1][0] - grid[nj - 1][0][0]).length; ia = int(wt / sp) + 2
    pts, nrm, wd = [], [], []
    for j in range(j0, nj):                                                                               # linker Aufschlag hinauf
        p, n = at(j, L, lap_w(j)); pts.append(p + n * 0.014); nrm.append(n); wd.append(lap_w(j))
    for i in range(ia, na - ia):                                                                          # Kragen um den Nacken
        p, n = grid[nj - 1][i]; k = min(i - ia, na - ia - 1 - i, 3) / 3.0
        pts.append(p + n * 0.014 + V((0, 0, 0.004))); nrm.append(n); wd.append(wt + (0.04 - wt) * k)
    for j in range(nj - 1, j0 - 1, -1):                                                                   # rechter Aufschlag hinab
        p, n = at(j, R, lap_w(j)); pts.append(p + n * 0.014); nrm.append(n); wd.append(lap_w(j))
    leather.append(band("Umschlag", pts, nrm, wd, 0.012))
    for s, cols in ((1, L), (-1, R)):                                                                     # s = 1: linke Körperseite (Kante bei i = 0)
        edge = [grid[j][cols[0]] for j in range(nj)]
        lift = [0.005 + 0.024 * min(max((j - (j0 - 1)) / 2.0, 0.0), 1.0) for j in range(nj)]             # unten auf der Jackenkante, oben auf der Kante des Umschlags
        metal.append(band("Zipper%d" % s, [p + n * lift[j] for j, (p, n) in enumerate(edge)], [n for _, n in edge], [0.0085] * nj, 0.0055, segs=6))
        for j, f in ((nj - 3, 1.45), (j0 + 3, 1.3)):                                                      # Nieten auf dem Aufschlag
            p, n = at(j, cols, lap_w(j) * f); metal.append(sphere("Niete", tuple(p + n * 0.03), 0.016, segs=(8, 5)))
        # Taschenklappe mit Niete auf der Vorderseite
        pk, pn = grid[3][cols[6]]; e1 = (grid[3][cols[7]][0] - grid[3][cols[5]][0]).normalized() * s; e2 = e1.cross(pn)
        rot = Matrix((e1, pn, e2)).transposed().to_euler()
        leather.append(rounded_box("Klappe%d" % s, pk + pn * 0.006 + e2 * 0.012, (0.062, 0.012, 0.03), 0.01, rot))
        metal.append(sphere("Niete", tuple(pk + pn * 0.022 + e2 * 0.004), 0.015, segs=(8, 5)))
    p0, n0 = grid[1][na - 1]                                                                              # Schieber unten an der rechten Kante
    metal += [rounded_box("Schieber", p0 + n0 * 0.02 + V((0, 0, -0.012)), (0.016, 0.009, 0.034), 0.007),
              torus("Schieberoese", p0 + n0 * 0.02 + V((0, 0, 0.03)), n0, 0.014, 0.006, n=10, m=6)]
    return leather, metal

# ---------------------------------------------------------------- Arme, Fäuste

def arm_parts(s):
    """Ärmel mit aufgekrempelter Kante, nackter Unterarm, Handschuhband: getrennte runde Teile, die in Schulter und
    Ellbogen ineinanderstecken. Liefert Liste (Teil, Farbe, Knochen)."""
    sfx = ".L" if s > 0 else ".R"
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    u = (el - sh).normalized(); f = (wr - el).normalized()
    sleeve = to_tris(blob("Aermel", [("e", sh, (0.12, 0.12, 0.12)), ("c", sh, el - u * 0.07, 0.106)], voxel=0.011, smooth=5), 620)
    roll = torus("Krempe", el - u * 0.055, u, 0.106, 0.042, n=22, m=10, flat=0.72)                        # dicke umgeschlagene Kante
    roll2 = torus("Krempe2", el - u * 0.118, u, 0.108, 0.017, n=22, m=6, flat=0.6)
    fore = to_tris(blob("Unterarm", [("e", el, (0.086, 0.086, 0.086)), ("c", el, el + f * 0.09, 0.086), ("c", el, wr - f * 0.07, 0.078), ("c", el, wr, 0.058)], voxel=0.01, smooth=5), 460)
    wband = torus("Band", wr - f * 0.035, f, 0.084, 0.044, n=20, m=8, flat=0.4)
    out = [(sleeve, T_JACKET, "UpperArm" + sfx), (roll, T_JACKET, "UpperArm" + sfx), (roll2, T_JACKET, "UpperArm" + sfx),
           (fore, T_ARM, "ForeArm" + sfx), (wband, T_LEATHER, "ForeArm" + sfx)]
    e1 = f.cross(V((0, 1, 0))).normalized(); e2 = f.cross(e1)
    for a in (0.5, 1.5):                                                                                 # zwei Nieten außen auf dem Band
        out.append((sphere("Niete", tuple(wr - f * 0.035 + (e1 * math.cos(a) * s - e2 * math.sin(a)) * 0.103), 0.017, segs=(8, 5)), T_METAL, "ForeArm" + sfx))
    # Naht, an der der Ärmel in der Jacke sitzt, und Schulterklappe mit Niete: gehören zur Jacke und bleiben am Rumpf
    seam = torus("Aermelnaht", sh + V((-0.035 * s, 0, 0.012)), V((s, 0, 0.25)), 0.113, 0.013, n=22, m=6)
    ep = V((0.205 * s, 0.0, 1.333))
    flap = rounded_box("Schulterklappe", ep, (0.062, 0.04, 0.011), 0.009, Euler((0, math.radians(-13 * s), 0)))
    stud = sphere("Niete", tuple(ep + V((0.04 * s, 0, 0.006))), 0.017, segs=(8, 5))
    out += [(seam, T_LEATHER, "Chest"), (flap, T_LEATHER, "Chest"), (stud, T_METAL, "Chest")]
    return out

def fist_mesh(name, k):
    """Faust im eigenen Maß der Hand (wie hand_mesh): Finger einzeln erkennbar um die Handfläche gerollt, Daumen quer
    davor, Handrücken flach und glatt."""
    parts = [("e", (0, 0.056 * k, 0.0), (0.07 * k, 0.066 * k, 0.029 * k)), ("e", (0, 0.0, 0), (0.058 * k, 0.05 * k, 0.043 * k))]                                      # Stulpe am Handgelenk
    xs = (-0.053, -0.018, 0.018, 0.051); Ls = (0.1, 0.108, 0.1, 0.086); rs = (0.0195, 0.02, 0.0195, 0.018)
    for x, L, r, c in zip(xs, Ls, rs, (0.93, 0.95, 0.96, 0.98)):
        p = Vector((x * k, 0.108 * k, 0.0)); ang = 0.0
        for frac, bend in ((0.42, 62), (0.33, 78), (0.25, 55)):
            ang += math.radians(bend) * c
            d = Vector((0.0, math.cos(ang), -math.sin(ang)))
            q = p + d * (L * k * frac)
            parts.append(("c", p, q, r * k)); p = q
    p = Vector((-0.056 * k, 0.03 * k, -0.01 * k)); d = Vector((-0.45, 0.72, -0.5)).normalized()         # Daumen: liegt quer vor den Fingern
    q = p + d * (0.052 * k); parts.append(("c", p, q, 0.025 * k))
    parts.append(("c", q, q + Vector((0.72, 0.42, -0.55)).normalized() * (0.05 * k), 0.023 * k))
    return blob(name, parts, voxel=0.006, smooth=3)

# ---------------------------------------------------------------- Helm

def helmet_shape():
    """schlanke runde Schale mit Kinnteil; sitzt nur auf dem Kopf"""
    parts = [("e", HC, HELM_R), ("e", HC + V((0, -0.105, -0.178)), (0.255, 0.258, 0.124)),                # Schale, Kinnteil
             ("e", HC + V((0, 0.035, -0.18)), (0.262, 0.27, 0.105))]                                      # unterer Rand
    return blob("Helm", parts, voxel=0.011, smooth=6)

def helmet_parts(bvh):
    """Visier in schlankem Rahmen, runde Seitenteile mit Ring und Knopf, Lüftungslamellen am Kinn, Gummirand unten,
    Schrauben am Visier, Leuchte. Liefert Liste (Teil, Farbe)."""
    out = []
    nphi, nz = 28, 9; ph_max = math.radians(80); phis = np.linspace(-ph_max, ph_max, nphi); zs = np.linspace(-0.12, 0.125, nz)
    def at(ph, dz, lift):
        d = V((math.sin(ph), -math.cos(ph), 0))
        z = HC.z + 0.012 + dz * (1 - 0.45 * (abs(ph) / ph_max) ** 3)                                      # zu den Seiten schmaler
        hit = bvh.ray_cast(V((0, HC.y, z)) + d * 1.2, -d, 3.0)[0]
        return hit + d * lift
    bm = bmesh.new(); grid = [[bm.verts.new(at(ph, dz, 0.005)) for ph in phis] for dz in zs]
    for j in range(nz - 1):
        for i in range(nphi - 1):
            bm.faces.new([grid[j][i], grid[j][i + 1], grid[j + 1][i + 1], grid[j + 1][i]])
    out.append((finish("Visier", bm), T_VISOR))
    edge = [at(ph, zs[0], 0.008) for ph in phis] + [at(phis[-1], dz, 0.008) for dz in zs[1:-1]] + [at(ph, zs[-1], 0.008) for ph in phis[::-1]] + [at(phis[0], dz, 0.008) for dz in zs[-2:0:-1]]
    out.append((loop_tube("Visierrahmen", [tuple(q) for q in edge[::2]], 0.016, segs=8), T_RIM))          # schlanker Rahmen
    chin = []
    for ph in np.linspace(-1.75, 1.75, 21):                                                               # feiner Wulst: setzt das Kinnteil von der Schale ab
        d = V((math.sin(ph), -math.cos(ph), 0)); z = HC.z - 0.175 + 0.03 * (abs(ph) / 1.75) ** 2
        chin.append(bvh.ray_cast(V((0, HC.y, z)) + d * 1.2, -d, 3.0)[0] + d * 0.002)
    out.append((sweep("Kinnwulst", chin, [0.009] * len(chin), segs=6), T_RIM))
    for s in (1, -1):
        c = HC + V((0.303 * s, 0.035, -0.02))
        out += [(sphere("Seitenteil", tuple(c), 0.088, squash=(0.36, 1, 1), segs=(18, 12)), T_HELM),
                (torus("Seitenring", c + V((0.027 * s, 0, 0)), (1, 0, 0), 0.055, 0.011, n=20, m=6), T_RIM),
                (sphere("Seitenknopf", tuple(c + V((0.03 * s, 0, 0))), 0.026, squash=(0.5, 1, 1), segs=(12, 8)), T_RIM),
                (sphere("Visierschraube", tuple(at(ph_max * s * 0.97, 0.0, 0.016)), 0.015, segs=(8, 5)), T_METAL)]
    for k in (-1, 0, 1):                                                                                  # drei Lüftungslamellen am Kinn
        d = V((math.sin(0.33 * k), -math.cos(0.33 * k), 0)); z = HC.z - 0.226
        hit, n, _, _ = bvh.ray_cast(V((0, HC.y, z)) + d * 1.2, -d, 3.0)
        rot = Matrix((n.cross(V((0, 0, 1))).normalized(), n, V((0, 0, 1)))).transposed().to_euler()
        out.append((rounded_box("Lamelle", hit + n * 0.002, (0.03, 0.007, 0.0075), 0.005, rot), T_VISOR))
    out.append((torus("Helmrand", HC + V((0, 0.02, -0.272)), (0, 0, 1), 0.186, 0.024, n=26, m=8, squash=0.93), T_RIM))    # Gummirand unten
    out.append((sphere("Leuchte", tuple(HC + V((-0.268, -0.172, -0.11))), 0.032, segs=(12, 8)), T_TEAL))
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
    K = V((J["knee"][0] * s + 0.004 * s, 0, J["knee"][2] + 0.105)); a, b = 0.06, 0.07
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
    parts = [("e", (x, -0.09, 0.15), (0.14, 0.238, 0.116)), ("e", (x, -0.25, 0.138), (0.134, 0.142, 0.104)),          # Fuß, runde Kappe
             ("e", (x, 0.07, 0.17), (0.136, 0.124, 0.14)), ("c", (x, 0.0, 0.24), (x, 0.0, 0.455), 0.14)]           # Ferse, Schaft
    g = blob("Stiefel", parts, voxel=0.011, smooth=5)
    sole = blob("Sohle", [("e", (x, -0.095, 0.04), (0.164, 0.296, 0.066)), ("e", (x, 0.07, 0.05), (0.15, 0.14, 0.078))], voxel=0.011, smooth=3, ground=True)
    bvh = BVHTree.FromObject(g, bpy.context.evaluated_depsgraph_get())
    leather, metal = [], []
    pts, nrm = [], []
    for k in range(33):                                                                                           # breiter Riemen tief um den Schaft, die Schnalle sitzt über dem Spann
        a = k * 2 * math.pi / 32; d = V((math.sin(a), -math.cos(a), 0))
        hit = bvh.ray_cast(V((x, 0, 0.325)), d, 2.0)[0]
        pts.append(hit + d * 0.013); nrm.append(d)
    leather.append(ribbon("Riemen", pts, nrm, 0.052, 0.013, segs=8))
    metal += square_frame("Stiefelschnalle", pts[0] + V((0, -0.024, 0)), (1, 0, 0), (0, 0, 1), (0, -1, 0), (0.056, 0.05), w=0.015, th=0.014)
    pts, nrm = [], []
    for dx in np.linspace(-0.135, 0.135, 11):                                                                     # schmaler Riemen über dem Spann
        hit, n, _, _ = bvh.ray_cast(V((x + dx, -0.175, 1.0)), V((0, 0, -1)), 2.0)
        pts.append(hit + n * 0.009); nrm.append(n)
    leather.append(ribbon("Spannriemen", pts, nrm, 0.03, 0.011, segs=8))
    c, n = pts[5], nrm[5]; e1 = V((1, 0, 0)); e2 = n.cross(e1).normalized()
    metal.append(rounded_box("Spannbeschlag", c + n * 0.012, (0.062, 0.03, 0.009), 0.007, Matrix((e1, e2, n)).transposed().to_euler()))
    out = [[g, to_tris(sole, 420)], leather, metal]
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
    tc = three((0.06, 0.045, 0.1), (0.13, 0.1, 0.2), (0.28, 0.23, 0.39), lit)
    tc = mix(tc, (0.1, 0.06, 0.17), 0.3 * smoothstep(0.5, 0.72, fbm3(P * f3((1.0, 1.0, 2.2)), 5.5, 9, 3)))
    tc = mix(tc, (0.07, 0.04, 0.12), 0.5 * smoothstep(0.006, 0.002, ax) * (N[..., 1] < -0.2) * (z > 0.62))             # Naht vorn
    hx = np.interp(z, [0.3, 0.53, 0.78, 0.9], [0.36, 0.325, 0.27, 0.235]).astype(np.float32)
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
    # ---- Helm: zwei helle Längsstreifen
    hm = sel(T_HELM)
    hc = three((0.07, 0.05, 0.12), (0.17, 0.13, 0.26), (0.42, 0.35, 0.56), lit)
    bandx = smoothstep(0.034, 0.044, ax) * smoothstep(0.128, 0.118, ax)
    stripe = bandx * ((z > HC.z + 0.152) | ((y > HC.y) & (z > HC.z - 0.14))) * (ax < 0.2)
    hc = hc * (1 - stripe[..., None]) + three((0.62, 0.58, 0.8), (0.86, 0.83, 0.96), (1.0, 1.0, 1.0), lit) * stripe[..., None]
    lay(hm, mix(hc, (0.04, 0.02, 0.08), 0.4 * occ))
    lay(sel(T_RIM), mix(three((0.07, 0.05, 0.12), (0.18, 0.14, 0.27), (0.4, 0.34, 0.54), lit), (0.03, 0.02, 0.06), 0.4 * occ))
    vs = sel(T_VISOR)
    vc = gradient((0.03, 0.02, 0.07), (0.14, 0.1, 0.24), smoothstep(HC.z - 0.12, HC.z + 0.14, z))          # unten tief, oben heller
    streak = smoothstep(0.035, 0.012, np.abs((x * 0.8 + (z - HC.z) * 0.9) - 0.05)) + 0.6 * smoothstep(0.018, 0.006, np.abs((x * 0.8 + (z - HC.z) * 0.9) - 0.125))
    vc = mix(vc, (0.42, 0.36, 0.6), 0.5 * np.clip(streak, 0, 1) * (y < HC.y - 0.1) * (z > HC.z - 0.12))   # weiche schräge Spiegelung
    lay(vs, vc)
    # ---- Handschuhe: fingerlos, die Finger bleiben Haut; Fugen zwischen den Fingern, Naht am Handrücken
    gl = sel(T_GLOVE)
    gcol = mix(leather, (0.05, 0.03, 0.1), 0.4 * occ)
    for sfx, sg in ((".L", 1), (".R", -1)):
        F0 = np.array(HAND_FRAMES[sfx], np.float32); w0 = f3(side(J["wrist"], sg))
        loc = ((P - w0) @ F0) / HAND_K; here = (x * sg > 0)                                             # Lage im Maß der Hand
        lx = loc[..., 0] * (1 if sfx == ".R" else -1)
        tips = np.clip(smoothstep(0.108, 0.116, loc[..., 1]) + smoothstep(-0.034, -0.042, loc[..., 2]) * (loc[..., 1] > 0.05) * (lx > -0.066), 0, 1) * here    # nur die Finger: ab den Knöcheln und eingerollt unter der Handfläche
        sk = mix(skin, (0.72, 0.42, 0.34), 0.4 * occ)
        gap = sum(smoothstep(0.0055, 0.002, np.abs(lx - gx)) for gx in (-0.0328, 0.0, 0.0318))            # Fugen zwischen den Fingern
        sk = mix(sk, (0.62, 0.34, 0.27), 0.7 * np.clip(gap, 0, 1) * (loc[..., 1] > 0.06))
        gcol = np.where(here[..., None], gcol * (1 - tips[..., None]) + sk * tips[..., None], gcol)
        seam = smoothstep(0.004, 0.0015, np.abs(loc[..., 1] - 0.104)) * (loc[..., 2] > -0.03) * here      # Saum an den Fingeransätzen
        gcol = mix(gcol, LEA_L, 0.5 * seam * (1 - tips))
        backh = (loc[..., 2] > 0.012) * here * (1 - tips)                                                 # Handrücken: drei feine Ziernähte und eine Quernaht
        for gx in (-0.03, 0.0, 0.03):
            gcol = mix(gcol, LEA_D, 0.4 * smoothstep(0.003, 0.001, np.abs(lx - gx * (0.6 + 4.0 * loc[..., 1]))) * backh * (loc[..., 1] > 0.03) * (loc[..., 1] < 0.09))
        gcol = mix(gcol, LEA_L, 0.4 * smoothstep(0.004, 0.0015, np.abs(loc[..., 1] - 0.02)) * backh)
    lay(gl, gcol)
    # ---- Stiefel, Leder, Knieschützer, Metall, Leuchte
    bt = sel(T_BOOT)
    bc = three((0.06, 0.04, 0.1), (0.14, 0.1, 0.21), (0.31, 0.25, 0.43), lit)
    bc = mix(bc, LEA_L, 0.3 * smoothstep(0.007, 0.003, np.abs(z - 0.125)) * (z > 0.1))                    # Rahmennaht über der Sohle
    lay(bt, mix(bc, (0.03, 0.02, 0.06), 0.45 * occ))
    so = three((0.03, 0.02, 0.06), (0.08, 0.06, 0.13), (0.2, 0.16, 0.3), lit)
    so = mix(so, (0.015, 0.01, 0.04), 0.85 * (z < 0.062) * smoothstep(0.5, 0.85, 0.5 + 0.5 * np.sin((y + 0.3 * ax) * 52)) * (np.abs(N[..., 2]) < 0.6))   # Profilkerben
    lay(sel(T_SOLE), mix(so, (0.01, 0.01, 0.03), 0.4 * occ))
    lay(sel(T_LEATHER), mix(three((0.1, 0.07, 0.16), (0.23, 0.18, 0.32), (0.44, 0.37, 0.57), lit), (0.04, 0.03, 0.08), 0.45 * occ))
    lay(sel(T_PAD), mix(three((0.12, 0.09, 0.19), (0.25, 0.2, 0.36), (0.45, 0.38, 0.6), lit), (0.04, 0.03, 0.08), 0.6 * occ))
    lay(sel(T_METAL), mix(three(SIL_D, SIL_M, SIL_L, lit), (0.3, 0.27, 0.42), 0.4 * occ))
    tl = sel(T_TEAL); tcol = three((0.08, 0.6, 0.66), (0.2, 0.9, 0.9), (0.7, 1.0, 0.98), lit)
    lay(tl, tcol); em += tcol * (0.9 * tl)[..., None]
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

# ---------------------------------------------------------------- Haltung und Bewegungen

def stand(arm, breathe=0.0, lean=0.0, hop=0.0, twist=0.0, right=None, left=None, nod=0.0):
    """Haltung der Vorlage: breiter, ruhiger Stand, die Arme hängen locker herab, rechte Faust vor der Hüfte, linke
    seitlich; Oberkörper nur leicht gedreht"""
    reset_pose(arm)
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (0, 0, 1), 3 + twist); rot_world(arm, "Chest", (0, 0, 1), 4 + twist)
    rot_world(arm, "Chest", (1, 0, 0), breathe + lean); rot_world(arm, "Head", (0, 0, 1), -8 - 2 * twist); rot_world(arm, "Head", (1, 0, 0), nod)
    update()
    wr = right or (V((-0.385, -0.16, 0.86 + hop)), V((0.22, -0.2, -0.95)), V((-0.55, -0.8, 0.1)))
    wl = left or (V((0.46, -0.02, 0.81 + hop)), V((-0.06, -0.12, -1.0)), V((0.96, -0.25, 0.0)))
    reach(arm, ".R", wr[0], (-0.8, 0.55, 0.0)); turn_hand(arm, ".R", wr[1], wr[2])
    reach(arm, ".L", wl[0], (0.8, 0.5, 0.1)); turn_hand(arm, ".L", wl[1], wl[2])

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    idle = [(i * 8, (lambda t=i / 8.0: stand(arm, breathe=1.5 * S(t), twist=1.0 * S(t, 0.1)))) for i in range(9)]
    pose = [(i * 6, (lambda t=i / 8.0: stand(arm, breathe=1.2 * S(t), twist=0.8 * S(t, 0.1)))) for i in range(9)]
    # Platzhalter, bis die Kampfmechanik feststeht: kurzer Ruck nach vorn und zurück
    shoot = [(0, lambda: stand(arm)), (3, lambda: stand(arm, lean=4, twist=-3)), (7, lambda: stand(arm, lean=1, twist=1)), (12, lambda: stand(arm))]
    def cheer(t):
        up = 0.5 + 0.5 * S(t * 2); h = 0.1 * abs(S(t))
        stand(arm, hop=h, lean=-3, nod=-6,
              right=(V((-0.53, -0.12, 1.5 + 0.1 * up + h)), V((-0.1, 0.0, 1.0)), V((-1, 0.2, 0))))
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    make_actions(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Ablauf

def build(out):
    body = to_tris(body_shape(), 3700); helm = to_tris(helmet_shape(), 2200)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(helm, dg)
    arm = biped(J)
    mark(body, T_BODY, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(helm, T_HELM, G_HEAD, "Head")]
    parts += [mark(o, t, G_HEAD, "Head") for o, t in helmet_parts(bvh_h)]
    follow = []                                                                                          # liegt auf Rumpf oder Hose und bewegt sich mit ihnen
    shell, grid = jacket_shell(bvh_b)
    follow.append((shell, T_JACKET))
    leather, metal = jacket_parts(grid)
    follow += [(o, T_LEATHER) for o in leather] + [(o, T_METAL) for o in metal]
    b_leather, b_metal = belt_parts(bvh_b)
    follow.append((b_leather[0], T_LEATHER))
    parts += [mark(o, T_LEATHER, G_BODY, "Hips") for o in b_leather[1:]] + [mark(o, T_METAL, G_BODY, "Hips") for o in b_metal]
    follow += [(knee_pad(bvh_b, s), T_PAD) for s in (1, -1)]
    for o, t in follow:
        mark(o, t, G_BODY); copy_weights(o, body); parts.append(o)
    for s in (1, -1):
        parts += [mark(o, t, G_BODY, bone) for o, t, bone in arm_parts(s)]
    for s, sfx in ((-1, ".R"), (1, ".L")):                                                               # Fäuste
        h = to_tris(fist_mesh("Hand" + sfx, HAND_K), 1050)
        wr, el = side(J["wrist"], s), side(J["elbow"], s)
        Y = (wr - el).normalized()
        if s > 0:
            mirror_x(h); X = V((0, -1, 0))
        else:
            X = V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        place(h, wr - Y * 0.012, X, Y, Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        grp = G_HANDL if s > 0 else G_HANDR
        parts.append(mark(h, T_GLOVE, grp, "Hand" + sfx))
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
    add_muzzle(arm, "Chest", V((0, -0.45, 1.05)))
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
