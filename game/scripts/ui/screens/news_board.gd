class_name NewsBoard
extends SurvivalView
## Fenster „Was ist neu?“ (Mockup freigegeben am 22.12.2026, https://claude.ai/artifact/FYHignf7a8cWsXLryk4Tku): einmal je
## Update beim ersten Öffnen des Menüs, nur für Spieler, die das Spiel schon vorher hatten (MainMenu.maybe_show_news,
## Save „news_seen“). Später jederzeit über die Zeile „Was ist neu?“ in den Einstellungen. Der Inhalt lässt sich blättern.
## Beim nächsten Update: ID ändern und ENTRIES neu schreiben, sonst nichts.

const ID := "2026-12-weltraumschlacht"
## Abschnitte: [Schild, Farbe, Schrift, Einträge]; Eintrag: [Art, Titel, Text, Bild]. Art: gross (hervorgehobene Karte),
## bosse und arenen (Titel, Text und darunter die Bilder aus ROWS), bild (Bild links), text (ohne Bild)
const ENTRIES := [
	["Neu", Color("#ffc933"), "rgb(42, 21, 0)", [
		["gross", "Weltraumschlacht", "Lauf mit dem Finger durch die Arena. Monster kommen von allen Seiten, nach 4 Minuten der Boss. Ab Level 30.", "res://ui/challenge/modus_raumschlacht.webp"],
		["bosse", "Neun Bosse", "Drei je Schwierigkeit, jeder mit eigenen Angriffen. Wer kommt, entscheidet das Los.", ""],
		["text", "Pfeile und Kometen", "Giftpfeilschützen schießen aus der Ferne. Kometlinge leuchten auf und rasen dann die rote Bahn entlang.", ""],
		["arenen", "Drei Arenen", "Neonring, Frostkrater und Lavaschmiede.", ""],
		["bild", "Elf Helden", "Wer Fünkchen, Bello, Lilli, Nerd, Biker, Mister Smoking oder Jaspa freigeschaltet hat, wählt sie auch hier. Jeder hat einen eigenen Angriff und eigene Karten.", "res://ui/heroes2d/fuenkchen.png"],
		["bild", "Kometen-Liga", "Sammle Kometen und steige von Bronze bis Legende auf. Deine Heldenstufen zählen dort nicht, alle starten gleich.", "res://ui/liga/liga_gold.webp"],
		["text", "Doppeltes Tempo", "Oben links neben der Pause schaltest du auf x2 um.", ""],
		["bild", "Zwei Läufe am Tag frei", "Danach kostet ein Lauf Kampfzellen. Du findest die Weltraumschlacht unter „Spielmodi“.", "res://ui/icons/cells.webp"],
	]],
	["Angepasst", Color("#7fd3ff"), "rgb(6, 38, 60)", [
		["text", "Bilder bis zum Rand", "Startkarte, Basis und Spielmodi füllen jetzt den ganzen Bildschirm, ohne doppelten Planetenrand.", ""],
		["bild", "Neues Logo für Überleben", "Zu sehen unter „Spielmodi“.", "res://ui/challenge/modus_ueberleben.webp"],
		["text", "Neuer Zurückpfeil", "In Spielmodi, Challenge und Überleben.", ""],
		["text", "Hinweis auf neue Versionen", "Er erscheint jetzt auch, wenn du ins Spiel zurückkehrst.", ""],
	]],
	["Repariert", Color("#9df08e"), "rgb(12, 50, 16)", [
		["text", "", "Einige Knöpfe im Shop führten zu den Truhen statt zum richtigen Angebot.", ""],
		["text", "", "Im Fenster gesperrter Helden stand ein weißer Kasten hinter dem Bild.", ""],
	]],
]
## Bilderreihen unter einem Eintrag: Bilder, so viele je Reihe, Höhe einer Reihe
const ROWS := {
	"bosse": [["res://ui/bosse/welt_24.webp", "res://ui/bosse/welt_05.webp", "res://ui/bosse/welt_03.webp", "res://ui/bosse/welt_30.webp",
		"res://ui/bosse/welt_04.webp", "res://ui/bosse/welt_18.webp", "res://ui/bosse/welt_10.webp", "res://ui/bosse/welt_31.webp", "res://ui/bosse/welt_09.webp"], 5, 56.0],
	"arenen": [["res://ui/arena/klein_neon.webp", "res://ui/arena/klein_frost.webp", "res://ui/arena/klein_lava.webp"], 3, 66.0],
}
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
	var pic := {"gross": 78.0, "bild": 56.0}.get(kind, 0.0) as float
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
		if pic > 0.0:
			_picture(ci, str(it[3]), pr, 14.0 if big else 0.0)
		var ty := y + (h - text_h) * 0.5
		if title != "":
			label(ci, title, Rect2(tx, ty, tw, th - 2.0), 20.0 if big else 16.5, "rgb(255, 228, 138)" if big else TEXT, "left", "Fredoka", 600)
		_text(ci, str(it[2]), Rect2(tx, ty + th, tw, 0))
	if ROWS.has(kind):
		var files: Array = ROWS[kind][0]
		var per := int(ROWS[kind][1])
		var rh := float(ROWS[kind][2])
		var rows := ceili(files.size() / float(per))
		if ci:
			var bg := Rect2(X0, y + h + 9.0, CW, rows * rh + 6.0)
			box(ci, bg, 13, Color("#1a1149"))
			for i in files.size():
				# letzte Reihe mittig, wenn sie nicht voll ist
				var k := i / per
				var n := mini(per, files.size() - k * per)
				var cw := (CW - 8.0) / per
				var x0 := bg.position.x + 4.0 + (per - n) * cw * 0.5
				_picture(ci, str(files[i]), Rect2(x0 + (i % per) * cw + 3.0, bg.position.y + 6.0 + k * rh, cw - 6.0, rh - 6.0), 9.0 if kind == "arenen" else 0.0)
		h += rows * rh + 15.0
	return h


## Bild ganz in r, auf Wunsch mit runden Ecken
func _picture(ci: CanvasItem, path: String, r: Rect2, rad: float) -> void:
	var m := tex(path)
	if m == null:
		return
	var at := ChallengeBoard.fit(m, r)
	if rad <= 0.0:
		image(ci, m, at)
		return
	var q := px(at)
	var c := rad * s
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	for k in 4:
		var mid := Vector2(q.end.x - c if k in [0, 3] else q.position.x + c, q.end.y - c if k < 2 else q.position.y + c)
		for i in 9:
			var p := mid + Vector2.from_angle((k + i / 8.0) * PI * 0.5) * c
			pts.append(p)
			uvs.append((p - q.position) / q.size)
	ci.draw_colored_polygon(pts, Color.WHITE, uvs, m)


func _text(ci: CanvasItem, txt: String, r: Rect2) -> float:
	return para(ci, L.t(txt), r, 14, SOFT)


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
