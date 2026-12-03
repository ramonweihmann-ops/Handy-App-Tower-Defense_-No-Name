extends Node
## Prüft die Regeln des Modus Überleben (SurvivalData, Save.survival_*):
##   godot --headless --path game -- --ueberlebencheck
## Stufen und Endphase, Bosse, Medaillen und Sternensplitter, Werkstatt (Preise, Kauf, Wirkung), freie Läufe und
## Kampfzellen, Freischaltung ab Level 25, Bestzeit und Woche, Wochenbelohnung. Der echte Spielstand bleibt unberührt.
## Ausgabe „UEBERLEBENCHECK ok“ oder „UEBERLEBENCHECK FEHLER …“.

var failed := false


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.data = Save.default_data()
	Save.test_mode = false
	Save.no_write = true
	_run()
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.no_write = false
	print("UEBERLEBENCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("UEBERLEBENCHECK FEHLER: ", msg)


func _run() -> void:
	var D := SurvivalData
	# Stufen: alle 3 Minuten, ab 12 Minuten Endphase
	_check(D.stage(0) == 1 and D.stage(179) == 1 and D.stage(180) == 2 and D.stage(540) == 4 and D.stage(720) == 5, "Stufen falsch")
	_check(not D.in_endphase(719) and D.in_endphase(720), "Endphase beginnt nicht bei 12 Minuten")
	_check(is_equal_approx(D.next_stage_in(170), 10.0) and D.next_stage_in(800) == 0.0, "Zeit bis zur nächsten Stufe falsch")
	_check(D.hp_factor(0) == 1.0 and is_equal_approx(D.hp_factor(200), D.STAGE_HP) and D.hp_factor(780) > D.hp_factor(719) * 2.0, "Gegnerleben wachsen nicht wie geplant")
	# Bosse: einer bei 6 min, zwei bei 9 min, danach jede Minute
	_check(D.bosses_due(359) == 0 and D.bosses_due(360) == 1 and D.bosses_due(546) == 3 and D.bosses_due(720) == 4 and D.bosses_due(841) == 6, "Bosse kommen nicht nach Plan")
	# Medaillen und Sternensplitter (U3)
	_check(D.medals_for(179) == 0 and D.medals_for(180) == 1 and D.medals_for(1200) == 6, "Medaillen falsch")
	var sh := D.shards(626.0, 3)
	_check(int(sh["minutes"]) == 100 and int(sh["bosses"]) == 75 and int(sh["medals"]) == 120 and int(sh["total"]) == 295, "Sternensplitter falsch: %s" % sh)
	# Werkstatt (U4): zusammen 24.500 Splitter
	_check(D.workshop_total() == 24500, "Werkstatt kostet nicht 24.500 Splitter, sondern %d" % D.workshop_total())
	for it in D.WORKSHOP:
		_check((it["prices"] as Array).size() == int(it["max"]), "%s: Preise passen nicht zu den Stufen" % it["id"])
	_check(is_equal_approx(D.effect("schild", 3), 0.09) and is_equal_approx(D.effect("atem", 2), 0.25) and D.effect("karten", 0) == 0.0, "Wirkung der Werkstatt falsch")
	# Endphase: Schaden am Schild wächst erst ab Minute 12, dann ×1,8 je Minute
	_check(D.dmg_factor(600.0) == 1.0 and is_equal_approx(D.dmg_factor(780.0), 1.8) and is_equal_approx(D.dmg_factor(840.0), 3.24), "Schaden in der Endphase falsch")
	Save.surv()["shards"] = 120
	_check(Save.survival_buy("schild") and Save.survival_shop_level("schild") == 1 and Save.survival_shards() == 20, "Kauf in der Werkstatt falsch verbucht")
	_check(not Save.survival_buy("schild") and Save.survival_shop_level("schild") == 1, "Kauf ohne genug Splitter möglich")
	Save.surv()["shop"]["bossjaeger"] = 5
	Save.surv()["shards"] = 99999
	_check(not Save.survival_buy("bossjaeger"), "über die höchste Stufe hinaus gekauft")
	# Freischaltung ab Level 25 gewonnen (U2)
	_check(not Save.survival_unlocked(), "Überleben ohne Level 25 offen")
	Save.data["won_levels"].append("N25")
	_check(Save.survival_unlocked(), "Überleben nach Level 25 nicht offen")
	# Kosten: 2 freie Läufe, danach Kampfzellen (U5)
	_check(Save.survival_free_left() == 2 and Save.survival_pay() and Save.survival_pay() and Save.survival_free_left() == 0, "freie Läufe falsch")
	var free_cells := Save.cells_free()
	_check(Save.survival_pay() and Save.cells_free() == free_cells - MetaData.CELL_COST, "dritter Lauf kostet keine Kampfzellen")
	Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 0, "used": 0}
	_check(not Save.survival_can_start() and not Save.survival_pay(), "Lauf ohne Kampfzellen möglich")
	Save.surv()["runs_date"] = "2000-01-01"
	_check(Save.survival_free_left() == 2, "neuer Tag bringt keine freien Läufe")
	# Lauf werten: Bestzeit, Woche, Splitter
	Save.surv()["shards"] = 0
	var rec := Save.survival_record(400.0, 1)
	_check(bool(rec["new_best"]) and Save.survival_best() == 400.0 and Save.survival_shards() == int(D.shards(400.0, 1)["total"]), "Lauf falsch gewertet")
	var rec2 := Save.survival_record(300.0, 0)
	_check(not bool(rec2["new_best"]) and Save.survival_best() == 400.0, "schlechterer Lauf überschreibt die Bestzeit")
	var board := Save.survival_week_board()
	_check(board.size() == D.GROUP and Save.survival_week_rank() >= 1 and Save.survival_week_rank() <= D.GROUP, "Wochenliste hat nicht 50 Plätze")
	var best := Save.survival_best_board()
	_check(best.size() == D.BEST_LIST + 1, "Bestenliste falsch")
	# Wochenwechsel: Belohnung nach Platz, danach neue Woche
	var now := Time.get_unix_time_from_system()
	var s := Save.surv()
	s["week"] = D.week(now) - 1
	s["week_games"] = 2
	s["week_best"] = 2000.0
	var gems := Save.gems()
	var got := Save.survival_week_check(now)
	_check(not got.is_empty() and Save.gems() == gems + int(D.week_reward(1)[0]), "Wochenbelohnung für Platz 1 fehlt")
	_check(int(s["week"]) == D.week(now) and float(s["week_best"]) == 0.0 and Save.survival_week_check(now).is_empty(), "neue Woche beginnt nicht von vorn")
	_check(D.week_reward(5) == [25, 6, 200] and D.week_reward(40) == [0, 0, 50], "Wochenbelohnung nach Platz falsch")
