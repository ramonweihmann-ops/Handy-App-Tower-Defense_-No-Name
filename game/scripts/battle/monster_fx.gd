class_name MonsterFx
extends RefCounted
## Effekte der Monster-Eigenschaften und Boss-Fähigkeiten (Stand 16.12.2026, Wunsch: „komplexe Explosionen oder
## Schildanimationen statt einfacher Formen“): Explosion aus Feuerball, Rauch, Funken, Glut, Brocken, Druckwelle und
## Brandfleck; Zerspringen eines Schildes in Splitter; Eisatem als Frostschwall. Die Wolken und Lichter sind Teilchen
## mit eigenen Shadern (shaders/fx_wolke, fx_glut, fx_boden), deshalb bewegt sich in jeder Wolke etwas.

const WOLKE := preload("res://shaders/fx_wolke.gdshader")
const GLUT := preload("res://shaders/fx_glut.gdshader")
const BODEN := preload("res://shaders/fx_boden.gdshader")
const PORTAL := preload("res://shaders/fx_portal.gdshader")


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
	var smoke := b.create_tween()   # am Feuerball: endet der Kampf vorher, entfällt der Rauch
	smoke.tween_interval(0.12)
	smoke.tween_callback(func() -> void:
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
	stream(parent, from, to, Color(0.75, 0.93, 1.0), 0.5, 0.9, func() -> void:
		shatter(parent, to, Color(0.6, 0.9, 1.0), 0.6))


## Schwall aus Wolken und Lichtstrichen von from nach to (Eisatem, Heilstrahl, Fluch, Schildgabe); am Ziel bauscht
## sich eine Wolke auf, danach läuft done
static func stream(parent: Node, from: Vector3, to: Vector3, color: Color, life := 0.45, size := 0.6, done := Callable()) -> void:
	var d := to - from
	var dist := maxf(d.length(), 0.5)
	var light := color.lerp(Color(1, 1, 1), 0.5)
	var p := _one_shot(parent, from, int(10 + dist * 1.6), life)
	p.explosiveness = 0.55
	p.mesh = _cloud_quad(size, false)
	p.direction = d.normalized()
	p.spread = 4.0
	p.initial_velocity_min = dist / life * 0.85
	p.initial_velocity_max = dist / life * 1.0
	p.gravity = Vector3.ZERO
	p.angle_max = 360.0
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.scale_amount_curve = Fx3D._curve([Vector2(0, 0.35), Vector2(1, 1.5)])
	p.color_ramp = Fx3D._ramp([Color(light.r, light.g, light.b, 0.0), Color(color.r, color.g, color.b, 0.85), Color(light.r, light.g, light.b, 0.6), Color(1, 1, 1, 0.0)], [0.0, 0.1, 0.7, 1.0])
	p.emitting = true
	var k := _one_shot(parent, from, int(12 + dist * 1.8), life)
	k.explosiveness = 0.5
	k.mesh = _streak_mesh(0.06 * size / 0.6, 0.55 * size / 0.6)
	k.particle_flag_align_y = true
	k.direction = d.normalized()
	k.spread = 7.0
	k.initial_velocity_min = dist / life * 0.9
	k.initial_velocity_max = dist / life * 1.1
	k.gravity = Vector3.ZERO
	k.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.6, 1.0])
	k.emitting = true
	var tw := k.create_tween()   # am Teilchen: endet der Kampf vorher, entfällt der Aufprall
	tw.tween_interval(life * 0.8)
	tw.tween_callback(func() -> void:
		var q := _one_shot(parent, to, 12, 0.9)
		q.mesh = _cloud_quad(size * 1.2, false)
		q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		q.emission_sphere_radius = 0.5 * size / 0.6
		q.direction = Vector3.UP
		q.spread = 180.0
		q.initial_velocity_min = 1.0
		q.initial_velocity_max = 2.4
		q.damping_min = 3.0
		q.damping_max = 4.0
		q.angle_max = 360.0
		q.scale_amount_curve = Fx3D._curve([Vector2(0, 0.5), Vector2(1, 1.4)])
		q.color_ramp = Fx3D._ramp([Color(1, 1, 1, 0.95), Color(color.r, color.g, color.b, 0.7), Color(light.r, light.g, light.b, 0.0)], [0.0, 0.4, 1.0])
		q.emitting = true
		if done.is_valid():
			done.call())


## Staub- oder Rauchwolke, die sich aufbauscht (Gräber taucht ab und auf, Samen keimt, Teilung, Landung).
## dust = erdige Brocken fliegen mit
static func puff(parent: Node, pos: Vector3, color: Color, size := 1.0, dust := false) -> void:
	var c := _one_shot(parent, pos, 12, 0.8)
	c.mesh = _cloud_quad(1.0 * size, false)
	c.lifetime_randomness = 0.3
	c.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	c.emission_sphere_radius = 0.35 * size
	c.direction = Vector3.UP
	c.spread = 80.0
	c.initial_velocity_min = 1.2 * size
	c.initial_velocity_max = 3.0 * size
	c.damping_min = 3.0
	c.damping_max = 5.0
	c.gravity = Vector3(0, 0.6, 0)
	c.angle_max = 360.0
	c.angular_velocity_min = -60.0
	c.angular_velocity_max = 60.0
	c.scale_amount_min = 0.7
	c.scale_amount_max = 1.2
	c.scale_amount_curve = Fx3D._curve([Vector2(0, 0.4), Vector2(0.3, 1.0), Vector2(1, 1.5)])
	c.color_ramp = Fx3D._ramp([Color(color.r, color.g, color.b, 0.0), Color(color.r, color.g, color.b, 0.85), Color(color.r * 0.8, color.g * 0.8, color.b * 0.8, 0.5), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.12, 0.6, 1.0])
	c.emitting = true
	if dust:
		var b := _one_shot(parent, pos, 10, 0.7)
		b.mesh = _chunk_mesh(0.08 * size)
		b.particle_flag_rotate_y = true
		b.direction = Vector3.UP
		b.spread = 50.0
		b.initial_velocity_min = 3.0 * size
		b.initial_velocity_max = 5.5 * size
		b.gravity = Vector3(0, -14.0, 0)
		b.angle_max = 360.0
		b.angular_velocity_min = -540.0
		b.angular_velocity_max = 540.0
		b.scale_amount_min = 0.6
		b.scale_amount_max = 1.3
		b.scale_amount_curve = Fx3D._curve([Vector2(0, 1.0), Vector2(0.85, 1.0), Vector2(1, 0.0)])
		var dk := color.darkened(0.45)
		b.color_ramp = Fx3D._ramp([color, dk, dk], [0.0, 0.5, 1.0])
		b.emitting = true
	else:
		sparkle(parent, pos + Vector3(0, 0.2 * size, 0), color.lerp(Color(1, 1, 1), 0.4), int(10 * size), 0.5 * size)
	_ground(parent, Vector3(pos.x, 0.06, pos.z), 2.2 * size, color, 0.0, 0.45, Fx.OVER_WALL)


## Aufsteigende, flackernde Lichtpunkte (Heilung, Glitzern, Fluch)
static func sparkle(parent: Node, pos: Vector3, color: Color, n := 12, radius := 0.5, rise := 1.6) -> void:
	var e := _one_shot(parent, pos, n, 0.9)
	e.mesh = _glow_quad(0.2, 0.8)
	e.explosiveness = 0.6
	e.lifetime_randomness = 0.4
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	e.emission_sphere_radius = radius
	e.direction = Vector3.UP if rise >= 0.0 else Vector3.DOWN
	e.spread = 25.0
	e.initial_velocity_min = absf(rise) * 0.6
	e.initial_velocity_max = absf(rise) * 1.2
	e.damping_min = 0.5
	e.damping_max = 1.0
	e.gravity = Vector3.ZERO
	e.scale_amount_min = 0.6
	e.scale_amount_max = 1.4
	e.scale_amount_curve = Fx3D._curve([Vector2(0, 0.2), Vector2(0.25, 1.0), Vector2(1, 0.0)])
	e.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.3, 1.0])
	e.emitting = true


## Lichtring läuft über den Boden, dazu steigt ein Kranz aus Lichtpunkten am Rand auf (Heiler, Anführer, Störung)
static func ring(parent: Node, pos: Vector3, radius: float, color: Color) -> void:
	_ground(parent, Vector3(pos.x, 0.07, pos.z), radius * 2.0, color, 0.0, 0.6, Fx.OVER_WALL)
	var e := _one_shot(parent, Vector3(pos.x, 0.15, pos.z), 22, 0.8)
	e.mesh = _glow_quad(0.22, 0.6)
	e.explosiveness = 0.8
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	e.emission_ring_axis = Vector3.UP
	e.emission_ring_radius = radius * 0.8
	e.emission_ring_inner_radius = radius * 0.6
	e.emission_ring_height = 0.05
	e.direction = Vector3.UP
	e.spread = 15.0
	e.initial_velocity_min = 1.0
	e.initial_velocity_max = 2.2
	e.damping_min = 1.0
	e.damping_max = 2.0
	e.gravity = Vector3.ZERO
	e.scale_amount_curve = Fx3D._curve([Vector2(0, 0.3), Vector2(0.3, 1.0), Vector2(1, 0.0)])
	e.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.35, 1.0])
	e.emitting = true


## Wirbelndes Portal (Portalspringer): eine Portalscheibe öffnet sich und dreht sich, Wolken kreisen nach innen,
## Lichtstriche werden eingesaugt, Lichtblitz
static func portal(parent: Node, pos: Vector3, color: Color, size := 1.0) -> void:
	var at := Vector3(pos.x, 0.6 * size, pos.z)
	var disc := MeshInstance3D.new()
	disc.mesh = Fx.shared_mesh("mfx_portal", func() -> Mesh:
		var q := QuadMesh.new()
		q.size = Vector2(1.0, 1.0)
		var sm := ShaderMaterial.new()
		sm.shader = PORTAL
		sm.render_priority = Fx.OVER_WALL
		q.material = sm
		return q)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(disc)
	disc.global_position = at + Vector3(0, 0.2 * size, 0)
	disc.scale = Vector3.ONE * 2.4 * size
	disc.set_instance_shader_parameter("tint", color)
	disc.set_instance_shader_parameter("progress", 0.0)
	var tw := disc.create_tween()
	tw.tween_method(func(v: float) -> void: disc.set_instance_shader_parameter("progress", v), 0.0, 1.0, 0.75)
	tw.tween_callback(disc.queue_free)
	var w := _one_shot(parent, at, 18, 0.6)
	w.mesh = _cloud_quad(0.7 * size, false)
	w.explosiveness = 0.85
	w.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	w.emission_ring_axis = Vector3(0, 0, 1)
	w.emission_ring_radius = 0.9 * size
	w.emission_ring_inner_radius = 0.7 * size
	w.emission_ring_height = 0.05
	w.direction = Vector3.UP
	w.spread = 180.0
	w.initial_velocity_min = 0.0
	w.initial_velocity_max = 0.3
	w.radial_accel_min = -6.0 * size
	w.radial_accel_max = -4.0 * size
	w.tangential_accel_min = 9.0 * size
	w.tangential_accel_max = 12.0 * size
	w.gravity = Vector3.ZERO
	w.angle_max = 360.0
	w.angular_velocity_min = 180.0
	w.angular_velocity_max = 360.0
	w.scale_amount_curve = Fx3D._curve([Vector2(0, 0.3), Vector2(0.3, 1.0), Vector2(1, 0.1)])
	var dark := color.darkened(0.5)
	w.color_ramp = Fx3D._ramp([Color(color.r, color.g, color.b, 0.0), Color(color.r, color.g, color.b, 0.9), Color(dark.r, dark.g, dark.b, 0.7), Color(0.05, 0.02, 0.1, 0.0)], [0.0, 0.15, 0.6, 1.0])
	w.emitting = true
	var k := _one_shot(parent, at, 16, 0.35)
	k.mesh = _streak_mesh(0.05 * size, 0.5 * size)
	k.particle_flag_align_y = true
	k.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE
	k.emission_sphere_radius = 1.2 * size
	k.direction = Vector3.UP
	k.spread = 180.0
	k.initial_velocity_min = 0.0
	k.initial_velocity_max = 0.0
	k.radial_accel_min = -30.0 * size
	k.radial_accel_max = -22.0 * size
	k.gravity = Vector3.ZERO
	k.color_ramp = Fx3D._ramp([Color(1, 1, 1, 0.0), Color(color.lerp(Color(1, 1, 1), 0.4), 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.4, 1.0])
	k.emitting = true
	var f := _one_shot(parent, at, 1, 0.3)
	f.mesh = _glow_quad(2.4 * size)
	f.gravity = Vector3.ZERO
	f.scale_amount_curve = Fx3D._curve([Vector2(0, 1.0), Vector2(1, 0.2)])
	f.color_ramp = Fx3D._ramp([Color(1, 1, 1, 0.9), Color(color.r, color.g, color.b, 0.0)], [0.0, 1.0])
	f.emitting = true
	_ground(parent, Vector3(pos.x, 0.06, pos.z), 2.6 * size, color, 0.0, 0.5, Fx.OVER_WALL)


## Blitz vom Monster zum Helden: gezackter Strahl, Funkenregen und Lichtblitz am Ziel
static func zap(parent: Node, from: Vector3, to: Vector3, color := Color(0.55, 0.8, 1.0)) -> void:
	Fx3D.lightning(parent, [from, to] as Array[Vector3], color)
	var k := _one_shot(parent, to, 18, 0.4)
	k.mesh = _streak_mesh(0.05, 0.45)
	k.particle_flag_align_y = true
	k.direction = Vector3.UP
	k.spread = 180.0
	k.initial_velocity_min = 5.0
	k.initial_velocity_max = 9.0
	k.damping_min = 4.0
	k.damping_max = 6.0
	k.gravity = Vector3(0, -6.0, 0)
	k.color_ramp = Fx3D._ramp([Color(1, 1, 1, 1), Color(color.r, color.g, color.b, 1.0), Color(color.r, color.g, color.b, 0.0)], [0.0, 0.4, 1.0])
	k.emitting = true


## Gestohlene Munition: leuchtende Kugeln springen im Bogen von a nach b
static func ammo_hop(parent: Node, a: Vector3, b: Vector3, n: int, color := Color(1.0, 0.8, 0.3)) -> void:
	sparkle(parent, a, color, 8, 0.4, 1.2)
	for i in mini(n, 8):
		var orb := MeshInstance3D.new()
		orb.mesh = _glow_quad(0.7, 0.4)
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orb.set_instance_shader_parameter("tint", color)
		parent.add_child(orb)
		var off := Vector3((i % 3 - 1) * 0.25, 0.0, (i / 3) * 0.2)
		var from := a + off
		var to := b + off * 0.5
		orb.global_position = from
		orb.scale = Vector3.ONE * 0.01
		var tw := orb.create_tween()
		tw.tween_interval(i * 0.05)
		tw.tween_property(orb, "scale", Vector3.ONE, 0.08)
		tw.tween_method(func(t: float) -> void:
			orb.global_position = from.lerp(to, t) + Vector3(0, sin(t * PI) * 1.8, 0), 0.0, 1.0, 0.6)
		tw.tween_callback(func() -> void:
			sparkle(parent, to, color, 6, 0.25, 1.2)
			orb.queue_free())


## Gift an der Mauer: Blasen steigen aus der grünen Lache, werden größer und platzen, dazu grüner Dunst
static func bubbles(parent: Node3D, duration: float) -> void:
	var b := CPUParticles3D.new()
	b.amount = 14
	b.lifetime = 0.9
	b.mesh = _glow_quad(0.26, 0.3)
	b.use_fixed_seed = true
	Fx._seed += 1
	b.seed = Fx._seed
	b.anim_offset_max = 1.0
	b.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	b.emission_sphere_radius = 0.6
	b.direction = Vector3.UP
	b.spread = 12.0
	b.initial_velocity_min = 0.5
	b.initial_velocity_max = 1.2
	b.gravity = Vector3.ZERO
	b.scale_amount_min = 0.5
	b.scale_amount_max = 1.3
	b.scale_amount_curve = Fx3D._curve([Vector2(0, 0.2), Vector2(0.8, 1.0), Vector2(0.9, 1.5), Vector2(1, 0.0)])
	b.color_ramp = Fx3D._ramp([Color(0.6, 1.0, 0.3, 0.0), Color(0.45, 1.0, 0.2, 0.9), Color(0.8, 1.0, 0.5, 1.0), Color(0.4, 0.9, 0.2, 0.0)], [0.0, 0.2, 0.85, 1.0])
	b.position = Vector3(0, 0.05, 0)
	parent.add_child(b)
	var m := CPUParticles3D.new()
	m.amount = 6
	m.lifetime = 1.4
	m.mesh = _cloud_quad(0.9, false)
	m.use_fixed_seed = true
	Fx._seed += 1
	m.seed = Fx._seed
	m.anim_offset_max = 1.0
	m.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	m.emission_sphere_radius = 0.5
	m.direction = Vector3.UP
	m.spread = 20.0
	m.initial_velocity_min = 0.3
	m.initial_velocity_max = 0.7
	m.gravity = Vector3.ZERO
	m.angle_max = 360.0
	m.angular_velocity_min = -30.0
	m.angular_velocity_max = 30.0
	m.scale_amount_curve = Fx3D._curve([Vector2(0, 0.4), Vector2(1, 1.3)])
	m.color_ramp = Fx3D._ramp([Color(0.4, 0.8, 0.2, 0.0), Color(0.35, 0.75, 0.15, 0.45), Color(0.3, 0.6, 0.15, 0.0)], [0.0, 0.3, 1.0])
	m.position = Vector3(0, 0.2, 0)
	parent.add_child(m)
	# kurz vor dem Ende versiegen die Blasen
	# Zeitschaltung am Teilchen selbst: wird der Fleck vorher entfernt, verschwindet sie mit ihm
	var tw := b.create_tween()
	tw.tween_interval(maxf(0.1, duration - 0.8))
	tw.tween_callback(func() -> void:
		b.emitting = false
		if is_instance_valid(m):
			m.emitting = false)


## Nebelhüne: dichter Nebel quillt hinter ihm über die Bahn und hüllt die Monster dahinter ein
static func fog(e: Node3D, size: float) -> void:
	var f := CPUParticles3D.new()
	f.amount = 22
	f.lifetime = 2.6
	f.local_coords = false
	f.mesh = _cloud_quad(1.6 * size, false)
	f.use_fixed_seed = true
	Fx._seed += 1
	f.seed = Fx._seed
	f.anim_offset_max = 1.0
	f.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	f.emission_box_extents = Vector3(1.2 * size, 0.3, 0.6)
	f.direction = Vector3(0, 0.15, -1)
	f.spread = 35.0
	f.initial_velocity_min = 0.8
	f.initial_velocity_max = 1.6
	f.damping_min = 0.3
	f.damping_max = 0.6
	f.gravity = Vector3.ZERO
	f.angle_max = 360.0
	f.angular_velocity_min = -20.0
	f.angular_velocity_max = 20.0
	f.scale_amount_curve = Fx3D._curve([Vector2(0, 0.5), Vector2(0.4, 1.0), Vector2(1, 1.6)])
	f.color_ramp = Fx3D._ramp([Color(0.75, 0.78, 0.85, 0.0), Color(0.78, 0.8, 0.88, 0.55), Color(0.7, 0.72, 0.8, 0.4), Color(0.7, 0.72, 0.8, 0.0)], [0.0, 0.2, 0.7, 1.0])
	# Nebel liegt in Kopfhöhe des Monsters und quillt nach hinten (vom Monster aus zum Eingang)
	f.position = Vector3(0, size * 0.45, -0.4) / Enemy.VIS_SCALE
	e.add_child(f)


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
