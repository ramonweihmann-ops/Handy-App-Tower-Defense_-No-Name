class_name ModesBoard
extends SurvivalView
## Spielmodi, geöffnet über die Kachel „Spielmodi“ im Hauptbildschirm. Seit 22.12.2026 vier Karten nach dem freigegebenen
## Challenge-Mockup: Multiplayer (4 Kommandanten), Challenge (drei Kisten je Planet), Überleben, Weltraumschlacht (ab
## Level 30); seit 28.12.2026 darunter das Monats-Event (TimeRun), sobald eines geplant ist. Dazu der Knopf „Testkarte“ (Werkzeug zum Testen; nur mit Save.dev_tools sichtbar).

const PINK := "rgb(255, 154, 208)"
const BLUE := "rgb(143, 208, 255)"
const YELLOW := "rgb(255, 228, 138)"
const SOFT := "rgb(230, 224, 255)"

var menu: MainMenu
var _test_btn: Button
## Karte „Challenge“ für den Hinweis im Tutorial (Mockup-Punkte)
const CHALLENGE_RECT := Rect2(16, 292, 358, 168)


func _init(m: MainMenu) -> void:
	super()
	menu = m


func _ready() -> void:
	super()
	if not Save.dev_tools:
		return
	_test_btn = Button.new()
	_test_btn.text = "TESTKARTE"
	_test_btn.focus_mode = Control.FOCUS_NONE
	_test_btn.add_theme_font_size_override("font_size", 30)
	_test_btn.add_theme_color_override("font_color", Color(1, 1, 1))
	_test_btn.add_theme_stylebox_override("normal", UiKit.box(Color(0.75, 0.2, 0.25, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.add_theme_stylebox_override("hover", UiKit.box(Color(0.85, 0.28, 0.3, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.add_theme_stylebox_override("pressed", UiKit.box(Color(0.6, 0.15, 0.2, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.pressed.connect(menu.open_test_map)
	place_at(_test_btn, Rect2(228, 90, 136, 34) if TimeRun.planned() else Rect2(127, 790, 136, 40), true)


## Nach dem Nachladen der Kampfzellen ruft das Menü refresh() auf; hier wird ohnehin jedes Bild neu gezeichnet
func refresh() -> void:
	pass


func paint(ci: CanvasItem) -> void:
	back_btn(ci, Vector2(16, 16), func() -> void: menu.close_board(self))
	label(ci, "SPIELMODI", Rect2(66, 18, 190, 40), 25, TEXT, "center", "Fredoka", 700, SHADOW)
	# Kampfzellen; Antippen öffnet das Nachladen
	var cells := MockScreen.cells_text()
	var cw := MockPaint.text_width(cells, "Fredoka", 700, 15) + 42.0
	var cr := Rect2(374 - cw, 22, cw, 32)
	_pill(ci, cr, cells, SurvivalBoard.CELL_ICON)
	_hits.append([cr, menu.open_cells])
	_multiplayer(ci, Rect2(16, 76, 358, 204))
	_survival(ci, Rect2(16, 472, 358, 150))
	_space(ci, Rect2(16, 634, 358, 108))
	if TimeRun.planned():
		_event(ci, Rect2(16, 754, 358, 74))
	# zuletzt: der Schein liegt über den Nachbarkarten
	_challenge(ci, CHALLENGE_RECT)


func _pill(ci: CanvasItem, r: Rect2, txt: String, icon: String) -> void:
	box(ci, r, r.size.y * 0.5, Color("#120a33"))
	frame(ci, r, r.size.y * 0.5, Color("#4b3aa8"), 1.2)
	if icon != "":
		image(ci, tex(icon), Rect2(r.position.x + 7, r.position.y + (r.size.y - 22) * 0.5, 22, 22))
	label(ci, txt, Rect2(r.position.x + 33, r.position.y, r.size.x - 40, r.size.y), 15, TEXT, "left")


func _multiplayer(ci: CanvasItem, r: Rect2) -> void:
	card(ci, r, Color("#2e2076"), Color("#7a63e6"))
	cover(ci, tex("res://ui/challenge/modus_mehrspieler.webp"), Rect2(r.position + Vector2(10, 10), Vector2(338, 130)))
	label(ci, "MULTIPLAYER", Rect2(30, r.end.y - 58, 150, 26), 20, GOLD, "left", "Fredoka", 700, SHADOW)
	MpPaint.trophy(ci, px(Rect2(30, r.end.y - 32, 18, 18)))
	label(ci, MockScreen.num(Save.trophies()), Rect2(51, r.end.y - 33, 110, 20), 13, SOFT, "left", "Nunito", 800)
	btn(ci, Rect2(r.end.x - 170, r.end.y - 56, 158, 42), "SPIELEN", "gold", _start_mp, 18,
		func(c: CanvasItem, q: Rect2) -> float: return chip(c, q, str(MetaData.CELL_COST), SurvivalBoard.CELL_ICON))


func _start_mp() -> void:
	if not Save.cells_can_pay():
		menu.open_cells()
		return
	menu.close_board(self)
	menu.open_mp_search()


func _challenge(ci: CanvasItem, r: Rect2) -> void:
	var open := Save.challenge_unlocked()
	var fresh := int(Save.chal()["games"]) == 0
	if open and fresh:
		_glow(ci, r)
	card(ci, r, Color("#4a2c8f"), Color("#ffc933"))
	var next := maxi(1, Save.challenge_next())
	ChallengeBoard.draw_chest(self, ci, next, 3, false, Rect2(24, r.position.y + 10, 98, 92))
	label(ci, "CHALLENGE", Rect2(130, r.position.y + 14, 200, 26), 20, YELLOW, "left", "Fredoka", 700, SHADOW)
	para(ci, "Drei Kisten auf jedem Planeten. Schaffst du auch „schwer“?" if open
		else L.t("Drei Kisten auf jedem Planeten. Spielbar, sobald du Level %d gewonnen hast.") % ChallengeData.level_of(1),
		Rect2(130, r.position.y + 42, 230, 60), 13, SOFT)
	var txt := L.t("%d von %d Kisten") % [Save.challenge_count(), ChallengeData.PLANETS * 3]
	_pill(ci, Rect2(28, r.end.y - 48, MockPaint.text_width(txt, "Fredoka", 700, 15) + 46.0, 32), txt, "")
	ChallengeBoard.draw_chest(self, ci, next, 1, false, Rect2(33, r.end.y - 43, 24, 22))
	btn(ci, Rect2(r.end.x - 124, r.end.y - 54, 112, 42), "SPIELEN", "gold" if open else "grey", _open_challenge, 18)
	if fresh:
		var t := Rect2(r.end.x - 52, r.position.y - 9, 50, 22)
		box(ci, t, 9, Color("#ff6fb1"))
		frame(ci, t, 9, Color.WHITE, 2.0)
		label(ci, "NEU", t, 12, TEXT)


## Goldener, atmender Schein um die Karte, bis die erste Kiste gespielt wurde (vor Karte und Schild „NEU“ gezeichnet)
func _glow(ci: CanvasItem, r: Rect2) -> void:
	var k := 0.5 + 0.5 * cos(t * TAU / 1.4)
	var reach := lerpf(12.0, 26.0, k)
	for i in 9:
		box(ci, r.grow(4.0 + reach * (1.0 - i / 9.0)), 20.0 + reach * (1.0 - i / 9.0), Color(1.0, 0.835, 0.416, lerpf(0.05, 0.085, k)))
	box(ci, r.grow(4.0), 20, Color("#ffd56a"))


func _open_challenge() -> void:
	if not Save.challenge_unlocked():
		menu.toast(L.t("Die Challenge öffnet sich, sobald du Level %d gewonnen hast.") % ChallengeData.level_of(1))
		return
	menu.close_board(self)
	menu.open_challenge()


func _survival(ci: CanvasItem, r: Rect2) -> void:
	var open := Save.survival_unlocked()
	card(ci, r, Color("#2e2076"), Color("#7a63e6"))
	var ic := Rect2(28, r.position.y + 12, 80, 80)
	image(ci, tex("res://ui/challenge/modus_ueberleben.webp"), ic)
	label(ci, "ÜBERLEBEN", Rect2(120, r.position.y + 12, 210, 26), 20, PINK, "left", "Fredoka", 700, SHADOW)
	para(ci, "Gegner ohne Ende, alle 3 Minuten stärker. Wie lange hält deine Station?" if open
		else L.t("Gegner ohne Ende, alle 3 Minuten stärker. Spielbar ab Level %d.") % SurvivalData.UNLOCK_LEVEL,
		Rect2(120, r.position.y + 39, 240, 56), 13, SOFT)
	var best := Save.survival_best()
	label(ci, L.f("Bestzeit: %s", (SurvivalData.time_text(best) if best > 0.0 else "–")), Rect2(30, r.end.y - 48, 92, 34), 12, MUTED, "left", "Nunito", 800)
	btn(ci, Rect2(126, r.end.y - 50, 118, 36), "WERKSTATT", "violet", _open_survival.bind("werkstatt"), 14)
	btn(ci, Rect2(r.end.x - 124, r.end.y - 53, 112, 40), "SPIELEN", "gold" if open else "grey", _open_survival.bind("start"), 18)


func _open_survival(view: String) -> void:
	if not Save.survival_unlocked():
		menu.toast("Überleben öffnet sich, sobald du Level %d gewonnen hast." % SurvivalData.UNLOCK_LEVEL)
		return
	menu.close_board(self)
	menu.open_survival(view)


func _space(ci: CanvasItem, r: Rect2) -> void:
	var open := Save.space_unlocked()
	card(ci, r, Color("#241a5e"), Color("#4b8ae8") if open else Color("#4b3aa8"))
	image(ci, tex("res://ui/challenge/modus_raumschlacht.webp"), Rect2(28, r.position.y + 14, 80, 80), Color.WHITE if open else Color(1, 1, 1, 0.75))
	label(ci, "WELTRAUMSCHLACHT", Rect2(120, r.position.y + 8, 236, 24), 19, BLUE, "left", "Fredoka", 700, SHADOW)
	if not open:
		para(ci, L.t("Ein Held, eine Arena, Monster von allen Seiten. Spielbar, sobald du Level %d gewonnen hast.") % SpaceData.UNLOCK_LEVEL,
			Rect2(120, r.position.y + 34, 240, 66), 13, MUTED)
		_hits.append([r, _open_space])
		return
	para(ci, "Ein Held, eine Arena, Monster von überall.", Rect2(120, r.position.y + 33, 246, 20), 11, SOFT)
	var comets := int(Save.space()["comets"])
	image(ci, tex("res://ui/liga/liga_%s.webp" % SpaceData.LEAGUES[SpaceData.league(comets)]["id"]), Rect2(118, r.end.y - 50, 38, 38))
	label(ci, L.f("%s Kometen", MockScreen.num(comets)), Rect2(160, r.end.y - 50, 84, 38), 13, SOFT, "left", "Nunito", 800)
	btn(ci, Rect2(r.end.x - 124, r.end.y - 52, 112, 40), "SPIELEN", "gold", _open_space, 18)


## Monats-Event „Zeitlauf“
func _event(ci: CanvasItem, r: Rect2) -> void:
	var on := TimeRun.running(Save._now())
	var open := on and Save.run_unlocked()
	card(ci, r, Color("#3a2470"), Color("#ffc933") if open else Color("#4b3aa8"))
	image(ci, tex(TimeRunBoard.LOGO), Rect2(34, r.position.y + 7, 60, 60), Color.WHITE if open else Color(1, 1, 1, 0.75))
	label(ci, "ZEITLAUF", Rect2(108, r.position.y + 10, 130, 26), 20, YELLOW, "left", "Fredoka", 700, SHADOW)
	var txt := L.t("Das nächste Event kommt bald.")
	if on:
		txt = L.f("Event · %s", TimeRun.left_text(Save._now())) if open else L.t("Ab Level %d") % TimeRun.UNLOCK_LEVEL
	label(ci, txt, Rect2(108, r.position.y + 38, 146, 22), 13, SOFT, "left", "Nunito", 800)
	btn(ci, Rect2(r.end.x - 124, r.position.y + 16, 112, 42), "SPIELEN" if on else "ANSEHEN", "gold" if open or not on else "grey", _open_event, 18)


func _open_event() -> void:
	if not Save.run_unlocked():
		menu.toast(L.t("Der Zeitlauf öffnet sich, sobald du Level %d gewonnen hast.") % TimeRun.UNLOCK_LEVEL)
		return
	menu.close_board(self)
	menu.open_time_run()


func _open_space() -> void:
	if not Save.space_unlocked():
		menu.toast(L.t("Die Weltraumschlacht öffnet sich, sobald du Level %d gewonnen hast.") % SpaceData.UNLOCK_LEVEL)
		return
	menu.close_board(self)
	menu.open_space()
