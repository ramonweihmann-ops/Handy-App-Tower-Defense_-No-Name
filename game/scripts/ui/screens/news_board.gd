class_name NewsBoard
extends SurvivalView
## Fenster „Was ist neu?“ (Mockup freigegeben am 22.12.2026, https://claude.ai/artifact/FYHignf7a8cWsXLryk4Tku): einmal je
## Update beim ersten Öffnen des Menüs, nur für Spieler, die das Spiel schon vorher hatten (MainMenu.maybe_show_news,
## Save „news_seen“). Später jederzeit über die Zeile „Was ist neu?“ in den Einstellungen. Der Inhalt lässt sich blättern.
## Beim nächsten Update: ID ändern und ENTRIES neu schreiben, sonst nichts.

const ID := "2026-12-challenge"
## Abschnitte: [Schild, Farbe, Schrift, Einträge]; Eintrag: [Art, Titel, Text, Bild]. Art: gross (hervorgehobene Karte),
## monster (Titel, Text und die Reihe der fünf Monster), bild (Bild links), ziel (Fadenkreuz links), text (ohne Bild)
const ENTRIES := [
	["Neu", Color("#ffc933"), "rgb(42, 21, 0)", [
		["gross", "Challenge", "Drei Kisten auf jedem Planeten, mit bis zu 9 Talentsternen. Ab Level 10.", ""],
		["monster", "Fünf besondere Monster", "Vom Schneeball-Roller bis zur Skarabäus-Königin.", ""],
		["bild", "Neue Plasma-Anzeige", "Die Batterie zeigt deinen Vorrat. Die Zahl am Kabel zeigt, wie viel Plasma pro Sekunde dazukommt oder fehlt.", "res://ui/icons/plasma.webp"],
		["bild", "Alles einsammeln, alles sehen", "Sammelst du in der Basis alles auf einmal ein, zeigt ein Fenster, was jedes Gebäude geliefert hat.", "res://ui/icons/gold.webp"],
		["ziel", "Ziel markieren", "Tippe im Kampf auf einen Gegner, dann schießen alle Helden zuerst auf ihn.", ""],
	]],
	["Angepasst", Color("#7fd3ff"), "rgb(6, 38, 60)", [
		["bild", "Doppelt so viele Heldenkarten", "Nach jedem Sieg im Abenteuer.", "res://ui/icons/cards.webp"],
		["text", "Prime-Karte", "Bringt jetzt 50 % mehr Gold und Heldenkarten aus jedem Kampf.", ""],
		["text", "Rückenwind", "Nach einer Niederlage werden die Gegner in diesem Level etwas schwächer.", ""],
		["text", "Kraftfelder", "Ab Level 31 schützt ein Kraftfeld die Monster. Es lässt pro Sekunde nur einen Teil des Schadens durch. Bosse haben keins.", ""],
		["text", "Balancing", "Das Balancing der Helden wurde auf den späteren Planetenebenen angepasst.", ""],
		["text", "Heldenstufe", "Du siehst jetzt auch im Kampf, welche Stufe deine Helden haben.", ""],
	]],
	["Repariert", Color("#9df08e"), "rgb(12, 50, 16)", [
		["text", "", "Anzeigefehler bei Luftschlag und Bello bei doppeltem Tempo wurden behoben.", ""],
		["text", "", "Das Talent „Lernfreude“ gibt wieder die versprochene Chance auf eine Zusatzkarte.", ""],
	]],
]
const MONSTERS := ["schneeball_roller", "giftpfeilschuetze", "mechaniker_bot", "ballonfahrer", "skarabaeus_koenigin"]
const SOFT := "rgb(214, 207, 245)"
const LINE := Color("#7a63e6")
const HEAD := 76.0
const FOOT := 84.0
const MAX_H := 690.0
const X0 := 35.0       # Inhalt: linker Rand und Breite (Mockup-Punkte)
const CW := 320.0

var menu: MainMenu
var scroll := 0.0
var _list: List
var _content := 0.0    # Höhe des ganzen Inhalts
var _area := Rect2()   # sichtbarer Ausschnitt des Inhalts
var _win := Rect2()
var _pressed := false
var _drag := false
var _press_y := 0.0
var _from := 0.0
var _speed := 0.0


func _init(m: MainMenu) -> void:
	super()
	menu = m
	see_through = true
	_content = _entries(null)
	var h := minf(MAX_H, HEAD + _content + FOOT)
	_win = Rect2(17, (H - h) * 0.5, 356, h)
	_area = Rect2(_win.position + Vector2(3, HEAD), Vector2(350, h - HEAD - FOOT))


func _ready() -> void:
	super()
	(get_child(0) as ColorRect).color = Color(11 / 255.0, 5 / 255.0, 36 / 255.0, 0.8)
	_list = List.new()
	_list.view = self
	place_at(_list, _area)


func _process(delta: float) -> void:
	super(delta)
	if not _pressed and absf(_speed) > 4.0:
		scroll = clampf(scroll + _speed * delta, 0.0, max_scroll())
		_speed *= pow(0.03, delta)
	_list.inner.queue_redraw()


func max_scroll() -> float:
	return maxf(0.0, _content - _area.size.y)


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and mb.pressed:
			scroll = clampf(scroll + (60.0 if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -60.0), 0.0, max_scroll())
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_pressed = mb.pressed
			if mb.pressed:
				_press_y = mb.position.y
				_from = scroll
				_drag = false
				_speed = 0.0
			elif _drag:
				_drag = false
				_down = -1
				accept_event()
				return
	elif e is InputEventMouseMotion and _pressed:
		var mm := e as InputEventMouseMotion
		var dy := (mm.position.y - _press_y) / s
		if absf(dy) > 8.0:
			_drag = true
			_down = -1
		if _drag:
			scroll = clampf(_from - dy, 0.0, max_scroll())
			_speed = clampf(-mm.velocity.y / s, -2600.0, 2600.0)
			accept_event()
			return
	super(e)


func close() -> void:
	menu.close_board(self)


func paint(ci: CanvasItem) -> void:
	box(ci, Rect2(_win.position + Vector2(0, 8), _win.size).grow(3), 26, Color(0, 0, 0, 0.35))
	box(ci, _win, 24, LINE)
	box(ci, _win.grow(-3), 21, Color("#2c1f6e"))
	# Kopf: oben rund, unten gerade
	var head := Rect2(_win.position + Vector2(3, 3), Vector2(350, HEAD - 6))
	box(ci, head, 21, Color("#5b41cc"), Color("#3a2894"))
	box(ci, Rect2(head.position.x, head.end.y - 24, head.size.x, 24), 0, Color("#4532a8"), Color("#3a2894"))
	box(ci, Rect2(head.position.x, head.end.y, head.size.x, 3), 0, LINE)
	label(ci, "WAS IST NEU?", Rect2(X0, head.position.y + 10, 264, 30), 25, TEXT, "left", "Fredoka", 700, "0px 3px 0px #160b40")
	label(ci, "Dein Spiel wurde aktualisiert.", Rect2(X0, head.position.y + 41, 264, 20), 14, "rgb(226, 219, 255)", "left", "Nunito", 700)
	var x := Rect2(_win.end.x - 57, _win.position.y + 14, 44, 44)
	_hits.append([x, close])
	box(ci, Rect2(x.position + Vector2(0, 3), x.size), 12, Color("#a3261e"))
	box(ci, x, 12, Color("#e8453a"))
	label(ci, "×", x, 24, TEXT)
	# Bildlaufleiste
	if max_scroll() > 0.0:
		var bh := _area.size.y * _area.size.y / _content
		box(ci, Rect2(_win.end.x - 10, _area.position.y + 4 + (_area.size.y - 8 - bh) * scroll / max_scroll(), 4, bh), 2, LINE)
	box(ci, Rect2(_area.position.x, _area.end.y, 350, 2), 0, Color("#43338f"))
	btn(ci, Rect2(X0, _area.end.y + 13, CW, 52), "LOS GEHT’S", "green", close, 21)


## Alle Abschnitte untereinander ab y = 0; ohne ci wird nur gemessen. Gibt die Höhe zurück.
func _entries(ci: CanvasItem) -> float:
	var y := 14.0
	for sec in ENTRIES:
		var name := L.t(str(sec[0]))
		if ci:
			var w := MockPaint.text_width(name, "Fredoka", 700, 15) + 22.0
			box(ci, Rect2(X0, y, w, 24), 8, sec[1])
			label(ci, name, Rect2(X0, y, w, 24), 15, sec[2])
		y += 33.0
		for it in sec[3]:
			y += _entry(ci, it, y) + 9.0
		y += 7.0
	return y


func _entry(ci: CanvasItem, it: Array, y: float) -> float:
	var kind := str(it[0])
	var big := kind == "gross"
	var pic := {"gross": 78.0, "bild": 56.0, "ziel": 56.0}.get(kind, 0.0) as float
	var pad := 11.0 if big else 0.0
	var tx := X0 + pad + (pic + 12.0 if pic > 0.0 else 0.0)
	var tw := X0 + CW - pad - tx
	var title := str(it[1])
	var th := 0.0
	if title != "":
		th = 26.0 if big else 22.0
	var text_h := th + _text(null, str(it[2]), Rect2(tx, 0, tw, 0))
	var h := maxf(pic, text_h) + pad * 2.0
	if ci:
		var r := Rect2(X0, y, CW, h)
		if big:
			box(ci, r, 16, Color("#4a2c8f"))
			frame(ci, r, 16, Color("#ffc933"), 2.0)
		var pr := Rect2(X0 + pad, y + (h - pic) * 0.5, pic, pic)
		if kind == "ziel":
			_aim(ci, pr.get_center())
		elif big:
			ChallengeBoard.draw_chest(self, ci, 1, 3, false, pr.grow(4))
		elif pic > 0.0:
			image(ci, tex(str(it[3])), ChallengeBoard.fit(tex(str(it[3])), pr))
		var ty := y + (h - text_h) * 0.5
		if title != "":
			label(ci, title, Rect2(tx, ty, tw, th - 2.0), 20.0 if big else 16.5, "rgb(255, 228, 138)" if big else TEXT, "left", "Fredoka", 600)
		_text(ci, str(it[2]), Rect2(tx, ty + th, tw, 0))
	if kind == "monster":
		if ci:
			var row := Rect2(X0, y + h + 9.0, CW, 58)
			box(ci, row, 13, Color("#1a1149"))
			for i in MONSTERS.size():
				var m := tex("res://ui/neu/%s.webp" % MONSTERS[i])
				image(ci, m, ChallengeBoard.fit(m, Rect2(row.position.x + 9 + i * 61.0, row.position.y + 6, 58, 46)))
		h += 67.0
	return h


func _text(ci: CanvasItem, txt: String, r: Rect2) -> float:
	return para(ci, L.t(txt), r, 14, SOFT)


## Rotes Fadenkreuz wie die Markierung im Kampf
func _aim(ci: CanvasItem, c: Vector2) -> void:
	var red := Color("#ff5a4d")
	ci.draw_arc(c * s, 17 * s, 0, TAU, 48, red, 4 * s, true)
	for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		ci.draw_line((c + d * 13.0) * s, (c + d * 23.0) * s, red, 4 * s, true)
		ci.draw_circle((c + d * 13.0) * s, 2 * s, red)
		ci.draw_circle((c + d * 23.0) * s, 2 * s, red)
	ci.draw_circle(c * s, 4 * s, red)


## Ausschnitt mit dem blätterbaren Inhalt: schneidet ab, was über Kopf und Fuß hinausgeht
class List:
	extends Control
	var view: NewsBoard
	var inner: Control

	func _ready() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner = Control.new()
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.draw.connect(func() -> void:
			inner.draw_set_transform(-Vector2(view._area.position.x, view.scroll) * view.s)
			view._entries(inner))
		add_child(inner)
