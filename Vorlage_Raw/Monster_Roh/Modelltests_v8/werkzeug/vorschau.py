# blender -b -P vorschau.py -- in.glb out_prefix  -> out_prefix_{vorn,seite,oben}.png + Dreiecke
import bpy, sys, math, mathutils
a=sys.argv[sys.argv.index('--')+1:]; src,out=a[0],a[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
ms=[o for o in bpy.context.scene.objects if o.type=='MESH']
tris=sum(sum(len(p.vertices)-2 for p in o.data.polygons) for o in ms)
pts=[o.matrix_world@mathutils.Vector(c) for o in ms for c in o.bound_box]
mn=mathutils.Vector([min(p[i] for p in pts) for i in range(3)]); mx=mathutils.Vector([max(p[i] for p in pts) for i in range(3)])
c=(mn+mx)/2; size=max(mx-mn)
sc=bpy.context.scene; sc.render.engine='BLENDER_WORKBENCH'
sc.display.shading.light='STUDIO'; sc.display.shading.color_type='TEXTURE'
sc.render.resolution_x=sc.render.resolution_y=600; sc.render.film_transparent=False
w=bpy.data.worlds.new('w'); sc.world=w; w.color=(0.92,0.92,0.94)
cam=bpy.data.objects.new('cam',bpy.data.cameras.new('cam')); sc.collection.objects.link(cam); sc.camera=cam
cam.data.type='ORTHO'; cam.data.ortho_scale=size*1.15
# glTF: +Y oben, Vorderseite -Y? in Blender nach Import: Z oben, Figur schaut nach -Y
R=math.radians
for name,d,rot in [('vorn',(0,-1,0),(R(90),0,0)),('seite',(-1,0,0),(R(90),0,R(-90))),('oben',(0,0,1),(0,0,0))]:
    cam.location=c+mathutils.Vector(d)*size*3; cam.rotation_euler=rot
    sc.render.filepath=f'{out}_{name}.png'; bpy.ops.render.render(write_still=True)
print('DREIECKE',tris,'GROESSE',[round(x,3) for x in (mx-mn)])
