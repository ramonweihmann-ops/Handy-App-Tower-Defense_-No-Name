"""Leuchtpunkt für Flammen, Fackeln und Schweife (Kinderbosse v1, 17.12.2026).
Aufruf: blender -b -P leuchtknochen.py -- <ein.glb> <aus.glb> <art> [knochen]
art: oben  – Mitte der obersten Punkte (Flamme auf dem Kopf, Kerzenwicht)
     aussen – Mitte der Punkte, die am weitesten seitlich abstehen (Fackel in der Hand, Fackelwächter)
     hinten – Mitte der hintersten Punkte (Schweif, Kometling)
Legt den Knochen „Leuchten“ an diese Stelle, ohne Gewichte; er hängt am nächstgelegenen Knochen (oder an [knochen])
und folgt so jeder Bewegung. Das Spiel setzt dort ein flackerndes Glühen an (models.gd: LOOK_DATA „glow“).
Blender-Achsen: vorn −Y, oben +Z.
"""
import bpy, sys
import numpy as np
from mathutils import Vector

a = sys.argv[sys.argv.index('--') + 1:]
src, dst, art = a[0], a[1], a[2]
parent = a[3] if len(a) > 3 else ""
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
arm = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE'][0]
meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
P = np.array([(o.matrix_world @ v.co)[:] for o in meshes for v in o.data.vertices])
H = P[:, 2].max() - P[:, 2].min()
if art == "oben":
    sel = P[P[:, 2] > P[:, 2].max() - 0.12 * H]
elif art == "aussen":
    ax = np.abs(P[:, 0] - np.median(P[:, 0]))
    sel = P[ax > np.quantile(ax, 0.985)]
elif art == "hinten":
    sel = P[P[:, 1] > P[:, 1].max() - 0.15 * (P[:, 1].max() - P[:, 1].min())]
else:
    raise SystemExit("unbekannte Art " + art)
c = Vector(sel.mean(0).tolist())
print("LEUCHTEN", art, [round(x, 3) for x in c])
for act in bpy.data.actions:
    act.use_fake_user = True
arm.animation_data.action = None
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode='EDIT')
eb = arm.data.edit_bones
inv = arm.matrix_world.inverted()
lc = inv @ c
if not parent:
    parent = min((b for b in eb), key=lambda b: min((b.head - lc).length, (b.tail - lc).length)).name
b = eb.new("Leuchten")
b.head = lc
b.tail = lc + (inv.to_3x3() @ Vector((0, 0, 0.05 * H)))
b.parent = eb[parent]
print("AM KNOCHEN", parent)
bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True,
                          export_image_format='AUTO', export_jpeg_quality=92)
