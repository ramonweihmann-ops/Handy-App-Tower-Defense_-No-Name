class_name SpaceRunner
extends Node3D
## Eine Figur der Weltraumschlacht als echtes 3D-Modell mit richtiger Laufbewegung (Rückmeldung zum Mockup, 24.12.2026:
## „Die Beine springen und laufen nicht in die richtige Richtung“). Die Helden-Modelle haben keine Laufbewegung, deshalb
## führt dieses Skript die Füße: Der Fuß am Boden wandert genau so schnell nach hinten, wie die Figur vorankommt, und
## rutscht deshalb nicht. Knie und Hüfte folgen dem Fuß. Der Blick gehört dem Ziel: Der Oberkörper dreht sich höchstens 35°
## gegen die Hüfte, den Rest dreht der ganze Körper mit. Der Held läuft dann schräg, seitwärts oder rückwärts weiter
## (Rückmeldung 25.12.2026: „Hüfte mehr als 90 Grad gedreht“, „Atem kommt, Kopf schaut schon woanders hin“).
## Bosse bringen ihre Bewegungen mit (Walk, Attack).

## Fuß vor und hinter der Hüfte (Anteil der Beinlänge) und Anteil des Schritts am Boden
const FRONT := 0.40
const BACK := 0.62
const DUTY := 0.31
const LIFT := 0.34
## So weit dreht sich der Oberkörper höchstens gegen die Hüfte
const TWIST := 0.61
const TURN := 13.0
const TURN_AIM := 19.0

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
var _dir := 0.0            # Laufrichtung, vom Körper aus gesehen (0 = vorwärts, PI = rückwärts)
var _back := false
var _arm := {}             # Schussarm, der näher an den Körper geholt wird (Mister Smoking)
var _leg := 0.5
var _y0 := 0.0
var _toe := 0.14
var _shot := 9.0
## Bosse: Weg je Sekunde bei normaler Laufbewegung und wie groß die Schritte sind (Anteil der mitgebrachten)
var pace := 1.0
var _small := 1.0
var _mean := {}
## Bewegung im Stand und beim Angriff; _nod = Kopfnicken beim Bellen
var _rest := "Shoot"
var _act := "Shoot"
var _nod := 0.0
## Vierbeiner (Fünkchen): Pfoten mit eigenen Gelenken (tools/heroes/fuenkchen_beine.py), Kopf und Rumpf
var _paws: Array = []      # je Bein: paw, thigh, rest (Pfote), hip (Hüfte), off (Takt)
var _head := -1
var _tail := {}
var _body := -1
var _body_at := Vector3.ZERO
var _mine_at := Vector3.INF

## Trab: Weg einer Pfote am Boden, Anteil des Schritts am Boden, Höhe beim Vorschwingen; das Maul am Modell
const TROT := {"FL": 0.0, "HR": 0.95, "FR": 0.5, "HL": 0.45}
const PAW_WAY := 0.46
const PAW_DUTY := 0.42
const PAW_LIFT := 0.17
## Schwanz in der Arena aufgestellt (Drehung je Glied), sonst ragt der Kristall aus dem Bildausschnitt
const TAIL := {"Tail3": 0.34, "Tail4": 0.38, "Tail5": 0.38}
const MOUTH := Vector3(0, 1.24, 0.70)

## Pistole vor der Brust statt am ausgestreckten Arm neben dem Körper: Lage der Hand (Einheiten des Modells)
const GUN := {"agent": Vector3(-0.07, 0.98, 0.36)}

## Die Helden zum Freischalten haben andere Knochennamen als die ersten vier
const NAMES := {"mixamorig_LeftFoot": ["Foot.L", "Foot_L"], "mixamorig_RightFoot": ["Foot.R", "Foot_R"], "mixamorig_Spine2": ["Chest"]}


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
	if not _an.has_animation("Shoot"):
		_act = "Idle"   # Bello bellt: Oberkörper nickt nach vorn, der Rotor dreht weiter
		_rest = "Idle"
	if _an.has_animation("Idle"):
		_an.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	if _sk.find_bone("Paw.FL") >= 0:
		_rest = "Idle"
		_an.play("Idle")
		_an.seek(0.0, true)
		# im Trab gehen die Pfoten über Kreuz zusammen, die hinteren setzen einen Hauch später auf
		for k in TROT:
			var paw := _sk.find_bone("Paw." + k)
			var thigh := _sk.find_bone("Thigh." + k)
			_paws.append({"paw": paw, "thigh": thigh, "rest": _sk.get_bone_global_rest(paw).origin,
				"hip": _sk.get_bone_global_rest(thigh).origin, "off": TROT[k]})
		_head = _sk.find_bone("Head")
		_body = _sk.find_bone("Body")
		_body_at = _sk.get_bone_pose_position(_body)
		for k in TAIL:
			_tail[_sk.find_bone(k)] = TAIL[k]
		_model.position.z = 0.15
		for k in [_head, _body] + _tail.keys():
			_base[k] = _sk.get_bone_pose_rotation(k)
		return
	_an.play(_rest)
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
	if GUN.has(id):
		var up := _sk.find_bone("UpperArm.R")
		var fore := _sk.find_bone("ForeArm.R")
		var hand := _sk.find_bone("Hand.R")
		_arm = {"up": up, "fore": fore, "hand": hand, "l1": _at(up).distance_to(_at(fore)), "l2": _at(fore).distance_to(_at(hand)), "rest": _at(hand)}
		for k in [up, fore, hand]:
			_base[k] = _sk.get_bone_pose_rotation(k)


func _bone(n: String) -> int:
	for k in [n, n.replace("mixamorig_", "mixamorig:")] + NAMES.get(n, []):
		var b := _sk.find_bone(k)
		if b >= 0:
			return b
	return -1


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
	var way_yaw := atan2(way.x, way.y)
	if aim != Vector2.ZERO:
		want = atan2(aim.x, aim.y)
		if walks and _hero:
			# Hüfte so nah an der Laufrichtung wie möglich, aber nie weiter vom Ziel weg, als der Oberkörper sich drehen darf
			var to := angle_difference(way_yaw, want)
			_back = absf(to) > (1.35 if _back else 1.8)
			var legs := way_yaw + (PI if _back else 0.0)
			to = angle_difference(legs, want)
			want = legs + signf(to) * maxf(0.0, absf(to) - TWIST * 0.8)
	elif walks:
		want = way_yaw
		_back = false
	yaw = lerp_angle(yaw, want, 1.0 - exp(-dt * (TURN if aim == Vector2.ZERO else TURN_AIM)))
	rotation.y = yaw
	if not _hero:
		return
	if walks:
		_dir = angle_difference(yaw, way_yaw)
		_phase = fposmod(_phase + far / (stride() * _short()), 1.0)
	_shot += dt
	_nod = maxf(0.0, _nod - dt * 5.0)
	if _shot > 0.4 and _an.current_animation != _rest:
		_an.play(_rest, 0.0 if _paws.is_empty() else 0.15)
	if _rest == "Idle":
		_an.advance(dt)
	elif _shot > 0.4:
		_an.seek(0.0, true)   # Waffe im Anschlag
	else:
		_an.advance(dt)
	var tw := 0.0
	if aim != Vector2.ZERO:
		tw = clampf(angle_difference(yaw, atan2(aim.x, aim.y)), -TWIST, TWIST)
	_twist = lerpf(_twist, tw, 1.0 - exp(-dt * TURN_AIM))
	if _paws.is_empty():
		_pose()
	else:
		_trot()


## Im Moment des Angriffs schaut die Figur schon fast ganz zum Ziel, damit nichts aus dem Rücken kommt
func face(aim: Vector2) -> void:
	if aim == Vector2.ZERO:
		return
	var to := atan2(aim.x, aim.y)
	var off := angle_difference(yaw + _twist, to)
	if absf(off) > 0.5:
		yaw += off - signf(off) * 0.5


## Rückstoß beim Schuss
func shoot() -> void:
	if _hero:
		if _act == "Idle":
			_nod = 1.0
		elif _shot > 0.16:
			_an.play(_act)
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
	if not _paws.is_empty():
		return PAW_WAY / PAW_DUTY
	return (FRONT + BACK) * _leg / DUTY


## Seitwärts werden die Schritte kürzer, damit sich die Beine nicht kreuzen
func _short() -> float:
	return 1.0 - 0.45 * absf(sin(_dir))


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
	if not _arm.is_empty():
		_aim_arm()
	# Oberkörper: Ziel, leichte Vorlage beim Laufen und Gegenbewegung zu den Beinen
	var sway := sin(TAU * _phase) * 0.12 * e
	_turn(_spine, Basis(Vector3.UP, _twist + sway) * Basis(Vector3.RIGHT, 0.16 * e * cos(_dir) + 0.45 * sin(PI * _nod)))
	for b in _base:
		_mine[b] = _sk.get_bone_pose_rotation(b)


## Vierbeiner im Trab: Die Pfoten am Boden wandern genau so schnell nach hinten, wie die Figur vorankommt, der Oberschenkel
## zeigt immer zur Pfote, der Rumpf federt zweimal je Schritt und der Kopf schaut zum Ziel
func _trot() -> void:
	for b in _base:
		if _mine.has(b) and _sk.get_bone_pose_rotation(b).is_equal_approx(_mine[b]):
			_sk.set_bone_pose_rotation(b, _base[b])
	if _sk.get_bone_pose_position(_body).is_equal_approx(_mine_at):
		_sk.set_bone_pose_position(_body, _body_at)
	var e := smoothstep(0.0, 1.0, _w)
	var bob := (0.035 * cos(TAU * 2.0 * (_phase - PAW_DUTY * 0.5)) - 0.02) * -e
	_sk.set_bone_pose_position(_body, _sk.get_bone_pose_position(_body) + Vector3(0, bob, 0))
	_turn(_body, Basis(Vector3.BACK, 0.05 * e * sin(TAU * _phase)) * Basis(Vector3.RIGHT, 0.05 * e * cos(_dir)))
	_turn(_head, Basis(Vector3.UP, _twist) * Basis(Vector3.RIGHT, 0.04 * e * cos(TAU * 2.0 * _phase)))
	for b in _tail:
		_turn(b, Basis(Vector3.RIGHT, _tail[b]) * Basis(Vector3.UP, 0.07 * e * sin(TAU * _phase - b * 0.8)))
	for leg in _paws:
		var p := fposmod(_phase + float(leg["off"]), 1.0)
		var z := 0.0
		var y := 0.0
		var pitch := 0.0
		if p < PAW_DUTY:
			var k := p / PAW_DUTY
			z = lerpf(0.5, -0.5, k)
			pitch = 0.45 * smoothstep(0.6, 1.0, k)
		else:
			var k := (p - PAW_DUTY) / (1.0 - PAW_DUTY)
			z = lerpf(-0.5, 0.5, smoothstep(0.0, 1.0, k)) - 0.08 * sin(TAU * k)
			y = PAW_LIFT * sin(PI * pow(k, 0.85))
			pitch = lerpf(0.45, 0.0, smoothstep(0.2, 0.9, k)) + 0.35 * sin(PI * k)
		pitch *= cos(_dir) * e
		z *= PAW_WAY * _short() * e
		y = y * e + maxf(0.0, sin(maxf(0.0, pitch))) * 0.16
		var at: Vector3 = leg["rest"] + Vector3(z * sin(_dir), y, z * cos(_dir))
		var root := _sk.get_bone_global_pose(_sk.get_bone_parent(leg["paw"]))
		var local := root.affine_inverse() * Transform3D(Basis(Vector3.RIGHT, pitch), at)
		_sk.set_bone_pose_position(leg["paw"], local.origin)
		_sk.set_bone_pose_rotation(leg["paw"], local.basis.get_rotation_quaternion())
		_sk.reset_bone_pose(leg["thigh"])
		var hip := _sk.get_bone_global_pose(leg["thigh"])
		var from: Vector3 = hip.basis.orthonormalized() * ((leg["rest"] as Vector3) - (leg["hip"] as Vector3))
		_turn(leg["thigh"], Basis(Quaternion(from.normalized(), (at - hip.origin).normalized())))
	for b in _base:
		_mine[b] = _sk.get_bone_pose_rotation(b)
	_mine_at = _sk.get_bone_pose_position(_body)


## Wo das Maul gerade ist (Einheiten des Modells, mitgedreht), damit der Flammenatem genau dort beginnt
func mouth() -> Vector3:
	var p := MOUTH
	if _head >= 0:
		p = _sk.get_bone_global_pose(_head) * (_sk.get_bone_global_rest(_head).affine_inverse() * MOUTH)
	return (p + _model.position).rotated(Vector3.UP, yaw)


## Fußpunkte in Einheiten des Modells, ohne Drehung des Körpers (für tests/space_check.gd)
func feet() -> Array[Vector3]:
	var out: Array[Vector3] = []
	for l in _legs:
		out.append(_at(l["foot"]) + _model.position)
	for l in _paws:
		out.append(_at(l["paw"]) + _model.position)
	return out


## Die Hand mit der Pistole vor die Brust führen; der Rückstoß aus der Schussbewegung bleibt erhalten
func _aim_arm() -> void:
	var goal: Vector3 = GUN[id] + _at(_arm["hand"]) - (_arm["rest"] as Vector3)
	var hold := _sk.get_bone_global_pose(_arm["hand"]).basis.orthonormalized()
	var from := _at(_arm["up"])
	var way := goal - from
	var l1: float = _arm["l1"]
	var l2: float = _arm["l2"]
	var d := clampf(way.length(), absf(l1 - l2) + 0.01, (l1 + l2) * 0.999)
	var dir := way.normalized()
	# Ellbogen nach unten und etwas nach außen
	var out := Vector3(-0.5, -1.0, -0.1)
	out = (out - dir * out.dot(dir)).normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	_point(_arm["up"], _arm["fore"], (dir * ca + out * sqrt(1.0 - ca * ca)) * l1)
	_point(_arm["fore"], _arm["hand"], from + dir * d - _at(_arm["fore"]))
	_set_global(_arm["hand"], hold)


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
	pitch *= cos(_dir)
	y = y * _leg + maxf(0.0, sin(maxf(0.0, pitch))) * _toe
	z *= _short()
	var goal := Vector3(rest.x * lerpf(1.0, 0.72 + 0.28 * absf(sin(_dir)), e) + z * _leg * e * sin(_dir), rest.y + dip + y * e, rest.z + z * _leg * e * cos(_dir))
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
