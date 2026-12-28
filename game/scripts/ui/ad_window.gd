class_name AdWindow
extends CanvasLayer
## Testanzeige der Werbung (Ads.Placeholder) und die kurze Ankündigung davor. Nach dem freigegebenen Werbeplan-Mockup.

const SECS := 5.0

var kind := ""
var done := Callable()
var _left := SECS
var _x: Button
var _view: Control


static func open(host: Node, k: String, cb: Callable) -> AdWindow:
	var w := AdWindow.new()
	w.kind = k
	w.done = cb
	host.add_child(w)
	return w


## „Geschafft! Kurze Werbung, dann deine Beute.“ – der Aufrufer schließt die Tafel wieder
static func announce(host: Node, won: bool) -> CanvasLayer:
	var l := CanvasLayer.new()
	l.layer = 90
	var bg := ColorRect.new()
	bg.color = Color("150f38")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.add_child(bg)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.add_child(c)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	c.add_child(v)
	v.add_child(_line("Geschafft!" if won else "Schild gefallen", 58, Color("ffc23d"), "Fredoka", 700))
	v.add_child(_line(L.f("Kurze Werbung, dann deine %s.", ("Beute" if won else "Trostpreise")), 28, Color.WHITE, "Nunito", 800))
	host.add_child(l)
	return l


static func _line(txt: String, size: int, col: Color, family: String, weight: int) -> Label:
	var t := Label.new()
	t.text = txt
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_override("font", MockFonts.font(family, weight))
	t.add_theme_font_size_override("font_size", size)
	t.add_theme_color_override("font_color", col)
	return t


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_view = ColorRect.new()
	(_view as ColorRect).color = Color("eef0f4")
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_view)
	var ink := Color("23262e")
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.add_child(c)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	c.add_child(v)
	v.add_child(_line("Freiwilliges Video" if kind == "video" else "Pflichtwerbung", 30, ink, "Nunito", 800))
	v.add_child(_line("Hier läuft die Anzeige", 50, ink, "Fredoka", 700))
	v.add_child(_line("Platzhalter, keine echte Werbung", 28, ink, "Nunito", 800))
	_x = Button.new()
	_x.disabled = true
	_x.focus_mode = Control.FOCUS_NONE
	_x.add_theme_font_override("font", MockFonts.font("Fredoka", 700))
	_x.add_theme_font_size_override("font_size", 34)
	for st in ["normal", "hover", "pressed", "disabled"]:
		var b := StyleBoxFlat.new()
		b.bg_color = Color("c6cad3") if st == "disabled" else ink
		b.set_corner_radius_all(46)
		_x.add_theme_stylebox_override(st, b)
	_x.add_theme_color_override("font_disabled_color", ink)
	_x.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_x.position = Vector2(-124, 72)
	_x.size = Vector2(92, 92)
	_view.add_child(_x)
	_x.pressed.connect(close)
	_x.text = str(int(SECS))


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta / maxf(0.01, Engine.time_scale)
	_x.text = str(ceili(_left)) if _left > 0.0 else "×"
	_x.disabled = _left > 0.0


func close() -> void:
	if _left > 0.0:
		return
	var cb := done
	done = Callable()
	queue_free()
	if cb.is_valid():
		cb.call(true)
