class_name BattleWarm
extends RefCounted
## Vorbereiten, bevor gespielt wird (28.12.2026, Rückmeldung „Nachlade-Hänger im Kampf“). Zwei Ursachen:
## 1. Der erste Auftritt eines Effekts: Das Gerät übersetzt dafür ein Grafikprogramm, das Bild steht so lange.
##    show_effects() zeigt deshalb jeden Effekt einmal hinter dem Ladebildschirm (main.gd _warm_up). Neue Effekte
##    mit eigenem Shader oder neuer Materialart hier eintragen; scripts/test.sh prüft die Liste (tests/warm_check.gd).
## 2. Das erste Auftauchen eines Monsters: Sein Modell wurde erst dann geladen. prefetch_level() lädt die Gegner des
##    Levels im Hintergrund, sobald die Heldenwahl offen ist, und show_ready() zeichnet jeden einmal winzig klein.

## Je Materialart ein Material festhalten: Godot wirft ein Grafikprogramm weg, sobald kein Material es mehr benutzt.
## Kurzlebige Effekte (Fx.mat, Fx.glow_mat) hätten es sonst beim nächsten Mal wieder neu bauen müssen.
static var _kept := {}
static var _pending: Array[String] = []     # Modelle, die im Hintergrund laden
static var _to_show: Array[String] = []     # geladen, aber noch nie gezeichnet
static var _shown := {}

const FLAGS := ["transparency", "blend_mode", "cull_mode", "depth_draw_mode", "no_depth_test", "shading_mode",
	"vertex_color_use_as_albedo", "vertex_color_is_srgb", "emission_enabled", "emission_operator", "normal_enabled", "rim_enabled",
	"billboard_mode", "billboard_keep_scale", "particles_anim_h_frames", "grow", "texture_filter", "texture_repeat",
	"specular_mode", "diffuse_mode", "disable_receive_shadows", "proximity_fade_enabled", "uv1_triplanar", "fixed_size"]
const TEXTURES := ["albedo_texture", "emission_texture", "metallic_texture", "roughness_texture", "normal_texture"]


# --- Effekte hinter dem Ladebildschirm --------------------------------------------------------------------------

## Hinten am Wurmloch leuchtet eine Lampe (Battle._rim, Reichweite 22), vorn nicht. Das Gerät braucht für beides eine
## eigene Fassung jedes Effekts, deshalb wird alles vorn und hinten gezeigt.
static func spots(b: Battle) -> Array[Vector3]:
	return [Vector3(0, 1.0, -6.0), Vector3(1.0, 1.0, b.spawn_z() + 4.0)]


## Platz des i-ten Probe-Gegners: abwechselnd vorn und hinten, immer im Bild (außerhalb würde nichts gezeichnet)
static func foe_spot(b: Battle, i: int) -> Vector3:
	return Vector3(-3.5 + 0.5 * (i % 15), 0, -8.0 if i % 2 == 0 else b.spawn_z() + 4.0)


## Schritte nacheinander, damit der Ladebalken weiterläuft; zwischen zwei Schritten ein paar Bilder zeichnen.
## targets: Probe-Gegner (mindestens vier, foe_spot); sie halten alles aus, damit keiner stirbt und etwas zählt.
static func effect_steps(b: Battle, targets: Array[Enemy]) -> Array[Callable]:
	var no_op := func() -> void: pass
	return [
		func() -> void:
			for p in spots(b):
				MonsterFx.explosion(b, p, Color(1.0, 0.5, 0.2), 0.6)
				MonsterFx.shatter(b, p, Color(0.6, 0.9, 1.0), 0.5),
		func() -> void:
			for p in spots(b):
				MonsterFx.puff(b, p, Color(0.7, 0.6, 0.5), 0.6, true)
				MonsterFx.puff(b, p, Color(0.7, 0.8, 0.9), 0.6, false)
				MonsterFx.frost_breath(b, p, p + Vector3(1, 0, 1)),
		func() -> void:
			for p in spots(b):
				MonsterFx.ring(b, p, 1.0, Color(0.5, 1.0, 0.6))
				MonsterFx.portal(b, p, Color(0.6, 0.4, 1.0), 0.6)
				MonsterFx.zap(b, p, p + Vector3(1, 0, 1))
				MonsterFx.ammo_hop(b, p, p + Vector3(1, 0, 1), 2)
				WarnRing.spawn(b, p, 1.0, 0.6, Color(1.0, 0.3, 0.2), no_op),
		func() -> void:
			for i in 4:
				ShieldBubble.attach(targets[i], i >= 2).set_strength(1.0)
				targets[i].apply_burn(0.0, 0.5)
				targets[i].apply_slow(0.3, 0.5)
				MonsterFx.fog(targets[i], targets[i].size)
			for p in spots(b):
				b.explode(p, 0.6, 0.0, true, "fire")
				b.explode(p + Vector3(0.5, 0, 0), 0.6, 0.0, true, "ice")
				AgentFx.label(b, p, "Zzz", AgentFx.DOZE),
		func() -> void:
			for p in spots(b):
				Fx3D.flame_burst(b, p, p + Vector3(1, 0, 1), 0.6)
				Fx3D.rocket_launch(b, p, Vector3.FORWARD)
				var path: Array[Vector3] = [p, p + Vector3(1, 0, 1)]
				Fx3D.lightning(b, path, Color(0.6, 0.8, 1.0))
				Fx.lightning(b, path, Color(0.6, 0.8, 1.0))
				# Fadenkreuz von Mister Smoking
				for q in [AgentFx.cross_quad(true, 0.5), AgentFx.bild("agent_fadenkreuz", 0.5, true)]:
					b.add_child(q)
					q.global_position = p
					b.get_tree().create_timer(0.6).timeout.connect(q.queue_free)
			b.set_focus(targets[0]),   # Zielmarkierung des Spielers
		func() -> void:
			b.set_focus(targets[1])
			for p in spots(b):
				_show_materials(b, p),
	]


## Jeder Held schießt einmal nach vorn und nach hinten und löst einmal seine Superfähigkeit aus
static func hero_shot(b: Battle, h: Hero, targets: Array[Enemy], x: float) -> void:
	h.position.x = x
	h.slide_to(x)
	h.mods["ult"] = 1
	h._fire(targets[0])
	h._fire(targets[1])
	b.running = true   # nur für diesen Aufruf: activate_ult() verlangt einen laufenden Kampf
	h.activate_ult()
	b.running = false


## Kleine Würfel mit jeder Materialart, die in den Modellen der Monster vorkommt
static func _show_materials(b: Battle, at: Vector3) -> void:
	var tex := GradientTexture2D.new()
	tex.width = 4
	tex.height = 4
	var i := 0
	for art in ["", "leuchtet", "leuchtet mal", "farbe", "farbe leuchtet", "farbe leuchtet mal", "durchsichtig leuchtet",
			"durchsichtig leuchtet mal", "relief", "relief beidseitig"]:
		var m := StandardMaterial3D.new()
		m.albedo_texture = tex
		m.emission_enabled = "leuchtet" in art
		if m.emission_enabled:
			m.emission_texture = tex
			if "mal" in art:
				m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
		m.vertex_color_use_as_albedo = "farbe" in art
		if "durchsichtig" in art:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		if "relief" in art:
			m.normal_enabled = true
			m.normal_texture = tex
			m.metallic_texture = tex
			m.roughness_texture = tex
		if "beidseitig" in art:
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var box := Fx.box(Vector3.ONE * 0.1, m)
		b.add_child(box)
		box.global_position = at + Vector3(-1.8 + 0.4 * i, 0.5, 0)
		b.get_tree().create_timer(0.6).timeout.connect(box.queue_free)
		i += 1


# --- Materialien festhalten -------------------------------------------------------------------------------------

## Während des Vorbereitens an SceneTree.node_added gehängt; schaut erst nach dem Aufbau des Knotens hin
static func keep(n: Node) -> void:
	if n is GeometryInstance3D:
		_keep_later.call_deferred(n.get_instance_id())


static func _keep_later(id: int) -> void:
	var g := instance_from_id(id) as GeometryInstance3D
	if g == null:
		return
	_hold(g.material_override)
	_hold(g.material_overlay)
	var mesh: Mesh = null
	if g is MeshInstance3D:
		mesh = (g as MeshInstance3D).mesh
	elif g is CPUParticles3D:
		mesh = (g as CPUParticles3D).mesh
	elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh:
		mesh = (g as MultiMeshInstance3D).multimesh.mesh
	if mesh:
		for i in mesh.get_surface_count():
			_hold(mesh.surface_get_material(i))


static func _hold(m: Material) -> void:
	if not (m is BaseMaterial3D):
		return   # eigene Shader liegen als Datei vor und bleiben über preload oder die Material-Ablagen im Speicher
	var key := ""
	for f in FLAGS:
		key += str(m.get(f)) + "|"
	for t in TEXTURES:
		key += "1" if m.get(t) != null else "0"
	if not _kept.has(key):
		# Kopie ohne Bilder wäre eine andere Materialart: das Material selbst behalten
		_kept[key] = m


static func kept_count() -> int:
	return _kept.size()


# --- Gegner des Levels ------------------------------------------------------------------------------------------

## Alle Modelle, die in diesem Kampf auftauchen können: Wellen, Boss, Feature-Monster und was sie mitbringen
static func level_files(level: int, kinds: Array) -> Array[String]:
	var files: Array[String] = []
	var todo: Array = kinds.duplicate()
	var seen := {}
	while not todo.is_empty():
		var kind := str(todo.pop_back())
		if seen.has(kind) or not GameData.ENEMIES.has(kind):
			continue
		seen[kind] = true
		var d := Models.enemy(kind, GameData.enemy_look(level, kind))
		if d.has("file") and not files.has(str(d["file"])):
			files.append(str(d["file"]))
		var t := MonsterTraits.for_enemy(level, kind)
		for k in ["carry", "brood", "throw", "split"]:
			if t.has(k):
				todo.append(str(t[k]))
		if t.has("egg") and str(t["egg"]) != "":
			# Aus dem Ei schlüpft ein Monster, das wie in einer anderen Welt aussehen kann
			var ll := int(t.get("egg_look", -1))
			var e := Models.enemy(str(t["egg"]), GameData.enemy_look(ll if ll > 0 else level, str(t["egg"])))
			if e.has("file") and not files.has(str(e["file"])):
				files.append(str(e["file"]))
	return files


## Im Hintergrund laden. Ohne Fenster (automatische Tests) nicht: dort gibt es nichts zu zeichnen, und der
## Ersatz-Renderer verträgt keine Hintergrund-Threads (siehe TexCache.threaded).
static func prefetch_level(level: int, kinds: Array) -> void:
	if not TexCache.threaded:
		return
	for f in level_files(level, kinds):
		if _shown.has(f) or _to_show.has(f) or _pending.has(f):
			continue
		if Models.is_loaded(f):
			_to_show.append(f)
			continue
		var path := Models.scene_path(f)
		if path != "" and ResourceLoader.load_threaded_request(path) == OK:
			_pending.append(f)


## Jedes Bild gerufen (main.gd _process): höchstens ein Modell fertig übernehmen oder einmal zeichnen
static func poll(b: Battle) -> void:
	if not _to_show.is_empty():
		_show_model(b, _to_show.pop_front())
		return
	for f in _pending:
		var path := Models.scene_path(f)
		var st := ResourceLoader.load_threaded_get_status(path)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		_pending.erase(f)
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			Models.put_scene(f, ResourceLoader.load_threaded_get(path))
			_to_show.append(f)
		return


static func _show_model(b: Battle, file: String) -> void:
	_shown[file] = true
	var n := Models.make(file, 0.02, false)
	if n == null:
		return
	b.add_child(n)
	n.position = Vector3(0, 0.05, -3.0)
	Models.set_overlay(n, Models.add_overlay(n))   # Trefferblitz gleich mit
	n.get_tree().create_timer(0.15, true, false, true).timeout.connect(func() -> void:
		if is_instance_valid(n):
			n.queue_free())
