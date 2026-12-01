# Monster und Bosse der Planeten 13–15 (Welten 25–30), Wunsch des Nutzers vom 01.12.2026: „gerne nachbauen und mit
# mir abstimmen, es reicht auch ein Boss pro Planet“. Vorlage: Entwürfe von ChatGPT vom 09.11.2026
# (Vorlage_Raw/Gegner_51_150_v1/Freigabe_v3_2026_11_09/planet_13_uebersicht.png bis planet_15_uebersicht.png):
#   Geistermond     Geisterlein (leicht), Laternenflatterer (mittel), Steinritter (stark), Mondgeist (Boss)
#   Tempelplanet    Skarabäus-Krabbler, Maskenflieger, Steinwächter, Tempelkoloss
#   Schwarzes Loch  Schattenkugel, Leerenflügler, Sternenpanzer, Schlundwächter
# Je Planet dieselben vier Figuren in beiden Welten (das Spiel ordnet sie über GameData.WORLDS den Gegnerarten zu).
# Gebaut wie die übrigen Monster je Welt (tools/monster/monster_aufsatz.py): vorhandenes Grundmodell mit Skelett und
# Bewegungen, Haut im Raum neu bemalt, eigene Teile an den Knochen. Erste Fassung zur Abstimmung.
# Aufruf: blender -b -P tools/monster/planeten_13_15.py -- <variante> <ziel.glb>
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from monster_aufsatz import *
from mathutils import Euler


def body_masks(T):
    """Farbbereiche der Grundmodelle ohne Zweibeiner-Skelett (Tentakler, Panzerkäfer): rot, türkis, beige, weiß"""
    px = T["px"]
    hh, s, v = hsv(px)
    return {
        "red": np.maximum(hue_mask(px, 0.02, 0.06, 0.35), hue_mask(px, 0.97, 0.05, 0.3)),
        "teal": hue_mask(px, 0.49, 0.08, 0.3),
        "beige": np.clip((0.6 - s) / 0.1, 0, 1) * np.clip((v - 0.5) / 0.1, 0, 1) * hue_mask(px, 0.11, 0.07, 0.08),
        "white": np.clip((0.15 - s) / 0.06, 0, 1) * np.clip((v - 0.8) / 0.06, 0, 1),
        "dark": np.clip((0.2 - v) / 0.06, 0, 1),
    }


def keep_wings(body, x_min=0.5):
    """vom Tentakler nur die Flügel behalten: Flächen weiter als x_min seitlich, ohne die roten Greifzangen (die
    Farbe wird am Original geprüft, bevor die Haut neu bemalt ist: deshalb vor commit() aufrufen)"""
    mw = body.matrix_world
    m, tex, img, px = body_texture(body)
    h, w = px.shape[:2]
    red = np.maximum(hue_mask(px, 0.02, 0.06, 0.35), hue_mask(px, 0.97, 0.05, 0.3))
    uvl = body.data.uv_layers.active.data
    bm = bmesh.new(); bm.from_mesh(body.data); bm.faces.ensure_lookup_table()
    kill = []
    for f, poly in zip(bm.faces, body.data.polygons):
        u = sum(uvl[li].uv.x for li in poly.loop_indices) / len(poly.loop_indices)
        v = sum(uvl[li].uv.y for li in poly.loop_indices) / len(poly.loop_indices)
        if abs((mw @ f.calc_center_median()).x) < x_min or red[min(h - 1, int(v * h)), min(w - 1, int(u * w))] > 0.5:
            kill.append(f)
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(body.data); bm.free(); body.data.update()


def keep_faces(body, keep):
    """Flächen des Grundmodells nach Farbe behalten (keep(px) > 0.5 an der Flächenmitte der Textur), Rest löschen.
    Damit bleiben z. B. beim Tentakler nur die Flügel, und der Körper wird durch ein eigenes Teil ersetzt."""
    m, tex, img, px = body_texture(body)
    h, w = px.shape[:2]
    k = keep(px)
    uvl = body.data.uv_layers.active.data
    bm = bmesh.new(); bm.from_mesh(body.data); bm.faces.ensure_lookup_table()
    kill = []
    for f, poly in zip(bm.faces, body.data.polygons):
        u = sum(uvl[li].uv.x for li in poly.loop_indices) / len(poly.loop_indices)
        v = sum(uvl[li].uv.y for li in poly.loop_indices) / len(poly.loop_indices)
        if k[min(h - 1, max(0, int(v * h))), min(w - 1, max(0, int(u * w)))] < 0.5:
            kill.append(f)
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    loose = [v for v in bm.verts if not v.link_faces]
    bmesh.ops.delete(bm, geom=loose, context='VERTS')
    bm.to_mesh(body.data); bm.free(); body.data.update()


def glow_eyes(c, sep, r, mat, parts, brow_mat=None, tilt=0.6, squash=(1.35, 0.45, 0.55)):
    """schmale, leuchtende Augen ohne Pupille (streng, nicht süß), darüber kantige Brauen"""
    for s_ in (-1, 1):
        e = sphere("Auge%d" % s_, (0, 0, 0), r, squash); e.location = c + Vector((s_ * sep, 0, 0)); e.rotation_euler = (0, math.radians(s_ * -15), 0)
        parts.append(give(e, mat))
        if brow_mat is not None:
            parts.append(angry_brows("Braue%d" % s_, c + Vector((s_ * sep * 0.25, -r * 0.25, r * 0.75)), s_, r * 1.15, brow_mat, tilt=tilt))


def stone(T, mask, base, seed, freq=7.0, line=(0.2, 0.26, 0.28), var=0.25):
    """Stein in großen, ruhigen Blöcken mit feinen dunklen Fugen (kein Leuchten)"""
    P = T["P"]
    edge, cid = worley3(P, freq, seed)
    col = np.asarray(base, np.float32) * ((1 - var / 2) + var * cid)[..., None] * (0.94 + (fbm3(P, 25.0, seed + 3, 2)[..., None] - 0.5) * 0.12)
    paint(T, mask, col, keep_shading=0.4)
    paint(T, mask * np.clip(1 - edge / 0.006, 0, 1), line, keep_shading=0.0)


def angry_brows(name, c, s_, r, mat, tilt=0.6):
    """schräge, kantige Braue über einem Auge (innen tief, außen hoch)"""
    a = c + Vector((-s_ * r * 0.2, -r * 0.1, -r * tilt * 0.3)); b = c + Vector((s_ * r * 1.2, 0.0, r * tilt * 0.6))
    o = tube(name, [tuple(a), tuple(a.lerp(b, 0.5) + Vector((0, -r * 0.05, r * 0.05))), tuple(b)], [r * 0.32, r * 0.36, r * 0.22], segs=6)
    for pl in o.data.polygons:
        pl.use_smooth = False
    return give(o, mat)


def eye_pair(c, sep, r, M, parts, brow=True, brow_mat=None, squash=(1.2, 0.5, 0.85)):
    for s_ in (-1, 1):
        e = sphere("Auge%d" % s_, (0, 0, 0), r, squash); e.location = c + Vector((s_ * sep, 0, 0)); e.rotation_euler = (0, math.radians(s_ * -18), 0)
        parts.append(give(e, M["eye"]))
        parts.append(give(sphere("Pupille%d" % s_, tuple(c + Vector((s_ * sep * 0.88, -r * 0.42, -r * 0.05))), r * 0.38), M["pupil"]))
        if brow:
            parts.append(angry_brows("Braue%d" % s_, c + Vector((s_ * sep * 0.35, -r * 0.2, r * 0.95)), s_, r * 1.1, brow_mat or M["brow"]))


def crescent(name, c, R, r, mat, a0=-200, a1=40, tilt=(90, 0, 0)):
    """Mondsichel: Bogen von a0 bis a1 Grad, in der Mitte dick, an den Enden spitz"""
    pts, radii = [], []
    n = 22
    rot = Euler([math.radians(t) for t in tilt]).to_matrix()
    for i in range(n):
        t = i / (n - 1)
        a = math.radians(a0 + (a1 - a0) * t)
        pts.append(tuple(Vector(c) + rot @ Vector((R * math.cos(a), R * math.sin(a), 0))))
        radii.append(r * math.sin(math.pi * t) ** 0.8 + 0.002)
    radii[0] = radii[-1] = 0.0
    return give(tube(name, pts, radii, segs=12), mat)


def plate(name, c, size, mat, rot=(0, 0, 0)):
    """flache, kantige Rüstungsplatte (abgeflachte Kugel mit wenigen Flächen, wirkt wie gehauener Stein)"""
    o = sphere(name, (0, 0, 0), 1.0, size, segs=(10, 6))
    o.location = c; o.rotation_euler = [math.radians(a) for a in rot]
    for pl in o.data.polygons:
        pl.use_smooth = False
    return give(o, mat)


def own_blob(name, prof, mat, arm, top_bone="Top", body_bone="Body", split=0.12, span=0.3, tex=None):
    """eigener runder Körper auf dem Schleimling-Skelett (wie das Nebelirrlicht): Drehkörper aus einem Profil"""
    g = lathe(name, prof, segs=48)
    if tex is not None:
        lathe_texture(mat, tex)
    give(g, mat)
    bpy.context.view_layer.update()
    skin_to(g, arm, lambda c: {top_bone: smooth01((c.z - split) / span), body_bone: 1 - smooth01((c.z - split) / span)})
    return g


def grad_tex(top, bottom, seed, noise=0.18, H_=512, W_=512):
    vv = np.linspace(0, 1, H_)[:, None] * np.ones((1, W_))
    col = gradient(top, bottom, vv)
    col = np.clip(col + ((fbm(H_, W_, 6, seed) - 0.5) * noise)[..., None], 0, 1)
    arr = np.ones((H_, W_, 4), np.float32); arr[..., :3] = col
    return arr


# ---------------------------------------------------------------- Geistermond (Welten 25 und 26)

def mond_mats():
    return {
        "stone": look("Mondstein", (0.36, 0.47, 0.5), rough=0.6),
        "stone2": look("Mondstein2", (0.28, 0.37, 0.4), rough=0.65),
        "silver": look("Mondsilber", (0.8, 0.83, 0.88), rough=0.3, metal=0.75),
        "gem": look("Mondamethyst", (0.55, 0.3, 0.88), rough=0.1, emit=(0.45, 0.2, 0.8), strength=0.8),
        "mint": look("Mondlicht", (0.55, 0.98, 0.78), rough=0.25, emit=(0.4, 0.95, 0.7), strength=1.6),
        "eye": look("Mondauge", (0.3, 0.95, 0.65), rough=0.2, emit=(0.25, 0.95, 0.6), strength=1.8),
        "pupil": look("MondPupille", (0.05, 0.08, 0.1), rough=0.3),
        "brow": look("Mondbraue", (0.42, 0.24, 0.68), rough=0.45),
        "ghost": look("Mondgeisthaut", (0.5, 0.72, 0.68), rough=0.45, emit=(0.25, 0.5, 0.45), strength=0.25),
    }


def mond_body(T, R, seed, suit=(0.3, 0.4, 0.43)):
    stone(T, R["skin"], (0.36, 0.47, 0.5), seed)
    stone(T, R["purple"] * (1 - R["head"]), suit, seed + 1, freq=6.0)
    paint(T, R["yellow"] * R["head"], (0.26, 0.34, 0.36), keep_shading=0.4)   # keine Zähne: strenger, geschlossener Mund
    paint(T, R["purple"] * R["head"], (0.3, 0.4, 0.43), keep_shading=0.5)
    paint(T, R["grey"], (0.55, 0.3, 0.85), keep_shading=0.5)
    glow(T, R["grey"] * 0.4, (0.45, 0.2, 0.8))
    eyes = R["white"] * R["head"]
    paint(T, eyes, (0.6, 1.0, 0.8), keep_shading=0.2)
    glow(T, eyes, (0.45, 1.0, 0.75))
    collar = np.maximum(R["white"] * (1 - R["head"]), R["collar"])
    paint(T, collar, (0.8, 0.83, 0.88), keep_shading=0.5)


def limb_guards(arm, mat, gem_mat, r):
    """Unterarm- und Knieschienen aus Metall mit kleinem Stein"""
    parts = []
    for side in ("Left", "Right"):
        for bone, t, rr in (("mixamorig:%sForeArm" % side, 0.55, r), ("mixamorig:%sLeg" % side, 0.08, r * 1.05)):
            c = bone_pt(arm, bone, t)
            o = sphere("Schiene" + bone, (0, 0, 0), rr, (1.0, 1.0, 1.3), segs=(10, 6))
            o.location = c + Vector((0, -rr * 0.25, 0))
            for pl in o.data.polygons:
                pl.use_smooth = False
            attach(give(o, mat), arm, bone)
            attach(gem("Schienenstein" + bone, c + Vector((0, -rr * 1.15, 0)), Vector((0, -1, 0)), rr * 0.35, gem_mat), arm, bone)


def silver_helmet(body, arm, M, h, w, gem_r, bone="mixamorig:Head"):
    """kantiger Silberhelm mit Mittelgrat und Amethyst vorn"""
    p, n = head_top(body, 0.0, 0.0)
    if p is None:
        return
    parts = [plate("Helm", p + Vector((0, 0, -h * 0.25)), (w, w * 1.05, h), M["silver"])]
    parts.append(plate("Helmgrat", p + Vector((0, 0, h * 0.4)), (w * 0.22, w * 0.8, h * 0.6), M["silver"]))
    q, m = front_pt(body, 0.0, p.z - h * 0.35)
    if q is not None:
        parts.append(gem("Helmstein", q + m * gem_r * 0.3 + Vector((0, 0, 0)), m, gem_r, M["gem"]))
    attach(join_parts(parts, "Silberhelm"), arm, bone)


def shoulder_plates(body, arm, M, size, mat, edge_mat=None, spike=None):
    for s_, side in ((1, "Left"), (-1, "Right")):
        a0 = bone_pt(arm, "mixamorig:%sArm" % side)
        p, n = surface(body, (a0.x, a0.y, a0.z + 0.2), (0, 0, -1))
        c = (p if p is not None else a0) + Vector((s_ * 0.02, 0, 0.01))
        parts = [plate("Schulter" + side, c, (size, size * 1.05, size * 0.55), mat, rot=(0, -s_ * 22, 0))]
        if edge_mat is not None:
            parts.append(give(torus("Schulterkante" + side, tuple(c + Vector((0, 0, -size * 0.1))), size * 0.95, size * 0.1, rot=(0, -s_ * 22, 0), segs=24), edge_mat))
        if spike is not None:
            parts.append(give(horn("Schulterzacke" + side, tuple(c + Vector((s_ * size * 0.3, 0, size * 0.2))), tuple(c + Vector((s_ * size * 0.75, 0, size * 0.7))),
                                   tuple(c + Vector((s_ * size * 1.05, 0, size * 1.25))), size * 0.28, n=8), spike))
        attach(join_parts(parts, "Schulterplatte" + side), arm, "mixamorig:%sArm" % side)


@variante("mond_geisterlein", "schleimling")
def geisterlein(arm, body):
    """Geistermond, leicht: Geisterlein – kleiner Geisterkopf mit Kapuze aus Mondstein, Silberhelm mit Amethyst, spitzen
    mintgrünen Ohren, schmalen, mint leuchtenden Augen unter strengen Brauen und einem Geisterschweif, der sich unten
    einrollt. Eigene Figur auf dem Schleimling-Skelett."""
    M = mond_mats()
    prof = [(0.62, 0.0), (0.6, 0.08), (0.55, 0.16), (0.47, 0.22), (0.38, 0.24), (0.29, 0.23), (0.21, 0.19), (0.15, 0.13), (0.1, 0.08), (0.06, 0.04), (0.03, 0.0)]
    g = own_blob("Geisterlein", prof, M["ghost"], arm, split=0.2, span=0.25,
                 tex=grad_tex((0.24, 0.4, 0.42), (0.42, 0.66, 0.6), 251))
    for v in g.data.vertices:                      # Schweif: unten nach hinten gezogen
        if v.co.z < 0.18:
            t = (0.18 - v.co.z) / 0.18
            v.co.y += 0.1 * t * t
    parts = []
    p, n = surface(g, (0, -2.0, 0.36), (0, 1, 0))
    glow_eyes(p + Vector((0, 0.01, 0.0)), 0.085, 0.045, M["eye"], parts, brow_mat=M["brow"])
    for s_ in (-1, 1):
        parts.append(fin("Ohr%d" % s_, p + Vector((s_ * 0.19, 0.07, 0.03)), (s_ * 1.0, 0.2, 0.3), 0.14, 0.045, M["mint"], curl=0.1))
    # Helm sitzt auf dem Oberkopf (Kapuzenrand) und reicht vorn bis zur Stirn
    parts.append(plate("Helm", Vector((0, 0.02, 0.53)), (0.21, 0.22, 0.12), M["silver"]))
    parts.append(plate("Helmgrat", Vector((0, 0.0, 0.61)), (0.045, 0.17, 0.07), M["silver"]))
    parts.append(gem("Helmstein", p + Vector((0, -0.04, 0.12)), Vector((0, -1, 0.4)), 0.055, M["gem"]))
    tail = [give(tendril("Schweif", (0.0, 0.1, 0.06), (0.0, 0.6, -0.6), 0.22, 0.06, 1.3, seed=5), M["ghost"])]
    attach(join_parts(parts, "Geisterlein_Kopf"), arm, "Top")
    attach(join_parts(tail, "Geisterlein_Schweif"), arm, "Body")
    dampen_scale(arm, ("Body", "Top"), 0.5)
    remove_body(body)


@variante("mond_flatterer", "tentakler")
def laternenflatterer(arm, body):
    """Geistermond, mittel: Laternenflatterer – fliegende Laterne aus Mondstein und Silber: achteckiger Körper mit mint
    leuchtendem Fenster, in dem die Augen unter strengen Brauen sitzen, Silberkappen oben und unten mit Amethyst,
    steinerne Fledermausflügel. Vom Tentakler bleiben nur die Flügel, die Laterne ersetzt den Körper."""
    M = mond_mats()
    keep_wings(body, 0.45)
    T = texels(body); K = body_masks(T)
    paint(T, K["teal"], gradient((0.24, 0.34, 0.36), (0.42, 0.55, 0.56), fbm3(T["P"], 4.0, 262, 3)), keep_shading=0.45)
    paint(T, K["beige"], (0.8, 0.83, 0.88), keep_shading=0.5)
    commit(T, strength=1.0)
    c = bone_pt(arm, "Bone_001", 0.5)
    parts = []
    R_, H_ = 0.5, 0.42
    win = lathe("Laternenfenster", [(H_, 0.0), (H_, R_ * 0.92), (-H_, R_ * 0.92), (-H_, 0.0)], segs=8)
    for pl in win.data.polygons:
        pl.use_smooth = False
    win.location = c; win.rotation_euler = (0, 0, math.pi / 8); parts.append(give(win, M["mint"]))
    for k in range(8):                                   # Silberstreben an den Kanten
        a = k * math.pi / 4
        parts.append(give(tube("Strebe%d" % k, [tuple(c + Vector((R_ * math.cos(a), R_ * math.sin(a), H_ + 0.02))),
                                                tuple(c + Vector((R_ * math.cos(a), R_ * math.sin(a), -H_ - 0.02)))], [0.035, 0.035], segs=6), M["silver"]))
    top_prof = [(0.3, 0.0), (0.24, R_ * 0.35), (0.1, R_ * 0.8), (0.07, R_ * 1.12), (0.0, R_ * 1.12)]
    for k, prof in enumerate((top_prof, [(-z, r) for z, r in reversed(top_prof)])):   # Kappen oben und unten
        cap = lathe("Kappe%d" % k, prof, segs=8)
        for pl in cap.data.polygons:
            pl.use_smooth = False
        cap.location = c + Vector((0, 0, H_ if k == 0 else -H_)); cap.rotation_euler = (0, 0, math.pi / 8)
        parts.append(give(cap, M["silver"]))
    parts.append(gem("Laternenstein", c + Vector((0, 0, H_ + 0.3)), Vector((0, 0, 1)), 0.07, M["gem"]))
    parts.append(gem("Laternenstein2", c + Vector((0, 0, -H_ - 0.3)), Vector((0, 0, -1)), 0.06, M["gem"]))
    glow_eyes(c + Vector((0, -R_ * 0.95, 0.04)), 0.12, 0.07, M["pupil"], parts, brow_mat=M["brow"], squash=(1.3, 0.35, 0.75))
    attach(join_parts(parts, "Laterne"), arm, "Bone_001")


@variante("mond_ritter", "brecher")
def steinritter(arm, body):
    """Geistermond, stark: Steinritter – massiger Ritter aus blaugrauem Mondstein: Silberrüstung, große Schulterplatten
    mit mintgrünen Zacken, Silberhelm mit Grat, Brustschild mit mint leuchtender Mondsichel und Amethyst am Gürtel"""
    M = mond_mats()
    T = texels(body); R = regions(T, arm)
    mond_body(T, R, 271, suit=(0.3, 0.4, 0.43))
    commit(T, strength=1.5)
    silver_helmet(body, arm, M, 0.16, 0.19, 0.045)
    shoulder_plates(body, arm, M, 0.13, M["silver"], spike=M["mint"])
    limb_guards(arm, M["silver"], M["gem"], 0.09)
    sp = bone_pt(arm, "mixamorig:Spine2", 0.4)
    p, n = front_pt(body, 0.0, sp.z)
    if p is not None:
        parts = [plate("Brustschild", p + n * 0.02, (0.17, 0.05, 0.15), M["silver"], rot=(0, 0, 0))]
        parts.append(crescent("Brustmond", p + n * 0.06, 0.08, 0.025, M["mint"]))
        q, m = front_pt(body, 0.0, bone_pt(arm, "mixamorig:Hips", 0.5).z + 0.05)
        if q is not None:
            parts.append(gem("Guertelstein", q + m * 0.02, m, 0.06, M["gem"]))
        attach(join_parts(parts, "Brustschild"), arm, "mixamorig:Spine2")


@variante("mond_geist", "koloss")
def mondgeist(arm, body):
    """Geistermond (Welten 25 und 26), Boss: Mondgeist – riesiger Wächter aus Mondstein mit großer mintgrüner Mondsichel
    über dem Kopf, spitzen Ohren, strengem Gesicht mit mint leuchtenden Augen, Silberrüstung mit Amethysten, mintgrünen
    Zacken an den Schultern und einem langen Brustschild mit zwei kleinen Mondsicheln"""
    M = mond_mats()
    T = texels(body); R = regions(T, arm)
    mond_body(T, R, 281)
    commit(T, strength=1.5)
    koloss_arms(arm, body, M["stone"], M["stone2"], M["silver"], rim=M["gem"], cuff_style="stulpe", fingers=3)
    c0, half = cut_head(body)
    R_ = max(half.x, half.z) * 0.95
    hc = c0 + Vector((0, -0.02, 0.0))
    parts = [plate("Kopf", hc, (R_ * 0.9, R_ * 0.85, R_ * 1.05), M["stone"])]
    parts.append(plate("Kinn", hc + Vector((0, -R_ * 0.25, -R_ * 0.6)), (R_ * 0.55, R_ * 0.45, R_ * 0.35), M["stone"]))
    glow_eyes(hc + Vector((0, -R_ * 0.8, R_ * 0.1)), R_ * 0.32, R_ * 0.14, M["eye"], parts, brow_mat=M["brow"])
    for s_ in (-1, 1):
        parts.append(fin("Ohr%d" % s_, hc + Vector((s_ * R_ * 0.8, 0, R_ * 0.25)), (s_ * 1.0, 0.1, 0.55), R_ * 0.8, R_ * 0.25, M["stone2"], curl=0.1))
    parts.append(gem("Stirnstein", hc + Vector((0, -R_ * 0.8, R_ * 0.62)), Vector((0, -1, 0.5)), R_ * 0.2, M["gem"]))
    parts.append(crescent("Mondsichel", hc + Vector((0, R_ * 0.1, R_ * 1.9)), R_ * 1.0, R_ * 0.35, M["mint"], a0=-210, a1=30))
    attach(join_parts(parts, "Mondgeist_Kopf"), arm, "mixamorig:Head")
    shoulder_plates(body, arm, M, 0.2, M["silver"], spike=M["mint"])
    limb_guards(arm, M["silver"], M["gem"], 0.1)
    sp = bone_pt(arm, "mixamorig:Spine2", 0.3)
    p, n = front_pt(body, 0.0, sp.z)
    if p is not None:
        sh = [plate("Brustschild", p + n * 0.03 + Vector((0, 0, -0.12)), (0.2, 0.05, 0.3), M["silver"])]
        sh.append(gem("Bruststein", p + n * 0.08 + Vector((0, 0, 0.06)), n, 0.07, M["gem"]))
        for s_ in (-1, 1):
            sh.append(crescent("Schildmond%d" % s_, p + n * 0.08 + Vector((s_ * 0.1, 0, -0.14)), 0.05, 0.016, M["mint"], a0=-110 + (0 if s_ < 0 else 180), a1=110 + (0 if s_ < 0 else 180)))
        attach(join_parts(sh, "Mondgeist_Brust"), arm, "mixamorig:Spine2")


# ---------------------------------------------------------------- Tempelplanet (Welten 27 und 28)

def tempel_mats():
    return {
        "sand": look("Sandstein", (0.86, 0.7, 0.48), rough=0.7),
        "sand2": look("Sandstein2", (0.76, 0.6, 0.4), rough=0.75),
        "gold": look("Tempelgold", (1.0, 0.74, 0.22), rough=0.25, metal=0.85),
        "teal": look("Tempeltuerkis", (0.12, 0.72, 0.68), rough=0.3, emit=(0.05, 0.4, 0.38), strength=0.3),
        "eye": look("Tempelauge", (0.98, 0.96, 0.9), rough=0.25),
        "pupil": look("TempelPupille", (0.08, 0.06, 0.12), rough=0.3),
        "brow": look("Tempelbraue", (0.25, 0.2, 0.62), rough=0.4),
    }


def tempel_body(T, R, seed):
    stone(T, R["skin"], (0.86, 0.7, 0.48), seed, freq=6.0, line=(0.55, 0.42, 0.28))
    stone(T, R["purple"] * (1 - R["head"]), (0.78, 0.62, 0.42), seed + 1, freq=5.0, line=(0.5, 0.38, 0.25))
    paint(T, R["yellow"] * R["head"], (0.62, 0.48, 0.32), keep_shading=0.4)
    paint(T, R["purple"] * R["head"], (0.78, 0.62, 0.42), keep_shading=0.5)
    paint(T, R["grey"], (1.0, 0.74, 0.22), keep_shading=0.5)
    collar = np.maximum(R["white"] * (1 - R["head"]), R["collar"])
    paint(T, collar, (1.0, 0.74, 0.22), keep_shading=0.5)


def headdress(body, arm, M, w, h, bone="mixamorig:Head"):
    """Kopfschmuck: goldener Kronenaufsatz mit türkiser Mittelbahn, seitliche Goldplatten"""
    p, n = head_top(body, 0.0, 0.0)
    if p is None:
        return
    parts = [plate("Kopfschmuck", p + Vector((0, 0.0, h * 0.2)), (w, w * 0.8, h), M["gold"])]
    parts.append(plate("Kopfbahn", p + Vector((0, -w * 0.35, h * 0.25)), (w * 0.25, w * 0.3, h * 0.9), M["teal"]))
    for s_ in (-1, 1):
        parts.append(plate("Seitenplatte%d" % s_, p + Vector((s_ * w * 0.95, 0.0, -h * 0.6)), (w * 0.22, w * 0.6, h * 0.8), M["gold"], rot=(0, s_ * 10, 0)))
    attach(join_parts(parts, "Kopfschmuck"), arm, bone)


@variante("tempel_skarabaeus", "panzerkaefer")
def skarabaeus(arm, body):
    """Tempelplanet, leicht: Skarabäus-Krabbler – kleiner Tempelkäfer mit türkisem Panzer und goldenen Bändern,
    Sandsteinkörper, Beinen mit Goldspitzen und strengen indigoblauen Brauen"""
    M = tempel_mats()
    T = texels(body); K = body_masks(T)
    P = T["P"]
    band = np.clip(1 - np.abs(np.sin(P[..., 1] * 26.0)) / 0.25, 0, 1)
    paint(T, K["teal"], (0.12, 0.72, 0.68), keep_shading=0.45)
    paint(T, K["teal"] * band, (1.0, 0.74, 0.22), keep_shading=0.4)
    mid = np.clip(1 - np.abs(P[..., 0]) / 0.025, 0, 1)
    paint(T, K["teal"] * mid, (1.0, 0.74, 0.22), keep_shading=0.4)
    stone(T, K["red"], (0.86, 0.7, 0.48), 301, freq=10.0, line=(0.55, 0.42, 0.28))
    paint(T, K["beige"], (1.0, 0.74, 0.22), keep_shading=0.5)
    commit(T, strength=1.0)
    h0 = bone_pt(arm, "Head", 0.4)
    q, m = surface(body, (0.0, -1.5, h0.z + 0.03), (0, 1, 0))
    parts = []
    if q is not None:
        for s_ in (-1, 1):
            parts.append(angry_brows("Braue%d" % s_, q + Vector((s_ * 0.05, -0.01, 0.03)), s_, 0.04, M["brow"]))
    attach(join_parts(parts, "Brauen"), arm, "Head")
    for b in [b.name for b in arm.data.bones if b.name.endswith("_Lo")]:
        bb = arm.data.bones[b]
        t0 = arm.matrix_world @ bb.head_local; t1 = arm.matrix_world @ bb.tail_local
        d = (t1 - t0).normalized()
        o = tube("Fussgold" + b, [tuple(t0.lerp(t1, 0.6)), tuple(t1), tuple(t1 + d * 0.03)], [0.03, 0.028, 0.0], segs=8)
        attach(give(o, M["gold"]), arm, b)


@variante("tempel_maske", "tentakler")
def maskenflieger(arm, body):
    """Tempelplanet, mittel: Maskenflieger – fliegende Tempelmaske aus Sandstein mit goldenem Rahmen, türkiser Stirnbahn,
    strengen indigoblauen Brauen und breiten Flügeln in Türkis mit Goldkante. Vom Tentakler bleiben nur die Flügel."""
    M = tempel_mats()
    keep_wings(body, 0.45)
    T = texels(body); K = body_masks(T)
    P = T["P"]
    bands = np.clip(1 - np.abs(((np.abs(P[..., 0]) * 5.0) % 1.0) - 0.5) / 0.08, 0, 1)
    paint(T, K["teal"], (0.12, 0.72, 0.68), keep_shading=0.45)
    paint(T, K["teal"] * bands, (0.06, 0.5, 0.48), keep_shading=0.3)
    edge = np.clip((np.abs(P[..., 0]) - 1.35) / 0.15, 0, 1)
    paint(T, K["teal"] * edge, (1.0, 0.74, 0.22), keep_shading=0.4)
    paint(T, K["beige"], (1.0, 0.74, 0.22), keep_shading=0.45)
    commit(T, strength=1.0)
    c = bone_pt(arm, "Bone_001", 0.5)
    k_ = 1.35
    parts = [plate("Maskenrahmen", c + Vector((0, 0.02, 0.05)) * 1.0, (0.42 * k_, 0.2 * k_, 0.52 * k_), M["gold"])]
    parts.append(plate("Maskengesicht", c + Vector((0, -0.12 * k_, 0.0)), (0.34 * k_, 0.16 * k_, 0.44 * k_), M["sand"]))
    parts.append(plate("Stirnbahn", c + Vector((0, -0.24 * k_, 0.3 * k_)), (0.08 * k_, 0.06 * k_, 0.2 * k_), M["teal"]))
    parts.append(plate("Stirnkrone", c + Vector((0, -0.02, 0.58 * k_)), (0.18 * k_, 0.1 * k_, 0.13 * k_), M["gold"]))
    face = c + Vector((0, -0.29 * k_, 0.05 * k_))
    eye_pair(face, 0.12 * k_, 0.06 * k_, M, parts, brow_mat=M["brow"], squash=(1.25, 0.45, 0.7))
    parts.append(plate("Nase", face + Vector((0, -0.02, -0.13 * k_)), (0.05 * k_, 0.05 * k_, 0.08 * k_), M["sand2"]))
    parts.append(plate("Mund", face + Vector((0, 0.0, -0.27 * k_)), (0.12 * k_, 0.03 * k_, 0.025 * k_), M["sand2"]))
    for s_ in (-1, 1):
        parts.append(plate("Wange%d" % s_, c + Vector((s_ * 0.31 * k_, -0.13 * k_, -0.15 * k_)), (0.08 * k_, 0.08 * k_, 0.18 * k_), M["gold"], rot=(0, s_ * 15, 0)))
    attach(join_parts(parts, "Maske"), arm, "Bone_001")


@variante("tempel_waechter", "brecher")
def steinwaechter(arm, body):
    """Tempelplanet, stark: Steinwächter – massiger Wächter aus Sandsteinblöcken mit türkiser Rüstung und Goldkanten,
    breiten türkis-goldenen Schulterplatten, Kopfschmuck aus Gold und strengen indigoblauen Brauen"""
    M = tempel_mats()
    T = texels(body); R = regions(T, arm)
    tempel_body(T, R, 321)
    eyes = R["white"] * R["head"]
    paint(T, eyes, (0.98, 0.96, 0.9), keep_shading=0.3)
    commit(T, strength=1.0)
    headdress(body, arm, M, 0.13, 0.1)
    shoulder_plates(body, arm, M, 0.14, M["teal"], edge_mat=M["gold"])
    limb_guards(arm, M["teal"], M["gold"], 0.09)
    sp = bone_pt(arm, "mixamorig:Spine2", 0.4)
    p, n = front_pt(body, 0.0, sp.z)
    if p is not None:
        attach(join_parts([plate("Brustplatte", p + n * 0.02, (0.15, 0.04, 0.12), M["teal"]),
                           plate("Brustrand", p + n * 0.0 + Vector((0, 0, -0.1)), (0.17, 0.05, 0.03), M["gold"])], "Brustplatte"), arm, "mixamorig:Spine2")
    h0 = bone_pt(arm, "mixamorig:Head", 0.45)
    q, m = front_pt(body, 0.0, h0.z)
    if q is not None:
        attach(join_parts([angry_brows("Braue%d" % s_, q + Vector((s_ * 0.05, -0.01, 0.04)), s_, 0.04, M["brow"]) for s_ in (-1, 1)], "Brauen"), arm, "mixamorig:Head")


@variante("tempel_koloss", "koloss")
def tempelkoloss(arm, body):
    """Tempelplanet (Welten 27 und 28), Boss: Tempelkoloss – riesiger Koloss aus Sandsteinblöcken mit goldenem
    Kopfschmuck, türkis-goldenen Schulterplatten, türkiser Brustbahn mit Goldgürtel, kantigem Gesicht mit indigoblauen
    Brauen und Blockhänden"""
    M = tempel_mats()
    T = texels(body); R = regions(T, arm)
    tempel_body(T, R, 331)
    commit(T, strength=1.0)
    koloss_arms(arm, body, M["sand"], M["sand2"], M["gold"], rim=M["teal"], cuff_style="stulpe", fingers=3)
    c0, half = cut_head(body)
    R_ = max(half.x, half.z) * 0.95
    hc = c0 + Vector((0, -0.02, -R_ * 0.1))
    parts = [plate("Kopf", hc, (R_ * 0.85, R_ * 0.8, R_ * 0.9), M["sand"])]
    eye_pair(hc + Vector((0, -R_ * 0.75, R_ * 0.12)), R_ * 0.3, R_ * 0.11, M, parts, brow_mat=M["brow"], squash=(1.2, 0.5, 0.7))
    parts.append(plate("Nase", hc + Vector((0, -R_ * 0.85, -R_ * 0.15)), (R_ * 0.12, R_ * 0.14, R_ * 0.2), M["sand2"]))
    parts.append(plate("Mund", hc + Vector((0, -R_ * 0.8, -R_ * 0.45)), (R_ * 0.3, R_ * 0.06, R_ * 0.06), M["sand2"]))
    parts.append(plate("Kopfschmuck", hc + Vector((0, R_ * 0.05, R_ * 0.95)), (R_ * 1.15, R_ * 0.85, R_ * 0.4), M["gold"]))
    parts.append(plate("Kopfkrone", hc + Vector((0, -R_ * 0.1, R_ * 1.35)), (R_ * 0.45, R_ * 0.35, R_ * 0.35), M["gold"]))
    parts.append(plate("Kopfbahn", hc + Vector((0, -R_ * 0.75, R_ * 0.75)), (R_ * 0.2, R_ * 0.1, R_ * 0.3), M["teal"]))
    attach(join_parts(parts, "Tempelkoloss_Kopf"), arm, "mixamorig:Head")
    shoulder_plates(body, arm, M, 0.21, M["teal"], edge_mat=M["gold"])
    limb_guards(arm, M["teal"], M["gold"], 0.11)
    sp = bone_pt(arm, "mixamorig:Spine2", 0.3)
    p, n = front_pt(body, 0.0, sp.z)
    if p is not None:
        bb = [plate("Brustbahn", p + n * 0.03 + Vector((0, 0, -0.08)), (0.08, 0.04, 0.26), M["teal"])]
        q, m = front_pt(body, 0.0, bone_pt(arm, "mixamorig:Hips", 0.5).z + 0.1)
        if q is not None:
            bb.append(plate("Guertel", q + m * 0.02, (0.26, 0.07, 0.05), M["gold"]))
            bb.append(plate("Schurz", q + m * 0.04 + Vector((0, 0, -0.12)), (0.09, 0.03, 0.13), M["teal"]))
        attach(join_parts(bb, "Tempelkoloss_Brust"), arm, "mixamorig:Spine2")


# ---------------------------------------------------------------- Schwarzes Loch (Welten 29 und 30)

def schlund_mats():
    return {
        "violet": look("Schlundviolett", (0.55, 0.42, 0.9), rough=0.3, metal=0.3),
        "indigo": look("Schlundindigo", (0.2, 0.14, 0.45), rough=0.35, metal=0.3),
        "gold": look("Schlundgold", (1.0, 0.74, 0.2), rough=0.25, metal=0.85),
        "cyan": look("Schlundcyan", (0.4, 0.95, 1.0), rough=0.2, emit=(0.25, 0.85, 1.0), strength=3.0),
        "aura": look("Schlundaura", (0.75, 0.4, 1.0), rough=0.3, emit=(0.6, 0.25, 1.0), strength=2.0),
        "void": look("Schlundleere", (0.02, 0.01, 0.05), rough=0.4, emit=(0.15, 0.05, 0.35), strength=0.4),
        "eye": look("Schlundauge", (0.2, 0.85, 1.0), rough=0.2, emit=(0.15, 0.8, 1.0), strength=2.0),
        "pupil": look("SchlundPupille", (0.03, 0.03, 0.08), rough=0.3),
        "brow": look("Schlundbraue", (0.16, 0.1, 0.36), rough=0.4),
    }


def schlund_plates(T, mask, seed, freq=8.0):
    """violette Panzerplatten mit cyan leuchtenden Fugen"""
    cracked(T, mask, freq, 0.005, (0.55, 0.42, 0.9), (0.55, 0.98, 1.0), (0.25, 0.85, 1.0), seed=seed, var=0.35)


def schlund_body(T, R, seed):
    schlund_plates(T, R["skin"], seed)
    paint(T, R["purple"] * (1 - R["head"]), (0.2, 0.14, 0.45), keep_shading=0.55)
    paint(T, R["purple"] * R["head"], (0.42, 0.3, 0.75), keep_shading=0.5)
    paint(T, R["grey"], (1.0, 0.74, 0.2), keep_shading=0.5)
    eyes = R["white"] * R["head"]
    paint(T, eyes, (0.55, 0.98, 1.0), keep_shading=0.2)
    glow(T, eyes, (0.3, 0.9, 1.0))
    collar = np.maximum(R["white"] * (1 - R["head"]), R["collar"])
    paint(T, collar, (0.4, 0.95, 1.0), keep_shading=0.3)
    glow(T, collar * 0.8, (0.25, 0.85, 1.0))


@variante("schlund_kugel", "schleimling")
def schattenkugel(arm, body):
    """Schwarzes Loch, leicht: Schattenkugel – gepanzerte Kugel aus violetten Platten mit cyan leuchtenden Fugen,
    goldenen Zacken oben, schmalen cyan Augen unter dunklen Brauen und einem violetten Schimmerring"""
    M = schlund_mats()
    prof = [(0.5, 0.0), (0.48, 0.09), (0.43, 0.17), (0.35, 0.22), (0.26, 0.24), (0.17, 0.22), (0.09, 0.17), (0.04, 0.1), (0.01, 0.04), (0.0, 0.0)]
    H_, W_ = 512, 512
    uu = np.linspace(0, 1, W_)[None, :] * np.ones((H_, 1)); vv = np.linspace(0, 1, H_)[:, None] * np.ones((1, W_))
    seams = np.clip(1 - np.minimum(np.abs(((uu * 6) % 1) - 0.5) * 2, 1) / 0.08, 0, 1) * (np.abs(((uu * 6) % 1) - 0.5) > 0.46)
    rings = np.clip(1 - np.abs(((vv * 4) % 1) - 0.5) / 0.04, 0, 1) * 0
    col = gradient((0.62, 0.5, 0.95), (0.3, 0.2, 0.6), vv)
    col = np.where((seams > 0.5)[..., None], np.asarray((0.5, 0.97, 1.0)), col)
    arr = np.ones((H_, W_, 4), np.float32); arr[..., :3] = np.clip(col + ((fbm(H_, W_, 6, 401) - 0.5) * 0.12)[..., None], 0, 1)
    g = own_blob("Schattenkugel", prof, M["violet"], arm, split=0.15, span=0.2, tex=arr)
    parts = []
    p, n = surface(g, (0, -2.0, 0.27), (0, 1, 0))
    glow_eyes(p + Vector((0, 0.01, 0.0)), 0.085, 0.04, M["eye"], parts, brow_mat=M["brow"])
    for k in range(6):                                     # Plattenfugen: leuchtende Bänder von oben nach unten
        a = k * math.pi / 3 + math.pi / 6
        pts = []
        for t in np.linspace(0.08, 0.95, 12):
            q, m = surface(g, (2.0 * math.cos(a), 2.0 * math.sin(a), 0.5 * (1 - t) + 0.02), (-math.cos(a), -math.sin(a), 0))
            if q is not None:
                pts.append(tuple(q + m * 0.004))
        if len(pts) > 3:
            parts.append(give(tube("Fuge%d" % k, pts, [0.008] * len(pts), segs=6), M["cyan"]))
    for k, (x, z) in enumerate(((-0.15, 0.44), (0.15, 0.44), (0.0, 0.49))):
        q, m = surface(g, (x, -0.3, 2.0), (0, 0, -1))
        if q is not None:
            parts.append(give(horn("Zacke%d" % k, tuple(q - m * 0.02), tuple(q + Vector((x * 0.3, -0.03, 0.07))), tuple(q + Vector((x * 0.5, -0.05, 0.13))), 0.035, n=8), M["gold"]))
    attach(join_parts(parts, "Schattenkugel_Kopf"), arm, "Top")
    attach(give(torus("Schimmerring", (0, 0, 0.24), 0.3, 0.008, rot=(10, 0, 0), segs=48), M["aura"]), arm, "Body")
    dampen_scale(arm, ("Body", "Top"), 0.5)
    remove_body(body)


@variante("schlund_fluegler", "tentakler")
def leerenfluegler(arm, body):
    """Schwarzes Loch, mittel: Leerenflügler – Flugwesen mit violettem Plattenkörper, breiten indigoblauen Flügeln mit
    cyan leuchtender Kante, goldenem Kamm und cyan leuchtenden Augen"""
    M = schlund_mats()
    T = texels(body); K = body_masks(T)
    schlund_plates(T, K["red"], 411, freq=10.0)
    P = T["P"]
    paint(T, K["teal"], (0.2, 0.14, 0.45), keep_shading=0.45)
    edge = np.clip((np.abs(P[..., 0]) - 1.3) / 0.12, 0, 1)
    paint(T, K["teal"] * edge, (0.45, 0.97, 1.0), keep_shading=0.1)
    glow(T, K["teal"] * edge, (0.25, 0.85, 1.0))
    paint(T, K["beige"], (1.0, 0.74, 0.2), keep_shading=0.5)
    paint(T, K["white"], (0.55, 0.98, 1.0), keep_shading=0.2)
    glow(T, K["white"], (0.3, 0.9, 1.0))
    commit(T, strength=1.8)
    p, n = head_top(body, 0.0, 0.0)
    if p is not None:
        crest = [give(horn("Kamm", tuple(p - n * 0.03), tuple(p + Vector((0, 0.02, 0.1))), tuple(p + Vector((0, 0.06, 0.18))), 0.05, n=8), M["gold"])]
        attach(join_parts(crest, "Kamm"), arm, "Bone_001")


@variante("schlund_panzer", "panzerkaefer")
def sternenpanzer_schlund(arm, body):
    """Schwarzes Loch, stark: Sternenpanzer – schwerer Käfer mit violettem Plattenpanzer und cyan leuchtenden Fugen, einem
    goldenen Stern auf dem Panzer, violetten Zacken rundum, goldenen Fußspitzen und cyan Augen"""
    M = schlund_mats()
    T = texels(body); K = body_masks(T)
    schlund_plates(T, K["teal"], 421, freq=9.0)
    paint(T, K["red"], (0.2, 0.14, 0.45), keep_shading=0.5)
    paint(T, K["beige"], (1.0, 0.74, 0.2), keep_shading=0.5)
    paint(T, K["white"], (0.55, 0.98, 1.0), keep_shading=0.2)
    glow(T, K["white"], (0.3, 0.9, 1.0))
    commit(T, strength=1.8)
    q, m = head_top(body, 0.0, 0.03)
    parts = []
    if q is not None:
        c = q + m * 0.02
        for k in range(5):
            a = math.radians(90 + k * 72)
            parts.append(give(horn("Sternzacke%d" % k, tuple(c), tuple(c + Vector((0.09 * math.cos(a), 0.09 * math.sin(a), 0.05))),
                                   tuple(c + Vector((0.2 * math.cos(a), 0.2 * math.sin(a), 0.03))), 0.07, n=6), M["gold"]))
        parts.append(give(sphere("Sternmitte", tuple(c + Vector((0, 0, 0.04))), 0.09, (1, 1, 0.6)), M["gold"]))
    rim = ring_hits(body, (0, 0.03, 0.22), 10, 0.25, phase=0.3, skip=lambda a: math.sin(a) < -0.6)
    for k, (p, n, a) in enumerate(rim):
        parts.append(shard("Randzacke%d" % k, p - n * 0.02, (n + Vector((0, 0, 0.4))).normalized(), 0.1, 0.03, M["violet"]))
    attach(join_parts(parts, "Sternpanzer_Teile"), arm, "Body")
    for b in [b.name for b in arm.data.bones if b.name.endswith("_Lo")]:
        bb = arm.data.bones[b]
        t0 = arm.matrix_world @ bb.head_local; t1 = arm.matrix_world @ bb.tail_local
        d = (t1 - t0).normalized()
        o = tube("Fussgold" + b, [tuple(t0.lerp(t1, 0.6)), tuple(t1), tuple(t1 + d * 0.03)], [0.03, 0.028, 0.0], segs=8)
        attach(give(o, M["gold"]), arm, b)


@variante("schlund_waechter", "koloss")
def schlundwaechter(arm, body):
    """Schwarzes Loch (Welten 29 und 30), Endboss: Schlundwächter – riesiger Wächter aus violetten Panzerplatten mit cyan
    leuchtenden Fugen, auf der Brust ein kleines Schwarzes Loch mit goldenem Ring und cyan Wirbel, violette
    Schulterplatten mit Goldkanten und cyan Leuchtbändern, Helmkopf mit goldenem Kamm und cyan Augen"""
    M = schlund_mats()
    T = texels(body); R = regions(T, arm)
    schlund_body(T, R, 431)
    commit(T, strength=1.8)
    koloss_arms(arm, body, M["violet"], M["indigo"], M["indigo"], rim=M["cyan"], cuff_style="stulpe", fingers=3)
    c0, half = cut_head(body)
    R_ = max(half.x, half.z) * 0.95
    hc = c0 + Vector((0, -0.02, 0.0))
    parts = [plate("Helmkopf", hc, (R_ * 0.85, R_ * 0.85, R_ * 0.95), M["violet"])]
    parts.append(plate("Visier", hc + Vector((0, -R_ * 0.55, R_ * 0.05)), (R_ * 0.65, R_ * 0.35, R_ * 0.35), M["indigo"]))
    glow_eyes(hc + Vector((0, -R_ * 0.9, R_ * 0.08)), R_ * 0.3, R_ * 0.12, M["eye"], parts, brow_mat=M["brow"])
    parts.append(give(horn("Helmkamm", tuple(hc + Vector((0, -R_ * 0.2, R_ * 0.75))), tuple(hc + Vector((0, -R_ * 0.15, R_ * 1.15))),
                           tuple(hc + Vector((0, R_ * 0.05, R_ * 1.45))), R_ * 0.22, n=8), M["gold"]))
    attach(join_parts(parts, "Schlundwaechter_Kopf"), arm, "mixamorig:Head")
    shoulder_plates(body, arm, M, 0.21, M["violet"], edge_mat=M["gold"], spike=M["violet"])
    limb_guards(arm, M["violet"], M["cyan"], 0.1)
    sp = bone_pt(arm, "mixamorig:Spine2", 0.5)
    p, n = front_pt(body, 0.0, sp.z)
    if p is not None:
        c = p + n * 0.06
        bh = [give(sphere("Schlund", tuple(c), 0.1, (1.0, 0.4, 1.0), segs=(32, 16)), M["void"])]
        bh.append(give(torus("Wirbel", tuple(c + n * 0.015), 0.07, 0.008, rot=(90, 0, 0), segs=40), M["cyan"]))
        bh.append(give(torus("Akkretionsring", tuple(c + n * 0.02), 0.14, 0.016, rot=(70, 20, 0), segs=48), M["gold"]))
        bh.append(give(torus("Leuchtring", tuple(c + n * 0.02), 0.18, 0.006, rot=(70, 20, 0), segs=48), M["cyan"]))
        attach(join_parts(bh, "Schlund_Brust"), arm, "mixamorig:Spine2")
    for side in ("Left", "Right"):
        f0 = bone_pt(arm, "mixamorig:%sForeArm" % side, 0.45)
        attach(give(torus("Armband" + side, tuple(f0), 0.09, 0.01, rot=(0, 90, 0), segs=32), M["cyan"]), arm, "mixamorig:%sForeArm" % side)


if __name__ == "__main__":
    run(VAR, OUT)
