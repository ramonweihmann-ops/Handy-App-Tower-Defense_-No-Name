class_name ModesBoard
extends SurvivalView
## Spielmodi: die Auswahl nach dem Tippen auf SPIELEN (Mockup „Spielen-Knopf und Modi-Auswahl“, Fassung A, freigegeben
## 28.12.2026). Oben die Kampagne, immer vorausgewählt, darunter Multiplayer, Challenge, Überleben, Weltraumschlacht und
## das Monats-Event (TimeRun), sobald eines geplant ist. Eine Karte antippen wählt sie aus, der gelbe Knopf unten startet
## sie; er liegt genau dort, wo auf der Startseite SPIELEN steht. Gesperrte Modi bleiben sichtbar („Ab Level …“).
## Dazu der Knopf „Testkarte“ (Werkzeug zum Testen; nur mit Save.dev_tools sichtbar).

const PINK := "rgb(255, 154, 208)"
const BLUE := "rgb(143, 208, 255)"
const YELLOW := "rgb(255, 228, 138)"
const SOFT := "rgb(230, 224, 255)"
const DIM := "rgb(185, 174, 230)"
## Karten der Modi: von hier bis hier (Mockup-Punkte), Abstand dazwischen
const ROWS_TOP := 215.0
const ROWS_END := 641.0
const ROW_GAP := 8.0

var menu: MainMenu
## ausgewählt: kampagne, multi, challenge, ueberleben, raum oder zeitlauf
var picked := "kampagne"
var _test_btn: Button
var _nav: MockScreen.NavBar
var _planet: Texture2D
var _planet_id := ""


func _init(m: MainMenu) -> void:
	super()
	menu = m


func _ready() -> void:
	super()
	_nav = MockScreen.NavBar.new()
	_nav.screen = self
	_nav.menu = menu
	_nav.badges = MockScreen.nav_badges()
	place_at(_nav, Rect2(0, MockScreen.NAV_TOP, W, H - MockScreen.NAV_TOP), true)
	if not Save.dev_tools:
		return
	_test_btn = Button.new()
	_test_btn.text = "TESTKARTE"
	_test_btn.focus_mode = Control.FOCUS_NONE
	_test_btn.add_theme_font_size_override("font_size", 22)
	_test_btn.add_theme_color_override("font_color", Color(1, 1, 1))
	_test_btn.add_theme_stylebox_override("normal", UiKit.box(Color(0.75, 0.2, 0.25, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.add_theme_stylebox_override("hover", UiKit.box(Color(0.85, 0.28, 0.3, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.add_theme_stylebox_override("pressed", UiKit.box(Color(0.6, 0.15, 0.2, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
	_test_btn.pressed.connect(menu.open_test_map)
	place_at(_test_btn, Rect2(14, 722, 104, 26), true)


## Nach dem Nachladen der Kampfzellen ruft das Menü refresh() auf; hier wird ohnehin jedes Bild neu gezeichnet
func refresh() -> void:
	pass


func modes() -> Array:
	var out := ["multi", "challenge", "ueberleben", "raum"]
	if TimeRun.planned():
		out.append("zeitlauf")
	return out


## Fläche der Karte eines Modus (Mockup-Punkte)
func card_rect(m: String) -> Rect2:
	if m == "kampagne":
		return Rect2(16, 72, 358, 134)
	var all := modes()
	var h := (ROWS_END - ROWS_TOP - ROW_GAP * (all.size() - 1)) / all.size()
	return Rect2(16, ROWS_TOP + all.find(m) * (h + ROW_GAP), 358, h)


## Noch gesperrt: das Level, das gewonnen sein muss (0 = offen)
func lock_level(m: String) -> int:
	match m:
		"challenge":
			return 0 if Save.challenge_unlocked() else ChallengeData.level_of(1)
		"ueberleben":
			return 0 if Save.survival_unlocked() else SurvivalData.UNLOCK_LEVEL
		"raum":
			return 0 if Save.space_unlocked() else SpaceData.UNLOCK_LEVEL
		"zeitlauf":
			return 0 if Save.run_unlocked() else TimeRun.UNLOCK_LEVEL
	return 0


## Karte angetippt: auswählen, bei einem gesperrten Modus sagen, wann er aufgeht
func pick(m: String) -> void:
	var lv := lock_level(m)
	if lv == 0:
		picked = m
		return
	match m:
		"challenge":
			menu.toast(L.t("Die Challenge öffnet sich, sobald du Level %d gewonnen hast.") % lv)
		"ueberleben":
			menu.toast(L.t("Überleben öffnet sich, sobald du Level %d gewonnen hast.") % lv)
		"raum":
			menu.toast(L.t("Die Weltraumschlacht öffnet sich, sobald du Level %d gewonnen hast.") % lv)
		"zeitlauf":
			menu.toast(L.t("Der Zeitlauf öffnet sich, sobald du Level %d gewonnen hast.") % lv)


## Gelber Knopf: den ausgewählten Modus starten. Fehlt Energie oder fehlen Kampfzellen, bleibt die Auswahl offen und das
## Fenster zum Nachladen kommt darüber.
func go() -> void:
	match picked:
		"kampagne":
			if Save.energy() >= MetaData.ENERGY_COST:
				menu.close_board(self)
			menu.play_selected()
		"multi":
			if not Save.cells_can_pay():
				menu.open_cells()
				return
			menu.close_board(self)
			menu.open_mp_search()
		"challenge":
			menu.close_board(self)
			menu.open_challenge()
		"ueberleben":
			_open_survival("start")
		"raum":
			menu.close_board(self)
			menu.open_space()
		"zeitlauf":
			menu.close_board(self)
			menu.open_time_run()


func _open_survival(view: String) -> void:
	menu.close_board(self)
	menu.open_survival(view)


# --- Zeichnen ------------------------------------------------------------------------------

func paint(ci: CanvasItem) -> void:
	back_btn(ci, Vector2(16, 16), func() -> void: menu.close_board(self))
	label(ci, "SPIELMODI", Rect2(66, 18, 190, 40), 25, TEXT, "center", "Fredoka", 700, SHADOW)
	# Kampfzellen; Antippen öffnet das Nachladen
	var cells := MockScreen.cells_text()
	var cw := MockPaint.text_width(cells, "Fredoka", 700, 15) + 42.0
	var cr := Rect2(374 - cw, 22, cw, 32)
	box(ci, cr, 16, Color("#120a33"))
	frame(ci, cr, 16, Color("#4b3aa8"), 1.2)
	image(ci, tex(SurvivalBoard.CELL_ICON), Rect2(cr.position + Vector2(7, 5), Vector2(22, 22)))
	label(ci, cells, Rect2(cr.position.x + 33, cr.position.y, cw - 40, 32), 15, TEXT, "left")
	_hits.append([cr, menu.open_cells])
	_campaign(ci, card_rect("kampagne"))
	for m in modes():
		_row(ci, m, card_rect(m))
	_play(ci)


## Karte zeichnen und als Trefferfläche anmelden; ausgewählt: goldener Rand mit Schein und heller Grund
func _card(ci: CanvasItem, m: String, r: Rect2) -> void:
	_hits.append([r, pick.bind(m)])
	if picked == m:
		for i in 5:
			box(ci, r.grow(6.0 - i), 23.0 - i, Color(1.0, 0.79, 0.2, 0.075))
		box(ci, r, 18, Color("#5a3bb4"), Color("#3f2790"))
		frame(ci, r, 18, Color("#ffc933"), 3.0)
	elif lock_level(m) > 0:
		box(ci, r, 18, Color("#211757"))
		frame(ci, r, 18, Color("#3b2e85"), 2.0)
	else:
		box(ci, r, 18, Color("#2a1d6c"))
		frame(ci, r, 18, Color("#5a48c0"), 2.0)


## Rechts in der Karte: Haken (ausgewählt), leerer Kreis oder Schloss; c = Mitte
func _mark(ci: CanvasItem, m: String, c: Vector2) -> void:
	if lock_level(m) > 0:
		var col := Color("#a99be0")
		ci.draw_arc((c + Vector2(0, -3.5)) * s, 5.0 * s, PI, TAU, 16, col, 2.8 * s, true)
		for x in [-5.0, 5.0]:
			ci.draw_line((c + Vector2(x, -3.8)) * s, (c + Vector2(x, 0.5)) * s, col, 2.8 * s, true)
		box(ci, Rect2(c + Vector2(-9, 0), Vector2(18, 13)), 3, col)
		return
	if picked != m:
		disc(ci, c, 14, Color("#7a68dc"))
		disc(ci, c, 11.6, Color("#1e1356"))
		return
	disc(ci, c, 14, Color.WHITE)
	disc(ci, c, 11.6, Color("#35c46a"))
	_round_line(ci, c + Vector2(-5.4, 0.4), c + Vector2(-1.6, 4.4), 3.4, Color.WHITE)
	_round_line(ci, c + Vector2(-1.6, 4.4), c + Vector2(5.6, -4.2), 3.4, Color.WHITE)


func _campaign(ci: CanvasItem, r: Rect2) -> void:
	_card(ci, "kampagne", r)
	var lv := menu.selected_level
	var w := GameData.world_of(lv)
	if _planet_id != Battlefields.for_level(lv):
		_planet_id = Battlefields.for_level(lv)
		_planet = Battlefields.icon(_planet_id)
	image(ci, _planet, Rect2(r.position + Vector2(9, 18), Vector2(98, 98)))
	label(ci, "KAMPAGNE", Rect2(128, r.position.y + 11, 196, 26), 21, GOLD, "left", "Fredoka", 700, SHADOW)
	label(ci, L.t("Level %d") % lv, Rect2(128, r.position.y + 37, 196, 24), 17, "rgb(255, 255, 255)", "left", "Fredoka", 700, SHADOW)
	label(ci, L.t("%s · Welt %d") % [L.t(GameData.level_name(lv)), w + 1], Rect2(128, r.position.y + 61, 234, 18), 13, SOFT, "left", "Nunito", 800)
	_mark(ci, "kampagne", Vector2(r.end.x - 25, r.position.y + 25))
	# die fünf Level der Welt bis zum Boss
	var first := w * GameData.LEVELS_PER_WORLD + 1
	var y := r.position.y + 104.0
	ci.draw_line(Vector2(140, y) * s, Vector2(288, y) * s, Color("#8fd0ff", 0.55), 4.0 * s)
	for i in GameData.LEVELS_PER_WORLD:
		var n := first + i
		var c := Vector2(140.0 + i * 36.0, y)
		var cur := n == lv
		if GameData.is_boss_level(n):
			var path := "res://ui/bosse/welt_%02d.webp" % (w + 1)
			if cur:
				disc(ci, c, 22, Color("#ffc22e", 0.35))
			disc(ci, c, 18.5, Color("#ffc22e") if cur else Color("#ff4a4a"))
			image(ci, tex(path), Rect2(c - Vector2(16.3, 16.3), Vector2(32.6, 32.6)))
			continue
		var done := n < Save.max_level()
		var rad := 14.5 if cur else 11.5
		disc(ci, c, rad, Color.WHITE if cur else (Color("#d9ffe6") if done else Color("#7a68dc")))
		disc(ci, c, rad - 2.0, Color("#ffc22e") if cur else (Color("#2c9f60") if done else Color("#2a1d6c")))
		label(ci, str(n), Rect2(c - Vector2(rad - 2.5, 9), Vector2(rad * 2.0 - 5.0, 18)), 13 if cur else 11, "rgb(61, 29, 0)" if cur else "rgb(255, 255, 255)")


func _row(ci: CanvasItem, m: String, r: Rect2) -> void:
	_card(ci, m, r)
	var lv := lock_level(m)
	var small := r.size.y < 90.0   # mit Monats-Event: fünf niedrigere Karten, Beschreibung in einer Zeile
	var name := ""
	var text := ""
	var col := GOLD
	var pic := ""
	match m:
		"multi":
			name = "MULTIPLAYER"
			text = "Miss dich mit anderen Kommandanten."
		"challenge":
			name = "CHALLENGE"
			text = "Drei Kisten auf jedem Planeten."
			col = YELLOW
		"ueberleben":
			name = "ÜBERLEBEN"
			text = "Gegner ohne Ende. Wie lange hältst du durch?"
			col = PINK
			pic = "res://ui/challenge/modus_ueberleben.webp"
		"raum":
			name = "WELTRAUMSCHLACHT"
			text = "Ein Held, eine Arena, Monster von überall."
			col = BLUE
			pic = "res://ui/challenge/modus_raumschlacht.webp"
		"zeitlauf":
			name = "ZEITLAUF"
			text = "Fünf Strecken gegen die Uhr."
			col = YELLOW
			pic = TimeRunBoard.LOGO
	# Bild links
	var mod := Color.WHITE if lv == 0 else Color(0.62, 0.6, 0.72)
	var ph := r.size.y - 18.0
	var pr := Rect2(r.position.x + 57.0 - ph * 0.5, r.position.y + 9.0, ph, ph)
	if m == "multi":
		cover(ci, tex("res://ui/challenge/modus_mehrspieler.webp"), Rect2(r.position.x + 10, r.position.y + 10, 94, r.size.y - 20))
	elif m == "challenge":
		ChallengeBoard.draw_chest(self, ci, maxi(1, Save.challenge_next()), 3, false, pr, mod)
	else:
		image(ci, tex(pic), pr, mod)
	# Name, Beschreibung, Stand
	label(ci, name, Rect2(128, r.position.y + (6 if small else 9), 208, 24), 18, col, "left", "Fredoka", 700, SHADOW)
	if small:
		label(ci, text, Rect2(128, r.position.y + 30, 196, 16), 12, SOFT if lv == 0 else DIM, "left", "Nunito", 800)
	else:
		_two_lines(ci, text, Rect2(128, r.position.y + 34, 196, 34), SOFT if lv == 0 else DIM)
	var sr := Rect2(128, r.end.y - (29 if small else 27), 200, 20)
	if lv > 0:
		label(ci, L.t("Ab Level %d") % lv, sr, 12.5, DIM, "left", "Nunito", 800)
	else:
		_status(ci, m, r, sr)
	_mark(ci, m, Vector2(r.end.x - 27, r.position.y + (27.0 if m == "ueberleben" and lv == 0 else r.size.y * 0.5)))


## Stand unten in der Karte: Pokale, Kisten, Bestzeit (mit Werkstatt), Kometen, Restzeit des Events
func _status(ci: CanvasItem, m: String, r: Rect2, sr: Rect2) -> void:
	var white := "rgb(255, 255, 255)"
	match m:
		"multi":
			MpPaint.trophy(ci, px(Rect2(sr.position + Vector2(0, 1), Vector2(18, 18))))
			label(ci, MockScreen.num(Save.trophies()), Rect2(sr.position.x + 22, sr.position.y, 150, 20), 12.5, white, "left", "Nunito", 800)
		"challenge":
			label(ci, L.t("%d von %d Kisten") % [Save.challenge_count(), ChallengeData.PLANETS * 3], sr, 12.5, white, "left", "Nunito", 800)
			if int(Save.chal()["games"]) == 0:
				var nw := MockPaint.text_width(L.t("NEU"), "Fredoka", 700, 12) + 20.0
				var n := Rect2(r.end.x - 12 - nw, r.position.y - 9, nw, 21)
				box(ci, n, 9, Color("#ff6fb1"))
				frame(ci, n, 9, Color.WHITE, 2.0)
				label(ci, "NEU", n, 12, TEXT)
		"ueberleben":
			var best := Save.survival_best()
			label(ci, L.f("Bestzeit: %s", (SurvivalData.time_text(best) if best > 0.0 else "–")), Rect2(sr.position, Vector2(122, 20)), 12.5, white, "left", "Nunito", 800)
			btn(ci, Rect2(r.end.x - 110, r.end.y - (38 if r.size.y < 90.0 else 34), 98, 25), "WERKSTATT", "lila", _open_survival.bind("werkstatt"), 13)
		"raum":
			var comets := int(Save.space()["comets"])
			image(ci, tex("res://ui/liga/liga_%s.webp" % SpaceData.LEAGUES[SpaceData.league(comets)]["id"]), Rect2(sr.position.x - 1, sr.position.y - 1, 22, 22))
			label(ci, L.f("%s Kometen", MockScreen.num(comets)), Rect2(sr.position.x + 25, sr.position.y, 150, 20), 12.5, white, "left", "Nunito", 800)
		"zeitlauf":
			var on := TimeRun.running(Save._now())
			label(ci, TimeRun.left_text(Save._now()) if on else "Das nächste Event kommt bald.", sr, 12.5, white, "left", "Nunito", 800)


## Beschreibung in höchstens zwei Zeilen; längere Sprachen werden kleiner geschrieben
func _two_lines(ci: CanvasItem, text: String, r: Rect2, color: String) -> void:
	var size := 12.5
	while size > 9.0 and para(null, text, r, size) > size * 1.4 * 2.0 + 0.1:
		size -= 0.5
	para(ci, text, r, size, color)


## Der gelbe Knopf, an derselben Stelle und mit derselben Beschriftung wie auf der Startseite
func _play(ci: CanvasItem) -> void:
	var down := _down == _hits.size()
	_hits.append([HomeScreen.PLAY, go])
	var r := HomeScreen.PLAY
	if down:
		r.position.y += 2.0
	image(ci, tex("res://ui/spielen_knopf.webp"), Rect2(r.position + Vector2(-8.7, -5.7), Vector2(270, 76)), Color(0.9, 0.88, 0.85) if down else Color.WHITE)
	var title := "SPIELEN"
	var left := ""
	var right := ""
	var icon := ""
	match picked:
		"kampagne":
			left = L.t("Level %d") % menu.selected_level
			right = str(MetaData.ENERGY_COST)
			icon = "res://ui/icons/energy.webp"
		"multi":
			left = L.t("Multiplayer")
			right = str(MetaData.CELL_COST)
			icon = SurvivalBoard.CELL_ICON
		"challenge":
			left = L.t("Challenge")
			right = L.t("Kiste wählen")
		"ueberleben":
			left = L.t("Überleben")
			right = _runs_text(Save.survival_free_left(), SurvivalData.FREE_RUNS)
		"raum":
			left = L.t("Weltraumschlacht")
			right = _runs_text(Save.space_free_left(), SpaceData.FREE_RUNS)
		"zeitlauf":
			left = L.t("Zeitlauf")
			if not TimeRun.running(Save._now()):
				title = "ANSEHEN"
	if right == "" and picked in ["ueberleben", "raum"]:
		right = str(MetaData.CELL_COST)
		icon = SurvivalBoard.CELL_ICON
	HomeScreen.PlayLabel.paint(ci, px(r), L.t(title), left, right, tex(icon) if icon != "" else null)


func _runs_text(free: int, of: int) -> String:
	return L.t("frei · %d von %d") % [free, of] if free > 0 else ""
