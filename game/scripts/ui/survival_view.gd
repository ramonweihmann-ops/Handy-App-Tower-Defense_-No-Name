class_name SurvivalView
extends MockView
## Grundlage der Bildschirme im Modus Überleben (Start, Werkstatt, Rangliste, Ergebnis), gezeichnet nach den
## Mockups vom 02.12.2026 (https://claude.ai/artifact/MagRtGpRa2Senu6WSCg6Qc) auf 390 × 844 Mockup-Punkten.
## Flächen, Texte und Knöpfe zeichnet paint() der Bildschirme; Knöpfe werden dabei als Trefferflächen gemerkt.

const BG_TOP := Color("#3a2a90")
const BG_BOT := Color("#100a2c")
const CARD := Color(20 / 255.0, 14 / 255.0, 62 / 255.0, 0.88)
const CARD_LINE := Color("#4a3fb0")
const TEXT := "rgb(255, 247, 234)"
const MUTED := "rgb(185, 177, 230)"
const SHARD := "rgb(127, 233, 255)"
const GOLD := "rgb(255, 211, 77)"
const GREEN := "rgb(107, 220, 75)"
const SHADOW := "0px 2px 0px #1a0f3a"
## Knopffarben: oben, unten, Schatten, Schrift
const STYLES := {
	"gold": [Color("#ffe37a"), Color("#ffc93c"), Color("#b8791a"), "rgb(74, 32, 0)"],
	"green": [Color("#93f06e"), Color("#5fd447"), Color("#2f9a2a"), "rgb(18, 58, 10)"],
	"violet": [Color("#6f58e6"), Color("#5540c8"), Color("#35268f"), "rgb(255, 247, 234)"],
	"lila": [Color("#8d6bf2"), Color("#6a48d6"), Color("#4a2fa6"), "rgb(255, 255, 255)"],
	"grey": [Color("#3a3378"), Color("#2f2870"), Color("#221c58"), "rgb(185, 177, 230)"],
	"blue": [Color("#4a8bff"), Color("#2f66e0"), Color("#14408a"), "rgb(255, 247, 234)"],
}

var _paint: Paint
## Trefferflächen: [Rect2 in Mockup-Punkten, Callable]
var _hits: Array = []
var _down := -1
var _tex := {}
var t := 0.0
## durchsichtiger Hintergrund (Ergebnis über dem Kampf)
var see_through := false


func _init() -> void:
	super("")


func _ready() -> void:
	super()
	_fill.visible = false
	var back := ColorRect.new()
	back.color = Color(BG_BOT, 0.86 if see_through else 1.0)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	move_child(back, 0)
	_paint = Paint.new()
	_paint.view = self
	place_at(_paint, Rect2(0, 0, W, H))
	mouse_filter = Control.MOUSE_FILTER_STOP
	# ohne Mockup-Datei ruft MockView _layout() nicht von selbst auf (die Größe steht schon vor „resized“ fest)
	_layout()
	_layout.call_deferred()


func _process(delta: float) -> void:
	t += delta
	if _paint:
		_paint.queue_redraw()


## Von den Bildschirmen überschrieben: alles zeichnen und die Knöpfe mit button() anmelden
func paint(_ci: CanvasItem) -> void:
	pass


func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		return
	var mb := e as InputEventMouseButton
	var p: Vector2 = (mb.position - off) / s
	var hit := -1
	for i in _hits.size():
		if (_hits[i][0] as Rect2).grow(3.0).has_point(p):
			hit = i
	if mb.pressed:
		_down = hit
	else:
		if _down >= 0 and _down == hit:
			Sfx.play("click")
			var cb: Callable = _hits[hit][1]
			_down = -1
			cb.call()
		_down = -1
	accept_event()


func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]


# --- Zeichenhilfen (Rechtecke in Mockup-Punkten) ----------------------------------------

func px(r: Rect2) -> Rect2:
	return Rect2(r.position * s, r.size * s)


func box(ci: CanvasItem, r: Rect2, rad: float, top: Color, bottom := Color(0, 0, 0, -1)) -> void:
	MockPaint.rrect(ci, px(r), rad * s, top, bottom)


func frame(ci: CanvasItem, r: Rect2, rad: float, col: Color, w := 2.0) -> void:
	MockPaint.border(ci, px(r), rad * s, col, w * s)


func card(ci: CanvasItem, r: Rect2, fill := CARD, line := CARD_LINE) -> void:
	box(ci, r, 16, fill)
	frame(ci, r, 16, line, 2.0)


## Text in ein Rechteck (senkrecht mittig); align „center“, „left“ oder „right“. Gibt die Breite zurück.
func label(ci: CanvasItem, txt: String, r: Rect2, size: float, color := TEXT, align := "center", family := "Fredoka",
		weight := 700, shadow := "") -> float:
	txt = L.t(txt)
	var w := MockPaint.text_width(txt, family, weight, size)
	if w > r.size.x and r.size.x > 0.0:
		# zu lang: kleiner schreiben, bis es passt
		size *= r.size.x / w
		w = r.size.x
	var x := r.position.x
	if align == "center":
		x = r.position.x + (r.size.x - w) * 0.5
	elif align == "right":
		x = r.end.x - w
	var h := size * 1.25
	MockPaint.text(self, ci, txt, Rect2(x, r.position.y + (r.size.y - h) * 0.5, w, h), family, weight, size, color, shadow)
	return w


## Fließtext über mehrere Zeilen (links), umbricht an Leerzeichen; gibt die Höhe zurück (ohne ci wird nur gemessen)
func para(ci: CanvasItem, txt: String, r: Rect2, size: float, color := MUTED, align := "left") -> float:
	txt = L.t(txt)
	var lines: Array[String] = [""]
	for word in txt.split(" "):
		var cand := word if lines[-1] == "" else lines[-1] + " " + word
		if MockPaint.text_width(cand, "Nunito", 800, size) > r.size.x and lines[-1] != "":
			lines.append(word)
		else:
			lines[-1] = cand
	var y := r.position.y
	for l in lines:
		if ci:
			label(ci, l, Rect2(r.position.x, y, r.size.x, size * 1.35), size, color, align, "Nunito", 800)
		y += size * 1.4
	return y - r.position.y


func image(ci: CanvasItem, tx: Texture2D, r: Rect2, mod := Color.WHITE) -> void:
	if tx:
		ci.draw_texture_rect(tx, px(r), false, mod)


## Bild so in ein Rechteck, dass es ganz ausgefüllt ist (überstehende Ränder abgeschnitten)
func cover(ci: CanvasItem, tx: Texture2D, r: Rect2) -> void:
	if tx == null:
		return
	var ts := tx.get_size()
	var k := maxf(r.size.x / ts.x, r.size.y / ts.y)
	var src := Rect2((ts - r.size / k) * 0.5, r.size / k)
	ci.draw_texture_rect_region(tx, px(r), src)


func shard(ci: CanvasItem, r: Rect2) -> void:
	image(ci, tex("res://ui/ueberleben/sternensplitter.webp"), r)


func medal(i: int) -> Texture2D:
	if i < 0:
		return tex("res://ui/ueberleben/symbol.webp")
	return tex("res://ui/ueberleben/medaille_%dmin.webp" % SurvivalData.medal_minutes(mini(i, SurvivalData.MEDALS.size() - 1)))


## Knopf (btn, weil MockView.button schon belegt ist) mit Verlauf und Schatten; meldet ihn als Trefferfläche an. extra(ci, rect) zeichnet z. B. einen Chip daneben.
func btn(ci: CanvasItem, r: Rect2, txt: String, style: String, on_press: Callable, size := 20.0, extra := Callable()) -> void:
	var st: Array = STYLES[style]
	var idx := _hits.size()
	_hits.append([r, on_press])
	var down := _down == idx
	var rr := Rect2(r.position + Vector2(0, 3 if down else 0), r.size)
	if not down:
		box(ci, Rect2(r.position + Vector2(0, 4), r.size), 14, st[2])
	box(ci, rr, 14, st[0], st[1])
	var w := MockPaint.text_width(txt, "Fredoka", 700, size)
	var ew := 0.0
	if extra.is_valid():
		ew = float(extra.call(null, Rect2()))
	var x := rr.position.x + (rr.size.x - w - (ew + 8.0 if ew > 0.0 else 0.0)) * 0.5
	label(ci, txt, Rect2(x, rr.position.y, w, rr.size.y), size, st[3], "left")
	if ew > 0.0:
		extra.call(ci, Rect2(x + w + 8.0, rr.position.y + (rr.size.y - 24.0) * 0.5, ew, 24.0))


## Zurück-Knopf oben links: runder Comic-Knopf mit dickem weißem Pfeil statt des Schriftzeichens „←“
func back_btn(ci: CanvasItem, at: Vector2, on_press: Callable) -> void:
	var down := _down == _hits.size()
	_hits.append([Rect2(at, Vector2(44, 44)).grow(4.0), on_press])
	var c := at + Vector2(22, 24 if down else 21)
	if not down:
		disc(ci, c + Vector2(0, 4), 22, Color("#1b1250"))
	disc(ci, c, 22, Color("#ffffff"))
	disc(ci, c, 19.4, Color("#6a4be0"))
	disc(ci, c - Vector2(0, 1.6), 17.8, Color("#8a6bff"))
	# Pfeil: erst dick und dunkel als Umriss, dann weiß
	var tip := c + Vector2(-9.0, -0.6)
	for pass_ in [[8.6, Color("#33208f"), Vector2(0, 1.2)], [4.8, Color("#ffffff"), Vector2.ZERO]]:
		var o: Vector2 = pass_[2]
		_round_line(ci, tip + o, tip + Vector2(17.5, 0) + o, pass_[0], pass_[1])
		_round_line(ci, tip + o, tip + Vector2(7.2, -7.2) + o, pass_[0], pass_[1])
		_round_line(ci, tip + o, tip + Vector2(7.2, 7.2) + o, pass_[0], pass_[1])


func disc(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(c * s, r * s, col, true, -1.0, true)


## Linie mit runden Enden (Mockup-Punkte)
func _round_line(ci: CanvasItem, a: Vector2, b: Vector2, w: float, col: Color) -> void:
	ci.draw_line(a * s, b * s, col, w * s, true)
	disc(ci, a, w * 0.5, col)
	disc(ci, b, w * 0.5, col)


## Kleiner Chip im Knopf („frei · 2 von 2“ oder Kampfzelle mit Kosten); ohne ci: nur die Breite
func chip(ci: CanvasItem, r: Rect2, txt: String, icon: String, color := "rgb(74, 32, 0)") -> float:
	var w := MockPaint.text_width(txt, "Fredoka", 700, 12) + 14.0 + (20.0 if icon != "" else 0.0)
	if ci == null:
		return w
	box(ci, Rect2(r.position, Vector2(w, r.size.y)), 11, Color(0, 0, 0, 0.18))
	var x := r.position.x + 7.0
	if icon != "":
		image(ci, tex(icon), Rect2(x, r.position.y + 3, 18, 18))
		x += 20.0
	label(ci, txt, Rect2(x, r.position.y, w, r.size.y), 12, color, "left")
	return w


## Kopfleiste: Zurück, Titel, rechts die Sternensplitter
func topbar(ci: CanvasItem, title: String, on_back: Callable, shards := true) -> void:
	back_btn(ci, Vector2(16, 16), on_back)
	label(ci, title, Rect2(70, 18, 250, 40), 24, TEXT, "center", "Fredoka", 700, SHADOW)
	if shards:
		var n := MockScreen.num(Save.survival_shards())
		var w := MockPaint.text_width(n, "Fredoka", 700, 15) + 40.0
		var r := Rect2(374 - w, 22, w, 32)
		box(ci, r, 16, Color(12 / 255.0, 8 / 255.0, 32 / 255.0, 0.92))
		frame(ci, r, 16, Color("#3a3660"), 1.5)
		shard(ci, Rect2(r.position.x + 7, 27, 22, 22))
		label(ci, n, Rect2(r.position.x + 32, 22, w - 36, 32), 15, TEXT, "left")


class Paint:
	extends Control
	var view: SurvivalView

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		view._hits.clear()
		if not view.see_through:
			# bis zu den Bildschirmrändern, auch unter die Selfie-Kamera (sonst stand der Verlauf als Kasten im Bild)
			var o := view.off / view.s + Vector2.ONE
			view.box(self, Rect2(-o.x, -o.y, MockView.W + o.x * 2.0, o.y + 1.0), 0, view.BG_TOP)
			view.box(self, Rect2(-o.x, 0, MockView.W + o.x * 2.0, MockView.H), 0, view.BG_TOP, view.BG_BOT)
		view.paint(self)
