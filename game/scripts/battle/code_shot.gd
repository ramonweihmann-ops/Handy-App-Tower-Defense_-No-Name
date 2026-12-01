class_name CodeShot
extends Node3D
## Eine Ziffer aus dem Bitstrom des Nerds: fliegt in Matrix-Grün geradeaus zum Gegner, zieht eine kurze Spur aus
## kleineren, verblassenden Ziffern hinter sich her und zerspringt beim Treffer in grüne Pixel. Die Ziffer fliegt durch
## den ersten Gegner hindurch und trifft noch einen dahinter. Die große „1“ des Überlaufs zerfällt beim Treffer in Nullen.
## Aussehen „Glitch“ (freigegeben 01.12.2026): kantige Terminal-Ziffern mit Leuchten, Magenta- und Cyan-Versatz und einem
## verrutschten Streifen (fx/nerd_eins.png, fx/nerd_null.png, gezeichnet mit tools/fx/nerd_ziffern.js).

const TEX := {"1": "res://fx/nerd_eins.png", "0": "res://fx/nerd_null.png"}
const GREEN := Color(0.0, 1.0, 0.25)
const SPEED := 34.0
## kleiner als zuerst (0,9), Wunsch des Nutzers vom 01.12.2026
const SIZE := 0.7
## Schaden am Gegner dahinter (Anteil), wie bei allen durchschlagenden Schüssen
const PIERCE_SHARE := 0.6

var battle: Battle
var target: Enemy
var dmg := 0.0
var crit := false
var ammo_type := "normal"
var pierce := 1
## fn(getroffener Gegner): Wirkung beim Treffer (Hack, Überlauf)
var on_hit := Callable()

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _s := 0.0
var _len := 1.0
var _digit := "1"
var _size := SIZE
var _quad: MeshInstance3D
var _trail: Array = []
var _trail_d := 0.0

static var _mats := {}


static func _material(digit: String, alpha := 1.0) -> StandardMaterial3D:
	var key := "%s:%.2f" % [digit, alpha]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		var path := str(TEX.get(digit, TEX["1"]))
		if ResourceLoader.exists(path):
			m.albedo_texture = load(path)
			m.albedo_color = Color(1, 1, 1, alpha)
		else:
			m.albedo_color = Color(GREEN, alpha)
		_mats[key] = m
	return _mats[key]


## Eine Ziffer als Bild, das immer zur Kamera schaut (auch für den Code-Regen des Systemabsturzes)
static func make_quad(digit: String, size: float, alpha := 1.0) -> MeshInstance3D:
	var q := Fx.inst(Fx.shared_mesh("code_quad", func() -> Mesh:
		var m := QuadMesh.new()
		m.size = Vector2.ONE
		return m), _material(digit, alpha))
	q.scale = Vector3.ONE * size
	return q


## Grüne Pixel beim Treffer
static func pixels(parent: Node, at: Vector3, amount := 9, speed := 3.2) -> void:
	Fx.burst(parent, at, GREEN, amount, speed, 0.07, 0.35)
	Fx.flash(parent, at, Color(0.55, 1.0, 0.65), 0.5, 0.14)


## offset: seitlicher Versatz beim Start (die „1“ und die „0“ eines Schusses fliegen nebeneinander)
func launch(battle_: Battle, from: Vector3, target_: Enemy, dmg_: float, crit_: bool, ammo_type_: String,
		digit: String, size := SIZE, offset := Vector3.ZERO) -> void:
	battle = battle_
	target = target_
	dmg = dmg_
	crit = crit_
	ammo_type = ammo_type_
	_digit = digit
	_size = size
	_from = from + offset
	_to = target.aim_point() + offset * 0.4
	_len = maxf(0.5, _from.distance_to(_to))
	global_position = _from
	_quad = make_quad(digit, size)
	add_child(_quad)
	Fx.over_wall(self)   # über der Mauer fliegen, nicht in sie hinein


func _process(delta: float) -> void:
	if battle == null:
		queue_free()
		return
	if is_instance_valid(target) and target.alive:
		_to = target.aim_point()
	var step := SPEED * delta
	_s += step / _len
	global_position = _from.lerp(_to, minf(_s, 1.0))
	# Spur: alle 0,55 m bleibt eine kleinere Ziffer stehen und verblasst
	_trail_d += step
	if _trail_d >= 0.55 and _trail.size() < 5:
		_trail_d = 0.0
		var t := make_quad("0" if (_trail.size() + (1 if _digit == "1" else 0)) % 2 == 0 else "1", _size * 0.55, 0.55)
		battle.add_child(t)
		t.global_position = global_position
		Fx.over_wall(t)
		_trail.append(t)
		var tw := t.create_tween()
		tw.tween_property(t, "scale", Vector3.ONE * _size * 0.2, 0.22)
		tw.tween_callback(t.queue_free)
	if _s >= 1.0:
		_impact()


func _impact() -> void:
	set_process(false)
	if is_instance_valid(target) and target.alive:
		var hit := target
		battle.apply_hit(hit, dmg, crit, ammo_type)
		if pierce > 0:
			battle.pierce_behind(hit, pierce, dmg * PIERCE_SHARE, ammo_type)
		if on_hit.is_valid() and is_instance_valid(hit):
			on_hit.call(hit)
	pixels(battle, _to, 9 if _size <= SIZE else 16, 3.2 if _size <= SIZE else 4.5)
	queue_free()
