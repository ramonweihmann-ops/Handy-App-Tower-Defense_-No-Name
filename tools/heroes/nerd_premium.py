# Nerd (Wunsch 28.11.2026): bezahlter Held in der Detailtiefe des neuen Fünkchen, nachgebaut nach
# Vorlage_Raw/Nerd_Biker_Premium_v1 (nerd_variante_B_comicaugen.png: einfache dunkelviolette Augen wie bei den
# bisherigen Helden; LIESMICH_CLAUDE.md). Aufruf: blender -b -P tools/heroes/nerd_premium.py -- nerd <ziel.glb>
# Hoodie und Hose sind eine durchgehende Haut (nichts kann durch die Kleidung stoßen); Kopf mit Haaren, Brille und
# Gesicht ist starr; Rucksack, Kopfhörer, Taschen, Schuhe und Laptop sind eigene glatte Teile.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *

HC = Vector((0.0, 0.0, 1.63))                   # Kopfmitte
J = dict(hips=(0, 0, 0.68), spine=(0, 0, 0.82), chest=(0, 0, 1.0), neck=(0, 0.01, 1.28), head=(0, 0.01, 1.4), top=(0, 0.01, 1.95),
         clav=(0.07, 0, 1.24), shoulder=(0.275, 0, 1.225), elbow=(0.43, 0, 0.965), wrist=(0.57, 0, 0.735), palm=(0.63, 0, 0.63),
         hip=(0.15, 0, 0.66), knee=(0.215, -0.01, 0.43), ankle=(0.265, 0, 0.2), toe=(0.29, -0.3, 0.05))       # breiter Stand wie in der Vorlage
HAND_K = 1.22
HEAD_SCALE, HEAD_LIFT, HEAD_PIVOT = 0.9, 0.075, Vector((0.0, 0.01, 1.36))    # Kopf: Maßstab, Anheben, Drehpunkt am Halsansatz
INDEX_CURL = 0.4                                # rechter Zeigefinger: am Knöchel nach unten gebeugt, tippt auf die Bedienfläche
V = lambda p: Vector(p)
mir = lambda p: Vector((-p[0], p[1], p[2]))

T_SKIN, T_CLOTH, T_HAIR, T_SHOE, T_PACK, T_PHONE, T_GLASS, T_BROW, T_TEAL, T_STRAP, T_POCKET, T_LACE, T_TAB, T_MOUTH, T_CUSH = range(13 + 2)
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_LAPTOP, G_PHONE, G_PACK = range(7)

# ---------------------------------------------------------------- Körper im Hoodie, Hose

def body_shape():
    parts = [("e", (0, 0, 1.08), (0.29, 0.21, 0.2)), ("e", (0, -0.01, 0.89), (0.3, 0.23, 0.17)),         # Brust, Bauch
             ("e", (0, -0.005, 0.755), (0.31, 0.24, 0.06)),                                              # Saum des Hoodies
             ("e", (0, 0, 0.67), (0.27, 0.195, 0.115)),                                                  # Becken
             ("e", (0, 0.17, 1.25), (0.2, 0.105, 0.14))]                                                 # Kapuze im Nacken
    for k in range(1, 12):                                                                               # Kragenwulst der Kapuze, vorn offen, etwas tiefer: darüber bleibt ein kleiner Hals frei
        a = k * 2 * math.pi / 12                                                                         # kleiner Ausschnitt am Hals
        end = 0.82 if k in (1, 11) else 1.0
        parts.append(("e", (0.165 * math.sin(a), 0.025 - 0.15 * math.cos(a), 1.303 - 0.035 * math.cos(a) - 0.012 * (1 - end) * 5),
                      (0.078 * end, 0.078 * end, 0.07 * end)))
    for s in (1, -1):
        parts.append(("e", (0.19 * s, 0, 1.2), (0.1, 0.118, 0.09)))                                      # Schulterpartie; die Ärmel sind eigene Teile (sleeve_parts)
        hp, kn, an = [V((p[0] * s, p[1], p[2])) for p in (J["hip"], J["knee"], J["ankle"])]
        parts += [("c", hp + V((0, 0, -0.02)), kn, 0.14), ("c", kn, an + V((0, 0, 0.1)), 0.135),
                  ("e", an + V((0, 0, 0.11)), (0.158, 0.162, 0.08))]                                     # weite Hose, unten gerafft
    return blob("Koerper", parts, voxel=0.013, smooth=7)

def sleeve(s):
    """Ärmel als eine weiche, durchgehende Haut von der Schulter bis zum Bündchen: bauschig wie in der Vorlage, am
    Ellbogen ohne Kante, vor dem Handgelenk leicht gerafft, darunter ein weiches, rundes Bündchen. Am Ellbogen biegt
    sich der Stoff weich mit (die Gewichte gehen fließend vom Oberarm auf den Unterarm über)."""
    sfx = ".L" if s > 0 else ".R"
    sh, el, wr = [V((p[0] * s, p[1], p[2])) for p in (J["shoulder"], J["elbow"], J["wrist"])]
    u = (el - sh).normalized(); d = (wr - el).normalized()
    parts = [("e", sh, (0.108, 0.108, 0.108)), ("c", sh, el, 0.087), ("e", el + u * 0.005, (0.093, 0.093, 0.093)),
             ("c", el, wr - d * 0.11, 0.084), ("e", wr - d * 0.115, (0.091, 0.091, 0.091)),                         # Bausch vor dem Bündchen
             ("e", wr - d * 0.042, (0.079, 0.079, 0.052), V((0, 0, 1)).rotation_difference(d))]                    # Bündchen: weicher runder Wulst
    o = to_tris(blob("Aermel", parts, voxel=0.011, smooth=7), 1000)
    ax = (wr - sh).normalized()
    gu, gf = o.vertex_groups.new(name="UpperArm" + sfx), o.vertex_groups.new(name="ForeArm" + sfx)
    for v in o.data.vertices:
        t = min(max(((v.co - el).dot(ax) + 0.075) / 0.15, 0.0), 1.0); w = t * t * (3 - 2 * t)
        if w < 0.999:
            gu.add([v.index], 1 - w, 'REPLACE')
        if w > 0.001:
            gf.add([v.index], w, 'REPLACE')
    return o

def head_shape():
    parts = [("e", HC, (0.292, 0.282, 0.292)), ("e", HC + V((0, -0.026, -0.14)), (0.226, 0.232, 0.168)),  # Schädel; Kinnpartie schmaler: der Kopf läuft nach unten zu statt kugelrund zu sein
             ("e", HC + V((0, -0.285, -0.07)), (0.036, 0.04, 0.034)),                                    # Nase
             ("c", (0, 0.01, 1.13), (0, 0.01, 1.45), 0.086)]                                             # Hals (reicht tief in den Kragen, damit er nach dem Anheben des Kopfes nicht endet)
    return blob("Kopf", parts, voxel=0.011, smooth=6)

# Ohr: eigenes Teil, liegt wie in der Vorlage frei unter den Haaren. Maße im eigenen Bild des Ohrs:
# EAR_A zeigt nach hinten außen (das Ohr steht hinten vom Kopf ab), EAR_U nach oben, EAR_N aus der Ohrmuschel heraus.
EAR_P0 = HC + Vector((0.29, -0.022, -0.05))                                           # vorderer Ansatz, knapp im Kopf
EAR_A = Vector((0.62, 0.78, 0.0)).normalized(); EAR_U = Vector((0.0, 0.0, 1.0)); EAR_N = EAR_A.cross(EAR_U)
EAR_RA, EAR_RZ = 0.074, 0.088

def ear_height(rho, th, back=False):
    """Höhe der Ohrmuschel über ihrer Grundplatte: umlaufender Rand, Mulde zum Gehörgang, innerer Bogen, Knorpel vorn"""
    if back:
        return -0.006 - 0.012 * (1 - rho * rho)
    ca, sa = rho * math.cos(th), rho * math.sin(th)
    front = min(max((math.cos(th) + 0.86) / 0.5, 0.0), 1.0)                            # vorn am Ansatz kein Rand
    lobe = 1.0 - 0.45 * math.exp(-((th + math.pi / 2) / 0.6) ** 2)                     # am Ohrläppchen flacher
    h = 0.012 * (1 - rho ** 4)
    h += 0.03 * front * lobe * math.exp(-((rho - 0.83) / 0.115) ** 2)                  # Rand
    h -= 0.02 * math.exp(-((ca + 0.12) / 0.36) ** 2 - ((sa + 0.08) / 0.42) ** 2)       # Mulde
    h += 0.017 * math.exp(-((rho - 0.5) / 0.09) ** 2) * math.exp(-((th - 0.5) / 0.9) ** 2)  # innerer Bogen hinten oben
    h += 0.014 * math.exp(-((ca + 0.5) / 0.16) ** 2 - ((sa + 0.12) / 0.24) ** 2)       # kleiner Knorpel vor dem Gehörgang
    h -= 0.045 * min(max((-ca - 0.66) / 0.3, 0.0), 1.0) ** 1.5                         # vorn taucht das Ohr steil in den Kopf, das gibt eine saubere Ansatzlinie
    return h

def ear(s, nr=9, nt=26):
    C = EAR_P0 + EAR_A * EAR_RA
    def pt(rho, th, back=False):
        rz = EAR_RZ * (1.0 if math.sin(th) > 0 else 0.86)                              # oben größer als am Läppchen
        a = rho * EAR_RA * math.cos(th) + 0.01 * rho * max(math.sin(th), 0.0)          # oben leicht nach hinten geneigt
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

def hair_pt(az, el, r):
    """Punkt um den Kopf: az = Winkel um die Hochachse (0 vorn, +90 links der Figur, 180 hinten), el = Höhenwinkel, r = Abstand"""
    a_, e_ = math.radians(az), math.radians(el)
    return HC + V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_))) * r

def spline(c, t):
    """weiche Kurve durch alle Punkte (Catmull-Rom), t von 0 bis 1"""
    n = len(c) - 1; u = min(max(t, 0.0), 1.0) * n; i = min(int(u), n - 1); f = u - i
    p0, p1, p2, p3 = c[max(i - 1, 0)], c[i], c[i + 1], c[min(i + 2, n)]
    return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)

def leaf_lock(name, c, W, thick=0.46, tilt=6, n=17, segs=14, sq=2.4, root=0.55, peak=0.25, hold=0.4, tip=0.9):
    """Eine Locke wie in der Vorlage: ein dickes, weiches Blatt mit breiter, gewölbter Oberseite und klarer Kante,
    das zur Spitze weich zuläuft. c: Punkte von der Wurzel zur Spitze, die Kurve läuft durch alle.
    W halbe Breite, thick Dicke im Verhältnis dazu, tilt: um so viel Grad steht die untere Kante vom Kopf ab
    (wie Dachziegel: die obere Kante liegt unter der nächsten Locke, unter der unteren liegt Schatten)."""
    frame = []
    for t in np.linspace(0.0, 0.985, n):
        P = spline(c, t); tan = (spline(c, min(t + 0.02, 1.0)) - spline(c, max(t - 0.02, 0.0))).normalized()
        rad = (P - HC); rad = (rad - tan * rad.dot(tan)).normalized()
        frame.append((t, P, rad, tan.cross(rad)))
    side = 1.0 if frame[n // 2][3].z < 0 else -1.0                                    # die Kante, die nach unten zeigt, ist die freie
    ct, st = math.cos(math.radians(tilt)), math.sin(math.radians(tilt))
    pw = lambda v: math.copysign(abs(v) ** (2.0 / sq), v)
    bm = bmesh.new(); rings = []
    for t, P, rad, acr in frame:
        rise = root + (1 - root) * math.sin(math.pi / 2 * min(t / peak, 1.0))
        fall = math.cos(math.pi / 2 * max(t - hold, 0.0) / (1.0 - hold))
        w = W * rise * fall ** tip; th = min(thick * W * rise * fall ** 0.5, 0.85 * w)     # läuft in eine weiche Spitze aus, bleibt bis dahin füllig
        ring = []
        for k in range(segs):
            a_ = k * 2 * math.pi / segs; cx, cy = w * pw(math.cos(a_)), th * pw(math.sin(a_))
            ring.append(bm.verts.new(P + acr * (cx * ct - side * cy * st) + rad * (side * cx * st + cy * ct + 0.2 * th)))
        rings.append(ring)
    first = bm.verts.new(frame[0][1] - frame[0][2].cross(frame[0][3]) * (W * 0.2)); last = bm.verts.new(spline(c, 1.0) + frame[-1][2] * (0.06 * thick * W))
    for k in range(segs):
        bm.faces.new([first, rings[0][(k + 1) % segs], rings[0][k]]); bm.faces.new([last, rings[-1][k], rings[-1][(k + 1) % segs]])
    for r0, r1 in zip(rings, rings[1:]):
        for k in range(segs):
            bm.faces.new([r0[k], r0[(k + 1) % segs], r1[(k + 1) % segs], r1[k]])
    return finish(name, bm)

# Frisur, an der Vorlage ausgemessen (Bildpunkte in Winkel um den Kopf umgerechnet): Alle vorderen Locken entspringen
# einem Wirbel über der rechten Schläfe. Punkte (az, el, ab) von der Wurzel zur Spitze: Winkel um die Hochachse
# (0 vorn, +90 links der Figur), Höhenwinkel, Abstand über der Haarmasse; dann halbe Breite und Extras.
HAIR_LOCKS = [
    # vorn: drei Locken, die vom Wirbel aus wie ein Fächer auseinanderlaufen statt gleich übereinanderzuliegen
    (((-54, 54, -.03), (-34, 47, .006), (-10, 39, .01), (12, 37, .014), (30, 38, .03)), .08, dict(thick=.38, tilt=5, root=.3, peak=.42, hold=.55, tip=.95, n=18, segs=16)),    # Stirnlocke: kurz, hängt zwischen den Brauen am tiefsten
    (((-50, 57, -.03), (-20, 56, .014), (10, 50, .02), (38, 46, .028), (58, 40, .05)), .064, dict(thick=.4, tilt=6, hold=.5, tip=.95, n=18, segs=14)),                       # mittlere Locke: läuft flach weiter und senkt sich zur linken Schläfe
    (((-56, 61, -.03), (-28, 66, .02), (0, 64, .028), (28, 60, .036), (50, 62, .06), (64, 70, .11)), .076, dict(thick=.42, tilt=8, hold=.6, tip=.9, n=20, segs=16)),           # Schwung: steigt nach links an, Spitze biegt nach oben auf
    # oben: eine Welle läuft vom Wirbel nach hinten über den Scheitel, daneben ein kleiner Wirbel, der sich abhebt
    (((-70, 66, -.03), (-100, 78, .02), (-160, 82, .03), (150, 74, .028), (125, 60, .03)), .11, dict(hold=.55)),
    (((-30, 72, -.02), (10, 80, .02), (55, 80, .03), (90, 70, .04)), .085, dict(hold=.5)),
    (((24, 68, .0), (46, 70, .024), (66, 68, .0)), .07, dict(thick=.7, sq=2.0, hold=.5)),                                   # füllt die Mulde hinter der Schwungspitze
    (((-70, 64, -.03), (-95, 72, .01), (-120, 73, .03), (-140, 68, .07)), .058, dict(thick=.5, hold=.45, tip=.95)),
    # rechte Seite: liegt am Kopf an, die Strähnen laufen in verschiedene Richtungen
    (((-62, 60, -.03), (-82, 52, .008), (-104, 46, .014), (-124, 34, .02), (-136, 20, .03)), .11, {}),                      # oben, schwingt nach hinten
    (((-48, 50, -.05), (-52, 38, .006), (-60, 28, .01), (-70, 20, .016), (-78, 14, .03)), .07, dict(tilt=3, tip=.95)),      # Strähne an der Schläfe, vor dem Ohr
    (((-64, 46, -.04), (-76, 36, .006), (-88, 27, .01), (-97, 17, .016)), .085, dict(tilt=3)),                              # über dem Ohr
    (((-106, 42, -.03), (-120, 28, .006), (-126, 12, .01), (-136, -6, .014), (-131, -22, .024)), .1, dict(tilt=3)),         # hinter dem Ohr
    # linke Seite
    (((78, 60, -.03), (92, 52, .008), (112, 46, .014), (130, 34, .02), (140, 20, .03)), .11, {}),
    (((60, 50, -.04), (66, 40, .006), (72, 30, .01), (77, 21, .016), (82, 14, .03)), .06, dict(tilt=3, tip=.95)),           # Strähne unter der Schwungspitze
    (((70, 44, -.04), (80, 35, .006), (90, 27, .01), (98, 17, .016)), .085, dict(tilt=3)),
    (((106, 42, -.03), (120, 28, .006), (126, 12, .01), (136, -6, .014), (131, -22, .024)), .1, dict(tilt=3)),
    # Scheitel und Hinterkopf (in der Vorlage nicht zu sehen): breite Bahnen, die dicht an dicht vom Wirbel aus schräg nach
    # links unten schwingen und sich überlappen, damit von hinten und von oben nirgends eine Lücke bleibt
    (((-150, 84, -.02), (150, 80, .012), (118, 64, .016), (102, 50, .022)), .085, dict(thick=.6, sq=2.0)),
    (((-172, 76, -.02), (160, 60, .0), (136, 43, .008), (122, 30, .02)), .085, dict(thick=.6, sq=2.0)),
    (((-150, 74, -.02), (176, 56, .012), (150, 37, .018), (134, 20, .022), (128, 4, .024)), .085, dict(thick=.6, sq=2.0)),
    (((-140, 68, -.02), (-176, 50, .0), (160, 30, .006), (146, 11, .012), (140, -9, .02)), .085, dict(thick=.6, sq=2.0)),
    (((-132, 60, -.02), (-163, 42, .012), (173, 23, .018), (158, 4, .022), (152, -17, .024)), .085, dict(thick=.6, sq=2.0)),
    (((-124, 50, -.02), (-150, 33, .0), (-173, 15, .006), (171, -5, .012), (165, -24, .02)), .085, dict(thick=.6, sq=2.0)),
    (((-120, 38, -.02), (-143, 23, .012), (-162, 6, .018), (-176, -12, .022), (178, -28, .024)), .08, dict(thick=.6, sq=2.0)),
    (((-118, 27, -.02), (-136, 13, .0), (-151, -5, .008), (-161, -24, .02)), .08, dict(thick=.6, sq=2.0)),
    (((-112, 12, -.02), (-128, 2, .0), (-141, -12, .008), (-148, -26, .018)), .075, dict(thick=.6, sq=2.0))]

def keep_largest(g):
    """nur die größte zusammenhängende Hülle behalten: beim Verschmelzen entstehen innen eingeschlossene Hohlräume,
    deren Wände sonst nach dem Ausdünnen als dunkle Flecken durch die Oberfläche stoßen"""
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
    print("HAARE Hüllen", len(groups), "behalten", len(groups[0]))
    return g

def hair_shape():
    """Frisur neu nach der Vorlage: eine volle Haarmasse, darauf lockere, dicke Locken als weiche Blätter. Vorn zwei
    große Wellen, die vom Wirbel über der rechten Schläfe nach links schwingen; an den Seiten und hinten liegen die
    Locken wie Federn übereinander und zeigen nach hinten unten."""
    cap = blob("Haarkappe", [("e", HC + V((0, 0.09, 0.15)), (0.335, 0.31, 0.285)), ("e", HC + V((0, 0.17, 0.0)), (0.265, 0.2, 0.19))], voxel=0.014, smooth=4)    # Nacken: beginnt erst hinter dem Ohr
    bvh = BVHTree.FromObject(cap, bpy.context.evaluated_depsgraph_get())
    def pt(az, el, off):                                                              # Punkt auf der Haarmasse (mindestens auf der Kopfhaut) plus Abstand
        a_, e_ = math.radians(az), math.radians(el); d = V((math.sin(a_) * math.cos(e_), -math.cos(a_) * math.cos(e_), math.sin(e_)))
        hit = bvh.ray_cast(HC + d * 1.5, -d, 1.5)[0]
        return HC + d * (max((hit - HC).length if hit else 0.0, 0.295) + off)
    locks = [leaf_lock("Locke%d" % i, [pt(*q) for q in ctrl], W, **kw) for i, (ctrl, W, kw) in enumerate(HAIR_LOCKS)]
    g = join_parts([cap] + locks, "Haare")                                           # alles zu einer geschlossenen Haarmasse verschmelzen:
    finish_skin(g, 0.0105, 1.0, smooth_it=3)                                          # die Locken bleiben als weiche Schwünge, dazwischen gibt es keine Lücken und keine harten Kanten
    return [keep_largest(g)]

def shoe(s):
    x = J["ankle"][0]
    parts = [("e", (x, -0.11, 0.125), (0.152, 0.26, 0.122)), ("e", (x, -0.275, 0.112), (0.146, 0.15, 0.108)),       # Schuh, Kappe
             ("e", (x, 0.08, 0.145), (0.14, 0.125, 0.14)), ("e", (x, 0.0, 0.265), (0.132, 0.14, 0.08)),            # Ferse, Schaft
             ("e", (x, -0.105, 0.04), (0.166, 0.295, 0.052))]                                                     # kräftige Sohle
    g = blob("Schuh", parts, voxel=0.011, smooth=5, ground=True)
    bvh = BVHTree.FromObject(g, bpy.context.evaluated_depsgraph_get())
    laces = []
    for i, yy in enumerate((-0.305, -0.245, -0.185)):                                # drei breite Schnürbänder quer über den Spann
        pts, nrm = [], []
        for dx in np.linspace(-0.105, 0.105, 9):
            hit, n, _, _ = bvh.ray_cast(V((x + dx, yy, 1.0)), V((0, 0, -1)), 2.0)
            pts.append(hit + n * 0.006); nrm.append(n)
        laces.append(ribbon("Band%d" % i, pts, nrm, 0.022, 0.011))
    out = [g] + laces
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out[0], out[1:]

# ---------------------------------------------------------------- Zubehör

def glasses(bvh):
    """schlanker Rahmen mit weich gerundeten Ecken, ohne Gläser; Steg und Bügel bis zu den Ohren"""
    parts = []
    for s in (1, -1):
        pts = []
        for k in range(28):
            a = k * 2 * math.pi / 28
            u = 0.1 * abs(math.cos(a)) ** 0.62 * (1 if math.cos(a) >= 0 else -1); w = 0.082 * abs(math.sin(a)) ** 0.62 * (1 if math.sin(a) >= 0 else -1)
            x = (0.128 + u) * s; z = HC.z - 0.015 + w
            hit = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)[0]
            pts.append(V((x, min(hit.y if hit is not None else -0.2, -0.2) - 0.034, z)))
        ys = sum(q.y for q in pts) / len(pts)
        pts = [V((q.x, 0.6 * ys + 0.4 * q.y, q.z)) for q in pts]                                         # fast ebener Rahmen
        parts.append(loop_frame("Rahmen%d" % s, pts, (0, -1, 0), 0.0125, 0.011))
        a = V((0.23 * s, ys + 0.004, HC.z + 0.02)); b = V((0.305 * s, 0.0, HC.z + 0.03))
        parts.append(sweep("Buegel%d" % s, [a, a.lerp(b, 0.5) + V((0.012 * s, 0, 0)), b], [0.009, 0.009, 0.008], segs=6))
    parts.append(sweep("Steg", [V((-0.03, ys - 0.004, HC.z + 0.012)), V((0, ys - 0.012, HC.z + 0.02)), V((0.03, ys - 0.004, HC.z + 0.012))], [0.0095] * 3, segs=6))
    return parts

def face_parts(bvh, eye_m):
    """Augen (Variante B: schmale dunkelviolette Ovale mit Glanzpunkt), kräftige Brauen, Lächeln"""
    eyes, brows, mouth = [], [], []
    def on(x, z, lift):
        hit, n, _, _ = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)
        return hit + n * lift
    for s in (1, -1):
        cx, cz, a, b = 0.128 * s, HC.z - 0.02, 0.038, 0.066
        bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); uv = {}
        c = bm.verts.new(on(cx, cz, 0.006)); uv[c] = (0.5, 0.5); rings = []; n = 20
        for t in (0.4, 0.75, 1.0):
            ring = []
            for k in range(n):
                ph = k * 2 * math.pi / n
                v = bm.verts.new(on(cx + a * t * math.cos(ph), cz + b * t * math.sin(ph), 0.006 - 0.003 * t))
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
        pts = [on((0.045 + 0.155 * t) * s, HC.z + 0.105 + 0.05 * math.sin(t * 2.2) - 0.022 * (1 - t), 0.012) for t in np.linspace(0, 1, 6)]
        brows.append(sweep("Braue%d" % s, pts, [0.01, 0.0145, 0.0155, 0.014, 0.0115, 0.0075], segs=8, flat=0.5))      # schmal und zurückhaltend, aber sichtbar
    pts = [on(x, HC.z - 0.165 - 0.018 * math.cos(x / 0.075 * math.pi / 2) + 0.01 * (x > 0) * (x / 0.075), 0.003) for x in np.linspace(-0.07, 0.085, 8)]
    mouth.append(sweep("Mund", pts, [0.004, 0.007, 0.008, 0.008, 0.008, 0.008, 0.007, 0.004], segs=6))
    return eyes, brows, mouth

def eye_material_b():
    """Auge wie bei den bisherigen Helden: dunkelviolettes Oval, oben eine Spur heller, kleiner Glanzpunkt"""
    n = 64
    ax = np.linspace(-1, 1, n, dtype=np.float32); x, y = np.meshgrid(ax, ax)
    col = np.zeros((n, n, 3), np.float32) + f3((0.157, 0.125, 0.267))
    col = mix(col, (0.3, 0.25, 0.5), 0.5 * smoothstep(-0.2, 1.0, y))
    col = mix(col, (0.07, 0.05, 0.14), 0.6 * smoothstep(0.2, -1.0, y))
    col = mix(col, (1.0, 1.0, 1.0), smoothstep(0.34, 0.2, np.hypot((x + 0.25) / 1.5, y - 0.45)))
    arr = np.ones((n, n, 4), np.float32); arr[..., :3] = col
    m = bpy.data.materials.new("Auge"); m.use_nodes = True
    nt = m.node_tree; pr = nt.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = 0.2
    tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = new_image("Auge_Farbe", arr)
    nt.links.new(tex.outputs["Color"], pr.inputs["Base Color"])
    return m

def headphones(bvh):
    """Kopfhörer um den Hals: zwei runde Muscheln stehen vorn seitlich heraus, der Bügel läuft sichtbar um den Nacken"""
    shells, cush, teal = [], [], []
    for s in (1, -1):
        c = V((0.245 * s, -0.15, 1.3)); ax = V((0.8 * s, -0.56, 0.2)).normalized()
        e1 = ax.cross(V((0, 0, 1))).normalized(); e2 = ax.cross(e1)
        o = sphere("Muschel%d" % s, (0, 0, 0), 1.0, segs=(18, 10))
        for v in o.data.vertices:
            q = v.co.copy()
            v.co = c + e1 * (q.x * 0.118) + e2 * (q.y * 0.118) + ax * (q.z * 0.055 * (1.0 if q.z > 0 else 0.6))
        shells.append(o)
        cush.append(torus("Polster%d" % s, c - ax * 0.03, ax, 0.084, 0.036, n=18, m=8))
        teal.append(torus("Leuchtring%d" % s, c + ax * 0.034, ax, 0.07, 0.014, n=18, m=6))
    # Bügel: liegt rundum auf Schultern und Kapuze auf (von oben auf die Kleidung gelotet), nichts geht durch die Schulter
    angs = np.linspace(-2.02, 2.02, 21); zs = []
    ring = lambda a_: (0.285 * math.sin(a_), 0.0 + 0.265 * math.cos(a_))
    for a_ in angs:
        x_, y_ = ring(a_); top = 1.2
        for dx, dy in ((0, 0), (0.03, 0), (-0.03, 0), (0, 0.03), (0, -0.03)):            # höchste Stelle unter der Bandbreite
            hit = bvh.ray_cast(V((x_ + dx, y_ + dy, 2.2)), V((0, 0, -1)), 2.0)[0]
            if hit is not None:
                top = max(top, hit.z)
        zs.append(top)
    zs = np.array(zs)
    for _ in range(2):                                                                   # ruhiger Verlauf, aber nie unter die Kleidung
        zs = np.maximum(zs, np.convolve(np.pad(zs, 1, mode='edge'), [0.25, 0.5, 0.25], mode='valid'))
    pts = [V((ring(a_)[0], ring(a_)[1], z_ + 0.03)) for a_, z_ in zip(angs, zs)]
    shells.append(sweep("Buegel", pts, [0.04] * len(pts), segs=8, flat=0.55, flat_axis=(0, 0, 1)))
    return shells, cush, teal

def backpack(bvh):
    """kompakter Rucksack mit Vortasche, Seitentaschen, Griff und zwei breiten anliegenden Gurten"""
    main = [rounded_box("Rucksack", (0, 0.37, 1.0), (0.245, 0.15, 0.3), 0.1), rounded_box("Vortasche", (0, 0.515, 0.89), (0.17, 0.045, 0.15), 0.04),
            rounded_box("Seitentasche", (-0.265, 0.38, 0.89), (0.045, 0.095, 0.125), 0.035), rounded_box("SeitentascheL", (0.265, 0.38, 0.89), (0.045, 0.095, 0.125), 0.035),
            torus("Griff", (0, 0.35, 1.305), (0, 1, 0), 0.055, 0.018, n=12, m=6, squash=0.7)]
    teal = [rounded_box("Clip", (-0.318, 0.38, 0.93), (0.014, 0.034, 0.055), 0.011), rounded_box("ClipL", (0.318, 0.38, 0.93), (0.014, 0.034, 0.055), 0.011)]
    straps = []
    for s in (1, -1):
        mid = V((0.15 * s, 0.03, 1.1)); pts, nrm = [], []
        for ang in np.linspace(math.radians(158), math.radians(-48), 18):                # über die Schulter: hinten -> oben -> vorn
            d = V((0.12 * s * max(0.0, -math.cos(ang)), -math.cos(ang), math.sin(ang))).normalized()   # vorn leicht nach außen zur Achsel
            hit = bvh.ray_cast(mid + d * 0.9, -d, 2.0)[0]
            pts.append(hit + d * 0.008); nrm.append(d)
        straps.append(ribbon("Gurt%d" % s, pts, nrm, 0.04, 0.014))
    return main, teal, straps

def cargo(s, bvh):
    """aufgesetzte Tasche mit Klappe außen vorn auf dem Oberschenkel: sitzt auf der Hose, folgt der Richtung des Beins"""
    hp, kn = V(J["hip"]), V(J["knee"])
    ax = (kn - hp).normalized(); a = hp.lerp(kn, 0.56)
    out_d = V((1, -0.3, 0)); out_d = (out_d - ax * out_d.dot(ax)).normalized()
    hit = bvh.ray_cast(a, out_d, 1.0)[0]                                             # von der Beinachse nach außen: Hosenoberfläche
    Z = -ax; Y = Z.cross(out_d).normalized()
    rot = Matrix((out_d, Y, Z)).transposed().to_euler()
    c = hit + out_d * 0.02
    out = [rounded_box("Tasche", c, (0.042, 0.098, 0.1), 0.028, rot), rounded_box("Klappe", c + out_d * 0.012 + Z * 0.07, (0.042, 0.106, 0.042), 0.022, rot),
           sphere("Knopf", tuple(c + out_d * 0.056 + Z * 0.05), 0.016, segs=(10, 6))]
    return [mirror_x(o) for o in out] if s < 0 else out

LAP_W, LAP_D = 0.2, 0.14
LAP_OPEN = {}                                   # Lage des aufgeklappten Deckels (für den Schusspunkt am Energiezeichen)

def laptop():
    """Laptop im eigenen Maß: Basis liegt auf z = 0, Scharnier hinten bei y = -Tiefe, der Deckel steht aufgeklappt.
    Eigene kleine Textur: außen das türkise Energiezeichen, innen der Bildschirm, auf der Basis Tasten und Bedienfläche."""
    W, D, Tk = LAP_W, LAP_D, LAP_TK
    base = tag(rounded_box("Basis", (0, 0, Tk), (W, D, Tk), 0.008), 0)
    lid = tag(rounded_box("Deckel", (0, 0, 0), (W, D, Tk * 0.85), 0.008), 1)
    open_m = Matrix.Translation((0, -D, 2 * Tk)) @ Matrix.Rotation(math.radians(108), 4, 'X') @ Matrix.Translation((0, D, 0))
    lid.data.transform(open_m); LAP_OPEN["m"] = open_m
    hinge = tag(sweep("Scharnier", [V((-W * 0.7, -D, 2 * Tk)), V((0, -D, 2 * Tk)), V((W * 0.7, -D, 2 * Tk))], [0.011] * 3, segs=8), 2)
    g = join_parts([base, lid, hinge], "LaptopTeil")
    g.data.materials.clear(); g.data.materials.append(image_material("Laptop", 512, color=(0.5, 0.47, 0.62), rough=0.35))
    smart_uv(g, margin=0.01)
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    inv = np.array(open_m.inverted(), np.float32)
    Q = P @ inv[:3, :3].T + inv[:3, 3]; NQ = N @ inv[:3, :3].T                    # Deckel zurück in die flache Lage
    col = gradient((0.4, 0.37, 0.54), (0.62, 0.6, 0.76), np.clip(N[..., 2] * 0.5 + 0.5, 0, 1)); em = np.zeros(P.shape, np.float32)
    teal = f3((0.2, 0.9, 0.88))
    # Deckel außen: Sechseck mit Blitz
    lidm = (TG == 1)
    lc = gradient((0.5, 0.47, 0.64), (0.64, 0.62, 0.78), smoothstep(-D, D, Q[..., 1]))
    hexd = np.maximum(np.abs(Q[..., 0]), np.abs(Q[..., 0]) * 0.5 + np.abs(Q[..., 1]) * 0.866)
    sign = smoothstep(0.012, 0.006, np.abs(hexd - 0.062))
    bolt = np.full(P.shape[:-1], 9.0, np.float32)
    for (x0, y0), (x1, y1) in (((0.014, 0.04), (-0.016, -0.004)), ((-0.016, -0.004), (0.014, 0.004)), ((0.014, 0.004), (-0.012, -0.042))):
        a_ = f3((x0, y0)); ab = f3((x1, y1)) - a_
        t = np.clip(((Q[..., :2] - a_) @ ab) / float(ab @ ab), 0, 1)
        bolt = np.minimum(bolt, np.linalg.norm(Q[..., :2] - (a_ + t[..., None] * ab), axis=-1))
    sign = np.maximum(sign, smoothstep(0.0105, 0.006, bolt)) * (NQ[..., 2] > 0.6)
    lc = lc * (1 - sign[..., None]) + teal * sign[..., None]
    # Deckel innen: dunkler Bildschirm mit türkisen Zeilen
    scr = (NQ[..., 2] < -0.6) * smoothstep(W - 0.012, W - 0.02, np.abs(Q[..., 0])) * smoothstep(D - 0.012, D - 0.02, np.abs(Q[..., 1]))
    row = np.floor((Q[..., 1] + D) / 0.022); frac = ((Q[..., 1] + D) / 0.022) % 1.0
    length = 0.06 + 0.24 * ((np.sin(row * 12.9898) * 43758.5453) % 1.0)
    line = (frac > 0.3) * (frac < 0.62) * (Q[..., 0] > -W + 0.03) * (Q[..., 0] < -W + 0.03 + length) * (np.abs(Q[..., 1]) < D - 0.03)
    sc = gradient((0.07, 0.06, 0.16), (0.13, 0.12, 0.3), smoothstep(-D, D, Q[..., 1]))
    sc = sc * (1 - line[..., None] * 0.9) + teal * (line[..., None] * 0.9)
    lc = lc * (1 - scr[..., None]) + sc * scr[..., None]
    col = np.where(lidm[..., None], lc, col)
    em += np.where(lidm[..., None], teal * (0.9 * sign + 0.0)[..., None] + sc * (0.75 * scr)[..., None], 0)
    # Basis oben: Tastenfeld und die leuchtende Bedienfläche, auf die der Finger tippt
    top = (TG == 0) * (N[..., 2] > 0.7)
    keys = top * (P[..., 1] < 0.0) * (np.abs(P[..., 0]) < W - 0.025) * (P[..., 1] > -D + 0.03)
    kx = (P[..., 0] / 0.03) % 1.0; ky = (P[..., 1] / 0.03) % 1.0
    key = keys * (kx > 0.14) * (kx < 0.86) * (ky > 0.14) * (ky < 0.86)
    col = mix(col, (0.3, 0.28, 0.44), 0.9 * keys); col = mix(col, (0.44, 0.42, 0.6), 0.9 * key)
    pad = top * smoothstep(0.055, 0.047, np.abs(P[..., 0] + 0.075)) * smoothstep(0.045, 0.037, np.abs(P[..., 1] - 0.06))
    col = mix(col, (0.2, 0.9, 0.88), pad); em += teal * (0.8 * pad)[..., None]
    finish_paint(T, col, em, strength=1.0)
    return g

# ---------------------------------------------------------------- Haltung mit Laptop, Bewegungen

LAP_C = V((0.2, -0.47, 0.985))                    # Laptop: Mitte der Unterseite in der Haltung der Vorlage
LAP_V = V((-0.36, 1.0, 0.0)).normalized()       # von hinten (Scharnier) nach vorn zur Figur
LAP_U = LAP_V.cross(V((0, 0, 1))).normalized()          # Breite, nach links der Figur
LAP_TK = 0.011

def index_tip(k, c):
    """Mitte der Zeigefingerkuppe im Maß der Hand (wie in hand_mesh gebaut), bei Beugung c"""
    p = V((-0.048 * k, 0.108 * k, 0.0)); ang = 0.0
    for frac, bend in ((0.42, 62), (0.33, 78), (0.25, 55)):
        ang += math.radians(bend) * c
        p = p + V((0, math.cos(ang), -math.sin(ang))) * (0.1 * k * frac)
    return p

def lap_pt(u, v, w, c=None):
    return (c if c is not None else LAP_C) + LAP_U * u + LAP_V * v + V((0, 0, 1)) * w

def hold_pose(arm, tap=0.0, push=0.0, breathe=0.0, nod=0.0, lean=0.0, hop=0.0, right=None, shrug=0.0):
    """Haltung der Vorlage: linke Hand stützt den Laptop von unten, rechter Zeigefinger tippt auf die Bedienfläche.
    tap: Finger hebt sich um so viel (0 = berührt); push: Laptop geht so weit nach vorn; right: andere Lage der rechten
    Hand als (Handgelenk, Finger, Handrücken). Liefert die Lage des Laptops (auch für die Ruhelage)."""
    reset_pose(arm)
    k = HAND_K
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (1, 0, 0), 2 + lean); rot_world(arm, "Chest", (1, 0, 0), 3 + breathe + lean)     # leicht vorgebeugt
    rot_world(arm, "Neck", (1, 0, 0), 3 + nod); rot_world(arm, "Head", (1, 0, 0), 4 + nod); rot_world(arm, "Head", (0, 0, 1), 12)   # Blick zum Laptop
    for sfx, sg in ((".L", 1), (".R", -1)):
        pass                                                                        # der breite Stand steckt schon in der Ruhelage
    rot_world(arm, "Shoulder.R", (0, 1, 0), shrug)                                  # rechte Schulter hebt sich mit dem Arm
    update()
    C = LAP_C + V((0, -push, 0.4 * push + hop))                                     # der Laptop hüpft mit dem Körper mit
    # linke Hand: flach unter der Basis, Finger zeigen schräg nach vorn rechts, Daumen außen
    fin = (LAP_U * 0.92 - LAP_V * 0.38).normalized(); back = V((0, 0, -1))      # Finger zeigen zur linken Kante und greifen um sie
    palm = lap_pt(LAP_W + 0.014 - 0.048 * k, 0.0, -0.004, C)                    # Fingeransatz knapp außerhalb der Kante
    X = fin.cross(back).normalized(); F = Matrix((X, fin, back)).transposed()
    wl = palm - F @ V((0, 0.06 * k, -0.037 * k))
    reach(arm, ".L", wl, (0.8, 0.3, -0.5)); F1 = turn_hand(arm, ".L", fin, back)
    wl_now = bone_head(arm, "Hand.L")
    # rechte Hand: Zeigefinger auf der Bedienfläche
    if right is None:
        # Der Handrücken liegt gerade in der Verlängerung des Unterarms (kein abgeknicktes Handgelenk); nur der
        # Zeigefinger beugt sich am Knöchel nach unten zur Bedienfläche.
        tip = lap_pt(-0.075, 0.045, 2 * LAP_TK + 0.0225 * k + 0.002 + tap, C)
        loc = index_tip(k, INDEX_CURL); fin_r = V((0.55, -0.8, -0.15)).normalized(); back_r = V((0, 0, 1))
        for _ in range(3):
            Zr = (back_r - fin_r * back_r.dot(fin_r)).normalized(); Xr = fin_r.cross(Zr)
            wr = tip - Matrix((Xr, fin_r, Zr)).transposed() @ loc
            reach(arm, ".R", wr, (-0.75, 0.2, -0.45))
            fore = (bone_head(arm, "Hand.R") - bone_head(arm, "ForeArm.R")).normalized()
            fin_r = (fore + V((0, 0, -0.1))).normalized()                           # Hand folgt dem Unterarm, ganz leicht geneigt
        Zr = (back_r - fin_r * back_r.dot(fin_r)).normalized(); Xr = fin_r.cross(Zr)
        wr = tip - Matrix((Xr, fin_r, Zr)).transposed() @ loc
    else:
        wr, fin_r, back_r = right
    reach(arm, ".R", wr, (-0.75, 0.2, -0.45)); turn_hand(arm, ".R", fin_r, back_r)
    M = Matrix((LAP_U, LAP_V, V((0, 0, 1)))).transposed().to_4x4(); M.translation = C
    wl_rest = V(arm.data.bones["Hand.L"].head_local)
    rest = Matrix.Translation(wl_rest) @ (HAND_FRAMES[".L"] @ F1.transposed()).to_4x4() @ Matrix.Translation(-wl_now) @ M
    return {"rest": rest, "world": M}

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    tapf = lambda t: 0.03 * max(0.0, math.sin(t * 2 * math.pi * 4)) ** 2            # vier kurze Tipper je Durchlauf
    idle = [(i * 4, (lambda t=i / 16.0: hold_pose(arm, tap=tapf(t), breathe=1.2 * S(t), nod=1.0 * S(t, 0.1)))) for i in range(17)]
    pose = [(i * 6, (lambda t=i / 8.0: hold_pose(arm, tap=0.012 + 0.012 * S(t * 2), breathe=1.0 * S(t), nod=1.2 * S(t, 0.1)))) for i in range(9)]
    # Schuss: beginnt in der Haltung, der Finger schlägt auf die Taste, der Laptop stößt kurz nach vorn, zurück
    shoot = [(0, lambda: hold_pose(arm, tap=0.02)), (2, lambda: hold_pose(arm, tap=0.0, push=0.045, lean=3.0)),
             (5, lambda: hold_pose(arm, tap=0.03, push=0.02, lean=1.0)), (9, lambda: hold_pose(arm, tap=0.024, push=0.0)),
             (12, lambda: hold_pose(arm, tap=0.02))]
    def cheer(t):
        up = 0.5 + 0.5 * S(t * 2)
        h = 0.1 * abs(S(t))
        wr = V((-0.63, -0.16, 1.47 + 0.13 * up + h))                                 # ein Arm geht hoch, mit Abstand neben den Haaren
        hold_pose(arm, hop=h, nod=-6, lean=-2, shrug=4, right=(wr, V((-0.2, -0.08, 1.0)), V((-1, 0.1, 0.1))))
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    make_actions(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win)])

# ---------------------------------------------------------------- Bemalung

HEM = 0.718                                     # Unterkante des Hoodies
HOOD_L, HOOD_M, HOOD_D = (0.86, 0.81, 0.98), (0.74, 0.67, 0.93), (0.52, 0.44, 0.78)
DARK_L, DARK_M, DARK_D = (0.38, 0.27, 0.62), (0.25, 0.16, 0.45), (0.14, 0.08, 0.28)
HAIR_L, HAIR_M, HAIR_D = (0.7, 0.45, 0.33), (0.55, 0.32, 0.22), (0.35, 0.18, 0.12)      # warmes Braun wie in der Vorlage
SKIN_L, SKIN_M, SKIN_D = (1.0, 0.86, 0.73), (1.0, 0.79, 0.64), (0.92, 0.66, 0.52)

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
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))      # Licht von oben vorn
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    # ---- Hoodie und Hose (eine Haut): Bereiche nach der Lage
    cl = sel(T_CLOTH)
    wr = V(J["wrist"]); el = V(J["elbow"]); d_arm = (wr - el).normalized(); cuff_c = wr - d_arm * 0.045
    Pa = np.stack([ax, y, z], -1)
    rel = Pa - f3(cuff_c); along = rel @ f3(d_arm)
    cuff = smoothstep(0.0, 0.012, along + 0.035) * (np.linalg.norm(rel, axis=-1) < 0.16) * cl
    tro = smoothstep(HEM + 0.003, HEM - 0.003, z) * (ax < 0.47) * (1 - cuff) * cl
    hood = cl * (1 - tro) * (1 - cuff)
    hc = three(HOOD_D, HOOD_M, HOOD_L, lit)
    fold = fbm3(P * f3((1.0, 1.0, 2.6)), 5.0, 3, 3)
    hc = mix(hc, HOOD_D, 0.22 * smoothstep(0.52, 0.72, fold))                                  # weiche breite Falten
    band = smoothstep(HEM + 0.07, HEM + 0.062, z) * (ax < 0.34)                                 # Saumbund: Rippen
    rib = 0.5 + 0.5 * np.sin(np.arctan2(y, x) * 46)
    hc = mix(hc, HOOD_D, band * (0.2 + 0.25 * smoothstep(0.55, 0.9, rib)))
    hc = mix(hc, HOOD_D, 0.55 * smoothstep(0.006, 0.002, np.abs(z - (HEM + 0.068))) * (ax < 0.34))
    front = smoothstep(-0.2, -0.5, N[..., 1])
    pk = np.full(P.shape[:-1], 9.0, np.float32)                                                 # Bauchtasche: Naht und Eingriffe
    for (x0, z0), (x1, z1) in (((0.175, 0.815), (0.115, 0.985)), ((0.115, 0.985), (-0.115, 0.985)), ((-0.115, 0.985), (-0.175, 0.815))):
        a_ = f3((x0, z0)); ab = f3((x1, z1)) - a_; XZ = np.stack([x, z], -1)
        t = np.clip(((XZ - a_) @ ab) / float(ab @ ab), 0, 1)
        pk = np.minimum(pk, np.linalg.norm(XZ - (a_ + t[..., None] * ab), axis=-1))
    hc = mix(hc, HOOD_D, 0.65 * smoothstep(0.007, 0.003, pk) * front * (z > HEM + 0.07))
    hc = mix(hc, (0.44, 0.36, 0.7), 0.5 * smoothstep(0.03, 0.008, pk) * front * (z < 0.93) * (z > HEM + 0.07) * (ax > 0.1))
    hc = mix(hc, (0.4, 0.3, 0.66), 0.5 * occ)
    lay(hood, hc)
    cc = three(DARK_D, DARK_M, DARK_L, lit)
    perp = rel - along[..., None] * f3(d_arm)
    cc = mix(cc, DARK_D, 0.4 * smoothstep(0.5, 0.9, 0.5 + 0.5 * np.sin(np.arctan2(perp[..., 1], perp[..., 2]) * 22)))
    lay(cuff, mix(cc, (0.1, 0.06, 0.22), 0.4 * occ))
    tc = three(DARK_D, DARK_M, DARK_L, lit)
    tc = mix(tc, DARK_D, 0.3 * smoothstep(0.5, 0.72, fbm3(P * f3((1.0, 1.0, 2.2)), 5.5, 9, 3)))
    tc = mix(tc, DARK_D, 0.5 * smoothstep(0.006, 0.002, ax) * front * (z > 0.56))               # Naht vorn
    tc = mix(tc, DARK_D, 0.45 * smoothstep(0.3, 0.2, z) * smoothstep(0.5, 0.9, 0.5 + 0.5 * np.sin(np.arctan2(y, ax - J["ankle"][0]) * 14)))   # gerafft
    lay(tro, mix(tc, (0.09, 0.05, 0.2), 0.45 * occ))
    # ---- Haut
    sk = sel(T_SKIN)
    sc = three(SKIN_D, SKIN_M, SKIN_L, lit)
    for s in (1, -1):
        sc = mix(sc, (1.0, 0.62, 0.58), 0.42 * np.exp(-(((x - 0.17 * s) / 0.055) ** 2 + ((z - (HC.z - 0.105)) / 0.04) ** 2)) * (y < -0.1))   # Wangen
    dE = Pa - np.array(EAR_P0 + EAR_A * EAR_RA, dtype=np.float32)                     # Ohrmuschel: innen dunkler und rosiger, Rand hell
    ea, ez, en = dE @ np.array(EAR_A, dtype=np.float32) / EAR_RA, dE @ np.array(EAR_U, dtype=np.float32) / EAR_RZ, dE @ np.array(EAR_N, dtype=np.float32)
    in_ear = (ea * ea + ez * ez < 1.3) & (np.abs(en) < 0.05)
    sc = mix(sc, (0.86, 0.5, 0.42), 0.62 * np.exp(-((ea + 0.12) / 0.42) ** 2 - ((ez + 0.08) / 0.5) ** 2) * in_ear * (en > -0.004))
    erho = np.sqrt(ea * ea + ez * ez); eth = np.arctan2(ez, ea)                        # feine Schattenlinie innen am Rand entlang
    sc = mix(sc, (0.74, 0.4, 0.33), 0.5 * np.exp(-((erho - 0.64) / 0.07) ** 2) * np.clip((np.cos(eth - 0.4) + 0.55) / 0.6, 0, 1) * in_ear * (en > -0.004))
    lay(sk, mix(sc, (0.8, 0.5, 0.4), 0.28 * occ))
    # ---- Haare
    hr = sel(T_HAIR)
    hcol = three(HAIR_D, HAIR_M, HAIR_L, smoothstep(0.1, 0.95, 0.75 * lit + 0.25 * (1 - occ)))
    lay(hr, mix(hcol, (0.3, 0.15, 0.09), 0.2 * occ))                        # Vertiefungen nur leicht abdunkeln, damit unter den Wellen keine dunklen Flächen stehen
    # ---- Schuhe
    shm = sel(T_SHOE)
    scol = three(DARK_D, (0.36, 0.25, 0.62), (0.5, 0.38, 0.78), lit)
    light = three((0.62, 0.56, 0.84), (0.84, 0.8, 0.96), (0.96, 0.94, 1.0), lit)
    white = np.clip(smoothstep(0.072, 0.064, z) + smoothstep(-0.345, -0.36, y) * (z > 0.05) + smoothstep(0.14, 0.155, y) * (z < 0.23), 0, 1)
    scol = scol * (1 - white[..., None]) + light * white[..., None]
    scol = mix(scol, (0.24, 0.16, 0.44), 0.8 * smoothstep(0.006, 0.002, np.abs(z - 0.074)))     # Linie über der Sohle
    lay(shm, mix(scol, (0.12, 0.07, 0.26), 0.45 * occ))
    # ---- Rucksack, Gurte, Taschen
    for t_, base in ((T_PACK, ((0.2, 0.12, 0.4), (0.34, 0.23, 0.6), (0.48, 0.36, 0.76))), (T_STRAP, ((0.14, 0.08, 0.3), (0.24, 0.16, 0.45), (0.36, 0.26, 0.6))),
                     (T_POCKET, ((0.22, 0.14, 0.42), (0.36, 0.26, 0.6), (0.52, 0.4, 0.78)))):
        lay(sel(t_), mix(three(*base, lit), (0.08, 0.04, 0.2), 0.5 * occ))
    # ---- Kopfhörer, Brille, Brauen, Mund, helle Teile
    lay(sel(T_PHONE), mix(three((0.56, 0.5, 0.8), (0.8, 0.76, 0.95), (0.95, 0.93, 1.0), lit), (0.3, 0.24, 0.55), 0.4 * occ))
    lay(sel(T_CUSH), three((0.1, 0.06, 0.22), (0.2, 0.13, 0.38), (0.32, 0.23, 0.54), lit))
    lay(sel(T_GLASS), three((0.11, 0.07, 0.24), (0.2, 0.14, 0.4), (0.38, 0.3, 0.62), lit))
    lay(sel(T_BROW), three((0.04, 0.03, 0.06), (0.1, 0.08, 0.13), (0.24, 0.21, 0.29), lit))       # fast schwarz: Kontrast zu den Haaren
    lay(sel(T_MOUTH), np.zeros(P.shape, np.float32) + f3((0.5, 0.17, 0.17)))
    lay(sel(T_LACE), mix(three((0.7, 0.66, 0.9), (0.9, 0.88, 0.99), (1.0, 1.0, 1.0), lit), (0.4, 0.34, 0.66), 0.35 * occ))
    lay(sel(T_TAB), three((0.5, 0.42, 0.76), (0.68, 0.61, 0.9), (0.84, 0.79, 0.97), lit))
    tl = sel(T_TEAL)
    tcol = three((0.08, 0.6, 0.66), (0.18, 0.86, 0.86), (0.6, 1.0, 0.97), lit)
    lay(tl, tcol); em += tcol * (0.55 * tl)[..., None]
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

# ---------------------------------------------------------------- Ablauf

FLAT = {T_SKIN: (0.95, 0.72, 0.55), T_CLOTH: (0.76, 0.7, 0.93), T_HAIR: (0.56, 0.33, 0.2), T_SHOE: (0.36, 0.25, 0.6), T_PACK: (0.3, 0.2, 0.52),
        T_PHONE: (0.74, 0.68, 0.9), T_GLASS: (0.2, 0.14, 0.38), T_BROW: (0.3, 0.17, 0.1), T_TEAL: (0.2, 0.84, 0.84), T_STRAP: (0.26, 0.18, 0.46),
        T_POCKET: (0.3, 0.2, 0.52), T_LACE: (0.92, 0.9, 1.0), T_TAB: (0.82, 0.77, 0.96), T_MOUTH: (0.5, 0.2, 0.2), T_CUSH: (0.25, 0.17, 0.44)}

def build(out):
    body = to_tris(body_shape(), 5600); head = to_tris(head_shape(), 2600); hair = hair_shape(); to_tris(hair[0], 7600)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(head, dg)
    arm = biped(J)
    mark(body, T_CLOTH, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(head, T_SKIN, G_HEAD, "Head")] + [mark(o, T_HAIR, G_HEAD, "Head") for o in hair] + [mark(ear(sg), T_SKIN, G_HEAD, "Head") for sg in (1, -1)]
    parts += [mark(sleeve(sg), T_CLOTH, G_BODY) for sg in (1, -1)]
    # Hände: rechts zeigt der Zeigefinger (tippt), links stützt die offene Hand den Laptop
    for s, sfx, curls, th in ((-1, ".R", (INDEX_CURL, 0.85, 0.9, 0.92), 0.7), (1, ".L", (0.62, 0.62, 0.64, 0.66), 0.0)):
        h = to_tris(hand_mesh("Hand" + sfx, HAND_K, curls, thumb=th), 1100)
        wr, el = V((J["wrist"][0] * s, 0, J["wrist"][2])), V((J["elbow"][0] * s, 0, J["elbow"][2]))
        Y = (wr - el).normalized()
        if s > 0:
            mirror_x(h); X = V((0, -1, 0))
        else:
            X = V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        place(h, wr - Y * 0.01, X, Y, Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        parts.append(mark(h, T_SKIN, G_HANDL if s > 0 else G_HANDR, "Hand" + sfx))
    for s, sfx in ((1, ".L"), (-1, ".R")):
        sh, laces = shoe(s)
        parts.append(mark(to_tris(sh, 900), T_SHOE, G_BODY, "Foot" + sfx)); parts += [mark(o, T_LACE, G_BODY, "Foot" + sfx) for o in laces]
        parts += [mark(o, T_POCKET, G_BODY, "UpLeg" + sfx) for o in cargo(s, bvh_b)]
    parts += [mark(o, T_GLASS, G_HEAD, "Head") for o in glasses(bvh_h)]
    eye_m = eye_material_b()
    eyes, brows, mouth = face_parts(bvh_h, eye_m)
    parts += [mark(o, T_BROW, G_HEAD, "Head") for o in brows] + [mark(o, T_MOUTH, G_HEAD, "Head") for o in mouth]
    shells, cush, teal = headphones(bvh_b)
    parts += [mark(o, T_PHONE, G_PHONE, "Chest") for o in shells] + [mark(o, T_CUSH, G_PHONE, "Chest") for o in cush] + [mark(o, T_TEAL, G_PHONE, "Chest") for o in teal]
    main, teal, straps = backpack(bvh_b)
    parts += [mark(o, T_PACK, G_PACK, "Chest") for o in main] + [mark(o, T_TEAL, G_PACK, "Chest") for o in teal] + [mark(o, T_STRAP, G_PACK, "Chest") for o in straps]
    for sx in (1, -1):                                                              # zwei kurze flache Schnüre der Kapuze:
        pts, nrm = [], []                                                           # hängen am Kragenende und liegen auf der Brust auf
        for t in np.linspace(0, 1, 9):
            hit, n, _, _ = bvh_b.ray_cast(V(((0.085 + 0.012 * t) * sx, -2.0, 1.305 - 0.185 * t)), V((0, 1, 0)), 6.0)
            pts.append(hit + n * 0.008); nrm.append(n)
        cord = ribbon("Schnur%d" % sx, pts[:7], nrm[:7], 0.015, 0.008); tip = ribbon("Schnurende%d" % sx, pts[6:], nrm[6:], 0.018, 0.0105)
        eye = sphere("Oese%d" % sx, tuple(pts[0]), 0.017, segs=(10, 6))
        for o, t_ in ((cord, T_TAB), (tip, T_CUSH), (eye, T_CUSH)):
            mark(o, t_, G_BODY); copy_weights(o, body); parts.append(o)
    g = join_parts(parts, "Nerd")
    for p in g.data.polygons:
        p.use_smooth = True
    g.data.materials.clear(); g.data.materials.append(image_material("Nerd", int(os.environ.get("TEXTUR", "2048")), color=(0.74, 0.67, 0.93), rough=0.55))
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g     # feiner abwickeln als sonst (40 statt 60 Grad):
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')                                  # an den überhängenden Haarwellen überlappen sich die Stücke sonst und es entstehen dunkle Flecken
    bpy.ops.uv.smart_project(angle_limit=math.radians(30), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
    paint(g)
    g = join_parts([g] + [mark(o, 20, G_HEAD, "Head") for o in eyes], "Nerd")
    # Kopf samt Haaren, Brille und Gesicht etwas kleiner und höher setzen: weniger groß, darunter wird ein kleiner Hals frei.
    # Erst nach dem Bemalen, weil die Bemalung mit den Maßen des Kopfes in seiner Bauhöhe rechnet.
    grp = np.zeros(len(g.data.vertices), np.float32); g.data.attributes["gruppe"].data.foreach_get("value", grp)
    M = Matrix.Translation(HEAD_PIVOT + V((0, 0, HEAD_LIFT))) @ Matrix.Scale(HEAD_SCALE, 4) @ Matrix.Translation(-HEAD_PIVOT)
    for v in g.data.vertices:
        if int(round(grp[v.index])) == G_HEAD:
            v.co = M @ v.co
    bpy.context.scene.render.fps = FPS
    reset_pose(arm)
    # Laptop: in der Haltung der Vorlage bauen und in die Ruhelage der linken Hand zurückrechnen (hängt starr an ihr)
    P = hold_pose(arm)
    lap = laptop()
    lap.data.transform(P["rest"]); lap.data.update()
    muzzle = P["rest"] @ (LAP_OPEN["m"] @ V((0, 0, 0.03)))                          # vor dem Energiezeichen auf dem Deckel
    lap.data.attributes.remove(lap.data.attributes["teil"])
    mark(lap, 21, G_LAPTOP, "Hand.L")
    reset_pose(arm)
    g = join_parts([g, lap], "Nerd")
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    animate(arm)
    add_muzzle(arm, "Hand.L", muzzle)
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
