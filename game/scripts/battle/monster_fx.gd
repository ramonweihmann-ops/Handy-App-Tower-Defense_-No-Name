class_name MonsterFx
extends RefCounted
## Effekte der Monster-Eigenschaften und Boss-Fähigkeiten (Stand 16.12.2026, Wunsch: „komplexe Explosionen oder
## Schildanimationen statt einfacher Formen“): Explosion aus Feuerball, Rauch, Funken, Glut, Brocken, Druckwelle und
## Brandfleck; Zerspringen eines Schildes in Splitter; Eisatem als Frostschwall. Die Wolken und Lichter sind Teilchen
## mit eigenen Shadern (shaders/fx_wolke, fx_glut, fx_boden), deshalb bewegt sich in jeder Wolke etwas.

const WOLKE := preload("res://shaders/fx_wolke.gdshader")
const GLUT := preload("res://shaders/fx_glut.gdshader")
const BODEN := preload("res://shaders/fx_boden.gdshader")


# --- Explosion --------------------------------------------------------------------------------------------------

## Große Explosion (Explodierer, Lavabrocken). color = Farbe des Feuers, size = 1 etwa Monstergröße.
static func explosion(parent: Node, pos: Vector3, color: Color, size := 1.0) -> void:
	var s := size
	var hot := color.lerp(Color(1.0, 0.92, 0.6), 0.55)
	var deep := Color(color.r * 0.9, color.g * 0.45, color.b * 0.3)
	# 1. Lichtblitz
	var f := _one_shot(parent, pos, 1, 0.26)
	f.mesh = _glow_quad(3.6 * s)
	f.scale_amount_curve = Fx3D._curve([Vector2(0, 0.45), Vector2(0.25, 1.0), Vector2(1, 1.25)])
	f.color_ramp = Fx3D._ramp([Color(1, 1, 0.9, 1), Color(hot.r, hot.g, hot.b, 0.8), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.35, 1.0])
	f.gravity = Vector3.ZERO
	f.emitting = true
	# 2. Feuerball: brodelnde Wolken, die von weißgelb über orange zu Rauch werden
	var b := _one_shot(parent, pos, 16, 0.85)
	b.mesh = _cloud_quad(1.25 * s, true)
	b.lifetime_randomness = 0.3
	b.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	b.emission_sphere_radius = 0.3 * s
	b.direction = Vector3.UP
	b.spread = 180.0
	b.initial_velocity_min = 1.6 * s
	b.initial_velocity_max = 3.6 * s
	b.damping_min = 4.0
	b.damping_max = 6.0
	b.gravity = Vector3(0, 1.6, 0)
	b.angle_min = 0.0
	b.angle_max = 360.0
	b.angular_velocity_min = -50.0
	b.angular_velocity_max = 50.0
	b.scale_amount_min = 0.75
	b.scale_amount_max = 1.2
	b.scale_amount_curve = Fx3D._curve([Vector2(0, 0.35), Vector2(0.18, 1.0), Vector2(1, 1.35)])
	b.color_ramp = Fx3D._ramp([Color(1, 0.98, 0.85, 1), Color(hot.r, hot.g, hot.b, 1), Color(color.r, color.g * 0.8, color.b, 0.95),
		Color(deep.r * 0.45, deep.g * 0.4, deep.b * 0.4, 0.85), Color(0.16, 0.13, 0.12, 0.0)], [0.0, 0.18, 0.48, 0.78, 1.0])
	b.emitting = true
	# 3. Rauchsäule steigt nach dem Feuer auf
	var tree := parent.get_tree()
	tree.create_timer(0.12, false).timeout.connect(func() -> void:
		if not is_instance_valid(parent):
			return
		var r := _one_shot(parent, pos + Vector3(0, 0.25 * s, 0), 10, 1.9)
		r.mesh = _cloud_quad(1.5 * s, false)
		r.explosiveness = 0.7
		r.lifetime_randomness = 0.25
		r.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		r.emission_sphere_radius = 0.45 * s
		r.direction = Vector3.UP
		r.spread = 30.0
		r.initial_velocity_min = 1.0 * s
		r.initial_velocity_max = 2.2 * s
		r.damping_min = 0.8
		r.damping_max = 1.4
		r.gravity = Vector3(0, 0.5, 0)
		r.angle_max = 360.0
		r.angular_velocity_min = -25.0
		r.angular_velocity_max = 25.0
		r.scale_amount_curve = Fx3D._curve([Vector2(0, 0.55), Vector2(1, 1.6)])
		r.color_ramp = Fx3D._ramp([Color(0.3, 0.25, 0.22, 0.0), Color(0.3, 0.26, 0.24, 0.8), Color(0.45, 0.43, 0.43, 0.55), Color(0.55, 0.54, 0.55, 0.0)], [0.0, 0.12, 0.6, 1.0])
		r.emitting = true)
	# 4. Funken: gestreckte Lichtstriche fliegen in alle Richtungen
	var k := _one_shot(parent, pos, 28, 0.5)
	k.mesh = _streak_mesh(0.07 * s, 0.75 * s)
	k.particle_flag_align_y = true
	k.lifetime_randomness = 0.4
	k.direction = Vector3.UP
	k.spread = 110.0
	k.initial_velocity_min = 6.0 * s
	k.initial_velocity_max = 12.0 * s
	k.damping_min = 3.0
	k.damping_max = 5.0
	k.gravity = Vector3(0, -9.0, 0)
	k.scale_amount_curve = Fx3D._curve([Vector2(0, 1.0), Vector2(1, 0.25)])
	k.color_ramp = Fx3D._ramp([Color(1, 1, 0.9, 1), Color(1.0, 0.85, 0.4, 1), Color(color.r, color.g * 0.7, color.b, 0.0)], [0.0, 0.4, 1.0])
	k.emitting = true
	# 5. Glut: kleine Funken, die langsam fallen und flackern
	var e := _one_shot(parent, pos + Vector3(0, 0.2 * s, 0), 18, 1.5)
	e.mesh = _glow_quad(0.22 * s, 0.8)
	e.lifetime_randomness = 0.45
	e.direction = Vector3.UP
	e.spread = 75.0
	e.initial_velocity_min = 2.0 * s
	e.initial_velocity_max = 5.0 * s
	e.damping_min = 1.5
	e.damping_max = 2.5
	e.gravity = Vector3(0, -3.0, 0)
	e.scale_amount_min = 0.6
	e.scale_amount_max = 1.3
	e.color_ramp = Fx3D._ramp([Color(1, 0.9, 0.5, 1), Color(color.r, color.g * 0.8, color.b, 0.9), Color(0.8, 0.15, 0.05, 0.0)], [0.0, 0.5, 1.0])
	e.emitting = true
	# 6. Brocken: dunkle Stücke fliegen im Bogen und drehen sich
	var c := _one_shot(parent, pos, 9, 0.9)
	c.mesh = _chunk_mesh(0.1 * s)
	c.particle_flag_rotate_y = true
	c.direction = Vector3.UP
	c.spread = 55.0
	c.initial_velocity_min = 4.0 * s
	c.initial_velocity_max = 7.5 * s
	c.gravity = Vector3(0, -14.0, 0)
	c.angle_max = 360.0
	c.angular_velocity_min = -540.0
	c.angular_velocity_max = 540.0
	c.scale_amount_min = 0.6
	c.scale_amount_max = 1.4
	c.scale_amount_curve = Fx3D._curve([Vector2(0, 1.0), Vector2(0.85, 1.0), Vector2(1, 0.0)])
	c.color_ramp = Fx3D._ramp([Color(1.0, 0.7, 0.3), Color(0.85, 0.35, 0.1), Color(0.35, 0.22, 0.15)], [0.0, 0.35, 1.0])
	c.emitting = true
	# 7. Druckwelle am Boden und 8. Brandfleck
	var ground := Vector3(pos.x, 0.07, pos.z)
	_ground(parent, ground, 3.4 * s, hot, 0.0, 0.5, Fx.OVER_WALL)
	_ground(parent, Vector3(pos.x, 0.04, pos.z), 1.5 * s, color, 1.0, 2.6, 0)


## Schild zerspringt: Splitter in Schildfarbe fliegen nach außen, dazu ein Lichtring
static func shatter(parent: Node, pos: Vector3, color: Color, radius: float) -> void:
	var p := _one_shot(parent, pos, 26, 0.75)
	p.mesh = _shard_mesh(0.22 * radius)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	p.emission_sphere_radius = radius * 0.9
	p.particle_flag_rotate_y = true
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 6.5
	p.damping_min = 1.0
	p.damping_max = 2.0
	p.gravity = Vector3(0, -9.0, 0)
	p.angle_max = 360.0
	p.angular_velocity_min = -720.0
	p.angular_velocity_max = 720.0
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.3
	p.scale_amount_curve = Fx3D._curve([Vector2(0, 1.0), Vector2(0.7, 0.9), Vector2(1, 0.0)])
	p.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.25, 1.0])
	p.emitting = true
	var g := _one_shot(parent, pos, 14, 0.45)
	g.mesh = _streak_mesh(0.05, 0.5)
	g.particle_flag_align_y = true
	g.direction = Vector3.UP
	g.spread = 180.0
	g.initial_velocity_min = 5.0
	g.initial_velocity_max = 9.0
	g.damping_min = 4.0
	g.damping_max = 6.0
	g.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 0.0)], [0.0, 1.0])
	g.emitting = true
	var f := _one_shot(parent, pos, 1, 0.25)
	f.mesh = _glow_quad(radius * 3.2)
	f.gravity = Vector3.ZERO
	f.scale_amount_curve = Fx3D._curve([Vector2(0, 0.6), Vector2(1, 1.2)])
	f.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 0.0)], [0.0, 1.0])
	f.emitting = true
	_ground(parent, Vector3(pos.x, 0.07, pos.z), radius * 3.0, color, 0.0, 0.4, Fx.OVER_WALL)


## Eisatem: ein Schwall aus Frostwolken und Eiskristallen vom Boss zum Helden, am Ziel eine Frostwolke
static func frost_breath(parent: Node, from: Vector3, to: Vector3) -> void:
	var d := to - from
	var dist := maxf(d.length(), 0.5)
	var life := 0.5
	var p := _one_shot(parent, from, 26, life)
	p.explosiveness = 0.55
	p.mesh = _cloud_quad(0.9, false)
	p.direction = d.normalized()
	p.spread = 4.0
	p.initial_velocity_min = dist / life * 0.85
	p.initial_velocity_max = dist / life * 1.0
	p.gravity = Vector3.ZERO
	p.angle_max = 360.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.scale_amount_curve = Fx3D._curve([Vector2(0, 0.35), Vector2(1, 1.5)])
	p.color_ramp = Fx3D._ramp([Color(0.85, 0.97, 1.0, 0.0), Color(0.75, 0.93, 1.0, 0.85), Color(0.9, 0.98, 1.0, 0.6), Color(1, 1, 1, 0.0)], [0.0, 0.1, 0.7, 1.0])
	p.emitting = true
	var k := _one_shot(parent, from, 30, life)
	k.explosiveness = 0.5
	k.mesh = _streak_mesh(0.06, 0.55)
	k.particle_flag_align_y = true
	k.direction = d.normalized()
	k.spread = 7.0
	k.initial_velocity_min = dist / life * 0.9
	k.initial_velocity_max = dist / life * 1.1
	k.gravity = Vector3.ZERO
	k.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(0.55, 0.88, 1.0, 1.0), Color(0.4, 0.75, 1.0, 0.0)], [0.0, 0.6, 1.0])
	k.emitting = true
	parent.get_tree().create_timer(life * 0.8, false).timeout.connect(func() -> void:
		if not is_instance_valid(parent):
			return
		var q := _one_shot(parent, to, 12, 0.9)
		q.mesh = _cloud_quad(1.1, false)
		q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		q.emission_sphere_radius = 0.5
		q.direction = Vector3.UP
		q.spread = 180.0
		q.initial_velocity_min = 1.0
		q.initial_velocity_max = 2.4
		q.damping_min = 3.0
		q.damping_max = 4.0
		q.angle_max = 360.0
		q.scale_amount_curve = Fx3D._curve([Vector2(0, 0.5), Vector2(1, 1.4)])
		q.color_ramp = Fx3D._ramp([Color(1, 1, 1, 0.95), Color(0.7, 0.92, 1.0, 0.7), Color(0.85, 0.95, 1.0, 0.0)], [0.0, 0.4, 1.0])
		q.emitting = true
		shatter(parent, to, Color(0.6, 0.9, 1.0), 0.6))


# --- Hilfen -----------------------------------------------------------------------------------------------------

static func _one_shot(parent: Node, pos: Vector3, amount: int, life: float) -> CPUParticles3D:
	var p := Fx3D._one_shot(parent, pos, amount, life)
	p.use_fixed_seed = true
	Fx._seed += 1
	p.seed = Fx._seed
	p.anim_offset_min = 0.0
	p.anim_offset_max = 1.0   # eigener Zufallswert je Teilchen für die Shader (INSTANCE_CUSTOM.z)
	p.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	return p


## Flache Bodenscheibe mit fx_boden (kind 0 Druckwelle, 1 Brandfleck), läuft in `life` Sekunden ab
static func _ground(parent: Node, pos: Vector3, size: float, tint: Color, kind: float, life: float, prio: int) -> void:
	var m := MeshInstance3D.new()
	m.mesh = _plane(prio)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	m.global_position = pos
	m.scale = Vector3(size, 1.0, size)
	Fx._seed += 1
	m.set_instance_shader_parameter("tint", tint)
	m.set_instance_shader_parameter("kind", kind)
	m.set_instance_shader_parameter("seed", float(Fx._seed % 17) * 0.37)
	m.set_instance_shader_parameter("progress", 0.0)
	var tw := m.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_instance_shader_parameter("progress", v), 0.0, 1.0, life)
	tw.tween_callback(m.queue_free)


static func _plane(prio: int) -> Mesh:
	return Fx.shared_mesh("mfx_boden:%d" % prio, func() -> Mesh:
		var q := PlaneMesh.new()
		q.size = Vector2(2.0, 2.0)
		var sm := ShaderMaterial.new()
		sm.shader = BODEN
		sm.render_priority = prio
		q.material = sm
		return q)


static func _cloud_quad(size: float, hot: bool) -> Mesh:
	return Fx.shared_mesh("mfx_wolke:%.2f:%d" % [size, int(hot)], func() -> Mesh:
		var q := QuadMesh.new()
		q.size = Vector2(size, size)
		var sm := ShaderMaterial.new()
		sm.shader = WOLKE
		sm.set_shader_parameter("hot", 1.0 if hot else 0.0)
		sm.set_shader_parameter("erode", 0.8 if hot else 0.6)
		sm.render_priority = Fx.OVER_WALL + (1 if hot else 0)
		q.material = sm
		return q)


static func _glow_quad(size: float, flicker := 0.0) -> Mesh:
	return Fx.shared_mesh("mfx_glut:%.2f:%.1f" % [size, flicker], func() -> Mesh:
		var q := QuadMesh.new()
		q.size = Vector2(size, size)
		var sm := ShaderMaterial.new()
		sm.shader = GLUT
		sm.set_shader_parameter("flicker", flicker)
		sm.render_priority = Fx.OVER_WALL + 2
		q.material = sm
		return q)


## Gestreckter Funke: zwei gekreuzte Streifen entlang Y, damit er aus jeder Richtung sichtbar ist
static func _streak_mesh(w: float, h: float) -> Mesh:
	return Fx.shared_mesh("mfx_funke:%.2f:%.2f" % [w, h], func() -> Mesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for axis in [Vector3(w * 0.5, 0, 0), Vector3(0, 0, w * 0.5)]:
			var a: Vector3 = axis
			var top := Vector3(0, h * 0.5, 0)
			var quad := [[-a - top, Vector2(0, 1)], [a - top, Vector2(1, 1)], [a + top, Vector2(1, 0)], [-a + top, Vector2(0, 0)]]
			for i in [0, 1, 2, 0, 2, 3]:
				st.set_uv(quad[i][1])
				st.add_vertex(quad[i][0])
		var m := st.commit()
		var sm := ShaderMaterial.new()
		sm.shader = GLUT
		sm.set_shader_parameter("streak", true)
		sm.render_priority = Fx.OVER_WALL + 2
		m.surface_set_material(0, sm)
		return m)


## Gesteinsbrocken: kantiger Block, beleuchtet, Farbe aus der Farbrampe (glüht kurz nach)
static func _chunk_mesh(r: float) -> Mesh:
	return Fx.shared_mesh("mfx_brocken:%.2f" % r, func() -> Mesh:
		var b := PrismMesh.new()
		b.size = Vector3(r * 1.6, r * 1.2, r * 1.3)
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.roughness = 0.9
		m.emission_enabled = true
		m.emission = Color(0.25, 0.08, 0.02)
		m.render_priority = Fx.OVER_WALL
		b.material = m
		return b)


## Schildsplitter: dünnes, leuchtendes Dreieck
static func _shard_mesh(r: float) -> Mesh:
	return Fx.shared_mesh("mfx_splitter:%.2f" % r, func() -> Mesh:
		var b := PrismMesh.new()
		b.size = Vector3(r, r * 1.4, r * 0.12)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.vertex_color_use_as_albedo = true
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.render_priority = Fx.OVER_WALL + 1
		b.material = m
		return b)
