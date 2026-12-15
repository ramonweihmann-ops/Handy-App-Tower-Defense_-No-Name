import bpy,sys
a=sys.argv[sys.argv.index('--')+1:]; n=a[0]; out=a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
def imp(p):
    before=set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=p); return [o for o in bpy.data.objects if o not in before]
base=imp(f'rig/{n}_walking.glb')
arm=[o for o in base if o.type=='ARMATURE'][0]
acts={}
acts['Walking']=arm.animation_data.action
for clip,f in [('Running','running'),('Attack','attack')]:
    objs=imp(f'rig/{n}_{f}.glb'); ar=[o for o in objs if o.type=='ARMATURE'][0]
    acts[clip]=ar.animation_data.action
    for o in objs: bpy.data.objects.remove(o,do_unlink=True)
ad=arm.animation_data; ad.action=None
for k,act in acts.items():
    act.name=k; act.use_fake_user=True
    tr=ad.nla_tracks.new(); tr.name=k; tr.strips.new(k,int(act.frame_range[0]),act)
    print('CLIP',k,act.frame_range[:],len(act.fcurves))
bpy.ops.export_scene.gltf(filepath=out,export_format='GLB',export_animation_mode='NLA_TRACKS')
