# Aufruf: blender -b -P skelett_masstab.py -- ein.glb aus.glb
# Maßstab des Skeletts (Meshy-API: Zentimeter, Armature 0,01) in Knochen und Bewegungen übernehmen
import bpy, sys
src, out = sys.argv[sys.argv.index("--")+1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
for o in list(bpy.context.scene.objects):
    if o.type == 'MESH' and o.name.startswith('Icosphere'):
        bpy.data.objects.remove(o)
arm = [o for o in bpy.context.scene.objects if o.type == 'ARMATURE'][0]
s = arm.scale.x
print("Skala", tuple(arm.scale))
for o in bpy.context.scene.objects: o.select_set(False)
cur = arm.animation_data.action if arm.animation_data else None
if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones:
    pb.location = (0, 0, 0); pb.rotation_quaternion = (1, 0, 0, 0); pb.scale = (1, 1, 1)
bpy.context.view_layer.objects.active = arm; arm.select_set(True)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
n = 0
for act in bpy.data.actions:
    for fc in act.fcurves:
        if fc.data_path.endswith('.location'):
            for k in fc.keyframe_points:
                k.co.y *= s; k.handle_left.y *= s; k.handle_right.y *= s; n += 1
print("Ortsschluessel skaliert", n, "Aktionen", [a.name for a in bpy.data.actions])
# Mesh: Armature-Modifikator zeigt weiter auf das Skelett
for o in bpy.context.scene.objects:
    if o.type == 'MESH':
        print("Netz", o.name, [m.type for m in o.modifiers], o.parent.name if o.parent else None)
if arm.animation_data and cur: arm.animation_data.action = cur
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
