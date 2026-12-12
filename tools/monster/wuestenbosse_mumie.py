# Wüstenwelt, kleiner Boss „Mumie“ (Mockup, noch nicht im Spiel). Vorlage: Vorlage_Raw/Wuestenbosse_Referenz_v1/
# kleiner_boss_ansichten.png (große Hauptansicht links bestimmt Silhouette, Proportionen und Farben; rechts vorn, oben,
# Seite, hinten), kleiner_boss_details.png und BLENDER_HINWEISE.txt (Abschnitte GEMEINSAMER AUFBAU, KLEINER BOSS,
# MATERIALIEN, MODELLIERREIHENFOLGE, ANIMATION, KAMERAS UND ABNAHME).
# Aufruf: blender -b -P tools/monster/wuestenbosse_mumie.py -- wueste_mumie <ziel.glb>
#         STUFE=form …  nur die großen Volumen in Grau (Silhouette gegen die Hauptansicht prüfen)
#
# Entscheidungen:
# - Skelett und Bewegungen (Walk, Attack, Run) vom Brecher: seine Arme stehen in Ruhehaltung schräg nach außen wie in
#   der Vorlage (der Koloss lässt sie nach vorn hängen). Im Ruheskelett nur verschoben bzw. als Ganzes gedreht, nicht
#   neu aufgebaut: Beine um BEIN_DX nach außen (Platz für die breiten Füße), Oberarme um ARM_HEBEN weiter abgespreizt,
#   Unterarme um ELLENBOGEN nach vorn gebeugt (die Hände greifen nach vorn wie in der Hauptansicht). Die lokalen
#   Drehungen der Bewegungen bleiben, die Clips passen also weiter.
# - Der Kopf ist so groß wie in der Vorlage (etwa 0,45 der Höhe). Beim Angriff reißt der Brecher die Arme über den
#   Kopf; damit Arme und Hände nicht durch Kopf, Kragen und Schal fahren, werden die Oberarme in diesen Bildern so weit
#   gedreht, bis sie frei sind (keep_arms_clear, rechnet die Schlüsselbilder neu; Unterarm, Armreif und Hand halten
#   Abstand zum echten Tuch). Im Angriff gehen Hals und Kopf mit dem Brustkorb, die Schlüsselbeine nur zu 15 %
#   (ATTACK_DAEMPFEN): der große Kopf sitzt fest im Kragen; Rumpf, Ellenbogen und Handgelenke beugen sich im Angriff
#   weniger. In allen Bewegungen stehen die Oberarme ARM_AUS weiter außen, in Walk und Run schwingen sie weniger
#   (ARM_DAEMPFEN: die Schulterkappe bleibt unter dem Kragen) und die Oberschenkel stehen BEIN_AUS weiter außen.
# - Maße aus der Vorderansicht der Vorlage (VORN, px_map): Figur 2,2 hoch, schlanke Beine mit Lücke, breite Füße.
# - Weiche Formen (Clay/Vinyl): dunkler Grundkörper aus Metaballs, mit Bone Heat auf das Skelett gewichtet.
# - Lagen (Runde 4, Kommentar 10.12.: „locker, nicht straff … die Leinen dürfen nicht ineinanderlaufen“): jede Binde
#   und jedes Tuch wird mit drape() über die schon liegenden Lagen gelegt (Stack): je Fläche Strahlen etwa alle 1 cm,
#   jeder Punkt liegt um einen kleinen Abstand über der obersten Lage darunter. Feste Reihenfolge, jede Binde über der
#   vorigen, mit sichtbarer Stärke, gerundeten Rändern, leicht wechselnder Breite und Schräge; einzelne Ränder heben
#   sich ab. Kopf: Nacken-, Mund-, Mittel-, Ober-, zwei Scheitel- und Stirnband, darauf der Goldreif. Beine: breite
#   Binden wie Dachziegel, die Bandenden heben sich etwas ab. Hüfte von innen nach außen: drei Bindenstufen, roter Lendenschurz vorn und
#   hinten, als oberste Lage ein glattes Lederband als Gürtel. Schal (Runde 6, Kommentar 11.12.: „noch etwas ruckelig an
#   den Ecken, wo er weich liegen müsste … softer und an den Körper angeschmiegt“): ein Tuch, das vorn als V eng auf der
#   Brust und hinten als kurzer runder Rand auf dem Rücken liegt, mit einer weichen Falte quer und gerolltem Saum (statt
#   der Zacken nur einzelne flache Kerben); darauf der Kragen: zwei weiche Wülste übereinander rund um den Hals, oben
#   eng unter dem Kopf, unten auf Tuch, Schultern und Nacken, die Falte dazwischen wandert in sanften Wellen. Alle Höhen
#   laufen rundum weich (geglättete Hüllkurven statt Stufen je Abschnitt, 36 Abschnitte); beide Teile sind nur die
#   sichtbare Oberseite (keine verdeckte Unterseite), Farbe ohne Unterschied je Fläche. Gesicht, Augenschlitz und
#   Mundbinde bleiben frei. Hinten geht es in den Umhang über, der eng am
#   Rücken liegt; sein linker Zipfel hängt bis etwa zum Knie.
# - Arme und Rumpf (Runde 5b, „der Arm IST aus dicken beigen Wickeln“): Schindel-Wickel (shingle) statt dünner
#   Streifen. Jeder Arm hat von der Schulter bis unter den Armreif sieben dicke Bänder um eine Mittellinie (Spine, am
#   Ellenbogen weich gerundet): kurze, leicht konische Ringe mit 12 Seiten, der untere Rand greift wie eine Dachschindel
#   über das nächste Band (sichtbare Stufe gut 1 cm, Kante gefast), abwechselnd 5 bis 10 Grad schräg. Das oberste ist
#   eine runde Kappe über der Schulter, die zwei obersten bleiben zur Achsel hin offen. Der Rumpf hat von unter dem
#   Gürtel bis unter Schal und Kragen fünf solche Wickel, deren Querschnitt dem (angehobenen) Brustkorb folgt; der
#   oberste nur vorn und hinten, darüber das Brustkreuz. Der dunkle Grundkörper ist an Armen und Schultern dünn und
#   liegt überall unter den Wickeln.
# - Armreif: dickes, enges Goldband (Wand gut 3,5 cm, Höhe knapp 10 cm) direkt auf dem untersten Armband, außen etwa
#   1,25 × so weit wie das Handgelenk. Hand (Runde 6, Kommentar 11.12.: „Die Hände sehen etwas sehr menschlich aus. Die
#   Finger müssen etwas steiniger wirken“; nach kleiner_boss_details.png, Feld „Hand“): breite, klobige Pranke als
#   dunkelbrauner Block mit gefasten Kanten (knapp 1,4 × so breit wie der Reif), wie im Feld „Hand“ drei kurze, dicke,
#   kantige beige Finger und der Daumen (bisher vier Finger), wie aus Stein gehauen: ebene Seiten, gefaste Kanten, ein harter Knick mit flacher Fuge statt
#   weicher Krümmung, stumpfe ebene Kuppe, je eine abgeschlagene Ecke. Das Handgelenk ist eine gewickelte Kugelzone um
#   das Gelenk (HAND_KUGEL): sie steckt im Ende des untersten Armwickels und dreht sich darin, ohne ihn zu schneiden.
# - Fuß (Runde 6b, Kommentar 12.12.: „Die Leinen an den Fußspitzen sitzt locker, das sieht man von vorne … straffer an
#   den Fuß setzen. Die Goldringe sollen ebenfalls ordentlich am Arm und Bein sitzen.“): kompakte Schuhform aus einem
#   Stück (foot_field: Fersenkugel um das Fußgelenk, Fersenblock, breiter Block über Spann und Zehenansatz, ebene
#   Sohle). Die Wickel sind schräge Stufen in dieser Form, liegen also ohne Abstand an; der vorderste bildet den glatten
#   Rand, der rundum in die dunkle Zehenkappe (Block mit drei Zehen) taucht. Kein loses Band mehr. Die Schienbeinbinde
#   endet mit waagrechtem Rand 5,5 mm über der Fersenkugel und gleitet bei jeder Drehung des Fußes auf ihr.
# - Brust (Runde 5): ein flaches Ellipsoid hebt die Brust an und wölbt sie vor, die Rumpfwickel folgen ihr.
# - Bewegung ohne Schnitte (Runde 5): der Grundkörper wird unter allen deckenden Lagen um KOERPER_EIN eingezogen
#   (shrink_under), seine Bone-Heat-Gewichte werden an Taille und Hüfte bereinigt (clean_weights: keine Arm- und
#   Schenkelanteile im Rumpf). In Walk und Run sind Knie und Hüfte gedämpft (KNIE_DAEMPFEN, HUEFT_DAEMPFEN), damit
#   Schenkelbinden, Hüftstufen und Fußreife einander nicht durchdringen.
# - Vor dem Zusammenfügen zählt layer_report() je Teilepaar die sich schneidenden Flächen (BVHTree.overlap); gewollte
#   Verbindungen (ANBAU: Bandenenden im Knoten, Fassungen auf Reif und Gürtel, Gelenke von Kopf, Hand und Fuß, Finger,
#   Zehen, Augen) werden getrennt genannt. MUMIE_BEWEGUNG=1 prüft dasselbe in Walk, Run und Attack (motion_report).
# - Goldreife (Runde 6b): glatt, mit gleichmäßigem gerundetem Querschnitt, an Hand und Fuß breite, dicke Manschetten
#   (Wand 3,6 cm, Höhe 9,6 cm). Jeder Reif sitzt eng auf der Binde darunter (fit_ring): seine Innenwand folgt ihr je
#   Richtung und Höhe mit 2,5 mm Abstand, die Richtungen sind die Ecken der Binde; der Abstand wird an Zwischenpunkten
#   nachgemessen und ausgegeben (REIF …). Der Fußreif liegt waagrecht tief über dem Fuß, seine Wand folgt der Neigung
#   des Beins; die Schienbeinbinde ist unter ihm ein gerader Kegel, je Richtung so eng wie Körper und Fersenkugel es
#   zulassen. Reif und Binde darunter gehen gleich mit (share_weights: der Reif bekommt die gemittelten Gewichte der
#   Bindenpunkte unter ihm; die Binde ist dort starr am Unterarm bzw. Schienbein, also ist auch der Reif starr). An
#   der Stirn ein Bogen über das Stirnband.
# - Gewichte: Binden übernehmen die des Körpers darunter. Starr: Kopf mit Reif, Stein und Bandenenden (Head), Gürtel mit
#   Schnalle und Stufen (Hips), Armreifen (ForeArm), Hände (Hand), Fußreifen (Leg), Füße (Foot). Kragen am Brustkorb
#   (etwas mit Hals und Kopf), Schultertuch nah am Hals am Brustkorb, außen wie die Schultern darunter. Armwickel nur
#   nach der Lage entlang des Arms (arm_w: alle Lagen an einer Stelle gehen gleich mit): oben mit dem Brustkorb, dann
#   starr am Oberarm, am Ellenbogen weich, unten starr am Unterarm. Rumpfwickel und Brustkreuz nach der Höhe wie der
#   Umhang, unten mit weichem Übergang zur Hüfte; Umhang mit weichem Übergang den Rücken hinunter, sein Zipfel links
#   unten mit dem Oberschenkel; Lendenschurz unten halb mit den Oberschenkeln.
# - Farben je Ecke (tone()/bake_tones() aus kantig.py, auf das Kampflicht abgestimmt), keine Textur. Augen leuchten
#   über ein eigenes Material „Mumie_Augen“ (Stärke im Spiel getrennt einstellbar).
# - Die zwei Bandenenden sitzen links hinten am Kopf, so wie die Vorlage sie von vorn zeigt (Bildseite links = rechte
#   Körperseite, −x). Der Umhang folgt Haupt- und Seitenansicht (links bis etwa zum Knie).
# - Budget Boss: höchstens 14 000 Dreiecke.
# - MUMIE_TEILE=<datei.blend> sichert die Einzelteile vor dem Zusammenfügen (zum Nachmessen von Querschnitten).
#   MUMIE_PAARE=1 nennt bei MUMIE_BEWEGUNG auch im Angriff alle Teilepaare je Bild (sonst nur die vier größten).
import os, sys, bisect, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kantig import *
from kantig import _outward
from tempelplanet import rigid, finish_armor     # starre Teile und Zusammenbau wie beim Tempelkoloss
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from mathutils import Quaternion

STUFE = os.environ.get("STUFE", "voll")
H = 2.2                   # Höhe der Figur (Scheitel)
BEIN_DX = 0.08            # Beine im Skelett nach außen versetzt
ARM_HEBEN = 19.0          # Oberarme im Skelett weiter abgespreizt (Grad): Hände neben der Hüfte, nicht davor
BEIN_AUS = 5.0            # in Walk und Run die Oberschenkel etwas nach außen (Grad): die Fußreife streifen sich nicht
ARM_AUS = 2.0             # in Walk, Attack und Run die Oberarme zusätzlich nach außen (Grad): Gürtel und Hüfte bleiben frei
ELLENBOGEN = 35.0         # Unterarme im Skelett nach vorn gebeugt (Grad)
KOERPER_EIN = 0.045       # Grundkörper unter deckenden Lagen so tief eingezogen (m): in Bewegung kommt er nicht durch

# Vorderansicht der Vorlage (Ausschnitt 750..1140 × 60..450, doppelt vergrößert): Mitte x 383, Boden y 755, Höhe 737 px
VORN = px_map(383, 755, H / 737.0)

HEAD_C = Vector((0.0, -0.02, 1.70))       # Mitte des Kopfes (der untere Teil steckt im Schal)
HEAD_R = Vector((0.5, 0.46, 0.47))        # Halbachsen der Kopfkugel ohne Bandagen: etwas breiter als hoch
MULDE_Z = 1.565                           # Mitte der Gesichtsöffnung


# ---------------------------------------------------------------- Skelett

def widen_legs(arm, dx):
    """Beinketten im Ruheskelett seitlich verschieben (Richtungen bleiben, die Bewegungen passen weiter)"""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        root = eb["mixamorig:%sUpLeg" % side]
        root.use_connect = False
        for b in [root] + list(root.children_recursive):
            b.head.x += s * dx; b.tail.x += s * dx
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def rotate_chain(arm, root_name, pivot, axis, deg):
    """Knochen ab root_name (mit allen Kindern) im Ruheskelett um pivot drehen. Die Bewegungen (lokale Drehungen)
    bleiben gleich; die Haltung ändert sich in jedem Bild um dieselbe Drehung im Elternraum."""
    bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='EDIT')
    eb = arm.data.edit_bones
    root = eb[root_name]
    M = Matrix.Translation(pivot) @ Matrix.Rotation(RAD(deg), 4, Vector(axis).normalized()) @ Matrix.Translation(-Vector(pivot))
    for b in [root] + list(root.children_recursive):
        b.transform(M, scale=False, roll=True)
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.context.view_layer.update()


def shape_arms(arm, raise_deg, elbow_deg):
    """Arme wie in der Vorlage: Oberarm etwas weiter abgespreizt, Unterarm im Ellenbogen nach vorn gebeugt
    (die Hände greifen nach vorn). Drehachse am Ellenbogen ist die Beugeachse (Oberarm × vorn)."""
    for side, s in (("Left", 1.0), ("Right", -1.0)):
        sh = BP(arm, side + "Arm")
        rotate_chain(arm, "mixamorig:%sArm" % side, sh, (0, 1, 0), -s * raise_deg)
        sh, el = BP(arm, side + "Arm"), BP(arm, side + "ForeArm")
        h = (el - sh).normalized().cross(Vector((0, -1, 0))).normalized()
        rotate_chain(arm, "mixamorig:%sForeArm" % side, el, h, elbow_deg)


def BP(arm, name, t=0.0):
    b = arm.data.bones["mixamorig:" + name]
    return arm.matrix_world @ b.head_local.lerp(b.tail_local, t)


# ---------------------------------------------------------------- Farben

def mumie_tones():
    return {
        "bandage": tone("Bandage", (0.86, 0.67, 0.53), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.52, 0.34, 0.27)),
        "bandage_hi": tone("Bandage_hell", (0.9, 0.72, 0.58), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.55, 0.37, 0.29)),
        "bandage_lo": tone("Bandage_dunkel", (0.81, 0.62, 0.49), kind="haut", var=0.03, edge=0.08, ao=0.4, shade=(0.48, 0.31, 0.25)),
        "koerper": tone("Koerper", (0.40, 0.27, 0.25), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.20, 0.12, 0.12)),
        "kopf": tone("Kopf", (0.47, 0.33, 0.29), kind="haut", var=0.03, edge=0.08, ao=0.45, shade=(0.24, 0.15, 0.14)),
        "mulde": tone("Mulde", (0.17, 0.10, 0.10), kind="haut", var=0.02, edge=0.04, ao=0.3, shade=(0.08, 0.05, 0.05)),
        "gold": tone("Gold", (0.95, 0.66, 0.16), kind="metall", var=0.03, edge=0.2, ao=0.35, shade=(0.6, 0.34, 0.06)),
        "gold_matt": tone("Gold_matt", (0.9, 0.62, 0.16), kind="haut", var=0.03, edge=0.16, ao=0.35, shade=(0.55, 0.32, 0.06)),
        "stein": tone("Stein", (0.15, 0.42, 0.96), kind="glanz", var=0.06, edge=0.3, ao=0.2, shade=(0.05, 0.16, 0.5)),
        "schal": tone("Schal", (0.71, 0.27, 0.18), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.40, 0.12, 0.09)),
        "schal_lo": tone("Schal_dunkel", (0.62, 0.22, 0.15), kind="stein", var=0.03, edge=0.08, ao=0.45, shade=(0.34, 0.10, 0.08)),
        # Schal (Kommentar 11.12.): weich, also ohne Unterschied je Fläche und ohne helle Kanten
        "schal_tuch": tone("Schal_Tuch", (0.62, 0.22, 0.15), kind="stein", var=0.0, edge=0.03, ao=0.45, shade=(0.34, 0.10, 0.08)),
        "schal_kragen": tone("Schal_Kragen", (0.665, 0.245, 0.165), kind="stein", var=0.0, edge=0.03, ao=0.45, shade=(0.37, 0.11, 0.085)),
        "guertel": tone("Guertel", (0.50, 0.28, 0.16), kind="haut", var=0.03, edge=0.14, ao=0.35, shade=(0.28, 0.14, 0.07)),
        "loch": tone("Loch", (0.17, 0.09, 0.06), kind="haut", var=0.0, edge=0.0, ao=0.1),
        # Hände (Kommentar 11.12.): wie behauener Stein – matt, Flächen leicht verschieden, gebrochene Kanten heller
        "finger": tone("Finger", (0.89, 0.72, 0.58), kind="stein", var=0.05, edge=0.16, ao=0.42, shade=(0.54, 0.36, 0.28)),
        "hand": tone("Hand", (0.40, 0.27, 0.25), kind="stein", var=0.05, edge=0.14, ao=0.45, shade=(0.20, 0.12, 0.12)),
        "zehen": tone("Zehen", (0.47, 0.32, 0.32), kind="haut", var=0.03, edge=0.14, ao=0.4, shade=(0.24, 0.14, 0.15)),
    }


# ---------------------------------------------------------------- große Volumen

def body_shape(arm):
    """dunkler Grundkörper: Rumpf, Hals, Arme, Beine (ohne Kopf, Hände, Füße) aus Metaballs, zu einer Hülle vereint"""
    R = mb_family("Rumpf")
    mb_ell(R, (0, 0.04, 0.74), (0.26, 0.2, 0.14))               # Becken (endet höher: mehr Bein sichtbar)
    mb_ell(R, (0, 0.03, 0.88), (0.25, 0.185, 0.14))             # Taille, leicht eingezogen (Hüfte lesbar)
    mb_ell(R, (0, 0.04, 1.02), (0.32, 0.22, 0.16))              # Brust
    mb_ell(R, (0, -0.03, 1.07), (0.25, 0.17, 0.11))             # Brustkorb vorn angehoben (Runde 5: „Brust anheben“)
    mb_ell(R, (0, 0.05, 1.08), (0.31, 0.19, 0.085))             # Schulterpartie (schmal: die Kappen bilden die Schulter)
    mb_caps(R, (0, 0.05, 1.08), (0, 0.04, 1.14), 0.12)          # Hals: endet unter dem Kopf (verschwindet im Kragen)
    parts = [R]
    for side, s in (("Left", 1), ("Right", -1)):
        A_ = mb_family("Arm" + side)
        sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
        mb_caps(A_, sh + (el - sh).normalized() * 0.1, el, 0.065)                  # dünn: die dicken Wickel geben die Form
        mb_caps(A_, el, wr - (wr - el).normalized() * 0.02, 0.07)
        parts.append(A_)
        L_ = mb_family("Bein" + side)
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        mb_ell(L_, (hp.x + 0.01 * s, 0.03, 0.55), (0.165, 0.165, 0.2))                # Oberschenkel, schlank (Spalt)
        mb_caps(L_, kn + Vector((0, 0, 0.04)), kn.lerp(an, 0.5), 0.14)               # Schienbein, zum Knöchel hin
        mb_caps(L_, kn.lerp(an, 0.5), an + Vector((0, 0, 0.05)), 0.12)               # schmaler werdend
        mb_ell(L_, tuple(kn.lerp(an, 0.3)), (0.15, 0.148, 0.12))                   # Wade
        parts.append(L_)
    meshes = [mb_to_mesh(o) for o in parts]
    body = join_parts(meshes, "Mumie_Koerper")
    remesh(body, 0.014)
    md = body.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 4; apply_mod(body, md)
    decimate_to(body, 650)
    return body


def decimate_to(o, tris):
    o.data.calc_loop_triangles()
    n = len(o.data.loop_triangles)
    if n > tris:
        md = o.modifiers.new("Weniger", 'DECIMATE'); md.ratio = tris / n; apply_mod(o, md)
    for pl in o.data.polygons:
        pl.use_smooth = True
    return o


def head_shape():
    """große glatte Kopfkugel (etwas breiter als hoch) mit breiter, runder Gesichtsöffnung (negatives Metaball).
    Die Flächen in der Öffnung werden ein eigenes, dunkleres Teil (Mulde). Liefert (Kopf, Mulde, BVH beider)."""
    R = mb_family("Kopf")
    mb_ell(R, tuple(HEAD_C), tuple(HEAD_R * 0.965))                      # etwas kleiner: die Binden liegen sicher darüber
    mb_ell(R, (0, HEAD_C.y - HEAD_R.y * 0.95, MULDE_Z), (0.37, 0.13, 0.14), neg=True)
    o = mb_to_mesh(R)
    remesh(o, 0.016)
    md = o.modifiers.new("Glatt", 'SMOOTH'); md.factor = 0.5; md.iterations = 3; apply_mod(o, md)
    decimate_to(o, 500)
    bvh = BVHTree.FromObject(o, bpy.context.evaluated_depsgraph_get())

    def in_mulde(c):
        q = c - HEAD_C
        return q.y < -0.15 and (q.x / HEAD_R.x) ** 2 + (q.y / HEAD_R.y) ** 2 + (q.z / HEAD_R.z) ** 2 < 0.875
    mulde = o.copy(); mulde.data = o.data.copy(); mulde.name = "Mulde"; link(mulde)
    for ob, keep in ((o, False), (mulde, True)):
        bm = bmesh.new(); bm.from_mesh(ob.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if in_mulde(f.calc_center_median()) != keep], context='FACES')
        bm.to_mesh(ob.data); bm.free()
    return o, mulde, bvh


def head_pt(q):
    """Punkt und Flächenrichtung auf dem Kopf-Ellipsoid in Richtung q (Einheitsvektor im Kugelraum)"""
    P = HEAD_C + Vector((q.x * HEAD_R.x, q.y * HEAD_R.y, q.z * HEAD_R.z))
    N = Vector((q.x / HEAD_R.x, q.y / HEAD_R.y, q.z / HEAD_R.z)).normalized()
    return P, N


def head_S(n, u):
    """Abtaster für Bänder auf dem Kopf: Band um die Achse n, Winkel 0 in Richtung u; t = Breitengrad (Grad)"""
    n = Vector(n).normalized(); u = Vector(u); u = (u - n * u.dot(n)).normalized(); v = n.cross(u)

    def S(th, phi):
        a, f = RAD(th), RAD(phi)
        return head_pt(math.cos(f) * (math.cos(a) * u + math.sin(a) * v) + math.sin(f) * n)
    return S


class Axis:
    """Abtaster für Bänder um Glieder und Rumpf: Strahlen von einer Achse nach außen auf den Grundkörper.
    th = Winkel um die Achse (0 in Richtung ref), t = Lage entlang der Achse (Länge ab a)."""
    def __init__(self, bvh, a, b, ref=(0, -1, 0), mirror=False, maxr=1.2, fallback=0.1):
        self.bvh = bvh; self.a = Vector(a); d = Vector(b) - self.a; self.L = d.length; self.ax = d / self.L
        self.maxr, self.fb = maxr, fallback
        r = Vector(ref); u = r - self.ax * r.dot(self.ax)
        if u.length < 1e-3:
            u = Vector((0, 0, 1)) - self.ax * self.ax.z
        self.u = u.normalized(); self.v = self.ax.cross(self.u); self.m = -1.0 if mirror else 1.0

    def __call__(self, th, t):
        a = RAD(th * self.m)
        p = self.a + self.ax * t; r = math.cos(a) * self.u + math.sin(a) * self.v
        hit = self.bvh.ray_cast(p, r, self.maxr)                        # nur das eigene Glied, nicht durch den Körper
        if hit[0] is None:
            return p + r * self.fb, r
        n = hit[1] if hit[1].dot(r) > 0 else -hit[1]
        return hit[0], (n * 0.5 + r * 0.5).normalized()


def ell_S(rx, ry, cy=0.04):
    """Abtaster für Bänder um Rumpf und Hüfte: glatte Ellipse innen im Körper (th = 0 vorn, 90 = +x), t = Höhe z;
    die Binde wird dann mit drape() auf die oberste Lage gelegt"""
    def S(th, t):
        a = RAD(th)
        P = Vector((rx * math.sin(a), cy - ry * math.cos(a), t))
        N = Vector((math.sin(a) / rx, -math.cos(a) / ry, 0.0)).normalized()
        return P, N
    return S


PROF_FLAT = [(-1.0, -0.15), (-0.55, 0.95), (0.55, 0.95), (1.0, -0.15)]       # flaches Band, Ränder im Körper
PROF_SOFT = [(-1.0, -0.15), (-0.6, 0.9), (0.0, 1.0), (0.6, 0.9), (1.0, -0.15)]
PROF_RING = [(-1.0, -0.4), (-1.0, 0.55), (-0.72, 1.0), (0.72, 1.0), (1.0, 0.55), (1.0, -0.4)]  # Reif mit sichtbarer Kante
PROF_HEAD = [(-1.0, -0.5), (-0.8, 0.6), (-0.4, 1.0), (0.4, 1.0), (0.8, 0.6), (1.0, -0.5)]     # dünnes Kopfband, weich gefast
PROF_LIMB = [(-1.0, 0.15), (-0.94, 0.8), (-0.82, 1.0), (0.82, 1.0), (0.94, 0.8), (1.0, 0.15)]  # Binde, Rand liegt auf
PROF_THIN = [(-1.0, -0.1), (-0.94, 0.75), (-0.82, 1.0), (0.82, 1.0), (0.94, 0.75), (1.0, -0.1)]   # flach, nur feine Fase


def band(name, S, thetas, center, hw, thick, lift, prof=PROF_FLAT, closed=False, taper=0.18, flare=0.0, ring=False):
    """Bandage als flaches, breites Band über einen Abtaster S(th, t) -> (Punkt, Richtung nach außen).
    thetas: Winkel entlang des Bandes; center(th)/hw(th): Mitte und halbe Breite (in t); thick: Stärke; lift: Abstand
    zur Unterlage (spätere Lagen liegen höher). Offene Bänder laufen an den Enden flach und schmal aus (taper).
    flare: Unterkante (s = −1) steht um diesen Betrag weiter ab (Stoffschürzen). ring: geschlossener Querschnitt."""
    n = len(thetas)
    rows = []
    for i, th in enumerate(thetas):
        e = 1.0
        if not closed and taper > 0:
            e = smooth01(min(i, n - 1 - i) / max((n - 1) * taper, 1e-6))
        c = center(th) if callable(center) else center
        w = hw(th) if callable(hw) else hw
        row = []
        for s, h in prof:
            P, N = S(th, c + s * w * (0.6 + 0.4 * e))
            off = lift + flare * (1 - s) * 0.5 + thick * (h * (0.25 + 0.75 * e) if h > 0 else h)
            row.append(P + N * off)
        rows.append((row, N))
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in row] for row, _ in rows]
    m = len(prof)
    pairs = list(range(n if closed else n - 1))
    flip = None
    for i in pairs:
        a, b = V[i], V[(i + 1) % n]
        ks = list(range(m - 1)) + ([m - 1] if ring else [])
        for k in ks:
            k2 = (k + 1) % m
            f = bm.faces.new([a[k], a[k2], b[k2], b[k]])
            if flip is None and k == m // 2 - 1 + (0 if m % 2 else 0):
                f.normal_update()
                flip = f.normal.dot(rows[i][1]) < 0
    if not closed:
        if ring:
            bm.faces.new(V[0]); bm.faces.new(list(reversed(V[-1])))
    if flip:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def degs(a, b, step):
    k = max(1, int(round(abs(b - a) / step)))
    return [a + (b - a) * i / k for i in range(k + 1)]


def ring_degs(step):
    k = int(round(360 / step))
    return [i * 360.0 / k for i in range(k)]


# ---------------------------------------------------------------- Lagen: jede Binde liegt über allem, was schon liegt

class Stack:
    """Teile, die schon liegen. Neue Binden werden darüber gelegt: ein Strahl von außen nach innen trifft die
    oberste Lage, die neue Binde liegt mit kleinem Abstand darüber (Kommentar 10.12.: „Die eine Leine liegt über der
    anderen und nicht drunter“)."""
    def __init__(self, objs=()):
        self.objs = list(objs); self._t = None

    def add(self, *objs):
        self.objs += list(objs); self._t = None
        return objs[0] if len(objs) == 1 else objs

    def tree(self):
        if self._t is None:
            vs, fs = [], []
            self._own = []
            for o in self.objs:                                        # Dreiecke: Nummern passen sicher zu _own
                mw = o.matrix_world; b = len(vs)
                o.data.calc_loop_triangles()
                vs += [mw @ v.co for v in o.data.vertices]
                fs += [[b + i for i in lt.vertices] for lt in o.data.loop_triangles]
                self._own += [o.name] * len(o.data.loop_triangles)
            self._t = BVHTree.FromPolygons(vs, fs) if fs else None
        return self._t

    def inside(self, q, gap):
        """liegt q in einem Teil des Stapels oder näher als gap an seiner Oberfläche?"""
        t = self.tree()
        if t is None:
            return False
        loc, nrm, i, dist = t.find_nearest(q)
        return loc is not None and (dist < gap or (q - loc).dot(nrm) < 0)

    def top(self, P, N, reach):
        """Höhe der obersten Lage über P in Richtung N (−reach, wenn dort nichts liegt)"""
        t = self.tree()
        if t is None:
            return -reach
        hit = t.ray_cast(P + N * reach, -N, 2 * reach)
        self.last = self._own[hit[2]] if hit[0] is not None else None
        return reach - hit[3] if hit[0] is not None else -reach


def drape(name, G, stack, T, gap=0.003, reach=0.12, closed=False, ring=False, base=0.0, soften=True, rigid=False, smooth=0):
    """Binde oder Tuch über die Lagen legen. G[i][k] = (P, N, h, extra): Punkt auf der Unterlage, Richtung nach außen,
    Anteil der Stärke T im Querschnitt (0 = Rand, 1 = volle Stärke), zusätzliches Abheben (Kante hebt sich ab).
    Jeder Punkt liegt um gap über der obersten Lage unter allen an ihn grenzenden Flächen (gemessen an ihm selbst,
    an den Kantenmitten und Flächenmitten), so schneidet keine Fläche die Lagen darunter. i läuft entlang der Binde
    (closed: geschlossen), k quer; ring: Querschnitt geschlossen (Unterseite). Ein 5. Wert in G ist ein eigener
    Mindestabstand (Tuch hängt frei). rigid: je Reihe ein gemeinsamer, glatt geführter Abstand (Gürtel). smooth:
    so oft werden die Abstände in beide Richtungen geglättet (nur nach oben: das Tuch überbrückt Stufen weich)."""
    n, m = len(G), len(G[0])

    def at(i, k):
        if closed:
            i %= n
        return G[i][k] if 0 <= i < n and 0 <= k < m else None
    req = [[base] * m for _ in range(n)]
    # Abstände der Strahlen dort messen, wo die Lage liegt (weit außen laufen die Strahlen auseinander)
    O = [[G[i][k][0] + G[i][k][1] * max(0.0, stack.top(G[i][k][0], G[i][k][1], reach)) for k in range(m)] for i in range(n)]
    for i in range(n if closed else n - 1):                            # je Fläche: höchste Lage darunter (Strahlen alle ~1 cm)
        for k in range(m - 1):
            q = [G[i][k], G[(i + 1) % n][k], G[(i + 1) % n][k + 1], G[i][k + 1]]
            o4 = [O[i][k], O[(i + 1) % n][k], O[(i + 1) % n][k + 1], O[i][k + 1]]
            nu = min(16, max(4, int(math.ceil(max((o4[0] - o4[1]).length, (o4[3] - o4[2]).length) / 0.009))))
            nv = min(16, max(4, int(math.ceil(max((o4[0] - o4[3]).length, (o4[1] - o4[2]).length) / 0.009))))
            h = -reach
            for u in [a / nu for a in range(nu + 1)]:
                for v in [b / nv for b in range(nv + 1)]:
                    w = ((1 - u) * (1 - v), u * (1 - v), u * v, (1 - u) * v)
                    P = sum((q[j][0] * w[j] for j in range(4)), Vector())
                    N = sum((q[j][1] * w[j] for j in range(4)), Vector())
                    L = max(N.length, 0.5)                             # die Fläche liegt zwischen den Ecken um 1/L tiefer
                    t = stack.top(P, N / L, reach)
                    h = max(h, t / L if t > 0 else t)
            for ii, kk in ((i, k), ((i + 1) % n, k), ((i + 1) % n, k + 1), (i, k + 1)):
                req[ii][kk] = max(req[ii][kk], h + gap)
    for i in range(n):
        for k in range(m):
            if len(G[i][k]) > 4:
                req[i][k] = max(req[i][k], G[i][k][4])
    if rigid:
        r = [max(row) for row in req]
        idx = lambda j: j % n if closed else min(max(j, 0), n - 1)
        r = [max(r[idx(j + d)] - 0.03 * abs(d) for d in range(-2, 3)) for j in range(n)]       # weicher Übergang
        r = [max(r[j], (r[idx(j - 1)] + r[j] + r[idx(j + 1)]) / 3) for j in range(n)]
        req = [[r[i]] * m for i in range(n)]
    for _ in range(smooth):                                            # weiches Tuch: Abstände in beide Richtungen glätten,
        nb = lambda i, k: [req[(i + di) % n if closed else min(max(i + di, 0), n - 1)][min(max(k + dk, 0), m - 1)]   # nie tiefer
                           for di, dk in ((-1, 0), (1, 0), (0, -1), (0, 1))]
        req = [[max(req[i][k], 0.5 * req[i][k] + 0.125 * sum(nb(i, k))) for k in range(m)] for i in range(n)]
    off = [row[:] for row in req]
    if soften:                                                         # weiche Rampe statt Stufe (nie tiefer als nötig)
        for i in range(n):
            for k in range(m):
                a, b = at(i - 1, k), at(i + 1, k)
                if a and b:
                    off[i][k] = max(req[i][k], 0.5 * req[i][k] + 0.25 * (req[(i - 1) % n][k] + req[(i + 1) % n][k]))
    bm = bmesh.new()
    V = [[bm.verts.new(G[i][k][0] + G[i][k][1] * (off[i][k] + T * G[i][k][2] + G[i][k][3])) for k in range(m)] for i in range(n)]
    flip = None
    for i in range(n if closed else n - 1):
        a, b = V[i], V[(i + 1) % n]
        for k in range(m if ring else m - 1):
            k2 = (k + 1) % m
            f = bm.faces.new([a[k], a[k2], b[k2], b[k]])
            if flip is None and k == (m - 1) // 2:
                f.normal_update()
                flip = f.normal.dot(G[i][k][1]) < 0
    if ring and not closed:
        bm.faces.new(V[0]); bm.faces.new(list(reversed(V[-1])))
    if flip:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o


# Querschnitt einer Stoffbinde: sichtbare Stärke, weich gerundete Ränder, die Ränder liegen auf der Lage darunter
PROF_CLOTH = [(-1.0, 0.0), (-0.9, 0.72), (-0.72, 1.0), (0.72, 1.0), (0.9, 0.72), (1.0, 0.0)]
PROF_WRAP = [(-1.0, 0.0), (-0.8, 0.9), (0.8, 0.9), (1.0, 0.0)]          # Binde an Armen und Beinen (sparsam)
PROF_TORSO = [(-1.0, 0.0), (-0.75, 0.9), (0.0, 1.0), (0.75, 0.9), (1.0, 0.0)]   # Rumpf: folgt der Taille enger
# Stufe des Rocks: innen fein unterteilt, damit sie oben eng am Körper anliegt und nur unten über die Stufe darunter fällt
PROF_TIER = [(-1.0, 0.0), (-0.85, 0.8), (-0.45, 1.0), (0.0, 1.0), (0.45, 1.0), (0.85, 0.8), (1.0, 0.0)]


def band_grid(S, thetas, center, hw, prof, closed=False, taper=0.15, curl=None):
    """Gitter für drape() aus einem Abtaster S(th, t) -> (Punkt, Richtung): Mitte center(th), halbe Breite hw(th);
    offene Binden laufen an den Enden schmal und flach aus; curl(th, s) hebt Ränder ab (Meter)"""
    n = len(thetas)
    G = []
    for i, th in enumerate(thetas):
        e = 1.0
        if not closed and taper > 0:
            e = smooth01(min(i, n - 1 - i) / max((n - 1) * taper, 1e-6))
        c = center(th) if callable(center) else center
        w = hw(th) if callable(hw) else hw
        row = []
        for s, h in prof:
            P, N = S(th, c + s * w * (0.55 + 0.45 * e))
            row.append((P, N, h * (0.3 + 0.7 * e), curl(th, s) if curl else 0.0))
        G.append(row)
    return G


def wave(a, f, ph):
    """sanfte Schwankung entlang einer Binde (periodisch für geschlossene Binden: f ganzzahlig)"""
    return lambda th: a * math.sin(RAD(f * th + ph))


def bump(th, at, width):
    """1 bei Winkel at, nach width Grad weich auf 0 (über 360° gefaltet)"""
    d = ((th - at + 180) % 360) - 180
    return math.exp(-(d / width) ** 2)


def sweep_path(name, pts, widths, depths, up_hint, closed=False, round_=0.6, segs=8, cap=True):
    """flacher Strang entlang einer Linie (Bandenenden, Fassungsrahmen): Querschnitt flaches Rund (Breite quer zur
    Fläche, Tiefe entlang up_hint); up_hint(i) oder Vektor gibt die Richtung der flachen Seite"""
    P = [Vector(p) for p in pts]
    n = len(P)
    frames = []
    for i in range(n):
        if closed:
            t = (P[(i + 1) % n] - P[(i - 1) % n]).normalized()
        else:
            t = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        f = Vector(up_hint(i) if callable(up_hint) else up_hint)
        w = t.cross(f).normalized(); f = w.cross(t).normalized()
        fr = []
        for k in range(segs):
            a = 2 * math.pi * (k + 0.5) / segs
            ca, sa = math.cos(a), math.sin(a)
            fr.append(P[i] + w * widths[i] * math.copysign(abs(ca) ** round_, ca) + f * depths[i] * math.copysign(abs(sa) ** round_, sa))
        frames.append(fr)
    o = sweep(name, frames, closed=closed, caps=cap, bevel=0.0)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


# ---------------------------------------------------------------- Kopf

def head_parts(M, bvh, stack):
    """wenige breite, weiche Stoffbinden, locker übereinander gelegt (Kommentar 10.12.: „nicht so straff“, „die eine
    Leine liegt über der anderen“): jede Binde liegt über allen früheren (drape), mit sichtbarer Stärke und runden
    Rändern; Breite und Lage schwanken leicht, an drei Stellen hebt sich ein Rand ab. Oben bleiben zwei, drei dunkle
    Spalten. Reihenfolge von unten nach oben: Nacken, hinten, Mund, zwei Scheitelbinden, schräge Oberbinde, Stirnband,
    darauf der Goldreif. Alles starr am Kopf."""
    parts, plain = [], []
    T = 0.012                                                          # sichtbare Stärke einer Kopfbinde

    def tilted(bx, gy):
        """Band um eine geneigte Achse: bx > 0 vorn höher als hinten, gy > 0 links (+x) höher als rechts"""
        n = Matrix.Rotation(RAD(-gy), 3, 'Y') @ Matrix.Rotation(RAD(-bx), 3, 'X') @ Vector((0, 0, 1))
        return head_S(n, (0, -1, 0))

    def meridian(az):
        n = Matrix.Rotation(RAD(az), 3, 'Z') @ Vector((1, 0, 0))
        return head_S(n, (0, 0, 1))

    def lay(nm, S, ths, c, hw, tn, closed=True, curl=None, taper=0.15):
        G = band_grid(S, ths, c, hw, PROF_CLOTH, closed=closed, taper=taper, curl=curl)
        o = give(drape(nm, G, stack, T, gap=0.003, reach=0.16, closed=closed), M[tn])
        stack.add(o); parts.append(o)
        return o
    full = ring_degs(15)
    up = lambda th, s, at, w, a: a * bump(th, at, w) * smooth01((s - 0.3) / 0.7)       # oberer Rand hebt sich
    dn = lambda th, s, at, w, a: a * bump(th, at, w) * smooth01((-s - 0.3) / 0.7)      # unterer Rand hebt sich
    # Nacken (verschwindet vorn unter dem Mund, hinten unter dem Schal)
    lay("Nackenband", head_S((0, 0, 1), (0, -1, 0)), full, lambda th: -41 + 2.0 * math.sin(RAD(2 * th + 40)),
        lambda th: 12.0 + 1.2 * math.sin(RAD(3 * th)), "bandage_lo")
    # unter den Augen: vorn tief, hinten höher, hängt vorn etwas durch
    lay("Mundband", tilted(-12, -4), full, lambda th: -25 + wave(2.0, 2, 20)(th) - 2.5 * bump(th, 0, 40),
        lambda th: 11.5 + 1.0 * math.sin(RAD(2 * th + 70)), "bandage_hi", curl=lambda th, s: dn(th, s, 130, 24, 0.016))
    # breit um die Kopfmitte (hinten bleibt darunter eine dunkle Fuge, Rückansicht der Vorlage)
    lay("Mittelband", head_S((0, 0, 1), (0, -1, 0)), full, lambda th: 22 + wave(3.0, 2, 60)(th),
        lambda th: 15.0 + 1.5 * math.sin(RAD(3 * th + 30)), "bandage", curl=lambda th, s: up(th, s, 200, 26, 0.014))
    # schräg um den oberen Kopf (die Scheitelbinden laufen darüber)
    lay("Oberband", tilted(10, -10), full, lambda th: 46 + wave(2.5, 2, 0)(th), lambda th: 14.0 + 1.2 * math.sin(RAD(2 * th + 10)),
        "bandage_hi", curl=lambda th, s: dn(th, s, 62, 22, 0.016))
    # zwei breite Scheitelbinden fast nebeneinander über den Scheitel (dazwischen eine schmale dunkle Spalte)
    lay("Scheitelband1", meridian(28), degs(-80, 80, 10), lambda th: -15 + 2.0 * math.sin(RAD(2 * th)),
        lambda th: 17.0 + 1.2 * math.sin(RAD(3 * th)), "bandage_lo", closed=False, taper=0.12)
    lay("Scheitelband2", meridian(12), degs(-80, 80, 10), lambda th: 14 - 2.0 * math.sin(RAD(2 * th + 30)),
        lambda th: 17.0 + 1.2 * math.sin(RAD(3 * th + 50)), "bandage", closed=False, taper=0.12)
    # breites Stirnband (oberste Lage vorn), darauf der Goldreif
    lay("Stirnband", tilted(-2, 2), full, lambda th: 15 + 1.5 * math.sin(RAD(2 * th + 90)) * (1 - bump(th, 0, 50)),
        lambda th: 13.5 + 1.0 * math.sin(RAD(3 * th + 20)), "bandage_hi")
    # Goldreif: starr, gleichmäßiger Querschnitt, glatt; liegt mit festem Abstand über dem Stirnband
    gold_S = tilted(-2, 2)
    ths = degs(-92, 92, 7.08)
    req = [max(stack.top(*gold_S(th, 19.5 + dphi), 0.16) for dphi in (-5.0, -2.5, 0.0, 2.5, 5.0)) for th in ths]
    n = len(ths)
    req = [max(req[max(0, j - 2):j + 3]) for j in range(n)]                   # glatt geführt, nie tiefer als nötig
    req = [max(req[j], sum(req[max(0, j - 1):j + 2]) / len(req[max(0, j - 1):j + 2])) for j in range(n)]
    wg, dg_ = 0.036, 0.011                                             # halbe Breite, halbe Stärke
    pts, ups = [], []
    for th, h in zip(ths, req):
        P, N = gold_S(th, 19.5)
        pts.append(P + N * (h + 0.003 + dg_)); ups.append(N)
    need = req[n // 2]
    n = len(pts)
    ends = [min(1.0, 0.55 + 0.45 * min(j, n - 1 - j)) for j in range(n)]   # Enden leicht abgerundet
    reif = sweep_path("Stirnreif", pts, [wg * (0.85 + 0.15 * e) for e in ends], [dg_ * (0.7 + 0.3 * e) for e in ends],
                      lambda i: ups[i], round_=0.45, segs=8)
    parts.append(give(reif, M["gold_matt"])); stack.add(reif)
    P, N = gold_S(0, 19.5)
    parts += setting("Stirn", P + N * (need + 0.003 + 2 * dg_ + 0.004), N, Vector((0, 0, 1)), 0.14, 0.18, 0.09, 0.11, M, depth=0.016)
    plain += eye_parts(bvh)
    parts += head_tails(M, stack)
    return parts, plain


def eye_parts(bvh):
    """zwei große, runde Mandelaugen in der Mulde (außen hoch, innen tief, oben flacher, unten rund), leicht vertieft,
    leuchtend gelb mit orangem Rand"""
    eye_m = look("Mumie_Augen", (1.0, 0.88, 0.25), rough=0.4, emit=(1.0, 0.82, 0.16), strength=2.4)
    rim_m = look("Mumie_Augenrand", (1.0, 0.48, 0.08), rough=0.5, emit=(1.0, 0.4, 0.04), strength=1.2)
    out = []
    for s in (1, -1):
        cx, cz = 0.165 * s, 1.6

        def pt(a, top, g):
            e = (1 - a * a)
            line = 0.04 * a                                            # Ecken: innen tief, außen hoch
            z = line + 0.022 * e ** 0.8 + g if top else line - 0.088 * e ** 0.62 - g
            return cx + s * a * (0.112 + g * 0.8), cz + z

        for nm, g, off, mat in (("Augenrand", 0.011, 0.005, rim_m), ("Auge", 0.0, 0.010, eye_m)):
            n = 10
            ring = [pt(-1 + 2 * k / n, True, g) for k in range(n + 1)] + [pt(1 - 2 * k / n, False, g) for k in range(1, n)]
            vs = []
            for x, z in ring + [(cx + s * 0.01, cz - 0.015)]:
                hit = bvh.ray_cast(Vector((x, HEAD_C.y - 1.0, z)), Vector((0, 1, 0)), 2.0)
                vs.append((hit[0] if hit[0] is not None else Vector((x, -0.4, z))) - Vector((0, off, 0)))
            bm = bmesh.new()
            bv = [bm.verts.new(v) for v in vs]
            c = bv[-1]; bv = bv[:-1]
            for k in range(len(bv)):
                bm.faces.new([c, bv[k], bv[(k + 1) % len(bv)]])
            _outward(bm, (0, -1, 0))
            out.append(give(finish("%s%d" % (nm, s), bm, smooth=True), mat))
    return out


def setting(name, P, N, up, hw, hh, gw, gh, M, depth=0.05):
    """Rautenfassung (dicker Goldrahmen, Rückplatte) mit geschliffenem blauem Stein: P Mitte vorn auf der Unterlage,
    N nach außen, up nach oben; hw/hh halbe Breite/Höhe der Raute, gw/gh des Steins"""
    N = N.normalized(); r = up.cross(N).normalized(); u = N.cross(r).normalized()
    Q = lambda x, z, y=0.0: P + r * x + u * z + N * y
    rim = []
    for k in range(4):                                                 # Raute mit gerundeten Ecken
        a = k * math.pi / 2
        corner = Vector((math.cos(a) * hw * 0.82, math.sin(a) * hh * 0.82))
        nxt = Vector((math.cos(a + math.pi / 2) * hw * 0.82, math.sin(a + math.pi / 2) * hh * 0.82))
        for t in (0.0, 0.18, 0.5, 0.82):
            q = corner.lerp(nxt, t)
            rim.append(q)
    pts = [Q(q.x, q.y, 0.028) for q in rim]
    frame = sweep_path(name + "_Rahmen", pts, [0.042] * len(pts), [0.032] * len(pts), lambda i: N, closed=True, round_=0.5, segs=6)
    plate = hull(name + "_Platte", [Q(x, z, y) for x, z in ((hw * 0.84, 0), (0, hh * 0.84), (-hw * 0.84, 0), (0, -hh * 0.84)) for y in (-depth, 0.012)], bevel=0.0)
    outline = [Q(gw, 0, 0.012), Q(0, gh, 0.012), Q(-gw, 0, 0.012), Q(0, -gh, 0.012)]
    mid = [Q(gw * 0.5, gh * 0.5, 0.042), Q(-gw * 0.5, gh * 0.5, 0.042), Q(-gw * 0.5, -gh * 0.5, 0.042), Q(gw * 0.5, -gh * 0.5, 0.042)]
    gem = hull(name + "_Stein", outline + mid + [Q(0, 0, 0.056)], bevel=0.0)
    for p in gem.data.polygons:
        p.use_smooth = False
    return [give(frame, M["gold"]), give(plate, M["gold"]), give(gem, M["stein"])]


def head_tails(M, stack):
    """zwei breite, flache Bandenenden (so breit wie die Kopfbänder) links hinten aus dem Kopf: erst nach außen und
    oben, am Ende abgeknickt nach unten (Vorlage vorn: obere Lasche bis x −0,72 / z 2,04, dann herab bis z 1,92;
    untere bis x −0,95 / z 1,7, herab bis 1,55). Der Knoten liegt auf den Kopfbinden, die Enden stecken im Knoten."""
    S = head_S((0, 0, 1), (0, -1, 0))
    K, KN = S(-118, 24)                                                # Knoten hinten an der rechten Seite
    need = max(stack.top(*S(-118 + da, 24 + db), 0.16) for da in (-12, -6, 0, 6, 12) for db in (-11, -5, 0, 5, 11))
    kn = sphere("Bandenknoten", (0, 0, 0), 1.0, (0.09, 0.09, 0.065), segs=(10, 6))
    q = Vector((0, 0, 1)).rotation_difference(KN)
    for v in kn.data.vertices:
        v.co = K + KN * (need + 0.004 + 0.065) + q @ v.co
    out = [give(kn, M["bandage_lo"])]
    Kc = K + KN * (need + 0.004 + 0.065)
    paths = [[Kc + Vector((0, 0, 0.05)), Vector((-0.53, 0.19, 2.0)), Vector((-0.64, 0.23, 2.06)), Vector((-0.74, 0.25, 2.06)), Vector((-0.8, 0.26, 2.0)),
              Vector((-0.81, 0.26, 1.9))],
             [Kc - Vector((0, 0, 0.05)), Vector((-0.6, 0.25, 1.83)), Vector((-0.71, 0.27, 1.79)), Vector((-0.86, 0.3, 1.75)), Vector((-0.95, 0.31, 1.66)),
              Vector((-0.97, 0.31, 1.55))]]
    for i, pth in enumerate(paths):
        pts = catmull(pth, 2)
        n = len(pts)
        w = [0.085 * (0.45 + 0.55 * min(1.0, j / 3)) for j in range(n)]
        d = [0.03] * n
        o = sweep_path("Bandenende%d" % i, pts, w, d, (0.1, 1, 0.25), round_=0.3, segs=8)
        out.append(give(o, M["bandage_hi" if i == 0 else "bandage"]))
    return out


# ---------------------------------------------------------------- Bandagen auf Rumpf, Armen und Beinen

def wraps(prefix, S, t0, t1, n, part, tones, steps, M, stack, tilt=0.025, overlap=1.08, T=0.011, phase=0.0, seed=0, reach=0.07,
          prof=None, open_top=None):
    """Wicklung entlang eines Glieds: n breite Binden von t0 bis t1, leicht schräg (abwechselnd) und leicht wellig,
    wie Dachziegel übereinander: die Binde am Ende t1 liegt zuunterst, jede weitere liegt über der vorigen (drape).
    Wo die Schräge zwei Binden auseinanderführt, bleibt eine schmale dunkle Fuge. open_top = (a, b): die Binden laufen
    nicht ganz herum, zwischen den Winkeln a und b (zum Rumpf hin, Achsel) bleiben sie offen."""
    out = []
    step = (t1 - t0) / n
    for i in reversed(range(n)):
        c = t0 + step * (i + 0.5); sl = tilt if i % 2 == 0 else -tilt
        ph = 70.0 * (i + seed)
        op = open_top is not None
        ths = degs(open_top[1], open_top[0] + 360, 20) if op else steps
        G = band_grid(S, ths, lambda th, c=c, sl=sl, ph=ph: c + sl * math.sin(RAD(th + phase)) + 0.006 * math.sin(RAD(2 * th + ph)),
                      lambda th, ph=ph: step * overlap / 2 * (1 + 0.07 * math.sin(RAD(3 * th + ph))), prof or PROF_WRAP, closed=not op,
                      taper=0.12)
        o = give(drape("%s%d" % (prefix, i), G, stack, T, gap=0.0045, reach=reach, closed=not op), M[tones[i % len(tones)]])
        stack.add(o)
        out.append((o, part))
    return out


# ---------------------------------------------------------------- Schindel-Wickel (Runde 5b)

class Spine:
    """Mittellinie eines Glieds oder des Rumpfs: dicht abgetastete Polylinie mit mitgeführtem Rahmen (der Rahmen wird
    von Punkt zu Punkt nur so weit gedreht wie die Tangente, er verdreht sich nicht). s = Bogenlänge ab dem ersten
    Punkt; vor dem Anfang und hinter dem Ende geht es gerade weiter. Winkel th: 0 = U, 90 = V."""
    def __init__(self, pts, up, mirror=1.0):
        self.P = [Vector(p) for p in pts]
        self.S = [0.0]
        for a, b in zip(self.P, self.P[1:]):
            self.S.append(self.S[-1] + (b - a).length)
        n = len(self.P)
        self.T = [(self.P[min(i + 1, n - 1)] - self.P[max(i - 1, 0)]).normalized() for i in range(n)]
        u = Vector(up) - self.T[0] * Vector(up).dot(self.T[0])
        self.U = [u.normalized()]
        for i in range(1, n):
            u = self.T[i - 1].rotation_difference(self.T[i]) @ self.U[-1]
            self.U.append((u - self.T[i] * u.dot(self.T[i])).normalized())
        self.V = [mirror * t.cross(u) for t, u in zip(self.T, self.U)]
        self.L = self.S[-1]

    def frame(self, s):
        if s <= 0.0:
            return self.P[0] + self.T[0] * s, self.T[0], self.U[0], self.V[0]
        if s >= self.L:
            return self.P[-1] + self.T[-1] * (s - self.L), self.T[-1], self.U[-1], self.V[-1]
        k = max(0, min(bisect.bisect_right(self.S, s) - 1, len(self.S) - 2))
        f = (s - self.S[k]) / max(self.S[k + 1] - self.S[k], 1e-9)
        T = self.T[k].lerp(self.T[k + 1], f).normalized()
        U = self.U[k].lerp(self.U[k + 1], f); U = (U - T * U.dot(T)).normalized()
        V = self.V[k].lerp(self.V[k + 1], f); V = (V - T * V.dot(T) - U * V.dot(U)).normalized()
        return self.P[k].lerp(self.P[k + 1], f), T, U, V

    def pt(self, s, th, r):
        P, T, U, V = self.frame(s)
        return P + r * (math.cos(RAD(th)) * U + math.sin(RAD(th)) * V)

    def project(self, co):
        """Bogenlänge des nächsten Punkts der Mittellinie"""
        co = Vector(co)
        best, bs = 1e9, 0.0
        for k in range(len(self.P) - 1):
            a, b = self.P[k], self.P[k + 1]
            ab = b - a
            f = min(max((co - a).dot(ab) / max(ab.length_squared, 1e-12), 0.0), 1.0)
            d = (a + ab * f - co).length
            if d < best:
                best, bs = d, self.S[k] + f * (self.S[k + 1] - self.S[k])
        return bs


def shingle(name, sp, ths, top, bot, R, flare, step, rows=2, bevel=0.005, tuck=0.0, dome=None, under=None, closed=True,
            end_tuck=0.012, under_gap=0.003, lift=None, seat=False):
    """eine dicke Binde als Schindel um die Mittellinie sp: von der Oberkante top(th) bis zur Unterkante bot(th)
    (Bogenlänge, top < bot). Außen leicht konisch: Radius R(s, th) + flare·u (u = 0 oben, 1 unten), unten eine
    sichtbare Stufe mit gefaster Kante, die bis R + flare − step nach innen geht. Die Oberkante liegt unter der
    vorigen Binde: under = {th: (Unterkante, Innenradius)} der vorigen, dort bleibt diese Binde um under_gap darunter.
    tuck: Oberkante so weit nach innen gezogen. dome = Höhe einer runden Kappe über der Oberkante (Schulter).
    lift: Stapel, über den sich die Binde legt, wo er höher liegt (bis 5 cm, z. B. die Rumpfwickel an der Schulter).
    seat: eine Reihe mehr gleich unter der Kante der vorigen Binde (bei stark schräger Kante).
    closed=False: offen zwischen dem letzten und ersten Winkel, die Enden tauchen um end_tuck ein.
    Gibt (Objekt, {th: (Unterkante, Innenradius)}) zurück."""
    bm = bmesh.new()
    cols, info = [], {}
    n = len(ths)

    def lifted(s, th, r):
        if lift is None:
            return r
        P, T, U, V = sp.frame(s)
        d = math.cos(RAD(th)) * U + math.sin(RAD(th)) * V
        t = lift.top(P, d, 0.35)
        return t + 0.008 if r - 0.008 < t < r + 0.05 else r
    for j, th in enumerate(ths):
        a, b = top(th), bot(th)
        endk = 0.0 if closed else (1.0 if j in (0, n - 1) else 0.0)
        col = []
        if dome:
            for phi in (25.0, 55.0, 75.0):
                r0 = R(a, th) - (tuck(th) if callable(tuck) else tuck)
                sd = a - dome * math.cos(RAD(phi))
                col.append(sp.pt(sd, th, lifted(sd, th, max(r0 * math.sin(RAD(phi)) - endk * end_tuck, 0.01))))
        sr = []
        for i in range(rows):
            u = i / (rows - 1)
            s = a + (b - a) * u
            tk = tuck(th) if callable(tuck) else tuck
            sr.append([s, R(s, th) + flare * u - (tk * (1 - u) if i == 0 and not dome else 0.0)])
        if seat:                                                       # in jeder Spalte gleich viele Reihen
            pb = under[th][0] if under is not None and th in under else a + ARM_UEBER
            s = min(max(pb + 0.004, a + 0.002), b - 0.01)
            sr.insert(1, [s, R(s, th) + flare * (s - a) / (b - a)])
        if under is not None and th in under:                          # unter der vorigen Binde bleiben, auch zwischen
            pb, lim = under[th][0], under[th][1] - under_gap             # den Reihen (gerade Verbindung bis zur nächsten)
            for i in range(len(sr) - 1):
                (s0, r0), (s1, r1) = sr[i], sr[i + 1]
                if s0 <= pb + 0.002:
                    sr[i][1] = min(r0, lim)
                    if s1 > pb:
                        f = (pb + 0.002 - s0) / (s1 - s0)
                        sr[i][1] = min(sr[i][1], (lim - r1 * f) / max(1.0 - f, 0.05))
        for i in range(len(sr)):
            sr[i][1] = lifted(sr[i][0], th, sr[i][1])
        for i, (s, r) in enumerate(sr):
            if i == len(sr) - 1:
                s -= bevel
            col.append(sp.pt(s, th, r - endk * end_tuck))
        ro = max(R(b, th) + flare, sr[-1][1]) - endk * end_tuck
        col.append(sp.pt(b, th, ro - bevel))
        col.append(sp.pt(b, th, ro - step))
        info[th] = (b, ro - step)
        cols.append([bm.verts.new(p) for p in col])
    m = len(cols[0])
    for j in range(n if closed else n - 1):
        c0, c1 = cols[j], cols[(j + 1) % n]
        for i in range(m - 1):
            bm.faces.new([c0[i], c1[i], c1[i + 1], c0[i + 1]])
    if dome:
        pole = bm.verts.new(sp.pt(top(ths[0]) - dome, 0.0, 0.0))
        for j in range(n if closed else n - 1):
            bm.faces.new([pole, cols[(j + 1) % n][0], cols[j][0]])
    bm.normal_update()
    # außen = vom Mittelpunkt weg
    tot = 0.0
    for f in bm.faces:
        c = f.calc_center_median()
        P, T, U, V = sp.frame(sp.project(c))
        tot += f.normal.dot((c - P) - T * (c - P).dot(T))
    if tot < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    return o, info


def settle(o, prev, sp, step=0.003, tries=8):
    """wo die neue Binde o eine schon liegende (prev) doch noch schneidet (zwischen den Stützstellen), die betroffenen
    Punkte ein paar Millimeter zur Mittelachse ziehen, bis nichts mehr schneidet"""
    if not prev:
        return 0
    vs, fs = [], []
    for q in prev:
        b = len(vs); vs += [v.co.copy() for v in q.data.vertices]; fs += [[b + i for i in p.vertices] for p in q.data.polygons]
    tp = BVHTree.FromPolygons(vs, fs)
    moved = 0
    for _ in range(tries):
        to = BVHTree.FromPolygons([v.co for v in o.data.vertices], [list(p.vertices) for p in o.data.polygons])
        hit = {i for fa, fb in to.overlap(tp) for i in o.data.polygons[fa].vertices}
        if not hit:
            break
        for i in hit:
            co = o.data.vertices[i].co
            P, T, U, V = sp.frame(sp.project(co))
            d = (co - P) - T * (co - P).dot(T)
            o.data.vertices[i].co = co - d.normalized() * step
        moved += len(hit)
    o.data.update()
    return moved


def table_f(tab):
    """weiche Funktion aus [(x, y), ...] (x aufsteigend), außerhalb konstant"""
    def f(x):
        if x <= tab[0][0]:
            return tab[0][1]
        for (x0, y0), (x1, y1) in zip(tab, tab[1:]):
            if x <= x1:
                return y0 + (y1 - y0) * smooth01((x - x0) / max(x1 - x0, 1e-9))
        return tab[-1][1]
    return f


ARM_SEITEN = [30.0 * k for k in range(12)]      # 12 Seiten je Armbinde
ARM_FLARE, ARM_STUFE, ARM_UEBER = 0.017, 0.011, 0.013   # Kegel (außen unten weiter), sichtbare Stufe, Überlappung


def arm_spine(arm, side):
    """Mittellinie des Arms: Schulter – Ellenbogen (weich gerundet) – Handgelenk; an der Schulter etwas tiefer als der
    Knochen (die Kappe sitzt auf der Schulter, nicht darüber). Liefert (Spine, Bogenlänge am Ellenbogen)."""
    s_ = 1.0 if side == "Left" else -1.0
    sh, el, wr = BP(arm, side + "Arm"), BP(arm, side + "ForeArm"), BP(arm, side + "Hand")
    d1 = (el - sh).normalized(); d2 = (wr - el).normalized()
    A = el - d1 * 0.09; B = el + d2 * 0.09
    pts = []
    n1 = max(int((A - sh).length / 0.01), 2)
    pts += [sh.lerp(A, i / n1) for i in range(n1)]
    pts += [(1 - t) ** 2 * A + 2 * (1 - t) * t * el + t * t * B for t in (i / 16 for i in range(16))]
    n2 = max(int((wr - B).length / 0.01), 2)
    pts += [B.lerp(wr, i / n2) for i in range(n2 + 1)]
    up = Vector((0, 0, 1)); uw = (up - d1 * up.dot(d1)).normalized()
    acc, out = 0.0, []
    for i, p in enumerate(pts):
        if i:
            acc += (pts[i] - pts[i - 1]).length
        out.append(p - uw * 0.05 * (1.0 - smooth01(acc / 0.22)))
    sp = Spine(out, up, mirror=s_)
    return sp, sp.project(el)


def arm_shingles(M, arm, side, torso_stack):
    """Arm aus sieben dicken Wickeln von der Schulter bis unter den Armreif, wie Dachschindeln: jede Binde ist ein
    kurzer, leicht konischer Ring, ihr unterer Rand greift über die nächste (sichtbare Stufe gut 1 cm), abwechselnd
    schräg (gut 5 bis 10 Grad). Die oberste ist eine runde Kappe über der Schulter. Zur Achsel hin bleiben die zwei
    obersten offen (dort ist der Rumpf). Liefert ([(Objekt, Spine, s_Ellenbogen)], Spine)."""
    sp, s_el = arm_spine(arm, side)
    L = sp.L
    Rs = table_f([(0.0, 0.112), (0.07, 0.128), (0.2, 0.124), (s_el, 0.127), (s_el + 0.13, 0.134), (L - 0.07, 0.12), (L, 0.112)])
    Rf = lambda s, th: Rs(s)
    c = [0.115 + (L - 0.205) * k / 5.0 for k in range(6)] + [L + 0.013]  # Unterkanten; die letzte schaut knapp aus dem Armreif
    c[5] -= 0.01                                                     # die vorletzte endet vor dem Reif (er liegt ganz auf der letzten)
    amp = [0.008, 0.02, 0.016, 0.02, 0.017, 0.013, 0.003]
    phi = [0.0, 70.0, 215.0, 340.0, 120.0, 260.0, 0.0]
    tones = ("bandage_hi", "bandage", "bandage_lo", "bandage_hi", "bandage", "bandage_hi", "bandage_lo")
    out, under = [], None
    for k in range(7):
        bot = lambda th, k=k: c[k] + amp[k] * math.cos(RAD(th - phi[k]))
        if k == 0:
            top = lambda th: 0.03
        else:
            top = lambda th, k=k: c[k - 1] + amp[k - 1] * math.cos(RAD(th - phi[k - 1])) - ARM_UEBER
        elbow = abs((c[k] + (c[k - 1] if k else 0.0)) / 2 - s_el) < 0.09
        rows = 4 if elbow else (3 if k <= 1 else 2)
        if k <= 1:                                                     # zur Achsel offen (Winkel 180 = unten innen)
            op = 60.0 if k == 0 else 30.0
            ths = [th for th in ARM_SEITEN if not 180.0 - op < th < 180.0 + op]
            ths = sorted(ths, key=lambda t: (t - 180.0 - op) % 360.0)
            closed = False
        else:
            ths, closed = ARM_SEITEN, True
        und = None if under is None else {th: v for th, v in under.items()}
        if und is not None and not closed:
            und = {th: und[th] for th in ths if th in und}
        nm = ("Schulterkappe%s" % side) if k == 0 else ("Armbinde%s%d" % (side, k))
        last = k == 6                                                  # unter dem Reif: flach, eng am Handgelenk
        lift = Stack([o for o in torso_stack.objs if o.name.startswith(("Rumpf", "Brustkreuz"))]) if k <= 1 else None
        o, info = shingle(nm, sp, ths, top, bot, Rf, 0.006 if last else ARM_FLARE, 0.004 if last else ARM_STUFE, rows=rows, lift=lift, dome=0.07 if k == 0 else None,
                          under=und, closed=closed, under_gap=0.006 if elbow else (0.008 if k == 1 else (0.005 if k == 2 else 0.003)))
        settle(o, out[-1:], sp)                                       # Reste zwischen den Stützstellen
        if not closed:                                                 # offene Stelle: wie die Nachbarn (die nächste
            for th in ARM_SEITEN:                                        # Binde bleibt auch dort darunter)
                if th not in info:
                    nb = [info[t] for t in ARM_SEITEN if t in info and min(abs(t - th), 360 - abs(t - th)) <= 60]
                    info[th] = (bot(th), min(v[1] for v in nb))
        under = info
        give(o, M[tones[k]])
        out.append(o)
    return out, sp, s_el


def arm_w(sp, s_el, side):
    """Gewichte der Armwickel nur nach der Lage entlang des Arms (alle Lagen an derselben Stelle gehen gleich mit,
    so bleibt jede Binde über der nächsten): oben an der Schulter mit dem Brustkorb wie Schal und Tuch, dann starr am
    Oberarm, am Ellenbogen weich zum Unterarm, unten starr am Unterarm."""
    def f(co):
        s = sp.project(co)
        a = smooth01((s - 0.02) / 0.2)
        e = smooth01((s - (s_el - 0.06)) / 0.12)
        return blend_w([("Spine2", 0.8 * (1 - a)), (side + "Shoulder", 0.2 * (1 - a)), (side + "Arm", a * (1 - e)),
                        (side + "ForeArm", a * e)])
    return f


TORSO_SEITEN = [18.0 * k for k in range(20)]


def torso_shingles(M, body):
    """Rumpf von unter dem Gürtel bis unter Schal und Kragen in fünf breiten Wickeln, gleiche Schindel-Logik wie an
    den Armen (jede Bahn greift über die nächste darunter), leicht schräg. Der Querschnitt folgt dem Körper (Strahlen
    von der Mittelachse, je Höhe und Winkel), an den Seiten unter den Schultern bleibt er im Rumpf."""
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    z_hi, z_lo = 1.22, 0.70
    sp = Spine([(0.0, 0.03, z_hi - 0.01 * i) for i in range(int(round((z_hi - z_lo) / 0.01)) + 1)], (0, -1, 0), mirror=-1.0)
    zs = [z_lo + 0.01 * i for i in range(int(round((z_hi - z_lo) / 0.01)) + 1)]
    raw = {}
    for th in TORSO_SEITEN:
        for z in zs:
            P, T, U, V = sp.frame(z_hi - z)
            d = math.cos(RAD(th)) * U + math.sin(RAD(th)) * V
            hit = bvh.ray_cast(P, d, 0.6)
            lim = 1.0 / math.sqrt((math.cos(RAD(th)) / 0.27) ** 2 + (math.sin(RAD(th)) / 0.36) ** 2)
            raw[(th, z)] = min(hit[3] if hit[0] is not None else 0.25, lim)
    R = {}
    for j, th in enumerate(TORSO_SEITEN):
        for i, z in enumerate(zs):
            m = max(raw[(th, zz)] for zz in zs[max(0, i - 3):i + 4])
            R[(th, z)] = m
    Rs = {}
    for j, th in enumerate(TORSO_SEITEN):
        for z in zs:
            Rs[(th, z)] = max(R[(th, z)], 0.5 * R[(th, z)] + 0.25 * (R[(TORSO_SEITEN[j - 1], z)] + R[(TORSO_SEITEN[(j + 1) % 20], z)]))

    def Rf(s, th):
        z = min(max(z_hi - s, z_lo), z_hi)
        i = min(int((z - z_lo) / 0.01), len(zs) - 2)
        f = (z - zs[i]) / 0.01
        return Rs[(th, zs[i])] * (1 - f) + Rs[(th, zs[i + 1])] * f + 0.008
    zc = [1.07, 1.0, 0.93, 0.86, 0.79]
    amp = [0.016, 0.008, 0.014, 0.018, 0.006]
    ph = [20.0, 200.0, 40.0, 210.0, 0.0]
    tones = ("bandage", "bandage_hi", "bandage_lo", "bandage_hi", "bandage")
    out, under = [], None
    front = [th for th in TORSO_SEITEN if th <= 72.0 or th >= 288.0]
    front = sorted(front, key=lambda t: (t - 288.0) % 360.0)
    back = [th for th in TORSO_SEITEN if 108.0 <= th <= 252.0]
    for k in range(5):
        bot = lambda th, k=k: z_hi - (zc[k] + amp[k] * math.sin(RAD(th + ph[k])))
        if k == 0:                                                     # oben nur vorn und hinten (seitlich die Schulter)
            top = lambda th: z_hi - 1.165
            info = {}
            for part, ths in (("", front), ("b", back)):
                o, inf = shingle("Rumpf0" + part, sp, ths, top, bot, Rf, 0.016, 0.011, rows=3, tuck=0.02, closed=False,
                                 end_tuck=0.008)
                info.update(inf); give(o, M[tones[0]]); out.append(o)
            under = info
            continue
        top = lambda th, k=k: z_hi - (zc[k - 1] + amp[k - 1] * math.sin(RAD(th + ph[k - 1]))) - ARM_UEBER
        if k == 1:                                                     # seitlich unter der Schulter tiefer, eingesteckt
            top = lambda th, u=under, t0=top: t0(th) if th in u else z_hi - 1.065
        tk = (lambda th, u=under: 0.0 if th in u else 0.015) if k == 1 else 0.0
        o, under = shingle("Rumpf%d" % k, sp, TORSO_SEITEN, top, bot, Rf, 0.016, 0.011, rows=3, tuck=tk, under=under,
                           under_gap=0.008 if k == 1 else 0.005)
        settle(o, out[-2:] if k == 1 else out[-1:], sp)
        give(o, M[tones[k]])
        out.append(o)
    return out


def shin_band(M, sn_, side, body, an):
    """breite Binde ums Schienbein vom Knie bis auf die Fersenkugel (Runde 6b): oben wie bisher leicht schräg, unter
    dem Fußreif ein gerades, glattes Stück (der Reif liegt rundum gleich eng darauf), der untere Rand endet knapp
    unter dem Reif und liegt auf der Kugel des Fußes (FUSS_KUGEL um das Gelenk): dreht sich der Fuß, gleitet die
    Kugel unter dem Rand, es entsteht weder Spalt noch Schnitt."""
    ball = sphere("Fusskugel", tuple(an), FUSS_KUGEL, (1, 1, 1), segs=(40, 20))
    st = Stack([body, ball])
    t0 = -0.01
    step = sn_.L - 0.115 - t0

    def at_z(th, z):                                                   # Punkt der Unterlage in Richtung th auf Höhe z
        t = (sn_.a.z - z) / -sn_.ax.z
        for _ in range(4):
            t += (sn_(th, t)[0].z - z) / -sn_.ax.z
        return sn_(th, t)
    G = []
    for th in ring_degs(20):
        top = t0 + step / 2 + 0.012 * math.sin(RAD(th + 60)) + 0.006 * math.sin(RAD(2 * th + 70)) \
            - step / 2 * (1 + 0.07 * math.sin(RAD(3 * th + 70)))
        row = [sn_(th, top) + (0.0, 0.0), sn_(th, top + 0.014) + (0.9, 0.0)]
        for z, h in ((FUSSREIF_Z + FUSSREIF_H + 0.008, 1.0), (FUSSREIF_Z - FUSSREIF_H - 0.0035, 1.0), (FUSSREIF_Z - FUSSREIF_H - 0.0115, 0.0)):
            row.append(at_z(th, z) + (h, 0.0))
        G.append(row)
    o = give(drape("Schienbein%s0" % side, G, st, 0.011, gap=0.0045, reach=0.1, closed=True), M["bandage_hi"])
    # unter dem Reif: je Richtung die engste Gerade, die noch über Körper und Kugel liegt (statt beide Enden gleich
    # weit abzuheben): die Binde liegt so eng an wie möglich, der Reif darauf wird nicht weiter als nötig
    kn = sn_.a
    cx = lambda z: kn.lerp(an, (kn.z - z) / (kn.z - an.z))             # Mitte je Höhe: auf der Beinachse (der Reif ist waagrecht,
    z_hi, z_lo = FUSSREIF_Z + FUSSREIF_H + 0.008, FUSSREIF_Z - FUSSREIF_H - 0.0035   # seine Wand folgt der Neigung des Beins)
    dirs, r_lo, r_hi = [], [], []
    for i in range(len(G)):
        v3 = o.data.vertices[i * 5 + 3]
        e = Vector((v3.co.x - cx(z_lo).x, v3.co.y - cx(z_lo).y, 0.0)).normalized()
        pts = [(z, st.top(cx(z), e, 0.3) + 0.0045 + 0.011) for z in (z_lo + (z_hi - z_lo) * j / 12 for j in range(13))]
        best = (2 * max(r for z, r in pts), max(r for z, r in pts), z_lo, 0.0)
        for a in range(13):
            for b in range(a + 1, 13):
                (za, ra), (zb, rb_) = pts[a], pts[b]
                m_ = (rb_ - ra) / (zb - za)
                if all(ra + m_ * (z - za) >= r - 1e-6 for z, r in pts):
                    val = 2 * ra + m_ * (z_lo + z_hi - 2 * za)
                    if val < best[0]:
                        best = (val, ra, za, m_)
        dirs.append(e); r_lo.append(best[1] + best[3] * (z_lo - best[2])); r_hi.append(best[1] + best[3] * (z_hi - best[2]))
    kk = sorted(h_ / l_ for h_, l_ in zip(r_hi, r_lo))[len(r_lo) // 2]      # echter Kegel (oben überall im selben Verhältnis
    r_lo = [max(l_, h_ / kk) for h_, l_ in zip(r_hi, r_lo)]               # weiter): ebene Flächen, der Reif liegt gleichmäßig auf
    r_lo = ring_smooth(r_lo, passes=3)                                    # rundum weich (nie enger)
    for i in range(len(G)):
        for k_, z, r in ((2, z_hi, kk * r_lo[i]), (3, z_lo, r_lo[i])):
            o.data.vertices[i * 5 + k_].co = cx(z) + dirs[i] * r
    print("BINDE %-16s unter dem Reif: Radius unten %.3f .. %.3f, oben das %.3f-fache" % (o.name, min(r_lo), max(r_lo), kk))
    bpy.data.objects.remove(ball, do_unlink=True)
    for i in range(len(G)):                                            # Rand: rundum knapp auf der Kugel (auch wo der
        v = o.data.vertices[i * 5 + 4]                                 # Grundkörper dicker ist; er wird später eingezogen)
        h = v.co.z - an.z
        e = Vector((v.co.x - an.x, v.co.y - an.y, 0.0)).normalized()
        v.co = an + Vector((0.0, 0.0, h)) + e * math.sqrt((FUSS_KUGEL + 0.0055) ** 2 - h * h)
    return o


def body_bands(M, body, arm, stack):
    """Binden auf dem Grundkörper: Rumpf in fünf Schindel-Wickeln, darüber zwei über der Brust gekreuzte Binden, Arme
    in je sieben Schindel-Wickeln, Beine 2 + 2; jede liegt über den früheren. Liefert (Teil, Körperseite bzw. Angaben
    für die Armgewichte) für die Gewichte."""
    bvh = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())
    out = []
    tor = ell_S(0.13, 0.08)
    for o in torso_shingles(M, body):                                  # Rumpf: fünf dicke Wickel
        stack.add(o); out.append((o, "torso"))
    # zwei breite Binden über der Brust gekreuzt, die zweite liegt über der ersten
    for k, sl in ((2, 1), (3, -1)):
        G = band_grid(tor, degs(-60, 60, 10), lambda th, sl=sl: 1.005 + sl * 0.1 * RAD(th) + 0.008 * math.sin(RAD(3 * th)),
                      lambda th: 0.074 * (1 + 0.06 * math.sin(RAD(2 * th + 40 * k))), PROF_CLOTH, taper=0.12)
        o = give(drape("Brustkreuz%d" % k, G, stack, 0.015, gap=0.003 if k == 2 else 0.007, reach=0.3), M["bandage_hi" if sl > 0 else "bandage"])
        stack.add(o); out.append((o, "torso"))
    for side, s in (("Left", 1), ("Right", -1)):
        objs, sp, s_el = arm_shingles(M, arm, side, stack)               # Arme: sieben Schindel-Wickel je Seite
        for o in objs:
            stack.add(o); out.append((o, ("armw", sp, s_el, side)))
        hp, kn, an = BP(arm, side + "UpLeg"), BP(arm, side + "Leg"), BP(arm, side + "Foot")
        top = Vector((hp.x + 0.01 * s, 0.03, 0.72))
        th_ = Axis(bvh, top, kn, ref=(0, -1, 0), mirror=s < 0, maxr=0.2, fallback=0.15)
        sn_ = Axis(bvh, kn, an, ref=(0, -1, 0), mirror=s < 0, maxr=0.22, fallback=0.13)
        rl = ring_degs(20)
        o = shin_band(M, sn_, side, body, an)                           # eine breite Binde bis auf die Fersenkugel
        stack.add(o); out.append((o, "leg" + side))
        out += wraps("Schenkel" + side, th_, 0.21, th_.L - 0.04, 2, "leg" + side, ("bandage", "bandage_hi"), rl, M, stack, seed=3,
                     reach=0.1)
    return out, bvh


RING_PROF = [(0.97, 0.84), (0.68, 0.985), (-0.68, 0.985), (-0.97, 0.84), (-0.985, 0.1), (-0.8, 0.0), (0.8, 0.0), (0.985, 0.1)]


def fit_ring(name, c, ax, hh, thick, band, angs, u, v, gap=0.0025, reach=0.3, lean=None):
    """starrer Goldreif um die Achse ax durch c, eng auf der Binde darunter (Kommentar 12.12.: „Die Goldringe sollen
    ordentlich am Arm und Bein sitzen“): breite Manschette (halbe Höhe hh) mit weich gerundeten Kanten, Wand thick
    stark. Der Querschnitt der Binde (Stapel band) wird je Richtung angs (Grad, um ax ab u nach v) an beiden Enden
    der Innenfläche gemessen; die Innenfläche liegt dort um gap darüber und läuft dazwischen gerade, folgt der Binde
    also rundum und der Länge nach. Zwischen den Richtungen und Höhen wird nachgemessen und nur dort angehoben, wo
    der Abstand sonst kleiner als gap − 1 mm würde. Die Richtungen sind die Ecken der Binde darunter (gleiche
    Teilung): so bleibt der Spalt auch zwischen den Ecken gleich. lean = waagrechte Drift der Mitte je Höhe (der
    Fußreif liegt waagrecht, seine Wand folgt dem geneigten Bein)."""
    ax = Vector(ax).normalized(); c = Vector(c)
    n = len(angs)
    ctr = lambda t: c + (ax + (lean if lean is not None else Vector())) * (t * hh)   # lean: die Mitte wandert mit der Höhe
    dr = lambda a: math.cos(RAD(a)) * u + math.sin(RAD(a)) * v

    def rb(a, t):                                                      # Außenradius der Binde in Richtung a auf Höhe t
        for tt in (t, 0.9 * t, 0.8 * t, 0.6 * t, 0.3 * t, 0.0):        # über das Ende der Binde hinaus: wie davor
            r = band.top(ctr(tt), dr(a), reach)
            if r > 0.01:
                return r
        return 0.0
    lo = [rb(a, -0.8) + gap for a in angs]; hi = [rb(a, 0.8) + gap for a in angs]
    line = lambda i, t: lo[i] + (hi[i] - lo[i]) * (t + 0.8) / 1.6
    TT = (-0.985, -0.8, -0.4, 0.0, 0.4, 0.8, 0.985)
    gaps = []
    for it in range(8):
        worst = 0.0; gaps = []; where = []
        for i in range(n):
            j = (i + 1) % n
            a0 = angs[i]; a1 = angs[j] if j else angs[j] + 360.0
            for f in (0.0, 1 / 6, 2 / 6, 3 / 6, 4 / 6, 5 / 6):
                a = a0 + (a1 - a0) * f
                e = (math.cos(RAD(a)), math.sin(RAD(a)))
                for t in TT:
                    A = (line(i, t) * math.cos(RAD(a0)), line(i, t) * math.sin(RAD(a0)))
                    B = (line(j, t) * math.cos(RAD(a1)), line(j, t) * math.sin(RAD(a1)))
                    den = (B[0] - A[0]) * e[1] - (B[1] - A[1]) * e[0]
                    s_ = -(A[0] * e[1] - A[1] * e[0]) / den if abs(den) > 1e-9 else 0.0
                    r = (A[0] + s_ * (B[0] - A[0])) * e[0] + (A[1] + s_ * (B[1] - A[1])) * e[1]
                    g = r - rb(a, t)
                    gaps.append(g); where.append((g, a, t))
                    lack = gap - 0.001 - g
                    if lack > 0:
                        worst = max(worst, lack)
                        for k in (i, j):
                            lo[k] += lack * 1.05; hi[k] += lack * 1.05
        if worst <= 0:
            break
    outer = [max(lo[i], hi[i]) + thick for i in range(n)]
    bm = bmesh.new()
    rows = []
    for i, a in enumerate(angs):
        d = dr(a)
        rows.append([bm.verts.new(ctr(t) + d * (line(i, t) + (outer[i] - line(i, t)) * f)) for t, f in RING_PROF])
    m = len(RING_PROF)
    for i in range(n):
        r0, r1 = rows[i], rows[(i + 1) % n]
        for j in range(m):
            bm.faces.new([r0[j], r0[(j + 1) % m], r1[(j + 1) % m], r1[j]])
    bm.normal_update()
    if sum(f.normal.dot(f.calc_center_median() - c - ax * ax.dot(f.calc_center_median() - c)) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = link(bpy.data.objects.new(name, me))
    for p in o.data.polygons:
        p.use_smooth = True
    wide = sorted(where)[-1]
    print("REIF %-14s innen %.3f .. %.3f, außen %.3f .. %.3f, Höhe %.3f, Abstand zur Binde %.1f .. %.1f mm (Mittel %.1f, %d Messpunkte, "
          "%d über 3,5 mm; größter bei %.0f Grad, Höhe %+.2f)" %
          (name, min(lo + hi), max(lo + hi), min(outer), max(outer), 2 * hh, 1000 * min(gaps), 1000 * max(gaps),
           1000 * sum(gaps) / len(gaps), len(gaps), sum(1 for g in gaps if g > 0.0035), wide[1], wide[2]))
    o["aussen"] = max(outer)
    return o


def limb_rings(M, stack, arm):
    """Goldreifen an den Handgelenken (auf dem untersten Armwickel) und über den Knöcheln (auf der Schienbeinbinde),
    je eng auf der Binde darunter (fit_ring). Liefert (Reif, Binden darunter, Mitte, Achse, halbe Höhe, Richtung des
    freien Endes) für die gemeinsamen Gewichte."""
    out = []
    for side, s in (("Left", 1), ("Right", -1)):
        sp, s_el = arm_spine(arm, side)
        P, T, U, V = sp.frame(sp.L - 0.038)
        own = [o for o in stack.objs if o.name.startswith("Armbinde" + side)]
        o = fit_ring("Armreif" + side, P, T, 0.048, 0.036, Stack(own), [15.0 * k for k in range(24)], U, V)
        give(o, M["gold"])
        stack.add(o); out.append((o, own, P, T, 0.048, 1.0))
        kn, an = BP(arm, side + "Leg"), BP(arm, side + "Foot")
        c = kn.lerp(an, (kn.z - FUSSREIF_Z) / (kn.z - an.z))            # tief, knapp über dem Fuß, waagrecht
        ax = Vector((0.0, 0.0, 1.0)); u = Vector((0.0, -1.0, 0.0))
        own = [o for o in stack.objs if o.name.startswith("Schienbein" + side)]
        v = ax.cross(u)                                                # Richtungen = Ecken der Binde unter dem Reif
        lean = (kn - an) / (kn.z - an.z) - ax                          # die Mitte folgt der Beinachse
        n_ = len(own[0].data.vertices) // 5
        q3 = [own[0].data.vertices[i * 5 + 3].co for i in range(n_)]
        angs = sorted(math.degrees(math.atan2((q - c - lean * (q.z - c.z)).dot(v), (q - c - lean * (q.z - c.z)).dot(u))) for q in q3)
        o = fit_ring("Fussreif" + side, c, ax, FUSSREIF_H, 0.036, Stack(own), angs, u, v, lean=lean)
        give(o, M["gold"])
        stack.add(o); out.append((o, own, c, ax, FUSSREIF_H, -1.0))
    return out


def vertex_w(o):
    """Gewichte je Punkt als {Knochen: w}"""
    names = {g.index: g.name for g in o.vertex_groups}
    return [{names[g.group]: g.weight for g in v.groups if g.weight > 1e-5} for v in o.data.vertices]


def share_weights(ring, bands, c, ax, hh):
    """Reif und Binde darunter gehen gleich mit (Kommentar 12.12.: beim Laufen darf kein Spalt aufgehen): der Reif
    bekommt die gemittelten Gewichte der Bindenpunkte unter ihm (bis 2 cm über seine Ränder hinaus)."""
    acc, cnt = {}, 0
    W = {b.name: vertex_w(b) for b in bands}
    for b in bands:
        for v, w in zip(b.data.vertices, W[b.name]):
            if abs((v.co - c).dot(ax)) <= hh + 0.02 and w:
                s_ = sum(w.values()); cnt += 1
                for k, x in w.items():
                    acc[k] = acc.get(k, 0.0) + x / s_
    tot = sum(acc.values()) or 1.0
    mean = {k: x / tot for k, x in acc.items() if x / tot > 0.005}
    tot = sum(mean.values()); mean = {k: x / tot for k, x in mean.items()}
    tag(ring, lambda co: mean)
    print("GEWICHTE %-14s wie die Binde darunter (%d Punkte): %s" %
          (ring.name, cnt, ", ".join("%s %.2f" % (k[len("mixamorig:"):], x) for k, x in sorted(mean.items()))))


# ---------------------------------------------------------------- Hände und Füße

def chamfer_ring(c, e1, e2, h1, h2, ch, asp=1.0):
    """Achteck: Rechteck um c (halbe Maße h1 entlang e1, h2 entlang e2) mit gefasten Ecken. ch: Breite der Fase je Ecke
    in der Reihenfolge (+,+), (−,+), (−,−), (+,−); asp: die Fase greift entlang e1 um diesen Faktor weiter (flache
    Schulter). Die Kanten 0, 2, 4, 6 sind die Fasen, 1, 3, 5, 7 die Seiten."""
    pts = []
    for q, (s1, s2) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
        k = min(ch[q], 0.8 * min(h1, h2))
        a = c + e1 * (s1 * h1) + e2 * (s2 * (h2 - k))
        b = c + e1 * (s1 * (h1 - min(k * asp, 0.8 * h1))) + e2 * (s2 * h2)
        pts += [a, b] if s1 * s2 > 0 else [b, a]
    return pts


def stone_block(name, rings, cap_start=False, soft=()):
    """Steinblock aus Achteck-Ringen (chamfer_ring): die Seitenflächen sind eben schattiert (wie behauen), die Fasen
    weich; das Ende ist eine ebene Kappe, der Anfang bleibt offen (steckt im Nachbarteil) oder bekommt auch eine.
    soft: Ringabschnitte (Nummer des unteren Rings), deren Flächen alle weich bleiben (Fase zur Kappe)."""
    bm = bmesh.new()
    V = [[bm.verts.new(p) for p in r] for r in rings]
    flat = []
    for j, (a, b) in enumerate(zip(V, V[1:])):
        for k in range(8):
            f = bm.faces.new([a[k], a[(k + 1) % 8], b[(k + 1) % 8], b[k]])
            if k % 2 == 1 and j not in soft:
                flat.append(f)
    flat.append(bm.faces.new(list(reversed(V[-1]))))
    if cap_start:
        flat.append(bm.faces.new(V[0]))
    mid = sum((p for r in rings for p in r), Vector()) / (8 * len(rings))
    bm.normal_update()
    if sum(f.normal.dot(f.calc_center_median() - mid) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = True
    for f in flat:
        f.smooth = False
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    return link(bpy.data.objects.new(name, me))


def stone_finger(name, base, d0, n, length, hw, ht, kink=24.0, at=0.5, sink=0.045, seed=0, joint=0.1, jw=0.009):
    """Finger wie aus Stein gehauen (Kommentar 11.12.: „Die Finger müssen etwas steiniger wirken“): kurzer, dicker
    Block mit abgeflachten Seiten und gefasten Kanten (Achteck, hw halbe Breite, ht halbe Dicke), ein harter Knick am
    Knöchel statt weicher Krümmung (kink Grad zur Handfläche n), am Knöchel etwas dicker, stumpfe ebene Kuppe mit
    Fase. Je Finger leicht verschieden (seed): Fasen ungleich breit, die Kuppe steht etwas schief, eine Ecke der
    Kuppe ist abgeschlagen (Bruchkante). Am Knick sitzt eine Fuge (Kerbe rundum, joint tief, 2 × jw breit): der
    Finger wirkt wie aus zwei Steinblöcken gesetzt. Der Anfang steckt sink tief in der Handfläche und bleibt offen."""
    rnd = random.Random(seed)
    d0 = d0.normalized()
    e1 = (n - d0 * n.dot(d0)).normalized(); e2 = d0.cross(e1)
    c0 = 0.3 * min(hw, ht)
    ch = [c0 * rnd.uniform(0.75, 1.3) for _ in range(4)]
    d1 = (d0 * math.cos(RAD(kink)) + e1 * math.sin(RAD(kink))).normalized()
    f1 = (e1 * math.cos(RAD(kink)) - d0 * math.sin(RAD(kink))).normalized()
    fm = (e1 + f1).normalized(); km = 1.0 / max(fm.dot(e1), 0.5)            # Gehrung am Knick: Dicke bleibt
    pk = Vector(base) + d0 * (sink + at * length)
    ct = 0.34 * min(hw, ht)                                              # Fase an der Kuppe
    pt = pk + d1 * ((1 - at) * length - ct)
    tp = 0.9                                                             # zur Kuppe etwas schmaler
    chip = rnd.randrange(4)
    cht = [c * tp * (2.3 if q == chip else 1.0) for q, c in enumerate(ch)]
    tx, ty = rnd.uniform(-1, 1) * 0.1, rnd.uniform(-1, 1) * 0.08         # Kuppe steht leicht schief
    skew = lambda r, c: [p + d1 * (tx * (p - c).dot(e2) + ty * (p - c).dot(f1)) for p in r]
    rings = [chamfer_ring(Vector(base), e1, e2, ht * 0.96, hw * 0.96, ch)]
    if joint > 0:                                                        # Fuge: Block, Kerbe im Knick, Block
        rings += [chamfer_ring(pk - d0 * jw, e1, e2, ht * 1.05, hw * 1.04, ch),
                  chamfer_ring(pk, fm, e2, ht * (1 - joint) * km, hw * (1 - joint), [c * (1 - joint) for c in ch]),
                  chamfer_ring(pk + d1 * jw, f1, e2, ht * 1.04, hw * 1.03, ch)]
    else:
        rings += [chamfer_ring(pk, fm, e2, ht * 1.07 * km, hw * 1.05, [c * 1.05 for c in ch])]
    rings += [skew(chamfer_ring(pt, f1, e2, ht * tp, hw * tp, cht), pt),
             skew(chamfer_ring(pt + d1 * ct, f1, e2, ht * tp - ct, hw * tp - ct, [max(c - 0.4 * ct, 0.002) for c in cht]), pt)]
    return stone_block(name, rings, soft=(len(rings) - 2,))


HAND_REIF = 0.162        # Maß für die Hand (Außenradius des Armreifs im Stand 6; die Hand bleibt, wie sie freigegeben ist)
HAND_KUGEL = 0.1065      # Handgelenk im Reif: Kugelzone um das Gelenk, kleiner als die engste Stelle des untersten Armwickels
                         # (Seitenmitte seines Rands, 0,1087): bei jeder Drehung der Hand bleibt sie frei


def hand_parts(M, arm, side, ring_r):
    """Pranke wie in der Vorlage (kleiner_boss_details.png, Feld „Hand“), aber wie aus Stein gehauen (Kommentar 11.12.:
    „Die Hände sehen etwas sehr menschlich aus“): breite, klobige Handfläche als dunkelbrauner Block mit gefasten
    Kanten (knapp 1,4 × der Armreif breit, gut ein Drittel so dick, zur Handwurzel schmaler, die Schultern zu den
    Seiten flach abgeschrägt), am vorderen Rand wie im Feld „Hand“ drei kurze, dicke, kantige Finger und seitlich der
    Daumen (stone_finger), gespreizt, je mit einem harten Knick zur Handfläche. Ein beiges Band kommt aus dem Reif und läuft schräg über die Handwurzel (auf dem Handrücken weiter
    hinauf). Die Handfläche zeigt nach vorn, der Daumen nach oben."""
    w = BP(arm, side + "Hand"); t = BP(arm, side + "Hand", 1.0)
    a = (t - w).normalized()
    fwd = Vector((0, -1, 0))
    n = (fwd - a * fwd.dot(a)).normalized()                            # Handfläche zeigt nach vorn
    l = a.cross(n)
    if l.z < 0:
        l = -l                                                         # zur Daumenseite (oben)
    W = 2.75 * ring_r; Tk = 0.42 * W; Lp = 0.72 * W
    pc = w + a * (0.04 + Lp / 2)
    # Handfläche: Block aus Achteck-Ringen entlang der Hand (u von −1 an der Handwurzel bis 1 an den Fingern)
    US = [(-1.0, 0.4, 0.5), (-0.8, 0.64, 0.8), (-0.2, 0.92, 1.0), (0.45, 1.0, 1.0), (0.86, 0.95, 0.94), (1.0, 0.8, 0.76)]

    def palm_k(u):                                                     # Anteil von Breite und Dicke bei u (Stücke gerade)
        for (u0, l0, n0), (u1, l1, n1) in zip(US, US[1:]):
            if u <= u1:
                f = min(max((u - u0) / (u1 - u0), 0.0), 1.0)
                return l0 + (l1 - l0) * f, n0 + (n1 - n0) * f
        return US[-1][1], US[-1][2]
    cp = 0.58 * Tk / 2
    rnd = random.Random(7 if side == "Left" else 8)
    chp = [cp * rnd.uniform(0.8, 1.25) for _ in range(4)]
    rings = [chamfer_ring(pc + a * (u * Lp / 2), l, n, W / 2 * kl, Tk / 2 * kn, [c * min(kl, kn) for c in chp], asp=1.6) for u, kl, kn in US]
    palm = stone_block("Hand" + side, rings, cap_start=True, soft=(0, len(US) - 2))
    give(palm, M["hand"])
    parts = [palm]
    hw = 0.143 * W; ht = 0.125 * W; sink = 0.045
    for i, (o_, sg, Lf) in enumerate(((-0.31, -28.0, 0.33), (0.0, -2.0, 0.38), (0.31, 25.0, 0.35))):
        base = pc + a * (Lp / 2 - sink - (0.03 * W if i != 1 else 0.0)) + l * (o_ * W) + n * 0.006   # äußere etwas zurück
        d0 = (a * math.cos(RAD(sg)) + l * math.sin(RAD(sg))).normalized()
        d0 = (d0 * math.cos(RAD(6.0)) + n * math.sin(RAD(6.0))).normalized()   # schon das Grundglied neigt sich etwas
        parts.append(give(stone_finger("Finger%d%s" % (i, side), base, d0, n, Lf * W, hw, ht, sink=sink,
                                       seed=11 * i + (3 if side == "Left" else 5)), M["finger"]))
    base = pc + a * (-0.2 * Lp) + l * (W / 2 - 0.05)
    d0 = (l * math.cos(RAD(40)) + a * math.sin(RAD(40))).normalized()
    parts.append(give(stone_finger("Daumen%s" % side, base, d0, n, 0.3 * W, hw, ht, kink=20.0, at=0.48, sink=0.05,
                                   seed=41 if side == "Left" else 43), M["finger"]))
    # Binde um das Handgelenk (Runde 6b): eine Kugelzone um das Gelenk, die den Reif und das Ende des untersten
    # Armwickels von innen ausfüllt und über die Handwurzel reicht (ihr Ende steckt in der Handfläche). Weil sie um
    # das Gelenk rund ist, bleibt sie bei jeder Drehung der Hand unter dem Rand des Armwickels, ohne Spalt und Schnitt.
    fa = (w - BP(arm, side + "ForeArm")).normalized()
    nf = (n - fa * n.dot(fa)).normalized(); lf = fa.cross(nf)
    if lf.dot(l) < 0:
        lf = -lf
    sides = 12
    Pw, Tw, Uw, Vw = arm_spine(arm, side)[0].frame(arm_spine(arm, side)[0].L)
    bm = bmesh.new()
    cols = []
    for k in range(sides):
        ph = 2 * math.pi * k / sides
        c_, s_ = math.cos(ph), math.sin(ph)
        col = []
        d_ = c_ * lf + s_ * nf                                         # im Reif: Kugelzone um das Handgelenk, Ecken in den
        ang = round(math.degrees(math.atan2(d_.dot(Vw), d_.dot(Uw))) / 30.0) * 30.0   # Richtungen des Armwickels
        dk = math.cos(RAD(ang)) * Uw + math.sin(RAD(ang)) * Vw
        for x in (-0.03, 0.0, 0.03, 0.06, 0.082 + 0.01 * max(0.0, -s_)):   # auf dem Handrücken etwas weiter hinauf
            col.append(w + Tw * x + dk * math.sqrt(HAND_KUGEL ** 2 - x * x))
        cols.append([bm.verts.new(p_) for p_ in col])
    for k in range(sides):
        c0, c1 = cols[k], cols[(k + 1) % sides]
        for j in range(4):
            bm.faces.new([c0[j], c1[j], c1[j + 1], c0[j + 1]])
    bm.normal_update()
    if sum(f.normal.dot(f.calc_center_median() - (w + a * a.dot(f.calc_center_median() - w))) for f in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Handgelenk" + side); bm.to_mesh(me); bm.free()
    band = link(bpy.data.objects.new("Handgelenk" + side, me))
    for pl in band.data.polygons:
        pl.use_smooth = True
    parts.append(give(band, M["bandage"]))
    return parts


FUSS_KUGEL = 0.19                                 # Radius der Fersenkugel um das Fußgelenk (füllt das Ende der Beinbinde)
FUSS_SCHRAEG = 0.27                               # die Wickel am Fuß laufen schräg: oben weiter vorn (Tangens)
FUSS_NAEHTE = (-0.125, -0.035, 0.06, 0.16)        # Kanten der Wickel (q = y + FUSS_SCHRAEG · z), von vorn nach hinten
FUSS_STUFE = 0.009                                # sichtbare Stufe an jeder Kante
FUSS_FREI = 0.016                                 # so hoch über dem Gelenk ist der Fuß nur noch Kugel (Platz für den Bindenrand)
FUSSREIF_Z, FUSSREIF_H = 0.298, 0.048             # Fußreif: Höhe der Mitte, halbe Höhe (waagrecht wie in der Vorlage; so hoch wie der Armreif)


def _smin(a, b, k):
    """weiche Vereinigung zweier Abstandsfelder (Übergang k breit)"""
    h = max(k - abs(a - b), 0.0) / k
    return min(a, b) - h * h * k * 0.25


def _smax(a, b, k):
    return -_smin(-a, -b, k)


def _sd_box(p, c, h, r):
    """Abstand zu einem Quader (Mitte c, halbe Maße h) mit Kantenradius r"""
    q = [abs(p[i] - c[i]) - (h[i] - r) for i in range(3)]
    return math.sqrt(sum(max(x, 0.0) ** 2 for x in q)) + min(max(q), 0.0) - r


def foot_field(an, s):
    """Form des gewickelten Fußes als Abstandsfeld (innen negativ): Fersenkugel um das Fußgelenk an (FUSS_KUGEL;
    sie steckt im Ende der Beinbinde, deren Rand bei jeder Drehung des Fußes auf ihr gleitet), darunter ein gerader
    Fersenblock bis zur Sohle, davor der breite Block über Spann und Zehenansatz mit schräg nach vorn geneigter
    Stirnfläche (der Rand um die Zehenkappe), ebene Sohle. Darauf die Wickel als Relief: schräge Bahnen, jede greift
    mit einer Stufe (FUSS_STUFE) über die nächste dahinter, die vorderste bildet den Rand um die Zehen; das Relief
    geht nur nach innen, nie über die Kugel hinaus."""
    k = FUSS_SCHRAEG; nk = math.sqrt(1.0 + k * k)
    qf = -0.205; qr = 0.047; qc = 0.5 * (qf - 0.06 + qr)

    def relief(q):
        e = (qf,) + FUSS_NAEHTE + (an.y + k * an.z + FUSS_KUGEL * nk + 0.01,)
        for j in range(1, len(e) - 1):
            if e[j] <= q:
                a, b = e[j], e[j + 1]
                if q < b:
                    return FUSS_STUFE * smooth01((q - a) / 0.005) * (1.0 - (q - a) / (b - a))
        return 0.0

    def f(p):
        X = s * (p[0] - an.x); y = p[1]; z = p[2]
        q = y + k * z
        ball = math.sqrt(X * X + (y - an.y) ** 2 + (z - an.z) ** 2) - FUSS_KUGEL
        cyl = max(math.hypot(X, y - an.y) - (FUSS_KUGEL - 0.01), z - (an.z - 0.066))
        heel = _smin(ball, cyl, 0.012)
        w = z - 0.05 * (q - qc)
        box = _sd_box((X, q, w), (0.045, qc, 0.061), (0.235, 0.5 * (qr - qf + 0.06), 0.111), 0.08)   # Kanten weit gerundet: der Rand wölbt sich als Bogen über die Zehenkappe
        box = _smax(box, (qf - q) / nk, 0.03)
        d = _smin(heel, box, 0.02)
        d = _smax(d, _smin(ball, z - an.z - FUSS_FREI, 0.01), 0.01) + relief(q)   # ab FUSS_FREI über dem Gelenk nur die Kugel
        return _smax(d, -z, 0.015)
    return f, qf


def foot_parts(M, arm, side, body):
    """Fuß (Runde 6b, Kommentar 12.12.: „Die Leinen an den Fußspitzen sitzt locker … straffer an den Fuß setzen“):
    kompakte Schuhform aus einem Stück, die Wickel sind Teil der Form (foot_field) und liegen damit ohne Abstand an;
    kein loses Band mehr. Netz: Ringe in den schrägen Ebenen der Wickel von der Zehenkappe bis zur Ferse, an jeder
    Wickelkante zwei Ringe (Stufe). Vorn steckt die dunkle Zehenkappe (ein Block mit drei Zehen) in der Stirnfläche,
    der Rand der vordersten Bahn liegt rundum auf ihr."""
    s = 1.0 if side == "Left" else -1.0
    an = BP(arm, side + "Foot")
    f, qf = foot_field(an, s)
    k = FUSS_SCHRAEG; nk = math.sqrt(1.0 + k * k)
    up = Vector((0.0, -k, 1.0)) / nk; ex = Vector((s, 0.0, 0.0))
    qb = an.y + k * an.z                                               # Ebene durch die Kugelmitte
    qs = [qf + 0.002, qf + 0.008, qf + 0.018, -0.165]                  # vorn drei Ringe: weich gerundeter Rand
    edges = FUSS_NAEHTE + (None,)
    mids = (-0.08, 0.012, 0.11)
    for j, e in enumerate(FUSS_NAEHTE):
        qs += [e, e + 0.005]
        if j < len(mids):
            qs.append(mids[j])
    q_end = qb + FUSS_KUGEL * nk
    n_fan = len(qs)                                                    # bis hier reichen die Ebenen bis zur Sohle
    qs += [0.215, 0.25, q_end - 0.006]                                 # dahinter: volle Kreise um die Kugel
    TH = (-112.0, -100.0, -85.0, -65.0, -42.0, -20.0, 0.0, 20.0, 42.0, 65.0, 85.0, 100.0, 112.0)

    def origin(q, fan=True):
        zo = 0.07 if fan else an.z + k * (q - qb) / (nk * nk)          # sonst: Kugelmitte, auf die Ebene gelotet
        return Vector((an.x + s * 0.045 * (1.0 - smooth01((q + 0.03) / 0.13)), q - k * zo, zo))

    def hit(O, d):
        t = 0.46
        while t > 0.0 and f(O + d * t) > 0.0:
            t -= 0.01
        a, b = max(t, 0.0), t + 0.01
        for _ in range(14):
            m_ = 0.5 * (a + b)
            if f(O + d * m_) > 0.0:
                b = m_
            else:
                a = m_
        return O + d * a
    bm = bmesh.new()
    rings = []
    for i, q in enumerate(qs):
        O = origin(q, i < n_fan)
        ths = list(TH) if i < n_fan else [-166.0 + 360.0 * j / len(TH) for j in range(len(TH))]
        ray = lambda th: hit(O, math.cos(RAD(th)) * up + math.sin(RAD(th)) * ex)
        if i < n_fan:                                                  # Kehle zwischen Kugel und Block: dort muss ein Punkt
            for sg in (1.0, -1.0):                                     # sitzen, sonst überbrückt eine Fläche die Kehle und
                fine = [ray(sg * a) for a in range(0, 113, 2)]         # steht beim Drehen des Fußes in den Bindenrand
                best, at = 0.004, None
                for n_ in range(4, len(fine) - 4):
                    a, b, p = fine[n_ - 4], fine[n_ + 4], fine[n_]
                    foot_ = a + (b - a) * ((p - a).dot(b - a) / max((b - a).length_squared, 1e-12))
                    dep = (foot_ - p).dot((p - O).normalized())
                    if dep > best:
                        best, at = dep, 2.0 * n_
                if at is not None:
                    j = min(range(1, 6), key=lambda j_: abs(TH[6 + j_] - at))
                    ths[6 + int(sg) * j] = sg * at
                    print("FUSS %s Ring q %.3f Kehle bei %+.0f Grad (Tiefe %.1f mm), Punkt %d" % (side, q, sg * at, best * 1000.0, 6 + int(sg) * j))
        rings.append([ray(th) for th in ths])
    O0 = origin(qs[0])                                                 # Stirnfläche: der Rand taucht in die Zehenkappe
    front = [p + (O0 - p).normalized() * 0.03 + Vector((0.0, 1.0, k)) * ((qf - 0.001 - (p.y + k * p.z)) / (nk * nk)) for p in rings[0]]
    rings.insert(0, front)
    V = [[bm.verts.new(p) for p in r] for r in rings]
    m = len(TH)

    def quad(a, b, c, d):
        """Viereck; steht eine seiner Diagonalen über der Form (Kehle zwischen Kugel und Block), wird es entlang der
        anderen geteilt, sonst stünde sie als Brücke über der Kehle und beim Drehen des Fußes im Bindenrand"""
        fa, fb = f(0.5 * (a.co + c.co)), f(0.5 * (b.co + d.co))
        if max(fa, fb) <= 0.002:
            bm.faces.new([a, b, c, d])
        elif fa <= fb:
            bm.faces.new([a, b, c]); bm.faces.new([a, c, d])
        else:
            bm.faces.new([a, b, d]); bm.faces.new([b, c, d])
        quad.n += max(fa, fb) > 0.002
    quad.n = 0
    for i in range(len(V) - 1):
        for j in range(m - 1):
            if i == 0:
                bm.faces.new([V[i][j], V[i][j + 1], V[i + 1][j + 1], V[i + 1][j]])   # Stirnfläche (taucht in die Zehenkappe)
            else:
                quad(V[i][j], V[i][j + 1], V[i + 1][j + 1], V[i + 1][j])
        bm.faces.new([V[i][m - 1], V[i][0], V[i + 1][0], V[i + 1][m - 1]])      # Sohle
    print("FUSS %s: %d Vierecke in der Kehle geteilt" % (side, quad.n))
    Cb = Vector((an.x, an.y, an.z)); nq = Vector((0.0, 1.0, k)) / nk
    pole = bm.verts.new(hit(Cb, nq))
    for j in range(m):
        bm.faces.new([V[-1][j], V[-1][(j + 1) % m], pole])
    bm.normal_update()
    mid = Vector((an.x + s * 0.03, -0.02, 0.09))
    if sum(fc.normal.dot(fc.calc_center_median() - mid) for fc in bm.faces) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new("Fuss" + side); bm.to_mesh(me); bm.free()
    foot = link(bpy.data.objects.new("Fuss" + side, me))
    for p in foot.data.polygons:
        p.use_smooth = True
    give(foot, M["bandage"])
    fx = an.x + 0.045 * s
    toes = [sphere("Block", (fx, -0.175, 0.045), 1.0, (0.226, 0.13, 0.109), segs=(14, 9))]     # tief sitzend: ebene Sohle,
    for i in range(3):                                                                         # steile Seiten (Block wie in der Vorlage)
        toes.append(sphere("Zehe%d" % i, (fx + (i - 1) * 0.112, -0.222, 0.045), 1.0, (0.086, 0.115, 0.105), segs=(10, 7)))
    cap = give(soft_union("Zehen" + side, toes, voxel=0.012, smooth=2, tris=260, floor=0.0), M["zehen"])
    return [foot, cap]


# ---------------------------------------------------------------- Schal, Umhang, Gürtel, Lendenschurz

def solid_sheet(o, thick):
    """Tuch mit Stärke nach außen (die drapierte Fläche bleibt die Unterseite, nichts sinkt in die Lagen darunter)"""
    md = o.modifiers.new("Stärke", 'SOLIDIFY'); md.thickness = thick; md.offset = 1.0; md.use_even_offset = False; apply_mod(o, md)
    for p in o.data.polygons:
        p.use_smooth = True
    return o


def smooth_grid(H, closed, passes=2, down=True):
    """Höhen eines Tuchs glätten, ohne irgendwo tiefer zu gehen (Tuch überbrückt Mulden statt hineinzusinken).
    H[i][k]: i quer, k von oben nach unten; down: eine Erhebung hebt nur das Tuch darunter an (es fällt von oben)."""
    n, m = len(H), len(H[0])
    dks = (-1, 0) if down else (-1, 0, 1)
    for _ in range(passes):
        D = [[max(H[(i + di) % n if closed else min(max(i + di, 0), n - 1)][min(max(k + dk, 0), m - 1)]
                  for di in (-1, 0, 1) for dk in dks) for k in range(m)] for i in range(n)]
        H = [[max(H[i][k], 0.5 * D[i][k] + 0.5 * H[i][k]) for k in range(m)] for i in range(n)]
    return H


def ring_smooth(x, up=True, passes=2):
    """Werte rund um einen Ring glätten, ohne die Grenze zu verletzen: up nie tiefer, sonst nie höher als vorher"""
    n = len(x)
    pick = max if up else min
    for _ in range(passes):
        x = [pick(x[i], 0.25 * x[i - 1] + 0.5 * x[i] + 0.25 * x[(i + 1) % n]) for i in range(n)]
    return x


def scarf(M, stack, head_stack):
    """Schal wie in der Vorlage, weich und angeschmiegt (Kommentar 11.12.: „noch etwas ruckelig an den Ecken, wo er
    weich liegen müsste … softer und an den Körper angeschmiegt“): 1) ein Tuch, das vorn als V auf der Brust und hinten
    als kurzer Rand auf dem Rücken liegt, mit einer weichen Falte quer und gerolltem Saum; 2) darauf der Kragen: zwei
    weiche Wülste übereinander rund um den Hals, oben eng unter dem Kopf, unten auf Tuch, Schultern und Nacken.
    Beide sind nur die sichtbare Oberseite (keine verdeckte Unterseite: spart Dreiecke für die feinere Teilung), alle
    Höhen laufen rundum weich (geglättete Hüllkurven statt Stufen je Abschnitt). Gesicht, Augenschlitz und Mundbinde
    bleiben frei; gebunden an Brustkorb und Hals."""
    out = []
    C = Vector((0, 0.03, 0))
    up = Vector((0, 0, 1))
    # 1) Tuch: oben unter dem Kragen (verdeckt), vorn als V herab, hinten ein kurzer Rand. Spalten dicht, wo man es
    #    sieht (vorn alle 8, hinten alle 12 Grad), an den Seiten liegt es ganz unter dem Kragen.
    ths = [-64.0 + 8.0 * k for k in range(17)] + [90.0] + [114.0 + 12.0 * k for k in range(12)] + [270.0]
    # Reihen von oben nach unten: (Lage v, Stärke über der Unterlage in m): flach, weiche Falte, flach, gerollter Saum,
    # der Rand liegt wieder auf der Unterlage auf
    ROWS = [(0.0, 0.012), (0.34, 0.012), (0.5, 0.018), (0.62, 0.046), (0.74, 0.022), (0.86, 0.016), (0.94, 0.03), (1.0, 0.02),
            (0.985, 0.0)]
    # Saum: kein Zackenmuster mehr, nur einzelne flache Kerben (ausgefranst wie in der Vorlage, aber weich)
    FRAY = [0.0, 0.8, 0.1, 0.0, 0.55, 0.0, 0.0, 1.0, 0.5, 0.3, 0.9, 0.0, 0.0, 0.6, 0.1, 0.0, 0.7]

    def nominal(th, v):
        a = RAD(th); sd = math.sin(a) ** 2; f = math.cos(a)
        r1 = 0.3 * sd + (0.25 if f > 0 else 0.28) * (1 - sd)             # seitlich bis an die Schulterbinden
        zf = 0.925 + 0.145 * abs(math.sin(a)) ** 1.3                     # vorn V: in der Mitte am tiefsten
        z1 = 1.15 * sd + (zf if f > 0 else 1.025) * (1 - sd)            # hinten ein kurzer, runder Rand unter dem Kragen
        k = (th + 64.0) / 8.0                                            # vorn: Kerben zwischen den Spalten weich verlaufend
        if f > 0 and 0.0 <= k <= 16.0:
            k0 = min(int(k), 15)
            z1 += 0.022 * (FRAY[k0] + (FRAY[k0 + 1] - FRAY[k0]) * (k - k0)) * (1 - sd)
        r = 0.2 + (r1 - 0.2) * v ** 0.75
        z = 1.16 + (z1 - 1.16) * v ** 1.3
        return Vector((r * math.sin(a), 0.03 - r * math.cos(a), z))
    G = []
    for th in ths:
        row = []
        fold = 0.35 + 0.65 * max(0.0, math.cos(RAD(th))) ** 0.5          # die Falte ist vorn am stärksten
        for v, h in ROWS:
            Q = nominal(th, v)
            t1 = nominal(th + 3, v) - nominal(th - 3, v)
            t2 = nominal(th, min(1, v + 0.05)) - nominal(th, max(0, v - 0.05))
            N = t2.cross(t1).normalized()
            if N.dot(Q - Vector((0, 0.03, 1.0))) < 0:
                N = -N
            hh = 0.012 + (h - 0.012) * fold if 0.45 < v < 0.8 else h
            row.append([Q - N * 0.15, N, hh, 0.0, 0.08 + 0.01 * v])    # darf bis 7 cm einsinken: liegt straff auf
        G.append(row)
    o = drape("Schultertuch", G, stack, 1.0, gap=0.005, reach=0.32, closed=True, soften=False, smooth=3)
    out.append((give(o, M["schal_tuch"]), "schal")); stack.add(o)

    # 2) Kragen: je Richtung th ein Querschnitt aus 9 Punkten von unten (liegt auf) über den unteren Wulst, die Falte
    #    und den oberen Wulst bis unter den Kopf. Boden (oberste Lage darunter) und Decke (Unterseite des Kopfes)
    #    werden einmal als Tabellen über Richtung und Abstand gemessen und rundum geglättet.
    n = 36
    TH = [360.0 * i / n for i in range(n)]
    RG = [0.2 + 0.01 * j for j in range(38)]
    dirs = lambda th: Vector((math.sin(RAD(th)), -math.cos(RAD(th)), 0.0))

    def floor_at(th, r):
        z = 0.3
        for dth in (-5.0, -2.5, 0.0, 2.5, 5.0):
            for dr in (-0.005, 0.005):
                z = max(z, 0.9 + stack.top(Vector((0, 0.03, 0.9)) + dirs(th + dth) * (r + dr), up, 0.6))
        return z

    def ceil_at(th, r):
        z = 3.0
        for dth in (-5.0, -2.5, 0.0, 2.5, 5.0):
            for dr in (-0.005, 0.005):
                t = head_stack.top(Vector((0, 0.03, 1.7)) + dirs(th + dth) * (r + dr), -up, 0.7)
                z = min(z, 1.7 - t if t > -0.7 else 3.0)
        return z
    F = [[floor_at(th, r) for r in RG] for th in TH]
    Cl = [[ceil_at(th, r) for r in RG] for th in TH]
    for j in range(len(RG)):                                           # rundum weich: Boden nie tiefer, Decke nie höher
        col = ring_smooth([F[i][j] for i in range(n)], True)
        cel = ring_smooth([Cl[i][j] for i in range(n)], False)
        for i in range(n):
            F[i][j] = col[i]; Cl[i][j] = cel[i]

    def tab(T, i, r):
        x = min(max((r - RG[0]) / 0.01, 0.0), len(RG) - 1.001); j = int(x); f = x - j
        return T[i][j] * (1 - f) + T[i][j + 1] * f
    S = [0.0, 0.07, 0.2, 0.36, 0.5, 0.64, 0.8, 0.93, 1.0]                # Lage der Punkte von unten nach oben
    GB = [0.0, 0.6, 0.92, 1.0, 0.6, 0.95, 0.85, 0.5, 0.0]                # Wölbung nach außen: zwei Wülste, dazwischen die Falte
    WD, A, ZB_MIN = 0.11, 0.06, 1.12
    gu = [0.006] * n; gh = [0.01] * n; rx = [0.0] * n; r0x = [0.0] * n

    def radii(i):
        th = TH[i]
        R = 0.4425 - 0.0475 * math.cos(RAD(2 * th)) + rx[i]              # außen: vorn und hinten 0,395, seitlich 0,49
        rt, rb = R - WD, R - 0.03
        sc = 0.5 + 0.07 * math.sin(RAD(2 * th + 30.0)) + 0.04 * math.sin(RAD(3 * th))    # die Falte wandert in Wellen
        s = [x + (sc - 0.5) * (1 - abs(2 * x - 1)) for x in S]
        a = A * (1 + 0.1 * math.sin(RAD(3 * th + 50.0)))
        return s, [rb + (rt - rb) * s[k] + a * GB[k] for k in range(9)], rb, rt

    def build():
        zb, zt, prof = [], [], []
        for i in range(n):
            s, rr, rb, rt = radii(i)
            t = tab(Cl, i, rt) - gh[i]
            for _ in range(2):
                b = max([(tab(F, i, rr[k]) + gu[i] - t * s[k]) / (1 - s[k]) for k in range(0, 4)] + [ZB_MIN])
                t = min([t] + [(tab(Cl, i, rr[k]) - gh[i] - b * (1 - s[k])) / s[k] for k in range(5, 8)])
            zb.append(b); zt.append(t); prof.append((s, rr, rb))
        zb = ring_smooth(zb, True, 3); zt = ring_smooth(zt, False, 3)
        # unterer Rand: liegt auf, wo der Boden nah ist; wo die Brust steil abfällt, läuft die Unterseite nach innen
        # bis an das Tuch (dort sieht man sie nur von unten)
        r0 = []
        for i in range(n):
            rb = prof[i][2]
            r = rb
            while r > RG[0] + 0.01 and tab(F, i, r) + gu[i] < zb[i] - 0.03:
                r -= 0.01
            r0.append(r)
        r0 = [0.25 * r0[i - 1] + 0.5 * r0[i] + 0.25 * r0[(i + 1) % n] for i in range(n)]
        for i in range(n):                                             # … aber nie in das Tuch hinein: so weit nach außen,
            s, rr, rb = prof[i]                                        # bis der Boden unter dem ersten Punkt des Wulstes liegt
            z1 = zb[i] + (zt[i] - zb[i]) * s[1]
            r0[i] = min(r0[i] + r0x[i], rb)
            while r0[i] < rb - 1e-4 and tab(F, i, r0[i]) + gu[i] > z1 - 0.006:
                r0[i] = min(r0[i] + 0.005, rb)
        bm = bmesh.new()
        ring = []
        for i in range(n):
            s, rr, rb = prof[i]
            d = dirs(TH[i])
            z1 = zb[i] + (zt[i] - zb[i]) * s[1]
            pts = [(r0[i], min(max(tab(F, i, r0[i]) + gu[i], zb[i] - 0.03), z1 - 0.004))]
            pts += [(rr[k], zb[i] + (zt[i] - zb[i]) * s[k]) for k in range(1, 9)]
            ring.append([bm.verts.new(C + d * r + up * z) for r, z in pts])
        for i in range(n):
            a, b = ring[i], ring[(i + 1) % n]
            for k in range(8):
                bm.faces.new([a[k], b[k], b[k + 1], a[k + 1]])
        bm.normal_update()
        if sum(f.normal.dot(f.calc_center_median() - Vector((0, 0.03, 1.2))) for f in bm.faces) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
        me = bpy.data.meshes.new("Kragen"); bm.to_mesh(me); bm.free()
        o = link(bpy.data.objects.new("Kragen", me))
        for pl in o.data.polygons:
            pl.use_smooth = True
        return o, zb, zt
    pv, pf = [], []                                                    # dieselbe Flächenprüfung wie layer_report
    for ob in stack.objs + head_stack.objs:
        b0 = len(pv); pv += [ob.matrix_world @ v.co for v in ob.data.vertices]; pf += [[b0 + q for q in pl.vertices] for pl in ob.data.polygons]
    nst = sum(len(ob.data.polygons) for ob in stack.objs)
    tpoly = BVHTree.FromPolygons(pv, pf)
    for it in range(25):
        o, zb, zt = build()
        opoly = BVHTree.FromPolygons([v.co.copy() for v in o.data.vertices], [list(pl.vertices) for pl in o.data.polygons])
        hu, hh = set(), set()
        for fa, fb in opoly.overlap(tpoly):
            (hu if fb < nst else hh).add(fa // 8)                      # Fläche fa liegt zwischen Abschnitt fa // 8 und dem nächsten
            if fb < nst and fa % 8 == 0:                               # die Unterseite streift: ihr Rand rückt nach außen
                for j in (fa // 8, fa // 8 + 1):
                    r0x[j % n] += 0.004
        if not hu and not hh:
            break
        for i in hu:
            for j, w in ((i - 1, 0.5), (i, 1.0), (i + 1, 1.0), (i + 2, 0.5)):
                gu[j % n] += 0.003 * w
        for i in hh:
            for j, w in ((i - 1, 0.5), (i, 1.0), (i + 1, 1.0), (i + 2, 0.5)):
                gh[j % n] += 0.003 * w
        bpy.data.objects.remove(o, do_unlink=True)
    else:
        print("HINWEIS Kragen streift nach 25 Versuchen noch (Schnitte zählt layer_report)")
        o, zb, zt = build()
    print("KRAGEN Versuche %d, unten %.3f bis %.3f, oben %.3f bis %.3f, Höhe %.3f bis %.3f" %
          (it + 1, min(zb), max(zb), min(zt), max(zt), min(t - b for t, b in zip(zt, zb)), max(t - b for t, b in zip(zt, zb))))
    out.append((give(o, M["schal_kragen"]), "kragen")); stack.add(o)
    return out


def cape(M, stack):
    """Umhang in zwei Bahnen von den Schultern bis etwa zur Mitte der Oberschenkel, seitlich hinter den Armen sichtbar
    (Vorderansicht); hinten in der Mitte offen (Rückansicht der Vorlage). Liegt über Rücken, Binden und Gürtel; oben
    liegt das Schultertuch darüber (geht in den Umhang über)."""
    out = []
    for side in (1, -1):
        nc, nr = 7, 5
        G = []
        for i in range(nc + 1):
            u = i / nc
            row = []
            for j in range(nr + 1):
                v = j / nr
                a0, a1 = 46 + 10 * v, 56 + 26 * v ** 1.2                   # Winkel ab hinten Mitte: oben hinter der Schulter
                th = RAD(180 - side * (a0 + (a1 - a0) * u))
                notch = 0.07 * max(0.0, math.cos(u * math.pi * 2.0)) ** 0.7
                z_bot = 0.5 + notch + 0.08 * (1 - u)
                if side > 0:                                               # hinten links ein Zipfel bis etwa Kniehöhe
                    z_bot -= 0.08 * smooth01((u - 0.25) / 0.5) * (1.0 - 0.6 * smooth01((u - 0.85) / 0.15))
                z = 1.17 + (z_bot - 1.17) * v
                d = Vector((math.sin(th), -math.cos(th), 0.0))
                row.append([Vector((0, 0.05, z)), d, 0.0, 0.0, 0.3 + 0.09 * v ** 1.1])   # liegt nah an (kein Flügel)
            G.append(row)
        o = solid_sheet(drape("Umhang%d" % side, G, stack, 0.0, gap=0.006, reach=0.7, soften=False), 0.02)
        out.append(give(o, M["schal_lo"])); stack.add(o)
    return out


def hanging_sheet(name, cols, top_z, bottom, side, stack, thick=0.02, rows=5, wrap=0.55, fall=0.1, gap=0.004, widen=0.0,
                  hug=(0.45, 0.2)):
    """Tuch, das vorn (side −1) oder hinten (side +1) unter dem Gürtel herabhängt: oben liegt es auf den Lagen, nach
    unten fällt es frei und glatt (über die vorstehenden Teile jeder Höhe hinweg), Unterkante gezackt.
    cols: x-Werte der Spalten, bottom(x) -> z der Unterkante; widen: unten um diesen Anteil breiter.
    Stärke nach außen (Vorder- und Rückseite sichtbar)."""
    G = []
    for x in cols:
        zb = bottom(x)
        row = []
        for j in range(rows + 1):
            z = top_z + (zb - top_z) * j / rows
            v = j / rows
            xx = x * (1 + widen * v ** 1.2)
            # oben schmiegt es sich um den Rumpf (Richtung wie auf einer Ellipse), nach unten hängt es flach
            xe = min(abs(xx), 0.95 * hug[0]) * (1 if xx >= 0 else -1)
            ye = hug[1] * math.sqrt(1 - (xe / hug[0]) ** 2)
            Nr = Vector((xe / hug[0] ** 2, side * ye / hug[1] ** 2, 0.0)).normalized()
            Nf = Vector((wrap * xx, side * 1.0, 0.0)).normalized()
            N = Nr.lerp(Nf, smooth01(v / 0.6)).normalized()
            row.append([Vector((xx, 0.04, z)), N, 0.0, 0.0])
        G.append(row)
    # glatt über die Lagen gelegt (Mulden überbrückt), nach unten fällt es frei ein wenig nach außen
    Hs = smooth_grid([[stack.top(G[i][j][0], G[i][j][1], 0.5) for j in range(rows + 1)] for i in range(len(cols))], False, 2)
    for j in range(rows + 1):                                          # unten: nicht in die Lücke zwischen den Beinen
        Hm = max(Hs[i][j] for i in range(len(cols)))
        for i in range(len(cols)):
            v = j / rows
            G[i][j].append(max(Hs[i][j], Hm - 0.05 - 0.5 * G[i][j][0].x ** 2 if v > 0.3 else -1) + gap + fall * v * v)
    return solid_sheet(drape(name, G, stack, 0.0, gap=gap, reach=0.5, soften=False), thick)


def hip_parts(M, bvh, stack):
    """Hüfte von innen nach außen: drei Bindenstufen an den Seiten wie Dachziegel (die obere liegt über der unteren),
    darüber der rote Lendenschurz vorn (breit, gezackt) und hinten, als oberste Lage ein glattes, gleichmäßiges
    Lederband als Gürtel rundum, mit Löchern und goldener Rautenschnalle. Liefert (Teil, Gewichte)."""
    out = []
    tor = ell_S(0.14, 0.09)
    for k, (zc, hw, fl, tn) in enumerate(((0.655, 0.058, 0.02, "bandage"), (0.72, 0.058, 0.014, "bandage_hi"),
                                           (0.785, 0.052, 0.006, "bandage_lo"))):
        for s_ in (1, -1):
            ths = degs((62 if k == 0 else 40) * s_, 132 * s_, 11.5)       # unterste Stufe vorn etwas kürzer (Schritt)
            G = band_grid(tor, ths, lambda th, k=k: zc + 0.008 * math.sin(RAD(3 * th + 50 * k)), hw, PROF_TIER, taper=0.1,
                          curl=lambda th, s, fl=fl: fl * smooth01((0.3 - s) / 1.3) ** 1.5)
            o = give(drape("Stufe%d_%d" % (k, s_), G, stack, 0.012, gap=0.038 if k == 0 else 0.003, reach=0.45), M[tn])
            stack.add(o); out.append((o, "hips"))
    xs = [-0.22 + 0.44 * i / 8 for i in range(9)]
    f = hanging_sheet("Schurz_vorn", xs, 0.86, lambda x: 0.4 + 0.1 * (0.5 - 0.5 * math.cos(math.pi * x / 0.11)) + 0.05 * abs(x) / 0.22,
                      -1, stack, wrap=0.5, fall=0.09, widen=0.22, gap=0.008)   # drei Spitzen, die mittlere am tiefsten
    xb = [-0.2 + 0.4 * i / 8 for i in range(9)]                         # oben schmal, unten breiter
    b = hanging_sheet("Schurz_hinten", xb, 0.86, lambda x: 0.44 + 0.06 * (0.5 + 0.5 * math.cos(math.pi * (x + 0.2) / 0.1))
                      + 0.1 * (abs(x) / 0.2) ** 2, 1, stack, wrap=0.45, fall=0.06, widen=0.45)
    stack.add(give(f, M["schal"])); stack.add(give(b, M["schal"]))
    out += [(f, "schurz"), (b, "schurz")]
    # Gürtel: glattes Lederband, gleichmäßig hoch und dick, leicht gewölbt, weiche Kanten; geschlossener Querschnitt
    prof = [(-1.0, 0.0), (-1.0, 0.55), (-0.75, 1.0), (0.75, 1.0), (1.0, 0.55), (1.0, 0.0)]
    G = band_grid(tor, ring_degs(12), 0.835, 0.05, prof, closed=True)
    belt = give(drape("Guertel", G, stack, 0.026, gap=0.004, reach=0.6, closed=True, ring=True, rigid=True), M["guertel"])
    stack.add(belt); out.append((belt, "hips"))
    top = lambda th, z: (lambda P, N: (P + N * stack.top(P, N, 0.6), N))(*tor(th, z))
    P, N = top(0, 0.835)
    out += [(o, "hips") for o in setting("Schnalle", P + Vector((0, -0.008, 0)), Vector((0, -1, 0)), Vector((0, 0, 1)), 0.125, 0.12, 0.072, 0.075, M,
                                         depth=0.012)]
    for x in (-0.25, -0.19, 0.19, 0.25):
        th = math.degrees(math.atan2(x / 0.14, 0.2 / 0.09))
        P, N = top(th, 0.835)
        out.append((give(sphere("Loch", tuple(P - N * 0.004), 1.0, (0.016, 0.016, 0.016), segs=(5, 3)), M["loch"]), "hips"))
    return out


# ---------------------------------------------------------------- Gewichte

HEAT_BONES = ["Hips", "Spine", "Spine1", "Spine2", "Neck"] + \
    ["%s%s" % (s, b) for s in ("Left", "Right") for b in ("Shoulder", "Arm", "ForeArm", "UpLeg", "Leg")]

PART_BONES = {"torso": {"Hips", "Spine", "Spine1", "Spine2", "Neck", "LeftShoulder", "RightShoulder"}}
for _s in ("Left", "Right"):
    PART_BONES["arm" + _s] = {_s + "Shoulder", _s + "Arm", _s + "ForeArm"}
    PART_BONES["leg" + _s] = {"Hips", _s + "UpLeg", _s + "Leg"}



def heat_weights(body, arm):
    """Grundkörper mit Bone Heat gewichten (nur Hauptknochen; Hand und Fuß sind eigene starre Teile, Handgelenk und
    Knöchel bleiben am Unterarm bzw. Schienbein). Danach wie ein Einzelteil behandeln (bind_tagged am Ende)."""
    keep = {"mixamorig:" + b for b in HEAT_BONES}
    saved = {b.name: b.use_deform for b in arm.data.bones}
    for b in arm.data.bones:
        b.use_deform = b.name in keep
    bpy.ops.object.select_all(action='DESELECT')
    body.select_set(True); arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    for b in arm.data.bones:
        b.use_deform = saved[b.name]
    mw = body.matrix_world.copy()
    for md in list(body.modifiers):
        body.modifiers.remove(md)
    body.parent = None; body.matrix_world = mw
    print("GEWICHTE", len(body.vertex_groups), "Gruppen,", sum(1 for v in body.data.vertices if not v.groups), "Punkte ohne Gewicht")


def clean_weights(body):
    """Bone Heat gibt der Taille etwas Schulter, Arm und Oberschenkel mit: dort gehen Körper und Binden in der Bewegung
    auseinander. Unter der Brust (z < 1,0) und innerhalb der Schultern zählen Schulter und Arm nicht, über dem
    Hüftgelenk geht der Oberschenkel weich in die Hüfte über."""
    gi = {g.index: g.name for g in body.vertex_groups}
    vg = {g.name: g for g in body.vertex_groups}
    n = 0
    for v in body.data.vertices:
        w = {gi[g.group]: g.weight for g in v.groups}
        co = v.co
        arm_k = smooth01((co.z - 1.0) / 0.08) if abs(co.x) < 0.4 else 1.0
        leg_k = smooth01((0.78 - co.z) / 0.12)
        new = {}
        for b, x in w.items():
            if any(t in b for t in ("Shoulder", "Arm", "Hand")):
                x *= arm_k
            elif "UpLeg" in b:
                new["mixamorig:Hips"] = new.get("mixamorig:Hips", 0.0) + x * (1 - leg_k)
                x *= leg_k
            new[b] = new.get(b, 0.0) + x
        tot = sum(new.values())
        if tot < 1e-6 or all(abs(new.get(b, 0) - w.get(b, 0)) < 1e-4 for b in set(new) | set(w)):
            continue
        n += 1
        for b, x in new.items():
            if b not in vg:
                vg[b] = body.vertex_groups.new(name=b)
            if x / tot > 1e-4:
                vg[b].add([v.index], x / tot, 'REPLACE')
            else:
                vg[b].remove([v.index])
    print("GEWICHTE bereinigt an %d Punkten (Taille ohne Schulter und Arm, Hüfte ohne Oberschenkel)" % n)


def shrink_under(body, covers, depth=0.02, reach=0.14):
    """Grundkörper unter dicht deckenden Lagen etwas einziehen: Binden, Stufen, Schurz und Gürtel verformen sich in der
    Bewegung nicht genau wie der Körper darunter (andere Gewichte, Abstand zur Haut). Wo eine Lage den Körper deckt
    (Strahl entlang der Normale trifft sie), liegt die Haut um bis zu depth tiefer, mit weichem Übergang zu freien
    Stellen; dort bleibt sie, wie sie ist. Der Körper ist darunter unsichtbar."""
    dg = bpy.context.evaluated_depsgraph_get()
    verts, polys = [], []
    for o in covers:
        mw = o.matrix_world
        base = len(verts)
        verts += [mw @ v.co for v in o.data.vertices]
        polys += [[base + i for i in p.vertices] for p in o.data.polygons]
    tree = BVHTree.FromPolygons(verts, polys)
    me = body.data
    mw = body.matrix_world
    mask, poke = [], []
    for v in me.vertices:
        co = mw @ v.co
        n = (mw.to_3x3() @ v.normal).normalized()
        hit = tree.ray_cast(co + n * 0.002, n, reach)
        back = tree.ray_cast(co, -n, 0.07)                                # sticht schon durch: ganz darunter
        poke.append(back[3] + 0.025 if back[0] is not None else (0.02 if hit[0] is not None and hit[3] < 0.006 else 0.0))
        mask.append(1.0 if hit[0] is not None or poke[-1] > 0 else 0.0)
    nb = [[] for _ in me.vertices]
    for e in me.edges:
        a, b = e.vertices
        nb[a].append(b); nb[b].append(a)
    for _ in range(2):                                                   # weicher Rand, freie Stellen bleiben stehen
        mask = [min(m, sum(mask[j] for j in nb[i]) / max(len(nb[i]), 1)) if m > 0 else 0.0 for i, m in enumerate(mask)]
    for _ in range(2):
        mask = [0.5 * m + 0.5 * sum(mask[j] for j in nb[i]) / max(len(nb[i]), 1) for i, m in enumerate(mask)]
    for v, m, pk in zip(me.vertices, mask, poke):
        co = mw @ v.co                                                   # Schultern und Arme: ganz unter Kappe und Wickeln
        sh = smooth01((abs(co.x) - 0.25) / 0.06) * smooth01((co.z - 0.95) / 0.05)
        v.co -= v.normal * max(depth * m, pk, 0.03 * sh)
    me.update()
    for _ in range(6):                                                   # Reste (zwischen den Ecken): Stück für Stück tiefer
        tb = BVHTree.FromPolygons([mw @ v.co for v in me.vertices], [list(p.vertices) for p in me.polygons])
        hit = {i for fa, fb in tb.overlap(tree) for i in me.polygons[fa].vertices}
        if not hit:
            break
        for i in hit:
            me.vertices[i].co -= me.vertices[i].normal * 0.006
        me.update()
    print("EINGEZOGEN %d von %d Punkten des Körpers (bis %.3f)" % (sum(1 for m in mask if m > 0.5), len(mask), depth))


class WeightSource:
    """Gewichte des Grundkörpers; Bandagen übernehmen sie von den nächsten Körperpunkten ihrer Körperseite"""
    def __init__(self, body):
        names = {g.index: g.name[len("mixamorig:"):] for g in body.vertex_groups}
        self.w = []
        for v in body.data.vertices:
            self.w.append({names[g.group]: g.weight for g in v.groups if g.weight > 1e-4})
        self.co = [v.co.copy() for v in body.data.vertices]
        self.trees = {}
        for part, bones in PART_BONES.items():
            idx = [i for i, ws in enumerate(self.w) if ws and max(ws, key=ws.get) in bones]
            kd = KDTree(len(idx))
            for j, i in enumerate(idx):
                kd.insert(self.co[i], j)
            kd.balance()
            self.trees[part] = (kd, idx)

    def __call__(self, part):
        kd, idx = self.trees[part]

        def wf(co):
            acc = {}
            tot = 0.0
            for p, j, d in kd.find_n(co, 4):
                k = 1.0 / max(d, 0.004) ** 2
                tot += k
                for b, w in self.w[idx[j]].items():
                    acc[b] = acc.get(b, 0.0) + w * k
            s = sum(acc.values()) or 1.0
            return {"mixamorig:" + b: w / s for b, w in acc.items()}
        return wf


def blend_w(pairs):
    s = sum(w for _, w in pairs) or 1.0
    out = {}
    for b, w in pairs:
        if w > 0:
            out["mixamorig:" + b] = out.get("mixamorig:" + b, 0.0) + w / s
    return out


# ---------------------------------------------------------------- Bewegungen: Arme weg vom Kopf

# Attack: Kopf und Schultern schwingen weniger stark gegen den Brustkorb (der große Kopf bleibt über dem Schal)
ATTACK_DAEMPFEN = {"Neck": 0.0, "Head": 0.0, "LeftShoulder": 0.15, "RightShoulder": 0.15, "Spine": 0.5, "Spine1": 0.5, "Spine2": 0.5,
                   "LeftForeArm": 0.6, "RightForeArm": 0.6, "LeftHand": 0.3, "RightHand": 0.3}
KNIE_DAEMPFEN = {"Walk": 0.35, "Run": 0.55}   # steifbeiniger Gang: die Knie beugen sich weniger (Binden am Knie)
HUEFT_DAEMPFEN = {"Walk": 0.7, "Run": 0.8}    # kürzere Schritte: der Oberschenkel hebt die Bindenstufen nicht an
ARM_DAEMPFEN = {"Walk": 0.55, "Run": 0.7}     # Arme schwingen weniger: die Schulterkappe bleibt unter dem Kragen


def damp_bones(arm, factors, prefix="Attack"):
    """Drehungen einzelner Knochen in den Aktionen, deren Name mit prefix beginnt, auf einen Anteil verkleinern
    (Weg von der Ruhelage aus, kürzester Weg)"""
    for act in [a for a in bpy.data.actions if a.name.startswith(prefix)]:
        for bone, k in factors.items():
            path = 'pose.bones["mixamorig:%s"].rotation_quaternion' % bone
            fcs = sorted([fc for fc in act.fcurves if fc.data_path == path], key=lambda fc: fc.array_index)
            if len(fcs) != 4:
                continue
            for j in range(len(fcs[0].keyframe_points)):
                q = Quaternion([fc.keyframe_points[j].co[1] for fc in fcs])
                q = Quaternion().slerp(q, k)
                for i, fc in enumerate(fcs):
                    fc.keyframe_points[j].co[1] = q[i]
                    fc.keyframe_points[j].handle_left[1] = q[i]; fc.keyframe_points[j].handle_right[1] = q[i]
            for fc in fcs:
                fc.update()


def legs_apart(arm, deg=BEIN_AUS, prefixes=("Walk", "Run")):
    """Oberschenkel in jedem Bild um deg nach außen drehen (um vorn des Beckens, im Hüftgelenk), Schlüsselbilder neu"""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    hips_rest_inv = arm.data.bones["mixamorig:Hips"].matrix_local.to_3x3().inverted()
    for act in [a for a in bpy.data.actions if a.name.startswith(prefixes)]:
        ad.action = act
        keys = {"Left": [], "Right": []}
        for f in range(int(act.frame_range[0]), int(act.frame_range[1]) + 1):
            sc.frame_set(f)
            fwd = (PB["mixamorig:Hips"].matrix.to_3x3() @ hips_rest_inv @ Vector((0, -1, 0))).normalized()
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sUpLeg" % side]
                hp = pb.matrix.translation.copy(); base = pb.matrix.copy()
                tries = []
                for sg in (1, -1):
                    pb.matrix = Matrix.Translation(hp) @ Matrix.Rotation(RAD(sg * deg), 4, fwd) @ Matrix.Translation(-hp) @ base
                    bpy.context.view_layer.update()
                    tries.append((PB["mixamorig:%sFoot" % side].head.x * s, sg))
                sg = max(tries)[1]
                pb.matrix = Matrix.Translation(hp) @ Matrix.Rotation(RAD(sg * deg), 4, fwd) @ Matrix.Translation(-hp) @ base
                bpy.context.view_layer.update()
                q = pb.rotation_quaternion.copy()
                if keys[side] and keys[side][-1][1].dot(q) < 0:
                    q.negate()
                keys[side].append((f, q))
                pb.matrix = base
                bpy.context.view_layer.update()
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sUpLeg"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sUpLeg" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()


def keep_arms_clear(arm, margin=0.035, out_deg=ARM_AUS, cloth=()):
    """In allen Bildern den Oberarm um out_deg nach außen drehen (Hand neben der Hüfte, Gürtel frei); wo Arm oder Hand
    dann noch in den großen Kopf (samt Schal) oder in Hüfte, Gürtel und Schurz fahren würden (Runde 5b: beim Angriff
    hängen die Arme sonst mit Reif und Hand in den Schurz), im Schultergelenk weiter nach außen und hinten drehen, bis
    alles frei ist; Schlüsselbilder werden neu gesetzt (wie pose_hands)."""
    sc = bpy.context.scene
    ad = arm.animation_data
    saved = ad.action
    arm.data.pose_position = 'POSE'
    PB = arm.pose.bones
    hb = arm.data.bones["mixamorig:Head"]
    head_rest_inv = hb.matrix_local.inverted()
    zones = [(HEAD_C, HEAD_R + Vector((margin, margin, margin)), "h"),
             (HEAD_C + Vector((0, -0.7, -0.1)), Vector((0.56, 0.6, 0.4)), "h"),         # vor dem Gesicht: Augen frei halten
             (Vector((0, 0.04, 1.25)), Vector((0.42, 0.36, 0.1)), "s"),                # Schal am Hals
             (Vector((0, -0.04, 1.32)), Vector((0.58, 0.5, 0.09)), "s"),               # Kragen um den Kopfansatz
             (Vector((0, -0.25, 1.08)), Vector((0.3, 0.12, 0.14)), "s"),               # Schal-V vorn auf der Brust
             (Vector((0, -0.02, 0.66)), Vector((0.3, 0.3, 0.26)), "b")]                # Hüfte, Gürtel und Schurz
    sp_rest_inv = arm.data.bones["mixamorig:Spine2"].matrix_local.inverted()
    hip_rest_inv = arm.data.bones["mixamorig:Hips"].matrix_local.inverted()
    # Schal und Kragen als Punktwolke (Ruhelage = Raum des Brustkorbs): Unterarm und Hand halten Abstand zum echten Tuch
    pts = [o.matrix_world @ v.co for o in cloth for v in o.data.vertices] + \
          [o.matrix_world @ p.center for o in cloth for p in o.data.polygons]
    kd = KDTree(max(len(pts), 1))
    for i, p in enumerate(pts):
        kd.insert(p, i)
    kd.balance()

    def samples(side):
        pts = []
        a = PB["mixamorig:%sArm" % side]; f = PB["mixamorig:%sForeArm" % side]; h = PB["mixamorig:%sHand" % side]
        for t in (0.55, 1.0):
            pts.append((a.head.lerp(a.tail, t), 0.13))
        for t in (0.5, 1.0):
            pts.append((f.head.lerp(f.tail, t), 0.15))
        hd = (h.tail - h.head).normalized()
        for d in (0.06, 0.18):
            pts.append((h.head + hd * d, 0.17))
        return pts

    def depth(side):
        """wie tief die Arm-Punkte in Kopf/Schal stecken (> 0: Berührung)"""
        Mh = PB["mixamorig:Head"].matrix @ head_rest_inv
        Ms = PB["mixamorig:Spine2"].matrix @ sp_rest_inv
        Mb = PB["mixamorig:Hips"].matrix @ hip_rest_inv
        Mz = {"h": Mh, "s": Ms, "b": Mb}
        worst = 0.0
        for p, r in samples(side):
            for C, Rr, k in zones:
                q = Mz[k].inverted() @ p - C
                e = math.sqrt((q.x / (Rr.x + r)) ** 2 + (q.y / (Rr.y + r)) ** 2 + (q.z / (Rr.z + r)) ** 2)
                worst = max(worst, 1.0 - e)
        if pts:
            Msi = Ms.inverted()
            f = PB["mixamorig:%sForeArm" % side]; h = PB["mixamorig:%sHand" % side]
            hd = (h.tail - h.head).normalized()
            near = [(f.head.lerp(f.tail, t), r) for t, r in ((0.3, 0.12), (0.6, 0.13), (0.85, 0.23), (1.0, 0.23))] + \
                   [(h.head + hd * d, 0.17) for d in (0.06, 0.16)]                   # Armreif am Handgelenk: außen 0,22
            for p, r in near:
                d = kd.find(Msi @ p)[2]
                worst = max(worst, (r + 0.01 - d) / r)
        return worst

    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        keys = {"Left": [], "Right": []}
        fixed = 0
        last = {"Left": 0, "Right": 0}
        for f in range(a0, a1 + 1):
            sc.frame_set(f)
            for side, s in (("Left", 1.0), ("Right", -1.0)):
                pb = PB["mixamorig:%sArm" % side]
                if out_deg:                                            # fester Versatz nach außen (um vorn des Oberkörpers)
                    turn = PB["mixamorig:Spine2"].matrix.to_3x3() @ sp_rest_inv.to_3x3()
                    fwd_axis = (turn @ Vector((0, -1, 0))).normalized()
                    sh = pb.matrix.translation.copy(); base0 = pb.matrix.copy()
                    hand = lambda: PB["mixamorig:%sHand" % side].head.x * s
                    tries = []
                    for sg in (1, -1):
                        pb.matrix = Matrix.Translation(sh) @ Matrix.Rotation(RAD(sg * out_deg), 4, fwd_axis) @ Matrix.Translation(-sh) @ base0
                        bpy.context.view_layer.update()
                        tries.append((hand(), sg))
                    sg = max(tries)[1]
                    pb.matrix = Matrix.Translation(sh) @ Matrix.Rotation(RAD(sg * out_deg), 4, fwd_axis) @ Matrix.Translation(-sh) @ base0
                    bpy.context.view_layer.update()
                base = pb.matrix.copy()
                best = pb.rotation_quaternion.copy()
                if depth(side) > 0:
                    sh = base.translation.copy()
                    turn = PB["mixamorig:Spine2"].matrix.to_3x3() @ sp_rest_inv.to_3x3()
                    fwd_axis = (turn @ Vector((0, -1, 0))).normalized()          # vorn des Oberkörpers in diesem Bild
                    up_axis = (turn @ Vector((0, 0, 1))).normalized()
                    side_axis = (turn @ Vector((1, 0, 0))).normalized()
                    # Drehungen: im Schultergelenk nach außen-oben (um vorn), nach außen schwenken (um oben) oder nach
                    # vorn heben (um die Seite), je in beide Richtungen; die kleinste, die frei macht, gewinnt
                    # (zuerst die vom letzten Bild)
                    cands = [(fwd_axis, -s), (up_axis, s), (fwd_axis, s), (up_axis, -s), (side_axis, 1), (side_axis, -1)]
                    cands = cands[last[side]:] + cands[:last[side]]
                    order = [(deg, k) for deg in range(4, 116, 4) for k in range(len(cands))]
                    least = (depth(side), None)
                    for deg, k in order:
                        ax_, sg = cands[k]
                        R = Matrix.Translation(sh) @ Matrix.Rotation(RAD(sg * deg), 4, ax_) @ Matrix.Translation(-sh)
                        pb.matrix = R @ base
                        bpy.context.view_layer.update()
                        dd = depth(side)
                        if dd < least[0]:
                            least = (dd, pb.rotation_quaternion.copy())
                        if dd <= 0:
                            last[side] = (last[side] + k) % len(cands)
                            break
                    best = least[1] if least[1] is not None else best
                    fixed += 1
                if keys[side] and keys[side][-1][1].dot(best) < 0:
                    best.negate()
                keys[side].append((f, best))
        for side, kk in keys.items():
            path = 'pose.bones["mixamorig:%sArm"].rotation_quaternion' % side
            for fc in [fc for fc in act.fcurves if fc.data_path == path]:
                act.fcurves.remove(fc)
            for i in range(4):
                fc = act.fcurves.new(path, index=i, action_group="mixamorig:%sArm" % side)
                fc.keyframe_points.add(len(kk))
                for kp, (f, q) in zip(fc.keyframe_points, kk):
                    kp.co = (f, q[i]); kp.interpolation = 'LINEAR'
                fc.update()
        print("ARME FREI", act.name, fixed, "Bild-Seiten korrigiert")
    ad.action = saved
    arm.data.pose_position = 'REST'
    bpy.context.view_layer.update()



# ---------------------------------------------------------------- Lagenprüfung

# feste Teile (keine Stofflagen): Grundkörper, Kopf, Hände, Füße, Augen, Fassungen, Löcher, Knoten
SOLID = ("Mumie_Koerper", "Kopf", "Mulde", "Hand", "Finger", "Daumen", "Fuss", "Zehen", "Auge", "Stirn_", "Schnalle_", "Loch",
         "Bandenknoten")
# Teile, die bewusst in einem anderen stecken (Anbau): (Teil, Unterlage, Grund)
ANBAU = [("Bandenende", "Bandenknoten", "Bandenenden stecken im Knoten"),
         ("Stirn_", "Stirnreif", "Fassung sitzt auf dem Stirnreif"),
         ("Stirn_", "Stirn_", "Fassung in sich"),
         ("Schnalle_", "Schnalle_", "Schnalle in sich"),
         ("Schnalle_", "Guertel", "Schnalle sitzt auf dem Gürtel"),
         ("Loch", "Guertel", "Löcher sind in den Gürtel gesenkt"),
         ("Finger", "Hand", "Finger stecken in der Handfläche"),
         ("Daumen", "Hand", "Daumen steckt in der Handfläche"),
         ("Handgelenk", "Hand", "Handgelenkbinde endet auf der Handwurzel"),
         ("Zehen", "Fuss", "Zehenblock steckt im Fuß"),
         ("Auge", "Mulde", "Augen liegen in der Mulde"),
         ("Auge", "Kopf", "Augen liegen in der Mulde"),
         ("Mulde", "Kopf", "Augenmulde ist in den Kopf gesenkt"),
         ("Kopf", "Mumie_Koerper", "Kopf sitzt auf dem Hals (Gelenk)"),
         ("Hand", "Mumie_Koerper", "Hand sitzt am Handgelenk (Gelenk)"),
         ("Fuss", "Mumie_Koerper", "Fuß sitzt am Knöchel (Gelenk)")]


def _kind(name):
    if name.startswith(("Fussreif", "Armreif")):
        return "lage"
    return "fest" if any(name.startswith(p) for p in SOLID) else "lage"


def _anbau(a, b):
    for p, q, why in ANBAU:
        if (a.startswith(p) and b.startswith(q)) or (b.startswith(p) and a.startswith(q)):
            return why
    return None


def world_tree(o, dg=None):
    """BVH eines Teils in Weltkoordinaten (mit Verformung durch das Skelett, wenn dg gegeben)"""
    if dg is not None:
        ev = o.evaluated_get(dg); me = ev.to_mesh()
    else:
        ev, me = o, o.data
    mw = o.matrix_world
    vs = [mw @ v.co for v in me.vertices]
    fs = [tuple(p.vertices) for p in me.polygons]
    if dg is not None:
        ev.to_mesh_clear()
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    return BVHTree.FromPolygons(vs, fs), lo, hi, [sum((vs[i] for i in f), Vector()) / len(f) for f in fs]


def overlaps(objs, dg=None, pairs=None, where=None):
    """Flächenpaare verschiedener Teile, die sich schneiden: {(a, b): Anzahl}"""
    T = {o.name: world_tree(o, dg) for o in objs}
    names = [o.name for o in objs]
    out = {}
    todo = pairs if pairs is not None else [(a, b) for i, a in enumerate(names) for b in names[i + 1:]]
    for a, b in todo:
        ta, la, ha, ca = T[a]; tb, lb, hb, cb = T[b]
        if any(ha[k] < lb[k] or hb[k] < la[k] for k in range(3)):
            continue
        ov = ta.overlap(tb)
        if ov:
            out[(a, b)] = len(ov)
            if where is not None:
                where[(a, b)] = ca[ov[0][0]]
    return out


def layer_report(objs, label="Ruhe"):
    """zählt und meldet die Schnitte: Lage/Lage (muss 0 sein), Lage/fest (Grundkörper sticht durch), Anbau (gewollt)"""
    where = {}
    res = overlaps(objs, where=where)
    sums = {"lage/lage": 0, "lage/fest": 0, "fest/fest": 0, "anbau": 0}
    for (a, b), n in sorted(res.items(), key=lambda kv: -kv[1]):
        why = _anbau(a, b)
        if why:
            cat = "anbau"
        else:
            ka, kb = sorted((_kind(a), _kind(b)), reverse=True)
            cat = "%s/%s" % (ka, kb)
        sums[cat] += n
        print("LAGE %-6s %-9s %-22s %-22s %5d %s %s" % (label, cat, a, b, n, why or "", tuple(round(x, 3) for x in where[(a, b)])))
    print("LAGEN %s: Binde/Binde %d, Binde/Körper %d, fest/fest %d, gewollter Anbau %d" %
          (label, sums["lage/lage"], sums["lage/fest"], sums["fest/fest"], sums["anbau"]))
    return sums

LEG_PARTS = ("Bein", "Schenkel", "Schienbein", "Fuss", "Zehen")
ARM_PARTS = ("Armbinde", "Schulterkappe", "Armreif", "Hand", "Finger", "Daumen", "Arm")
SCARF_PARTS = ("Schultertuch", "Schalbahn", "Kragen")
UPPER_PARTS = ("Rumpf", "Brustkreuz", "Schulterkappe", "Armbinde", "Armreif")   # Binden an Brust, Schultern, Armen
HEAD_PARTS = ("Kopf", "Mulde", "Auge", "Stirn", "Nackenband", "Mundband", "Mittelband", "Oberband", "Scheitelband", "Banden")


def motion_report(objs, arm, frames=None):
    """Lagenprüfung in Bewegung: alle Teile vorübergehend ans Skelett, je Bild die Schnitte zählen, die in Ruhe nicht da
    sind. Der Grundkörper wird dafür in linkes und rechtes Bein und Rest geteilt (Bein gegen Bein). Meldet je Bild:
    Bein/Bein (links gegen rechts), Schal gegen Kopf und Arme, und alle übrigen neuen Schnitte."""
    body = objs[0]
    gi = {g.index: g.name for g in body.vertex_groups}
    extra = []
    for side in ("Left", "Right"):                                         # Beine des Grundkörpers als eigene Teile
        c = body.copy(); c.data = body.data.copy(); c.name = "Bein" + side; link(c)
        w = [sum(g.weight for g in v.groups if gi[g.group] in ("mixamorig:%sUpLeg" % side, "mixamorig:%sLeg" % side))
             for v in c.data.vertices]
        bm = bmesh.new(); bm.from_mesh(c.data)
        bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(w[v.index] for v in f.verts) / len(f.verts) < 0.5], context='FACES')
        bm.to_mesh(c.data); bm.free()
        extra.append(c)
    test = objs + extra
    for o in test:
        md = o.modifiers.new("Probe", 'ARMATURE'); md.object = arm
    names = [o.name for o in test]
    rest = set(overlaps(test).keys())
    other_leg = lambda a, b: b.startswith(LEG_PARTS) and ("Left" in a) != ("Left" in b)
    pairs = [(a, b) for i, a in enumerate(names) for b in names[i + 1:]
             if (a, b) not in rest and not _anbau(a, b)
             and (not a.startswith("Bein") or other_leg(a, b)) and (not b.startswith("Bein") or other_leg(b, a))]
    sc = bpy.context.scene; ad = arm.animation_data; saved = ad.action
    arm.data.pose_position = 'POSE'
    is_ = lambda n, pre: n.startswith(pre)
    total = {}
    for act in [a for a in bpy.data.actions if any('mixamorig:LeftArm"' in fc.data_path for fc in a.fcurves)]:
        ad.action = act
        a0, a1 = int(act.frame_range[0]), int(act.frame_range[1])
        fl = frames(act.name, a0, a1) if frames else range(a0, a1 + 1, 2)
        for f in fl:
            sc.frame_set(f)
            dg = bpy.context.evaluated_depsgraph_get()
            where = {}
            res = overlaps(test, dg, pairs, where)
            legs = sum(n for (a, b), n in res.items() if is_(a, LEG_PARTS) and is_(b, LEG_PARTS)
                       and ("Left" in a) != ("Left" in b))
            sca = sum(n for (a, b), n in res.items() if (is_(a, SCARF_PARTS) and is_(b, HEAD_PARTS + ARM_PARTS))
                      or (is_(b, SCARF_PARTS) and is_(a, HEAD_PARTS + ARM_PARTS)))
            upper = [(k, n) for k, n in res.items() if (is_(k[0], UPPER_PARTS) or is_(k[1], UPPER_PARTS))
                     and not (is_(k[0], SCARF_PARTS) or is_(k[1], SCARF_PARTS))]
            up_n = sum(n for _k, n in upper)
            rest_n = sum(res.values()) - legs - sca - up_n
            print("BEWEGUNG %-18s Bild %3d: Bein/Bein %d, Schal/Kopf+Arme %d, Rumpf- und Armbinden %d, sonst neu %d" %
                  (act.name, f, legs, sca, up_n, rest_n))
            top = sorted(res.items(), key=lambda kv: -kv[1])
            show = (top[:40] if not act.name.startswith("Attack") or os.environ.get("MUMIE_PAARE") else top[:4]) + [kv for kv in top[4:] if (is_(kv[0][0], SCARF_PARTS) and is_(kv[0][1], HEAD_PARTS + ARM_PARTS))
                              or (is_(kv[0][1], SCARF_PARTS) and is_(kv[0][0], HEAD_PARTS + ARM_PARTS))
                              or (is_(kv[0][0], LEG_PARTS) and is_(kv[0][1], LEG_PARTS) and ("Left" in kv[0][0]) != ("Left" in kv[0][1]))
                              or (kv in upper and not act.name.startswith("Attack"))]
            for (a, b), n in show:
                print("   SCHNITT %-20s %-20s %4d %s" % (a, b, n, tuple(round(x, 2) for x in where[(a, b)])))
                total[(a, b)] = max(total.get((a, b), 0), n)
    ad.action = saved
    arm.data.pose_position = 'REST'
    sc.frame_set(0)
    for o in test:
        o.modifiers.remove(o.modifiers["Probe"])
    for c in extra:
        bpy.data.objects.remove(c, do_unlink=True)
    bpy.context.view_layer.update()
    return total


# ---------------------------------------------------------------- Ablauf

@variante("wueste_mumie", "brecher")
def mumie(arm, body):
    remove_body(body)
    widen_legs(arm, BEIN_DX)
    shape_arms(arm, ARM_HEBEN, ELLENBOGEN)
    M = mumie_tones()
    body = body_shape(arm)
    head, mulde, head_bvh = head_shape()
    heat_weights(body, arm)
    clean_weights(body)
    if STUFE == "form":
        grey = look("Grau", (0.6, 0.6, 0.6), rough=0.7)
        for o in [body, head, mulde]:
            give(o, grey)
        tag(body, lambda co: {}); bind_tagged(body, arm, "mixamorig:Spine1")
        for o in (head, mulde):
            tag(o, lambda co: {"mixamorig:Head": 1.0}); bind_tagged(o, arm, "mixamorig:Head")
        return
    give(body, M["koerper"]); give(head, M["kopf"]); give(mulde, M["mulde"])
    ws = WeightSource(body)
    tag(body, lambda co: {})                                               # Gewichte aus Bone Heat bleiben
    toned, plain = [body], []
    # Kopf (starr): Binden in Lagen über der Kopfkugel
    head_stack = Stack([head, mulde])
    hp, hplain = head_parts(M, head_bvh, head_stack)
    toned += rigid([head, mulde] + hp, "mixamorig:Head")
    plain += rigid(hplain, "mixamorig:Head")
    # Füße (starr) liegen zuerst; dann alles, was auf dem Körper liegt, von innen nach außen; die Hände nach den Reifen
    stack = Stack([body])
    for side in ("Left", "Right"):
        for o in rigid(foot_parts(M, arm, side, body), "mixamorig:%sFoot" % side):
            toned.append(o); stack.add(o)
    bands, bvh = body_bands(M, body, arm, stack)                           # Binden auf Rumpf, Armen, Beinen (dehnen mit)
    for o, part in bands:
        if isinstance(part, tuple):                                        # Armwickel: nach der Lage entlang des Arms
            tag(o, arm_w(part[1], part[2], part[3]))
        elif part.startswith("kappe"):                                       # Schulterbinden: wie der Kragen am Brustkorb
            tag(o, lambda co, sd=part[5:]: blend_w([("Spine2", 0.8 * (1 - smooth01((abs(co.x) - 0.42) / 0.1))),
                                                    (sd + "Shoulder", 0.2), (sd + "Arm", 0.8 * smooth01((abs(co.x) - 0.42) / 0.1))]))
        elif o.name.startswith(("Rumpf", "Brustkreuz", "Ruecken")):                   # unten fest an der Hüfte wie Gürtel, Stufen
            wt = ws("torso")                                               # und Schurz, die darüber liegen

            def low_w(co, wt=wt):                                          # nach der Höhe wie der Umhang darüber; unten fest
                a = smooth01((co.z - 0.9) / 0.25)                          # an der Hüfte wie Gürtel und Stufen
                b = smooth01((co.z - 0.62) / 0.3)
                lo = smooth01((co.z - 0.93) / 0.08)
                return blend_w([("Spine2", a * lo), ("Spine1", b * (1 - a) * lo), ("Spine", (1 - b) * (1 - a) * lo),
                                ("Hips", 1.0 - lo)])
            tag(o, low_w)
        elif o.name.startswith("Schienbein"):                             # unter dem Fußreif und bis zum Rand starr am
            wt = ws(part)                                                  # Schienbein (der Rand gleitet auf der Fersenkugel,
            tag(o, lambda co, wt=wt, b="mixamorig:%sLeg" % part[3:]:       # die sich um das Fußgelenk dreht); oben wie der Körper
                {b: 1.0} if co.z <= FUSSREIF_Z + FUSSREIF_H + 0.012 else wt(co))
        else:
            tag(o, ws(part))
        toned.append(o)
    for o, own, rc, rax, rhh, rend in limb_rings(M, stack, arm):           # Goldreifen: Gewichte wie die Binde darunter
        share_weights(o, own, rc, rax, rhh)
        toned.append(o)
        if o.name.startswith("Armreif"):                                   # Hand (Größe wie im Stand 6)
            side = o.name[len("Armreif"):]
            for h in rigid(hand_parts(M, arm, side, HAND_REIF), "mixamorig:%sHand" % side):
                toned.append(h); stack.add(h)
    # Rumpf ohne Arme: Hüfte und Umhang legen sich nur über den Rumpf, nicht über die daneben hängenden Arme
    trunk = body.copy(); trunk.data = body.data.copy(); link(trunk)
    gi = {g.index: g.name for g in trunk.vertex_groups}
    armw = [sum(g.weight for g in v.groups if "Arm" in gi[g.group]) for v in trunk.data.vertices]
    bm = bmesh.new(); bm.from_mesh(trunk.data); bm.verts.ensure_lookup_table()
    forew = [sum(g.weight for g in v.groups if "ForeArm" in gi[g.group]) for v in trunk.data.vertices]
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if sum(forew[v.index] for v in f.verts) / len(f.verts) > 0.4
                               or (sum(armw[v.index] for v in f.verts) / len(f.verts) > 0.5 and abs(f.calc_center_median().x) > 0.42)],
                     context='FACES')
    bm.to_mesh(trunk.data); bm.free()
    no_arms = Stack([trunk] + [o for o in stack.objs[1:] if not o.name.startswith(("Armbinde", "Armreif", "Hand", "Finger", "Daumen"))])
    for o, kind in hip_parts(M, bvh, no_arms):                             # Stufen, Lendenschurz, Gürtel
        stack.add(o)
        if kind == "schurz":
            def schurz_w(co):                                              # unten mit dem Bein der eigenen Seite,
                L = 0.75 * smooth01((0.62 - co.z) / 0.2)                   # ganz unten auch etwas mit dem Schienbein
                d = 0.5 * smooth01((0.55 - co.z) / 0.1)
                f = smooth01((co.x + 0.1) / 0.2)
                return blend_w([("Hips", 1.0 - L), ("LeftUpLeg", L * f * (1 - d)), ("LeftLeg", L * f * d),
                                ("RightUpLeg", L * (1 - f) * (1 - d)), ("RightLeg", L * (1 - f) * d)])
            tag(o, schurz_w)
            toned.append(o)
        else:
            toned += rigid([o], "mixamorig:Hips")

    def cape_w(co):
        a = smooth01((co.z - 0.9) / 0.25)                                    # oben ganz am Brustkorb
        b = smooth01((co.z - 0.62) / 0.3)
        k = 0.55 * smooth01((0.6 - co.z) / 0.15) * smooth01((co.x - 0.05) / 0.1)   # Zipfel links geht mit dem Bein
        d = 0.5 * smooth01((0.5 - co.z) / 0.1)                              # ganz unten auch mit dem Schienbein
        h = smooth01((0.85 - co.z) / 0.2)                                    # unten über Stufen und Gürtel mit der Hüfte
        return blend_w([("Spine2", a), ("Spine1", b * (1 - a)), ("Spine", (1 - b) * (1 - k) * (1 - h)), ("Hips", (1 - b) * (1 - k) * h),
                        ("LeftUpLeg", (1 - b) * k * (1 - d)),
                        ("LeftLeg", (1 - b) * k * d)])
    for cp in cape(M, no_arms):                                            # Umhang (über Rücken, Binden, Gürtel)
        tag(cp, cape_w); toned.append(cp); stack.add(cp)
    for o, kind in scarf(M, stack, head_stack):                                     # Schal: Tuch und Kragen
        if kind == "kragen":                                               # Kragen: liegt um den Kopfansatz, geht mit dem
            tag(o, lambda co: blend_w([("Spine2", 0.6), ("Neck", 0.2), ("Head", 0.2)]))   # Brustkorb und etwas mit dem Kopf
        else:
            wt = ws("torso")                                               # Tuch: Gewichte des Körpers darunter;

            def sheet_w(co, wt=wt):                                        # unter Kragen und Kopf nur am Brustkorb
                a = smooth01((math.hypot(co.x, co.y - 0.04) - 0.5) / 0.14)
                w = {b: x * a for b, x in wt(co).items()}
                w["mixamorig:Spine2"] = w.get("mixamorig:Spine2", 0.0) + 1.0 - a
                return w
            tag(o, sheet_w)
        toned.append(o)
    bpy.data.objects.remove(trunk, do_unlink=True)
    shrink_under(body, [o for o in toned[1:] + plain if not o.name.startswith(HEAD_PARTS + ("Hand", "Finger", "Daumen", "Fuss", "Zehen"))],
                 depth=KOERPER_EIN)
    layer_report(toned + plain)
    damp_bones(arm, ATTACK_DAEMPFEN)
    for pre, k in KNIE_DAEMPFEN.items():
        damp_bones(arm, {"LeftLeg": k, "RightLeg": k}, prefix=pre)
    for pre, k in HUEFT_DAEMPFEN.items():
        damp_bones(arm, {"LeftUpLeg": k, "RightUpLeg": k}, prefix=pre)
    for pre, k in ARM_DAEMPFEN.items():
        damp_bones(arm, {"LeftArm": k, "RightArm": k}, prefix=pre)
    legs_apart(arm)
    keep_arms_clear(arm, cloth=[o for o in toned if o.name.startswith(SCARF_PARTS)])
    if os.environ.get("MUMIE_BEWEGUNG"):                                    # Prüfung in Bewegung (dauert, nur auf Wunsch)
        every = os.environ["MUMIE_BEWEGUNG"] == "alle"                    # „alle“: jedes Bild, sonst Walk/Run jedes fünfte
        motion_report(toned + plain, arm, lambda n, a0, a1: range(a0, a1 + 1, 1 if every or n.startswith("Attack") else 5))
    for o in toned + plain:                                                # doppelte Flächen (Verschmelzen) entfernen
        if o.data.validate():
            print("BEREINIGT", o.name)
    for o in toned + plain:
        o.data.calc_loop_triangles()
        print("TEIL %-22s %5d" % (o.name, len(o.data.loop_triangles)))
    if os.environ.get("MUMIE_TEILE"):                                      # Einzelteile vor dem Zusammenfügen sichern (Prüfung)
        bpy.ops.wm.save_as_mainfile(filepath=os.environ["MUMIE_TEILE"], copy=True)
    g = join_parts(toned, "Mumie")                                         # wie finish_armor, aber weich schattiert:
    bake_tones(g, light_top=0.06, seed=23, ao_dist=0.14)                   # nur Stein und Rautenplatten bleiben eben
    g = join_final(g, plain, "Mumie")
    g.data.use_auto_smooth = False
    bind_tagged(g, arm, "mixamorig:Spine1")
    bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); bpy.context.view_layer.objects.active = g
    bpy.ops.object.vertex_group_limit_total(group_select_mode='ALL', limit=4)   # glTF: höchstens 4 Knochen je Punkt
    bpy.ops.object.vertex_group_normalize_all(group_select_mode='ALL', lock_active=False)
    g.data.calc_loop_triangles()
    print("MUMIE", len(g.data.loop_triangles), "Dreiecke", "ungültig" if g.data.validate(verbose=True) else "gültig")


if __name__ == "__main__":
    run(VAR, OUT)

