class_name WarnRing
extends MeshInstance3D
## Warnring am Boden (Boss-Fähigkeiten, Monster-Baukasten): zeigt etwa 1 s vorher, wo gleich etwas einschlägt.
## Shader fx_warnring: dunkle Kontur (auch auf Eis und Schnee gut zu sehen), leuchtendes Band mit laufenden
## Streifen, Wellen nach innen und eine Füllung, die bis zum Rand wächst. Danach ruft er `done` auf.

var radius := 1.0
var duration := 1.0
var color := Color(1.0, 0.25, 0.2)
var done := Callable()
var _t := 0.0


static func spawn(parent: Node, pos: Vector3, radius_: float, duration_: float, color_: Color, done_: Callable) -> WarnRing:
	var w := WarnRing.new()
	w.radius = radius_
	w.duration = duration_
	w.color = color_
	w.done = done_
	w.mesh = _plane()
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(w)
	w.global_position = Vector3(pos.x, 0.06, pos.z)
	w.scale = Vector3(radius_, 1.0, radius_) * 0.6
	w.set_instance_shader_parameter("tint", color_)
	w.set_instance_shader_parameter("progress", 0.0)
	return w


static func _plane() -> Mesh:
	return Fx.shared_mesh("warnring", func() -> Mesh:
		var q := PlaneMesh.new()
		q.size = Vector2(2.0, 2.0)
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/fx_warnring.gdshader")
		sm.render_priority = Fx.OVER_WALL
		q.material = sm
		return q)


func _process(delta: float) -> void:
	_t += delta
	var p := clampf(_t / maxf(0.01, duration), 0.0, 1.0)
	# kurz aufploppen, dann stehen
	var pop := minf(1.0, _t / 0.15)
	scale = Vector3(radius, 1.0, radius) * lerpf(0.6, 1.0, 1.0 - pow(1.0 - pop, 3.0))
	set_instance_shader_parameter("progress", p)
	if _t >= duration:
		set_process(false)
		if done.is_valid():
			done.call()
		queue_free()
