class_name FreeRefillButton
extends Control
## Grüner Knopf „Kostenlos auffüllen“ der Testphase (Fenster „Energie“ und „Kampfzellen“, freigegeben am 02.01.2027).
## Er erscheint nur, solange die Käufe geschenkt sind (Save.free_refill). Das Bild ist der echte Knopf „Auffüllen“ ohne Schrift.

signal pressed

const TEX := preload("res://ui/frei_knopf.webp")
const PAD := 12.0       # Schattenrand im Bild (Mockup-Punkte)
const LINE := "Testphase: so oft du möchtest"
const LABEL := "Kostenlos auffüllen"

var _view: MockView
var _down := false


static func make(view: MockView) -> FreeRefillButton:
	var b := FreeRefillButton.new()
	b._view = view
	return b


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	var hit := _down and not mb.pressed and Rect2(Vector2.ZERO, size).has_point(mb.position)
	_down = mb.pressed
	queue_redraw()
	if hit:
		pressed.emit()


func _draw() -> void:
	var s := _view.s
	var w := size.x / s
	var dy := 2.0 if _down else 0.0
	var full := w + 2.0 * PAD
	draw_texture_rect(TEX, Rect2(Vector2(-PAD, -PAD + dy) * s, Vector2(full, full * TEX.get_height() / TEX.get_width()) * s), false)
	_fit(LABEL, Rect2(0, dy, w, 51), "Fredoka", 700, 19.0, "rgb(15, 62, 12)", w - 32.0)
	_fit(LINE, Rect2(0, -30, w, 18), "Nunito", 800, 13.0, "rgb(138, 90, 42)", w)


## Lange Übersetzungen werden kleiner statt über den Rand zu laufen
func _fit(txt: String, r: Rect2, family: String, weight: int, pt: float, color: String, wide: float) -> void:
	pt *= minf(1.0, wide / MockPaint.text_width(txt, family, weight, pt))
	MockPaint.text(_view, self, txt, r, family, weight, pt, color)
