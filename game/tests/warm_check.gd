extends Node
## Prüft das Vorbereiten hinter dem Ladebildschirm (BattleWarm): Jeder Effekt-Shader der Kampf-Skripte wird dort einmal
## gezeigt (sonst hakt der Kampf beim ersten Einsatz), kein Probe-Gegner stirbt, und zu jedem Level gibt es eine
## vollständige Liste der Gegnermodelle. Aufruf: godot --headless --fixed-fps 60 --path game -- --vorbereitencheck

## Gehört zur Station oder zum Menü, wird nicht als Effekt gezeigt, sondern steht vom ersten Kampfbild an da
const WORLD := ["nebula_sky", "deck_mock", "energy_fence", "wormhole", "planet_ring", "atmosphere"]

var main: Node
var _shaders := {}
var _killed := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is GeometryInstance3D:
			_look.call_deferred(n.get_instance_id()))
	main.battle.enemy_killed.connect(func(_e: Enemy, _x: int) -> void: _killed += 1)


func _look(id: int) -> void:
	var g := instance_from_id(id) as GeometryInstance3D
	if g == null:
		return
	var mats: Array = [g.material_override, g.material_overlay]
	var mesh: Mesh = null
	if g is MeshInstance3D or g is CPUParticles3D:
		mesh = g.get("mesh")
	elif g is MultiMeshInstance3D and g.multimesh:
		mesh = g.multimesh.mesh
	if mesh:
		for i in mesh.get_surface_count():
			mats.append(mesh.surface_get_material(i))
	for m in mats:
		if m is ShaderMaterial and m.shader:
			_shaders[m.shader.resource_path.get_file().get_basename()] = true


func _process(_d: float) -> void:
	if main.state != "menu":
		return
	set_process(false)
	var bad: Array[String] = []
	var re := RegEx.create_from_string("res://shaders/(\\w+)\\.gdshader")
	var n := 0
	for f in DirAccess.get_files_at("res://scripts/battle"):
		if not f.ends_with(".gd"):
			continue
		for hit in re.search_all(FileAccess.get_file_as_string("res://scripts/battle/" + f)):
			var sh := hit.get_string(1)
			if sh in WORLD:
				continue
			n += 1
			if not _shaders.has(sh):
				bad.append("Shader %s (%s) wird beim Laden nicht gezeigt" % [sh, f])
	if n < 10:
		bad.append("nur %d Effekt-Shader gefunden" % n)
	if _killed > 0:
		bad.append("%d Probe-Gegner gestorben" % _killed)
	if BattleWarm.kept_count() < 10:
		bad.append("nur %d Materialarten festgehalten" % BattleWarm.kept_count())
	if main.battle.running or not main.battle.heroes.is_empty() or not main.battle.enemies.is_empty():
		bad.append("nach dem Laden steht noch etwas auf dem Schlachtfeld")
	for lv in range(1, GameData.WORLDS.size() * GameData.LEVELS_PER_WORLD + 1):
		main.battle.setup(lv, main.ammo)
		var files := BattleWarm.level_files(lv, main.battle.coming_kinds())
		if files.size() < 4:
			bad.append("Level %d: nur %d Gegnermodelle" % [lv, files.size()])
		for file in files:
			if Models.scene_path(file) == "":
				bad.append("Level %d: Modell %s fehlt" % [lv, file])
	main.battle.clear()
	print("VORBEREITENCHECK %d Shader-Stellen, %d Materialarten" % [n, BattleWarm.kept_count()])
	for b in bad.slice(0, 12):
		print("VORBEREITENCHECK FEHLER: ", b)
	if bad.is_empty():
		print("VORBEREITENCHECK ok")
	get_tree().quit()
