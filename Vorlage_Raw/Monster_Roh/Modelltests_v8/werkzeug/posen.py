import bpy, sys, math, mathutils
a=sys.argv[sys.argv.index('--')+1:]; src,out=a[0],a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
sc=bpy.context.scene
arm=[o for o in sc.objects if o.type=='ARMATURE'][0]
ms=[o for o in sc.objects if o.type=='MESH']
print('CLIPS',[x.name for x in bpy.data.actions], 'BONES',len(arm.data.bones))
ad=arm.animation_data
for t in ad.nla_tracks: t.mute=True
pts=[o.matrix_world@mathutils.Vector(c) for o in ms for c in o.bound_box]
mn=mathutils.Vector([min(p[i] for p in pts) for i in range(3)]); mx=mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
c=(mn+mx)/2; size=max(mx-mn)*1.3
sc.render.engine='BLENDER_WORKBENCH'; sc.display.shading.light='STUDIO'; sc.display.shading.color_type='TEXTURE'
sc.render.resolution_x=sc.render.resolution_y=360
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(0.92,0.92,0.94)
cam=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera=cam
cam.data.type='ORTHO'; cam.data.ortho_scale=size
R=math.radians
cam.location=c+mathutils.Vector((-0.7,-1,0.25)).normalized()*size*3
cam.rotation_euler=(mathutils.Vector((0,0,0))+ (c-cam.location)).to_track_quat('-Z','Y').to_euler()
i=0
for clip in ['Walking','Attack']:
    act=bpy.data.actions.get(clip) or [x for x in bpy.data.actions if x.name.startswith(clip)][0]
    ad.action=act; f0,f1=act.frame_range
    for fr in [0.0,0.25,0.5,0.75]:
        sc.frame_set(int(f0+(f1-f0)*fr)); sc.render.filepath=f'{out}_{i}.png'; bpy.ops.render.render(write_still=True); i+=1
