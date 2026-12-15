"""Meshy-API-Skelett (Auto-Rigging über api.meshy.ai) auf Mixamo-Namen umstellen, damit build_zweibeiner.py passt.
Aufruf: blender -b -P meshy_api_knochen.py -- <id>_rig_roh.glb <ausgabe.glb>
Die API nennt die Knochen ohne „mixamorig:“ und zählt die Wirbelsäule von oben (Spine02 an der Hüfte, Spine am Hals);
Mixamo zählt von unten. Gewichte und Bewegungen folgen der Umbenennung. Meshys Hilfsbewegung „walking_man“ fällt weg.
"""
import bpy,sys
a=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=a[0])
arm=[o for o in bpy.context.scene.objects if o.type=='ARMATURE'][0]
M={'Spine02':'Spine','Spine01':'Spine1','Spine':'Spine2','neck':'Neck','head_end':'HeadTop_End'}
for b in arm.data.bones:
    if b.name!='headfront': b.name='TMP_'+b.name
for b in arm.data.bones:
    if b.name.startswith('TMP_'):
        n=b.name[4:]; b.name='mixamorig:'+M.get(n,n)
for act in list(bpy.data.actions):
    if 'walking_man' in act.name: bpy.data.actions.remove(act)
o=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]; print('VG',[g.name for g in o.vertex_groups][:6])
bpy.ops.export_scene.gltf(filepath=a[1],export_format='GLB',export_animation_mode='NLA_TRACKS')
