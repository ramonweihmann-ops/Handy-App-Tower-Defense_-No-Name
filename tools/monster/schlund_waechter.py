# Planet 15 „Schwarzes Loch“ (Welten 29 und 30), Endboss: Schlundwächter – neu gebaut wie der Mondgeist
# (tools/monster/geistermond_ritter.py), Maßstab sind die Kommentare vom 01.12.2026 zu den anderen Bossen („komplett
# überarbeiten, Detailtiefe nicht ausreichend“, Rüstung an Schultern und Handgelenken breit, Kopf sauber gearbeitet).
# Vorlage: Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_15_uebersicht.png (Effektfassung; Auren, Funken
# und Lichtbögen bleiben weg, gebaut wird der Körper). Grundkörper Koloss mit Skelett und Bewegungen, Haut als dunkler
# indigoblauer Kern bemalt; Kopf, Fäuste und alle Panzerteile sind eigene, kantig geschnittene Teile (kantig.py).
# Das Wichtigste: das Schwarze Loch mit goldenem Ring groß auf der Brust.
# Aufruf: blender -b -P tools/monster/schlund_waechter.py -- schlund_waechter <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from schlund import *                                        # Töne, Augen (schlund_eyes, cap_on), Baukasten
from geistermond_ritter import stone_skin, block_xz, prism_between, ring_pts, fix, front_y, COUNT, engrave


def slim_lower_legs(body, k=0.72):
    """Unterschenkel des Grundkörpers schlanker machen (um ihre Mitte, quer zur Hochachse) und die alten Füße
    entfernen; liefert je Seite die Mitte des Unterschenkels (x, y)"""
    gn = {g.index: g.name for g in body.vertex_groups}
    mw = body.matrix_world; inv = mw.inverted()
    centers = {}
    for side in ("Left", "Right"):
        wl = lambda v: sum(g.weight for g in v.groups if gn[g.group] == "mixamorig:%sLeg" % side)
        sel = [mw @ v.co for v in body.data.vertices if wl(v) > 0.5]
        cx = (min(q.x for q in sel) + max(q.x for q in sel)) / 2; cy = (min(q.y for q in sel) + max(q.y for q in sel)) / 2
        for v in body.data.vertices:
            w = wl(v)
            if w > 0:
                q = mw @ v.co; f = 1.0 - (1.0 - k) * w
                q.x = cx + (q.x - cx) * f; q.y = cy + (q.y - cy) * f
                v.co = inv @ q
        centers[side] = (cx, cy)
    body.data.update()
    kill = [v.index for v in body.data.vertices
            if sum(g.weight for g in v.groups if any(t in gn[g.group] for t in ("Foot", "Toe")) or gn[g.group] in ("Bone_005", "Bone_011")) > 0.5]
    bm = bmesh.new(); bm.from_mesh(body.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in kill], context='VERTS')
    bm.to_mesh(body.data); bm.free(); body.data.update()
    return centers


def box_seg(name, a, b, w, h, up, taper=1.0, bevel=0.01):
    """kantiges Glied von a nach b: Breite w quer, Stärke h entlang up; am Ende um taper verjüngt"""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector(up)).normalized(); upv = side.cross(d).normalized()
    pts = [p + side * (sx * w / 2 * k) + upv * (sz * h / 2 * k) for p, k in ((a, 1.0), (b, taper)) for sx in (-1, 1) for sz in (-1, 1)]
    return hull(name, pts, bevel, 2)


def claw_hand(name, wrist, ax, inner, M, k=1.0):
    """halb geöffnete Hand wie in der Vorlage: Handballen, drei kantige Finger, die sich zur Körpermitte hin krümmen,
    und der Daumen, der ihnen von innen gegenübersteht (von vorn gesehen ein offenes C). ax = Richtung des Unterarms,
    inner = zur Körpermitte"""
    ax = Vector(ax).normalized()
    inner = Vector(inner); inner = (inner - ax * inner.dot(ax)).normalized()
    fw = ax.cross(inner).normalized()
    Pt = lambda x, y, z: wrist + inner * (x * k) + ax * (y * k) + fw * (z * k)
    st = [give(box_seg(name + "_Ballen", Pt(0.0, -0.03, 0), Pt(0.0, 0.2, 0), 0.32 * k, 0.23 * k, inner, taper=0.94, bevel=0.016), M["arm"])]
    for i in (-1, 0, 1):
        z = i * 0.105
        st.append(give(box_seg("%s_Finger%d_a" % (name, i), Pt(-0.055, 0.16, z), Pt(-0.1, 0.33, z), 0.092 * k, 0.1 * k, inner, bevel=0.01), M["plate2"]))
        st.append(give(box_seg("%s_Finger%d_b" % (name, i), Pt(-0.105, 0.315, z), Pt(0.03, 0.43, z), 0.09 * k, 0.092 * k, ax, bevel=0.01), M["plate"]))
        st.append(give(box_seg("%s_Finger%d_c" % (name, i), Pt(0.02, 0.432, z), Pt(0.105, 0.365, z), 0.086 * k, 0.082 * k, ax, taper=0.78, bevel=0.009), M["plate"]))
    st.append(give(box_seg(name + "_Daumen_a", Pt(0.075, 0.1, 0.09), Pt(0.165, 0.215, 0.07), 0.1 * k, 0.1 * k, fw, bevel=0.01), M["plate2"]))
    st.append(give(box_seg(name + "_Daumen_b", Pt(0.165, 0.2, 0.07), Pt(0.15, 0.31, 0.045), 0.094 * k, 0.09 * k, fw, taper=0.75, bevel=0.009), M["plate"]))
    return st


def glow_bar(name, p0, p1, w, y, mat, depth=0.02):
    """leuchtender Streifen zwischen zwei Punkten (x, z) der Vorderansicht, liegt bei y auf"""
    a, b = Vector(p0), Vector(p1)
    n = (b - a).normalized(); n = Vector((-n.y, n.x)) * w
    return give(slab_xz(name, [tuple(a + n), tuple(a - n), tuple(b - n), tuple(b + n)], y - depth, y + 0.02, bevel=0.003), mat)


def ring_front(name, c, r_in, r_out, y, depth, n=24, bevel=0.006):
    """Ring von vorn gesehen (Achse nach vorn): Mitte c = (x, z), Rückseite bei y, steht um depth nach vorn"""
    outline = [(math.cos(k * 2 * math.pi / n), math.sin(k * 2 * math.pi / n)) for k in range(n)]
    prof = [(r_in, 0.0), (r_out * 0.97, 0.0), (r_out, depth * 0.25), (r_out, depth * 0.7), (r_out * 0.94, depth), (r_in * 1.04, depth), (r_in, depth * 0.72)]
    o = ngon_ring(name, outline, prof, bevel=bevel, segs=1)
    return place(o, loc=(c[0], y, c[1]), rot=(90, 0, 0))


def flat_ring(name, c, r0, r1, y, mat, n=32, thick=0.006):
    """flacher Ring (von vorn gesehen) zwischen den Radien r0 und r1, Vorderseite bei y"""
    cx, cz = c
    verts = [(cx + r * math.cos(k * 2 * math.pi / n), y, cz + r * math.sin(k * 2 * math.pi / n)) for k in range(n) for r in (r0, r1)]
    faces = [[2 * k, 2 * k + 1, 2 * ((k + 1) % n) + 1, 2 * ((k + 1) % n)] for k in range(n)]
    return give(from_faces(name, verts, faces, thick=thick, bevel=0.0, out=(0, -1, 0)), mat)


def hole_disc(name, c, R, y, mat, rings=16, segs=60, dish=0.03):
    """fein unterteilte Scheibe für das Schwarze Loch (von vorn gesehen), zur Mitte hin um dish vertieft; das
    Wirbelmuster wird beim Bemalen je Ecke aufgetragen (hole_color)"""
    cx, cz = c
    bm = bmesh.new()
    mid = bm.verts.new((cx, y + dish, cz))
    prev = None
    for j in range(1, rings + 1):
        r = R * j / rings
        ring = [bm.verts.new((cx + r * math.cos(k * 2 * math.pi / segs), y + dish * (1 - (j / rings) ** 2), cz + r * math.sin(k * 2 * math.pi / segs))) for k in range(segs)]
        for k in range(segs):
            k2 = (k + 1) % segs
            if prev is None:
                bm.faces.new((mid, ring[k2], ring[k]))
            else:
                bm.faces.new((prev[k], prev[k2], ring[k2], ring[k]))
        prev = ring
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm, smooth=True)
    if sum(p_.normal.y for p_ in o.data.polygons) > 0:                  # Vorderseite zeigt nach vorn (−y)
        o.data.flip_normals(); o.data.update()
    return give(o, mat)


def hole_color(u, v):
    """Farbe des Schwarzen Lochs an der Stelle (u, v) der Scheibe (Rand bei Abstand 1), wie in der Vorlage: schwarze
    Mitte, darum ein tiefblau-violetter Strudel mit helleren Armen, die sich zur Mitte eindrehen"""
    r = math.hypot(u, v)
    th = math.atan2(v, u)
    phase = th + 2.9 * math.log(max(r, 0.05) / 0.2)
    arm_ = (0.5 + 0.5 * math.cos(3.0 * phase)) ** 2.2                       # drei helle Arme
    fine = (0.5 + 0.5 * math.cos(9.0 * phase + 1.3)) ** 3.0                 # feine Schlieren dazwischen
    k = max(0.0, min(1.0, (r - 0.17) / 0.2)); k = k * k * (3 - 2 * k)       # schwarze Mitte läuft weich aus
    dark = np.asarray((0.06, 0.035, 0.34), np.float32)
    mid = np.asarray((0.19, 0.12, 0.8), np.float32)
    bright = np.asarray((0.6, 0.52, 1.0), np.float32)
    col = dark + (mid - dark) * min(1.0, 0.2 + 0.95 * arm_)
    col = col + (bright - col) * (0.75 * arm_ ** 2 * (0.4 + 0.6 * math.sin(math.pi * min(1.0, r))) + 0.3 * fine)
    col = col * (0.82 + 0.18 * min(1.0, r / 0.9))
    rim = math.exp(-((r - 0.25) / 0.045) ** 2)                               # heller Schein direkt um die schwarze Mitte
    col = col + (np.asarray((0.7, 0.62, 1.0), np.float32) - col) * 0.7 * rim
    return np.asarray((0.012, 0.01, 0.04), np.float32) * (1 - k) + col * k


def ribbon(name, C, u, f, A, B, width, thick, n=30, taper=0.35):
    """flaches Band entlang der vorderen Hälfte einer Ellipse (Mitte C, Halbachse A entlang u, B entlang f): das Band
    liegt in der Ebene der Ellipse, width = Breite quer zur Bahn, thick = Stärke; zu den Enden schmaler"""
    pn = u.cross(f).normalized()
    frames = []
    for i in range(n + 1):
        t = math.pi * i / n
        p = C + u * (A * math.cos(t)) + f * (B * math.sin(t))
        rad = (u * (math.cos(t) / A) + f * (math.sin(t) / B)).normalized()   # nach außen, senkrecht zur Bahn
        wv = width * (taper + (1 - taper) * math.sin(t) ** 0.6) / 2
        frames.append([p + rad * wv + pn * thick / 2, p + rad * wv - pn * thick / 2, p - rad * wv - pn * thick / 2, p - rad * wv + pn * thick / 2])
    return sweep(name, frames, bevel=0.0)


@variante("schlund_waechter", "koloss")
def schlundwaechter(arm, body):
    """Schlundwächter: dunkler indigoblauer Kern in violetten Panzerplatten mit hellen Kanten. Auf der Brust das Schwarze
    Loch (dunkle Scheibe mit violettem Wirbel) im breiten Goldring, schräg davor ein goldener Bahnring mit Lichtband;
    spitzer Helm mit goldenem Kamm, Wangenschutz mit cyan Leuchtstreifen, weiße Augen mit cyan Iris unter dem Helmrand;
    breite, geschichtete Schulterplatten mit Dorn und Leuchtschlitz; große Armschienen mit Goldfinnen und cyan Ringen,
    Plattenfäuste; Schurzplatte, Oberschenkelplatten, Stiefelplatten mit goldenen Zehen."""
    M = schlund_tones()
    M["hole"] = look("Schlund", (0.05, 0.02, 0.2), rough=0.25, emit=(0.1, 0.03, 0.4), strength=0.35)
    M["swirl"] = look("Wirbel", (0.62, 0.34, 1.0), rough=0.3, emit=(0.55, 0.22, 1.0), strength=3.2)
    M["halo"] = look("Lochglut", (0.72, 0.36, 1.0), rough=0.3, emit=(0.7, 0.25, 1.0), strength=3.6)
    M["rim"] = look("Lichtring", (0.96, 0.8, 1.0), rough=0.2, emit=(0.95, 0.7, 1.0), strength=4.0)
    M["line"] = look("Linie", (0.07, 0.04, 0.2), rough=0.6)
    M["holepaint"] = tone("Lochscheibe", (0.2, 0.13, 0.78), kind="haut", var=0.0, edge=0.0, ao=0.0)
    M["goldline"] = look("Goldfuge", (0.5, 0.27, 0.05), rough=0.5)
    M["orbit"] = look("Bahngold", (1.0, 0.7, 0.2), rough=0.25, emit=(1.0, 0.55, 0.1), strength=1.6)
    M["orbitcore"] = look("Bahnkern", (1.0, 0.95, 0.75), rough=0.2, emit=(1.0, 0.9, 0.6), strength=3.0)
    M["mouth"] = look("Mundfuge", (0.05, 0.03, 0.16), rough=0.7)
    M["face"] = tone("Gesicht", (0.24, 0.17, 0.60), var=0.05, edge=0.2, ao=0.3, shade=(0.10, 0.06, 0.32))
    # Plattentöne wie in der Vorlage gemessen (die großen Flächen des Wächters wirken mit den helleren Tönen der
    # kleinen Figuren im Spiel-Renderer zu blass)
    # (Kommentar 02.12.2026, sechster: Lichteffekte und Glanz kräftiger, überall etwas Randschärfe – hellere Kanten
    # an allen Platten, kräftigeres Fugenlicht, dazu feine dunkle Linien und helle Glanzkanten auf den Platten)
    M["plate"] = tone("Waechterplatte", (0.57, 0.37, 0.81), var=0.06, edge=0.58, ao=0.36, shade=(0.26, 0.15, 0.5))
    M["plate2"] = tone("Waechterplatte_dunkel", (0.45, 0.29, 0.71), var=0.06, edge=0.58, ao=0.36, shade=(0.2, 0.11, 0.42))
    M["chin"] = tone("Waechterschurz", (0.52, 0.35, 0.76), var=0.05, edge=0.58, ao=0.36, shade=(0.24, 0.14, 0.46))
    M["glow"] = look("Fugenlicht_hell", (0.4, 0.96, 1.0), rough=0.25, emit=(0.12, 0.88, 1.0), strength=3.6)
    M["sheen"] = look("Glanzkante", (0.9, 0.82, 1.0), rough=0.2, emit=(0.85, 0.72, 1.0), strength=1.5)
    def deco(lst_dark, lst_light, target, dark=(), light=(), w=0.0035):
        """feine dunkle Linien und helle Glanzkanten auf eine Platte legen (folgen der Oberfläche)"""
        for i, q in enumerate(dark):
            o = engrave("%s_Linie%d" % (target.name, i), target, q, w, M["line"])
            if o is not None:
                lst_dark.append(o)
        for i, q in enumerate(light):
            o = engrave("%s_Glanz%d" % (target.name, i), target, q, w * 1.3, M["sheen"])
            if o is not None:
                lst_light.append(o)
    reshape_arms(arm, body)
    fix_elbows(arm)
    cut_hands(body)
    cut_head(body)
    stone_skin(body, (0.17, 0.12, 0.46), 301, freq=3.0, line=(0.30, 0.22, 0.68), var=0.22, width=0.004)
    leg_c = slim_lower_legs(body, 0.72)
    B = lambda n, t=0.0: bone_pt(arm, "mixamorig:" + n, t)

    # --- Kopf (Kommentar 02.12.2026: „zu süß“, Mund und Leuchtfugen wie in der Vorlage): derselbe Helmkopf wie beim
    #     Leerenflügler – V-Visier tief über den Augen, Kinnschnabel vor dem Mund, schmale Leuchtfugen zwischen den Platten
    hs, hp, HC = schlund_head(M, lines=True, eyes="schlitz", helm_cuts=1, helm_peak=0.055, helm_bevel=0.004)   # Helm kantiger: flache Facetten, scharfer Grat              # (Kommentar 02.12.2026: aggressiver, nicht süß – Leuchtschlitze statt runder Augen)
    kh = 0.225 / 0.6
    for o in hs + hp:
        place(o, loc=Vector((0.0, -0.03, 1.475)) - HC, pivot=HC, scale=(kh, kh, kh))
    fix(hs, hp, "Waechterkopf", arm, "mixamorig:Head", seed=5, ao_dist=0.2)

    # --- Schulterplatten in drei Lagen: oben die große Platte mit Dorn nach innen oben und Spitze nach außen,
    #     darunter eine Lage mit Leuchtschlitz, darunter eine kleine
    for s_, side in ((1, "Left"), (-1, "Right")):
        st, pl = [], []
        X = lambda pts: [(s_ * x, z) for x, z in pts]
        st.append(give(block_xz("Schulterdorn" + side, X([(0.235, 1.27), (0.36, 1.615), (0.47, 1.45), (0.48, 1.3), (0.3, 1.24)]), -0.2, 0.22, taper=0.45, bevel=0.022, segs=3), M["plate"]))
        st.append(give(block_xz("Schulter_oben" + side, X([(0.27, 1.24), (0.42, 1.45), (0.6, 1.41), (0.84, 1.3), (0.64, 1.235), (0.3, 1.2)]), -0.33, 0.35, taper=0.3, bevel=0.028, segs=3), M["plate"]))
        st.append(give(block_xz("Schulter_mitte" + side, X([(0.31, 1.215), (0.62, 1.25), (0.715, 1.215), (0.65, 1.11), (0.34, 1.1)]), -0.3, 0.32, taper=0.22, bevel=0.024, segs=3), M["plate2"]))
        st.append(give(block_xz("Schulter_unten" + side, X([(0.35, 1.115), (0.63, 1.125), (0.585, 1.02), (0.4, 1.01)]), -0.26, 0.28, taper=0.22, bevel=0.022, segs=3), M["plate"]))
        pl.append(glow_bar("Schulterlicht" + side, (s_ * 0.44, 1.165), (s_ * 0.6, 1.19), 0.02, -0.3 + 0.045, M["glow"]))
        top_ = next(o for o in st if o.name.startswith("Schulter_oben")); low_ = next(o for o in st if o.name.startswith("Schulter_unten"))
        deco(pl, pl, top_, dark=[X([(0.36, 1.27), (0.5, 1.3), (0.72, 1.295)])], light=[X([(0.455, 1.396), (0.565, 1.372)])])
        deco(pl, pl, low_, dark=[X([(0.41, 1.07), (0.58, 1.08)])])
        fix(st, pl, "Schulterplatte" + side, arm, "mixamorig:%sShoulder" % side, seed=7, ao_dist=0.2)

    # --- Brust: Platten, Goldring mit dem Schwarzen Loch, schräger Bahnring, cyan Leuchtfugen
    yb = front_y(body, (1.25, 1.15, 1.05, 0.95)) - 0.01
    ys = front_y(body, (0.85, 0.75, 0.65, 0.58)) - 0.012
    yf = min(yb - 0.03, ys - 0.065)                                         # gemeinsame Vorderseite von Brustplatten und Gürtel
    print("BRUST yb %.3f ys %.3f yf %.3f" % (yb, ys, yf))
    hc = (0.0, 1.11); RH = 0.172
    st, pl = [], []
    for s_ in (-1, 1):
        # (Kommentar 02.12.2026: Brustrüstung und Gürtel sollen eine Linie werden – die Brustplatten laufen unten genau
        # auf die Breite des Schurzes zu, darüber liegt der Gürtel)
        # (Kommentar 02.12.2026, zweiter: Leuchtlinien an Brust und Bauch lagen kreuz und quer – jetzt ein sauberer
        # Winkel: Unterkante der Brustplatten, darunter die Leuchtfuge, darunter der Gürtel, alle drei gleichlaufend
        # und an einem Stück am selben Knochen)
        st.append(give(block_xz("Brustplatte%d" % s_, [(s_ * 0.02, 1.36), (s_ * 0.3, 1.33), (s_ * 0.37, 1.18), (s_ * 0.335, 1.0), (s_ * 0.02, 0.87)], yf, yf + 0.14, taper=0.12, bevel=0.03, segs=3), M["plate"]))
        pl.append(glow_bar("Brustfuge%d" % s_, (s_ * 0.335, 0.972), (0.0, 0.834), 0.02, yf + 0.03, M["glow"]))
        deco(pl, pl, st[-1], dark=[[(s_ * 0.285, 1.285), (s_ * 0.33, 1.18), (s_ * 0.3, 1.04)]], light=[[(s_ * 0.09, 1.31), (s_ * 0.25, 1.292)]])
        st.append(give(block_xz("Guertel%d" % s_, [(0.0, 0.812), (s_ * 0.335, 0.95), (s_ * 0.32, 0.87), (0.0, 0.735)], yf, yf + 0.17, taper=0.1, bevel=0.024, segs=3), M["plate2"]))
    st.append(give(ring_front("Goldring", hc, RH, RH + 0.058, yb - 0.035, 0.06), M["gold"]))
    for k in range(12):                                                     # Fugen im Goldring wie in der Vorlage (zwölf Segmente)
        a_ = k * math.pi / 6 + math.pi / 12; d_ = Vector((math.cos(a_), math.sin(a_)))
        pl.append(glow_bar("Ringfuge%d" % k, tuple(Vector(hc) + d_ * (RH + 0.006)), tuple(Vector(hc) + d_ * (RH + 0.054)), 0.0035, yb - 0.075, M["goldline"], depth=0.01))
    # (Kommentar 02.12.2026, fünfter: die Mitte wirkte schrecklich und leuchtete nicht – jetzt das Motiv der Vorlage:
    # eine vertiefte Scheibe mit gemaltem tiefblau-violettem Strudel, der sich in die schwarze Mitte eindreht)
    st.append(hole_disc("Schwarzes_Loch", hc, RH + 0.006, yb - 0.058, M["holepaint"]))
    # Bahnring: sitzt als Band an der Rüstung – die Enden stecken in den Brustplatten, davor schwingt die vordere
    # Hälfte der schrägen Bahn; goldorange leuchtender Kern, dahinter und daneben das breitere cyan Lichtband
    tilt = RAD(-19); u = Vector((math.cos(tilt), 0, math.sin(tilt))); w = Vector((math.sin(tilt), 0, -math.cos(tilt)))
    C = Vector((hc[0], yb - 0.02, hc[1] - 0.012))
    fdir = (Vector((0, -0.125, 0)) + w * 0.055); Bf = fdir.length; fdir = fdir.normalized()
    pn = u.cross(fdir).normalized()                                        # zeigt nach unten: das Lichtband liegt unter dem Goldband
    pl.append(give(ribbon("Bahnlicht", C + pn * 0.026, u, fdir, 0.38, Bf + 0.004, 0.075, 0.016), M["glow"]))
    pl.append(give(ribbon("Bahnring", C, u, fdir, 0.372, Bf, 0.05, 0.036), M["orbit"]))
    pl.append(give(ribbon("Bahnkern", C - pn * 0.012, u, fdir, 0.372, Bf + 0.004, 0.058, 0.01), M["orbitcore"]))
    KX, KZ, PZ = 0.9, 0.93, 1.12
    for o in st + pl:                                                       # (Kommentar 02.12.2026: Brustkörper etwas kleiner)
        place(o, pivot=(0.0, yf + 0.07, PZ), scale=(KX, 1.0, KZ))
    hz = PZ + (hc[1] - PZ) * KZ; hr = RH + 0.006
    def paint(P, N, col, name):
        if name != "Lochscheibe":
            return col
        return hole_color((P.x - hc[0]) / (hr * KX), (P.z - hz) / (hr * KZ))
    g = join_parts(st, "Brust")
    bake_tones(g, light_top=0.08, seed=9, ao_dist=0.2, extra=paint)
    g = join_final(g, pl, "Brust")
    flat_normals(g)
    g.data.calc_loop_triangles()
    COUNT[0] += len(g.data.loop_triangles)
    attach(g, arm, "mixamorig:Spine")                                       # unterer Rücken: Brust, Gürtel und Schurz bleiben in der Bewegung übereinander

    # --- Rückenplatten (von hinten sonst nur dunkler Kern)
    ybk = []
    for z in (1.25, 1.1, 0.95):
        p, n = surface(body, (0.0, 2.0, z), (0, -1, 0))
        if p is not None:
            ybk.append(p.y)
    yk = (max(ybk) if ybk else 0.55) + 0.01
    st = [give(block_xz("Rueckenplatte", [(-0.28, 1.34), (0.28, 1.34), (0.33, 1.16), (0.2, 0.96), (-0.2, 0.96), (-0.33, 1.16)], yk - 0.12, yk + 0.03, taper=0.15, bevel=0.012), M["plate"])]
    st.append(give(block_xz("Rueckengrat", [(-0.05, 1.38), (0.05, 1.38), (0.07, 1.1), (0.0, 0.9), (-0.07, 1.1)], yk - 0.1, yk + 0.07, taper=0.25, bevel=0.01), M["plate2"]))
    fix(st, [], "Ruecken", arm, "mixamorig:Spine2", seed=10, ao_dist=0.2)

    # --- Schurz: Keilplatte mit Grat, seitlich zwei Hüftplatten
    ys = front_y(body, (0.85, 0.75, 0.65, 0.58)) - 0.012
    st = [give(ridge_plate("Schurz", [(0, ys, 0.9), (-0.155, ys, 0.885), (-0.135, ys, 0.775), (0, ys, 0.575), (0.135, ys, 0.775), (0.155, ys, 0.885)], (0, 3), 0.04, 0.07, bevel=0.02, segs=3), M["chin"])]
    for s_ in (-1, 1):
        st.append(give(block_xz("Hueftplatte%d" % s_, [(s_ * 0.165, 0.86), (s_ * 0.3, 0.83), (s_ * 0.285, 0.71), (s_ * 0.17, 0.725)], ys - 0.01, ys + 0.1, taper=0.15, bevel=0.01), M["plate"]))
    fix(st, [], "Schurz", arm, "mixamorig:Hips", seed=11, ao_dist=0.2)

    # --- Arme: Oberarmblock, große Armschiene mit Goldfinne und cyan Ringen, Plattenfaust (starr am Unterarm)
    for s_, side in ((1, "Left"), (-1, "Right")):
        ua, ub = B(side + "Arm"), B(side + "Arm", 1.0)
        fix([give(prism_between("Oberarm" + side, ua.lerp(ub, 0.3), ua.lerp(ub, 0.95), 0.175, 0.16, n=6, roll=0, bevel=0.014), M["core"])], [],
            "Oberarmblock" + side, arm, "mixamorig:%sArm" % side, seed=12)
        a, b = B(side + "ForeArm"), B(side + "ForeArm", 1.0)
        ax = (b - a).normalized(); L = (b - a).length
        st, pl = [], []
        st.append(give(prism_between("Schiene_oben" + side, a + ax * (L * 0.08), a + ax * (L * 0.5), 0.178, 0.2, bevel=0.022, segs=3), M["plate"]))
        st.append(give(prism_between("Schiene_unten" + side, a + ax * (L * 0.56), a + ax * (L * 1.0), 0.21, 0.187, bevel=0.022, segs=3), M["plate2"]))
        pl.append(give(prism_between("Schienenring_a" + side, a + ax * (L * 0.49), a + ax * (L * 0.57), 0.187, 0.187, n=12, roll=0, bevel=0.0), M["glow"]))
        pl.append(give(prism_between("Schienenring_b" + side, a + ax * (L * 0.97), a + ax * (L * 1.0 + 0.035), 0.198, 0.198, n=12, roll=0, bevel=0.0), M["glow"]))
        c = b + ax * 0.165
        side_v = ax.cross(Vector((0, 0, 1))).normalized()
        fwd = side_v.cross(ax).normalized()
        if fwd.z < 0:                       # Fingerseite: bei hängendem Arm (Laufen) nach vorn
            fwd = -fwd
        outer = side_v if side_v.x * s_ > 0 else -side_v
        box = lambda ctr, hx, hy, hz: [ctr + side_v * (sx * hx) + fwd * (sy * hy) + ax * (sz * hz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        # Goldfinne außen auf der Schiene, schräg nach oben außen
        fa = a + ax * (L * 0.2) + outer * 0.187; fb = a + ax * (L * 0.72) + outer * 0.22
        st.append(give(hull("Goldfinne" + side, [fa + fwd * 0.07, fa - fwd * 0.07, fa + outer * 0.07 - ax * 0.05, fb + fwd * 0.08, fb - fwd * 0.08, fb + outer * 0.075,
                                                 fa - outer * 0.03, fb - outer * 0.03], bevel=0.01), M["gold"]))
        inner_sign = 1.0 if side_v.x * s_ < 0 else -1.0                           # Daumen zur Körpermitte
        # (Kommentar 02.12.2026: Daumen saßen falsch – statt der Faust die halb geöffnete Hand der Vorlage: Finger
        # krümmen sich zur Körpermitte, der Daumen steht ihnen innen gegenüber)
        st += claw_hand("Hand" + side, b - ax * 0.005, ax, Vector((-s_, 0.0, 0.0)), M, k=0.98)       # (Kommentar 02.12.2026: Hände etwas kleiner)
        fix(st, pl, "Unterarm" + side, arm, "mixamorig:%sForeArm" % side, seed=13, ao_dist=0.2)

    # --- Beine: Oberschenkelplatte (Keil mit Grat), Knieblock, Stiefelplatte mit drei goldenen Zehen
    for s_, side in ((1, "Left"), (-1, "Right")):
        t0, t1 = B(side + "UpLeg"), B(side + "UpLeg", 1.0)
        k0, k1 = B(side + "Leg"), B(side + "Leg", 1.0)
        yt = front_y(body, (0.55, 0.45, 0.38), x=s_ * 0.22, default=-0.15) - 0.01
        cx = (t0.x + t1.x) / 2 + s_ * 0.04
        st = [give(ridge_plate("Schenkelplatte" + side, [(cx, yt, 0.66), (cx - 0.135, yt, 0.61), (cx - 0.12, yt, 0.49), (cx, yt, 0.385), (cx + 0.12, yt, 0.49), (cx + 0.135, yt, 0.61)],
                               (0, 3), 0.045, 0.08, bevel=0.02, segs=3), M["plate"])]
        pl = []
        deco(pl, pl, st[0], dark=[[(cx - 0.09, 0.598), (cx - 0.08, 0.5), (cx - 0.012, 0.43)], [(cx + 0.09, 0.598), (cx + 0.08, 0.5), (cx + 0.012, 0.43)]],
             light=[[(cx - s_ * 0.1, 0.6), (cx - s_ * 0.03, 0.638)]])
        fix(st, pl, "Schenkelplatte" + side, arm, "mixamorig:%sUpLeg" % side, seed=16, ao_dist=0.2)
        # Schienbein ganz gepanzert (dunkler Ton), läuft in die Stiefelplatte: kein dunkles „Loch“ am Stiefel
        # (Kommentar 02.12.2026, dritter: Unterkörper von der Hüfte abwärts neu – der Fuß war zu groß und lag schief zum
        # Bein, die Zehennägel steckten halb im Fuß, der Knöchel war zu dick. Die Unterschenkel des Grundkörpers sind
        # schlanker, die alten Füße entfernt. Neu: schlankes dunkles Schienbein, die Schenkelplatte endet am Knie, ein
        # kleinerer heller Stiefel mit Spitze über dem Spann, in der Richtung des Fußes gebaut, und vorn eine goldene
        # Zehenkappe, die die Stiefelspitze ganz umschließt.)
        lcx, lcy = leg_c[side]
        ank = B(side + "Foot"); toe = B(side + "ToeBase", 1.0)
        f = Vector((toe.x - ank.x, toe.y - ank.y, 0.0)).normalized()        # Fußrichtung am Boden
        sd = Vector((-f.y, f.x, 0.0))
        Pt = lambda u, v, z: Vector((lcx, lcy, 0.0)) + f * u + sd * v + Vector((0, 0, z))
        shin = give(prism_between("Schienbein" + side, (lcx, lcy, 0.43), (lcx, lcy, 0.15), 0.142, 0.146, n=8, roll=22.5, bevel=0.024, segs=3), M["plate2"])
        pl = []
        deco(pl, pl, shin, dark=[[(lcx - 0.11, 0.335), (lcx, 0.31), (lcx + 0.11, 0.335)]])
        fix([shin], pl,
            "Schienbein" + side, arm, "mixamorig:%sLeg" % side, seed=17, ao_dist=0.05)     # Rüstungsfarbe durchgehend, kein dunkler Fleck am Knie (Kommentar 02.12.2026)
        # (Kommentar 02.12.2026, vierter: Füße eine Spur breiter; das Gold geht weich in den Stiefel über – die Kappe
        # ist niedriger, folgt der Stiefelform und hat rund gebrochene Kanten statt harter Ecken)
        boot = [Pt(-0.15, -0.137, 0.0), Pt(-0.15, 0.137, 0.0), Pt(0.1, -0.16, 0.0), Pt(0.1, 0.16, 0.0), Pt(0.31, -0.124, 0.0), Pt(0.31, 0.124, 0.0),
                Pt(-0.13, -0.13, 0.19), Pt(-0.13, 0.13, 0.19), Pt(0.13, -0.137, 0.2), Pt(0.13, 0.137, 0.2), Pt(0.15, 0.0, 0.26),
                Pt(0.24, 0.0, 0.13), Pt(0.29, -0.102, 0.05), Pt(0.29, 0.102, 0.05)]
        cap = [Pt(0.235, -0.147, 0.0), Pt(0.235, 0.147, 0.0), Pt(0.235, -0.126, 0.1), Pt(0.235, 0.126, 0.1), Pt(0.232, 0.0, 0.146),
               Pt(0.335, -0.128, 0.0), Pt(0.335, 0.128, 0.0), Pt(0.362, -0.065, 0.0), Pt(0.362, 0.065, 0.0), Pt(0.37, 0.0, 0.0),
               Pt(0.328, -0.1, 0.055), Pt(0.328, 0.1, 0.055), Pt(0.35, 0.0, 0.07)]
        st = [give(hull("Stiefel" + side, boot, bevel=0.012, segs=2), M["plate"]),
              give(hull("Zehenkappe" + side, cap, bevel=0.014, segs=3), M["gold"])]
        # Fußrüstung mit Detailkanten: leuchtende Fuge zwischen Stiefel und Zehenkappe, dunkle Linie über dem Spann
        seam = [Pt(0.222, -0.15, 0.0), Pt(0.222, 0.15, 0.0), Pt(0.222, -0.13, 0.106), Pt(0.222, 0.13, 0.106), Pt(0.218, 0.0, 0.154),
                Pt(0.238, -0.15, 0.0), Pt(0.238, 0.15, 0.0), Pt(0.238, -0.13, 0.106), Pt(0.238, 0.13, 0.106), Pt(0.236, 0.0, 0.154)]
        pl = [give(hull("Stiefelfuge" + side, seam, bevel=0.0), M["glow"])]
        xzp = lambda q: (q.x, q.z)
        deco(pl, pl, st[0], dark=[[xzp(Pt(0.1, -0.12, 0.175)), xzp(Pt(0.13, 0.0, 0.232)), xzp(Pt(0.1, 0.12, 0.175))]])
        fix(st, pl, "Stiefel" + side, arm, "mixamorig:%sFoot" % side, seed=19, ao_dist=0.2)
    body.data.calc_loop_triangles()
    print("SCHLUNDWAECHTER", COUNT[0] + len(body.data.loop_triangles), "Dreiecke, davon Grundkörper", len(body.data.loop_triangles))


if __name__ == "__main__":
    run(VAR, OUT)
