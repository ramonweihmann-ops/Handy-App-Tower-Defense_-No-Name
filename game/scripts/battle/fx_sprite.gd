class_name FxSprite
extends MeshInstance3D
## Kampfeffekte als Bildfolgen (game/fx/<name>.webp + .json, aus Vorlage_Raw/Effekte_ChatGPT_v1 und v2, übernommen
## mit tools/effekte/import_chatgpt.py). Ein Effekt ist ein Viereck, das zur Kamera zeigt (shaders/fx_sprite.gdshader);
## gerichtete Effekte drehen sich in Schussrichtung, Strahlen strecken sich zwischen zwei Punkten.
## Größe in Weltmaß (1 Einheit ≈ 1 m, die Brücke ist gut 9 breit), Vorgabe aus der JSON („groesse_m“).
##
## FxSprite.play(battle, "brocken_explosion", pos)                       – einmal abspielen, dann weg
## FxSprite.play(battle, "lynx_muendung", pos, {"dir": d, "speed": 2.5})  – gerichtet, schneller
## FxSprite.beam(battle, "volta_geschoss", a, b, 0.35)                   – Strahl von a nach b für 0,35 s
## FxSprite.attach(node, "iska_geschoss", {"dir": d})                     – läuft als Schleife mit dem Knoten mit

const DIR := "res://fx/"
## Höchstzahl gleichzeitiger Effekte: was darüber hinausgeht, wird nicht mehr gezeigt (Dauerfeuer). Ausgenommen sind
## wichtige Effekte (Option „wichtig“ oder FxSprite.wichtig = true während des Aufrufs): Raumjäger, Bomben und
## Explosionen des Luftschlags. Sie zählen mit, werden aber nie verworfen (Fehlerbericht 20.12.2026: in großen Kämpfen
## kam vom Luftschlag nur ein Jäger, weil das Limit voll war).
const MAX_LIVE := 90
## Alle Effekte so viel größer als „groesse_m“ (Figuren stehen im Kampf vergrößert: Helden ×2, Gegner ×1,45);
## bewusst etwas kleiner als die Figuren es verlangen würden, damit die Gegner sichtbar bleiben
const SCALE := 1.2
## Effekte abgeschwächt: leicht durchsichtig (außer festen Dingen wie den Raumjägern, Option „solid“, und den
## gemalten Schusseffekten der Champions mit „v2“ oder „deckend“ in der JSON, die voll decken sollen; entschieden 18.11.)
const ALPHA := 0.8

static var enabled := true
## Labor (Schalter --fx-labor, aus): die gemalten Explosionen aus Vorlage_Raw/Effekte_ChatGPT_v2 statt der heutigen
## zeigen, nur zum Vergleichen (game/fx_labor/, nicht in der App; tools/effekte/labor_v2.py). Spielwerte bleiben gleich.
const LABOR_DIR := "res://fx_labor/"
const LABOR := ["brocken_explosion", "luftangriff_explosionsreihe", "rollo_einschlag"]
static var labor := false
static var _info := {}
static var _mats := {}
static var _mesh: QuadMesh
static var _live := 0
## true, solange wichtige Effekte entstehen (z. B. die Explosionen des Luftschlags über Battle.explode)
static var wichtig := false
## Messwerte für Tests: höchste Zahl gleichzeitiger Effekte und verworfene Effekte (je Name)
static var peak := 0
static var dropped := {}

var fx_name := ""
var frames := 16
var fps := 24.0
var loop := false
var speed := 1.0
var life := -1.0          # Sekunden; −1 = einmal durch alle Bilder
var fade := 0.12          # Ausblenden am Ende (Sekunden)
var base_alpha := 1.0
var _t := 0.0
var _counted := false


static func has(name: String) -> bool:
	return enabled and not info(name).is_empty()


static func _dir(name: String) -> String:
	return LABOR_DIR if labor and name in LABOR else DIR


static func info(name: String) -> Dictionary:
	if not _info.has(name):
		var path := _dir(name) + name + ".json"
		var d = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_info[name] = d if d is Dictionary and ResourceLoader.exists(_dir(name) + name + ".webp") else {}
	return _info[name]


static func _material(name: String) -> ShaderMaterial:
	if not _mats.has(name):
		var d := info(name)
		var m := ShaderMaterial.new()
		m.shader = preload("res://shaders/fx_sprite.gdshader")
		m.set_shader_parameter("tex", load(_dir(name) + name + ".webp"))
		m.set_shader_parameter("grid", Vector2(float(d.get("cols", 1)), float(d.get("rows", 1))))
		var a: Array = d.get("anker", [0.5, 0.5])
		m.set_shader_parameter("anchor", Vector2(float(a[0]), float(a[1])))
		m.set_shader_parameter("inset", 0.5 / maxf(1.0, float(d.get("frame_px", 128))))
		m.render_priority = Fx.OVER_WALL   # Schüsse, Einschläge und Mündungsfeuer liegen über der Mauer
		_mats[name] = m
	return _mats[name]


## Alle Bildfolgen vorab laden (beim Kampfstart), damit der erste Schuss nicht hakt
static func preload_all() -> void:
	if not enabled:
		return
	for f in ResourceLoader.list_directory(DIR):
		if f.ends_with(".json"):
			var n := f.trim_suffix(".json")
			if not info(n).is_empty():
				_material(n)


static func _make(name: String, opts: Dictionary) -> FxSprite:
	if not has(name):
		return null
	if _live >= MAX_LIVE and not (wichtig or bool(opts.get("wichtig", false))):
		dropped[name] = int(dropped.get(name, 0)) + 1
		return null
	if _mesh == null:
		_mesh = QuadMesh.new()
		_mesh.size = Vector2.ONE
	var d := info(name)
	var s := FxSprite.new()
	s.fx_name = name
	s.mesh = _mesh
	s.material_override = _material(name)
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.frames = int(opts.get("frames", d.get("frames", 1)))
	s.fps = float(d.get("fps", 24))
	s.loop = bool(opts.get("loop", d.get("loop", false)))
	s.speed = float(opts.get("speed", 1.0))
	s.life = float(opts.get("life", -1.0))
	s.fade = float(opts.get("fade", 0.12))
	var w := float(opts.get("width", float(d.get("groesse_m", 1.0)) * float(opts.get("scale", 1.0)))) * SCALE
	var l := float(opts.get("length", w))
	s.set_instance_shader_parameter("size", Vector2(w, l))
	# Das Viereck ist nur 1 × 1 groß und wird erst im Shader auf w × l gestreckt: Für die Sichtprüfung der Kamera so
	# groß machen wie gezeichnet, sonst verschwinden große Effekte am Bildrand, solange ihre Mitte außerhalb liegt
	s.extra_cull_margin = maxf(w, l)
	s.set_instance_shader_parameter("dir", opts.get("dir", Vector3.ZERO))
	s.set_instance_shader_parameter("frame", 0.0)
	# Gemalte Schusseffekte (v2 oder „deckend“ in der JSON, z. B. Voltas Blitz) voll deckend, alle anderen leicht gedämpft
	var full: bool = opts.get("solid", false) or bool(d.get("v2", false)) or bool(d.get("deckend", false))
	s.base_alpha = float(opts.get("alpha", 1.0)) * (1.0 if full else ALPHA)
	s.set_instance_shader_parameter("alpha", s.base_alpha)
	# Strahlen werden in die Tiefe verkürzt; fliegende Geschosse nicht (sonst nur ein Punkt bei flacher Kamera)
	s.set_instance_shader_parameter("stretch", 1.0 if opts.get("stretch", opts.has("length")) else 0.0)
	s.sorting_offset = float(opts.get("sort", 0.0))
	_live += 1
	peak = maxi(peak, _live)
	s._counted = true
	return s


## Flächentreffer (Brocken-Explosion, Novas Schwerkraftimpuls; Vorlage_Raw/Explosionen_v2): Abspielwerte aus der JSON.
## Kachel = Radius × „kachel_je_radius“ (Meter), begrenzt auf „kachel_min_m“…„kachel_max_m“, damit große Radien die
## Gegner nicht zudecken; „tempo“ und „ausblenden_s“ wie freigegeben. Ohne diese Angaben (alte Bildfolgen) gelten die
## übergebenen Ersatzwerte. Spielwerte (Schaden, Radius) sind davon nicht betroffen.
static func area_opts(name: String, radius: float, fallback_width: float, fallback_speed: float) -> Dictionary:
	var d := info(name)
	if not d.has("kachel_je_radius"):
		return {"width": fallback_width, "speed": fallback_speed}
	var tile := clampf(radius * float(d["kachel_je_radius"]), float(d.get("kachel_min_m", 0.5)), float(d.get("kachel_max_m", 10.0)))
	return {"width": tile / SCALE, "speed": float(d.get("tempo", 1.0)), "fade": float(d.get("ausblenden_s", 0.12))}


## Einmal abspielen an pos (Weltkoordinaten)
static func play(parent: Node, name: String, pos: Vector3, opts := {}) -> FxSprite:
	var s := _make(name, opts)
	if s == null:
		return null
	parent.add_child(s)
	s.global_position = pos
	return s


## Strahl von a nach b (gestreckt), steht life Sekunden
static func beam(parent: Node, name: String, a: Vector3, b: Vector3, life_s: float, width := -1.0, alpha := 0.8) -> FxSprite:
	var d := info(name)
	if d.is_empty():
		return null
	var anchor: Array = d.get("anker", [0.5, 0.5])
	var len := a.distance_to(b)
	var w := (width if width > 0.0 else float(d.get("groesse_m", 1.0)) * 0.35) / SCALE
	# Anker unten (0,75): Ursprung bei a; Anker in der Mitte: Ursprung in der Mitte zwischen a und b
	var at := a if float(anchor[1]) > 0.6 else a.lerp(b, 0.5)
	var l := len / maxf(0.25, float(anchor[1])) if float(anchor[1]) > 0.6 else len
	return play(parent, name, at, {"dir": b - a, "width": w, "length": l, "loop": true, "life": life_s, "fade": minf(0.1, life_s * 0.4), "alpha": alpha})


## Linie von a nach b, die auf dem Bildschirm genau an beiden Punkten endet (Durchschuss): beide Enden werden entlang
## des Sehstrahls auf die Tiefe der Mitte geschoben, das Viereck liegt dann flach vor der Kamera, ohne Verkürzung.
## Ohne Kamera wie play() mit Verkürzung. opts wie bei play(), "width" in Weltmaß ohne SCALE.
static func span(parent: Node, name: String, a: Vector3, b: Vector3, opts := {}) -> FxSprite:
	var d := info(name)
	if d.is_empty():
		return null
	var o := opts.duplicate()
	var f := float(d.get("laenge_faktor", 1.0))
	var cam := parent.get_viewport().get_camera_3d() if parent.is_inside_tree() else null
	if cam == null or cam.projection != Camera3D.PROJECTION_PERSPECTIVE:
		o.merge({"dir": b - a, "length": a.distance_to(b) * f}, true)
		return play(parent, name, a.lerp(b, 0.5), o)
	var eye := cam.global_position
	var fwd := -cam.global_basis.z
	var m := a.lerp(b, 0.5)
	var dm := maxf(0.05, (m - eye).dot(fwd))
	var a2 := eye + (a - eye) * (dm / maxf(0.05, (a - eye).dot(fwd)))
	var b2 := eye + (b - eye) * (dm / maxf(0.05, (b - eye).dot(fwd)))
	o.merge({"dir": b2 - a2, "length": a2.distance_to(b2) * f, "stretch": false}, true)
	return play(parent, name, a2.lerp(b2, 0.5), o)


## Als Schleife an einen Knoten hängen (Geschoss); verschwindet mit ihm
static func attach(node: Node3D, name: String, opts := {}) -> FxSprite:
	var o := opts.duplicate()
	o["loop"] = true
	var s := _make(name, o)
	if s == null:
		return null
	node.add_child(s)
	return s


func set_dir(d: Vector3) -> void:
	set_instance_shader_parameter("dir", d)


func _exit_tree() -> void:
	if _counted:
		_counted = false
		_live -= 1


func _process(delta: float) -> void:
	_t += delta * speed
	var f := _t * fps
	var total := float(frames) / fps
	if loop:
		f = fmod(f, float(frames))
	else:
		f = minf(f, float(frames - 1))
	set_instance_shader_parameter("frame", floorf(f))
	var end := (life * speed) if life > 0.0 else total
	if not loop or life > 0.0:
		var left := end - _t
		if left <= fade * speed:
			set_instance_shader_parameter("alpha", base_alpha * clampf(left / maxf(0.001, fade * speed), 0.0, 1.0))
		if _t >= end:
			queue_free()
