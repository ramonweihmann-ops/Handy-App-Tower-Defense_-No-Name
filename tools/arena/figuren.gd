extends SceneTree
## Rendert die Monster der Weltraumschlacht als Bewegungsbögen aus den Modellen des Spiels: je Zeile eine Blickrichtung von
## „zum Betrachter“ über links bis „weg vom Betrachter“ (9 Zeilen zu 22,5°), die rechte Seite spiegelt das Spiel.
## Aufruf über tools/arena/figuren.sh. Helden und Boss laufen im Spiel als 3D-Modelle (scripts/arena/space_runner.gd).
# -- <ordner> name|glb|px|frames|anim|hoehe|dirs ...
var jobs: Array = []
var out := ""
var vp: SubViewport
var cam: Camera3D
var piv: Node3D
var model: Node3D
var sk: Skeleton3D
var an: AnimationPlayer
var job: PackedStringArray
var sheet: Image
var i := -1
var n := 0
var state := 0
var rest := {}
const PITCH := 46.0
const ROWS := 9

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	for k in range(1, a.size()): jobs.append(a[k].split("|"))
	vp = SubViewport.new(); vp.transparent_bg = true; vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new(); var e := Environment.new()
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0,0,0,0)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.80, 0.78, 0.95); e.ambient_light_energy = 0.75
	we.environment = e; vp.add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-55, -35, 0); sun.light_energy = 1.25; vp.add_child(sun)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam)
	piv = Node3D.new(); vp.add_child(piv)

func _aabb(nd: Node) -> AABB:
	var b := AABB(); var first := true
	for m in nd.find_children("*", "MeshInstance3D", true, false):
		var x: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
		b = x if first else b.merge(x); first = false
	return b

func _next() -> bool:
	if model: model.queue_free(); model = null
	if jobs.is_empty(): return false
	job = jobs.pop_front()
	model = (load(job[1]) as PackedScene).instantiate()
	piv.rotation = Vector3.ZERO
	piv.add_child(model)
	an = model.find_child("AnimationPlayer", true, false)
	sk = model.find_child("Skeleton3D", true, false)
	var b := _aabb(model)
	var h := b.size.y
	var px := int(job[2]); vp.size = Vector2i(px * 2, px * 2)
	var span := maxf(h, maxf(b.size.x, b.size.z)) * float(job[5])
	cam.size = span
	model.position = Vector3(-b.get_center().x, -b.position.y, -b.get_center().z)
	var c := Vector3(0, h * 0.42, 0)
	var d := Vector3(0, sin(deg_to_rad(PITCH)), cos(deg_to_rad(PITCH))) * span * 3.0
	cam.look_at_from_position(c + d, c, Vector3.UP); cam.far = span * 10
	n = int(job[3]); i = 0
	sheet = Image.create(px * n, px * ROWS, false, Image.FORMAT_RGBA8)
	print(job[0], " Schritt ", snappedf(_reach() / span, 0.001), " (Anteil der Kantenlänge) h ", h, " anims ", an.get_animation_list() if an else [])
	return true

## Weg eines Fußes nach vorn und hinten während der Bewegung, für ein Lauftempo ohne Rutschen
func _reach() -> float:
	var best := 0.0
	if an == null or sk == null: return 0.0
	an.play(job[4])
	for b in sk.get_bone_count():
		var nm := sk.get_bone_name(b).to_lower()
		if not (nm.contains("foot") or nm.contains("toe") or nm.contains("bein") or nm.contains("leg")): continue
		var lo := INF; var hi := -INF
		for k in 24:
			an.seek(an.get_animation(job[4]).length * k / 24.0, true)
			var z := (sk.global_transform * sk.get_bone_global_pose(b)).origin.z
			lo = minf(lo, z); hi = maxf(hi, z)
		best = maxf(best, hi - lo)
	return best

func _pose() -> void:
	var dirn := i / n; var k := i % n
	piv.rotation.y = -dirn * TAU / 16.0
	if an:
		an.play(job[4]); an.seek(an.get_animation(job[4]).length * k / n, true); an.pause()

func _process(_d: float) -> bool:
	if state == 0:
		if not _next(): return true
		state = 1; return false
	if state == 1:
		_pose(); state = 2; return false
	if state == 2 or state == 3:
		state += 1; return false
	var px := int(job[2])
	var im := vp.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(px, px, Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(im, Rect2i(0, 0, px, px), Vector2i((i % n) * px, (i / n) * px))
	i += 1
	if i >= n * ROWS:
		sheet.save_png("%s/%s.png" % [out, job[0]]); state = 0
	else: state = 1
	return false
