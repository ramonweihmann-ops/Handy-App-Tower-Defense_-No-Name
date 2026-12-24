class_name SpaceRunner
extends Node3D
## Eine Figur der Weltraumschlacht als echtes 3D-Modell mit richtiger Laufbewegung (Rückmeldung zum Mockup, 24.12.2026:
## „Die Beine springen und laufen nicht in die richtige Richtung“). Die Helden-Modelle haben keine Laufbewegung, deshalb
## führt dieses Skript die Füße: Der Fuß am Boden wandert genau so schnell nach hinten, wie die Figur vorankommt, und
## rutscht deshalb nicht. Knie und Hüfte folgen dem Fuß. Der Körper zeigt in Laufrichtung, der Oberkörper dreht sich zum Ziel.
## Bosse bringen ihre Bewegungen mit (Walk, Attack).

## Fuß vor und hinter der Hüfte (Anteil der Beinlänge) und Anteil des Schritts am Boden
const FRONT := 0.40
const BACK := 0.62
const DUTY := 0.31
const LIFT := 0.34
## So weit dreht sich der Oberkörper höchstens aus der Laufrichtung
const TWIST := 1.35
const TURN := 13.0

var id := ""
var height := 2.0
## Laufrichtung des Körpers (Drehung um die Hochachse, 0 = zum Betrachter)
var yaw := 0.0
var _model: Node3D
var _sk: Skeleton3D
var _an: AnimationPlayer
var _hero := true
var _legs: Array = []      # je Bein: thigh, knee, foot, l1, l2, rest (Knöchel in Ruhe), hip
var _spine := -1
var _base := {}            # Knochen → Haltung in Ruhe
var _mine := {}            # Knochen → zuletzt selbst gesetzte Haltung
var _phase := 0.0
var _w := 0.0              # 0 steht, 1 läuft
var _twist := 0.0
var _leg := 0.5
var _y0 := 0.0
var _toe := 0.14
var _shot := 9.0
## Bosse: Weg je Sekunde bei normaler Laufbewegung und wie groß die Schritte sind (Anteil der mitgebrachten)
var pace := 1.0
var _small := 1.0
var _mean := {}


func setup(id_: String, path: String, hero := true) -> void:
	id = id_
	_hero = hero
	_model = (load(path) as PackedScene).instantiate()
	add_child(_model)
	_an = _model.find_child("AnimationPlayer", true, false)
	_sk = _model.find_child("Skeleton3D", true, false)
	_an.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var box := _size()
	height = box.size.y
	_model.position = Vector3(0, -box.position.y, 0)
	_y0 = _model.position.y
	if not hero:
		for n in ["Walk", "Run"]:
			if _an.has_animation(n):
				_an.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		_measure()
		_an.play("Walk")
		return
	_an.play("Shoot")
	_an.seek(0.0, true)
	for side in ["Left", "Right"]:
		var foot := _bone("mixamorig_%sFoot" % side)
		var knee := _sk.get_bone_parent(foot)
		var thigh := _sk.get_bone_parent(knee)
		var a := _at(thigh)
		var b := _at(knee)
		var c := _at(foot)
		_legs.append({"thigh": thigh, "knee": knee, "foot": foot, "l1": a.distance_to(b), "l2": b.distance_to(c), "rest": c})
		_leg = a.distance_to(b) + b.distance_to(c)
		for k in [thigh, knee, foot]:
			_base[k] = _sk.get_bone_pose_rotation(k)
	_spine = _bone("mixamorig_Spine2")
	_base[_spine] = _sk.get_bone_pose_rotation(_spine)


func _bone(n: String) -> int:
	var b := _sk.find_bone(n)
	return b if b >= 0 else _sk.find_bone(n.replace("mixamorig_", "mixamorig:"))


func _at(b: int) -> Vector3:
	return _sk.get_bone_global_pose(b).origin


func _size() -> AABB:
	var out := AABB()
	var first := true
	for m in _model.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = _model.global_transform.affine_inverse() * (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb() \
			if is_inside_tree() else (m as MeshInstance3D).get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


## Ein Bild weiter. way = Weg auf dem Boden seit dem letzten Bild (x rechts, y zum Betrachter, Einheiten des Modells),
## aim = Richtung zum Ziel (gleiche Achsen, Null = keins)
func move(dt: float, way: Vector2, aim := Vector2.ZERO) -> void:
	var far := way.length()
	var walks := far > dt * 0.35
	_w = move_toward(_w, 1.0 if walks else 0.0, dt * 9.0)
	var want := yaw
	if walks:
		want = atan2(way.x, way.y)
	elif aim != Vector2.ZERO:
		want = atan2(aim.x, aim.y)
	yaw = lerp_angle(yaw, want, 1.0 - exp(-dt * TURN))
	rotation.y = yaw
	if not _hero:
		return
	# Wendet die Figur, zählt nur der Weg nach vorn
	var ahead := far * maxf(0.0, cos(angle_difference(yaw, want))) if walks else 0.0
	_phase = fposmod(_phase + ahead / stride(), 1.0)
	_shot += dt
	if _shot > 0.4 and _an.current_animation != "Shoot":
		_an.play("Shoot")
	if _shot > 0.4:
		_an.seek(0.0, true)   # Waffe im Anschlag
	else:
		_an.advance(dt)
	var tw := 0.0
	if aim != Vector2.ZERO:
		tw = clampf(angle_difference(yaw, atan2(aim.x, aim.y)), -TWIST, TWIST)
	_twist = lerpf(_twist, tw, 1.0 - exp(-dt * 16.0))
	_pose()


## Rückstoß beim Schuss
func shoot() -> void:
	if _hero:
		if _shot > 0.16:
			_an.play("Shoot")
			_an.seek(0.02, true)
			_shot = 0.0
	elif _an.has_animation("Attack"):
		_an.play("Attack", 0.12)
		_an.queue("Walk")


## Bosse gehen gemächlich, ihre Laufbewegung ist für schnelle Läufer gemacht: Schrittweite messen und die Schritte
## verkleinern (Mittelstellung jedes Knochens), damit sie bei ihrem Tempo weder rutschen noch in Zeitlupe gehen
func _measure() -> void:
	const N := 24
	var secs := _an.get_animation("Walk").length
	var lo := {}
	var hi := {}
	_an.play("Walk")
	for k in N:
		_an.seek(secs * k / N, true)
		for b in _sk.get_bone_count():
			var q := _sk.get_bone_pose_rotation(b)
			_mean[b] = q if k == 0 else (_mean[b] as Quaternion).slerp(q, 1.0 / (k + 1))
			var nm := _sk.get_bone_name(b).to_lower()
			if nm.contains("foot"):
				var z := (_sk.transform * _at(b)).z
				lo[b] = minf(lo.get(b, INF), z)
				hi[b] = maxf(hi.get(b, -INF), z)
	var reach := 0.0
	for b in lo:
		reach = maxf(reach, hi[b] - lo[b])
	if reach < 0.02:   # kein Fuß (Schlangenkönigin gleitet)
		pace = height * 0.3
		return
	if reach > height * 0.3:
		_small = 0.55
	# ein Fuß steht etwa 60 % der Runde am Boden
	pace = reach * _small / (secs * 0.6)


## Bosse: ein Bild weiter, far = Weg in Einheiten des Modells
func clip(dt: float, far: float) -> void:
	var walk := _an.current_animation == "Walk"
	_an.advance(clampf(far / pace, 0.0, dt * 3.0) if walk else dt)
	_w = move_toward(_w, 1.0 if walk else 0.0, dt * 6.0)
	if _small < 1.0 and _w > 0.0:
		var keep := lerpf(1.0, _small, _w)
		for b in _mean:
			_sk.set_bone_pose_rotation(b, (_mean[b] as Quaternion).slerp(_sk.get_bone_pose_rotation(b), keep))


## Weg je Doppelschritt
func stride() -> float:
	return (FRONT + BACK) * _leg / DUTY


func _pose() -> void:
	for b in _base:
		if not _mine.has(b) or _sk.get_bone_pose_rotation(b).is_equal_approx(_mine[b]):
			_sk.set_bone_pose_rotation(b, _base[b])   # von der Bewegung nicht berührt: zurück auf Anfang
	var e := smoothstep(0.0, 1.0, _w)
	# Der Körper geht leicht in die Knie und federt zweimal je Doppelschritt
	var dip := (0.13 - 0.05 * cos(TAU * 2.0 * (_phase - DUTY * 0.5))) * _leg * e
	_model.position.y = _y0 - dip
	for i in 2:
		_step(_legs[i], fposmod(_phase + i * 0.5, 1.0), e, dip)
	# Oberkörper: Ziel, leichte Vorlage beim Laufen und Gegenbewegung zu den Beinen
	var sway := sin(TAU * _phase) * 0.12 * e
	_turn(_spine, Basis(Vector3.UP, _twist + sway) * Basis(Vector3.RIGHT, 0.16 * e))
	for b in _base:
		_mine[b] = _sk.get_bone_pose_rotation(b)


## Ein Bein: p < DUTY steht der Fuß am Boden und wandert gleichmäßig nach hinten, danach schwingt er nach vorn
func _step(leg: Dictionary, p: float, e: float, dip: float) -> void:
	var z := 0.0
	var y := 0.0
	var pitch := 0.0   # Fußspitze nach unten positiv
	if p < DUTY:
		var k := p / DUTY
		z = lerpf(FRONT, -BACK, k)
		pitch = lerpf(-0.22, 0.0, smoothstep(0.0, 0.25, k)) + 0.95 * smoothstep(0.45, 1.0, k)
	else:
		var k := (p - DUTY) / (1.0 - DUTY)
		# schwingt mit Schwung los und setzt passend zum Boden wieder auf
		z = lerpf(-BACK, FRONT, smoothstep(0.0, 1.0, k)) - 0.10 * sin(TAU * k)
		y = LIFT * pow(sin(PI * pow(k, 0.8)), 1.3)
		pitch = lerpf(0.95, -0.22, smoothstep(0.15, 0.9, k)) + 0.35 * sin(PI * minf(1.0, k * 1.6))
	var rest: Vector3 = leg["rest"]
	y = y * _leg + maxf(0.0, sin(maxf(0.0, pitch))) * _toe
	var goal := Vector3(rest.x * lerpf(1.0, 0.72, e), rest.y + dip + y * e, rest.z + z * _leg * e)
	var hip := _at(leg["thigh"])
	var way := goal - hip
	var l1: float = leg["l1"]
	var l2: float = leg["l2"]
	var d := clampf(way.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.999)
	var dir := way.normalized()
	# Knie immer nach vorn
	var fore := (Vector3(0, 0, 1) - dir * dir.z).normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	var knee := hip + (dir * ca + fore * sqrt(1.0 - ca * ca)) * l1
	var foot_base := _sk.get_bone_global_pose(leg["foot"]).basis.orthonormalized()
	_point(leg["thigh"], leg["knee"], knee - hip)
	_point(leg["knee"], leg["foot"], hip + dir * d - _at(leg["knee"]))
	_set_global(leg["foot"], Basis(Vector3.RIGHT, pitch * e) * foot_base)


## Knochen b so drehen, dass sein Kind in Richtung to liegt
func _point(b: int, child: int, to: Vector3) -> void:
	var g := _sk.get_bone_global_pose(b)
	var from := (_at(child) - g.origin).normalized()
	_set_global(b, Basis(Quaternion(from, to.normalized())) * g.basis.orthonormalized())


func _turn(b: int, by: Basis) -> void:
	_set_global(b, by * _sk.get_bone_global_pose(b).basis.orthonormalized())


func _set_global(b: int, basis_: Basis) -> void:
	var p := _sk.get_bone_parent(b)
	var parent := _sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis.IDENTITY
	_sk.set_bone_pose_rotation(b, (parent.inverse() * basis_).get_rotation_quaternion())
