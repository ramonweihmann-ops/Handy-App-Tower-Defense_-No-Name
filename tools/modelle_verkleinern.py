# Fertiges Modell auf ein Dreiecks-Budget verkleinern (30.11.2026, Anlass: App-Größe und Tempo auf dem Handy).
# Die Boss- und Monster-Skripte bauen für Nahaufnahmen (50 000 bis 120 000 Dreiecke); im Kampf sind die Figuren klein.
# Vorgabe aus docs/MONSTER_EINBAU.md: leicht ≤ 3 000, mittel ≤ 5 000, stark ≤ 7 000, Boss ≤ 12 000 Dreiecke.
#
# Aufruf: blender -b -P tools/modelle_verkleinern.py -- <quelle.glb> <ziel.glb> <dreiecke> [kleinteile]
# „kleinteile“ als viertes Wort: Kleinteile bleiben auf jeden Fall ganz (Schrottkoloss: sonst fällt der Ofenbauch auseinander)
# Liest das GLB, verringert jedes Netz im selben Verhältnis (kleine Teile unter 200 Dreiecken bleiben, damit Augen,
# Zähne und Nieten nicht zerfallen), behält Skelett, Gewichte, Abwicklung, Materialien, Bewegungen und Hilfsknoten
# (Muzzle) und schreibt es wieder als GLB. Liegt das Modell schon unter dem Budget, wird es unverändert kopiert.
import bpy, sys, shutil

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, DST, TARGET = argv[0], argv[1], int(argv[2])
KEEP_SMALL = len(argv) > 3 and argv[3] == "kleinteile"
KEEP_BELOW = 200


def tris(o):
    return sum(len(p.vertices) - 2 for p in o.data.polygons)


bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=SRC)
meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
total = sum(tris(o) for o in meshes)
actions_before = sorted(a.name for a in bpy.data.actions)
if total <= TARGET:
    shutil.copyfile(SRC, DST)
    print("UNVERAENDERT", total, "Dreiecke")
else:
    big = [o for o in meshes if tris(o) >= KEEP_BELOW]
    small = total - sum(tris(o) for o in big)
    if small > 0.3 * TARGET and not KEEP_SMALL:
        # sehr viele Kleinteile (z. B. Schrottkoloss): dann alle Teile ab 24 Dreiecken im selben Verhältnis verringern,
        # sonst blieben die Kleinteile voll erhalten und die großen Flächen müssten fast ganz verschwinden
        big = [o for o in meshes if tris(o) >= 24]
        small = total - sum(tris(o) for o in big)
    ratio = max(0.05, (TARGET - small) / max(1, sum(tris(o) for o in big)))
    for o in big:
        bpy.ops.object.select_all(action='DESELECT')
        o.select_set(True); bpy.context.view_layer.objects.active = o
        md = o.modifiers.new("Weniger", 'DECIMATE')
        md.ratio = ratio
        md.use_collapse_triangulate = True
        # vor das Skelett setzen, sonst lässt sich der Schritt nicht anwenden
        while o.modifiers.find("Weniger") > 0:
            bpy.ops.object.modifier_move_up(modifier="Weniger")
        bpy.ops.object.modifier_apply(modifier="Weniger")
    after = sum(tris(o) for o in meshes)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=DST, export_format='GLB', export_animations=True, export_animation_mode='ACTIONS',
                              export_yup=True, export_apply=False, export_force_sampling=True,
                              export_image_format='AUTO', export_jpeg_quality=92)
    print("VERKLEINERT", total, "->", after, "Dreiecke, Verhältnis %.3f" % ratio, "Bewegungen", actions_before)
