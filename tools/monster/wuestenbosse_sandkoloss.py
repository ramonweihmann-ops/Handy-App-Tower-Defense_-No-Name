# Wüstenwelt, großer Boss „Sandkoloss“ (Neubau nach der Vorlage Vorlage_Raw/Wuestenbosse_Referenz_v1:
# grosser_boss_ansichten.png – die große Hauptansicht links bestimmt Silhouette, Proportionen und Farben –,
# grosser_boss_details.png und BLENDER_HINWEISE.txt, Abschnitte GROSSER BOSS, MATERIALIEN, ANIMATION, KAMERAS).
#   Gedrungener Steinriese aus dunkelbraunem, grob facettiertem Stein, sehr breiter Rumpf, riesige Unterarme und
#   Fäuste, Kopf tief zwischen den Schultern. Dunkle Gesichtsmulde mit gelben Augen; darüber als Braue eine hohe
#   sandfarbene Stirnplatte mit großer orangegelber Raute, seitlich je ein nach oben und außen gebogenes Horn; dahinter
#   drei hohe dunkle Fortsätze (Dorne, der mittlere am höchsten, die äußeren breit); kein Ring um den Kopf. Ockerfarbener
#   Schal aus drei runden, dicken Wülsten (etwa brustbreit, vorn bis zum Brustbein), darunter vorn eine gezackte
#   Ockerkante; ein dicker rostroter Tuchwulst rahmt den Schal ringsum, rostrotes Band breit über die rechte Schulter
#   diagonal über die Brust zur linken Hüfte (Ende mit großen Kerben), hinten ein kurzer Umhang. Braunes Gürtelband mit
#   großer Rautenfassung, ockerfarbener Rock mit wenigen großen Zacken, rostroter Latz vorn und hinten bis Kniehöhe.
#   Unterarme ganz aus drei dicken, facettierten Steinbändern ohne Lücke (Sand, Beige, Sand vom Ellenbogen an, zum
#   Handgelenk leicht breiter), dazwischen und der Faust eine gezackte Leuchtfuge; runde Findlingsfäuste mit einer
#   gewölbten Sandkappe über Handrücken und Knöcheln, darunter kurze dicke eingerollte Finger. Dunkle Oberschenkel,
#   Schienbeine mit zwei dicken Bändern (Sand unten, Beige oben), breiter Stand, kurze hohe Blockfüße mit zwei
#   sandfarbenen Zehenplatten.
# Abgrenzung zum Tempelkoloss (tools/monster/tempelplanet.py): dort heller Sandstein mit Gold und Türkis; hier
# dunkler Stein, rostrotes Band, gelbe Leuchtfugen, Stirnplatte mit Hörnern und Fortsätzen, Steinbänder.
# Gebaut mit dem Baukasten für kantige Steinfiguren (tools/monster/kantig.py, Farben je Ecke, Kampflicht) auf dem
# Skelett des Koloss-Grundmodells (mixamorig:*, Clips Walk, Attack und Run). Der Körper des Grundmodells wird ganz
# ersetzt; alle Teile hängen starr oder weich überblendet an ihren Knochen (Krone am Kopf, Gürtel am Becken, Bänder
# und Platten am jeweiligen Glied, Band und Umhang über den Schultern teils am Oberarm, damit das Heben der Fäuste sie
# nicht durchstößt). Arme gekürzt und abgespreizt, Ellenbogen nach außen (Unterarme hängen fast senkrecht).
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
        if simple:
            inner = [inner[0], inner[-1]]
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


def chest_w(co):
    w = torso_w(co)
    side = "Left" if co.x > 0 else "Right"
    k = smooth((abs(co.x) - 0.26) / 0.16) * smooth((co.z - 1.05) / 0.1) * 0.6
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
CHEST = [(1.36, 0.27, 0.21, 0.02), (1.25, 0.45, 0.29, 0.02), (1.08, 0.48, 0.32, 0.0), (0.9, 0.4, 0.29, -0.01)]


KX = 0.11         # Beine weiter außen als die Knochen (breiter Stand)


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
    def facet_rings(name, rings, n, seed, jit):
        rnd = random.Random(seed)
        pts = []
        for z, rx, ry, dy in rings:
            for k in range(n):
                a_ = RAD(22.5) + k * 2 * math.pi / n + rnd.uniform(-0.12, 0.12)
                f = 1 + rnd.uniform(-jit, jit)
                pts.append((rx * f * math.sin(a_), CY + dy - ry * f * math.cos(a_), z + rnd.uniform(-0.02, 0.02)))
        return hull(name, pts, 0.03)
    chest = facet_rings("Brust", CHEST, 10, 5, 0.06)
    belly = facet_rings("Bauch", [(0.98, 0.39, 0.28, -0.02), (0.84, 0.36, 0.27, -0.01), (0.7, 0.36, 0.26, 0.0)], 9, 6, 0.05)
    pelvis = facet_rings("Becken", [(0.76, 0.36, 0.26, 0.0), (0.6, 0.33, 0.24, 0.0), (0.5, 0.2, 0.17, 0.0)], 8, 7, 0.05)
    tag(give(chest, M["stein"]), chest_w); tag(give(belly, M["stein"]), torso_w); tag(give(pelvis, M["stein"]), torso_w)
    st += [chest, belly, pelvis]
    # zwei große Brustplatten und Bauchplatten (dunkler Stein, etwas heller, facettiert)
    for s_ in (-1, 1):
        for nm, (z0, z1, x0, x1, y0) in (("Bauchplatte", (0.84, 0.97, 0.02, 0.2, CY - 0.3)), ("Brustplatte", (0.98, 1.16, 0.03, 0.3, CY - 0.33))):
            q = [(s_ * x0, z0), (s_ * x1, z0 + 0.02), (s_ * (x1 - 0.02), z1), (s_ * (x0 + 0.01), z1 - 0.01)]
            if s_ < 0:
                q = q[::-1]
            o = tslab(nm + ("L" if s_ > 0 else "R"), q, y0, y0 + 0.18, 0.9, bevel=0.018, dome=0.02)
            tag(give(o, M["stein_hell"]), torso_w); st.append(o)
    for side, s_ in (("Left", 1), ("Right", -1)):
        sh, el, wr = bone_pt(arm, side + "Arm"), bone_pt(arm, side + "ForeArm"), bone_pt(arm, side + "Hand")
        # Schulterkugel (dreht um das Gelenk, deckt es in jeder Haltung)
        ball = rock("Schulter" + side, tuple(sh + Vector((s_ * 0.01, 0, 0.02))), (0.15, 0.145, 0.145), seed=3 + s_, n=16, bevel=0.03)
        up = facet_limb("Oberarm" + side, sh, el, [0.13, 0.145, 0.15], n=7, seed=13 + s_)
        st += rigid([give(ball, M["stein"]), give(up, M["stein"])], "mixamorig:%sArm" % side)
        elb = rock("Ellenbogen" + side, tuple(el), (0.17, 0.17, 0.17), seed=7 + s_, n=14, bevel=0.025)
        fore = facet_limb("Unterarm" + side, el, wr, [0.17, 0.18, 0.18], n=7, seed=17 + s_)
        st += rigid([give(elb, M["stein"]), give(fore, M["stein"])], "mixamorig:%sForeArm" % side)
        # Beine (etwas weiter außen als die Knochen, breite Haltung wie in der Vorlage)
        hip, knee, ank = bone_pt(arm, side + "UpLeg"), bone_pt(arm, side + "Leg"), bone_pt(arm, side + "Foot")
        kx = Vector((s_ * KX, 0, 0))
        th = facet_limb("Schenkel" + side, hip + Vector((s_ * 0.15, 0.0, 0.12)), knee + kx + Vector((0, 0, 0.05)), [0.2, 0.21, 0.185], n=7, seed=23 + s_)
        st += rigid([give(th, M["stein"])], "mixamorig:%sUpLeg" % side)
        kn = rock("Knie" + side, tuple(knee + kx), (0.18, 0.18, 0.15), seed=11 + s_, n=14, bevel=0.025)
        shin = facet_limb("Schienbein" + side, knee + kx, ank + kx + Vector((0, -0.01, 0.0)), [0.155, 0.165, 0.175], n=7, seed=29 + s_)
        st += rigid([give(kn, M["stein"]), give(shin, M["stein"])], "mixamorig:%sLeg" % side)
    return st


def build_feet(arm, M):
    """kurze, breite, hohe Blockfüße; vorn zwei kurze sandfarbene Zehenplatten, hinten außen eine Fersenplatte"""
    st = []
    for side, s_ in (("Left", 1), ("Right", -1)):
        Q = lambda pts: [(s_ * (x + KX - 0.08), y, z) for x, y, z in pts]
        segs(2)
        foot = hull("Fuss" + side, Q([(0.07, -0.23, 0.0), (0.5, -0.23, 0.0), (0.07, 0.24, 0.0), (0.5, 0.24, 0.0),
                                      (0.08, -0.23, 0.17), (0.49, -0.23, 0.17), (0.12, -0.12, 0.35), (0.46, -0.12, 0.35),
                                      (0.12, 0.21, 0.35), (0.46, 0.21, 0.35)]), bevel=0.04)
        segs(1)
        parts = [give(foot, M["stein"])]
        for i, (x0, x1, y0) in enumerate(((0.05, 0.255, -0.33), (0.27, 0.53, -0.35))):
            toe = hull("Zehenplatte%d" % i + side, Q([(x0, y0, 0.0), (x1, y0, 0.0), (x0, -0.14, 0.0), (x1, -0.14, 0.0),
                                                      (x0 + 0.01, y0 + 0.015, 0.1), (x1 - 0.01, y0 + 0.015, 0.1), (x0 + 0.02, -0.15, 0.21), (x1 - 0.02, -0.15, 0.21)]), bevel=0.02)
            parts.append(give(toe, M["sand"]))
        heel = hull("Fersenplatte" + side, Q([(0.36, 0.1, 0.0), (0.53, 0.1, 0.0), (0.36, 0.29, 0.0), (0.53, 0.29, 0.0),
                                             (0.37, 0.11, 0.16), (0.52, 0.11, 0.16), (0.37, 0.27, 0.13), (0.52, 0.27, 0.13)]), bevel=0.022)
        parts.append(give(heel, M["sand_dunkel"]))
        st += rigid(parts, "mixamorig:%sFoot" % side)
    return st


# ---------------------------------------------------------------- Kopf: Stirnplatte, Fortsätze, Augen

DZH = -0.055       # Kopf tief zwischen den Schultern (Vorlage: Schultern fast auf Augenhöhe)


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
        base = [c + d * dr + t_ * dt + Vector((0, 0, 1.5)) for dr in (-0.09, 0.09) for dt in (-0.1, 0.1)]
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
    for o in st + pl:
        o.data.transform(Matrix.Translation((0, 0, DZH)))
    return st, pl


# ---------------------------------------------------------------- Schal, Band, Umhang

def pick(keys, a):
    """lineare Überblendung von Werten (Zahl oder Tupel) über dem Winkel: keys = [(Winkel, Wert), …]"""
    if a <= keys[0][0]:
        return keys[0][1]
    for (a0, v0), (a1, v1) in zip(keys, keys[1:]):
        if a <= a1:
            t = smooth((a - a0) / (a1 - a0))
            return tuple(x + (y - x) * t for x, y in zip(v0, v1)) if isinstance(v0, tuple) else v0 + (v1 - v0) * t
    return keys[-1][1]


def build_cloth(M):
    st = []
    # ockerfarbener Schal: drei dicke runde Wülste (runder Querschnitt), so breit wie die Brust, seitlich bis an die
    # Augen, vorn tiefer bis auf das Brustbein; die Wülste laufen abwechselnd schräg
    TH = (72, 36, 0, -36, -72)
    def rolls(cs, q):
        P = []
        for rc, zc in cs:
            P += [(rc + q * 0.85 * math.cos(RAD(t)), zc + q * 1.1 * math.sin(RAD(t))) for t in TH]
        return P + [(cs[-1][0] - q * 0.4, cs[-1][1] - q * 1.15)]
    kf = {"f": rolls(((0.31, 1.272), (0.355, 1.17), (0.385, 1.06)), 0.058),
          "s": rolls(((0.35, 1.42), (0.4, 1.315), (0.43, 1.205)), 0.062),
          "b": rolls(((0.33, 1.4), (0.375, 1.3), (0.405, 1.2)), 0.06)}
    TW = (-0.012, -0.05, 0.04)
    def scarf(a):
        P = blend(kf, a, p=3.0)
        s_ = math.sin(RAD(a))
        return [(r, z + TW[min(i // len(TH), 2)] * s_) for i, (r, z) in enumerate(P)]
    kr = cloth("Schal", -180, 180, 12, scarf, 0.04, center=(0.0, HC.y + 0.05), closed=True, simple=True)
    tag(give(kr, M["ocker"]), lambda co: {"mixamorig:Spine2": 1 - smooth((co.z - 1.3) / 0.08), "mixamorig:Neck": smooth((co.z - 1.3) / 0.08)})
    st.append(kr)
    # gezackte ockerfarbene Brustkante unter dem Schal
    bk = cloth("Brustkante", -38, 38, 6, lambda a: [(surf(a, 1.04) + 0.09, 1.05), (surf(a, 0.97) + 0.1, 0.97), (surf(a, 0.9) + 0.1, 0.89 - notch(a, 19, 0.075, 9.5))],
               0.025, keys=notch_keys(-38, 38, 19, 9.5), simple=True)
    tag(give(bk, M["ocker"]), torso_w)
    st.append(bk)
    # rostrotes Band: dick wie gerollter Stoff (oben ein runder Wulst), breit über der rechten Schulter, diagonal über
    # die Brust zur linken Hüfte (Winkel negativ = rechte Körperseite), unten links mit großen Kerben
    S = [(-84, (0.36, 1.5)), (-40, (0.33, 1.43)), (0, (0.34, 1.24)), (40, (0.43, 1.16)), (80, (0.46, 1.07))]
    E = [(-84, (0.68, 1.15)), (-40, (0.5, 1.05)), (0, (0.43, 0.96)), (40, (0.48, 0.91)), (80, (0.5, 0.85))]
    FO = (0.0, 0.07, 0.045, 0.03, 0.05, 0.025, 0.035, 0.0)
    def band(a):
        (r0, z0), (r1, z1) = pick(S, a), pick(E, a)
        bump = 0.07 * smooth((-a - 40) / 25)                  # über die Schulterkugel gewölbt
        P = []
        for i in range(8):
            u = i / 7
            r, z = r0 + (r1 - r0) * u, z0 + (z1 - z0) * u
            r = max(r + bump * math.sin(math.pi * u), surf(a, z) + 0.04) + FO[i]
            z += bump * 0.6 * math.sin(math.pi * u) + (0.03 if i == 1 else 0.0)
            P.append((r, z))
        r, z = P[-1]
        P[-1] = (r, z - notch(a, 17, 0.075, 4) * smooth((a - 20) / 20))
        return P
    bd = cloth("Band", -84, 80, 9, band, 0.04, keys=notch_keys(20, 80, 17, 4), simple=True)
    tag(give(bd, M["rot"]), cape_w)
    st.append(bd)
    end = cloth("Bandende", 52, 92, 8, lambda a: [(0.5, 1.0), (0.52, 0.9), (0.53, 0.74 - notch(a, 13, 0.08, 2))], 0.025, keys=notch_keys(52, 92, 13, 2), simple=True)
    tag(give(end, M["rot"]), torso_w)
    st.append(end)
    # roter Wulst rund um den Schal (rahmt ihn ein): über der linken Schulter schmal, hinten und rechts breiter; vorn
    # links läuft er tief, vorn rechts geht er ins Band über
    W = [(24, (0.44, 1.12)), (60, (0.47, 1.3)), (95, (0.5, 1.43)), (180, (0.44, 1.445)), (265, (0.5, 1.45)), (305, (0.45, 1.4))]
    def roll(a):
        rc, zc = pick(W, a)
        q = 0.05
        return [(rc + q * math.cos(RAD(t)), zc + q * math.sin(RAD(t))) for t in (150, 100, 50, 0, -50, -100)]
    rw = cloth("Tuchwulst", 24, 305, 14, roll, 0.04, simple=True)
    tag(give(rw, M["rot"]), cape_w)
    st.append(rw)
    # kurzer Umhang hinten: hängt unter dem Wulst bis zur Rückenmitte, mit Spitze und kurzen breiten Kerben
    cb = [(0.4, 1.42), (0.44, 1.36), (0.455, 1.28), (0.462, 1.19), (0.465, 1.1), (0.462, 1.02), (0.455, 0.95)]
    cs = [(0.47, 1.42), (0.5, 1.39), (0.51, 1.37), (0.515, 1.355), (0.517, 1.345), (0.518, 1.335), (0.518, 1.33)]
    def cape(a):
        ab = abs(((a + 360) % 360) - 180)
        t = smooth(ab / 90) ** 1.3
        P = [(b[0] + (s[0] - b[0]) * t, b[1] + (s[1] - b[1]) * t) for b, s in zip(cb, cs)]
        P = [(r + 0.016 * max(0, i - 2) / 4 * math.sin(RAD(a) * 7), z) for i, (r, z) in enumerate(P)]
        r, z = P[-1]
        P[-1] = (r, z - notch(a, 22, 0.065, 11) * smooth((80 - ab) / 30))
        return P
    cp = cloth("Umhang", 95, 265, 10, cape, 0.03, keys=notch_keys(95, 265, 22, 11), simple=True)
    tag(give(cp, M["rot"]), cape_w)
    st.append(cp)
    return st


# ---------------------------------------------------------------- Gürtel, Rock, Latz

def build_belt(M):
    st = []
    RX, RY = 0.4, 0.31
    belt = cloth("Guertel", -180, 180, 20, lambda a: [(ell_r(a, RX, RY) - 0.005, 0.89), (ell_r(a, RX, RY) + 0.01, 0.88), (ell_r(a, RX, RY) + 0.022, 0.8),
                                                       (ell_r(a, RX, RY) + 0.01, 0.72), (ell_r(a, RX, RY) - 0.005, 0.71)], 0.045, closed=True)
    st.append(give(belt, M["leder"]))
    yb = CY - RY - 0.025
    segs(2)
    st.append(give(tslab("Schnalle", [(0.0, 0.635), (0.13, 0.8), (0.0, 0.965), (-0.13, 0.8)], yb - 0.045, yb + 0.05, 0.86, bevel=0.018, dome=0.035), M["sand"]))
    st.append(give(pyramid_gem("Schnallenstein", [(0.0, yb - 0.08, 0.71), (0.07, yb - 0.08, 0.8), (0.0, yb - 0.08, 0.89), (-0.07, yb - 0.08, 0.8)], (0.0, yb - 0.125, 0.803), 0.028), M["edel"]))
    segs(1)
    for a in (-44, 44, -136, 136):
        r = ell_r(a, RX, RY) + 0.022
        k = give(tslab("Schlaufe", [(-0.038, 0.69), (0.038, 0.69), (0.038, 0.91), (-0.038, 0.91)], -r - 0.012, -r + 0.05, 0.95, bevel=0.012), M["sand_dunkel"])
        place(k, loc=(0, CY, 0), rot=(0, 0, a))
        st.append(k)
    for o in st:
        tag(o, lambda co: {"mixamorig:Hips": 1.0})
    # ockerfarbener Rock links und rechts: wenige große Zacken; geht etwas mit dem Bein
    EV, PH = 36, 9
    for side, s_ in (("Left", 1), ("Right", -1)):
        lo, hi = (16, 164) if s_ > 0 else (-164, -16)
        sk = cloth("Rock" + side, lo, hi, 16, lambda a: [(ell_r(a, 0.395, 0.305), 0.74), (ell_r(a, 0.395, 0.305) + 0.028, 0.68),
                                                         (ell_r(a, 0.395, 0.305) + 0.05, 0.6 - notch(a, EV, 0.11, PH))], 0.03, center=(0.0, CY), keys=notch_keys(lo, hi, EV, PH))
        tag(give(sk, M["ocker"]), lambda co, side=side: {"mixamorig:Hips": 0.65, "mixamorig:%sUpLeg" % side: 0.35})
        st.append(sk)
    # rostroter Latz vorn und hinten bis etwa Kniehöhe, mit hellem Saum (zweite Lage dahinter)
    front = [(-0.11, 0.75), (0.11, 0.75), (0.105, 0.44), (0.08, 0.32), (0.05, 0.39), (0.015, 0.28), (-0.022, 0.36), (-0.06, 0.3), (-0.1, 0.42)]
    for nm, pts, y, tilt, zr in (("Latz_vorn", front, CY - RY - 0.04, -12, 0.75), ("Latz_hinten", [(x, z - 0.06 * (0.75 - z) / 0.45) for x, z in front], CY + RY + 0.04, 9, 0.75)):
        back = "hinten" in nm
        rim = flat_piece(nm + "_Saum", [(x * 1.13, zr - (zr - z) * 1.06) for x, z in pts], 0.014)
        top = flat_piece(nm, [(x * 0.97, zr - (zr - z) * 0.98) for x, z in pts], 0.016)
        for o, m, dy in ((rim, "rot_hell", 0.012), (top, "rot", 0.0)):
            if back:
                place(o, rot=(0, 0, 180))
            place(o, loc=(0, y + (-dy if back else dy), 0), rot=((-tilt if back else tilt), 0, 0), pivot=(0, 0, zr))
            tag(give(o, M[m]), lambda co: {"mixamorig:Hips": 1.0})
            st.append(o)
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
    segs(2)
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


def build_limbs(arm, M):
    st, pl = [], []
    for side, s_ in (("Left", 1), ("Right", -1)):
        el, wr = bone_pt(arm, side + "ForeArm"), bone_pt(arm, side + "Hand")
        # Unterarm = drei dicke Steinbänder ohne Lücke (sand, beige, sand), zum Handgelenk hin etwas größer
        segs(1)
        fa = [give(stone_band("Band_Ellenbogen" + side, el, wr, -0.2, 0.2, 0.235, 0.245, 3 + s_, chamfer=0.028), M["sand"]),
              give(stone_band("Band_beige" + side, el, wr, 0.2, 0.6, 0.25, 0.256, 5 + s_, chamfer=0.028), M["beige"]),
              give(stone_band("Band_Handgelenk" + side, el, wr, 0.6, 1.0, 0.26, 0.27, 7 + s_, chamfer=0.028), M["sand"])]
        st += rigid(fa, "mixamorig:%sForeArm" % side)
        # eine breite glühende Fuge zwischen letztem Band und Faust, unregelmäßig gezackt
        glow = wrap("Glut" + side, el, wr, 0.95, 1.12, 0.228, 0.22, tilt=0.03, bulge=0.004, edge=0.012, n=12, jag=0.035)
        pl += rigid([give(glow, M["glut"])], "mixamorig:%sForeArm" % side)
        fs, fp = sand_fist("Faust" + side, hand_frame(arm, side), 0.205, M)
        st += rigid(fs, "mixamorig:%sHand" % side); pl += rigid(fp, "mixamorig:%sHand" % side)
        # Schienbein = zwei dicke Steinbänder (beige oben, sand unten)
        knee, ank = bone_pt(arm, side + "Leg"), bone_pt(arm, side + "Foot")
        kx = Vector((s_ * KX, 0, 0))
        a, b = knee + kx, ank + kx
        tz = lambda z: (a.z - z) / (a.z - b.z)
        lg = [give(stone_band("Schienbein_beige" + side, a, b, tz(0.56), tz(0.39), 0.215, 0.222, 11 + s_), M["beige"]),
              give(stone_band("Schienbein_sand" + side, a, b, tz(0.39), tz(0.2), 0.228, 0.238, 13 + s_), M["sand"])]
        st += rigid(lg, "mixamorig:%sLeg" % side)
    return st, pl



@variante("wueste_sandkoloss", "koloss")
def sandkoloss(arm, body):
    remove_body(body)
    for o in [o for o in bpy.data.objects if o.name.startswith("Icosphere")]:
        bpy.data.objects.remove(o, do_unlink=True)
    shorten_arms(arm)
    spread_arms(arm, 22.0)
    fix_elbows(arm, extra=0.0, lo=10.0, hi=34.0, inward=70.0)   # Unterarme hängen eher senkrecht, Ellenbogen außen
    M = sand_tones()
    st, pl = build_body(arm, M), []
    st += build_feet(arm, M)
    hs, hp = build_head(M)
    st += rigid(hs, "mixamorig:Head"); pl += rigid(hp, "mixamorig:Head")
    st += build_cloth(M)
    st += build_belt(M)
    ls, lp = build_limbs(arm, M)
    st += ls; pl += lp
    pose_hands(arm)
    if os.environ.get("TEILE"):
        cnt = {}
        for o in st + pl:
            o.data.calc_loop_triangles()
            key = o.name.rstrip("0123456789.-_").replace("Left", "").replace("Right", "")
            cnt[key] = cnt.get(key, 0) + len(o.data.loop_triangles)
        for k_, v in sorted(cnt.items(), key=lambda kv: -kv[1]):
            print("TEIL %-28s %6d" % (k_, v))
    g = finish_armor(st, pl, arm, "Sandkoloss", "mixamorig:Spine2", seed=41, ao_dist=0.18)
    print("SANDKOLOSS", len(g.data.loop_triangles), "Dreiecke")


if __name__ == "__main__":
    run(VAR, OUT)
