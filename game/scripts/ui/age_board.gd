class_name AgeBoard
extends SurvivalView
## Pips einmalige Frage nach dem Alter vor der ersten Werbung (Fassung A, freigegeben am 23.12.2026, Mockup
## https://claude.ai/artifact/FDY33fLcjebTq46p1aaYrq): unter 18 gibt es nur Werbung ohne persönlichen Zuschnitt, ab 18
## fragt Googles Einwilligungsfenster. Gespeichert wird nur „unter18“ oder „ab18“, nur auf dem Gerät (AdRules.set_age).
## Beide Knöpfe sehen gleich aus und ohne Antwort schließt das Fenster nicht: niemand soll zu einer Antwort gelockt werden.
## Geöffnet wird es über Ads.ask_age.

const LINE := Color("#7c5fe6")
const SOFT := "rgb(221, 211, 255)"
const SMALL := "rgb(195, 182, 245)"
const PIP := "res://ui/tutorial/pip_winken.webp"
const PIP_CUT := Rect2(79, 41, 354, 430)   # Figur ohne den leeren Rand des Bildes
const ASK_TEXT := "Danach richtet sich, welche Werbung du im Spiel siehst."
const X0 := 45.0
const CW := 300.0
## So lange nach dem Öffnen zählt kein Tippen: wer gerade noch im Menü tippt, soll nicht aus Versehen antworten
const LOCK := 0.6

var answered := Callable()   # bekommt "unter18" oder "ab18"
var _win := Rect2()
var _text_h := 0.0
var _done := false


static func open(host: Node, cb: Callable) -> AgeBoard:
	var l := CanvasLayer.new()
	l.layer = 80
	l.process_mode = Node.PROCESS_MODE_ALWAYS
	var b := AgeBoard.new()
	b.answered = cb
	l.add_child(b)
	host.add_child(l)
	return b


func _init() -> void:
	super()
	see_through = true


func _ready() -> void:
	super()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	(get_child(0) as ColorRect).color = Color(12 / 255.0, 6 / 255.0, 38 / 255.0, 0.76)
	_text_h = para(null, L.t(ASK_TEXT), Rect2(X0, 0, CW, 0), 16)
	var h := 77.0 + 32.0 + 8.0 + _text_h + 16.0 + 56.0 + 12.0 + 56.0 + 12.0 + 20.0 + 16.0
	_win = Rect2(24, (H - h) * 0.5, 342, h)
	_pop()


func _process(delta: float) -> void:
	super(delta)
	_pop()


func _pop() -> void:
	_paint.pivot_offset = _paint.size * 0.5
	_paint.scale = Vector2.ONE * lerpf(0.8, 1.0, CollectBoard._back(t / 0.3))
	_paint.modulate.a = clampf(t / 0.12, 0.0, 1.0)


func _gui_input(e: InputEvent) -> void:
	if t < LOCK:
		accept_event()
		return
	super(e)


func answer(age: String) -> void:
	if _done:
		return
	_done = true
	get_parent().queue_free()
	answered.call(age)


func paint(ci: CanvasItem) -> void:
	box(ci, Rect2(_win.position + Vector2(0, 8), _win.size), 22, Color("#150c3c"))
	box(ci, _win, 22, LINE)
	box(ci, _win.grow(-3), 19, Color("#2a1d68"))
	var pip := tex(PIP)
	if pip:
		var w := 156.0
		ci.draw_texture_rect_region(pip, px(Rect2(195.0 - w * 0.5, _win.position.y - 121.0, w, w * PIP_CUT.size.y / PIP_CUT.size.x)), PIP_CUT)
	var y := _win.position.y + 77.0
	label(ci, "Wie alt bist du?", Rect2(X0, y, CW, 32), 27, "rgb(255, 255, 255)")
	y += 40.0
	para(ci, L.t(ASK_TEXT), Rect2(X0, y, CW, 0), 16, SOFT, "center")
	y += _text_h + 16.0
	btn(ci, Rect2(X0, y, CW, 54), "Unter 18", "lila", answer.bind("unter18"), 20)
	y += 68.0
	btn(ci, Rect2(X0, y, CW, 54), "18 oder älter", "lila", answer.bind("ab18"), 20)
	y += 68.0
	label(ci, "Deine Antwort bleibt auf diesem Gerät.", Rect2(X0, y, CW, 20), 14, SMALL, "center", "Nunito", 700)
