"""Skelett und Bewegungen für die Meshy-Monster v8 (Vorlage_Raw/Monster_Roh/Modelltests_v8), die keine Zweibeiner
und keine Schleime sind. Schleime: build_schleim.py, Zweibeiner: build_zweibeiner.py.
Aufruf: blender -b -P build_v8.py -- <art> <id>_statisch_roh.glb <ausgabe.glb>
art: kaefer (Panzerkäfer, sechs Beine) · schlange (Schlüpfling) · kobra (Schlangenkönigin) · wolke (Sturmwolke)
     · zauberin (Schlangenzauberin) · eule (Wolkeneule, Bosse v9)
     · geist, motte, katze, komet, krabbe8 (Kinderbosse v1, 17.12.2026: Mondgeistchen, Mondmotte, Sphinxkätzchen,
       Kometling, Trümmerkrabbe)

Die Rohmodelle sind ein einziges zusammenhängendes Netz (Meshy-Remesh, 10.000 Dreiecke). Die Gewichte entstehen
darum aus der Lage der Punkte (weich verlaufend, gleiche Lage = gleiches Gewicht, so reißen Textur-Nähte nicht auf).
Verkleinern danach mit tools/modelle_verkleinern.py auf das Budget (docs/MONSTER_EINBAU.md).

Nach dem Übernehmen der Knotenlage: Blick −Y, oben +Z, linke Seite der Figur −X. Bewegungen „Walk“ und „Attack“
(Schleife), wie bei allen Gegnern (game/scripts/battle/models.gd).
- kaefer: Root → Body → Head, sechs Beine (je ein Knochen von der Hüfte zur Spitze). Walk: Dreifuß-Gang (L1, R2, L3
  gegen R1, L2, R3), Körper wippt. Attack: bäumt sich vorn auf, Vorderbeine heben sich, dann Stoß nach vorn unten.
- schlange: Kette vom Schwanz zum Kopf entlang der Körpermitte. Walk: Welle läuft den Körper hinauf, Kopf bleibt
  ruhiger und schaut nach vorn, leichtes Wippen. Attack: zurückziehen und zubeißen (Kopf schnellt nach vorn unten).
- kobra: Schwanzringe unten bleiben am Boden (Coil), darüber Kette bis zum Kopf mit Schild und Krone. Walk: Ringe
  atmen, Oberkörper wiegt sich, Kopf bleibt vorn. Attack: Schild nach hinten aufrichten, dann Biss nach vorn unten.
- wolke: Root → Body (Wolke, Gesicht, Blitze), Fäuste links/rechts, Wirbel unten dreht sich eigenständig.
  Walk: schwebt auf und ab, Fäuste pendeln, Wirbel dreht. Attack: holt aus und stößt beide Fäuste nach vorn.
- eule: Root → Body (Körper, Krone, Kette), Flügel links/rechts, Füße links/rechts. Walk: watschelt (Körper kippt,
  Füße heben sich abwechselnd), Flügel schlagen leicht. Attack: Flügel hoch ausholen, dann Stoß nach vorn mit
  Flügelschlag.
- zauberin: Schwanzring (Tail) → Unterleib → Oberkörper → Kopf; Arme je Oberarm, Unterarm, Hand; sechs Schlangen
  (je Hals und Kopf) hängen am Kopf. Walk: gleitet, Ring atmet, Oberkörper wiegt sich, Hände zaubern, Schlangen
  wiegen sich versetzt. Attack: Schlangen ziehen zurück und beißen nacheinander nach vorn, Arme stoßen den Zauber
  nach vorn. Eingabe ist die schon verkleinerte Fassung (14.000 Dreiecke, eigene Abwicklung, Farbe vom
  hochaufgelösten Meshy-Modell übertragen: Vorlage_Raw/Monster_Roh/Modelltests_v8/werkzeug/zauberin_sauber.py).
- geist: Root → Body → Head, Tail (Spitze unten), Fäuste links/rechts. Walk: schwebt auf und ab, Spitze schwingt
  nach, Fäuste pendeln. Attack: holt aus und stößt beide Fäuste nach vorn.
- motte: Root → Body, Flügel links/rechts. Fly: Flügelschlag, Körper wippt gegen. Attack: Flügel hoch, Sturz nach vorn.
- katze: Root → Body → Head, Tail, vier Beine (je ein Knochen Hüfte → Pfote). Walk: Trab (diagonale Paare), Kopf
  nickt, Schwanz wedelt. Attack: duckt sich, springt mit erhobenen Vorderpfoten nach vorn und schlägt zu.
- komet: Root → Body (Kugel mit Kristallen), Schweif in zwei Gliedern. Fly: schwebt, wackelt, Schweif peitscht nach.
  Attack: zieht zurück, dann Stoß nach vorn, Schweif fliegt hinterher.
- krabbe8: Root → Body, vier Beine je Seite, Scheren links/rechts (eigene Netzteile über den Beinen). Walk: Beine
  im Wechsel (1 und 3 gegen 2 und 4), Scheren wiegen. Attack: Scheren hoch ausholen, dann nach vorn unten schlagen.
"""
import bpy, sys, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion

args = sys.argv[sys.argv.index('--') + 1:]
ART, src, out = args[0], args[1], args[2]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
scene = bpy.context.scene
body = [o for o in scene.objects if o.type == 'MESH'][0]
body.name = ART.capitalize()
me = body.data
mw = body.matrix_world.copy()
body.parent = None
me.transform(mw)
body.matrix_world = Matrix.Identity(4)
for o in [o for o in scene.objects if o != body]:
    bpy.data.objects.remove(o)
V = np.array([v.co[:] for v in me.vertices])
off = np.array([(V[:, 0].min() + V[:, 0].max()) / 2, (V[:, 1].min() + V[:, 1].max()) / 2, V[:, 2].min()])
for v in me.vertices:
    v.co -= Vector(off.tolist())
me.update()
V = V - off
H = V[:, 2].max()
W = V[:, 0].max()
print("GROESSE", np.round(V.max(0) - V.min(0), 3))
for img in bpy.data.images:
    if img.size[0] > 1024:
        img.scale(1024, 1024)
        img.pack()


def smooth(a, b, x):
    k = np.clip((x - a) / (b - a), 0.0, 1.0)
    return k * k * (3 - 2 * k)


BONES = []      # (name, head, tail, parent)
WT = {}         # name -> Gewichte je Punkt


def bone(name, h, t, parent=None):
    BONES.append((name, Vector(h), Vector(t), parent))


def centre(z0, band=None):
    """Mitte der Punkte in einer Höhe (für Ketten entlang des Körpers)."""
    band = band or 0.04 * H
    S = V[np.abs(V[:, 2] - z0) < band]
    return np.array([np.median(S[:, 0]), np.median(S[:, 1]), z0])


def chain_weights(names, zs, sel):
    """Zeltfunktionen in der Höhe: Knochen i trägt die Punkte um die Mitte seines Abschnitts, weich überblendet."""
    mids = [(zs[i] + zs[i + 1]) / 2 for i in range(len(names))]
    z = V[:, 2]
    for i, n in enumerate(names):
        w = np.ones(len(V))
        if i > 0:
            w *= smooth(mids[i - 1], mids[i], z)
        if i < len(names) - 1:
            w *= 1 - smooth(mids[i], mids[i + 1], z)
        WT[n] = WT.get(n, 0) + w * sel


# --- Skelett und Gewichte je Art ---------------------------------------------------------------------
if ART == "kaefer":
    hz = 0.3 * H
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0.3 * W, 0.4 * H), (0, -0.3 * W, 0.4 * H), "Root")
    bone("Head", (0, -0.55 * W, 0.35 * H), (0, -0.85 * W, 0.35 * H), "Body")
    # Beinmitten in y (Querschnitt unten außen), drei je Seite
    low = V[(V[:, 2] < 0.3 * H) & (np.abs(V[:, 0]) > 0.6 * W)]
    hist, edges = np.histogram(low[:, 1], bins=36, range=(-W, W))
    ys = []
    for k in np.argsort(-hist):
        y = (edges[k] + edges[k + 1]) / 2
        if hist[k] > 0 and all(abs(y - q) > 0.25 * W for q in ys):
            ys.append(y)
        if len(ys) == 3:
            break
    ys = sorted(ys)
    print("BEINE y", np.round(ys, 3))
    legw = smooth(0.5 * W, 0.6 * W, np.abs(V[:, 0])) * (1 - smooth(0.45 * H, 0.55 * H, V[:, 2]))
    near = np.argmin(np.abs(V[:, 1][:, None] - np.array(ys)[None, :]), axis=1)
    LEGS = []
    for side, s in (("L", -1), ("R", 1)):
        for i, y in enumerate(ys):
            n = f"Leg{side}{i + 1}"
            P = V[(np.sign(V[:, 0]) == s) & (near == i) & (legw > 0.5)]
            tip = P[np.argmax(np.abs(P[:, 0]))] if len(P) else np.array([s * 0.9 * W, y, 0])
            bone(n, (s * 0.5 * W, y, hz), (tip[0], tip[1], max(0.02, tip[2])), "Body")
            WT[n] = legw * (np.sign(V[:, 0]) == s) * (near == i)
            LEGS.append((n, s, i))
    headw = smooth(-0.55 * W, -0.68 * W, V[:, 1]) * (1 - legw)
    WT["Head"] = headw
    WT["Body"] = (1 - legw) * (1 - headw)

elif ART in ("schlange", "kobra"):
    coil = 0.0 if ART == "schlange" else 0.3 * H
    n = 4
    zs = [coil + (H - coil) * f for f in ((0, 0.22, 0.45, 0.66, 1.0) if ART == "schlange" else (0, 0.25, 0.5, 0.68, 1.0))]
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    parent = "Root"
    if ART == "kobra":
        bone("Coil", (0, 0, 0), (0, 0, coil), "Root")
        parent = "Coil"
    names = [f"Spine{i + 1}" for i in range(n - 1)] + ["Head"]
    for i, nm in enumerate(names):
        a = centre(zs[i] if i else zs[0] + 0.05 * H)
        b = centre(min(zs[i + 1], H - 0.05 * H))
        bone(nm, a, b, parent)
        parent = nm
    if ART == "kobra":
        cw = 1 - smooth(coil - 0.05 * H, coil + 0.1 * H, V[:, 2])
        WT["Coil"] = cw
        chain_weights(names, zs, 1 - cw)
    else:
        chain_weights(names, zs, np.ones(len(V)))

elif ART == "wolke":
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0, 0.45 * H), (0, 0, H), "Root")
    armw = smooth(0.43 * W, 0.5 * W, np.abs(V[:, 0])) * (1 - smooth(0.5 * H, 0.57 * H, V[:, 2]))
    # Fäuste reichen unten weiter nach innen als die Schultern: dort auch innen ganz zur Faust
    fist = smooth(0.3 * W, 0.36 * W, np.abs(V[:, 0])) * (1 - smooth(0.36 * H, 0.42 * H, V[:, 2])) * smooth(0.18 * H, 0.24 * H, V[:, 2])
    armw = np.maximum(armw, fist)
    for side, s in (("L", -1), ("R", 1)):
        P = V[(np.sign(V[:, 0]) == s) & (armw > 0.5)]
        sh = (s * 0.5 * W, float(np.median(P[:, 1])), 0.52 * H)
        hand = (float(np.median(P[:, 0])), float(np.median(P[:, 1])) - 0.1 * W, float(P[:, 2].min()) + 0.05 * H)
        bone("Arm" + side, sh, hand, "Body")
        WT["Arm" + side] = armw * (np.sign(V[:, 0]) == s)
    # Wirbel: nur der schmale Kegel unter dem Körper (rund um seine Achse), sonst reißt das Drehen die Fäuste mit
    low = V[V[:, 2] < 0.15 * H]
    vc = np.median(low[:, :2], axis=0)
    r = np.hypot(V[:, 0] - vc[0], V[:, 1] - vc[1])
    vw = (1 - smooth(0.22 * H, 0.3 * H, V[:, 2])) * (1 - smooth(0.2 * W, 0.27 * W, r)) * (1 - armw)
    bone("Vortex", (vc[0], vc[1], 0.3 * H), (vc[0], vc[1], 0.0), "Body")
    WT["Vortex"] = vw
    WT["Body"] = (1 - armw) * (1 - vw)
elif ART == "eule":
    # Wolkeneule (Bosse v9): runder Körper mit Krone, Flügel links/rechts, zwei Krallenfüße
    ax, z = np.abs(V[:, 0]), V[:, 2]
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0, 0.12 * H), (0, 0, H), "Root")
    wing = smooth(0.52 * W, 0.62 * W, ax) * smooth(0.3 * H, 0.38 * H, z)
    foot = 1 - smooth(0.07 * H, 0.13 * H, z)
    for side, s in (("L", -1), ("R", 1)):
        sel = np.sign(V[:, 0]) == s
        P = V[sel & (wing > 0.5)]
        bone("Wing" + side, (s * 0.55 * W, float(np.median(P[:, 1])), float(np.median(P[:, 2]))),
             (s * W, float(np.median(P[:, 1])), float(np.median(P[:, 2])) + 0.1 * H), "Body")
        WT["Wing" + side] = wing * sel
        F = V[sel & (foot > 0.5)]
        fc = (float(np.median(F[:, 0])), float(np.median(F[:, 1])), 0.12 * H)
        bone("Foot" + side, fc, (fc[0], fc[1], 0.0), "Root")
        WT["Foot" + side] = foot * sel * (1 - wing)
    WT["Body"] = (1 - wing) * (1 - foot)
elif ART == "zauberin":
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    ax = np.abs(x)
    # Rumpf: Ring am Boden, Unterleib, Oberkörper, Kopf (weich überblendet)
    TR = [("Tail", None, (0.14, 0.22)), ("Lower", (0.14, 0.22), (0.30, 0.38)), ("Spine", (0.30, 0.38), (0.60, 0.66)),
          ("Head", (0.60, 0.66), None)]
    trunk = {}
    for nm, lo, hi in TR:
        w = np.ones(len(V))
        if lo:
            w *= smooth(lo[0] * H, lo[1] * H, z)
        if hi:
            w *= 1 - smooth(hi[0] * H, hi[1] * H, z)
        trunk[nm] = w
    yc = lambda z0: float(centre(z0)[1])
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Tail", (0, yc(0.08 * H), 0.0), (0, yc(0.08 * H), 0.18 * H), "Root")
    bone("Lower", (0, yc(0.2 * H), 0.18 * H), (0, yc(0.34 * H), 0.34 * H), "Tail")
    bone("Spine", (0, yc(0.34 * H), 0.34 * H), (0, yc(0.62 * H), 0.62 * H), "Lower")
    bone("Head", (0, yc(0.62 * H), 0.62 * H), (0, yc(0.85 * H), 0.95 * H), "Spine")
    # Arme: seitlich außerhalb des Oberkörpers, zwischen Hüfte und Schulter
    armw = smooth(0.34 * W, 0.42 * W, ax) * (1 - smooth(0.52 * H, 0.58 * H, z)) * smooth(0.24 * H, 0.3 * H, z)
    SEG = {"Upper": (None, (0.58, 0.66)), "Fore": ((0.58, 0.66), (0.80, 0.86)), "Hand": ((0.80, 0.86), None)}
    for side, s in (("L", -1), ("R", 1)):
        A = (np.sign(x) == s) & (armw > 0.5)

        def at(f):
            P = V[A & (np.abs(ax - f * W) < 0.04 * W)]
            return (s * f * W, float(np.median(P[:, 1])), float(np.median(P[:, 2])))
        joints = [at(0.38), at(0.62), at(0.83), at(0.97)]
        print("ARM", side, np.round(joints, 3))
        for i, (nm, (lo, hi)) in enumerate(SEG.items()):
            bone(nm + side, joints[i], joints[i + 1], "Spine" if i == 0 else list(SEG)[i - 1] + side)
            w = armw * (np.sign(x) == s)
            if lo:
                w = w * smooth(lo[0] * W, lo[1] * W, ax)
            if hi:
                w = w * (1 - smooth(hi[0] * W, hi[1] * W, ax))
            WT[nm + side] = w
    # Schlangen: außerhalb des Kopfes oberhalb des Halsbands, je Seite drei (oben, Mitte, unten)
    snw = smooth(0.36 * W, 0.44 * W, ax) * smooth(0.6 * H, 0.64 * H, z)
    SNAKES = []
    guess = {1: (0.6, 0.93), 2: (0.8, 0.8), 3: (0.72, 0.66)}
    for side, s in (("L", -1), ("R", 1)):
        P0 = V[(np.sign(x) == s) & (snw > 0.5)]
        cen = np.array([[s * g[0] * W, 0.0, g[1] * H] for g in guess.values()])
        for it in range(15):                       # k-Mittel in (x, z): drei Schlangen je Seite
            lab = np.argmin(((P0[:, None, [0, 2]] - cen[None, :, [0, 2]]) ** 2).sum(2), 1)
            cen = np.array([P0[lab == k].mean(0) for k in range(3)])
        for k in range(3):
            P = P0[lab == k]
            out_ = P[np.argsort(-np.abs(P[:, 0]))[:max(10, len(P) // 4)]]
            headc = out_.mean(0)
            base = P[np.argmin(np.abs(P[:, 0]))]
            nm = f"Snake{side}{k + 1}"
            SNAKES.append((nm, s, k, base, headc))
            print("SCHLANGE", nm, "Ansatz", np.round(base, 3), "Kopf", np.round(headc, 3))
    # Punkte den Schlangen zuordnen: Abstand zur Linie Ansatz → Kopf, weich verteilt
    D = []
    for nm, s, k, base, headc in SNAKES:
        d = headc - base
        tt = np.clip(((V - base) @ d) / (d @ d), 0, 1)
        dist = np.linalg.norm(V - (base + tt[:, None] * d), axis=1) + 1e3 * (np.sign(x) != s)
        D.append((dist, tt))
    dist = np.stack([d for d, _ in D], 1)
    soft = np.exp(-((dist - dist.min(1, keepdims=True)) / (0.06 * W)) ** 2)
    soft /= soft.sum(1, keepdims=True)
    for i, (nm, s, k, base, headc) in enumerate(SNAKES):
        tt = D[i][1]
        hd = smooth(0.55, 0.75, tt)
        bone(nm + "Neck", base, base + 0.65 * (headc - base), "Head")
        bone(nm + "Bite", base + 0.65 * (headc - base), headc + 0.35 * (headc - base), nm + "Neck")
        WT[nm + "Neck"] = snw * soft[:, i] * (1 - hd)
        WT[nm + "Bite"] = snw * soft[:, i] * hd
    rest = (1 - armw) * (1 - snw)
    for nm in trunk:
        WT[nm] = trunk[nm] * rest
elif ART == "geist":
    # Mondgeistchen: runder Kopf mit Krone und Ohren über dem Körper, Spitze unten, zwei Fäuste seitlich
    ax, z = np.abs(V[:, 0]), V[:, 2]
    fist = smooth(0.58 * W, 0.68 * W, ax) * (1 - smooth(0.44 * H, 0.5 * H, z))
    head = smooth(0.44 * H, 0.52 * H, z) * (1 - fist)
    tail = (1 - smooth(0.1 * H, 0.2 * H, z)) * (1 - fist)
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0, 0.15 * H), (0, 0, 0.48 * H), "Root")
    bone("Head", (0, 0, 0.48 * H), (0, 0, H), "Body")
    bone("Tail", (0, 0, 0.2 * H), (0, 0, 0.0), "Body")
    for side, s in (("L", -1), ("R", 1)):
        P = V[(np.sign(V[:, 0]) == s) & (fist > 0.5)]
        c = np.median(P, axis=0)
        bone("Fist" + side, (s * 0.55 * W, float(c[1]), float(c[2]) + 0.05 * H), (float(c[0]), float(c[1]), float(c[2]) - 0.05 * H), "Body")
        WT["Fist" + side] = fist * (np.sign(V[:, 0]) == s)
    WT["Head"] = head
    WT["Tail"] = tail * (1 - head)
    WT["Body"] = (1 - fist) * (1 - head) * (1 - tail)
elif ART == "motte":
    # Mondmotte: schmaler Körper mit Fühlern, zwei große Flügel seitlich
    ax, z = np.abs(V[:, 0]), V[:, 2]
    wing = smooth(0.24 * W, 0.34 * W, ax)
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0, 0.1 * H), (0, 0, H), "Root")
    for side, s in (("L", -1), ("R", 1)):
        P = V[(np.sign(V[:, 0]) == s) & (wing > 0.5)]
        zc = float(np.median(P[:, 2]))
        bone("Wing" + side, (s * 0.26 * W, 0.0, zc), (s * W, 0.0, zc + 0.15 * H), "Body")
        WT["Wing" + side] = wing * (np.sign(V[:, 0]) == s)
    WT["Body"] = 1 - wing
elif ART == "katze":
    # Sphinxkätzchen: Kopf mit Nemes-Tuch vorn oben, Schwanz hinten (+Y), vier Beine
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    tail = smooth(0.68 * W, 0.8 * W, y) * smooth(0.28 * H, 0.34 * H, z)
    head = smooth(0.5 * H, 0.6 * H, z) * (1 - smooth(0.55 * W, 0.7 * W, y))
    leg = (1 - smooth(0.24 * H, 0.32 * H, z)) * (1 - tail)
    feet = V[z < 0.06 * H]
    ymid = float(np.median(feet[:, 1]))
    for it in range(20):                           # 2-Mittel in y: Grenze mitten zwischen Vorder- und Hinterpfoten
        ymid = 0.5 * (feet[feet[:, 1] < ymid, 1].mean() + feet[feet[:, 1] >= ymid, 1].mean())
    print("PFOTEN-GRENZE y", round(ymid, 3))
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0.5 * W, 0.42 * H), (0, -0.5 * W, 0.42 * H), "Root")
    hc = np.median(V[head > 0.5], axis=0)
    bone("Head", (0, float(hc[1]) + 0.2 * W, 0.55 * H), (0, float(hc[1]) - 0.3 * W, 0.8 * H), "Body")
    T = V[tail > 0.5]
    tt = T[np.argmax(T[:, 1] + T[:, 2])]
    bone("Tail", (0, 0.72 * W, 0.4 * H), (float(tt[0]), float(tt[1]), float(tt[2])), "Body")
    LEGS4 = []
    for fb, fs in (("F", -1), ("B", 1)):
        for side, s in (("L", -1), ("R", 1)):
            # weich geteilt (links/rechts und vorn/hinten), sonst reißt der Bauch zwischen den Beinen auf
            sel = smooth(-0.06 * W, 0.06 * W, s * x) * smooth(-0.12 * W, 0.12 * W, fs * (y - ymid))
            F = feet[(np.sign(feet[:, 0]) == s) & (np.sign(feet[:, 1] - ymid) == fs)]
            c = np.median(F, axis=0)
            n = "Leg" + fb + side
            bone(n, (float(c[0]), float(c[1]), 0.34 * H), (float(c[0]), float(c[1]), 0.0), "Body")
            WT[n] = leg * sel
            LEGS4.append((n, fb, s))
    WT["Head"] = head * (1 - leg)
    WT["Tail"] = tail
    WT["Body"] = (1 - leg) * (1 - head) * (1 - tail)
elif ART == "komet":
    # Kometling: Kugel mit Kristallkamm, Schweif nach hinten unten (+Y)
    y, z = V[:, 1], V[:, 2]
    ymax = V[:, 1].max()
    t1 = smooth(0.42 * ymax, 0.58 * ymax, y) * (1 - smooth(0.42 * H, 0.52 * H, z))
    t2 = t1 * smooth(0.68 * ymax, 0.8 * ymax, y)
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0, 0.2 * H), (0, 0, H), "Root")
    T = V[t1 > 0.5]
    zc = float(np.median(T[:, 2]))
    bone("Tail1", (0, 0.5 * ymax, zc), (0, 0.74 * ymax, zc), "Body")
    bone("Tail2", (0, 0.74 * ymax, zc), (0, ymax, zc), "Tail1")
    WT["Tail2"] = t2
    WT["Tail1"] = t1 * (1 - t2)
    WT["Body"] = 1 - t1
elif ART == "krabbe8":
    # Trümmerkrabbe: Panzer mit Kuppel, zwei erhobene Scheren vorn, vier Beine je Seite
    x, y, z = V[:, 0], V[:, 1], V[:, 2]
    ax = np.abs(x)
    claw = smooth(0.44 * W, 0.54 * W, ax) * smooth(0.36 * H, 0.44 * H, z)
    legw = smooth(0.5 * W, 0.6 * W, ax) * (1 - smooth(0.3 * H, 0.38 * H, z))
    bone("Root", (0, 0, 0), (0, 0, 0.1 * H))
    bone("Body", (0, 0.3 * W, 0.35 * H), (0, -0.3 * W, 0.35 * H), "Root")
    LEGS = []
    for side, s in (("L", -1), ("R", 1)):
        P = V[(np.sign(x) == s) & (legw > 0.5)]
        cen = np.quantile(P[:, 1], [0.12, 0.37, 0.63, 0.88])
        for it in range(20):                       # k-Mittel in y: vier Beine je Seite
            lab = np.argmin(np.abs(P[:, 1][:, None] - cen[None, :]), 1)
            cen = np.array([P[lab == k, 1].mean() for k in range(4)])
        print("BEINE", side, np.round(cen, 3))
        near = np.argmin(np.abs(y[:, None] - cen[None, :]), 1)
        for i in range(4):
            Q = P[lab == i]
            tip = Q[np.argmax(np.abs(Q[:, 0]))]
            n = f"Leg{side}{i + 1}"
            bone(n, (s * 0.5 * W, float(cen[i]), 0.3 * H), (float(tip[0]), float(tip[1]), max(0.02, float(tip[2]))), "Body")
            WT[n] = legw * (np.sign(x) == s) * (near == i)
            LEGS.append((n, s, i))
        C = V[(np.sign(x) == s) & (claw > 0.5)]
        top = C[np.argmax(C[:, 2])]
        bone("Claw" + side, (s * 0.55 * W, float(np.median(C[:, 1])), 0.42 * H), (float(top[0]), float(top[1]), float(top[2])), "Body")
        WT["Claw" + side] = claw * (np.sign(x) == s)
    WT["Body"] = (1 - claw) * (1 - legw)
else:
    raise SystemExit("unbekannte Art " + ART)

bpy.ops.object.armature_add(enter_editmode=True, location=(0, 0, 0))
arm_ob = bpy.context.object
arm_ob.name = "Armature"
eb = arm_ob.data.edit_bones
eb.remove(eb[0])
for nm, h, t, p in BONES:
    b = eb.new(nm)
    b.head, b.tail = h, t
    if p:
        b.parent = eb[p]
bpy.ops.object.mode_set(mode='OBJECT')

names = [nm for nm in WT]
Wt = np.stack([np.broadcast_to(WT[nm], (len(V),)) for nm in names], 1).astype(float)
# Punkte ohne jedes Gewicht (genau auf der Mittellinie zwischen zwei Seiten) folgen dem Körper, sonst bleiben sie
# beim Bewegen stehen und ziehen Spitzen
if "Body" in names:
    Wt[Wt.sum(1) < 1e-4, names.index("Body")] = 1.0
Wt /= np.maximum(Wt.sum(1, keepdims=True), 1e-6)
for gi, nm in enumerate(names):
    g = body.vertex_groups.new(name=nm)
    for vi in np.nonzero(Wt[:, gi] > 0.002)[0]:
        g.add([int(vi)], float(Wt[vi, gi]), 'REPLACE')
mod = body.modifiers.new("Armature", 'ARMATURE')
mod.object = arm_ob
body.parent = arm_ob

# --- Bewegungen --------------------------------------------------------------------------------------
pose = arm_ob.pose
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)


def reset():
    for pb in pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = Quaternion()
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)
    bpy.context.view_layer.update()


def rot(name, axis_, deg_):
    """Knochen um eine Weltachse durch seinen Kopf drehen (Kinder drehen mit). +X: Vorderseite (−Y) nach unten."""
    pb = pose.bones[name]
    cur = arm_ob.matrix_world @ pb.matrix
    q = Quaternion(Vector(axis_).normalized(), math.radians(deg_))
    m = Matrix.Translation(cur.translation) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cur.translation) @ cur
    pb.matrix = arm_ob.matrix_world.inverted() @ m
    bpy.context.view_layer.update()


def move(name, offset):
    pb = pose.bones[name]
    cur = arm_ob.matrix_world @ pb.matrix
    pb.matrix = arm_ob.matrix_world.inverted() @ (Matrix.Translation(Vector(offset)) @ cur)
    bpy.context.view_layer.update()


def scale(name, s):
    pose.bones[name].scale = s
    bpy.context.view_layer.update()


def keyall(frame):
    for pb in pose.bones:
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("location", frame=frame)
        pb.keyframe_insert("scale", frame=frame)


scene.render.fps = 30
arm_ob.animation_data_create()


def make(name, length, fn, steps=None):
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    arm_ob.animation_data.action = act
    steps = steps or length
    for i in range(steps + 1):
        t = i / steps
        reset()
        fn(t)
        keyall(round(t * length))


def ease(x):
    x = min(1.0, max(0.0, x))
    return x * x * (3 - 2 * x)


def bump(t, a, b):
    """0 außerhalb [a, b], dazwischen weicher Buckel bis 1."""
    if t <= a or t >= b:
        return 0.0
    return math.sin(math.pi * (t - a) / (b - a))


S2 = 2 * math.pi
if ART == "kaefer":
    def walk(t):
        move("Root", (0, 0, 0.02 * H * abs(math.sin(S2 * 2 * t))))
        rot("Body", Y, 2.0 * math.sin(S2 * t))
        rot("Head", Z, 4 * math.sin(S2 * t))
        for n, s, i in LEGS:
            grp = (i % 2 == 0) == (s < 0)          # L1, R2, L3 gemeinsam
            p = t + (0.0 if grp else 0.5)
            fwd = math.cos(S2 * p)                   # 1 = ganz vorn
            lift = max(0.0, -math.sin(S2 * p))       # gehoben, solange das Bein nach vorn schwingt
            rot(n, Z, -s * 16 * fwd)
            rot(n, Y, -s * 22 * lift)
    make("Walk", 20, walk)

    def attack(t):
        up = ease(t / 0.4) if t < 0.4 else (1 - ease((t - 0.4) / 0.12)) if t < 0.52 else 0.0
        hit = bump(t, 0.4, 0.8)
        rot("Body", X, -16 * up + 10 * hit)
        move("Root", (0, 0.04 * W * up - 0.08 * W * hit, 0))
        rot("Head", X, -8 * up + 18 * hit)
        for n, s, i in LEGS:
            if i == 0:
                rot(n, Y, -s * 35 * up)
                rot(n, Z, -s * 20 * up)
    make("Attack", 27, attack)

elif ART in ("schlange", "kobra"):
    chain = [nm for nm in names if nm.startswith("Spine")]
    kob = ART == "kobra"

    def walk(t):
        if kob:
            scale("Coil", (1 + 0.04 * math.sin(S2 * t), 1 + 0.04 * math.sin(S2 * t), 1 - 0.05 * math.sin(S2 * t)))
        else:
            move("Root", (0, 0, 0.03 * H * abs(math.sin(S2 * t))))
        amp = 7 if kob else 11
        total = 0.0
        for i, nm in enumerate(chain):
            a = amp * math.sin(S2 * (t - 0.18 * i))
            rot(nm, Y, a)
            rot(nm, X, (2 if kob else 3) * math.sin(S2 * 2 * t + i))
            total += a
        rot("Head", Y, -0.8 * total)                # Kopf bleibt nach vorn ausgerichtet
        rot("Head", Z, (6 if kob else 8) * math.sin(S2 * (t - 0.6)))
    make("Walk", 30 if kob else 24, walk)

    def attack(t):
        back = ease(t / 0.4) if t < 0.4 else (1 - ease((t - 0.4) / 0.1)) if t < 0.5 else 0.0
        strike = bump(t, 0.42, 0.85)
        for i, nm in enumerate(chain):
            rot(nm, X, -(4 + 2 * i) * back + (4 + 3 * i) * strike)
        rot("Head", X, -8 * back + 14 * strike)
        if kob:
            scale("Head", (1 + 0.08 * back, 1, 1 + 0.04 * back))   # Schild spreizt sich
            scale("Coil", (1 + 0.03 * strike, 1 + 0.03 * strike, 1 - 0.04 * strike))
        move("Root", (0, -0.05 * W * strike, 0))
    make("Attack", 30 if kob else 27, attack)

elif ART == "wolke":
    def spin(t, turns=1.0):
        # eigenständig drehender Wirbel: eine volle Umdrehung je Schleife (feine Schritte, sonst Rückwärtsdrehung)
        rot("Vortex", Z, -360 * turns * t)

    def walk(t):
        move("Root", (0, 0, 0.04 * H * math.sin(S2 * t)))
        rot("Body", Y, 3 * math.sin(S2 * t))
        rot("Body", X, 3)
        rot("ArmL", X, 12 * math.sin(S2 * t))
        rot("ArmR", X, -12 * math.sin(S2 * t))
        spin(t)
    make("Walk", 32, walk, steps=32)

    def attack(t):
        wind = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.1)) if t < 0.45 else 0.0
        punch = bump(t, 0.38, 0.85)
        move("Root", (0, -0.08 * W * punch, 0.02 * H * wind))
        rot("Body", X, -8 * wind + 14 * punch)
        for side, s in (("L", -1), ("R", 1)):
            rot("Arm" + side, X, 12 * wind - 18 * punch)
            move("Arm" + side, (0, -0.04 * W * punch, 0))
            rot("Arm" + side, Y, s * 15 * wind)
        spin(t, 2.0)
    make("Attack", 32, attack, steps=32)

elif ART == "eule":
    def flap(t, amp, base=0.0):
        for side, s in (("L", -1), ("R", 1)):
            rot("Wing" + side, Y, -s * (base + amp * math.sin(S2 * t)))

    def walk(t):
        # watschelt: Körper kippt von Fuß zu Fuß, Füße heben sich abwechselnd, Flügel schlagen leicht
        rot("Body", Y, 6 * math.sin(S2 * t))
        move("Root", (0, 0, 0.03 * H * abs(math.sin(S2 * t))))
        move("FootL", (0, 0, 0.05 * H * max(0.0, math.sin(S2 * t))))
        move("FootR", (0, 0, 0.05 * H * max(0.0, -math.sin(S2 * t))))
        flap(2 * t, 10)
    make("Walk", 32, walk, steps=32)

    def attack(t):
        # Flügel hoch ausholen, dann mit Flügelschlag nach vorn stoßen
        wind = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.12)) if t < 0.47 else 0.0
        strike = bump(t, 0.38, 0.85)
        move("Root", (0, -0.1 * W * strike, 0.04 * H * wind))
        rot("Body", X, -10 * wind + 16 * strike)
        for side, s in (("L", -1), ("R", 1)):
            rot("Wing" + side, Y, -s * (40 * wind - 20 * strike))
            rot("Wing" + side, Z, s * 25 * strike)
    make("Attack", 32, attack, steps=32)

elif ART == "zauberin":
    def snakes(t, back=0.0, strike=None):
        for nm, s, k, base, headc in SNAKES:
            ph = 0.17 * k + (0.5 if s > 0 else 0.0)
            sw = math.sin(S2 * (t + ph))
            if strike is None:                       # wiegen
                rot(nm + "Neck", Z, -s * 7 * sw)
                rot(nm + "Neck", X, 5 * math.sin(S2 * (t + ph) + 1.2))
                rot(nm + "Bite", X, 6 * math.sin(S2 * (t + ph) + 2.0))
            else:                                    # zurückziehen, dann nacheinander zubeißen
                st = strike(k + (0 if s < 0 else 0.5))
                rot(nm + "Neck", X, -12 * back + 10 * st)
                rot(nm + "Neck", Z, s * 8 * back - s * 17 * st)
                move(nm + "Neck", (0, -0.07 * W * st, 0))
                rot(nm + "Bite", X, -14 * back + 24 * st)

    def arms(lift, fwd, flick):
        for side, s in (("L", -1), ("R", 1)):
            rot("Upper" + side, Y, -s * lift)
            rot("Upper" + side, Z, -s * fwd)
            rot("Fore" + side, Z, -s * 0.5 * fwd)
            rot("Hand" + side, Y, -s * flick)

    def walk(t):
        sn = math.sin(S2 * t)
        move("Root", (0, 0, 0.015 * H * math.sin(S2 * 2 * t)))
        scale("Tail", (1 + 0.03 * sn, 1 + 0.03 * sn, 1 - 0.04 * sn))
        rot("Lower", Y, 4 * sn)
        rot("Spine", Y, -3 * sn)
        rot("Spine", X, 2)
        rot("Head", Z, 4 * math.sin(S2 * (t - 0.3)))
        snakes(t)
        for side, s in (("L", -1), ("R", 1)):
            p = math.sin(S2 * (t + (0 if s < 0 else 0.5)))
            rot("Upper" + side, Y, -s * 8 * p)
            rot("Hand" + side, Y, -s * 14 * math.sin(S2 * (t + 0.2 + (0 if s < 0 else 0.5))))
    make("Walk", 32, walk)

    def attack(t):
        back = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.1)) if t < 0.45 else 0.0
        strike = lambda k: bump(t, 0.38 + 0.03 * k, 0.8 + 0.03 * k)
        cast = bump(t, 0.4, 0.9)
        rot("Lower", X, -3 * back + 5 * cast)
        rot("Spine", X, -6 * back + 10 * cast)
        move("Root", (0, -0.05 * W * cast, 0))
        rot("Head", X, -4 * back + 6 * cast)
        snakes(t, back, strike)
        arms(18 * back - 6 * cast, -12 * back + 38 * cast, 20 * back - 25 * cast)
    make("Attack", 32, attack)

elif ART == "geist":
    def walk(t):
        sn = math.sin(S2 * t)
        move("Root", (0, 0, 0.04 * H * sn))
        rot("Body", Y, 4 * sn)
        rot("Head", Y, -3 * sn)
        rot("Head", X, 3 * math.sin(S2 * 2 * t))
        rot("Tail", Y, -10 * math.sin(S2 * (t - 0.15)))
        rot("Tail", X, -6 * math.sin(S2 * (t - 0.3)))
        rot("FistL", X, 14 * sn)
        rot("FistR", X, -14 * sn)
        move("FistL", (0, 0, 0.02 * H * math.sin(S2 * (t + 0.25))))
        move("FistR", (0, 0, 0.02 * H * math.sin(S2 * (t + 0.75))))
    make("Walk", 32, walk)

    def attack(t):
        wind = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.1)) if t < 0.45 else 0.0
        punch = bump(t, 0.38, 0.85)
        move("Root", (0, -0.12 * W * punch, 0.03 * H * wind))
        rot("Body", X, -8 * wind + 12 * punch)
        rot("Head", X, -4 * wind + 6 * punch)
        rot("Tail", X, 10 * wind - 12 * punch)
        for side, s in (("L", -1), ("R", 1)):
            move("Fist" + side, (s * 0.06 * W * wind, 0.12 * W * wind - 0.3 * W * punch, 0.04 * H * wind))
    make("Attack", 32, attack)

elif ART == "motte":
    def flap(t, amp, base=0.0):
        for side, s in (("L", -1), ("R", 1)):
            rot("Wing" + side, Y, -s * (base + amp * math.sin(S2 * t)))

    def fly(t):
        move("Root", (0, 0, -0.05 * H * math.sin(S2 * 2 * t)))
        rot("Body", X, 3 * math.sin(S2 * 2 * t + 1.0))
        flap(2 * t, 32, 6)
    make("Fly", 24, fly, steps=24)

    def attack(t):
        wind = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.12)) if t < 0.47 else 0.0
        strike = bump(t, 0.38, 0.85)
        move("Root", (0, 0.06 * W * wind - 0.16 * W * strike, 0.08 * H * wind - 0.06 * H * strike))
        rot("Body", X, -12 * wind + 18 * strike)
        for side, s in (("L", -1), ("R", 1)):
            rot("Wing" + side, Y, -s * (45 * wind - 30 * strike))
            rot("Wing" + side, Z, s * 20 * strike)
    make("Attack", 32, attack)

elif ART == "katze":
    def walk(t):
        for n, fb, s in LEGS4:
            diag = (fb == "F") == (s < 0)           # vorn links + hinten rechts gemeinsam
            p = t + (0.0 if diag else 0.5)
            fwd = math.cos(S2 * p)
            lift = max(0.0, -math.sin(S2 * p))
            rot(n, X, -22 * fwd)
            move(n, (0, 0, 0.06 * H * lift))
        move("Root", (0, 0, 0.02 * H * abs(math.sin(S2 * 2 * t))))
        rot("Body", Y, 2 * math.sin(S2 * t))
        rot("Head", X, 4 * math.sin(S2 * 2 * t))
        rot("Tail", Z, 14 * math.sin(S2 * t))
        rot("Tail", X, -5 * math.sin(S2 * 2 * t))
    make("Walk", 20, walk)

    def attack(t):
        crouch = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.1)) if t < 0.45 else 0.0
        leap = bump(t, 0.38, 0.88)
        move("Root", (0, -0.25 * W * leap, -0.04 * H * crouch + 0.1 * H * leap))
        rot("Body", X, 6 * crouch - 14 * leap)
        rot("Head", X, 8 * crouch + 10 * leap)
        for n, fb, s in LEGS4:
            if fb == "F":
                rot(n, X, -50 * leap)
                move(n, (0, 0, 0.06 * H * leap))
            else:
                rot(n, X, 20 * leap)
        rot("Tail", X, -15 * crouch + 20 * leap)
        rot("Tail", Z, 12 * math.sin(S2 * 2 * t))
    make("Attack", 27, attack)

elif ART == "komet":
    def fly(t):
        sn = math.sin(S2 * t)
        move("Root", (0, 0, 0.05 * H * sn))
        rot("Body", Y, 6 * math.sin(S2 * t + 0.5))
        rot("Body", X, 3 * math.sin(S2 * 2 * t))
        rot("Tail1", Z, 14 * math.sin(S2 * (t - 0.15)))
        rot("Tail2", Z, 18 * math.sin(S2 * (t - 0.3)))
        rot("Tail1", X, -6 * math.sin(S2 * (t - 0.2)))
    make("Fly", 24, fly)

    def attack(t):
        back = ease(t / 0.35) if t < 0.35 else (1 - ease((t - 0.35) / 0.1)) if t < 0.45 else 0.0
        hit = bump(t, 0.38, 0.85)
        move("Root", (0, 0.1 * W * back - 0.3 * W * hit, 0.04 * H * back))
        rot("Body", X, -10 * back + 18 * hit)
        rot("Tail1", X, 12 * back - 16 * hit)
        rot("Tail2", X, 10 * back - 14 * hit)
        rot("Tail2", Z, 12 * math.sin(S2 * 2 * t))
    make("Attack", 27, attack)

elif ART == "krabbe8":
    def walk(t):
        move("Root", (0, 0, 0.02 * H * abs(math.sin(S2 * 2 * t))))
        rot("Body", Y, 2.5 * math.sin(S2 * t))
        for n, s, i in LEGS:
            grp = (i % 2 == 0) == (s < 0)
            p = t + (0.0 if grp else 0.5)
            fwd = math.cos(S2 * p)
            lift = max(0.0, -math.sin(S2 * p))
            rot(n, Z, -s * 14 * fwd)
            rot(n, Y, -s * 20 * lift)
        for side, s in (("L", -1), ("R", 1)):
            rot("Claw" + side, X, 5 * math.sin(S2 * (t + (0 if s < 0 else 0.5))))
            rot("Claw" + side, Y, -s * 4 * math.sin(S2 * 2 * t))
    make("Walk", 24, walk)

    def attack(t):
        up = ease(t / 0.4) if t < 0.4 else (1 - ease((t - 0.4) / 0.12)) if t < 0.52 else 0.0
        hit = bump(t, 0.4, 0.82)
        rot("Body", X, -8 * up + 8 * hit)
        move("Root", (0, 0.03 * W * up - 0.08 * W * hit, 0))
        for side, s in (("L", -1), ("R", 1)):
            rot("Claw" + side, X, -30 * up + 40 * hit)
            rot("Claw" + side, Z, s * 10 * up)
    make("Attack", 27, attack)

arm_ob.animation_data.action = None
reset()
print("BEWEGUNGEN", sorted(a.name for a in bpy.data.actions), "KNOCHEN", [b[0] for b in BONES])
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                          export_yup=True, export_apply=False, export_force_sampling=True)
print("FERTIG", out)
