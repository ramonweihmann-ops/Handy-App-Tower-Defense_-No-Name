class_name ChainWhip
extends Node3D
## Die Stahlkette des Bikers im Kampf: Sie schnellt aus der rechten Faust in einem flachen Bogen bis zum Gegner, egal
## wie weit er entfernt ist, klatscht mit Funken auf und reißt wieder zurück. Dieselben großen ovalen Glieder wie an der
## Figur, abwechselnd um 90 Grad gedreht. „Rundumschlag“ zieht die Kette als Halbkreis vor dem Biker durch.

const SILVER := Color(0.82, 0.84, 0.92)
const HOT := Color(1.0, 0.55, 0.12)
## Abstand der Glieder und Zeiten: hinaus, kurz stehen, zurück
## etwa 15 % kleiner als zuerst (Glieder 0,23, Abstand 0,46), Wunsch des Nutzers vom 01.12.2026
const PITCH := 0.39
const T_OUT := 0.11
const T_HOLD := 0.04
const T_BACK := 0.16
const MAX_LINKS := 96

var battle: Battle
## fn(): Wirkung, wenn die Kette aufklatscht
var on_hit := Callable()
var hot := false

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _mid := Vector3.ZERO
var _t := 0.0
var _hit_done := false
var _mm: MultiMeshInstance3D
var _target: Enemy
var _hand: Node3D
## Rundumschlag: Mittelpunkt, Radius, Blickrichtung
var _sweep := false
var _sweep_r := 0.0
var _sweep_yaw := 0.0

static var _mesh: Mesh


static func _link_mesh() -> Mesh:
	if _mesh == null:
		var t := TorusMesh.new()
		# groß genug, dass man die Glieder auch am fernen Ende der Bahn als Kette erkennt
		t.inner_radius = 0.085
		t.outer_radius = 0.195
		t.rings = 12
		t.ring_segments = 6
		_mesh = t
	return _mesh


func _setup(battle_: Battle, hot_: bool) -> void:
	battle = battle_
	hot = hot_
	_mm = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _link_mesh()
	mm.instance_count = MAX_LINKS
	mm.visible_instance_count = 0
	_mm.multimesh = mm
	_mm.material_override = Fx.mat(HOT, 2.2, 0.6, 0.35) if hot else Fx.mat(SILVER, 0.45, 0.7, 0.3)
	_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mm)
	Fx.over_wall(self)


## Hieb auf einen Gegner. hand: Knoten an der Faust (die Kette bleibt an ihr, auch wenn der Arm schwingt)
func strike(battle_: Battle, hand: Node3D, target: Enemy, hot_ := false) -> void:
	_setup(battle_, hot_)
	_hand = hand
	_target = target
	_from = hand.global_position
	_to = target.aim_point()
	_update_curve()


## Rundumschlag: die Kette zieht einen Halbkreis mit Radius r vor dem Biker
func sweep(battle_: Battle, hand: Node3D, r: float, yaw: float, hot_ := false) -> void:
	_setup(battle_, hot_)
	_hand = hand
	_from = hand.global_position
	_sweep = true
	_sweep_r = r
	_sweep_yaw = yaw


func _update_curve() -> void:
	if is_instance_valid(_hand):
		_from = _hand.global_position
	if is_instance_valid(_target) and _target.alive:
		_to = _target.aim_point()
	var len := _from.distance_to(_to)
	# flacher Bogen: in der Mitte etwas höher, weit entfernte Gegner nicht viel mehr
	_mid = (_from + _to) * 0.5 + Vector3(0, clampf(len * 0.1, 0.35, 1.3), 0)


func _point(s: float) -> Vector3:
	var a := (1.0 - s) * (1.0 - s)
	var b := 2.0 * (1.0 - s) * s
	return _from * a + _mid * b + _to * (s * s)


func _process(delta: float) -> void:
	if battle == null:
		queue_free()
		return
	_t += delta
	if _sweep:
		_process_sweep()
		return
	_update_curve()
	# Anteil der Kette, der draußen ist: schnell hinaus, kurz stehen, zurück
	var reach := 0.0
	if _t < T_OUT:
		reach = _t / T_OUT
	elif _t < T_OUT + T_HOLD:
		reach = 1.0
	else:
		reach = 1.0 - (_t - T_OUT - T_HOLD) / T_BACK
	if not _hit_done and _t >= T_OUT:
		_hit_done = true
		Fx.burst(battle, _to, Color(1.0, 0.8, 0.35) if not hot else HOT, 10, 4.2, 0.06, 0.3)
		Fx.flash(battle, _to, Color(1.0, 0.9, 0.7), 0.7, 0.14)
		if on_hit.is_valid():
			on_hit.call()
	if reach <= 0.0:
		queue_free()
		return
	var total := _from.distance_to(_mid) + _mid.distance_to(_to)
	var n := clampi(int(total * reach / PITCH), 1, MAX_LINKS)
	_place(n, func(i: int) -> Vector3: return _point(reach * float(i + 1) / float(n)))


const SWEEP_TIME := 0.3


func _process_sweep() -> void:
	if is_instance_valid(_hand):
		_from = _hand.global_position
	var p := _t / SWEEP_TIME
	if p >= 1.0:
		queue_free()
		return
	if not _hit_done and p >= 0.5:
		_hit_done = true
		if on_hit.is_valid():
			on_hit.call()
	# die Kette steht gerade vom Biker ab und dreht von links nach rechts; am Anfang und Ende kürzer
	var ang := _sweep_yaw + lerpf(-1.45, 1.45, p)
	var dir := Vector3(-sin(ang), 0.0, -cos(ang))
	var r := _sweep_r * minf(1.0, sin(p * PI) * 1.6 + 0.25)
	var n := clampi(int(r / PITCH), 1, MAX_LINKS)
	var from := _from
	_place(n, func(i: int) -> Vector3:
		var s := float(i + 1) / float(n)
		return from + dir * (r * s) + Vector3(0, -from.y * 0.55 * s + 0.25 * sin(s * PI), 0))
	if fmod(_t, 0.05) < 0.017:
		Fx.burst(battle, from + dir * r, Color(0.86, 0.78, 1.0), 4, 2.4, 0.07, 0.25)


func _place(n: int, at: Callable) -> void:
	var mm := _mm.multimesh
	mm.visible_instance_count = n
	var inv := global_transform.affine_inverse()
	var prev := _from
	for i in n:
		var p: Vector3 = at.call(i)
		var d := p - prev
		if d.length() < 0.001:
			d = Vector3.FORWARD
		# Glied längs zur Kette, jedes zweite um 90 Grad um die Kettenachse gedreht. Der Torus liegt in seiner
		# XZ-Ebene: X wird die Kettenrichtung (oval gezogen), Z die Seite, Y die Achse des Rings.
		var z := d.normalized()
		var up := Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT
		var x := up.cross(z).normalized()
		var side := x if i % 2 == 0 else z.cross(x)
		mm.set_instance_transform(i, inv * Transform3D(Basis(z * 1.45, side.cross(z), side), p))
		prev = p
