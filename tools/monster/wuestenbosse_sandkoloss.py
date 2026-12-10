# Wüstenwelt, großer Boss „Sandkoloss“ (Neubau nach der Vorlage Vorlage_Raw/Wuestenbosse_Referenz_v1:
# grosser_boss_ansichten.png – die große Hauptansicht links bestimmt Silhouette, Proportionen und Farben –,
# grosser_boss_details.png und BLENDER_HINWEISE.txt, Abschnitte GROSSER BOSS, MATERIALIEN, ANIMATION, KAMERAS).
#   Steinriese aus dunkelbraunem, grob facettiertem Stein, präsenter Oberkörper (alles über dem Becken um GROW
#   vergrößert, Arme und Beine behalten ihre Größe), riesige Unterarme und Fäuste. Ein echter Steinbauch verbindet Brust
#   und Becken und füllt den Gürtel; davor zwei Reihen gewölbter Bauchplatten. Kopf zwischen den Schultern, Gesicht und
#   Augen ganz über dem Schalrand. Dunkle Gesichtsmulde mit gelben Augen; darüber als Braue eine hohe sandfarbene
#   Stirnplatte mit großer orangegelber Raute, seitlich je ein nach oben und außen gebogenes Horn; dahinter drei hohe
#   dunkle Fortsätze (der mittlere am höchsten). Ockerfarbener Schal: drei dicke, weiche Wülste, von innen nach außen
#   an Kopf, Hals und Tuch angelegt (Nacken hoch und eng, vorn tiefer); der unterste legt sich seitlich und hinten von
#   oben auf Tuch und Schulter. Darunter das rostrote Tuch: liegt im festen Abstand glatt auf Brust, Schultern und
#   Rücken (Strahlen von der Körperachse, Mulden überspannt), vorn schräge Faltenrücken, ausgefranster Saum; vorn
#   schauen drei ockerfarbene Schalzipfel darunter hervor. An der Hüfte von innen nach außen: Rumpf, ockerfarbene
#   Zackenschürze, heller Saum, roter Lappen (vorn und hinten), braunes Gürtelband, Schnalle mit Raute (Gürtel,
#   Schnalle und Lappen starr am Becken). Unterarme aus drei facettierten Steinbändern (Sand, Beige, Sand), dazwischen
#   und der Faust eine gezackte Leuchtfuge; runde Findlingsfäuste. Unterarm, Fuge und Faust werden rechts gebaut und
#   links als genaues Spiegelbild übernommen (die linken Armknochen haben eine um 180 Grad gedrehte Rolle, siehe
#   mirror_hand_roll). Beine aus drei dicken Steinplatten vom Fußblock bis unter die Schürze (ocker, hell, ocker,
#   nach oben schmaler, leicht schief, starr am Unterschenkel), jede in zwei versetzte Lagen gestuft, doppelt
#   gefast, mit abgebrochenen Kanten und einer Risskerbe; facettierte Blockfüße mit Kerbe und Abplatzern, zwei
#   verschiedenen Zehensteinen und Fersenstein.
#   Lagenregel (docs/MONSTER_EINBAU.md, „Lagen immer prüfen“): jede Lage liegt mit Luft über der darunter. Mit
#   PRUEFEN=1 zählt das Skript Flächenpaare verschiedener Teile, die sich schneiden (BVHTree.overlap), in Ruhe und in
#   Bildern von Walk, Attack und Run; erlaubte Ansatzstellen stehen in ANSATZ. SC_MASS=1 gibt die Maße der Teile in
#   Ruhe aus (Proportionen), SC_GAP=1 den kleinsten Abstand jedes Schalwulsts zu seiner Unterlage je 30 Grad.
# Abgrenzung zum Tempelkoloss (tools/monster/tempelplanet.py): dort heller Sandstein mit Gold und Türkis; hier
# dunkler Stein, rostrotes Band, gelbe Leuchtfugen, Stirnplatte mit Hörnern und Fortsätzen, Steinbänder.
# Gebaut mit dem Baukasten für kantige Steinfiguren (tools/monster/kantig.py, Farben je Ecke, Kampflicht) auf dem
# Skelett des Koloss-Grundmodells (mixamorig:*, Clips Walk, Attack und Run). Der Körper des Grundmodells wird ganz
# ersetzt; alle Teile hängen starr oder weich überblendet an ihren Knochen (Krone am Kopf, Gürtel am Becken, Bänder
# und Platten am jeweiligen Glied, das Tuch über den Schultern teils am Oberarm, damit das Heben der Fäuste es nicht
# durchstößt). Arme gekürzt und abgespreizt, Ellenbogen nach außen; im Angriff die Oberarme weiter vom Rumpf; Fußspitzen
# in allen Clips gerade nach vorn (2 Grad nach außen).
# Leuchten (Augen, Handgelenke) hat ein eigenes Material „Leuchten“ (Stärke im Spiel anpassbar).
# Aufruf: blender -b -P tools/monster/wuestenbosse_sandkoloss.py -- wueste_sandkoloss <ziel.glb>
import os, sys
sys.dont_write_bytecode = True                  # keine .pyc-Dateien im Repo hinterlassen
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kantig
from kantig import *
from tempelplanet import tslab, rigid, finish_armor

CY = 0.08          # Körperachse (y) des Koloss-Skeletts; vorn ist −y
HC = Vector((0.0, -0.05, 1.45))                 # Mitte des Kopfes (sitzt tief zwischen den Schultern, leicht vorn)


def smooth(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def segs(n):
    """Kantenstufen für die nächsten Teile (große Teile 2, kleine 1 – Budget)"""
    kantig.SEGS_MAX = min(n, int(os.environ.get("KANTEN_SEGS", "2")))


# ---------------------------------------------------------------- Farben (so, wie sie im Kampf aussehen sollen)

def sand_tones():
    return {
        "stein": tone("Stein", (0.4, 0.22, 0.17), var=0.07, edge=0.16, ao=0.45, shade=(0.2, 0.11, 0.1)),
        "stein_hell": tone("Stein_hell", (0.52, 0.31, 0.26), var=0.06, edge=0.16, ao=0.4, shade=(0.26, 0.14, 0.12)),
        "dorn": tone("Dorn", (0.6, 0.37, 0.31), var=0.06, edge=0.18, ao=0.35, shade=(0.33, 0.18, 0.15)),
        "gesicht": tone("Gesicht", (0.19, 0.1, 0.09), var=0.03, edge=0.05, ao=0.3, shade=(0.1, 0.05, 0.05)),
        "sand": tone("Sand", (0.92, 0.53, 0.2), var=0.05, edge=0.16, ao=0.3, shade=(0.6, 0.35, 0.17)),
        "sand_dunkel": tone("Sand_dunkel", (0.8, 0.44, 0.17), var=0.05, edge=0.14, ao=0.3, shade=(0.5, 0.29, 0.14)),
        "beige": tone("Beige", (0.86, 0.69, 0.5), var=0.04, edge=0.12, ao=0.3, shade=(0.58, 0.44, 0.34)),
        "ocker": tone("Ocker", (0.95, 0.6, 0.16), kind="haut", var=0.04, edge=0.12, ao=0.4, shade=(0.6, 0.34, 0.11)),
        "rot": tone("Rost", (0.8, 0.31, 0.21), kind="haut", var=0.05, edge=0.12, ao=0.45, shade=(0.42, 0.12, 0.08)),
        "rot_hell": tone("Rost_hell", (0.92, 0.5, 0.27), kind="haut", var=0.04, edge=0.1, ao=0.3, shade=(0.55, 0.22, 0.1)),
        "leder": tone("Leder", (0.5, 0.27, 0.13), kind="haut", var=0.05, edge=0.14, ao=0.3, shade=(0.22, 0.11, 0.07)),
        "edel": tone("Edelstein", (1.0, 0.72, 0.1), kind="glanz", var=0.03, edge=0.32, ao=0.12, shade=(0.88, 0.42, 0.02)),
        "glut": look("Leuchten", (1.0, 0.82, 0.2), rough=0.4, emit=(1.0, 0.76, 0.14), strength=2.4),
    }


# ---------------------------------------------------------------- Bausteine

def bone_pt(arm, n, t=0.0):
    b = arm.data.bones["mixamorig:" + n]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)




def rock(name, c, semi, seed=0, n=22, bevel=0.03, jitter=0.12):
    """Steinknolle: Hülle aus Punkten auf einem Ellipsoid, leicht unregelmäßig (große ruhige Flächen)"""
    rnd = random.Random(seed)
    pts = []
    g = math.pi * (3 - math.sqrt(5))
    for i in range(n):
        z = 1 - 2 * (i + 0.5) / n; r = math.sqrt(1 - z * z); a = g * i
        f = 1 + rnd.uniform(-jitter, jitter) * 0.5
        pts.append((c[0] + semi[0] * r * math.cos(a) * f, c[1] + semi[1] * r * math.sin(a) * f, c[2] + semi[2] * z * f))
    return hull(name, pts, bevel)


def frame_at(a, b):
    """Rahmen entlang a->b: (Richtung, quer, tief)"""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    side = d.cross(Vector((0, 1, 0)))
    if side.length < 0.2:
        side = d.cross(Vector((1, 0, 0)))
    side.normalize()
    return d, side, d.cross(side).normalized()


def wrap(name, a, b, t0, t1, r0, r1, n=10, tilt=0.0, bulge=0.015, roll=0.0, edge=0.022, inner=0.7, jag=0.0):
    """breite flache Wicklung um ein Glied (a->b) von t0 bis t1 (Anteile der Länge, auch über die Enden hinaus),
    Außenradius r0..r1, leicht schräg gewickelt (tilt), Mitte leicht gewölbt (bulge). Die Kanten sind im Querschnitt
    gerundet (kein Fasen-Modifikator: wenige Dreiecke); innen offen zum Glied hin – ein Band, keine Röhre.
    jag: Ränder unregelmäßig gezackt (Anteil der Gliedlänge; Leuchtfuge)."""
    a, b = Vector(a), Vector(b)
    d, side, dep = frame_at(a, b)
    L = (b - a).length
    u0, u1 = t0 * L, t1 * L
    e = min(edge, (u1 - u0) * 0.3)
    rm = (r0 + r1) / 2 + bulge
    frames = []
    JG = (0.9, -0.6, 0.3, -1.0, 0.7, -0.2, 1.0, -0.8, 0.1, -0.4, 0.6, -0.9)
    for k in range(n):
        j0, j1 = JG[k % 12] * jag * L, JG[(k * 5 + 3) % 12] * jag * L
        prof = [(u0 + j0, r0 - e * 0.9), (u0 + j0 + e * 0.55, r0 - e * 0.12), ((u0 + u1) / 2, rm), (u1 + j1 - e * 0.55, r1 - e * 0.12),
                (u1 + j1, r1 - e * 0.9), (u1 + j1, min(r0, r1) * inner), (u0 + j0, min(r0, r1) * inner)]
        ang = RAD(roll) + k * 2 * math.pi / n
        uv = side * math.cos(ang) + dep * math.sin(ang)
        sh = tilt * L * math.cos(ang)
        frames.append([a + d * (u + sh) + uv * r for u, r in prof])
    o = sweep(name, frames, closed=True, bevel=0.0)
    return o


def cloth(name, a0, a1, step, prof, thick, center=(0.0, CY), closed=False, keys=(), simple=False, zoff=None):
    """Stoff oder Platte um die senkrechte Achse durch center: prof(Winkel) -> [(r, z), …] Außenseite von oben nach
    unten (gleich viele Punkte je Winkel); Wandstärke nach innen senkrecht zum Querschnitt. Winkel 0 = vorn (−y),
    positiv zur linken Körperseite (+x). keys: zusätzliche Winkel (Spitzen und Kerben des Saums). Ohne Fase: der
    Querschnitt ist selbst weich, glatt schattiert (wenige Dreiecke). simple: Innenseite nur aus zwei Punkten (bei
    Teilen, deren Innenseite verdeckt ist); zoff(Winkel): Höhenversatz (schräg gewickelte Lagen)."""
    angs = set()
    a = a0
    while a < a1 - 1e-6:
        angs.add(round(a, 4)); a += step
    angs.add(round(a1, 4))
    for k in keys:
        if a0 <= k <= a1:
            angs.add(round(k, 4))
    angs = sorted(angs)
    if closed:
        angs = [x for x in angs if x < a0 + 360 - 1e-6]
    frames = []
    c = Vector((center[0], center[1], 0.0))
    for a in angs:
        P = prof(a)
        if zoff is not None:
            dz = zoff(a); P = [(r, z + dz) for r, z in P]
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0.0))
        outer, inner = [], []
        for i, (r, z) in enumerate(P):
            r0, z0 = P[max(i - 1, 0)]; r1, z1 = P[min(i + 1, len(P) - 1)]
            tr, tz = r1 - r0, z1 - z0
            L = math.hypot(tr, tz) or 1.0
            nr, nz = tz / L, -tr / L                       # nach innen bzw. unten
            outer.append(c + d * r + Vector((0, 0, z)))
            inner.append(c + d * (r + nr * thick) + Vector((0, 0, z + nz * thick)))
        if simple is True:
            inner = [inner[0], inner[-1]]
        elif simple:                                     # nur jeder n-te Innenpunkt (gebogene Querschnitte)
            inner = [p for i, p in enumerate(inner) if i % simple == 0 or i == len(inner) - 1]
        frames.append(outer + inner[::-1])
    o = sweep(name, frames, closed=closed, bevel=0.0)
    return o


def blend(keys, a, p=2.0):
    """Querschnitte je Winkel überblenden: keys = {"f": vorn, "s": Seite, "b": hinten} (Listen von (r, z));
    p > 2 hält vorn und hinten länger schmal (Tuch liegt an, statt als Scheibe abzustehen)"""
    f = math.cos(RAD(a)); s_ = abs(math.sin(RAD(a)))
    af = abs(f) ** p; as_ = s_ ** p
    tot = af + as_
    wf, wb, ws = (af / tot if f > 0 else 0.0), (af / tot if f <= 0 else 0.0), as_ / tot
    return [(wf * pf[0] + ws * ps[0] + wb * pb[0], wf * pf[1] + ws * ps[1] + wb * pb[1]) for pf, ps, pb in zip(keys["f"], keys["s"], keys["b"])]


def notch(a, every, depth, phase=0.0):
    """Kerben am Saum: Zickzack mit der Teilung every (Grad), Tiefe depth; breite kurze Zacken statt Fransen"""
    u = ((a + phase) / every) % 1.0
    return depth * (1.0 - abs(u - 0.5) * 2.0)


def notch_keys(a0, a1, every, phase=0.0):
    """Winkel der Spitzen und Kerben (damit der Saum scharfe Zacken bekommt)"""
    out = []
    k = math.floor((a0 + phase) / every) - 1
    while True:
        for h in (0.0, 0.5):
            a = (k + h) * every - phase
            if a > a1:
                return out
            if a >= a0:
                out.append(a)
        k += 1


def ell_r(a, rx, ry):
    """Abstand einer Ellipse (rx quer, ry tief) von der Mitte unter dem Winkel a"""
    s_, c = math.sin(RAD(a)), math.cos(RAD(a))
    return 1.0 / math.sqrt((s_ / rx) ** 2 + (c / ry) ** 2)


def flat_piece(name, pts, thick, bevel=0.006):
    """ebenes Teil mit eingezogenem Umriss (Latz mit Zacken): pts = Umriss (x, z), liegt bei y = 0, Stärke nach
    hinten (+y); vor dem Zerlegen die Flächenrichtung berechnen (Regel aus kantig.py)"""
    bm = bmesh.new()
    vs = [bm.verts.new((x, 0.0, z)) for x, z in pts]
    f = bm.faces.new(vs)
    f.normal_update()
    if f.normal.y > 0:
        bmesh.ops.reverse_faces(bm, faces=[f]); f.normal_update()
    bmesh.ops.triangulate(bm, faces=[f])
    o = finish(name, bm, smooth=False)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; apply_mod(o, md)
    return harden(o, bevel, 1)


def arc_block(name, a0, a1, r_out, depth, z0, z1, center, n=3, lean=0.0, bevel=0.012):
    """Block auf einem Bogenstück (Kronenband): Winkel a0..a1, Unterkante z0(a), Oberkante z1(a) (Zahl oder Funktion),
    Außenradius r_out, Stärke depth nach innen; lean: Oberkante steht so viel weiter außen"""
    f0 = z0 if callable(z0) else (lambda a, v=z0: v)
    f1 = z1 if callable(z1) else (lambda a, v=z1: v)
    c = Vector((center[0], center[1], 0))
    pts = []
    for i in range(n):
        a = a0 + (a1 - a0) * i / (n - 1)
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0))
        for r, zf, l in ((r_out, f0, 0.0), (r_out, f1, lean), (r_out - depth, f0, 0.0), (r_out - depth, f1, lean)):
            pts.append(c + d * (r + l) + Vector((0, 0, zf(a))))
    return hull(name, pts, bevel)


# ---------------------------------------------------------------- Gewichte

def torso_w(co):
    """Rumpf nach der Höhe auf Becken und Wirbel verteilen"""
    z = co.z
    keys = [(0.72, "Hips"), (0.88, "Spine"), (1.0, "Spine1"), (1.12, "Spine2")]
    if z <= keys[0][0]:
        return {"mixamorig:Hips": 1.0}
    if z >= keys[-1][0]:
        return {"mixamorig:Spine2": 1.0}
    for (z0, b0), (z1, b1) in zip(keys, keys[1:]):
        if z0 <= z <= z1:
            f = smooth((z - z0) / (z1 - z0))
            return {"mixamorig:" + b0: 1 - f, "mixamorig:" + b1: f}


JOINT = {"Left": Vector((0.511, 0.022, 1.207)), "Right": Vector((-0.501, 0.031, 1.207))}

def cape_w(co, reach=0.34, soft=0.17, share=0.8):
    """Tuch: am Rumpf (Spine2); über den Schultern geht es mit dem Oberarm mit (innerhalb reach um das Gelenk),
    damit das Heben der Fäuste die Schultern nicht durch das Tuch stößt"""
    w = torso_w(co)
    side = "Left" if co.x > 0 else "Right"
    d = (co - JOINT[side]).length
    k = smooth((reach - d) / soft) * smooth((abs(co.x) - 0.24) / 0.16)
    if k > 0:
        w = {b: v * (1 - k) for b, v in w.items()}
        w["mixamorig:%sArm" % side] = w.get("mixamorig:%sArm" % side, 0) + share * k
        w["mixamorig:%sShoulder" % side] = w.get("mixamorig:%sShoulder" % side, 0) + (1 - share) * k
    return w


# Tuch am Oberarm: Reichweite um das Schultergelenk, weicher Rand; ab |x|, Breite; ab y (vorn), Breite
TW = (0.45, 0.1, 0.58, 0.1, 0.4, 0.15)


TW_UP, TW_Z0, TW_ZS = 0.6, 0.05, 0.1


def tuch_w(co):
    """rotes Tuch: Grundgewichte wie die Brust; der Fall über der Schulterkugel geht ganz mit dem Oberarm (sonst
    stößt der gehobene Arm hindurch), zum Schal hin weich auslaufend; vorn die Schärpe bleibt am Rumpf"""
    w = chest_w(co)
    side = "Left" if co.x > 0 else "Right"
    d = (co - JOINT[side]).length
    reach, soft, x0, xs, y0, ys = TW
    k = smooth((reach - d) / soft) * smooth((abs(co.x) - x0) / xs) * smooth((co.y + y0) / ys)
    if k > 0:
        # über dem Gelenk geht das Tuch mit der Schulter, sonst dreht es beim gehobenen Arm nach innen in den Schal
        up = k * TW_UP * smooth((co.z - JOINT[side].z - TW_Z0) / TW_ZS)
        k -= up
        w = {b: v * (1 - k - up) for b, v in w.items()}
        w["mixamorig:%sArm" % side] = w.get("mixamorig:%sArm" % side, 0) + k
        w["mixamorig:%sShoulder" % side] = w.get("mixamorig:%sShoulder" % side, 0) + up
    return w


def chest_w(co):
    w = torso_w(co)
    side = "Left" if co.x > 0 else "Right"
    k = smooth((abs(co.x) - 0.26) / 0.16) * smooth((co.z - 1.05) / 0.1) * 0.6 * smooth((1.58 - co.z) / 0.3)   # unter dem Schal am Rumpf, weich zum Hals hin auslaufend
    if k > 0:
        w = {b: v * (1 - k) for b, v in w.items()}
        w["mixamorig:%sShoulder" % side] = k
    return w


# ---------------------------------------------------------------- Skelett: Arme der Vorlage

def shorten_arms(arm, upper=0.8, fore=0.78):
    """Ober- und Unterarm kürzen (Vorlage: Fäuste hängen auf Kniehöhe, nicht am Boden); gleichmäßig skaliert und als
    Ruhelage übernommen, die Hand behält ihre Größe. Die Clips drehen nur, sie laufen mit den kürzeren Knochen weiter."""
    saved = arm.animation_data.action if arm.animation_data else None
    if arm.animation_data:
        arm.animation_data.action = None
    arm.data.pose_position = 'POSE'
    for pb in arm.pose.bones:
        pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0); pb.rotation_euler = (0, 0, 0); pb.scale = (1, 1, 1)
    for side in ("Left", "Right"):
        arm.pose.bones["mixamorig:%sArm" % side].scale = (upper,) * 3
        arm.pose.bones["mixamorig:%sForeArm" % side].scale = (fore / upper,) * 3
        arm.pose.bones["mixamorig:%sHand" % side].scale = (1.0 / fore,) * 3
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode='OBJECT')
    if saved:
        arm.animation_data.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


def spread_arms(arm, deg=14.0):
    """Oberarme in allen Clips um deg Grad weiter vom Körper abspreizen (Vorlage: Arme hängen schräg nach außen,
    die Fäuste neben dem Körper statt davor); danach legt fix_elbows die Unterarme neu"""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a, b = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        for f in range(a, b + 1):
            sc.frame_set(f)
            S = PB["mixamorig:Spine2"].matrix.to_3x3()
            lat = S.col[0].normalized()
            up = Vector((0, 0, 1)); fwd = lat.cross(up).normalized()
            for side in ("Left", "Right"):
                ub = PB["mixamorig:%sArm" % side]
                out = lat if side == "Left" else -lat
                R = Matrix.Rotation(RAD(deg), 4, fwd)
                d0 = (ub.tail - ub.head).normalized()
                if (R.to_3x3() @ d0).dot(out) < d0.dot(out):
                    R = Matrix.Rotation(-RAD(deg), 4, fwd)
                head = ub.matrix.translation.copy()
                M = Matrix.Translation(head) @ R @ Matrix.Translation(-head) @ ub.matrix
                q = arm.convert_space(pose_bone=ub, matrix=M, from_space='POSE', to_space='LOCAL').to_quaternion()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sArm"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sArm" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- Arme spiegelgleich (Kommentar Runde 5: linke Faust verdreht)

def mirror_left(parts):
    """Teile der rechten Körperseite als exaktes Spiegelbild auf die linke Seite (Ebene x = 0) kopieren; Namen und
    Knochengruppen Right -> Left"""
    out = []
    for o in parts:
        c = mirror_x(o, o.name.replace("Right", "Left"))
        for g in c.vertex_groups:
            g.name = g.name.replace("Right", "Left")
        out.append(c)
    return out


def mirror_hand_roll(arm):
    """Ruhelage der linken Hand als Spiegelbild der rechten drehen: im Mixamo-Skelett sind die Rollen links und
    rechts nicht gespiegelt (linke Hand um ihre Achse um 180 Grad verdreht). Faust und pose_hands rechnen mit
    gespiegelten Händen (Daumen +X, Handfläche rechts +Z, links −Z); ohne Korrektur zeigt die linke Faust in der
    Ruhehaltung den Handrücken nach vorn. Die Handdrehung in den Clips setzt pose_hands danach neu."""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    mw = arm.matrix_world.to_3x3()
    S = mw.inverted() @ Matrix.Diagonal((-1.0, 1.0, 1.0)) @ mw
    r, l = eb["mixamorig:RightHand"], eb["mixamorig:LeftHand"]
    l.align_roll(-(S @ r.z_axis))
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


GROW = 1.15        # Oberkörper (Kommentar Runde 5): Rumpf, Schultern, Schal und Kopf 15 % größer, Arme und Beine nicht


def grow_upper(arm, parts, s=GROW):
    """präsenter Oberkörper: alles über dem Becken um s vergrößern (um den Kopf des Spine-Knochens), Arme und Beine
    behalten ihre Größe und gehen nur mit dem Schultergelenk mit. Gebaut wird in der alten Größe; hier werden Skelett
    und fertige Teile gemeinsam umgestellt: Spine in der Pose skaliert (Oberarme erben die Größe nicht), alle Teile
    mit ihren Gewichten verformt, danach die Pose als Ruhelage übernommen (wie shorten_arms). Weil Stoff, Schal,
    Kopf und Rumpf gemeinsam wachsen, bleiben Lagen und Abstände ähnlich (um s vergrößert)."""
    ad = arm.animation_data
    saved = ad.action if ad else None
    if ad:
        ad.action = None
    arm.data.pose_position = 'POSE'
    for pb in arm.pose.bones:
        pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0); pb.rotation_euler = (0, 0, 0); pb.scale = (1, 1, 1)
    keep = {}
    for n in ("mixamorig:LeftArm", "mixamorig:RightArm"):
        keep[n] = arm.data.bones[n].inherit_scale
        arm.data.bones[n].inherit_scale = 'NONE'
    arm.pose.bones["mixamorig:Spine"].scale = (s, s, s)
    bpy.context.view_layer.update()
    mods = []
    for o in parts:
        md = o.modifiers.new("Wachsen", 'ARMATURE'); md.object = arm; md.use_vertex_groups = True
        mods.append((o, md))
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    for o, md in mods:
        ev = o.evaluated_get(dg)
        me = ev.to_mesh()
        co = [v.co.copy() for v in me.vertices]
        ev.to_mesh_clear()
        o.modifiers.remove(md)
        for v, c in zip(o.data.vertices, co):
            v.co = c
        o.data.update()
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE'); bpy.ops.pose.armature_apply(selected=False); bpy.ops.object.mode_set(mode='OBJECT')
    for n, v in keep.items():
        arm.data.bones[n].inherit_scale = v
    for pb in arm.pose.bones:
        pb.scale = (1, 1, 1)
    if ad:
        ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- Körper

def facet_limb(name, a, b, radii, n=7, seed=0, jitter=0.1, bevel=0.025):
    """kantiger Steinstrang: Hülle aus leicht verdrehten, unregelmäßigen Vielecken entlang a->b (große facettierte
    Flächen wie in der Vorlage statt glatter Röhren)"""
    a, b = Vector(a), Vector(b)
    d, side, dep = frame_at(a, b)
    rnd = random.Random(seed)
    pts = []
    for i, r in enumerate(radii):
        c = a.lerp(b, i / (len(radii) - 1))
        for k in range(n):
            ang = k * 2 * math.pi / n + i * 0.45 + rnd.uniform(-0.18, 0.18)
            pts.append(c + (side * math.cos(ang) + dep * math.sin(ang)) * r * (1 + rnd.uniform(-jitter, jitter)))
    return hull(name, pts, bevel)


# Rumpfquerschnitte (z, rx, ry, dy) – auch für Tuch und Band, die darauf liegen
CHEST = [(1.41, 0.2, 0.17, 0.03), (1.36, 0.34, 0.23, 0.02), (1.25, 0.45, 0.29, 0.02), (1.08, 0.48, 0.32, 0.0), (0.95, 0.4, 0.29, -0.01)]


KX = 0.11         # Beine weiter außen als die Knochen (breiter Stand)


# Bauch (z, rx, ry, dy): oben in der Brust, vorn gewölbt, im Gürtel knapp innerhalb (Gürtel innen etwa 0,365 x 0,275)
BELLY = [(1.07, 0.45, 0.31, -0.01), (0.99, 0.43, 0.315, -0.02), (0.93, 0.405, 0.3, -0.018), (0.885, 0.352, 0.262, -0.008),
         (0.87, 0.232, 0.158, 0.0), (0.83, 0.225, 0.15, 0.0)]


def belly_r(x, z):
    """Vorderseite des Bauchs: y an der Stelle x in der Höhe z (Ellipse aus BELLY)"""
    R = BELLY
    for (z0, x0, y0, d0), (z1, x1, y1, d1) in zip(R, R[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            rx, ry, dy = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, d0 + (d1 - d0) * t
            break
    else:
        z0, rx, ry, dy = R[0] if z > R[0][0] else R[-1]
    u = min(abs(x) / rx, 0.999)
    return CY + dy - ry * math.sqrt(1 - u * u), rx, ry


def belly_pt(x, z, d):
    """Punkt auf der Bauchoberfläche (vorn) um d entlang der Flächennormale nach außen versetzt"""
    y, rx, ry = belly_r(x, z)
    n = Vector((x / (rx * rx), (y - CY) / (ry * ry), 0.0)).normalized()
    return Vector((x, y, z)) + n * d


def belly_w(co):
    """Bauch: im Gürtel ganz am Becken (wie der Gürtel), nach oben in die Rumpfgewichte"""
    f = smooth((co.z - 0.9) / 0.13)
    w = {b: v * f for b, v in torso_w(co).items()}
    w["mixamorig:Hips"] = w.get("mixamorig:Hips", 0.0) + 1 - f
    return w




def surf(a, z):
    """Abstand der Rumpfoberfläche von der Körperachse unter dem Winkel a in der Höhe z"""
    R = CHEST
    if z >= R[0][0]:
        return ell_r(a, R[0][1], R[0][2])
    if z <= R[-1][0]:
        return ell_r(a, R[-1][1], R[-1][2])
    for (z0, x0, y0, _), (z1, x1, y1, _) in zip(R, R[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return ell_r(a, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t)


def build_body(arm, M):
    st = []
    segs(1)
    # Rumpf: Brust sehr breit, Bauch, Becken; unregelmäßige Hüllen -> wenige große Facetten
    def facet_rings(name, rings, n, seed, jit, zj=0.02):
        rnd = random.Random(seed)
        pts = []
        for z, rx, ry, dy in rings:
            for k in range(n):
                a_ = RAD(22.5) + k * 2 * math.pi / n + rnd.uniform(-0.12, 0.12)
                f = 1 + rnd.uniform(-jit, jit)
                pts.append((rx * f * math.sin(a_), CY + dy - ry * f * math.cos(a_), z + rnd.uniform(-zj, zj)))
        return hull(name, pts, 0.03)
    chest = facet_rings("Brust", CHEST, 10, 5, 0.06)
    # Bauch (Kommentar Runde 5: „von der Brust zum Unterkörper geht nichts“): ein voller Steinkörper von der Brust bis
    # in den Gürtel, oben so breit wie die Brust, vorn leicht gewölbt; im Gürtel knapp innerhalb seiner Innenseite,
    # darunter schlank (dort liegen Schürze, Saum und Lappen in eigenen Lagen)
    belly = facet_rings("Bauch", BELLY, 10, 6, 0.02, zj=0.004)
    waist = facet_rings("Taille", [(0.885, 0.235, 0.155, 0.0), (0.72, 0.235, 0.155, 0.0)], 8, 8, 0.03)
    pelvis = facet_rings("Becken", [(0.76, 0.235, 0.155, 0.0), (0.64, 0.25, 0.2, 0.0), (0.57, 0.12, 0.11, 0.0)], 8, 7, 0.04)
    tag(give(waist, M["stein"]), torso_w); st.append(waist)
    tag(give(chest, M["stein"]), chest_w); tag(give(belly, M["stein"]), belly_w); tag(give(pelvis, M["stein"]), torso_w)
    st += [chest, belly, pelvis]
    # zwei große Brustplatten (dunkler Stein, etwas heller, facettiert)
    for s_ in (-1, 1):
        for nm, (z0, z1, x0, x1, y0) in (("Brustplatte", (0.98, 1.16, 0.03, 0.3, CY - 0.33)),):
            q = [(s_ * x0, z0), (s_ * x1, z0 + 0.02), (s_ * (x1 - 0.02), z1), (s_ * (x0 + 0.01), z1 - 0.01)]
            if s_ < 0:
                q = q[::-1]
            o = tslab(nm + ("L" if s_ > 0 else "R"), q, y0, y0 + 0.18, 0.9, bevel=0.018, dome=0.02)
            tag(give(o, M["stein_hell"]), torso_w); st.append(o)
    # Bauchplatten: zwei Reihen gewölbter Steinplatten, die der Bauchform folgen (kein Spalt, nicht abstehend);
    # Fugen dazwischen, jede Platte etwas anders geneigt
    rnd = random.Random(17)
    for row, (z0, z1) in enumerate(((0.9, 0.963), (0.972, 1.04))):
        for col, (x0, x1) in enumerate(((0.012, 0.175), (0.185, 0.31))):
            for s_ in (-1, 1):
                pts = []
                for x in (x0, (x0 + x1) / 2, x1):
                    for z in (z0, (z0 + z1) / 2, z1):
                        bulge = 0.012 if (x, z) == ((x0 + x1) / 2, (z0 + z1) / 2) else 0.0
                        ex = 0.006 if x in (x0, x1) and z in (z0, z1) else 0.0      # Ecken gebrochen
                        for d in (-0.02, 0.014 + bulge - ex + rnd.uniform(-0.003, 0.003)):
                            pts.append(belly_pt(s_ * x, z, d))
                o = hull("Bauchplatte%d%d%s" % (row, col, "L" if s_ > 0 else "R"), pts, 0.008, segs=1)
                tag(give(o, M["stein_hell"]), belly_w); st.append(o)
    # Schulterkugel (dreht um das Gelenk, deckt es in jeder Haltung) und Oberarm: rechts gebaut, links gespiegelt
    side, s_ = "Right", -1
    sh, el = bone_pt(arm, side + "Arm"), bone_pt(arm, side + "ForeArm")
    ball = rock("Schulter" + side, tuple(sh + Vector((s_ * 0.01, 0, 0.02))), (0.15, 0.145, 0.145), seed=3 + s_, n=16, bevel=0.03)
    up = facet_limb("Oberarm" + side, sh, el - (el - sh).normalized() * 0.05, [0.13, 0.145, 0.15], n=7, seed=13 + s_)
    ra = rigid([give(ball, M["stein"]), give(up, M["stein"])], "mixamorig:%sArm" % side)
    st += ra + mirror_left(ra)
    # (Unterarm: nur die drei Steinbänder in build_limbs, kein verdeckter Kern darunter; Beine: die drei Steinbänder
    # füllen das Bein vom Fußblock bis unter die Schürze, build_limbs)
    return st


def build_feet(arm, M):
    """kurze, breite Blockfüße aus dunklem Stein mit gebrochenen Kanten und einer Bruchkerbe oben außen; vorn zwei
    verschieden große ockerfarbene Zehensteine VOR dem Block (nicht eingesunken), hinten ein Fersenstein. Linker und
    rechter Fuß unterscheiden sich leicht (eigener Zufall je Seite)."""
    st = []
    for side, s_ in (("Left", 1), ("Right", -1)):
        rnd = random.Random(61 + s_)
        J = lambda v, d=0.012: v + rnd.uniform(-d, d)
        Q = lambda pts: [(s_ * (x + KX - 0.08), y, z) for x, y, z in pts]
        segs(1)
        block = [(0.08, -0.215, 0.0), (0.49, -0.215, 0.0), (0.07, 0.225, 0.0), (0.5, 0.225, 0.0),
                 (0.06, -0.2, 0.07), (0.515, -0.195, 0.06), (0.055, 0.215, 0.08), (0.515, 0.23, 0.06),
                 (0.085, -0.19, J(0.17)), (0.48, -0.185, J(0.15)), (0.3, -0.2, J(0.16)),
                 (0.13, -0.11, J(0.27, 0.008)), (0.44, -0.1, J(0.26, 0.008)), (0.12, 0.17, J(0.24, 0.008)), (0.45, 0.18, J(0.235, 0.008)),
                 (0.28, -0.155, J(0.235, 0.008)), (0.29, 0.225, J(0.21, 0.008)), (0.03 + J(0.0), 0.02, 0.16), (0.535, J(0.04), 0.15)]
        # gebrochene Kanten und Facetten: kleine Abplatzer an den Oberkanten, leicht vorstehende Flächen an den Seiten
        block += [(J(0.2, 0.03), -0.207, J(0.215, 0.015)), (J(0.39, 0.03), -0.2, J(0.2, 0.015)),
                  (0.022, J(-0.09, 0.03), J(0.11, 0.025)), (0.026, J(0.13, 0.03), J(0.1, 0.025)),
                  (0.548, J(-0.06, 0.03), J(0.1, 0.025)), (0.54, J(0.15, 0.03), J(0.09, 0.025)),
                  (J(0.21, 0.03), 0.236, J(0.15, 0.015)), (J(0.4, 0.03), 0.24, J(0.13, 0.015)),
                  (J(0.28, 0.03), J(0.04, 0.03), J(0.272, 0.006)), (0.07, J(-0.205, 0.005), J(0.1, 0.02)), (0.5, J(0.215, 0.005), J(0.1, 0.02))]
        foot = flat_normals(hull("Fuss" + side, Q(block), bevel=0.012), angle=34.0)
        # Bruchkerbe oben außen am Block (Stück herausgebrochen)
        cut = hull("_Kerbe", Q([(x, y, z) for x in (0.38, 0.6) for y in (-0.06, 0.1) for z in (0.2, 0.4)]), bevel=0.0)
        place(cut, rot=(0, 0, s_ * 25), pivot=Q([(0.49, 0.02, 0.3)])[0])
        place(cut, rot=(0, s_ * -20, 0), pivot=Q([(0.49, 0.02, 0.3)])[0])
        md = foot.modifiers.new("Kerbe", 'BOOLEAN'); md.operation = 'DIFFERENCE'; md.object = cut; md.solver = 'EXACT'
        apply_mod(foot, md)
        bpy.data.objects.remove(cut, do_unlink=True)
        parts = [give(foot, M["stein"])]
        # zwei Zehensteine: innen kleiner und flacher, außen größer mit schräger Oberkante
        toes = ([(0.06, -0.228, 0.0), (0.245, -0.228, 0.0), (0.07, -0.345, 0.0), (0.235, -0.35, 0.0),
                 (0.07, -0.228, J(0.17)), (0.235, -0.228, J(0.16)), (0.09, -0.32, J(0.12)), (0.22, -0.33, J(0.11)), (0.15, -0.36, 0.05)],
                [(0.265, -0.228, 0.0), (0.525, -0.228, 0.0), (0.275, -0.37, 0.0), (0.51, -0.36, 0.0),
                 (0.275, -0.228, J(0.215)), (0.515, -0.228, J(0.19)), (0.29, -0.345, J(0.16)), (0.495, -0.34, J(0.12)), (0.4, -0.385, 0.06), (0.52, -0.3, 0.17)])
        for i, pts in enumerate(toes):
            parts.append(give(hull("Zehenstein%d" % i + side, Q(pts), bevel=0.018), M["sand"]))
        heel = hull("Fersenstein" + side, Q([(0.33, 0.25, 0.0), (0.52, 0.25, 0.0), (0.34, 0.33, 0.0), (0.51, 0.32, 0.0),
                                             (0.34, 0.25, J(0.16)), (0.51, 0.25, J(0.14)), (0.35, 0.31, 0.11), (0.5, 0.3, 0.12)]), bevel=0.016)
        parts.append(give(heel, M["sand_dunkel"]))
        st += rigid(parts, "mixamorig:%sFoot" % side)
    return st


def fix_feet(arm, out_deg=2.0):
    """Fußspitzen in allen Clips gerade nach vorn (out_deg Grad nach außen): die Lauf- und Angriffsbewegung des
    Kolosses dreht die Füße 5–10 Grad nach innen; je Bild wird der Fußknochen um die Hochachse zurückgedreht"""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    mw = arm.matrix_world.to_3x3()
    for act in [a for a in bpy.data.actions if any('mixamorig:LeftFoot"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a, b = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        for f in range(a, b + 1):
            sc.frame_set(f)
            for side, s_ in (("Left", 1), ("Right", -1)):
                pb = PB["mixamorig:%sFoot" % side]
                R = mw @ pb.matrix.to_3x3() @ pb.bone.matrix_local.to_3x3().inverted() @ mw.inverted()
                fwd = R @ Vector((0, -1, 0))                  # Fußspitze, von oben gesehen
                if Vector((fwd.x, fwd.y)).length > 0.5:
                    yaw = math.degrees(math.atan2(fwd.x, -fwd.y))
                else:                                        # steiler Fuß (Rennen): Querachse
                    lat = R @ Vector((1, 0, 0))
                    yaw = math.degrees(math.atan2(lat.y, lat.x))
                delta = RAD(s_ * out_deg - yaw)
                up = (mw.inverted() @ Vector((0, 0, 1))).normalized()          # Hochachse im Skelettraum
                head = pb.matrix.translation.copy()
                M = Matrix.Translation(head) @ Matrix.Rotation(delta, 4, up) @ Matrix.Translation(-head) @ pb.matrix
                q = arm.convert_space(pose_bone=pb, matrix=M, from_space='POSE', to_space='LOCAL').to_quaternion()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sFoot"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sFoot" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


def fix_arms(arm, deg=10.0, clip_name="Attack", ramp=4.0):
    """Angriff: Oberarme um deg Grad vom Rumpf weg (Unterarme und Fäuste laufen sonst knapp vor der Brust durch
    das rote Tuch); je Bild wird der Oberarmknochen um die Achse quer zu Arm und Außenrichtung gedreht. Erstes und
    letztes Bild bleiben unverändert (Übergang zu den anderen Clips), dazwischen über ramp Bilder ein- und ausgeblendet"""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    mw = arm.matrix_world.to_3x3()
    for act in [a for a in bpy.data.actions if a.name.split("|")[-1].lower().startswith(clip_name.lower())]:
        ad.action = act
        a, b = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        for f in range(a, b + 1):
            sc.frame_set(f)
            for side, s_ in (("Left", 1), ("Right", -1)):
                pb = PB["mixamorig:%sArm" % side]
                dw = (mw @ pb.matrix.to_3x3().col[1]).normalized()        # Oberarm in Weltrichtung
                ax = dw.cross(Vector((s_, 0, 0)))
                if ax.length < 1e-4:
                    q = pb.rotation_quaternion.copy()
                else:
                    ax = (mw.inverted() @ ax).normalized()
                    head = pb.matrix.translation.copy()
                    k = smooth((f - a) / ramp) * smooth((b - f) / ramp)
                    M = Matrix.Translation(head) @ Matrix.Rotation(RAD(deg * k), 4, ax) @ Matrix.Translation(-head) @ pb.matrix
                    q = arm.convert_space(pose_bone=pb, matrix=M, from_space='POSE', to_space='LOCAL').to_quaternion()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sArm"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sArm" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- Kopf: Stirnplatte, Fortsätze, Augen

DZH = 0.08 + 0.06   # Kopf sitzt höher (Kommentar Runde 4 und 5): Gesicht und Augen ganz über dem Schalrand
HS = 1.06 / 1.15   # Größe wie Stand 4; der Oberkörper wächst danach um GROW (grow_upper)


def build_head(M):
    st, pl = [], []
    segs(2)
    # dunkler Schädel und Gesichtsmulde
    skull = rock("Schaedel", tuple(HC + Vector((0, 0.03, 0.02))), (0.2, 0.19, 0.21), seed=21, n=20, bevel=0.03)
    face = tslab("Gesicht", [(-0.15, 1.5), (0.15, 1.5), (0.17, 1.42), (0.12, 1.36), (-0.12, 1.36), (-0.17, 1.42)], HC.y - 0.175, HC.y + 0.0, 0.9, bevel=0.03, dome=0.02)
    st += [give(skull, M["stein"]), give(face, M["gesicht"])]
    cc = (0.0, HC.y + 0.02)
    yf = cc[1] - 0.255
    # Stirnplatte = Braue über der Gesichtsmulde: hohe Raute in der Mitte (unten spitz zwischen den Augen, oben spitz),
    # links und rechts breite Flügel, die außen als Hörner nach oben biegen (Lippe nach außen); kein Ring um den Kopf
    st.append(give(tslab("Stirnraute", [(0.0, 1.455), (0.145, 1.625), (0.0, 1.85), (-0.145, 1.625)], yf - 0.045, yf + 0.09, 0.85, bevel=0.022, dome=0.045), M["sand"]))
    st.append(give(pyramid_gem("Stirnstein", [(0.0, yf - 0.08, 1.54), (0.07, yf - 0.08, 1.645), (0.0, yf - 0.08, 1.76), (-0.07, yf - 0.08, 1.645)], (0.0, yf - 0.135, 1.65), 0.03), M["edel"]))
    for s_ in (-1, 1):
        wing = arc_block("Stirnfluegel%d" % s_, s_ * 8, s_ * 50, 0.275, 0.085, lambda a: 1.488 + 0.0007 * abs(a), lambda a: 1.615 - 0.0005 * abs(a), cc, n=4, bevel=0.02)
        # Horn: ein Stück, unten schmal am Flügel, oben nach außen gebogen
        hp = []
        for a_, z_, ro in ((40, 1.5, 0.282), (58, 1.5, 0.282), (42, 1.7, 0.29), (52, 1.785, 0.305), (72, 1.79, 0.318), (74, 1.73, 0.314), (60, 1.68, 0.296)):
            dd = Vector((math.sin(RAD(s_ * a_)), -math.cos(RAD(s_ * a_)), 0))
            for r_ in (ro, ro - 0.085):
                hp.append(Vector((cc[0], cc[1], z_)) + dd * r_)
        horn = hull("Stirnhorn%d" % s_, hp, 0.024)
        st += [give(wing, M["sand"]), give(horn, M["sand"])]
        # dunkler Fortsatz hinten seitlich: hoher dicker Dorn, nach oben verjüngt (von vorn hinter der Stirnplatte)
        a = s_ * 122
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0)); c = Vector((cc[0], cc[1], 0)) + d * 0.16
        t_ = Vector((-d.y, d.x, 0))
        base = [c + d * dr + t_ * dt + Vector((0, 0, 1.55)) for dr in (-0.09, 0.09) for dt in (-0.1, 0.1)]
        top = [c + d * (dr + 0.04) + t_ * dt + Vector((0, 0, 1.95 + 0.3 * dr)) for dr in (-0.03, 0.03) for dt in (-0.03, 0.03)]
        st.append(give(hull("Fortsatz%d" % s_, base + top, 0.022), M["dorn"]))
        # Augen: flach, schräg (innen tief, außen hoch), unten rund – leuchtend
        ex = [(0.022, 1.44), (0.066, 1.412), (0.116, 1.412), (0.15, 1.438), (0.154, 1.487), (0.138, 1.497)]
        segs(1)
        e = tslab("Auge%d" % s_, [(s_ * x, z) for x, z in (ex if s_ > 0 else ex[::-1])], HC.y - 0.205, HC.y - 0.16, 0.95, bevel=0.006)
        pl.append(give(e, M["glut"]))
        segs(2)
    # mittlerer Fortsatz: dicker dunkler Steindorn hinter der Stirnplatte
    b0 = Vector((0.0, HC.y + 0.09, 1.5)); tip = Vector((0.0, HC.y + 0.14, 2.0))
    st.append(give(limb("Dorn", [tuple(b0), tuple(b0.lerp(tip, 0.55)), tuple(tip)], [(0.15, 0.13), (0.1, 0.09), 0.02], segs=6, roll=0, bevel=0.018), M["dorn"]))
    piv = Vector((0.0, HC.y, HC.z))
    T = Matrix.Translation(piv + Vector((0, 0, DZH))) @ Matrix.Scale(HS, 4) @ Matrix.Translation(-piv)
    for o in st + pl:
        o.data.transform(T)
    return st, pl


# ---------------------------------------------------------------- Schal und Tuch

# Lagen von innen nach außen: Rumpf -> ockerfarbene Schalzipfel (vorn) -> rotes Tuch (ein dicker Wurf um beide
# Schultern) -> Schal (drei dicke, weiche Wülste eng um den Hals) -> Kopf und Stirnplatte. Alle Teile um dieselbe
# Achse (0, CY). Die Wülste werden an Rumpf und Kopf gemessen (Strahlen von außen auf die fertigen Teile) und so weit
# nach außen gelegt, dass sie mit Luft darüber liegen; das Tuch liegt unter dem untersten Wulst und kommt darunter
# hervor.


def offset_pts(P, d):
    """Querschnitt um d nach innen versetzt (Normale wie in cloth(): nach innen bzw. unten)"""
    out = []
    for i, (r, z) in enumerate(P):
        (r0, z0), (r1, z1) = P[max(i - 1, 0)], P[min(i + 1, len(P) - 1)]
        L = math.hypot(r1 - r0, z1 - z0) or 1.0
        out.append((r + (z1 - z0) / L * d, z - (r1 - r0) / L * d))
    return out


def pick(keys, a):
    """lineare Überblendung von Werten (Zahl oder Tupel) über dem Winkel: keys = [(Winkel, Wert), …]"""
    if a <= keys[0][0]:
        return keys[0][1]
    for (a0, v0), (a1, v1) in zip(keys, keys[1:]):
        if a <= a1:
            t = smooth((a - a0) / (a1 - a0))
            return tuple(x + (y - x) * t for x, y in zip(v0, v1)) if isinstance(v0, tuple) else v0 + (v1 - v0) * t
    return keys[-1][1]


def fsb(v, a):
    """Wert vorn / Seite / hinten (v = (f, s, b)) unter dem Winkel a weich überblenden"""
    s2 = math.sin(RAD(a)) ** 2
    return s2 * v[1] + (1 - s2) * (v[0] if math.cos(RAD(a)) > 0 else v[2])


def ray_radius(objs):
    """r(a, z): äußerste Oberfläche der Teile objs im Halbschnitt unter dem Winkel a in der Höhe z (Strahl von außen
    zur Achse; dazu die Nachbarwinkel ±6 Grad, damit auch Kanten zwischen den Schnitten zählen); 0 = nichts"""
    from mathutils.bvhtree import BVHTree
    vs, fs = [], []
    for o in objs:
        off = len(vs)
        vs += [o.matrix_world @ v.co for v in o.data.vertices]
        fs += [tuple(off + i for i in p.vertices) for p in o.data.polygons]
    tree = BVHTree.FromPolygons(vs, fs)
    cache = {}

    def one(a, z):
        key = (round(a, 2), round(z, 3))
        if key not in cache:
            d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0.0))
            hit = tree.ray_cast(Vector((0.0, CY, z)) + d * 1.6, -d, 1.6)
            cache[key] = 0.0 if hit[0] is None else 1.6 - hit[3]
        return cache[key]
    return lambda a, z: max(one(a + da, z) for da in (-6.0, 0.0, 6.0))


def inside(p, poly):
    """Punkt p im Vieleck poly (Halbschnitt r, z)?"""
    x, y = p
    c = False
    for (x0, y0), (x1, y1) in zip(poly, poly[1:] + poly[:1]):
        if (y0 > y) != (y1 > y) and x < x0 + (y - y0) * (x1 - x0) / (y1 - y0):
            c = not c
    return c


# Wülste des Schals: Name, Mitte in der Höhe (vorn, Seite, hinten), halbe Dicke quer, halbe Höhe, Vorwölbung vorn,
# Neigung über dem Winkel, Abstand zu Rumpf und Kopf (unten; seitlich eigener Wert oder derselbe), Versatz der Wellen. Gelegt in dieser Reihenfolge; ein später gelegter Wulst, der
# einen früheren berührt, wird nach außen geschoben und liegt dann darüber (vorn hängen die unteren so etwas vor,
# vorn links läuft der obere schräg über den mittleren).
ROLLS = (
    ("Schal_Oben", (1.47, 1.61, 1.55), (0.078, 0.062, 0.07), (0.064, 0.046, 0.048), 0.0,
     lambda a: -0.04 * smooth(1.0 - abs(a - 35.0) / 30.0), (0.012, 0.012, 0.02), 1.3, None),
    ("Schal_Mitte", (1.36, 1.515, 1.47), (0.082, 0.072, 0.075), (0.062, 0.046, 0.048), 0.0,
     lambda a: 0.015 * math.sin(RAD(a)), (0.012, 0.012, 0.02), 0.0, None),
    ("Schal_Unten", (1.24, 1.49, 1.42), (0.08, 0.075, 0.07), (0.06, 0.05, 0.048), 0.0,
     lambda a: -0.02 * math.sin(RAD(a)), (0.006, 0.006, 0.008), 2.6, None),
)
ROLL_GAP = 0.009    # Luft zwischen zwei Wülsten
PUSH = (0.93, -0.37)  # ein später gelegter Wulst weicht vorn schräg nach außen und unten aus,
PUSH_S = (1.0, -0.1)  # seitlich und hinten eher nach unten (liegt dann auf den Schultern statt abzustehen)
ROLL_N = 9          # Punkte im Querschnitt eines Wulstes
ROLL_STEP = 15.0    # Winkelschritt
TUCH_T = 0.036      # Stoffstärke des Tuchs
TUCH_GAP = 0.008   # Luft zwischen Tuch und Schal bzw. Rumpf (Kommentar Runde 5: glatt aufliegend)
TUCH_STEP = 15.0    # Winkelschritt des Tuchs (der Saum springt von Schritt zu Schritt: Zacken)


def push_at(a):
    k = math.cos(RAD(a)) ** 2 if math.cos(RAD(a)) > 0 else 0.0
    v = (PUSH_S[0] + (PUSH[0] - PUSH_S[0]) * k, PUSH_S[1] + (PUSH[1] - PUSH_S[1]) * k)
    L = math.hypot(*v)
    return (v[0] / L, v[1] / L)


def roll_shape(R, Z, w, h, ridge, inf=0.0, n=ROLL_N):
    """Querschnitt eines Wulstes: weich, unten etwas flacher (liegt auf), mit einer Faltkante (ridge = Winkel im
    Querschnitt, an dem der Stoff leicht kantig vorsteht)"""
    out = []
    for i in range(n):
        t = RAD(i * 360.0 / n + 18.0)
        k = 1.0 + 0.13 * max(0.0, math.cos(t - RAD(ridge))) ** 6
        out.append((R + (w * k + inf) * math.cos(t), Z + (h * (0.86 if math.sin(t) < 0 else 1.0) * k + inf) * math.sin(t)))
    return out


class Solids:
    """Hindernisse als geschlossene Körper (je Teil ein BVH): Punkt innen oder näher als eps an der Fläche"""
    def __init__(self, objs):
        from mathutils.bvhtree import BVHTree
        self.parts = []
        for o in objs:
            vs = [o.matrix_world @ v.co for v in o.data.vertices]
            lo = Vector([min(v[i] for v in vs) for i in range(3)]); hi = Vector([max(v[i] for v in vs) for i in range(3)])
            self.parts.append((BVHTree.FromPolygons(vs, [tuple(p.vertices) for p in o.data.polygons]), lo, hi, o.name))

    def blocked(self, p, eps=0.0015):
        for tree, lo, hi, nm in self.parts:
            if any(p[i] < lo[i] - 0.02 or p[i] > hi[i] + 0.02 for i in range(3)):
                continue
            loc, n, _, d = tree.find_nearest(p)
            if loc is None:
                continue
            if d < eps or (p - loc).dot(n) < 0:
                return True
        return False


# Wülste von innen nach außen gelegt (oben zuerst, eng am Kopf); der unterste senkt sich seitlich und hinten von oben
# auf Tuch und Schulter (liegt auf, steht nicht ab)
SETTLE = 12        # der unterste Wulst sinkt vorn und hinten höchstens so viele 3-mm-Schritte ab
DROP_FROM = (1.6, 1.6, 1.53)   # Höhe, aus der sich der unterste Wulst seitlich und hinten auf Tuch und Schulter legt


def scarf_rolls(solids):
    """roll_at(a): Querschnitte aller Wülste unter dem Winkel a, [(R, Z, w, h, Faltkante), …] in der Reihenfolge von
    ROLLS. Jeder Wulst wird von innen nach außen gelegt, bis er Rumpf, Kopf, Tuch und die schon gelegten Wülste
    Wulst mit seinem Abstand berührt."""
    cache = {}

    def pt(a, r, z):
        return Vector((r * math.sin(RAD(a)), CY - r * math.cos(RAD(a)), z))

    def free(a, R, Z, w, h, rg, cl, nb=5.0):
        """frei von Rumpf, Kopf und Tuch (mit Abstand cl), auch an den Nachbarwinkeln ±nb Grad"""
        pts = roll_shape(R, Z, w, h, rg, inf=cl, n=14) + [(R, Z)] + roll_shape(R, Z, w * 0.5, h * 0.5, rg, n=6)
        return not any(solids.blocked(pt(a + da, r, z)) for da in (-nb, -nb / 2, 0.0, nb / 2, nb) for r, z in pts)

    def touching(R, Z, w, h, rg, placed):
        mine = roll_shape(R, Z, w, h, rg, inf=ROLL_GAP)
        for q in placed:
            other = roll_shape(*q, n=24)
            if any(inside(p, other) for p in mine) or any(inside(p, mine) for p in other):
                return q
        return None

    def roll_at(a):
        a = round(((a + 180.0) % 360.0) - 180.0, 4)
        if a in cache:
            return cache[a]
        placed = []
        for k, (nm, Zv, Wv, Hv, sag, tilt, clear_, ph, side_cl) in enumerate(ROLLS):
            Z = fsb(Zv, a) + tilt(a)
            w = fsb(Wv, a) * (1.0 + 0.1 * math.sin(RAD(2 * a) + ph))
            h = fsb(Hv, a) * (1.0 + 0.08 * math.sin(RAD(3 * a) + 2 * ph))
            ridge = 40.0 + 35.0 * math.sin(RAD(2 * a) + ph)
            cl = fsb(clear_, a)
            drop = k == len(ROLLS) - 1 and 68.0 <= abs(a) <= 128.0     # nur über der Schulter
            if drop:                                        # seitlich und hinten: von oben auf Tuch und Schulter legen
                Z = max(Z, fsb(DROP_FROM, a))
            R = w * 0.5
            for _ in range(250):                            # von innen nach außen, bis frei von Kopf, Rumpf, Tuch und
                if free(a, R, Z, w, h, ridge, cl) and touching(R, Z, w, h, ridge, placed) is None:   # den Wülsten darüber
                    break
                R += 0.003
            if drop:                                        # absenken und unter den Wulst darüber rutschen
                for _ in range(80):
                    for ur, uz in ((0.0, -1.0), (-0.7, -0.7), (0.5, -0.87), (0.87, -0.5), (1.0, 0.0)):
                        R2, Z2 = R + 0.003 * ur, Z + 0.003 * uz
                        if R2 > w * 0.5 and free(a, R2, Z2, w, h, ridge, cl) and touching(R2, Z2, w, h, ridge, placed) is None:
                            R, Z = R2, Z2
                            break
                    else:
                        break
            elif k == len(ROLLS) - 1:                       # vorn und hinten: senkrecht absinken, bis er aufliegt
                for _ in range(SETTLE):
                    for ur, uz in ((0.0, -1.0),):
                        R2, Z2 = R + 0.003 * ur, Z + 0.003 * uz
                        if R2 > w * 0.5 and free(a, R2, Z2, w, h, ridge, cl) and touching(R2, Z2, w, h, ridge, placed) is None:
                            R, Z = R2, Z2
                            break
                    else:
                        break
            placed.append((R, Z, w, h, ridge))
        cache[a] = placed
        return placed

    # zwischen zwei Rahmen wird linear überblendet: auch dort darf kein Wulst den anderen berühren (sonst den unteren
    # an beiden Rahmen ein wenig weiter hinaus, höchstens einige Millimeter)
    angs = [-180.0 + i * ROLL_STEP for i in range(int(round(360.0 / ROLL_STEP)))]
    for _ in range(12):
        moved = False
        for i, a0 in enumerate(angs):
            a1 = angs[(i + 1) % len(angs)]
            p0, p1 = roll_at(a0), roll_at(a1)
            for k in range(1, len(ROLLS)):
                for t in (0.25, 0.5, 0.75):
                    mix = lambda q0, q1, n=ROLL_N, inf=0.0: [(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t) for (x0, y0), (x1, y1) in
                                                             zip(roll_shape(*q0, inf=inf, n=n), roll_shape(*q1, inf=inf, n=n))]
                    mine = mix(p0[k], p1[k], inf=ROLL_GAP)
                    if any(any(inside(p, mix(p0[j], p1[j], n=24)) for p in mine) for j in range(k)):
                        for pl, aa in ((p0, a0), (p1, a1)):
                            R, Z, w, h, rg = pl[k]
                            pu = push_at(aa)
                            pl[k] = (R + 0.003 * pu[0], Z + 0.003 * pu[1], w, h, rg)
                        moved = True
                        break
        if not moved:
            break
    return roll_at


def build_cloth(M, obst, arm):
    """rotes Tuch zuerst (liegt glatt auf Rumpf und Schultern), dann die Wülste des Schals darauf"""
    st = []
    body = ray_radius([o for o in obst if o.name.startswith(("Brust", "Bauch"))])     # mit Brust- und Bauchplatten
    head = ray_radius([o for o in obst if o.name.startswith(("Schaedel", "Gesicht", "Stirn", "Auge", "Fortsatz", "Dorn"))])

    # Schultern und Oberarme: das Tuch liegt darüber und steht dort als Wulst ab. Gemessen an Ruhe und allen Bildern
    # des Gehens, jeweils relativ zur Brust (Spine2): so schwingt der Arm nie hinein. Über der Schulter (seitlich und
    # hinten) auch an allen Bildern des Angriffs, vorn nicht (dort hebt der Arm weit nach vorn).
    from mathutils.bvhtree import BVHTree
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = (ad.action, arm.data.pose_position, sc.frame_current)
    PB = arm.pose.bones
    delta = lambda pb: pb.matrix @ pb.bone.matrix_local.inverted()

    def envelope(poses):
        vs, fs = [], []
        for f in poses:
            if f is None:
                arm.data.pose_position = 'REST'
            else:
                arm.data.pose_position = 'POSE'; ad.action = f[0]; sc.frame_set(f[1])
            bpy.context.view_layer.update()
            for o in obst:
                if o.name.startswith(("Schulter", "Oberarm")):
                    side = "Left" if "Left" in o.name else "Right"
                    T = Matrix.Identity(4) if f is None else (arm.matrix_world @ delta(PB["mixamorig:Spine2"]).inverted()
                                                              @ delta(PB["mixamorig:%sArm" % side]) @ arm.matrix_world.inverted())
                    off = len(vs)
                    vs += [T @ (o.matrix_world @ v.co) for v in o.data.vertices]
                    fs += [tuple(off + i for i in p.vertices) for p in o.data.polygons]
        return BVHTree.FromPolygons(vs, fs)
    walk, att = clip("Walk"), clip("Attack")
    env = [envelope([None] + [(walk, f) for f in range(int(walk.frame_range[0]), int(walk.frame_range[1]) + 1, 2)]),
           envelope([(att, f) for f in range(int(att.frame_range[0]), int(att.frame_range[1]) + 1, 2)])]
    ad.action, arm.data.pose_position = saved[0], saved[1]
    sc.frame_set(saved[2])
    bpy.context.view_layer.update()
    ZONE = (62.0, 150.0)
    bvs, bfs = [], []
    for o in obst:
        if o.name.startswith(("Brust", "Bauch")):
            off = len(bvs)
            bvs += [o.matrix_world @ v.co for v in o.data.vertices]
            bfs += [tuple(off + i for i in p.vertices) for p in o.data.polygons]
    btree = BVHTree.FromPolygons(bvs, bfs)

    def arm_top(a, r):
        """Oberseite der Schulter (Hülle über Ruhe und Gehen) an der Stelle (a, r), von oben gemessen"""
        top = 0.0
        A = abs(((a + 180.0) % 360.0) - 180.0)
        for k, tree in enumerate(env):
            if k == 1 and not ZONE[0] <= A <= ZONE[1]:
                continue
            for da in (-5.0, 0.0, 5.0):
                d = Vector((math.sin(RAD(a + da)), -math.cos(RAD(a + da)), 0.0))
                hit = tree.ray_cast(Vector((0.0, CY, 2.5)) + d * r, Vector((0, 0, -1)), 2.0)
                if hit[0] is not None:
                    top = max(top, hit[0].z)
        return top

    # rotes Tuch (Kommentar Runde 5: glatt auf Schultern, Brust und Rücken, ohne Spalt): Strahlen von der Körperachse
    # (Höhe C_Z) nach außen, je Winkel a und Steigung phi; das Tuch liegt auf der äußersten getroffenen Fläche (Rumpf,
    # Schulter), um CL entlang der Flächennormale nach außen. Kleine Mulden werden überspannt (Stoff unter Spannung).
    CL = TUCH_T + TUCH_GAP + 0.004
    C_Z = 1.12
    PHI = [RAD(80.0 - 2.5 * i) for i in range(57)]          # +80 bis −60 Grad
    # oberer Rand (unter dem untersten Wulst eingeschlagen) und Saum: Höhe je Winkel; vorn läuft der Saum schräg
    TOP = (1.25, 1.47, 1.38)
    HEM = [(-180, 0.985), (-130, 1.1), (-95, 1.27), (-76, 1.3), (-56, 1.12), (-30, 1.08), (0, 1.04), (30, 1.0), (56, 1.04),
           (76, 1.3), (95, 1.27), (130, 1.1), (180, 0.985)]
    # ockerfarbene Schalzipfel: drei Spitzen schauen vorn unter dem Tuch hervor
    for i, (ac, half, ln) in enumerate(((-27.0, 9.0, 0.11), (-9.0, 6.0, 0.07), (17.0, 10.0, 0.13))):
        zt = min(pick(HEM, ac + da) for da in (-half, 0.0, half)) + 0.045
        zb = min(max(zt - 0.06 - ln, 1.005 if abs(ac) < 12 else 0.93), zt - 0.1)
        pts = []
        for aa, z in ((ac - half, zt), (ac, zt), (ac + half, zt), (ac + 0.35 * half, zb + 0.4 * ln), (ac - 0.5 * half, zb + 0.35 * ln), (ac + 1.5, zb)):
            d = Vector((math.sin(RAD(aa)), -math.cos(RAD(aa)), 0.0))
            r = max(body(aa, zz) for zz in (zt, zt - 0.03, zt - 0.06, zt - 0.09, zt - 0.12, zt - 0.15, zb)) + 0.016
            for rr in ((r - 0.004, r + 0.006) if z == zt else (r, r + 0.018)):     # unter dem Tuch dünn auslaufend
                pts.append(Vector((0.0, CY, z)) + d * rr)
        o = hull("Schalzipfel%d" % i, pts, 0.006 if i == 1 else 0.0, segs=1)    # die äußeren ohne Fase (Dreiecke)
        tag(give(o, M["ocker"]), torso_w)
        st.append(o)
    tvs, tfs = [], []
    for o in st:
        off = len(tvs)
        tvs += [o.matrix_world @ v.co for v in o.data.vertices]
        tfs += [tuple(off + i for i in p.vertices) for p in o.data.polygons]
    ttree = BVHTree.FromPolygons(tvs, tfs)

    curve_cache = {}

    def surf_curve(a):
        A = round(((a + 180.0) % 360.0) - 180.0, 4)
        if A in curve_cache:
            return curve_cache[A]
        c = Vector((0.0, CY, C_Z))
        d0 = Vector((math.sin(RAD(A)), -math.cos(RAD(A)), 0.0))
        trees = [btree, ttree, env[0]] + ([env[1]] if ZONE[0] <= abs(A) <= ZONE[1] else [])
        T = []
        for ph in PHI:
            best = 0.0
            for da in (-4.0, 0.0, 4.0):
                d = Vector((math.sin(RAD(A + da)), -math.cos(RAD(A + da)), 0.0))
                u = d * math.cos(ph) + Vector((0, 0, math.sin(ph)))
                for tree in trees:
                    hit = tree.ray_cast(c + u * 1.6, -u, 1.6)
                    if hit[0] is None:
                        continue
                    t = 1.6 - hit[3]
                    cs = max(abs(hit[1].dot(u)), 0.4)
                    best = max(best, t + CL / cs)
            T.append(best)
        for _ in range(6):                                      # Mulden überspannen (nur nach außen)
            T = [T[0]] + [max(T[i], 0.5 * (T[i - 1] + T[i + 1]) * math.cos(RAD(2.5))) for i in range(1, len(T) - 1)] + [T[-1]]
        pts = [(t * math.cos(ph), C_Z + t * math.sin(ph)) for t, ph in zip(T, PHI)]
        curve_cache[A] = pts
        return pts

    def resample(pts, n):
        L = [0.0]
        for (r0, z0), (r1, z1) in zip(pts, pts[1:]):
            L.append(L[-1] + math.hypot(r1 - r0, z1 - z0))
        out = []
        for i in range(n + 1):
            s_ = L[-1] * i / n
            k = max(j for j in range(len(L)) if L[j] <= s_ + 1e-9)
            k = min(k, len(pts) - 2)
            t = (s_ - L[k]) / ((L[k + 1] - L[k]) or 1.0)
            out.append((pts[k][0] + (pts[k + 1][0] - pts[k][0]) * t, pts[k][1] + (pts[k + 1][1] - pts[k][1]) * t))
        return out

    def cut(pts, z_top, z_hem):
        """Stück der Kurve vom ersten Punkt unter z_top bis zum ersten Punkt danach unter z_hem (genau geschnitten)"""
        i = next((k for k in range(1, len(pts)) if pts[k][1] <= z_top), 1)
        (r0, z0), (r1, z1) = pts[i - 1], pts[i]
        t = (z0 - z_top) / ((z0 - z1) or 1.0) if z0 > z_top else 0.0
        out = [(r0 + (r1 - r0) * t, z0 + (z1 - z0) * t)]
        for k in range(i, len(pts)):
            r, z = pts[k]
            if z <= z_hem:
                rp, zp = out[-1]
                t = (zp - z_hem) / ((zp - z) or 1.0)
                out.append((rp + (r - rp) * t, z_hem))
                break
            out.append((r, z))
        return out

    N = 12

    def tuch(a):
        A = ((a + 180) % 360) - 180
        zh = pick(HEM, A)
        zt = fsb(TOP, A)
        P = resample(cut(surf_curve(A), zt, zh), N)
        # Falten (nur waagrecht nach außen): vorn zwei bis drei kräftige Faltenrücken, die schräg von der Schulter zur
        # Brustmitte laufen; hinten weiche senkrechte Falten
        fr = smooth((80.0 - abs(A)) / 30.0)
        bk = smooth((abs(A) - 100.0) / 25.0)
        Q = list(P)
        for i in range(2, len(P)):
            t = i / N
            (r0, z0), (r1, z1) = P[i - 1], P[min(i + 1, len(P) - 1)]
            l = math.hypot(r1 - r0, z1 - z0) or 1.0
            k = 0.035 * fr * max(0.0, math.sin(math.pi * (2.2 * t + 0.5 * math.sin(RAD(A)) + 0.15))) ** 2 * smooth((t - 0.2) / 0.15)
            k += 0.016 * bk * max(0.0, math.sin(RAD(A * 5))) * t
            Q[i] = (P[i][0] + k * max(0.0, -(z1 - z0) / l), P[i][1])
        P = Q
        # ausgefranster Saum: abwechselnd tiefe und flache Zacken (am Saum entlang der Fläche weiter)
        fray = notch(a, 2 * TUCH_STEP, (0.035 + 0.02 * math.sin(RAD(a) * 3.0)) * (1.0 - 0.6 * smooth((abs(A) - 60.0) / 20.0) * smooth((125.0 - abs(A)) / 20.0)))
        if fray > 0:
            full = cut(surf_curve(A), zt, zh - fray)
            P[-1] = (max(P[-1][0], full[-1][0]), full[-1][1])
            P[-2] = (P[-2][0], P[-2][1] - 0.3 * fray)
        return P

    td = cloth("Tuch", -180, 180, TUCH_STEP, tuch, TUCH_T, closed=True, keys=(-67.5, 67.5, -27.0, -9.0, 17.0),
               simple=3)                                                   # Innenseite liegt verdeckt auf dem Körper   # Schulter, Zipfel
    tag(give(td, M["rot"]), tuch_w)
    st.append(td)

    # Schal: Wülste um den Hals, auf dem Tuch liegend (das Tuch zählt jetzt als Hindernis)
    roll_at = scarf_rolls(Solids([o for o in obst if o.name.startswith(("Brust", "Bauch", "Schaedel", "Gesicht", "Stirn", "Fortsatz", "Dorn"))]
                                 + [td]))
    W = lambda co: {"mixamorig:Spine2": 1 - smooth((co.z - 1.36) / 0.12), "mixamorig:Neck": smooth((co.z - 1.36) / 0.12)}
    for k, nm in enumerate(r[0] for r in ROLLS):
        frames = []
        for i in range(int(round(360.0 / ROLL_STEP))):
            a = -180.0 + i * ROLL_STEP
            pl = roll_at(a)
            d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0.0))
            frames.append([Vector((0.0, CY, 0.0)) + d * r + Vector((0, 0, z)) for r, z in roll_shape(*pl[k])])
        o = sweep(nm, frames, closed=True, bevel=0.0)
        if k == len(ROLLS) - 1:                         # der unterste liegt über der Schulter auf dem Tuch: dort geht er
            # genau wie das Tuch darunter mit: Gewichte der Tuchfläche am nächsten Punkt, über die Ecken des Dreiecks
            # gemittelt wie beim Verformen (baryzentrisch)
            from mathutils.bvhtree import BVHTree
            tv = [td.matrix_world @ v.co for v in td.data.vertices]
            td.data.calc_loop_triangles()
            tris = [tuple(t.vertices) for t in td.data.loop_triangles]
            ttr = BVHTree.FromPolygons(tv, tris)
            tw = [tuch_w(v) for v in tv]

            def cloth_w(co):
                loc, _, i, _ = ttr.find_nearest(co)
                a_, b_, c_ = tris[i]
                A_, B_, C_ = tv[a_], tv[b_], tv[c_]
                # baryzentrische Anteile
                v0, v1, v2 = B_ - A_, C_ - A_, loc - A_
                d00, d01, d11, d20, d21 = v0.dot(v0), v0.dot(v1), v1.dot(v1), v2.dot(v0), v2.dot(v1)
                den = (d00 * d11 - d01 * d01) or 1e-9
                lb = (d11 * d20 - d01 * d21) / den; lc = (d00 * d21 - d01 * d20) / den; la = 1 - lb - lc
                out = {}
                for wv, l in ((tw[a_], la), (tw[b_], lb), (tw[c_], lc)):
                    for b, v in wv.items():
                        out[b] = out.get(b, 0.0) + v * l
                return out

            def Wu(co):
                f = smooth((abs(co.x) - 0.16) / 0.12)
                w = {b: v * (1 - f) for b, v in W(co).items()}
                for b, v in cloth_w(co).items():
                    w[b] = w.get(b, 0.0) + v * f
                return w
            tag(give(o, M["ocker"]), Wu)
        else:
            tag(give(o, M["ocker"]), W)
        st.append(o)

    if os.environ.get("SC_DUMP"):                       # Querschnitte zum Ansehen (Entwicklung)
        import json
        zs = [0.9 + 0.01 * i for i in range(80)]
        json.dump({str(a): {"rolls": [roll_shape(*q) for q in roll_at(a)], "tuch": tuch(a), "body": [(body(a, z), z) for z in zs],
                            "head": [(head(a, z), z) for z in zs], "arm": [(r * 0.01, arm_top(a, r * 0.01)) for r in range(20, 90, 2)]}
                   for a in (0, 24, 45, 60, 67.5, 75, 90, 105, 135, 180, -24, -45, -60, -67.5, -75)}, open(os.environ["SC_DUMP"], "w"))

    return st


# ---------------------------------------------------------------- Gürtel, Schürze, Lappen
#   Lagen an der Hüfte von innen nach außen (Kommentar Runde 4): Rumpf -> ockerfarbene Zackenschürze -> heller Saum
#   -> roter Lappen (mittig, vorn und hinten) -> Gürtel -> Schnalle mit Raute. Schürze, Saum und Lappen beginnen
#   unter dem Gürtel (je eigene Ellipse, mit Luft dazwischen) und kommen unten unter ihm hervor.

RX, RY = 0.4, 0.31                    # Gürtel (Außenseite)
HIP = {"rumpf": (0.25, 0.17), "rock": (0.285, 0.205), "saum": (0.31, 0.228), "lappen": (0.335, 0.255)}
LAP_OUT = [(-0.11, 0.75), (0.11, 0.75), (0.105, 0.44), (0.08, 0.32), (0.05, 0.39), (0.015, 0.28), (-0.022, 0.36), (-0.06, 0.3), (-0.1, 0.42)]


def rock_r(a, z):
    """Außenseite der Schürze (Abstand von der Achse) in der Höhe z"""
    rx, ry = HIP["rock"]
    pts = [(0.86, rx, ry), (0.675, rx + 0.005, ry + 0.005), (0.655, 0.39, 0.25), (0.62, 0.47, 0.29), (0.52, 0.55, 0.34)]
    if z >= pts[0][0]:
        return ell_r(a, rx, ry)
    for (z0, x0, y0), (z1, x1, y1) in zip(pts, pts[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return ell_r(a, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t)
    return ell_r(a, pts[-1][1], pts[-1][2])


ROCK_Z = (0.84, 0.675, 0.655, 0.62, 0.585)
LAP_GAP = 0.011                       # Luft zwischen Schürze, Saum und Lappen (senkrecht zur Fläche)


def lap_hem(x, k=1.0):
    """Unterkante des Lappens an der Stelle x (Zacken aus dem Umriss), k streckt nach unten"""
    pts = sorted(LAP_OUT[2:], key=lambda p: p[0])
    if x <= pts[0][0]:
        z = pts[0][1]
    elif x >= pts[-1][0]:
        z = pts[-1][1]
    else:
        for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
            if x0 <= x <= x1:
                z = z0 + (z1 - z0) * (x - x0) / (x1 - x0); break
    return 0.75 - (0.75 - z) * k


def build_belt(M):
    st = []
    belt = cloth("Guertel", -180, 180, 20, lambda a: [(ell_r(a, RX, RY) - 0.005, 0.89), (ell_r(a, RX, RY) + 0.01, 0.88), (ell_r(a, RX, RY) + 0.022, 0.8),
                                                       (ell_r(a, RX, RY) + 0.01, 0.72), (ell_r(a, RX, RY) - 0.005, 0.71)], 0.03, closed=True)
    st.append(give(belt, M["leder"]))
    y1 = CY - (RY + 0.022 + 0.006)                        # Schnalle liegt vorn auf dem Gürtel
    segs(2)
    st.append(give(tslab("Schnalle", [(0.0, 0.635), (0.13, 0.8), (0.0, 0.965), (-0.13, 0.8)], y1 - 0.075, y1, 0.86, bevel=0.018, dome=0.035), M["sand"]))
    yg = y1 - 0.075 - 0.035
    st.append(give(pyramid_gem("Schnallenstein", [(0.0, yg, 0.71), (0.07, yg, 0.8), (0.0, yg, 0.89), (-0.07, yg, 0.8)], (0.0, yg - 0.045, 0.803), 0.028), M["edel"]))
    segs(1)
    for a in (-44, 44, -136, 136):
        r = ell_r(a, RX, RY) + 0.022 + 0.006
        k = give(tslab("Schlaufe", [(-0.038, 0.7), (0.038, 0.7), (0.038, 0.9), (-0.038, 0.9)], -r - 0.04, -r, 0.95, bevel=0.012), M["sand_dunkel"])
        place(k, loc=(0, CY, 0), rot=(0, 0, a))
        st.append(k)
    for o in st:
        tag(o, lambda co: {"mixamorig:Hips": 1.0})
    # ockerfarbene Zackenschürze links und rechts (reicht unter die Lappen), wenige große Zacken; unten geht sie
    # etwas mit dem Bein
    EV, PH = 36, 9
    for side, s_ in (("Left", 1), ("Right", -1)):
        lo, hi = (1, 179) if s_ > 0 else (-179, -1)
        def prof(a):
            P = [(rock_r(a, z), z) for z in ROCK_Z]
            r, z = P[-1]
            P[-1] = (rock_r(a, 0.52), z - notch(a, EV, 0.046, PH))
            return P
        sk = cloth("Rock" + side, lo, hi, 36, prof, 0.02, keys=notch_keys(lo, hi, EV, PH))
        def rock_w(co, side=side, s_=s_):
            f = smooth((0.73 - co.z) / 0.14) * 0.9 * smooth((s_ * co.x - 0.135) / 0.12)
            g = f * 0.9 * smooth((0.6 - co.z) / 0.04)          # Zackenspitzen gehen etwas mit dem Unterschenkel
            return {"mixamorig:Hips": 1 - f, "mixamorig:%sUpLeg" % side: f - g, "mixamorig:%sLeg" % side: g}
        tag(give(sk, M["ocker"]), rock_w)
        st.append(sk)
    # roter Lappen vorn und hinten mit hellem Saum dahinter: beginnt unter dem Gürtel, liegt unten über der Schürze
    for nm, a_c, k_hem in (("vorn", 0.0, 1.0), ("hinten", 180.0, 1.12)):
        for part, half, lay, thick, kk, m in (("Saum", 23.5, "saum", 0.014, 1.06, "rot_hell"), ("", 20.5, "lappen", 0.016, 1.0, "rot")):
            # Saum und Lappen folgen der Schürze im festen Abstand senkrecht zur Fläche (keine Stufe, die schneidet)
            off = LAP_GAP + 0.018 + (0.0 if part else LAP_GAP + thick)
            def prof(a, off=off, kk=kk, a_c=a_c, k_hem=k_hem):
                x = (a - a_c) / 20.5 * 0.11 * (1 if a_c == 0 else -1)
                zb = lap_hem(x, kk * k_hem)
                B = [(rock_r(a, ROCK_Z[0]), 0.85)] + [(rock_r(a, z), z) for z in ROCK_Z[1:-1]]
                rh = rock_r(a, 0.52)
                B += [(rh, ROCK_Z[-1]), (rh + 0.008, 0.53), (rh + 0.018, 0.45)]
                P = offset_pts(B, -off)
                P = [(r, z) for r, z in P[:-2]] + [(r + (P[-1][0] - r) * 0.0, max(z, zb + 0.02)) for r, z in P[-2:]]
                P.append((P[-1][0] + 0.004, zb))
                return P
            keys = [a_c + (x / 0.11) * 20.5 * (1 if a_c == 0 else -1) for x, _ in LAP_OUT[2:]]
            lp = cloth("Lappen_%s%s" % (nm, "_" + part if part else ""), a_c - half, a_c + half, 11.0, prof, thick, keys=keys)
            tag(give(lp, M[m]), lambda co: {"mixamorig:Hips": 1.0})
            st.append(lp)
    return st


# ---------------------------------------------------------------- Steinbänder und Fäuste



def sand_fist(name, M4, size, M):
    """Steinfaust der Vorlage: große gerundete Grundform (Findling), darüber EINE gewölbte sandfarbene Kappe über
    Handrücken und Knöchel; darunter drei kurze dicke eingerollte Finger und der Daumen (dunkel).
    Rahmen M4: x zur Daumenseite, y vom Handgelenk weg, z zur Handfläche (Finger rollen dorthin ein)."""
    k = size / 0.15
    flip = M4.to_3x3().determinant() < 0
    def mk(nm, pts, m, bv):
        o = hull(nm, [M4 @ (Vector(p) * k) for p in pts], bv * max(k, 1.0))
        if flip:
            o.data.flip_normals(); o.data.update()
        return give(o, m)
    def box(nm, x0, x1, y0, y1, z0, z1, m, taper=1.0, bv=0.008, cut=0.0):
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        pts = []
        for y, t in ((y0, 1.0), (y1, taper)):
            hx, hz = (x1 - x0) / 2 * t, (z1 - z0) / 2 * t
            c = cut * min(hx, hz)
            pts += [(cx + sx * (hx - c * (j == 0)), y, cz + sz * (hz - c * (j == 1))) for sx in (-1, 1) for sz in (-1, 1) for j in (0, 1)]
        return mk(nm, pts, m, bv)
    st, pl = [], []
    segs(1)                                   # Grundform liegt großteils unter Kappe und Fingern
    # Grundform wie ein Findling: unregelmäßiges Ellipsoid
    rnd = random.Random(len(name))
    g = math.pi * (3 - math.sqrt(5))
    ball = []
    for i in range(20):
        zz = 1 - 2 * (i + 0.5) / 20; rr = math.sqrt(1 - zz * zz); a_ = g * i
        f = 1 + rnd.uniform(-0.05, 0.05)
        ball.append((0.17 * rr * math.cos(a_) * f, 0.11 + 0.175 * zz * f, 0.115 * rr * math.sin(a_) * f))
    st.append(mk(name + "_Ballen", ball, M["stein"], 0.03))
    # gewölbte sandfarbene Kappe über Handrücken (−z) und Knöchel, vorn mit drei Knöchelbuckeln
    cap = []
    for y, zb, w in ((-0.03, -0.07, 0.15), (0.06, -0.085, 0.168), (0.16, -0.085, 0.17), (0.24, -0.07, 0.16)):
        cap += [(sx * w, y, zb) for sx in (-1, 1)] + [(sx * w * 0.75, y, zb - 0.05) for sx in (-1, 1)] + [(0.0, y, zb - 0.075)]
    st.append(mk(name + "_Kappe", cap, M["sand"], 0.03))
    segs(1)
    for i, x in enumerate((-0.108, 0.0, 0.108)):
        d = 0.0 if i == 1 else -0.015
        kn = [(x + sx * 0.056, y + d, z) for sx in (-1, 1) for y, z in ((0.2, -0.12), (0.2, -0.05), (0.31, -0.1), (0.35, -0.02), (0.34, 0.04))]
        kn += [(x, 0.27 + d, -0.15), (x, 0.36 + d, -0.04)]
        st.append(mk("%s_Knoechel%d" % (name, i), kn, M["sand"], 0.026))
    segs(1)
    # drei kurze dicke Finger, zur Handfläche eingerollt (unter der Kappe)
    for i, x in enumerate((-0.108, 0.0, 0.108)):
        d = 0.0 if i == 1 else -0.015
        st.append(mk("%s_Finger%d" % (name, i), [(x + sx * 0.05, y + d, z) for sx in (-1, 1) for y, z in ((0.25, -0.02), (0.25, 0.1), (0.33, 0.0), (0.33, 0.12))] +
                     [(x + sx * 0.042, 0.27 + d, 0.2) for sx in (-1, 1)] + [(x + sx * 0.042, 0.17 + d, 0.18) for sx in (-1, 1)], M["stein_hell"], 0.022))
    # Daumen: kräftig, Spitze legt sich vor die Finger
    st.append(box(name + "_Daumen1", 0.14, 0.235, -0.01, 0.17, -0.06, 0.11, M["stein"], taper=0.88, bv=0.024))
    st.append(mk(name + "_Daumen2", [(x, y, z) for x in (0.13, 0.22) for y in (0.11, 0.2) for z in (0.03, 0.12)] +
                 [(x, y, z) for x in (0.03, 0.08) for y in (0.16, 0.22) for z in (0.13, 0.2)], M["stein_hell"], 0.02))
    return st, pl


def hand_frame(arm, side):
    """Rahmen der Faust aus der Ruhelage des Handknochens: Daumen +X, Finger +Y, Handfläche links −Z, rechts +Z
    (wie hand_model in boss_aufsatz.py; pose_hands dreht die Hand in den Clips passend: Handfläche zum Oberschenkel,
    Daumen vorn innen)"""
    b = arm.data.bones["mixamorig:%sHand" % side]
    R = (arm.matrix_world @ b.matrix_local).to_3x3()
    x, y, z = R.col[0].normalized(), R.col[1].normalized(), R.col[2].normalized()
    palm = -z if side == "Left" else z
    M4 = Matrix((x, y, palm)).transposed().to_4x4()
    M4.translation = arm.matrix_world @ b.head_local + y * 0.03
    return M4


def stone_band(name, a, b, t0, t1, r0, r1, seed, n=8, chamfer=0.035):
    """dickes Steinband als Teil des Glieds (kein dünner Arm darunter): kurzer, leicht unregelmäßig facettierter
    Zylinder von t0 bis t1 (Anteile der Länge a->b), Außenradius r0..r1, Kanten breit gefast"""
    a, b = Vector(a), Vector(b)
    d, side, dep = frame_at(a, b)
    L = (b - a).length
    rnd = random.Random(seed)
    pts = []
    rot = rnd.uniform(0, 1)
    for u, r in ((t0 * L, r0 - chamfer), (t0 * L + chamfer, r0), (t1 * L - chamfer, r1), (t1 * L, r1 - chamfer)):
        for k_ in range(n):
            ang = rot + k_ * 2 * math.pi / n
            f = 1 + 0.045 * math.sin(k_ * 2.3 + seed)
            pts.append(a + d * u + (side * math.cos(ang) + dep * math.sin(ang)) * r * f)
    return hull(name, pts, 0.016)


# drei dicke Wülste (ocker, hell, ocker) wie in der Vorlage: etwa gleich hoch, das helle etwas höher, nach oben
# schmaler (unten so breit wie die Oberseite des Fußblocks); je Band leicht andere Neigung (Grad um x, um y)
LEG_BANDS = ((0.284, 0.364, 0.21, "sand", (1.0, -1.0)), (0.374, 0.458, 0.194, "beige", (-1.0, 0.5)),
             (0.468, 0.522, 0.168, "sand", (-0.5, 1.5)))
LEG_RI = 0.012             # geschlossen: kein Blick ins Innere, wenn das Bein schwingt


def stone_ring(name, c, z0, z1, ro, ri, seed, n=9, ch=0.012, smooth_deg=30.0, dzj=0.003, tilt=(0.0, 0.0), bulge=0.0):
    """waagerechter, innen hohler Steinring um den Punkt c von z0 bis z1: Außenseite leicht unregelmäßig facettiert,
    Kanten gefast; innen offen für das Glied (kein Kern sticht durch Deckflächen)"""
    rnd = random.Random(seed)
    rot = rnd.uniform(0, 1)
    frames = []
    for k in range(n):
        ang = rot + k * 2 * math.pi / n
        f = 1 + 0.05 * math.sin(k * 2.3 + seed)
        dz = dzj * math.sin(k * 1.7 + seed)
        d = Vector((math.cos(ang), math.sin(ang), 0.0))
        prof = [(z0 + dz, ro * f - ch), (z0 + dz + ch, ro * f)]
        if bulge:                                          # Wulst: in der Mitte leicht gewölbt
            prof.append(((z0 + z1) / 2 + dz, ro * f + bulge))
        prof += [(z1 + dz - ch, ro * f), (z1 + dz, ro * f - ch), (z1 + dz, ri), (z0 + dz, ri)]
        frames.append([Vector((c.x, c.y, 0.0)) + d * r + Vector((0, 0, z)) for z, r in prof])
    if tilt != (0.0, 0.0):                                 # schief sitzend: um die Mitte des Rings gekippt
        m = Vector((c.x, c.y, (z0 + z1) / 2))
        R = Euler((RAD(tilt[0]), RAD(tilt[1]), 0.0)).to_matrix()
        frames = [[m + R @ (p - m) for p in fr] for fr in frames]
    return flat_normals(sweep(name, frames, closed=True, bevel=0.0), angle=smooth_deg)   # Facetten bleiben sichtbar


def plate_ring(name, c, z0, z1, ro, ri, seed, n=10, tilt=(0.0, 0.0), crack=True):
    """Beinplatte der Vorlage (grosser_boss_details.png): dicker Steinring mit doppelt gefaster Ober- und gefaster
    Unterkante; die Seite ist in zwei gegeneinander versetzte Lagen gestuft (unten die volle, oben eine etwas
    schmalere Lage, die Stufe läuft unregelmäßig hoch und tief); an zwei Stellen ist die Oberkante abgebrochen, eine
    Kerbe (Riss) läuft senkrecht über die Seite. Facetten scharf schattiert: helle Kanten an den Fasen, dunkle Stufen."""
    rnd = random.Random(seed)
    rot = rnd.uniform(0, 1)
    h = z1 - z0
    chips = set(rnd.sample(range(n), 2))
    ck = rnd.randrange(n) if crack else -1
    frames = []

    def frame(ang, k, cut=0.0):
        f = 1 + rnd.uniform(-0.035, 0.035) if cut == 0.0 else 1.0
        R = ro * f
        zt = z1 - rnd.uniform(0.0, 0.006)
        zs = z0 + h * (0.42 + 0.16 * math.sin(k * 2.1 + seed))      # Stufe zwischen den Lagen
        d = Vector((math.cos(ang), math.sin(ang), 0.0))
        prof = [(z0, R - 0.016), (z0 + 0.012, R), (zs, R + 0.003), (zs + 0.007, R - 0.014), (zt - 0.018, R - 0.012)]
        if k in chips and cut == 0.0:                                   # abgebrochene Oberkante
            prof += [(zt - 0.016, R - 0.026), (zt, R - 0.05)]
        else:
            prof += [(zt - 0.007, R - 0.022), (zt, R - 0.038)]
        prof += [(zt, ri), (z0, ri)]
        if cut:                                                         # Riss: Außenseite eingekerbt
            prof = [(z, r - cut * (0.4 if i in (0, len(prof) - 3) else 1.0)) if r > ri + 1e-6 else (z, r)
                    for i, (z, r) in enumerate(prof)]
        return [Vector((c.x, c.y, 0.0)) + d * r + Vector((0, 0, z)) for z, r in prof]

    for k in range(n):
        ang = rot + k * 2 * math.pi / n
        frames.append(frame(ang, k))
        if k == ck:
            frames.append(frame(ang + math.pi / n, k, cut=0.016))
    # gleich viele Punkte je Querschnitt: abgebrochene Kanten haben dieselbe Punktzahl, nur andere Lage
    if tilt != (0.0, 0.0):                                 # schief sitzend: um die Mitte des Rings gekippt
        m = Vector((c.x, c.y, (z0 + z1) / 2))
        R_ = Euler((RAD(tilt[0]), RAD(tilt[1]), 0.0)).to_matrix()
        frames = [[m + R_ @ (p - m) for p in fr] for fr in frames]
    return flat_normals(sweep(name, frames, closed=True, bevel=0.0), angle=26.0)


def build_limbs(arm, M):
    st, pl = [], []
    # Unterarm, Leuchtfuge und Faust: rechts gebaut, links als genaues Spiegelbild (Kommentar Runde 5)
    side, s_ = "Right", -1
    el, wr = bone_pt(arm, side + "ForeArm"), bone_pt(arm, side + "Hand")
    # Unterarm = drei dicke Steinbänder ohne Lücke (sand, beige, sand), zum Handgelenk hin etwas größer
    segs(1)
    fa = [give(stone_band("Band_Ellenbogen" + side, el, wr, -0.2, 0.196, 0.235, 0.245, 3 + s_, n=7, chamfer=0.028), M["sand"]),
          give(stone_band("Band_beige" + side, el, wr, 0.204, 0.596, 0.25, 0.256, 5 + s_, n=7, chamfer=0.028), M["beige"]),
          give(stone_band("Band_Handgelenk" + side, el, wr, 0.604, 1.0, 0.26, 0.27, 7 + s_, n=7, chamfer=0.028), M["sand"])]
    fa = rigid(fa, "mixamorig:%sForeArm" % side)
    # eine breite glühende Fuge zwischen letztem Band und Faust, unregelmäßig gezackt
    glow = rigid([give(wrap("Glut" + side, el, wr, 0.95, 1.12, 0.228, 0.22, tilt=0.03, bulge=0.004, edge=0.012, n=8, jag=0.035), M["glut"])],
                 "mixamorig:%sForeArm" % side)
    fs, fp = sand_fist("Faust" + side, hand_frame(arm, side), 0.205, M)
    fs, fp = rigid(fs, "mixamorig:%sHand" % side), rigid(fp, "mixamorig:%sHand" % side)
    st += fa + fs + mirror_left(fa + fs)
    pl += glow + fp + mirror_left(glow + fp)
    for side, s_ in (("Left", 1), ("Right", -1)):
        # Unterschenkel: drei dicke Steinbänder (ocker, hell, ocker) direkt über dem Fußblock, ohne Lücke Kante an Kante
        # aufeinander, jedes obere etwas größer; alle drei starr am Unterschenkelknochen (kippen nie gegeneinander).
        # Innen hohl: oben steckt der Oberschenkelstumpf, unten die Oberkante des Fußblocks.
        knee, ank = bone_pt(arm, side + "Leg"), bone_pt(arm, side + "Foot")
        kx = Vector((s_ * KX, 0, 0))
        a, b = knee + kx, ank + kx + Vector((0, -0.01, 0.0))
        at_z = lambda z: a.lerp(b, (a.z - z) / (a.z - b.z))
        lg = []
        for i, (z0, z1, ro, m, tl) in enumerate(LEG_BANDS):
            c_ = at_z((z0 + z1) / 2)
            lg.append(give(plate_ring("Schienbein_Band%d" % i + side, c_, z0, z1, ro, LEG_RI, seed=11 + 3 * i + s_, n=9,
                                      tilt=(tl[0], s_ * tl[1])), M[m]))
        st += rigid(lg, "mixamorig:%sLeg" % side)
    return st, pl


# ---------------------------------------------------------------- Lagenprüfung (docs/MONSTER_EINBAU.md, „Lagen immer prüfen“)

# Teile, die übereinander liegen (Stoff, Gürtel, Bänder, Platten): sie dürfen kein anderes Teil schneiden
LAYER = ("Schal", "Brustkante", "Band", "Tuch", "Guertel", "Schnalle", "Schlaufe", "Rock", "Lappen", "Schienbein_",
         "Glut", "Stirn")
# bewusste Ansatzstellen: ein Teil wächst aus seinem Träger (Paare von Namensanfängen)
ANSATZ = (("Stirnstein", "Stirnraute"), ("Stirnfluegel", "Stirnraute"), ("Stirnhorn", "Stirnfluegel"),   # Stirnplatte
          ("Schnallenstein", "Schnalle"),
          ("Glut", "Band_Handgelenk"), ("Glut", "Faust"), ("Band_Handgelenk", "Faust"),     # Handgelenk
          ("Band_Ellenbogen", "Oberarm"), ("Band_Ellenbogen", "Schulter"), ("Band_beige", "Oberarm"),   # Ellenbogen
          )


def is_layer(n):
    return n.startswith(LAYER) and not n.startswith("Schnallenstein")


def allowed(a, b):
    """Paar a, b darf sich schneiden: Stein an Stein (Gelenke des Körpers, Teile einer Faust, Platten am Fuß, Augen
    in der Gesichtsmulde) oder eine ausdrücklich genannte Ansatzstelle"""
    for x, y in ANSATZ:
        if (a.startswith(x) and b.startswith(y)) or (a.startswith(y) and b.startswith(x)):
            return True
    if os.environ.get("PRUEFEN_ALLE"):                    # Diagnose: auch Stein an Stein zählen
        return False
    return not is_layer(a) and not is_layer(b)


def clip(name):
    for a in bpy.data.actions:
        if a.name.split("|")[-1].lower().startswith(name.lower()):
            return a
    return None


def layer_check(parts, arm, poses):
    """Flächenpaare verschiedener Teile zählen, die sich schneiden (BVHTree.overlap je Teilepaar), in Ruhe und in den
    Bildern poses = [(Clip, Bild), …]; gibt {Pose: [(Anzahl, Teil a, Teil b), …]} zurück"""
    from mathutils.bvhtree import BVHTree
    sc = bpy.context.scene
    ad = arm.animation_data
    saved, saved_pp, saved_f = ad.action, arm.data.pose_position, sc.frame_current
    mods = []
    for o in parts:
        md = o.modifiers.new("Pruefung", 'ARMATURE'); md.object = arm; md.use_vertex_groups = True
        mods.append((o, md))
    out = {}
    for pose in [None] + list(poses):
        if pose is None:
            arm.data.pose_position = 'REST'
        else:
            arm.data.pose_position = 'POSE'
            ad.action = clip(pose[0]); sc.frame_set(pose[1])
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get()
        trees, boxes, cents = [], [], []
        for o in parts:
            ev = o.evaluated_get(dg)
            me = ev.to_mesh()
            vs = [v.co.copy() for v in me.vertices]
            trees.append(BVHTree.FromPolygons(vs, [tuple(p.vertices) for p in me.polygons]))
            cents.append([tuple(round(c, 3) for c in p.center) for p in me.polygons])
            boxes.append((Vector([min(v[i] for v in vs) for i in range(3)]), Vector([max(v[i] for v in vs) for i in range(3)])))
            ev.to_mesh_clear()
        hits = []
        for i in range(len(parts)):
            for j in range(i + 1, len(parts)):
                a, b = parts[i].name, parts[j].name
                if allowed(a, b):
                    continue
                (l0, h0), (l1, h1) = boxes[i], boxes[j]
                if any(h0[k] < l1[k] or h1[k] < l0[k] for k in range(3)):
                    continue
                ov = trees[i].overlap(trees[j])
                if ov:
                    hits.append((len(ov), a, b, [cents[i][x] for x, _ in ov[:3]] if os.environ.get("PRUEFEN_ORT") != "2"
                                 else [cents[j][y] for _, y in ov[:6]]))
        out["Ruhe" if pose is None else "%s %d" % pose] = sorted(hits, reverse=True)
    for o, md in mods:
        o.modifiers.remove(md)
    ad.action, arm.data.pose_position = saved, saved_pp
    sc.frame_set(saved_f)
    return out


@variante("wueste_sandkoloss", "koloss")
def sandkoloss(arm, body):
    remove_body(body)
    for o in [o for o in bpy.data.objects if o.name.startswith("Icosphere")]:
        bpy.data.objects.remove(o, do_unlink=True)
    shorten_arms(arm)
    spread_arms(arm, 22.0)
    fix_elbows(arm, extra=0.0, lo=10.0, hi=34.0, inward=70.0)   # Unterarme hängen eher senkrecht, Ellenbogen außen
    fix_arms(arm, 24.0)                  # Angriff: Arme 24 Grad weiter vom Rumpf (Unterarme nicht durchs Tuch)
    fix_feet(arm)
    mirror_hand_roll(arm)
    M = sand_tones()
    st, pl = build_body(arm, M), []
    st += build_feet(arm, M)
    hs, hp = build_head(M)
    st += rigid(hs, "mixamorig:Head"); pl += rigid(hp, "mixamorig:Head")
    st += build_cloth(M, st + pl, arm)
    st += build_belt(M)
    ls, lp = build_limbs(arm, M)
    st += ls; pl += lp
    grow_upper(arm, st + pl)
    pose_hands(arm)
    if os.environ.get("SC_MASS"):                          # Maße in Ruhe (Breiten x, Höhen z) je Teilgruppe
        mm = {}
        for o in st + pl:
            key = o.name.rstrip("0123456789.-_").replace("Left", "").replace("Right", "")
            for v in o.data.vertices:
                c = o.matrix_world @ v.co
                lo, hi = mm.get(key, ((9, 9, 9), (-9, -9, -9)))
                mm[key] = (tuple(min(a, b) for a, b in zip(lo, c)), tuple(max(a, b) for a, b in zip(hi, c)))
        for k_, (lo, hi) in sorted(mm.items()):
            print("MASS %-24s x %6.3f..%6.3f  y %6.3f..%6.3f  z %6.3f..%6.3f" % (k_, lo[0], hi[0], lo[1], hi[1], lo[2], hi[2]))
    if os.environ.get("SC_GAP"):                           # Luft unter den Wülsten: je 30-Grad-Ausschnitt der kleinste
        from mathutils.bvhtree import BVHTree              # Abstand des Wulsts zu dem, worauf er liegt
        def tree(objs):
            vs, fs = [], []
            for o in objs:
                off = len(vs); vs += [o.matrix_world @ v.co for v in o.data.vertices]
                fs += [tuple(off + i for i in p_.vertices) for p_ in o.data.polygons]
            return BVHTree.FromPolygons(vs, fs)
        base = [o for o in st + pl if o.name.startswith(("Tuch", "Brust", "Bauch", "Schulter", "Schaedel", "Gesicht"))]
        rolls = {o.name: o for o in st + pl if o.name.startswith("Schal_")}
        for nm, below in (("Schal_Oben", ["Schal_Mitte"]), ("Schal_Mitte", ["Schal_Unten"]), ("Schal_Unten", [])):
            bt = tree(base + [rolls[b] for b in below])
            o = rolls[nm]; sec = {}
            for v in o.data.vertices:
                c = o.matrix_world @ v.co
                a = math.degrees(math.atan2(c.x, -(c.y - CY)))
                k = int(((a + 180) % 360) // 30)
                d = bt.find_nearest(c)[3]
                sec[k] = min(sec.get(k, 9), d)
            print("LUFT %-12s " % nm + " ".join("%+d:%.1f" % (-180 + 30 * k + 15, 100 * sec[k]) for k in sorted(sec)))
    if os.environ.get("TEILE"):
        cnt = {}
        for o in st + pl:
            o.data.calc_loop_triangles()
            key = o.name.rstrip("0123456789.-_").replace("Left", "").replace("Right", "")
            cnt[key] = cnt.get(key, 0) + len(o.data.loop_triangles)
        for k_, v in sorted(cnt.items(), key=lambda kv: -kv[1]):
            print("TEIL %-28s %6d" % (k_, v))
    if os.environ.get("PRUEFEN"):
        poses = [] if os.environ.get("PRUEFEN_NUR_RUHE") else [("Walk", f) for f in (0, 5, 10, 15)] + [("Attack", f) for f in (4, 9, 13, 20)] + [("Run", f) for f in (0, 6)]
        res = layer_check(st + pl, arm, poses)
        for k_, hits in res.items():
            print("LAGEN %-10s %5d Flächenpaare" % (k_, sum(h[0] for h in hits)))
            if os.environ.get("PRUEFEN_NUR_RUHE"):
                pass
            for n, a, b, where in hits[:int(os.environ.get("PRUEFEN_LISTE", "12"))]:
                print("      %5d  %s / %s   %s" % (n, a, b, where if os.environ.get("PRUEFEN_ORT") else ""))
    g = finish_armor(st, pl, arm, "Sandkoloss", "mixamorig:Spine2", seed=41, ao_dist=0.18)
    print("SANDKOLOSS", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
