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
## Großer goldener Knopf in zwei Zeilen („MAX LEVELN“, darunter +n und Preis), neben dem Aufleveln im Heldenfenster
var big := false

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
	if big:
		_draw_big()
		return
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
	var label := L.t("MAXIMALES LEVEL" if long_label else "MAX")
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
	t = L.t(t)
	draw_string_outline(f, p + Vector2(0, size.y * 0.03), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, roundi(fs * 0.18)), Color(0, 0, 0, 0.45))
	draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


## Goldener Knopf wie „Ausbauen“: dunklerer Sockel unten, helle Kante oben, Schrift dunkelbraun
func _draw_big() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if _press:
		r = r.grow(-size.y * 0.04)
	var rad := roundi(r.size.y * 0.5)
	var lip := r.size.y * 0.09
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(rad)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = roundi(size.y * 0.1)
	sb.shadow_offset = Vector2(0, size.y * 0.06)
	sb.bg_color = Color("#c26a0a")
	draw_style_box(sb, r)
	var top := StyleBoxFlat.new()
	top.set_corner_radius_all(rad)
	top.bg_color = Color("#ffc928")
	top.border_color = Color("#fff0a8")
	top.border_width_top = maxi(1, roundi(size.y * 0.05))
	draw_style_box(top, Rect2(r.position, r.size - Vector2(0, lip)))
	var shine := StyleBoxFlat.new()
	shine.set_corner_radius_all(rad)
	shine.bg_color = Color(1, 1, 0.85, 0.35)
	draw_style_box(shine, Rect2(r.position + Vector2(r.size.y * 0.3, r.size.y * 0.08), Vector2(r.size.x - r.size.y * 0.6, r.size.y * 0.3)))
	var f := MockFonts.font("Fredoka", 700)
	var ink := Color("#5a2a00")
	var cx := r.get_center().x
	var fs1 := maxi(6, roundi(r.size.y * 0.37))
	var fs2 := maxi(6, roundi(r.size.y * 0.32))
	var l1 := L.t("MAX LEVELN")
	var w1 := f.get_string_size(l1, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x
	if w1 > r.size.x - r.size.y * 0.5:
		fs1 = maxi(6, roundi(fs1 * (r.size.x - r.size.y * 0.5) / w1))
		w1 = f.get_string_size(l1, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x
	var y1 := r.position.y + r.size.y * 0.42
	draw_string(f, Vector2(cx - w1 * 0.5, y1), l1, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1, ink)
	var plus := "+%d" % levels
	var cost := MockScreen.num(gold)
	var ic := r.size.y * 0.34
	var gap := r.size.y * 0.12
	var wp := f.get_string_size(plus, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
	var wc := f.get_string_size(cost, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2).x
	var total := wp + gap + ic + 3.0 + wc
	var x := cx - total * 0.5
	var y2 := r.position.y + r.size.y * 0.78
	draw_string(f, Vector2(x, y2), plus, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, Color("#1f7a1f"))
	x += wp + gap
	draw_texture_rect(_coin, Rect2(x, y2 - ic * 0.85, ic, ic), false)
	x += ic + 3.0
	draw_string(f, Vector2(x, y2), cost, HORIZONTAL_ALIGNMENT_LEFT, -1, fs2, ink)
