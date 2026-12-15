"""Baut aus dem Meshy-Rohmodell des Kristallkäfers (Boss, Vorlage_Raw/Monster_Roh/Modelltests_v7) die Spiel-GLB.
Aufruf: blender -b -P run_bpy.py -- build_kristallkaefer.py <kristall_kaefer_statisch_roh.glb> <ausgabe.glb> [dreiecke]
(oder: python3 build_kristallkaefer.py …, wenn bpy als Paket installiert ist)

Das Rohmodell ist statisch (kein Skelett). Blender-Achsen nach dem Import: Käfer schaut nach −Y, Kristalle oben (+Z),
linke Seite −X. Sechs Beine, alle zur Seite und nach vorn gespreizt (keins zeigt nach hinten):
- F (vorn, neben dem Kopf) und B (hinten, quer zur Seite) sind eigene Netzteile im Rohmodell,
- M (Mitte, schräg nach vorn) hängen am Körpernetz und werden über Winkel und Abstand zur Mitte erkannt.
Kristalle, Augen und Zangen sind ebenfalls eigene Netzteile: Kristalle sitzen fest auf dem Panzer, alles vor dem
Panzer gehört zum Kopf.

- auf 14.000 Dreiecke verkleinern (Boss-Budget, docs/MONSTER_EINBAU.md), Texturen 1024
- Ursprung zwischen den Füßen auf den Boden
- Skelett: Root → Body → Head, je Bein Hüfte (bis zum Knie) und Unterschenkel (bis zum Fuß)
- Walk (0,8 s, Schleife): Dreifuß-Gang, abwechselnd vorn links/Mitte rechts/hinten links und die anderen drei
- Attack (0,9 s, Schleife): bäumt sich vorn auf (Kopf hoch, Vorderbeine zur Seite), schnappt nach vorn unten zu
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
body.name = "Kristallkaefer"
me = body.data
# Das Rohmodell hängt an einem gedrehten Knoten: Lage fest ins Netz übernehmen, danach gelten die Achsen oben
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

# Ursprung auf den Boden (alle Maße unten in Bodenhöhe: z = 0 unter den Füßen)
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

LEGS = ["FL", "ML", "BL", "FR", "MR", "BR"]
part = np.full(nv, "", dtype=object)   # Bein-Name, "Head" oder "" (Körper)
for k in ids:
    sel = isl == k
    if k == main:
        continue
    P = V[sel]
    c = P.mean(0)
    if P[:, 2].max() < 0.21 and abs(c[0]) > 0.15:          # niedrig und seitlich: Bein (Netzteil)
        side = "L" if c[0] < 0 else "R"
        part[sel] = ("B" if c[1] > -0.15 else "F") + side
    elif c[1] < -0.22:                                      # vor dem Panzer: Augen, Zangen, Stirnkristall
        part[sel] = "Head"
print("NETZTEILE", len(ids), {n: int((part == n).sum()) for n in LEGS + ["Head"]})

# Mittelbeine im Körpernetz: schräg nach vorn (Winkel um die Mitte), außerhalb des Bauchs, unten
ang = np.degrees(np.arctan2(V[:, 1], V[:, 0]))
rad = np.hypot(V[:, 0], V[:, 1])
inmain = isl == main
for n, (lo, hi) in {"ML": (-168, -132), "MR": (-48, -12)}.items():
    sel = inmain & (ang > lo) & (ang < hi) & (rad > 0.27) & (V[:, 2] < 0.23)
    part[sel] = n


# Teile vor dem Verkleinern als Gruppen merken: danach liegen die Punkte an den Textur-Nähten nicht mehr
# übereinander, die Netzteile ließen sich nicht mehr sauber erkennen
for nm in LEGS + ["Head", "main"]:
    g = body.vertex_groups.new(name="P_" + nm)
    sel = np.nonzero(inmain if nm == "main" else (part == nm))[0]
    if len(sel):
        g.add([int(i) for i in sel], 1.0, 'REPLACE')

# Verkleinern, Textur 1024
# Textur-Nähte schonen (wie beim Borkenkäfer): Punkte mit mehreren Texturkoordinaten werden nicht verkleinert,
# sonst verschieben sich die Nähte gegeneinander und Zehen, Schenkel und Kristalle franzen aus
uvd = me.uv_layers.active.data
seen, seam = {}, set()
for lp in me.loops:
    k2 = (round(uvd[lp.index].uv.x, 4), round(uvd[lp.index].uv.y, 4))
    if seen.setdefault(lp.vertex_index, k2) != k2:
        seam.add(lp.vertex_index)
print("NAHTPUNKTE geschont", len(seam))
free = body.vertex_groups.new(name="DEC")
free.add([v.index for v in me.vertices if v.index not in seam], 1.0, 'REPLACE')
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


lo_r, hi_r = 0.0, 1.0     # Verhältnis suchen, bei dem insgesamt TARGET Dreiecke bleiben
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

me = body.data
V = np.array([v.co[:] for v in me.vertices])
nv = len(V)
part = np.full(nv, "", dtype=object)
inmain = np.zeros(nv, bool)
gi = {g.index: (g.name[2:] if g.name.startswith("P_") else "") for g in body.vertex_groups}
for v in me.vertices:
    best, bw = "", 0.5
    for g in v.groups:
        nm = gi[g.group]
        if nm == "main":
            inmain[v.index] = g.weight > 0.5
        elif nm and g.weight > bw:
            best, bw = nm, g.weight
    part[v.index] = best
for g in list(body.vertex_groups):
    body.vertex_groups.remove(g)
ang = np.degrees(np.arctan2(V[:, 1], V[:, 0]))
rad = np.hypot(V[:, 0], V[:, 1])
E = np.array([e.vertices[:] for e in me.edges])
key = np.round(V / 0.0005).astype(np.int64)
_, weld = np.unique(key, axis=0, return_inverse=True)
weld = weld.ravel()
print("TEILE", {n: int((part == n).sum()) for n in LEGS + ["Head"]}, "Körpernetz", int(inmain.sum()))

# --- Skelett ---------------------------------------------------------------------------------
geo = {}
for n in LEGS:
    P = V[part == n]
    if n in ("ML", "MR"):
        P = P[np.hypot(P[:, 0], P[:, 1]) > 0.3]     # Achse nur aus dem frei liegenden Teil
    c = P.mean(0)
    u, s, vt = np.linalg.svd(P - c, full_matrices=False)
    d = vt[0]
    if np.dot(d, np.array([c[0], c[1], 0.0])) < 0:
        d = -d
    t = (P - c) @ d
    t0, t1 = t.min(), t.max()
    root = c + t0 * d
    tip_pts = P[t > t1 - 0.03]
    tip = tip_pts.mean(0)
    tip[2] = max(0.01, tip_pts[:, 2].min())
    mid = P[np.abs(t - (t0 + 0.5 * (t1 - t0))) < 0.03]
    knee = mid.mean(0)
    knee[2] = np.percentile(mid[:, 2], 70)
    geo[n] = {"root": root, "knee": knee, "tip": tip, "d": d}
    print("BEIN", n, "Hüfte", root.round(3), "Knie", knee.round(3), "Fuß", tip.round(3))

bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm = bpy.context.object
arm.name = "Armature"
eb = arm.data.edit_bones
eb[0].name = "Root"
eb["Root"].head = (0, 0, 0)
eb["Root"].tail = (0, 0, 0.08)
bb = eb.new("Body")
bb.head = (0, 0.15, 0.2)
bb.tail = (0, -0.1, 0.2)
bb.parent = eb["Root"]
hb = eb.new("Head")
hb.head = (0, -0.16, 0.18)
hb.tail = (0, -0.42, 0.15)
hb.parent = bb
for n, g in geo.items():
    up = eb.new("Leg%s_Up" % n)
    up.head = Vector(g["root"].tolist())
    up.tail = Vector(g["knee"].tolist())
    up.parent = bb
    lo = eb.new("Leg%s_Lo" % n)
    lo.head = Vector(g["knee"].tolist())
    lo.tail = Vector(g["tip"].tolist())
    lo.parent = up
    lo.use_connect = True
bpy.ops.object.mode_set(mode='OBJECT')

# --- Gewichte --------------------------------------------------------------------------------
names = ["Body", "Head"] + ["Leg%s_%s" % (n, p) for n in LEGS for p in ("Up", "Lo")]
col = {nm: i for i, nm in enumerate(names)}


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0.0, 1.0)
    return k * k * (3 - 2 * k)


Wt = np.zeros((nv, len(names)))
for n in LEGS:
    sel = part == n
    g = geo[n]
    seg = g["tip"] - g["root"]
    knee_t = float(np.dot(g["knee"] - g["root"], seg) / np.dot(seg, seg))
    tt = (V[sel] - g["root"]) @ seg / np.dot(seg, seg)
    lo = smooth(knee_t - 0.1, knee_t + 0.1, tt)
    on_leg = smooth(0.28, 0.33, rad[sel]) if n in ("ML", "MR") else np.ones(sel.sum())   # weicher Übergang am Bauch
    Wt[sel, col["Leg%s_Up" % n]] = on_leg * (1 - lo)
    Wt[sel, col["Leg%s_Lo" % n]] = on_leg * lo
    Wt[sel, col["Body"]] = 1 - on_leg
sel = part == "Head"
Wt[sel, col["Head"]] = 1.0
rest = part == ""
# Kopf im Körpernetz: vor dem Panzer, zwischen den Vorderbeinen
head = smooth(-0.15, -0.22, V[rest, 1]) * (1 - smooth(0.2, 0.26, np.abs(V[rest, 0])))
head[~inmain[rest]] = 0.0     # Kristalle auf dem Panzer bleiben am Körper
Wt[rest, col["Head"]] = head
Wt[rest, col["Body"]] = 1 - head

# Glätten nur im Körpernetz (eigene Netzteile bleiben starr an ihrem Knochen)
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
acc = np.zeros((weld.max() + 1, Wt.shape[1]))
np.add.at(acc, weld, Wt)
Wt = (acc / np.bincount(weld)[:, None])[weld]
Wt /= np.maximum(Wt.sum(1, keepdims=True), 1e-6)
for gi, name in enumerate(names):
    g = body.vertex_groups.new(name=name)
    for vi in np.nonzero(Wt[:, gi] > 0.001)[0]:
        g.add([int(vi)], float(Wt[vi, gi]), 'REPLACE')

mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm
body.parent = arm

# --- Bewegungen ------------------------------------------------------------------------------
pose = arm.pose


def reset():
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
    bpy.context.view_layer.update()


def rot(name, axis_, deg_):
    """Knochen um eine Weltachse durch seinen Kopf drehen (Kinder drehen mit)."""
    pb = pose.bones[name]
    cur = arm.matrix_world @ pb.matrix
    q = Quaternion(Vector(axis_).normalized(), math.radians(deg_))
    m = Matrix.Translation(cur.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cur.translation) @ cur
    pb.matrix = arm.matrix_world.inverted() @ m
    bpy.context.view_layer.update()


def move(name, offset):
    pb = pose.bones[name]
    cur = arm.matrix_world @ pb.matrix
    pb.matrix = arm.matrix_world.inverted() @ (Matrix.Translation(Vector(offset)) @ cur)
    bpy.context.view_layer.update()


def leg(n, swing, lift, bend=None):
    """swing: Grad nach vorn (+) / hinten (−) um die Hochachse; lift: Grad Fuß nach oben;
    bend: Unterschenkel zusätzlich (Standard: hält den Fuß beim Heben etwas unter dem Knie)"""
    g = geo[n]
    left = g["d"][0] < 0
    rot("Leg%s_Up" % n, (0, 0, 1), swing if left else -swing)
    d = Vector((float(g["d"][0]), float(g["d"][1]), 0.0)).normalized()
    ax = d.cross(Vector((0, 0, 1)))
    rot("Leg%s_Up" % n, ax, lift)
    rot("Leg%s_Lo" % n, ax, -lift * 0.4 if bend is None else bend)


def keyall(frame):
    for pb in pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)


scene.render.fps = 30
arm.animation_data_create()


def make(name, frames):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    for f, fn in frames:
        reset()
        fn()
        keyall(f)


TRIPOD_A = ["FL", "MR", "BL"]
SWING = 12.0
LIFT = 20.0


def gait(p, lift=LIFT):
    """Bein im Dreifuß-Gang zum Zeitpunkt p (0..1): (swing, lift). Vor und zurück als weiche Schwingung;
    gehoben wird nur, solange das Bein nach vorn schwingt (sin²: weiches Abheben und Aufsetzen)."""
    sw = -SWING * math.cos(2 * math.pi * p)
    s = math.sin(2 * math.pi * p)
    return sw, lift * s * s if s > 0 else 0.0


def walk(t):
    def f():
        for n in LEGS:
            p = (t + (0.0 if n in TRIPOD_A else 0.5)) % 1.0
            sw, li = gait(p)
            leg(n, sw, li)
        move("Body", (0, 0, 0.004 * (1 + math.cos(4 * math.pi * t)) * 0.5))
        rot("Body", (0, 1, 0), 1.5 * math.sin(2 * math.pi * t))   # schweres Wiegen unter der Kristalllast
        rot("Head", (1, 0, 0), 2.5 * math.sin(4 * math.pi * t))
    return f


make("Walk", [(i, walk(i / 24.0)) for i in range(25)])


def attack(t):
    def f():
        # 0 → 0,4 aufbäumen, 0,4 → 0,55 nach vorn unten zuschnappen, zurück
        if t < 0.4:
            k = t / 0.4
            k = k * k * (3 - 2 * k)
            pitch, head, front, lunge = -14 * k, -14 * k, 1.0 * k, 0.0
        elif t < 0.55:
            k = (t - 0.4) / 0.15
            pitch, head, front, lunge = -14 + 22 * k, -14 + 34 * k, 1.0 - 1.3 * k, -0.08 * k
        else:
            k = (t - 0.55) / 0.45
            k = k * k * (3 - 2 * k)
            pitch, head, front, lunge = 8 * (1 - k), 20 * (1 - k), -0.3 * (1 - k), -0.08 * (1 - k)
        move("Root", (0, lunge, 0))
        rot("Body", (1, 0, 0), pitch)
        rot("Head", (1, 0, 0), head)
        for n in ("FL", "FR"):
            leg(n, -16 * front, 18 * max(0.0, front))
        for n in ("ML", "MR", "BL", "BR"):
            leg(n, 0.0, 0.0, -pitch * 0.3)
    return f


make("Attack", [(int(round(i * 2.7)), attack(i / 10.0)) for i in range(11)])

arm.animation_data.action = None
reset()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
