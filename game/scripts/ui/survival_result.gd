class_name SurvivalResult
extends SurvivalView
## Ergebnis eines Laufs im Modus Überleben (Mockup vom 02.12.2026): die Zeit groß mit der erreichten Medaille,
## darunter die Abrechnung der Sternensplitter und der Platz der Woche. Liegt über dem abgedunkelten Kampf.
##
## info: Save.survival_record() plus „kills“

signal again_pressed
signal workshop_pressed
signal menu_pressed

var info := {}


func _init(info_: Dictionary) -> void:
	super()
	info = info_
	see_through = true


func paint(ci: CanvasItem) -> void:
	var secs := float(info.get("secs", 0.0))
	# Band
	box(ci, Rect2(0, 44, 390, 52), 0, Color(90 / 255.0, 63 / 255.0, 216 / 255.0, 0.95))
	label(ci, "STATION GEFALLEN", Rect2(0, 44, 390, 52), 22, TEXT, "center", "Fredoka", 700, SHADOW)
	# Medaille und Zeit
	var mi := SurvivalData.medals_for(secs) - 1
	var bob := sin(t * 2.0) * 3.0
	image(ci, medal(mi), Rect2(125, 108 + bob, 140, 140))
	label(ci, SurvivalData.time_text(secs), Rect2(0, 252, 390, 64), 54, TEXT, "center", "Fredoka", 700, "0px 3px 0px #1a0f3a")
	var stage := SurvivalData.stage_name(secs)
	if bool(info.get("new_best", false)):
		var w := MockPaint.text_width("Neue Bestzeit!", "Fredoka", 700, 15) + 26.0
		box(ci, Rect2(195 - w * 0.5, 320, w, 28), 12, Color("#ffd34d"))
		label(ci, "Neue Bestzeit!", Rect2(195 - w * 0.5, 320, w, 28), 15, "rgb(74, 32, 0)")
	else:
		label(ci, L.t("%s erreicht · Bestzeit %s") % [stage, SurvivalData.time_text(float(info.get("best", secs)))], Rect2(0, 320, 390, 28), 14, MUTED, "center", "Nunito", 800)
	# Abrechnung
	var sh: Dictionary = info.get("shards", {})
	var r := Rect2(20, 360, 350, 160)
	card(ci, r)
	var rows: Array = [
		[L.t("%d %s überlebt") % [int(secs / 60.0), "Minute" if int(secs / 60.0) == 1 else "Minuten"], int(sh.get("minutes", 0))],
		[L.t("%d %s besiegt") % [int(info.get("bosses", 0)), "Boss" if int(info.get("bosses", 0)) == 1 else "Bosse"], int(sh.get("bosses", 0))],
		[_medal_line(secs), int(sh.get("medals", 0))],
	]
	var y := 372.0
	for row in rows:
		label(ci, str(row[0]), Rect2(36, y, 240, 26), 14, "rgb(230, 224, 255)", "left", "Nunito", 800)
		label(ci, "+%d" % int(row[1]), Rect2(250, y, 86, 26), 15, SHARD, "right")
		shard(ci, Rect2(340, y + 4, 18, 18))
		y += 30.0
	box(ci, Rect2(36, y + 4, 318, 2), 1, Color("#4a3fb0"))
	label(ci, "Sternensplitter", Rect2(36, y + 12, 200, 30), 18, TEXT, "left")
	label(ci, "+%d" % int(sh.get("total", 0)), Rect2(240, y + 12, 96, 30), 20, SHARD, "right")
	shard(ci, Rect2(338, y + 15, 24, 24))
	# Woche
	var wr := Rect2(20, 534, 350, 50)
	card(ci, wr)
	label(ci, "Diese Woche", Rect2(36, 534, 150, 50), 16, TEXT, "left")
	var before := int(info.get("week_rank_before", 0))
	var now := int(info.get("week_rank", 0))
	var txt := L.t("Platz %d") % now if before == 0 or before == now else L.t("Platz %d → Platz %d") % [before, now]
	label(ci, txt, Rect2(180, 534, 174, 50), 16, GREEN if before > now and before > 0 else TEXT, "right")
	# Knöpfe
	var free := Save.survival_free_left()
	var chip_txt := L.t("frei · %d von %d") % [free, SurvivalData.FREE_RUNS] if free > 0 else str(MetaData.CELL_COST)
	var chip_icon := "" if free > 0 else SurvivalBoard.CELL_ICON
	btn(ci, Rect2(20, 604, 350, 64), "NOCHMAL", "green", func() -> void: again_pressed.emit(), 26,
		func(c: CanvasItem, cr: Rect2) -> float: return chip(c, cr, chip_txt, chip_icon, "rgb(18, 58, 10)"))
	btn(ci, Rect2(20, 684, 171, 50), "WERKSTATT", "violet", func() -> void: workshop_pressed.emit(), 17)
	btn(ci, Rect2(199, 684, 171, 50), "ZUM MENÜ", "violet", func() -> void: menu_pressed.emit(), 17)
	label(ci, L.t("%d Gegner besiegt · %s erreicht") % [int(info.get("kills", 0)), stage], Rect2(0, 750, 390, 20), 12, MUTED, "center", "Nunito", 800)


func _medal_line(secs: float) -> String:
	var n := SurvivalData.medals_for(secs)
	if n == 0:
		return "Noch keine Medaille (ab 3 min)"
	var mins: Array[String] = []
	for i in n:
		mins.append(str(SurvivalData.medal_minutes(i)))
	return L.t("Medaillen %s min") % " · ".join(PackedStringArray(mins))
