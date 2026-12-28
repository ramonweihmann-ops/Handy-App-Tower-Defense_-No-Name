class_name TimeReward
extends SurvivalView
## Nach dem Ende des Zeitlaufs: Platz, Bereich und Belohnung abholen (Aufbau wie das Liga-Finale, SpaceSeasonBoard).
## MainMenu.show_time_reward öffnet es, bis die Belohnung abgeholt ist.

const X := 17.0
const PW := 356.0
const SOFT := "rgb(214, 207, 245)"

var menu: MainMenu
var _place := {}
var _total := 0.0


func _init(m: MainMenu) -> void:
	super()
	menu = m
	see_through = true
	_place = Save.run_place()
	_total = TimeRun.total(Save.run_state()["best"])


func _ready() -> void:
	super()
	(get_child(0) as ColorRect).color = Color(11 / 255.0, 5 / 255.0, 36 / 255.0, 0.8)


func paint(ci: CanvasItem) -> void:
	var r := Rect2(X, (H - 536.0) * 0.5, PW, 536)
	var y := r.position.y
	var top := int(_place["top"]) if int(_place["top"]) > 0 else 100
	var gift := TimeRun.reward(top)
	box(ci, r, 24, BG_TOP, BG_BOT)
	frame(ci, r, 24, Color("#7c5fe6"), 3)
	label(ci, "ZEITLAUF BEENDET", Rect2(X + 14, y + 20, PW - 28, 40), 28, GOLD, "center", "Fredoka", 700, SHADOW)
	label(ci, "Danke fürs Mitlaufen!", Rect2(X + 14, y + 60, PW - 28, 22), 16, SOFT, "center", "Nunito", 700)
	image(ci, tex(TimeRunBoard.LOGO), Rect2(X + (PW - 150) * 0.5, y + 98, 150, 150))
	label(ci, TimeRun.top_text(top), Rect2(X + 14, y + 262, PW - 28, 36), 30)
	label(ci, L.t("Platz %s · Gesamtzeit %s") % [MockScreen.num(int(_place["rank"])), TimeRun.time_text(_total)] if int(_place["rank"]) > 0
		else L.t("Du hast mitgemacht, das zählt."), Rect2(X + 14, y + 300, PW - 28, 22), 16, SOFT, "center", "Nunito", 700)
	var w := (PW - 32 - 16) / 3.0
	for i in 3:
		var it: Dictionary = gift["items"][i]
		var b := Rect2(X + 16 + i * (w + 8), y + 338, w, 70)
		box(ci, b, 12, Color("#1c1250"))
		label(ci, MockScreen.num(int(it["amount"])), Rect2(b.position.x, b.position.y + 9, w, 28), 21)
		label(ci, SpaceSeasonBoard.REWARD[it["type"]], Rect2(b.position.x + 4, b.position.y + 39, w - 8, 20), 14.5, SOFT, "center", "Nunito", 700)
	label(ci, "Dazu ein Abzeichen für dein Profil." if gift["badge"] else "Das nächste Event kommt bald.",
		Rect2(X + 14, y + 418, PW - 28, 24), 15, SOFT, "center", "Nunito", 700)
	btn(ci, Rect2(X + 16, r.end.y - 78, PW - 32, 58), "ABHOLEN", "green", _claim, 23)


func _claim() -> void:
	var got := Save.run_claim()
	menu.close_board(self)
	if not got.is_empty():
		menu.reward_success(got, "Zeitlauf")
