class_name SpaceSeasonBoard
extends SurvivalView
## Fenster rund um die Saison der Kometen-Liga (Mockup https://claude.ai/artifact/L3r5UkaJTH8EmTaY3u7Hwq, Fenster 1, 7
## und 8): "hinweis" (einmalig nach dem Update), "finale" (Belohnung abholen) und danach "saison" (alle starten bei null).
## MainMenu.maybe_show_space_season öffnet es, solange im Spielstand eines davon offen ist.

const X := 17.0
const PW := 356.0
const SOFT := "rgb(214, 207, 245)"
const LEAD := "rgb(127, 244, 255)"
## Höhe des Fensters je Ansicht
const HEIGHT := {"hinweis": 580.0, "finale": 536.0, "saison": 400.0}
const REWARD := {"gems": "Edelsteine", "gold": "Gold", "cards": "Heldenkarten"}

var menu: MainMenu
var view := "hinweis"
## Stand beim Öffnen: das Finale ist nach dem Abholen aus dem Spielstand verschwunden
var _finale := {}


func _init(m: MainMenu, v: String) -> void:
	super()
	menu = m
	view = v
	see_through = true
	_finale = (Save.space()["finale"] as Dictionary).duplicate()


func _ready() -> void:
	super()
	(get_child(0) as ColorRect).color = Color(11 / 255.0, 5 / 255.0, 36 / 255.0, 0.8)


func paint(ci: CanvasItem) -> void:
	var h := float(HEIGHT[view])
	var r := Rect2(X, (H - h) * 0.5, PW, h)
	box(ci, r, 24, BG_TOP, BG_BOT)
	frame(ci, r, 24, Color("#7c5fe6"), 3)
	match view:
		"finale":
			_paint_finale(ci, r)
		"saison":
			_paint_new(ci, r)
		_:
			_paint_notice(ci, r)


func _league(ci: CanvasItem, lg: int, r: Rect2) -> void:
	image(ci, tex("res://ui/liga/liga_%s.webp" % SpaceData.LEAGUES[lg]["id"]), r)


func _head(ci: CanvasItem, r: Rect2, title: String, sub := "") -> void:
	label(ci, title, Rect2(X + 14, r.position.y + 20, PW - 28, 40), 28, GOLD, "center", "Fredoka", 700, SHADOW)
	if sub != "":
		label(ci, sub, Rect2(X + 14, r.position.y + 60, PW - 28, 22), 16, SOFT, "center", "Nunito", 700)


func _paint_notice(ci: CanvasItem, r: Rect2) -> void:
	_head(ci, r, "DIE LIGA STARTET NEU")
	_league(ci, SpaceLeague.LEGEND, Rect2(X + (PW - 130) * 0.5, r.position.y + 66, 130, 130))
	var b := Rect2(X + 16, r.position.y + 210, PW - 32, 234)
	box(ci, b, 14, Color("#1c1250"))
	var y := b.position.y + 14
	for e in [["Rangliste:", "Du trittst gegen alle Kommandanten an und siehst deinen Platz in deiner Liga."],
			["Saison:", "Alle 4 Wochen gibt es ein Finale mit Belohnung. Danach starten alle wieder bei null."],
			["Ab Kristall:", "Niederlagen kosten Kometen."]]:
		y += _lead(ci, e[0], e[1], Vector2(b.position.x + 14, y), b.size.x - 28) + 8.0
	label(ci, "Deine bisher beste Liga bleibt als Abzeichen.", Rect2(X + 14, b.end.y + 10, PW - 28, 24), 15, SOFT, "center", "Nunito", 700)
	btn(ci, Rect2(X + 16, r.end.y - 78, PW - 32, 58), "VERSTANDEN", "green", _seen, 23)


## Absatz, der mit einem farbigen Wort beginnt; gibt die Höhe zurück
func _lead(ci: CanvasItem, lead: String, txt: String, at: Vector2, width: float) -> float:
	const PT := 16.0
	const LH := 23.0
	var x := label(ci, lead, Rect2(at.x, at.y, width, LH), PT, LEAD, "left", "Nunito", 900) + 5.0
	var y := 0.0
	var line := ""
	for word in L.t(txt).split(" "):
		var cand := word if line == "" else line + " " + word
		if x + MockPaint.text_width(cand, "Nunito", 800, PT) > width and line != "":
			label(ci, line, Rect2(at.x + x, at.y + y, width - x, LH), PT, TEXT, "left", "Nunito", 800)
			y += LH
			x = 0.0
			line = word
		else:
			line = cand
	label(ci, line, Rect2(at.x + x, at.y + y, width - x, LH), PT, TEXT, "left", "Nunito", 800)
	return y + LH


func _paint_finale(ci: CanvasItem, r: Rect2) -> void:
	var lg := int(_finale["league"])
	var at_end := SpaceData.league(int(_finale["comets"]))
	_head(ci, r, "LIGA-FINALE", L.t("Saison %d ist zu Ende") % int(_finale["season"]))
	_league(ci, lg, Rect2(X + (PW - 160) * 0.5, r.position.y + 96, 160, 160))
	label(ci, SpaceData.LEAGUES[lg]["name"], Rect2(X + 14, r.position.y + 268, PW - 28, 36), 30)
	# wer zuletzt abgestiegen ist, sieht, in welcher Liga der Platz gilt
	var place := L.t("Platz %s · %s Kometen") % [MockScreen.num(int(_finale["rank"])), MockScreen.num(int(_finale["comets"]))]
	if at_end != lg:
		place = L.t("Zuletzt %s, Platz %s · %s Kometen") % [L.t(SpaceData.LEAGUES[at_end]["name"]), MockScreen.num(int(_finale["rank"])), MockScreen.num(int(_finale["comets"]))]
	label(ci, place, Rect2(X + 14, r.position.y + 304, PW - 28, 22), 16, SOFT, "center", "Nunito", 700)
	var gifts := SpaceLeague.chest(lg)
	var w := (PW - 32 - 16) / 3.0
	for i in gifts.size():
		var b := Rect2(X + 16 + i * (w + 8), r.position.y + 338, w, 70)
		box(ci, b, 12, Color("#1c1250"))
		label(ci, MockScreen.num(int(gifts[i]["amount"])), Rect2(b.position.x, b.position.y + 9, w, 28), 21)
		label(ci, REWARD.get(str(gifts[i]["type"]), "Belohnung"), Rect2(b.position.x + 4, b.position.y + 39, w - 8, 20), 14.5, SOFT, "center", "Nunito", 700)
	label(ci, "Deine höchste Liga der Saison zählt.", Rect2(X + 14, r.position.y + 418, PW - 28, 24), 15, SOFT, "center", "Nunito", 700)
	btn(ci, Rect2(X + 16, r.end.y - 78, PW - 32, 58), "ABHOLEN", "green", _claim, 23)


func _paint_new(ci: CanvasItem, r: Rect2) -> void:
	_head(ci, r, "NEUE SAISON", L.t("Saison %d · 4 Wochen") % SpaceLeague.season(Save._now()))
	var c := Vector2(X + PW * 0.5, r.position.y + 144)
	_league(ci, int(_finale["league"]), Rect2(c.x - 126, c.y - 45, 90, 90))
	for w in [[Vector2(-17, 0), Vector2(17, 0)], [Vector2(5, -12), Vector2(17, 0)], [Vector2(5, 12), Vector2(17, 0)]]:
		_round_line(ci, c + w[0], c + w[1], 5.0, Color("#ffd34d"))
	_league(ci, 0, Rect2(c.x + 36, c.y - 45, 90, 90))
	label(ci, "Alle starten bei Bronze", Rect2(X + 14, r.position.y + 206, PW - 28, 38), 28)
	label(ci, "Gleiche Chancen für alle, auch für Neue.", Rect2(X + 14, r.position.y + 246, PW - 28, 24), 15.5, SOFT, "center", "Nunito", 700)
	label(ci, L.t("Deine beste Liga bisher: %s") % L.t(SpaceData.LEAGUES[int(Save.space()["best_league"])]["name"]),
		Rect2(X + 14, r.position.y + 280, PW - 28, 24), 15.5, SOFT, "center", "Nunito", 700)
	btn(ci, Rect2(X + 16, r.end.y - 78, PW - 32, 58), "LOS GEHT’S", "green", _close, 23)


func _seen() -> void:
	Save.space()["notice"] = false
	Save.save_game()
	_close()


func _claim() -> void:
	var got := Save.space_claim()
	view = "saison"
	if not got.is_empty() and menu:
		menu.reward_success(got, "Liga-Finale")


## Schließen; ist noch ein Fenster offen (Hinweis und Finale zugleich), kommt das nächste
func _close() -> void:
	if menu == null:
		return
	menu.close_board(self)
	menu.show_space_season()
