import bpy,sys,math
from math import pi,sin,cos,radians
from mathutils import Vector,Matrix
was=sys.argv[sys.argv.index('--')+1]; SMP=int(sys.argv[sys.argv.index('--')+2]); SC=float(sys.argv[sys.argv.index('--')+3])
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
BL=[(.12,1),(-.52,-.12),(-.06,-.12),(-.2,-1),(.52,.22),(.06,.22),(.34,1)]
def batterie():
    # Achse x; Fenster von -1.62 bis 1.5
    cyl(H,.60,3.3,(-.06,0,0),bev=0)
    for x,s in ((-2.02,-1),(1.88,1)):
        cyl(V,.80,.62,(x,0,0),bev=.12); cyl(W,.835,.16,(x+s*.06,0,0),bev=.05); cyl(G,.86,.17,(x-s*.30,0,0),bev=.06); tor(GD,.70,.06,(x-s*.40,0,0))
        cyl(VD,.66,.16,(x+s*.37,0,0),bev=.06)
        for a in (205,245,295,335):
            a=radians(a); 
    # Kappe links gewölbt, rechts Pol mit Anschluss
    kug(L,.56,(-2.42,0,0),(.42,1,1)); tor(G,.50,.06,(-2.44,0,0))
    cyl(G,.36,.26,(2.36,0,0),bev=.05); cyl(W,.44,.10,(2.44,0,0),bev=.04); cyl(GD,.28,.26,(2.58,0,0),bev=.05); cyl(C,.17,.06,(2.72,0,0),bev=.02)
    # Schienen oben und unten, Rippen
    for z,y in ((.63,-.24),(-.56,-.40)):
        box(V,(3.3,.20,.17),(-.06,y,z),.07); box(L,(2.9,.05,.05),(-.06,y-.10,z+.03),.02)
        for i in range(5): kug(G,.055,(-1.36+i*.65,y-.12,z))
    for x in (-.86,-.06,.74): tor(L,.625,.034,(x,0,0)); 
    # Blitz-Marke links
    cyl(G,.40,.12,(-2.03,-.78,.02),'y',.04); cyl(N,.325,.12,(-2.03,-.81,.02),'y',.02); flach(G,BL,.08,(-2.03,-.90,.02),.02,k=.27); 
    cyl(N,.13,.10,(1.88,-.80,.02),'y',.02); cyl(C,.085,.10,(1.88,-.84,.02),'y',.02); tor(G,.13,.03,(1.88,-.85,.02),'y')
    # Gestell
    box(VD,(3.9,1.15,.24),(-.06,-.02,-.98),.10); box(L,(3.7,.06,.06),(-.06,-.61,-.93),.025)
    for x in (-1.95,1.82):
        box(V,(.56,1.22,.42),(x,-.02,-.86),.12); box(G,(.62,1.26,.10),(x,-.02,-.98),.04); kug(G,.07,(x,-.66,-.80))
    for i in range(5): box(C,(.26,.05,.07),(-.86+i*.4,-.60,-1.02),.02)
def innen():
    cyl(N,.605,3.3,(-.06,0,0),bev=0); 
    for i in range(12): tor(VD,.60,.02,(-1.56+i*.27,0,0))
T=radians(12)
def generator(rotor=False):
    if rotor:
        ST=mat('stahl','e4dbff',.22,.25); K9=9; dreh=radians(float(sys.argv[-1])) if was=='rotor' else 0
        eck=[]
        def blatt(w0):
            nu,nc=14,9; vs=[]; fs=[]
            for i in range(nu):
                u=i/(nu-1); r=.25+.47*u; br=.17+.21*u**.8-.05*max(0,u-.85)/.15; st=radians(52-24*u); w=w0+.42*u**1.5
                rad=Vector((cos(w),0,sin(w))); tan=Vector((-sin(w),0,cos(w)))
                for j in range(nc):
                    c=(j/(nc-1)-.5)*br; wo=.045*(1-(2*j/(nc-1)-1)**2)
                    vs.append(rad*r+tan*(c*cos(st))+Vector((0,-1,0))*(c*sin(st)+wo))
            for i in range(nu-1):
                for j in range(nc-1): k=i*nc+j; fs.append((k,k+1,k+nc+1,k+nc))
            me=bpy.data.meshes.new('b'); me.from_pydata(vs,[],fs); ob=bpy.data.objects.new('b',me); S.collection.objects.link(ob)
            so=ob.modifiers.new('s','SOLIDIFY'); so.thickness=.035; so.offset=0; bv=ob.modifiers.new('b','BEVEL'); bv.width=.012; bv.segments=2; su=ob.modifiers.new('u','SUBSURF'); su.levels=su.render_levels=1
            me.materials.append(ST)
            for p in me.polygons: p.use_smooth=True
            # Zierlinie auf der Vorderkante, Goldschuh mit Niete an der Wurzel
            rohr(V,[vs[i*nc+nc-1]+Vector((0,-.012,0)) for i in range(2,nu,3)],.017)
            q=Vector((cos(w0+.02),0,sin(w0+.02))); o=box(G,(.15,.13,.15),q*.285+Vector((0,-.07,0)),.035); o.rotation_euler=(0,-w0,0); kug(W,.026,q*.30+Vector((0,-.145,0)))
        for i in range(K9): blatt(dreh+i*2*pi/K9)
        tor(V,.755,.034,(0,-.03,0),'y'); tor(G,.712,.014,(0,-.05,0),'y')
        for i in range(K9): w=dreh+(i+.5)*2*pi/K9; kug(W,.024,(.755*cos(w),-.07,.755*sin(w)))
        cyl(VD,.255,.30,(0,-.06,0),'y',.05); cyl(G,.225,.10,(0,-.22,0),'y',.03); cyl(V,.185,.12,(0,-.26,0),'y',.035); tor(G,.135,.022,(0,-.325,0),'y'); cyl(N,.13,.04,(0,-.315,0),'y',.01)
        for i in range(K9): w=dreh+(i+.5)*2*pi/K9; kug(G,.017,(.162*cos(w),-.318,.162*sin(w)))
        kug(C,.105,(0,-.32,0)); kug(CW,.065,(-.015,-.385,.02)); return
    vor=len(S.objects)
    cyl(V,1.02,.95,(0,.30,0),'y',.14); cyl(L,1.06,.14,(0,.42,0),'y',.05); cyl(VD,.80,.5,(0,.85,0),'y',.2)
    tor(G,.96,.15,(0,-.22,0),'y'); tor(W,.82,.055,(0,-.30,0),'y'); cyl(N,.82,.06,(0,-.16,0),'y',.01); tor(VD,.62,.03,(0,-.19,0),'y'); tor(C,.76,.022,(0,-.20,0),'y')
    for i in range(8): a=pi/8+i*pi/4; kug(W,.055,(.97*cos(a),-.365,.97*sin(a)))
    # Anschluss links fürs Kabel
    cyl(VD,.40,.40,(-1.06,.18,-.05),'x',.06); cyl(G,.44,.13,(-1.24,.18,-.05),'x',.04); cyl(W,.33,.16,(-1.36,.18,-.05),'x',.04); cyl(C,.2,.06,(-1.45,.18,-.05),'x',.02)
    # Schlauch und Tank rechts
    rohr(R,[(.75,.0,.72),(1.32,-.02,.42),(1.34,-.05,-.40),(1.12,.0,-1.42)],.105); 
    for p,ro in (((1.30,-.02,.45),.35),((1.35,-.05,-.18),0)): 
        o=cyl(G,.15,.10,p,'z',.03); o.rotation_euler=(0,-ro,0)
    # Spulen oben
    for x in (-.50,.50):
        cyl(VD,.24,.18,(x,.25,1.02),'z',.05); cyl(W,.10,.55,(x,.25,1.25),'z',.02)
        for k in range(3): tor(G,.165-.012*k,.055,(x,.25,1.16+k*.115),'z')
        cyl(V,.17,.07,(x,.25,1.50),'z',.03); kug(C,.165,(x,.25,1.66)); kug(CW,.09,(x-.03,.13,1.72))
    # Sockel in Stufen mit Fenstern
    cyl(V,.98,.34,(0,.30,-1.10),'z',.08,.80); cyl(G,1.06,.11,(0,.30,-1.27),'z',.04); cyl(VD,1.22,.32,(0,.30,-1.45),'z',.09); cyl(L,1.27,.10,(0,.30,-1.60),'z',.04); cyl(R,1.18,.10,(0,.30,-1.68),'z',.03)
    for i in range(5):
        a=radians(-90+(i-2)*27); r=1.215; o=box(C,(.30,.05,.12),(r*cos(a),.30+r*sin(a),-1.45),.03); o.rotation_euler=(0,0,a+pi/2)
    for a in (-122,-58):
        a=radians(a); o=box(W,(.30,.14,.34),(.90*cos(a),.30+.90*sin(a),-1.11),.06); o.rotation_euler=(0,0,a+pi/2); kug(G,.055,(1.0*cos(a),.30+1.0*sin(a),-1.08))
{'batterie':batterie,'innen':innen,'generator':generator,'rotor':lambda:generator(True)}[was]()
bat=was in('batterie','innen')
W_,H_,cz,b=(5.7,2.2,-.12,1) if bat else ((3.1,3.95,0.0,1) if was=='generator' else (1.7,1.7,0,0))
el=radians(12 if b else 0)
cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=max(W_,H_); co=bpy.data.objects.new('c',cam); S.collection.objects.link(co)
z0=(.12,0,cz) if bat else (0,0,cz); co.location=Vector(z0)+Vector((0,-10*cos(el),10*sin(el))); co.rotation_euler=(pi/2-el,0,0); S.camera=co
def licht(p,e,gr,h):
    l=bpy.data.lights.new('l','AREA'); l.energy=e; l.size=gr; l.color=lin(h)[:3]; o=bpy.data.objects.new('l',l); S.collection.objects.link(o); o.location=p; o.rotation_euler=(Vector((0,0,0))-Vector(p)).to_track_quat('-Z','Y').to_euler()
licht((-4,-5,6),720,3,'fff4e2'); licht((5,-3,1),170,3,'9fb4ff'); licht((0,-7,-3),110,5,'c9b8ff'); licht((2,5,5),500,2,'d9c2ff')
S.world=bpy.data.worlds.new('w'); S.world.use_nodes=True; S.world.node_tree.nodes['Background'].inputs[0].default_value=lin('8f86d8'); S.world.node_tree.nodes['Background'].inputs[1].default_value=.55
S.render.engine='CYCLES'; S.cycles.samples=SMP; S.cycles.use_denoising=False; S.cycles.use_preview_denoising=False; S.view_layers[0].cycles.use_denoising=False; S.cycles.max_bounces=5; S.render.threads_mode='FIXED'; S.render.threads=2
S.render.film_transparent=True; S.view_settings.view_transform='Standard'; S.render.resolution_x=int(W_*SC); S.render.resolution_y=int(H_*SC)
S.render.image_settings.color_mode='RGBA'; S.render.filepath=f'//{was}.png'; bpy.ops.wm.save_as_mainfile(filepath=f'{sys.argv[0] and "."}/{was}.blend') if 0 else None
import os; S.render.filepath=os.path.join(os.getcwd(),(was+sys.argv[-1] if was=='rotor' else was)+'.png'); bpy.ops.render.render(write_still=True)
