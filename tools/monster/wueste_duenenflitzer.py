# Wüstenwelt 34 „Sonnengruft“, leichter Gegner „Dünenflitzer“ (Gefolge des Sandkolosses). Mockup zur Freigabe.
# Vorlage: Vorlage_Raw/Wueste_Zweite_Welt_Monster_v1/02_duenenflitzer_ansichten_details.png (oben vorn, Dreiviertel,
# Seite, hinten), 01_uebersicht.png, 05_spielansicht_vorne_oben.png, BLENDER_HINWEISE_CLAUDE.txt
# (Abschnitte PRIORITÄTEN, DÜNENFLITZER – BAUTEILE, MATERIALSTARTWERTE, SPIELKAMERA UND ABNAHME).
#
# Aufruf: blender -b -P wueste_duenenflitzer.py -- wueste_duenenflitzer <ziel.glb>
#         STUFE=form …    nur die großen Volumen in Grau (Silhouette gegen die Vorlage prüfen)
#         PRUEFEN=1 …     zusätzlich die Lagen in Walk und Attack prüfen (Schnitte je Bild, dauert etwas)
#
# Aufbau (von innen nach außen, jede Lage liegt mit kleinem Abstand über der darunter; Lagenregel):
#   Grundkörper (dunkelbraun, Metaballs, Bone Heat): runder Rumpf, kurze dicke Beine, kurze Arme; Kopf eigenes Teil.
#   Kopf: großes dunkelbraunes Ellipsoid, vorn leicht abgeflacht, zwei weiche Brauenwülste und ein kleiner
#     Nasenhöcker (Teil der Kopfform); zwei flache gelbe Leuchtaugen mit schräger Oberkante (innen tief, außen hoch)
#     und runder Unterkante liegen als dünne gewölbte Linsen knapp über dem Gesicht.
#   Bauchwicklungen: vier breite beige Binden um den Rumpf, von unten nach oben, jede liegt mit ihrem unteren Rand
#     über dem oberen Rand der vorigen (Dachziegel), leicht wechselnd schräg; die unterste hängt vorn und hinten
#     zwischen den Beinen tiefer (wie in der Vorder- und Rückansicht).
#   Oberarme: zwei breite beige Wicklungen je Arm (starr am Oberarm).
#   Weste: rostrot, offen (zwei Vorderteile, geschlossenes Rückenteil), runde Armlöcher, liegt über Rumpf und
#     Bauchwicklungen; ockerfarbener Rand als schmaler, flacher Streifen auf allen Kanten.
#   Halstuch: ockerfarbener dicker Wulst eng um Hals und Unterkopf, vorn eine breite Falte, die auf der Weste liegt;
#     keine freien Enden.
#   Kapuze: geschlossene rostrote Kappe (hinten zu, kein Zipfel), oben eine breite weiche Falte, die zur rechten
#     Körperseite und nach hinten überhängt; die Öffnung folgt dem Gesicht. Der dicke ockerfarbene umgeschlagene Saum
#     ist ein geschlossener Ring in einer Ebene, die vorn hoch (Stirn) und hinten tief (Nacken) liegt, wie in der
#     Seitenansicht; der Kappenstoff endet unter dem Saum.
#   Füße: braune Ferse, vorn eine honigfarbene Sandsteinkappe (eine Form mit zwei flachen Längsrillen, keine Zehen).
#     KEINE Knöchelbandagen (die Fuß-Nahaufnahme der Vorlage hat welche, die Ganzkörperbilder nicht).
#   Hände: kleine kräftige Fäuste (vier Finger und Daumen), ohne Handgelenkbänder.
#
# Skelett und Bewegungen: Krabbler (game/models/enemies_v2/krabbler.glb, Clips Walk, Attack, Run). Im Ruheskelett nur
# verschoben bzw. als Ganzes gedreht (wie bei der Mumie), keine neuen Gelenke: Beinketten um BEIN_DX nach außen
# (die Füße stehen breit wie in der Vorlage), Armketten um ARM_DX nach außen und ARM_DZ nach unten versetzt (der Rumpf
# ist breit, die Arme hängen seitlich daneben wie in der Vorlage) und in der Ruhehaltung um ARM_SENKEN hängend gedreht
# (Bauhaltung wie die Vorlage; die Weste bekommt so passende Armlöcher). Damit die Bewegungen gleich bleiben, werden
# die Schlüsselbilder der Oberarme so umgerechnet, dass jeder Oberarm in jedem Bild so liegt wie vorher, nur ARM_AUS
# weiter außen (hang_arms).
# Kopf und Hals gehen in allen Clips mit dem Brustkorb (der große Kopf sitzt fest im Halstuch). Im Angriff beugt sich
# der Rumpf nur 30 % so tief, Hocke und Absenken der Hüfte sind auf 45 % gedämpft (RUMPF_DAEMPFEN, HUEFTE_SENKEN). Wo
# Hand oder Unterarm im Angriff in Kopf, Kapuze, Halstuch, Weste oder vor das Gesicht fahren würden, werden die Oberarme
# in diesen Bildern nach außen gedreht, bis sie frei sind (keep_arms_clear, höchstens 72 Grad).
# Gewichte: Grundkörper Bone Heat, im Rumpf durch Höhen-Gewichte ersetzt; Bauchbinden, Weste und Halstuch übernehmen die
# Gewichte der Haut darunter (skin_w), der Westenrand die der Weste, die Armbinden die der Armhaut; Kopf, Augen, Kapuze,
# Saum, Hände und Füße starr an ihrem Knochen.
# Spielfassung (SPIEL=1, zusammen < 5000 Dreiecke): Körper und Kopf werden zuerst verkleinert und alle Lagen darauf
# gebaut; Bänder mit groben Querschnitten (SPIEL_RING), Weste als eine einfache Fläche mit Stärke, deren Kante der
# ockerfarbene Rand ist (vest_game); übrige Teile auf ihr Budget (SPIEL_BUDGET).
# tools/modelle_verkleinern.py allein schafft das hier nicht (es schont alle dicht aufliegenden Lagen: 18 340 Dreiecke).
#   SPIEL=1 blender -b -P wueste_duenenflitzer.py -- wueste_duenenflitzer spiel_quelle.glb
#   blender -b -P tools/modelle_verkleinern.py -- spiel_quelle.glb wueste_duenenflitzer_spiel.glb 5000
#
# Farben je Ecke (tone()/bake_tones() aus kantig.py, Töne so, wie sie im Kampf aussehen sollen; die Familie der
# Wüstenbosse: Körper, Rostrot, Ocker, Binden, Sandstein); Augen mit eigenem Leuchtmaterial „Flitzer_Augen“.
# Lagenprüfung: layer_report() zählt je Teilepaar die sich schneidenden Flächen (BVHTree.overlap) vor dem
# Zusammenfügen; gewollte Verbindungen (Gelenke Kopf/Hand/Fuß am Körper, Ferse in der Kappe) stehen in ANBAU. Vorher
# schieben settle_layers() und resolve_overlaps() letzte Reste (wenige Millimeter) aus den Lagen darunter heraus.
import os, sys
sys.dont_write_bytecode = True                  # keine .pyc-Dateien im Repo hinterlassen
sys.path.insert(0, "/home/user/Handy-App-Tower-Defense_-No-Name/tools/monster")
from kantig import *
from kantig import _outward
from zauberthron import comic_hand, HAND_ROLL
from schlangenkoenigin import mb_ball
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils import Quaternion

STUFE = os.environ.get("STUFE", "voll")
SPIEL = os.environ.get("SPIEL") == "1"     # Spielfassung: jedes Teil vor der Lagenprüfung auf sein Budget verkleinern
# Budget je Teil (Dreiecke) für die Spielfassung, zusammen knapp 5000 (Grenze im Spiel)
SPIEL_BUDGET = [("Flitzer_Koerper", 600), ("Kopf", 430), ("Kapuze", 330), ("Saum", 9999), ("Halstuch", 9999),
                ("Weste", 9999), ("Bauchbinde", 9999), ("Armbinde", 9999), ("Hand", 140),
                ("Kappe", 170), ("Ferse", 60), ("Augenrand", 9999), ("Auge", 9999)]
# Spielfassung: Winkelschritte der Bänder (je Band gebaut statt verkleinert; 9999 oben: nicht verkleinern)
SPIEL_RING = {"Bauchbinde": 13, "ArmbindeLeft": 8, "ArmbindeRight": 8, "Halstuch": 20, "Saum": 26}
SPIEL_WESTE = 220          # Dreiecke der Westenfläche vor der Stärke (eben zusammengefasst, Rand als Farbe)
H = 1.70                  # Höhe der Figur (Kapuzenspitze), wie das Grundmodell des Krabblers
BEIN_DX = 0.12            # Beinketten nach außen (m)
ARM_DX, ARM_DZ = 0.32, -0.1    # Armketten nach außen und unten (m)
ARM_SENKEN = 16.0         # Ruhehaltung: Oberarme hängend gedreht (Grad)
ARM_AUS = 12.0            # in allen Bewegungen die Oberarme weiter außen (Grad)
GAP = 0.007 if SPIEL else 0.004   # Abstand jeder Lage zur Lage darunter (Spielfassung: gröbere Netze, mehr Luft)

HEAD_C = Vector((0.0, -0.03, 1.08))      # Kopfmitte
HEAD_R = Vector((0.45, 0.385, 0.365))     # Halbachsen des Kopfes
FACE_X = 0.0
EYE_K = 0.94              # Augen etwas größer als abgegriffen (sie liegen auf der gewölbten Front)
EYE_Z = 1.03                            # Mitte der Augen (Vorlage, Vorderansicht)
# Umriss eines Auges in der Ansicht von vorn (u nach außen, w nach oben, Meter; aus der Vorlage abgegriffen):
# innen tief und spitz, oben schräg nach außen ansteigend, außen hoch, unten weit gerundet
EYE_OUT = [(0.036, -0.045), (0.05, -0.02), (0.11, 0.012), (0.18, 0.047), (0.25, 0.08), (0.296, 0.098), (0.312, 0.07),
           (0.31, 0.02), (0.295, -0.04), (0.26, -0.085), (0.2, -0.113), (0.14, -0.115), (0.09, -0.1), (0.055, -0.075)]

# Kapuze: Ring des Saums (Mitte, Neigung: vorn hoch, hinten tief) und Kuppel
RING_C = Vector((0.0, 0.05, 1.10))
RING_TILT = 23.0
RING_R = 0.585            # Mitte des Saums (Abstand von der Ringachse)
DOME_C = Vector((0.0, 0.08, 1.12))
DOME_R = Vector((0.55, 0.56, 0.58))
DOME_LEAN = 0.09           # Kuppel oben nach hinten versetzt (m)
DOME_E = 0.82             # < 1: Kuppel kastenförmiger (Seiten steiler, oben flacher) wie die Mütze der Vorlage


def BP(arm, name, t=0.0):
    b = arm.data.bones["mixamorig:" + name]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Farben (wie sie im Kampf aussehen sollen)

def flitzer_tones():
    """Töne so, wie sie im Kampf aussehen sollen. Runde 2: an der Vorderansicht des Vorlagenblatts im selben Licht
    abgeglichen (Verhältnis Vorlage/Nachbau je Teil): dunkles Rostrot, kräftiges Orange, sehr dunkle Haut, Ocker-Füße"""
    return {
        "koerper": tone("Koerper", (0.36, 0.19, 0.15), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.17, 0.08, 0.06)),
        "kopf": tone("Kopf", (0.19, 0.08, 0.06), kind="haut", var=0.02, edge=0.1, ao=0.4, shade=(0.08, 0.03, 0.025)),
        "kapuze": tone("Kapuze", (0.55, 0.21, 0.16), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.28, 0.08, 0.06)),
        "kapuze_innen": tone("Kapuze_innen", (0.28, 0.09, 0.06), kind="stein", var=0.02, edge=0.0, ao=0.2, shade=(0.15, 0.05, 0.03)),
        "saum": tone("Saum", (0.76, 0.36, 0.15), kind="stein", var=0.03, edge=0.1, ao=0.45, shade=(0.42, 0.16, 0.06)),
        "tuch": tone("Tuch", (0.78, 0.4, 0.17), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.44, 0.18, 0.07)),
        "weste": tone("Weste", (0.54, 0.19, 0.13), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.27, 0.07, 0.05)),
        "rand": tone("Rand", (0.78, 0.37, 0.14), kind="stein", var=0.02, edge=0.1, ao=0.35, shade=(0.44, 0.17, 0.06)),
        "binde": tone("Binde", (0.7, 0.55, 0.38), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.42, 0.28, 0.17)),
        "binde_hell": tone("Binde_hell", (0.74, 0.59, 0.42), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.45, 0.3, 0.19)),
        "sandstein": tone("Sandstein", (0.8, 0.42, 0.17), kind="stein", var=0.03, edge=0.12, ao=0.4, shade=(0.48, 0.2, 0.07)),
        "schuh": tone("Schuh", (0.68, 0.33, 0.13), kind="stein", var=0.03, edge=0.1, ao=0.45, shade=(0.38, 0.15, 0.05)),
    }


def rim_material():
    return look("Flitzer_Augenrand", (1.0, 0.45, 0.08), emit=(1.0, 0.38, 0.05), strength=1.3)


def eye_material():
    return look("Flitzer_Augen", (1.0, 0.86, 0.2), rough=0.4, emit=(1.0, 0.78, 0.12), strength=2.0)


# ---------------------------------------------------------------- Skelett

def move_chain(arm, root_name, delta, connect_off=True):
    """Knochen ab root_name (mit allen Kindern) im Ruheskelett verschieben (Richtungen bleiben, Bewegungen passen)"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    root = eb[root_name]
    if connect_off:
        root.use_connect = False
    for b in [root] + list(root.children_recursive):
        b.head += Vector(delta); b.tail += Vector(delta)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def rotate_chain(arm, root_name, pivot, axis, deg):
    """Knochen ab root_name im Ruheskelett um pivot drehen (lokale Drehungen der Bewegungen bleiben gleich)"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    root = eb[root_name]
    M = Matrix.Translation(pivot) @ Matrix.Rotation(RAD(deg), 4, Vector(axis).normalized()) @ Matrix.Translation(-Vector(pivot))
    for b in [root] + list(root.children_recursive):
        b.transform(M, scale=False, roll=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def shape_skeleton(arm):
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        move_chain(arm, "mixamorig:%sUpLeg" % side, (s * BEIN_DX, 0, 0))
        move_chain(arm, "mixamorig:%sArm" % side, (s * ARM_DX, 0, ARM_DZ))
    hang_arms(arm, ARM_SENKEN, ARM_AUS)


def arm_actions():
    return [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]


def write_quat_keys(act, bone, keys):
    path = 'pose.bones["%s"].rotation_quaternion' % bone
    for fc in [fc for fc in act.fcurves if fc.data_path == path]:
        act.fcurves.remove(fc)
    for i in range(4):
        fc = act.fcurves.new(path, index=i, action_group=bone)
        fc.keyframe_points.add(len(keys))
        for kp, (f, q) in zip(fc.keyframe_points, keys):
            kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
        fc.update()


def hang_arms(arm, down, out_deg):
    """Oberarme in der Ruhehaltung um down Grad senken, die Bewegungen so umrechnen, dass jeder Oberarm in jedem Bild
    so liegt wie vorher, nur um out_deg weiter außen (Drehung um vorn des Brustkorbs im Schultergelenk)"""
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    PB = arm.pose.bones
    acts = arm_actions()
    arm.data.pose_position = 'POSE'
    rec = {}
    for act in acts:
        ad.action = act
        for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
            sc.frame_set(f)
            for side in ("Left", "Right"):
                rec[(act.name, f, side)] = PB["mixamorig:%sArm" % side].matrix.copy()
    arm.data.pose_position = 'REST'
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        rotate_chain(arm, "mixamorig:%sArm" % side, BP(arm, side + "Arm"), (0, 1, 0), s * down)
    arm.data.pose_position = 'POSE'
    sp_inv = arm.data.bones["mixamorig:Spine2"].matrix_local.to_3x3().inverted()
    for act in acts:
        ad.action = act
        keys = {"Left": [], "Right": []}
        for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
            sc.frame_set(f)
            fwd = (PB["mixamorig:Spine2"].matrix.to_3x3() @ sp_inv @ Vector((0, -1, 0))).normalized()
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sArm" % side]
                M = rec[(act.name, f, side)]
                h = M.translation.copy()
                pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(RAD(s * out_deg), 4, fwd) @ Matrix.Translation(-h) @ M
                bpy.context.view_layer.update()
                q = pb.rotation_quaternion.copy()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
        for side in keys:
            write_quat_keys(act, "mixamorig:%sArm" % side, keys[side])
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


# ---------------------------------------------------------------- Hilfen

def decimate_to(o, tris):
    o.data.calc_loop_triangles()
    n = len(o.data.loop_triangles)
    if n > tris:
        md = o.modifiers.new("Weniger", 'DECIMATE'); md.ratio = tris / n; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o


def smooth_mod(o, it, fac=0.5):
    md = o.modifiers.new("Glatt", 'SMOOTH'); md.factor = fac; md.iterations = it; apply_mod(o, md)


def frame_axis(n, ref=(0, -1, 0)):
    """Rahmen um die Achse n: e1 zeigt (so gut es geht) nach ref, e2 = n × e1 (Winkel 90° = +x bei n nach oben)"""
    n = Vector(n).normalized(); r = Vector(ref)
    e1 = r - n * r.dot(n)
    if e1.length < 1e-4:
        e1 = Vector((0, 0, 1)) - n * n.z
    e1.normalize()
    return n, e1, n.cross(e1).normalized()


class Stack:
    """Teile, die schon liegen; neue Lagen werden darüber gelegt (Strahl von außen trifft die oberste Lage)"""
    def __init__(self, objs=()):
        self.objs = list(objs); self._t = None

    def add(self, *objs):
        self.objs += list(objs); self._t = None

    def tree(self):
        if self._t is None:
            vs, fs = [], []
            for o in self.objs:
                mw = o.matrix_world; b = len(vs)
                vs += [mw @ v.co for v in o.data.vertices]
                fs += [[b + i for i in p.vertices] for p in o.data.polygons]
            self._t = BVHTree.FromPolygons(vs, fs) if fs else None
        return self._t

    def top(self, P, d, reach):
        """Abstand der obersten Lage vom Punkt P in Richtung d (Strahl von P + d·reach nach innen); None: nichts"""
        t = self.tree()
        if t is None:
            return None
        hit = t.ray_cast(P + d * reach, -d, reach)
        return reach - hit[3] if hit[0] is not None else None

    def push_out(self, q, gap):
        """Punkt q aus allen Teilen heraus auf mindestens gap über die nächste Oberfläche schieben"""
        t = self.tree()
        if t is None:
            return q
        loc, nrm, i, dist = t.find_nearest(q)
        if loc is None:
            return q
        if (q - loc).dot(nrm) < 0 or dist < gap:
            return loc + nrm * gap
        return q


PROF_BAND = [(-1.0, 0.0), (-1.0, 0.45), (-0.93, 0.85), (-0.78, 1.0), (0.0, 1.0), (0.78, 1.0), (0.93, 0.85), (1.0, 0.45),
             (1.0, 0.0), (0.5, 0.0), (0.0, 0.0), (-0.5, 0.0)]          # Binde: flach, Kanten gerundet, innen flach
PROF_ROLL = [(-1.0, 0.0), (-1.0, 0.35), (-0.86, 0.78), (-0.55, 0.98), (0.0, 1.0), (0.55, 0.98), (0.86, 0.78), (1.0, 0.35),
             (1.0, 0.0), (0.5, 0.0), (0.0, 0.0), (-0.5, 0.0)]          # Wulst (Saum, Tuch): runder


PROF_FOLD = [(-1.0, 0.0)] + [(-1.0 + 2.0 * i / 14, max(0.3, (1 - abs(-1.0 + 2.0 * i / 14) ** 4) ** 0.5)) for i in range(15)] + \
            [(1.0, 0.0), (0.5, 0.0), (0.0, 0.0), (-0.5, 0.0)]                 # Wulst mit feiner Oberseite (Falten)
# Spielfassung: gröbere Querschnitte (weniger Dreiecke, ohne nachträgliches Verkleinern sauber)
PROF_BAND_S = [(-1.0, 0.0), (-1.0, 0.55), (-0.72, 1.0), (0.72, 1.0), (1.0, 0.55), (1.0, 0.0), (0.0, 0.0)]
PROF_ROLL_S = [(-1.0, 0.0), (-0.9, 0.6), (-0.45, 1.0), (0.45, 1.0), (0.9, 0.6), (1.0, 0.0), (0.0, 0.0)]


def ring_band(name, C, n, stack, phis, hw, thick, prof=PROF_BAND, closed=True, reach=0.9, gap=GAP,
              off=None, rmin=None, rmax=None, bump=None, spread=0.34, ref=(0, -1, 0), soft=0, settle=True):
    """Band um die Achse n durch C (Binden, Saum, Halstuch): je Winkel φ ein Querschnitt prof (s quer über das Band
    −1…1, h nach außen 0…1). Innen liegt das Band je (φ, s) mit Abstand gap über der obersten Lage des Stapels
    (Strahlen von außen auf die Achse zu; Maximum über ±spread in s, damit die Innenseite keine Stufen hat, aber über
    eine Kante darunter sicher hinweggeht; soft > 0 glättet zusätzlich über die Nachbarwinkel, ohne tiefer zu gehen).
    hw(φ) halbe Breite entlang n, off(φ) Versatz entlang n, thick(φ, s) Stärke, rmin(φ) kleinster Radius (wo nichts
    darunter liegt), rmax: weiter außen liegende Treffer zählen nicht, bump(φ, s) zusätzliche Wölbung. settle: zum
    Schluss jeden Punkt sicher über den Stapel schieben (Reste zwischen den Strahlen)."""
    if SPIEL:                                                          # Spielfassung: grob, aber sauber gebaut
        prof = PROF_BAND_S if prof is PROF_BAND else PROF_ROLL_S
        phis = phis[::max(1, round(len(phis) / SPIEL_RING.get(name.rstrip("0123456789"), 24)))]
    n, e1, e2 = frame_axis(n, ref)
    ss = sorted({p[0] for p in prof} | {k / 6 - 1 for k in range(13)})
    pidx = [min(range(len(ss)), key=lambda i: abs(ss[i] - s)) for s, _ in prof]
    RIN = np.zeros((len(phis), len(ss)), np.float32)
    geo = []
    for a_, phi in enumerate(phis):
        u = e1 * math.cos(phi) + e2 * math.sin(phi)
        w = hw(phi) if callable(hw) else hw
        o_ = off(phi) if off else 0.0
        base = []
        for s in ss:
            r = stack.top(C + n * (o_ + s * w), u, reach)
            if r is not None and rmax is not None and r > rmax:
                r = None
            base.append(r)
        lo = rmin(phi) if rmin else 0.0
        for i, s in enumerate(ss):
            vals = [base[j] for j, t in enumerate(ss) if abs(t - s) <= spread + 1e-6 and base[j] is not None]
            RIN[a_, i] = max(max(vals) if vals else lo, lo) + gap
        geo.append((u, w, o_))
    if soft:
        R0 = RIN.copy(); Rm = RIN.copy()
        for d in range(-soft, soft + 1):
            Rm = np.maximum(Rm, np.roll(RIN, d, 0) if closed else RIN)
        for _ in range(2 * soft):
            Rm = (np.roll(Rm, 1, 0) + np.roll(Rm, -1, 0) + 2 * Rm) / 4
        RIN = np.maximum(Rm, R0)
    rows = []
    for a_, phi in enumerate(phis):
        u, w, o_ = geo[a_]
        ring = []
        for (s, h), i in zip(prof, pidx):
            th = thick(phi, s) if callable(thick) else thick
            b = bump(phi, s) if bump else 0.0
            ring.append(C + n * (o_ + s * w) + u * (float(RIN[a_, i]) + h * (th + b)))
        rows.append(ring)
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in ring] for ring in rows]
    m = len(prof)
    pairs = list(zip(V, V[1:])) + ([(V[-1], V[0])] if closed else [])
    for a, b in pairs:
        for k in range(m):
            bm.faces.new([a[k], a[(k + 1) % m], b[(k + 1) % m], b[k]])
    if not closed:
        for ring in (V[0], V[-1]):
            bm.faces.new(ring)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm, smooth=True)
    if settle:
        conform(o, stack, gap * 0.75, passes=1, smooth=0)
    return o


def conform(o, stack, gap, passes=3, smooth=2):
    """Netz (Blatt) so legen, dass jeder Punkt mindestens gap über allem im Stapel liegt; dazwischen glätten"""
    for p_ in range(passes):
        me = o.data
        for v in me.vertices:
            v.co = stack.push_out(v.co.copy(), gap)
        me.update()
        if p_ < passes - 1 and smooth:
            smooth_mod(o, smooth, 0.4)


def strip(name, pts, nrms, width, height, closed=False, sides=8, lift=0.0):
    """flacher Streifen mit ovalem Querschnitt entlang pts, flach auf der Fläche mit den Normalen nrms
    (Rand der Weste): Breite quer auf der Fläche, Höhe von der Fläche weg; liegt mit lift über der Fläche"""
    bm = bmesh.new()
    rings = []
    P = [Vector(p) for p in pts]; N = [Vector(q).normalized() for q in nrms]
    m = len(P)
    for i in range(m):
        t = (P[(i + 1) % m] - P[i - 1]) if closed else (P[min(i + 1, m - 1)] - P[max(i - 1, 0)])
        t.normalize()
        a = N[i].cross(t).normalized()
        nn = t.cross(a).normalized()
        if nn.dot(N[i]) < 0:
            nn = -nn
        c = P[i] + nn * (lift + height / 2)
        rings.append([bm.verts.new(c + a * (width / 2) * math.cos(2 * math.pi * k / sides) +
                                   nn * (height / 2) * math.sin(2 * math.pi * k / sides)) for k in range(sides)])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for k in range(sides):
            bm.faces.new([a[k], a[(k + 1) % sides], b[(k + 1) % sides], b[k]])
    if not closed:
        for r in (rings[0], rings[-1]):
            ce = bm.verts.new(sum((v.co for v in r), Vector()) / sides)
            for k in range(sides):
                bm.faces.new([r[k], r[(k + 1) % sides], ce])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return finish(name, bm, smooth=True)


# ---------------------------------------------------------------- große Volumen

def body_shape(arm):
    """dunkelbrauner Grundkörper: runder Rumpf, Hals, kurze Arme, kurze dicke Beine (Kopf, Hände, Füße eigene Teile)"""
    R = mb_family("Rumpf")
    mb_ell(R, (0, 0.02, 0.48), (0.355, 0.28, 0.22))             # runder Bauch
    mb_ell(R, (0, 0.03, 0.62), (0.345, 0.26, 0.15))             # Brust
    mb_ell(R, (0, 0.04, 0.71), (0.36, 0.22, 0.09))              # Schultern
    mb_ell(R, (0, 0.03, 0.35), (0.28, 0.24, 0.12))              # Becken
    mb_ell(R, (0, 0.03, 0.29), (0.13, 0.16, 0.07))              # Schritt (unter der untersten Binde)
    mb_caps(R, (0, 0.03, 0.72), (0, 0.0, 0.92), 0.15)           # kurzer Hals (steckt im Halstuch)
    parts = [R]
    for side, s in (("Left", 1), ("Right", -1)):
        A_ = mb_family("Arm" + side)
        sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        mb_ball(A_, tuple(sh + Vector((-0.02 * s, 0.0, 0.0))), 0.088)                     # Schulterkugel
        mb_caps(A_, sh, el, 0.082)
        mb_caps(A_, el, wr - (wr - el).normalized() * 0.01, 0.078)
        parts.append(A_)
        L_ = mb_family("Bein" + side)
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        mb_caps(L_, hp + Vector((0, 0, 0.02)), kn, 0.125)
        mb_caps(L_, kn, an + Vector((0, 0.02, -0.02)), 0.118)
        parts.append(L_)
    meshes = [mb_to_mesh(o) for o in parts]
    body = join_parts(meshes, "Flitzer_Koerper")
    remesh(body, 0.012)
    smooth_mod(body, 4)
    decimate_to(body, 2600)
    return body


def head_shape():
    """großer dunkelbrauner Kopf, vorn leicht abgeflacht, mit weichen Brauenwülsten und kleinem Nasenhöcker"""
    R = mb_family("Kopf")
    mb_ell(R, tuple(HEAD_C), tuple(HEAD_R), rot=Euler((RAD(14), 0, 0)).to_quaternion())   # Kinn vorn tiefer als hinten
    mb_ell(R, (0, HEAD_C.y - 0.24, HEAD_C.z - 0.02), (0.36, 0.16, 0.3))       # Gesicht: breite, flache Front
    for s in (1, -1):                                                         # Brauen: schräg über den Augen
        a = Vector((s * 0.06, -0.38, EYE_Z - 0.0)); b = Vector((s * 0.27, -0.33, EYE_Z + 0.1))
        q = Vector((1, 0, 0)).rotation_difference((b - a).normalized())
        mb_ell(R, tuple(a.lerp(b, 0.5) + Vector((0, 0.0, 0.035))), (0.14, 0.03, 0.03), rot=q)
    mb_ell(R, (0, -0.41, EYE_Z - 0.035), (0.035, 0.025, 0.04))               # kleiner Nasenhöcker
    o = mb_to_mesh(R)
    remesh(o, 0.01)
    smooth_mod(o, 3)
    decimate_to(o, 2200)
    o.name = "Kopf"
    sink_eyes(o)
    return o


def eye_outline():
    O = catmull([Vector((u * EYE_K, w * EYE_K, 0)) for u, w in EYE_OUT], n=1 if SPIEL else 3, closed=True)
    cu = sum(p.x for p in O) / len(O); cw = sum(p.y for p in O) / len(O)
    return O, cu, cw


def eye_field(u, w):
    """< 0 innerhalb des Augenumrisses, sonst Abstand zum Umriss (m), in Gesichtskoordinaten (|x|, z − EYE_Z)"""
    O, _, _ = eye_outline()
    inside = False; d = 9.0; m = len(O)
    for i in range(m):
        a, b = O[i], O[(i + 1) % m]
        if (a.y > w) != (b.y > w) and u < a.x + (w - a.y) * (b.x - a.x) / (b.y - a.y):
            inside = not inside
        ab = b - a; t = max(0.0, min(1.0, ((u - a.x) * ab.x + (w - a.y) * ab.y) / max(ab.length_squared, 1e-12)))
        d = min(d, math.hypot(u - a.x - ab.x * t, w - a.y - ab.y * t))
    return -d if inside else d


def sink_eyes(head, depth=0.014):
    """Augenhöhlen: das Gesicht um die Augen leicht einsenken (die Linsen liegen tiefer im Kopf als die Brauen)"""
    for v in head.data.vertices:
        if v.co.y > -0.15:
            continue
        f = eye_field(abs(v.co.x), v.co.z - EYE_Z)
        k = 1.0 if f < 0 else math.exp(-(f / 0.022) ** 2)
        v.co.y += depth * k
    head.data.update()
    smooth_mod(head, 1, 0.3)


def eye_parts(head):
    """zwei flache, leicht gewölbte gelbe Linsen in den Augenhöhlen (Rand dünn, Mitte etwa 7 mm stark), darunter je ein
    schmaler orange leuchtender Rand, der außen um die Linse herum sichtbar ist (Glühen)"""
    bvh = BVHTree.FromObject(head, bpy.context.evaluated_depsgraph_get())
    mat, rmat = eye_material(), rim_material()
    O, cu, cw = eye_outline()
    out = []
    for s in (1, -1):
        def on(u, w, lift):
            o_ = Vector((s * u, -2.0, EYE_Z + w))
            hit, nrm, _, _ = bvh.ray_cast(o_, Vector((0, 1, 0)), 4.0)
            return hit + nrm * lift
        bm = bmesh.new()
        rings = []
        lens = ((1.0, GAP * 1.6), (0.8, GAP + 0.008), (0.45, GAP + 0.01)) if SPIEL else \
            ((1.0, GAP), (0.94, GAP + 0.004), (0.8, GAP + 0.006), (0.55, GAP + 0.0075), (0.28, GAP + 0.008))
        for t, lift in lens:
            rings.append([bm.verts.new(on(cu + t * (p.x - cu), cw + t * (p.y - cw), lift)) for p in O])
        top = bm.verts.new(on(cu, cw, GAP + 0.0085))
        lb = GAP * 1.6 if SPIEL else GAP
        back = [bm.verts.new(on(cu + t * (p.x - cu), cw + t * (p.y - cw), lb)) for p in O for t in (0.5,)]
        bc = bm.verts.new(on(cu, cw, lb))
        m = len(O)
        for a, b in zip(rings, rings[1:]):
            for k in range(m):
                bm.faces.new([a[k], a[(k + 1) % m], b[(k + 1) % m], b[k]])
        for k in range(m):
            bm.faces.new([rings[-1][k], rings[-1][(k + 1) % m], top])
            bm.faces.new([rings[0][(k + 1) % m], rings[0][k], back[k], back[(k + 1) % m]])
            bm.faces.new([back[(k + 1) % m], back[k], bc])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        out.append(give(finish("Auge%s" % ("L" if s > 0 else "R"), bm), mat))
        # Rand: flacher Ring 2 mm über dem Gesicht, innen unter der Linse, außen etwa 1,5 cm breit
        bm = bmesh.new()
        rr = []
        for t in ((1.0, 1.17) if SPIEL else (0.9, 1.0, 1.1, 1.17)):
            rr.append([bm.verts.new(on(cu + t * (p.x - cu), cw + t * (p.y - cw), GAP * (0.75 if SPIEL else 0.5))) for p in O])
        for a, b in zip(rr, rr[1:]):
            for k in range(m):
                bm.faces.new([a[k], a[(k + 1) % m], b[(k + 1) % m], b[k]])
        bm.normal_update()
        for f in bm.faces:                                             # Fläche zeigt nach vorn (−y)
            if f.normal.y > 0:
                f.normal_flip()
        out.append(give(finish("Augenrand%s" % ("L" if s > 0 else "R"), bm), rmat))
    return out


# ---------------------------------------------------------------- Hände und Füße

def hand_parts(arm):
    out = []
    for side in ("Left", "Right"):
        h = comic_hand("Hand" + side, arm, side, k=1.32, n=4, curl=0.85, roll=RAD(HAND_ROLL["krabbler"]))
        for g in list(h.vertex_groups):
            h.vertex_groups.remove(g)
        h.name = "Hand" + side
        out.append((h, "mixamorig:%sHand" % side))
    return out


def rbox(name, c, axes, half, p=0.38, segs=(32, 20)):
    """kantig-runder Quader (Superellipsoid): Mitte c, Achsen axes, halbe Maße half"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs[0], v_segments=segs[1], radius=1.0)
    for v in bm.verts:
        q = [math.copysign(abs(x) ** p, x) for x in v.co]
        v.co = Vector(c) + sum((Vector(axes[i]) * half[i] * q[i] for i in range(3)), Vector())
    return finish(name, bm, smooth=True)


FOOT_L, FOOT_W, FOOT_H = 0.2, 0.19, 0.15     # Zehenkappe: halbe Länge, halbe Breite, Höhe


def foot_parts(arm):
    """Fuß (Runde 2, wie die Vorlage): flacher, breiter ockerfarbener Schuh. Hinten der Schuhkörper (nimmt das Bein auf),
    vorn eine etwas höhere, abgesetzte Zehenkappe aus Sandstein mit zwei kurzen Kerben vorn; unten flach."""
    out = []
    for side, s in (("Left", 1), ("Right", -1)):
        an = BP(arm, side + "Foot")
        cx = an.x + 0.01 * s
        yf = an.y - 0.11                                                       # Mitte der Zehenkappe
        k = rbox("Kappe" + side, (cx, yf, 0.0), ((1, 0, 0), (0, 1, 0), (0, 0, 1)), (FOOT_W, FOOT_L, FOOT_H),
                 p=0.5, segs=(72, 44))
        for v in k.data.vertices:                                              # unten flach
            v.co.z = max(v.co.z, 0.0)
        k.data.update()
        tip = yf - FOOT_L
        for v in k.data.vertices:                                              # zwei kurze Kerben vorn (Drittel der Breite)
            if v.co.z < 0.004:
                continue
            for gx in (-1, 1):
                d = abs(v.co.x - (cx + gx * FOOT_W * 0.34))
                g = math.exp(-(d / 0.012) ** 2) * smooth01((tip + 0.11 - v.co.y) / 0.05) * smooth01(v.co.z / 0.02)
                v.co -= v.normal * 0.017 * g
        k.data.update()
        smooth_mod(k, 1, 0.3)
        decimate_to(k, 1400)
        f = rbox("Ferse" + side, (cx, an.y + 0.03, 0.0), ((1, 0, 0), (0, 1, 0), (0, 0, 1)), (FOOT_W * 0.93, 0.12, 0.12),
                 p=0.55, segs=(36, 20))
        for v in f.data.vertices:
            v.co.z = max(v.co.z, 0.0)
        out.append((f, "mixamorig:%sFoot" % side)); out.append((k, "mixamorig:%sFoot" % side))
    return out


# ---------------------------------------------------------------- Binden und Kleidung

def belly_wraps(stack, T):
    """vier breite Bauchwicklungen, unten beginnend; jede liegt mit ihrem unteren Rand über der vorigen"""
    out = []
    spec = [(0.315, 0.065, -4.0), (0.405, 0.06, 5.0), (0.49, 0.06, -5.0), (0.565, 0.054, 4.0)]
    phis = [RAD(k * 6.0) for k in range(60)]
    for i, (z, hw, tilt) in enumerate(spec):
        hw *= 0.9 if SPIEL else 1.0                            # Spielfassung: grobe Bänder, etwas mehr Luft dazwischen
        n = Matrix.Rotation(RAD(tilt), 3, 'Y') @ Matrix.Rotation(RAD(tilt * 0.5), 3, 'X') @ Vector((0, 0, 1))
        C = Vector((0, 0.03, z))
        if i == 0:                                             # unterste Binde: vorn und hinten tiefer (zwischen den Beinen)
            sag = lambda phi: -0.035 * max(0.0, math.cos(phi)) ** 3 - 0.015 * max(0.0, -math.cos(phi)) ** 3
            o = ring_band("Bauchbinde%d" % i, C, n, stack, phis, lambda phi: hw - sag(phi) * 0.4, 0.02,
                          off=lambda phi: sag(phi), rmin=lambda phi: 0.12, spread=0.5, reach=0.7, soft=1)
        else:
            o = ring_band("Bauchbinde%d" % i, C, n, stack, phis, hw, 0.02, spread=0.5, reach=0.7, soft=1)
        give(o, T["binde_hell"] if i % 2 else T["binde"])
        stack.add(o); out.append(o)
    return out


def arm_wraps(arm, stack, T):
    """zwei breite Wicklungen am Oberarm (starr am Oberarm)"""
    out = []
    for side in ("Left", "Right"):
        sh, el = BP(arm, side + "Arm"), BP(arm, side + "ForeArm")
        d = (el - sh)
        for i, (t, hw, tilt) in enumerate(((0.52, 0.032, 5.0), (0.82, 0.032, -5.0))):
            C = sh + d * t
            n = (Matrix.Rotation(RAD(tilt), 3, (0, 1, 0)) @ d).normalized()
            phis = [RAD(k * 10.0) for k in range(36)]
            o = ring_band("Armbinde%s%d" % (side, i), C, n, Stack([stack.objs[0]] + [q[0] for q in out]), phis, hw, 0.021,
                          spread=0.5, reach=0.16, rmax=0.14, rmin=lambda phi: 0.07, ref=(0, 0, 1))
            give(o, T["binde"] if i == 0 else T["binde_hell"])
            out.append((o, "mixamorig:%sArm" % side))
    return out


def grid_sheet(name, P):
    """Fläche aus einem Gitter von Punkten P[i][j] (i entlang, j quer)"""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in row] for row in P]
    for a, b in zip(V, V[1:]):
        for j in range(len(a) - 1):
            bm.faces.new([a[j], a[j + 1], b[j + 1], b[j]])
    return finish(name, bm, smooth=True)


VEST_C = Vector((0.0, 0.03, 0.48))      # Strahlmitte für die Weste
VEST_TOP = 0.75                          # Schulterlinie (Rücken und Seiten)
VEST_HEM = 0.30                          # Saum


VEST_T = 0.016                           # Stärke des Westenstoffs


def vest_open(z):
    """halber Öffnungswinkel der Weste vorn (rad): die Vorderkanten laufen fast senkrecht, oben etwas weiter"""
    return 0.6 + 0.16 * smooth01((z - 0.55) / 0.24)


def inside(tree, p):
    """liegt p in einem geschlossenen Teil? (Strahl schräg nach oben, Treffer zählen)"""
    d = Vector((0.31, 0.17, 0.94)).normalized(); q = p.copy(); n = 0
    for _ in range(40):
        hit = tree.ray_cast(q, d, 5.0)
        if hit[0] is None:
            break
        n += 1; q = hit[0] + d * 1e-4
    return n % 2 == 1


def vest_parts(arm, stack, T, keep_clear=()):
    """offene Weste: Gitter über (Winkel um den Rumpf, Höhe), Strahlen von der Rumpfachse nach außen auf die oberste
    Lage. Der Abstand wird geglättet (Hülle über die Binden, keine Rippen), liegt aber überall mindestens GAP über der
    Lage darunter; vorn offen, runde Armlöcher. Dann Stärke nach außen und der ockerfarbene Rand als flacher Streifen
    auf allen Kanten (liegt auf dem Stoff, sticht nicht hinein)."""
    nphi, nz = 104, 34
    dirs = []; R = np.zeros((nphi + 1, nz + 1), np.float32)
    for i in range(nphi + 1):
        f = i / nphi
        row = []
        for j in range(nz + 1):
            z = VEST_HEM + (VEST_TOP - VEST_HEM) * j / nz
            a = vest_open(z)
            phi = a + (2 * math.pi - 2 * a) * f                        # von links vorn über den Rücken nach rechts vorn
            u = Vector((math.sin(phi), -math.cos(phi), 0.0))
            el = 1.0 * smooth01((z - 0.56) / 0.19)                      # oben schräg nach oben: streift die Schulter nicht
            dirv = (u * math.cos(el) + Vector((0, 0, 1)) * math.sin(el)).normalized()
            P0 = Vector((0, 0.03, z - 0.28 * math.sin(el)))
            r = stack.top(P0, dirv, 0.7)
            R[i, j] = r if r is not None else 0.3
            row.append((P0, dirv))
        dirs.append(row)
    Rm = R.copy()                                                      # Hülle: Maximum der Nachbarn, dann glätten
    for di in range(-3, 4):
        for dj in range(-2, 3):
            Rm = np.maximum(Rm, np.roll(np.roll(R, di, 0), dj, 1))
    for _ in range(8):
        P = np.pad(Rm, 1, mode='edge')
        Rm = (P[:-2, 1:-1] + P[2:, 1:-1] + P[1:-1, :-2] + P[1:-1, 2:] + 2 * P[1:-1, 1:-1]) / 6
    Rf = np.maximum(Rm, R) + GAP + 0.003
    rows = [[P0 + d * float(Rf[i, j]) for j, (P0, d) in enumerate(row)] for i, row in enumerate(dirs)]
    o = grid_sheet("Weste", rows)
    conform(o, stack, GAP + 0.002, passes=2, smooth=1)
    # Armlöcher und Kragen: ein Feld F je Gitterpunkt (F < 0: kein Stoff) aus runden Armlöchern um das Schultergelenk
    # und dem Abstand zu Kopf und Armen (keep_clear); geglättet, dann wird der Rand genau auf F = 0 gelegt
    # (glatte Kanten statt Treppen).
    holes = []
    for side, sg in (("Left", 1.0), ("Right", -1.0)):
        sh = BP(arm, side + "Arm")
        holes.append((Vector((sh.x + sg * 0.05, 0.03, sh.z - 0.06)), Vector((0.2, 0.15, 0.15))))
    clear = [(Stack([ob]).tree(), dist) for ob, dist in keep_clear]
    W = nz + 1
    F = np.zeros((nphi + 1, W), np.float32)
    for v in o.data.vertices:
        i, j = divmod(v.index, W)
        f = 1.0
        for c, r in holes:
            q = v.co - c
            f = min(f, (math.sqrt((q.x / r.x) ** 2 + (q.y / r.y) ** 2 + (q.z / r.z) ** 2) - 1.0) * 0.15)
        for t_clear, dist in clear:
            loc, nrm, _, d = t_clear.find_nearest(v.co)
            if loc is not None:
                d = -d if inside(t_clear, v.co) else d
                f = min(f, d - dist)
        F[i, j] = f
    for _ in range(5):
        P = np.pad(F, 1, mode='edge')
        F = (P[:-2, 1:-1] + P[2:, 1:-1] + P[1:-1, :-2] + P[1:-1, 2:] + 4 * P[1:-1, 1:-1]) / 8
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    fv = lambda v: float(F[divmod(v.index, W)])
    moves = {}
    for v in bm.verts:
        if fv(v) < 0:
            continue
        acc = []
        for e in v.link_edges:
            w = e.other_vert(v)
            if fv(w) < 0:
                t = fv(v) / (fv(v) - fv(w))
                acc.append(v.co.lerp(w.co, t))
        if acc:
            moves[v] = sum(acc, Vector()) / len(acc)
    for v, c in moves.items():
        v.co = c
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if any(fv(v) < 0 for v in f.verts)], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(o.data); bm.free()
    conform(o, stack, GAP + 0.002, passes=1, smooth=0)
    if SPIEL:
        return vest_game(o, stack, T)
    loops = sheet_loops(o, inset=0.017)
    outer = o.copy(); outer.data = o.data.copy(); link(outer)          # Außenseite als einzelne Fläche (für den Rand)
    outer.data.update()
    for v in outer.data.vertices:
        v.co += v.normal * VEST_T
    md = o.modifiers.new("Dicke", 'SOLIDIFY'); md.thickness = VEST_T; md.offset = 1.0; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    give(o, T["weste"])
    stack.add(o)
    trims = []
    for k, (P, N, closed) in enumerate(loops):
        P = [p + q * VEST_T for p, q in zip(P, N)]
        t_ = strip("Westenrand%d" % k, P, N, 0.032, 0.010, closed=closed, lift=GAP * 0.55)
        conform(t_, Stack([outer]), 0.0015, passes=2, smooth=0)           # liegt sicher auf dem Stoff
        trims.append(give(t_, T["rand"]))
    bpy.data.objects.remove(outer, do_unlink=True)
    return o, trims



def vest_game(o, stack, T):
    """Weste der Spielfassung: dieselbe Fläche, eben zusammengefasst und dreieckig geteilt (keine zerhackten Dreiecke),
    dann etwas dicker als in der vollen Fassung; der ockerfarbene Rand ist die Kante dieser Stärke (kein eigenes Teil,
    also keine Schnitte zwischen Weste und Rand)."""
    give(o, T["weste"], T["rand"])
    o.data.update()
    for v in o.data.vertices:                                          # große ebene Flächen: etwas mehr Luft darunter
        v.co += v.normal * 0.01
    decimate_to(o, SPIEL_WESTE)                                        # nur die einfache Fläche (vor der Stärke) verkleinern
    print("WESTE Spielfassung: %d Dreiecke je Seite" % len(o.data.polygons))
    conform(o, stack, GAP + 0.01, passes=1, smooth=0)
    md = o.modifiers.new("Dicke", 'SOLIDIFY'); md.thickness = 0.024; md.offset = 1.0
    md.material_offset = 0; md.material_offset_rim = 1; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    stack.add(o)
    return o, []


def sheet_loops(o, inset):
    """Randschleifen einer offenen Fläche: je Randpunkt (um inset nach innen versetzt) Ort und Flächenrichtung"""
    bm = bmesh.new(); bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    nxt = {}
    for e in bm.edges:
        if e.is_boundary:
            a, b = e.verts
            nxt.setdefault(a, []).append(b); nxt.setdefault(b, []).append(a)
    bverts = set(nxt)
    seen = set(); loops = []
    for v0 in list(bverts):
        if v0 in seen:
            continue
        chain = [v0]; seen.add(v0); cur = v0
        while True:
            cand = [w for w in nxt[cur] if w not in seen]
            if not cand:
                break
            cur = cand[0]; chain.append(cur); seen.add(cur)
        if len(chain) < 6:
            continue
        P, N = [], []
        for v in chain:
            d = Vector()
            for e in v.link_edges:
                if e.is_boundary:
                    continue
                w = e.other_vert(v)
                d += (w.co - v.co)
            nrm = v.normal.copy()
            d = d - nrm * d.dot(nrm)
            P.append(v.co + (d.normalized() * inset if d.length > 1e-6 else Vector()))
            N.append(nrm)
        closed = (chain[-1].co - chain[0].co).length < 0.03
        for _ in range(4):                                             # gleichmäßig nachziehen (Bool-Kante ist unruhig)
            m = len(P)
            if closed:
                P = [(P[i - 1] + P[i] * 2 + P[(i + 1) % m]) / 4 for i in range(m)]
            else:
                P = [P[0]] + [(P[i - 1] + P[i] * 2 + P[i + 1]) / 4 for i in range(1, m - 1)] + [P[-1]]
        loops.append((P, N, closed))
    bm.free()
    return loops


def frame_of(axis):
    z = Vector(axis).normalized()
    x = z.cross(Vector((0, 1, 0)))
    x = x.normalized() if x.length > 1e-3 else Vector((1, 0, 0))
    return x, z.cross(x).normalized(), z


# ---------------------------------------------------------------- Halstuch, Kapuze, Saum

SCARF_C = Vector((0.0, 0.0, 0.86))
SCARF_TILT = 16.0          # vorn tiefer


def scarf(stack, T):
    """kurzes ockerfarbenes Halstuch (Runde 2): ein schmales Tuch eng um den Hals, das das Kinn knapp bedeckt, mit drei
    weichen Falten (Wülste quer über das Band, vorn etwas schräg verlaufend); keine freien Enden"""
    a = RAD(SCARF_TILT)
    n = Vector((0, -math.sin(a), math.cos(a)))
    front = lambda phi: max(0.0, math.cos(phi)) ** 2.2               # 1 vorn, 0 an den Seiten und hinten
    hw = lambda phi: 0.075 + 0.035 * front(phi)
    off = lambda phi: -0.035 * front(phi) + 0.03 * math.sin(phi) ** 2
    thick = lambda phi, s: 0.036 + 0.01 * front(phi)
    bump = lambda phi, s: (0.014 + 0.008 * front(phi)) * (0.5 + 0.5 * math.cos(2 * math.pi * (1.5 * s + 0.12 * math.sin(phi)))) \
        * (1 - abs(s) ** 4)
    phis = [RAD(k * 5.0) for k in range(72)]
    o = ring_band("Halstuch", SCARF_C, n, stack, phis, hw, thick, prof=PROF_FOLD, off=off, bump=bump,
                  rmin=lambda phi: 0.18, reach=0.85, spread=1.0, soft=3)
    return give(o, T["tuch"])


def ring_frame():
    a = RAD(RING_TILT)
    n = Vector((0, math.sin(a), math.cos(a)))                           # Ebene des Saums: vorn hoch, hinten tief
    return n


def dome_point(d):
    """Punkt der Kapuzenkuppel in Richtung d (Einheitsvektor um DOME_C): Ellipsoid, vorn etwas steiler, oben eine
    breite weiche Falte, die zur rechten Körperseite (−x) und nach hinten überhängt, darunter eine flache Kerbe"""
    q = [math.copysign(abs(c) ** DOME_E, c) for c in d]
    p = Vector((q[0] * DOME_R.x, q[1] * DOME_R.y, q[2] * DOME_R.z))
    lobe = Vector((-0.55, 0.35, 0.75)).normalized()
    ang = math.acos(max(-1.0, min(1.0, d.dot(lobe))))
    k = 1.0 + 0.065 * math.exp(-(ang / 0.42) ** 2)                      # Falte (Wölbung)
    k -= 0.035 * math.exp(-((ang - 0.62) / 0.11) ** 2) * smooth01((d.z - 0.1) / 0.3) * smooth01((-d.x + 0.1) / 0.3)  # Kerbe
    k *= 1.0 - 0.06 * max(0.0, -d.y) * smooth01((d.z + 0.1) / 0.4)      # vorn steiler
    k *= 1.0 + 0.03 * max(0.0, d.y) * (1 - abs(d.z))                    # hinten etwas voller
    q = p * k
    q.y += DOME_LEAN * smooth01((d.z + 0.2) / 1.2) ** 1.5              # oben nach hinten gelehnt (Seitenansicht)
    return DOME_C + q


def hood_shell(T, head):
    """geschlossene Kappe: Kuppel aus dome_point, unten an der Ebene des Saums abgeschnitten (endet 4 cm unter dem
    Saum), Stärke nach innen; innen dunkler"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=72, v_segments=44, radius=1.0)
    for v in bm.verts:
        v.co = dome_point(v.co.normalized())
    n = ring_frame()
    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=RING_C - n * 0.04, plane_no=n,
                           clear_inner=True)
    o = finish("Kapuze", bm)
    conform(o, Stack([head]), 0.024 + 0.006, passes=2, smooth=1)       # Innenseite bleibt frei vom Kopf
    give(o, T["kapuze"], T["kapuze_innen"])
    md = o.modifiers.new("Dicke", 'SOLIDIFY'); md.thickness = 0.024; md.offset = -1.0
    md.material_offset = 1; md.material_offset_rim = 1; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o


def brim(stack, T):
    """dicker ockerfarbener umgeschlagener Saum: ein geschlossener Wulst in der geneigten Ebene, liegt außen über dem
    Kappenstoff (und an den Seiten über dem Halstuch)"""
    n = ring_frame()
    phis = [RAD(k * 4.0) for k in range(90)]
    o = ring_band("Saum", RING_C, n, stack, phis, 0.1, 0.085, prof=PROF_ROLL, rmin=lambda phi: RING_R - 0.07,
                  reach=1.1, spread=1.0, soft=2)
    return give(o, T["saum"])


# ---------------------------------------------------------------- Gewichte

HEAT_BONES = ["Hips", "Spine", "Spine1", "Spine2", "Neck"] + \
    ["%s%s" % (s, b) for s in ("Left", "Right") for b in ("Shoulder", "Arm", "ForeArm", "UpLeg", "Leg")]


def heat_weights(body, arm):
    """Grundkörper mit Bone Heat gewichten (nur Hauptknochen)"""
    keep = {"mixamorig:" + b for b in HEAT_BONES}
    saved = {b.name: b.use_deform for b in arm.data.bones}
    for b in arm.data.bones:
        b.use_deform = b.name in keep
    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    for b in arm.data.bones:
        b.use_deform = saved[b.name]
    mw = body.matrix_world.copy()
    for md in list(body.modifiers):
        body.modifiers.remove(md)
    body.parent = None; body.matrix_world = mw


def spine_w(arm):
    """Rumpfgewichte nach der Höhe zwischen Becken und Brustkorb (Kleidung, Binden und Rumpfhaut gehen gleich)"""
    zs = [BP(arm, b).z for b in ("Hips", "Spine", "Spine1", "Spine2")]
    keys = [(0.3, "Hips"), (0.44, "Hips"), (0.58, "Spine"), (0.7, "Spine1"), (0.8, "Spine2")]

    def w(co):
        z = co.z
        if z <= keys[0][0]:
            return {"mixamorig:Hips": 1.0}
        for (z0, b0), (z1, b1) in zip(keys, keys[1:]):
            if z <= z1:
                t = smooth01((z - z0) / (z1 - z0))
                out = {}
                out["mixamorig:" + b0] = out.get("mixamorig:" + b0, 0.0) + 1 - t
                out["mixamorig:" + b1] = out.get("mixamorig:" + b1, 0.0) + t
                return out
        return {"mixamorig:Spine2": 1.0}
    return w


ARM_SEG = []                                                    # (Schulter, Handgelenk) je Seite, gesetzt in blend_body


def seg_dist(p, a, b):
    ab = b - a
    t = max(0.0, min(1.0, (p - a).dot(ab) / ab.length_squared))
    return (p - (a + ab * t)).length


def core_mask(co):
    """1 im Rumpf (dort zählen die Höhen-Gewichte), weich 0 an Armen (Abstand zur Armachse) und Beinen"""
    a = min([smooth01((seg_dist(co, s0, s1) - 0.1) / 0.07) for s0, s1 in ARM_SEG] or [1.0])
    b = smooth01((co.z - 0.27) / 0.06)                          # über dem Schritt
    leg = smooth01((abs(co.x) - 0.1) / 0.08) * smooth01((0.36 - co.z) / 0.08)     # Oberschenkelansatz
    return a * b * (1 - leg)


def blend_body(body, arm):
    """Rumpfhaut: Bone-Heat-Gewichte im Kern durch die Höhen-Gewichte ersetzen (weicher Übergang)"""
    sw = spine_w(arm)
    ARM_SEG[:] = [(BP(arm, s + "Arm"), BP(arm, s + "Hand")) for s in ("Left", "Right")]
    gi = {g.index: g.name for g in body.vertex_groups}
    vg = {g.name: g for g in body.vertex_groups}
    for v in body.data.vertices:
        c = core_mask(v.co)
        if c <= 0:
            continue
        w = {gi[g.group]: g.weight * (1 - c) for g in v.groups}
        for b, x in sw(v.co).items():
            w[b] = w.get(b, 0.0) + x * c
        tot = sum(w.values()) or 1.0
        for b, x in w.items():
            if b not in vg:
                vg[b] = body.vertex_groups.new(name=b)
            if x / tot > 1e-4:
                vg[b].add([v.index], x / tot, 'REPLACE')
            else:
                vg[b].remove([v.index])


def skin_w(body, arms=False):
    """Gewichte für Lagen am Rumpf: von den nächsten Hautpunkten übernommen (ohne Arm, Rest auf Spine2), damit Binden
    und Weste genau mit der Haut darunter gehen"""
    gi = {g.index: g.name for g in body.vertex_groups}
    pts = []
    for v in body.data.vertices:
        w = {gi[g.group]: g.weight for g in v.groups if g.weight > 1e-4}
        if not arms and sum(x for b, x in w.items() if "Arm" in b or "Hand" in b) > 0.3:
            continue
        if arms and sum(x for b, x in w.items() if "Arm" in b) < 0.5:
            continue
        pts.append((v.co.copy(), w))
    kd = KDTree(len(pts))
    for i, (c, _) in enumerate(pts):
        kd.insert(c, i)
    kd.balance()

    def w(co):
        acc = {}
        found = kd.find_range(co, 0.16) or kd.find_n(co, 6)          # Haut darunter, etwas gemittelt (enger: mehr Schnitte)
        d0 = min(d for _, _, d in found)
        for c, i, d in found:
            k = math.exp(-((d - d0) / 0.06) ** 2)
            for b, x in pts[i][1].items():
                nb = "mixamorig:Spine2" if (not arms and ("Arm" in b or "Hand" in b)) else b
                acc[nb] = acc.get(nb, 0.0) + x * k
        tot = sum(acc.values()) or 1.0
        return {b: x / tot for b, x in acc.items() if x / tot > 0.01}
    return w


def blend_w(pairs):
    s = sum(w for _, w in pairs) or 1.0
    out = {}
    for b, w in pairs:
        if w > 0:
            out["mixamorig:" + b] = out.get("mixamorig:" + b, 0.0) + w / s
    return out


# ---------------------------------------------------------------- Lagenprüfung

def resolve_overlaps(solids, layers, iters=16, step=0.0025):
    """Restschnitte auflösen: für jedes Paar, das sich noch schneidet, werden die Ecken der schneidenden Flächen der
    oberen Lage (spätere in layers; feste Teile liegen immer unten) ein kleines Stück entlang der Außenrichtung der
    unteren weggeschoben, bis nichts mehr schneidet (je Runde wenige Millimeter, nur dort, wo es schneidet)"""
    rank = {o.name: -1 for o in solids}
    rank.update({o.name: i for i, o in enumerate(layers)})
    objs = solids + layers
    byname = {o.name: o for o in objs}
    it = 0
    for it in range(iters):
        res = {}
        trees = {o.name: BVHTree.FromPolygons([v.co for v in o.data.vertices], [p.vertices for p in o.data.polygons])
                 for o in objs}
        moved = 0
        for i, a in enumerate(objs):
            for b in objs[i + 1:]:
                if rank[a.name] == rank[b.name] == -1:
                    continue
                lo, hi = (a, b) if rank[a.name] < rank[b.name] else (b, a)
                ov = trees[lo.name].overlap(trees[hi.name])
                if not ov:
                    continue
                vids = {k for _, fb in ov for k in hi.data.polygons[fb].vertices}
                for k in vids:
                    v = hi.data.vertices[k]
                    loc, nrm, _, d = trees[lo.name].find_nearest(v.co)
                    if hi.name.startswith(("Bauchbinde", "Weste")):    # Rumpflagen: waagerecht von der Achse weg
                        nrm = Vector((v.co.x, v.co.y - 0.03, 0.0)).normalized()
                    if loc is not None:
                        v.co += nrm * step
                        moved += 1
                hi.data.update()
        if not moved:
            break
    return it


def settle_layers(solids, layers, gap=0.0025, passes=2):
    """letzter Schritt vor der Prüfung: jede Lage (in Bauordnung) wird aus allen festen Teilen und allen Lagen darunter
    herausgeschoben (Reste, wo Strahlen und Glättung nicht hingereicht haben, z. B. Westenkragen am Hinterkopf)"""
    for i, o in enumerate(layers):
        conform(o, Stack(solids + layers[:i]), gap, passes=passes, smooth=0)


SOLID = ("Flitzer_Koerper", "Kopf", "Hand", "Ferse", "Kappe", "Auge")
ANBAU = [("Kopf", "Flitzer_Koerper", "Hals steckt im Kopf (Gelenk)"),
         ("Hand", "Flitzer_Koerper", "Hand sitzt am Handgelenk (Gelenk)"),
         ("Ferse", "Flitzer_Koerper", "Bein steckt in der Ferse (Gelenk)"),
         ("Kappe", "Flitzer_Koerper", "Knöchel steckt in der Fußkappe (Gelenk)"),
         ("Ferse", "Kappe", "Ferse steckt in der Sandsteinkappe (ein Fuß)")]


def _kind(name):
    return "fest" if name.startswith(SOLID) else "lage"


def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            if p in ("Ferse", "Kappe") and q == "Kappe" and a[-4:] != b[-4:]:
                return None
            return why
    return None


def world_tree(o, dg=None):
    if dg is not None:
        ev = o.evaluated_get(dg); me = ev.to_mesh()
    else:
        ev, me = o, o.data
    mw = o.matrix_world
    vs = [mw @ v.co for v in me.vertices]
    fs = [tuple(p.vertices) for p in me.polygons]
    if dg is not None:
        ev.to_mesh_clear()
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    return BVHTree.FromPolygons(vs, fs), lo, hi, [sum((vs[i] for i in f), Vector()) / len(f) for f in fs]


def overlaps(objs, dg=None, pairs=None, where=None):
    T = {o.name: world_tree(o, dg) for o in objs}
    names = [o.name for o in objs]
    out = {}
    todo = pairs if pairs is not None else [(a, b) for i, a in enumerate(names) for b in names[i + 1:]]
    for a, b in todo:
        ta, la, ha, ca = T[a]; tb, lb, hb, cb = T[b]
        if any(ha[k] < lb[k] or hb[k] < la[k] for k in range(3)):
            continue
        ov = ta.overlap(tb)
        if ov:
            out[(a, b)] = len(ov)
            if where is not None:
                where[(a, b)] = ca[ov[0][0]]
    return out


def layer_report(objs, label="Ruhe"):
    """zählt die Schnitte: Lage/Lage und Lage/fest (müssen 0 sein), fest/fest, gewollter Anbau (getrennt genannt)"""
    where = {}
    res = overlaps(objs, where=where)
    sums = {"lage/lage": 0, "lage/fest": 0, "fest/fest": 0, "anbau": 0}
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = _anbau(a, b)
        if why:
            cat = "anbau"
        else:
            ka, kb = sorted((_kind(a), _kind(b)), reverse=True)
            cat = "%s/%s" % (ka, kb)
        sums[cat] += n
        print("LAGE %-6s %-9s %-22s %-22s %5d %s %s" % (label, cat, a, b, n, why or "", tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Lage/Lage %d, Lage/Körper %d, fest/fest %d, gewollter Anbau %d" %
          (label, sums["lage/lage"], sums["lage/fest"], sums["fest/fest"], sums["anbau"]))
    return sums


LEG_PARTS = ("Bein", "Ferse", "Kappe")


def motion_report(objs, arm, frames):
    """Lagenprüfung in Bewegung: alle Teile vorübergehend ans Skelett, je Bild die Schnitte zählen, die in Ruhe nicht
    da sind (außer gewolltem Anbau). Der Grundkörper wird dafür zusätzlich in linkes und rechtes Bein geteilt."""
    body = objs[0]
    gi = {g.index: g.name for g in body.vertex_groups}
    extra = []
    for side in ("Left", "Right"):
        c = body.copy(); c.data = body.data.copy(); c.name = "Bein" + side; link(c)
        w = [sum(g.weight for g in v.groups if gi[g.group] in ("mixamorig:%sUpLeg" % side, "mixamorig:%sLeg" % side))
             for v in c.data.vertices]
        bm = bmesh.new(); bm.from_mesh(c.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(w[v.index] for v in f.verts) / len(f.verts) < 0.5], context='FACES')
        bm.to_mesh(c.data); bm.free()
        extra.append(c)
    test = objs + extra
    for o in test:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in test]
    rest = set(overlaps(test).keys())
    side_of = lambda n: "Left" if ("Left" in n or n.endswith("L")) else ("Right" if ("Right" in n or n.endswith("R")) else "")
    other_leg = lambda a, b: b.startswith(LEG_PARTS) and side_of(a) != side_of(b) and side_of(b) != ""
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:]
             if (a, b) not in rest and not _anbau(a, b)
             and (not a.startswith("Bein") or other_leg(a, b)) and (not b.startswith("Bein") or other_leg(b, a))]
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    total = {}
    per_frame = []
    for act in sorted([a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)], key=lambda a: a.name):
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        for f in frames(act.name, a0, a1):
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = overlaps(test, dg, pairs, where)
            n = sum(res.values())
            per_frame.append((act.name, f, n))
            print("BEWEGUNG %-10s Bild %3d: %d neue Schnitte" % (act.name, f, n))
            for (a, b), k in sorted(res.items(), key=lambda kv: -kv[1])[:8]:
                print("   SCHNITT %-20s %-20s %4d %s" % (a, b, k, tuple(round(x, 2) for x in where[(a, b)])))
                total[(a, b)] = max(total.get((a, b), 0), k)
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in test:
        o.modifiers.remove(o.modifiers["Probe"])
    for c in extra:
        bpy.data.objects.remove(c, do_unlink=True)
    bpy.context.view_layer.update()
    return per_frame, total


# ---------------------------------------------------------------- Bewegungen

KOPF_DAEMPFEN = {"Attack": 0.0, "Walk": 0.0, "Run": 0.0}
RUMPF_DAEMPFEN = {"Spine": 0.3, "Spine1": 0.3, "Spine2": 0.3,       # Angriff: der runde Rumpf beugt sich weniger tief,
                  "LeftUpLeg": 0.45, "LeftLeg": 0.45, "LeftFoot": 0.45,   # und die Hocke ist flacher (Beine und
                  "RightUpLeg": 0.45, "RightLeg": 0.45, "RightFoot": 0.45}  # Absenken der Hüfte gleich gedämpft)
HUEFTE_SENKEN = 0.45


def damp_location(arm, bone, k, prefix="Attack"):
    """Verschiebung eines Knochens (Hüfte) in den Aktionen prefix* auf den Anteil k des Wegs von der Ruhelage"""
    path = 'pose.bones["mixamorig:%s"].location' % bone
    for act in [a for a in bpy.data.actions if a.name.startswith(prefix)]:
        for fc in [fc for fc in act.fcurves if fc.data_path == path]:
            for kp in fc.keyframe_points:
                for attr in ("co", "handle_left", "handle_right"):
                    v = getattr(kp, attr); v[1] = v[1] * k
            fc.update()


def damp_bones(arm, factors, prefix="Attack"):
    """Drehungen einzelner Knochen in den Aktionen, deren Name mit prefix beginnt, auf einen Anteil verkleinern"""
    for act in [a for a in bpy.data.actions if a.name.startswith(prefix)]:
        for bone, k in factors.items():
            path = 'pose.bones["mixamorig:%s"].rotation_quaternion' % bone
            fcs = sorted([fc for fc in act.fcurves if fc.data_path == path], key=lambda fc: fc.array_index)
            if len(fcs) != 4:
                continue
            for j in range(len(fcs[0].keyframe_points)):
                q = Quaternion([fc.keyframe_points[j].co[1] for fc in fcs])
                q = Quaternion().slerp(q, k)
                for i, fc in enumerate(fcs):
                    fc.keyframe_points[j].co[1] = q[i]
                    fc.keyframe_points[j].handle_left[1] = q[i]; fc.keyframe_points[j].handle_right[1] = q[i]
            for fc in fcs:
                fc.update()


def keep_arms_clear(arm, prefix="Attack", step=4.0, max_deg=70.0):
    """Wo Hand oder Unterarm in einem Bild in Kopf, Kapuze oder Saum (Kugelzone um den Kopf, im Raum des Kopfknochens)
    oder in Halstuch und Weste (Zone im Raum des Brustkorbs) fahren würden, den Oberarm im Schultergelenk um vorn des
    Brustkorbs schrittweise nach außen drehen, bis alles frei ist; Schlüsselbilder neu setzen (wie hang_arms)."""
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    PB = arm.pose.bones
    arm.data.pose_position = 'POSE'
    hd_inv = arm.data.bones["mixamorig:Head"].matrix_local.inverted()
    sp_inv = arm.data.bones["mixamorig:Spine2"].matrix_local.inverted()
    sp3_inv = arm.data.bones["mixamorig:Spine2"].matrix_local.to_3x3().inverted()
    zones = [("h", Vector((0, 0.06, 1.12)), Vector((0.70, 0.66, 0.62))),        # Kopf mit Kapuze und Saum
             ("h", Vector((0, -0.75, 1.02)), Vector((0.42, 0.5, 0.3))),         # vor dem Gesicht: Augen frei halten
             ("s", Vector((0, -0.02, 0.80)), Vector((0.36, 0.36, 0.14))),       # Halstuch
             ("s", Vector((0, 0.03, 0.52)), Vector((0.44, 0.33, 0.27)))]        # Weste und Bauchbinden
    changed = []

    def depth(side):
        Mh = (PB["mixamorig:Head"].matrix @ hd_inv).inverted()
        Ms = (PB["mixamorig:Spine2"].matrix @ sp_inv).inverted()
        f = PB["mixamorig:%sForeArm" % side]; h = PB["mixamorig:%sHand" % side]
        hdv = (h.tail - h.head).normalized()
        pts = [(f.head.lerp(f.tail, 0.6), 0.085), (h.head + hdv * 0.05, 0.11), (h.head + hdv * 0.14, 0.11)]
        worst = 0.0
        for p, r in pts:
            for k, C, R in zones:
                q = (Mh if k == "h" else Ms) @ p - C
                e = math.sqrt((q.x / (R.x + r)) ** 2 + (q.y / (R.y + r)) ** 2 + (q.z / (R.z + r)) ** 2)
                worst = max(worst, 1.0 - e)
        return worst
    for act in [a for a in arm_actions() if a.name.startswith(prefix)]:
        ad.action = act
        keys = {"Left": [], "Right": []}
        for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
            sc.frame_set(f)
            fwd = (PB["mixamorig:Spine2"].matrix.to_3x3() @ sp3_inv @ Vector((0, -1, 0))).normalized()
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sArm" % side]
                M = pb.matrix.copy(); h = M.translation.copy()
                deg = 0.0
                while depth(side) > 0 and deg < max_deg:
                    deg += step
                    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(RAD(s * deg), 4, fwd) @ Matrix.Translation(-h) @ M
                    bpy.context.view_layer.update()
                q = pb.rotation_quaternion.copy()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
                changed.append(deg)
        for side in keys:
            write_quat_keys(act, "mixamorig:%sArm" % side, keys[side])
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    print("ARME FREI: Bilder mit Drehung %d von %d, größte Drehung %.0f Grad" %
          (sum(1 for d in changed if d > 0), len(changed), max(changed or [0])))


# ---------------------------------------------------------------- Ablauf

@variante("wueste_duenenflitzer", "krabbler")
def duenenflitzer(arm, body):
    remove_body(body)
    shape_skeleton(arm)
    T = flitzer_tones()
    body = body_shape(arm)
    head = head_shape()
    if SPIEL:                                                          # Grundformen zuerst verkleinern, Lagen darauf bauen
        decimate_to(body, dict(SPIEL_BUDGET)["Flitzer_Koerper"]); decimate_to(head, dict(SPIEL_BUDGET)["Kopf"])
    heat_weights(body, arm)
    blend_body(body, arm)
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        hood = hood_shell(T, head)
        for o in (body, head, hood):
            give(o, grey)
        tag(body, lambda co: {}); bind_tagged(body, arm, "mixamorig:Spine1")
        for o in (head, hood):
            tag(o, lambda co: {"mixamorig:Head": 1.0}); bind_tagged(o, arm, "mixamorig:Head")
        return
    give(body, T["koerper"]); give(head, T["kopf"])
    tag(body, lambda co: {})
    toned, plain = [body], []
    rigid_w = lambda bone: (lambda co: {bone: 1.0})
    tag(head, rigid_w("mixamorig:Head")); toned.append(head)
    eyes = eye_parts(head)
    for e in eyes:
        tag(e, rigid_w("mixamorig:Head")); plain.append(e)
    hands = []
    for o, bone in hand_parts(arm):
        give(o, T["koerper"]); tag(o, rigid_w(bone)); toned.append(o); hands.append(o)
    for o, bone in foot_parts(arm):
        give(o, T["sandstein"] if o.name.startswith("Kappe") else T["schuh"]); tag(o, rigid_w(bone)); toned.append(o)
    # Rumpf ohne Arme als Unterlage für Binden und Weste
    trunk = body.copy(); trunk.data = body.data.copy(); link(trunk)
    gi = {g.index: g.name for g in trunk.vertex_groups}
    armw = [sum(g.weight for g in v.groups if "Arm" in gi[g.group]) for v in trunk.data.vertices]
    bm = bmesh.new(); bm.from_mesh(trunk.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(armw[v.index] for v in f.verts) / len(f.verts) > 0.5], context='FACES')
    bm.to_mesh(trunk.data); bm.free()
    armpart = body.copy(); armpart.data = body.data.copy(); link(armpart)
    bm = bmesh.new(); bm.from_mesh(armpart.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(armw[v.index] for v in f.verts) / len(f.verts) < 0.5], context='FACES')
    bm.to_mesh(armpart.data); bm.free()
    stack = Stack([trunk])
    sw = skin_w(body)
    wraps = belly_wraps(stack, T)
    for o in wraps:
        tag(o, sw); toned.append(o)
    awr = []
    aw = skin_w(body, arms=True)                                       # Armbinden gehen mit der Armhaut darunter
    for o, bone in arm_wraps(arm, Stack([armpart]), T):
        tag(o, aw); toned.append(o); awr.append(o)
    vest, trims = vest_parts(arm, Stack([trunk] + wraps), T, keep_clear=[(head, 0.03), (armpart, 0.035)] + [(o, 0.04) for o in awr] + [(o, 0.02) for o in hands])
    tag(vest, sw); toned.append(vest)
    vkd = KDTree(len(vest.data.vertices))
    for v in vest.data.vertices:
        vkd.insert(v.co, v.index)
    vkd.balance()
    vco = [v.co.copy() for v in vest.data.vertices]
    for o in trims:                                                    # Rand: genau die Gewichte der Weste darunter
        tag(o, lambda co: sw(vco[vkd.find(co)[1]])); toned.append(o)
    stack.add(vest, *trims)
    stack.add(head)
    sc_ = scarf(stack, T)
    tag(sc_, sw); toned.append(sc_)
    stack.add(sc_)
    hood = hood_shell(T, head)
    tag(hood, rigid_w("mixamorig:Head")); toned.append(hood)
    stack.add(hood)
    br = brim(stack, T)
    tag(br, rigid_w("mixamorig:Head")); toned.append(br)
    bpy.data.objects.remove(trunk, do_unlink=True)
    bpy.data.objects.remove(armpart, do_unlink=True)
    if SPIEL:
        for o in toned + plain:
            n = next(b for pre, b in SPIEL_BUDGET if o.name.startswith(pre))
            decimate_to(o, n)
    settle_layers([body, head] + [o for o in toned if o.name.startswith(("Hand", "Ferse", "Kappe"))],
                  wraps + awr + [vest] + trims + [sc_])
    if os.environ.get("AUFLOESEN", "1") == "1":
        resolve_overlaps([body, head] + [o for o in toned if o.name.startswith(("Hand", "Ferse", "Kappe"))],
                         wraps + awr + [vest] + trims + [sc_, hood, br] + eyes, iters=int(os.environ.get("AUFLOESEN_RUNDEN", "16")))
    layer_report(toned + plain)
    for pre, k in KOPF_DAEMPFEN.items():
        damp_bones(arm, {"Neck": k, "Head": k}, prefix=pre)
    damp_bones(arm, RUMPF_DAEMPFEN, prefix="Attack")
    damp_location(arm, "Hips", HUEFTE_SENKEN, prefix="Attack")
    keep_arms_clear(arm)
    if os.environ.get("PRUEFEN"):
        every = int(os.environ.get("PRUEFEN_SCHRITT", "2"))
        motion_report(toned + plain, arm, lambda n, a0, a1: range(a0, a1 + 1, every))
    for o in toned + plain:
        o.data.calc_loop_triangles()
        print("TEIL %-22s %5d" % (o.name, len(o.data.loop_triangles)))
    g = join_parts(toned, "Duenenflitzer")
    bake_tones(g, light_top=0.06, seed=34, ao_dist=0.12)
    g = join_final(g, plain, "Duenenflitzer")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "mixamorig:Spine1")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("FLITZER", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)
