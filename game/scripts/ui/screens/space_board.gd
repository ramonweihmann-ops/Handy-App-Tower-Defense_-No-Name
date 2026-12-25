class_name SpaceBoard
extends SurvivalView
## Weltraumschlacht im Menü (Mockup 24.12.2026): Start mit laufender Vorschau der Arena, Wahl von Held und
## Schwierigkeit, Kometen-Liga. Geöffnet über die Karte in „Spielmodi“ (MainMenu.open_space).

const PREVIEW := Rect2(22, 88, 346, 380)
const LINE := Color("#4b3aa8")
const SEL := Color("#ffd367")
const SOFT := "rgb(221, 211, 255)"
const GEM := "res://ui/icons/gems.webp"

var menu: MainMenu
var view := "start"
var hero := "dusty"
var tier := "einfach"
var _field: SpaceField
var _over: Control
var _sim: SpaceSim


func _init(m: MainMenu, v := "start") -> void:
	super()
	menu = m
	view = v
	hero = str(Save.space()["hero"])
	if not Save.space_hero(hero):
		hero = SpaceData.HERO_ORDER[0]
	tier = str(Save.space()["tier"])


func _ready() -> void:
	super()
	_field = SpaceField.new(true)
	_field.zoom = 0.32
	place_at(_field, PREVIEW)
	_over = Control.new()
	_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_frame)
	place_at(_over, PREVIEW)
	_new_preview()


## Die Vorschau spielt sich selbst: ein Lauf ab der zweiten Minute
func _new_preview() -> void:
	_sim = SpaceSim.new(SpaceData.HERO_ORDER.pick_random(), "einfach", SpaceData.ARENAS.pick_random())
	_sim.auto = true
	_sim.demo = true
	_sim.t = 140.0
	for i in 120:
		_sim.step(1.0 / 30.0)
	_field.show_sim(_sim)


func _process(delta: float) -> void:
	super(delta)
	var on := view == "start"
	_field.visible = on
	_over.visible = on
	if on:
		_sim.step(minf(delta, 0.05))
		_sim.t = minf(_sim.t, 150.0)
		_field.frame(minf(delta, 0.05))
		_over.queue_redraw()


## Runde Ecken und Rahmen über der Vorschau
func _draw_frame() -> void:
	var r := 20.0 * s
	var sz := _over.size
	for i in 4:
		var c := Vector2(0.0 if i in [0, 3] else sz.x, 0.0 if i < 2 else sz.y)
		var m := c + Vector2(r if c.x == 0.0 else -r, r if c.y == 0.0 else -r)
		var pts := PackedVector2Array([c])
		var a0 := Vector2(c.x - m.x, 0).angle()
		var a1 := Vector2(0, c.y - m.y).angle()
		for k in 9:
			var a := lerp_angle(a0, a1, k / 8.0)
			pts.append(m + Vector2(cos(a), sin(a)) * r)
		var y := (PREVIEW.position.y + (0.0 if i < 2 else PREVIEW.size.y)) / H
		_over.draw_colored_polygon(pts, BG_TOP.lerp(BG_BOT, y))
	MockPaint.border(_over, Rect2(Vector2.ZERO, sz), r, Color("#8f74ff"), 3.0 * s)


func _back() -> void:
	if view == "start":
		menu.close_board(self)
	else:
		view = "start"


func paint(ci: CanvasItem) -> void:
	match view:
		"wahl":
			_paint_pick(ci)
		"liga":
			_paint_league(ci)
		_:
			_paint_start(ci)


static func next_text(comets: int) -> String:
	var lg := SpaceData.league(comets)
	if lg + 1 >= SpaceData.LEAGUES.size():
		return "Höchste Liga erreicht"
	var n: Dictionary = SpaceData.LEAGUES[lg + 1]
	return L.t("Noch %s bis %s") % [MockScreen.num(int(n["from"]) - comets), L.t(n["name"])]


# --- Start --------------------------------------------------------------------------------------

func _paint_start(ci: CanvasItem) -> void:
	topbar(ci, "WELTRAUMSCHLACHT", _back, false)
	para(ci, "Ein Held, eine Arena, Monster von allen Seiten. Halte vier Minuten durch und besiege den Boss.", Rect2(22, 482, 346, 60), 15, SOFT)
	var comets := int(Save.space()["comets"])
	var lg: Dictionary = SpaceData.LEAGUES[SpaceData.league(comets)]
	var r := Rect2(22, 556, 346, 80)
	box(ci, r, 16, Color("#1c1250"))
	frame(ci, r, 16, LINE, 2)
	image(ci, tex("res://ui/liga/liga_%s.webp" % lg["id"]), Rect2(34, 566, 60, 60))
	label(ci, lg["name"], Rect2(106, 568, 180, 28), 19, TEXT, "left")
	label(ci, L.t("%s Kometen") % MockScreen.num(comets), Rect2(106, 597, 180, 22), 14, "rgb(203, 194, 240)", "left", "Nunito", 700)
	label(ci, "Liga", Rect2(286, 556, 68, 80), 15, "rgb(127, 244, 255)", "right")
	_hits.append([r, func() -> void: view = "liga"])
	btn(ci, Rect2(22, 660, 346, 62), "SPIELEN", "green", func() -> void: view = "wahl", 26)
	label(ci, _runs_text(), Rect2(22, 736, 346, 22), 13.5, "rgb(185, 174, 234)", "center", "Nunito", 700)


func _runs_text() -> String:
	var free := Save.space_free_left()
	if free > 0:
		return L.t("Heute noch %d %s") % [free, L.t("freier Lauf") if free == 1 else L.t("freie Läufe")]
	return L.t("Freie Läufe für heute verbraucht. Ein Lauf kostet %d Kampfzellen.") % MetaData.CELL_COST


# --- Held und Schwierigkeit -----------------------------------------------------------------------

func _paint_pick(ci: CanvasItem) -> void:
	topbar(ci, "DEIN HELD", _back, false)
	# oben der gewählte Held mit seinem Angriff, darunter alle; gesperrte öffnen das Fenster zum Freischalten
	var d: Dictionary = SpaceData.HEROES[hero]
	var top := Rect2(22, 74, 346, 92)
	box(ci, top, 18, Color("#3b2a8a"))
	frame(ci, top, 18, SEL, 3)
	_face(ci, Vector2(70, 120), 38, hero, false)
	label(ci, d["name"], Rect2(120, 82, 160, 26), 20, TEXT, "left")
	label(ci, d["weapon"], Rect2(200, 82, 156, 26), 13.5, "rgb(203, 194, 240)", "right", "Nunito", 700)
	para(ci, str(d["text"]), Rect2(120, 111, 238, 50), 13.5, SOFT)
	for i in SpaceData.HERO_ORDER.size():
		var id: String = SpaceData.HERO_ORDER[i]
		var r := Rect2(22 + (i % 4) * 88, 176 + (i / 4) * 96, 82, 90)
		var on := id == hero
		var shut := not Save.space_hero(id)
		box(ci, r, 14, Color("#3b2a8a") if on else Color("#241a5e") if not shut else Color("#1a1344"))
		frame(ci, r, 14, SEL if on else LINE, 2.5)
		var c := r.position + Vector2(41, 34)
		_face(ci, c, 27, id, shut)
		label(ci, SpaceData.HEROES[id]["name"], Rect2(r.position.x + 1, r.position.y + 65, 80, 20), 10.8 if id == "agent" else 13.5, TEXT if not shut else "rgb(158, 147, 208)")
		if shut:
			_lock(ci, c + Vector2(0, -3))
			_price(ci, Rect2(r.position.x + 8, r.position.y + 46, 66, 18), id)
			_hits.append([r, func() -> void: _open_locked(id)])
		else:
			_hits.append([r, func() -> void: hero = id])
	label(ci, "Schwierigkeit", Rect2(22, 470, 346, 26), 19, TEXT, "left")
	for i in 3:
		var id: String = SpaceData.TIERS[i]
		var r := Rect2(22 + i * 118, 502, 110, 62)
		var on := id == tier
		box(ci, r, 14, Color("#3b2a8a") if on else Color("#241a5e"))
		frame(ci, r, 14, SEL if on else LINE, 3)
		label(ci, SpaceData.TIER[id]["name"], Rect2(r.position.x, 509, 110, 24), 17)
		label(ci, L.t("+%d Kometen") % int(SpaceData.TIER[id]["win"]), Rect2(r.position.x, 534, 110, 18), 12.5, "rgb(203, 194, 240)", "center", "Nunito", 700)
		_hits.append([r, func() -> void: tier = id])
	para(ci, str(SpaceData.TIER[tier]["text"]), Rect2(22, 578, 346, 48), 15, SOFT)
	var free := Save.space_free_left()
	var chip_txt := L.t("frei · %d von %d") % [free, SpaceData.FREE_RUNS] if free > 0 else str(MetaData.CELL_COST)
	var chip_icon := "" if free > 0 else SurvivalBoard.CELL_ICON
	btn(ci, Rect2(22, 660, 346, 62), "LOS GEHT’S", "green", _go, 24,
		func(c: CanvasItem, cr: Rect2) -> float: return chip(c, cr, chip_txt, chip_icon, "rgb(18, 58, 10)"))


## Kopf im Kreis, gesperrt grau
func _face(ci: CanvasItem, c: Vector2, r: float, id: String, shut: bool) -> void:
	var col: Color = SpaceData.HEROES[id]["color"]
	disc(ci, c, r + 2.5, col if not shut else Color("#4b4378"))
	MpPaint.avatar(ci, c * s, r * 2.0 * s, id, col, 0.0, shut)


func _lock(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_arc((c + Vector2(0, -4)) * s, 5.5 * s, PI, TAU, 16, Color("#1a1238"), 6.5 * s, true)
	box(ci, Rect2(c.x - 10.5, c.y - 5.5, 21, 17), 5, Color("#1a1238"))
	ci.draw_arc((c + Vector2(0, -4)) * s, 5.5 * s, PI, TAU, 16, Color("#ffe9b0"), 3.0 * s, true)
	box(ci, Rect2(c.x - 8.5, c.y - 3.5, 17, 13), 3.5, Color("#ffd367"))
	disc(ci, c + Vector2(0, 2.5), 2.2, Color("#5a3a00"))


## Preis auf der Karte: Edelsteine, bei Jaspa Sternensplitter
func _price(ci: CanvasItem, r: Rect2, id: String) -> void:
	var txt := MockScreen.num(int(MetaData.hero_price(id)[1]))
	var w := MockPaint.text_width(txt, "Fredoka", 700, 12.5) + 25.0
	var b := Rect2(r.position.x + (r.size.x - w) * 0.5, r.position.y, w, r.size.y)
	box(ci, b, 9, Color(12 / 255.0, 8 / 255.0, 32 / 255.0, 0.94))
	if MetaData.is_shard_hero(id):
		shard(ci, Rect2(b.position.x + 1.5, b.position.y - 0.5, 19, 19))
	else:
		image(ci, tex(GEM), Rect2(b.position.x + 4, b.position.y + 2, 14, 14))
	label(ci, txt, Rect2(b.position.x + 20, b.position.y, w - 22, b.size.y), 12.5, TEXT, "left")


## Fenster „Champion noch gesperrt“ mit dem Knopf FREISCHALTEN; danach ist er hier gleich wählbar
func _open_locked(id: String) -> void:
	HeroLockBoard.hero = id
	menu.open_board("Helden-Meldung.dc.html")


func _go() -> void:
	if not Save.space_can_start():
		menu.open_cells()
		return
	menu.close_board(self)
	menu.space_requested.emit(hero, tier)


# --- Liga ---------------------------------------------------------------------------------------

func _paint_league(ci: CanvasItem) -> void:
	topbar(ci, "LIGA", _back, false)
	var comets := int(Save.space()["comets"])
	var at := SpaceData.league(comets)
	var lg: Dictionary = SpaceData.LEAGUES[at]
	image(ci, tex("res://ui/liga/liga_%s.webp" % lg["id"]), Rect2(22, 78, 96, 96))
	label(ci, lg["name"], Rect2(132, 80, 236, 32), 25, TEXT, "left")
	label(ci, L.t("%s Kometen") % MockScreen.num(comets), Rect2(132, 111, 236, 20), 14.5, SOFT, "left", "Nunito", 700)
	box(ci, Rect2(132, 135, 236, 13), 6.5, Color("#120a33"))
	var p := 1.0
	if at + 1 < SpaceData.LEAGUES.size():
		p = float(comets - int(lg["from"])) / float(int(SpaceData.LEAGUES[at + 1]["from"]) - int(lg["from"]))
	if p > 0.0:
		box(ci, Rect2(135, 138, maxf(7.0, 230.0 * p), 7), 3.5, Color("#a5f8ff"), Color("#36c8ee"))
	label(ci, next_text(comets), Rect2(132, 151, 236, 20), 14.5, SOFT, "left", "Nunito", 700)
	for i in SpaceData.LEAGUES.size():
		var l: Dictionary = SpaceData.LEAGUES[SpaceData.LEAGUES.size() - 1 - i]
		var mine: bool = l["id"] == lg["id"]
		var r := Rect2(22, 190 + i * 62, 346, 56)
		box(ci, r, 13, Color("#3b2a8a") if mine else Color("#241a5e"))
		if mine:
			frame(ci, r, 13, SEL, 2)
		image(ci, tex("res://ui/liga/liga_%s.webp" % l["id"]), Rect2(32, r.position.y + 6, 44, 44))
		label(ci, l["name"], Rect2(88, r.position.y, 110, 56), 16.5, TEXT, "left")
		label(ci, L.t("ab %s") % MockScreen.num(int(l["from"])) if int(l["from"]) > 0 else L.t("Start"), Rect2(196, r.position.y, 74, 56), 13.5, "rgb(203, 194, 240)", "right", "Nunito", 700)
		label(ci, l["need"], Rect2(276, r.position.y, 82, 56), 12.5, "rgb(255, 207, 138)", "right", "Nunito", 700)
	para(ci, "Ein Sieg bringt Kometen. Wer es nicht bis 2:00 schafft, verliert 10.", Rect2(16, 632, 358, 24), 11.0, SOFT, "center")
	btn(ci, Rect2(22, 664, 346, 58), "SPIELEN", "green", func() -> void: view = "wahl", 24)
