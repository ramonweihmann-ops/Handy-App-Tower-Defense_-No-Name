class_name SpaceResult
extends SurvivalView
## Ergebnis eines Laufs in der Weltraumschlacht (Mockup 24.12.2026): Zeit, Monster, Stufe, die Helden des Laufs und die
## Kometen mit dem Stand in der Liga. Liegt über der abgedunkelten Arena.

## Wohin es weitergeht: "liga" oder "wahl"
signal done(view: String)

## Save.space_record() plus won, secs, kills, level, boss, boss_seen, team
var info := {}


func _init(info_: Dictionary) -> void:
	super()
	info = info_
	see_through = true


func paint(ci: CanvasItem) -> void:
	var won := bool(info["won"])
	var secs := float(info["secs"])
	var r := Rect2(18, 172, 354, 500)
	box(ci, r, 22, Color("#2a1d68"))
	frame(ci, r, 22, Color("#7c5fe6"), 3)
	label(ci, "GESCHAFFT!" if won else "ÜBERRANNT", Rect2(30, 192, 330, 44), 34, GOLD if won else "rgb(255, 154, 176)", "center", "Fredoka", 700, SHADOW)
	var line := L.t("%s ist besiegt.") % L.t(str(info["boss"])) if won else ("Du hast dich gut gehalten." if secs >= float(SpaceData.JOIN[0])
		else "Bis 2:00 hätte dein zweiter Held geholfen.")
	label(ci, line, Rect2(30, 238, 330, 24), 15, "rgb(221, 211, 255)", "center", "Nunito", 700)
	var cols := [["Zeit", MpData.time_text(minf(secs, SpaceData.END) if not won else secs)], ["Monster", str(int(info["kills"]))], ["Stufe", str(int(info["level"]))]]
	for i in 3:
		label(ci, cols[i][0], Rect2(36 + i * 106, 278, 106, 18), 13.5, "rgb(203, 194, 240)", "center", "Nunito", 700)
		label(ci, cols[i][1], Rect2(36 + i * 106, 296, 106, 32), 25)
	var team: Array = info["team"]
	for i in team.size():
		MpPaint.avatar(ci, Vector2(195 + (i - (team.size() - 1) * 0.5) * 68, 372) * s, 58 * s, str(team[i]), Color.WHITE, 3 * s)
	# Kometen und Liga
	var now := int(info["comets"])
	var plus := now - int(info["before"])
	var lg := SpaceData.league(now)
	box(ci, Rect2(36, 424, 318, 84), 16, Color("#1c1250"))
	image(ci, tex("res://ui/liga/liga_%s.webp" % SpaceData.LEAGUES[lg]["id"]), Rect2(48, 434, 64, 64))
	var txt := _league_text(won, now)
	var one := para(null, txt, Rect2(0, 0, 222, 36), 13.5) < 24.0   # zwei Zeilen rücken etwas nach oben
	label(ci, L.t("%s%d Kometen") % ["+" if plus > 0 else ("−" if plus < 0 else "±"), absi(plus)], Rect2(124, 438 if one else 431, 220, 30), 21,
		"rgb(255, 157, 157)" if plus < 0 else "rgb(127, 244, 255)", "left")
	para(ci, txt, Rect2(124, 468 if one else 461, 222, 36), 13.5, "rgb(221, 211, 255)")
	btn(ci, Rect2(36, 530, 318, 56), "ZUR LIGA", "green", func() -> void: done.emit("liga"), 22)
	btn(ci, Rect2(36, 604, 318, 46), "NOCHMAL", "violet", func() -> void: done.emit("wahl"), 17)


## Was der Lauf für die Liga heißt: Aufstieg, Abstieg, ohne Wirkung oder der Weg zur nächsten Liga
func _league_text(won: bool, now: int) -> String:
	var lg := SpaceData.league(now)
	if lg > SpaceData.league(int(info["before"])):
		return L.t("Aufstieg! Du bist jetzt in %s.") % SpaceData.LEAGUES[lg]["name"]
	if lg < SpaceData.league(int(info["before"])):
		return L.t("Knapp unter %s. Ein Sieg bringt dich zurück.") % L.t(SpaceData.LEAGUES[lg + 1]["name"])
	if not won and SpaceLeague.loss(int(info["before"])) == 0:
		return L.t("In %s kostet eine Niederlage nichts.") % L.t(SpaceData.LEAGUES[lg]["name"])
	if bool(info.get("capped", false)) and not won:
		return L.t("%s zählt in %s nicht mehr und kostet auch nichts.") % [L.t(SpaceData.TIER[info["tier"]]["name"]), L.t(SpaceData.LEAGUES[lg]["name"])]
	if bool(info.get("capped", false)):
		return L.t("%s zählt nur bis %s Kometen.") % [L.t(SpaceData.TIER[info["tier"]]["name"]), MockScreen.num(int(SpaceData.TIER[info["tier"]]["cap"]))]
	return SpaceBoard.next_text(now)
