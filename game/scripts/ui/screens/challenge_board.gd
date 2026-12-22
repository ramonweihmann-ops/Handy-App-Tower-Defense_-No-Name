class_name ChallengeBoard
extends SurvivalView
## Modus Challenge im Menü (Mockup freigegeben am 22.12.2026, https://claude.ai/artifact/3qVZBkjqbE1SX4Ud1jCZPi): Liste der
## Planeten mit je drei Kisten. Antippen einer Kiste öffnet das Fenster mit Gegnern, Boss und Belohnung oder sagt, was
## zuerst zu schaffen ist. Geöffnet über „Spielmodi“ (MainMenu.open_challenge).

const TOP := 70.0           # darunter beginnt die Liste
const ROW_FULL := 182.0     # Planet mit Kisten
const ROW_SHUT := 98.0      # Planet, der noch weiter weg ist (nur Name und Grund)
const GAP := 12.0
const DARK := Color(0.36, 0.33, 0.5)
const DIM := "rgb(167, 159, 208)"
const LINES := {"done": Color("#4fae46"), "open": Color("#ffc933"), "shut": Color("#43338f")}
const FILLS := {"done": Color("#1d3a4a"), "open": Color("#4a3390"), "shut": Color("#1a1149")}

var menu: MainMenu
var scroll := 0.0
## Geöffnetes Fenster: [Planet, Kiste], leer = nur die Liste
var picked: Array = []
var _drag := false
var _press := Vector2.ZERO
var _from := 0.0
var _pressed := false
var _speed := 0.0


## Mitte der runden Fassung auf der Kiste und Breite des Abzeichens darin, im Verhältnis zur Bildbreite
## (Vorlage_Raw/Challenge_Kisten_v1/entwurf, beschnitten mit tools/challenge/kisten.py)
const SOCKET := [Vector3.ZERO, Vector3(0.4932, 0.6925, 0.286), Vector3(0.4898, 0.695, 0.29), Vector3(0.4886, 0.6963, 0.2925)]


## Kiste mit dem Abzeichen ihres Planeten, eingepasst in r (zu und offen liegen genau übereinander)
static func draw_chest(v: SurvivalView, ci: CanvasItem, planet: int, tier: int, open: bool, r: Rect2, mod := Color.WHITE) -> void:
	var tx := v.tex("res://ui/challenge/kiste_%d%s.webp" % [tier, "_offen" if open else ""])
	var q := fit(tx, r)
	v.image(ci, tx, q, mod)
	var k: Vector3 = SOCKET[tier]
	var w := q.size.x * k.z
	v.image(ci, v.tex("res://ui/challenge/abzeichen_%s.webp" % Battlefields.for_level(ChallengeData.level_of(planet))),
		Rect2(q.position + Vector2(k.x, k.y) * q.size.x - Vector2(w, w) * 0.5, Vector2(w, w)), mod)


static func fit(tx: Texture2D, r: Rect2) -> Rect2:
	if tx == null:
		return r
	var ts := tx.get_size()
	var k := minf(r.size.x / ts.x, r.size.y / ts.y)
	return Rect2(r.position + (r.size - ts * k) * 0.5, ts * k)


func _init(m: MainMenu) -> void:
	super()
	menu = m
	# gleich zu dem Planeten blättern, auf dem es weitergeht
	var next := Save.challenge_next()
	if next > 1:
		scroll = clampf(_row_y(next) - 4.0, 0.0, _max_scroll())


func _process(delta: float) -> void:
	super(delta)
	if not _pressed and absf(_speed) > 4.0:
		scroll = clampf(scroll + _speed * delta, 0.0, _max_scroll())
		_speed *= pow(0.03, delta)


## Volle Zeile mit Kisten: alles Spielbare und der erste gesperrte Planet danach
func _is_full(planet: int) -> bool:
	return Save.challenge_block(planet, ChallengeData.EASY) == "" or planet == 1 \
		or Save.challenge_block(planet - 1, ChallengeData.EASY) == ""


func _row_h(planet: int) -> float:
	return ROW_FULL if _is_full(planet) else ROW_SHUT


## Oberkante der Zeile ohne Blättern, gemessen ab dem Anfang der Liste
func _row_y(planet: int) -> float:
	var y := 4.0
	for p in range(1, planet):
		y += _row_h(p) + GAP
	return y


func _max_scroll() -> float:
	return maxf(0.0, _row_y(ChallengeData.PLANETS + 1) + 14.0 - (H - TOP))


func _gui_input(e: InputEvent) -> void:
	if picked.is_empty():
		if e is InputEventMouseButton:
			var mb := e as InputEventMouseButton
			if mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and mb.pressed:
				scroll = clampf(scroll + (60.0 if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN else -60.0), 0.0, _max_scroll())
				accept_event()
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_pressed = mb.pressed
				if mb.pressed:
					_press = mb.position
					_from = scroll
					_drag = false
					_speed = 0.0
				elif _drag:
					# geblättert, nicht getippt
					_drag = false
					_down = -1
					accept_event()
					return
		elif e is InputEventMouseMotion and _pressed:
			var mm := e as InputEventMouseMotion
			var dy := (mm.position.y - _press.y) / s
			if absf(dy) > 8.0:
				_drag = true
				_down = -1
			if _drag:
				scroll = clampf(_from - dy, 0.0, _max_scroll())
				_speed = clampf(-mm.velocity.y / s, -2600.0, 2600.0)
				accept_event()
				return
	super(e)


func paint(ci: CanvasItem) -> void:
	var y0 := TOP - scroll
	for p in range(1, ChallengeData.PLANETS + 1):
		var y := y0 + _row_y(p)
		if y + _row_h(p) > 0.0 and y < H + 200.0:
			_row(ci, p, y)
	# Kopfleiste über der Liste
	box(ci, Rect2(-300, -400, 1000, 400 + TOP - 4), 0, BG_TOP)
	btn(ci, Rect2(16, 14, 44, 44), "←", "violet", func() -> void: menu.close_board(self), 22)
	label(ci, "CHALLENGE", Rect2(70, 16, 220, 40), 24, TEXT, "center", "Fredoka", 700, SHADOW)
	var txt := "%d/%d" % [Save.challenge_count(), ChallengeData.PLANETS * 3]
	var w := MockPaint.text_width(txt, "Fredoka", 700, 14) + 42.0
	var r := Rect2(374 - w, 20, w, 32)
	box(ci, r, 16, Color("#120a33"))
	frame(ci, r, 16, Color("#4b3aa8"), 1.2)
	draw_chest(self, ci, maxi(1, Save.challenge_next()), 1, false, Rect2(r.position.x + 6, 24, 24, 24))
	label(ci, txt, Rect2(r.position.x + 33, 20, w - 38, 32), 14, TEXT, "left")
	if not picked.is_empty():
		_hits.clear()
		box(ci, Rect2(-300, -400, 1000, 1700), 0, Color(11 / 255.0, 5 / 255.0, 36 / 255.0, 0.79))
		if Save.challenge_block(picked[0], picked[1]) == "":
			_window(ci, picked[0], picked[1])
		else:
			_locked(ci, picked[0], picked[1])


func _row(ci: CanvasItem, p: int, y: float) -> void:
	var shut := Save.challenge_block(p, ChallengeData.EASY) != ""
	var full := _is_full(p)
	var r := Rect2(12, y, 366, _row_h(p))
	box(ci, r, 18, Color("#1f1650") if shut else Color("#281b66"))
	frame(ci, r, 18, Color("#ffc933") if p == Save.challenge_next() else (Color("#3a2d78") if shut else Color("#55429f")), 2.0)
	var mod := DARK if shut else Color.WHITE
	image(ci, tex("res://ui/planets/icon_%s.webp" % Battlefields.for_level(ChallengeData.level_of(p))), Rect2(24, y + 9, 46, 46), mod)
	label(ci, L.t("Planet %d") % p, Rect2(80, y + 12, 200, 15), 11.5, DIM, "left", "Nunito", 800)
	label(ci, ChallengeData.planet_name(p), Rect2(80, y + 27, 240, 24), 18, DIM if shut else TEXT, "left")
	image(ci, tex("res://ui/bosse/welt_%02d.webp" % (p * 2)), Rect2(320, y + 7, 48, 48), mod)
	if not full:
		para(ci, Save.challenge_block(p, ChallengeData.EASY), Rect2(26, y + 58, 338, 34), 12, DIM)
		return
	for t in range(1, 4):
		_cell(ci, p, t, Rect2(22 + (t - 1) * 117.0, y + 63, 112, 108))


func _cell(ci: CanvasItem, p: int, t: int, r: Rect2) -> void:
	var state := "done" if Save.challenge_done(p, t) else ("open" if Save.challenge_block(p, t) == "" else "shut")
	box(ci, r, 13, FILLS[state])
	frame(ci, r, 13, LINES[state], 2.0)
	draw_chest(self, ci, p, t, state == "done", Rect2(r.position.x + 14, r.position.y + 5, 84, 60), DARK if state == "shut" else Color.WHITE)
	label(ci, str(ChallengeData.NAMES[t]).capitalize(), Rect2(r.position.x, r.position.y + 65, r.size.x, 18), 13.5, DIM if state == "shut" else TEXT)
	var low := Rect2(r.position.x + 24, r.position.y + 85, 64, 16)
	match state:
		"done":
			label(ci, "geöffnet", low, 11, "rgb(157, 240, 142)", "center", "Nunito", 800)
			_tick(ci, r.position + Vector2(r.size.x - 5, 5))
		"open":
			box(ci, low, 8, Color("#ffc933"))
			label(ci, "spielen", low, 11, "rgb(59, 32, 0)", "center", "Nunito", 800)
		_:
			label(ci, "gesperrt", low, 11, DIM, "center", "Nunito", 800)
			_lock(ci, r.position + Vector2(r.size.x - 6, 4), 1.0)
	# Trefferfläche nur, soweit sie nicht unter der Kopfleiste liegt
	var hit := r.intersection(Rect2(0, TOP, W, 2000))
	if hit.size.y > 12.0:
		_hits.append([hit, func() -> void: picked = [p, t]])


func _tick(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c * s, 12 * s, Color.WHITE)
	ci.draw_circle(c * s, 10 * s, Color("#3fae3a"))
	ci.draw_polyline(PackedVector2Array([(c + Vector2(-5, 0.5)) * s, (c + Vector2(-1.5, 4)) * s, (c + Vector2(5, -3.5)) * s]), Color.WHITE, 3 * s, true)


func _lock(ci: CanvasItem, c: Vector2, k: float) -> void:
	ci.draw_arc((c + Vector2(0, -3) * k) * s, 4.8 * k * s, PI, TAU, 16, Color("#cfc8f0"), 2.6 * k * s, true)
	box(ci, Rect2(c + Vector2(-8, -3) * k, Vector2(16, 12) * k), 3.2 * k, Color("#8a5a00"))
	box(ci, Rect2(c + Vector2(-6.6, -1.6) * k, Vector2(13.2, 9.2) * k), 2.2 * k, Color("#ffc933"))
	ci.draw_circle((c + Vector2(0, 3) * k) * s, 1.8 * k * s, Color("#5a3a00"))


func _close_window() -> void:
	picked = []


func _frame_box(ci: CanvasItem, r: Rect2) -> void:
	box(ci, r.grow(3), 26, Color("#7a63e6"))
	box(ci, r, 23, Color("#2c1f6e"))


func _x(ci: CanvasItem, r: Rect2) -> void:
	_hits.append([r, _close_window])
	box(ci, Rect2(r.position + Vector2(0, 3), r.size), 12, Color("#a3261e"))
	box(ci, r, 12, Color("#e8453a"))
	label(ci, "×", r, 24, TEXT)


## Fenster einer spielbaren Kiste: Planet, Boss, Wellen, Gegnerleben, Belohnung, Start
func _window(ci: CanvasItem, p: int, t: int) -> void:
	var done := Save.challenge_done(p, t)
	var r := Rect2(17, 150, 356, 500 if not done else 430)
	_frame_box(ci, r)
	cover_top(ci, tex(str(Battlefields.FIELDS[Battlefields.for_level(ChallengeData.level_of(p))]["file"])), Rect2(r.position, Vector2(r.size.x, 176)))
	image(ci, tex("res://ui/bosse/welt_%02d.webp" % (p * 2)), Rect2(131, r.position.y + 46, 128, 128))
	draw_chest(self, ci, p, t, done, Rect2(r.end.x - 98, r.position.y + 90, 86, 80))
	_x(ci, Rect2(r.end.x - 53, r.position.y + 9, 44, 44))
	var y := r.position.y + 186.0
	label(ci, L.t("%s · %s") % [L.t(ChallengeData.planet_name(p)), L.t(str(ChallengeData.NAMES[t])).capitalize()], Rect2(28, y, 334, 28), 22)
	label(ci, L.t("Am Ende wartet: %s") % L.t(ChallengeData.boss_name(p)), Rect2(28, y + 29, 334, 20), 14, "rgb(207, 200, 240)", "center", "Nunito", 700)
	var facts := [[str(ChallengeData.WAVES[t]), "Wellen"], [["normal", "stark", "sehr stark"][t - 1], "Gegner"],
		[["normal", "mehr davon", "in Wut"][t - 1], ["Boss", "Besondere Gegner", "Boss von Anfang an"][t - 1]]]
	for i in 3:
		var c := Rect2(32 + i * 110.0, y + 60, 105, 52)
		box(ci, c, 11, Color("#1a1149"))
		label(ci, facts[i][0], Rect2(c.position + Vector2(4, 6), Vector2(97, 22)), 16)
		label(ci, facts[i][1], Rect2(c.position + Vector2(4, 28), Vector2(97, 17)), 11.5, "rgb(207, 200, 240)", "center", "Nunito", 700)
	y += 122.0
	if done:
		para(ci, "Diese Kiste ist schon geöffnet. Ein weiterer Sieg bringt Gold.", Rect2(40, y, 310, 40), 14, "rgb(207, 200, 240)", "center")
	else:
		label(ci, "In der Kiste, einmalig:", Rect2(28, y, 334, 20), 14, "rgb(207, 200, 240)", "center", "Nunito", 700)
		prizes(self, ci, ChallengeData.rewards(p, t), y + 26.0)
	btn(ci, Rect2(34, r.end.y - 78, 322, 58), "NOCHMAL" if done else "STARTEN", "green", _start.bind(p, t), 22,
		func(c: CanvasItem, q: Rect2) -> float: return chip(c, q, str(MetaData.ENERGY_COST), "res://ui/icons/energy.webp", "rgb(18, 58, 10)"))


## Oberer Teil eines hohen Bildes in ein breites Rechteck
func cover_top(ci: CanvasItem, tx: Texture2D, r: Rect2) -> void:
	if tx == null:
		return
	var ts := tx.get_size()
	ci.draw_texture_rect_region(tx, px(r), Rect2(0, ts.y * 0.02, ts.x, ts.x * r.size.y / r.size.x))


## Inhalt der Kiste als Reihe kleiner Felder, mittig (auch im Ergebnis, ChallengeResult)
static func prizes(v: SurvivalView, ci: CanvasItem, list: Array, y: float) -> void:
	const ICON := {"stars": "stars", "gold": "gold", "cards": "cards", "parts": "booster_parts", "gems": "gems"}
	var x := (W - list.size() * 80.0 + 6.0) * 0.5
	for it in list:
		var r := Rect2(x, y, 74, 68)
		v.box(ci, r, 13, Color("#5a3a12") if it[0] == "stars" else Color("#1a1149"))
		var tx := v.tex("res://ui/icons/%s.webp" % ICON[it[0]])
		v.image(ci, tx, fit(tx, Rect2(x + 19, y + 6, 36, 36)))
		v.label(ci, MockScreen.num(int(it[1])), Rect2(x + 3, y + 43, 68, 21), 15, "rgb(255, 228, 138)" if it[0] == "stars" else TEXT)
		x += 80.0


func _start(p: int, t: int) -> void:
	if Save.energy() < MetaData.ENERGY_COST:
		menu.open_energy()
		return
	menu.close_board(self)
	menu.challenge_requested.emit(p, t)


## Fenster einer gesperrten Kiste: was zuerst zu schaffen ist
func _locked(ci: CanvasItem, p: int, t: int) -> void:
	var r := Rect2(17, 226, 356, 366)
	_frame_box(ci, r)
	draw_chest(self, ci, p, t, false, Rect2(125, r.position.y + 20, 140, 124))
	_lock(ci, Vector2(254, r.position.y + 118), 2.2)
	_x(ci, Rect2(r.end.x - 53, r.position.y + 9, 44, 44))
	label(ci, "Noch verschlossen", Rect2(28, r.position.y + 152, 334, 30), 22)
	para(ci, Save.challenge_block(p, t), Rect2(42, r.position.y + 188, 306, 46), 16, TEXT, "center")
	label(ci, L.t("Darin warten %d Talentsterne und mehr.") % int(ChallengeData.STARS[t]), Rect2(28, r.position.y + 246, 334, 20), 14, "rgb(207, 200, 240)", "center", "Nunito", 700)
	btn(ci, Rect2(34, r.end.y - 72, 322, 50), "VERSTANDEN", "violet", _close_window, 18)
