"""Baut aus dem Meshy-Rohmodell der Giftkröte (Boss, Vorlage_Raw/Monster_Roh/Modelltests_v7) die Spiel-GLB.
Aufruf: blender -b -P build_giftkroete.py -- <gift_kroete_statisch_roh.glb> <ausgabe.glb> [dreiecke]

Das Rohmodell ist statisch (kein Skelett). Nach dem Übernehmen der Knotenlage: Kröte schaut nach −Y, oben +Z,
linke Seite −X. Vier Beine:
- Hinterbeine (dicker Schenkel an der Seite, langer Fuß flach nach vorn) sind eigene Netzteile,
- Vorderbeine hängen am Körpernetz (vorn unten, seitlich der Mitte, Hand flach auf dem Boden).
Augen, Pilze und Flecken sind eigene Netzteile und bewegen sich starr mit dem Körper (oder dem Kopf).

- auf 14.000 Dreiecke verkleinern (Boss-Budget, docs/MONSTER_EINBAU.md), Texturen 1024
- Ursprung unter dem Körper auf den Boden
- Skelett: Root → Body → Head, Vorderbeine Arm/Hand, Hinterbeine Schenkel/Fuß
- Walk (0,8 s, Schleife): schwerer Krötensprung: ducken, abstoßen (Hinterfüße strecken sich nach hinten,
  Vorderbeine greifen nach vorn), landen mit leichtem Plattdrücken
- Attack (0,9 s, Schleife): bläht sich giftig auf, wirft sich dann bauchvoran nach vorn
"""
import bpy, sys, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion

args = [a for a in sys.argv[sys.argv.index('--') + 1:]] if '--' in sys.argv else sys.argv[1:]
args = [a for a in args if not a.endswith('.py')]
src, out = args[0], args[1]
TARGET = int(args[2]) if len(args) > 2 else 14000

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
scene = bpy.context.scene
body = [o for o in scene.objects if o.type == 'MESH'][0]
body.name = "Giftkroete"
me = body.data
# Das Rohmodell hängt an einem gedrehten Knoten: Lage fest ins Netz übernehmen
mw = body.matrix_world.copy()
body.parent = None
me.transform(mw)
body.matrix_world = Matrix.Identity(4)
for o in [o for o in scene.objects if o.type == 'EMPTY']:
    bpy.data.objects.remove(o)
# Nahtpunkte verbinden (Textur-Nähte bleiben als Nähte erhalten, das Netz hängt aber zusammen); harte Kanten
# (Kristallflächen) werden dabei als solche markiert, wie beim Borkenkäfer
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=1e-5, use_sharp_edge_from_normals=True)
bpy.ops.object.mode_set(mode='OBJECT')
if me.has_custom_normals:
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
me.use_auto_smooth = True
me.auto_smooth_angle = math.pi

zmin = min(v.co.z for v in me.vertices)
for v in me.vertices:
    v.co.z -= zmin
me.update()
V = np.array([v.co[:] for v in me.vertices])
nv = len(V)

# --- Netzteile (Punkte an derselben Stelle gelten als verbunden: Textur-Nähte) ---------------
key = np.round(V / 0.0005).astype(np.int64)
_, weld = np.unique(key, axis=0, return_inverse=True)
weld = weld.ravel()
E = np.array([e.vertices[:] for e in me.edges])
EW = weld[E]
lab = np.arange(weld.max() + 1)
while True:
    m = np.minimum(lab[EW[:, 0]], lab[EW[:, 1]])
    new = lab.copy()
    np.minimum.at(new, EW[:, 0], m)
    np.minimum.at(new, EW[:, 1], m)
    new = new[new]
    if np.array_equal(new, lab):
        break
    lab = new
isl = lab[weld]
ids, counts = np.unique(isl, return_counts=True)
main = ids[np.argmax(counts)]
inmain = isl == main

part = np.full(nv, "", dtype=object)   # "HL"/"HR" Hinterbein, "AL"/"AR" Vorderbein, sonst Körper/Kopf
for k in ids:
    sel = isl == k
    P = V[sel]
    if k != main and P[:, 2].min() < 0.02 and abs(P[:, 0].mean()) > 0.25:
        part[sel] = "HL" if P[:, 0].mean() < 0 else "HR"
arm = inmain & (V[:, 1] < -0.2) & (np.abs(V[:, 0]) > 0.08) & (V[:, 2] < 0.22)
part[arm & (V[:, 0] < 0)] = "AL"
part[arm & (V[:, 0] > 0)] = "AR"

# Teile vor dem Verkleinern als Gruppen merken (danach liegen Nahtpunkte nicht mehr übereinander)
PARTS = ["AL", "AR", "HL", "HR"]
for nm in PARTS + ["main"]:
    g = body.vertex_groups.new(name="P_" + nm)
    sel = np.nonzero(inmain if nm == "main" else (part == nm))[0]
    g.add([int(i) for i in sel], 1.0, 'REPLACE')
# auch die starren Netzteile merken: sie bekommen am Ende einheitliche Gewichte
iso = body.vertex_groups.new(name="ISL_ID")
for k in ids:
    if k == main:
        continue
    sel = np.nonzero(isl == k)[0]
    iso.add([int(i) for i in sel], float(k + 1) / float(weld.max() + 2), 'REPLACE')

# Verkleinern, Textur 1024. Kleine Teile (Pilze, Augen, Flecken) und die flachen Zehen und Finger bleiben
# unverändert: verkleinert zerfielen die dünnen Pilzhüte und Zehen in Fransen
# Textur-Nähte schonen (wie beim Borkenkäfer): Punkte mit mehreren Texturkoordinaten werden nicht verkleinert,
# sonst verschieben sich die Nähte gegeneinander und Zehen, Schenkel und Kristalle franzen aus
uvd = me.uv_layers.active.data
seen, seam = {}, set()
for lp in me.loops:
    k2 = (round(uvd[lp.index].uv.x, 4), round(uvd[lp.index].uv.y, 4))
    if seen.setdefault(lp.vertex_index, k2) != k2:
        seam.add(lp.vertex_index)
print("NAHTPUNKTE geschont", len(seam))
keep = body.vertex_groups.new(name="DEC")
big = inmain | (part != "")
keep.add([int(i) for i in np.nonzero(big)[0] if int(i) not in seam], 1.0, 'REPLACE')
tris = sum(len(p.vertices) - 2 for p in me.polygons)
bpy.context.view_layer.objects.active = body
body.select_set(True)
dec = body.modifiers.new("Verkleinern", 'DECIMATE')
dec.use_collapse_triangulate = True
dec.vertex_group = "DEC"
dec.vertex_group_factor = 50.0


def tri_count():
    ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    m = ev.to_mesh()
    n = sum(len(p.vertices) - 2 for p in m.polygons)
    ev.to_mesh_clear()
    return n


lo_r, hi_r = 0.0, 1.0     # Verhältnis suchen, bei dem insgesamt TARGET Dreiecke bleiben (die Gruppe bremst das Verkleinern)
for _ in range(14):
    dec.ratio = 0.5 * (lo_r + hi_r)
    if tri_count() > TARGET:
        hi_r = dec.ratio
    else:
        lo_r = dec.ratio
dec.ratio = lo_r
bpy.ops.object.modifier_apply(modifier=dec.name)
me = body.data
print("DREIECKE", tris, "->", sum(len(p.vertices) - 2 for p in me.polygons))
for img in bpy.data.images:
    if img.size[0] > 1024:
        img.scale(1024, 1024)
        img.pack()

V = np.array([v.co[:] for v in me.vertices])
nv = len(V)
part = np.full(nv, "", dtype=object)
inmain = np.zeros(nv, bool)
islid = np.zeros(nv)
gname = {g.index: g.name for g in body.vertex_groups}
for v in me.vertices:
    best, bw = "", 0.5
    for g in v.groups:
        nm = gname[g.group]
        if nm == "P_main":
            inmain[v.index] = g.weight > 0.5
        elif nm == "ISL_ID":
            islid[v.index] = g.weight
        elif nm.startswith("P_") and g.weight > bw:
            best, bw = nm[2:], g.weight
    part[v.index] = best
for g in list(body.vertex_groups):
    body.vertex_groups.remove(g)
E = np.array([e.vertices[:] for e in me.edges])
key = np.round(V / 0.0005).astype(np.int64)
_, weld = np.unique(key, axis=0, return_inverse=True)
weld = weld.ravel()
print("TEILE", {n: int((part == n).sum()) for n in PARTS}, "Körpernetz", int(inmain.sum()))


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0.0, 1.0)
    return k * k * (3 - 2 * k)


# --- Skelett ---------------------------------------------------------------------------------
geo = {}
for n in ("AL", "AR"):
    P = V[part == n]
    s = 1 if n == "AR" else -1
    hand = P[P[:, 1] < -0.33]
    wrist = np.array([hand[:, 0].mean(), -0.33, 0.05])
    tip = np.array([hand[:, 0].mean(), hand[:, 1].min() + 0.02, 0.01])
    shoulder = np.array([s * 0.2, -0.17, 0.21])
    geo[n] = (shoulder, wrist, tip)
for n in ("HL", "HR"):
    P = V[part == n]
    s = 1 if n == "HR" else -1
    thigh = P[P[:, 2] > 0.08]
    hip = np.array([s * 0.28, thigh[:, 1].mean(), thigh[:, 2].max() - 0.05])
    ankle = np.array([np.median(thigh[:, 0]), thigh[:, 1].max() - 0.02, 0.04])
    foot = P[P[:, 2] < 0.05]
    tip = np.array([foot[foot[:, 1] < foot[:, 1].min() + 0.04][:, 0].mean(), foot[:, 1].min() + 0.02, 0.01])
    geo[n] = (hip, ankle, tip)
for n, (a, b, c) in geo.items():
    print("BEIN", n, a.round(3), b.round(3), c.round(3))

bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm_ob = bpy.context.object
arm_ob.name = "Armature"
eb = arm_ob.data.edit_bones
eb[0].name = "Root"
eb["Root"].head = (0, 0, 0)
eb["Root"].tail = (0, 0, 0.08)
bb = eb.new("Body")
bb.head = (0, 0.12, 0.22)
bb.tail = (0, -0.1, 0.22)
bb.parent = eb["Root"]
hb = eb.new("Head")
hb.head = (0, -0.05, 0.36)
hb.tail = (0, -0.3, 0.36)
hb.parent = bb
BONES = {"AL": ("ArmL", "HandL"), "AR": ("ArmR", "HandR"), "HL": ("ThighL", "FootL"), "HR": ("ThighR", "FootR")}
for n, (a, b, c) in geo.items():
    up = eb.new(BONES[n][0])
    up.head = Vector(a.tolist())
    up.tail = Vector(b.tolist())
    up.parent = bb
    lo = eb.new(BONES[n][1])
    lo.head = Vector(b.tolist())
    lo.tail = Vector(c.tolist())
    lo.parent = up
    lo.use_connect = True
bpy.ops.object.mode_set(mode='OBJECT')

# --- Gewichte --------------------------------------------------------------------------------
names = ["Body", "Head"] + [b for n in BONES for b in BONES[n]]
col = {nm: i for i, nm in enumerate(names)}
Wt = np.zeros((nv, len(names)))
# Kopf: vorn oben (Augen, Maul) – Körper: alles andere
head = smooth(0.0, -0.14, V[:, 1]) * smooth(0.22, 0.32, V[:, 2])
Wt[:, col["Head"]] = head
Wt[:, col["Body"]] = 1 - head
for n in ("AL", "AR"):
    sel = part == n
    on = smooth(-0.2, -0.27, V[sel, 1]) * (1 - smooth(0.16, 0.22, V[sel, 2]))   # weicher Übergang zum Bauch
    hand = smooth(-0.3, -0.36, V[sel, 1])
    Wt[sel] = 0
    Wt[sel, col[BONES[n][0]]] = on * (1 - hand)
    Wt[sel, col[BONES[n][1]]] = on * hand
    Wt[sel, col["Body"]] = 1 - on
for n in ("HL", "HR"):
    sel = part == n
    footw = smooth(0.075, 0.04, V[sel, 2]) * smooth(geo[n][1][1] + 0.02, geo[n][1][1] - 0.06, V[sel, 1])
    Wt[sel] = 0
    Wt[sel, col[BONES[n][0]]] = 1 - footw
    Wt[sel, col[BONES[n][1]]] = footw

# Glätten im Körpernetz
deg = np.bincount(E.ravel(), minlength=nv).astype(float)[:, None]
soft = inmain[:, None]
for _ in range(8):
    acc0 = np.zeros((weld.max() + 1, Wt.shape[1]))
    np.add.at(acc0, weld, Wt)
    Wt = (acc0 / np.bincount(weld)[:, None])[weld]
    nb = np.zeros_like(Wt)
    np.add.at(nb, E[:, 0], Wt[E[:, 1]])
    np.add.at(nb, E[:, 1], Wt[E[:, 0]])
    Wt = np.where(soft, 0.5 * Wt + 0.5 * nb / np.maximum(deg, 1.0), Wt)
# kleine Netzteile (Augen, Pilze, Flecken) starr: einheitliches Gewicht je Teil
for k in np.unique(islid[(islid > 0) & (part == "")]):
    sel = (islid == k) & (part == "")
    Wt[sel] = Wt[sel].mean(0)
acc = np.zeros((weld.max() + 1, Wt.shape[1]))
np.add.at(acc, weld, Wt)
Wt = (acc / np.bincount(weld)[:, None])[weld]
Wt /= np.maximum(Wt.sum(1, keepdims=True), 1e-6)
for gi, name in enumerate(names):
    g = body.vertex_groups.new(name=name)
    for vi in np.nonzero(Wt[:, gi] > 0.001)[0]:
        g.add([int(vi)], float(Wt[vi, gi]), 'REPLACE')

mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm_ob
body.parent = arm_ob

# --- Bewegungen ------------------------------------------------------------------------------
pose = arm_ob.pose


def reset():
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()


def rot(name, axis_, deg_):
    """Knochen um eine Weltachse durch seinen Kopf drehen (Kinder drehen mit)."""
    pb = pose.bones[name]
    cur = arm_ob.matrix_world @ pb.matrix
    q = Quaternion(Vector(axis_).normalized(), math.radians(deg_))
    m = Matrix.Translation(cur.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cur.translation) @ cur
    pb.matrix = arm_ob.matrix_world.inverted() @ m
    bpy.context.view_layer.update()


def move(name, offset):
    pb = pose.bones[name]
    cur = arm_ob.matrix_world @ pb.matrix
    pb.matrix = arm_ob.matrix_world.inverted() @ (Matrix.Translation(Vector(offset)) @ cur)
    bpy.context.view_layer.update()


def squash(k):
    """Körper breiter und flacher (k > 0) oder schmaler und höher (k < 0), Volumen bleibt etwa gleich.
    Knochen „Body“ zeigt nach −Y: lokale y-Achse = Länge, x = Breite, z = Höhe."""
    pose.bones["Body"].scale = (1 + k, 1 + 0.5 * k, 1 - k)
    bpy.context.view_layer.update()


def keyall(frame):
    for pb in pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)
        pb.keyframe_insert("scale", frame=frame)


scene.render.fps = 30
arm_ob.animation_data_create()


def make(name, frames):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm_ob.animation_data.action = act
    for f, fn in frames:
        reset()
        fn()
        keyall(f)


def ease(x):
    x = min(1.0, max(0.0, x))
    return x * x * (3 - 2 * x)


X = (1, 0, 0)


def hop(t):
    def f():
        # 0–0,25 ducken · 0,25–0,6 in der Luft (Bogen) · 0,6–0,75 landen und plattdrücken · bis 1 aufrichten
        if t < 0.25:
            k = ease(t / 0.25)
            up, pitch, sq, push, reach = 0.0, 4 * k, 0.06 * k, 0.0, 0.0
        elif t < 0.6:
            p = (t - 0.25) / 0.35
            up = 0.1 * math.sin(math.pi * p)
            pitch = 4 - 12 * math.sin(math.pi * p) + 4 * p
            sq = 0.06 - 0.12 * math.sin(math.pi * min(1.0, p * 1.6)) if p < 0.62 else -0.0
            push = math.sin(math.pi * min(1.0, p * 1.4))
            reach = math.sin(math.pi * p)
        elif t < 0.75:
            k = (t - 0.6) / 0.15
            up, pitch, sq, push, reach = 0.0, 8 * math.sin(math.pi * k) * 0.5, 0.09 * math.sin(math.pi * k), 0.0, 0.0
        else:
            k = ease((t - 0.75) / 0.25)
            up, pitch, sq, push, reach = 0.0, 0.0, 0.0, 0.0, 0.0
        squash(sq)
        move("Root", (0, 0, up))
        rot("Body", X, pitch)
        rot("Head", X, -pitch * 0.5)
        for s, th, ft in (("L", "ThighL", "FootL"), ("R", "ThighR", "FootR")):
            # abstoßen: Schenkel nach hinten unten, Fuß streckt sich nach hinten
            rot(th, X, -28 * push)
            rot(ft, X, 55 * push)
        for hn, an in (("HandL", "ArmL"), ("HandR", "ArmR")):
            rot(an, X, -22 * reach)
            rot(hn, X, 18 * reach)
    return f


make("Walk", [(i, hop(i / 24.0)) for i in range(25)])


def attack(t):
    def f():
        # 0–0,4 aufblähen (giftig, lehnt sich zurück) · 0,4–0,55 bauchvoran nach vorn werfen · zurück
        if t < 0.4:
            k = ease(t / 0.4)
            puff, pitch, lunge, up = 0.14 * k, -10 * k, 0.0, 0.02 * k
        elif t < 0.55:
            k = (t - 0.4) / 0.15
            puff, pitch, lunge, up = 0.14 - 0.2 * k, -10 + 26 * k, -0.1 * k, 0.02 * (1 - k)
        else:
            k = ease((t - 0.55) / 0.45)
            puff, pitch, lunge, up = -0.06 * (1 - k), 16 * (1 - k), -0.1 * (1 - k), 0.0
        b = pose.bones["Body"]
        b.scale = (1 + puff, 1 + puff, 1 + puff) if puff >= 0 else (1 - puff, 1 - 0.5 * puff, 1 + puff)
        bpy.context.view_layer.update()
        move("Root", (0, lunge, up))
        rot("Body", X, pitch)
        rot("Head", X, -0.3 * pitch)
        for an in ("ArmL", "ArmR"):
            rot(an, X, -0.8 * max(0.0, -pitch))
    return f


make("Attack", [(int(round(i * 2.7)), attack(i / 10.0)) for i in range(11)])

arm_ob.animation_data.action = None
reset()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
