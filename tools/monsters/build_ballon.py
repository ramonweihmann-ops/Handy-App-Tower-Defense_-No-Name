"""Baut aus dem statischen Meshy-Ballonfahrer (Feature-Monster, Vorlage_Raw/Feature_Monster_v1/meshy) die Spiel-GLB
mit kleinem eigenem Skelett und zwei Bewegungen. Gerüst wie build_schleim.py.
Aufruf: blender -b --python-expr "import runpy,sys; sys.argv=['x','<roh.glb>','<aus.glb>','7000']; runpy.run_path('build_ballon.py',run_name='__main__')"

- auf die Dreieckszahl verkleinern, Textur 1024, Ursprung mittig am Boden (unter dem Korb), Blick +Z (glTF)
- Knochen: Root → Balloon (Hülle mit Gesicht, oben) und Root → Basket (Korb mit den Vögeln, unten);
  die Seile dazwischen gehen weich vom einen zum anderen über
- Fly (Schleife, 2 s): schwebt auf und ab, Ballon neigt sich sacht, der Korb pendelt nachlaufend
- Attack (Schleife, 1,2 s): Ballon nickt nach vorn, der Korb schwingt weit nach vorn (Vögel abwerfen) und zurück
"""
import bpy, sys, math
from mathutils import Vector, Quaternion

args = [a for a in sys.argv[1:] if not a.startswith('-')]
src, out = args[0], args[1]
target = int(args[2]) if len(args) > 2 else 3000

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
scene = bpy.context.scene
meshes = [o for o in scene.objects if o.type == 'MESH']
body = meshes[0]
body.name = "Ballon"
for o in scene.objects:
    if o not in meshes:
        o.select_set(False)
# Elternteile auflösen, Transformation übernehmen
bpy.context.view_layer.objects.active = body
bpy.ops.object.select_all(action='DESELECT')
body.select_set(True)
bpy.ops.object.parent_clear(type='CLEAR_KEEP_TRANSFORM')
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
for o in list(scene.objects):
    if o != body:
        bpy.data.objects.remove(o, do_unlink=True)

tris = sum(len(p.vertices) - 2 for p in body.data.polygons)
dec = body.modifiers.new("Verkleinern", 'DECIMATE')
dec.ratio = min(1.0, target / tris)
dec.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier=dec.name)
print("DREIECKE", tris, "->", sum(len(p.vertices) - 2 for p in body.data.polygons))
for img in bpy.data.images:
    if img.size[0] > 1024:
        img.scale(1024, 1024)
        img.pack()

# Ursprung mittig am Boden
vs = body.data.vertices
xs = [v.co.x for v in vs]; ys = [v.co.y for v in vs]; zs = [v.co.z for v in vs]
off = Vector(((min(xs) + max(xs)) * 0.5, (min(ys) + max(ys)) * 0.5, min(zs)))
for v in vs:
    v.co -= off
H = max(zs) - min(zs)
print("GROESSE", round(max(xs) - min(xs), 3), round(max(ys) - min(ys), 3), round(H, 3))

# --- Skelett -------------------------------------------------------------------------------------
SPLIT0, SPLIT1 = 0.22, 0.36    # Anteil der Höhe: darunter Korb, darüber Ballon, dazwischen Seile (weich)
arm_data = bpy.data.armatures.new("Armature")
arm = bpy.data.objects.new("Armature", arm_data)
scene.collection.objects.link(arm)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='EDIT')
eb = arm_data.edit_bones
root = eb.new("Root"); root.head = (0, 0, 0); root.tail = (0, 0, 0.1 * H)
# Ballon und Korb drehen beide um den Punkt, an dem die Seile am Ballon hängen (beide direkt an Root)
bl = eb.new("Balloon"); bl.head = (0, 0, SPLIT1 * H); bl.tail = (0, 0, H); bl.parent = root
bk = eb.new("Basket"); bk.head = (0, 0, SPLIT1 * H); bk.tail = (0, 0, 0); bk.parent = root
bpy.ops.object.mode_set(mode='OBJECT')

vg_l = body.vertex_groups.new(name="Balloon")
vg_k = body.vertex_groups.new(name="Basket")
for v in vs:
    x = min(1.0, max(0.0, (v.co.z / H - SPLIT0) / (SPLIT1 - SPLIT0)))
    w = x * x * (3 - 2 * x)
    vg_k.add([v.index], 1.0 - w, 'REPLACE')
    if w > 0:
        vg_l.add([v.index], w, 'REPLACE')
body.parent = arm
mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm

pose = arm.pose
scene.render.fps = 30
arm.animation_data_create()


def set_pose(lift=0.0, pitch=0.0, roll=0.0, swing=0.0, sway=0.0):
    """lift: Höhe in Ballonhöhen; pitch: Ballon nach vorn (+) neigen; roll: zur Seite; swing: Korb nach vorn (+)
    pendeln; sway: Korb zur Seite (Grad)"""
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    pose.bones["Root"].location = (0, lift * H, 0)

    def world_rot(name, q):
        # Drehung in Weltachsen um den Kopf des Knochens (Ruhelage ohne eigene Drehung des Elternknochens)
        rest = pose.bones[name].bone.matrix_local.to_3x3()
        pose.bones[name].rotation_quaternion = (rest.inverted() @ q.to_matrix() @ rest).to_quaternion()
    # Neigen um die Welt-X-Achse (nach vorn = Oberseite zur −Y-Seite), Rollen um die Welt-Y-Achse
    world_rot("Balloon", Quaternion((1, 0, 0), math.radians(-pitch)) @ Quaternion((0, 1, 0), math.radians(roll)))
    # Korb pendelt um denselben Punkt, folgt der Neigung des Ballons nur zu einem Drittel; nach vorn = unten zur −Y-Seite
    world_rot("Basket", Quaternion((1, 0, 0), math.radians(-pitch * 0.3 + swing)) @ Quaternion((0, 1, 0), math.radians(roll * 0.3 + sway)))
    bpy.context.view_layer.update()


def make(name, length_frames, keys):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    for u, kw in keys:
        set_pose(**kw)
        f = round(u * length_frames)
        for pb in pose.bones:
            pb.keyframe_insert("rotation_quaternion", frame=f)
            pb.keyframe_insert("location", frame=f)
            pb.keyframe_insert("scale", frame=f)


make("Fly", 60, [
    (0.00, dict(lift=0.00, pitch=2, roll=-3, swing=-4, sway=5)),
    (0.25, dict(lift=0.05, pitch=-1, roll=0, swing=3, sway=0)),
    (0.50, dict(lift=0.07, pitch=-2, roll=3, swing=4, sway=-5)),
    (0.75, dict(lift=0.03, pitch=1, roll=0, swing=-3, sway=0)),
    (1.00, dict(lift=0.00, pitch=2, roll=-3, swing=-4, sway=5)),
])
make("Attack", 36, [
    (0.00, dict()),
    (0.25, dict(lift=0.04, pitch=-6, swing=-16)),
    (0.45, dict(lift=0.02, pitch=10, swing=24)),
    (0.60, dict(lift=0.0, pitch=8, swing=30)),
    (0.80, dict(lift=0.02, pitch=0, swing=-8)),
    (1.00, dict()),
])
arm.animation_data.action = None
set_pose()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions))
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
