class_name FocusMark
extends MeshInstance3D
## Zielmarkierung: Tippt man im Kampf einen Gegner an, nehmen ihn alle Helden zuerst aufs Korn (Battle.focus).
## Am Boden unter ihm liegt dann ein dezenter roter Kreis mit vier kurzen Strichen nach außen, wie ein kleines
## Zielfernrohr. Bewusst zurückhaltend: dünne Linie, leicht durchscheinend, dunkle Unterlage für hellen Boden,
## kein Pulsieren und kein Leuchten. Beim Setzen blendet er in 0,15 s ein und zieht sich dabei von 125 % auf 100 %.

const FADE := 0.15
const COLOR := Color(1.0, 0.231, 0.231, 0.9)
const SHADE := Color(0.08, 0.0, 0.0, 0.45)

var target: Enemy
var _t := 0.0
var _mat: StandardMaterial3D


static func create() -> FocusMark:
	var m := FocusMark.new()
	var q := PlaneMesh.new()
	q.size = Vector2(1.0, 1.0)
	m.mesh = q
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m._mat = StandardMaterial3D.new()
	m._mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m._mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m._mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m._mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m._mat.albedo_texture = _texture()
	m._mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.material_override = m._mat
	m.visible = false
	return m


## Neues Ziel setzen (null = Markierung weg)
func show_on(e: Enemy) -> void:
	target = e
	_t = 0.0
	visible = e != null
	if e:
		_follow()


func _process(delta: float) -> void:
	if not visible:
		return
	if not (is_instance_valid(target) and target.alive):
		target = null
		visible = false
		return
	_t += delta
	_follow()


func _follow() -> void:
	var u := clampf(_t / FADE, 0.0, 1.0)
	var d := clampf(target.radius() * 3.4, 1.2, 4.0) * lerpf(1.25, 1.0, u)
	global_position = Vector3(target.global_position.x, 0.05, target.global_position.z)
	scale = Vector3(d, 1.0, d)
	_mat.albedo_color = Color(1, 1, 1, u)


## Bild der Markierung, einmal erzeugt: Kreis plus vier Striche, rot über einer doppelt so breiten dunklen Spur.
## Der Kreis liegt flach am Boden; die Kamera macht von selbst die flache Ellipse daraus.
static var _tex: Texture2D


static func _texture() -> Texture2D:
	if _tex:
		return _tex
	const N := 128
	const R := 0.56        # Kreis (Anteil der halben Bildbreite)
	const TICK0 := 0.66    # Striche beginnen außerhalb des Kreises ...
	const TICK1 := 0.90    # ... und enden hier
	const W := 0.034       # halbe Linienbreite rot
	const WS := 0.07       # halbe Breite der dunklen Unterlage
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var px := 2.0 / N
	for y in N:
		for x in N:
			var p := Vector2((x + 0.5) / N * 2.0 - 1.0, (y + 0.5) / N * 2.0 - 1.0)
			var d := absf(p.length() - R)
			for dir: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
				var s := clampf(p.dot(dir), TICK0, TICK1)
				d = minf(d, p.distance_to(dir * s))
			var red := clampf((W - d) / px + 0.5, 0.0, 1.0)
			var shade := clampf((WS - d) / px + 0.5, 0.0, 1.0)
			var c := SHADE
			c.a *= shade
			c = c.blend(Color(COLOR.r, COLOR.g, COLOR.b, COLOR.a * red))
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	_tex = ImageTexture.create_from_image(img)
	return _tex
