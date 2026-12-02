# Baukasten für kantige Steinfiguren (Planeten 13–15, Kommentare vom 01.12.2026: „komplett überarbeiten, die
# Detailtiefe ist nicht ausreichend“). Die Entwürfe bestehen aus klar geschnittenen Teilen mit weich gebrochenen
# Kanten: Platten, Bänder, Blöcke, geschliffene Steine. Hier die Bausteine dafür:
#   hull()        Block aus Eckpunkten (konvexe Hülle), Kanten gebrochen
#   from_faces()  Teil aus selbst gesetzten Flächen (z. B. Platte mit Grat), auf Wunsch mit Wandstärke
#   sweep()       Querschnitt entlang einer Folge von Rahmen (Bänder, Bögen)
#   arc_slab()    Band um eine Achse: Ober- und Unterkante, Radius und Stärke je Winkel (Helmband, Schal, Brauen)
#   limb()        vieleckiger Strang mit wechselndem Querschnitt (Schweif, Arme)
#   tone()/bake_tones()  Farben je Teil, am Ende als Farbe je Ecke ins Netz gemalt: Grundton, leichte Unterschiede je
#                 Fläche, Verdeckung dunkler, gebrochene Kanten heller. Ohne Textur: scharf in jeder Größe, kleine Datei.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kristallriese import *          # bringt monster_aufsatz und boss_aufsatz mit (tube, sphere, look, give, skin_to, …)

from mathutils import Euler
RAD = math.radians


def px_map(cx, base, k):
    """Bildpunkte der Vorlage (Ansicht von vorn) in Modellmaße: x nach rechts, z nach oben, y auf Wunsch"""
    return lambda px, py, y=0.0: Vector(((px - cx) * k, y, (base - py) * k))


def lerp_keys(keys, t):
    """stückweise gerade zwischen (t, wert)-Paaren"""
    if t <= keys[0][0]:
        return keys[0][1]
    for (a, va), (b, vb) in zip(keys, keys[1:]):
        if t <= b:
            return va + (vb - va) * (t - a) / max(b - a, 1e-9)
    return keys[-1][1]


def _select(o):
    bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o


# Kommentare 02.12.2026 zu fast allen Figuren: „Kanten sanfter“, „nicht wie zusammengesetzte Blöcke“, „mehr wie unsere
# Comic-Grafik“. Alle gebrochenen Kanten sind deshalb breiter und runder (mindestens zwei Stufen).
SOFT = 1.7

# Sparfassung fürs Spiel: KANTEN_SEGS=1 bricht jede Kante mit einer Fläche statt mit zwei oder drei. Die Form bleibt,
# die Dreiecke halbieren sich etwa (02.12.2026, für Figuren, die sonst weit über dem Budget liegen).
SEGS_MAX = int(os.environ.get("KANTEN_SEGS", "9"))


def harden(o, bevel=0.006, segs=2, angle=28.0):
    """Kanten weich brechen; glatt schattiert, damit die gebrochene Kante als heller Streifen wirkt"""
    bm = bmesh.new(); bm.from_mesh(o.data)                 # geschlossene Teile: Flächen sicher nach außen
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data); bm.free(); o.data.update()
    if bevel > 0:
        md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel * SOFT; md.segments = min(max(segs, 2), SEGS_MAX)
        md.limit_method = 'ANGLE'; md.angle_limit = RAD(angle); md.miter_outer = 'MITER_ARC'
        apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def _outward(bm, out=None):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if out is not None:
        n = Vector((0, 0, 0))
        for f in bm.faces:
            n += f.normal * f.calc_area()
        if n.dot(Vector(out)) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)


def hull(name, pts, bevel=0.006, segs=2):
    """Block aus Eckpunkten: konvexe Hülle, ebene Flächen zusammengefasst, Kanten gebrochen"""
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(p)) for p in pts]
    bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bmesh.ops.dissolve_limit(bm, angle_limit=RAD(1.5), verts=bm.verts, edges=bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm, smooth=False)
    return harden(o, bevel, segs)


def from_faces(name, verts, faces, thick=0.0, bevel=0.006, segs=2, out=None):
    """Teil aus eigenen Flächen. thick > 0: die Fläche ist die Vorderseite, die Stärke wächst nach hinten."""
    bm = bmesh.new()
    vs = [bm.verts.new(Vector(v)) for v in verts]
    for f in faces:
        bm.faces.new([vs[i] for i in f])
    _outward(bm, out)
    o = finish(name, bm, smooth=False)
    if thick > 0:
        md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; md.use_even_offset = True
        apply_mod(o, md)
    return harden(o, bevel, segs)


def sweep(name, frames, closed=False, caps=True, bevel=0.006, segs=2):
    """Rahmen (gleich viele Punkte je Rahmen) der Reihe nach zu einem Körper verbinden"""
    bm = bmesh.new()
    rings = [[bm.verts.new(Vector(p)) for p in fr] for fr in frames]
    n = len(rings[0])
    pairs = list(zip(rings, rings[1:])) + ([(rings[-1], rings[0])] if closed else [])
    for a, b in pairs:
        for k in range(n):
            j = (k + 1) % n
            try:
                bm.faces.new([a[k], a[j], b[j], b[k]])
            except ValueError:
                pass
    if caps and not closed:
        bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = finish(name, bm, smooth=False)
    return harden(o, bevel, segs)


def _ang_u(a):
    """Winkel -> Lage quer zur Blickrichtung von vorn (sin), über die Seiten hinaus stetig weitergeführt"""
    s_ = math.sin(RAD(a))
    return s_ if abs(a) <= 90 else (2 - s_ if a > 0 else -2 - s_)


def arc_slab(name, top, bot, R, th, center=(0.0, 0.0), ey=1.0, step=7.5, bevel=0.006, segs=2, lean=None, mid=None, straight=True):
    """Band um die senkrechte Achse durch center. Winkel 0 = vorn (−y), positiv nach +x.
    top, bot, R, th: Listen (Winkel in Grad, Wert) für Oberkante, Unterkante, Außenradius, Wandstärke; an jedem
    genannten Winkel entsteht eine Kante. Geht das Band von −180 bis 180, wird es geschlossen.
    straight: zwischen den Winkeln so überblenden, dass die Kanten von vorn gesehen gerade Linien sind.
    lean: Oberkante steht um diesen Betrag weiter außen als die Unterkante (negativ: weiter innen).
    mid: (Winkel, (Höhe 0..1 zwischen unten und oben, Überstand)) – Grat auf der Außenseite (Keil nach außen)."""
    as_keys = lambda v, d=0.0: v if isinstance(v, (list, tuple)) else [(-360, v if v is not None else d), (360, v if v is not None else d)]
    R, th, lean = as_keys(R), as_keys(th), as_keys(lean)
    a0, a1 = top[0][0], top[-1][0]
    closed = abs((a1 - a0) - 360.0) < 1e-6
    lists = [top, bot, R, th, lean] + ([mid] if mid else [])
    keys = {round(a, 4) for l in lists for a, _ in l if a0 <= a <= a1}
    a = a0
    while a < a1:
        keys.add(round(a, 4)); a += step
    angs = sorted(keys)
    if closed:
        angs = angs[:-1]
    f = _ang_u if straight else (lambda a: a)
    val = lambda l, a: lerp_keys([(f(k), v) for k, v in l], f(a))
    frames = []
    for a in angs:
        d = Vector((math.sin(RAD(a)), -math.cos(RAD(a)) * ey, 0.0))
        c = Vector((center[0], center[1], 0.0))
        r = val(R, a); t = val(th, a); l = val(lean, a)
        zt = val(top, a); zb = val(bot, a)
        if zt - zb < 0.002:
            zt = zb + 0.002
        fr = [c + d * (r + l) + Vector((0, 0, zt))]
        if mid:
            h = lerp_keys([(f(k), v[0]) for k, v in mid], f(a)); e = lerp_keys([(f(k), v[1]) for k, v in mid], f(a))
            fr.append(c + d * (r + l * h + e) + Vector((0, 0, zb + (zt - zb) * h)))
        fr += [c + d * r + Vector((0, 0, zb)), c + d * (r - t) + Vector((0, 0, zb)), c + d * (r + l - t) + Vector((0, 0, zt))]
        frames.append(fr)
    return sweep(name, frames, closed=closed, bevel=bevel, segs=segs)


def limb(name, pts, radii, segs=8, roll=22.5, bevel=0.004, flat=None):
    """vieleckiger Strang: pts Mittellinie, radii je Punkt (r oder (r_quer, r_tief)); letzter Radius 0 = Spitze"""
    frames = []
    for i, p in enumerate(pts):
        p = Vector(p)
        t = (Vector(pts[min(i + 1, len(pts) - 1)]) - Vector(pts[max(i - 1, 0)])).normalized()
        side = t.cross(Vector((0, 1, 0)))
        if side.length < 0.2:
            side = t.cross(Vector((1, 0, 0)))
        side.normalize(); dep = t.cross(side).normalized()
        r = radii[i]; ra, rb = (r if isinstance(r, (list, tuple)) else (r, r))
        ra = max(ra, 0.0015); rb = max(rb, 0.0015)
        frames.append([p + side * (ra * math.cos(RAD(roll) + k * 2 * math.pi / segs)) + dep * (rb * math.sin(RAD(roll) + k * 2 * math.pi / segs))
                       for k in range(segs)])
    return sweep(name, frames, bevel=bevel)


def ridge_plate(name, outline, ridge, peak, thick, bevel=0.005, segs=2):
    """Platte mit Grat: outline = Umriss (Liste Vector, gegen den Uhrzeigersinn von vorn), ridge = (i, j): die Punkte
    i und j des Umrisses liegen auf dem Grat und stehen um peak nach vorn (−y) heraus. Zwei ebene Flächen."""
    i, j = ridge
    vs = [Vector(p) for p in outline]
    vs[i] = vs[i] + Vector((0, -peak, 0)); vs[j] = vs[j] + Vector((0, -peak, 0))
    n = len(vs)
    left = [k % n for k in range(i, j + (n if j < i else 0) + 1)]
    right = [k % n for k in range(j, i + (n if i < j else 0) + 1)]
    return from_faces(name, vs, [left, right], thick=thick, bevel=bevel, segs=segs, out=(0, -1, 0))


def pyramid_gem(name, outline, apex, thick, bevel=0.003):
    """geschliffener Stein: Umriss (von vorn) und eine Spitze davor, hinten flach"""
    vs = [Vector(p) for p in outline] + [Vector(apex)]
    n = len(outline)
    faces = [[k, (k + 1) % n, n] for k in range(n)]
    return from_faces(name, vs, faces, thick=thick, bevel=bevel, segs=1, out=(0, -1, 0))


def place(o, loc=(0, 0, 0), rot=(0, 0, 0), pivot=(0, 0, 0), scale=(1, 1, 1)):
    """Teil um pivot drehen (Grad, Reihenfolge x, y, z), dann verschieben; fest ins Netz geschrieben"""
    M = Matrix.Translation(Vector(loc) + Vector(pivot)) @ Euler([RAD(a) for a in rot]).to_matrix().to_4x4() \
        @ Matrix.Diagonal((*scale, 1.0)) @ Matrix.Translation(-Vector(pivot))
    o.data.transform(M); o.data.update()
    return o


def mirror_x(o, name=None):
    """gespiegelte Kopie (für die andere Körperseite), Flächen wieder nach außen gedreht"""
    c = o.copy(); c.data = o.data.copy(); c.name = name or (o.name + "_R")
    bpy.context.scene.collection.objects.link(c)
    c.data.transform(Matrix.Diagonal((-1, 1, 1, 1)))
    c.data.flip_normals(); c.data.update()
    return c


# ---------------------------------------------------------------- Farben je Ecke

# Licht im Kampf: Flächen erscheinen dort deutlich heller als ihre Grundfarbe und leicht ins Violette verschoben
# (01.12.2026 mit Würfeln in zwei Welten gemessen: Grundfarbe 0,40/0,58/0,60 kommt als 0,65/0,85/0,94 an, das sind
# linear die Faktoren 2,85 / 2,35 / 2,7 für Rot, Grün, Blau). Helle, wenig gesättigte Steintöne bleichen dadurch zu
# Weiß aus. Damit die Figuren im Kampf so aussehen wie in der Vorlage, werden alle Grundfarben (Farbe je Ecke, feste
# Materialfarben, bemalte Haut) um diese Faktoren dunkler abgelegt. Leuchten bleibt, wie es ist.
GAME_LIGHT = np.asarray((2.85, 2.35, 2.7), np.float32)

def _enc(c):
    c = np.clip(np.asarray(c, np.float32), 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055)

def _dec(c):
    c = np.clip(np.asarray(c, np.float32), 0, 1)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)

def game_color(c):
    """Farbe (sRGB, so wie sie im Kampf aussehen soll) -> abzulegender sRGB-Wert"""
    return _enc(_dec(c) / GAME_LIGHT)


def fit_game_light():
    """feste Materialfarben und bemalte Hautbilder auf das Licht im Kampf abstimmen (einmal am Ende des Baus)"""
    done = set()
    for o in bpy.data.objects:
        if o.type != 'MESH':
            continue
        for slot in o.material_slots:
            m = slot.material
            if m is None or m.name in done or not m.use_nodes or m.name.startswith("Kantig_stein") or m.name.startswith("Kantig_metall") \
                    or m.name.startswith("Kantig_haut") or m.name.startswith("Kantig_glanz"):
                continue
            done.add(m.name)
            p = m.node_tree.nodes.get("Principled BSDF")
            if p is None:
                continue
            inp = p.inputs["Base Color"]
            if inp.is_linked:
                node = inp.links[0].from_node
                img = getattr(node, "image", None)
                if img is not None and img.name not in done:
                    done.add(img.name)
                    n = img.size[0] * img.size[1]
                    px = np.zeros(n * 4, np.float32); img.pixels.foreach_get(px); px = px.reshape(-1, 4)
                    px[:, :3] = game_color(px[:, :3])
                    img.pixels.foreach_set(px.ravel()); img.update()
            else:
                c = inp.default_value
                inp.default_value = (c[0] / GAME_LIGHT[0], c[1] / GAME_LIGHT[1], c[2] / GAME_LIGHT[2], c[3])


_variante_roh = variante

def variante(name, basis):
    """wie in boss_aufsatz, aber am Ende des Baus werden die Farben auf das Licht im Kampf abgestimmt"""
    def deco(f):
        def build(arm, body):
            f(arm, body)
            fit_game_light()
        build.__doc__ = f.__doc__
        return _variante_roh(name, basis)(build)
    return deco


TONES = {}

def tone(name, color, kind="stein", var=0.05, edge=0.14, ao=0.55, shade=None):
    """Farbton für Teile. kind bestimmt das Material am Ende (stein, metall, haut); var = Unterschied je Fläche,
    edge = Aufhellung gebrochener Kanten, ao = Abdunkeln in Ecken, shade = Schattenfarbe (sonst dunkler Grundton)."""
    m = bpy.data.materials.new("Ton_" + name); m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (*lin(color), 1)
    TONES[m.name] = dict(color=color, kind=kind, var=var, edge=edge, ao=ao, shade=shade)
    return m


KINDS = {"stein": dict(rough=0.82, metal=0.0), "metall": dict(rough=0.42, metal=0.35), "haut": dict(rough=0.55, metal=0.0),
         "glanz": dict(rough=0.18, metal=0.0)}

def kind_material(kind):
    name = "Kantig_" + kind
    m = bpy.data.materials.get(name)
    if m is None:
        m = bpy.data.materials.new(name); m.use_nodes = True
        nt = m.node_tree; p = nt.nodes["Principled BSDF"]
        p.inputs["Roughness"].default_value = KINDS[kind]["rough"]; p.inputs["Metallic"].default_value = KINDS[kind]["metal"]
        vc = nt.nodes.new("ShaderNodeVertexColor"); vc.layer_name = "Farbe"
        nt.links.new(vc.outputs["Color"], p.inputs["Base Color"])
    return m


def vertex_convexity(me):
    """je Punkt: wie stark die Fläche dort nach außen knickt (gebrochene Kanten > 0, Kehlen < 0)"""
    bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
    cv = np.zeros(len(bm.verts), np.float32)
    for v in bm.verts:
        s = 0.0; n = 0
        for e in v.link_edges:
            if len(e.link_faces) == 2:
                try:
                    a = e.calc_face_angle_signed()
                except ValueError:
                    a = 0.0
                s += a; n += 1
        cv[v.index] = s / max(n, 1)
    bm.free()
    return cv


def bake_tones(o, light_top=0.10, seed=3, ao_dist=0.12, extra=None):
    """Farbtöne als Farbe je Ecke ins Netz malen und die Ton-Materialien durch wenige echte ersetzen.
    extra(P, N, col, name) -> col: eigene Bemalung je Ecke (P Ort, N Flächenrichtung, name Ton)."""
    me = o.data
    rnd = random.Random(seed)
    ao = vertex_ao(o, rays=18, dist=ao_dist)
    cv = vertex_convexity(me)
    zs = [v.co.z for v in me.vertices]; z0, z1 = min(zs), max(zs)
    layer = me.color_attributes.new("Farbe", 'FLOAT_COLOR', 'CORNER')
    slot_names = [s.material.name if s.material else "" for s in o.material_slots]
    kinds = []
    for pl in me.polygons:
        t = TONES.get(slot_names[pl.material_index])
        if t is None:
            for li in pl.loop_indices:
                layer.data[li].color = (1, 1, 1, 1)
            continue
        base = np.asarray(t["color"], np.float32)
        shade = np.asarray(t["shade"], np.float32) if t["shade"] is not None else base * np.asarray((0.42, 0.45, 0.6), np.float32)
        # ruhige Maserung: weiches Rauschen im Raum (Nachbarflächen ähnlich) statt Würfeln je Fläche
        c0 = np.asarray(pl.center, np.float32)[None, None, :]
        f = 1.0 + (float(fbm3(c0, 7.0, seed, 2)[0, 0]) - 0.5) * 2.4 * t["var"] + rnd.uniform(-1, 1) * t["var"] * 0.25
        n = pl.normal
        f *= 1.0 + 0.07 * n.z - 0.03 * max(0.0, n.y)            # Flächen nach oben etwas heller, nach hinten dunkler
        for li in pl.loop_indices:
            v = me.vertices[me.loops[li].vertex_index]
            col = base * f * (1.0 + light_top * ((v.co.z - z0) / max(z1 - z0, 1e-6) - 0.5))
            c = float(cv[v.index])
            if c > 0:
                col = col + (1.0 - col) * min(1.0, c / 0.6) * t["edge"]
            else:
                col = col * (1.0 + max(-1.0, c / 0.6) * 0.25)
            k = min(1.0, float(ao[v.index]) * 1.6) * t["ao"]
            col = col * (1 - k) + shade * k
            if extra is not None:
                col = extra(v.co, n, col, slot_names[pl.material_index][4:])
            # Werte als sRGB ablegen: Godot (Compatibility-Renderer) behandelt die Farbe je Ecke wie eine sRGB-Farbe
            # und rechnet sie selbst nach linear um (01.12.2026 mit Würfeln gemessen); dazu das Licht im Kampf.
            layer.data[li].color = (*game_color(np.clip(col, 0, 1)), 1.0)
    me.color_attributes.active_color = layer
    me.color_attributes.render_color_index = me.color_attributes.find("Farbe")
    # Ton-Materialien durch je ein Material je Art ersetzen
    new_slots = []
    remap = {}
    for i, nm in enumerate(slot_names):
        t = TONES.get(nm)
        m = kind_material(t["kind"]) if t else o.material_slots[i].material
        if m not in new_slots:
            new_slots.append(m)
        remap[i] = new_slots.index(m)
    idx = [remap[pl.material_index] for pl in me.polygons]
    me.materials.clear()
    for m in new_slots:
        me.materials.append(m)
    for pl, i in zip(me.polygons, idx):
        pl.material_index = i
    return o


def flat_normals(o, angle=50.0):
    """ebene Flächen bleiben eben, nur gebrochene Kanten sind rund (gewichtete Normalen)"""
    me = o.data
    for p in me.polygons:
        p.use_smooth = True
    me.use_auto_smooth = True; me.auto_smooth_angle = RAD(angle)
    md = o.modifiers.new("Normalen", 'WEIGHTED_NORMAL'); md.keep_sharp = True; md.weight = 100; md.mode = 'FACE_AREA'
    apply_mod(o, md)
    return o


def open_shell(name, radii, center, hole, segs=(28, 16), rim=0.024, bevel=0.005):
    """Kugelschale mit Öffnung: hole(Flächenmitte) -> True schneidet aus; der Rand der Öffnung wird um rim nach innen
    gezogen (sichtbare Wandstärke), ohne die ganze Schale doppelt zu bauen"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs[0], v_segments=segs[1], radius=1.0)
    c = Vector(center)
    for v in bm.verts:
        v.co = Vector((v.co.x * radii[0], v.co.y * radii[1], v.co.z * radii[2])) + c
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if hole(f.calc_center_median())], context='FACES')
    edges = [e for e in bm.edges if e.is_boundary]
    r = bmesh.ops.extrude_edge_only(bm, edges=edges)
    for v in [g for g in r["geom"] if isinstance(g, bmesh.types.BMVert)]:
        v.co += (c - v.co).normalized() * rim
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if sum(f.normal.dot(f.calc_center_median() - c) * f.calc_area() for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.normal_update()
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    if bevel > 0:
        md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel; md.segments = 1; md.limit_method = 'ANGLE'; md.angle_limit = RAD(50)
        apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def cap_sphere(name, center, r, squash=(1, 1, 1), segs=(24, 14), keep=lambda c: True):
    """Kugel, von der nur die Flächen bleiben, für die keep(Flächenmitte) gilt (z. B. nur die sichtbare Vorderseite)"""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=segs[0], v_segments=segs[1], radius=r)
    c = Vector(center)
    for v in bm.verts:
        v.co = Vector((v.co.x * squash[0], v.co.y * squash[1], v.co.z * squash[2])) + c
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if not keep(f.calc_center_median())], context='FACES')
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def guard_first(o):
    """Godot setzt beim Einlesen für das erste Material eines Netzes die Farbe je Ecke nicht (geprüft 01.12.2026).
    Beginnt ein Netz mit einem bemalten Material, kommt ein winziges, im Teil verstecktes Dreieck mit eigenem
    Material nach vorn. Vor dem Anhängen ans Skelett aufrufen; liefert das (neue) Objekt."""
    me = o.data
    if not me.materials or not me.materials[0].name.startswith("Kantig_"):
        return o
    m = bpy.data.materials.get("Kantig_Schutz") or look("Kantig_Schutz", (0.5, 0.5, 0.5))
    c = sum((o.matrix_world @ v.co for v in me.vertices), Vector()) / max(len(me.vertices), 1)
    tm = bpy.data.meshes.new("Schutz"); tm.from_pydata([tuple(c), tuple(c + Vector((0.002, 0, 0))), tuple(c + Vector((0, 0, 0.002)))], [], [(0, 1, 2)]); tm.update()
    t = link(bpy.data.objects.new("Schutz", tm)); give(t, m)
    layer = tm.color_attributes.new("Farbe", 'FLOAT_COLOR', 'CORNER')
    for d in layer.data:
        d.color = (1, 1, 1, 1)
    name = o.name
    g = join_parts([t, o], name)
    g.data.color_attributes.active_color = g.data.color_attributes["Farbe"]
    g.data.color_attributes.render_color_index = g.data.color_attributes.find("Farbe")
    return g


def join_final(painted, plain, name):
    """bemalten Körper und die Teile mit festen Farben verbinden. Ein Teil mit fester Farbe kommt nach vorn: Godot
    setzt beim Einlesen für das erste Material eines Netzes die Farbe je Ecke nicht (geprüft 01.12.2026)."""
    for q in plain:                                   # sonst geht die Farbschicht beim Verbinden verloren
        if q.data.color_attributes.get("Farbe") is None:
            layer = q.data.color_attributes.new("Farbe", 'FLOAT_COLOR', 'CORNER')
            for d in layer.data:
                d.color = (1, 1, 1, 1)
    if not plain:
        return guard_first(painted)
    o = join_parts(list(plain) + [painted], name)
    me = o.data
    me.color_attributes.active_color = me.color_attributes["Farbe"]
    me.color_attributes.render_color_index = me.color_attributes.find("Farbe")
    return o


def slab_xz(name, pts, y0, y1, bevel=0.006, segs=1):
    """Block mit Umriss in der Ansicht von vorn (x, z), Tiefe von y0 bis y1 (Umriss ohne Einbuchtung)"""
    return hull(name, [(x, y0, z) for x, z in pts] + [(x, y1, z) for x, z in pts], bevel, segs)


def ngon_ring(name, outline, profile, bevel=0.006, segs=1):
    """Ring über einem Vieleck: outline = Ecken (x, y), profile = geschlossener Querschnitt als (Faktor, z)"""
    frames = [[Vector((x * s_, y * s_, z)) for s_, z in profile] for x, y in outline]
    return sweep(name, frames, closed=True, bevel=bevel, segs=segs)


def frustum(name, outline, s0, z0, s1, z1, bevel=0.006, segs=1):
    """Kegelstumpf über einem Vieleck (Dach, Sockel)"""
    return hull(name, [(x * s0, y * s0, z0) for x, y in outline] + [(x * s1, y * s1, z1) for x, y in outline], bevel, segs)


def chain_blocks(name, pts, widths, y0, y1, gap=0.012, bevel=0.007):
    """Kette aus Steinblöcken entlang einer Linie in der Ansicht von vorn: pts (x, z), widths halbe Breite je Punkt"""
    out = []
    P = [Vector((x, z)) for x, z in pts]
    nrm = []
    for i in range(len(P)):
        t = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized()
        nrm.append(Vector((-t.y, t.x)))
    for i in range(len(P) - 1):
        d = (P[i + 1] - P[i]).normalized() * gap / 2
        a, b = P[i] + d, P[i + 1] - d
        q = [a + nrm[i] * widths[i], a - nrm[i] * widths[i], b - nrm[i + 1] * max(widths[i + 1], 0.004), b + nrm[i + 1] * max(widths[i + 1], 0.004)]
        out.append(slab_xz("%s%d" % (name, i), [(v.x, v.y) for v in q], y0, y1, bevel))
    return out


def tag(o, weights):
    """Gewichte fürs Skelett schon am Einzelteil setzen (bleiben beim Verbinden erhalten): weights(co) -> {Knochen: w}"""
    groups = {}
    for v in o.data.vertices:
        for bone, w in weights(v.co).items():
            if w > 0:
                if bone not in groups:
                    groups[bone] = o.vertex_groups.get(bone) or o.vertex_groups.new(name=bone)
                groups[bone].add([v.index], w, 'REPLACE')
    return o


def bind_tagged(o, arm, rest_bone):
    """ans Skelett binden; Punkte ohne Gewicht hängen ganz an rest_bone"""
    o.parent = arm; o.matrix_parent_inverse = arm.matrix_world.inverted()
    md = o.modifiers.new("Skelett", 'ARMATURE'); md.object = arm
    g = o.vertex_groups.get(rest_bone) or o.vertex_groups.new(name=rest_bone)
    g.add([v.index for v in o.data.vertices if not v.groups], 1.0, 'REPLACE')
    return o


# ---------------------------------------------------------------- weiche, durchgehende Formen (Kommentare 02.12.2026:
# „zu viele Lücken und Abstände … Kanten sanfter“, „als wäre es eine Grafik in unserem Comic-Stil, lückenlos“)

def catmull(pts, n=6, closed=False):
    """weiche Kurve durch die Punkte (Catmull-Rom), n Zwischenschritte je Abschnitt; pts als Vector oder Tupel"""
    P = [Vector(p) for p in pts]
    out = []
    m = len(P)
    last = m if closed else m - 1
    for i in range(last):
        p0 = P[(i - 1) % m] if (closed or i > 0) else P[0]
        p1, p2 = P[i % m], P[(i + 1) % m]
        p3 = P[(i + 2) % m] if (closed or i + 2 < m) else P[-1]
        for k in range(n):
            t = k / n
            out.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (-p0 + 3 * p1 - 3 * p2 + p3) * t ** 3))
    if not closed:
        out.append(P[-1].copy())
    return out


def quad_bezier(a, c, b, n=8, end=False):
    """Bogen von a nach b mit Zugpunkt c (für eingezogene Kanten); ohne Endpunkt, damit Bögen aneinanderpassen"""
    a, c, b = Vector(a), Vector(c), Vector(b)
    ts = [k / n for k in range(n + (1 if end else 0))]
    return [(1 - t) ** 2 * a + 2 * (1 - t) * t * c + t * t * b for t in ts]


def soft_band(name, line, widths, depth, y, seams=(), n=5, round_=0.55, groove=0.86):
    """durchgehender, runder Strang in der Ansicht von vorn (Flügelbogen, Rahmen): line = Punkte (x, z), widths = halbe
    Breite je Punkt, depth = halbe Tiefe, y = Lage. Keine Lücken: Fugen (seams: Stellen 0..1 entlang der Linie) sind
    nur flache Rillen. Letzte Breite nahe 0 = Spitze."""
    C = catmull([Vector((x, z, 0)) for x, z in line], n)
    W = catmull([Vector((w, 0, 0)) for w in widths], n)
    L_ = [0.0]
    for a, b in zip(C, C[1:]):
        L_.append(L_[-1] + (b - a).length)
    frames = []
    for i, c in enumerate(C):
        t = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized()
        nrm = Vector((-t.y, t.x, 0))
        w = max(W[i].x, 0.003); d = depth * min(1.0, w / max(widths[0], 1e-6) + 0.35)
        u = L_[i] / L_[-1]
        g = 1.0
        for s_ in seams:                                   # Rille: Querschnitt kurz etwas einziehen
            g = min(g, groove + (1 - groove) * min(1.0, abs(u - s_) / 0.012))
        fr = []
        for k in range(8):
            a = 2 * math.pi * (k + 0.5) / 8
            ca, sa = math.cos(a), math.sin(a)
            fr.append(Vector((c.x + nrm.x * w * g * math.copysign(abs(ca) ** round_, ca), y + d * g * math.copysign(abs(sa) ** round_, sa),
                              c.y + nrm.y * w * g * math.copysign(abs(ca) ** round_, ca))))
        frames.append(fr)
    o = sweep(name, frames, bevel=0.0)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def soft_fan(name, hub, rim, relief, y, rings=5, thick=0.03, bevel=0.012, power=1.3):
    """weiche Fläche als Fächer (Flughaut): hub = Mittelpunkt (x, z), rim = Randpunkte (x, z) der Reihe nach,
    relief = Auslenkung nach vorn (−) oder hinten (+) je Randpunkt; sie wächst vom Mittelpunkt zum Rand an.
    Wandstärke nach hinten, Kanten rund gebrochen, glatt schattiert."""
    H = Vector((hub[0], y, hub[1]))
    vs = [H]; faces = []
    nr = len(rim)
    for r in range(1, rings + 1):
        t = r / rings
        for (x, z), rel in zip(rim, relief):
            vs.append(Vector((hub[0] + (x - hub[0]) * t, y + rel * t ** power, hub[1] + (z - hub[1]) * t)))
    idx = lambda r, k: 1 + (r - 1) * nr + k
    for k in range(nr - 1):
        faces.append([0, idx(1, k), idx(1, k + 1)])
        for r in range(1, rings):
            faces.append([idx(r, k), idx(r + 1, k), idx(r + 1, k + 1), idx(r, k + 1)])
    bm = bmesh.new()
    bv = [bm.verts.new(v) for v in vs]
    for f in faces:
        bm.faces.new([bv[i] for i in f])
    _outward(bm, (0, -1, 0))
    o = finish(name, bm, smooth=True)
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = -1.0; apply_mod(o, md)
    md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel; md.segments = 2; md.limit_method = 'ANGLE'; md.angle_limit = RAD(50)
    apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


# ---------------------------------------------------------------- plastische Hände und Füße (Kommentare 02.12.2026:
# „Hände, Füße und Zehen mehr 3D, sie wirken sehr eckig und kantig“, „nicht so komische Blöcke“)

def soft_union(name, objs, voxel=0.011, smooth=4, tris=1300, floor=None):
    """mehrere runde Teile zu einer Form verschmelzen (neu vernetzen, glätten, ausdünnen): plastische Hände und Füße
    statt Quadern (Kommentar 02.12.2026: „Hände, Füße und Zehen mehr 3D, sie wirken sehr eckig und kantig“)"""
    g = join_parts(objs, name)
    rot = Euler((0.31, 0.42, 0.23)).to_matrix().to_4x4()          # schräges Raster: keine Treppenstufen an geraden Flächen
    g.data.transform(rot); g.data.update()
    remesh(g, voxel)
    g.data.transform(rot.inverted()); g.data.update()
    md = g.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = smooth; apply_mod(g, md)
    if floor is not None:
        for v in g.data.vertices:
            v.co.z = max(v.co.z, floor)
    g.data.calc_loop_triangles()
    n = len(g.data.loop_triangles)
    if n > tris:
        md = g.modifiers.new("Weniger", 'DECIMATE'); md.ratio = tris / n; apply_mod(g, md)
    for pl in g.data.polygons:
        pl.use_smooth = True
    g.data.materials.clear()
    return g


def roll(name, p0, p1, r, squash=(1, 1, 1)):
    """rundes Glied zwischen zwei Punkten (Röhre mit Kugelenden)"""
    return [tube(name, [tuple(p0), tuple(p1)], [r, r], segs=12), sphere(name + "a", tuple(p0), r, segs=(12, 8)), sphere(name + "b", tuple(p1), r, segs=(12, 8))]


def fist_frame(ax, s_, front=(0, -1, 0)):
    """Achsen für soft_fist, so wie eine Faust am hängenden Arm wirklich sitzt (Kommentar 02.12.2026: die Fäuste saßen
    um eine Vierteldrehung falsch, der Daumen lag verkehrt): die Knöchelreihe läuft von vorn nach hinten, die
    Handfläche mit den eingerollten Fingern zeigt zum Körper, der Handrücken nach außen, der Daumen liegt vorn.
    ax = Richtung des Unterarms, s_ = +1 linke / −1 rechte Körperseite, front = wohin „vorn“ zeigt, wenn der Arm hängt
    (bei Figuren, deren Unterarm in der Ruhehaltung nach vorn zeigt, ist das in der Ruhehaltung oben).
    Liefert (side_v, fwd, inner_sign)."""
    ax = Vector(ax).normalized()
    side_v = Vector(front) - ax * Vector(front).dot(ax); side_v.normalize()
    inner = Vector((-s_, 0.0, 0.0)); inner -= ax * inner.dot(ax); inner -= side_v * inner.dot(side_v); inner.normalize()
    return side_v, inner, 1.0


def soft_fist(name, origin, ax, side_v, fwd, inner_sign, size, mat, tris=1300):
    """plastische, geschlossene Faust. Eigener Rahmen: x quer über die Knöchel (side_v), y entlang des Arms vom
    Handgelenk weg (ax), z zur Fingerseite (fwd; bei hängendem Arm nach vorn). Gewölbter Handrücken, vier einzelne
    runde Fingerglieder mit Knöcheln, Daumen quer über Zeige- und Mittelfinger. size = halbe Breite über die Knöchel."""
    k = size / 0.15
    V = lambda x, y, z: Vector((x * k, y * k, z * k))
    parts = [sphere(name + "_Hand", tuple(V(0, 0.15, -0.012)), 0.15 * k, (1.0, 0.86, 0.74), segs=(20, 12)),          # Handrücken und Ballen
             sphere(name + "_Gelenk", tuple(V(0, 0.03, -0.01)), 0.105 * k, (1.0, 0.9, 0.9), segs=(14, 10))]
    for i, x in enumerate((-0.108, -0.036, 0.036, 0.108)):
        r = (0.037 if i in (1, 2) else 0.034) * k
        drop = 0.0 if i in (1, 2) else -0.012                    # Zeige- und kleiner Finger etwas kürzer
        parts += roll("%s_Finger%d" % (name, i), V(x, 0.115, 0.098), V(x, 0.232 + drop, 0.102), r)                    # Mittelglied vorn
        parts += roll("%s_Grund%d" % (name, i), V(x, 0.258 + drop, 0.082), V(x, 0.262 + drop, -0.03), r * 1.03)       # Grundglied unten
        parts.append(sphere("%s_Knoechel%d" % (name, i), tuple(V(x, 0.262 + drop, -0.062)), r * 1.12, segs=(12, 8)))   # Knöchel
        parts.append(sphere("%s_Kuppe%d" % (name, i), tuple(V(x, 0.105, 0.07)), r * 0.95, segs=(12, 8)))               # Fingerkuppe liegt im Ballen
    t = inner_sign
    parts.append(sphere(name + "_Daumenballen", tuple(V(t * 0.135, 0.135, 0.015)), 0.058 * k, segs=(14, 10)))
    parts += roll(name + "_Daumen1", V(t * 0.15, 0.12, 0.03), V(t * 0.118, 0.085, 0.108), 0.043 * k)
    parts += roll(name + "_Daumen2", V(t * 0.118, 0.085, 0.108), V(t * 0.005, 0.1, 0.142), 0.037 * k)
    g = soft_union(name, parts, voxel=0.0105 * max(k, 1.0), smooth=3, tris=tris)
    M4 = Matrix((side_v, ax, fwd)).transposed().to_4x4(); M4.translation = origin
    g.data.transform(M4)
    if M4.to_3x3().determinant() < 0:
        g.data.flip_normals()
    g.data.update()
    return give(g, mat)


def stone_fist_parts(name, origin, ax, side_v, fwd, inner_sign, size, mat, mat_fingers=None, bevel=0.007):
    """kantige Steinfaust aus Blöcken (für Steinfiguren, deren Hände nicht menschlich wirken sollen) im selben Rahmen
    wie soft_fist: Handblock, vier eingeklappte Fingerblöcke mit Fugen (Grundglied an der Stirnseite, Mittelglied
    auf der Handfläche), Daumen aus zwei Blöcken quer über Zeige- und Mittelfinger. Liefert die Teile als Liste."""
    k = size / 0.15
    M4 = Matrix((side_v, ax, fwd)).transposed().to_4x4(); M4.translation = origin
    flip = M4.to_3x3().determinant() < 0
    mat_fingers = mat_fingers or mat
    def box(nm, x0, x1, y0, y1, z0, z1, m, taper=1.0, bv=bevel):
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        pts = [Vector((cx + (x - cx) * t, y, cz + (z - cz) * t)) * k for y, t in ((y0, 1.0), (y1, taper)) for x in (x0, x1) for z in (z0, z1)]
        o = hull(nm, [M4 @ q for q in pts], bv * max(k, 1.0))
        if flip:
            o.data.flip_normals(); o.data.update()
        return give(o, m)
    parts = [box(name + "_Hand", -0.15, 0.15, -0.02, 0.25, -0.105, 0.035, mat, taper=1.05, bv=bevel * 1.6)]
    for i, x in enumerate((-0.111, -0.037, 0.037, 0.111)):
        d = 0.0 if i in (1, 2) else -0.014                            # Zeige- und kleiner Finger etwas kürzer
        parts.append(box("%s_Grund%d" % (name, i), x - 0.034, x + 0.034, 0.215 + d, 0.305 + d, -0.1, 0.118, mat_fingers))
        parts.append(box("%s_Mittel%d" % (name, i), x - 0.033, x + 0.033, 0.085, 0.235 + d, 0.045, 0.132, mat_fingers, taper=1.0))
    t = inner_sign
    x0, x1 = sorted((t * 0.128, t * 0.186))                            # Daumen: schlankes Grundglied an der Seite, Endglied flach über den Fingern
    parts.append(box(name + "_Daumen1", x0, x1, 0.03, 0.165, -0.035, 0.092, mat_fingers, taper=0.92))
    x0, x1 = sorted((t * 0.0, t * 0.178))
    parts.append(box(name + "_Daumen2", x0, x1, 0.075, 0.155, 0.1, 0.156, mat_fingers, taper=0.88))
    return parts


def soft_foot(name, fx, mat, tris=900):
    """abgerundete Fußkappe mit drei gewölbten Zehen (Sohle eben am Boden), Mitte der Kappe bei x = fx"""
    parts = [sphere(name + "_Kappe", (fx, -0.115, 0.07), 1.0, (0.19, 0.2, 0.125), segs=(20, 12)),
             sphere(name + "_Ferse", (fx, 0.02, 0.09), 1.0, (0.165, 0.13, 0.13), segs=(16, 10))]
    for i in range(3):
        x0 = fx + (i - 1) * 0.118
        parts.append(sphere("%s_Zehe%d" % (name, i), (x0, -0.292, 0.048), 1.0, (0.062, 0.1, 0.064), segs=(14, 10)))
        parts.append(sphere("%s_Zehenkuppe%d" % (name, i), (x0, -0.35, 0.036), 1.0, (0.05, 0.045, 0.048), segs=(12, 8)))
    g = soft_union(name, parts, voxel=0.0105, smooth=3, tris=tris, floor=0.0)
    return give(g, mat)


def soft_boot(name, lo, hi, mat, tris=900):
    """abgerundeter Fuß mit drei gewölbten Zehen, eingepasst in den Kasten lo..hi (Ausdehnung des alten Fußes):
    Zehen zeigen nach vorn (−y), Sohle eben am Boden"""
    g = soft_foot(name, 0.0, mat, tris=tris)
    cs = [v.co for v in g.data.vertices]
    a = Vector((min(c.x for c in cs), min(c.y for c in cs), 0.0)); b = Vector((max(c.x for c in cs), max(c.y for c in cs), max(c.z for c in cs)))
    lo, hi = Vector(lo), Vector(hi)
    sc = Vector(((hi.x - lo.x) / (b.x - a.x), (hi.y - lo.y) / (b.y - a.y), max(hi.z, 0.12) / b.z))
    for v in g.data.vertices:
        v.co = Vector((lo.x + (v.co.x - a.x) * sc.x, lo.y + (v.co.y - a.y) * sc.y, v.co.z * sc.z))
    g.data.update()
    return g


def soft_merge(name, parts, mat, voxel=0.012, smooth=5, tris=1800):
    """mehrere Blöcke zu einer weich geformten Fläche verschmelzen (Gesicht: Wangen, Schnauze, Stirn gehen ineinander
    über, statt wie zusammengesetzte Blöcke zu wirken)"""
    g = soft_union(name, parts, voxel=voxel, smooth=smooth, tris=tris)
    return give(g, mat)
