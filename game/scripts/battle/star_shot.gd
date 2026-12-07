class_name StarShot
extends Node3D
## Jaspas Sternensplitter (freigegebenes Mockup vom 06.12.2026, Stand 4): ein vierzackiger Kristallstern in kräftigem
## Cyan mit dunkler Kante und goldener Mitte, 0,55 Felder breit. Er fliegt zum Gegner, trifft und springt von dort im
## Bogen zum nächsten Gegner weiter (Sprung mit 60 % des Schadens, Reichweite 3 Felder). Nie zweimal nacheinander
## derselbe Gegner; solange es neue Gegner in Reichweite gibt, nimmt er die, sonst springt er zu einem früheren zurück.
## Hinter ihm eine kurze, feste Spur in Cyan, kein Glitzer. Am Treffer ein kleiner Stern (0,43 Felder) und zwei Scherben.
## Das Prachtstück (Superfähigkeit) ist derselbe Stern in groß: Er fliegt im hohen Bogen und zerspringt am Boden.

## Flug zum ersten Gegner (Meter je Sekunde), wie die Kugeln der anderen Champions
const SPEED := 32.0
## halbe Breite des Sterns in Feldern
const RADIUS := 0.275
## Farben je Art: Fläche, dunkle Kante, Spur. „eis“ = Symbiose Polarstern, „blitz“ = Symbiose Funkensprung
const KIND := {
	"norm": [Color("#1fb4ee"), Color("#0e4f7a"), Color("#2fc0f2")],
	"eis": [Color("#e6fbff"), Color("#2a6fc4"), Color("#bfeaff")],
	"blitz": [Color("#1fb4ee"), Color("#4a32b8"), Color("#8a6cf5")],
}
## Scharfe Kanten: mit jedem Sprung ein Stück mehr Rosa und 13 % größer
const ROSE := Color("#f080ad")
## Breite des Sterns am Treffer in Feldern (erster Treffer, Sprung), halb so groß wie im ersten Entwurf
const HIT_FIRST := 0.425
const HIT_JUMP := 0.35
## Sternenwirbel: Dauer einer Runde durch Novas Schwerkraftfeld
const ORBIT_T := 0.55
## Länge der Spur in Sekunden (Flug, Sprung)
const TRAIL_FLIGHT := 0.14
const TRAIL_JUMP := 0.2
const TRAIL_PARTS := 4

var battle: Battle
var target: Enemy
var dmg := 0.0
var crit := false
var ammo_type := "normal"
## Sprünge, die der Splitter noch machen darf
var jumps := 1
## Anteil des Schadens bei jedem Sprung
var share := 0.6
## Reichweite eines Sprungs in Feldern
var reach := 3.0
## Scharfe Kanten: Zuwachs je Sprung (0,1 = +10 %), 0 = ohne
var sharp := 0.0
## Polarstern: getroffene Gegner so viel langsamer, so lange
var slow := 0.0
var slow_t := 0.0
## Sternenwirbel: kreist im Schwerkraftfeld eine Runde
var orbit := false
var kind := "norm"
var size := 1.0
## Sprünge, die schon hinter ihm liegen (die Splitter des Prachtstücks starten mit 1: sie treffen wie ein Sprung)
var jumped := 0
## Prachtstück: zerspringt am Ziel; fn(Mitte am Boden)
var big := false
var on_blast := Callable()

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _cur := Vector3.ZERO
var _u := 0.0
var _dur := 0.2
var _arc := 0.0
var _hit: Array[int] = []
var _ph := 0.0
var _t := 0.0
var _body: Node3D
var _tilt: Node3D
var _spin: Node3D
var _face: MeshInstance3D
var _own_mat: StandardMaterial3D
var _orbit := {}
var _orbited := false
var _dying := false
var _trail: Array[MeshInstance3D] = []
var _path: Array = []   # [Zeit, Ort] der letzten Augenblicke

static var _mats := {}


# --- Formen und Materialien (je einmal für alle Splitter) ---------------------------------

static func _star_mesh() -> Mesh:
	return Fx.shared_mesh("jaspa_stern", func() -> Mesh:
		# flache Doppelpyramide über einem vierzackigen Stern: klare Facetten
		var ring: Array[Vector3] = []
		for k in 8:
			var a := k * PI / 4.0
			var r := 0.4 if k % 2 == 1 else 1.0
			ring.append(Vector3(cos(a) * r, sin(a) * r, 0))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 8:
			var p := ring[k]
			var n := ring[(k + 1) % 8]
			for v in [Vector3(0, 0, 0.34), n, p, Vector3(0, 0, -0.34), p, n]:
				st.add_vertex(v)
		st.generate_normals()
		return st.commit())


static func _shard_mesh() -> Mesh:
	return Fx.shared_mesh("jaspa_scherbe", func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var top := Vector3(0, 1, 0)
		var bottom := Vector3(0, -1, 0)
		var side: Array[Vector3] = [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 0, -1)]
		for k in 4:
			var a := side[k]
			var b := side[(k + 1) % 4]
			for v in [top, a, b, bottom, b, a]:
				st.add_vertex(v)
		st.generate_normals()
		return st.commit())


static func _quad_mesh() -> Mesh:
	return Fx.shared_mesh("jaspa_bild", func() -> Mesh:
		var m := QuadMesh.new()
		m.size = Vector2.ONE
		return m)


## Kristallfläche: beleuchtet, damit die Facetten zu sehen sind, und leicht selbstleuchtend, damit das Cyan kräftig bleibt
static func _face_mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 0.32
	m.roughness = 1.0
	m.metallic_specular = 0.0
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = Fx.OVER_WALL + 1
	return m


static func _mat(key: String, make: Callable) -> StandardMaterial3D:
	if not _mats.has(key):
		_mats[key] = make.call()
	return _mats[key]


static func _shared_face(kind_: String) -> StandardMaterial3D:
	return _mat("face:" + kind_, func() -> StandardMaterial3D: return _face_mat(KIND[kind_][0]))


static func _plain(key: String, color: Color, priority: int, back := false) -> StandardMaterial3D:
	return _mat(key, func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = color
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = priority
		if back:
			m.cull_mode = BaseMaterial3D.CULL_FRONT
		return m)


static func _gold() -> StandardMaterial3D:
	return _mat("gold", func() -> StandardMaterial3D:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("#e6a83d")
		m.emission_enabled = true
		m.emission = Color("#7a4a10")
		m.roughness = 1.0
		m.metallic_specular = 0.0
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.render_priority = Fx.OVER_WALL + 2
		return m)


## Flaches Bild (Stern am Treffer, Zackenring), jedes mit eigenem Material, weil es einzeln verblasst
static func _picture(path: String, billboard: bool) -> MeshInstance3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.render_priority = Fx.OVER_WALL + 3
	if billboard:
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.no_depth_test = true
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
	else:
		m.albedo_color = KIND["norm"][2]
	return Fx.inst(_quad_mesh(), m)


# --- Effekte ------------------------------------------------------------------------

## Stern am Treffer: wächst kurz auf die Breite w (Felder) und verblasst
static func flash(parent: Node, at: Vector3, w: float) -> void:
	var q := _picture("res://fx/jaspa_treffer.png", true)
	parent.add_child(q)
	q.global_position = at
	var m := q.material_override as StandardMaterial3D
	var tw := q.create_tween()
	tw.tween_method(func(u: float) -> void:
		var e := 1.0 - (1.0 - u) * (1.0 - u)
		q.scale = Vector3.ONE * w * (0.55 + 0.45 * e)
		m.albedo_color.a = 1.0 - u * u * u, 0.0, 1.0, 0.14)
	tw.tween_callback(q.queue_free)


## Kleine Kristallscherben fliegen vom Treffer weg und fallen
static func shards(parent: Node, at: Vector3, n: int, kind_: String, power: float) -> void:
	var s := Shards.new()
	parent.add_child(s)
	s.global_position = at
	s.start(n, _shared_face(kind_), power)


## Treffer: Stern und Scherben
static func hit_fx(parent: Node, at: Vector3, w: float, n: int, kind_: String, power: float) -> void:
	flash(parent, at, w)
	shards(parent, at, n, kind_, power)


## Das Prachtstück zerspringt: großer Stern, acht Scherben und ein Zackenring am Boden (2,6 Felder breit)
static func blast_fx(parent: Node, center: Vector3) -> void:
	var p := center + Vector3(0, 0.5, 0)
	flash(parent, p, 1.8)
	shards(parent, p, 8, "norm", 1.5)
	var ring := _picture("res://fx/jaspa_ring.png", false)
	parent.add_child(ring)
	ring.rotation.x = -PI * 0.5
	ring.global_position = center + Vector3(0, 0.05, 0)
	var m := ring.material_override as StandardMaterial3D
	var tw := ring.create_tween()
	tw.tween_method(func(u: float) -> void:
		var e := 1.0 - (1.0 - u) * (1.0 - u)
		var w := 2.6 * (0.3 + 0.7 * e)
		ring.scale = Vector3(w, w, 1.0)
		ring.rotation.y = 0.4 * u
		m.albedo_color.a = 1.0 - u * u * u, 0.0, 1.0, 0.4)
	tw.tween_callback(ring.queue_free)


class Shards:
	extends Node3D
	const LIFE := 0.42
	var _parts: Array = []
	var _t := 0.0

	func start(n: int, material: Material, power: float) -> void:
		var rng := Fx.vis_rng
		for i in n:
			var m := Fx.inst(StarShot._shard_mesh(), material)
			var size := Vector3(rng.randf_range(0.035, 0.055), rng.randf_range(0.1, 0.15), 0.035)
			m.scale = size
			m.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
			add_child(m)
			var a := float(i) / float(n) * TAU + rng.randf() * 0.6
			var sp := rng.randf_range(1.6, 3.0) * power
			_parts.append([m, Vector3(cos(a) * sp, 1.6 + rng.randf() * 1.6 * power, sin(a) * sp), rng.randf_range(8.0, 18.0), size])

	func _process(delta: float) -> void:
		_t += delta
		var u := minf(1.0, _t / LIFE)
		for p in _parts:
			var m: MeshInstance3D = p[0]
			var v: Vector3 = p[1]
			v.y -= 7.0 * delta
			p[1] = v
			m.position += v * delta
			m.rotation.x += float(p[2]) * delta
			m.rotation.z += float(p[2]) * 0.7 * delta
			m.scale = (p[3] as Vector3) * maxf(0.02, 1.0 - u * u)
		if u >= 1.0:
			queue_free()


# --- Flug ---------------------------------------------------------------------------

## opts: "arc" (Höhe des Bogens), "dur" (Flugdauer), sonst fliegt der Splitter gerade mit SPEED
func launch(battle_: Battle, from: Vector3, target_: Enemy, opts := {}) -> void:
	battle = battle_
	target = target_
	_from = from
	_cur = from
	_to = target.aim_point()
	_arc = float(opts.get("arc", 0.0))
	_dur = float(opts.get("dur", maxf(0.12, _from.distance_to(_to) / SPEED)))
	_ph = Fx.vis_rng.randf() * TAU
	global_position = from
	_build()


func _build() -> void:
	var cols: Array = KIND.get(kind, KIND["norm"])
	_body = Node3D.new()
	add_child(_body)
	_tilt = Node3D.new()
	_body.add_child(_tilt)
	_spin = Node3D.new()
	_tilt.add_child(_spin)
	var edge := Fx.inst(_star_mesh(), _plain("edge:" + kind, cols[1], Fx.OVER_WALL, true))
	edge.scale = Vector3(1.2, 1.2, 1.5)
	_spin.add_child(edge)
	_face = Fx.inst(_star_mesh(), _shared_face(kind))
	_spin.add_child(_face)
	var mid := Fx.inst(Fx.unit_sphere(), _gold())
	mid.scale = Vector3(0.26, 0.26, 0.39)
	_spin.add_child(mid)
	_body.scale = Vector3.ONE * RADIUS * size
	# Spur: wenige feste Stäbe, die dem Splitter folgen und nach hinten dünner werden
	var tm := _plain("trail:" + kind, cols[2], Fx.OVER_WALL)
	for i in TRAIL_PARTS:
		var seg := Fx.inst(Fx.unit_box(), tm)
		seg.top_level = true
		seg.visible = false
		add_child(seg)
		_trail.append(seg)


func _process(delta: float) -> void:
	if battle == null:
		queue_free()
		return
	_t += delta
	if _dying:
		_draw_trail()
		if _path.is_empty() or _t - float(_path[_path.size() - 1][0]) > TRAIL_JUMP:
			queue_free()
		return
	if not _orbit.is_empty():
		_step_orbit(delta)
	else:
		_u = minf(1.0, _u + delta / _dur)
		if is_instance_valid(target) and target.alive:
			_to = target.aim_point()
		_cur = _from.lerp(_to, _u)
		_cur.y += _arc * 4.0 * _u * (1.0 - _u)
		if _u >= 1.0:
			if big:
				set_process(false)
				if on_blast.is_valid():
					on_blast.call(Vector3(_cur.x, 0.0, _cur.z))
				queue_free()
				return
			if not _land():
				_finish()
				return
	global_position = _cur
	if battle.camera:
		_body.look_at(battle.camera.global_position, Vector3.UP)
	_tilt.rotation = Vector3(0.22 * sin(_t * 3.0 + _ph), 0.22 * cos(_t * 2.6 + _ph), 0.0)
	_spin.rotation.z = _t * (5.0 if big else 9.0) + _ph
	_path.append([_t, _cur])
	_draw_trail()


## Spur aus dem Weg der letzten Augenblicke
func _draw_trail() -> void:
	var span := TRAIL_FLIGHT if jumped == 0 and not big else TRAIL_JUMP
	while _path.size() > 2 and _t - float(_path[1][0]) > span:
		_path.pop_front()
	var th := (0.14 if big else 0.072) * sqrt(size)
	var prev := _at_age(0.0)
	for i in TRAIL_PARTS:
		var seg := _trail[i]
		var p := _at_age(span * float(i + 1) / float(TRAIL_PARTS))
		var d := prev.distance_to(p)
		seg.visible = d > 0.02
		if seg.visible:
			seg.global_position = (prev + p) * 0.5
			seg.look_at(p, Vector3.UP if absf((p - prev).normalized().y) < 0.95 else Vector3.RIGHT)
			var k := th * (1.0 - float(i) / (float(TRAIL_PARTS) + 0.5))
			seg.scale = Vector3(k, k, d)
		prev = p


## Ort des Splitters vor so vielen Sekunden
func _at_age(age: float) -> Vector3:
	if _path.is_empty():
		return _cur
	var want := _t - age
	for i in range(_path.size() - 1, -1, -1):
		if float(_path[i][0]) <= want:
			if i == _path.size() - 1:
				return _path[i][1]
			var a: Array = _path[i]
			var b: Array = _path[i + 1]
			var f := (want - float(a[0])) / maxf(0.0001, float(b[0]) - float(a[0]))
			return (a[1] as Vector3).lerp(b[1], f)
	return _path[0][1]


## meldet, welche Fähigkeit gewirkt hat (Zählung für Tests)
func _tell(name: String) -> void:
	Hero.note(name)


## Treffer am Ziel; true, wenn der Splitter weiterfliegt
func _land() -> bool:
	var e := target
	var ok := is_instance_valid(e) and e.alive
	if ok:
		var f := 1.0 if jumped == 0 else share * (1.0 + sharp * float(jumped))
		if jumped > 0 and sharp > 0.0:
			_tell("Scharfe Kanten")
		_hit.append(e.get_instance_id())
		battle.apply_hit(e, dmg * f, crit and jumped == 0, ammo_type)
		if slow > 0.0 and is_instance_valid(e) and e.alive:
			_tell("Polarstern")
			e.apply_slow(slow, slow_t)
	hit_fx(battle, _cur, (HIT_FIRST if jumped == 0 else HIT_JUMP) * sqrt(size), 2, kind, 0.7)
	Sfx.play("clack")
	# Sternenwirbel: Landet der Splitter in Novas Schwerkraftfeld, kreist er eine Runde und trifft alle Gegner darin
	if orbit and not _orbited and ok and is_instance_valid(e):
		var well := battle.well_at(e.global_position)
		if not well.is_empty():
			_orbited = true
			var c: Vector3 = well["c"]
			_orbit = {"u": 0.0, "c": c, "R": float(well["r"]), "a0": atan2(_cur.z - c.z, _cur.x - c.x),
				"r": maxf(0.5, Vector2(_cur.x - c.x, _cur.z - c.z).length()), "hit": [e.get_instance_id()]}
			_tell("Sternenwirbel")
			return true
	return _hop(e if ok else null)


## Nächster Gegner in Reichweite: nie der gerade getroffene, am liebsten einer, den der Splitter noch nicht hatte
func _next(here: Enemy) -> Enemy:
	var best: Enemy = null
	var best_d := INF
	var best_fresh := false
	for e in battle.enemies:
		if e == here or not e.ready_as_target():
			continue
		var d := battle.field_dist(e.global_position, _cur)
		if d > reach:
			continue
		var fresh := not _hit.has(e.get_instance_id())
		if (fresh and not best_fresh) or (fresh == best_fresh and d < best_d):
			best = e
			best_d = d
			best_fresh = fresh
	return best


func _hop(here: Enemy) -> bool:
	if jumps <= 0:
		return false
	var nx := _next(here)
	if nx == null:
		_tell("Sprung ohne Ziel")
		return false
	_tell("Sprung")
	jumps -= 1
	jumped += 1
	_from = _cur
	target = nx
	_to = nx.aim_point()
	_u = 0.0
	var d := battle.field_dist(_from, _to)
	_dur = 0.15 + d * 0.05
	_arc = 0.35 + d * 0.16
	if sharp > 0.0:
		# Scharfe Kanten: größer und rosa, je Sprung ein Stück mehr
		size *= 1.13
		_body.scale = Vector3.ONE * RADIUS * size
		if _own_mat == null:
			_own_mat = _shared_face(kind).duplicate() as StandardMaterial3D
			_face.material_override = _own_mat
		_own_mat.albedo_color = _own_mat.albedo_color.lerp(ROSE, 0.3)
		_own_mat.emission = _own_mat.albedo_color
	return true


func _step_orbit(delta: float) -> void:
	var o := _orbit
	o["u"] = float(o["u"]) + delta / ORBIT_T
	var u := float(o["u"])
	var c: Vector3 = o["c"]
	var rr := lerpf(float(o["r"]), float(o["R"]) * 0.66, minf(1.0, u * 3.0))
	var an := float(o["a0"]) + u * TAU
	_cur = Vector3(c.x + cos(an) * rr, _cur.y, c.z + sin(an) * rr)
	var seen: Array = o["hit"]
	for e: Enemy in battle.enemies.duplicate():
		if not is_instance_valid(e) or not e.ready_as_target() or seen.has(e.get_instance_id()):
			continue
		var in_well := Vector2(e.position.x - c.x, e.position.z - c.z).length() <= float(o["R"]) + e.radius()
		if in_well and Vector2(e.position.x - _cur.x, e.position.z - _cur.z).length() < 0.6 + e.radius():
			seen.append(e.get_instance_id())
			_hit.append(e.get_instance_id())
			var at := e.aim_point()
			battle.apply_hit(e, dmg * share, false, ammo_type)
			if slow > 0.0 and is_instance_valid(e) and e.alive:
				e.apply_slow(slow, slow_t)
			hit_fx(battle, at, 0.275, 2, kind, 0.6)
	if u >= 1.0:
		_orbit = {}
		if not _hop(null):
			_finish()


## Letzter Treffer: Der Splitter zerbricht in drei Scherben, die Spur läuft noch aus
func _finish() -> void:
	shards(battle, _cur, 3, kind, 0.7)
	_body.visible = false
	_dying = true
