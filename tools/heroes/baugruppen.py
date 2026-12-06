# Bearbeitbare .blend mit benannten Baugruppen (Vorlage_Raw/Agent_Fliegerhund_v1/PRUEFUNG_UND_UEBERGABE.md): zerlegt das
# fertige, gemeinsame Netz eines Premium-Helden nach seinen Merkmalen „teil“ und „gruppe“ und nach dem führenden Knochen
# in benannte Objekte, je Baugruppe eine eigene Sammlung. Skelett, Bewegungen, Materialien, UVs und Gewichte bleiben
# erhalten. Die GLB fürs Spiel ist davon unberührt: Sie bleibt ein einziges Netz (Exportweg der Bauskripte).
# Aufruf (die .blend kommt aus dem Bauskript mit BLEND=<datei>):
#   blender -b <held.blend> -P tools/heroes/baugruppen.py -- <held> <ziel.blend>
# <held>: fliegerhund, agent oder jaspa
import bpy, bmesh, sys
import numpy as np

def values(me, name):
    a = np.zeros(len(me.vertices), np.float32)
    me.attributes[name].data.foreach_get("value", a)
    return np.rint(a).astype(int)

def leading_bone(o):
    """Name des Knochens mit dem größten Gewicht je Punkt (leer, wenn der Punkt keinem folgt)"""
    names = {g.index: g.name for g in o.vertex_groups}
    out = [""] * len(o.data.vertices)
    for v in o.data.vertices:
        best = 0.0
        for g in v.groups:
            if g.weight > best:
                best, out[v.index] = g.weight, names[g.group]
    return out

def side_name(bone):
    return "links" if bone.endswith(".L") else "rechts"

# ---------------------------------------------------------------- Regeln je Held (Nummern wie in den Bauskripten)

def fliegerhund(t, g, bone, z):
    T_CAP, T_JACKET, T_BOOT, T_SOLE, T_STRAP, T_METAL, T_LENS, T_SCARF, T_CREAM = 2, 3, 7, 8, 9, 10, 11, 13, 1
    if g == 1:
        return "Kappe und Brille" if t in (T_CAP, T_METAL, T_LENS, T_STRAP) else "Kopf"
    if g in (2, 3):
        return "Pfote " + ("links" if g == 2 else "rechts")
    if g == 4:
        return "Rucksack"
    if g == 5:
        return "Rotor"
    if bone.startswith("Schwanz"):
        return "Schwanz"
    if bone.startswith(("UpperArm", "ForeArm")):
        return "Arm " + side_name(bone)
    if bone.startswith(("Foot", "Leg")) and t in (T_BOOT, T_SOLE, T_STRAP, T_METAL):       # Hosenbein im Stiefel bleibt am Rumpf
        return "Stiefel " + side_name(bone)
    if t == T_SCARF:
        return "Halstuch"
    if t == T_CREAM:
        return "Fellkragen"
    if t in (T_STRAP, T_METAL):
        return "Gurte"
    return "Rumpf mit Jacke und Hose"

def agent(t, g, bone, z):
    T_SATIN, T_HAIR, T_TIE, T_SHOE, T_SOLE, T_SILVER, T_ROSE, T_LEAF, T_BELT, T_CABLE, T_JACKET = 3, 4, 6, 7, 8, 9, 10, 11, 15, 16, 17
    if g == 1:
        return "Haare" if t == T_HAIR else "Kopf"
    if g in (2, 3):
        return "Hand " + ("links" if g == 2 else "rechts")
    if g == 4:
        return "Pistole"
    if t == T_CABLE:
        return "Ohrhörer-Leitung"
    if bone.startswith(("UpperArm", "ForeArm")):
        return "Arm " + side_name(bone)
    if t in (T_SHOE, T_SOLE):
        return "Schuh " + side_name(bone)
    if t in (T_JACKET, T_SATIN, T_ROSE, T_LEAF):
        return "Smokingjacke"
    if t == T_TIE:
        return "Fliege"
    if t in (T_BELT, T_SILVER):
        return "Gürtel und Silber"
    return "Rumpf mit Hemd und Hose"

def jaspa(t, g, bone, z):
    T_HAIR, T_LEATHER, T_BOOT, T_SOLE, T_BRASS, T_CYAN, T_LENS, T_RIM = 5, 6, 7, 8, 9, 10, 12, 18
    if g == 1:
        if t == T_HAIR:
            return "Haare"
        return "Brille" if t in (T_BRASS, T_LENS, T_LEATHER) else "Kopf"
    if g in (2, 3):
        return "Hand " + ("links" if g == 2 else "rechts")
    if g >= 4:
        return "Armbrust"
    if bone.startswith(("UpperArm", "ForeArm")):
        return "Arm " + side_name(bone)
    if (bone.startswith(("Foot", "Leg")) and t in (T_BOOT, T_SOLE, T_CYAN)) or (bone.startswith("Foot") and t == T_BRASS):
        return "Stiefel " + side_name(bone)              # Hosenbein im Stiefel und Kniegurt bleiben draußen
    if bone.startswith("Shoulder") and t in (T_LEATHER, T_CYAN, T_RIM):
        return "Schulterpolster mit Kristallen"
    if t in (T_LEATHER, T_BRASS):
        return "Gürtel und Gurte"                         # Brustgurte, Gürtel mit Taschen, Kniegurte, Schnallen
    return "Rumpf mit Jacke und Hose"

RULES = {"fliegerhund": fliegerhund, "agent": agent, "jaspa": jaspa}

# ---------------------------------------------------------------- Zerlegen

def split(hero, out):
    rule = RULES[hero]
    src = max((o for o in bpy.data.objects if o.type == 'MESH' and "teil" in o.data.attributes), key=lambda o: len(o.data.polygons))
    me = src.data
    t, g = values(me, "teil"), values(me, "gruppe")
    bone = leading_bone(src)
    z = np.array([v.co.z for v in me.vertices])
    per_vertex = [rule(int(t[i]), int(g[i]), bone[i], float(z[i])) for i in range(len(me.vertices))]
    # jede Insel (zusammenhängendes Teil) kommt ganz in eine Baugruppe: die, zu der die meisten ihrer Punkte gehören
    par = list(range(len(me.vertices)))
    def find(a):
        while par[a] != a:
            par[a] = par[par[a]]; a = par[a]
        return a
    for e in me.edges:
        a, b = find(e.vertices[0]), find(e.vertices[1])
        if a != b:
            par[a] = b
    votes = {}
    for i, lab in enumerate(per_vertex):
        r = find(i); votes.setdefault(r, {}); votes[r][lab] = votes[r].get(lab, 0) + 1
    island = {r: max(v.items(), key=lambda kv: kv[1])[0] for r, v in votes.items()}
    labels = [island[find(p.vertices[0])] for p in me.polygons]
    total = sum(len(p.vertices) - 2 for p in me.polygons)
    order = list(dict.fromkeys(labels))
    root = bpy.data.collections.new(src.name)
    bpy.context.scene.collection.children.link(root)
    made = []
    for name in order:
        o = src.copy(); o.data = me.copy(); o.name = name; o.data.name = name
        bm = bmesh.new(); bm.from_mesh(o.data); bm.faces.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if labels[f.index] != name], context='FACES')
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')          # lose Punkte
        bm.to_mesh(o.data); bm.free(); o.data.update()
        coll = bpy.data.collections.new(name); root.children.link(coll); coll.objects.link(o)
        made.append((name, sum(len(p.vertices) - 2 for p in o.data.polygons)))
    for c in list(src.users_collection):
        c.objects.unlink(src)
    bpy.data.objects.remove(src)
    assert sum(n for _, n in made) == total, (sum(n for _, n in made), total)
    print("BAUGRUPPEN", made, "DREIECKE", total)
    bpy.ops.wm.save_as_mainfile(filepath=out)
    print("GESPEICHERT", out)

if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:]
    split(argv[0], argv[1])
