"""Baut aus dem statischen Meshy-Quallenflieger (Vorlage_Raw/Monster_Roh/Modelltests_v6) die Spiel-GLB.
Aufruf: blender -b -P tools/monsters/build_qualle.py -- <quallenflieger_statisch_roh_8arme.glb> <ausgabe.glb> [dreiecke]

Das Rohmodell hat acht statt der vier Fangarme der Vorlage (Fehlversuch von Meshy, nachgereicht zur Korrektur von Hand).
Blender-Achsen nach dem Import: Gesicht vorn (−Y), Schirm oben (+Z). Die acht Arme sind eigene, nicht mit dem Schirm
verbundene Netzteile und stehen im Kreis unter dem Schirm.

- jeden zweiten Arm entfernen: Es bleiben vier, gleichmäßig im Kreis; von vorn stehen sie wie in der Vorlage in vier
  Spalten nebeneinander. Weil die Arme eigene Netzteile sind, entsteht dabei kein Loch.
- Flächen verbinden, auf die Dreieckszahl verkleinern (mittlerer Gegner, Standard 7.000), Textur 1024,
  Ursprung mittig am Boden
- Skelett: Root → Body (Schirm) → je Arm drei Glieder vom Ansatz zur Spitze
- Fly (1,2 s, Schleife): schwebt auf und ab, der Schirm pulsiert (zieht sich zusammen und weitet sich), die Arme
  schwingen mit Verzögerung von oben nach unten nach
- Attack (1,0 s, Schleife): Schirm kippt zurück, Arme holen nach hinten aus und peitschen nach vorn
"""
import bpy, bmesh, sys, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion

args = sys.argv[sys.argv.index("--") + 1:]
src, out = args[0], args[1]
target = int(args[2]) if len(args) > 2 else 7000

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
scene = bpy.context.scene
body = [o for o in scene.objects if o.type == 'MESH'][0]
body.name = "Quallenflieger"
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(scene.objects):
    if o != body:
        bpy.data.objects.remove(o, do_unlink=True)
me = body.data


def components(n, edges):
    """zusammenhängende Teile über die Kanten (ohne scipy)"""
    parent = list(range(n))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    for a, b in edges:
        ra, rb = find(int(a)), find(int(b))
        if ra != rb:
            parent[ra] = rb
    return np.array([find(i) for i in range(n)])


def arm_parts():
    """Netzteile, die ganz in der unteren Hälfte liegen: die Fangarme. Gibt je Punkt die Nummer des Teils (sonst −1)
    und die Liste der Arme als (Winkel um die Mitte in Grad, 0 = vorn, Nummer) zurück."""
    V = np.array([v.co[:] for v in me.vertices])
    z0 = V[:, 2].min()
    H = V[:, 2].max() - z0
    cx, cy = (V[:, 0].min() + V[:, 0].max()) * 0.5, (V[:, 1].min() + V[:, 1].max()) * 0.5
    _, inv = np.unique(np.round(V / 0.0005).astype(np.int64), axis=0, return_inverse=True)
    inv = inv.ravel()
    E = np.array([e.vertices[:] for e in me.edges])
    lab = components(inv.max() + 1, inv[E])[inv]
    found = []
    for c in np.unique(lab):
        idx = np.nonzero(lab == c)[0]
        if len(idx) < 40 or V[idx, 2].max() > z0 + 0.62 * H:
            continue
        m = V[idx].mean(0)
        found.append((math.degrees(math.atan2(m[0] - cx, -(m[1] - cy))), int(c)))
    vlab = np.where(np.isin(lab, [c for _, c in found]), lab, -1)
    return vlab, sorted(found)


# --- vier der acht Arme entfernen -----------------------------------------------------------------
vlab, found = arm_parts()
print("ARME im Rohmodell", len(found), [round(a) for a, _ in found])
assert len(found) == 8, "erwartet werden acht Arme"
first = min(range(8), key=lambda i: abs(found[i][0]))          # der Arm, der am weitesten vorn steht, bleibt
keep = {found[i][1] for i in range(8) if (i - first) % 2 == 0}
drop = [i for i, c in enumerate(vlab) if c >= 0 and c not in keep]
bm = bmesh.new()
bm.from_mesh(me)
bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in drop], context='VERTS')
bm.to_mesh(me)
bm.free()
me.update()

# --- verbinden, verkleinern, Textur ---------------------------------------------------------------
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=1e-5, use_sharp_edge_from_normals=True)
bpy.ops.object.mode_set(mode='OBJECT')
if me.has_custom_normals:
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
me.use_auto_smooth = True
me.auto_smooth_angle = math.pi
tris = sum(len(p.vertices) - 2 for p in me.polygons)
if tris > target:
    # Punkte auf Nähten der Abwicklung schonen: Fallen dort Kanten zusammen, verzieht sich die Textur und es
    # entstehen dunkle Splitter. Gespart wird in den Flächen dazwischen.
    uv = me.uv_layers.active.data
    seen = {}
    seam = set()
    for lp in me.loops:
        key = (round(uv[lp.index].uv.x, 4), round(uv[lp.index].uv.y, 4))
        if seen.setdefault(lp.vertex_index, key) != key:
            seam.add(lp.vertex_index)
    free = body.vertex_groups.new(name="Frei")
    free.add([v.index for v in me.vertices if v.index not in seam], 1.0, 'REPLACE')
    dec = body.modifiers.new("Verkleinern", 'DECIMATE')
    dec.ratio = target / tris
    dec.use_collapse_triangulate = True
    dec.vertex_group = "Frei"
    dec.vertex_group_factor = 50.0
    bpy.ops.object.modifier_apply(modifier=dec.name)
    body.vertex_groups.remove(body.vertex_groups["Frei"])
    print("NAHTPUNKTE geschont", len(seam))
me = body.data
print("DREIECKE", tris, "->", sum(len(p.vertices) - 2 for p in me.polygons))
for img in bpy.data.images:
    if img.size[0] > 1024:
        img.scale(1024, 1024)
        img.pack()

V = np.array([v.co[:] for v in me.vertices])
off = np.array([(V[:, 0].min() + V[:, 0].max()) * 0.5, (V[:, 1].min() + V[:, 1].max()) * 0.5, V[:, 2].min()])
for v in me.vertices:
    v.co -= Vector(off.tolist())
me.update()
V = np.array([v.co[:] for v in me.vertices])
H = V[:, 2].max()
print("GROESSE", (V.max(0) - V.min(0)).round(3))

# --- Arme vermessen -------------------------------------------------------------------------------
vlab, found = arm_parts()
assert len(found) == 4, "nach dem Entfernen sollen vier Arme bleiben"
arms = {}
for k, (ang, c) in enumerate(found):
    idx = np.nonzero(vlab == c)[0]
    Q = V[idx]
    z1, z0 = Q[:, 2].max(), Q[:, 2].min()
    pts = []
    for j in range(4):
        z = z1 + (z0 - z1) * j / 3.0
        sel = Q[np.abs(Q[:, 2] - z) < 0.03]
        if len(sel) < 3:
            sel = Q[np.argsort(np.abs(Q[:, 2] - z))[:6]]
        p = sel.mean(0)
        p[2] = z
        pts.append(p)
    name = "Arm%d" % (k + 1)
    out_dir = Vector((pts[0][0], pts[0][1], 0.0))
    out_dir = out_dir.normalized() if out_dir.length > 1e-4 else Vector((1, 0, 0))
    arms[c] = {"name": name, "ang": ang, "pts": pts, "z0": z0, "z1": z1, "out": out_dir}
    print("ARM", name, "Winkel %.0f" % ang, "Ansatz", pts[0].round(2), "Spitze", pts[-1].round(2))
BELL = max(g["z1"] for g in arms.values())      # Höhe, bis zu der die Arme in den Schirm reichen

# --- Skelett --------------------------------------------------------------------------------------
bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm = bpy.context.object
arm.name = "Armature"
eb = arm.data.edit_bones
eb[0].name = "Root"
eb["Root"].head = (0, 0, 0)
eb["Root"].tail = (0, 0, 0.1)
bb = eb.new("Body")
bb.head = (0, 0, BELL)
bb.tail = (0, 0, H)
bb.parent = eb["Root"]
for g in arms.values():
    prev = None
    for k in range(3):
        b = eb.new("%s_%d" % (g["name"], k))
        b.head = Vector(g["pts"][k].tolist())
        b.tail = Vector(g["pts"][k + 1].tolist())
        b.parent = prev or bb
        if prev:
            b.use_connect = True
        prev = b
bpy.ops.object.mode_set(mode='OBJECT')


def smooth(a, b, x):
    k = min(1.0, max(0.0, (x - a) / (b - a)))
    return k * k * (3 - 2 * k)


groups = {"Body": body.vertex_groups.new(name="Body")}
for g in arms.values():
    for k in range(3):
        groups["%s_%d" % (g["name"], k)] = body.vertex_groups.new(name="%s_%d" % (g["name"], k))
for i in range(len(V)):
    c = vlab[i]
    if c not in arms:
        groups["Body"].add([i], 1.0, 'REPLACE')
        continue
    g = arms[c]
    u = min(1.0, max(0.0, (g["z1"] - V[i, 2]) / (g["z1"] - g["z0"]))) * 3.0
    w = [1 - smooth(0.6, 1.4, u), smooth(0.6, 1.4, u) * (1 - smooth(1.6, 2.4, u)), smooth(1.6, 2.4, u)]
    s = sum(w)
    for k in range(3):
        if w[k] > 0.001:
            groups["%s_%d" % (g["name"], k)].add([i], w[k] / s, 'REPLACE')
mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm
body.parent = arm

# --- Bewegungen -----------------------------------------------------------------------------------
pose = arm.pose


def reset():
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()


def rot(name, axis_, deg):
    pb = pose.bones[name]
    cur = arm.matrix_world @ pb.matrix
    q = Quaternion(Vector(axis_).normalized(), math.radians(deg))
    m = Matrix.Translation(cur.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cur.translation) @ cur
    pb.matrix = arm.matrix_world.inverted() @ m
    bpy.context.view_layer.update()


def move(name, offset):
    pb = pose.bones[name]
    cur = arm.matrix_world @ pb.matrix
    pb.matrix = arm.matrix_world.inverted() @ (Matrix.Translation(Vector(offset)) @ cur)
    bpy.context.view_layer.update()


def tentacle(g, spread, lash, lag=0.0):
    """spread: Grad nach außen (+) bzw. zur Mitte (−); lash: Grad nach vorn (−Y, +) bzw. hinten (−).
    lag: je Glied wächst der Ausschlag (die Spitze schwingt weiter aus)"""
    tang = Vector((0, 0, 1)).cross(g["out"])      # Drehung um diese Achse hebt die Spitze nach außen
    for k in range(3):
        b = "%s_%d" % (g["name"], k)
        rot(b, tang, -spread * (0.5 + lag * k))
        rot(b, (1, 0, 0), -lash * (0.5 + 0.25 * k))


def keyall(frame):
    for pb in pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)
        pb.keyframe_insert("scale", frame=frame)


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


def fly(t):
    def f():
        w = 2 * math.pi * t
        move("Root", (0, 0, 0.04 * H * math.sin(w)))
        # Schirm pulsiert: zieht sich zusammen (schmaler, höher) und weitet sich wieder
        p = math.sin(w + 1.1)
        pose.bones["Body"].scale = (1.0 + 0.05 * p, 1.0 - 0.06 * p, 1.0 + 0.05 * p)   # Knochenachse y = Höhe
        bpy.context.view_layer.update()
        rot("Body", (1, 0, 0), 2.0 * math.sin(w + 0.5))
        for g in arms.values():
            ph = w + 0.6 + math.radians(g["ang"]) * 0.25
            for k in range(3):
                b = "%s_%d" % (g["name"], k)
                tang = Vector((0, 0, 1)).cross(g["out"])
                rot(b, tang, -(9.0 + 4.0 * k) * math.sin(ph - 0.7 * k))
                rot(b, g["out"], 4.0 * math.sin(ph * 1.0 + 1.5 - 0.5 * k))
    return f


make("Fly", [(i, fly(i / 36.0)) for i in range(37)])


def attack(t):
    def f():
        # 0 → 0,4 ausholen (Schirm kippt zurück, Arme nach hinten), 0,4 → 0,55 nach vorn peitschen, dann zurück
        if t < 0.4:
            k = smooth(0.0, 1.0, t / 0.4)
            lash, spread, tilt, push = -24 * k, 8 * k, -9 * k, 0.03 * k
        elif t < 0.55:
            k = (t - 0.4) / 0.15
            lash, spread, tilt, push = -24 + 64 * k, 8 - 14 * k, -9 + 21 * k, 0.03 - 0.11 * k
        else:
            k = smooth(0.0, 1.0, (t - 0.55) / 0.45)
            lash, spread, tilt, push = 40 * (1 - k), -6 * (1 - k), 12 * (1 - k), -0.08 * (1 - k)
        move("Root", (0, push * H, 0))
        rot("Body", (1, 0, 0), -tilt)
        for g in arms.values():
            tentacle(g, spread, lash, 0.25)
    return f


make("Attack", [(int(round(i * 3.0)), attack(i / 10.0)) for i in range(11)])

arm.animation_data.action = None
reset()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
