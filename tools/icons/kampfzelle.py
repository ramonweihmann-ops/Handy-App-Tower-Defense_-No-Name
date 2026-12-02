# Symbol „Kampfzelle“ (Ausdauer des Mehrspielers): mintgrüne Energiezelle mit Blitz, im Stil der Währungs-Symbole
# in game/ui/icons (glänzend, leicht gedreht). Aufruf: blender -b -P tools/icons/kampfzelle.py -- <ziel.png> [größe]
# Danach als WebP mit 128 Pixeln nach game/ui/icons/cells.webp (siehe docs/MULTIPLAYER.md).
import bpy, sys, math
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]
RES = int(argv[1]) if len(argv) > 1 else 512

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
sc.render.engine = 'CYCLES'
sc.cycles.samples = 160
sc.cycles.use_denoising = False          # der Entrauscher fehlt im Blender ohne Fenster
sc.cycles.device = 'CPU'
sc.render.film_transparent = True
sc.render.resolution_x = sc.render.resolution_y = RES
sc.view_settings.view_transform = 'Standard'
sc.world = bpy.data.worlds.new("Welt")
sc.world.use_nodes = True
sc.world.node_tree.nodes["Background"].inputs[0].default_value = (0.75, 0.8, 1.0, 1)
sc.world.node_tree.nodes["Background"].inputs[1].default_value = 0.45


def mat(name, color, rough=0.25, emit=0.0, metal=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    if emit > 0:
        b.inputs["Emission Color"].default_value = (*color, 1)
        b.inputs["Emission Strength"].default_value = emit
    return m


def smooth(o, bevel=0.0, segs=4):
    if bevel > 0:
        md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel; md.segments = segs; md.limit_method = 'ANGLE'
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="Fase")
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def cyl(name, r, z0, z1, m, bevel=0.0, verts=48):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=z1 - z0, vertices=verts, location=(0, 0, (z0 + z1) / 2))
    o = bpy.context.object; o.name = name
    o.data.materials.append(m)
    return smooth(o, bevel)


MINT = mat("Mint", (0.05, 0.78, 0.42), 0.22)
TEAL = mat("Tuerkis", (0.01, 0.2, 0.26), 0.3)
CAP = mat("Kappe", (0.55, 0.8, 0.8), 0.3, metal=0.5)
BOLT = mat("Blitz", (1.0, 0.8, 0.12), 0.3, emit=0.55)

parts = [
    cyl("Leib", 0.62, -0.78, 0.78, MINT, 0.16),
    cyl("Ring_unten", 0.66, -0.86, -0.56, TEAL, 0.07),
    cyl("Ring_oben", 0.66, 0.56, 0.86, TEAL, 0.07),
    cyl("Kappe", 0.3, 0.86, 1.08, CAP, 0.06),
]
# Blitz: flaches Vieleck, vor die Zelle gesetzt und leicht um sie gebogen
pts = [(0.12, 0.5), (-0.3, -0.06), (-0.04, -0.06), (-0.14, -0.5), (0.3, 0.1), (0.04, 0.1)]
me = bpy.data.meshes.new("Blitz")
n = len(pts)
verts = [(x, -0.60, z) for x, z in pts] + [(x, -0.70, z) for x, z in pts]
faces = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
me.from_pydata(verts, [], faces)
bolt = bpy.data.objects.new("Blitz", me)
sc.collection.objects.link(bolt)
me.materials.append(BOLT)
bolt.scale = (1.15, 1, 1.0)
parts.append(bolt)

root = bpy.data.objects.new("Zelle", None)
sc.collection.objects.link(root)
for o in parts:
    o.parent = root
root.rotation_euler = (math.radians(-12), math.radians(22), math.radians(-4))

cam_d = bpy.data.cameras.new("Kamera"); cam_d.type = 'ORTHO'; cam_d.ortho_scale = 2.5
cam = bpy.data.objects.new("Kamera", cam_d)
sc.collection.objects.link(cam)
cam.location = (0, -6, 0.9)
cam.rotation_euler = (math.radians(82), 0, 0)
sc.camera = cam
cam.location = Vector((0, -6, 0.95))

for name, loc, energy, size in (("Haupt", (-2.5, -4, 4.5), 260, 3.0), ("Rand", (3.5, 1.5, 2.0), 220, 2.0), ("Vorn", (1.0, -5, 0.0), 40, 4.0)):
    ld = bpy.data.lights.new(name, 'AREA'); ld.energy = energy; ld.size = size
    lo = bpy.data.objects.new(name, ld)
    sc.collection.objects.link(lo)
    lo.location = loc
    lo.rotation_euler = (Vector((0, 0, 0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()

sc.render.filepath = OUT
bpy.ops.render.render(write_still=True)
