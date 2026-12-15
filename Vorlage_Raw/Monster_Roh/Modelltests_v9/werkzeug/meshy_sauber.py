# Meshy-Modell ohne Remesh sauber spielfertig machen (Bosse v9, 15.12.2026; Vorlage: v8/werkzeug/zauberin_sauber.py)
# Aufruf: blender -b -P meshy_sauber.py -- <meshy_hd.glb> <ausgabe.glb> 14000 2048
# Name von Bild und Material = Dateiname der Ausgabe ohne Endung.
# Eingabe: Meshy multi-image-to-3d ohne Remesh (should_remesh false, 2,27 Mio. Dreiecke, ein geschlossenes Netz).
# 1. Punkte an Textur-Nähten verbinden (dann ist das Netz dicht), auf das Budget verkleinern.
# 2. Ausreißer glätten: Punkte, die weiter als 0,9 Kantenlängen von der Mitte ihrer Nachbarn abstehen (feine Stacheln
#    an den Schlangenköpfen), werden zur Mitte gezogen.
# 3. Neue Abwicklung mit xatlas (atlas.py, pip install xatlas; Blenders eigene nutzt hier nur 19 % der Bildfläche).
# 4. Farbe Punkt für Punkt vom hochaufgelösten Modell übernehmen (nächster Flächenpunkt, bilinear), Ränder auffüllen,
#    2048 → 1024 verkleinern. (Blenders Backen lieferte hier nur Schwarz.)
# Danach: tools/monsters/build_v8.py -- zauberin <ausgabe.glb> <spiel.glb>
# Die zusätzlichen Werte (Höhe, Faktor) für gezieltes Sparen am Schwanzring sind ausprobiert und verworfen:
# der Ring wurde fleckig und eine Spitze kam zurück.
import bpy,bmesh,sys,time,numpy as np
from mathutils.bvhtree import BVHTree
from mathutils import Vector
a=sys.argv[sys.argv.index('--')+1:]; src,dst,target=a[0],a[1],int(a[2]); R=int(a[3]) if len(a)>3 else 2048
t0=time.time()
bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=src)
hi=[o for o in bpy.context.scene.objects if o.type=='MESH'][0]
hi.data.transform(hi.matrix_world); hi.matrix_world.identity()
himg=[n for n in hi.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE'][0].image
HW,HH=himg.size; HT=np.array(himg.pixels[:],dtype=np.float32).reshape(HH,HW,4)
hm=hi.data; hm.calc_loop_triangles()
HV=np.array([v.co[:] for v in hm.vertices]); HUV=np.array([d.uv[:] for d in hm.uv_layers.active.data])
LT=np.array([t.loops[:] for t in hm.loop_triangles]); VT=np.array([t.vertices[:] for t in hm.loop_triangles])
bvh=BVHTree.FromPolygons(HV.tolist(),VT.tolist(),all_triangles=True)
print('HI geladen',len(VT),round(time.time()-t0),flush=True)
# niedrige Form
lo=hi.copy(); lo.data=hi.data.copy(); bpy.context.scene.collection.objects.link(lo)
for uv in list(lo.data.uv_layers): lo.data.uv_layers.remove(uv)
bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active=lo; lo.select_set(True)
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=1e-6); bpy.ops.object.mode_set(mode='OBJECT')
d=lo.modifiers.new('d','DECIMATE'); d.ratio=target/len(lo.data.polygons); d.use_collapse_triangulate=True
if len(a)>4:
    print('GEWICHTET',flush=True)   # Schwanz-Ring darf stärker sparen als Oberkörper und Köpfe
    zs=np.array([v.co.z for v in lo.data.vertices]); z0,z1=zs.min(),zs.max(); H=z1-z0
    g=lo.vertex_groups.new(name='frei'); t=0.3+0.7*np.clip(((z0+float(a[4])*H)-zs)/(0.08*H),0,1)
    tq=np.round(t*20)/20
    for w in np.unique(tq[tq>0]): g.add(np.nonzero(tq==w)[0].tolist(),float(w),'REPLACE')
    d.vertex_group='frei'; d.vertex_group_factor=float(a[5]) if len(a)>5 else 10.0
bpy.ops.object.modifier_apply(modifier='d'); print('NACH DECIMATE',len(lo.data.polygons),flush=True)
if len(lo.data.polygons)>target*1.05: raise SystemExit('ZU VIELE DREIECKE')
bm=bmesh.new(); bm.from_mesh(lo.data); tot=0
for it in range(6):
    n=0
    for v in bm.verts:
        nb=[e.other_vert(v) for e in v.link_edges]
        if len(nb)<3: continue
        c=sum((u.co for u in nb),v.co*0)/len(nb); L=sum((u.co-v.co).length for u in nb)/len(nb)
        if (v.co-c).length>0.9*L: v.co=v.co.lerp(c,0.7); n+=1
    tot+=n
    if n==0: break
bm.to_mesh(lo.data); bm.free()
for p in lo.data.polygons: p.use_smooth=True
bm=bmesh.new(); bm.from_mesh(lo.data); bmesh.ops.triangulate(bm,faces=bm.faces); bm.to_mesh(lo.data); bm.free()
import subprocess, os, tempfile
TMP=tempfile.mkdtemp()
V=np.array([v.co[:] for v in lo.data.vertices]); F=np.array([p.vertices[:] for p in lo.data.polygons])
np.savez(os.path.join(TMP,'lo_vf.npz'),V=V,F=F)
print(subprocess.run(['python3',os.path.join(os.path.dirname(os.path.abspath(__file__)),'atlas.py'),os.path.join(TMP,'lo_vf.npz'),os.path.join(TMP,'lo_uv.npy'),str(R)],capture_output=True,text=True).stdout,flush=True)
UVF=np.load(os.path.join(TMP,'lo_uv.npy'))
uvl=lo.data.uv_layers.new(name='UVMap')
for p in lo.data.polygons:
    for k,li in enumerate(p.loop_indices): uvl.data[li].uv=UVF[p.index,k]
zz=np.array([v.co.z for v in lo.data.vertices]); print('UNTEN',(zz<zz.min()+0.3*(zz.max()-zz.min())).mean()); print('LO',len(lo.data.polygons),'geglaettet',tot,round(time.time()-t0),flush=True)
# Texel rastern
lm=lo.data; lm.calc_loop_triangles()
LV=np.array([v.co[:] for v in lm.vertices]); LUV=np.array([d.uv[:] for d in lm.uv_layers.active.data])
out=np.zeros((R,R,4),np.float32); filled=np.zeros((R,R),bool)
P=[];IDX=[]
for t in lm.loop_triangles:
    uv=LUV[list(t.loops)]*R-0.5; p3=LV[list(t.vertices)]
    x0,y0=np.floor(uv.min(0)).astype(int); x1,y1=np.ceil(uv.max(0)).astype(int)
    xs,ys=np.meshgrid(np.arange(max(x0,0),min(x1,R-1)+1),np.arange(max(y0,0),min(y1,R-1)+1)); xs=xs.ravel(); ys=ys.ravel()
    A=np.array([[uv[0,0]-uv[2,0],uv[1,0]-uv[2,0]],[uv[0,1]-uv[2,1],uv[1,1]-uv[2,1]]])
    if abs(np.linalg.det(A))<1e-12: continue
    l=np.linalg.solve(A,np.vstack([xs-uv[2,0],ys-uv[2,1]])); l3=1-l[0]-l[1]
    m=(l[0]>=-0.02)&(l[1]>=-0.02)&(l3>=-0.02)
    if not m.any(): continue
    B=np.vstack([l[0],l[1],l3])[:,m].T.clip(0,1); B/=B.sum(1,keepdims=True)
    P.append(B@p3); IDX.append(np.vstack([ys[m],xs[m]]).T)
P=np.vstack(P); IDX=np.vstack(IDX)
print('TEXEL',len(P),round(time.time()-t0),flush=True)
col=np.zeros((len(P),4),np.float32)
for i,p in enumerate(P):
    loc,nor,fi,dist=bvh.find_nearest(Vector(p))
    a_,b_,c_=HV[VT[fi]]; v0=b_-a_; v1=c_-a_; v2=np.array(loc)-a_
    d00=v0@v0; d01=v0@v1; d11=v1@v1; d20=v2@v0; d21=v2@v1; den=d00*d11-d01*d01
    if den<=0: w=np.array([1/3,1/3,1/3])
    else:
        vv=(d11*d20-d01*d21)/den; ww=(d00*d21-d01*d20)/den; w=np.array([1-vv-ww,vv,ww]).clip(0,1); w/=w.sum()
    uv=w@HUV[LT[fi]]; x=(uv[0]%1)*HW-0.5; y=(uv[1]%1)*HH-0.5
    xi=int(np.floor(x)); yi=int(np.floor(y)); fx=x-xi; fy=y-yi
    xa=xi%HW; xb=(xi+1)%HW; ya=yi%HH; yb=(yi+1)%HH
    col[i]=(HT[ya,xa]*(1-fx)*(1-fy)+HT[ya,xb]*fx*(1-fy)+HT[yb,xa]*(1-fx)*fy+HT[yb,xb]*fx*fy)
out[IDX[:,0],IDX[:,1]]=col; filled[IDX[:,0],IDX[:,1]]=True
print('UEBERTRAGEN',round(time.time()-t0),flush=True)
for k in range(12):   # Rand auffüllen
    acc=np.zeros_like(out); cnt=np.zeros((R,R),np.float32)
    for dy,dx in [(-1,0),(1,0),(0,-1),(0,1),(-1,-1),(1,1),(-1,1),(1,-1)]:
        sh=np.roll(np.roll(out,dy,0),dx,1); sf=np.roll(np.roll(filled,dy,0),dx,1)
        acc+=sh*sf[...,None]; cnt+=sf
    new=(~filled)&(cnt>0); out[new]=acc[new]/cnt[new][:,None]; filled|=new
out[...,3]=1
import os.path
NAME=os.path.splitext(os.path.basename(dst))[0]
img=bpy.data.images.new(NAME,R,R); img.pixels[:]=out.ravel(); img.scale(1024,1024); img.pack()
mat=bpy.data.materials.new(NAME); mat.use_nodes=True; nt=mat.node_tree
tex=nt.nodes.new('ShaderNodeTexImage'); tex.image=img
pb=nt.nodes['Principled BSDF']; nt.links.new(tex.outputs['Color'],pb.inputs['Base Color']); pb.inputs['Roughness'].default_value=0.8
lm.materials.clear(); lm.materials.append(mat)
bpy.data.objects.remove(hi)
bpy.ops.export_scene.gltf(filepath=dst,export_format='GLB',export_image_format='JPEG',export_jpeg_quality=92)
print('FERTIG',round(time.time()-t0),flush=True)
