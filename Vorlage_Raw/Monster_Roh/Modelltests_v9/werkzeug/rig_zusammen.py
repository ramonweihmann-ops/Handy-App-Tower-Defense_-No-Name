# Meshy-Rigging (API): Gehen und Laufen in eine Datei mit NLA-Spuren „Walking“ und „Running“ (Bosse v9, 15.12.2026)
# Aufruf: blender -b -P rig_zusammen.py -- <id>_walking.glb <id>_running.glb <ausgabe.glb>
import bpy,sys
a=sys.argv[sys.argv.index('--')+1:]
bpy.ops.wm.read_factory_settings(use_empty=True)
def imp(p):
    before=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); return [o for o in bpy.data.objects if o not in before]
base=imp(a[0]); arm=[o for o in base if o.type=='ARMATURE'][0]
acts={'Walking':arm.animation_data.action}
objs=imp(a[1]); ar=[o for o in objs if o.type=='ARMATURE'][0]; acts['Running']=ar.animation_data.action
for o in objs: bpy.data.objects.remove(o,do_unlink=True)
ad=arm.animation_data; ad.action=None
for t in list(ad.nla_tracks): ad.nla_tracks.remove(t)
for k,act in acts.items():
    act.name=k; act.use_fake_user=True
    tr=ad.nla_tracks.new(); tr.name=k; tr.strips.new(k,int(act.frame_range[0]),act)
    print('CLIP',k,act.frame_range[:])
for act in list(bpy.data.actions):
    if act.name not in acts: bpy.data.actions.remove(act)
bpy.ops.export_scene.gltf(filepath=a[2],export_format='GLB',export_animation_mode='NLA_TRACKS')
