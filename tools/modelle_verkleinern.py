# Fertiges Modell auf ein Dreiecks-Budget verkleinern (30.11.2026, Anlass: App-Größe und Tempo auf dem Handy).
# Die Boss- und Monster-Skripte bauen für Nahaufnahmen (50 000 bis 120 000 Dreiecke); im Kampf sind die Figuren klein.
# Budgets: docs/MONSTER_EINBAU.md.
#
# Aufruf: blender -b -P tools/modelle_verkleinern.py -- <quelle.glb> <ziel.glb> <dreiecke> [kleinteile]
# „kleinteile“ als viertes Wort: Kleinteile bleiben auf jeden Fall ganz (Schrottkoloss: sonst fällt der Ofenbauch auseinander)
#
# Ablauf (seit 02.12.2026):
# 1. Flächen wieder verbinden. Im GLB hängt jede Fläche mit eigener Farbe oder harter Kante einzeln; verkleinert man so,
#    reißen die Kanten auf (Tempelkoloss: Gesicht zerfranst). Harte Kanten werden vorher aus den Flächenrichtungen gemerkt.
# 2. Zusammenhängende Teile zählen. Kleine Teile (Augen, Brauen, Zähne, Nieten; unter 200 Dreiecken) bleiben ganz,
#    gespart wird an den großen Teilen. Reicht das nicht, sinkt die Grenze schrittweise (100, 48, 24).
# 3. Auch an großen Teilen wird geschont, was man sofort sähe: Stellen, an denen ein anderes Teil dicht aufliegt
#    (eingelegte Linien, Fugen, Nähte zwischen Teilen – sonst schlägt die Fläche darunter durch oder es klafft ein Spalt),
#    und aufgemalte Muster auf glatten Flächen (Schwarzes Loch des Schlundwächters).
# 4. Skelett, Gewichte, Abwicklung, Farben je Ecke, Materialien, Bewegungen und Hilfsknoten (Muzzle) bleiben erhalten.
# Liegt das Modell schon unter dem Budget, wird es unverändert kopiert.
import bpy, bmesh, sys, shutil, math
from mathutils import kdtree

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST, TARGET = argv[0], argv[1], int(argv[2])
KEEP_SMALL = len(argv) > 3 and argv[3] == "kleinteile"
STEPS = (200, 100, 48, 24)
MIN_RATIO = 0.3            # stärker sollen große Teile nicht schrumpfen, solange noch Kleinteile mithelfen können
GROUP = "Verkleinern_frei"


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


def activate(o):
    bpy.ops.object.select_all(action='DESELECT')
    o.select_set(True); bpy.context.view_layer.objects.active = o


def connect(o):
    """lose Flächen verbinden, harte Kanten behalten"""
    activate(o)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.remove_doubles(threshold=1e-5, use_sharp_edge_from_normals=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    if o.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    o.data.use_auto_smooth = True
    o.data.auto_smooth_angle = math.pi


def islands(o):
    """zusammenhängende Teile: Liste aus (Dreiecke, Eckpunkt-Nummern)"""
    bm = bmesh.new(); bm.from_mesh(o.data)
    seen, out = set(), []
    for v in bm.verts:
        if v.index in seen:
            continue
        stack, vs, fs = [v], [], set()
        seen.add(v.index)
        while stack:
            w = stack.pop(); vs.append(w.index)
            for f in w.link_faces:
                fs.add(f)
            for e in w.link_edges:
                u = e.other_vert(w)
                if u.index not in seen:
                    seen.add(u.index); stack.append(u)
        out.append((sum(len(f.verts) - 2 for f in fs), vs))
    bm.free()
    return out


def guarded(o, isl, limit):
    """Eckpunkte großer Teile, an denen nicht gespart werden soll: dicht an einem anderen Teil oder mitten in einem Muster"""
    me = o.data
    part = [-1] * len(me.vertices)
    for i, (n, vs) in enumerate(isl):
        for v in vs:
            part[v] = i
    zs = [v.co.z for v in me.vertices]; ys = [v.co.y for v in me.vertices]
    radius = 0.012 * max(max(zs) - min(zs), max(ys) - min(ys), 1e-6)
    kd = kdtree.KDTree(len(me.vertices))
    for v in me.vertices:
        kd.insert(v.co, v.index)
    kd.balance()
    out = set()
    for i, (n, vs) in enumerate(isl):
        if n < limit:
            continue
        for v in vs:
            if any(part[j] != i for _, j, _ in kd.find_range(me.vertices[v].co, radius)):
                out.add(v)
    layer = me.color_attributes.active_color if len(me.color_attributes) else None
    if layer is not None and layer.domain == 'CORNER':
        acc = [[0.0, 0.0, 0.0, 0] for _ in me.vertices]
        for lp, d in zip(me.loops, layer.data):
            a = acc[lp.vertex_index]
            a[0] += d.color[0]; a[1] += d.color[1]; a[2] += d.color[2]; a[3] += 1
        col = [(a[0] / max(a[3], 1), a[1] / max(a[3], 1), a[2] / max(a[3], 1)) for a in acc]
        bm = bmesh.new(); bm.from_mesh(me)
        flat = []
        for v in bm.verts:                           # glatte Stelle: alle Flächen am Punkt zeigen fast in dieselbe Richtung
            ns = [f.normal for f in v.link_faces]
            flat.append(bool(ns) and all(ns[0].dot(n) > 0.95 for n in ns))
        for e in bm.edges:
            a, b = e.verts[0].index, e.verts[1].index
            if flat[a] and flat[b] and max(abs(col[a][k] - col[b][k]) for k in range(3)) > 0.16:
                out.add(a); out.add(b)
        bm.free()
    return out


def face_split(o, keep):
    """Dreiecke des Netzes: (geschont, frei) – geschont, sobald ein Eckpunkt geschont ist"""
    held = sum(len(p.vertices) - 2 for p in o.data.polygons if any(v in keep for v in p.vertices))
    return held, tris(o) - held


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
total = sum(tris(o) for o in meshes)
actions_before = sorted(a.name for a in bpy.data.actions)
if total <= TARGET:
    shutil.copyfile(SRC, DST)
    print("UNVERAENDERT", total, "Dreiecke")
else:
    parts = {}
    for o in meshes:
        connect(o)
        parts[o.name] = islands(o)
    # Grenze für „Kleinteil“ so wählen, dass an den freien Flächen nicht zu stark gespart werden muss
    for limit in STEPS:
        keep = {}
        for o in meshes:
            k = guarded(o, parts[o.name], limit)
            for n, vs in parts[o.name]:
                if n < limit:
                    k.update(vs)
            keep[o.name] = k
        split = {o.name: face_split(o, keep[o.name]) for o in meshes}
        held = sum(h for h, _ in split.values()); free = sum(f for _, f in split.values())
        ratio = (TARGET - held) / max(1, free)
        if ratio >= MIN_RATIO or KEEP_SMALL:
            break
    if ratio < 0.12:
        # zu viel Geschontes: dann müssen auch die geschonten Stellen mithelfen (freie Flächen zuerst)
        ratio_held = max(0.05, (TARGET - 0.12 * free) / max(1, held)); ratio = 0.12
    else:
        ratio_held = 1.0
    for o in meshes:
        held_o, free_o = split[o.name]
        if free_o == 0 and ratio_held == 1.0:
            continue
        g = o.vertex_groups.new(name=GROUP)
        loose = [v.index for v in o.data.vertices if v.index not in keep[o.name]]
        if loose:
            g.add(loose, 1.0, 'REPLACE')         # Gewicht 1: hier darf gespart werden; ohne Gewicht: geschont
        activate(o)
        md = o.modifiers.new("Weniger", 'DECIMATE')
        md.ratio = (ratio_held * held_o + ratio * free_o) / max(1, held_o + free_o)
        md.use_collapse_triangulate = True
        md.vertex_group = GROUP
        md.vertex_group_factor = 50.0
        # vor das Skelett setzen, sonst lässt sich der Schritt nicht anwenden
        while o.modifiers.find("Weniger") > 0:
            bpy.ops.object.modifier_move_up(modifier="Weniger")
        bpy.ops.object.modifier_apply(modifier="Weniger")
        o.vertex_groups.remove(o.vertex_groups[GROUP])
    after = sum(tris(o) for o in meshes)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=DST, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='AUTO', export_jpeg_quality=92)
    print("VERKLEINERT", total, "->", after, "Dreiecke, freie Flächen auf %.2f, geschont %d (Kleinteile unter %d)" % (ratio, held, limit),
          "Bewegungen", actions_before)
