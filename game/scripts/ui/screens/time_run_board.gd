class_name TimeRunBoard
extends SurvivalView
## Monats-Event „Zeitlauf“ im Menü: "start" (Mockup https://claude.ai/artifact/L3r5UkaJTH8EmTaY3u7Hwq, Fenster 12) mit
## Rangliste und Restzeit, "strecken" zur Wahl der Strecke. Regeln: TimeRun. Geöffnet über die Karte in „Spielmodi“.

const LINE := Color("#4b3aa8")
const SEL := Color("#ffd367")
const SOFT := "rgb(214, 207, 245)"
const FAINT := "rgb(203, 194, 240)"
const TIME := "rgb(127, 244, 255)"
const YELLOW := "rgb(255, 211, 77)"
const GOOD := "rgb(157, 240, 142)"
const LOGO := "res://ui/event/zeitlauf_logo.webp"

var menu: MainMenu
var view := "start"
var _rows: Array = []
var _rows_t := -1.0
var _place := {}
## Für Prüfbilder: diese Uhrzeit statt der echten
var now_test := -1


func _init(m: MainMenu, v := "start") -> void:
	super()
	menu = m
	view = v


func _now() -> int:
	return now_test if now_test >= 0 else Save._now()


func _back() -> void:
	if view == "start":
		menu.close_board(self)
	else:
		view = "start"


func paint(ci: CanvasItem) -> void:
	back_btn(ci, Vector2(16, 16), _back)
	label(ci, "ZEITLAUF" if view == "start" else "STRECKE WÄHLEN", Rect2(66, 18, 258, 40), 25, TEXT, "center", "Fredoka", 700, SHADOW)
	if _rows_t < 0.0 or t - _rows_t > 20.0:
		_rows = SpaceLeague.window(Save.run_board(_now()), 6)
		_place = Save.run_place(_now())
		_rows_t = t
	if view == "start":
		_paint_start(ci)
	else:
		_paint_stages(ci)


## Dunkle Leiste: links die Versuche, rechts die Restzeit
func _bar(ci: CanvasItem, y: float) -> void:
	var r := Rect2(22, y, 346, 42)
	box(ci, r, 13, Color("#120a33"))
	var on := TimeRun.running(_now())
	label(ci, tries_text() if on else L.t("Der Zeitlauf ist vorbei"), Rect2(34, y, 210, 42), 15, TEXT, "left", "Nunito", 800)
	if on:
		label(ci, TimeRun.left_text(_now()), Rect2(236, y, 120, 42), 15, YELLOW, "right", "Nunito", 900)


static func tries_text() -> String:
	var n := Save.run_tries_left()
	return L.t("Heute keine Versuche mehr") if n == 0 else (L.t("Heute noch 1 Versuch") if n == 1 else L.t("Heute noch %d Versuche") % n)


func _paint_start(ci: CanvasItem) -> void:
	var pic := Rect2(22, 68, 346, 122)
	cover(ci, tex("res://ui/event/zeitlauf.webp"), pic)
	frame(ci, pic, 14, Color("#7c5fe6"), 2)
	label(ci, "Die schnellste Gesamtzeit gewinnt!", Rect2(22, 196, 346, 26), 18, YELLOW, "center")
	para(ci, "Jede Strecke spielst du einzeln. Deine besten Zeiten werden zusammengezählt.", Rect2(30, 222, 330, 40), 13.5, SOFT, "center")
	_bar(ci, 268)
	label(ci, "PLATZ", Rect2(26, 316, 60, 18), 11.5, FAINT, "left", "Nunito", 900)
	label(ci, "GESAMTZEIT", Rect2(238, 316, 120, 18), 11.5, FAINT, "right", "Nunito", 900)
	var y := 337.0
	var rows := _rows
	if int(_place["rank"]) == 0:   # noch keine Zeit: die Besten und darunter die eigene, leere Zeile
		rows = _rows.slice(0, 4) + [{}, {"rank": 0, "name": "DU", "hero": Save.squad()[0], "secs": 0.0, "me": true}]
	for e in rows:
		if (e as Dictionary).is_empty():
			for k in 3:
				disc(ci, Vector2(187 + k * 8, y + 6), 2.0, Color("#b9aeea"))
			y += 16.0
			continue
		_row(ci, e, y)
		y += 55.0
	label(ci, goal_text(int(_place["top"])), Rect2(22, 652, 346, 22), 14, GOOD, "center", "Nunito", 800)
	var on := TimeRun.running(_now())
	btn(ci, Rect2(22, 684, 346, 60), "STARTEN" if on else "BEENDET", "green" if on else "grey", func() -> void:
		if TimeRun.running(_now()):
			view = "strecken", 24)
	label(ci, "Alle Helden kämpfen hier auf derselben Stufe.", Rect2(22, 754, 346, 22), 13.5, FAINT, "center", "Nunito", 700)


func _row(ci: CanvasItem, e: Dictionary, y: float) -> void:
	var me: bool = e["me"]
	var r := Rect2(22, y, 346, 50)
	box(ci, r, 13, Color("#3b2a8a") if me else Color("#241a5e"))
	if me:
		frame(ci, r, 13, SEL, 2)
	var rank := int(e["rank"])
	label(ci, MockScreen.num(rank) if rank > 0 else "–", Rect2(26, y, 40, 50), 17 if rank < 1000 else 14)
	disc(ci, Vector2(90, y + 25), 21.0, Color.WHITE)
	MpPaint.avatar(ci, Vector2(90, y + 25) * s, 38.0 * s, str(e["hero"]), Color.WHITE, 0.0)
	label(ci, e["name"], Rect2(120, y + 4, 160, 24), 16, TEXT, "left", "Nunito", 800)
	var done := int(e.get("done", 0))
	label(ci, L.t("Alle 5 Strecken geschafft") if done == 5 else (L.t("%d von 5 Strecken geschafft") % done if rank > 0 else L.t("Noch keine Zeit")),
		Rect2(120, y + 26, 172, 18), 12.5, FAINT, "left", "Nunito", 700)
	label(ci, TimeRun.time_text(float(e["secs"])) if rank > 0 else "–:––", Rect2(284, y, 74, 50), 17, TIME, "right")


## „Nächstes Ziel: Beste 5 %, 60 Edelsteine + Abzeichen“; wer schon ganz oben ist, liest stattdessen, was ihn erwartet
static func goal_text(top: int) -> String:
	var r := TimeRun.reward(TimeRun.goal(top))
	var what := "%s, %d Edelsteine + Abzeichen" if r["badge"] else "%s, %d Edelsteine und mehr"
	return L.t(("Dein Stand: " if top == 1 else "Nächstes Ziel: ") + what) % [TimeRun.top_text(int(r["top"])), int(r["items"][0]["amount"])]


func _paint_stages(ci: CanvasItem) -> void:
	_bar(ci, 72)
	var best: Dictionary = Save.run_state()["best"]
	for i in TimeRun.STAGES.size():
		var stage := i + 1
		var r := Rect2(22, 126 + i * 102, 346, 94)
		box(ci, r, 16, Color("#241a5e"))
		frame(ci, r, 16, LINE, 1.5)
		image(ci, tex("res://ui/planets/icon_%s.webp" % Battlefields.for_level(TimeRun.level_of(stage))), Rect2(30, r.position.y + 11, 72, 72))
		label(ci, TimeRun.stage_name(stage), Rect2(112, r.position.y + 6, 150, 24), 18, TEXT, "left")
		label(ci, L.t("Boss: %s") % L.t(TimeRun.boss_name(stage)), Rect2(112, r.position.y + 29, 156, 17), 12.5, FAINT, "left", "Nunito", 700)
		label(ci, "Dauer: etwa 5 Minuten", Rect2(112, r.position.y + 45, 160, 17), 12.5, FAINT, "left", "Nunito", 700)
		var has := best.has(str(stage))
		label(ci, L.t("Deine Bestzeit %s") % TimeRun.time_text(float(best[str(stage)])) if has else L.t("Offen, zählt %s") % TimeRun.time_text(TimeRun.LIMIT),
			Rect2(112, r.position.y + 65, 160, 22), 14.5, TIME if has else FAINT, "left", "Nunito", 800)
		btn(ci, Rect2(270, r.position.y + 24, 88, 46), "LOS", "green" if Save.run_tries_left() > 0 else "grey", _go.bind(stage), 19)
	var y := 126.0 + TimeRun.STAGES.size() * 102.0
	var sum := Rect2(22, y + 2, 346, 48)
	box(ci, sum, 13, Color("#120a33"))
	label(ci, "Gesamtzeit", Rect2(34, sum.position.y + 4, 160, 22), 16, TEXT, "left", "Nunito", 800)
	label(ci, L.t("%d von 5 Strecken geschafft") % best.size(), Rect2(34, sum.position.y + 26, 180, 17), 12.5, FAINT, "left", "Nunito", 700)
	label(ci, TimeRun.time_text(TimeRun.total(best)) if not best.is_empty() else "–:––", Rect2(216, sum.position.y, 140, 48), 20, TIME, "right")
	para(ci, "Jede Strecke spielst du einzeln. Je kleiner deine Gesamtzeit, desto besser dein Platz.", Rect2(30, y + 62, 330, 40), 13.5, SOFT, "center")


func _go(stage: int) -> void:
	if not TimeRun.running(_now()):
		view = "start"
		return
	if Save.run_tries_left() <= 0:
		menu.toast("Morgen hast du neue Versuche.")
		return
	menu.close_board(self)
	menu.time_run_requested.emit(stage)
