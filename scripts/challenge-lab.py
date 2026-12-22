#!/usr/bin/env python3
"""Challenge-Labor: stimmt das Gegnerleben der drei Kisten je Planet ab und misst alle Spielergruppen
(docs/KONZEPT_CHALLENGE.md, Vorgaben des Nutzers vom 22.12.2026).

  GODOT=/pfad/zu/godot python3 scripts/challenge-lab.py suchen --raw suche.raw [--runden 6] [--planeten 1-16]
      sucht je Planet und Kiste den Faktor auf das Leben des Boss-Levels, bei dem die Zielgruppe so oft gewinnt wie in
      ZIEL (schrittweise: nach jeder Runde logistische Schätzung aus allen Läufen). Gibt HP-Faktoren aus.
  GODOT=… python3 scripts/challenge-lab.py messen --raw messung.raw --seeds 3 [--kisten 1,2,3]
      misst alle Gruppen mit den Werten, die in game/scripts/challenge_data.gd stehen; --profil-level=N: Helden vom
      Stand vor Level N statt „gerade auf diesem Planeten“ (z. B. 71 für jemanden, der auf Planet 8 ist)

Die Rohdatei nimmt jeden Lauf sofort auf; ein neuer Start spielt nur, was fehlt.
"""
import argparse, collections, concurrent.futures, json, math, os, re, subprocess

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
KISTEN = {1: "einfach", 2: "mittel", 3: "schwer"}
# Kiste: (Gruppe, nach der gestimmt wird; gewünschte Siegquote beim ersten Versuch; Startwert)
ZIEL = {1: ("sparsam", 0.80, 0.9), 2: ("sparsam", 0.45, 1.1), 3: ("zahlend", 0.37, 1.7)}
STEIL = 8.0    # so steil fällt die Siegquote mit dem Logarithmus des Gegnerlebens (Annahme)
STREU = 0.5    # so unsicher ist der Startwert (Logarithmus)


def lauf(p, kiste, profil, seed, hp=1.0, stand=0):
    game = os.path.join(ROOT, "game")
    cmd = [os.environ.get("GODOT", "godot"), "--headless", "--fixed-fps", "60", "--path", game, "--", "--autotest",
           f"--level={p * 10}", f"--seed={seed}", "--pull", f"--profile={profil}", f"--challenge={kiste}",
           f"--challenge-hp={hp:.4f}", f"--profil-level={stand or min(p * 10 + 1, 160)}"]
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=900).stdout
    except subprocess.TimeoutExpired:
        return None
    m = re.search(r"^AUTOTEST .*?result=(\w+) time=(\S+) wave=(\S+) .*?fence=(\d+)/(\d+)", out, re.M)
    if not m:
        return None
    return {"p": p, "k": kiste, "g": profil, "seed": seed, "hp": round(hp, 4), "stand": stand, "win": m[1] == "win",
            "time": float(m[2]), "wave": m[3], "fence": int(m[4]) / max(1, int(m[5]))}


def schaetze(rs, kiste):
    """Faktor mit der gewünschten Siegquote: wahrscheinlichster Wert aus allen Läufen und dem Startwert"""
    _, q, start = ZIEL[kiste]
    best, arg = -1e9, 0.0
    for i in range(-200, 201):
        x = math.log(start) + i * 0.01
        ll = -((x - math.log(start)) / STREU) ** 2 / 2
        for r in rs:
            z = math.log(q / (1 - q)) - STEIL * (math.log(r["hp"]) - x)
            ll += -math.log1p(math.exp(-z)) if r["win"] else -math.log1p(math.exp(z))
        if ll > best:
            best, arg = ll, x
    return math.exp(arg)


def zahlen(s):
    out = []
    for t in s.split(","):
        a, _, b = t.partition("-")
        out += range(int(a), int(b or a) + 1)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("was", choices=["suchen", "messen"])
    ap.add_argument("--raw", required=True)
    ap.add_argument("--planeten", default="1-16")
    ap.add_argument("--kisten", default="1,2,3")
    ap.add_argument("--profile", default="sparsam,durchschnitt,zahlend")
    ap.add_argument("--runden", type=int, default=6)
    ap.add_argument("--seeds", type=int, default=3)
    ap.add_argument("--profil-level", type=int, default=0)
    ap.add_argument("--parallel", type=int, default=os.cpu_count() or 4)
    a = ap.parse_args()
    alle = [json.loads(z) for z in open(a.raw) if z.strip()] if os.path.exists(a.raw) else []
    ps, ks = zahlen(a.planeten), zahlen(a.kisten)
    f = open(a.raw, "a")

    def spiele(jobs):
        with concurrent.futures.ThreadPoolExecutor(a.parallel) as ex:
            for r in concurrent.futures.as_completed([ex.submit(lauf, *j) for j in jobs]):
                if r.result():
                    alle.append(r.result())
                    f.write(json.dumps(r.result()) + "\n")
                    f.flush()

    if a.was == "suchen":
        for runde in range(a.runden):
            jobs = []
            for p in ps:
                for k in ks:
                    da = [r for r in alle if r["p"] == p and r["k"] == k]
                    x = schaetze(da, k)
                    for s in (2 * runde + 1, 2 * runde + 2):
                        if not any(r["seed"] == s for r in da):
                            jobs.append((p, k, ZIEL[k][0], s, x))
            spiele(jobs)
            print(f"Runde {runde + 1} fertig, {len(alle)} Läufe", flush=True)
        for p in ps:
            print(p, *[f"{KISTEN[k]} {schaetze([r for r in alle if r['p'] == p and r['k'] == k], k):.2f}" for k in ks])
        return
    gruppen = a.profile.split(",")
    da = {(r["p"], r["k"], r["g"], r["seed"], r["stand"]) for r in alle}
    spiele([(p, k, g, s, 1.0, a.profil_level) for s in range(1, a.seeds + 1) for p in ps for k in ks for g in gruppen
            if (p, k, g, s, a.profil_level) not in da])
    by = collections.defaultdict(list)
    for r in alle:
        if r["stand"] == a.profil_level:
            by[(r["p"], r["k"], r["g"])].append(r)
    quote = lambda rs: f"{100 * sum(r['win'] for r in rs) / len(rs):.0f} %" if rs else "–"
    print("| Planet | " + " | ".join(f"{KISTEN[k]} {g}" for k in ks for g in gruppen) + " |")
    print("|---|" + "---|" * (len(ks) * len(gruppen)))
    for p in ps + ["alle"]:
        z = [quote([r for q in (ps if p == "alle" else [p]) for r in by[(q, k, g)]]) for k in ks for g in gruppen]
        print(f"| {p} | " + " | ".join(z) + " |")


if __name__ == "__main__":
    main()
