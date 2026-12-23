#!/usr/bin/env python3
"""Balance-Labor auf GitHub: ein Teil der Testkämpfe aus labor/auftrag.json.  lauf.py <teil> <aus.raw>
auftrag.json: {name, teile, jobs: [[Zusatz-Argumente, Angaben für die Ergebniszeile], …]}; Umgebung GODOT = Programm."""
import concurrent.futures as cf, json, os, re, subprocess, sys, threading
H = os.path.dirname(os.path.abspath(__file__)); A = json.load(open(H + "/auftrag.json"))
teil, aus = int(sys.argv[1]), sys.argv[2]; lock = threading.Lock(); G = os.environ["GODOT"]
jobs = A["jobs"][teil::A["teile"]]
def kampf(j):
    c = [G, "--headless", "--fixed-fps", "60", "--path", H + "/../game", "--", "--autotest", "--pull"] + j[0]
    try: o = subprocess.run(c, capture_output=True, text=True, timeout=1200).stdout
    except subprocess.TimeoutExpired: o = ""
    z = next((x for x in o.splitlines() if x.startswith("AUTOTEST")), "")
    if not z: print("KEIN ERGEBNIS", j, o[-300:], flush=True); return 1
    v = dict(re.findall(r"(\w+)=(\S+)", z)); q = v["fence"].split("/")
    t = json.dumps(dict(j[1], win=v["result"] == "win", time=float(v["time"]), wave=v.get("wave"), shield=round(float(q[0]) / max(1, float(q[1])), 3)))
    with lock: open(aus, "a").write(t + "\n"); print("ERG " + t, flush=True)
    return 0
with cf.ThreadPoolExecutor(os.cpu_count() or 4) as ex: f = sum(ex.map(kampf, jobs))
print("fertig", len(jobs), "ohne Ergebnis", f); sys.exit(1 if f > len(jobs) // 10 else 0)
