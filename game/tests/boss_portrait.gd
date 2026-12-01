extends SceneTree
## Porträt eines Boss-Modells für das Boss-Portal im Abenteuer-Pfad: von vorn, oberer Teil der Figur,
## durchsichtiger Hintergrund, in der Färbung der Welt.
## Aufruf (mit Fenster): godot --path game --resolution 512x512 -s tests/boss_portrait.gd -- <modell.glb> <bild.png> <färbung r,g,b> <anteil>
## anteil: wie viel der Figurhöhe von oben ins Bild kommt (Schleim 1.0, Zweibeiner etwa 0.55)
## Danach wahlweise: <breitenanteil> <runter> <drehung>. runter: Ausschnitt um diesen Anteil der Figurhöhe nach unten
## schieben (Gesicht sitzt tief, z. B. Nebelgeist); drehung: Figur um so viele Grad zur Seite drehen (z. B. Schnecke)
## Zuletzt wahlweise <licht>: Helligkeit von Sonne und Umgebungslicht (1 = wie bisher) oder das Wort „kampf“: Licht
## wie im Kampf (für Figuren, deren Farben auf das Kampflicht abgestimmt sind – Planeten 13–15)

var _frames := 0
var _out := ""


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	_out = a[1]
	var t := a[2].split(",")
	var tint := Color(float(t[0]), float(t[1]), float(t[2]))
	var frac := float(a[3])
	var wfrac := float(a[4]) if a.size() > 4 else frac
	var down := float(a[5]) if a.size() > 5 else 0.0
	var yaw := float(a[6]) if a.size() > 6 else 0.0
	var battle := a.size() > 7 and a[7] == "kampf"
	var boost := float(a[7]) if a.size() > 7 and not battle else 1.0
	root.transparent_bg = true
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.8, 0.78, 0.9)
	env.environment.ambient_light_energy = boost
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_energy = boost
	if battle:
		# Licht wie im Kampf (battle.gd): Umgebung, Sonne, violettes Randlicht, filmische Tonwerte
		env.environment.ambient_light_color = Color(0.55, 0.6, 0.85)
		env.environment.ambient_light_energy = 0.75
		env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		sun.rotation_degrees = Vector3(-58, -35, 0)
		sun.light_energy = 1.15
		sun.light_color = Color(1.0, 0.95, 0.9)
		var rim := OmniLight3D.new()
		rim.position = Vector3(0, 4, -15)
		rim.light_color = Color(0.7, 0.35, 1.0)
		rim.light_energy = 2.5
		rim.omni_range = 22.0
		root.add_child(rim)
	root.add_child(sun)
	var model: Node3D = (load(a[0]) as PackedScene).instantiate()
	root.add_child(model)
	model.rotation_degrees.y = yaw
	var anim: AnimationPlayer = model.find_child("AnimationPlayer", true, false)
	if anim:
		var names := anim.get_animation_list()
		var walk := "Walk" if names.has("Walk") else names[0]
		anim.play(walk)
		anim.seek(0.0, true)
		anim.pause()
	if tint != Color(1, 1, 1):
		Models.tint_all(model, tint)
	var aabb := AABB()
	for m in model.find_children("*", "MeshInstance3D", true, false):
		var b := (m as MeshInstance3D).get_aabb()
		if yaw != 0.0:
			# gedrehte Figur: Maße im Raum, damit der Ausschnitt zur Drehung passt (ungedreht bleibt alles wie freigegeben)
			b = (m as MeshInstance3D).global_transform * b
		aabb = b if aabb.size == Vector3.ZERO else aabb.merge(b)
	var h := aabb.size.y * frac
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = maxf(h, aabb.size.x * wfrac) * 1.02
	root.add_child(cam)
	var c := Vector3(aabb.get_center().x, aabb.end.y - h * 0.5 - aabb.size.y * down, aabb.get_center().z)
	cam.look_at_from_position(c + Vector3(0, 0.15 * h, 4.0 * aabb.size.y), c, Vector3.UP)


func _process(_delta: float) -> bool:
	_frames += 1
	if _frames == 4:
		root.get_texture().get_image().save_png(_out)
		return true
	return false
