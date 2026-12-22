# Kabelglieder für die Plasma-Anzeige: jedes Glied in 18 Drehungen auf dem Boden (Achse x, Blick 32 Grad von oben)
import bpy,sys,math
from math import pi,sin,cos,radians
from mathutils import Vector,Matrix
was=sys.argv[sys.argv.index('--')+1]; SMP=int(sys.argv[sys.argv.index('--')+2]); PX=int(sys.argv[sys.argv.index('--')+3])
bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene
def lin(h):
    c=[int(h[i:i+2],16)/255 for i in (0,2,4)]; return tuple(x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4 for x in c)+(1,)
def mat(n,h,rough=.32,metal=0,emi=0,coat=.5):
    m=bpy.data.materials.new(n); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; I=b.inputs
    I['Base Color'].default_value=lin(h); I['Roughness'].default_value=rough; I['Metallic'].default_value=metal
    I['Coat Weight'].default_value=coat; I['Coat Roughness'].default_value=.12
    if emi: I['Emission Color'].default_value=lin(h); I['Emission Strength'].default_value=emi
    return m
V=mat('violett','6f45dd'); VD=mat('dunkelviolett','41289c'); L=mat('flieder','b99cff'); W=mat('hell','e9e6fb',.28); G=mat('gold','ffc42b',.22,.12); GD=mat('golddunkel','e08a0c',.3,.15)
N=mat('nacht','141034',.5); C=mat('cyan','35d8ff',.3,0,2.2); CW=mat('kern','b8f6ff',.3,0,5); R=mat('gummi','2a2358',.55)
H=bpy.data.materials.new('loch'); H.use_nodes=True; t=H.node_tree; t.nodes.clear(); o=t.nodes.new('ShaderNodeOutputMaterial'); h=t.nodes.new('ShaderNodeHoldout'); t.links.new(h.outputs[0],o.inputs[0])
def fin(ob,m,bev=0,seg=4,smooth=True):
    ob.data.materials.clear(); ob.data.materials.append(m)
    if bev:
        b=ob.modifiers.new('b','BEVEL'); b.width=bev; b.segments=seg; b.limit_method='ANGLE'; b.angle_limit=radians(40)
    if smooth:
        for p in ob.data.polygons: p.use_smooth=True
        if bev: ob.modifiers.new('n','WEIGHTED_NORMAL')
    return ob
AX={'x':(0,pi/2,0),'y':(pi/2,0,0),'z':(0,0,0)}
def cyl(m,r,d,loc,ax='x',bev=.05,r2=None,v=64):
    if r2 is None: bpy.ops.mesh.primitive_cylinder_add(vertices=v,radius=r,depth=d,location=loc,rotation=AX[ax])
    else: bpy.ops.mesh.primitive_cone_add(vertices=v,radius1=r,radius2=r2,depth=d,location=loc,rotation=AX[ax])
    return fin(bpy.context.object,m,bev)
def tor(m,R_,r,loc,ax='x'):
    bpy.ops.mesh.primitive_torus_add(major_radius=R_,minor_radius=r,location=loc,rotation=AX[ax],major_segments=72,minor_segments=20); return fin(bpy.context.object,m)
def box(m,s,loc,bev=.08,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc,rotation=rot); ob=bpy.context.object; ob.scale=s; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); return fin(ob,m,bev)
def kug(m,r,loc,s=(1,1,1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=24,radius=r,location=loc); bpy.context.object.scale=s; return fin(bpy.context.object,m)
def flach(m,pts,d,loc,bev=.02,rot=(pi/2,0,0),k=1):
    me=bpy.data.meshes.new('f'); n=len(pts); me.from_pydata([(x*k,y*k,z) for z in (-d/2,d/2) for x,y in pts],[],[list(range(n))[::-1],list(range(n,2*n))]+[[i,(i+1)%n,n+(i+1)%n,n+i] for i in range(n)])
    ob=bpy.data.objects.new('f',me); S.collection.objects.link(ob); ob.location=loc; ob.rotation_euler=rot; return fin(ob,m,bev,3,False)
def rohr(m,pts,r):
    cu=bpy.data.curves.new('r','CURVE'); cu.dimensions='3D'; cu.bevel_depth=r; cu.bevel_resolution=8; sp=cu.splines.new('BEZIER'); sp.bezier_points.add(len(pts)-1)
    for p,q in zip(sp.bezier_points,pts): p.co=q; p.handle_left_type=p.handle_right_type='AUTO'
    ob=bpy.data.objects.new('r',cu); S.collection.objects.link(ob); cu.materials.append(m); return ob

VK=mat('v','8d22f0',.2,0,.28); VT=mat('vt','4a10a8',.3,0,.1); LK=mat('l','ecc4ff',.2,0,.3); GK=mat('g','ffb400',.18,.05,.42); GT=mat('gt','e07c00',.25,.05,.25); NK=mat('n','1b1145',.6)
def ring():
    cyl(NK,.80,.9,(0,0,0),bev=.02)
    cyl(VK,1.0,.46,(0,0,0),bev=.17); cyl(LK,1.035,.10,(0,0,0),bev=.03); cyl(VT,.90,.62,(0,0,0),bev=.05)
def gold():
    cyl(NK,.80,.9,(0,0,0),bev=.02); cyl(GT,1.0,.56,(0,0,0),bev=.06); cyl(GK,1.16,.36,(0,0,0),bev=.13)
    for i in range(10): a=i*2*pi/10; kug(LK,.10,(0,1.16*cos(a),1.16*sin(a)))
def glas(an):
    cyl(NK,.84,1.40,(0,0,0),bev=.03); cyl(LK,.62,1.43,(0,0,0),bev=.02); cyl(NK,.52,1.46,(0,0,0),bev=.02)
    for x in (-.56,.56): cyl(VK,1.0,.24,(x,0,0),bev=.08); cyl(LK,1.03,.07,(x,0,0),bev=.02)
    k=mat('pk','d8fcff' if an else '2aa4ff',.3,0,5 if an else .8); h=mat('ph','00e0ff' if an else '14206e',.18,0,1.6 if an else .15,1)
    cyl(h,.95,1.0,(0,0,0),bev=.2); cyl(k,.975,.20,(0,0,0),bev=.07)
    for i in range(4): a=i*pi/2+pi/4; cyl(GK,.10,1.0,(0,.95*cos(a),.95*sin(a)),bev=.03,v=20)
def stecker():
    # umschließt den Anschluss (links), Knickschutz zum Kabel (rechts)
    cyl(NK,.85,2.6,(0,0,0),bev=.02)
    cyl(GK,1.42,.80,(-.92,0,0),bev=.15); cyl(GT,1.30,1.0,(-.86,0,0),bev=.05)
    for i in range(12): a=i*2*pi/12+.13; kug(LK,.105,(-.92,1.42*cos(a),1.42*sin(a)))
    cyl(VK,1.27,.46,(-.16,0,0),bev=.15); cyl(LK,1.30,.11,(-.16,0,0),bev=.03)
    cyl(GK,1.13,.24,(.22,0,0),bev=.09)
    for x,r in ((.53,1.10),(.86,1.06),(1.19,1.02)): cyl(VK,r,.30,(x,0,0),bev=.11); cyl(LK,r+.02,.06,(x,0,0),bev=.02)
def klar(an):
    # klares Glas, unbeleuchtet: Farbe allein aus der Lage der Fläche, damit die Glieder nahtlos wirken
    def nur(rampe,licht):
        m=bpy.data.materials.new('kl'); m.use_nodes=True; T=m.node_tree; T.nodes.clear(); N=T.nodes.new; K=T.links.new
        o=N('ShaderNodeOutputMaterial'); e=N('ShaderNodeEmission'); geo=N('ShaderNodeNewGeometry'); d=N('ShaderNodeVectorMath'); d.operation='DOT_PRODUCT'
        el=radians(32); d.inputs[1].default_value=(0,-sin(el),cos(el)) # oben im Bild = +1, unten = -1
        K(geo.outputs['Normal'],d.inputs[0]); mr=N('ShaderNodeMapRange'); mr.inputs[1].default_value=-1; mr.inputs[2].default_value=1; K(d.outputs['Value'],mr.inputs[0])
        r=N('ShaderNodeValToRGB'); K(mr.outputs[0],r.inputs[0]); E_=r.color_ramp.elements
        for i,(p,h) in enumerate(rampe):
            x=E_[i] if i<2 else E_.new(p)
            x.position=p; x.color=lin(h)
        K(r.outputs[0],e.inputs[0]); K(e.outputs[0],o.inputs[0]); return m
    aus=((0,'2b1470'),(.10,'2f6bff'),(.24,'16259a'),(.5,'0d1052'),(.74,'1c1a78'),(.80,'a98cff'),(.86,'c9b6ff'),(.91,'4a35b8'),(1,'2b1470'))
    hell=((0,'0a6fe0'),(.12,'0fb8f5'),(.34,'4cf0ff'),(.5,'ffffff'),(.6,'d6fdff'),(.72,'35e2ff'),(.80,'c8fbff'),(.86,'eaffff'),(.91,'19c4f5'),(1,'0a6fe0'))
    o=cyl(nur(hell if an else aus,1),.97,.95,(0,0,0),bev=0,v=128)
    k=bpy.data.materials.new('kap'); k.use_nodes=True; b=k.node_tree.nodes['Principled BSDF'].inputs; h='22d4f8' if an else '12165e'
    b['Base Color'].default_value=(0,0,0,1); b['Roughness'].default_value=1; b['Specular IOR Level'].default_value=0; b['Emission Color'].default_value=lin(h); b['Emission Strength'].default_value=1
    o.data.materials.append(k)
    for p in o.data.polygons:
        if len(p.vertices)>4: p.material_index=1; p.use_smooth=False
def breit():
    # breiter Goldring am Übergang zum Glas
    cyl(NK,.85,1.1,(0,0,0),bev=.02); cyl(GT,1.10,.98,(0,0,0),bev=.05); cyl(GK,1.20,.66,(0,0,0),bev=.10)
    for x in (-.36,.36): cyl(GK,1.31,.20,(x,0,0),bev=.09)
    for i in range(8): a=i*2*pi/8+.2; kug(LK,.17,(0,1.20*cos(a),1.20*sin(a)),(1,1,1))
{'breit':breit,'klar':lambda:klar(False),'klaran':lambda:klar(True),'stecker':stecker,'ring':ring,'gold':gold,'glas':lambda:glas(False),'glasan':lambda:glas(True)}[was]()
E=bpy.data.objects.new('e',None); S.collection.objects.link(E)
for o in list(S.objects):
    if o.type=='MESH': o.parent=E
el=radians(32); cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=4.0 if was=='stecker' else 3.0; co=bpy.data.objects.new('c',cam); S.collection.objects.link(co)
co.location=(0,-10*cos(el),10*sin(el)); co.rotation_euler=(pi/2-el,0,0); S.camera=co
def licht(p,e,gr,h):
    l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=gr; l.color=lin(h)[:3]; o=bpy.data.objects.new('l',l); S.collection.objects.link(o); o.location=p; o.rotation_euler=(Vector((0,0,0))-Vector(p)).to_track_quat('-Z','Y').to_euler()
licht((-4,-5,6),720,3,'fff4e2'); licht((5,-3,1),170,3,'9fb4ff'); licht((0,-7,-3),110,5,'c9b8ff'); licht((2,5,5),500,2,'d9c2ff')
S.world=bpy.data.worlds.new('w'); S.world.use_nodes=True; S.world.node_tree.nodes['Background'].inputs[0].default_value=lin('8f86d8'); S.world.node_tree.nodes['Background'].inputs[1].default_value=.55
S.render.engine='CYCLES'; S.cycles.samples=SMP; S.cycles.use_denoising=False; S.cycles.use_preview_denoising=False; S.view_layers[0].cycles.use_denoising=False; S.cycles.max_bounces=5; S.render.threads_mode='FIXED'; S.render.threads=1

S.render.film_transparent=True; S.view_settings.view_transform='Standard'; S.render.resolution_x=S.render.resolution_y=PX; S.render.image_settings.color_mode='RGBA'
import os
for i in ((0,18) if was=='stecker' else range(18)):
    E.rotation_euler=(0,0,radians(i*10)); S.render.filepath=os.path.join(os.getcwd(),'kabel',f'{was}_{i:02d}.png'); bpy.ops.render.render(write_still=True)
