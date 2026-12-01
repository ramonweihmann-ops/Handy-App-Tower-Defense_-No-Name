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
from geistermond_ritter import stone_skin, block_xz, prism_between, ring_pts, fix, front_y, COUNT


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


def black_hole(c, R, y, M):
    """dunkle Scheibe mit violettem Wirbel und schwarzer Mitte; liegt bei y flach auf der Brust"""
    cx, cz = c
    n = 28
    parts = [give(hull("Loch", [(cx + R * math.cos(k * 2 * math.pi / n), yy, cz + R * math.sin(k * 2 * math.pi / n)) for k in range(n) for yy in (y, y + 0.04)], bevel=0.0), M["hole"])]
    for arm_i in range(3):                                   # drei Wirbelarme, nach außen breiter
        th0 = arm_i * 2 * math.pi / 3 + 0.4
        verts, faces = [], []
        m = 12
        for i in range(m + 1):
            r = 0.05 * R / 0.17 + (R * 0.93 - 0.05 * R / 0.17) * i / m
            th = th0 + 2.1 * math.log(r / (0.05 * R / 0.17))
            w = r * 0.2 * (0.25 + 0.75 * math.sin(math.pi * min(1.0, i / m * 1.15)))
            d = Vector((math.cos(th), math.sin(th)))
            for sgn in (-1, 1):
                p = d * (r + sgn * w)
                verts.append((cx + p.x, y - 0.004, cz + p.y))
        for i in range(m):
            faces.append([2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2])
        parts.append(give(from_faces("Wirbel%d" % arm_i, verts, faces, thick=0.006, bevel=0.0, out=(0, -1, 0)), M["swirl"]))
    parts.append(give(hull("Lochmitte", [(cx + 0.24 * R * math.cos(k * math.pi / 8), yy, cz + 0.24 * R * math.sin(k * math.pi / 8)) for k in range(16) for yy in (y - 0.008, y + 0.01)], bevel=0.0), M["pupil"]))
    return parts


@variante("schlund_waechter", "koloss")
def schlundwaechter(arm, body):
    """Schlundwächter: dunkler indigoblauer Kern in violetten Panzerplatten mit hellen Kanten. Auf der Brust das Schwarze
    Loch (dunkle Scheibe mit violettem Wirbel) im breiten Goldring, schräg davor ein goldener Bahnring mit Lichtband;
    spitzer Helm mit goldenem Kamm, Wangenschutz mit cyan Leuchtstreifen, weiße Augen mit cyan Iris unter dem Helmrand;
    breite, geschichtete Schulterplatten mit Dorn und Leuchtschlitz; große Armschienen mit Goldfinnen und cyan Ringen,
    Plattenfäuste; Schurzplatte, Oberschenkelplatten, Stiefelplatten mit goldenen Zehen."""
    M = schlund_tones()
    M["hole"] = look("Schlund", (0.07, 0.04, 0.30), rough=0.25, emit=(0.06, 0.03, 0.35), strength=0.25)
    M["swirl"] = look("Wirbel", (0.45, 0.30, 0.95), rough=0.3, emit=(0.35, 0.18, 0.9), strength=0.6)
    M["mouth"] = look("Mundfuge", (0.05, 0.03, 0.16), rough=0.7)
    M["face"] = tone("Gesicht", (0.24, 0.17, 0.60), var=0.05, edge=0.2, ao=0.3, shade=(0.10, 0.06, 0.32))
    # Plattentöne wie in der Vorlage gemessen (die großen Flächen des Wächters wirken mit den helleren Tönen der
    # kleinen Figuren im Spiel-Renderer zu blass)
    M["plate"] = tone("Waechterplatte", (0.57, 0.37, 0.81), var=0.06, edge=0.3, ao=0.3, shade=(0.28, 0.16, 0.52))
    M["plate2"] = tone("Waechterplatte_dunkel", (0.45, 0.29, 0.71), var=0.06, edge=0.3, ao=0.3, shade=(0.22, 0.12, 0.44))
    M["chin"] = tone("Waechterschurz", (0.52, 0.35, 0.76), var=0.05, edge=0.3, ao=0.3, shade=(0.26, 0.15, 0.48))
    reshape_arms(arm, body)
    fix_elbows(arm)
    cut_hands(body)
    cut_head(body)
    stone_skin(body, (0.17, 0.12, 0.46), 301, freq=3.0, line=(0.30, 0.22, 0.68), var=0.22, width=0.004)
    B = lambda n, t=0.0: bone_pt(arm, "mixamorig:" + n, t)

    # --- Kopf: dunkles Gesicht im Helm
    st, pl = [], []
    yf = -0.3
    st.append(give(hull("Gesicht", [(s_ * x, y, z) for s_ in (-1, 1) for x, y, z in (
        (0.075, yf + 0.01, 1.25), (0.15, yf + 0.02, 1.33), (0.165, yf + 0.02, 1.47), (0.15, yf + 0.04, 1.57),
        (0.16, 0.1, 1.28), (0.16, 0.1, 1.55), (0.1, 0.0, 1.2))], bevel=0.012), M["face"]))
    st.append(give(hull("Helmschale", [(s_ * x, y, z) for s_ in (-1, 1) for x, y, z in (
        (0.195, -0.2, 1.4), (0.2, -0.2, 1.56), (0.165, -0.24, 1.63), (0.1, -0.26, 1.685), (0.21, 0.27, 1.27), (0.215, 0.29, 1.57), (0.12, 0.24, 1.7), (0.17, 0.0, 1.69))],
                        bevel=0.016, segs=2), M["plate2"]))
    for s_ in (-1, 1):
        # Helmrand über den Augen (innen tief, außen hoch), Scheitelplatten neben dem Kamm, Wangenschutz mit Leuchtstreifen
        st.append(give(slab_xz("Helmrand%d" % s_, [(s_ * 0.006, 1.482), (s_ * 0.02, 1.548), (s_ * 0.2, 1.652), (s_ * 0.215, 1.562)], yf - 0.06, yf + 0.12, bevel=0.01), M["plate"]))
        st.append(give(block_xz("Scheitel%d" % s_, [(s_ * 0.035, 1.72), (s_ * 0.15, 1.685), (s_ * 0.205, 1.61), (s_ * 0.03, 1.54)], yf - 0.02, yf + 0.3, taper=0.12, bevel=0.011), M["plate"]))
        st.append(give(block_xz("Wangenschutz%d" % s_, [(s_ * 0.15, 1.565), (s_ * 0.215, 1.585), (s_ * 0.225, 1.4), (s_ * 0.17, 1.3), (s_ * 0.14, 1.36)], yf - 0.01, yf + 0.2, taper=0.12, bevel=0.01), M["plate2"]))
        pl.append(glow_bar("Wangenlicht%d" % s_, (s_ * 0.19, 1.545), (s_ * 0.195, 1.41), 0.014, yf - 0.012, M["glow"]))
    st.append(give(block_xz("Kinnschutz", [(-0.085, 1.345), (0.085, 1.345), (0.1, 1.3), (0.06, 1.24), (-0.06, 1.24), (-0.1, 1.3)], yf - 0.035, yf + 0.06, taper=0.12, bevel=0.009), M["chin"]))
    pl.append(give(slab_xz("Mund", [(-0.045, 1.392), (0.0, 1.404), (0.045, 1.392), (0.042, 1.383), (0.0, 1.395), (-0.042, 1.383)], yf - 0.006, yf + 0.03, bevel=0.0), M["mouth"]))
    RE = 2.0
    pl += schlund_eyes(Vector((0, yf + 0.018 + RE, 1.47)), RE, 0.06, 1.492, 0.04, M, look_in=0.32)
    crest = ridge_plate("Helmkamm", [(0, 0, 1.775), (-0.062, 0, 1.715), (-0.052, 0, 1.615), (0, 0, 1.545), (0.052, 0, 1.615), (0.062, 0, 1.715)], (0, 3), 0.04, 0.08, bevel=0.008)
    place(crest, loc=(0, yf - 0.05, 0), rot=(-10, 0, 0), pivot=(0, 0, 1.545))
    st.append(give(crest, M["gold"]))
    fix(st, pl, "Waechterkopf", arm, "mixamorig:Head", seed=5, ao_dist=0.2)

    # --- Schulterplatten in drei Lagen: oben die große Platte mit Dorn nach innen oben und Spitze nach außen,
    #     darunter eine Lage mit Leuchtschlitz, darunter eine kleine
    for s_, side in ((1, "Left"), (-1, "Right")):
        st, pl = [], []
        X = lambda pts: [(s_ * x, z) for x, z in pts]
        st.append(give(block_xz("Schulterdorn" + side, X([(0.235, 1.27), (0.36, 1.615), (0.47, 1.45), (0.48, 1.3), (0.3, 1.24)]), -0.2, 0.22, taper=0.45, bevel=0.012, segs=2), M["plate"]))
        st.append(give(block_xz("Schulter_oben" + side, X([(0.27, 1.24), (0.42, 1.45), (0.6, 1.41), (0.84, 1.3), (0.64, 1.235), (0.3, 1.2)]), -0.33, 0.35, taper=0.3, bevel=0.014, segs=2), M["plate"]))
        st.append(give(block_xz("Schulter_mitte" + side, X([(0.31, 1.215), (0.62, 1.25), (0.715, 1.215), (0.65, 1.11), (0.34, 1.1)]), -0.3, 0.32, taper=0.22, bevel=0.012), M["plate2"]))
        st.append(give(block_xz("Schulter_unten" + side, X([(0.35, 1.115), (0.63, 1.125), (0.585, 1.02), (0.4, 1.01)]), -0.26, 0.28, taper=0.22, bevel=0.012), M["plate"]))
        pl.append(glow_bar("Schulterlicht" + side, (s_ * 0.44, 1.165), (s_ * 0.6, 1.19), 0.02, -0.3 + 0.045, M["glow"]))
        fix(st, pl, "Schulterplatte" + side, arm, "mixamorig:%sShoulder" % side, seed=7, ao_dist=0.2)

    # --- Brust: Platten, Goldring mit dem Schwarzen Loch, schräger Bahnring, cyan Leuchtfugen
    yb = front_y(body, (1.25, 1.15, 1.05, 0.95)) - 0.01
    hc = (0.0, 1.11); RH = 0.172
    st, pl = [], []
    for s_ in (-1, 1):
        st.append(give(block_xz("Brustplatte%d" % s_, [(s_ * 0.04, 1.36), (s_ * 0.3, 1.33), (s_ * 0.37, 1.18), (s_ * 0.3, 0.98), (s_ * 0.1, 0.9)], yb - 0.03, yb + 0.1, taper=0.12, bevel=0.012), M["plate"]))
        pl.append(glow_bar("Brustfuge%d" % s_, (s_ * 0.27, 0.955), (s_ * 0.055, 0.84), 0.012, yb - 0.022, M["glow"]))
    st.append(give(ring_front("Goldring", hc, RH, RH + 0.058, yb - 0.035, 0.06), M["gold"]))
    pl += black_hole(hc, RH + 0.005, yb - 0.055, M)
    # Bahnring: vordere Hälfte einer schrägen Ellipse, Enden liegen auf den Brustplatten auf
    tilt = RAD(-17); u = Vector((math.cos(tilt), 0, math.sin(tilt))); w = Vector((math.sin(tilt), 0, -math.cos(tilt)))
    C = Vector((hc[0], yb - 0.04, hc[1] - 0.012))
    orbit = lambda A, By, Bz, k=26: [tuple(C + u * (A * math.cos(math.pi * i / k)) + Vector((0, -By, 0)) * math.sin(math.pi * i / k) + w * (Bz * math.sin(math.pi * i / k))) for i in range(k + 1)]
    st.append(give(tube("Bahnring", orbit(0.35, 0.12, 0.05), [0.008] + [0.02] * 25 + [0.008], segs=8), M["gold"]))
    pl.append(give(tube("Bahnlicht", orbit(0.305, 0.094, 0.04), [0.004] + [0.01] * 25 + [0.004], segs=6), M["glow"]))
    fix(st, pl, "Brust", arm, "mixamorig:Spine2", seed=9, ao_dist=0.2)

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
    st = [give(ridge_plate("Schurz", [(0, ys, 0.9), (-0.155, ys, 0.885), (-0.135, ys, 0.775), (0, ys, 0.575), (0.135, ys, 0.775), (0.155, ys, 0.885)], (0, 3), 0.04, 0.07, bevel=0.01), M["chin"])]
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
        st.append(give(prism_between("Schiene_oben" + side, a + ax * (L * 0.08), a + ax * (L * 0.5), 0.19, 0.215, bevel=0.013, segs=2), M["plate"]))
        st.append(give(prism_between("Schiene_unten" + side, a + ax * (L * 0.56), a + ax * (L * 1.0), 0.225, 0.2, bevel=0.013, segs=2), M["plate2"]))
        pl.append(give(prism_between("Schienenring_a" + side, a + ax * (L * 0.49), a + ax * (L * 0.57), 0.2, 0.2, n=12, roll=0, bevel=0.0), M["glow"]))
        pl.append(give(prism_between("Schienenring_b" + side, a + ax * (L * 1.0), a + ax * (L * 1.0 + 0.03), 0.185, 0.185, n=12, roll=0, bevel=0.0), M["glow"]))
        c = b + ax * 0.165
        side_v = ax.cross(Vector((0, 0, 1))).normalized()
        fwd = side_v.cross(ax).normalized()
        if fwd.z < 0:                       # Fingerseite: bei hängendem Arm (Laufen) nach vorn
            fwd = -fwd
        outer = side_v if side_v.x * s_ > 0 else -side_v
        box = lambda ctr, hx, hy, hz: [ctr + side_v * (sx * hx) + fwd * (sy * hy) + ax * (sz * hz) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]
        # Goldfinne außen auf der Schiene, schräg nach oben außen
        fa = a + ax * (L * 0.2) + outer * 0.2; fb = a + ax * (L * 0.72) + outer * 0.235
        st.append(give(hull("Goldfinne" + side, [fa + fwd * 0.07, fa - fwd * 0.07, fa + outer * 0.07 - ax * 0.05, fb + fwd * 0.08, fb - fwd * 0.08, fb + outer * 0.075,
                                                 fa - outer * 0.03, fb - outer * 0.03], bevel=0.01), M["gold"]))
        st.append(give(hull("Faust" + side, box(c, 0.165, 0.155, 0.155) + box(c, 0.185, 0.115, 0.11) + box(c, 0.12, 0.178, 0.11), bevel=0.02, segs=2), M["plate2"]))
        for i in range(4):
            fc = c + side_v * ((i - 1.5) * 0.082) + fwd * 0.135 + ax * 0.05
            st.append(give(hull("Finger%s%d" % (side, i), box(fc, 0.037, 0.05, 0.1), bevel=0.014, segs=1), M["plate"]))
        st.append(give(hull("Daumen" + side, box(c - outer * 0.07 + fwd * 0.15 - ax * 0.09, 0.105, 0.05, 0.05), bevel=0.014, segs=1), M["plate"]))
        fix(st, pl, "Unterarm" + side, arm, "mixamorig:%sForeArm" % side, seed=13, ao_dist=0.2)

    # --- Beine: Oberschenkelplatte (Keil mit Grat), Knieblock, Stiefelplatte mit drei goldenen Zehen
    for s_, side in ((1, "Left"), (-1, "Right")):
        t0, t1 = B(side + "UpLeg"), B(side + "UpLeg", 1.0)
        k0, k1 = B(side + "Leg"), B(side + "Leg", 1.0)
        yt = front_y(body, (0.55, 0.45, 0.38), x=s_ * 0.22, default=-0.15) - 0.01
        cx = (t0.x + t1.x) / 2 + s_ * 0.04
        st = [give(ridge_plate("Schenkelplatte" + side, [(cx, yt, 0.66), (cx - 0.14, yt, 0.6), (cx - 0.125, yt, 0.44), (cx, yt, 0.31), (cx + 0.125, yt, 0.44), (cx + 0.14, yt, 0.6)],
                               (0, 3), 0.045, 0.08, bevel=0.011), M["plate"])]
        fix(st, [], "Schenkelplatte" + side, arm, "mixamorig:%sUpLeg" % side, seed=16, ao_dist=0.2)
        # Schienbein ganz gepanzert (dunkler Ton), läuft in die Stiefelplatte: kein dunkles „Loch“ am Stiefel
        fix([give(prism_between("Schienbein" + side, k0.lerp(k1, 0.3), k0.lerp(k1, 1.04), 0.17, 0.2, n=6, roll=0, bevel=0.013), M["arm"]),
             give(prism_between("Knieband" + side, k0.lerp(k1, 0.22), k0.lerp(k1, 0.5), 0.19, 0.195, n=6, roll=0, bevel=0.012), M["plate2"])], [],
            "Schienbein" + side, arm, "mixamorig:%sLeg" % side, seed=17, ao_dist=0.2)
        f = B(side + "Foot", 1.0); fx = (B(side + "Foot").x + f.x) / 2
        st = [give(hull("Stiefel" + side, [(fx - 0.2, -0.3, 0.0), (fx + 0.2, -0.3, 0.0), (fx - 0.17, -0.28, 0.2), (fx + 0.17, -0.28, 0.2), (fx - 0.21, 0.32, 0.0), (fx + 0.21, 0.32, 0.0),
                                           (fx - 0.17, 0.29, 0.25), (fx + 0.17, 0.29, 0.25), (fx - 0.19, -0.08, 0.29), (fx + 0.19, -0.08, 0.29)], bevel=0.014, segs=2), M["plate"])]
        for i in range(3):
            x0 = fx + (i - 1) * 0.125
            st.append(give(hull("Zehe%s%d" % (side, i), [(x0 - 0.056, -0.42, 0.0), (x0 + 0.056, -0.42, 0.0), (x0 - 0.045, -0.4, 0.07), (x0 + 0.045, -0.4, 0.07),
                                                         (x0 - 0.058, -0.26, 0.0), (x0 + 0.058, -0.26, 0.0), (x0 - 0.055, -0.27, 0.14), (x0 + 0.055, -0.27, 0.14)], bevel=0.01), M["gold"]))
        fix(st, [], "Stiefel" + side, arm, "mixamorig:%sFoot" % side, seed=19, ao_dist=0.2)
    body.data.calc_loop_triangles()
    print("SCHLUNDWAECHTER", COUNT[0] + len(body.data.loop_triangles), "Dreiecke, davon Grundkörper", len(body.data.loop_triangles))


if __name__ == "__main__":
    run(VAR, OUT)
