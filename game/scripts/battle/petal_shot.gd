class_name PetalShot
extends Node3D
## Lillis Blütenblatt (Angriff „Blütenwirbel“): fliegt drehend in einem weichen Bogen zu seinem Gegner, zieht feine
## Goldfunken hinter sich her und zerplatzt beim Treffer in Goldstaub. Der Staub bleibt kurz liegen
## (Battle.gold_dust); die Talente „Goldstaub“ und „Doppelblüte“ machen daraus Bremse und Bonusschaden.

const TEX := "res://fx/lilli_blatt.png"
const GOLD := Color(1.0, 0.82, 0.3)
const SPEED := 30.0
const SIZE := 0.62

var battle: Battle
var target: Enemy
var dmg := 0.0
var crit := false
var ammo_type := "normal"
## Bonus der Doppelblüte (Anteil), wenn der Gegner im Goldstaub steht
var dust_bonus := 0.0
## Bremse des Goldstaubs (Anteil), 0 = der Staub ist nur zu sehen
var dust_slow := 0.0
## Rosenblatt (Symbiose „Rosenkavalier“ mit Mister Smoking): rot, kleiner, ohne Goldstaub. Vor launch() setzen.
var rose := false
const ROSE := Color(0.91, 0.2, 0.29)
## Rosenblatt wie im Mockup „Agent Doppeltipp“: langsamer (7 m/s) und im hohen Bogen (Scheitel 0,8 m), damit man es fliegen sieht
const ROSE_SPEED := 7.0
const ROSE_ARC := 0.8

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _mid := Vector3.ZERO
var _s := 0.0
var _len := 1.0
var _spin := 9.0
var _quad: MeshInstance3D
var _trail: CPUParticles3D

static var _mat: StandardMaterial3D
static var _rose_mat: StandardMaterial3D


static func _material() -> StandardMaterial3D:
	if _mat == null:
		_mat = StandardMaterial3D.new()
		_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mat.albedo_texture = load(TEX) if ResourceLoader.exists(TEX) else null
		if _mat.albedo_texture == null:
			_mat.albedo_color = Color(0.96, 0.93, 1.0)
	return _mat


## Dasselbe Blatt rot eingefärbt (Rosenblatt)
static func _rose_material() -> StandardMaterial3D:
	if _rose_mat == null:
		_rose_mat = _material().duplicate()
		_rose_mat.albedo_color = Color(1.0, 0.3, 0.38)
	return _rose_mat


## Ein Blatt als flaches Bild, das sich drehen lässt (auch für den Blütensturm)
static func make_quad(size: float, red := false) -> MeshInstance3D:
	var q := Fx.inst(Fx.shared_mesh("petal_quad", func() -> Mesh:
		var m := QuadMesh.new()
		m.size = Vector2.ONE
		return m), _rose_material() if red else _material())
	q.scale = Vector3.ONE * size
	return q


## bend: seitlicher Schwung des Bogens (jedes Blatt eines Wurfs bekommt einen anderen)
func launch(battle_: Battle, from: Vector3, target_: Enemy, dmg_: float, crit_: bool, ammo_type_: String, bend: float) -> void:
	battle = battle_
	target = target_
	dmg = dmg_
	crit = crit_
	ammo_type = ammo_type_
	_from = from
	_to = target.aim_point()
	_len = maxf(0.5, _from.distance_to(_to))
	var side := (_to - _from).cross(Vector3.UP).normalized()
	# der Kontrollpunkt liegt doppelt so hoch wie der Scheitel des Bogens
	var lift := ROSE_ARC * 2.0 if rose else clampf(_len * 0.14, 0.5, 1.8)
	_mid = (_from + _to) * 0.5 + Vector3(0, lift, 0) + side * bend
	_spin = Fx.vis_rng.randf_range(8.0, 14.0) * (1.0 if Fx.vis_rng.randf() < 0.5 else -1.0)
	global_position = from
	_quad = make_quad(SIZE * (0.8 if rose else 1.0), rose)
	add_child(_quad)
	# zur Kamera drehen, damit man die Blattfläche sieht; danach dreht es sich um die eigene Achse
	var cam := battle.camera
	if cam:
		_quad.look_at(cam.global_position, Vector3.UP)
	_quad.rotate_object_local(Vector3.FORWARD, Fx.vis_rng.randf_range(0.0, TAU))
	# feine Goldfunken als Spur (bleiben in der Welt stehen und fallen leicht)
	_trail = CPUParticles3D.new()
	_trail.amount = 10
	_trail.lifetime = 0.35
	_trail.local_coords = false
	var m := SphereMesh.new()
	m.radius = 0.045
	m.height = 0.09
	m.radial_segments = 5
	m.rings = 2
	m.material = Fx.shared_glow(Color(1.0, 0.6, 0.66) if rose else GOLD)
	_trail.mesh = m
	_trail.direction = Vector3.UP
	_trail.spread = 180.0
	_trail.initial_velocity_min = 0.2
	_trail.initial_velocity_max = 0.9
	_trail.gravity = Vector3(0, -2.5, 0)
	_trail.scale_amount_min = 0.5
	_trail.scale_amount_max = 1.1
	add_child(_trail)
	Fx.over_wall(self)   # über der Mauer fliegen, nicht in sie hinein


func _process(delta: float) -> void:
	if battle == null:
		queue_free()
		return
	if is_instance_valid(target) and target.alive:
		_to = target.aim_point()
	_s += (ROSE_SPEED if rose else SPEED) * delta / _len
	var s := minf(_s, 1.0)
	var a := (1.0 - s) * (1.0 - s)
	var b := 2.0 * (1.0 - s) * s
	global_position = _from * a + _mid * b + _to * (s * s)
	_quad.rotate_object_local(Vector3.FORWARD, _spin * delta)
	if _s >= 1.0:
		_impact()


func _impact() -> void:
	set_process(false)
	var at := _to
	if is_instance_valid(target) and target.alive:
		var hit := dmg
		if dust_bonus > 0.0 and battle.in_gold_dust(target):
			hit *= 1.0 + dust_bonus   # Doppelblüte
			Hero.note("Doppelblüte")
			Fx.burst(battle, at, Color(1.0, 1.0, 1.0), 6, 3.0, 0.07, 0.3)
		battle.apply_hit(target, hit, crit, ammo_type)
		at = target.global_position
	if rose:
		# Rosenblatt: zerplatzt rot, ohne Goldstaub
		Fx.burst(battle, _to, ROSE, 5, 2.2, 0.055, 0.35)
	else:
		# Blatt zerplatzt in Goldstaub; der Staub bleibt kurz auf der Bahn liegen
		Fx.burst(battle, _to, GOLD, 9, 2.6, 0.06, 0.4)
		Fx.flash(battle, _to, Color(1.0, 0.93, 0.6), 0.55, 0.16)
		if dust_slow > 0.0:
			Hero.note("Goldstaub")
		battle.gold_dust(Vector3(at.x, 0.0, at.z), 1.1, dust_slow, 2.0)
	# die Spur noch ausklingen lassen
	_quad.visible = false
	_trail.emitting = false
	get_tree().create_timer(0.4, false).timeout.connect(queue_free)
