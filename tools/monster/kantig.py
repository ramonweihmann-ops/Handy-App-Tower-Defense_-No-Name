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


def harden(o, bevel=0.006, segs=2, angle=28.0):
    """Kanten weich brechen; glatt schattiert, damit die gebrochene Kante als heller Streifen wirkt"""
    bm = bmesh.new(); bm.from_mesh(o.data)                 # geschlossene Teile: Flächen sicher nach außen
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(o.data); bm.free(); o.data.update()
    if bevel > 0:
        md = o.modifiers.new("Fase", 'BEVEL'); md.width = bevel; md.segments = segs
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
