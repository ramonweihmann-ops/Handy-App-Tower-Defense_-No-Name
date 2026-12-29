class_name SpaceFigures
extends Node
## Helden und Boss der Weltraumschlacht als 3D-Modelle (SpaceRunner) in einem gemeinsamen kleinen Fenster: links drei
## Felder für die Helden, rechts ein doppelt so großes für den Boss. SpaceField zeichnet daraus Ausschnitte, so
## laufen sie flüssig in jede Richtung und brauchen keine Bilderbögen.

## Breite eines Heldenfelds in Einheiten des Modells
const SPAN := 2.7
const TILT_DEG := 46.0
## Fußpunkt als Anteil der Feldhöhe
const FOOT := 0.76
const FOOT_BOSS := 0.78
const BOSS_FILL := 1.3
## Helle Figuren abtönen, sonst überstrahlt das Weiß im Licht der Arena
const TINT := {"lilli": Color(0.90, 0.83, 0.79), "nerd": Color(0.82, 0.76, 0.72)}

var view: SubViewport
var runners := {}      # Held → SpaceRunner
var boss: SpaceRunner
var _cell := 208
var _shots := {}
var _slots := 0
var _acts := 0
var _fill := BOSS_FILL
## Boss schon zu Beginn laden (nur im Kampf, nicht in der Vorschau des Startbildschirms)
var boss_early := true
var _boss_warm := 0
var _boss_met := false


func _init(cell := 208) -> void:
	_cell = cell


func _ready() -> void:
	view = SubViewport.new()
	view.size = Vector2i(_cell * 5, _cell * 2)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X if _cell > 160 else Viewport.MSAA_2X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(view)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0, 0, 0, 0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.80, 0.78, 0.95)
	e.ambient_light_energy = 0.75
	env.environment = e
	view.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -35, 0)
	sun.light_energy = 1.25
	view.add_child(sun)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = SPAN * 2.0
	view.add_child(cam)
	var a := deg_to_rad(TILT_DEG)
	cam.look_at_from_position(Vector3(0, sin(a), cos(a)) * 30.0, Vector3.ZERO, Vector3.UP)
	cam.far = 80.0


## Stelle im Raum, die im Bild x Einheiten rechts und y Einheiten über der Mitte liegt
func _place(x: float, y: float) -> Vector3:
	var a := deg_to_rad(TILT_DEG)
	return Vector3(x, 0, 0) + Vector3(0, cos(a), -sin(a)) * y


func add_hero(id: String) -> void:
	if runners.has(id):
		return
	var r := SpaceRunner.new()
	view.add_child(r)
	r.setup(id, "res://models/%s.glb" % Models.HEROES[id]["file"])
	if TINT.has(id):
		Models.tint_all(r, TINT[id])
	r.position = _place(SPAN * (_slots - 2.0), -SPAN * FOOT)
	r.set_meta("slot", _slots)
	_slots += 1
	runners[id] = r
	_shots[id] = 0


func add_boss(id: String) -> void:
	var data: Dictionary = SpaceData.BOSSES[id]
	_fill = data.get("fill", BOSS_FILL)
	if boss:
		boss.queue_free()
	boss = SpaceRunner.new()
	view.add_child(boss)
	boss.setup("boss", "res://models/enemies_v2/%s.glb" % data["model"], false)
	boss.scale = Vector3.ONE * SPAN * 2.0 / (boss.height * _fill)
	boss.position = _place(SPAN * 1.5, SPAN - SPAN * 2.0 * FOOT_BOSS)


## Ausschnitt für einen Helden
func region(id: String) -> Rect2:
	return Rect2(int(runners[id].get_meta("slot")) * _cell, _cell, _cell, _cell)


func boss_region() -> Rect2:
	return Rect2(_cell * 3, 0, _cell * 2, _cell * 2)


## Wo das Maul im Bild gerade ist, vom Standpunkt des Helden aus (Feldeinheiten; unit = Feldeinheiten je Einheit des Modells)
func mouth(id: String, unit: float) -> Vector2:
	var p: Vector3 = (runners[id] as SpaceRunner).mouth()
	var a := deg_to_rad(TILT_DEG)
	return Vector2(p.x, p.z * sin(a) - p.y * cos(a)) * unit


## Bewegungen eine Bildlänge weiter; Wege und Schüsse kommen aus der Simulation
func update(sim: SpaceSim, dt: float) -> void:
	for h in sim.team:
		add_hero(h.id)
		var r: SpaceRunner = runners[h.id]
		var unit := (100.0 if h == sim.chief() else 90.0) / SPAN
		if h.shots != int(_shots[h.id]):
			r.face(Vector2(h.look.x, h.look.y / SpaceData.LOOK))
		r.move(dt, Vector2(h.moved.x, h.moved.y / SpaceData.LOOK) / unit, Vector2(h.look.x, h.look.y / SpaceData.LOOK))
		h.moved = Vector2.ZERO
		if h.shots != int(_shots[h.id]):
			_shots[h.id] = h.shots
			r.shoot()
	if boss_early and boss == null and sim.boss_id != "" and not runners.is_empty():
		# Schon zu Beginn laden und ein paar Bilder lang zeichnen (der Ausschnitt ist noch nirgends zu sehen), dann
		# ausblenden: Beim Auftauchen nach vier Minuten blieb das Spiel sonst kurz stehen
		add_boss(sim.boss_id)
		_boss_warm = 4
	if not sim.boss and boss and boss.visible:
		_boss_warm -= 1
		boss.visible = _boss_warm > 0
	if sim.boss:
		if boss == null:
			add_boss(sim.boss_id)
		if not _boss_met:
			_boss_met = true
			boss.visible = true
			boss.yaw = -sim.boss.face
		var way := sim.boss.moved
		sim.boss.moved = Vector2.ZERO
		boss.rotation.y = -sim.boss.face
		if sim.boss.act_nr != _acts:
			_acts = sim.boss.act_nr
			boss.shoot()
		# Weg in Einheiten des Modells, damit die Füße zum Tempo passen; Ansturm und Sprung sind kein Laufen
		var unit := sim.boss.px / (boss.height * _fill)
		var far := Vector2(way.x, way.y / SpaceData.LOOK).length() / unit
		if sim.boss.rush_t > 0.0 or sim.boss.lift > 0.0:
			far = minf(far, dt * boss.pace * 2.2)
		boss.clip(dt, far)
