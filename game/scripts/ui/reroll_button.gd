class_name RerollButton
extends Control
## Knopf „Neu mischen“ unter der Heldenauswahl und der Kartenwahl: einmal je Kampf frei, danach gegen ein freiwilliges
## Video. Maße in Mockup-Punkten: 186 × 40 (k = Bildschirmpunkte je Mockup-Punkt).

signal pressed

const SIZE := Vector2(186, 40)
## „frei“, „video“ oder „leer“ (Reroll.mode)
var mode := "frei"
var left := Reroll.VIDEOS
var _down := false
var _miss := false


func bind(r: Reroll) -> void:
	mode = r.mode()
	left = r.videos_left()
	_miss = false
	queue_redraw()


## Es war kein Video da oder es wurde abgebrochen: nichts verbraucht
func miss() -> void:
	_miss = true
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)


func _gui_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT or mode == "leer":
		return
	accept_event()
	if _down and not mb.pressed and Rect2(Vector2.ZERO, size).has_point(mb.position):
		pressed.emit()
	_down = mb.pressed
	queue_redraw()


func _draw() -> void:
	var k := size.y / SIZE.y
	var r := Rect2(0, 0, size.x, size.y - 3.0 * k)
	if _down:
		r.position.y += 2.0 * k
	var ink := Color("4a2c00")
	var col := Color.WHITE
	match mode:
		"frei":
			MockPaint.rrect(self, Rect2(0, 3 * k, size.x, size.y - 3 * k), 15 * k, Color("3b1f9e"))
			MockPaint.rrect(self, r, 15 * k, Color("a27bff"), Color("6c42e6"))
			MockPaint.border(self, r, 15 * k, Color("d3c2ff"), 1.5 * k)
		"video":
			MockPaint.rrect(self, Rect2(0, 3 * k, size.x, size.y - 3 * k), 15 * k, Color("b96c00"))
			MockPaint.rrect(self, r, 15 * k, Color("ffd45e"), Color("ffae1f"))
			col = ink
		_:
			MockPaint.rrect(self, r, 15 * k, Color("241c58"))
			MockPaint.border(self, r, 15 * k, Color("5a4f96"), 1.5 * k)
			col = Color("8f86bd")
	var cy := r.get_center().y
	_arrows(Vector2(21 * k, cy), 9.5 * k, col, k)
	var f := MockFonts.font("Fredoka", 700)
	var n := MockFonts.font("Nunito", 800)
	var x := 38.0 * k
	draw_string(f, Vector2(x, cy - 1.0 * k), L.t("Neu mischen"), HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(15 * k), col)
	var note := {"frei": L.t("1× frei in diesem Kampf"), "video": L.t("Gerade ist kein Video da") if _miss else L.t("Video ansehen · noch %d×") % left, "leer": L.t("für diesen Kampf verbraucht")}
	draw_string(n, Vector2(x, cy + 11.5 * k), note[mode], HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(10 * k), Color(col, 0.92))
	if mode == "video":
		var c := Vector2(size.x - 18 * k, cy)
		draw_circle(c, 11 * k, Color("ffeab0"), true, -1.0, true)
		draw_circle(c, 9 * k, Color("e4552b"), true, -1.0, true)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-2.8, -4.5) * k, c + Vector2(4.6, 0) * k, c + Vector2(-2.8, 4.5) * k]), Color.WHITE)


## Zwei Pfeile im Kreis
func _arrows(c: Vector2, rad: float, col: Color, k: float) -> void:
	for a0 in [-2.75, 0.39]:
		draw_arc(c, rad, a0, a0 + 2.1, 24, col, 2.8 * k, true)
		var e: float = a0 + 2.1
		var tip := c + Vector2.from_angle(e + 0.62) * rad
		var base := c + Vector2.from_angle(e - 0.02) * rad
		var out := Vector2.from_angle(e)
		draw_colored_polygon(PackedVector2Array([tip, base + out * 4.6 * k, base - out * 4.6 * k]), col)
