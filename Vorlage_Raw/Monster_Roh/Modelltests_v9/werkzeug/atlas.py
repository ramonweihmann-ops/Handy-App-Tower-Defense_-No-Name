# Abwicklung mit xatlas für zauberin_sauber.py: liest V,F aus npz, schreibt UV je Dreiecksecke (F,3,2)
import sys,numpy as np,xatlas
d=np.load(sys.argv[1]); V=d['V'].astype(np.float32); F=d['F'].astype(np.uint32)
at=xatlas.Atlas(); at.add_mesh(V,F)
po=xatlas.PackOptions(); po.resolution=int(sys.argv[3]); po.padding=3; po.bilinear=True; po.blockAlign=False; po.bruteForce=True
co=xatlas.ChartOptions(); co.max_iterations=4
at.generate(co,po)
vm,idx,uv=at[0]
print('ATLAS Teile',at.chart_count,'Nutzung',at.utilization)
np.save(sys.argv[2],uv[idx])   # (F,3,2)
