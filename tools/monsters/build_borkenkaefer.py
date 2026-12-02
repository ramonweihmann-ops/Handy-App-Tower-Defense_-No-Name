"""Baut aus dem statischen Meshy-Borkenkäfer (Vorlage_Raw/Monster_Roh/Modelltests_v5, zweiter Versuch mit sechs
Beinen) die Spiel-GLB.
Aufruf: blender -b -P tools/monsters/build_borkenkaefer.py -- <borkenkaefer_statisch_roh.glb> <ausgabe.glb> [dreiecke]

Das Rohmodell ist aus der Draufsicht entstanden: Der Körper ist um etwa 48° nach vorn gekippt (Kopf unten, Hinterteil
oben), die Beine stehen steif ab (vorn nach unten, Mitte zur Seite, hinten nach oben). Blender-Achsen nach dem Import:
Gesicht vorn (−Y), oben +Z. Körper, Moospolster und die sechs Beine sind eigene, nicht verbundene Netzteile.

- Körper aufrichten: so drehen, dass die sechs Hüften auf einer Höhe liegen (TILT Grad Neigung nach vorn bleiben,
  damit man von schräg oben das Gesicht sieht)
- Beine neu stellen: jedes Bein starr um die Hüfte in seine Richtung drehen (vorn schräg nach vorn, Mitte zur Seite,
  hinten schräg nach hinten) und am Knie nach unten knicken, sodass alle Füße auf dem Boden stehen
- Flächen verbinden, auf die Dreieckszahl verkleinern (starker Gegner, Standard 9.000; Nähte der Abwicklung geschont),
  Textur 1024, Ursprung zwischen den Füßen auf dem Boden
- Skelett: Root → Body → je Bein Hüfte (bis zum Knie) und Unterschenkel (bis zum Fuß)
- Walk (0,8 s, Schleife): Dreifuß-Gang (vorn links, Mitte rechts, hinten links – dann die anderen drei), Heben nur
  beim Vorschwingen, der Körper wippt leicht
- Attack (0,9 s, Schleife): bäumt sich über den Hinterbeinen auf, Vorderbeine heben ab, schnappt nach vorn unten
"""
import bpy, bmesh, sys, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion

args = sys.argv[sys.argv.index("--") + 1:]
src, out = args[0], args[1]
target = int(args[2]) if len(args) > 2 else 9000
TILT = 14.0          # Grad, um die der Körper nach vorn geneigt bleibt
KNEE = 0.5           # Lage des Knies auf dem Bein (0 = Hüfte, 1 = Fuß)
UP = -6.0            # Grad, um die der Oberschenkel von der Hüfte aus ansteigt (negativ: fällt leicht ab)
LEG_SCALE = 1.28     # Beine um die Hüfte vergrößern: Der Bauch hängt tiefer, als die Beine des Rohmodells reichen
CLEAR = 0.035        # Abstand des Bauchs vom Boden
SPLAY = {"F": -42.0, "M": 4.0, "B": 44.0}   # Richtung der Beine von oben: Grad von „zur Seite“ nach hinten (+)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
scene = bpy.context.scene
body = [o for o in scene.objects if o.type == 'MESH'][0]
body.name = "Borkenkaefer"
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(scene.objects):
    if o != body:
        bpy.data.objects.remove(o, do_unlink=True)
me = body.data


def components(n, edges):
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


def smooth(a, b, x):
    k = min(1.0, max(0.0, (x - a) / (b - a)))
    return k * k * (3 - 2 * k)


# --- Teile finden: Körper (größtes Teil), sechs Beine (große Teile weit außen), Rest gehört zum Körper ----------
V = np.array([v.co[:] for v in me.vertices])
_, inv = np.unique(np.round(V / 0.0005).astype(np.int64), axis=0, return_inverse=True)
inv = inv.ravel()
E = np.array([e.vertices[:] for e in me.edges])
lab = components(inv.max() + 1, inv[E])[inv]
sizes = {int(c): int((lab == c).sum()) for c in np.unique(lab)}
body_c = max(sizes, key=sizes.get)
bc = V[lab == body_c].mean(0)
legs = {}
for c, k in sizes.items():
    if c == body_c or k < 400:
        continue
    idx = np.nonzero(lab == c)[0]
    Q = V[idx]
    m = Q.mean(0)
    if abs(m[0] - bc[0]) < 0.15:
        continue
    _, _, vt = np.linalg.svd(Q - m, full_matrices=False)
    d = vt[0]
    t = (Q - m) @ d
    e0, e1 = Q[t < t.min() + 0.03].mean(0), Q[t > t.max() - 0.03].mean(0)
    hip, foot = (e0, e1) if np.linalg.norm(e0 - bc) < np.linalg.norm(e1 - bc) else (e1, e0)
    legs[c] = {"idx": idx, "hip": hip, "foot": foot, "side": "L" if m[0] < 0 else "R"}
assert len(legs) == 6, "erwartet werden sechs Beine, gefunden %d" % len(legs)

# --- Körper aufrichten: Hüften auf eine Höhe (Gerade durch die Hüften in der Seitenansicht) -----------------
H = np.array([g["hip"] for g in legs.values()])
slope = np.polyfit(H[:, 1], H[:, 2], 1)[0]
pitch = -math.degrees(math.atan(slope)) + TILT
print("NEIGUNG im Rohmodell %.1f Grad, gedreht um %.1f" % (math.degrees(math.atan(slope)), pitch))
R = Matrix.Rotation(math.radians(pitch), 3, 'X')
Rn = np.array(R)
pivot = bc.copy()
V = (V - pivot) @ Rn.T + pivot
for g in legs.values():
    g["hip"] = (g["hip"] - pivot) @ Rn.T + pivot
    g["foot"] = (g["foot"] - pivot) @ Rn.T + pivot
# Reihenfolge je Seite von vorn nach hinten: F, M, B
for side in "LR":
    cs = sorted([c for c, g in legs.items() if g["side"] == side], key=lambda c: legs[c]["hip"][1])
    for nm, c in zip("FMB", cs):
        legs[c]["name"] = nm + side

# --- Beine neu stellen -------------------------------------------------------------------------------
not_leg = np.ones(len(V), bool)
for g in legs.values():
    not_leg[g["idx"]] = False
belly = V[not_leg][:, 2].min()
hip_z = float(np.mean([g["hip"][2] for g in legs.values()]))
for c, g in legs.items():
    hip = Vector(g["hip"].tolist())
    d0 = Vector((g["foot"] - g["hip"]).tolist())
    L = d0.length * LEG_SCALE
    d0.normalize()
    for i in g["idx"]:
        V[i] = (hip + (Vector(V[i].tolist()) - hip) * LEG_SCALE)[:]
    sgn = -1.0 if g["side"] == "L" else 1.0
    az = math.radians(SPLAY[g["name"][0]])
    flat = Vector((sgn * math.cos(az), math.sin(az), 0.0))             # Richtung von oben gesehen
    u1 = (flat * math.cos(math.radians(UP)) + Vector((0, 0, 1)) * math.sin(math.radians(UP))).normalized()
    knee_new = hip + u1 * (L * KNEE)
    # Unterschenkel so steil, dass der Fuß auf dem Boden steht (Boden = Bauch − Abstand)
    drop = knee_new.z - (belly - CLEAR)
    low = L * (1.0 - KNEE)
    el = math.asin(min(0.97, max(0.3, drop / low)))
    print("BEIN", g["name"], "Hüfte über Boden %.3f" % (hip.z - (belly - CLEAR)), "Unterschenkel %.0f Grad" % math.degrees(el))
    u2 = (flat * math.cos(el) - Vector((0, 0, 1)) * math.sin(el)).normalized()
    q1 = d0.rotation_difference(u1)
    q2 = d0.rotation_difference(u2)
    knee_old = hip + d0 * (L * KNEE)
    w = 0.16 * L
    for i in g["idx"]:
        p = Vector(V[i].tolist())
        s = (p - hip).dot(d0)
        k = smooth(L * KNEE - w, L * KNEE + w, s)
        if k <= 0.0:
            p2 = hip + q1 @ (p - hip)
        else:
            p2 = knee_new + q1.slerp(q2, k) @ (p - knee_old)
        V[i] = p2[:]
    g.update({"hip": np.array(hip[:]), "knee": np.array(knee_new[:]), "foot": np.array((knee_new + u2 * low)[:]),
              "flat": flat, "L": L, "u1": u1, "u2": u2, "d0": d0})
for i, v in enumerate(me.vertices):
    v.co = Vector(V[i].tolist())
me.update()

# --- verbinden, verkleinern, Textur --------------------------------------------------------------------
leg_name = {}
for c, g in legs.items():
    for i in g["idx"]:
        leg_name[int(i)] = g["name"]
part = me.attributes.new("bein", 'INT', 'POINT')       # Zugehörigkeit zum Bein über das Verkleinern retten
names_list = ["FL", "ML", "BL", "FR", "MR", "BR"]
for i in range(len(me.vertices)):
    part.data[i].value = names_list.index(leg_name[i]) + 1 if i in leg_name else 0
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
    uv = me.uv_layers.active.data
    seen, seam = {}, set()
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
for g in legs.values():
    for k in ("hip", "knee", "foot"):
        g[k] = g[k] - off
print("GROESSE", (V.max(0) - V.min(0)).round(3))
vpart = [me.attributes["bein"].data[i].value for i in range(len(V))]
by_name = {g["name"]: g for g in legs.values()}

# --- Skelett ---------------------------------------------------------------------------------------
back_y = float(np.mean([by_name[n]["hip"][1] for n in ("BL", "BR")]))
hz = float(np.mean([g["hip"][2] for g in legs.values()]))
bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm = bpy.context.object
arm.name = "Armature"
eb = arm.data.edit_bones
eb[0].name = "Root"
eb["Root"].head = (0, 0, 0)
eb["Root"].tail = (0, 0, 0.08)
bb = eb.new("Body")
bb.head = (0, back_y, hz)                      # Drehpunkt über den Hinterbeinen (Aufbäumen)
bb.tail = (0, back_y - 0.3, hz)
bb.parent = eb["Root"]
for n in names_list:
    g = by_name[n]
    h = eb.new("Hip" + n)
    h.head = Vector(g["hip"].tolist())
    h.tail = Vector(g["knee"].tolist())
    h.parent = bb
    s = eb.new("Shin" + n)
    s.head = Vector(g["knee"].tolist())
    s.tail = Vector(g["foot"].tolist())
    s.parent = h
    s.use_connect = True
bpy.ops.object.mode_set(mode='OBJECT')

groups = {"Body": body.vertex_groups.new(name="Body")}
for n in names_list:
    groups["Hip" + n] = body.vertex_groups.new(name="Hip" + n)
    groups["Shin" + n] = body.vertex_groups.new(name="Shin" + n)
for i in range(len(V)):
    if vpart[i] == 0:
        groups["Body"].add([i], 1.0, 'REPLACE')
        continue
    n = names_list[vpart[i] - 1]
    g = by_name[n]
    # Lage auf dem Bein: vor dem Knie entlang des Oberschenkels, danach entlang des Unterschenkels
    p = Vector(V[i].tolist())
    knee = Vector(g["knee"].tolist())
    d = (p - knee).dot(g["u2"]) if (p - knee).dot(g["u2"]) > 0 else (p - knee).dot(g["u1"])
    k = smooth(-0.14 * g["L"], 0.14 * g["L"], d)
    if k < 0.999:
        groups["Hip" + n].add([i], 1.0 - k, 'REPLACE')
    if k > 0.001:
        groups["Shin" + n].add([i], k, 'REPLACE')
mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm
body.parent = arm

# --- Bewegungen ------------------------------------------------------------------------------------
pose = arm.pose


def reset():
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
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


def leg(n, swing, lift, spread=0.0):
    """swing: Grad nach vorn (+) bzw. hinten (−) um die Hochachse; lift: Grad, um die das Bein angehoben wird;
    spread: Grad zur Seite weg vom Körper"""
    g = by_name[n]
    sgn = -1.0 if n[1] == "L" else 1.0
    rot("Hip" + n, (0, 0, 1), sgn * swing + sgn * spread * 0.0)
    tang = Vector((0, 0, 1)).cross(g["flat"])            # hebt die Beinspitze an
    rot("Hip" + n, tang, -(lift + spread))
    rot("Shin" + n, tang, lift * 0.5)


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


SET_A = ("FL", "MR", "BL")
HGT = float(V[:, 2].max())


def walk(t):
    def f():
        w = 2 * math.pi * t
        move("Body", (0, 0, 0.012 * HGT * abs(math.sin(w))))
        rot("Body", (0, 1, 0), 1.6 * math.sin(w))
        for n in names_list:
            ph = w if n in SET_A else w + math.pi
            leg(n, 15.0 * math.sin(ph), 13.0 * max(0.0, math.cos(ph)))
    return f


make("Walk", [(i, walk(i / 24.0)) for i in range(25)])


def attack(t):
    def f():
        # 0 → 0,45 aufbäumen (vorn hoch, Vorderbeine heben ab), 0,45 → 0,6 nach vorn unten schnappen, zurück
        if t < 0.45:
            k = smooth(0.0, 1.0, t / 0.45)
            rear, push, fl = 15.0 * k, 0.03 * k, 26.0 * k
        elif t < 0.6:
            k = (t - 0.45) / 0.15
            rear, push, fl = 15.0 - 23.0 * k, 0.03 - 0.13 * k, 26.0 - 30.0 * k
        else:
            k = smooth(0.0, 1.0, (t - 0.6) / 0.4)
            rear, push, fl = -8.0 * (1 - k), -0.10 * (1 - k), -4.0 * (1 - k)
        move("Root", (0, push * HGT, 0))
        rot("Body", (1, 0, 0), -rear)
        for n in ("FL", "FR"):
            leg(n, 6.0 * max(0.0, rear) / 15.0, max(0.0, fl), max(0.0, fl) * 0.3)
        for n in ("ML", "MR"):
            leg(n, 0.0, 0.0, -rear * 0.45)
        for n in ("BL", "BR"):
            leg(n, 0.0, 0.0, -rear * 0.9)
    return f


make("Attack", [(int(round(i * 2.7)), attack(i / 10.0)) for i in range(11)])

arm.animation_data.action = None
reset()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
