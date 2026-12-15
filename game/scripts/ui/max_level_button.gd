class_name MaxLevelButton
extends Control
## Kleiner Knopf „MAX“ neben dem Aufleveln (Heldenfenster) und über dem Ausbauen (Gebäudefenster),
## Wunsch 15.12.2026: levelt in einem Rutsch so weit, wie Karten, Gold und Sterne gerade reichen.
## Zeigt „MAX +n“ und den Goldpreis aller Stufen zusammen; geht nichts, ist er blass (Antippen erklärt
## dann über tapped, warum). Gezeichnet in seiner eigenen Größe, Schrift wächst mit der Höhe.

signal tapped

var levels := 0
var gold := 0
var stars := 0
## Langer Text („MAXIMALES LEVEL“) statt „MAX“, wenn genug Platz ist
var long_label := false

var _coin: Texture2D = preload("res://ui/icons/gold.webp")
var _star: Texture2D = preload("res://ui/icons/stars.webp")
var _press := false

const FILL := Color("#2a1d5e")
const FILL_OFF := Color("#2a2640")
const EDGE := Color("#ffd34d")
const EDGE_OFF := Color("#6d6890")
const TEXT := Color("#ffe27a")
const TEXT_OFF := Color("#a9a4c4")
const PLUS := Color("#7dff8a")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func set_plan(plan: Dictionary) -> void:
	levels = int(plan.get("levels", 0))
	gold = int(plan.get("gold", 0))
	stars = int(plan.get("stars", 0))
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = true
			queue_redraw()
		elif _press:
			_press = false
			queue_redraw()
			if Rect2(Vector2.ZERO, size).has_point(e.position):
				Sfx.play("click", 0.06)
				tapped.emit()
		accept_event()


func _draw() -> void:
	var on := levels > 0
	var r := Rect2(Vector2.ZERO, size)
	if _press:
		r = r.grow(-size.y * 0.04)
	var rad := r.size.y * 0.5
	var sb := StyleBoxFlat.new()
	sb.bg_color = FILL if on else FILL_OFF
	sb.border_color = EDGE if on else EDGE_OFF
	sb.set_border_width_all(maxi(1, roundi(size.y * 0.07)))
	sb.set_corner_radius_all(roundi(rad))
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = roundi(size.y * 0.08)
	sb.shadow_offset = Vector2(0, size.y * 0.06)
	draw_style_box(sb, r)
	var f := MockFonts.font("Fredoka", 700)
	var fs := maxi(6, roundi(size.y * 0.44))
	var fs2 := maxi(6, roundi(size.y * 0.38))
	var label := "MAXIMALES LEVEL" if long_label else "MAX"
	var plus := " +%d" % levels if on else ""
	var cost := MockScreen.num(gold) if on else ""
	var ic := size.y * 0.5
	var gap := size.y * 0.18
	var w_label := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var w_plus := f.get_string_size(plus, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var w_cost := f.get_string_size(cost, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
	var w_stars := 0.0
	var star_txt := str(stars)
	if on and stars > 0:
		w_stars = gap + ic + 2.0 + f.get_string_size(star_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
	var total := w_label + w_plus
	if on:
		total += gap + ic + 2.0 + w_cost + w_stars
	var x := r.get_center().x - total * 0.5
	var mid := r.get_center().y
	var base := mid + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5
	var base2 := mid + (f.get_ascent(fs2) - f.get_descent(fs2)) * 0.5
	_text(f, Vector2(x, base), label, fs, TEXT if on else TEXT_OFF)
	x += w_label
	if on:
		_text(f, Vector2(x, base), plus, fs, PLUS)
		x += w_plus + gap
		draw_texture_rect(_coin, Rect2(x, mid - ic * 0.5, ic, ic), false)
		x += ic + 2.0
		_text(f, Vector2(x, base2), cost, fs2, Color.WHITE)
		x += w_cost
		if stars > 0:
			x += gap
			draw_texture_rect(_star, Rect2(x, mid - ic * 0.5, ic, ic), false)
			x += ic + 2.0
			_text(f, Vector2(x, base2), star_txt, fs2, Color.WHITE)


func _text(f: Font, p: Vector2, t: String, fs: int, c: Color) -> void:
	draw_string_outline(f, p + Vector2(0, size.y * 0.03), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, roundi(fs * 0.18)), Color(0, 0, 0, 0.45))
	draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
