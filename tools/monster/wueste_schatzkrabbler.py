# Wüstenwelt 33 „Wickelgruft“, starkes Monster „Schatzkrabbler“ (Gefolge der Mumie; Mockup zur Freigabe, nicht im Spiel).
# Vorlage: Vorlage_Raw/Wueste_Monster_v1/04_schatzkrabbler.png (oben links vorn, oben rechts schräg vorn, unten links
# Seite, unten rechts hinten), 01_uebersicht.png (Größe neben der Mumie), HINWEISE_CLAUDE.txt (Abschnitte zum starken
# Monster: Panzerkäfer, genau vier kurze Beine, Deckel fest, Kopf mittig vorn unter dem Panzer, Stein und Fassung an
# der Truhenschließe, keine Hörner, Stacheln, Fühler oder Arme).
# Aufruf: blender -b -P wueste_schatzkrabbler.py -- wueste_schatzkrabbler <ziel.glb>
#   Spielfassung (unter 9000 Dreiecken): SPIEL=1 blender -b -P wueste_schatzkrabbler.py -- wueste_schatzkrabbler <ziel.glb>
#   danach: blender -b -P tools/modelle_verkleinern.py -- <ziel.glb> wueste_schatzkrabbler_spiel.glb 9000
#   Schnitte auch in der Bewegung zählen: PRUEFEN=1 voranstellen
#         PRUEFEN=1 …  zählt zusätzlich die Schnitte in Bildern aus Walk und Attack (dauert etwa eine Minute)
#
# Aufbau (Maße aus der Vorderansicht der Vorlage: Fußmitten ±205 px = ±0,32 m, also 1 px ≈ 1,55 mm):
# - Skelett und Bewegungen (Walk, Attack) vom Panzerkäfer. Er hat sechs Beinketten; wie beim Schuppenpanzer
#   (tools/monster/schlangennest.py) tragen nur die vorderen und hinteren Ketten ein Bein, die mittleren bleiben leer.
#   Im Ruheskelett werden die vier Beinketten nur verschoben (shift_legs: vordere 6 cm nach hinten, hintere 3 cm nach
#   vorn, alle 2 cm tiefer), damit die Füße wie in der Seitenansicht unter dem Deckelrand stehen und die dicken Beine
#   unter dem Rand Platz haben. Die Drehungen der Clips bleiben unverändert.
# - Deckel: rostrote Kuppel über einem Grundriss aus einer Superellipse (Exponent 3: rund mit vollen Ecken), Profil
#   ebenfalls superelliptisch (steil am Rand, oben flach gewölbt). Darum der goldene Randbeschlag als Ring mit
#   gerundeten Kanten und leicht gewölbter Außenfläche. Zwei breite Goldbänder laufen von vorn über die Kuppel nach
#   hinten: vorn biegen sie über den Rand und laufen über dessen Vorderseite bis zur Unterkante (in der Vorlage die
#   erhabenen Blöcke im Rand), hinten enden sie auf dem Rand. Die Bänder liegen im festen Abstand über Kuppel und Rand;
#   die Kehle zwischen Randoberseite und Kuppel überbrücken sie mit einem Bogen (nur nach außen geglättet).
# - Schließe vorn: rautenförmige Goldfassung mit Mulde und geschliffenem blauem Stein, sitzt vor dem Rand (nicht am
#   Kopf). Hinten ein breites flaches Scharnier: Scharnierblatt unten, darüber drei Scharnierglieder (ohne Mechanik).
# - Rumpf: niedriger, breiter dunkelbrauner Napf unter dem Deckel (oben eben, knapp unter der Deckelunterseite), vorn
#   eine flache dunkle Gesichtsmulde in Visierform mit zwei gelben Leuchtaugen (gerade, schräge Oberkante – grimmig –,
#   runde Unterkante, oranger Leuchtrand).
# - Beine: je ein beiger Kern entlang einer weichen Linie Hüfte → Knick → Fuß, ein runder Fußballen, darüber vier dicke
#   Wickel als Schindeln (der obere Wickel greift über den unteren, untere Lage zuerst gelegt, Innenseite je Richtung
#   mit Strahlen auf die Lage darunter gelegt). Gewichte entlang der Beinlinie: alle Lagen an einer Stelle gehen gleich
#   mit (oben Oberschenkel-, unten Unterschenkelknochen, am Knick weich überblendet), der Fuß starr am Unterschenkel.
# - Alles am Deckel, Rumpf und Gesicht hängt starr am Knochen Body; der Kopfknochen bleibt ohne Gewicht (der Kopf liegt
#   unter dem Deckel, sein Nicken im Angriff würde Gesicht und Rand ineinanderschieben).
# - Lagenregel: vor dem Zusammenfügen zählt layer_report() je Teilepaar die sich schneidenden Flächen
#   (BVHTree.overlap). Gewollt sind nur die Ansätze in ANBAU (Beinkern im Rumpf und im Fuß).
# - Farben je Ecke (tone()/bake_tones() aus kantig.py, auf das Kampflicht abgestimmt), Töne aus den Wüstenbossen:
#   Binden, Gold, Lapis, Rostrot, Dunkelbraun (Ledergürtel der Mumie), gelbe Leuchtaugen als eigenes Material
#   „Krabbler_Augen“ (Stärke im Spiel getrennt einstellbar).
import os, sys, bisect
sys.dont_write_bytecode = True                      # keine .pyc-Dateien im Repo hinterlassen
sys.path.insert(0, "/home/user/Handy-App-Tower-Defense_-No-Name/tools/monster")
from kantig import *
from wuestenbosse_mumie import Spine, overlaps, decimate_to
from mathutils.bvhtree import BVHTree

PRUEFEN = os.environ.get("PRUEFEN", "")
# SPIEL=1 baut dieselbe Figur mit gröberer Teilung als Spielfassung (unter 9000 Dreiecken). Das Werkzeug
# tools/modelle_verkleinern.py schont alle dicht aufliegenden Lagen und kommt beim vollen Modell nur auf rund 20 000.
SPIEL = os.environ.get("SPIEL", "") == "1"

# ---------------------------------------------------------------- Maße (Blender: vorn = −y, oben = +z)
CY = -0.03                    # Mitte des Deckels (y)
PP = 3.0                      # Exponent des Grundrisses (Superellipse)
DA, DB = 0.300, 0.236         # Kuppelfuß: halbe Breite (x) und halbe Länge (y)
G = 0.003                     # Abstand zwischen Lagen
RIM_T_SEITE, RIM_T_VORN = 0.036, 0.030   # Randbeschlag: Stärke nach außen an den Seiten und vorn/hinten (flaches Band)
RIM_FUGEN_X = (0.104, 0.222)  # senkrechte Fugen im Randbeschlag vorn und hinten (neben den Goldbändern); dazu je Seite eine
RIM_FUGE = 0.005              # Breite einer Fuge (Bogenlänge)
Z0, Z1 = 0.245, 0.333         # Unterkante Deckel, Oberkante Rand
ZT = 0.508                    # Scheitel der Kuppel
MP_SEITE, MP_VORN = 3.6, 2.5  # Exponent des Kuppelprofils: quer (von vorn gesehen volle Schultern) und längs (von der
                              # Seite gesehen ein runder Bogen); 2 = Ellipse, größer = steiler am Rand, flacher oben
BAND_X, BAND_HW, BAND_TH = 0.163, 0.045, 0.022   # Goldbänder: Mitte, halbe Breite, Stärke
RUMPF_C = -0.058              # Mitte des Rumpfs (y): vorn bis fast an die Randvorderseite wie in der Seitenansicht
RUMPF_A, RUMPF_B = 0.215, 0.24
RUMPF_Z0, RUMPF_ZE = 0.095, 0.13   # Unterseite, Höhe des breitesten Umfangs
CORE_R = 0.058                # Beinkern
WICKEL_T = 0.025              # Wickelstärke
N_WICKEL = 3                  # Wickel je Bein (drei gleich breite Rollen wie in der Vorlage)
WICKEL_GAP = 0.005            # Fuge zwischen zwei Wickeln (Bogenlänge)
LEG_BOGEN = 0.13              # Radius des Beinbogens (größer als der Wickel: innen keine Falten)
LEG_FALL = 28.0               # Neigung des waagrechten Beinstücks nach unten (Grad)
LEG_FREI = {"F": 0.004, "B": 0.012}   # Abstand des obersten Wickels zum Rumpf (Bogenlänge; hinten schwingen die Beine weiter)
LEG_OUT = -0.03               # Fußballen etwas innerhalb des Fußknochens
FOOT_Z, FOOT_R = 0.06, (0.1, 0.1, 0.06)   # Fußballen: Mitte (Höhe), Halbachsen außen/quer/hoch

LEG_SHIFT = {"F": Vector((0.0, 0.06, -0.03)), "B": Vector((0.05, -0.03, -0.025))}   # x: hintere Beine nach innen (Vorzeichen je Seite)
HIP = {}                      # Hüftpunkte vor dem Verlegen (Anfang der Beinlinie)
HIP_FRAC = 0.0               # Drehpunkt um diesen Anteil zum Knie hin verlegt
LO_ANTEIL = 0.1              # Anteil des Unterschenkelknochens am ganzen Bein
BODY_ANTEIL = 0.45           # Anteil des Körperknochens: dämpft den Beinschwung (der Rest gehört dem Oberschenkel)
PIVOT = {}                   # Drehpunkt je Bein: Achspunkt der obersten Rolle am Rumpf
LEGS = ("FL", "FR", "BL", "BR")
# gewollte Ansätze (Teilnamen-Anfänge): der Beinkern steckt im Rumpf und endet im Fußballen
ANBAU = [("Beinkern", "Rumpf", "Bein wächst aus dem Rumpf"), ("Beinkern", "Fuss", "Kern endet im Fuß")]


def tones():
    return {
        "bandage": tone("Bandage", (0.86, 0.67, 0.53), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.52, 0.34, 0.27)),
        "bandage_hi": tone("Bandage_hell", (0.9, 0.72, 0.58), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.55, 0.37, 0.29)),
        "bandage_lo": tone("Bandage_dunkel", (0.74, 0.55, 0.43), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.45, 0.29, 0.23)),
        "gold": tone("Gold", (0.95, 0.66, 0.16), kind="metall", var=0.03, edge=0.2, ao=0.35, shade=(0.6, 0.34, 0.06)),
        "stein": tone("Stein", (0.15, 0.42, 0.96), kind="glanz", var=0.06, edge=0.3, ao=0.2, shade=(0.05, 0.16, 0.5)),
        "rot": tone("Truhe", (0.75, 0.29, 0.24), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.42, 0.12, 0.09)),
        "rumpf": tone("Rumpf", (0.5, 0.3, 0.18), kind="haut", var=0.03, edge=0.1, ao=0.4, shade=(0.27, 0.14, 0.08)),
        "rumpf_hell": tone("Rumpf_hell", (0.66, 0.42, 0.27), kind="haut", var=0.03, edge=0.1, ao=0.4, shade=(0.36, 0.2, 0.12)),
        "gesicht": tone("Gesicht", (0.25, 0.14, 0.09), kind="haut", var=0.02, edge=0.04, ao=0.3, shade=(0.13, 0.07, 0.05)),
    }


# ---------------------------------------------------------------- Skelett

def shift_legs(arm):
    """vordere und hintere Beinketten im Ruheskelett verschieben (Richtungen bleiben, die Clips passen weiter)"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    for leg in LEGS:
        root = eb["Leg%s_Up" % leg]
        root.use_connect = False
        sh = LEG_SHIFT[leg[0]].copy()
        sh.x = -sh.x if leg[1] == "R" else sh.x          # links (−x) nach innen = +x
        for b in [root] + list(root.children_recursive):
            b.head += sh; b.tail += sh
        # Drehpunkt des Oberschenkels auf seiner eigenen Achse zum Knie hin verlegen (Richtung und Rolle bleiben, die
        # Clips drehen also gleich): so hebt der Laufschwung den obersten Wickel nicht mehr unter den Randbeschlag.
        HIP[leg] = arm.matrix_world @ root.head.copy()
        root.head = root.head.lerp(root.tail, HIP_FRAC)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def pivot_legs(arm):
    """Beinketten im Ruheskelett so verschieben, dass sich jedes Bein um den Achspunkt seiner obersten Rolle am Rumpf
    dreht (Richtungen bleiben, die Clips drehen gleich): so schwingt die oberste Rolle auf der Stelle und stößt weder
    an den Rumpf noch an den Randbeschlag"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    inv = arm.matrix_world.inverted()
    for leg, S in PIVOT.items():
        root = eb["Leg%s_Up" % leg]
        dlt = inv @ S - root.head
        for b in [root] + list(root.children_recursive):
            b.head += dlt; b.tail += dlt
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def BW(arm, n, t=0.0):
    b = arm.data.bones[n]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Netz-Helfer

def grid_mesh(name, rows, close_u=True, close_v=False, cap0=False, cap1=False, smooth=True):
    """Netz aus Reihen gleich vieler Punkte: Flächen zwischen benachbarten Reihen; close_u schließt jede Reihe zum
    Ring, close_v die letzte Reihe an die erste; cap0/cap1 schließen erste/letzte Reihe mit einer Fläche"""
    bm = bmesh.new()
    V = [[bm.verts.new(Vector(p)) for p in r] for r in rows]
    n = len(rows[0])
    nr = len(rows)
    for i in range(nr if close_v else nr - 1):
        a, b = V[i], V[(i + 1) % nr]
        for j in range(n if close_u else n - 1):
            k = (j + 1) % n
            bm.faces.new([a[j], a[k], b[k], b[j]])
    if cap0:
        bm.faces.new(V[0])
    if cap1:
        bm.faces.new(list(reversed(V[-1])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(name, bm, smooth=smooth)


def outward(o):
    """geschlossenes Teil: Flächen nach außen drehen (Vorzeichen des umschlossenen Volumens)"""
    me = o.data
    vol = sum(p.center.dot(p.normal) * p.area for p in me.polygons)
    if vol < 0:
        bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.to_mesh(me); bm.free(); me.update()
    return o


def fan_mesh(name, rows, pole0=None, pole1=None, smooth=True):
    """wie grid_mesh (Ringe), Anfang und Ende mit Polen geschlossen"""
    bm = bmesh.new()
    V = [[bm.verts.new(Vector(p)) for p in r] for r in rows]
    n = len(rows[0])
    for a, b in zip(V, V[1:]):
        for j in range(n):
            k = (j + 1) % n
            bm.faces.new([a[j], a[k], b[k], b[j]])
    for pole, ring in ((pole0, V[0]), (pole1, V[-1])):
        if pole is not None:
            pv = bm.verts.new(Vector(pole))
            for j in range(n):
                bm.faces.new([pv, ring[(j + 1) % n], ring[j]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(name, bm, smooth=smooth)


def rrect(n_side=3, q=5.0, n=28):
    """gerundetes Rechteck im Einheitsquadrat [-1, 1]²: Superellipse mit Exponent q (Umlauf gegen den Uhrzeigersinn)"""
    out = []
    for k in range(n):
        a = 2 * math.pi * (k + 0.5) / n
        c, s = math.cos(a), math.sin(a)
        out.append((math.copysign(abs(c) ** (2 / q), c), math.copysign(abs(s) ** (2 / q), s)))
    return out


# ---------------------------------------------------------------- Grundriss (Superellipse)

def se(t, a=DA, b=DB, p=PP):
    c, s = math.cos(t), math.sin(t)
    return Vector((a * math.copysign(abs(c) ** (2 / p), c), b * math.copysign(abs(s) ** (2 / p), s), 0.0))


def se_n(t, a=DA, b=DB, p=PP):
    """Flächenrichtung (nach außen) der Superellipse am Parameter t"""
    P = se(t, a, b, p)
    g = Vector((p * abs(P.x) ** (p - 1) * math.copysign(1, P.x) / a ** p, p * abs(P.y) ** (p - 1) * math.copysign(1, P.y) / b ** p, 0.0))
    if g.length < 1e-9:
        g = Vector((math.cos(t), math.sin(t), 0))
    return g.normalized()


def rim_t(t):
    """Stärke des Randbeschlags am Parameter t (seitlich breiter als vorn und hinten, wie in der Vorlage)"""
    c = math.cos(t) ** 2
    return RIM_T_SEITE * c + RIM_T_VORN * (1 - c)


def mp(t):
    c = math.cos(t) ** 2
    return MP_SEITE * c + MP_VORN * (1 - c)


def plan(t, d=0.0):
    """Punkt im Grundriss: Kuppelfuß am Parameter t, um d nach außen versetzt (Mitte des Deckels bei y = CY)"""
    return se(t) + se_n(t) * d + Vector((0, CY, 0))


NT = 40 if SPIEL else 96
TS = [2 * math.pi * j / NT for j in range(NT)]


def back_curve(extra):
    """Rückseite des Randbeschlags, um extra nach außen versetzt, als Tabelle (x -> Punkt, Richtung) für Teile hinten"""
    pts = []
    for k in range(400):
        t = math.pi * 0.15 + math.pi * 0.7 * k / 399          # y > 0 (hinten)
        pts.append((plan(t, rim_outer_d(t) + extra), se_n(t)))
    pts.sort(key=lambda q: q[0].x)
    xs = [q[0].x for q in pts]

    def at(x):
        i = max(1, min(len(xs) - 1, bisect.bisect_left(xs, x)))
        f = (x - xs[i - 1]) / max(xs[i] - xs[i - 1], 1e-9)
        return pts[i - 1][0].lerp(pts[i][0], f), pts[i - 1][1].lerp(pts[i][1], f).normalized()
    return at





# ---------------------------------------------------------------- Deckel

def dome():
    """rostrote Kuppel: Boden eben bei Z0, Wand senkrecht bis Z1, darüber superelliptisch gewölbt bis ZT"""
    rows = [[plan(t) + Vector((0, 0, Z0)) for t in TS], [plan(t) + Vector((0, 0, Z1)) for t in TS]]
    NK = 8 if SPIEL else 18
    for k in range(1, NK):
        th = (math.pi / 2) * k / NK
        row = []
        for t in TS:
            m = mp(t)
            rho = math.cos(th) ** (2 / m); zeta = math.sin(th) ** (2 / m)
            row.append((plan(t) - Vector((0, CY, 0))) * rho + Vector((0, CY, Z1 + (ZT - Z1) * zeta)))
        rows.append(row)
    return fan_mesh("Deckel", rows, pole0=(0, CY, Z0), pole1=(0, CY, ZT))


def round_rect(x0, x1, y0, y1, radii, n=5):
    """Rechteck mit gerundeten Ecken als Umlauf gegen den Uhrzeigersinn; radii = (unten links, unten rechts,
    oben rechts, oben links)"""
    cs = [((x0, y0), (1, 1), radii[0], 180.0), ((x1, y0), (-1, 1), radii[1], 270.0),
          ((x1, y1), (-1, -1), radii[2], 0.0), ((x0, y1), (1, -1), radii[3], 90.0)]
    out = []
    for (cx, cy), (sx, sy), r, a0 in cs:
        mx, my = cx + sx * r, cy + sy * r
        for k in range(n + 1):
            a = RAD(a0 + 90.0 * k / n)
            out.append((mx + r * math.cos(a), my + r * math.sin(a)))
    return out


def rim_joints():
    """Parameter t der Fugen: vorn und hinten bei x = ±RIM_FUGEN_X, dazu je Seite eine (t = 0 und π)"""
    ts = [0.0, math.pi]
    for x0 in RIM_FUGEN_X:
        a = math.acos(min(1.0, x0 / DA) ** (PP / 2))
        ts += [-a, -math.pi + a, a, math.pi - a]
    return sorted(t % (2 * math.pi) for t in ts)


def rim():
    """goldener Randbeschlag wie in der Vorlage: flaches Band mit rechteckigem Querschnitt (gerade Außenfläche, Kanten
    leicht gerundet), in Abschnitte geteilt; an jeder Fuge ist das Abschnittsende angefast, so dass eine schmale
    senkrechte Kerbe entsteht"""
    n = 1 if SPIEL else 2

    def prof(t, ins):
        T = rim_t(t)
        r = 0.006 - ins * 0.5
        return [plan(t, d) + Vector((0, 0, z)) for d, z in round_rect(G + ins, G + T - ins, Z0 + ins, Z1 - ins, (r, r, r, r), n=n)]

    def speed(t):
        return (plan(t + 1e-4, 0.02) - plan(t, 0.02)).length / 1e-4

    js = rim_joints()
    segs = []
    dens = (30 if SPIEL else 96) / (2 * math.pi)
    for k in range(len(js)):
        ta, tb = js[k], js[(k + 1) % len(js)] + (2 * math.pi if k == len(js) - 1 else 0.0)
        ta2 = ta + RIM_FUGE * 0.5 / speed(ta); tb2 = tb - RIM_FUGE * 0.5 / speed(tb)
        ca, cb = 0.005 / speed(ta2), 0.005 / speed(tb2)                # Fase am Abschnittsende
        nc = max(1, int(round((tb2 - ta2) * dens)))
        ts = [ta2 + ca + (tb2 - cb - ta2 - ca) * i / nc for i in range(nc + 1)]
        rows = [prof(ta2, 0.004)] + [prof(t, 0.0) for t in ts] + [prof(tb2, 0.004)]
        segs.append(grid_mesh("Randbeschlag%d" % k, rows, close_u=True, close_v=False, cap0=True, cap1=True))
    bpy.ops.object.select_all(action='DESELECT')
    for o in segs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = segs[0]
    bpy.ops.object.join()
    o = segs[0]; o.name = "Randbeschlag"; o.data.name = "Randbeschlag"
    return o


def rim_outer_d(t=-math.pi / 2):
    return G + rim_t(t) + 0.001


def lid_bvh(objs):
    vs, fs = [], []
    for o in objs:
        b = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [[b + i for i in p.vertices] for p in o.data.polygons]
    return BVHTree.FromPolygons(vs, fs)


def band_column(bvh, xc, alphas, gap):
    """Schnitt des Deckels in der Ebene x = xc, von außen abgetastet: Strahlen aus der Richtung alpha (in der
    y-z-Ebene, 0 = vorn waagrecht, 90 = oben) auf einen Punkt im Deckel. Liefert Punkte um gap über der Fläche."""
    C = Vector((xc, CY, Z1 - 0.03))
    out = []
    for a in alphas:
        d = Vector((0.0, -math.cos(RAD(a)), math.sin(RAD(a))))
        hit = bvh.ray_cast(C + d * 1.5, -d, 3.0)
        out.append(hit[0] + hit[1] * gap if hit[0] is not None else None)
    return out


def outward_smooth(pts, bvh, gap, iters=60):
    """Linie glätten, aber nur nach außen: ein Punkt rückt zum Mittel seiner Nachbarn, wenn er dann noch mindestens
    gap über der Fläche liegt (Kehlen werden zu Bögen, über Kanten bleibt die Linie dicht an der Fläche)"""
    P = [p.copy() for p in pts]
    for _ in range(iters):
        for i in range(1, len(P) - 1):
            q = P[i].lerp((P[i - 1] + P[i + 1]) * 0.5, 0.6)
            loc, nrm, idx, dist = bvh.find_nearest(q)
            if loc is not None and (q - loc).dot(nrm) > 0 and dist >= gap * 0.98:
                P[i] = q
    return P


def gold_band(name, bvh, x0, M):
    """breites Goldband von der Unterkante der Randvorderseite über die Kuppel bis auf den Rand hinten"""
    alphas = [-12 + k * 1.0 for k in range(0, 30)] + [18 + k * 2.0 for k in range(0, 73)] + [164 + k * 1.0 for k in range(0, 20)]
    if SPIEL:
        alphas = [-12 + k * 3.0 for k in range(0, 10)] + [18 + k * 8.0 for k in range(0, 19)] + [164 + k * 3.0 for k in range(0, 7)]
    us = [-1.0, -0.84, 0.0, 0.84, 1.0] if SPIEL else [-1.0, -0.84, -0.79, -0.4, 0.0, 0.4, 0.79, 0.84, 1.0]
    cols = []
    for u in us:
        xc = x0 + u * BAND_HW
        pts = band_column(bvh, xc, alphas, G + (0.009 if SPIEL else 0.0035))
        cols.append(pts)
    # gemeinsamer Bereich: vorn ab knapp über der Unterkante des Randes, hinten bis auf die Randoberseite
    keep = []
    for i in range(len(alphas)):
        col = [c[i] for c in cols]
        if any(p is None for p in col):
            continue
        mid = col[len(us) // 2]
        if mid.y < CY and mid.z < Z0 + 0.006:
            continue                                                 # unter dem Rand vorn
        if mid.y > CY and mid.z < Z1 - 0.004:
            continue                                                 # Rückseite des Randes: dort sitzt das Scharnier
        keep.append(i)
    # hinten auf der Randoberseite: höchstens bis 1,8 cm hinter dem Kuppelfuß
    cut = []
    for i in keep:
        mid = cols[len(us) // 2][i]
        if mid.y > CY:
            yd = dome_edge_y(x0)
            if mid.y > yd + 0.018 + G:
                continue
        cut.append(i)
    keep = cut
    cols = [outward_smooth([c[i] for i in keep], bvh, G + (0.0095 if SPIEL else 0.004)) for c in cols]
    # Querschnitt: innen auf der Fläche, außen um BAND_TH (Ränder gerundet), je Reihe ein geschlossener Umlauf
    rows = []
    nrow = len(keep)
    for i in range(nrow):
        inner = [cols[j][i] for j in range(len(us))]
        mid = inner[len(us) // 2]
        a, b = cols[len(us) // 2][max(i - 1, 0)], cols[len(us) // 2][min(i + 1, nrow - 1)]
        tng = (b - a).normalized()
        nrm = Vector((1, 0, 0)).cross(tng).normalized()             # in der y-z-Ebene senkrecht zur Linie
        if nrm.dot(mid - Vector((x0, CY, Z1 - 0.03))) < 0:
            nrm = -nrm
        outer = []
        for j, u in enumerate(us):
            f = 1.0 if abs(u) < 0.95 else 0.5                          # flache Oberseite, Fase zur Seitenkante
            outer.append(inner[j] + nrm * BAND_TH * f)
        rows.append(inner + list(reversed(outer)))
    o = grid_mesh(name, rows, close_u=True, close_v=False, cap0=True, cap1=True)
    return harden(o, 0.0 if SPIEL else 0.003, 2, angle=40.0)


def dome_edge_y(x):
    """y des Kuppelfußes hinten bei x"""
    return CY + DB * max(0.0, 1 - abs(x / DA) ** PP) ** (1 / PP)


def rounded_diamond(hw, hh, r=0.25, n=8):
    """Raute mit gerundeten Ecken (halbe Breite hw, halbe Höhe hh), Umlauf gegen den Uhrzeigersinn in (x, z)"""
    C = [Vector((hw, 0)), Vector((0, hh)), Vector((-hw, 0)), Vector((0, -hh))]
    out = []
    for k in range(4):
        a, b, c = C[k - 1], C[k], C[(k + 1) % 4]
        p0 = b.lerp(a, r); p2 = b.lerp(c, r)
        for i in range(n):
            t = i / n
            out.append((1 - t) ** 2 * p0 + 2 * (1 - t) * t * b + t * t * p2)
    # Anfang bei der rechten Ecke
    return out


def setting(M, y_back, zc):
    """Truhenschließe vorn: Goldfassung als Raute (Rückseite eben vor dem Rand, vorn ein runder Rahmen um eine Mulde)
    und ein geschliffener blauer Stein in der Mulde"""
    hw, hh = 0.112, 0.11
    base = rounded_diamond(hw, hh, r=0.24, n=4 if SPIEL else 6)
    def ring(scale, dy):
        return [Vector((p.x * scale, y_back - dy, zc + p.y * scale)) for p in base]
    rows = [ring(1.0, 0.0), ring(1.0, 0.016), ring(0.985, 0.026), ring(0.95, 0.032), ring(0.75, 0.034),
            ring(0.62, 0.032), ring(0.57, 0.026), ring(0.54, 0.016), ring(0.53, 0.012)]
    fassung = grid_mesh("Fassung", rows, close_u=True, cap0=True, cap1=True)
    floor_y = y_back - 0.012
    gw, gh = 0.052, 0.052
    g = hull("Stein", [(gw, floor_y - G, zc), (0, floor_y - G, zc + gh), (-gw, floor_y - G, zc), (0, floor_y - G, zc - gh),
                       (0, floor_y - 0.058, zc)], bevel=0.0)
    for p in g.data.polygons:
        p.use_smooth = False
    return [give(fassung, M["gold"]), give(g, M["stein"])]


def curved_block(name, at, x0, x1, z0, z1, d0, d1, p=0.28, segs=None):
    segs = segs or ((10, 6) if SPIEL else (20, 12))
    """runder Quader, der der Rückseite des Randes folgt: x0..x1 quer, z0..z1 Höhe, d0..d1 Abstand nach außen"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs[0], v_segments=segs[1], radius=1.0)
    for v in bm.verts:
        q = [math.copysign(abs(c) ** p, c) for c in v.co]
        x = (x0 + x1) / 2 + q[0] * (x1 - x0) / 2
        P, N = at(x)
        d = (d0 + d1) / 2 + q[1] * (d1 - d0) / 2
        v.co = Vector((P.x, P.y, 0)) + N * d + Vector((0, 0, (z0 + z1) / 2 + q[2] * (z1 - z0) / 2))
    return finish(name, bm, smooth=True)


def hinge(M):
    """breites flaches Scharnier hinten: Blatt auf der Randrückseite (unten etwas über die Unterkante), darüber drei
    Glieder bis knapp über die Oberkante des Randes"""
    at = back_curve(G)
    d_in = 0.0
    parts = [curved_block("Scharnierblatt", at, -0.142, 0.142, Z0 - 0.028, Z1 - 0.044, d_in, d_in + 0.017)]
    xs = [(-0.142, -0.0585), (-0.0555, 0.0555), (0.0585, 0.142)]
    for k, (a, b) in enumerate(xs):
        parts.append(curved_block("Scharnierglied%d" % k, at, a, b, Z1 - 0.041, Z1 + 0.005, d_in, d_in + 0.026, p=0.35))
    return [give(o, M["gold"]) for o in parts]


# ---------------------------------------------------------------- Rumpf und Gesicht

def rumpf_k(z):
    """Maßstab des Rumpfgrundrisses in der Höhe z (oben senkrecht, unten rund eingezogen)"""
    if z >= RUMPF_ZE:
        return 1.0
    u = (RUMPF_ZE - z) / (RUMPF_ZE - RUMPF_Z0)
    return max(0.0, 1 - u ** 2.3) ** (1 / 2.3)


def rumpf_inside(p, grow=0.0):
    k = rumpf_k(p.z)
    if p.z > Z0 - 0.002 or p.z < RUMPF_Z0 or k <= 0:
        return False
    s = (abs(p.x / (RUMPF_A * k + grow)) ** 2.6 + abs((p.y - RUMPF_C) / (RUMPF_B * k + grow)) ** 2.6) ** (1 / 2.6)
    return s < 1.0


def face_mask(x, z):
    """Gesichtsmulde in Visierform: 0 außen, 1 innen (weicher Rand)"""
    q = (abs(x) / 0.168) ** 4 + (max(0.0, 0.205 - z) / 0.075) ** 4
    return smooth01((1.0 - q) / 0.16)


WULST = 0.009                 # heller Wulst um die Gesichtsmulde (seitlich und unten), so weit steht er vor


def wulst_mask(x, z):
    """0..1: Band rund um die Mulde (außerhalb von face_mask), oben offen bis an den Deckel"""
    q = (abs(x) / 0.168) ** 4 + (max(0.0, 0.205 - z) / 0.075) ** 4
    u = (q - 1.0) / 2.5
    return math.sin(math.pi * u) ** 0.7 if 0.0 < u < 1.0 else 0.0


def rumpf(M):
    """dunkelbrauner Napf: oben eben (knapp unter dem Deckel), unten rund; vorn die flache dunkle Gesichtsmulde"""
    ZTOP = Z0 - 0.002
    if SPIEL:
        zs = [ZTOP, ZTOP - 0.012] + [ZTOP - 0.02 - (ZTOP - 0.02 - RUMPF_ZE) * k / 3 for k in range(1, 4)]
        zs += [RUMPF_ZE - (RUMPF_ZE - RUMPF_Z0) * (1 - math.cos(math.pi / 2 * k / 6)) for k in range(1, 6)]
    else:
        zs = [ZTOP, ZTOP - 0.004, ZTOP - 0.012] + [ZTOP - 0.02 - (ZTOP - 0.02 - RUMPF_ZE) * k / 4 for k in range(1, 5)]
        zs += [RUMPF_ZE - (RUMPF_ZE - RUMPF_Z0) * (1 - math.cos(math.pi / 2 * k / 9)) for k in range(1, 9)]
    TS = [2 * math.pi * j / 64 for j in range(64)] if SPIEL else globals()["TS"]
    rows = []
    for i, z in enumerate(zs):
        k = rumpf_k(z) * (0.985 if i == 0 else 1.0)
        rows.append([Vector((se(t, RUMPF_A * k, RUMPF_B * k, 2.6).x, RUMPF_C + se(t, RUMPF_A * k, RUMPF_B * k, 2.6).y, z)) for t in TS])
    o = fan_mesh("Rumpf", rows, pole0=(0, RUMPF_C, ZTOP), pole1=(0, RUMPF_C, RUMPF_Z0))
    # Mulde eindrücken: vorn, nach hinten (+y)
    for v in o.data.vertices:
        if v.co.y < RUMPF_C - 0.1 and v.co.z < ZTOP - 0.003:
            m = face_mask(v.co.x, v.co.z)
            v.co.y += 0.017 * m - WULST * wulst_mask(v.co.x, v.co.z)
    o.data.update()
    give(o, M["rumpf"], M["gesicht"], M["rumpf_hell"])
    for p in o.data.polygons:
        c = p.center
        front = c.y < RUMPF_C - 0.1 and c.z < ZTOP - 0.003
        p.material_index = 1 if (front and face_mask(c.x, c.z) > 0.5) else (2 if front and wulst_mask(c.x, c.z) > 0.35 else 0)
    return o


def eye_outline(s, g, n=None):
    n = n or (9 if SPIEL else 14)
    """Umriss eines Auges (x, z): Oberkante gerade und schräg (außen hoch, innen tief), Unterkante ein halber Bogen
    (tiefste Stelle etwas außen der Mitte); g vergrößert den Umriss (Leuchtrand)"""
    cx, cz, hw, D = 0.078 * s, 0.184, 0.05, 0.045       # etwas tiefer: von der Spielkamera (schräg oben) sichtbar
    top = lambda u: cz + 0.028 - 0.04 * u
    pts = []
    for k in range(n + 1):                                            # oben von außen nach innen
        u = k / n
        pts.append((cx + s * hw * (1 - 2 * u), top(u)))
    for k in range(1, n):                                             # unten von innen nach außen
        u = 1 - k / n
        e = max(0.0, 1 - (2 * u ** 0.85 - 1) ** 2) ** 0.5
        pts.append((cx + s * hw * (1 - 2 * u), top(u) - 0.006 - D * e))
    if g > 0:
        mx = sum(p[0] for p in pts) / len(pts); mz = sum(p[1] for p in pts) / len(pts)
        out = []
        for i, (x, z) in enumerate(pts):                              # entlang der Flächenrichtung des Umrisses
            a, b = pts[i - 1], pts[(i + 1) % len(pts)]
            t = Vector((b[0] - a[0], b[1] - a[1])).normalized()
            nrm = Vector((t.y, -t.x))
            if nrm.dot(Vector((x - mx, z - mz))) < 0:
                nrm = -nrm
            out.append((x + nrm.x * g, z + nrm.y * g))
        pts = out
    return pts


def eyes(body):
    """zwei gelbe Leuchtaugen in der Mulde, darunter ein etwas größerer oranger Leuchtrand. Umriss mit Dreiecken
    gefüllt und verfeinert, jeder Punkt mit einem Strahl von vorn auf die Mulde gelegt (im festen Abstand davor)."""
    eye_m = look("Krabbler_Augen", (1.0, 0.86, 0.2), rough=0.4, emit=(1.0, 0.8, 0.14), strength=2.4)
    rim_m = look("Krabbler_Augenrand", (1.0, 0.6, 0.1), rough=0.5, emit=(1.0, 0.52, 0.06), strength=1.6)
    bpy.context.view_layer.update()
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    out = []
    for s in (1, -1):
        for nm, g, off, mat in (("Augenrand", 0.0045, 0.0075 if SPIEL else 0.0045, rim_m), ("Auge", 0.0, 0.0135 if SPIEL else 0.0085, eye_m)):
            bm = bmesh.new()
            vs = [bm.verts.new((x, 0.0, z)) for x, z in eye_outline(s, g)]
            es = [bm.edges.new((vs[i], vs[(i + 1) % len(vs)])) for i in range(len(vs))]
            bmesh.ops.triangle_fill(bm, use_beauty=True, use_dissolve=False, edges=es)
            bmesh.ops.subdivide_edges(bm, edges=[e for e in bm.edges if not e.is_boundary], cuts=2, use_grid_fill=True)
            bmesh.ops.triangulate(bm, faces=bm.faces)
            for v in bm.verts:
                hit = bvh.ray_cast(Vector((v.co.x, -1.0, v.co.z)), Vector((0, 1, 0)), 2.0)
                v.co = hit[0] - Vector((0, off, 0))
            bm.normal_update()
            for f in bm.faces:
                if f.normal.y > 0:
                    f.normal_flip()
            me = bpy.data.meshes.new("%s%d" % (nm, s)); bm.to_mesh(me); bm.free()
            o = link(bpy.data.objects.new("%s%d" % (nm, s), me))
            for p in o.data.polygons:
                p.use_smooth = True
            out.append(give(o, mat))
    return out


# ---------------------------------------------------------------- Beine

def arc3(A, B, C, n=40):
    """Kreisbogen durch die drei Punkte A, B, C (von A über B nach C)"""
    a, b, c = Vector(A), Vector(B), Vector(C)
    ab, ac = b - a, c - a
    nrm = ab.cross(ac)
    cen = a + (nrm.cross(ab) * ac.length_squared + ac.cross(nrm) * ab.length_squared) / (2 * nrm.length_squared)
    u = (a - cen).normalized(); R = (a - cen).length
    w = nrm.normalized().cross(u)
    ang = lambda p: math.atan2((p - cen).dot(w), (p - cen).dot(u)) % (2 * math.pi)
    t1 = ang(c)
    return [cen + R * (math.cos(t1 * k / n) * u + math.sin(t1 * k / n) * w) for k in range(n + 1)], R


def leg_spine(arm, leg):
    """Beinlinie wie in der Vorlage: aus dem Rumpf unter dem Rand fast waagrecht nach außen (leicht fallend), dann ein
    runder Bogen (Radius LEG_BOGEN) nach unten in den Fußballen. Anfang an der Hüfte des Skeletts, Fußballen über dem
    Fuß des Skeletts."""
    up, lo = "Leg%s_Up" % leg, "Leg%s_Lo" % leg
    H, K, F = HIP.get(leg, BW(arm, up)), BW(arm, up, 1.0), BW(arm, lo, 1.0)
    out = Vector((F.x - H.x, F.y - H.y, 0)).normalized()
    F2 = Vector((F.x, F.y, 0.0)) + out * LEG_OUT + Vector((0, 0, FOOT_Z))
    D = (Vector((F2.x, F2.y, 0)) - Vector((H.x, H.y, 0))).length          # waagrechter Weg bis über den Fuß
    Rb = LEG_BOGEN
    drop = math.tan(RAD(LEG_FALL))
    Lh = D * 0.5
    for _ in range(20):                                                 # Länge des geraden Stücks so, dass der Bogen
        dz = H.z - drop * Lh - F2.z                                     # über der Mitte des Ballens ankommt
        a_end = math.acos(max(-1.0, min(1.0, 1 - dz / Rb))) if dz < Rb else math.pi / 2
        Lh = max(0.02, D - Rb * math.sin(a_end))
    pts = [H - out * 0.03]
    for k in range(13):                                                 # fast waagrecht nach außen
        t = Lh * k / 12
        pts.append(H + out * t - Vector((0, 0, drop * t)))
    Q = pts[-1]
    Cc = Q - Vector((0, 0, Rb))
    for k in range(1, 25):                                              # Bogen nach unten
        a = a_end * k / 24
        pts.append(Cc + out * (Rb * math.sin(a)) + Vector((0, 0, Rb * math.cos(a))))
    E = pts[-1]
    d_end = (pts[-1] - pts[-2]).normalized()
    for k in range(1, 9):                                               # weiter bis in den Ballen
        pts.append(E + d_end * (max(E.z - F2.z, 0.0) + 0.03) * k / 8)
    sp = Spine(pts, (0, 0, 1))
    mid = Cc + out * (Rb * math.sin(a_end / 2)) + Vector((0, 0, Rb * math.cos(a_end / 2)))
    return sp, Vector((E.x, E.y, F2.z)), out, sp.project(mid), Rb


def foot(name, F2, out, M):
    """runder Fußballen: unten fast eben, etwas länger als breit (in Laufrichtung des Beins nach außen gestreckt)"""
    side = Vector((-out.y, out.x, 0))
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=12 if SPIEL else 24, v_segments=8 if SPIEL else 14, radius=1.0)
    for v in bm.verts:
        q = [math.copysign(abs(c) ** 0.75, c) for c in v.co]
        zz = q[2] if q[2] > 0 else q[2] * 0.9
        v.co = Vector((F2.x, F2.y, FOOT_Z)) + out * (FOOT_R[0] * q[0] + 0.01) + side * FOOT_R[1] * q[1] + Vector((0, 0, FOOT_R[2] * zz))
    return give(finish(name, bm, smooth=True), M["bandage"])


class Ring:
    """Umriss eines Wickels je Richtung th: Punkte (s, r) in Bogenlänge und Abstand zur Beinlinie"""
    def __init__(self):
        self.cols = {}

    def outer(self, j, s):
        best = None
        P = self.cols[j]
        for (s0, r0), (s1, r1) in zip(P, P[1:] + P[:1]):
            if (s0 - s) * (s1 - s) <= 0 and abs(s1 - s0) > 1e-9:
                r = r0 + (r1 - r0) * (s - s0) / (s1 - s0)
                best = r if best is None else max(best, r)
        return best


NTH = 10 if SPIEL else 20


def wickel(name, sp, a, b, foot_bvh, R_out):
    """dicker, runder Wickel (Rolle) um die Beinlinie von a bis b (Bogenlänge), Querschnitt stark gerundet. Innen auf
    dem Kern; der unterste greift über den Fußballen (foot_bvh: innen je Richtung mit einem Strahl von außen auf den
    Ballen gelegt)."""
    prof = rrect(q=3.0, n=8 if SPIEL else 24)
    rows = []
    for j in range(NTH):
        th = 360.0 * j / NTH

        def r_in(s):
            r = CORE_R + G
            if foot_bvh is not None:
                P, T, U, V = sp.frame(s)
                d = math.cos(RAD(th)) * U + math.sin(RAD(th)) * V
                hit = foot_bvh.ray_cast(P + d * 0.11, -d, 0.11)
                if hit[0] is not None:
                    r = max(r, 0.11 - hit[3] + G + (0.007 if SPIEL else 0.0))   # grobe Teilung: Sehnen brauchen mehr Luft
            return r
        col = []
        for u, w in prof:
            s = a + (b - a) * (u + 1) / 2
            e = 0.012 if SPIEL else 0.005
            ri = max(r_in(s), r_in(min(b, s + e)), r_in(max(a, s - e)))
            ro = max(R_out, ri + 0.011)
            col.append(sp.pt(s, th, ri + (ro - ri) * (w + 1) / 2))
        rows.append(col)
    return grid_mesh(name, rows, close_u=True, close_v=True)


def leg_parts(arm, leg, M):
    """Beinkern, Fußballen und Wickel als Schindeln (unten zuerst, der obere greift über den unteren)"""
    sp, F2, out, s_knee, R = leg_spine(arm, leg)
    print("BEIN", leg, "Bogenradius %.3f" % R, "Länge %.3f" % sp.L)
    parts = []
    NL = 8 if SPIEL else 48
    rows = [[sp.pt(sp.L * i / NL, 360.0 * k / NTH, CORE_R) for k in range(NTH)] for i in range(NL + 1)]
    parts.append(give(grid_mesh("Beinkern" + leg, rows, close_u=True, cap0=True, cap1=True), M["bandage_lo"]))
    ft = foot("Fuss" + leg, F2, out, M)
    parts.append(ft)
    fb = lid_bvh([ft])
    s_exit = sp.L
    for k in range(400):                                              # erste Stelle außerhalb des Rumpfs
        s = sp.L * k / 399
        if not rumpf_inside(sp.frame(s)[0], grow=CORE_R + G + WICKEL_T + 0.004):
            s_exit = s
            break
    s_foot = sp.project(Vector((F2.x, F2.y, FOOT_Z + FOOT_R[2])))
    top_lim = s_exit + LEG_FREI[leg[0]]
    bottom = s_foot + 0.025                                           # der unterste Wickel greift über den Ballen
    n = N_WICKEL
    h = (bottom - top_lim - (n - 1) * WICKEL_GAP) / n
    tones_ = [M["bandage"], M["bandage_hi"], M["bandage"], M["bandage_hi"], M["bandage"]]
    spans = []
    for k in range(n):
        a = top_lim + k * (h + WICKEL_GAP)
        R_out = CORE_R + G + WICKEL_T
        o = wickel("Wickel%s_%d" % (leg, k), sp, a, a + h, fb if k >= n - 2 else None, R_out)
        parts.append(give(o, tones_[k]))
        spans.append((a, a + h))
    return parts, sp, spans


def leg_weights(sp, spans, up, lo):
    """oberer Wickel (und Kern bis dahin) am Oberschenkelknochen, der mittlere Wickel auf dem Bogen weich überblendet,
    der untere Wickel, Kern und Fuß ganz am Unterschenkelknochen: alle Lagen an einer Stelle gehen gleich mit"""
    s0, s1 = spans[1][0] - WICKEL_GAP * 0.5, spans[1][1] + WICKEL_GAP * 0.5

    def w(co):
        s = sp.project(co)
        t = smooth01((s - s0) / (s1 - s0))
        return {up: 1 - t, lo: t} if 0 < t < 1 else ({up: 1.0} if t <= 0 else {lo: 1.0})
    return w



# Beine als drei gleich lange Polsterrollen auf einer geknickten Achse (wie gestapelte Kissen): die oberste fast
# waagrecht aus dem Rumpf unter dem Rand, die mittlere schräg, die unterste senkrecht und mit der Unterseite auf dem
# Boden (sie ist der Fuß). An jedem Knick sind die Rollenenden auf Gehrung geschnitten (Fuge überall gleich breit),
# so berühren sich die Rollen auch innen im Knick nicht.
ROLL_FALL = (10.0, 50.0, 90.0)   # Neigung der drei Rollen nach unten (Grad)
ROLL_Z = 0.14                    # Höhe der Beinachse am Rumpf (oberste Rolle bleibt unter dem Randbeschlag)
ROLL_FUGE = 0.011                # Fuge zwischen zwei Rollen
ROLL_BODEN = 0.004               # Unterkante der untersten Rolle


def chain_leg(arm, leg, M):
    """Beinkern und drei Rollen eines Beins; Achse in der senkrechten Ebene von der Hüfte zum Fuß des Skeletts"""
    H = HIP.get(leg, BW(arm, "Leg%s_Up" % leg)); F = BW(arm, "Leg%s_Lo" % leg, 1.0)
    out = Vector((F.x - H.x, F.y - H.y, 0)).normalized()
    up = Vector((0, 0, 1)); side = out.cross(up).normalized()
    ds = [(out * math.cos(RAD(f)) - up * math.sin(RAD(f))).normalized() for f in ROLL_FALL]
    R_out = CORE_R + G + WICKEL_T
    ri = CORE_R + G
    H0 = Vector((H.x, H.y, ROLL_Z))
    # Anfang: erste Stelle, an der die ganze Anfangsscheibe der obersten Rolle außerhalb des Rumpfs liegt
    U0 = ds[0].cross(side).normalized()
    S = H0
    for k in range(300):
        P = H0 + out * (0.002 * k)
        if not any(rumpf_inside(P + (math.cos(a) * U0 + math.sin(a) * side) * (R_out + G), grow=G + 0.015)
                   for a in [2 * math.pi * j / 24 for j in range(24)]):
            S = P
            break
    g = ROLL_FUGE
    sin = [math.sin(RAD(f)) for f in ROLL_FALL]
    drop = S.z - ROLL_BODEN
    L = (drop - g * 0.5 * sin[0] - g * sin[1] - g * 0.5 * sin[2]) / sum(sin)
    C = [S]
    C.append(C[-1] + ds[0] * (L + g * 0.5))
    C.append(C[-1] + ds[1] * (L + g))
    C.append(C[-1] + ds[2] * (L + g * 0.5))
    PIVOT[leg] = S.copy()
    print("BEIN", leg, "Rolle %.3f lang, Achse am Rumpf (%.3f, %.3f, %.3f)" % (L, S.x, S.y, S.z))
    parts = []
    # Kern: von innen im Rumpf über die Knickpunkte bis knapp über den Boden (an den Knicken auf Gehrung)
    E = C[3] + up * 0.006
    pts = [H0 - out * 0.02, S, C[1], C[2], E]
    sp = Spine(pts, (0, 0, 1))
    srows = []
    nl = 2 if SPIEL else 8
    for a, b in zip(sp.S, sp.S[1:]):
        srows += [a + (b - a) * i / nl for i in range(nl)]
    srows.append(sp.L)
    rows = [[sp.pt(sv, 360.0 * k / NTH, CORE_R) for k in range(NTH)] for sv in srows]
    parts.append(give(grid_mesh("Beinkern" + leg, rows, close_u=True, cap0=True, cap1=True), M["bandage_lo"]))
    # Rollen
    planes = [(C[0], ds[0], 0.0)]
    for k in (1, 2):
        planes.append((C[k], (ds[k - 1] + ds[k]).normalized(), g * 0.5))
    planes.append((C[3], ds[2], 0.0))
    prof = rrect(q=2.6, n=8 if SPIEL else 24)
    tones_ = [M["bandage"], M["bandage_hi"], M["bandage"]]
    for k in range(3):
        d = ds[k]; U = d.cross(side).normalized()
        (Pa, na, ga), (Pb, nb, gb) = planes[k], planes[k + 1]
        rows = []
        for j in range(NTH):
            th = 2 * math.pi * j / NTH
            rad = math.cos(th) * U + math.sin(th) * side
            col = []
            for u, w in prof:
                r = ri + (R_out - ri) * (w + 1) / 2
                X = C[k] + rad * r
                t0 = ((Pa + na * ga) - X).dot(na) / d.dot(na)
                t1 = ((Pb - nb * gb) - X).dot(nb) / d.dot(nb)
                col.append(X + d * (t0 + (t1 - t0) * (u + 1) / 2))
            rows.append(col)
        parts.append(give(grid_mesh("Wickel%s_%d" % (leg, k), rows, close_u=True, close_v=True), tones_[k]))
    return parts


# ---------------------------------------------------------------- Prüfen

def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            if p == "Beinkern" and q == "Fuss" and a[-2:] != b[-2:]:
                return None
            return why
    return None


def layer_report(objs, label="Ruhe"):
    where = {}
    res = overlaps(objs, where=where)
    lage, anbau = 0, 0
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = _anbau(a, b)
        if why:
            anbau += n
        else:
            lage += n
        print("LAGE %-6s %-22s %-22s %5d %s %s" % (label, a, b, n, why or "", tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Schnitte %d, gewollter Ansatz %d" % (label, lage, anbau))
    return lage, anbau


def motion_report(objs, arm, frames):
    """alle Teile vorübergehend ans Skelett, je Bild die Schnitte zählen (ohne gewollte Ansätze)"""
    for o in objs:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in objs]
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:] if not _anbau(a, b)]
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    result = {}
    for act in bpy.data.actions:
        nm = act.name.split("_Armature")[0]
        if nm not in frames:
            continue
        ad.action = act
        for f in frames[nm]:
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = overlaps(objs, dg, pairs, where)
            tot = sum(res.values())
            result[(nm, f)] = tot
            print("BEWEGUNG %-7s Bild %3d: Schnitte %d" % (nm, f, tot))
            for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1])[:12]:
                print("   SCHNITT %-22s %-22s %4d %s" % (a, b, n, tuple(round(x, 3) for x in where[(a, b)])))
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in objs:
        o.modifiers.remove(o.modifiers["Probe"])
    bpy.context.view_layer.update()
    return result


# ---------------------------------------------------------------- Ablauf

@variante("wueste_schatzkrabbler", "panzerkaefer")
def schatzkrabbler(arm, body):
    remove_body(body)
    for o in list(bpy.data.objects):
        if o.type == 'MESH' and o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o, do_unlink=True)
    shift_legs(arm)
    M = tones()
    rigid_parts = []
    # Deckel
    d = give(dome(), M["rot"])
    r = give(rim(), M["gold"])
    # Hilfsring nur für die Strahlen der Goldbänder: deckt die schmale Fuge zwischen Kuppel und Randbeschlag oben ab,
    # damit kein Band in diese Fuge greift (wird gleich wieder gelöscht)
    cover = grid_mesh("Fugendeckel", [[plan(t, -0.002) + Vector((0, 0, Z1)) for t in TS],
                                      [plan(t, G + 0.004) + Vector((0, 0, Z1)) for t in TS]], close_u=True)
    bvh = lid_bvh([d, r, cover])
    bpy.data.objects.remove(cover, do_unlink=True)
    bands = [give(gold_band("Goldband%d" % s, bvh, s * BAND_X, M), M["gold"]) for s in (1, -1)]
    y_front = CY - DB - rim_outer_d() - G
    fs = setting(M, y_front, 0.362)                    # etwas höher auf dem Rand: die Augen bleiben von schräg oben frei
    hs = hinge(M)
    rigid_parts += [d, r] + bands + fs + hs
    # Rumpf, Gesicht, Augen
    rb = rumpf(M)
    ey = eyes(rb)
    rigid_parts.append(rb)
    for o in rigid_parts:
        tag(o, lambda co: {"Body": 1.0})
    for o in ey:
        tag(o, lambda co: {"Body": 1.0})
    # Beine
    leg_objs = []
    for leg in LEGS:
        ps = chain_leg(arm, leg, M)
        # Das ganze Bein (Kern, Wickel, Fuß) trägt überall dieselbe Mischung aus Ober- und Unterschenkelknochen.
        # Damit bewegt es sich als ein Stück (Schwung aus der Hüfte, Knieanteil gedämpft) und die Lagen können sich
        # gegenseitig nie durchdringen; mit Knick am Knie schoben sich die Wickel im Lauf ineinander (bis 540 Schnitte).
        wf = lambda co, u="Leg%s_Up" % leg, l="Leg%s_Lo" % leg: {u: 1.0 - LO_ANTEIL - BODY_ANTEIL, l: LO_ANTEIL, "Body": BODY_ANTEIL}
        for o in ps:
            tag(o, wf)
        leg_objs += ps
    pivot_legs(arm)
    toned = rigid_parts + leg_objs
    plain = ey
    allp = toned + plain
    bpy.context.view_layer.update()
    for o in allp:
        bb = [o.matrix_world @ Vector(c) for c in o.bound_box]
        o.data.calc_loop_triangles()
        print("TEIL %-22s %6d Dreiecke  x %.3f..%.3f y %.3f..%.3f z %.3f..%.3f" % (o.name, len(o.data.loop_triangles),
              min(c.x for c in bb), max(c.x for c in bb), min(c.y for c in bb), max(c.y for c in bb), min(c.z for c in bb), max(c.z for c in bb)))
    for o in toned:                                                      # Flächen nach außen (Augen sind offen)
        outward(o)
    layer_report(allp)
    if PRUEFEN:
        motion_report(allp, arm, {"Walk": [0, 3, 5, 8, 10, 13, 15, 18], "Attack": [0, 4, 7, 9, 11, 13, 16, 20]})
    for o in allp:
        if o.data.validate():
            print("BEREINIGT", o.name)
    g = join_parts(toned, "Schatzkrabbler")
    bake_tones(g, light_top=0.06, seed=33, ao_dist=0.12)
    g = join_final(g, plain, "Schatzkrabbler")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "Body")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("SCHATZKRABBLER", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
