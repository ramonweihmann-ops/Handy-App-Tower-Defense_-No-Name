#!/usr/bin/env python3
"""Alle Abschnitte aus scripts/test.sh, höchstens vier zugleich und jeder mit eigenem HOME (eigener Spielstand).
Aufruf: GODOT=<Programm> scripts/test_parallel.py [Ordner für Protokolle] [Teil des Namens, nur diese Abschnitte]
Das Spiel wird vorher in den Protokollordner kopiert, am Projekt kann also weitergearbeitet werden.
Letzte Zeile: „GESAMT n Abschnitte, Fehler: […]“."""
import os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else tempfile.mkdtemp(prefix="spieltest-")
only = sys.argv[2] if len(sys.argv) > 2 else ""
godot = os.environ.get("GODOT", "godot")
text = open(ROOT + "/scripts/test.sh").read().split("exit $fail")[0]
heads = [m.start() for m in re.finditer(r'^echo "== ', text, re.M)]
parts = [text[a:b] for a, b in zip(heads, heads[1:] + [len(text)])]
parts = [p for p in parts if only in p.split("\n")[0]]
work = out + "/projekt"
if os.path.isdir(work):
    shutil.rmtree(work)
for d in ["game", "server"]:
    shutil.copytree(f"{ROOT}/{d}", f"{work}/{d}", symlinks=True)  # sonst startet tsc aus node_modules/.bin nicht
subprocess.run([godot, "--headless", "--path", work + "/game", "--import"], capture_output=True)


def run(i):
    home = f"{out}/home{i}"
    os.makedirs(home, exist_ok=True)
    t = time.time()
    script = "set -uo pipefail\nfail=0\n" + parts[i] + "\nexit $fail"
    r = subprocess.run(["bash", "-c", script], cwd=work, env={**os.environ, "HOME": home, "GODOT": godot}, capture_output=True, text=True)
    log = r.stdout + r.stderr
    open(f"{out}/{i:02d}.txt", "w").write(log)
    name = parts[i].split("==")[1].strip()
    print("ok    " if r.returncode == 0 else "FEHLER", round(time.time() - t), "s", name, flush=True)
    return name if r.returncode or "SCRIPT ERROR" in log else None


with ThreadPoolExecutor(4) as ex:
    bad = [n for n in ex.map(run, range(len(parts))) if n]
print(f"GESAMT {len(parts)} Abschnitte, Fehler: {bad}")
sys.exit(1 if bad else 0)
