# Fliegerhund (Wunsch 06.12.2026, Arbeitsname): zweibeiniger Corgi in Fliegerkappe mit Schutzbrille, Lederjacke und
# Flugrucksack, nachgebaut nach Vorlage_Raw/Agent_Fliegerhund_v1. FLIEGERHUND_VORN.png gilt für Gesicht, Farben und
# Proportionen, FLIEGERHUND_RUECKEN_DETAILS.png für Rücken, Rucksack (Platz und Anzahl der Teile) und Spielansicht
# (BLENDER_FLIEGERHUND.md, PRUEFUNG_UND_UEBERGABE.md). Aufruf:
#   blender -b -P tools/heroes/fliegerhund_premium.py -- fliegerhund <ziel.glb>
# Umgebung STUFE=form: feste Farbe je Teil statt Bemalung (Formprüfung gegen die Vorlage); BLEND=<datei>: zusätzlich die
# bearbeitbare .blend speichern; TEXTUR=<Kantenlänge> (2048); TEILE=1: Dreiecke je Teil ausgeben.
# Figur 2,0 hoch (Ohrspitzen), Füße auf z = 0, Blick nach -Y, links der Figur ist +X. „Links/rechts“ meint immer die
# Körperseite des Hundes: die zwei Enden des roten Halstuchs liegen LINKS (+X), weit außerhalb des Ventilatorrings.
# Die Angriffsart ist noch offen: deshalb weder Waffe noch Shoot-Bewegung noch Muzzle (BLENDER_FLIEGERHUND.md).
# Aufbau wie beim Agenten (tools/heroes/agent_premium.py, Bausteine von Jaspa, Biker und premium_figur): Rumpf mit Jacke,
# Hals und Hose ist eine Haut; Kopf mit Kappe, Brille, Ohren und Gesicht ist starr am Kopf; der Rucksack (Kasten, Ring,
# Düsen) ist starr an der Brust, der Rotor dreht sich an einem eigenen Knochen um die Normale des Rings.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *
from jaspa_premium import (frame_of, ellip, drum, oriented_box, rect_loop, hit_from, keep_largest, dirv, bleed, part_groups, tri_count)
from biker_premium import fist_parts

STUFE = os.environ.get("STUFE", "voll")
V = lambda p: Vector(p)
side = lambda p, s: Vector((p[0] * s, p[1], p[2]))

def ss(a, b, x):
    """weicher Übergang 0 -> 1 zwischen a und b (auch fallend, wenn b < a)"""
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)

# ---------------------------------------------------------------- Maße (an Vorder- und Rückenblatt abgelesen)
# Ohrspitzen 2,0 · Kappe oben 1,80 · Brille 1,66–1,82 · Augen 1,46–1,58 · Nase 1,45 · Maul 1,30–1,36 · Kinn 1,27 ·
# Kragen 1,12–1,32 · Schultern 1,15 · Rucksack 0,70–1,21 · Gurt 0,73 · Jackensaum 0,63 · Düsen 0,59–0,72 · Schwanz
# 0,43–0,60 · Stiefelstulpe 0,24–0,33 · Stiefel 0–0,33. Kopf breiter als der Rumpf (Kindchenschema der Vorlage).
HC = V((0.0, 0.05, 1.5))                         # Schädelmitte
SKULL = (0.33, 0.29, 0.275)
J = dict(hips=(0, 0.02, 0.66), spine=(0, 0.02, 0.8), chest=(0, 0.02, 0.95), neck=(0, 0.03, 1.18), head=(0, 0.04, 1.3), top=(0, 0.04, 2.0),
         clav=(0.07, 0.02, 1.12), shoulder=(0.27, 0.03, 1.09), elbow=(0.35, 0.05, 0.905), wrist=(0.41, 0.02, 0.7), palm=(0.44, 0.0, 0.615),
         hip=(0.15, 0.02, 0.6), knee=(0.175, 0.0, 0.38), ankle=(0.2, 0.03, 0.15), toe=(0.21, -0.26, 0.05))
HAND_K = 1.72                                   # große runde Pfoten in Handschuhen
HEM_Z, BELT_Z = 0.635, 0.735                    # Jackensaum, Hüftgurt des Rucksacks
NECK_C = V((0.0, 0.04, 0.0))                    # Halsachse (x, y)

T_FUR, T_CREAM, T_CAP, T_JACKET, T_HEM, T_PANTS, T_GLOVE, T_BOOT, T_SOLE, T_STRAP, T_METAL, T_LENS, T_RED, T_SCARF, \
    T_YELLOW, T_GLOW, T_DARK, T_NOSE, T_MOUTH, T_TONGUE = range(20)
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_PACK, G_ROTOR = range(6)
T_FINGER = 20                                   # Finger und Daumen: Handschuh, die eingerollten Glieder schauen creme heraus
T_EYE = 30                                      # eigenes Material (Augen), wird nach der Bemalung angefügt
HAND_AT = {}                                    # je Seite: Ursprung und Achsen der Faust (für die Bemalung)

FLAT = {T_FUR: (0.96, 0.52, 0.14), T_CREAM: (0.99, 0.88, 0.7), T_CAP: (0.45, 0.2, 0.1), T_JACKET: (0.47, 0.21, 0.13),
        T_HEM: (0.86, 0.5, 0.2), T_PANTS: (0.9, 0.76, 0.56), T_GLOVE: (0.38, 0.16, 0.1), T_BOOT: (0.42, 0.18, 0.11),
        T_SOLE: (0.24, 0.11, 0.07), T_STRAP: (0.33, 0.15, 0.09), T_METAL: (0.6, 0.59, 0.65), T_LENS: (0.1, 0.48, 0.95),
        T_RED: (0.86, 0.12, 0.16), T_SCARF: (0.88, 0.14, 0.16), T_YELLOW: (1.0, 0.8, 0.1), T_GLOW: (1.0, 0.78, 0.25),
        T_DARK: (0.16, 0.13, 0.14), T_NOSE: (0.06, 0.05, 0.06), T_MOUTH: (0.32, 0.06, 0.08), T_TONGUE: (0.96, 0.48, 0.55),
        T_FINGER: (0.38, 0.16, 0.1)}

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

# ---------------------------------------------------------------- Rumpf mit Jacke und Hose, Kopf

def body_shape():
    """runder, kompakter Rumpf in der Lederjacke, kurzer Hals im Kragen, kurze kräftige Beine in der Hose bis in die
    Stiefel: eine Haut (Arme, Kopf, Stiefel sind eigene Teile)"""
    parts = [("e", (0, 0.03, 0.98), (0.262, 0.205, 0.2)), ("e", (0, 0.015, 0.8), (0.27, 0.215, 0.16)),        # Brust, Bauch
             ("e", (0, 0.03, 0.645), (0.25, 0.2, 0.12)),                                                    # Becken
             ("c", (-0.15, 0.03, 0.575), (0.15, 0.03, 0.575), 0.105),                                       # Schritt: Hosenboden quer, kein Knubbel
             ("c", (0, 0.04, 1.05), (0, 0.045, 1.3), 0.125)]                                                # Hals
    for s in (1, -1):
        parts.append(("e", (0.19 * s, 0.03, 1.08), (0.105, 0.12, 0.09)))                                    # Schulterpartie
        hp, kn, an = side(J["hip"], s), side(J["knee"], s), side(J["ankle"], s)
        parts += [("c", hp + V((0, 0, 0.02)), kn, 0.122), ("c", kn, an + V((0, 0, 0.17)), 0.112)]           # Hosenbein endet im Stiefelschaft
    return blob("Koerper", parts, voxel=0.012, smooth=6)

def head_shape():
    """großer runder Schädel, volle Wangen, kurze kräftige Schnauze mit Nasenrücken, Unterkiefer und Hals"""
    parts = [("e", HC, SKULL),
             ("e", HC + V((0, -0.06, -0.13)), (0.3, 0.24, 0.17)),                                          # volle Wangen
             ("e", V((0, -0.27, 1.41)), (0.14, 0.155, 0.086)),                                             # Schnauze (Oberlippe)
             ("e", V((0, -0.2, 1.47)), (0.09, 0.15, 0.068)),                                               # Nasenrücken
             ("e", V((0, -0.2, 1.29)), (0.13, 0.13, 0.056)),                                               # Unterkiefer, Kinn
             ("c", (0, 0.04, 1.08), (0, 0.045, 1.36), 0.118)]                                              # Hals
    return blob("Kopf", parts, voxel=0.0095, smooth=6)

# ---------------------------------------------------------------- Ohren: dick, rund, stehend, vorn eine flache Mulde

EAR_L, EAR_W, EAR_TH = 0.0, 0.146, 0.105        # Länge (wird gerechnet), halbe Breite und Dicke am Fuß
EARS = {}                                       # je Seite: Fuß, Achse A (hoch), U (quer), N (Innenseite), Länge

def ear_frame(s):
    base = V((0.215 * s, 0.08, 1.575))
    A = V((0.3 * s, 0.06, 1.0)).normalized()
    N0 = V((0.5 * s, -1.0, 0.05)); N = (N0 - A * N0.dot(A)).normalized()
    U = A.cross(N)
    L = (2.0 - base.z) / A.z
    return base, A, U, N, L

def ear_w(t):
    return EAR_W * (1 - t) ** 0.46 * (1 + 0.3 * t)

def ear_th(t):
    return EAR_TH * (1 - 0.45 * t) * (1 - t) ** 0.22

def ear_cup(t):
    return 0.5 * ear_th(t) / 2 * ss(0.06, 0.26, t) * (1 - ss(0.72, 0.94, t))

def ear_point(s, t, u, v):
    """Punkt der Ohrhülle: t entlang (0 Fuß, 1 Spitze), u quer (-1..1), v Dicke (-1 hinten .. 1 innen vorn)"""
    base, A, U, N, L = EARS[s]
    c = base + A * (L * t) + V((s, 0, 0)) * (0.028 * t * t)                     # Spitze neigt sich eine Spur nach außen
    pw = lambda x, q: math.copysign(abs(x) ** q, x)
    if v >= 0:
        n = ear_th(t) / 2 * pw(v, 0.7) - ear_cup(t) * (1 - u * u)
    else:
        n = -ear_th(t) / 2 * pw(-v, 0.7) * (1 - 0.15 * u * u)
    return c + U * (ear_w(t) * pw(u, 0.85)) + N * n

def ear(s, nt=26, segs=22):
    EARS[s] = ear_frame(s)
    bm = bmesh.new(); rings = []
    for i in range(nt):
        t = 1 - (1 - i / nt) ** 1.25
        ring = []
        for k in range(segs):
            ph = 2 * math.pi * k / segs
            ring.append(bm.verts.new(ear_point(s, t, math.cos(ph), math.sin(ph))))
        rings.append(ring)
    base, A, U, N, L = EARS[s]
    tip = bm.verts.new(ear_point(s, 1.0, 0.0, 0.0) + A * 0.004)
    bot = bm.verts.new(base - A * 0.02)
    for k in range(segs):
        j = (k + 1) % segs
        bm.faces.new([bot, rings[0][j], rings[0][k]]); bm.faces.new([tip, rings[-1][k], rings[-1][j]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[k], r0[j], r1[j], r1[k]])
    return finish("Ohr", bm)

def ear_local(P, s):
    """Lage eines Punkts im Maß des Ohrs: (t, u relativ zur Breite, n entlang der Innenseite)"""
    base, A, U, N, L = EARS[s]
    d = P - base; t = d.dot(A) / L
    return t, d.dot(U) / max(ear_w(min(max(t, 0.0), 0.999)), 1e-3), d.dot(N)

# ---------------------------------------------------------------- Fliegerkappe mit echten Aussparungen um die Ohren

# hinten reicht die Kappe tiefer, als der Kragen erlaubt: dort setzt der Kragen selbst den Rand (cap_shape, COL_GAP)
CAPLINE = [(0, 22), (16, 22), (30, 21), (42, 18), (52, 9), (62, -6), (72, -20), (82, -36), (100, -42), (120, -50), (145, -58), (180, -60)]
COL_GAP = 0.010                                  # Kappenrand hinten: so weit über dem Fellkragen (anliegend, aber getrennt)
COL_GAP_SIDE = 0.02                              # seitlich mehr Luft: die Klappen sitzen starr am Kopf, der dort neigt und dreht
BACK_AZ = (100.0, 125.0)                         # Übergang Seite → Hinterkopf (Winkel von vorn)

def capline_el(az):
    a = abs(az)
    for (a0, e0), (a1, e1) in zip(CAPLINE, CAPLINE[1:]):
        if a <= a1:
            return e0 + (e1 - e0) * (a - a0) / (a1 - a0)
    return CAPLINE[-1][1]

def az_el(d):
    return math.degrees(math.atan2(d.x, -d.y)), math.degrees(math.asin(max(-1.0, min(1.0, d.z))))

def cap_shape(bvh_k, bvh_ears, bvh_col=None):
    """braune Lederkappe: eng über Stirn, Scheitel und Hinterkopf, seitlich als runde Klappe bis auf die Wangen; um jedes
    Ohr eine echte Aussparung mit gerundetem Rand (das Ohr wächst frei aus dem Kopf). Wie die Haube des Agenten: Kugelnetz
    um den Kopf, das nur innerhalb des Kappenrands aus dem Schädel tritt; der Rand wird am feinen Netz rund abgerollt.
    Hinten geht die Kappe bis auf den Fellkragen hinab: Ihr Rand endet COL_GAP über dem Kragen und rollt dort weich ein,
    so liegt sie an, ohne in den Kragen überzugehen."""
    def skull_r(d):
        hit = bvh_k.ray_cast(HC + d * 0.7, -d, 0.7)[0]
        return (hit - HC).length if hit else 0.25
    def margin(P, d):
        az, el = az_el(d)
        m = math.radians(el - capline_el(az)) * 0.29                          # Abstand zum Kappenrand in Metern
        for b in bvh_ears:
            q, n, _, dist = b.find_nearest(P)
            if q is not None:
                inside = (P - q).dot(n) < 0
                m = min(m, (-dist if inside else dist) - 0.016)
        if bvh_col is not None:
            q, n, _, dist = bvh_col.find_nearest(P)
            if q is not None:
                gap = COL_GAP + COL_GAP_SIDE * (1.0 - ss(BACK_AZ[0], BACK_AZ[1], abs(az_el(d)[0])))
                m = min(m, (-dist if (P - q).dot(n) < 0 else dist) - gap)
        return m
    def thick(d):
        az, el = az_el(d)
        t = 0.03 + 0.01 * ss(-20, -40, el) * math.exp(-((abs(az) - 92) / 26) ** 2)     # seitliche Klappen etwas dicker
        return t
    bm = bmesh.new(); NL, NA = 50, 80; rows = []
    for i in range(1, NL):
        el = 90 - 180 * i / NL
        row = []
        for j in range(NA):
            d = dirv(360 * j / NA, el); sr = skull_r(d)
            m = margin(HC + d * (sr + 0.03), d) if el > -64 else -1.0
            r = sr - 0.03 + (thick(d) + 0.03) * ss(-0.01, 0.022, m)
            row.append(bm.verts.new(HC + d * r if el > -64 else HC + d * 0.16))
        rows.append(row)
    top = bm.verts.new(HC + V((0, 0, 1)) * (skull_r(V((0, 0, 1))) + 0.03)); bot = bm.verts.new(HC + V((0, 0, -0.16)))
    for j in range(NA):
        bm.faces.new([top, rows[0][(j + 1) % NA], rows[0][j]]); bm.faces.new([bot, rows[-1][j], rows[-1][(j + 1) % NA]])
    for r0, r1 in zip(rows, rows[1:]):
        for j in range(NA):
            bm.faces.new([r0[j], r0[(j + 1) % NA], r1[(j + 1) % NA], r1[j]])
    g = finish("Kappe", bm)
    finish_skin(g, 0.0062, 1.0, smooth_it=2)
    g = keep_largest(g)
    # Rand am feinen Netz: darunter sinkt alles in den Kopf, knapp darüber rollt die Kante rund ab (Viertelkreis)
    RR = 0.03
    for v in g.data.vertices:
        d = (v.co - HC).normalized(); r = (v.co - HC).length; sr = skull_r(d)
        m = margin(HC + d * (sr + 0.03), d)
        if m < RR:
            q = math.sqrt(max(0.0, 1.0 - (1.0 - max(m, 0.0) / RR) ** 2))
            v.co = HC + d * min(r, sr - 0.03 if m <= 0.0 else sr + max(r - sr, 0.0) * q)
    bm = bmesh.new(); bm.from_mesh(g.data)
    inside = []
    for v in bm.verts:
        loc, nor, _, _ = bvh_k.find_nearest(v.co)
        if loc is not None and (v.co - loc).dot(nor) < -0.012:
            inside.append(v)
    bmesh.ops.delete(bm, geom=inside, context='VERTS'); bm.to_mesh(g.data); bm.free(); g.data.update()
    return g

RIM_FOLLOW = (0.015, 0.09)                       # Kappenrand: bis 1,5 cm am Kragen ganz mit ihm, ab 9 cm ganz am Kopf

def soft_rim(cap, col):
    """hinten geht der untere Rand der Kappe (und das Fell im Nacken darunter) weich mit dem Kragen mit: Nahe am Kragen
    übernimmt er dessen Gewichte, nach oben hin gehört er wieder ganz zum Kopf. So bleibt der schmale Spalt zwischen Kappe
    und Kragen auch beim Nicken, Neigen und Umschauen erhalten, statt dass der Kopf die Kappe in den Kragen drückt. Zur
    Seite hin (Gesicht, Wangenbüschel, Klappen) bleibt alles starr am Kopf."""
    bvh = BVHTree.FromObject(col, bpy.context.evaluated_depsgraph_get())
    kd = KDTree(len(col.data.vertices))
    for v in col.data.vertices:
        kd.insert(v.co, v.index)
    kd.balance()
    names = {g.index: g.name for g in col.vertex_groups}
    head = cap.vertex_groups["Head"]
    for v in cap.data.vertices:
        q, _, _, d = bvh.find_nearest(v.co, RIM_FOLLOW[1])
        if q is None:
            continue
        f = (1.0 - ss(RIM_FOLLOW[0], RIM_FOLLOW[1], d)) * ss(BACK_AZ[0], BACK_AZ[1], abs(az_el((v.co - HC).normalized())[0]))
        if f <= 0.0:
            continue
        head.add([v.index], 1.0 - f, 'REPLACE')
        for e in col.data.vertices[kd.find(v.co)[1]].groups:
            if e.weight * f > 0.002:
                (cap.vertex_groups.get(names[e.group]) or cap.vertex_groups.new(name=names[e.group])).add([v.index], e.weight * f, 'REPLACE')

# ---------------------------------------------------------------- Schutzbrille mit Band um den Hinterkopf

GOG_R, GOG_SU, GOG_SV = 0.106, 1.16, 0.94       # Brille: Halbmesser der Fassung, oval gestreckt (quer breiter als hoch)

def oval(o, c, u, v, su, sv):
    """Teil um c in der Ebene (u, v) strecken: quer su-fach, hoch sv-fach"""
    for p in o.data.vertices:
        d = p.co - c
        p.co = c + d + u * (d.dot(u) * (su - 1.0)) + v * (d.dot(v) * (sv - 1.0))
    o.data.update()
    return o

def goggles(bvh_c):
    """zwei große, ovale blaue Gläser vorn auf der Kappe über der Stirn (wie in der Vorlage nach vorn oben geneigt),
    kräftige graue Fassungen, kurzer grauer Steg; das braune Band läuft unter den Ohren um den Hinterkopf, dort drei
    graue Beschläge"""
    metal, lens, strap = [], [], []
    centers = []
    for s in (1, -1):
        d0 = dirv(30 * s, 36)
        hit, n, _, _ = bvh_c.ray_cast(HC + d0 * 1.0, -d0, 1.0)
        nn = (n + V((0.0, -0.55, 0.02))).normalized()
        c = hit + nn * 0.036
        u, v, _ = frame_of(nn)
        R = GOG_R
        metal.append(oval(drum("Becher%d" % s, c - nn * 0.012, nn, R, 0.031, bevel=0.011, R2=R * 0.88), c, u, v, GOG_SU, GOG_SV))
        metal.append(oval(torus("Fassung%d" % s, c + nn * 0.017, nn, R, 0.029, n=28, m=8), c, u, v, GOG_SU, GOG_SV))
        lens.append(ellip("Glas%d" % s, c + nn * 0.015, (0.09 * GOG_SU, 0.09 * GOG_SV, 0.028), (u, v, nn), segs=(20, 8)))
        centers.append((c, nn, u, v))
    (cl, nl, ul, vl), (cr, nr, ur, vr) = centers
    a = cl - ul * R * GOG_SU + nl * 0.014; b = cr + ur * R * GOG_SU + nr * 0.014
    metal.append(sweep("Steg", [a, (a + b) / 2 + V((0, -0.004, 0.012)), b], [0.014] * 3, segs=8, flat=0.6))
    # Band: von den Fassungen schräg hinab unter den Ohren hindurch zum Hinterkopf (dort am tiefsten)
    def band_el(az):
        a = abs(az)
        return float(np.interp(a, [32, 50, 68, 85, 100, 125, 180], [36, 27, 15, 3, -3, -2, 0]))
    pts, nrm = [], []
    for az in np.linspace(33, 327, 40):
        d = dirv(az, band_el(az if az <= 180 else 360 - az))
        hit, nn, _, _ = bvh_c.ray_cast(HC + d * 1.0, -d, 1.0)
        if hit is None:
            raise RuntimeError("Brillenband trifft die Kappe nicht (Ohrloch?) bei az %.0f" % az)
        pts.append(hit + nn * 0.01); nrm.append(nn)
    strap.append(ribbon("Brillenband", pts, nrm, 0.03, 0.011, segs=8))
    for k in (len(pts) // 2, 9, len(pts) - 10):
        bc, bn = pts[k] + nrm[k] * 0.012, nrm[k]
        u, v, _ = frame_of(bn)
        metal.append(oriented_box("Beschlag", bc, (u, v, bn), (0.024, 0.026, 0.008), 0.006, segs=1))
    return metal, lens, strap

# ---------------------------------------------------------------- Gesicht

def eye_material():
    """weiße Augenfläche, große braune Iris zur Nase hin, dunkle Pupille, ein einzelner Glanzpunkt oben außen, außen
    oben ein kurzer dunkler Lidstrich (wie in der Hundevorlage)"""
    n = 128
    ax = np.linspace(-1, 1, n, dtype=np.float32); x, y = np.meshgrid(ax, ax)          # x > 0: zur Nase hin
    col = np.zeros((n, n, 3), np.float32) + f3((0.99, 0.98, 0.96))
    col = mix(col, (0.82, 0.8, 0.84), 0.6 * smoothstep(0.55, 1.0, np.hypot(x, y)))
    ix, iy, ir = 0.2, 0.02, 0.74
    di = np.hypot((x - ix) / ir, (y - iy) / (ir * 1.05))
    iris = smoothstep(1.02, 0.96, di)
    ic = mix(np.zeros_like(col) + f3((0.47, 0.25, 0.12)), (0.22, 0.1, 0.05), smoothstep(0.1, 0.95, y - iy + 0.3))
    ic = mix(ic, (0.62, 0.36, 0.18), 0.6 * smoothstep(0.0, -0.8, y - iy) * smoothstep(0.35, 0.85, di))
    col = mix(col, ic, iris)
    col = mix(col, (0.14, 0.06, 0.04), 0.9 * smoothstep(0.92, 1.0, di) * smoothstep(1.06, 1.0, di))
    col = mix(col, (0.06, 0.03, 0.03), smoothstep(0.5, 0.44, np.hypot(x - ix - 0.02, (y - iy) / 1.05)))
    col = mix(col, (1.0, 1.0, 1.0), smoothstep(0.2, 0.15, np.hypot(x - ix + 0.2, y - iy - 0.32)))
    lid = smoothstep(0.86, 0.94, np.hypot(x, y)) * smoothstep(0.1, 0.5, y) * smoothstep(-0.2, -0.7, x)
    col = mix(col, (0.13, 0.06, 0.04), lid)
    arr = np.ones((n, n, 4), np.float32); arr[..., :3] = col
    m = bpy.data.materials.new("Auge"); m.use_nodes = True
    nt = m.node_tree; pr = nt.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = 0.22
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = new_image("Auge_Farbe", arr)
    nt.links.new(tex.outputs["Color"], pr.inputs["Base Color"])
    return m

EYE_C = (0.142, 1.52); EYE_AB = (0.05, 0.063)

def face_parts(bvh, eye_m):
    """große Augen (eigene Textur), schwarze Nase, offenes Maul mit kurzer rosa Zunge, je Wange drei breite helle
    Fellbüschel"""
    def on(x, z, lift):
        hit, n, _, _ = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)
        return hit + n * lift
    eyes = []
    for s in (1, -1):
        cx, cz = EYE_C[0] * s, EYE_C[1]; a, b = EYE_AB
        bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); uv = {}
        c = bm.verts.new(on(cx, cz, 0.006)); uv[c] = (0.5, 0.5); rings = []; nseg = 24
        for t in (0.35, 0.7, 1.0):
            ring = []
            for k in range(nseg):
                ph = k * 2 * math.pi / nseg
                v = bm.verts.new(on(cx + a * t * math.cos(ph), cz + b * t * math.sin(ph), 0.006 - 0.004 * t ** 2))
                uv[v] = (0.5 - 0.5 * t * math.cos(ph) * s, 0.5 + 0.5 * t * math.sin(ph)); ring.append(v)
            rings.append(ring)
        for k in range(nseg):
            bm.faces.new([c, rings[0][k], rings[0][(k + 1) % nseg]] if s > 0 else [c, rings[0][(k + 1) % nseg], rings[0][k]])
        for r0, r1 in zip(rings, rings[1:]):
            for k in range(nseg):
                q = [r0[k], r1[k], r1[(k + 1) % nseg], r0[(k + 1) % nseg]]
                bm.faces.new(q if s > 0 else q[::-1])
        for f in bm.faces:
            for l in f.loops:
                l[uvl].uv = uv[l.vert]
        eyes.append(give(finish("Auge%d" % s, bm), eye_m))
    nose = [ellip("Nase", V((0, -0.418, 1.455)), (0.052, 0.036, 0.036), segs=(16, 8))]
    # offenes Maul: dunkles Grinsen zwischen Oberlippe und Kinn, die Winkel steigen an
    line = []
    for u in np.linspace(-1, 1, 11):
        xx = 0.1 * u; zz = 1.333 + 0.022 * u * u
        hit, n, _, _ = bvh.ray_cast(V((xx, -1.0, zz)), V((0, 1, 0)), 2.0)
        line.append(hit + V((0, 0.012, 0)) * (1 - 0.6 * u * u))
    mouth = [sweep("Maul", line, [0.024 + 0.008 * (1 - u * u) for u in np.linspace(-1, 1, 11)], segs=9, flat=0.6, flat_axis=(0, 1, 0))]
    td = V((0, -0.5, -0.87)).normalized(); tx = V((1, 0, 0)); ty = td.cross(tx)
    tongue = [ellip("Zunge", V((-0.014, -0.322, 1.3)), (0.042, 0.02, 0.052), (tx, ty, td), segs=(12, 8))]
    tufts = []
    for s in (1, -1):
        for k, (z, out, drop, r) in enumerate(((1.4, 0.08, 0.035, 0.064), (1.355, 0.07, 0.075, 0.06), (1.31, 0.042, 0.088, 0.054))):
            hit, n, _, _ = bvh.ray_cast(V((0.6 * s, -0.15 + 0.025 * k, z)), V((-s, 0, 0)), 2.0)
            p0 = hit - n * 0.05
            p2 = hit + V((out * s, -0.01 - 0.01 * k, -drop))
            p1 = (p0 + p2) / 2 + V((0.01 * s, -0.004, 0.014))
            pts = [qbez(p0, p1, p2, t) for t in np.linspace(0, 1, 10)]
            rad = [r * (1 - t) ** 0.85 + 0.004 for t in np.linspace(0, 1, 10)]
            tufts.append(sweep("Wangenfell", pts, rad, segs=10, flat=0.5, flat_axis=(0, 1, 0)))
    return eyes, nose, mouth, tongue, tufts

# ---------------------------------------------------------------- Kragen, Halstuch

def collar():
    """cremefarbener Fellkragen der Jacke: drei große weiche Wülste rund um den Hals (hinten höher, vorn offen; dort liegt
    das Halstuch)"""
    pts, rad = [], []
    for ph in np.linspace(math.radians(40), math.radians(320), 44):
        z = 1.13 + 0.13 * (1 - math.cos(ph)) / 2
        pts.append(V((0.238 * math.sin(ph), NECK_C.y - 0.212 * math.cos(ph), z)))
        rad.append(0.084 + 0.02 * math.exp(-((ph - 1.25) / 0.55) ** 2) + 0.02 * math.exp(-((ph - 5.03) / 0.55) ** 2))
    return sweep("Kragen", pts, rad, segs=16, flat=0.8)

def scarf():
    """rotes Halstuch: Band vorn um den Hals, Knoten vorn links, zwei kurze dicke Enden weisen nach links außen"""
    band_pts = []
    for ph in np.linspace(math.radians(-50), math.radians(50), 13):         # Enden verschwinden unter dem Kragen, weg von den Ärmeln
        band_pts.append(V((0.2 * math.sin(ph), NECK_C.y - 0.235 * math.cos(ph), 1.135 + 0.03 * (1 - math.cos(ph)))))
    band = sweep("Tuch", band_pts, [0.068] * len(band_pts), segs=14, flat=0.72)
    knot = ellip("Knoten", V((0.125, -0.255, 1.11)), (0.072, 0.06, 0.068), segs=(16, 10))
    ends = []
    for k, (p1, p2, w) in enumerate((((0.245, -0.3, 1.1), (0.3, -0.272, 0.97), 0.08), (((0.2, -0.285, 1.04), (0.25, -0.25, 0.92), 0.072)))):
        pts = [V((0.14, -0.25, 1.11)), V(p1), V(p2)]
        line = [qbez(pts[0], pts[1], pts[2], t) for t in np.linspace(0, 1, 11)]
        rads = [w * (1.0 - 0.15 * t) * (0.6 + 0.4 * math.sin(math.pi * min(t / 0.35, 1.0) / 2)) * (1 - 0.5 * ss(0.85, 1.0, t)) for t in np.linspace(0, 1, 11)]
        ends.append(sweep("Tuchende", line, rads, segs=12, flat=0.3, flat_axis=(0, 1, 0.2)))
    return [band, knot] + ends

# ---------------------------------------------------------------- Jacke: Saum, Vorderkanten; Gurte

def jacket_parts(bvh_b):
    """Saum der Lederjacke als runder Wulst über der Hose (heller Futterrand) und die beiden Vorderkanten neben der
    cremefarbenen Hemdbahn"""
    hem_pts, hem_n = [], []
    for a in np.linspace(0, 360, 49)[:-1]:
        d = V((math.sin(math.radians(a)), -math.cos(math.radians(a)), 0))
        hit, n = hit_from(bvh_b, V((0, 0.03, HEM_Z + 0.02)) + d * 0.7, -d, 0.0)
        hem_pts.append(hit + V((n.x, n.y, 0)).normalized() * 0.014); hem_n.append(n)
    hem_pts.append(hem_pts[0])
    hem = sweep("Saum", hem_pts, [0.027] * len(hem_pts), segs=10, flat=0.9)
    edges = []
    for s in (1, -1):
        line = []
        for z in np.linspace(HEM_Z + 0.02, 1.16, 12):
            x = (0.06 + 0.05 * (z - HEM_Z) / (1.16 - HEM_Z)) * s
            hit, n = hit_from(bvh_b, V((x, -1.0, z)), (0, 1, 0), 0.008)
            line.append(hit)
        edges.append(sweep("Vorderkante", line, [0.017] * len(line), segs=8, flat=0.7, flat_axis=(0, 1, 0)))
    return [hem], edges

def surface_line(bvh, pts, lift, n=40):
    """Linie durch Stützpunkte, auf die Fläche gelegt (nächster Punkt + lift entlang der Flächenrichtung)"""
    P = [V(p) for p in pts]; out, nrm = [], []
    L = [0.0]
    for a, b in zip(P, P[1:]):
        L.append(L[-1] + (b - a).length)
    for k in range(n):
        s_ = L[-1] * k / (n - 1)
        i = max(j for j in range(len(L)) if L[j] <= s_ + 1e-9); i = min(i, len(P) - 2)
        f = (s_ - L[i]) / max(L[i + 1] - L[i], 1e-9)
        q = P[i].lerp(P[i + 1], f)
        loc, nn, _, _ = bvh.find_nearest(q)
        out.append(loc + nn * lift); nrm.append(nn)
    for _ in range(4):
        out = [out[0]] + [out[i] * 0.5 + (out[i - 1] + out[i + 1]) * 0.25 for i in range(1, len(out) - 1)] + [out[-1]]
    return out, nrm

def straps(bvh_b):
    """zwei braune Schultergurte vom Kasten über die Schultern (unter dem Kragen) hinab zum Hüftgurt, vorn je eine breite
    graue Schnalle; Hüftgurt rundum mit großer grauer Schnalle vorn in der Mitte"""
    leather, metal = [], []
    for s in (1, -1):
        pts = [(0.12 * s, 0.26, 1.1), (0.15 * s, 0.16, 1.2), (0.16 * s, -0.02, 1.2), (0.155 * s, -0.17, 1.08), (0.145 * s, -0.21, 0.92), (0.14 * s, -0.2, BELT_Z + 0.03)]
        line, nrm = surface_line(bvh_b, pts, 0.012)
        leather.append(ribbon("Schultergurt", line, nrm, 0.034, 0.012, segs=8))
        c, n = hit_from(bvh_b, V((0.145 * s, -1.0, 0.98)), (0, 1, 0), 0.03)
        u, v, _ = frame_of(n)
        metal.append(loop_frame("Gurtschnalle", rect_loop(c, u, v, 0.046, 0.034, 0.01), n, 0.009, 0.009))
        metal.append(sweep("Steg", [c - u * 0.04, c + u * 0.04], [0.007, 0.007], segs=6))
    pts, nrm = [], []
    for a in np.linspace(0, 360, 49):
        d = V((math.sin(math.radians(a)), -math.cos(math.radians(a)), 0))
        hit, n = hit_from(bvh_b, V((0, 0.02, BELT_Z)) + d * 0.7, -d, 0.012)
        pts.append(hit); nrm.append(n)
    leather.append(ribbon("Hueftgurt", pts, nrm, 0.042, 0.014, segs=8))
    c, n = hit_from(bvh_b, V((0, -1.0, BELT_Z)), (0, 1, 0), 0.03)
    u, v, _ = frame_of(n)
    metal.append(loop_frame("Schnalle", rect_loop(c, u, v, 0.07, 0.052, 0.014), n, 0.013, 0.012))
    metal.append(oriented_box("Schnallenplatte", c - n * 0.006, (u, v, n), (0.04, 0.026, 0.008), 0.006, segs=2))
    return leather, metal

# ---------------------------------------------------------------- Flugrucksack (verbindliche Rückengeometrie)

BOX_C, BOX_H = V((0.0, 0.4, 0.93)), (0.245, 0.12, 0.26)
RING_C = V((0.0, 0.55, 0.945)); RING_R, RING_T = 0.208, 0.04
ROTOR_C = V((0.0, 0.556, 0.945)); BLADE_R = 0.146
NOZZLE_X, NOZZLE_Y, NOZZLE_TOP, NOZZLE_BOT = 0.106, 0.4, 0.705, 0.572

def backpack():
    """genau ein mittiger roter Kasten, ein großer grauer Ring auf der Rückseite mit dunkler Lüfterkammer, genau zwei
    kurze graue Düsen unten nebeneinander (innen gelb), je Seite ein graues Blech; alles starr an der Brust"""
    red = [rounded_box("Kasten", BOX_C, BOX_H, 0.075, segs=4)]
    metal, dark, glow = [], [], []
    rear = BOX_C.y + BOX_H[1]
    metal.append(torus("Ring", RING_C, (0, 1, 0), RING_R, RING_T, n=40, m=12, flat=0.85))
    dark.append(drum("Kammer", V((0, rear - 0.005, RING_C.z)), (0, 1, 0), RING_R - 0.012, 0.01, bevel=0.004, n=32))
    for s in (1, -1):
        metal.append(oriented_box("Blech", V((s * (BOX_H[0] + 0.004), BOX_C.y + 0.01, 0.87)), (V((1, 0, 0)), V((0, 1, 0)), V((0, 0, 1))),
                                  (0.012, 0.07, 0.085), 0.008, segs=2))
        for zz in (0.82, 0.92):
            metal.append(sphere("Niete", (s * (BOX_H[0] + 0.017), BOX_C.y + 0.01 + 0.045 * (1 if zz > 0.9 else -1), zz), 0.009, segs=(6, 4)))
        c = V((s * NOZZLE_X, NOZZLE_Y, (NOZZLE_TOP + NOZZLE_BOT) / 2))
        metal.append(drum("Duese", c, (0, 0, 1), 0.058, (NOZZLE_TOP - NOZZLE_BOT) / 2, bevel=0.01, n=24, R2=0.052))
        metal.append(torus("Duesenrand", V((c.x, c.y, NOZZLE_BOT + 0.008)), (0, 0, 1), 0.056, 0.012, n=24, m=8))
        glow.append(drum("Duesenglut", V((c.x, c.y, NOZZLE_BOT - 0.001)), (0, 0, 1), 0.044, 0.004, bevel=0.0, n=20))
    return red, metal, dark, glow

def rotor():
    """Rotor in der Ringebene: graue Nabe und genau drei kräftige gelbe Blätter im Abstand von 120 Grad, mit Abstand zur
    Innenkante des Rings (BLADE_R < RING_R - RING_T)"""
    hub = [drum("Nabe", ROTOR_C + V((0, 0.006, 0)), (0, 1, 0), 0.04, 0.019, bevel=0.01, n=20),
           sphere("Nabenkappe", tuple(ROTOR_C + V((0, 0.024, 0))), 0.027, squash=(1, 0.6, 1), segs=(12, 6))]
    blades = []
    for k in range(3):
        a = math.radians(90 + 120 * k)
        r = V((math.cos(a), 0, math.sin(a))); t = V((0, 1, 0)).cross(r)
        pitch = math.radians(16)
        nrm = (V((0, 1, 0)) * math.cos(pitch) + t * math.sin(pitch)).normalized(); tt = nrm.cross(r)
        c = ROTOR_C + r * (BLADE_R - 0.06) + V((0, 0.004, 0))
        blades.append(ellip("Blatt", c, (0.06, 0.052, 0.013), (r, tt, nrm), segs=(20, 10)))
        blades.append(sweep("Blattfuss", [ROTOR_C + r * 0.022, ROTOR_C + r * 0.046], [0.014, 0.015], segs=8))
    return hub, blades

# ---------------------------------------------------------------- Arme, Stiefel, Schwanz

SLEEVE_T = 0.06                                 # Lederärmel endet so weit den Unterarm hinab

def sleeve(s):
    """brauner Lederärmel von der Schulter bis über den Ellbogen, dicker Aufschlag; darunter der orange Unterarm (Fell)"""
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    d = (wr - el).normalized(); e_ = el + (wr - el) * SLEEVE_T
    o = blob("Aermel", [("e", sh + V((0.01 * s, 0, -0.01)), (0.102, 0.106, 0.098)), ("c", sh, el, 0.096), ("c", el, e_, 0.09)], voxel=0.01, smooth=9)
    cuff = drum("Aufschlag", e_ + d * 0.006, d, 0.104, 0.03, bevel=0.014, n=24)
    fur = blob("Unterarm", [("c", e_ - d * 0.02, wr - d * 0.02, 0.074)], voxel=0.009, smooth=4)
    glove = drum("Stulpe", wr - d * 0.035, d, 0.086, 0.026, bevel=0.012, n=24, R2=0.098)
    return arm_weights(o, s), cuff, fur, glove

BUCKLE_AZ = 25.0                                # Schnalle: außen an der Stulpe, ein Stück nach vorn gedreht
CUFF_C, CUFF_H, CUFF_R = (0.02, 0.305), 0.042, (0.145, 0.152)      # Stulpe: Mitte (y, z), halbe Höhe, Halbmesser unten/oben

def boot(s):
    """breiter brauner Stiefel mit runder Kappe vorn (creme bemalt), dicker Sohle mit Absatz und Stulpe oben; die graue
    Schnalle sitzt außen flach auf der Stulpe (wie in der Vorlage), ein Riemen um den Schaft entfällt"""
    x = J["ankle"][0]
    up_ = blob("Stiefel", [("e", (x, -0.115, 0.12), (0.128, 0.17, 0.092)), ("e", (x, -0.2, 0.1), (0.118, 0.1, 0.075)),
                          ("e", (x, 0.04, 0.15), (0.115, 0.105, 0.11)), ("c", (x, 0.02, 0.14), (x, 0.02, 0.3), 0.13)], voxel=0.011, smooth=5, ground=True)
    sole = blob("Sohle", [("e", (x, -0.115, 0.032), (0.134, 0.182, 0.036)), ("e", (x, -0.2, 0.032), (0.124, 0.1, 0.036)),
                          ("e", (x, 0.04, 0.032), (0.118, 0.108, 0.036))], voxel=0.009, smooth=3, ground=True)
    cuff = drum("Stulpe", (x, CUFF_C[0], CUFF_C[1]), (0, 0, 1), CUFF_R[0], CUFF_H, bevel=0.02, R2=CUFF_R[1])
    # Schnalle: runde Platte mit erhabenem Feld, liegt mit der ganzen Rückseite in der Stulpe (4 mm tief, auch an den Rändern)
    az = math.radians(BUCKLE_AZ); d = V((math.cos(az), -math.sin(az), 0.0)); t = V((math.sin(az), math.cos(az), 0.0))
    slope = math.atan2(CUFF_R[1] - CUFF_R[0], 2 * CUFF_H)                  # die Stulpe wird nach oben weiter
    w = (d * math.cos(slope) - V((0, 0, 1)) * math.sin(slope)).normalized(); v = t.cross(w).normalized()
    c = V((x, CUFF_C[0], CUFF_C[1])) + d * (0.5 * (CUFF_R[0] + CUFF_R[1]) + 0.002)
    bk = oriented_box("Stiefelschnalle", c, (t, v, w), (0.03, 0.022, 0.006), 0.005, segs=2)
    bk2 = oriented_box("Schnallenfeld", c + w * 0.006, (t, v, w), (0.017, 0.011, 0.003), 0.0025, segs=2)
    out = [up_, sole, cuff, bk, bk2]
    M = Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(8), 4, 'Z') @ Matrix.Translation((-x, 0, 0))
    for o in out:
        o.data.transform(M); o.data.update()
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out

TAIL_A, TAIL_B = V((0.0, 0.2, 0.585)), V((0.0, 0.268, 0.505))

def tail():
    """kurzer Stummelschwanz mittig unter dem Rucksack, fest am Becken (orange, Spitze creme)"""
    return blob("Schwanz", [("c", TAIL_A, TAIL_B, 0.074), ("e", TAIL_B + V((0, 0.01, -0.01)), (0.07, 0.07, 0.068))], voxel=0.009, smooth=4)

# ---------------------------------------------------------------- Dreiecks-Budget

TRI_BUDGET = 15900
TRI_WEIGHT = {"Kopf": 2.4, "Koerper": 2.0, "Aermel": 2.0, "Tuch": 1.7, "Knoten": 1.7, "Kragen": 1.8, "Unterarm": 2.4,
              "Wangenfell": 1.4, "Stiefel": 1.3, "Ohr": 1.5, "Kappe": 1.3, "Handteil": 1.3, "Finger": 1.2, "Daumen": 1.2, "Ring": 1.6, "Blatt": 2.0,
              "Fassung": 2.4, "Becher": 2.0, "Glas": 1.8, "Schnalle": 2.0, "Gurtschnalle": 2.0, "Sohle": 1.4, "Tuchende": 1.3}
TRI_KEEP = ("Kasten", "Nase", "Maul", "Zunge", "Niete", "Steg", "Beschlag", "Nabe", "Blattfuss", "Duesenglut")

def budget(objs, total, floor=64):
    fixed, items = 0, []
    for o in objs:
        n = tri_count(o); key = o.name.rstrip(".0123456789-").replace("_Netz", "")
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

# ---------------------------------------------------------------- Haltung

def pose_base(arm, breathe=0.0, lean=0.0, twist=0.0, hop=0.0, sway=0.0, nod=0.0, look=0.0, tilt=0.0):
    reset_pose(arm)
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (1, 0, 0), 1 + lean); rot_world(arm, "Chest", (1, 0, 0), 1 + breathe + lean * 0.5)
    rot_world(arm, "Spine", (0, 0, 1), twist * 0.45); rot_world(arm, "Chest", (0, 0, 1), twist * 0.55)
    rot_world(arm, "Spine", (0, 1, 0), sway)
    rot_world(arm, "Neck", (0, 0, 1), look * 0.4 - twist * 0.45); rot_world(arm, "Head", (0, 0, 1), look * 0.6 - twist * 0.45)
    rot_world(arm, "Neck", (1, 0, 0), -1 + nod * 0.4); rot_world(arm, "Head", (1, 0, 0), -1 + nod * 0.6)
    rot_world(arm, "Head", (0, 1, 0), tilt)
    update()

def arm_down(arm, s, swing=0.0, out=0.0):
    """Faust hängt locker neben der Hüfte, ein wenig vom Körper weg (wie im Rückenblatt), Knöchel nach vorn"""
    sfx = ".L" if s > 0 else ".R"
    reach(arm, sfx, V(((0.44 + out) * s, -0.03 + 0.03 * swing, 0.7 + 0.5 * out)), (0.45 * s, 0.6, -0.1))
    turn_hand(arm, sfx, V((0.12 * s, -0.2 + 0.05 * swing, -1.0)), V((1.0 * s, -0.2, 0.05)))

def fist_on_hip(arm, s):
    """Faust in die Hüfte gestützt (Vorderansicht der Vorlage), Ellbogen nach außen hinten"""
    sfx = ".L" if s > 0 else ".R"
    reach(arm, sfx, V((0.45 * s, 0.03, 0.83)), (0.9 * s, 0.45, 0.1))
    turn_hand(arm, sfx, V((-0.14 * s, 0.1, -0.98)), V((0.92 * s, 0.3, 0.1)))

def set_rotor(arm, deg):
    pb = arm.pose.bones["Rotor"]
    pb.rotation_quaternion = Quaternion((0, 1, 0), math.radians(deg))

def set_tail(arm, deg):
    rot_world(arm, "Schwanz", (0, 0, 1), deg)

# ---------------------------------------------------------------- Ablauf

def flat_materials(g):
    tags = np.rint(part_tags(g)).astype(int)
    g.data.materials.clear()
    order = sorted(FLAT)
    for t in order:
        g.data.materials.append(look("F%d" % t, FLAT[t], rough=0.55 if t != T_METAL else 0.35, metal=0.6 if t == T_METAL else 0.0))
    for p in g.data.polygons:
        p.material_index = order.index(tags[p.vertices[0]]) if tags[p.vertices[0]] in FLAT else 0

def build(out):
    form = STUFE == "form"
    body = to_tris(body_shape(), 3600); head = to_tris(head_shape(), 3000)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(head, dg)
    ears = [ear(sg) for sg in (1, -1)]
    col = collar()                                                   # vor der Kappe: ihr Rand liegt hinten auf dem Kragen
    dg = bpy.context.evaluated_depsgraph_get()
    cap = cap_shape(bvh_h, [BVHTree.FromObject(o, dg) for o in ears], BVHTree.FromObject(col, dg))
    cap = to_tris(cap, 4200)
    bvh_c = BVHTree.FromObject(cap, bpy.context.evaluated_depsgraph_get())
    ext = [("Rotor", ROTOR_C, ROTOR_C + V((0, 0.12, 0)), "Chest"), ("Schwanz", TAIL_A, TAIL_B, "Hips")]
    arm = biped(J, ext)
    mark(body, T_JACKET, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(head, T_FUR, G_HEAD, "Head"), mark(cap, T_CAP, G_HEAD, "Head")]
    parts += [mark(o, T_FUR, G_HEAD, "Head") for o in ears]
    eye_m = eye_material()
    eyes, nose, mouth, tongue, tufts = face_parts(bvh_h, eye_m)
    parts += [mark(o, T_NOSE, G_HEAD, "Head") for o in nose] + [mark(o, T_MOUTH, G_HEAD, "Head") for o in mouth]
    parts += [mark(o, T_TONGUE, G_HEAD, "Head") for o in tongue] + [mark(o, T_CREAM, G_HEAD, "Head") for o in tufts]
    gm, gl, gs = goggles(bvh_c)
    parts += [mark(o, T_METAL, G_HEAD, "Head") for o in gm] + [mark(o, T_LENS, G_HEAD, "Head") for o in gl] + [mark(o, T_STRAP, G_HEAD, "Head") for o in gs]
    # Jacke, Kragen, Halstuch, Gurte: bewegen sich mit dem Rumpf
    follow = []
    hem, edges = jacket_parts(bvh_b)
    follow += [(o, T_HEM) for o in hem] + [(o, T_JACKET) for o in edges]
    follow.append((col, T_CREAM))
    follow += [(o, T_SCARF) for o in scarf()]
    sl, sm = straps(bvh_b)
    follow += [(o, T_STRAP) for o in sl] + [(o, T_METAL) for o in sm]
    for o, t in follow:
        mark(o, t, G_BODY); copy_weights(o, body); parts.append(o)
    soft_rim(cap, col); soft_rim(head, col)
    # Rucksack starr an der Brust, Rotor am eigenen Knochen, Schwanz am Becken
    red, pm, pd, pg = backpack()
    parts += [mark(o, T_RED, G_PACK, "Chest") for o in red] + [mark(o, T_METAL, G_PACK, "Chest") for o in pm]
    parts += [mark(o, T_DARK, G_PACK, "Chest") for o in pd] + [mark(o, T_GLOW, G_PACK, "Chest") for o in pg]
    hub, blades = rotor()
    parts += [mark(o, T_METAL, G_ROTOR, "Rotor") for o in hub] + [mark(o, T_YELLOW, G_ROTOR, "Rotor") for o in blades]
    parts.append(mark(to_tris(tail(), 520), T_FUR, G_BODY, "Schwanz"))
    for s, sfx in ((1, ".L"), (-1, ".R")):
        sv, cuff, fur, glove = sleeve(s)
        parts += [mark(to_tris(sv, 900), T_JACKET, G_BODY), mark(cuff, T_JACKET, G_BODY, "ForeArm" + sfx),
                  mark(to_tris(fur, 340), T_FUR, G_BODY, "ForeArm" + sfx), mark(glove, T_GLOVE, G_BODY, "ForeArm" + sfx)]
        b_up, b_sole, b_cuff, b_bk, b_bk2 = boot(s)
        parts += [mark(to_tris(b_up, 1000), T_BOOT, G_BODY, "Foot" + sfx), mark(to_tris(b_sole, 360), T_SOLE, G_BODY, "Foot" + sfx),
                  mark(b_cuff, T_BOOT, G_BODY, "Leg" + sfx), mark(b_bk, T_METAL, G_BODY, "Leg" + sfx), mark(b_bk2, T_METAL, G_BODY, "Leg" + sfx)]
    # Pfoten: Fäuste in braunen Handschuhen, die Finger schauen hell heraus
    for s, sfx in ((-1, ".R"), (1, ".L")):
        wr, el = side(J["wrist"], s), side(J["elbow"], s)
        Y = (wr - el).normalized()
        X = V((0, -1, 0)) if s > 0 else V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        grp = G_HANDL if s > 0 else G_HANDR
        palm, fingers, thumb = fist_parts(HAND_K)
        hs = [(to_tris(palm, 520), T_GLOVE), (thumb, T_FINGER)] + [(f, T_FINGER) for f in fingers]
        HAND_AT[s] = (wr + Y * 0.018, X, Y, Z)
        for h, t in hs:
            if s > 0:
                mirror_x(h)
            place(h, wr + Y * 0.018, X, Y, Z)
            parts.append(mark(h, t, grp, "Hand" + sfx))
    if os.environ.get("TEILE"):
        cnt = {}
        for o in parts:
            key = o.name.rstrip(".0123456789-")
            cnt[key] = cnt.get(key, 0) + tri_count(o)
        print("TEILE", sorted(cnt.items(), key=lambda kv: -kv[1]))
    budget(parts, TRI_BUDGET - sum(tri_count(o) for o in eyes))
    if os.environ.get("TEILE"):
        cnt = {}
        for o in parts:
            key = o.name.rstrip(".0123456789-")
            cnt[key] = cnt.get(key, 0) + tri_count(o)
        print("NACH BUDGET", sorted(cnt.items(), key=lambda kv: -kv[1]))
    g = join_parts(parts, "Fliegerhund")
    bpy.context.scene.render.fps = FPS
    for p in g.data.polygons:
        p.use_smooth = True
    if form:
        flat_materials(g)
    else:
        ao = vertex_ao(g, rays=16, dist=0.26)
        g.data.materials.clear()
        g.data.materials.append(image_material("Fliegerhund", int(os.environ.get("TEXTUR", "2048")), color=(0.47, 0.21, 0.13), rough=0.62))
        bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(34), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
        paint(g, ao)
        split_materials(g)
    g = join_parts([g] + [mark(o, T_EYE, G_HEAD, "Head") for o in eyes], "Fliegerhund")
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    animate(arm)
    reset_pose(arm)
    co = np.array([tuple(v.co) for v in g.data.vertices])
    print("MASSE x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f" % (co[:, 0].min(), co[:, 0].max(), co[:, 1].min(), co[:, 1].max(), co[:, 2].min(), co[:, 2].max()))
    print("DREIECKE", sum(len(p.vertices) - 2 for p in g.data.polygons), "AKTIONEN", [(a_.name, int(a_.frame_range[1])) for a_ in bpy.data.actions])
    if os.environ.get("BLEND"):
        bpy.ops.wm.save_as_mainfile(filepath=os.environ["BLEND"])
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='JPEG', export_jpeg_quality=90)

# ---------------------------------------------------------------- Bewegungen (keine Shoot-Bewegung: Angriffsart offen)

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    def idle(t):
        """stehen: sanftes Atmen, kleines Wiegen, der Schwanz wedelt kurz, der Rotor läuft langsam (240 Grad je Runde)"""
        pose_base(arm, breathe=1.3 * S(t), sway=0.8 * S(t, 0.2), nod=0.8 * S(t, 0.1))
        arm_down(arm, 1, swing=0.4 * S(t, 0.25), out=0.03); arm_down(arm, -1, swing=0.4 * S(t, 0.75), out=0.03)
        set_tail(arm, 9.0 * S(t * 2)); set_rotor(arm, -240.0 * t)
    def menu(t):
        """Menü wie die Vorderansicht: rechte Faust in die Hüfte, linke hängt locker, Kopf zur linken Seite und leicht
        schief, Rotor läuft"""
        pose_base(arm, breathe=1.0 * S(t), sway=0.5 * S(t, 0.2), look=9.0 + 1.5 * S(t, 0.3), tilt=-4.0, twist=-6.0, nod=-2.0)
        fist_on_hip(arm, -1); arm_down(arm, 1, swing=0.6, out=0.02)
        set_tail(arm, 7.0 * S(t * 2)); set_rotor(arm, -240.0 * t)
    def cheer(t):
        """Jubel: kurzes fröhliches Pfotenheben links mit Winken, kleiner Hüpfer, schnelles Wedeln, Rotor schneller"""
        h = 0.03 * abs(S(t)); w = S(t * 2)
        pose_base(arm, hop=h, lean=-3, look=-4, nod=-4 + 2.0 * w, tilt=4 * S(t))
        reach(arm, ".L", V((0.57, -0.12, 1.33 + h + 0.02 * w)), (1.0, 0.1, -0.6))
        turn_hand(arm, ".L", V((0.25 + 0.2 * w, -0.25, 1.0)), V((0.2, 1.0, 0.0)))
        fist_on_hip(arm, -1)
        set_tail(arm, 14.0 * S(t * 4)); set_rotor(arm, -480.0 * t)
    frames = lambda fn, n=48, step=2: [(f, (lambda f=f: fn(f / n))) for f in range(0, n + 1, step)]
    make_actions(arm, [("Idle", frames(idle)), ("Pose", frames(menu)), ("Victory", frames(cheer))])

# ---------------------------------------------------------------- Bemalung

FUR = ((0.74, 0.32, 0.06), (0.96, 0.53, 0.15), (1.0, 0.72, 0.38))
CREAM = ((0.82, 0.64, 0.45), (0.99, 0.89, 0.72), (1.0, 0.97, 0.88))
PINK = ((0.82, 0.42, 0.46), (0.98, 0.62, 0.65), (1.0, 0.8, 0.8))
CAP = ((0.24, 0.1, 0.05), (0.45, 0.2, 0.1), (0.64, 0.35, 0.2))
LEATHER = ((0.25, 0.1, 0.06), (0.47, 0.21, 0.13), (0.68, 0.38, 0.25))
HEMC = ((0.62, 0.3, 0.08), (0.86, 0.5, 0.2), (0.98, 0.7, 0.4))
PANTS = ((0.7, 0.55, 0.38), (0.9, 0.76, 0.56), (1.0, 0.9, 0.72))
GLOVE = ((0.2, 0.08, 0.05), (0.38, 0.16, 0.1), (0.57, 0.31, 0.21))
BOOT = ((0.22, 0.09, 0.05), (0.42, 0.18, 0.11), (0.62, 0.34, 0.22))
SOLE = ((0.12, 0.05, 0.03), (0.24, 0.11, 0.07), (0.4, 0.22, 0.15))
STRAP = ((0.17, 0.07, 0.04), (0.33, 0.15, 0.09), (0.52, 0.29, 0.19))
METAL = ((0.33, 0.32, 0.37), (0.6, 0.59, 0.65), (0.88, 0.88, 0.92))
LENS = ((0.02, 0.18, 0.55), (0.1, 0.48, 0.95), (0.6, 0.88, 1.0))
RED = ((0.5, 0.03, 0.06), (0.86, 0.12, 0.16), (1.0, 0.46, 0.44))
SCARF = ((0.55, 0.04, 0.06), (0.88, 0.14, 0.16), (1.0, 0.42, 0.4))
YELLOW = ((0.86, 0.55, 0.02), (1.0, 0.8, 0.1), (1.0, 0.95, 0.52))
GLOW = ((1.0, 0.62, 0.12), (1.0, 0.82, 0.3), (1.0, 0.95, 0.65))
DARK = ((0.08, 0.07, 0.08), (0.17, 0.14, 0.15), (0.3, 0.27, 0.28))
NOSE = ((0.02, 0.02, 0.025), (0.07, 0.06, 0.07), (0.34, 0.33, 0.38))
MOUTH = ((0.18, 0.03, 0.04), (0.34, 0.07, 0.09), (0.5, 0.14, 0.15))
TONGUE = ((0.78, 0.3, 0.38), (0.96, 0.48, 0.55), (1.0, 0.7, 0.74))

def paint(g, ao):
    """Comic-Bemalung im Raum: drei Töne je Farbe nach der Lichtrichtung, Verdeckung in den Fugen; dazu wenige gemalte
    Einzelheiten: creme Schnauze, Wangen und Stirnblesse, rosa Ohrinnenseiten (nur vorn), große Nähte der Kappe,
    cremefarbene Hemdbahn in der offenen Jacke, Zacken am Unterarm, creme Zehenkappen, Profil der Sohle, Lüfterrippen,
    Glanz auf Gläsern, Nase und Rucksack"""
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    AO = texel_values(T, ao)
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    grp = np.rint(texel_values(T, part_groups(g))).astype(int)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x)
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    occ = np.where((grp == G_HANDR) | (grp == G_HANDL), occ * 0.4, occ)
    occ = np.where((grp == G_HEAD) & (TG == T_CREAM), occ * 0.35, occ)          # Wangenbüschel ohne dunkle Fugen
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    tone = lambda c3, dark, k=0.45: mix(three(c3[0], c3[1], c3[2], lit), dark, k * occ)
    gloss = lambda: smoothstep(0.62, 0.9, N[..., 2] * 0.55 - N[..., 1] * 0.45 + 0.25) * smoothstep(0.4, 0.8, lit)
    fur = tone(FUR, (0.45, 0.16, 0.04), 0.45); cream = tone(CREAM, (0.6, 0.42, 0.3), 0.45)
    # ---- Fell: Kopf, Ohren, Unterarme, Schwanz
    fm = sel(T_FUR); head = (grp == G_HEAD)
    lay(fm, fur)
    rel = P - f3(HC)
    muzzle = smoothstep(0.035, 0.0, np.hypot(x / 1.0, (z - 1.38) / 1.25) - 0.135) * (y < -0.1)
    cheek = smoothstep(1.02, 0.94, np.hypot(x / 0.36, (z - 1.33) / 0.09)) * (y < 0.05)
    blaze_w = 0.03 + 0.07 * smoothstep(1.62, 1.46, z)
    blaze = smoothstep(blaze_w + 0.01, blaze_w - 0.01, ax) * (y < -0.1) * (z > 1.42)
    face_cream = np.clip(np.maximum(np.maximum(muzzle, cheek), blaze), 0, 1) * head
    lay(fm * face_cream, cream)
    # rosa Innenseite der Ohren: nur auf der vorderen Mulde, die Rückseite bleibt orange
    pink = np.zeros_like(fm)
    for s in (1, -1):
        base, A, U, Nn, L = EARS[s]
        d = P - f3(base)
        t = (d @ f3(A)) / L; u = (d @ f3(U)); nn = (d @ f3(Nn))
        wt = EAR_W * np.clip(1 - t, 0, 1) ** 0.6 * (1 + 0.22 * t)
        front_face = (N @ f3(Nn)) > 0.25
        inner = smoothstep(0.78, 0.66, np.abs(u) / np.maximum(wt, 1e-3)) * smoothstep(0.12, 0.2, t) * smoothstep(0.9, 0.82, t)
        pink = np.maximum(pink, inner * front_face * (np.sign(x) == s) * (z > 1.66))
    lay(fm * pink * head, mix(tone(PINK, (0.6, 0.3, 0.32), 0.35), PINK[2], 0.25 * smoothstep(0.6, 1.0, lit)))
    # Unterarm: unten zur Stulpe hin creme mit breiten Zacken
    for s in (1, -1):
        el, wr = f3(side(J["elbow"], s)), f3(side(J["wrist"], s))
        da = wr - el; L2 = float(da @ da); t = ((P - el) @ da) / L2
        rad = P - el - t[..., None] * da
        q = f3(V((0, 0, 1)).cross(V(tuple(da))).normalized()); r_ = np.cross(da / math.sqrt(L2), q)
        ang = np.arctan2(rad @ r_, rad @ q)
        zig = 0.13 * np.abs(((ang * 4.0 / np.pi) % 2.0) - 1.0)
        fore = (~head) & (np.sign(x) == s) & (np.linalg.norm(rad, axis=-1) < 0.13) & (t > -0.1) & (t < 1.2)
        lay(fm * fore * smoothstep(-0.01, 0.01, t - (0.52 + zig)), cream)
    tail_tip = (~head) & (z < 0.52) & (ax < 0.1)
    lay(fm * tail_tip * smoothstep(0.5, 0.47, z), cream)
    lay(sel(T_CREAM), cream)
    # ---- Kappe: Leder mit wenigen großen Nähten, oben weicher Glanz
    cap = tone(CAP, (0.12, 0.05, 0.03), 0.5)
    d = rel / np.maximum(np.linalg.norm(rel, axis=-1, keepdims=True), 1e-6)
    az = np.degrees(np.arctan2(d[..., 0], -d[..., 1])); el = np.degrees(np.arcsin(np.clip(d[..., 2], -1, 1)))
    seam = np.zeros_like(az)
    for a0 in (0.0, 62.0, -62.0, 180.0):
        da = np.abs(((az - a0 + 180) % 360) - 180)
        seam = np.maximum(seam, smoothstep(1.6, 0.6, da) * (el > 8))
    seam = np.maximum(seam, smoothstep(1.3, 0.4, np.abs(el - 8)) * (np.abs(az) > 62))
    cap = mix(cap, CAP[0], 0.7 * seam)
    cap = mix(cap, CAP[2], 0.3 * gloss())
    lay(sel(T_CAP), cap)
    # ---- Jacke: Leder, vorn die cremefarbene Hemdbahn, breite weiche Falten; Saum hell; Hose beige
    jk = sel(T_JACKET); body = jk * (grp == G_BODY)
    leather = tone(LEATHER, (0.12, 0.05, 0.03), 0.5)
    leather = mix(leather, LEATHER[0], 0.25 * smoothstep(0.52, 0.76, fbm3(P * f3((1.0, 1.0, 2.2)), 4.5, 11, 3)))
    leather = mix(leather, LEATHER[2], 0.25 * gloss())
    lay(jk, leather)
    shirt_w = 0.06 + 0.05 * (z - HEM_Z) / (1.16 - HEM_Z)
    shirt = smoothstep(0.004, -0.004, ax - shirt_w) * (y < 0) * (z > HEM_Z) * (z < 1.2) * (ax < 0.2)
    lay(body * shirt * (np.hypot(x, y - 0.03) < 0.32), mix(cream, CREAM[2], np.full(x.shape, 0.1, np.float32)))
    pants = tone(PANTS, (0.5, 0.36, 0.24), 0.5)
    pants = mix(pants, PANTS[0], 0.3 * smoothstep(0.52, 0.76, fbm3(P * f3((1.0, 1.0, 2.6)), 5.0, 17, 3)))
    lay(body * (z < HEM_Z).astype(np.float32), pants)
    lay(sel(T_HEM), tone(HEMC, (0.5, 0.22, 0.06), 0.45))
    # ---- Handschuhe, Stiefel, Sohle, Gurte
    glove = mix(tone(GLOVE, (0.1, 0.04, 0.02), 0.4), GLOVE[2], 0.25 * gloss())
    lay(sel(T_GLOVE), glove)
    fg = sel(T_FINGER); lay(fg, glove)
    bare = np.zeros_like(x)
    for s, (o, X_, Y_, Z_) in HAND_AT.items():
        rel_h = P - f3(o); hz = (rel_h @ f3(Z_)) / HAND_K; hy = (rel_h @ f3(Y_)) / HAND_K
        near = np.linalg.norm(rel_h, axis=-1) < 0.3
        bare = np.maximum(bare, near * np.maximum(smoothstep(-0.012, -0.02, hz), smoothstep(0.075, 0.085, hy) * smoothstep(-0.03, -0.04, hz)))
    lay(fg * bare, cream)
    bt = tone(BOOT, (0.1, 0.04, 0.02), 0.45)
    bt = mix(bt, BOOT[2], 0.3 * gloss())
    toe = np.zeros_like(x)
    for s in (1, -1):
        xr = (x - s * J["ankle"][0]) * s
        yr = y * math.cos(math.radians(8)) + xr * math.sin(math.radians(8))
        q = np.sqrt((xr / 0.21) ** 2 + ((yr + 0.33) / 0.205) ** 2 + ((z - 0.03) / 0.175) ** 2)
        toe = np.maximum(toe, (np.sign(x) == s) * smoothstep(1.0, 0.94, q))
    bm_ = sel(T_BOOT)
    lay(bm_, bt)
    lay(bm_ * toe, mix(cream, CREAM[0], np.full(x.shape, 0.12, np.float32)))
    so = tone(SOLE, (0.06, 0.03, 0.02), 0.4)
    so = mix(so, SOLE[0], 0.6 * smoothstep(0.35, 0.5, 0.5 + 0.5 * np.sin(np.arctan2(y, x) * 0.0 + (x + y) * 70.0)) * (z < 0.035) * (np.abs(N[..., 2]) < 0.6))
    lay(sel(T_SOLE), so)
    lay(sel(T_STRAP), mix(tone(STRAP, (0.08, 0.03, 0.02), 0.45), STRAP[2], 0.2 * gloss()))
    # ---- Metall, Gläser, Rucksack, Tuch, Rotor, Düsen, Lüfterkammer
    lay(sel(T_METAL), mix(tone(METAL, (0.2, 0.2, 0.24), 0.4), METAL[2], 0.3 * gloss()))
    ln = tone(LENS, (0.0, 0.1, 0.35), 0.4)
    ln = mix(ln, (1.0, 1.0, 1.0), 0.85 * smoothstep(0.82, 0.95, N[..., 2] * 0.5 - N[..., 1] * 0.6 + 0.2))
    lay(sel(T_LENS), ln)
    rd = mix(tone(RED, (0.3, 0.0, 0.03), 0.5), RED[2], 0.4 * gloss())
    lay(sel(T_RED), rd)
    lay(sel(T_SCARF), tone(SCARF, (0.32, 0.0, 0.03), 0.5))
    lay(sel(T_YELLOW), mix(tone(YELLOW, (0.6, 0.32, 0.0), 0.35), YELLOW[2], 0.3 * gloss()))
    gw = sel(T_GLOW); gc = three(GLOW[0], GLOW[1], GLOW[2], 0.6 + 0.4 * lit)
    lay(gw, gc); em += gc * (0.35 * gw)[..., None]
    dk = tone(DARK, (0.03, 0.03, 0.03), 0.4)
    ang = np.arctan2(z - RING_C.z, x)
    rib = smoothstep(0.3, 0.6, 0.5 + 0.5 * np.cos(ang * 12.0)) * smoothstep(0.03, 0.05, np.hypot(x, z - RING_C.z))
    lay(sel(T_DARK), mix(dk, DARK[2], 0.45 * rib))
    nz = mix(tone(NOSE, (0.0, 0.0, 0.0), 0.3), NOSE[2], 0.8 * smoothstep(0.75, 0.92, N[..., 2] * 0.6 - N[..., 1] * 0.5))
    lay(sel(T_NOSE), nz)
    lay(sel(T_MOUTH), tone(MOUTH, (0.1, 0.01, 0.02), 0.4))
    tg = tone(TONGUE, (0.5, 0.15, 0.2), 0.35)
    tg = mix(tg, TONGUE[0], 0.5 * smoothstep(0.006, 0.0015, np.abs(x + 0.012)) * (z < 1.32))
    lay(sel(T_TONGUE), tg)
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

def split_materials(g):
    """nach der Bemalung: dasselbe Bild, aber Metall metallisch, Gläser, Nase und Rucksack glänzend, Leder seidenmatt"""
    base = g.data.materials[0]
    def variant(name, rough, metal=0.0):
        m = base.copy(); m.name = name
        pr = m.node_tree.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = rough; pr.inputs["Metallic"].default_value = metal
        g.data.materials.append(m)
        return len(g.data.materials) - 1
    i_metal, i_glass, i_red, i_leather = variant("Metall", 0.32, 0.65), variant("Glas", 0.12), variant("Lack", 0.3), variant("Leder", 0.48)
    tags = np.rint(part_tags(g)).astype(int)
    pick = {T_METAL: i_metal, T_LENS: i_glass, T_NOSE: i_glass, T_RED: i_red, T_YELLOW: i_red, T_JACKET: i_leather,
            T_CAP: i_leather, T_GLOVE: i_leather, T_FINGER: i_leather, T_BOOT: i_leather, T_STRAP: i_leather}
    for p in g.data.polygons:
        p.material_index = pick.get(tags[p.vertices[0]], 0)

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
