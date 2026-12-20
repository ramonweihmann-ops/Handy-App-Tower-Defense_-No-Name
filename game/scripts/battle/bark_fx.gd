class_name BarkFx
extends Node3D
## Bellos Bellen (Kennung „bello“, Waffenfamilie „bark“; freigegebenes Mockup „Hundeangriff“ vom 06.12.2026). Ein Knoten
## dieser Klasse ist ein Bellen: Vom Maul fliegen fünf aufrecht stehende Schallringe hintereinander als Strahl auf das
## Ziel zu und werden dabei größer, ein heller Schallkegel verbindet sie. Am Ziel platzt der Strahl zu einer Druckwelle:
## zwei Ringe in Hüfthöhe, eine leuchtende Kuppel und ein Kreis am Boden. In diesem Augenblick trifft das Bellen alle
## Gegner im Kreis (Hero.bark_burst). Am Maul gehen dazu drei kleine Schallbögen auf.
## Arten: „norm“ (cremeweiß, korallrot), „wut“ (Superfähigkeit Ausraster: zackig, gelb und rot, drehend) und die
## Farben der Symbiosen „eis“ (Schlittenhund), „feuer“ (Feueralarm), „blitz“ (Donnerwetter).
## Bilder am Boden: tools/fx/bello_ringe.py. Bell-Bewegung des Modells: BarkFx.Pose.

## Farben je Art: hell, Farbe, dunkle Kante (RCOL im Mockup)
const COL := {
	"norm": [Color("#fff3d6"), Color("#e8483c"), Color("#a3261f")],
	"eis": [Color("#f1fcff"), Color("#6cc8ff"), Color("#2a6fc4")],
	"feuer": [Color("#ffe27a"), Color("#ff8a1e"), Color("#b8401a")],
	"blitz": [Color("#f0eaff"), Color("#8a6cf5"), Color("#4a32b8")],
	"wut": [Color("#ffc928"), Color("#e8483c"), Color("#8a1c17")],
}
## Funken beim Treffer (cremeweiß, korallrot, gelb)
const SPARK := [Color("#fff3d6"), Color("#e8483c"), Color("#ffc928")]
## Ringe im Strahl und ihr Abstand (Anteil der Flugstrecke)
const NR := 5
const GAP := 0.17
## Größe der Ringe gegenüber dem Mockup (die Figuren stehen im Kampf größer als dort)
const K := 1.25
## Fluggeschwindigkeit des Strahls (Meter je Sekunde): Bellen, Ausraster, Beifahrer (sofort hinterher)
const SPEED := 18.0
const SPEED_RAGE := 24.0
const SPEED_FAST := 36.0
## Dauer der Druckwelle
const BURST_T := 0.34
## Dauer der Schallbögen am Maul
const ARC_T := 0.22

static var _mats := {}

var hero: Hero
var battle: Battle
## Halbmesser des Trefferkreises in Feldern
var radius := 1.5
## Breite zur Seite (Großes Wuff ab Stufe 3: die Druckwelle reicht bis in die Nachbarbahnen)
var wide := 1.0
var kind := "norm"
var rage := false
## Was das Bellen trifft (Hero.bark_burst liest es): Schaden, Volltreffer, Munition, Hauptziel
var dmg := 0.0
var crit := false
var ammo_type := "normal"
var main_id := 0

var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _hy := 0.5
var _u := 0.0
var _dur := 0.3
var _out := -1.0
var _t := 0.0
var _spin := 0.0
var _parts: Array = []      # [Knoten, Ring, Kante, Deckkraft]
var _cone: MeshInstance3D
var _imp := {}
var _arcs: Array = []       # [Knoten, Zeit, Halbmesser]
var _fwd := Vector3.FORWARD
var _mouth := Vector3.ZERO


# --- Formen und Materialien ---------------------------------------------------

## Ring um die Z-Achse (wie TorusGeometry im Mockup): Halbmesser 1, Rohr tube, Bogen arc; jag > 0 macht ihn zackig
## (abwechselnd 13 % weiter außen und innen, Ausraster)
static func _torus(tube: float, segs: int, sides: int, arc: float, jag: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var closed := arc >= TAU - 0.001
	var cols := segs if closed else segs + 1
	for i in cols:
		var u := float(i) / float(segs) * arc
		var f := 1.0 + ((jag if i % 2 == 1 else -jag) if jag > 0.0 else 0.0)
		for j in sides:
			var v := float(j) / float(sides) * TAU
			var r := 1.0 + tube * cos(v)
			st.add_vertex(Vector3(cos(u) * r * f, sin(u) * r * f, tube * sin(v)))
	for i in segs:
		var i2 := (i + 1) % cols if closed else i + 1
		for j in sides:
			var j2 := (j + 1) % sides
			var a := i * sides + j
			var b := i2 * sides + j
			var c := i2 * sides + j2
			var d := i * sides + j2
			st.add_index(a)
			st.add_index(b)
			st.add_index(d)
			st.add_index(b)
			st.add_index(c)
			st.add_index(d)
	st.generate_normals()
	return st.commit()


static func _mesh(key: String) -> Mesh:
	return Fx.shared_mesh("bello_" + key, func() -> Mesh:
		match key:
			"ring": return _torus(0.105, 40, 8, TAU, 0.0)
			"kante": return _torus(0.155, 40, 8, TAU, 0.0)
			"ring_wut": return _torus(0.105, 28, 8, TAU, 0.13)
			"kante_wut": return _torus(0.155, 28, 8, TAU, 0.13)
			"bogen": return _torus(0.12, 28, 6, PI, 0.0)
			"kegel":
				var c := CylinderMesh.new()
				c.top_radius = 1.0
				c.bottom_radius = 0.2
				c.height = 1.0
				c.radial_segments = 28
				c.rings = 1
				c.cap_top = false
				c.cap_bottom = false
				return c
			"kuppel":
				var s := SphereMesh.new()
				s.radius = 1.0
				s.height = 1.0
				s.is_hemisphere = true
				s.radial_segments = 28
				s.rings = 10
				return s
		var p := PlaneMesh.new()
		p.size = Vector2.ONE
		return p)


static func _mat(key: String) -> Material:
	if not _mats.has(key):
		var m := ShaderMaterial.new()
		match key:
			"ring":
				m.shader = load("res://shaders/bello_ring.gdshader")
				m.render_priority = Fx.OVER_WALL + 4
			"kante":
				m.shader = load("res://shaders/bello_kante.gdshader")
				m.render_priority = Fx.OVER_WALL + 3
			"licht":
				m.shader = load("res://shaders/bello_licht.gdshader")
				m.render_priority = Fx.OVER_WALL + 2
			_:
				m.shader = load("res://shaders/bello_boden.gdshader")
				m.set_shader_parameter("tex", load("res://fx/bello_ring_%s.png" % key.trim_prefix("boden_")))
				m.render_priority = Fx.OVER_WALL + 1
		_mats[key] = m
	return _mats[key]


static func _inst(mesh_key: String, mat_key: String, tint: Color) -> MeshInstance3D:
	var mi := Fx.inst(_mesh(mesh_key), _mat(mat_key))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_instance_shader_parameter("tint", tint)
	return mi


static func _alpha(mi: MeshInstance3D, a: float) -> void:
	mi.set_instance_shader_parameter("alpha", a)


## Basis, deren Y-Achse in Richtung d zeigt
static func _y_along(d: Vector3) -> Basis:
	var y := d.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


## Alle Teile, Farben und Bodenbilder des Bellens vorbereiten. draw_at: zusätzlich einmal kurz und fast unsichtbar
## zeigen (Ladebildschirm), damit das Handy die Shader übersetzt. Ohne das wurden Wut-Ringe (Ausraster), Eis/Feuer/Blitz
## (Symbiosen) und die Bodenbilder erst beim ersten Einsatz geladen und übersetzt; der Kampf hakte dann kurz und Bellos
## Bewegung stockte (Fehlerbericht 20.12.2026).
static func prewarm(parent: Node3D = null, draw_at := Vector3.INF) -> void:
	var meshes := {"ring": "ring", "ring_wut": "ring", "bogen": "ring", "kante": "kante", "kante_wut": "kante",
		"kegel": "licht", "kuppel": "licht"}
	var plates: Array = []
	for k in COL.keys():
		plates.append("boden_" + str(k))
	var root: Node3D = null
	if parent and draw_at != Vector3.INF:
		root = Node3D.new()
		parent.add_child(root)
		root.global_position = draw_at
	var x := -1.5
	for mk in meshes.keys():
		var mi := _inst(mk, meshes[mk], Color.WHITE)
		_alpha(mi, 0.02)
		if root:
			root.add_child(mi)
			mi.position = Vector3(x, 0.4, 0.0)
			mi.scale = Vector3.ONE * 0.3
			x += 0.5
		else:
			mi.free()
	for pk in plates:
		var pl := _inst("platte", pk, Color.WHITE)
		_alpha(pl, 0.02)
		if root:
			root.add_child(pl)
			pl.position = Vector3(x, 0.05, 0.0)
			pl.scale = Vector3.ONE * 0.3
			x += 0.5
		else:
			pl.free()
	if root:
		if parent is Battle:
			sparks(parent as Battle, draw_at, 3, 0.5, 0.2)
		root.get_tree().create_timer(1.0, false).timeout.connect(func() -> void:
			if is_instance_valid(root):
				root.queue_free())


# --- Ablauf -------------------------------------------------------------------

## Ein Bellen von Bellos Maul (hero._muzzle) zum Ziel; at statt eines Ziels: eine feste Stelle am Boden (Beifahrer).
## fast: ohne Wartezeit hinterher (Beifahrer), schneller Flug.
func start(hero_: Hero, target: Enemy, at: Vector3, radius_: float, kind_: String, rage_: bool, fast: bool) -> void:
	hero = hero_
	battle = hero_.battle
	radius = radius_
	kind = kind_
	rage = rage_
	_spin = 7.0 if rage else 0.0
	_mouth = hero._muzzle.global_position
	_from = _mouth
	if target:
		main_id = target.get_instance_id()
		_to = target.global_position
		_hy = target.aim_point().y
	else:
		_to = at
		_hy = 0.6
	var flat := Vector3(_to.x - _from.x, 0.0, _to.z - _from.z)
	_fwd = flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
	_from += _fwd * 0.15 * K
	var dist := Vector2(flat.x, flat.z).length()
	_dur = clampf(dist / (SPEED_FAST if fast else (SPEED_RAGE if rage else SPEED)), 0.2, 1.1)
	var col: Array = COL[kind]
	var wut := "_wut" if rage else ""
	for k in NR:
		var g := Node3D.new()
		var outer := _inst("kante" + wut, "kante", col[2] if k % 2 == 1 else col[1])
		var inner := _inst("ring" + wut, "ring", col[k % 2])
		g.add_child(outer)
		g.add_child(inner)
		g.visible = false
		add_child(g)
		_parts.append([g, inner, outer, 0.0])
	_cone = _inst("kegel", "licht", col[0])
	_cone.set_instance_shader_parameter("cone", 1.0)
	_alpha(_cone, 0.55)
	_cone.visible = false
	add_child(_cone)
	_mouth_arcs()
	sparks(battle, _mouth, 5, 1.4, 0.3)


## Drei kleine Schallbögen gehen am Maul auf (der mittlere korallrot)
func _mouth_arcs() -> void:
	for i in 3:
		var a := _inst("bogen", "ring", COL["norm"][1] if i == 1 else COL["norm"][0])
		a.visible = false
		add_child(a)
		_arcs.append([a, -i * 0.035, (0.11 + i * 0.07) * K])


func _process(delta: float) -> void:
	if battle == null or not is_instance_valid(battle):
		queue_free()
		return
	_t += delta
	_update_arcs(delta)
	if _out < 0.0:
		_fly(delta)
	else:
		_burst_anim(delta)


func _fly(delta: float) -> void:
	_u = minf(1.0, _u + delta / _dur)
	var e := instance_from_id(main_id) as Enemy if main_id != 0 else null
	if e != null and is_instance_valid(e) and e.alive:
		_to = e.global_position   # der Strahl folgt dem Ziel, solange es lebt
		_hy = e.aim_point().y
	var head := Vector3(_to.x, _hy, _to.z)
	var dirv := head - _from
	var len := dirv.length()
	var dn := dirv / maxf(0.001, len)
	var r1 := minf(0.62, 0.28 * radius) * K
	var r0 := 0.11 * K
	var tail := maxf(0.0, _u - GAP * (NR - 1) - 0.06)
	var basis := _y_along(dn)
	# Ringe: um die Z-Achse gebaut, also Z in Flugrichtung
	var ring_basis := Basis(basis.x, basis.z * -1.0, basis.y)
	for k in NR:
		var p: Array = _parts[k]
		var g: Node3D = p[0]
		var sk := _u - k * GAP
		g.visible = sk > 0.02
		if not g.visible:
			continue
		var rad := r0 + (r1 - r0) * sk
		var b := ring_basis
		if _spin > 0.0:
			b = b * Basis(Vector3.BACK, _t * _spin + k)
		g.global_transform = Transform3D(b.scaled_local(Vector3.ONE * rad), _from + dn * len * sk)
		var al := minf(1.0, sk * 6.0) * (1.0 - 0.13 * k)
		p[3] = al
		_alpha(p[1], al)
		_alpha(p[2], al)
	var rh := r0 + (r1 - r0) * _u
	var cl := len * (_u - tail)
	_cone.visible = cl > 0.05
	if _cone.visible:
		_cone.global_transform = Transform3D(basis.scaled_local(Vector3(rh, cl, rh)), _from + dn * len * (_u + tail) * 0.5)
	if _u >= 1.0:
		_to.y = 0.0
		_out = 0.0
		_impact()
		if hero and is_instance_valid(hero):
			hero.bark_burst(self, _to)


## Druckwelle am Ziel: zwei Ringe in Hüfthöhe, Kuppel, Kreis am Boden. Der Knoten ist in der Tiefe gestreckt wie das
## gemalte Schlachtfeld (z_scale), damit der Kreis auf dem Bild rund aussieht und zum Trefferkreis passt.
func _impact() -> void:
	var col: Array = COL[kind]
	var grp := Node3D.new()
	add_child(grp)
	grp.global_position = Vector3(_to.x, 0.0, _to.z)
	grp.scale = Vector3(wide, 1.0, battle.z_scale)
	var pl := _inst("platte", "boden_" + kind, Color.WHITE)
	pl.position.y = 0.05
	grp.add_child(pl)
	var waves: Array = []
	for i in 2:
		var w := Node3D.new()
		var wut := "_wut" if rage else ""
		var o := _inst("kante" + wut, "kante", col[1])
		var a := _inst("ring" + wut, "ring", col[0])
		w.add_child(o)
		w.add_child(a)
		w.rotation.x = PI * 0.5
		grp.add_child(w)
		waves.append([w, a, o])
	var dome := _inst("kuppel", "licht", col[1])
	grp.add_child(dome)
	_imp = {"grp": grp, "pl": pl, "w": waves, "dome": dome}
	# Funken rundum am Rand des Kreises
	sparks(battle, Vector3(_to.x, 0.2, _to.z), 14, 1.4, 0.8, minf(1.6, 0.63 * radius))


func _burst_anim(delta: float) -> void:
	_out += delta
	var o := minf(1.0, _out / BURST_T)
	var e := 1.0 - (1.0 - o) * (1.0 - o)
	for p in _parts:
		var g: Node3D = p[0]
		if not g.visible:
			continue
		var a := float(p[3]) * maxf(0.0, 1.0 - delta * 16.0)
		p[3] = a
		_alpha(p[1], a)
		_alpha(p[2], a)
		g.scale *= 1.0 + delta * 2.5
	_alpha(_cone, maxf(0.0, 0.55 - o * 2.2))
	var v := minf(1.6, 0.63 * radius)
	var rw := v * (0.36 + 0.64 * e)
	var w: Array = _imp["w"][0]
	(w[0] as Node3D).scale = Vector3.ONE * rw
	(w[0] as Node3D).position.y = (0.45 - 0.2 * e) * K
	_alpha(w[1], 1.0 - o * o)
	_alpha(w[2], 1.0 - o * o)
	var e2 := maxf(0.0, e - 0.3) / 0.7
	var w2: Array = _imp["w"][1]
	(w2[0] as Node3D).visible = e2 > 0.0
	(w2[0] as Node3D).scale = Vector3.ONE * maxf(0.01, v * (0.2 + 0.5 * e2))
	(w2[0] as Node3D).position.y = (0.8 - 0.25 * e2) * K
	_alpha(w2[1], 1.0 - o * o)
	_alpha(w2[2], 1.0 - o * o)
	var dome: MeshInstance3D = _imp["dome"]
	dome.scale = Vector3(rw, rw * 0.62 * K, rw)
	_alpha(dome, 0.42 * (1.0 - o))
	var sp := 2.0 * v * (128.0 / 106.0) * (0.6 + 0.4 * e)
	var pl: MeshInstance3D = _imp["pl"]
	pl.scale = Vector3(sp, 1.0, sp)
	_alpha(pl, 0.7 * (1.0 - o * o * o))
	if o >= 1.0 and _arcs.is_empty():
		queue_free()


func _update_arcs(delta: float) -> void:
	for i in range(_arcs.size() - 1, -1, -1):
		var a: Array = _arcs[i]
		var m: MeshInstance3D = a[0]
		a[1] = float(a[1]) + delta
		if float(a[1]) < 0.0:
			continue
		var u := float(a[1]) / ARC_T
		if u >= 1.0:
			m.queue_free()
			_arcs.remove_at(i)
			continue
		var r: float = a[2]
		var rr := r * (0.5 + 1.2 * u)
		m.visible = true
		# Bogen um die Z-Achse: Z zeigt nach vorn, die Öffnung nach unten
		var b := Basis(Vector3.UP.cross(_fwd).normalized(), Vector3.UP, _fwd)
		m.global_transform = Transform3D(b.scaled_local(Vector3(rr, rr, rr * 0.6)), _mouth + _fwd * ((0.1 + u * 0.75) * K + r))
		_alpha(m, 1.0 - u * u * u)
	if _arcs.is_empty() and _out >= BURST_T:
		queue_free()


# --- Hilfen ----------------------------------------------------------------------

## Funken in den drei Farben des Bellens (cremeweiß, korallrot, gelb), ein Teilchenknoten für alle. ring > 0: rundum auf
## einem Kreis mit diesem Halbmesser (in der Tiefe gestreckt wie das Schlachtfeld), sonst aus einem Punkt.
static func sparks(battle_: Battle, pos: Vector3, n: int, speed: float, up: float, ring := 0.0, colors: Array = SPARK) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = n
	p.lifetime = 0.55
	p.mesh = Fx.shared_mesh("bello_funke", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.06
		m.height = 0.12
		m.radial_segments = 6
		m.rings = 3
		var pm := StandardMaterial3D.new()
		pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pm.vertex_color_use_as_albedo = true
		pm.render_priority = Fx.OVER_WALL + 5
		m.material = pm
		return m)
	if ring > 0.0:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		p.emission_ring_axis = Vector3.UP
		p.emission_ring_radius = ring
		p.emission_ring_inner_radius = ring * 0.92
		p.emission_ring_height = 0.0
		p.scale = Vector3(1.0, 1.0, battle_.z_scale)
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.3
	p.initial_velocity_max = speed + up
	p.gravity = Vector3(0, -3.2, 0)
	var g := Gradient.new()
	g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for i in colors.size():
		offs.append(float(i) / float(colors.size()))
		cols.append(colors[i])
	g.offsets = offs
	g.colors = cols
	p.color_initial_ramp = g
	var curve := Curve.new()
	curve.add_point(Vector2(0, 1))
	curve.add_point(Vector2(1, 0))
	p.scale_amount_curve = curve
	battle_.add_child(p)
	p.global_position = pos
	p.emitting = true
	battle_.get_tree().create_timer(0.9, false).timeout.connect(p.queue_free)


## Kurzer leuchtender Stab von a nach b (Symbiose Hütehund: Dustys Kugel durch die ganze Gruppe)
static func beam(parent: Node, a: Vector3, b: Vector3, color: Color, r: float, life: float) -> void:
	var d := b - a
	if d.length() < 0.01:
		return
	var m := Fx.glow_mat(color, 0.95)
	m.render_priority = Fx.OVER_WALL + 2
	var c := Fx.inst(Fx.shared_mesh("bello_stab", func() -> Mesh:
		var cy := CylinderMesh.new()
		cy.top_radius = 1.0
		cy.bottom_radius = 1.0
		cy.height = 1.0
		cy.radial_segments = 6
		cy.rings = 1
		return cy), m)
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(c)
	c.global_transform = Transform3D(_y_along(d).scaled_local(Vector3(r, d.length(), r)), a + d * 0.5)
	var tw := c.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.tween_callback(c.queue_free)


# --- Bell-Bewegung des Modells ---------------------------------------------------

## Bell-Bewegung (Mockup): Beim Bellen ruckt der Oberkörper nach vorn und der Kopf hebt die Schnauze; beim Ausraster
## schneller. Läuft nach der Animation des Modells (SkeletonModifier3D), damit Idle und Hüpfen erhalten bleiben.
class Pose:
	extends SkeletonModifier3D
	var pulse := 0.0
	var rage := false
	var _head := -1
	var _chest := -1

	## Neues Bellen: Läuft noch eine Bewegung, geht sie stufenlos weiter. pulse 1 → 0 ergibt 0 → 1 → 0; in der
	## zweiten Hälfte (Kopf geht zurück) wird auf die gleich hohe Stelle der ersten Hälfte gesprungen, der Kopf ruckt
	## also ohne Sprung wieder nach vorn. Früher stand hier pulse = 1.0: Bellte Bello schneller als eine Bewegung
	## dauert (Tempo-Karten, Kläffer, Energiekern, Tempo 2), schnappte der Kopf in einem Bild in die Ruhelage zurück
	## (Fehlerbericht 20.12.2026: „Bello verschluckt sich“).
	func kick(rage_: bool) -> void:
		rage = rage_
		pulse = maxf(pulse, 1.0 - pulse)

	## 0..1..0 über die Dauer eines Bellens
	func amount() -> float:
		return sin(pulse * PI)

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if _head < 0:
			_head = sk.find_bone("Head")
			_chest = sk.find_bone("Chest")
		pulse = maxf(0.0, pulse - delta / (0.13 if rage else 0.24))
		var pp := amount()
		if pp <= 0.0:
			return
		if _head >= 0:
			sk.set_bone_pose_rotation(_head, Quaternion(Vector3.RIGHT, -0.28 * pp) * sk.get_bone_pose_rotation(_head))
		if _chest >= 0:
			sk.set_bone_pose_rotation(_chest, Quaternion(Vector3.RIGHT, 0.1 * pp) * sk.get_bone_pose_rotation(_chest))
