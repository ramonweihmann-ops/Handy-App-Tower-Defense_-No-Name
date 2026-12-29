class_name AdButton
extends Control
## Gelber Knopf „freiwilliges Video“ mit Abspiel-Zeichen (Werbeplan-Mockup, wie „Belohnung verdoppeln“).
## Nach dem Tippen kann er zum grünen Hinweis werden (show_done).

signal pressed

var title := ""
var note := ""
var _done := false
var _down := false


static func make(t: String, n: String) -> AdButton:
	var b := AdButton.new()
	b.title = t
	b.note = n
	return b


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func show_done(t: String) -> void:
	_done = true
	title = t
	note = ""
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT or _done:
		return
	accept_event()
	if _down and not mb.pressed and Rect2(Vector2.ZERO, size).has_point(mb.position):
		pressed.emit()
	_down = mb.pressed
	queue_redraw()


func _draw() -> void:
	var k := size.y / (62.0 if size.y < size.x * 0.3 else 82.0)
	var r := Rect2(0, 0, size.x, size.y - 4.0 * k)
	var f := MockFonts.font("Fredoka", 700)
	var fs := roundi(19.0 * k)
	var title := L.t(self.title)
	var note := L.t(self.note)
	if _done:
		MockPaint.rrect(self, r, 18 * k, Color(20 / 255.0, 70 / 255.0, 30 / 255.0, 0.9))
		MockPaint.border(self, r, 18 * k, Color("7dff8a"), 2 * k)
		draw_string(f, Vector2(0, r.get_center().y + fs * 0.35), L.t(title), HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, Color("b6ff8a"))
		return
	if _down:
		r.position.y += 2.0 * k
	MockPaint.rrect(self, Rect2(Vector2(0, 4.0 * k), Vector2(size.x, size.y - 4.0 * k)), 18 * k, Color("b96c00"))
	MockPaint.rrect(self, r, 18 * k, Color("ffd45e"), Color("ffae1f"))
	var c := Vector2(36.0 * k, r.get_center().y)
	draw_circle(c, 20 * k, Color("ffeab0"))
	draw_circle(c, 17 * k, Color("e4552b"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -8) * k, c + Vector2(8, 0) * k, c + Vector2(-5, 8) * k]), Color.WHITE)
	var x := 66.0 * k
	var w := size.x - x - 8.0 * k
	while fs > 8 and f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	draw_string(f, Vector2(x, c.y - 1.0 * k), title, HORIZONTAL_ALIGNMENT_LEFT, w, fs, Color("4a2c00"))
	draw_string(MockFonts.font("Nunito", 800), Vector2(x, c.y + 15.0 * k), note, HORIZONTAL_ALIGNMENT_LEFT, w, roundi(12.0 * k), Color("4a2c00"))
