# Wüstenwelt, großer Boss „Sandkoloss“ (Neubau nach der Vorlage Vorlage_Raw/Wuestenbosse_Referenz_v1:
# grosser_boss_ansichten.png – die große Hauptansicht links bestimmt Silhouette, Proportionen und Farben –,
# grosser_boss_details.png und BLENDER_HINWEISE.txt, Abschnitte GROSSER BOSS, MATERIALIEN, ANIMATION, KAMERAS).
#   Stand 6 (weicher, nach Kommentar zu Stand 5c). Steinriese aus dunkelbraunem Stein, präsenter Oberkörper (alles
#   über dem Becken um GROW vergrößert, Arme und Beine behalten ihre Größe), riesige Unterarme und Fäuste.
#   Rumpf: EIN glattes Netz von den Schultern bis in den Gürtel (build_torso); Brust- und Bauchmuskeln sind flache
#   Kissen im selben Netz (TORSO_PADS), keine aufgesetzten Platten. Kopf zwischen den Schultern, dunkle Gesichtsmulde
#   mit gelben Augen. Krone (build_head): Stirnreif mit heller Leiste, große Stirnraute mit breitem hellem Rahmen und
#   leuchtendem, facettiertem Stein (oben „Leuchten“, unten „Leuchten_tief“) samt Leuchtfeld dahinter, je Seite zwei
#   Flügelplatten mit Kerbe und ein nach innen gebogenes Horn, hinten zwei Fortsätze, in der Mitte ein hoher dunkler
#   Dorn. Ockerfarbener Schal (cowl): lockerer dicker Wurf aus drei weichen Wülsten, die schräg umeinander laufen,
#   weite Öffnung um den Kopf, vorn ein runder Bogen auf der Brust (kein V, keine Zacken). Darunter das rostrote Tuch
#   als dicke Lage mit Wulstrücken (tuch): rechte Schulter hoher Wulst, fällt schräg über die Brust, hinten gezackter
#   Saum; unter dem Tuch auf der Brust ockerfarbene Kragenzipfel. An der Hüfte von innen nach außen: Rumpf,
#   ockerfarbene Schürze (runde Schulter unter dem Gürtel, fällt dann fast senkrecht, weicher Zackensaum), roter
#   Lappen mit hellem Farbrand (vorn und hinten), braunes Gürtelband, Schnalle mit Raute (Gürtel, Schnalle und Lappen
#   starr am Becken). Unterarme aus drei facettierten Steinbändern (Sand, Beige, Sand), dazwischen und der Faust eine
#   gezackte Leuchtfuge; runde Findlingsfäuste. Unterarm, Fuge und Faust werden rechts gebaut und links als genaues
#   Spiegelbild übernommen (die linken Armknochen haben eine um 180 Grad gedrehte Rolle, siehe mirror_hand_roll).
#   Beine: drei gewickelte Bänder als EIN weiches Netz je Bein (leg_bands; ocker unten am breitesten, hell, ocker),
#   runde Kanten, kleiner Absatz mit Kehle statt Schattenfuge, leicht keilförmig geneigt, starr am Unterschenkel;
#   darin das dunkle Steinbein. Facettierte Blockfüße mit Kerbe und Abplatzern, Zehensteinen und Fersenstein.
#   Lagenregel (docs/MONSTER_EINBAU.md, „Lagen immer prüfen“): jede Lage liegt mit Luft über der darunter. Mit
#   PRUEFEN=1 zählt das Skript Flächenpaare verschiedener Teile, die sich schneiden (BVHTree.overlap), in Ruhe und in
#   Bildern von Walk, Attack und Run; erlaubte Ansatzstellen stehen in ANSATZ. SC_MASS=1 gibt die Maße der Teile in
#   Ruhe aus (Proportionen), SC_GAP=1 den Abstand von Schalsaum und Tuch zu ihrer Unterlage je 30 Grad.
# Abgrenzung zum Tempelkoloss (tools/monster/tempelplanet.py): dort heller Sandstein mit Gold und Türkis; hier
# dunkler Stein, rostrotes Band, gelbe Leuchtfugen, Stirnplatte mit Hörnern und Fortsätzen, Steinbänder.
# Gebaut mit dem Baukasten für kantige Steinfiguren (tools/monster/kantig.py, Farben je Ecke, Kampflicht) auf dem
# Skelett des Koloss-Grundmodells (mixamorig:*, Clips Walk, Attack und Run). Der Körper des Grundmodells wird ganz
# ersetzt; alle Teile hängen starr oder weich überblendet an ihren Knochen (Krone am Kopf, Gürtel am Becken, Bänder
# und Platten am jeweiligen Glied, das Tuch über den Schultern teils am Oberarm, damit das Heben der Fäuste es nicht
# durchstößt). Arme gekürzt und abgespreizt, Ellenbogen nach außen; im Angriff die Oberarme weiter vom Rumpf; Fußspitzen
# in allen Clips gerade nach vorn (2 Grad nach außen).
# Leuchten (Augen, Handgelenke, Stirnstein) hat ein eigenes Material „Leuchten“ (Stärke im Spiel anpassbar); die
# unteren Facetten des Stirnsteins und sein Leuchtfeld haben das dunklere „Leuchten_tief“.
# Diagnose zusätzlich: TEILE=1 (Dreiecke je Teil), SC_BONES=1 (Knochenlagen).
# Aufruf: blender -b -P tools/monster/wuestenbosse_sandkoloss.py -- wueste_sandkoloss <ziel.glb>
import os, sys
sys.dont_write_bytecode = True                  # keine .pyc-Dateien im Repo hinterlassen
_HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, _HERE)
if not os.path.exists(os.path.join(_HERE, "kantig.py")):   # Arbeitskopie außerhalb des Repos: Baukasten aus dem Repo
    sys.path.insert(0, os.environ.get("MONSTER_TOOLS", "/home/user/Handy-App-Tower-Defense_-No-Name/tools/monster"))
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
        # Fasen der Beinringe: oben heller, unten dunkler (Abstufung über die Farbe)
        "sand_hell": tone("Sand_hell", (1.0, 0.68, 0.34), var=0.04, edge=0.16, ao=0.25, shade=(0.66, 0.4, 0.2)),
        "beige_hell": tone("Beige_hell", (0.96, 0.82, 0.64), var=0.04, edge=0.12, ao=0.25, shade=(0.64, 0.5, 0.4)),
        "beige_dunkel": tone("Beige_dunkel", (0.66, 0.5, 0.36), var=0.04, edge=0.1, ao=0.3, shade=(0.44, 0.32, 0.24)),
        "ocker": tone("Ocker", (0.95, 0.6, 0.16), kind="haut", var=0.04, edge=0.12, ao=0.4, shade=(0.6, 0.34, 0.11)),
        "rot": tone("Rost", (0.8, 0.31, 0.21), kind="haut", var=0.05, edge=0.12, ao=0.45, shade=(0.42, 0.12, 0.08)),
        "rot_hell": tone("Rost_hell", (0.92, 0.5, 0.27), kind="haut", var=0.04, edge=0.1, ao=0.3, shade=(0.55, 0.22, 0.1)),
        "leder": tone("Leder", (0.5, 0.27, 0.13), kind="haut", var=0.05, edge=0.14, ao=0.3, shade=(0.22, 0.11, 0.07)),
        "edel": tone("Edelstein", (1.0, 0.72, 0.1), kind="glanz", var=0.03, edge=0.32, ao=0.12, shade=(0.88, 0.42, 0.02)),
        "glut": look("Leuchten", (1.0, 0.82, 0.2), rough=0.4, emit=(1.0, 0.76, 0.14), strength=2.4),
        # tieferes Orange für die Fassung der Rauten und die unteren Facetten (Runde 6: Rauten leuchten wie in der Vorlage)
        "glut_tief": look("Leuchten_tief", (1.0, 0.5, 0.08), rough=0.4, emit=(1.0, 0.42, 0.04), strength=2.0),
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
TW = (0.5, 0.12, 0.42, 0.12, 0.4, 0.15)


TW_UP, TW_Z0, TW_ZS = 0.2, 0.05, 0.1


def tuch_w(co):
    """rotes Tuch: Grundgewichte wie die Brust; der Fall über der Schulterkugel geht ganz mit dem Oberarm (sonst
    stößt der gehobene Arm hindurch), zum Schal hin weich auslaufend; vorn die Schärpe bleibt am Rumpf"""
    w = body_w(co)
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


def body_w(co):
    """Gewichte von Brust und Bauch (ein Netz) – auch für die Lagen, die darauf liegen (Zipfel, Tuch): gleiche
    Gewichte heißt keine Bewegung gegeneinander"""
    return chest_w(co) if co.z >= 1.04 else belly_w(co)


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


KX = 0.11         # Beine weiter außen als die Knochen (breiter Stand)


# Rumpf (Runde 6, Kommentar: „Die Bauchmuskeln sind etwas steif und sehen aus wie aufgeklebte Platten“): Brust und
# Bauch sind EIN weich modellierter Steinkörper; Brust- und Bauchmuskeln sind flache Kissen IN dieser Fläche mit runden
# Schultern und flachen Fugen (nichts ist aufgesetzt, nichts hat einen eigenen helleren Ton). Vorn zwei Brustkissen
# und zwei Reihen mit je vier Bauchkissen, in der Mitte eine durchgehende Rinne; hinten zwei Reihen Rückenkissen
# beiderseits der Wirbelrinne. Querschnitte (z, rx, ry, dy) von oben nach unten: oben schmal im Schal, Brust am
# breitesten, Bauch vorn leicht gewölbt, im Gürtel knapp innerhalb seiner Innenseite, darunter schlank (dort liegen
# Schürze und Lappen in eigenen Lagen).
TORSO = [(1.41, 0.2, 0.17, 0.03), (1.36, 0.325, 0.23, 0.02), (1.3, 0.392, 0.262, 0.02), (1.245, 0.445, 0.29, 0.02),
         (1.21, 0.465, 0.3, 0.014), (1.1, 0.478, 0.318, 0.0), (1.07, 0.468, 0.316, -0.006), (1.042, 0.457, 0.315, -0.012),
         (1.0, 0.442, 0.315, -0.02), (0.975, 0.43, 0.31, -0.02), (0.95, 0.418, 0.304, -0.019), (0.92, 0.399, 0.29, -0.015),
         (0.895, 0.376, 0.27, -0.009), (0.872, 0.3, 0.2, 0.0), (0.83, 0.225, 0.15, 0.0)]
# Spalten (Winkel, 0 = vorn; gespiegelt): Fugen bei 0, 33 und 58 Grad, Kissenschultern daneben; hinten Wirbelrinne
TORSO_A = (0.0, 8.0, 25.0, 33.0, 41.0, 51.0, 58.0, 74.0, 92.0, 110.0, 126.0, 138.0, 155.0, 171.0, 180.0)
# Kissen: (Winkel von, bis, z von, bis, Höhe) – je Körperseite
TORSO_PADS = ((0.0, 58.0, 1.07, 1.245, 0.025),                                       # Brust
              (0.0, 33.0, 0.975, 1.07, 0.021), (33.0, 58.0, 0.975, 1.07, 0.017),     # Bauch, obere Reihe
              (0.0, 33.0, 0.895, 0.975, 0.02), (33.0, 58.0, 0.895, 0.975, 0.016),   # Bauch, untere Reihe
              (126.0, 180.0, 1.07, 1.245, 0.014), (126.0, 180.0, 0.92, 1.07, 0.014))  # Rücken


def torso_pad(a, z):
    """Höhe des Reliefs (Muskelkissen) unter dem Winkel a in der Höhe z"""
    a = abs(((a + 180.0) % 360.0) - 180.0)
    d = 0.0
    for a0, a1, z0, z1, h in TORSO_PADS:
        if a0 <= a <= a1 and z0 <= z <= z1:
            ta, tz = (a - a0) / (a1 - a0), (z - z0) / (z1 - z0)
            ea, ez = 7.5 / (a1 - a0), 0.024 / (z1 - z0)
            d = max(d, h * smooth(ta / ea) * smooth((1 - ta) / ea) * smooth(tz / ez) * smooth((1 - tz) / ez))
    return d


def belly_w(co):
    """Bauch: im Gürtel ganz am Becken (wie der Gürtel), nach oben in die Rumpfgewichte"""
    f = smooth((co.z - 0.9) / 0.13)
    w = {b: v * f for b, v in torso_w(co).items()}
    w["mixamorig:Hips"] = w.get("mixamorig:Hips", 0.0) + 1 - f
    return w


def build_torso(M):
    """Brust und Bauch als ein glatt schattiertes Netz um die Körperachse (Spalten TORSO_A, Ringe TORSO), Relief
    radial nach außen; oben und unten zu einem Punkt geschlossen (liegt im Schal bzw. im Gürtel)"""
    angs = [-a for a in TORSO_A[:0:-1]] + list(TORSO_A[:-1])           # −180 … 171
    frames = []
    for a in angs:
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0.0))
        fr = [Vector((0.0, CY + TORSO[0][3], TORSO[0][0] + 0.012))]
        for z, rx, ry, dy in TORSO:
            fr.append(Vector((0.0, CY + dy, z)) + d * (ell_r(a, rx, ry) + torso_pad(a, z)))
        fr.append(Vector((0.0, CY, TORSO[-1][0] - 0.01)))
        frames.append(fr)
    o = sweep("Rumpf", frames, closed=True, bevel=0.0)
    return tag(give(o, M["stein"]), body_w)


def build_body(arm, M):
    st = []
    segs(1)
    # Brust und Bauch: ein weicher Steinkörper mit eingelassenem Muskelrelief (build_torso); Taille und Becken
    # darunter bleiben kantige Hüllen (verdeckt von Gürtel, Schürze und Lappen)
    def facet_rings(name, rings, n, seed, jit, zj=0.02):
        rnd = random.Random(seed)
        pts = []
        for z, rx, ry, dy in rings:
            for k in range(n):
                a_ = RAD(22.5) + k * 2 * math.pi / n + rnd.uniform(-0.12, 0.12)
                f = 1 + rnd.uniform(-jit, jit)
                pts.append((rx * f * math.sin(a_), CY + dy - ry * f * math.cos(a_), z + rnd.uniform(-zj, zj)))
        return hull(name, pts, 0.03)
    waist = facet_rings("Taille", [(0.885, 0.235, 0.155, 0.0), (0.72, 0.235, 0.155, 0.0)], 8, 8, 0.03)
    pelvis = facet_rings("Becken", [(0.76, 0.235, 0.155, 0.0), (0.64, 0.25, 0.2, 0.0), (0.57, 0.12, 0.11, 0.0)], 8, 7, 0.04)
    tag(give(waist, M["stein"]), torso_w); tag(give(pelvis, M["stein"]), torso_w)
    st += [waist, pelvis, build_torso(M)]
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


def glow_gem(name, outline, y, depth, M, field=None):
    """leuchtende Raute (Runde 6): geschliffener Stein mit vier Facetten, die oberen hell (Leuchten), die unteren
    tiefer orange (Leuchten_tief); field = Umriss des Leuchtfelds dahinter (Fuge zwischen Stein und Rahmen).
    outline = (x, z) von vorn, y = Ebene der Rückseite, depth = Höhe der Spitze. Liefert Teile mit festen Farben."""
    cx = sum(p_[0] for p_ in outline) / len(outline); cz = sum(p_[1] for p_ in outline) / len(outline)
    g = pyramid_gem(name, [(x, y, z) for x, z in outline], (cx, y - depth, cz + 0.004), 0.008, bevel=0.0)
    give(g, M["glut"], M["glut_tief"])
    for pl_ in g.data.polygons:
        pl_.material_index = 1 if pl_.normal.z < -0.05 else 0
        pl_.use_smooth = False
    out = [g]
    if field:
        out.append(give(tslab(name + "_Feld", field, y - 0.004, y + 0.01, 1.0, bevel=0.0), M["glut_tief"]))
    return out


def build_head(M):
    """Kopf (Runde 6: näher an der Vorlage): breiterer dunkler Schädel mit Gesichtsmulde; Stirnplatte mit breitem,
    gefastem Rahmen um die leuchtende Raute, links und rechts ein Kronenband als schräge Braue mit heller Leiste an
    der Unterkante (drei Stücke, dazwischen Kerben), außen je ein kurzes dickes Horn, dessen Spitze nach INNEN biegt;
    dahinter ein hoher dunkler Dorn, ein kleinerer daneben und zwei sandfarbene Blöcke (Hauptansicht der Vorlage)."""
    st, pl = [], []
    segs(2)
    # dunkler Schädel (breiter als hoch, wie in der Vorlage) und Gesichtsmulde
    skull = rock("Schaedel", tuple(HC + Vector((0, 0.03, 0.02))), (0.232, 0.195, 0.21), seed=21, n=20, bevel=0.03)
    face = tslab("Gesicht", [(-0.172, 1.5), (0.172, 1.5), (0.194, 1.42), (0.14, 1.36), (-0.14, 1.36), (-0.194, 1.42)], HC.y - 0.175, HC.y + 0.0, 0.9, bevel=0.03, dome=0.02)
    st += [give(skull, M["stein"]), give(face, M["gesicht"])]
    cc = (0.0, HC.y + 0.02)
    yf = cc[1] - 0.262
    cr = lambda a: ell_r(a, 0.318, 0.282)                    # Außenseite des Kronenbands (folgt dem breiteren Kopf)
    zb = lambda a: 1.49 + 0.0011 * abs(a)                    # Unterkante steigt nach außen (Braue)
    zt = lambda a: 1.608 + 0.0003 * abs(a)

    def block(name, a0, a1, z0, z1, depth, n=3, grow=0.0, bevel=0.016, zin=0.0):
        """Block auf dem Kronenband: Winkel a0..a1, Höhe z0(a)..z1(a), Außenseite cr + grow, Stärke nach innen;
        zin: die Innenkante liegt so viel höher (Oberseite fällt nach außen ab)"""
        f0 = z0 if callable(z0) else (lambda a, v=z0: v)
        f1 = z1 if callable(z1) else (lambda a, v=z1: v)
        pts = []
        for i in range(n):
            a = a0 + (a1 - a0) * i / (n - 1)
            d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0))
            for r_, zf, dz in ((cr(a) + grow, f0, 0.0), (cr(a) + grow, f1, 0.0), (cr(a) + grow - depth, f0, 0.0), (cr(a) + grow - depth, f1, zin)):
                pts.append(Vector((cc[0], cc[1], zf(a) + dz)) + d * r_)
        return hull(name, pts, bevel)

    # Stirnplatte: Grundplatte (unten spitz zwischen den Augen, oben spitz), darauf ein breiter Rahmen mit Fase,
    # darin vertieft das Leuchtfeld und der geschliffene Stein
    KITE = [(0.0, 1.45), (0.112, 1.565), (0.146, 1.668), (0.0, 1.868), (-0.146, 1.668), (-0.112, 1.565)]
    kc = (0.0, 1.655)
    kite = lambda k: [(kc[0] + (x - kc[0]) * k, kc[1] + (z - kc[1]) * k) for x, z in KITE]
    yb = yf - 0.03
    st.append(give(tslab("Stirnraute", KITE, yb, yb + 0.062, 0.9, bevel=0.02, dome=0.006), M["sand"]))   # hinten frei vor dem Gesicht
    fr = [[Vector((xo, yb + 0.006, zo)), Vector((xm, yb - 0.034, zm)), Vector((xn, yb - 0.034, zn)), Vector((xi, yb + 0.006, zi))]
          for (xo, zo), (xm, zm), (xn, zn), (xi, zi) in zip(kite(0.93), kite(0.83), kite(0.62), kite(0.52))]
    st.append(give(sweep("Stirnrahmen", fr, closed=True, bevel=0.007, segs=1), M["sand_hell"]))
    pl += glow_gem("Stirnstein", [(0.0, 1.572), (0.058, 1.658), (0.0, 1.756), (-0.058, 1.658)], yb - 0.008, 0.042, M, field=kite(0.56))
    for s_ in (-1, 1):
        # Kronenband als schräge Braue: innen ein gebogener Block neben der Stirnplatte, außen ein dickerer Block, der
        # das Horn trägt; dazwischen eine Kerbe (die beiden Blöcke stoßen mit gebrochenen Kanten aneinander)
        def stone(name, rows, bevel):
            """Hülle aus (Winkel, z, Überstand, Stärke): je Zeile ein Punkt außen und einer innen"""
            pts = []
            for a_, z_, g_, dp in rows:
                dd = Vector((math.sin(RAD(s_ * a_)), -math.cos(RAD(s_ * a_)), 0))
                pts += [Vector((cc[0], cc[1], z_)) + dd * r_ for r_ in (cr(a_) + g_, cr(a_) + g_ - dp)]
            return hull(name, pts, bevel)
        st.append(give(block("Stirnfluegel%d" % s_, s_ * 7, s_ * 36.5, zb, zt, 0.088, n=4, bevel=0.012), M["sand"]))
        segs(1)
        st.append(give(stone("Stirnfluegel_aussen%d" % s_, [(38, zb(38), 0.01, 0.1), (53, zb(53), 0.01, 0.1), (68, zb(68), 0.01, 0.1),
                                                           (38, 1.63, 0.01, 0.1), (53, 1.645, 0.01, 0.1), (68, 1.65, 0.01, 0.1)], 0.012), M["sand"]))
        # Horn: EIN gebogenes Stück (vier Querschnitte von unten nach oben): dicker Schaft auf dem äußeren Block, die
        # Spitze biegt nach INNEN (zur Stirnplatte), Oberseite schräg (innen höher)
        hf = []
        for a0, a1, z0, z1, g_, dp in ((53.5, 68, 1.63, 1.63, 0.014, 0.085), (53.5, 68, 1.745, 1.74, 0.016, 0.085), (50, 65, 1.81, 1.795, 0.013, 0.08),
                                       (44.5, 58, 1.868, 1.832, 0.008, 0.074)):
            fr_ = []
            for a_, z_, r_ in ((a0, z0, g_), (a1, z1, g_), (a1, z1, g_ - dp), (a0, z0, g_ - dp)):
                dd = Vector((math.sin(RAD(s_ * a_)), -math.cos(RAD(s_ * a_)), 0))
                fr_.append(Vector((cc[0], cc[1], z_)) + dd * (cr(a_) + r_))
            hf.append(fr_ if s_ > 0 else fr_[::-1])
        st.append(give(sweep("Stirnhorn%d" % s_, hf, bevel=0.011, segs=1), M["sand"]))
        # helle Leiste entlang der Unterkante (Rahmen der Braue), ein durchgehendes Stück
        st.append(give(block("Stirnleiste%d" % s_, s_ * 7.5, s_ * 68, lambda a: zb(a) - 0.014, lambda a: zb(a) + 0.024, 0.05, n=5, grow=0.022, bevel=0.01),
                       M["sand_hell"]))
        segs(2)
        # sandfarbener Block hinten seitlich (Vorlage: helle Fortsätze neben den dunklen Dornen): dick, nach oben
        # verjüngt, oben flach, leicht nach außen geneigt
        a = s_ * 132
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)), 0)); c = Vector((cc[0], cc[1], 0)) + d * 0.17
        t_ = Vector((-d.y, d.x, 0))
        base = [c + d * dr + t_ * dt + Vector((0, 0, 1.55)) for dr in (-0.09, 0.09) for dt in (-0.1, 0.1)]
        top = [c + d * (dr + 0.07) + t_ * dt + Vector((0, 0, 1.86 + 0.5 * dr)) for dr in (-0.045, 0.045) for dt in (-0.045, 0.045)]
        st.append(give(hull("Fortsatz%d" % s_, base + top, 0.022), M["sand_dunkel"]))
        # Augen: flach, schräg (innen tief, außen hoch), unten rund – leuchtend
        ex = [(0.022, 1.44), (0.066, 1.412), (0.116, 1.412), (0.15, 1.438), (0.154, 1.487), (0.138, 1.497)]
        segs(1)
        e = tslab("Auge%d" % s_, [(s_ * x, z) for x, z in (ex if s_ > 0 else ex[::-1])], HC.y - 0.205, HC.y - 0.16, 0.95, bevel=0.006)
        pl.append(give(e, M["glut"]))
        segs(2)
    # mittlerer Dorn: dicker dunkler Steindorn hinter der Stirnplatte; daneben (hinten links) ein kleinerer
    b0 = Vector((0.0, HC.y + 0.09, 1.5)); tip = Vector((0.0, HC.y + 0.14, 2.0))
    st.append(give(limb("Dorn", [tuple(b0), tuple(b0.lerp(tip, 0.55)), tuple(tip)], [(0.15, 0.13), (0.1, 0.09), 0.02], segs=6, roll=0, bevel=0.018), M["dorn"]))
    b0 = Vector((0.085, HC.y + 0.16, 1.52)); tip = Vector((0.14, HC.y + 0.24, 1.86))
    segs(1)
    st.append(give(limb("Dorn_klein", [tuple(b0), tuple(b0.lerp(tip, 0.55)), tuple(tip)], [(0.1, 0.09), (0.07, 0.06), 0.018], segs=5, roll=20, bevel=0.016), M["dorn"]))
    segs(2)
    piv = Vector((0.0, HC.y, HC.z))
    T = Matrix.Translation(piv + Vector((0, 0, DZH))) @ Matrix.Scale(HS, 4) @ Matrix.Translation(-piv)
    for o in st + pl:
        o.data.transform(T)
    return st, pl


# ---------------------------------------------------------------- Schal und Tuch

# Lagen von innen nach außen: Rumpf -> rotes Tuch (aus der Körperfläche abgeleitet) -> Schal (eine gewickelte
# Stoffhülle von den Augen bis auf Brust und Schultern) -> Kopf und Stirnplatte. Alle Teile um dieselbe Achse (0, CY).
# Tuch und Schal werden mit Strahlen von der Achse an den fertigen Teilen darunter gemessen und mit Luft darübergelegt.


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


# Rotes Tuch (Runde 6: dicker, weicher): Stoffstärke, Luft zur Unterlage, Winkelschritt; Saumhöhe je Winkel: von der
# rechten Schulter (−x) fällt es schräg über die Brust bis zum tiefsten Punkt links der Mitte (+x), steigt von dort
# steil zur linken Schulter; hinten ein kurzer Umhang. Drei dicke Faltenwülste laufen dem Saum nach (TUCH_ROLLS:
# Grenzen der Wülste als Anteil der Stofflänge vom Schal bis zum Saum), der letzte ist der dicke, eingerollte Saum.
TUCH_T = 0.03
TUCH_GAP = 0.02
TUCH_STEP = 15.0
TUCH_HEM = [(-180, 1.0), (-135, 1.04), (-108, 1.205), (-78, 1.195), (-50, 1.14), (-20, 1.08), (10, 1.03), (30, 1.005),
            (48, 1.09), (64, 1.2), (80, 1.27), (108, 1.27), (135, 1.09), (180, 1.0)]
# Form einer Tuchfalte: flach ansteigende Bahn, die mit einem runden Rücken über der nächsten endet (Falten liegen wie
# Lagen übereinander, keine aufgesetzten Würste)
DRAPE = ((0.22, 0.25), (0.5, 0.58), (0.78, 1.0), (0.93, 0.74))
TUCH_ROLLS = (0.2, 0.47, 0.74, 1.0)
# Schal (Runde 6, Kommentar: „Der goldene Schalpart sieht aus wie ein Bart. Dieser muss lockerer und weicher werden
# mit den Rundungen.“): statt einer Hülle mit spitzem V und Zipfeln unter dem Gesicht ein lockerer, dicker Stoffwurf
# aus drei runden Wülsten übereinander, nach unten breiter (liegt auf Schultern, Tuch und Brust auf), vorn ein runder
# Bogen (kein V, keine Zacken). COWL_TOP: oberer Rand (vorn knapp unter den Augen, im Nacken höher); COWL_HEM: tiefste
# Unterkante (vorn rund auf der Brust; seitlich und hinten liegt der Schal früher auf); COWL_R: Außenradius des
# untersten Wulstes vorn, seitlich, hinten; COWL_OPEN: Luft zwischen Kopf und Rand (weite Öffnung).
COWL_TOP = [(-180, 1.635), (-90, 1.61), (-40, 1.56), (0, 1.552), (40, 1.56), (90, 1.61), (180, 1.635)]
COWL_HEM = [(-180, 1.385), (-110, 1.375), (-82, 1.35), (-56, 1.298), (-30, 1.267), (0, 1.262), (30, 1.267), (56, 1.298), (82, 1.35), (110, 1.375), (180, 1.385)]
COWL_T = 0.02
COWL_R = (0.45, 0.42, 0.385)
COWL_CL = 0.01
COWL_OPEN = 0.028
COWL_STEP = 12.0
# Form eines Wulstes: (Anteil der Höhe, Anteil der Wölbung) – hängt leicht durch (dickste Stelle unter der Mitte)
ROLL = ((0.17, 0.52), (0.44, 0.9), (0.7, 1.0), (0.9, 0.7))


def build_cloth(M, obst, arm):
    """rotes Tuch zuerst (schmiegt sich an Brust, Schultern und Rücken und fällt über die Schulterrundung), dann der
    Schal als EINE geschlungene Stoffhülle darauf (Runde 5b, statt drei Ringen)"""
    from mathutils.bvhtree import BVHTree
    st = []

    def tree_of(objs):
        vs, fs = [], []
        for o in objs:
            off = len(vs)
            vs += [o.matrix_world @ v.co for v in o.data.vertices]
            fs += [tuple(off + i for i in p.vertices) for p in o.data.polygons]
        return BVHTree.FromPolygons(vs, fs)

    torso = [o for o in obst if o.name.startswith(("Rumpf", "Schulter", "Oberarm"))]
    headp = [o for o in obst if o.name.startswith(("Schaedel", "Gesicht"))]
    btree = tree_of(torso)

    def outline(trees, A, cz, phis, cl, nb=(-3.0, 0.0, 3.0)):
        """Außenkontur im Halbschnitt unter dem Winkel A: Strahlen von der Achse (Höhe cz) unter den Steigungen phis
        von außen herein, äußerster Treffer (auch an den Nachbarwinkeln nb) plus cl entlang des Strahls (schräg
        getroffene Flächen mit mehr Abstand); kleine Mulden überspannt (Stoff unter Spannung)"""
        c = Vector((0.0, CY, cz))
        T = []
        for ph in phis:
            best = 0.0
            for da in nb:
                d = Vector((math.sin(RAD(A + da)), -math.cos(RAD(A + da)), 0.0))
                u = d * math.cos(ph) + Vector((0, 0, math.sin(ph)))
                for tree in trees:
                    hit = tree.ray_cast(c + u * 1.6, -u, 1.6)
                    if hit[0] is None:
                        continue
                    best = max(best, 1.6 - hit[3] + cl / max(abs(hit[1].dot(u)), 0.4))
            T.append(best)
        for _ in range(6):
            T = [T[0]] + [max(T[i], 0.5 * (T[i - 1] + T[i + 1]) * math.cos(phis[0] - phis[1])) for i in range(1, len(T) - 1)] + [T[-1]]
        return [(t * math.cos(ph), cz + t * math.sin(ph)) for t, ph in zip(T, phis)]

    def resample(pts, n):
        """Kurve neu abtasten: n gleiche Abschnitte oder eine Liste von Anteilen der Länge (0..1)"""
        L = [0.0]
        for (r0, z0), (r1, z1) in zip(pts, pts[1:]):
            L.append(L[-1] + math.hypot(r1 - r0, z1 - z0))
        out = []
        for fr in ([i / n for i in range(n + 1)] if isinstance(n, int) else n):
            s_ = L[-1] * fr
            k = min(max(j for j in range(len(L)) if L[j] <= s_ + 1e-9), len(pts) - 2)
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

    # ------------------------------------------------ rotes Tuch
    # Kontur aus der Körperoberfläche (Brust, Rücken, Schulterkugel, Oberarm) plus TUCH_GAP + Stoffstärke; darunter
    # fällt der Stoff mit der Schwerkraft: wo die Fläche wieder nach innen geht (unter der Schulterrundung), hängt er
    # fast senkrecht weiter (läuft höchstens um LEAN nach innen), statt waagrecht abzustehen. Asymmetrisch wie die
    # Vorlage: über der rechten Schulter (von vorn gesehen links) länger, dicker gefaltet, vorn schräg über die Brust.
    PHI = [RAD(85.0 - 2.5 * i) for i in range(59)]           # +85 bis −60 Grad
    LEAN = 0.18
    curves = {}

    def body_curve(A):
        A = round(((A + 180.0) % 360.0) - 180.0, 4)
        if A not in curves:
            P = outline([btree], A, 1.12, PHI, TUCH_T + TUCH_GAP)
            Q = [P[0]]
            for r, z in P[1:]:
                rp, zp = Q[-1]
                if z < zp:
                    r = max(r, rp - LEAN * (zp - z))
                Q.append((r, z))
            curves[A] = Q
        return curves[A]

    def cowl_hem(A):
        """Unterkante des Schals ohne Zipfel: vorn breites V tief auf der Brust, seitlich auf der Schulter, im Nacken hoch"""
        return pick(COWL_HEM, A)

    # ------------------------------------------------ ockerfarbene Zipfel des inneren Kragens
    # Vorlage (Detailblatt und Hauptansicht): unter dem roten Tuch schauen links der Mitte gerissene ockerfarbene
    # Zipfel auf die Brust heraus. Sie gehören nicht mehr an den Schal unter dem Gesicht („Bart“), sondern liegen als
    # eigene dünne Lage direkt auf dem Rumpf UNTER dem Tuch (das Tuch wird danach über Rumpf und Zipfel gelegt).
    ZA0, ZA1, ZT = -14.0, 66.0, 0.016

    def zipfel(a):
        hem = pick(TUCH_HEM, a)
        win = smooth((a - ZA0) / 14.0) * smooth((ZA1 - a) / 14.0)
        zb = max(hem + 0.03 - win * (0.055 + notch(a, 26.0, 0.075, 5.0)), 0.918)   # endet über dem Gürtel
        P = outline([btree], a, 1.12, PHI, ZT + 0.014)
        return resample(cut(P, hem + 0.07, zb), 4)

    zp = cloth("Kragenzipfel", ZA0, ZA1, 80.0, zipfel, ZT, keys=[-11.5 + 6.5 * k_ for k_ in range(12)])   # Stützwinkel treffen Spitzen und Kerben (Teilung 26 Grad)
    tag(give(zp, M["ocker"]), body_w)
    st.append(zp)
    btree = tree_of(torso + [zp])                            # das Tuch liegt auch über den Zipfeln
    curves.clear()

    # Stützstellen entlang des Stoffs: oben glatt (liegt unter dem Schal), dann je Wulst Kehle – ROLL – Kehle
    def tuch_t(A):
        b = list(TUCH_ROLLS)
        b[1] += 0.035 * math.sin(RAD(2.0 * A + 30.0)); b[2] += 0.03 * math.sin(RAD(3.0 * A - 40.0))
        T_, D_ = [0.0, b[0] * 0.5, b[0]], [0.0, 0.0, 0.0]
        for (t0, t1), g in zip(zip(b, b[1:]), (0.8, 1.0, 0.9)):
            for f, w in DRAPE:
                T_.append(t0 + (t1 - t0) * f); D_.append(w * g)
            T_.append(t1); D_.append(0.0)
        return T_, D_

    def tuch(a):
        A = ((a + 180) % 360) - 180
        zh = pick(TUCH_HEM, A)
        zt = 1.42                                            # oberer Rand liegt verdeckt unter dem Schal
        # ausgerissener Saum: hinten breite Zacken (Umhang), vorn nur wenige flache Risse
        back = smooth((abs(A) - 105.0) / 25.0)
        zh -= notch(a, 2 * TUCH_STEP, 0.045 * back + 0.012 * (1 - back) * (1 + math.sin(RAD(a) * 5.0)))
        T_, D_ = tuch_t(A)
        P = resample(cut(body_curve(A), zt, zh), T_)
        # Höhe der Wülste: vorn über der Brust am dicksten, über der rechten Schulter (−x) ein hoher Wulst, hinten flacher
        amp = 0.014 + 0.014 * smooth((math.cos(RAD(A + 15.0)) + 0.35) / 0.9) + 0.03 * math.exp(-((A + 88.0) / 30.0) ** 2)
        Q = []
        for i, (r, z) in enumerate(P):
            (r0, z0), (r1, z1) = P[max(i - 1, 0)], P[min(i + 1, len(P) - 1)]
            l = math.hypot(r1 - r0, z1 - z0) or 1.0
            nr, nz = max(0.0, -(z1 - z0) / l), max(0.0, (r1 - r0) / l)      # nach außen bzw. oben, nie in die Unterlage
            k = amp * D_[i]
            Q.append((r + k * nr, z + k * nz))
        return Q

    td = cloth("Tuch", -180, 180, TUCH_STEP, tuch, TUCH_T, closed=True, simple=4)   # Innenseite liegt verdeckt auf
    tag(give(td, M["rot"]), tuch_w)
    st.append(td)

    # ------------------------------------------------ Schal: lockerer Stoffwurf aus drei Wülsten
    # Je Winkel ein Querschnitt von innen oben nach außen unten: Lippe am Kopf (COWL_OPEN Luft), runder oberer Rand,
    # drei Wülste, jeder weiter außen als der darüber, dazwischen Kehlen; der unterste liegt auf Tuch und Schulter auf
    # (Höhe aus der Unterlage gemessen) bzw. hängt vorn als runder Bogen auf die Brust (COWL_HEM) und schließt unten
    # zur Unterlage. Die Kehlen laufen schräg um den Hals (gegenläufig geneigt), dadurch sind die Wülste ungleich dick
    # wie bei einem gewickelten Tuch. Alles liegt mindestens COWL_CL über Kopf, Rumpf und Tuch.
    ctree = tree_of(torso + [td])
    head_r = ray_radius(headp)
    low_r = ray_radius(torso + [td])
    CPHI = [RAD(80.0 - 2.0 * i) for i in range(66)]
    ccurves = {}

    def under_curve(A):
        A = round(((A + 180.0) % 360.0) - 180.0, 4)
        if A not in ccurves:
            ccurves[A] = outline([ctree], A, 1.12, CPHI, COWL_CL, nb=(-4.0, 0.0, 4.0))
        return ccurves[A]

    def cowl(a):
        A = ((a + 180) % 360) - 180
        zt = pick(COWL_TOP, A)
        R3 = fsb(COWL_R, A) * (1 + 0.02 * math.sin(RAD(2.0 * A + 40.0)))
        # Auflage: Höhe, in der die Unterlage (von oben kommend) den Radius unter dem untersten Wulst erreicht
        U = under_curve(A)
        rq = R3 - 0.075 - COWL_T
        zu = U[-1][1]
        for (r0, z0), (r1, z1) in zip(U, U[1:]):
            if r1 >= rq:
                zu = z0 + (z1 - z0) * min(max((rq - r0) / ((r1 - r0) or 1.0), 0.0), 1.0)
                break
        zb = max(pick(COWL_HEM, A), zu + COWL_T + 0.004)
        H = zt - zb
        r_in = max(head_r(A, zt), head_r(A, zt - 0.045)) + COWL_CL + COWL_OPEN
        R1 = max(r_in + 0.06, R3 - 0.1)
        R3 = max(R3, R1 + 0.05)
        R2 = (R1 + R3) / 2 + 0.006
        # locker gelegt: jeder Wulst ist um den Hals herum etwas ungleich dick
        R1 += 0.012 * math.sin(RAD(3.0 * A + 70.0)); R2 += 0.014 * math.sin(RAD(2.0 * A - 60.0)) + 0.006 * math.sin(RAD(5.0 * A))
        c1 = zt - H * (0.31 + 0.12 * math.cos(RAD(A + 50.0)))
        c2 = zt - H * (0.65 + 0.11 * math.cos(RAD(A - 130.0)))
        pts = [(r_in, zt - 0.045), (r_in + 0.008, zt - 0.01), (R1 - 0.034, zt + 0.006)]
        for (ra, za), (rb, zb_), R in (((R1 - 0.034, zt + 0.006), (R1 - 0.02, c1), R1), ((R1 - 0.02, c1), (R2 - 0.02, c2), R2),
                                       ((R2 - 0.02, c2), (0.0, zb), R3)):
            if rb == 0.0:                                    # unten: zur Unterlage hin schließen (nicht bis unter den Kopf)
                rb = max(max(head_r(A, zb_), low_r(A, zb_)) + COWL_CL + COWL_T + 0.002, R3 - 0.1)
            for f, w in ROLL:
                rbase = ra + (rb - ra) * f
                pts.append((rbase + (R - rbase) * w, za + (zb_ - za) * f))
            pts.append((rb, zb_))
        out = []
        for r, z in pts:                                     # nirgends näher als COWL_CL an Kopf, Rumpf und Tuch
            out.append((max(r, max(head_r(A, z), low_r(A, z)) + COWL_CL + COWL_T), z))
        return out

    sc_ = cloth("Schal", -180, 180, COWL_STEP, cowl, COWL_T, closed=True, simple=True)
    # Gewichte: oben mit dem Hals, unten mit der Brust; über den Schultern genau wie das Tuch darunter (Gewichte der
    # Tuchfläche am nächsten Punkt, baryzentrisch gemittelt)
    tv = [td.matrix_world @ v.co for v in td.data.vertices]
    td.data.calc_loop_triangles()
    tris = [tuple(t.vertices) for t in td.data.loop_triangles]
    ttr = BVHTree.FromPolygons(tv, tris)
    tw = [tuch_w(v) for v in tv]

    def cloth_w(co):
        loc, _, i, _ = ttr.find_nearest(co)
        a_, b_, c_ = tris[i]
        A_, B_, C_ = tv[a_], tv[b_], tv[c_]
        v0, v1, v2 = B_ - A_, C_ - A_, loc - A_
        d00, d01, d11, d20, d21 = v0.dot(v0), v0.dot(v1), v1.dot(v1), v2.dot(v0), v2.dot(v1)
        den = (d00 * d11 - d01 * d01) or 1e-9
        lb = (d11 * d20 - d01 * d21) / den; lc = (d00 * d21 - d01 * d20) / den; la = 1 - lb - lc
        out = {}
        for wv, l in ((tw[a_], la), (tw[b_], lb), (tw[c_], lc)):
            for b, v in wv.items():
                out[b] = out.get(b, 0.0) + v * l
        return out

    def W(co):
        g = smooth((co.z - 1.42) / 0.12)
        w = {"mixamorig:Spine2": 1 - g, "mixamorig:Neck": g}
        f = smooth((abs(co.x) - 0.2) / 0.12) * smooth((1.46 - co.z) / 0.08)
        if f > 0:
            w = {b: v * (1 - f) for b, v in w.items()}
            for b, v in cloth_w(co).items():
                w[b] = w.get(b, 0.0) + v * f
        return w
    tag(give(sc_, M["ocker"]), W)
    st.append(sc_)
    return st


# ---------------------------------------------------------------- Gürtel, Schürze, Lappen
#   Lagen an der Hüfte von innen nach außen: Rumpf -> ockerfarbene Zackenschürze -> roter Lappen mit hellem Farbrand
#   (mittig, vorn und hinten) -> Gürtel -> Schnalle mit Raute. Schürze und Lappen beginnen unter dem Gürtel und kommen
#   unten unter ihm hervor.

RX, RY = 0.42, 0.31                   # Gürtel (Außenseite); Runde 6: 2 cm breiter, die Schürze kommt weiter außen hervor
HIP = {"rumpf": (0.25, 0.17), "saum": (0.31, 0.228), "lappen": (0.335, 0.255)}
LAP_OUT = [(-0.11, 0.75), (0.11, 0.75), (0.105, 0.44), (0.08, 0.32), (0.05, 0.39), (0.015, 0.28), (-0.022, 0.36), (-0.06, 0.3), (-0.1, 0.42)]

# Schürze (Runde 6, Kommentar: „Der Rock wirkt etwas horizontal und nicht weich nach unten fallend“): statt einer
# Krempe, die unter dem Gürtel waagrecht absteht, ein Stoff, der sich über die Hüfte legt und fällt. Querschnitt
# (z, rx, ry) der Außenseite: unter dem Gürtel eng am Becken, direkt darunter eine runde Schulter über den Beinansatz
# (die Beine stehen 9 cm weiter außen als der Gürtel), ab z = 0,61 hängt der Stoff fast senkrecht bis in die Zacken.
ROCK_PTS = [(0.86, 0.345, 0.213), (0.725, 0.352, 0.22), (0.695, 0.39, 0.248), (0.66, 0.44, 0.282), (0.61, 0.474, 0.308),
            (0.55, 0.488, 0.322), (0.45, 0.492, 0.326)]


def rock_r(a, z):
    """Außenseite der Schürze (Abstand von der Achse) in der Höhe z"""
    pts = ROCK_PTS
    if z >= pts[0][0]:
        return ell_r(a, pts[0][1], pts[0][2])
    for (z0, x0, y0), (z1, x1, y1) in zip(pts, pts[1:]):
        if z1 <= z <= z0:
            t = (z0 - z) / (z0 - z1)
            return ell_r(a, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t)
    return ell_r(a, pts[-1][1], pts[-1][2])


ROCK_Z = (0.845, 0.725, 0.695, 0.66, 0.61, 0.578)   # Stützhöhen des Querschnitts; darunter der Saum mit den Zacken
ROCK_HEM = 0.562                     # Saumlinie in den Kerben; die Zacken hängen tiefer
ROCK_T = 0.026                       # Stoffstärke (Runde 6: dicker, weicher Rand)
SKIRT_LIFT = 0.012                   # über den Beinen (seitlich) etwas kürzer, damit das dunkle Bein zu sehen ist
LAP_GAP = 0.015                       # Luft zwischen Schürze und Lappen (senkrecht zur Fläche)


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
    # ockerfarbene Zackenschürze links und rechts (reicht unter die Lappen): fällt von der Hüfte nach unten (ROCK_PTS),
    # weiche senkrechte Falten (Wellen, zum Saum hin stärker), wenige große, verschieden lange Zacken; unten geht
    # sie mit dem Bein mit. Über den Beinen (seitlich) sind die Zacken kurz, damit sie über den Beinbändern enden.
    EV, PH = 36, 9
    def tip_depth(a):
        side_ = smooth((abs(math.sin(RAD(a))) - 0.3) / 0.3)
        return (0.075 + 0.02 * math.sin(RAD(a * 2.3 + 50.0))) * (1.0 - side_) + (0.05 + 0.012 * math.sin(RAD(a * 3.1))) * side_
    for side, s_ in (("Left", 1), ("Right", -1)):
        lo, hi = (1, 179) if s_ > 0 else (-179, -1)
        def prof(a):
            lift = SKIRT_LIFT * smooth((abs(math.sin(RAD(a))) - 0.35) / 0.3)
            zs = list(ROCK_Z) + [ROCK_HEM - notch(a, EV, tip_depth(a), PH)]
            wav = smooth((abs(math.sin(RAD(a))) - 0.42) / 0.12)     # unter den Lappen (vorn/hinten) glatt: dort liegen sie an
            P = []
            for z in zs:
                k = min(1.0, max(0.0, (0.67 - z) / 0.1))
                wave = (0.011 * math.sin(RAD(a * 5.0 + 40.0)) + 0.006 * math.sin(RAD(a * 11.0 + 15.0))) * k * wav
                P.append((rock_r(a, z) + wave, z + lift * min(k, 1.0)))
            return P
        sgn = 1 if s_ > 0 else -1
        sk = cloth("Rock" + side, lo, hi, 180, prof, ROCK_T, keys=[sgn * 9 * k_ for k_ in range(1, 20)], simple=2)
        def rock_w(co, side=side, s_=s_):
            # vorn/hinten bleibt die Schürze unter dem Gürtel länger am Becken (sonst hebt der Oberschenkel sie in den
            # Gürtel), seitlich über dem Bein geht sie früher mit (sonst stößt das obere Beinband hinein)
            zs = 0.69 + 0.05 * smooth((s_ * co.x - 0.33) / 0.1)
            f = smooth((zs - co.z) / 0.14) * 0.9 * smooth((s_ * co.x - 0.135) / 0.12)
            g = f * 0.9 * smooth((0.6 - co.z) / 0.04)          # Zackenspitzen gehen etwas mit dem Unterschenkel
            return {"mixamorig:Hips": 1 - f, "mixamorig:%sUpLeg" % side: f - g, "mixamorig:%sLeg" % side: g}
        tag(give(sk, M["ocker"]), rock_w)
        st.append(sk)
    # roter Lappen vorn und hinten (Runde 5c): EIN Stück Stoff, der helle Saum ist ein Farbrand an seinen Kanten
    # (keine eigene Schale, von der Seite keine Doppellinie). Er liegt LAP_GAP vor der Schürze an, folgt ihr bis zu
    # ihrem Saum und hängt darunter gerade nach unten (nicht nach innen gekrümmt).
    half, thick = 22.0, 0.016
    for nm, a_c, k_hem in (("vorn", 0.0, 1.0), ("hinten", 180.0, 1.12)):
        sg = 1 if a_c == 0 else -1
        def prof(a, a_c=a_c, k_hem=k_hem, sg=sg):
            x = (a - a_c) / 20.5 * 0.11 * sg
            zb = lap_hem(x, 1.03 * k_hem)
            B = [(rock_r(a, ROCK_Z[0]), 0.85)] + [(rock_r(a, z), z) for z in ROCK_Z[1:]]
            P = offset_pts(B, -(LAP_GAP + thick))
            r_ = max(P[-1][0], B[-1][0] + LAP_GAP + thick)   # unter der Schürze waagrecht gemessen dieselbe Luft
            return P[:-1] + [(r_, ROCK_Z[-1] - 0.002), (r_, 0.5 * (ROCK_Z[-1] + zb)), (r_, zb)]
        keys = [a_c + (x / 0.11) * 20.5 * sg for x, _ in LAP_OUT[2:]]
        lp = cloth("Lappen_" + nm, a_c - half, a_c + half, 21.0, prof, thick, keys=keys)
        give(lp, M["rot"])
        lp.data.materials.append(M["rot_hell"])
        for pl in lp.data.polygons:                          # Farbrand: Seitenkanten und gezackte Unterkante
            c_ = pl.center
            a_f = math.degrees(math.atan2(c_.x, -(c_.y - CY)))
            da = ((a_f - a_c + 180.0) % 360.0) - 180.0
            zb = lap_hem(da / 20.5 * 0.11 * sg, 1.03 * k_hem)
            if abs(da) > half - 3.2 or c_.z < zb + 0.035:
                pl.material_index = 1
        tag(lp, lambda co: {"mixamorig:Hips": 1.0})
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


# Beine (Runde 6, Kommentar: „Die Beine sehen aus wie verschiedene Scheiben, die aufeinander liegen. Das muss auch etwas
# weicher werden.“): die drei Bänder sind EIN weiches Netz je Bein statt dreier harter Achteckscheiben mit Fase und
# Schattenfuge. Jedes Band hat eine ruhige, fast gerade Außenfläche mit rund gebrochenen Kanten; das nächste Band
# sitzt knapp 1 cm schmaler darauf und wird selbst nach oben schmaler (durchgehender Kegel wie im Detailblatt der
# Vorlage: unten ocker, am breitesten und höchsten, Mitte hell, oben ocker und niedrig). Zwischen zwei Bändern liegt nur ein kleiner Absatz mit Kehle, kein Spalt. Jedes Band ist leicht anders
# geneigt und etwas unrund (gewickelt, nicht gedreht). Glatt schattiert, 14 Ecken im Umfang.
# (z unten, z oben, Radius unten, Radius oben, Ton, Neigung: Höhenversatz je Meter quer (x) und tief (y))
LEG_BANDS = ((0.262, 0.35, 0.227, 0.213, "sand", (0.11, -0.08)), (0.35, 0.425, 0.206, 0.194, "beige", (0.03, -0.12)),
             (0.425, 0.478, 0.186, 0.177, "sand", (0.1, -0.02)))
LEG_CORE = (0.19, 0.556, 0.15)     # Steinbein: von, bis, Radius (oben rund und zur Hüfte geneigt, unter der Schürze)
LEG_RI = 0.135                     # Innenseite der Bänder (liegt verdeckt im Steinbein)
LEG_N = 14


def leg_bands(name, at_z, M, seed):
    """die drei Beinbänder als ein weiches Netz: Querschnitt je Band Schulter – Außenfläche – Schulter – runde
    Oberkante – Absatz mit Kehle zum nächsten Band; at_z(z) = Beinachse in der Höhe z. Farben je Fläche nach dem Band."""
    rnd = random.Random(seed)
    nb = len(LEG_BANDS)
    prof = []                                               # (z, r, Band; x,5 = Kehle zwischen zwei Bändern)
    for i, (z0, z1, r0, r1, m, tl) in enumerate(LEG_BANDS):
        if i == 0:
            prof += [(z0, r0 - 0.05, 0.0), (z0 + 0.004, r0 - 0.016, 0.0)]    # Unterseite rund eingezogen (keine Krempe)
        prof += [(z0 + 0.016 if i == 0 else z0 + 0.013, r0, i), (z1 - 0.013, r1, i), (z1 - 0.003, r1 - 0.006, i)]
        # Neigung: an jeder Stoßkante das Mittel der beiden Bänder (sonst kreuzen sich gegenläufig geneigte Bänder);
        # die Bänder werden dadurch keilförmig wie gewickelt
        prof.append((z1 + 0.004, LEG_BANDS[i + 1][2] - 0.011, i + 0.5) if i < nb - 1 else (z1, r1 - 0.03, float(i)))
    tilt_b = []                                             # je Querschnittspunkt: Band(-mittel) für die Neigung
    for j, (z, r, bb) in enumerate(prof):
        i = int(bb)
        if bb != i:
            tilt_b.append(bb)
        elif i < nb - 1 and z > (LEG_BANDS[i][0] + LEG_BANDS[i][1]) / 2:
            tilt_b.append(i + 0.5)
        elif i > 0 and z < (LEG_BANDS[i][0] + LEG_BANDS[i][1]) / 2:
            tilt_b.append(i - 0.5)
        else:
            tilt_b.append(float(i))
    ph = [(rnd.uniform(0, 6.28), rnd.uniform(0, 6.28), Vector((rnd.uniform(-0.006, 0.006), rnd.uniform(-0.006, 0.006), 0.0))) for _ in range(nb)]

    def band_val(b, fn):
        """Wert je Band; in der Kehle das Mittel der beiden Nachbarn"""
        if b != int(b):
            return (fn(int(b)) + fn(int(b) + 1)) * 0.5
        return fn(int(b))

    frames = []
    for k in range(LEG_N):
        ang = k * 2 * math.pi / LEG_N
        d = Vector((math.cos(ang), math.sin(ang), 0.0))
        fr = []
        for (z, r, b), tb in zip(prof, tilt_b):
            f = band_val(b, lambda i: 1 + 0.03 * math.sin(2 * ang + ph[i][0]) + 0.018 * math.sin(3 * ang + ph[i][1]))
            off = band_val(b, lambda i: ph[i][2])
            q = d * r * f + off
            tx = band_val(tb, lambda i: LEG_BANDS[i][5][0]); ty = band_val(tb, lambda i: LEG_BANDS[i][5][1])
            c = at_z(z)
            fr.append(Vector((c.x, c.y, z)) + q + Vector((0, 0, tx * q.x + ty * q.y)))
        zt, zb = prof[-1][0], prof[0][0]
        ct, cb = at_z(zt), at_z(zb)
        fr += [Vector((ct.x, ct.y, zt)) + d * LEG_RI, Vector((cb.x, cb.y, zb)) + d * LEG_RI]
        frames.append(fr)
    o = sweep(name, frames, closed=True, bevel=0.0)
    o.data.materials.clear()
    names = []
    for z0, z1, r0, r1, m, tl in LEG_BANDS:
        if m not in names:
            names.append(m); o.data.materials.append(M[m])
    def band_dist(c, i_):
        """wie weit liegt die Flächenmitte c außerhalb der Bandmitte (Neigung des Bandes herausgerechnet; 1 = Bandkante)"""
        z0, z1, tl = LEG_BANDS[i_][0], LEG_BANDS[i_][1], LEG_BANDS[i_][5]
        ax = at_z(c.z)
        z = c.z - tl[0] * (c.x - ax.x - ph[i_][2].x) - tl[1] * (c.y - ax.y - ph[i_][2].y)
        return abs(z - (z0 + z1) / 2) / ((z1 - z0) / 2)

    key = lambda v: (round(v.x, 4), round(v.y, 4), round(v.z, 4))
    row = {key(fr[j]): j for fr in frames for j in range(len(prof))}
    miss = 0
    for pl in o.data.polygons:                              # Farbe je Fläche nach ihrem Abschnitt im Querschnitt
        js = [row.get(key(o.data.vertices[v].co)) for v in pl.vertices]
        if None in js:                                      # Innenseite (verdeckt) oder unbekannt: nach der Höhe
            miss += 1
            i = min(range(nb), key=lambda i_: band_dist(pl.center, i_))
        else:
            b_lo = prof[min(js)][2]
            i = min(int(b_lo) + (1 if b_lo != int(b_lo) else 0), nb - 1)
        pl.material_index = names.index(LEG_BANDS[i][4])
    if os.environ.get("TEILE"):
        print("BEINBAND %s: %d von %d Flächen nach Höhe gefärbt" % (name, miss, len(o.data.polygons)))
    return o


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
        # Unterschenkel: Steinbein, darum die drei weichen Bänder als ein Netz (siehe LEG_BANDS); alles starr am
        # Unterschenkelknochen (kippt nie gegeneinander)
        knee, ank = bone_pt(arm, side + "Leg"), bone_pt(arm, side + "Foot")
        kx = Vector((s_ * KX, 0, 0))
        a, b = knee + kx, ank + kx + Vector((0, -0.01, 0.0))
        at_z = lambda z: a.lerp(b, (a.z - z) / (a.z - b.z))
        lg = [leg_bands("Schienbein_Baender" + side, at_z, M, 23 + 5 * s_)]
        rnd = random.Random(7 + s_)
        # Steinbein: dunkler Kern in den Bändern, unten tief im Fußblock (kein Spalt beim angehobenen Fuß); oben
        # schaut es als kurzer Oberschenkel aus den Bändern, läuft rund aus und neigt sich zur Hüfte (unter die Schürze)
        z0, z1, rc = LEG_CORE
        core = []
        for z, f in ((z0, 1.0), (0.5, 1.0), (0.535, 0.88), (z1, 0.56)):
            cz = at_z(z) + Vector((-s_ * 0.6 * max(0.0, z - 0.48), 0.0, 0.0))
            for k in range(7):
                ang = k * 2 * math.pi / 7 + z * 3.0
                core.append(Vector((cz.x, cz.y, z)) + Vector((math.cos(ang), math.sin(ang), 0.0)) * rc * f * (1 + rnd.uniform(-0.06, 0.03)))
        lg.append(give(hull("Steinbein" + side, core, 0.014, segs=1), M["stein"]))
        st += rigid(lg, "mixamorig:%sLeg" % side)
    return st, pl


# ---------------------------------------------------------------- Lagenprüfung (docs/MONSTER_EINBAU.md, „Lagen immer prüfen“)

# Teile, die übereinander liegen (Stoff, Gürtel, Bänder, Platten): sie dürfen kein anderes Teil schneiden
LAYER = ("Schal", "Kragenzipfel", "Band", "Tuch", "Guertel", "Schnalle", "Schlaufe", "Rock", "Lappen", "Schienbein_",
         "Glut", "Stirn")
# bewusste Ansatzstellen: ein Teil wächst aus seinem Träger (Paare von Namensanfängen)
ANSATZ = (("Stirn", "Stirn"),      # Stirnplatte: Rahmen, Raute, Band, Leisten und Hörner sind ein Stück (starr am Kopf)
          ("Schnallenstein", "Schnalle"),
          ("Glut", "Band_Handgelenk"), ("Glut", "Faust"), ("Band_Handgelenk", "Faust"),     # Handgelenk
          ("Band_Ellenbogen", "Oberarm"), ("Band_Ellenbogen", "Schulter"), ("Band_beige", "Oberarm"),   # Ellenbogen
          ("Steinbein", "Schienbein_"), ("Fuss", "Schienbein_"),   # Bein: Bänder ums Steinbein, das untere minimal im Fuß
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
    if os.environ.get("SC_BONES"):                         # Diagnose: Lage der Knochen in Ruhe
        for b in arm.data.bones:
            if not any(k in b.name for k in ("Hand", "Toe")) or b.name.endswith("Hand"):
                h, t = arm.matrix_world @ b.head_local, arm.matrix_world @ b.tail_local
                print("BONE %-28s %6.3f %6.3f %6.3f -> %6.3f %6.3f %6.3f" % (b.name, *h, *t))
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
    if os.environ.get("SC_GAP"):                           # Luft: Schalsaum und Tuch zur Unterlage je 30 Grad
        from mathutils.bvhtree import BVHTree
        def tree(objs):
            vs, fs = [], []
            for o in objs:
                off = len(vs); vs += [o.matrix_world @ v.co for v in o.data.vertices]
                fs += [tuple(off + i for i in p_.vertices) for p_ in o.data.polygons]
            return BVHTree.FromPolygons(vs, fs)
        torso_ = [o for o in st + pl if o.name.startswith(("Rumpf", "Schulter", "Oberarm"))]
        for nm, base_ in (("Schal", torso_ + [o for o in st + pl if o.name == "Tuch"]), ("Tuch", torso_)):
            o = next(o for o in st + pl if o.name == nm)
            bt = tree(base_)
            sec = {}
            for v in o.data.vertices:
                c = o.matrix_world @ v.co
                a = math.degrees(math.atan2(c.x, -(c.y - CY)))
                sec.setdefault(int(((a + 180) % 360) // 30), []).append((c.z, bt.find_nearest(c)[3]))
            row = []
            for k in sorted(sec):
                zs = sec[k]; zmin = min(z for z, _ in zs)
                # Schal: Saum = die untersten 4 cm des Ausschnitts; Tuch: alle Punkte (kleinster Abstand = Innenseite)
                ds = sorted(d for z, d in zs if nm == "Tuch" or z < zmin + 0.04)
                row.append("%+d:%.1f/%.1f" % (-180 + 30 * k + 15, 100 * ds[0], 100 * ds[len(ds) // 2]))
            print("LUFT %-6s " % nm + " ".join(row))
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
