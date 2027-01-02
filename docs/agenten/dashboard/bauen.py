"""Baut das Planeten-Dashboard (seite/index.html) aus dem Entwurf (Vorlage_Raw/Neue_Planeten_v1/bauen.py) und stand.py.
Aufruf: python3 docs/agenten/dashboard/bauen.py
Die Freigaben des Nutzers liegen in der Datenbank der Seite (Sammlung „entscheidungen“, Verlauf „verlauf“), nicht hier."""
import json, os, shutil, sys
H=os.path.dirname(os.path.abspath(__file__)); N=os.path.join(H,'../../../Vorlage_Raw/Neue_Planeten_v1')
sys.path[:0]=[H,N]; sys.dont_write_bytecode=True
import importlib.util
sp=importlib.util.spec_from_file_location('entwurf',N+'/bauen.py'); E=importlib.util.module_from_spec(sp); sp.loader.exec_module(E)
import stand
T2L=['Test im Spiel','Live']; FIG=['Entwurf','Bild','Ansichten','3D-Modell','Animation']+T2L; FELD=['Entwurf','Bild']+T2L; PORTAL=['Boss-Porträt']+T2L
P=[]
def teil(pid,key,gr,name,text,stufen,img='',link=1):
    d=dict(id=f'{pid}-{key}',g=gr,n=name,b=text,s=stufen,img=img,i=0,z='pruefen' if pid=='burger' else 'bereit',t=stand.T0,h='')
    d.update(stand.TEILE.get(d['id'],{})); return d
for p in E.PL:
    q=p['id']; T=[]
    for wi,(wn,wl,ms,b) in enumerate(p['w']):
        for mi,m in enumerate(ms): T.append(teil(q,f'monster-{wi+1}{mi+1}','Monster',m[0],f'{m[1].capitalize()} · {m[2]} · {m[3]}. {m[5]}',FIG))
        T.append(teil(q,'boss-gross' if wi else 'boss-klein','Bosse',b['n'],f"{'Großer' if wi else 'Kleiner'} Boss. {b['a'][0]}: {b['a'][1]} Wut – {b['b'][0]}: {b['b'][1]}",FIG,b['img']))
    a,m2=p['feld'].split('Die Mauer',1)
    rest=m2.split('. ',1)
    bruecke,_,kul=a.partition(', ')
    T.append(teil(q,'hintergrund','Hintergrund','Schlachtfeld',p['stim']+' '+stand.KULISSE[q],FELD))
    T.append(teil(q,'symbol','Hintergrund','Planetensymbol','Der kleine Planet für die Planeten-Auswahl.',FELD))
    T.append(teil(q,'bruecke','Brücke','Brücke und Plattform',stand.BRUECKE[q],FELD))
    T.append(teil(q,'feature','Highlights',p['fe'][0]+' (Feature-Monster)',p['fe'][2],FIG))
    T.append(teil(q,'eigenheit','Highlights',p['eig'][0]+' (Besonderheit)',p['eig'][1],FELD))
    T.append(teil(q,'portal','Portal','Portal','Das Portal auf dem Abenteuer-Pfad zeigt ein rundes Bild des Bosses. Es entsteht aus dem fertigen 3D-Modell.',PORTAL))
    T.append(teil(q,'mauer','Mauer','Mauer','Die Mauer'+rest[0].rstrip('.')+'.',FELD))
    P.append(dict(id=q,nr=p['nr'],n=p['n'],lv=p['lv'],f=p['sw'][:3],img=[x[3]['img'] for x in p['w'] if x[3]['img']][-1],t=T))
P.insert(0,stand.wueste(FIG,FELD,PORTAL))
os.makedirs(H+'/seite',exist_ok=True)
for f in os.listdir(N+'/seite'):
    if f.endswith('.webp'): shutil.copy(f'{N}/seite/{f}',f'{H}/seite/{f}')
from PIL import Image
for src,z in ((N+'/bosse/wueste_gross.webp','wueste_gross'),):
    im=Image.open(src).convert('RGB'); im.thumbnail((760,760)); im.save(f'{H}/seite/{z}.webp',quality=82)
im=Image.open(N+'/../Wuestenbosse_Referenz_v1/kleiner_boss_ansichten.png').convert('RGB').crop((40,60,790,930)); im.thumbnail((700,760)); im.save(H+'/seite/wueste_klein.webp',quality=82)
im=Image.open(N+'/../Wueste_Planet_v1/desert_dunes.png').convert('RGB').crop((0,0,780,1169)); im.thumbnail((620,930)); im.save(H+'/seite/wueste_feld.webp',quality=80)
ids=[x['id'] for p in P for x in p['t']]; assert len(ids)==len(set(ids))
assert all(k in ids for k in stand.TEILE)
j=lambda x:json.dumps(x,ensure_ascii=False).replace('<','\\u003c')
t=open(H+'/vorlage.html').read()
open(H+'/seite/index.html','w').write(t.replace('/*P*/',j(P)).replace('/*V*/',j(stand.VERLAUF)))
print(len(ids),'Teile')
