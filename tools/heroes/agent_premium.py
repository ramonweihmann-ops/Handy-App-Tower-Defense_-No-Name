# Agent (Wunsch 06.12.2026, Arbeitsname): Geheimagent im anthrazitfarbenen Smoking mit kompakter Pistole, nachgebaut nach
# Vorlage_Raw/Agent_Fliegerhund_v1. AGENT_VORN.png ist verbindlich für Gesicht, Proportionen und Farben,
# AGENT_RUECKEN_DETAILS.png für Rücken, Seite und Spielansicht (BLENDER_AGENT.md, PRUEFUNG_UND_UEBERGABE.md). Aufruf:
#   blender -b -P tools/heroes/agent_premium.py -- agent <ziel.glb>
# Umgebung STUFE=form: feste Farbe je Teil statt Bemalung (Formprüfung gegen die Vorlage); BLEND=<datei>: zusätzlich die
# bearbeitbare .blend speichern; TEXTUR=<Kantenlänge> (2048); TEILE=1: Dreiecke je Teil ausgeben.
# Figur 2,0 hoch, Füße auf z = 0, Blick nach -Y, links der Figur ist +X. „Links/rechts“ meint immer die Körperseite des
# Agenten: Pistole, Ohrhörer und Jackenknopf RECHTS (-X); Rose und Einstecktuch LINKS vorn (+X). Rücken ruhig: Mittelnaht,
# kurzer Schlitz am Saum, schmaler weißer Hemdkragen; kein zweites Revers, keine zweite Rose.
# Aufbau wie bei Jaspa (tools/heroes/jaspa_premium.py; von dort kommen die allgemeinen Bausteine): Rumpf mit Hemd, Hals und
# Hose ist eine Haut; die Smokingjacke ist eine eigene Schale darüber, vorn offen; Revers, Taschen, Rose und Einstecktuch
# liegen auf ihr. Ärmel, Manschetten und Hände sind eigene Teile; Kopf mit Haaren, Ohren, Ohrhörer und Gesicht ist starr.
# Die Proportionen folgen der Vorderansicht, der Kopf ist aber etwas kleiner als im Porträt (BLENDER_AGENT.md: nicht die
# Perspektive des Porträts messen; gut 2,8 Kopfhöhen statt 2,4).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from premium_figur import *
from jaspa_premium import (frame_of, ellip, drum, oriented_box, rect_loop, hit_from, strand, keep_largest, dirv,
                           add_bones, add_muzzle_dir, bleed, part_groups, eye_material, mouth_material, tri_count,
                           sole_outline, round_slab, rounded_profile)
from biker_premium import fist_parts
from mathutils.geometry import delaunay_2d_cdt

STUFE = os.environ.get("STUFE", "voll")
V = lambda p: Vector(p)
side = lambda p, s: Vector((p[0] * s, p[1], p[2]))

def ss(a, b, x):
    """weicher Übergang 0 -> 1 zwischen a und b (auch fallend, wenn b < a)"""
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)

# ---------------------------------------------------------------- Maße (an der Vorderansicht abgelesen)
# Haar oben 2,0 · Haaransatz Mitte 1,67 · Brauen 1,58–1,65 · Augen 1,45–1,58 · Nase 1,455 · Mund 1,38–1,42 · Kinn 1,30 ·
# Fliege 1,18–1,26 · Schultern 1,15 · Rose 1,12 · Einstecktuch 1,02 · Jackenknopf 0,86 · Gürtel 0,80 · Taschen 0,81 ·
# Manschetten 0,72–0,77 · Jackensaum 0,65 · Hosenumschlag 0,19–0,25 · Schuhe 0–0,22
HC = V((0.0, 0.01, 1.62))                       # Schädelmitte
SKULL = (0.25, 0.245, 0.255)
J = dict(hips=(0, 0, 0.72), spine=(0, 0, 0.86), chest=(0, 0, 1.0), neck=(0, 0.01, 1.19), head=(0, 0.01, 1.29), top=(0, 0.01, 2.0),
         clav=(0.06, 0, 1.165), shoulder=(0.245, 0, 1.15), elbow=(0.335, 0.012, 0.935), wrist=(0.42, 0, 0.725), palm=(0.46, -0.01, 0.62),
         hip=(0.12, 0, 0.66), knee=(0.165, -0.01, 0.41), ankle=(0.215, 0, 0.15), toe=(0.235, -0.3, 0.04))
HAND_K = 1.4                                    # kräftige Hände wie in der Vorlage
HEM_Z, BUT_Z, BELT_Z = 0.65, 0.86, 0.8          # Jackensaum, Knopf (dort ist die Jacke am engsten), Gürtel
COLLAR_Z = 1.235                                # weißer Hemdkragen um den Hals

T_SKIN, T_SHIRT, T_SUIT, T_SATIN, T_HAIR, T_BROW, T_TIE, T_SHOE, T_SOLE, T_SILVER, T_ROSE, T_LEAF, T_GUN, T_GUNLIGHT, \
    T_DARK, T_BELT, T_CABLE, T_JACKET, T_WATCH = range(19)      # T_JACKET: Stoff der Jacke und Ärmel (Farbe wie T_SUIT); T_WATCH: Zifferblatt
G_BODY, G_HEAD, G_HANDL, G_HANDR, G_WEAPON = range(5)
T_EYE, T_MOUTHD = 30, 31                        # eigene Materialien (Augen, Mund), werden nach der Bemalung angefügt

FLAT = {T_SKIN: (1.0, 0.76, 0.58), T_SHIRT: (0.96, 0.96, 0.98), T_SUIT: (0.2, 0.19, 0.24), T_SATIN: (0.13, 0.12, 0.16),
        T_HAIR: (0.4, 0.2, 0.13), T_BROW: (0.24, 0.13, 0.09), T_TIE: (0.07, 0.07, 0.09), T_SHOE: (0.1, 0.09, 0.12),
        T_SOLE: (0.08, 0.075, 0.09), T_SILVER: (0.75, 0.77, 0.8), T_ROSE: (0.86, 0.1, 0.1), T_LEAF: (0.25, 0.55, 0.22),
        T_GUN: (0.2, 0.2, 0.23), T_GUNLIGHT: (0.42, 0.42, 0.46), T_DARK: (0.05, 0.05, 0.06), T_BELT: (0.08, 0.08, 0.09),
        T_CABLE: (0.5, 0.52, 0.56), T_JACKET: (0.2, 0.19, 0.24), T_WATCH: (0.25, 0.9, 1.0)}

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
    """Rumpf im Hemd, Hals, weite gerade Hose bis in den Umschlag: eine Haut (die Arme gehören nicht dazu)"""
    parts = [("e", (0, 0, 1.06), (0.228, 0.158, 0.15)), ("e", (0, 0, 0.9), (0.2, 0.142, 0.12)),            # Brust, Taille
             ("e", (0, 0.005, 0.72), (0.218, 0.155, 0.12)),                                            # Becken
             ("c", (0, 0.01, 1.1), (0, 0.01, 1.36), 0.074)]                                            # Hals
    for s in (1, -1):
        parts.append(("e", (0.17 * s, 0, 1.11), (0.1, 0.11, 0.085)))                                   # Schulterpartie
        hp, kn, an = side(J["hip"], s), side(J["knee"], s), side(J["ankle"], s)
        parts += [("c", hp + V((0, 0, 0.02)), kn, 0.122),
                  ("c", kn, V((CUFF_C[0] * s, CUFF_C[1], CUFF_Z[1] - 0.006)), 0.119)]     # Hosenbein fällt gerade in den Umschlag
    return blob("Koerper", parts, voxel=0.012, smooth=6)

def head_shape():
    parts = [("e", HC, SKULL),
             ("e", HC + V((0, -0.03, -0.14)), (0.228, 0.205, 0.17)),                                  # volle Wangen
             ("e", HC + V((0, -0.06, -0.24)), (0.15, 0.14, 0.085)),                                   # breites rundes Kinn
             ("e", V((0, -0.262, 1.455)), (0.03, 0.026, 0.026)),                                      # kleine Nase
             ("c", (0, 0.01, 1.15), (0, 0.01, 1.42), 0.068)]                                          # Hals
    return blob("Kopf", parts, voxel=0.01, smooth=6)

# Ohr (wie bei Jaspa, größer): EAR_A zeigt nach hinten außen, EAR_U nach oben, EAR_N aus der Ohrmuschel heraus
EAR_P0 = V((0.214, 0.0, 1.49))
EAR_A = V((0.55, 0.835, 0.0)).normalized(); EAR_U = V((0.0, 0.0, 1.0)); EAR_N = EAR_A.cross(EAR_U)
EAR_RA, EAR_RZ, EAR_H = 0.05, 0.072, 0.7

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

def ear_point(rho, th, back=False):
    C = EAR_P0 + EAR_A * EAR_RA
    rz = EAR_RZ * (1.0 if math.sin(th) > 0 else 0.86)
    a = rho * EAR_RA * math.cos(th) + 0.006 * rho * max(math.sin(th), 0.0)
    return C + EAR_A * a + EAR_U * (rho * rz * math.sin(th)) + EAR_N * ear_height(rho, th, back)

def ear(s, nr=6, nt=16):
    bm = bmesh.new(); sides = []
    for back in (False, True):
        mid = bm.verts.new(ear_point(0.0, 0.0, back)); rings = [[bm.verts.new(ear_point(i / nr, k * 2 * math.pi / nt, back)) for k in range(nt)] for i in range(1, nr + 1)]
        for k in range(nt):
            bm.faces.new([mid, rings[0][k], rings[0][(k + 1) % nt]])
            for r0, r1 in zip(rings, rings[1:]):
                bm.faces.new([r0[k], r1[k], r1[(k + 1) % nt], r0[(k + 1) % nt]])
        sides.append(rings[-1])
    for k in range(nt):
        bm.faces.new([sides[0][k], sides[1][k], sides[1][(k + 1) % nt], sides[0][(k + 1) % nt]])
    o = finish("Ohr", bm)
    return o if s > 0 else mirror_x(o)

# ---------------------------------------------------------------- Haare: geschlossene Haube mit Tolle, sieben große Strähnen

def front(x, z, off):
    """Punkt vorn auf dem Schädel bei Breite x und Höhe z, off weiter außen (Stirn und Schläfen)"""
    q = 1.0 - (x / SKULL[0]) ** 2 - ((z - HC.z) / SKULL[2]) ** 2
    p = V((x, HC.y - SKULL[1] * math.sqrt(max(q, 0.04)), z))
    return p + (p - HC).normalized() * off

def spline(c, t):
    n = len(c) - 1; u = min(max(t, 0.0), 1.0) * n; i = min(int(u), n - 1); f = u - i
    p0, p1, p2, p3 = c[max(i - 1, 0)], c[i], c[i + 1], c[min(i + 2, n)]
    return 0.5 * (2 * p1 + (p2 - p0) * f + (2 * p0 - 5 * p1 + 4 * p2 - p3) * f * f + (3 * p1 - p0 - 3 * p2 + p3) * f ** 3)

# Haaransatz: Höhenwinkel (Grad, über HC) je Richtung um den Kopf; |az| 0 = Stirn, 90 = über dem Ohr, 180 = Nacken
HAIRLINE = [(0, 9), (10, 15), (22, 21), (40, 20), (55, 11), (66, 3), (80, -3), (98, -5), (114, -14), (135, -44), (155, -62), (180, -70)]
CROWN = dirv(200, 32)                                                   # Wirbel hinten oben, etwas zur rechten Seite
CROWN_E1 = (V((0, 0, 1)) - CROWN * CROWN.z).normalized(); CROWN_E2 = CROWN.cross(CROWN_E1)

def hairline_el(az):
    a = abs(az)
    for (a0, e0), (a1, e1) in zip(HAIRLINE, HAIRLINE[1:]):
        if a <= a1:
            return e0 + (e1 - e0) * (a - a0) / (a1 - a0)
    return HAIRLINE[-1][1]

def az_el(d):
    return math.degrees(math.atan2(d.x, -d.y)), math.degrees(math.asin(max(-1.0, min(1.0, d.z))))

def crown_dir(rho, phi):
    """Richtung im Abstand rho (Grad) vom Wirbel, phi (Grad) um ihn herum: 0 = über den Scheitel nach vorn, 90 = links"""
    r, p = math.radians(rho), math.radians(phi)
    return (CROWN * math.cos(r) + (CROWN_E1 * math.cos(p) + CROWN_E2 * math.sin(p)) * math.sin(r)).normalized()

def hair_volume(d):
    """Dicke der Haube über dem Schädel in Richtung d: oben voller, vorn die hohe Tolle, hinten rund; am Haaransatz
    fällt sie auf wenigen Grad unter die Haut (klare Kante), außerhalb liegt sie knapp im Kopf."""
    az, el = az_el(d)
    t = 0.014 + 0.02 * ss(-10, 55, el)
    t += 0.035 * math.exp(-((az - 6) / 60) ** 2) * math.exp(-((el - 36) / 24) ** 2)          # Tolle über der Stirn
    t += 0.012 * math.exp(-((abs(az) - 180) / 60) ** 2) * math.exp(-((el + 4) / 30) ** 2)     # runder Hinterkopf
    t += 0.014 * math.exp(-((abs(az) - 85) / 30) ** 2) * math.exp(-((el - 15) / 20) ** 2)     # an den Schläfen etwas breiter
    m = el - hairline_el(az)
    t *= 0.4 + 0.6 * ss(0.0, 14.0, m)                                                         # am Ansatz flach (keine Krempe)
    return -0.03 + (t + 0.03) * ss(-2.0, 5.0, m), m

def hair_shape(n_locks=8, spin=-1, twist=105.0):
    """Braune, geschlossene Haube mit hoher Tolle; darauf große, weiche Strähnen, die wie in der Vorlage alle aus einem
    Wirbel hinten oben (etwas rechts) kommen: jede beginnt breit und rund am Haaransatz (Stirn, Schläfe, über dem Ohr,
    Nacken), wölbt sich in der Mitte und läuft schmal und flach in den Wirbel, wo sie unter der nächsten verschwindet.
    Von hinten dreht sich das Haar zum Wirbel hin im Uhrzeigersinn. Kein Zopf, keine Stacheln; die Ohren bleiben frei.
    Die Haube ist eine Kugel um den Kopf, die nur über dem Haaransatz aus dem Schädel tritt; Teile im Kopf werden entfernt."""
    tmp = head_shape(); dg = bpy.context.evaluated_depsgraph_get()
    bvh_k = BVHTree.FromObject(tmp, dg); bpy.data.objects.remove(tmp, do_unlink=True)
    def skull_r(d):
        hit = bvh_k.ray_cast(HC + d * 0.6, -d, 0.6)[0]
        return (hit - HC).length if hit else 0.2
    def cap_point(d, off=0.0):
        return HC + d * (skull_r(d) + hair_volume(d)[0] + off)
    # Haube: Kugelnetz aus Richtungen, im Kopf versenkt, wo kein Haar ist
    bm = bmesh.new(); NL, NA = 44, 72; rows = []
    for i in range(1, NL):
        el = 90 - 180 * i / NL
        row = []
        for j in range(NA):
            d = dirv(360 * j / NA, el)
            row.append(bm.verts.new(cap_point(d) if el > min(-62.0, hairline_el((360 * j / NA + 180) % 360 - 180) - 8.0) else HC + d * 0.16))
        rows.append(row)
    top = bm.verts.new(cap_point(V((0, 0, 1)))); bot = bm.verts.new(HC + V((0, 0, -0.16)))
    for j in range(NA):
        bm.faces.new([top, rows[0][(j + 1) % NA], rows[0][j]]); bm.faces.new([bot, rows[-1][j], rows[-1][(j + 1) % NA]])
    for r0, r1 in zip(rows, rows[1:]):
        for j in range(NA):
            bm.faces.new([r0[j], r0[(j + 1) % NA], r1[(j + 1) % NA], r1[j]])
    cap = finish("Haarkappe", bm)
    # Strähnen aus dem Wirbel
    def edge_rho(phi):
        for rho in np.arange(4.0, 175.0, 1.0):
            if hair_volume(crown_dir(rho, phi))[1] < 0.0:
                return rho
        return 175.0
    locks = []; pw = lambda v, q: math.copysign(abs(v) ** (2.0 / q), v)
    for k in range(n_locks):
        phi0 = 360.0 * k / n_locks + 12.0
        rho0 = edge_rho(phi0) + 3.0
        az0 = az_el(crown_dir(rho0, phi0))[0]
        pomp = 0.07 * math.exp(-((az0 - 6) / 50) ** 2)                         # vorn steigen die Strähnen zur Tolle auf
        samples = []
        for t in np.linspace(0.0, 1.0, 34):
            rho = rho0 + (7.0 - rho0) * t ** 0.9
            phi = phi0 + spin * twist * t ** 1.5
            d = crown_dir(rho, phi)
            w = 1.12 * math.sin(math.radians(rho)) * (cap_point(d) - HC).length * math.pi / n_locks
            th = 0.072 * (0.22 + 0.78 * (1 - t) ** 0.9)
            end = math.sin(math.pi / 2 * min(t / 0.12, 1.0))                                # rund gewölbter, breiter Anfang
            w *= 0.35 + 0.65 * end; th *= 0.15 + 0.85 * end
            samples.append((cap_point(d, -0.45 * th + pomp * ss(0.02, 0.3, t) * (1 - ss(0.3, 0.95, t))), w, th))
        bm = bmesh.new(); rings = []; segs = 16
        for i, (P, w, th) in enumerate(samples):
            Pa = samples[min(i + 1, len(samples) - 1)][0]; Pb = samples[max(i - 1, 0)][0]
            tan = (Pa - Pb).normalized(); rad = P - HC; rad = (rad - tan * rad.dot(tan)).normalized(); acr = tan.cross(rad)
            ring = []
            for a_ in [m * 2 * math.pi / segs for m in range(segs)]:
                ca, sa = math.cos(a_), math.sin(a_)
                f = 1.0 - 0.4 * (1.0 + spin * ca) / 2.0                                     # gewölbt, Vorderkante etwas dicker
                ring.append(bm.verts.new(P + acr * (w * pw(ca, 2.4)) + rad * (th * f * pw(sa, 2.4) + 0.3 * th * f)))
            rings.append(ring)
        P0 = samples[0][0]; P1 = samples[-1][0]
        first = bm.verts.new(P0 + (P0 - samples[1][0]).normalized() * samples[0][1] * 0.35)
        last = bm.verts.new(P1 + (P1 - samples[-2][0]).normalized() * 0.004)
        for m in range(segs):
            bm.faces.new([first, rings[0][(m + 1) % segs], rings[0][m]]); bm.faces.new([last, rings[-1][m], rings[-1][(m + 1) % segs]])
        for r0, r1 in zip(rings, rings[1:]):
            for m in range(segs):
                bm.faces.new([r0[m], r0[(m + 1) % segs], r1[(m + 1) % segs], r1[m]])
        locks.append(finish("Locke%d" % k, bm))
    burns = [
        strand("KotL", [front(0.205, 1.64, 0.0), V((0.236, -0.05, 1.575)), V((0.24, -0.04, 1.525))], 0.032, thick=0.4, center=HC,
               root=0.8, peak=0.3, hold=0.4, tip=1.0, blunt=0.3, sq=2.2, n=12),
        strand("KotR", [front(-0.205, 1.64, 0.0), V((-0.236, -0.05, 1.575)), V((-0.24, -0.04, 1.525))], 0.032, thick=0.4, center=HC,
               root=0.8, peak=0.3, hold=0.4, tip=1.0, blunt=0.3, sq=2.2, n=12),
    ]
    if os.environ.get("HAARDEBUG"):
        for i, o in enumerate([cap] + locks + burns):
            o.data.materials.append(look("D%d" % i, [(0.95, 0.5, 0.6), (0.5, 0.8, 0.9), (0.9, 0.8, 0.4), (0.6, 0.9, 0.5), (0.8, 0.6, 0.95)][i % 5] if i else (0.7, 0.7, 0.7)))
        return join_parts([cap] + locks + burns, "Haare")
    g = join_parts([cap] + locks, "Haare")
    finish_skin(g, 0.0055, 1.0, smooth_it=2)
    g = keep_largest(g)
    # Haaransatz erst jetzt am feinen Netz schneiden: unterhalb sinkt alles in die Haut, knapp darüber rollt die Kante
    # rund ab (Viertelkreis über 7 Grad). So folgt sie sauber dem Ansatz mit Haarspitz und Schläfen.
    tmp = head_shape(); dg = bpy.context.evaluated_depsgraph_get()
    bvh_k = BVHTree.FromObject(tmp, dg); bpy.data.objects.remove(tmp, do_unlink=True)
    for v in g.data.vertices:
        d = (v.co - HC).normalized(); r = (v.co - HC).length; m = hair_volume(d)[1]
        if m < 7.0:
            sr = skull_r(d); q = math.sqrt(max(0.0, 1.0 - (1.0 - max(m, 0.0) / 7.0) ** 2))
            v.co = HC + d * min(r, sr - 0.03 if m <= 0.0 else sr + max(r - sr, 0.0) * q)
    # was ganz im Kopf liegt, sieht niemand: weg damit (spart Dreiecke für die sichtbaren Strähnen)
    bm = bmesh.new(); bm.from_mesh(g.data)
    inside = []
    for v in bm.verts:
        loc, nor, _, dist = bvh_k.find_nearest(v.co)
        if loc is not None and (v.co - loc).dot(nor) < -0.012:
            inside.append(v)
    bmesh.ops.delete(bm, geom=inside, context='VERTS'); bm.to_mesh(g.data); bm.free()
    return join_parts([g] + burns, "Haare")


# ---------------------------------------------------------------- Gesicht, Ohrhörer

def face_parts(bvh, eye_m, mouth_m):
    """Zwei dunkle, längliche Comicaugen mit kleinem Glanzpunkt, kräftige Balkenbrauen (innen tiefer: entschlossen), schiefes
    Grinsen mit Zahnreihe; der rechte Mundwinkel sitzt höher (eigenes kleines Bild wie bei Jaspa)"""
    eyes, brows = [], []
    def on(x, z, lift):
        hit, n, _, _ = bvh.ray_cast(V((x, -2.0, z)), V((0, 1, 0)), 6.0)
        return hit + n * lift
    for s in (1, -1):
        cx, cz, a, b = 0.098 * s, 1.515, 0.03, 0.062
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
        pts = [on((0.042 + 0.135 * t) * s, 1.588 + 0.064 * t - 0.01 * t * t, 0.008) for t in np.linspace(0, 1, 6)]
        brows.append(sweep("Braue%d" % s, pts, [0.017, 0.021, 0.022, 0.022, 0.021, 0.017], segs=8, flat=0.55, flat_axis=(0, 1, 0)))
    bm = bmesh.new(); uvl = bm.loops.layers.uv.new("UVMap"); grid = []; nu, nv = 14, 6
    for i in range(nu + 1):
        u = -1 + 2 * i / nu; x = 0.004 + 0.06 * u
        top = 1.418 + 0.011 * max(-u, 0.0) ** 1.6 + 0.003 * u * u - 0.003 * (1 - u * u)
        h = 0.034 * (1 - u * u) ** 0.75 + 0.002
        col = []
        for j in range(nv + 1):
            v = j / nv
            q = bm.verts.new(on(x, top - h * v, 0.003)); col.append((q, ((u + 1) / 2, 1 - v)))
        grid.append(col)
    for i in range(nu):
        for j in range(nv):
            f = bm.faces.new([grid[i][j][0], grid[i + 1][j][0], grid[i + 1][j + 1][0], grid[i][j + 1][0]])
            for l, (_, uvv) in zip(f.loops, (grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1])):
                l[uvl].uv = uvv
    mouth = give(finish("Mund", bm), mouth_m)
    return eyes, brows, mouth

def earpiece():
    """kleine silberne Muschel in der rechten Ohrmuschel; dazu der kurze Stift nach unten (beides starr am Kopf)"""
    A, N = V((-EAR_A.x, EAR_A.y, EAR_A.z)), V((-EAR_N.x, EAR_N.y, EAR_N.z))
    C = side(EAR_P0 + EAR_A * (EAR_RA * 0.7), -1) + N * 0.016
    shell = ellip("Muschel", C, (0.017, 0.015, 0.021), (A, EAR_U, N), segs=(14, 8))
    stem = sweep("Stift", [C - EAR_U * 0.012 + N * 0.004, C - EAR_U * 0.045 + N * 0.008 + A * 0.004], [0.0065, 0.006], segs=8)
    return [shell, stem], C - EAR_U * 0.045 + N * 0.008 + A * 0.004

def ear_cable(start, end, bvh_h, bvh_b):
    """Leitung vom Ohrhörer anliegend hinter dem Kiefer hinab zum rechten hinteren Kragen. Gewichte: oben Kopf, unten Brust,
    dazwischen weich (verformt sich mit wenigen Punkten, wenn der Kopf sich dreht)"""
    pts = [start, start + V((0.008, 0.012, -0.05)), V((-0.205, 0.05, 1.33)), V((-0.15, 0.075, 1.27)), end]
    pts = [p for p in (V(q) for q in pts)]
    line = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        for t in np.linspace(0, 1, 6)[1:]:
            line.append(a.lerp(b, t))
    for _ in range(6):                                                                    # glätten
        line = [line[0]] + [line[i] * 0.5 + (line[i - 1] + line[i + 1]) * 0.25 for i in range(1, len(line) - 1)] + [line[-1]]
    for i in range(1, len(line) - 1):                                                     # Abstand zu Kopf und Hals halten
        for bvh in (bvh_h, bvh_b):
            for _ in range(20):
                q, n, _, d = bvh.find_nearest(line[i])
                if q is None or d >= 0.012 or (line[i] - q).dot(n) < 0:
                    if q is not None and (line[i] - q).dot(n) < 0:
                        line[i] = q + n * 0.012
                    break
                line[i] = q + n * 0.012
    o = sweep("Leitung", line, [0.0055] * len(line), segs=8)
    gh, gn, gc = o.vertex_groups.new(name="Head"), o.vertex_groups.new(name="Neck"), o.vertex_groups.new(name="Chest")
    L = [0.0]
    for a, b in zip(line, line[1:]):
        L.append(L[-1] + (b - a).length)
    for v in o.data.vertices:
        i = min(range(len(line)), key=lambda k: (line[k] - v.co).length); t = L[i] / L[-1]
        wh = 1 - ss(0.3, 0.7, t); wc = ss(0.6, 0.95, t); wn = max(0.0, 1 - wh - wc)
        for g, w in ((gh, wh), (gn, wn), (gc, wc)):
            if w > 0.002:
                g.add([v.index], w, 'REPLACE')
    return o, line

# ---------------------------------------------------------------- Jacke

def open_width(z):
    """halbe Breite der Öffnung vorn: oben ein V bis zum Knopf, darunter weichen die Vorderkanten zum Saum auseinander"""
    if z >= BUT_Z:
        return 0.04 + 0.075 * (z - BUT_Z) / (1.25 - BUT_Z)
    t = min((BUT_Z - z) / (BUT_Z - HEM_Z), 1.0)
    return 0.04 + 0.13 * t ** 1.4

def jacket_lift(z):
    """Abstand der Jacke vom Körper: anliegend geschnitten, zum Saum hin nur wenig weiter (hängt nicht wie ein Rock)"""
    return 0.015 + 0.006 * ss(0.95, 0.82, z) + 0.006 * ss(0.8, HEM_Z, z)

def jacket_shell(bvh, na=44):
    """Smokingjacke als eigene Schale über dem Rumpf, vorn offen. Unter der Hüfte fällt sie gerade herab (Schoß), statt
    sich an Becken und Oberschenkel zu legen. grid[j][i] = (Punkt, Richtung)"""
    rows = [(V((0, 0, z)), 0.0) for z in np.linspace(HEM_Z, 1.0, 13)] + [(V((0, 0, 1.0)), math.radians(e)) for e in (8, 15, 22, 29, 36, 43, 49, 54, 58)]
    SKIRT = 0.8
    def cast(O, el, az):
        d = V((math.sin(az) * math.cos(el), -math.cos(az) * math.cos(el), math.sin(el)))
        hit, n, _, _ = bvh.ray_cast(O, d, 3.0)
        if el == 0.0 and O.z < SKIRT:
            ref = bvh.ray_cast(V((0, 0, SKIRT)), d, 3.0)[0]
            r = max((hit - O).length, V((ref.x, ref.y, 0)).length)
            return O + d * r, V((d.x, d.y, 0)).normalized()
        return hit, n
    grid = []
    for j, (O, el) in enumerate(rows):
        lo, hi = 0.0, math.radians(80)
        for _ in range(24):
            mid = (lo + hi) / 2; hit, _ = cast(O, el, mid)
            lo, hi = (mid, hi) if hit.x < open_width(hit.z) else (lo, mid)
        a0 = (lo + hi) / 2; row = []
        for i in range(na):
            hit, n = cast(O, el, a0 + (2 * math.pi - 2 * a0) * i / (na - 1))
            flare = 0.003 * max(0.0, 1 - j / 2.0)
            row.append((hit + n * (jacket_lift(hit.z) + flare), n, hit + n * 0.003))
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

def front_plate(name, outline, bvhs, top=0.011, bot=-0.003, step=0.011):
    """Flaches Teil auf der Jacke (Revers, Taschenklappe, Einstecktuch): Umriss in der Vorderansicht (x, z), alle Punkte
    von vorn auf die Fläche gelegt (erste Fläche in bvhs, die getroffen wird), oben top, unten bot über der Fläche"""
    ring = []
    for a, b in zip(outline, outline[1:] + outline[:1]):
        L = math.hypot(b[0] - a[0], b[1] - a[1]); n = max(1, int(L / (step * 0.6)))
        ring += [(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n) for k in range(n)]
    xs, zs = [p[0] for p in ring], [p[1] for p in ring]
    def inside(x, z):
        c = False
        for (x0, z0), (x1, z1) in zip(ring, ring[1:] + ring[:1]):
            if (z0 > z) != (z1 > z) and x < x0 + (z - z0) * (x1 - x0) / (z1 - z0):
                c = not c
        return c
    pts = list(ring)
    for x in np.arange(min(xs) + step * 0.5, max(xs), step):
        for z in np.arange(min(zs) + step * 0.5, max(zs), step):
            if inside(x, z) and min(math.hypot(x - p[0], z - p[1]) for p in ring) > step * 0.45:
                pts.append((x, z))
    nb = len(ring)
    vs, _, faces, _, _, _ = delaunay_2d_cdt([Vector((x, z)) for x, z in pts], [(k, (k + 1) % nb) for k in range(nb)], [list(range(nb))], 1, 1e-7)
    surf = []
    for v in vs:
        hit = None
        for b in bvhs:
            hit, nn, _, _ = b.ray_cast(V((v.x, -1.5, v.y)), V((0, 1, 0)), 3.0)
            if hit is not None:
                break
        if hit is None:
            hit, nn, _, _ = bvhs[-1].find_nearest(V((v.x, -0.3, v.y)))
        surf.append((hit, nn))
    bm = bmesh.new()
    vt = [bm.verts.new(p + n * top) for p, n in surf]; vb = [bm.verts.new(p + n * bot) for p, n in surf]
    edges = {}
    for f in faces:
        bm.faces.new([vt[i] for i in f]); bm.faces.new([vb[i] for i in f[::-1]])
        for a, b in zip(f, f[1:] + f[:1]):
            key = (min(a, b), max(a, b)); edges[key] = edges.get(key, 0) + 1
    for (a, b), cnt in edges.items():
        if cnt == 1:
            bm.faces.new([vt[a], vt[b], vb[b], vb[a]])
    return finish(name, bm)

LAPEL_OUT = [(0.042, BUT_Z), (0.1, 0.955), (0.152, 1.045), (0.2, 1.132), (0.168, 1.117), (0.156, 1.17), (0.132, 1.236)]

def lapel_outline(s):
    inner = [(open_width(z) + 0.002, z) for z in np.linspace(BUT_Z + 0.004, 1.236, 14)]
    pts = inner + LAPEL_OUT[::-1][:-1]
    return [(x * s, z) for x, z in pts] if s > 0 else [(x * s, z) for x, z in pts][::-1]

def jacket_parts(grid, bvh_j, bvh_b):
    """Revers aus Satin mit spitzer Ecke, Kragen am Nacken, Pattentaschen, Brusttasche mit weißem Einstecktuch (links),
    Knopf (rechte Vorderkante). Liefert (Stoff, Satin, Weiß, Dunkel)."""
    cloth, satin, white, dark = [], [], [], []
    top = grid[-1]
    pts, nrm = [], []
    for p, n in top[2:-2]:
        nh = V((n.x, n.y, 0)).normalized(); up = V((0, 0, 1))
        tilt = (nh * math.cos(math.radians(24)) - up * math.sin(math.radians(24))).normalized()
        pts.append(p + nh * 0.004 + up * 0.026); nrm.append(tilt)
    cloth.append(ribbon("Kragen", pts, nrm, 0.03, 0.011, segs=8))
    for s in (1, -1):
        satin.append(front_plate("Revers", lapel_outline(s), [bvh_j, bvh_b], top=0.012, bot=-0.004))
        fl = [(x * s, z) for x, z in rect_pts(0.172, 0.812, 0.062, 0.022, 0.008)]
        cloth.append(front_plate("Klappe", fl if s > 0 else fl[::-1], [bvh_j, bvh_b], top=0.012, bot=-0.004))
    cloth.append(front_plate("Brusttasche", rect_pts(0.172, 1.0, 0.044, 0.008, 0.004), [bvh_j, bvh_b], top=0.008, bot=-0.003))
    white.append(front_plate("Einstecktuch", [(0.132, 1.004), (0.143, 1.032), (0.158, 1.014), (0.176, 1.042), (0.197, 1.01), (0.212, 1.004)],
                             [bvh_j, bvh_b], top=0.012, bot=-0.002, step=0.006))
    hit, n = hit_from(bvh_j, V((-(open_width(BUT_Z) + 0.028), -1.0, BUT_Z)), (0, 1, 0), 0.006)
    dark.append(drum("Knopf", hit, n, 0.016, 0.005, bevel=0.004, n=14))
    return cloth, satin, white, dark

def rect_pts(cx, cz, a, b, r):
    """Umriss (x, z) eines Rechtecks mit runden Ecken um (cx, cz), halbe Seiten a, b"""
    out = []
    for qx, qz, a0 in ((a - r, b - r, 0), (-a + r, b - r, 90), (-a + r, -b + r, 180), (a - r, -b + r, 270)):
        for k in range(4):
            t = math.radians(a0 + 90 * k / 3)
            out.append((cx + qx + r * math.cos(t), cz + qz + r * math.sin(t)))
    return out

def rose(bvh_s):
    """rote Rose am linken Revers: vier breite, schräg nach außen stehende Blütenblätter um eine runde Knospe, unten ein
    kleiner grüner Kelch (keine Mikroblätter)"""
    hit, n, _, _ = bvh_s.ray_cast(V((0.148, -1.5, 1.118)), V((0, 1, 0)), 3.0)
    c = hit + n * 0.006
    u, v, _ = frame_of(n, (0, 0, 1))
    red, green = [], []
    for k in range(4):
        a = math.radians(45 + 90 * k)
        dr = u * math.cos(a) + v * math.sin(a)
        pn = (n * 0.6 + dr * 0.8).normalized(); t = n.cross(dr).normalized(); L = pn.cross(t).normalized()
        red.append(ellip("Bluete", c + dr * 0.021 + n * 0.012, (0.027, 0.023, 0.009), (t, L, pn), segs=(14, 8)))
    red.append(ellip("Knospe", c + n * 0.024, (0.019, 0.019, 0.017), (u, v, n), segs=(14, 9)))
    green.append(ellip("Kelch", c - v * 0.034 + u * 0.012 + n * 0.002, (0.016, 0.011, 0.005), (u, v, n), segs=(10, 6)))
    return red, green

def bow_tie(bvh_b):
    """schwarze Fliege vor dem Hemdkragen: kleiner Knoten, zwei weiche Flügel, außen höher als am Knoten"""
    hit, n = hit_from(bvh_b, V((0, -1.0, COLLAR_Z - 0.02)), (0, 1, 0), 0.0)
    c = hit + V((0, -0.024, 0))
    parts = [("e", c + V((0, -0.006, 0)), (0.022, 0.016, 0.024))]
    for s in (1, -1):
        parts += [("e", c + V((0.05 * s, 0.006, 0)), (0.045, 0.017, 0.028)), ("e", c + V((0.082 * s, 0.016, 0)), (0.024, 0.016, 0.04))]
    wing = to_tris(blob("Fliege", parts, voxel=0.0055, smooth=3), 600)
    knot = ellip("Knoten", c + V((0, -0.012, 0)), (0.02, 0.013, 0.022), segs=(14, 8))
    return [wing, knot]

def belt(bvh_b):
    """schwarzer Gürtel (nur vorn, der Rest liegt unter der Jacke) mit silberner Rechteckschnalle"""
    pts, nrm = [], []
    for a in np.linspace(-62, 62, 25):
        d = V((math.sin(math.radians(a)), -math.cos(math.radians(a)), 0))
        hit, n = hit_from(bvh_b, V((0, 0.005, BELT_Z)) + d * 0.6, -d, 0.009)
        pts.append(hit); nrm.append(n)
    leather = [ribbon("Guertel", pts, nrm, 0.02, 0.007, segs=8)]
    c, n = hit_from(bvh_b, V((0, -1.0, BELT_Z)), (0, 1, 0), 0.019)
    u, v, _ = frame_of(n)
    silver = [loop_frame("Schnalle", rect_loop(c, u, v, 0.046, 0.032, 0.008), n, 0.0085, 0.0075),
              sweep("Dorn", [c - u * 0.03, c + u * 0.012], [0.0055, 0.0055], segs=6)]
    return leather, silver

def studs(bvh_b):
    out = []
    for z in (1.12, 1.02, 0.92):
        c, n = hit_from(bvh_b, V((0, -1.0, z)), (0, 1, 0), 0.006)
        out.append(sphere("Niete", tuple(c), 0.011, segs=(10, 6)))
    return out

def sleeve(s):
    """Smokingärmel von der Schulter bis zur Manschette; flaches Ende, aus dem die weiße Manschette schaut"""
    sh, el, wr = side(J["shoulder"], s), side(J["elbow"], s), side(J["wrist"], s)
    d = (wr - el).normalized()
    u = (el - sh).normalized(); mid = sh.lerp(el, 0.5)
    o = blob("Aermel", [("e", sh + V((0.01 * s, 0, -0.02)), (0.094, 0.1, 0.086)), ("c", sh, mid, 0.086), ("c", mid, el, 0.079),
                        ("e", el, (0.079, 0.079, 0.079)), ("c", el, wr - d * 0.08, 0.072),
                        ("e", wr - d * 0.052, (0.075, 0.075, 0.03), V((0, 0, 1)).rotation_difference(d))], voxel=0.009, smooth=6)
    cuff = drum("Manschette", wr - d * 0.008, d, 0.064, 0.026, bevel=0.01, n=24)          # weißer Ring zwischen Ärmel und Hand
    return arm_weights(o, s, width=0.075), cuff

UHR_VORN = float(os.environ.get("UHR_VORN", 50.0))   # Grad, um die das Zifferblatt von außen nach vorn gedreht ist
WATCH = {}                                      # Lage des Zifferblatts (Mitte, Richtung, Halbmesser) für die Bemalung

def watch():
    """Agentenuhr am linken Handgelenk: schwarzes Band unter der Manschette, großes rundes Stahlgehäuse auf der Seite des
    Handrückens, nach vorn gedreht, Krone zur Hand hin; das Zifferblatt leuchtet türkis. Am hängenden Arm schaut sie nach
    vorn außen: von vorn (Menü) gut zu sehen, von hinten oben (Spielkamera) bleibt die Faust frei"""
    wr, el = side(J["wrist"], 1), side(J["elbow"], 1)
    d = (wr - el).normalized()
    out = V((1, 0, 0)); out = (out - d * out.dot(d)).normalized()
    back = d.cross(out); back = back if back.y > 0 else -back
    a = math.radians(UHR_VORN)
    n = (out * math.cos(a) - back * math.sin(a)).normalized()
    c = wr + d * 0.031                                # unter der weißen Manschette, die sichtbar bleibt
    band = drum("Uhrband", c, d, 0.0715, 0.015, bevel=0.006, n=18)
    case = drum("Uhrgehaeuse", c + n * 0.076, n, 0.052, 0.014, bevel=0.007, n=18)
    dial = drum("Uhrblatt", c + n * 0.0915, n, 0.04, 0.003, bevel=0, n=18)
    crown = drum("Uhrkrone", c + n * 0.076 + d * 0.056, d, 0.0105, 0.008, bevel=0.003, n=8)
    WATCH.update(c=c + n * 0.0915, n=n, r=0.04, d=d)
    return [(band, T_DARK), (case, T_SILVER), (dial, T_WATCH), (crown, T_SILVER)]

# Schuh nach der Vorlage (linker Fuß, x = Knöchel): breiter schwarzer Halbschuh mit hoher runder Kappe. Unten die Laufsohle
# mit Absatz (unter dem Fußgewölbe ausgespart), darüber der Rahmen als schmaler Rand rundum, darauf das Leder als eine
# glatte Form, die leicht über den Rahmen quillt; über dem Rist drei Schnürsenkel
SHOE_O = dict(cy=-0.078, wf=0.146, lf=0.226, wb=0.132, lb=0.214)       # Umriss des Rahmens von oben
WELT_Z = (0.029, 0.05)                                                 # Rahmen: von hier bis zur Oberkante der Sohle
ARCH_Y = (-0.022, -0.008, 0.036, 0.05)                                 # hier ist die Laufsohle ausgespart, dahinter steht der Absatz
SHOE_X = 0.208                                                         # Mitte des Schuhs (links), unter dem Hosenumschlag
SHOE_ROT = 7.0                                                         # die Spitze zeigt eine Spur nach außen

def _outline_normals(outline, c):
    n = len(outline); nrm = []
    for i in range(n):
        t = outline[(i + 1) % n] - outline[i - 1]; t.z = 0; t.normalize()
        nn = V((t.y, -t.x, 0.0))
        nrm.append(nn if nn.dot(outline[i] - c) > 0 else -nn)
    return nrm

def shoe_sole(x, n=44):
    """Sohle aus einem Stück: Laufsohle mit weich gerundeter Unterkante und Absatz, darüber steht der Rahmen als schmaler,
    sauberer Rand rundum vor (Kanten weich gebrochen)"""
    o_ = SHOE_O; outline = sole_outline(x, o_["cy"], o_["wf"], o_["lf"], o_["wb"], o_["lb"], n=n)
    c = V((x, o_["cy"], 0.0)); nrm = _outline_normals(outline, c)
    arch = [smoothstep(ARCH_Y[0], ARCH_Y[1], p.y) * (1.0 - smoothstep(ARCH_Y[2], ARCH_Y[3], p.y)) for p in outline]
    za = WELT_Z[0] - 0.007                                             # so hoch ist die Aussparung unter dem Gewölbe
    prof = [(0.0, 0.026, True), (0.003, 0.018, True), (0.009, 0.0135, True), (WELT_Z[0] - 0.004, 0.0125, True),     # Laufsohle
            (WELT_Z[0], 0.0035, False), (WELT_Z[0] + 0.004, 0.0, False), (WELT_Z[1] - 0.005, 0.0, False), (WELT_Z[1], 0.0045, False)]
    bm = bmesh.new(); rings = []
    for z, ins, tread in prof:
        ring = []
        for i, p in enumerate(outline):
            zz = z + (za - z) * arch[i] if tread and z < za else z
            ring.append(bm.verts.new(V((p.x, p.y, zz)) - nrm[i] * ins))
        rings.append(ring)
    # Unterseite: jede Randecke läuft quer zur Mittellinie (nicht zu einem Mittelpunkt), so geht die Aussparung unter dem
    # Fußgewölbe über die ganze Breite und der Absatz ist von der Seite zu sehen
    spine = [bm.verts.new(V((x, v.co.y, v.co.z))) for v in rings[0]]
    top = bm.verts.new(c + V((0, 0, WELT_Z[1])))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([spine[i], spine[j], rings[0][j], rings[0][i]]); bm.faces.new([top, rings[-1][i], rings[-1][j]])
        for r0, r1 in zip(rings, rings[1:]):
            bm.faces.new([r0[i], r0[j], r1[j], r1[i]])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.0004)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish("Sohle", bm)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o

def shoe_upper(x, ns=28):
    """Leder als eine glatte Form: unten folgt es dem Rahmen (rundum bleibt ein schmaler Rand frei) und quillt leicht
    darüber, vorn die hohe runde Kappe, dahinter steigt der Rist zum Knöchel, hinten eine runde, fast senkrechte Ferse;
    oben endet es verdeckt im Hosenumschlag"""
    o_ = SHOE_O; yf0, yb0 = o_["cy"] - o_["lf"], o_["cy"] + o_["lb"]
    keys = [  # Höhe, halbe Breite vorn/hinten, Vorderkante, Hinterkante, Mitte, Rundung
        (WELT_Z[1] - 0.004, o_["wf"] - 0.012, o_["wb"] - 0.011, yf0 + 0.012, yb0 - 0.011, o_["cy"], 2.6),
        (0.064, o_["wf"] - 0.0075, o_["wb"] - 0.0075, yf0 + 0.0075, yb0 - 0.0075, o_["cy"], 2.6),
        (0.084, o_["wf"] - 0.007, o_["wb"] - 0.007, yf0 + 0.008, yb0 - 0.007, -0.076, 2.6),
        (0.108, 0.137, 0.124, -0.288, 0.129, -0.07, 2.55),
        (0.130, 0.132, 0.121, -0.274, 0.127, -0.056, 2.45),
        (0.149, 0.124, 0.117, -0.244, 0.124, -0.038, 2.35),
        (0.165, 0.115, 0.112, -0.192, 0.121, -0.018, 2.25),
        (0.179, 0.107, 0.107, -0.136, 0.118, -0.002, 2.15),
        (0.194, 0.101, 0.103, -0.094, 0.115, 0.006, 2.05),
        (CUFF_Z[0] + 0.03, 0.098, 0.099, -0.088, 0.112, 0.01, 2.0)]
    K = np.array(keys); zs = np.concatenate([np.linspace(K[0, 0], K[2, 0], 5), np.linspace(K[2, 0], K[-2, 0], 12)[1:], [K[-1, 0]]])
    col = [np.interp(zs, K[:, 0], K[:, j]) for j in range(1, 7)]
    for a in col:                                        # Knicke zwischen den Stützstellen glätten
        for _ in range(2):
            a[2:-2] = 0.25 * a[1:-3] + 0.5 * a[2:-2] + 0.25 * a[3:-1]
    wf, wb, yf, yb, yc, ex = col
    bm = bmesh.new(); rings = []
    for i, z in enumerate(zs):
        ring = []
        for k in range(ns):
            th = 2 * math.pi * k / ns; sx, cy_ = math.sin(th), -math.cos(th)
            fr = 1 - smoothstep(-0.35, 0.35, cy_)                     # 1 vorn, 0 hinten
            e = min(ex[i], 2.08) + (ex[i] - min(ex[i], 2.08)) * fr      # die Ferse ist runder als die Fußspitze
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
    o = finish("Schuh", bm)
    for p in o.data.polygons:
        p.use_smooth = True
    return o

def shoe_laces(x, up_):
    """Schnürung über dem Rist: vier flache Senkel quer, die der Wölbung des Leders folgen und zum Knöchel hin länger werden"""
    bvh = BVHTree.FromObject(up_, bpy.context.evaluated_depsgraph_get())
    out = []
    for y, hl in ((-0.2, 0.04), (-0.172, 0.045), (-0.144, 0.049), (-0.117, 0.052)):
        pts, nrm = [], []
        for u in np.linspace(-hl, hl, 9):
            hit, n = hit_from(bvh, V((x + u, y, 1.0)), (0, 0, -1), 0.0)
            pts.append(hit - n * 0.001); nrm.append(n)
        out.append(ribbon("Senkel", pts, nrm, 0.0085, 0.0055, segs=6))
    return out

def shoe(s):
    """breiter schwarzer Halbschuh nach der Vorlage: hohe runde Kappe, Schnürung, Rahmenrand und Absatz"""
    x = SHOE_X
    up_ = shoe_upper(x)
    out = [up_, shoe_sole(x)] + shoe_laces(x, up_)
    M = Matrix.Translation((x, 0, 0)) @ Matrix.Rotation(math.radians(SHOE_ROT), 4, 'Z') @ Matrix.Translation((-x, 0, 0))
    for o in out:
        o.data.transform(M); o.data.update()
    if s < 0:
        out = [mirror_x(o) for o in out]
    return out

# Hosenumschlag: flaches Band, das waagerecht auf dem Schuh aufsitzt
CUFF_C = (0.2, 0.002)                                                 # Mitte (links), hier fällt das Hosenbein hinein
CUFF_Z = (0.192, 0.252)
CUFF_R = 0.129                                                        # außen; das Hosenbein hat 0,119

def pants_cuff(s, ns=36):
    """Hosenumschlag wie in der Vorlage: ein flaches, schmales Band mit feiner Stufe zum Hosenbein, kein Wulst. Die Kanten
    sind nur leicht gebrochen, die Unterkante schließt innen dicht über dem Schuh, die Oberkante verschwindet im Bein."""
    prof = rounded_profile([(0.097, CUFF_Z[0]), (CUFF_R - 0.0015, CUFF_Z[0]), (CUFF_R, CUFF_Z[1]), (0.108, CUFF_Z[1] + 0.002)],
                           [0.003, 0.0075, 0.006, 0.003], n=4)
    bm = bmesh.new(); rings = []
    for k in range(ns):
        a = 2 * math.pi * k / ns
        rings.append([bm.verts.new(V((CUFF_C[0] + r * math.sin(a), CUFF_C[1] + r * math.cos(a), z))) for r, z in prof])
    m = len(prof)
    for k in range(ns):
        r0, r1 = rings[k], rings[(k + 1) % ns]
        for i in range(m):
            bm.faces.new([r0[i], r1[i], r1[(i + 1) % m], r0[(i + 1) % m]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish("Umschlag", bm)
    for p in o.data.polygons:
        p.use_smooth = True
    return [o if s > 0 else mirror_x(o)]

# ---------------------------------------------------------------- Dreiecks-Budget

# Wie Jaspa, Nerd und Biker: im Skript auf das Maß der Premium-Helden gebracht. Die Pistole bekommt WEAPON_TRIS.
TRI_BUDGET = 15900
WEAPON_TRIS = 1500
TRI_WEIGHT = {"Kopf_Netz": 1.8, "Haare": 1.3, "Hand.R_Netz": 1.3, "Handteil_Netz": 1.3, "Finger": 1.2, "Daumen": 1.2, "Ohr": 1.2,
              "Manschette": 2.2, "Umschlag": 2.4, "Revers": 1.5, "Fliege_Netz": 1.5, "Kragen": 1.6, "Schnalle": 2.0, "Sohle": 1.6, "Schuh": 1.5,
              "Leitung": 2.0}
TRI_KEEP = ("Braue", "Bluete", "Knospe", "Kelch", "Muschel", "Stift", "Niete", "Knopf", "Dorn", "Knoten", "Kimme", "Korn",
            "Abzug", "Lauf", "Einstecktuch", "Uhr", "Senkel")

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

# ---------------------------------------------------------------- Pistole

# im eigenen Maß: x nach rechts (Schützensicht), y nach vorn = Schussrichtung, z nach oben; Ursprung im Rahmen über dem Griff
PS = 1.2                                        # Pistole etwas größer als zuerst gebaut (aus der Spielkamera besser lesbar)
GRIP_C = V((0.0, -0.045, -0.1)) * PS            # Mitte des Griffs
GRIP_TILT = 16.0                                # Griff nach hinten geneigt
GRIP_HALF = tuple(v * PS for v in (0.031, 0.045, 0.09))
SLIDE_C = V((0.0, 0.075, 0.04)) * PS
MUZZLE_L = V((0.0, 0.29, 0.04)) * PS

def pistol_parts():
    """Kompakte stilisierte Pistole aus wenigen großen dunkelgrauen Teilen: Schlitten, Rahmen, geneigter Griff, Abzugsbügel
    mit Abzug, hellere runde Mündung, Kimme und Korn. Der Schlitten ist getrennt (fährt beim Schuss zurück)."""
    P = {"gun": [], "light": [], "dark": [], "slide": []}
    P["slide"] += [rounded_box("Schlitten", (0, 0.075, 0.04), (0.034, 0.18, 0.038), 0.014),
                   rounded_box("Kimme", (0, -0.088, 0.083), (0.02, 0.008, 0.008), 0.004, segs=2),
                   rounded_box("Korn", (0, 0.236, 0.082), (0.006, 0.008, 0.007), 0.003, segs=2)]
    P["gun"] += [rounded_box("Rahmen", (0, 0.1, -0.012), (0.03, 0.12, 0.024), 0.012),
                 rounded_box("Griff", (0, -0.045, -0.1), (0.031, 0.045, 0.09), 0.018, Euler((math.radians(-GRIP_TILT), 0, 0))),
                 torus("Buegel", (0, 0.047, -0.052), (1, 0, 0), 0.032, 0.0085, n=16, m=6),
                 rounded_box("Abzug", (0, 0.04, -0.048), (0.007, 0.008, 0.02), 0.004, segs=2)]
    P["light"].append(drum("Muendung", (0, 0.262, 0.04), (0, 1, 0), 0.027, 0.014, bevel=0.005, n=18))
    P["dark"].append(drum("Lauf", (0, 0.278, 0.04), (0, 1, 0), 0.013, 0.004, bevel=0.0, n=12))
    for parts in P.values():                                                     # alles im Maß PS (Griffmitte usw. oben)
        for o in parts:
            o.data.transform(Matrix.Scale(PS, 4)); o.data.update()
    return P

# ---------------------------------------------------------------- Haltung

AIM_GC = V((-0.46, -0.36, 1.22))                # Griffmitte im Anschlag: rechts vorn auf Schulterhöhe, aus der Spielkamera
AIM_YAW, AIM_PITCH = 6.0, 3.0                   # neben dem großen Kopf zu sehen; Mündung eine Spur nach innen und oben
AIM_KW = dict(twist=8.0, lean=2.0)              # rechte Schulter etwas vor, Oberkörper leicht vorgeneigt
MENU_GC = V((-0.5, -0.17, 1.21))                # Menü: Pistole neben dem Kopf hochgehalten, Lauf nach oben
HAND_FRAMES_REST = {}
LINKS = os.environ.get("LINKS", "haengend")           # Haltung des linken Arms im Kampf
_env3 = lambda k, d: tuple(float(x) for x in os.environ[k].split(",")) if os.environ.get(k) else d
GUARD_WR = _env3("GUARD_WR", (0.45, -0.2, 0.9))    # linkes Handgelenk im Kampf
GUARD_F = _env3("GUARD_F", (-0.1, -1.0, 0.12))   # Finger (Faust) zeigen nach vorn
GUARD_B = _env3("GUARD_B", (0.64, 0.0, 0.77))      # Handrücken nach oben außen
UHR_ZIEL = _env3("UHR_ZIEL", (0.34, -1.0, -0.04))  # Bewegung „Watch“: Richtung des gestreckten linken Arms (nach vorn, etwas nach außen, damit die Uhr aus der Spielkamera neben dem Kopf zu sehen ist)
UHR_RUECKEN = _env3("UHR_RUECKEN", (0.5, 0.0, 0.87))   # Handrücken dabei: nach oben außen

def weapon_at(gc, yaw=AIM_YAW, pitch=AIM_PITCH, roll=0.0):
    """Lage der Pistole (eigenes Maß -> Welt), so gesetzt, dass die Griffmitte bei gc liegt"""
    R = Matrix.Rotation(math.radians(180 + yaw), 3, 'Z') @ Matrix.Rotation(math.radians(pitch), 3, 'X') @ Matrix.Rotation(math.radians(roll), 3, 'Y')
    M = R.to_4x4(); M.translation = V(gc) - R @ GRIP_C
    return M

def grip_target(M):
    """Handgelenk und Handrichtung für die Pistole in Lage M: Handrücken außen, Finger umschließen den Griff vorn,
    Zeigefinger oben am Abzugsbügel, Daumen auf der anderen Seite"""
    R3 = M.to_3x3(); k = HAND_K
    gc = M @ GRIP_C
    F = (R3 @ V((0, math.cos(math.radians(GRIP_TILT)), -math.sin(math.radians(GRIP_TILT))))).normalized()
    B = (R3 @ V((1, 0, 0))).normalized()
    wr = gc - F * (0.08 * k) + B * (0.034 * k + GRIP_HALF[0])
    return wr, F, B

def pose_base(arm, breathe=0.0, lean=0.0, twist=0.0, hop=0.0, sway=0.0, nod=0.0, look=0.0, tilt=0.0, shoulder=0.0):
    reset_pose(arm)
    move_world(arm, "Root", (0, 0, hop))
    rot_world(arm, "Spine", (1, 0, 0), 1 + lean); rot_world(arm, "Chest", (1, 0, 0), 1 + breathe + lean * 0.5)
    rot_world(arm, "Spine", (0, 0, 1), twist * 0.45); rot_world(arm, "Chest", (0, 0, 1), twist * 0.55)
    rot_world(arm, "Spine", (0, 1, 0), sway)                       # kleine Gewichtsverlagerung, die Füße bleiben stehen
    rot_world(arm, "Neck", (0, 0, 1), look * 0.4 - twist * 0.45); rot_world(arm, "Head", (0, 0, 1), look * 0.6 - twist * 0.45)
    rot_world(arm, "Neck", (1, 0, 0), -1 + nod * 0.4); rot_world(arm, "Head", (1, 0, 0), -2 + nod * 0.6)
    rot_world(arm, "Head", (0, 1, 0), tilt)
    rot_world(arm, "Shoulder.R", (0, 0, 1), -5.0 * shoulder)       # Rückstoß: die rechte Schulter weicht zurück
    update()

def left_relaxed(arm, swing=0.0):
    """linke Faust hängt locker neben der Hüfte, Knöchel nach vorn; ein Stück vom Körper weg, damit sie von hinten oben
    (Spielkamera) frei neben der Jacke zu sehen ist"""
    reach(arm, ".L", V((0.41, -0.07 + 0.03 * swing, 0.69)), (0.4, 0.6, -0.1))
    turn_hand(arm, ".L", V((0.08, -0.22 + 0.05 * swing, -1.0)), V((1.0, -0.15, 0.05)))

def left_guard(arm):
    """Variante für den Kampf (LINKS=angewinkelt, nicht der Standard): linker Unterarm angewinkelt nach vorn, die Faust neben der Hüfte vor dem Körper, Handrücken und Uhr nach oben
    außen. So sind Faust und Zifferblatt aus der Spielkamera (von hinten oben) zu sehen"""
    reach(arm, ".L", V(GUARD_WR), (0.5, 0.8, -0.3))
    turn_hand(arm, ".L", V(GUARD_F), V(GUARD_B))

def aim_pose(arm, M=None, **kw):
    """Anschlag: rechter Arm streckt die Pistole nach vorn, die linke Faust hängt locker (LINKS=angewinkelt: vor der Hüfte)"""
    pose_base(arm, **kw)
    M = M if M is not None else weapon_at(AIM_GC)
    wr, F, B = grip_target(M)
    reach(arm, ".R", wr, (-0.6, 0.45, -0.65)); turn_hand(arm, ".R", F, B)
    (left_guard if LINKS == "angewinkelt" else left_relaxed)(arm)
    return M

def reach_report(arm, M):
    wr, _, _ = grip_target(M)
    a = arm.data.bones["UpperArm.R"].length + arm.data.bones["ForeArm.R"].length
    return ".R %.2f" % ((wr - bone_head(arm, "UpperArm.R")).length / a)

def rest_of(arm, M):
    """Ruhelage (an Hand.R starr) eines Teils, das in der jetzigen Haltung bei M liegt"""
    B0 = arm.data.bones["Hand.R"].matrix_local; Bp = arm.pose.bones["Hand.R"].matrix
    return B0 @ Bp.inverted() @ M

# ---------------------------------------------------------------- Ablauf

def flat_materials(g):
    tags = np.rint(part_tags(g)).astype(int)
    g.data.materials.clear()
    order = sorted(FLAT)
    for t in order:
        g.data.materials.append(look("F%d" % t, FLAT[t], rough=0.55 if t not in (T_SILVER,) else 0.35, metal=0.6 if t == T_SILVER else 0.0))
    for p in g.data.polygons:
        p.material_index = order.index(tags[p.vertices[0]]) if tags[p.vertices[0]] in FLAT else 0

def build(out):
    form = STUFE == "form"
    body = to_tris(body_shape(), 4200); head = to_tris(head_shape(), 2600); hair = to_tris(hair_shape(), 7000)
    dg = bpy.context.evaluated_depsgraph_get()
    bvh_b = BVHTree.FromObject(body, dg); bvh_h = BVHTree.FromObject(head, dg)
    arm = biped(J)
    mark(body, T_SUIT, G_BODY)
    auto_bind(body, arm, {"Hips", "Spine", "Chest", "Neck"} | {b + s for b in ("UpLeg", "Leg", "Foot") for s in (".L", ".R")})
    parts = [body, mark(head, T_SKIN, G_HEAD, "Head"), mark(hair, T_HAIR, G_HEAD, "Head")]
    parts += [mark(ear(sg), T_SKIN, G_HEAD, "Head") for sg in (1, -1)]
    eye_m, mouth_m = eye_material(), mouth_material()
    eyes, brows, mouth = face_parts(bvh_h, eye_m, mouth_m)
    parts += [mark(o, T_BROW, G_HEAD, "Head") for o in brows]
    ep, cable_start = earpiece()
    parts += [mark(o, T_SILVER, G_HEAD, "Head") for o in ep]
    # Jacke und was darauf liegt: bewegt sich mit dem Rumpf
    follow = []
    shell, grid = jacket_shell(bvh_b)
    bvh_j = BVHTree.FromObject(shell, bpy.context.evaluated_depsgraph_get())
    follow.append((shell, T_JACKET))
    jc, js, jw, jd = jacket_parts(grid, bvh_j, bvh_b)
    follow += [(o, T_JACKET) for o in jc] + [(o, T_SATIN) for o in js] + [(o, T_SHIRT) for o in jw] + [(o, T_DARK) for o in jd]
    bvh_s = BVHTree.FromObject(js[0], bpy.context.evaluated_depsgraph_get())
    red, green = rose(bvh_s)
    follow += [(o, T_ROSE) for o in red] + [(o, T_LEAF) for o in green]
    follow += [(o, T_TIE) for o in bow_tie(bvh_b)]
    follow.append((drum("Hemdkragen", V((0, 0.01, COLLAR_Z)), (0, 0.2, 1), 0.088, 0.026, bevel=0.01, n=28), T_SHIRT))
    bl, bs = belt(bvh_b)
    follow += [(o, T_BELT) for o in bl] + [(o, T_SILVER) for o in bs] + [(o, T_SILVER) for o in studs(bvh_b)]
    # Leitung des Ohrhörers: endet am rechten hinteren Kragen
    back = min(grid[-1], key=lambda pn: (pn[0] - V((-0.11, 0.09, 1.2))).length)[0]
    cable, cable_line = ear_cable(cable_start, back + V((0.0, -0.006, 0.0)), bvh_h, bvh_b)
    for o, t in follow:
        mark(o, t, G_BODY); copy_weights(o, body); parts.append(o)
    parts.append(mark(cable, T_CABLE, G_BODY))
    for s, sfx in ((1, ".L"), (-1, ".R")):
        sl, cuff = sleeve(s)
        parts += [mark(to_tris(sl, 900), T_JACKET, G_BODY), mark(cuff, T_SHIRT, G_BODY, "ForeArm" + sfx)]
        if s > 0:
            parts += [mark(o, t, G_BODY, "ForeArm" + sfx) for o, t in watch()]
        sh = shoe(s)
        parts += [mark(sh[0], T_SHOE, G_BODY, "Foot" + sfx), mark(sh[1], T_SOLE, G_BODY, "Foot" + sfx)]
        parts += [mark(o, T_SHOE, G_BODY, "Foot" + sfx) for o in sh[2:]]
        parts += [mark(o, T_SUIT, G_BODY, "Leg" + sfx) for o in pants_cuff(s)]
    # Hände: rechts um den Griff geschlossen (Zeigefinger am Abzug), links eine Faust wie in der Vorlage
    for s, sfx in ((-1, ".R"), (1, ".L")):
        wr, el = side(J["wrist"], s), side(J["elbow"], s)
        Y = (wr - el).normalized()
        X = V((0, -1, 0)) if s > 0 else V((0, 1, 0))
        Z = X.cross(Y).normalized(); X = Y.cross(Z)
        HAND_FRAMES[sfx] = Matrix((X, Y, Z)).transposed()
        grp = G_HANDL if s > 0 else G_HANDR
        if s < 0:
            hs = [to_tris(hand_mesh("Hand.R", HAND_K, (0.58, 0.9, 0.93, 0.95), thumb=0.5), 1100)]
        else:
            palm, fingers, thumb = fist_parts(HAND_K); hs = [to_tris(palm, 520), thumb] + fingers
        for h in hs:
            if s > 0:
                mirror_x(h)
            place(h, wr - Y * 0.012, X, Y, Z)
            parts.append(mark(h, T_SKIN, grp, "Hand" + sfx))
    if os.environ.get("TEILE"):
        cnt = {}
        for o in parts:
            key = o.name.rstrip(".0123456789-")
            cnt[key] = cnt.get(key, 0) + tri_count(o)
        print("TEILE", sorted(cnt.items(), key=lambda kv: -kv[1]))
    budget(parts, TRI_BUDGET - WEAPON_TRIS - sum(tri_count(o) for o in eyes + [mouth]))
    g = join_parts(parts, "Agent")
    # Pistole: im Anschlag bauen und in die Ruhelage der rechten Hand zurückrechnen (hängt starr an ihr)
    bpy.context.scene.render.fps = FPS
    reset_pose(arm)
    M = aim_pose(arm, **AIM_KW)
    print("STRECKUNG", reach_report(arm, M))
    rest = rest_of(arm, M)
    W = pistol_parts()
    wparts = []
    for key, t in (("gun", T_GUN), ("light", T_GUNLIGHT), ("dark", T_DARK), ("slide", T_GUN)):
        for o in W[key]:
            o.data.transform(rest); o.data.update()
            wparts.append((o, t, "Schlitten" if key == "slide" else "Hand.R"))
    reset_pose(arm)
    R3 = rest.to_3x3()
    rail = (R3 @ V((0, 1, 0))).normalized()
    sc = rest @ SLIDE_C
    add_bones(arm, [("Schlitten", sc, sc + rail * 0.05, "Hand.R")])
    for o, t, bone in wparts:
        mark(o, t, G_WEAPON, bone)
    budget([o for o, _, _ in wparts], WEAPON_TRIS, floor=48)
    if os.environ.get("TEILE"):
        print("WAFFE", sum(tri_count(o) for o, _, _ in wparts), sorted(((o.name, tri_count(o)) for o, _, _ in wparts), key=lambda kv: -kv[1])[:12])
    wobj = join_parts([o for o, _, _ in wparts], "Pistole")
    for o in (g, wobj):
        for p in o.data.polygons:
            p.use_smooth = True
    if form:
        flat_materials(g); flat_materials(wobj)
        g = join_parts([g, wobj], "Agent")
    else:
        ao = np.concatenate([vertex_ao(g, rays=16, dist=0.26), vertex_ao(wobj, rays=12, dist=0.1)])
        g = join_parts([g, wobj], "Agent")
        g.data.materials.clear()
        g.data.materials.append(image_material("Agent", int(os.environ.get("TEXTUR", "2048")), color=(0.2, 0.19, 0.24), rough=0.66))
        bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
        bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(34), island_margin=0.004); bpy.ops.object.mode_set(mode='OBJECT')
        paint(g, ao, rest, M)
        split_materials(g)
    g = join_parts([g] + [mark(o, T_EYE, G_HEAD, "Head") for o in eyes] + [mark(mouth, T_MOUTHD, G_HEAD, "Head")], "Agent")
    g.parent = arm; md = g.modifiers.new("Armature", 'ARMATURE'); md.object = arm
    animate(arm)
    reset_pose(arm)
    add_muzzle_dir(arm, "Hand.R", rest @ MUZZLE_L, R3 @ V((0, 1, 0)), R3 @ V((0, 0, 1)))
    # Knoten „Watch“ am Zifferblatt: von hier gehen Laser (Zugriff) und Betäubungspfeil (Agentenuhr) aus; +Y zeigt den Unterarm entlang zur Hand
    wn = add_muzzle_dir(arm, "ForeArm.L", WATCH["c"] + WATCH["n"] * 0.012, WATCH["d"], WATCH["n"]); wn.name = "Watch"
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

def animate(arm):
    S = lambda t, ph=0.0: math.sin((t - ph) * 2 * math.pi)
    def aim(recoil=0.0, slide=0.0, **kw):
        M = weapon_at(AIM_GC + V((0.0, 0.05 * recoil, 0.022 * recoil)), AIM_YAW, AIM_PITCH + 16.0 * recoil)
        aim_pose(arm, M, lean=AIM_KW["lean"] - 3.0 * recoil + kw.pop("lean", 0.0), twist=AIM_KW["twist"] - 3.0 * recoil + kw.pop("twist", 0.0),
                 shoulder=recoil, **kw)
        arm.pose.bones["Schlitten"].location = (0, -0.045 * slide, 0)
    def menu(breathe=0.0, sway=0.0, look=0.0):
        pose_base(arm, breathe=breathe, sway=sway, look=look - 4.0, twist=5.0, tilt=-2.0)
        wr, F, B = grip_target(weapon_at(MENU_GC, yaw=-70.0, pitch=82.0))
        reach(arm, ".R", wr, (-0.5, 0.5, -0.7)); turn_hand(arm, ".R", F, B)
        left_relaxed(arm)
        arm.pose.bones["Schlitten"].location = (0, 0, 0)
    idle = [(i * 4, (lambda t=i / 12.0: aim(breathe=1.2 * S(t), sway=0.8 * S(t, 0.2), nod=0.8 * S(t, 0.1)))) for i in range(13)]
    pose = [(i * 6, (lambda t=i / 8.0: menu(breathe=1.0 * S(t), sway=0.5 * S(t, 0.2), look=1.5 * S(t, 0.3)))) for i in range(9)]
    # Schuss (0,4 s): Bild 1 knallt es, der Schlitten fährt zurück, die Pistole schlägt hoch; Hand, Ellbogen und Schulter
    # federn ab, der Oberkörper weicht kurz zurück; ab Bild 7 wieder ruhig, Bild 12 = Bild 0. Die Füße bleiben stehen.
    shoot = [(0, lambda: aim()), (1, lambda: aim(recoil=0.6, slide=1.0)), (2, lambda: aim(recoil=1.0, slide=0.8)),
             (4, lambda: aim(recoil=0.6, slide=0.2)), (7, lambda: aim(recoil=0.22)), (10, lambda: aim(recoil=0.05)), (12, lambda: aim())]
    def cheer(t):
        """Jubel: Pistole lässig neben dem Kopf hoch, die linke Hand rückt die Fliege zurecht, kleines Wippen und Nicken"""
        b = 0.5 + 0.5 * S(t * 2); h = 0.025 * abs(S(t))
        pose_base(arm, hop=h, lean=-2, twist=4, nod=-3 + 2.5 * S(t * 2), tilt=3 * S(t), look=-3)
        wr, F, B = grip_target(weapon_at(MENU_GC + V((0, 0, 0.04 * b + h)), yaw=-70.0, pitch=84.0))
        reach(arm, ".R", wr, (-0.5, 0.5, -0.7)); turn_hand(arm, ".R", F, B)
        reach(arm, ".L", V((0.13, -0.24, 1.08 + h)), (0.6, 0.1, -0.8))
        turn_hand(arm, ".L", V((-0.45 + 0.1 * S(t * 2), -0.2, 1.0)), V((0.35, -1.0, 0.1)))
        arm.pose.bones["Schlitten"].location = (0, 0, 0)
    win = [(i * 6, (lambda t=i / 8.0: cheer(t))) for i in range(9)]
    def watch_out(t):
        """Uhr (Superfähigkeit Zugriff, Talent Agentenuhr; freigegeben 07.12.2026): linker Arm gestreckt nach vorn auf Brusthöhe,
        Faust vorn, Handrücken und Zifferblatt nach oben außen (aus der Spielkamera zu sehen). Die linke Schulter geht vor,
        die Pistole bleibt im Anschlag, etwas zurückgenommen. Haltung zum Halten: das Spiel blendet hinein und heraus und
        dreht die ganze Figur mit dem Laser"""
        M = weapon_at(AIM_GC + V((-0.02, 0.1, -0.03)), AIM_YAW, AIM_PITCH)
        aim_pose(arm, M, lean=AIM_KW["lean"] + 2.0, twist=-8.0, breathe=0.8 * S(t), nod=0.5 * S(t, 0.1))
        sh = bone_head(arm, "UpperArm.L"); ln = arm.data.bones["UpperArm.L"].length + arm.data.bones["ForeArm.L"].length
        reach(arm, ".L", sh + V(UHR_ZIEL).normalized() * (ln * 0.965) + V((0, 0, 0.006 * S(t, 0.15))), (0.7, 0.2, -0.7))
        turn_hand(arm, ".L", V((-0.05, -1.0, -0.06)), V(UHR_RUECKEN))
        arm.pose.bones["Schlitten"].location = (0, 0, 0)
    uhr = [(i * 4, (lambda t=i / 12.0: watch_out(t))) for i in range(13)]
    make_actions(arm, [("Idle", idle), ("Pose", pose), ("Shoot", shoot), ("Victory", win), ("Watch", uhr)])

# ---------------------------------------------------------------- Bemalung

# Farben aus der Vorlage (je dunkel, mittel, hell): Anthrazit mit einer Spur Violett, Satin, Weiß, Haut, Schokoladenbraun
SKIN = ((0.82, 0.5, 0.36), (0.98, 0.74, 0.56), (1.0, 0.87, 0.72))
HAIR = ((0.2, 0.085, 0.055), (0.4, 0.2, 0.13), (0.62, 0.36, 0.25))
SUIT = ((0.09, 0.085, 0.11), (0.21, 0.2, 0.25), (0.37, 0.36, 0.43))
SATIN = ((0.05, 0.05, 0.07), (0.14, 0.13, 0.18), (0.44, 0.43, 0.52))
WHITE = ((0.7, 0.7, 0.76), (0.94, 0.94, 0.96), (1.0, 1.0, 1.0))
TIE = ((0.02, 0.02, 0.03), (0.07, 0.07, 0.09), (0.26, 0.26, 0.31))
SHOE = ((0.025, 0.02, 0.03), (0.09, 0.08, 0.11), (0.3, 0.28, 0.35))
SOLE = ((0.03, 0.028, 0.035), (0.08, 0.075, 0.09), (0.22, 0.21, 0.25))
SILVER = ((0.36, 0.37, 0.41), (0.7, 0.72, 0.76), (0.96, 0.97, 1.0))
ROSE = ((0.45, 0.02, 0.04), (0.86, 0.1, 0.1), (1.0, 0.45, 0.4))
LEAF = ((0.1, 0.28, 0.1), (0.22, 0.52, 0.2), (0.45, 0.74, 0.36))
GUN = ((0.07, 0.07, 0.085), (0.19, 0.19, 0.22), (0.37, 0.37, 0.41))
GUNL = ((0.24, 0.24, 0.27), (0.42, 0.42, 0.46), (0.62, 0.62, 0.67))
BELTC = ((0.02, 0.02, 0.03), (0.08, 0.08, 0.09), (0.24, 0.24, 0.27))

def paint(g, ao, wrest, waim):
    """Comic-Bemalung im Raum: drei Töne je Farbe nach der Lichtrichtung, Verdeckung in den Fugen; dazu wenige gemalte
    Einzelheiten: Bügelfalte und breite Falten der Hose, Mittelnaht mit kurzem Schlitz am Rücken, Glanz auf Revers und
    Schuhen, helle Sohlenkante, Wangenröte, Schlittenrillen und helleres Seitenfeld an der Pistole. Die Pistole wird in
    ihrem eigenen Maß und mit dem Licht aus dem Anschlag bemalt."""
    T = texels(g); P, N, cov = T["P"], T["N"], T["cov"]
    AO = texel_values(T, ao)
    TG = np.rint(texel_values(T, part_tags(g))).astype(int)
    weapon = np.rint(texel_values(T, part_groups(g))).astype(int) == G_WEAPON
    Wi = wrest.inverted(); A = np.array(Wi.to_3x3(), np.float32); t0 = np.array(tuple(Wi.translation), np.float32)
    PL = P @ A.T + t0                                                                  # Lage im Maß der Pistole
    Rn = np.array(waim.to_3x3() @ wrest.to_3x3().inverted(), np.float32)
    N = np.where(weapon[..., None], N @ Rn.T, N)
    x, y, z = P[..., 0], P[..., 1], P[..., 2]; ax = np.abs(x)
    lit = smoothstep(0.05, 0.95, np.clip(N[..., 2] * 0.42 + 0.5 - 0.12 * N[..., 1], 0, 1))
    occ = np.clip(AO * 2.2, 0, 1) ** 0.85
    grp = np.rint(texel_values(T, part_groups(g))).astype(int)
    occ = np.where((grp == G_HANDR) | (grp == G_HANDL), occ * 0.35, occ)                    # Hände hell lassen (Faust, Griff)
    sel = lambda t: ((TG == t) & cov).astype(np.float32)
    col = np.zeros(P.shape, np.float32); em = np.zeros(P.shape, np.float32)
    def lay(mask, c):
        nonlocal col
        col = col * (1 - mask[..., None]) + c * mask[..., None]
    tone = lambda c3, dark, k=0.45: mix(three(c3[0], c3[1], c3[2], lit), dark, k * occ)
    skin = tone(SKIN, (0.62, 0.32, 0.24), 0.4)
    gloss = lambda: smoothstep(0.62, 0.9, N[..., 2] * 0.55 - N[..., 1] * 0.45 + 0.25) * smoothstep(0.4, 0.8, lit)
    # ---- Rumpf: Hemd oben, Hals, Hose unten
    bd = sel(T_SUIT) * (~weapon).astype(np.float32)
    rxy = np.hypot(x, y - 0.01)
    body_mask = np.zeros_like(bd)
    neck = ((z > 1.2) & (rxy < 0.095)).astype(np.float32)
    shirt = ((z > BELT_Z) & (z <= 1.2)).astype(np.float32)
    sc = tone(WHITE, (0.55, 0.55, 0.62), 0.5)
    sc = mix(sc, WHITE[0], 0.35 * smoothstep(0.004, 0.0015, np.abs(((ax + 0.012) % 0.024) - 0.012)) * (ax < 0.05) * (y < 0))   # feine Biesen
    suit = tone(SUIT, (0.04, 0.035, 0.05), 0.5)
    suit = mix(suit, SUIT[0], 0.28 * smoothstep(0.5, 0.76, fbm3(P * f3((1.0, 1.0, 2.4)), 4.5, 21, 3)))                       # breite weiche Falten
    crease = smoothstep(0.006, 0.0015, np.abs(np.abs(x) - (0.12 + 0.11 * (0.66 - z) / 0.36))) * (N[..., 1] < -0.4) * (z < 0.6)  # Bügelfalte
    pants = mix(suit, SUIT[2], 0.35 * crease)
    back = (N[..., 1] > 0.35) & (ax < 0.12)
    seam = smoothstep(0.005, 0.0015, ax) * back                                                                              # Mittelnaht
    vent = smoothstep(0.008, 0.002, ax) * back * (z < HEM_Z + 0.09)                                                         # kurzer Schlitz
    jk = sel(T_JACKET)
    lay(bd, suit)
    lay(jk, mix(suit, SUIT[0], 0.75 * np.maximum(seam * (z < 1.16), vent)))                                                # Jacke, Ärmel
    lay(bd * (z < BELT_Z - 0.02).astype(np.float32), pants)
    lay(bd * shirt * (rxy < 0.3), sc)
    lay(bd * neck, skin)
    # ---- Haut: Kopf, Ohren, Hände; Wangen leicht gerötet
    sk = sel(T_SKIN)
    blush = smoothstep(0.06, 0.0, np.hypot(ax - 0.14, (z - 1.45) * 1.3)) * (y < -0.1)
    lay(sk, mix(skin, (0.98, 0.5, 0.45), 0.25 * blush))
    hand = ((grp == G_HANDR) | (grp == G_HANDL)) & cov                                         # Hände heller (Vorlage), auch im Schatten
    lay(sk * hand.astype(np.float32), mix(three(SKIN[0], SKIN[1], SKIN[2], 0.5 + 0.5 * lit), (0.62, 0.32, 0.24), 0.4 * occ))
    lay(sel(T_BROW), tone(((0.1, 0.05, 0.03), (0.22, 0.11, 0.07), (0.36, 0.2, 0.13)), (0.06, 0.03, 0.02), 0.3))
    # ---- Haare: Schokoladenbraun, tiefe Fugen zwischen den Strähnen, oben seidiger Glanz
    hc = tone(HAIR, (0.13, 0.05, 0.03), 0.65)
    hc = mix(hc, HAIR[2], 0.4 * smoothstep(0.55, 0.85, lit) * smoothstep(0.55, 0.72, fbm3(P * f3((3.0, 3.0, 1.0)), 9.0, 5, 3)))
    lay(sel(T_HAIR), hc)
    # ---- Jackenteile, Satin, Weiß, Fliege, Gürtel
    lay(sel(T_SATIN), mix(tone(SATIN, (0.02, 0.02, 0.03), 0.45), SATIN[2], 0.45 * gloss()))
    lay(sel(T_SHIRT), tone(WHITE, (0.55, 0.55, 0.62), 0.5))
    lay(sel(T_TIE), mix(tone(TIE, (0.01, 0.01, 0.015), 0.4), TIE[2], 0.4 * gloss()))
    lay(sel(T_BELT), tone(BELTC, (0.01, 0.01, 0.015), 0.4))
    lay(sel(T_DARK), tone(((0.02, 0.02, 0.025), (0.06, 0.06, 0.07), (0.2, 0.2, 0.24)), (0.0, 0.0, 0.0), 0.3))
    # ---- Schuhe: weicher Glanz auf Kappe und Rist, Sohle mit heller Kante oben
    sh = mix(tone(SHOE, (0.01, 0.01, 0.015), 0.4), SHOE[2], 0.55 * gloss())
    # Nähte als feine helle Linien (im Fuß-Maß, die Spitze ist SHOE_ROT nach außen gedreht): quer über die Kappe, hinten
    # an der Ferse senkrecht und als Bogen der Fersenkappe
    ca, sa = math.cos(math.radians(SHOE_ROT)), math.sin(math.radians(SHOE_ROT)); ul = ax - SHOE_X
    fy, fx = y * ca - ul * sa, ul * ca + y * sa
    seam = np.exp(-((fy + 0.214 - 0.25 * fx * fx / 0.14) / 0.0042) ** 2) * (z > 0.058)
    seam = np.maximum(seam, np.exp(-(fx / 0.004) ** 2) * (fy > 0.09) * (z > 0.058))
    seam = np.maximum(seam, np.exp(-((fy - 0.045 - 0.9 * (z - 0.056)) / 0.0042) ** 2) * (z > 0.056) * (z < 0.15) * (fy < 0.1))
    sh = mix(sh, SHOE[2], 0.55 * seam)
    lay(sel(T_SHOE), sh)
    so = tone(SOLE, (0.03, 0.03, 0.04), 0.4)
    so = mix(so, SOLE[2], 0.3 * smoothstep(WELT_Z[0] - 0.002, WELT_Z[0] + 0.004, z) * (np.abs(N[..., 2]) < 0.7))      # Rahmen etwas heller
    lay(sel(T_SOLE), so)
    # ---- Silber, Rose, Leitung
    lay(sel(T_SILVER), tone(SILVER, (0.2, 0.2, 0.24), 0.35))
    lay(sel(T_CABLE), tone(((0.25, 0.26, 0.3), (0.5, 0.52, 0.56), (0.78, 0.8, 0.84)), (0.15, 0.15, 0.18), 0.3))
    rs = sel(T_ROSE); rc = tone(ROSE, (0.3, 0.0, 0.02), 0.6)
    lay(rs, rc); em += rc * (0.08 * rs)[..., None]
    lay(sel(T_LEAF), tone(LEAF, (0.05, 0.15, 0.05), 0.4))
    # ---- Agentenuhr: dunkles Zifferblatt, türkis leuchtender Ring mit Mittelpunkt und zwei Zeigern
    wm = sel(T_WATCH)
    if WATCH:
        wc, wn = np.array(tuple(WATCH["c"]), np.float32), np.array(tuple(WATCH["n"]), np.float32)
        rel = P - wc; flat = rel - (rel @ wn)[..., None] * wn
        r = np.linalg.norm(flat, axis=-1) / WATCH["r"]
        wu = np.cross(wn, np.array((0.0, 0.0, 1.0), np.float32)); wu /= np.linalg.norm(wu); wv = np.cross(wn, wu)
        hu, hv = (flat @ wu) / WATCH["r"], (flat @ wv) / WATCH["r"]
        hands = np.maximum(smoothstep(0.1, 0.04, np.abs(hu)) * (hv > -0.05) * (hv < 0.62), smoothstep(0.1, 0.04, np.abs(hv)) * (hu > -0.05) * (hu < 0.45))
        glow = np.maximum(np.maximum(smoothstep(0.16, 0.06, np.abs(r - 0.8)), smoothstep(0.22, 0.12, r)), hands)
        wcol = mix(np.broadcast_to(np.array((0.02, 0.08, 0.12), np.float32), P.shape), (0.3, 0.95, 1.0), glow)
        lay(wm, wcol); em += wcol * (1.1 * wm * (0.25 + 0.75 * glow))[..., None]
    # ---- Pistole: Schlittenrillen hinten, helleres Seitenfeld, Griff mit feinem Raster
    gun = tone(GUN, (0.03, 0.03, 0.04), 0.45)
    px, py, pz = PL[..., 0], PL[..., 1], PL[..., 2]
    serr = smoothstep(0.35, 0.5, 0.5 + 0.5 * np.sin(py * 260.0)) * (py < -0.03) * (py > -0.1) * (pz > 0.02) * (np.abs(N[..., 0]) > 0.5)
    panel = smoothstep(0.006, 0.0, np.maximum(np.abs(py - 0.11) - 0.09, np.abs(pz - 0.04) - 0.018)) * (np.abs(N[..., 0]) > 0.6) * (pz > 0.0)
    grip = smoothstep(0.3, 0.6, np.sin(py * 300) * np.sin(pz * 300)) * (pz < -0.03) * (np.abs(N[..., 0]) > 0.6)
    gun = mix(gun, GUN[0], 0.6 * serr); gun = mix(gun, three(GUNL[0], GUNL[1], GUNL[2], lit), 0.85 * panel); gun = mix(gun, GUN[0], 0.25 * grip)
    lay(sel(T_GUN), gun)
    lay(sel(T_GUNLIGHT), tone(GUNL, (0.12, 0.12, 0.14), 0.4))
    col, T["cov"] = bleed(col, T["cov"])
    finish_paint(T, col, em, strength=1.0)

def split_materials(g):
    """nach der Bemalung: dasselbe Bild, aber Silber metallisch, Satin und Schuhe weich glänzend, Haare seidenmatt,
    Pistole dunkles Metall"""
    base = g.data.materials[0]
    def variant(name, rough, metal=0.0):
        m = base.copy(); m.name = name
        pr = m.node_tree.nodes["Principled BSDF"]; pr.inputs["Roughness"].default_value = rough; pr.inputs["Metallic"].default_value = metal
        g.data.materials.append(m)
        return len(g.data.materials) - 1
    i_metal, i_satin, i_shoe, i_hair, i_gun = variant("Metall", 0.3, 0.7), variant("Satin", 0.34), variant("Glanz", 0.28), variant("Haar", 0.5), variant("Waffe", 0.4, 0.35)
    tags = np.rint(part_tags(g)).astype(int)
    pick = {T_SILVER: i_metal, T_CABLE: i_metal, T_SATIN: i_satin, T_TIE: i_satin, T_SHOE: i_shoe, T_HAIR: i_hair, T_GUN: i_gun,
            T_GUNLIGHT: i_gun, T_DARK: i_gun}
    for p in g.data.polygons:
        p.material_index = pick.get(tags[p.vertices[0]], 0)

if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build(OUT)
    print("FERTIG", OUT)
