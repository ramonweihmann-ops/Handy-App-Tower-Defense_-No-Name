class_name TimeResult
extends SurvivalView
## Ergebnis einer Strecke im Zeitlauf: Zeit, Bestzeit, Gesamtzeit und Platz. Liegt über dem abgedunkelten Kampf.

signal again_pressed
signal list_pressed
signal menu_pressed

## Save.run_record() plus wave und gold
var info := {}


func _init(info_: Dictionary) -> void:
	super()
	info = info_
	see_through = true


func paint(ci: CanvasItem) -> void:
	var won := bool(info["won"])
	var better := bool(info["better"])
	var secs := float(info["secs"])
	var old := float(info["old"])
	var r := Rect2(18, 158, 354, 528)
	box(ci, r, 22, Color("#2a1d68"))
	frame(ci, r, 22, Color("#7c5fe6"), 3)
	label(ci, "IM ZIEL!" if won else "STATION GEFALLEN", Rect2(30, 178, 330, 44), 34 if won else 29, GOLD if won else "rgb(255, 154, 176)", "center", "Fredoka", 700, SHADOW)
	label(ci, L.t("Zeitlauf · %s") % L.t(TimeRun.stage_name(int(info["stage"]))), Rect2(30, 224, 330, 24), 15, "rgb(221, 211, 255)", "center", "Nunito", 700)
	var line := ""
	if won:
		label(ci, TimeRun.time_text(secs), Rect2(30, 256, 330, 72), 58, TimeRunBoard.TIME, "center", "Fredoka", 700, SHADOW)
		if better:
			line = L.t("Neue Bestzeit! %s schneller.") % TimeRun.time_text(old - secs) if old - secs >= 1.0 else L.t("Neue Bestzeit!")
		else:
			line = L.t("Deine Bestzeit bleibt %s.") % TimeRun.time_text(old) if old > 0.0 else L.t("Der Zeitlauf ist vorbei, die Zeit zählt nicht mehr.")
	else:
		label(ci, L.t("Welle %d von %d") % [int(info["wave"]), TimeRun.WAVES], Rect2(30, 266, 330, 52), 34)
		line = L.t("Eine Zeit gibt es erst nach allen zehn Wellen.")
	label(ci, line, Rect2(30, 330, 330, 24), 15, TimeRunBoard.GOOD if better else "rgb(221, 211, 255)", "center", "Nunito", 800)
	var b := Rect2(36, 368, 318, 118)
	box(ci, b, 16, Color("#1c1250"))
	var place: Dictionary = info["place"]
	var before := int((info["before"] as Dictionary)["rank"])
	var rank := int(place["rank"])
	var up := before - rank if before > 0 and rank > 0 else 0
	var rows := [
		["Alle Strecken zusammen", TimeRun.time_text(float(info["total"])) if int(info["done"]) > 0 else "–:––"],
		["Dein Platz", (MockScreen.num(rank) + (L.t("  (+%d)") % up if up > 0 else "")) if rank > 0 else "–"],
		["Bereich", TimeRun.top_text(int(place["top"])) if rank > 0 else "–"]]
	for i in 3:
		label(ci, rows[i][0], Rect2(52, 376 + i * 34, 190, 34), 15.5, TEXT, "left", "Nunito", 800)
		label(ci, rows[i][1], Rect2(178, 376 + i * 34, 160, 34), 18, TimeRunBoard.TIME, "right")
	label(ci, L.t("+%s Gold · %s") % [MockScreen.num(int(info["gold"])), TimeRunBoard.tries_text()], Rect2(30, 496, 330, 24), 14.5, TimeRunBoard.YELLOW, "center", "Nunito", 800)
	btn(ci, Rect2(36, 532, 318, 56), "ZUR RANGLISTE", "green", func() -> void: menu_pressed.emit(), 22)
	btn(ci, Rect2(36, 606, 155, 50), "STRECKEN", "violet", func() -> void: list_pressed.emit(), 16)
	btn(ci, Rect2(199, 606, 155, 50), "NOCHMAL", "violet" if Save.run_tries_left() > 0 else "grey", func() -> void: again_pressed.emit(), 16)
