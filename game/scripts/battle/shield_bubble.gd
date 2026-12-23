class_name ShieldBubble
extends MeshInstance3D
## Schildkugel um ein Monster (shaders/fx_schild.gdshader): Schale als Energieschild mit Waben, Magmapanzer des
## Lava-Golems als glühende Lavahaut (lava = true). Treffer lassen Kreise über die Kugel laufen, beim Zerbrechen
## blitzt sie auf und zerspringt in Splitter (MonsterFx.shatter).

const SHIELD_COL := Color(0.15, 0.55, 1.0)
const LAVA_COL := Color(1.0, 0.38, 0.06)

var color := SHIELD_COL
var radius := 1.0
var _strength := 1.0
var _shown := 0.0
var _target := 1.0
var _hit := 1.0
var _ending := false
var _t := 0.0
var _flash_only := false
var _flash := 0.0


## Hängt die Kugel an das Monster: Mitte auf Höhe des Körpers, groß genug für das ganze Modell
## col: eigene Farbe (Schutzschild des Beschützers), sonst Schalenblau oder Lava
static func attach(e: Enemy, lava := false, col := Color(0, 0, 0, 0)) -> ShieldBubble:
	var s := ShieldBubble.new()
	s.color = col if col.a > 0.0 else (LAVA_COL if lava else SHIELD_COL)
	var sz := e.size
	s.radius = sz * 0.72 + 0.2
	s.position = Vector3(0, sz * 0.6, 0)
	s.scale = Vector3(s.radius, s.radius * 1.08, s.radius)
	s.mesh = _sphere()
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	e.add_child(s)
	s.set_instance_shader_parameter("tint", s.color)
	s.set_instance_shader_parameter("lava", 1.0 if lava else 0.0)
	s.set_instance_shader_parameter("strength", 0.0)
	s.set_instance_shader_parameter("hit_t", 1.0)
	return s


static func _sphere() -> Mesh:
	return Fx.shared_mesh("schildkugel", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 1.0
		m.height = 2.0
		m.radial_segments = 28
		m.rings = 14
		var sm := ShaderMaterial.new()
		sm.shader = preload("res://shaders/fx_schild.gdshader")
		sm.render_priority = Fx.OVER_WALL - 1
		m.material = sm
		return m)


## Stärke 0–1 (Anteil der Schale)
func set_strength(v: float) -> void:
	_target = clampf(v, 0.0, 1.0)


## Treffer: Kreise laufen von der Seite des Schützen (vorn, zur Mauer) über die Kugel
func hit() -> void:
	if _hit < 0.35:
		return
	_hit = 0.0
	Fx._seed += 1
	var a := float(Fx._seed % 9) * 0.7
	set_instance_shader_parameter("hit_dir", Vector3(sin(a) * 0.6, 0.25 + 0.2 * cos(a * 1.3), 1.0).normalized())


## Kraftfeld: leuchtet nur auf, solange Schüsse abprallen, sonst unsichtbar
func flash() -> void:
	_flash_only = true
	_flash = 0.5
	_shown = 1.5   # sofort hell, nicht erst einblenden
	visible = true
	hit()


## Schild bricht: kurz hell aufblähen, dann Splitter
func shatter(battle: Node) -> void:
	if _ending:
		return
	_ending = true
	var at := global_position
	var r := global_transform.basis.get_scale().x
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_method(func(v: float) -> void: set_instance_shader_parameter("strength", v), 1.0, 1.9, 0.1)
	tw.tween_property(self, "scale", scale * 1.25, 0.12).set_ease(Tween.EASE_OUT)
	tw.chain().tween_callback(func() -> void:
		if is_instance_valid(battle):
			MonsterFx.shatter(battle, at, color, r)
		queue_free())


## Langsam ausblenden (Magmapanzer vorbei, Monster stirbt)
func fade_out() -> void:
	if _ending:
		return
	_ending = true
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: set_instance_shader_parameter("strength", v), _shown, 0.0, 0.35)
	tw.tween_callback(queue_free)


func _process(delta: float) -> void:
	if _ending:
		return
	_t += delta
	if _flash_only:
		_flash -= delta
		visible = _flash > 0.0
		_target = clampf(_flash / 0.35, 0.0, 1.0) * 1.5
	# einblenden, danach der Stärke folgen
	_shown = move_toward(_shown, _target, delta * (6.0 if _flash_only else 3.0))
	set_instance_shader_parameter("strength", maxf(_shown, 0.18 if _target > 0.0 else 0.0))
	if _hit < 1.0:
		_hit = minf(1.0, _hit + delta * 2.2)
		set_instance_shader_parameter("hit_t", _hit)
