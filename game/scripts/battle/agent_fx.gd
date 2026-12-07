class_name AgentFx
extends Node3D
## Mister Smoking (Kennung „agent“, Waffenfamilie „pistol“): Bilder und Lichter seiner Effekte (Fadenkreuz, Schrift
## „Zzz“, springendes Fadenkreuz) und der Laser der Superfähigkeit „Zugriff“ (Mockup „Agent Doppeltipp“, freigegeben
## 07.12.2026). Ein Knoten dieser Klasse ist ein laufender Laser: Er kommt aus der Uhr am linken Arm, lädt kurz auf
## und fährt dreimal von links nach rechts quer über die ganze Brücke. Jeder Durchgang trifft alle Gegner
## (Hero.zugriff_hit). Die Bilder zeichnet tools/fx/agent_fadenkreuz.py.

const RED := Color("#ff4d5e")
const SHOT_RED := Color("#ff6b78")
const SHOT_PLAIN := Color("#fff2c4")
const DART := Color("#c8f26a")
const DOZE := Color("#ffe27a")
## Ablauf des Lasers in Sekunden: Aufladen, ein Durchgang, Pause zwischen zwei Durchgängen
const CHARGE := 0.4
const SWEEP := 0.7
const GAP := 0.16
const PASSES := 3
## So weit zeigt der Arm mit der Uhr in der Bewegung „Watch“ links an der Blickrichtung vorbei
## (tools/heroes/agent_premium.py, UHR_ZIEL); um so viel dreht sich die Figur weiter als der Strahl
const ARM_YAW := 0.33
## Größe der Effekte gegenüber dem Mockup (die Helden stehen im Kampf größer als dort)
const K := 1.35
## Höhe, in der der Strahl am fernen Ende ankommt
const END_Y := 0.45
const GHOSTS := 8

static var _mats := {}

var hero: Hero
var battle: Battle
var base_dmg := 0.0

var _t := -CHARGE
var _clock := 0.0
var _pass := -1
var _swept := false
var _hit: Array[int] = []
var _a0 := -0.8
var _a1 := 0.8
var _glow: MeshInstance3D
var _red: MeshInstance3D
var _core: MeshInstance3D
var _flare: MeshInstance3D
var _spot: MeshInstance3D
var _light: OmniLight3D
var _sparks: CPUParticles3D
var _motes: CPUParticles3D
var _ghosts: Array = []
var _ghost_n := 0
var _ghost_cd := 0.0


static func total_time() -> float:
	return CHARGE + PASSES * (SWEEP + GAP)


# --- Bilder -----------------------------------------------------------------

static func _bild_mat(file: String, add: bool) -> ShaderMaterial:
	var key := file + ("+" if add else "")
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/agent_licht.gdshader" if add else "res://shaders/agent_bild.gdshader")
		m.set_shader_parameter("tex", load("res://fx/%s.png" % file))
		m.render_priority = Fx.OVER_WALL + (4 if add else 3)
		_mats[key] = m
	return _mats[key]


## Ein Bild aus game/fx, das zur Kamera zeigt; add = als Licht aufaddiert. Größe, Drehung, Deckkraft und Farbe
## setzt man mit set_instance_shader_parameter("size" / "angle" / "alpha" / "tint").
static func bild(file: String, size: float, add := false) -> MeshInstance3D:
	var q := Fx.inst(Fx.shared_mesh("agent_quad", func() -> Mesh:
		var m := QuadMesh.new()
		m.size = Vector2.ONE
		return m), _bild_mat(file, add))
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# die Ecken setzt erst der Shader: großzügige Hülle, damit das Bild am Bildschirmrand nicht zu früh verschwindet
	q.extra_cull_margin = 6.0
	q.set_instance_shader_parameter("size", size)
	return q


## Fadenkreuz für einen Gegner (gold = starke Fassung mit goldenem Innenring: Im Visier, Zugriff)
static func cross_quad(gold: bool, size: float) -> MeshInstance3D:
	return bild("agent_fadenkreuz_gold" if gold else "agent_fadenkreuz", size)


## Schrift, die kurz über einem Gegner aufsteigt („Zzz“ beim Betäubungspfeil)
static func label(parent: Node, at: Vector3, text: String, color: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = MockFonts.font("fredoka", 700)
	l.font_size = 72
	l.pixel_size = 0.0075
	l.outline_size = 16
	l.modulate = color
	l.outline_modulate = Color("#0d0a22")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = Fx.OVER_WALL + 6
	l.outline_render_priority = Fx.OVER_WALL + 5
	parent.add_child(l)
	l.global_position = at
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "global_position:y", at.y + 0.8, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.25).set_delay(0.55)
	tw.tween_property(l, "outline_modulate:a", 0.0, 0.25).set_delay(0.55)
	tw.chain().tween_callback(l.queue_free)


## Symbiose „Datenleck“: Das Fadenkreuz springt grün im Bogen vom gefallenen Gegner zum nächsten und setzt sich dort.
static func leak(battle_: Battle, from: Vector3, to: Enemy, duration: float, gold: bool) -> void:
	var q := cross_quad(gold, 1.1)
	q.set_instance_shader_parameter("tint", Color(0.73, 1.0, 0.69))
	battle_.add_child(q)
	q.global_position = from
	var eid := to.get_instance_id()
	var goal := to.aim_point()
	var tw := q.create_tween()
	tw.tween_method(func(u: float) -> void:
		var e := instance_from_id(eid) as Enemy
		if e and is_instance_valid(e) and e.alive:
			goal = e.aim_point()
		q.global_position = from.lerp(goal, u) + Vector3(0, 1.5 * 4.0 * u * (1.0 - u), 0)
		q.set_instance_shader_parameter("angle", u * 6.0), 0.0, 1.0, 0.32)
	tw.tween_callback(func() -> void:
		var e := instance_from_id(eid) as Enemy
		if e and is_instance_valid(e) and e.alive:
			e.cross(duration, gold)
			Fx.burst(battle_, e.aim_point(), Color(0.43, 1.0, 0.54), 6, 2.4, 0.05, 0.3)
		q.queue_free())


# --- Laser „Zugriff“ ----------------------------------------------------------

## base_dmg_: Schaden eines Treffers vor dem Volltreffer-Faktor (den rechnet Hero.zugriff_hit je Gegner)
func start(hero_: Hero, base_dmg_: float) -> void:
	hero = hero_
	battle = hero.battle
	base_dmg = base_dmg_
	# von der linken bis zur rechten Brückenkante an der Mauer: so liegt jeder Gegner auf der Brücke im Fächer
	var o := hero.global_position
	var dz := maxf(0.5, o.z - Battle.FENCE_Z)
	_a0 = atan2(-Battle.DECK_HALF_W - o.x, dz)
	_a1 = atan2(Battle.DECK_HALF_W - o.x, dz)
	_build()


static func _beam_mat(key: String, color: Color, alpha: float, add: bool, priority: int) -> StandardMaterial3D:
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(color.r, color.g, color.b, alpha)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		if add:
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.render_priority = priority
		_mats[key] = m
	return _mats[key]


func _beam(material: Material) -> MeshInstance3D:
	var b := Fx.inst(Fx.shared_mesh("agent_beam", func() -> Mesh:
		var m := CylinderMesh.new()
		m.top_radius = 1.0
		m.bottom_radius = 1.0
		m.height = 1.0
		m.radial_segments = 8
		m.rings = 1
		m.cap_top = false
		m.cap_bottom = false
		return m), material)
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.visible = false
	add_child(b)
	return b


func _emitter(amount: int, life: float, speed: float, gravity: float, size: float, colors: Array) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	p.emitting = false
	var m := SphereMesh.new()
	m.radius = size
	m.height = size * 2.0
	m.radial_segments = 5
	m.rings = 2
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.vertex_color_use_as_albedo = true
	pm.render_priority = Fx.OVER_WALL + 2
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material = pm
	p.mesh = m
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -gravity, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	g.offsets = PackedFloat32Array(range(colors.size()).map(func(i: int) -> float: return float(i) / colors.size()))
	g.colors = PackedColorArray(colors)
	p.color_initial_ramp = g
	add_child(p)
	return p


func _build() -> void:
	# drei Schichten: weiches Glühen, roter Strahl, weißer Kern. Das Glühen deckt statt aufzuhellen: Auf hellen
	# Brücken (Eis, Wüste) wäre ein aufaddiertes Rot nicht zu sehen.
	_glow = _beam(_beam_mat("laser_glow", Color("#ff1f3a"), 0.3, false, Fx.OVER_WALL + 1))
	_red = _beam(_beam_mat("laser_red", Color("#ff2a40"), 0.95, false, Fx.OVER_WALL + 2))
	_core = _beam(_beam_mat("laser_core", Color(1, 1, 1), 1.0, false, Fx.OVER_WALL + 3))
	# Nachleuchten: der Strahl zieht einen kurzen Fächer hinter sich her (fester Vorrat, je eigenes Material zum Ausblenden)
	for i in GHOSTS:
		var gm := StandardMaterial3D.new()
		gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		gm.albedo_color = Color(1.0, 0.16, 0.25, 0.0)
		gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		gm.render_priority = Fx.OVER_WALL + 1
		_ghosts.append({"mesh": _beam(gm), "mat": gm, "age": 9.0})
	_flare = bild("agent_blitz", 1.0, true)
	_flare.visible = false
	add_child(_flare)
	_spot = bild("agent_schein", 1.0, true)
	_spot.set_instance_shader_parameter("tint", Color("#ff5a3c"))
	_spot.visible = false
	add_child(_spot)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.19, 0.25)
	_light.omni_range = 10.0 * K
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	add_child(_light)
	# Funken am Auftreffpunkt und Lichtpunkte entlang des Strahls
	_sparks = _emitter(36, 0.45, 4.2, 6.0, 0.06, [Color("#ffb36a"), RED, Color(1, 1, 1)])
	_motes = _emitter(24, 0.3, 1.0, 0.5, 0.045, [Color("#ff8a96"), Color(1, 1, 1)])


## Strahl als gestreckter Zylinder von a nach b mit Radius r
static func _place(m: MeshInstance3D, a: Vector3, b: Vector3, r: float) -> void:
	var y := b - a
	var l := y.length()
	if l < 0.001:
		m.visible = false
		return
	y /= l
	var x := y.cross(Vector3.UP)
	x = x.normalized() if x.length() > 0.001 else Vector3.RIGHT
	var z := x.cross(y)
	m.global_transform = Transform3D(Basis(x * r, y * l, z * r), (a + b) * 0.5)
	m.visible = true


## Punkt, an dem der Strahl mit Winkel a (0 = geradeaus, positiv = nach rechts) die Brücke verlässt
func _end(w: Vector3, a: float) -> Vector3:
	var dx := sin(a)
	var dz := -cos(a)
	var t := (battle.spawn_z() - w.z) / minf(dz, -0.05)
	if absf(dx) > 0.001:
		t = minf(t, ((Battle.DECK_HALF_W if dx > 0.0 else -Battle.DECK_HALF_W) - w.x) / dx)
	t = maxf(t, 0.5)
	return Vector3(w.x + dx * t, END_Y, w.z + dz * t)


## Die Figur dreht sich mit dem Strahl (der Arm mit der Uhr zeigt etwas links an der Blickrichtung vorbei)
func _turn(a: float, delta: float, rate: float) -> void:
	hero.rotation.y = lerp_angle(hero.rotation.y, -(a + ARM_YAW), minf(1.0, delta * rate))


func _lights(w: Vector3, flare: float, energy: float) -> void:
	_flare.visible = true
	_flare.global_position = w
	_flare.set_instance_shader_parameter("size", flare * K)
	_flare.set_instance_shader_parameter("angle", _clock * 3.0)
	_light.light_energy = energy


func _beams_off() -> void:
	_glow.visible = false
	_red.visible = false
	_core.visible = false
	_spot.visible = false
	_sparks.emitting = false
	_motes.emitting = false


func _fade_ghosts(delta: float) -> void:
	for g in _ghosts:
		g["age"] = float(g["age"]) + delta
		var a := maxf(0.0, 1.0 - float(g["age"]) / 0.13)
		(g["mat"] as StandardMaterial3D).albedo_color.a = 0.5 * a
		(g["mesh"] as MeshInstance3D).visible = a > 0.0


func _strike(e: Enemy) -> void:
	_hit.append(e.get_instance_id())
	Fx.burst(battle, e.aim_point(), Color("#ffb36a"), 6, 3.2, 0.07, 0.4)
	hero.zugriff_hit(e, base_dmg)


func _process(delta: float) -> void:
	if battle == null or not is_instance_valid(hero) or hero.battle == null:
		queue_free()
		return
	if not battle.running:
		return
	_clock += delta
	_t += delta
	_fade_ghosts(delta)
	var fl := 0.85 + 0.15 * sin(_clock * 55.0) + 0.08 * sin(_clock * 23.0)
	var w := hero.watch_point()
	if _t < 0.0:
		# Aufladen: die Uhr glüht auf, ein dünner Zielstrahl zeigt, wo der Laser ansetzt
		var c := 1.0 + _t / CHARGE
		_turn(_a0, delta, 14.0)
		_place(_core, w, _end(w, _a0), 0.012 * K)
		_lights(w, (0.25 + 0.6 * c) * fl, 0.8 * c)
		_light.global_position = w
		return
	var k := int(_t / (SWEEP + GAP))
	if k >= PASSES:
		_finish()
		return
	var u := (_t - k * (SWEEP + GAP)) / SWEEP
	if k != _pass:
		_pass = k
		_swept = false
		_hit.clear()
		Sfx.play("zap", 0.05, 2.0)
		battle.add_shake(0.12)
	if u > 1.0:
		# Pause: der Strahl ist aus, der Arm schwenkt zurück nach links
		if not _swept:
			_swept = true
			# wer bis hier nicht erfasst wurde (gerade erst aufgetaucht), wird noch getroffen: Der Durchgang trifft alle
			for e in battle.enemies.duplicate():
				if is_instance_valid(e) and e.ready_as_target() and not _hit.has(e.get_instance_id()):
					_strike(e)
		_beams_off()
		_lights(w, 0.4 * fl, 0.4)
		if k < PASSES - 1:
			_turn(_a0, delta, 22.0)
		return
	var a := lerpf(_a0, _a1, u)
	_turn(a, delta, 30.0)
	var end := _end(w, a)
	_place(_glow, w, end, 0.2 * K * fl)
	_place(_red, w, end, 0.085 * K * fl)
	_place(_core, w, end, 0.032 * K)
	_lights(w, 0.8 * fl, 2.2 * fl)
	_light.global_position = w.lerp(end, 0.25)
	_spot.visible = true
	_spot.global_position = end
	_spot.set_instance_shader_parameter("size", 1.3 * K * fl)
	_sparks.global_position = end
	_sparks.emitting = true
	_motes.global_position = w.lerp(end, Fx.vis_rng.randf())
	_motes.emitting = true
	_ghost_cd -= delta
	if _ghost_cd <= 0.0:
		_ghost_cd = 0.016
		var g: Dictionary = _ghosts[_ghost_n]
		_ghost_n = (_ghost_n + 1) % GHOSTS
		g["age"] = 0.0
		_place(g["mesh"], w, end, 0.05 * K)
	# Treffer: sobald der Strahl über den Gegner gefahren ist
	for e in battle.enemies.duplicate():
		if not is_instance_valid(e) or not e.ready_as_target() or _hit.has(e.get_instance_id()):
			continue
		if atan2(e.global_position.x - w.x, w.z - e.global_position.z) <= a:
			_strike(e)


func _finish() -> void:
	set_process(false)
	_beams_off()
	_flare.visible = false
	_light.light_energy = 0.0
	for g in _ghosts:
		(g["mesh"] as MeshInstance3D).visible = false
	if is_instance_valid(hero):
		hero.zugriff_done()
	# Funken noch ausklingen lassen
	get_tree().create_timer(0.5, false).timeout.connect(queue_free)
