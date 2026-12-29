class_name Models
## Fertige 3D-Figuren (CC0 von Quaternius, Quellen in models/QUELLEN.md): welcher Held und
## welcher Gegner welches Modell bekommt, Größe, Animationen. Fehlt ein Modell, bauen Held und
## Gegner ihre einfache Form wie bisher.

const HEROES := {
	# v2: Comic-Modelle (GLB) mit eigener Waffe (WeaponSocket → Weapon → Muzzle) bzw. Mündung am Körper und den
	# Animationen Idle, Shoot (beginnt im Anschlag), Victory; Dusty gebaut mit tools/heroes/build_dusty_jo.py,
	# alle anderen (Meshy H2 und H3) mit tools/heroes/build_hero_v2.py
	"dusty": {"file": "heroes_v2/dusty_jo", "gun": "", "v2": true},   # seit 0.10.14 ebenfalls build_hero_v2.py (Meshy-Revolver)
	"iska": {"file": "heroes_v2/iska", "gun": "", "v2": true},
	"brocken": {"file": "heroes_v2/brocken", "gun": "", "v2": true},
	"volta": {"file": "heroes_v2/volta", "gun": "", "v2": true},
	"kalle": {"file": "heroes_v2/kalle", "gun": "", "v2": true},
	"margot": {"file": "heroes_v2/margot", "gun": "", "v2": true},
	"lynx": {"file": "heroes_v2/lynx", "gun": "", "v2": true},
	"fritzi": {"file": "heroes_v2/fritzi", "gun": "", "v2": true},
	"pip": {"file": "heroes_v2/pip", "gun": "", "v2": true},
	"nova": {"file": "heroes_v2/nova", "gun": "", "v2": true},
	# size: Höhe im Verhältnis zu den Menschen (Rollo ist breit und gedrungen)
	"fuenkchen": {"file": "heroes_v2/fuenkchen", "gun": "", "v2": true, "size": 0.95},
	"rollo": {"file": "heroes_v2/rollo", "gun": "", "v2": true, "size": 0.72},
	# idle: zwischen den Würfen läuft „Idle“ weiter (Lilli schwebt mit Flügelschlag); gebaut mit tools/heroes/fee_premium.py
	# tint: Farbe, mit der das Modell im Kampf abgedunkelt wird (Lillis Weiß überstrahlt sonst im Spiellicht)
	"lilli": {"file": "heroes_v2/lilli", "gun": "", "v2": true, "size": 0.95, "idle": true, "tint": Color(0.72, 0.69, 0.82)},
	# Premium-Helden vom 30.11.2026: tools/heroes/nerd_premium.py (Laptop in der linken Hand) und biker_premium.py (Kette in der rechten Faust)
	"nerd": {"file": "heroes_v2/nerd", "gun": "", "v2": true, "tint": Color(0.7, 0.67, 0.74)},   # heller Hoodie und Haare überstrahlen sonst im Spiellicht
	"biker": {"file": "heroes_v2/biker", "gun": "", "v2": true},
	# Jaspa (06.12.2026): tools/heroes/jaspa_premium.py, Splitterarmbrust im Anschlag, Mündung vor dem eingelegten Stern
	"jaspa": {"file": "heroes_v2/jaspa", "gun": "", "v2": true},
	# Mister Smoking (07.12.2026): tools/heroes/agent_premium.py, Pistole im Anschlag (Knoten „Muzzle“), Uhr am linken
	# Handgelenk (Knoten „Watch“), Bewegung „Watch“ für Laser und Betäubungspfeil
	"agent": {"file": "heroes_v2/agent", "gun": "", "v2": true},
	# Bello (09.12.2026): tools/heroes/fliegerhund_premium.py, ohne Waffe und ohne Schussbewegung. Zwischen dem Bellen
	# läuft „Idle“ (Rotor dreht sich), beim Ausraster „Victory“ (Hüpfen); das Maul sitzt am Kopfknochen (Hero.MOUTH_OFFSET)
	"bello": {"file": "heroes_v2/bello", "gun": "", "v2": true, "idle": true},
}


## Modell-Eintrag eines Helden
static func hero_info(id: String) -> Dictionary:
	return HEROES.get(id, {})


## Länge der Waffe in Körper-Einheiten (der Held ist etwa 1,5 hoch).
const GUN_LENGTH := {"guns/Revolver": 0.42, "guns/AK": 0.78, "guns/RocketLauncher": 0.95,
	"guns/Shotgun": 0.8, "guns/Sniper": 1.05}

## height: Höhe in Gegner-Einheiten (vor VIS_SCALE); walk/attack: Namen der Animationen.
## stride: Tempo, bei dem die Laufbewegung ohne Rutschen passt, in Körperhöhen pro Sekunde (nur neue
## Modelle, gemessen in Blender). Dann läuft die Bewegung so schnell wie der Gegner wirklich ist.
const ENEMIES := {
	# Comic-Schleimling, seit 15.12.2026 Meshy v8 (tools/monsters/build_schleim.py, Vorlage_Raw/Monster_Roh/Modelltests_v8);
	# höher als breit, Höhe so, dass er im Kampf etwa so groß wirkt wie die Figur vom 04.11.2026
	"schleimling": {"file": "enemies_v2/schleimling", "height": 1.05, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.62},
	# Comic-Tentakler (tools/monsters/build_tentakler.py), freigegeben 03.11.2026
	"tentakler": {"file": "enemies_v2/tentakler", "height": 1.2, "walk": "Fly", "attack": "Attack", "lift": 0.45, "v2": true},
	# Comic-Panzerkäfer, seit 15.12.2026 Meshy v8 (tools/monsters/build_v8.py kaefer, sechs Beine); flach und breit,
	# daher geringere Höhe; Schrittlänge 0,075 je 0,8 s bei 0,416 hohem Rohmodell
	"panzerkaefer": {"file": "enemies_v2/panzerkaefer", "height": 0.95, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.23},
	# Comic-Schleimmutter (Boss, tools/monsters/build_schleim.py), freigegeben 04.11.2026; Höhe nach Breite wie oben
	"schleimmutter": {"file": "enemies_v2/schleimmutter", "height": 1.45, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.6},
	# Comic-Krabbler (tools/monsters/build_zweibeiner.py), freigegeben 04.11.2026
	"krabbler": {"file": "enemies_v2/krabbler", "height": 1.45, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.39},
	# Comic-Zombie (tools/monsters/build_zombie.py), freigegeben 03.11.2026
	"zombie": {"file": "enemies_v2/zombie", "height": 1.6, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.68},
	# Comic-Brecher (tools/monsters/build_zweibeiner.py), freigegeben 04.11.2026
	"brecher": {"file": "enemies_v2/brecher", "height": 2.0, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.59},
	# Comic-Zombie-Koloss (Boss, tools/monsters/build_zweibeiner.py), freigegeben 04.11.2026
	"koloss": {"file": "enemies_v2/koloss", "height": 3.0, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.58},
	# Dschungelmond (Level 51–60), Rohmodelle Vorlage_Raw/Monster_Roh/Modelltests_v4, freigegeben 10.11.2026
	# Rankling: tools/monsters/build_schleim.py (Hüpfen wie der Schleimling)
	"rankling": {"file": "enemies_v2/rankling", "height": 0.85, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.62},
	# Blütenschnapper: tools/monsters/build_flieger.py (Flügelschlag, Biss), schwebt wie der Tentakler
	"bluetenschnapper": {"file": "enemies_v2/bluetenschnapper", "height": 0.95, "walk": "Fly", "attack": "Attack", "lift": 0.45, "v2": true},
	# Urwaldriese (Boss): tools/monsters/build_zweibeiner.py mit Meshys Skelett, wie der Zombie-Koloss
	"urwaldriese": {"file": "enemies_v2/urwaldriese", "height": 3.0, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.58},
	# Ozeanwelt (Level 61–70), Rohmodelle Vorlage_Raw/Monster_Roh/Modelltests_v6, freigegeben 11.11.2026
	# Blubberfisch: tools/monsters/build_flieger.py (Seitenflossen schlagen), schwebt wie der Blütenschnapper
	"blubberfisch": {"file": "enemies_v2/blubberfisch", "height": 0.85, "walk": "Fly", "attack": "Attack", "lift": 0.4, "v2": true},
	# Krabbenpanzer: tools/monsters/build_krabbe.py (sechs Beine, zwei Scheren), flach und breit wie der Panzerkäfer
	"krabbenpanzer": {"file": "enemies_v2/krabbenpanzer", "height": 1.15, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.2},
	# Tiefseekrake (Boss): tools/monsters/build_krake.py (acht Fangarme wogen), schwebt
	"tiefseekrake": {"file": "enemies_v2/tiefseekrake", "height": 2.6, "walk": "Fly", "attack": "Attack", "lift": 0.35, "v2": true},
	# Feature-Monster (Meshy, 20.12.2026, Vorlage_Raw/Feature_Monster_v1): eigene Arten, daher mit eigener Datei
	"schneeball_roller": {"file": "enemies_v2/monster/schneeball_roller", "height": 1.0, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.62},
	"giftpfeilschuetze": {"file": "enemies_v2/monster/giftpfeilschuetze", "height": 1.35, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.5},
	"mechaniker_bot": {"file": "enemies_v2/monster/mechaniker_bot", "height": 1.45, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.5},
	"ballonfahrer": {"file": "enemies_v2/monster/ballonfahrer", "height": 1.95, "walk": "Fly", "attack": "Attack", "v2": true, "lift": 0.2},
	"skarabaeus_koenigin": {"file": "enemies_v2/monster/skarabaeus_koenigin", "height": 1.25, "walk": "Walk", "attack": "Attack", "v2": true, "stride": 0.23},
}

## Neue Comic-Gegner zur Prüfung, gebaut, aber noch nicht freigegeben. Aktiv nur mit dem Test-Schalter
## --neue-monster (Prüfbilder: tests/monster_show.gd); nach der Freigabe wandern die Einträge nach ENEMIES.
const ENEMIES_NEU := {}
static var test_new := false


## Daten eines Gegnermodells (mit dem Test-Schalter die neuen, noch nicht freigegebenen). look: Boss je Welt
## (tools/bosse/boss_aufsatz.py, Datei enemies_v2/bosse/<look>.glb): gleiche Animationen, eigene Aufsätze.
static func enemy(kind: String, look := "") -> Dictionary:
	if test_new and ENEMIES_NEU.has(kind):
		return ENEMIES_NEU[kind]
	var d: Dictionary = ENEMIES.get(kind, {})
	if not d.is_empty() and has_look(look):
		d = d.duplicate()
		d["file"] = look_file(look)
		d.merge(LOOK_DATA.get(look, {}), true)
	return d


## Abweichende Maße der Bosse und Monster mit eigenem Körper (Höhe, Schweben, Schrittlänge des Grundmodells).
## Monster: Höhe so, dass der Körper so groß bleibt wie beim Grundmodell (Höhe Grundart × Modellhöhe neu / alt).
const LOOK_DATA := {
	"schleimmutter_krone": {"height": 2.45},
	"zombie_koloss": {"height": 3.45},   # Meshy v9 (15.12.2026): schlanker als der alte Koloss (3,0)
	"frost_yeti": {"height": 2.9, "stride": 0.58},   # Meshy v9 (15.12.2026)
	"gift_kroete": {"height": 2.2},   # Meshy v7 (15.12.2026): mit Pilzen höher als breit, so breit wie die alte Kröte
	"magma_golem": {"height": 3.6},   # Meshy v9 (15.12.2026)
	"kristall_kaefer": {"height": 2.4, "stride": 0.23},
	"nebel_geist": {"height": 2.1, "lift": 0.3},
	"schatten_wesen": {"height": 3.2},
	"kristall_riese": {"height": 3.2},   # Meshy v9 (15.12.2026)
	"frost_schleimling": {"height": 1.13},
	"frost_tentakler": {"height": 1.21},
	"frost_panzerkaefer": {"height": 1.16},
	"lava_krabbler": {"height": 1.51},
	"lava_zombie": {"height": 1.68},
	"lava_brecher": {"height": 2.04},
	"gift_schleimling": {"height": 0.68},
	"gift_zombie": {"height": 1.54},
	"gift_panzerkaefer": {"height": 1.39},
	"kristall_krabbler": {"height": 1.69},
	"kristall_tentakler": {"height": 1.25},
	"kristall_brecher": {"height": 2.18},
	"sand_krabbler": {"height": 1.45},
	"sand_zombie": {"height": 1.6},
	"sand_panzerkaefer": {"height": 1.16},
	"nebel_schleimling": {"height": 0.83, "lift": 0.2},
	"nebel_tentakler": {"height": 1.2},
	"nebel_brecher": {"height": 2.23},
	"schatten_krabbler": {"height": 1.59},
	"schatten_zombie": {"height": 1.73},
	"schatten_brecher": {"height": 2.0},
	"wurm_tentakler": {"height": 1.26},
	"wurm_zombie": {"height": 1.8},
	"wurm_panzerkaefer": {"height": 0.85},
	"ozean_tentakler": {"height": 1.2},
	"quallenflieger": {"height": 1.15, "walk": "Fly", "lift": 0.45},
	"borkenkaefer": {"height": 1.05, "walk": "Walk", "stride": 0.2},
	"ozean_brecher": {"height": 2.16},
	"rosen_schleimling": {"height": 0.6, "lift": 0.15},
	"rosen_zombie": {"height": 1.75},
	"rosen_panzerkaefer": {"height": 0.91},
	"glitzer_krabbler": {"height": 1.65},
	"glitzer_tentakler": {"height": 1.2},
	"glitzer_brecher": {"height": 2.05},
	"sturm_schleimling": {"height": 0.86},
	"sturm_tentakler": {"height": 1.23},
	"sturm_brecher": {"height": 2.25},
	"blitz_krabbler": {"height": 1.68},
	"blitz_zombie": {"height": 1.77},
	"blitz_panzerkaefer": {"height": 1.39},
	"juwelen_schnecke": {"height": 2.45},
	# Schlangen (Vorlagen vom 26.11.2026, noch keiner Welt zugeordnet): als Boss deutlich größer als die Monster der Welt
	"schlangen_koenigin": {"height": 2.75},
	# Schlangennest (tools/monster/schlangennest.py): Schlüpfling etwa so groß wie der Kopf der Königin, Haubenflatterer
	# etwas größer, Schuppenpanzer niedrig und breit
	"nest_schleimling": {"height": 1.39},
	"nest_tentakler": {"height": 1.5},
	"nest_panzerkaefer": {"height": 1.05},
	# Thron der Zauberin (tools/monster/zauberthron.py): Haubenwicht etwa ein Drittel so hoch wie die Zauberin,
	# Zirkelzischer gut halb so hoch, Thronwächter etwas höher und sehr breit
	"thron_krabbler": {"height": 1.3},
	"thron_zombie": {"height": 1.85},
	"thron_brecher": {"height": 1.75},
	# Planeten 13–15 (Welten 25–30, seit 02.12.2026). Dieselbe Figur sitzt je Welt auf einer anderen Gegnerart (Flieger auch
	# als mittlere Bodenart, Boss auch auf der Schleimmutter): Bewegung, Schrittweite und Schweben stehen deshalb hier.
	"mond_geisterlein": {"height": 0.9, "walk": "Walk", "stride": 0.62, "lift": 0.1},
	"mond_flatterer": {"height": 1.3, "walk": "Fly", "lift": 0.45},
	"mond_ritter": {"height": 2.0, "walk": "Walk", "stride": 0.59},
	"mond_geist": {"height": 3.3, "walk": "Walk", "stride": 0.58},
	"tempel_skarabaeus": {"height": 0.8, "walk": "Walk", "stride": 0.23},
	"tempel_maske": {"height": 1.3, "walk": "Fly", "lift": 0.45},
	"tempel_waechter": {"height": 2.0, "walk": "Walk", "stride": 0.59},
	"tempel_koloss": {"height": 3.4, "walk": "Walk", "stride": 0.58},
	"schlund_kugel": {"height": 0.85, "walk": "Walk", "stride": 0.62, "lift": 0.1},
	"schlund_fluegler": {"height": 1.3, "walk": "Fly", "lift": 0.45},
	"schlund_panzer": {"height": 1.15, "walk": "Walk", "stride": 0.23},
	"schlund_waechter": {"height": 3.5, "walk": "Walk", "stride": 0.58},
	# Kinderbosse und neue Monster der Welten 25, 27, 29 (Meshy, 17.12.2026, Vorlage_Raw/Kinderbosse_v1): die Kinderbosse
	# etwa 70 % so groß wie der große Boss ihres Planeten. „glow“: flackerndes Glühen am Knoten „Leuchten“ des Modells
	# (tools/monsters/leuchtknochen.py): Farbe, Radius in Metern.
	"mondgeistchen": {"height": 2.3, "walk": "Walk", "stride": 0.5, "lift": 0.25},
	"kerzenwicht": {"height": 1.0, "walk": "Walk", "stride": 0.45, "glow": [Color(0.45, 1.0, 0.7), 0.16]},
	"mondmotte": {"height": 1.1, "walk": "Fly", "lift": 0.5},
	"wasserspeier": {"height": 1.8, "walk": "Walk", "stride": 0.55},
	"tempelkoloesschen": {"height": 2.4, "walk": "Walk", "stride": 0.5},
	"goldmuenzling": {"height": 0.95, "walk": "Walk", "stride": 0.45},
	"sphinxkaetzchen": {"height": 1.25, "walk": "Walk", "stride": 0.5},
	"fackelwaechter": {"height": 1.9, "walk": "Walk", "stride": 0.55, "glow": [Color(1.0, 0.6, 0.15), 0.2]},
	"schlundwaechterchen": {"height": 2.45, "walk": "Walk", "stride": 0.5},
	"kometling": {"height": 0.95, "walk": "Fly", "lift": 0.45, "glow": [Color(0.5, 0.95, 1.0), 0.2]},
	"truemmerkrabbe": {"height": 1.15, "walk": "Walk", "stride": 0.25},
	"sternenstaub_golem": {"height": 2.0, "walk": "Walk", "stride": 0.55},
	"schlangen_zauberin": {"height": 3.35},
	"edelstein_golem": {"height": 3.6},
	"sturm_wolke": {"height": 2.85, "lift": 0.5},
	"donner_riese": {"height": 3.4},
	"schrott_krabbler": {"height": 1.45},
	"schrott_zombie": {"height": 1.6},
	"schrott_brecher": {"height": 2.0},
	"schrott_koloss": {"height": 3.2},
	"robo_schleimling": {"height": 0.76},
	"robo_tentakler": {"height": 1.2},
	"robo_panzerkaefer": {"height": 1.11},
	"fabrik_mutter": {"height": 2.6},
	"himmel_krabbler": {"height": 1.55},
	"himmel_tentakler": {"height": 1.2},
	"himmel_brecher": {"height": 2.24},
	"greifen_waechter": {"height": 3.6},
	"turm_schleimling": {"height": 1.0, "lift": 0.12},
	"turm_zombie": {"height": 1.77},
	"turm_panzerkaefer": {"height": 1.54},
	"wolken_eule": {"height": 2.4},   # Meshy v9 (15.12.2026)
	"pilz_schleimling": {"height": 1.0},
	"pilz_tentakler": {"height": 1.2},
	"pilz_panzerkaefer": {"height": 1.36},
	"pilz_koenigin": {"height": 3.0},
	"sporen_krabbler": {"height": 1.58},
	"sporen_zombie": {"height": 1.7},
	"sporen_brecher": {"height": 2.16},
	"pilz_riese": {"height": 4.0},   # Meshy v7 (15.12.2026): Körper unter dem breiten Hut, so groß wie der alte Riese
}


## Gibt es für diesen Boss oder dieses Monster ein eigenes Modell? Dann trägt es seine eigenen Farben (keine Weltfärbung).
static func has_look(look: String) -> bool:
	return look_file(look) != ""


## Datei des eigenen Modells (Bosse: enemies_v2/bosse/, Monster je Welt: enemies_v2/monster/), leer = keins
static func look_file(look: String) -> String:
	if look == "":
		return ""
	for dir in ["bosse", "monster"]:
		if ResourceLoader.exists("res://models/enemies_v2/%s/%s.glb" % [dir, look]):
			return "enemies_v2/%s/%s" % [dir, look]
	return ""


static var _scenes := {}
static var _heights := {}
static var _widths := {}   # Breite (größere von x/z) je Höhe 1, gemessen wie die Höhe


static func _scene(file: String) -> PackedScene:
	if not _scenes.has(file):
		var path := scene_path(file)
		_scenes[file] = load(path) if path != "" else null
	return _scenes[file]


## Pfad der Modelldatei, leer = gibt es nicht
static func scene_path(file: String) -> String:
	for ext in ["gltf", "glb"]:
		var path := "res://models/%s.%s" % [file, ext]
		if ResourceLoader.exists(path):
			return path
	return ""


static func is_loaded(file: String) -> bool:
	return _scenes.has(file)


## Im Hintergrund geladenes Modell übernehmen (BattleWarm)
static func put_scene(file: String, scene: PackedScene) -> void:
	if not _scenes.has(file):
		_scenes[file] = scene


## Neues Comic-Modell (eigene Waffe, Animationen Idle/Shoot/Victory)
static func is_v2(id: String) -> bool:
	return bool(hero_info(id).get("v2", false)) and has_hero(id)


static func has_hero(id: String) -> bool:
	return not hero_info(id).is_empty() and _scene(hero_info(id)["file"]) != null


static func has_enemy(kind: String) -> bool:
	return not enemy(kind).is_empty() and _scene(enemy(kind)["file"]) != null


## Modell anlegen und auf die gewünschte Höhe bringen. Blickrichtung: -Z (wie das Spiel).
static func make(file: String, height: float, face_minus_z := true) -> Node3D:
	var s := _scene(file)
	if s == null:
		return null
	var n: Node3D = s.instantiate()
	if not _heights.has(file):
		var acc := [null]
		_measure(n, Transform3D.IDENTITY, acc)
		_heights[file] = (acc[0] as AABB).size.y if acc[0] != null else 1.0
		var box: AABB = acc[0] if acc[0] != null else AABB(Vector3.ZERO, Vector3.ONE)
		_widths[file] = maxf(box.size.x, box.size.z) / maxf(0.01, box.size.y)
	var holder := Node3D.new()
	holder.add_child(n)
	n.scale = Vector3.ONE * (height / maxf(0.01, float(_heights[file])))
	if face_minus_z:
		n.rotation.y = PI
	holder.set_meta("model_scale", n.scale.x)
	_loop_all(n)
	return holder


## Halbe Breite eines Gegnermodells in Gegner-Einheiten (vor VIS_SCALE), nach make() bekannt
static func half_width(file: String, height: float) -> float:
	return 0.5 * height * float(_widths.get(file, 1.0))


## Länge der Waffe entlang X messen und Waffe so drehen, dass der Lauf nach -Z zeigt.
static func make_gun(file: String) -> Node3D:
	var s := _scene(file)
	if s == null:
		return null
	var n: Node3D = s.instantiate()
	var acc := [null]
	_measure(n, Transform3D.IDENTITY, acc)
	var a: AABB = acc[0]
	var holder := Node3D.new()
	holder.add_child(n)
	n.scale = Vector3.ONE * (float(GUN_LENGTH.get(file, 0.6)) / maxf(0.01, a.size.x))
	# Lauf liegt bei -X: um Y drehen, damit -X zu -Z wird
	n.rotation.y = -PI * 0.5
	holder.set_meta("front", float(GUN_LENGTH.get(file, 0.6)) * (-a.position.x / a.size.x))
	return holder


## Eine Materialfarbe des Modells ersetzen (z. B. „Skin“, das bei den Figuren nur ein
## dunkler Platzhalter ist). Nur dieses Modell ändert sich, die Vorlage bleibt.
static func recolor(model: Node, material_name: String, color: Color) -> void:
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		for i in mesh.get_surface_count():
			var mat := mesh.surface_get_material(i)
			if mat and mat.resource_name == material_name and mat is StandardMaterial3D:
				var m: StandardMaterial3D = mat.duplicate()
				m.albedo_color = color
				(mi as MeshInstance3D).set_surface_override_material(i, m)


## Alle Farben eines Modells mit einer Weltfarbe multiplizieren (z. B. Frost = bläulich).
## Eingefärbte Materialien werden geteilt, damit nicht jeder Gegner eigene braucht.
static var _tinted := {}


static func tint_all(model: Node, tint: Color) -> void:
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		for i in m3.mesh.get_surface_count():
			var base := m3.get_surface_override_material(i)
			if base == null:
				base = m3.mesh.surface_get_material(i)
			if not (base is StandardMaterial3D):
				continue
			# Schlüssel aus Aussehen statt Objekt: umgefärbte Haut (Zombies) teilt sich so ein Material
			var sm := base as StandardMaterial3D
			var tex_id := sm.albedo_texture.get_instance_id() if sm.albedo_texture else 0
			var key := "%s|%s|%d|%s" % [sm.resource_name, sm.albedo_color.to_html(), tex_id, tint.to_html()]
			if not _tinted.has(key):
				var m: StandardMaterial3D = base.duplicate()
				m.albedo_color = (base as StandardMaterial3D).albedo_color * tint
				_tinted[key] = m
			m3.set_surface_override_material(i, _tinted[key])


static func player(model: Node) -> AnimationPlayer:
	var list := model.find_children("*", "AnimationPlayer", true, false)
	return list[0] if not list.is_empty() else null


static func skeleton(model: Node) -> Skeleton3D:
	var list := model.find_children("*", "Skeleton3D", true, false)
	return list[0] if not list.is_empty() else null


## Weiße/eisblaue Überlagerung für Treffer und Frost auf alle Teile des Modells legen.
## Flackerndes Glühen am Knoten „Leuchten“ (Flamme, Fackel, Schweif): ein heller Kern und ein weicher Schein,
## die mit der Bewegung des Knochens mitgehen. spec = [Farbe, Radius in Metern].
static func add_glow(model: Node3D, spec: Array) -> void:
	var sk := _find_skeleton(model)
	if sk == null or sk.find_bone("Leuchten") < 0:
		return
	var att := BoneAttachment3D.new()
	att.bone_name = "Leuchten"
	sk.add_child(att)
	# Maßstab bis zum Modell zurückrechnen, damit der Radius in Metern stimmt
	var sc := 1.0
	var n: Node = sk
	while n != null and n != model:
		if n is Node3D:
			sc *= (n as Node3D).scale.x
		n = n.get_parent()
	var col: Color = spec[0]
	var r: float = float(spec[1]) / maxf(0.0001, sc)
	var glow := Node3D.new()
	att.add_child(glow)
	glow.add_child(Fx.sphere(r * 0.45, Fx.glow_mat(col.lightened(0.55), 0.95), 10, 6))
	glow.add_child(Fx.sphere(r, Fx.glow_mat(col, 0.35), 12, 6))
	var tw := glow.create_tween().set_loops()
	tw.tween_property(glow, "scale", Vector3.ONE * 1.18, 0.11)
	tw.tween_property(glow, "scale", Vector3.ONE * 0.9, 0.09)
	tw.tween_property(glow, "scale", Vector3.ONE * 1.06, 0.13)
	tw.tween_property(glow, "scale", Vector3.ONE * 0.95, 0.1)


static func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var f := _find_skeleton(c)
		if f != null:
			return f
	return null


static func add_overlay(model: Node) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(0, 0, 0, 0)
	return m


## Überlagerung ein- oder ausschalten (aus = kein zusätzlicher Zeichendurchgang).
static func set_overlay(model: Node, m: Material) -> void:
	# Ohne Fenster (automatische Tests) gibt es nichts zu sehen; der Ersatz-Renderer meldet dort
	# beim Abschalten der Überlagerung sonst Fehler.
	if DisplayServer.get_name() == "headless":
		return
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_overlay = m


static func _loop_all(model: Node) -> void:
	var ap := player(model)
	if ap == null:
		return
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		for a in lib.get_animation_list():
			var anim := lib.get_animation(a)
			if a in ["Death", "Jump", "PickUp", "SitDown", "StandUp", "Roll", "Jump_Land"]:
				anim.loop_mode = Animation.LOOP_NONE
			else:
				anim.loop_mode = Animation.LOOP_LINEAR


static func _measure(n: Node, xf: Transform3D, acc: Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		var a: AABB = t * (n as MeshInstance3D).get_aabb()
		acc[0] = a if acc[0] == null else (acc[0] as AABB).merge(a)
	for c in n.get_children():
		_measure(c, t, acc)
