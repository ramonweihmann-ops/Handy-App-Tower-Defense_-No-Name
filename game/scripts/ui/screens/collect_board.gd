class_name CollectBoard
extends SurvivalView
## Fenster „Alles eingesammelt!“ im Basislager (Mockup freigegeben am 23.12.2026,
## https://claude.ai/artifact/4AYg85RGsxYH4VeGpALY9i): nach „Alle einsammeln“ oben die Summe je Sorte (springt auf und zählt
## hoch), darunter jedes Gebäude mit dem, was es geliefert hat. Bleibt offen, bis man „SUPER!“ oder daneben tippt; danach
## fliegen Gold, Edelsteine und Energie in die Kopfleiste. Gutgeschrieben ist beim Öffnen schon alles (BaseTab.collect_all).

const ORDER := ["gold", "cards", "gems", "stars", "energy"]
const NAMES := {"gold": "Gold", "cards": "Heldenkarten", "gems": "Edelsteine", "stars": "Talentsterne", "energy": "Energie"}
## Ziele in der Kopfleiste (Mockup-Punkte)
const FLY_TO := {"energy": Vector2(89, 31), "gold": Vector2(180, 31), "gems": Vector2(267, 31)}
const LINE := Color("#7c5fe6")
const SOFT := "rgb(221, 211, 255)"
const SUM := "rgb(255, 224, 138)"
const HEAD := 66.0
const FOOT := 78.0
const GAP := 8.0
const X0 := 37.0       # Inhalt: linker Rand und Breite (Mockup-Punkte)
const CW := 316.0
## So lange nach dem Öffnen zählt kein Tippen: ein Doppeltipp auf „Alle einsammeln“ soll das Fenster nicht gleich schließen
const LOCK := 0.35

var menu: MainMenu
var got: Array = []        # je Gebäude [Kennung, Sorte, Menge]
var sums: Array = []       # je Sorte [Sorte, Menge], in der Reihenfolge von ORDER
var _tiles: Array[Rect2] = []
var _win := Rect2()
var _rows_y := 0.0
var _row := 49.0
var _outside := false
var _closed := false


func _init(m: MainMenu, collected: Array) -> void:
	super()
	menu = m
	got = collected
	see_through = true
	for item in ORDER:
		var n := 0
		for g in got:
			if str(g[1]) == item:
				n += int(g[2])
		if n > 0:
			sums.append([item, n])
	_row = 44.0 if got.size() > 6 else 49.0
	var sz := _tile_size()
	var cols := _cols()
	var lines := ceili(sums.size() / float(cols))
	var h := HEAD + 14.0 + lines * (sz.y + GAP) + 4.0 + got.size() * _row + 8.0 + FOOT
	_win = Rect2(19, (H - h) * 0.5, 352, h)
	for i in sums.size():
		var line := i / cols
		var in_line := mini(cols, sums.size() - line * cols)
		var w := in_line * sz.x + (in_line - 1) * GAP
		_tiles.append(Rect2(Vector2(195.0 - w * 0.5 + (i % cols) * (sz.x + GAP), _win.position.y + HEAD + 14.0 + line * (sz.y + GAP)), sz))
	_rows_y = _win.position.y + HEAD + 14.0 + lines * (sz.y + GAP) + 4.0


func _cols() -> int:
	return 1 if sums.size() == 1 else (2 if sums.size() in [2, 4] else 3)


func _tile_size() -> Vector2:
	return [Vector2(170, 136), Vector2(149, 106), Vector2(99, 106)][_cols() - 1]


func _ready() -> void:
	super()
	(get_child(0) as ColorRect).color = Color(12 / 255.0, 6 / 255.0, 38 / 255.0, 0.76)
	_pop()
	Sfx.play("reward")


func _process(delta: float) -> void:
	super(delta)
	_pop()


## Fenster springt beim Öffnen auf
func _pop() -> void:
	_paint.pivot_offset = _paint.size * 0.5
	_paint.scale = Vector2.ONE * lerpf(0.8, 1.0, _back(t / 0.28))
	_paint.modulate.a = clampf(t / 0.12, 0.0, 1.0)


static func _back(x: float) -> float:
	var p := clampf(x, 0.0, 1.0) - 1.0
	return 1.0 + 2.7 * p * p * p + 1.7 * p * p


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var mb := e as InputEventMouseButton
		if t < LOCK:
			accept_event()
			return
		var out := not _win.grow(6.0).has_point((mb.position - off) / s)
		if mb.pressed:
			_outside = out
		elif out and _outside:
			accept_event()
			close()
			return
	super(e)


func close() -> void:
	if _closed:
		return
	_closed = true
	var fly := Fly.new()
	for i in sums.size():
		if FLY_TO.has(sums[i][0]):
			fly.add(_icon(sums[i][0]), off + _pic(_tiles[i]).get_center() * s, off + (FLY_TO[sums[i][0]] as Vector2) * s, 28.0 * s)
	menu.add_child(fly)
	menu.close_board(self)


func _icon(item: String) -> Texture2D:
	return tex("res://ui/icons/%s.webp" % item)


## Platz des Symbols in der Kachel
func _pic(r: Rect2) -> Rect2:
	var h := r.size.y * 0.5
	return Rect2(r.position + Vector2(0, 9), Vector2(r.size.x, h - 6.0))


func paint(ci: CanvasItem) -> void:
	box(ci, Rect2(_win.position + Vector2(0, 8), _win.size), 22, Color("#150c3c"))
	box(ci, _win, 22, LINE)
	box(ci, _win.grow(-3), 19, Color("#2a1d68"))
	# Kopf: oben rund, unten gerade
	var head := Rect2(_win.position + Vector2(3, 3), Vector2(_win.size.x - 6, HEAD - 6))
	box(ci, head, 19, Color("#6243cf"), Color("#4a30a8"))
	box(ci, Rect2(head.position.x, head.end.y - 22, head.size.x, 22), 0, Color("#5337b6"), Color("#4a30a8"))
	box(ci, Rect2(head.position.x, head.end.y, head.size.x, 3), 0, LINE)
	label(ci, "ALLES EINGESAMMELT!", Rect2(X0, head.position.y + 7, CW, 28), 23, TEXT, "center", "Fredoka", 700, "0px 3px 0px #160b40")
	label(ci, L.t("Aus 1 Gebäude") if got.size() == 1 else L.t("Aus %d Gebäuden") % got.size(),
		Rect2(X0, head.position.y + 35, CW, 20), 14.5, SOFT, "center", "Nunito", 700)
	for i in sums.size():
		_tile(ci, i)
	# je Gebäude eine Zeile
	var pic := Vector2(56, _row - 9.0)
	for i in got.size():
		var y := _rows_y + i * _row
		var item := str(got[i][1])
		box(ci, Rect2(X0, y, CW, 1), 0, Color(1, 1, 1, 0.14))
		cover(ci, tex("res://ui/base/bild_%s.webp" % got[i][0]), Rect2(Vector2(X0, y + 5), pic))
		var n := "+" + MockScreen.num(int(got[i][2]))
		var w := MockPaint.text_width(n, "Fredoka", 700, 16)
		label(ci, n, Rect2(X0 + CW - w, y, w, _row), 16, SUM, "right")
		image(ci, _icon(item), ChallengeBoard.fit(_icon(item), Rect2(X0 + CW - w - 26, y + (_row - 21) * 0.5, 21, 21)))
		label(ci, str(BaseData.info(str(got[i][0]))["name"]), Rect2(X0 + 66, y, CW - w - 100, _row), 14.5, TEXT, "left", "Nunito", 800)
	box(ci, Rect2(_win.position.x + 3, _win.end.y - FOOT, _win.size.x - 6, 1), 0, Color(1, 1, 1, 0.14))
	btn(ci, Rect2(X0, _win.end.y - FOOT + 11, CW, 48), "SUPER!", "green", close, 21)


## Kachel einer Sorte: springt nacheinander auf, die Zahl zählt hoch
func _tile(ci: CanvasItem, i: int) -> void:
	var from := 0.15 + i * 0.1
	if t <= from:
		return
	var r := _tiles[i]
	var k := lerpf(0.4, 1.0, _back((t - from) / 0.36))
	ci.draw_set_transform(r.get_center() * s * (1.0 - k), 0.0, Vector2(k, k))
	box(ci, r, 14, Color("#1d1350"))
	var ic := _icon(sums[i][0])
	image(ci, ic, ChallengeBoard.fit(ic, _pic(r)))
	var big := r.size.y > 120.0
	var y := _pic(r).end.y + 2.0
	label(ci, "+" + MockScreen.num(shown(i)), Rect2(r.position.x + 5, y, r.size.x - 10, 30 if big else 27), 26 if big else 22, SUM)
	label(ci, str(NAMES[sums[i][0]]), Rect2(r.position.x + 5, y + (30 if big else 26), r.size.x - 10, 18), 13.5, TEXT, "center", "Nunito", 800)
	ci.draw_set_transform(Vector2.ZERO)


## Gezeigte Zahl der Sorte i: zählt gut eine halbe Sekunde hoch, endet immer genau auf der Summe
func shown(i: int) -> int:
	var p := clampf((t - 0.2 - i * 0.1) / 0.6, 0.0, 1.0)
	return roundi(int(sums[i][1]) * (1.0 - pow(1.0 - p, 3.0)))


## Symbole auf dem Weg in die Kopfleiste; räumt sich selbst weg
class Fly:
	extends Control
	const TIME := 0.52
	const COUNT := 6
	const STEP := 0.045
	var _parts: Array = []     # [Bild, von, nach, Größe, Start]
	var _t := 0.0

	func _ready() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func add(pic: Texture2D, from: Vector2, to: Vector2, size_px: float) -> void:
		for i in COUNT:
			_parts.append([pic, from + Vector2(randf_range(-1, 1), randf_range(-0.8, 0.8)) * size_px, to, size_px, i * STEP])

	func _process(delta: float) -> void:
		_t += delta
		if _parts.is_empty() or _t > TIME + COUNT * STEP:
			queue_free()
		queue_redraw()

	func _draw() -> void:
		for p in _parts:
			var k: float = (_t - float(p[4])) / TIME
			if k >= 1.0 or p[0] == null:
				continue
			k = pow(maxf(k, 0.0), 2.2)
			var sz: Vector2 = Vector2.ONE * float(p[3]) * lerpf(1.0, 0.6, k)
			draw_texture_rect(p[0], Rect2((p[1] as Vector2).lerp(p[2], k) - sz * 0.5, sz), false)
