extends Node
## Prüft das Monats-Event „Zeitlauf“ (TimeRun, Save.run_*, main.start_time_run, TimeRunBoard, TimeResult, TimeReward):
##   godot --headless --fixed-fps 60 --path game -- --zeitlaufcheck
## Freischaltung, Versuche am Tag, Zeitraum, Bestzeiten, Rangliste und Bereiche, gleiche Stärke für alle, Wellen ohne
## Überlappung, Ziel und Niederlage, Zurück in der Heldenauswahl, Belohnung am Ende. Der echte Spielstand bleibt unberührt.
## Ausgabe „ZEITLAUFCHECK ok“ oder „ZEITLAUFCHECK FEHLER …“.

const T := preload("res://scripts/time_run.gd")

var main: Node
var failed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while main.get("state") != "menu" or main.get("menu") == null:
		await get_tree().process_frame
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.no_write = true
	Save.test_mode = false
	Tutorial.enabled = false
	Save.data = Save.default_data()
	var saved_start := T.start
	await _hidden()
	T.start = Save._now() - 86400
	_board()
	_reward()
	Save.data = Save.default_data()
	_tries()
	await _fight()
	await _waves()
	T.start = saved_start
	Save.data = saved_data
	Save.test_mode = saved_mode
	print("ZEITLAUFCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("ZEITLAUFCHECK FEHLER: ", msg)


## Ohne Beginn ist vom Event nichts zu sehen und nichts zu starten; ein geplantes endet nicht in der Woche eines Liga-Finales
func _hidden() -> void:
	if T.planned():
		var off := posmod(T.end() - SpaceLeague.START, 28 * 86400) / 86400
		_check(off >= 7 and off <= 21, "Event endet in derselben Woche wie ein Liga-Finale")
	T.start = 0
	Save.data["won_levels"].append("N10")
	Save.run_state()["games"] = 1
	_check(not T.running(Save._now()) and not Save.run_pay() and not Save.run_reward_ready(), "Event ohne Beginn spielbar oder mit Belohnung")
	main.menu.open_board("Spielmodi.dc.html")
	var modes: ModesBoard = main.menu._boards[-1]
	modes.queue_redraw()
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not modes._hits.is_empty() and not modes.modes().has("zeitlauf") and modes._hits.all(func(h: Array) -> bool: return not (h[1] as Callable).get_bound_arguments().has("zeitlauf")), "Karte des Events trotz Reserve in „Spielmodi“")
	main.menu.close_board(modes)
	Save.data = Save.default_data()


func _board() -> void:
	_check(T.STAGES.size() == 5 and T.LIMIT * 5.0 == 3000.0, "nicht fünf Strecken zu höchstens 10 Minuten")
	_check(not T.running(T.start - 1) and T.running(T.start) and T.running(T.end() - 1) and not T.running(T.end()), "Zeitraum falsch")
	_check(T.left_text(T.end() - 9 * 86400) == L.t("Noch %d Tage") % 9 and T.left_text(T.end() - 60) == L.t("Noch 1 Stunde"), "Restzeit falsch")
	_check(is_equal_approx(T.total({}), 3000.0) and is_equal_approx(T.total({"2": 400.0}), 2800.0), "offene Strecken zählen falsch")
	_check(T.top_of(1, 3) == 1 and T.top_of(5, 100) == 5 and T.top_of(6, 100) == 10 and T.top_of(51, 100) == 100, "Bereiche falsch")
	_check(T.goal(0) == 50 and T.goal(100) == 50 and T.goal(10) == 5 and T.goal(1) == 1, "nächstes Ziel falsch")
	for i in T.REWARDS.size() - 1:
		for k in 3:
			_check(int(T.REWARDS[i]["items"][k]["amount"]) > int(T.REWARDS[i + 1]["items"][k]["amount"]), "Belohnung %d nicht besser als die nächste" % i)
	# Die anderen steigen nach und nach ein und werden nur schneller, nie langsamer
	var before := {}
	for day in [0.5, 3, 10, 20, 27.9]:
		var rows := T.board({}, T.start + int(day * 86400))
		_check(rows.size() >= before.size(), "Tag %s: weniger Teilnehmer als vorher" % day)
		for i in rows.size():
			var e: Dictionary = rows[i]
			_check(int(e["rank"]) == i + 1 and (i == 0 or int(rows[i - 1]["secs"]) <= int(e["secs"])), "Rangliste nicht nach Zeit sortiert")
			_check(float(e["secs"]) <= float(before.get(e["name"], 9e9)) + 0.01, "%s ist langsamer geworden" % e["name"])
			before[e["name"]] = e["secs"]
			var done := int(e["done"])
			_check(done >= 1 and done <= 5 and float(e["secs"]) > T.LIMIT * (5 - done), "%s: Zahl der Strecken passt nicht zur Zeit" % e["name"])
	_check(before.size() > 300, "am Ende nur %d Teilnehmer" % before.size())
	# Gleichstand: Wer es zuerst geschafft hat, steht oben
	var some: Dictionary = T.board({}, T.end() - 1)[50]
	for late in [true, false]:
		var me := {"name": "DU", "hero": "dusty", "secs": some["secs"], "at": int(some["at"]) + (1 if late else -1), "me": true}
		var rows := T.board(me, T.end() - 1)
		var mine := 0
		var other := 0
		for e in rows:
			if e["me"]:
				mine = e["rank"]
			elif e["name"] == some["name"]:
				other = e["rank"]
		_check((mine > other) == late, "Gleichstand falsch: %d gegen %d" % [mine, other])


func _reward() -> void:
	var s := Save.run_state()
	_check(not Save.run_reward_ready(T.end() + 5), "Belohnung ohne Teilnahme")
	s["games"] = 1
	_check(not Save.run_reward_ready(T.end() - 5) and Save.run_reward_ready(T.end() + 5), "Belohnung zur falschen Zeit")
	var gems := Save.gems()
	Save.run_claim(T.end() + 5)   # mitgemacht, aber nie im Ziel
	_check(Save.gems() - gems == int(T.reward(100)["items"][0]["amount"]) and Save.event_badges().is_empty(), "Belohnung fürs Mitmachen falsch")
	_check(Save.run_claim(T.end() + 5).is_empty(), "Belohnung zweimal abgeholt")
	s["claimed"] = false
	s["at"] = T.start + 5
	for i in 5:
		s["best"][str(i + 1)] = 60.0
	gems = Save.gems()
	Save.run_claim(T.end() + 5)
	_check(Save.gems() - gems == 100 and Save.event_badges() == [["zeitlauf", 1]], "Belohnung für Platz 1 falsch: %s" % [Save.event_badges()])


func _tries() -> void:
	_check(not Save.run_unlocked() and not Save.run_pay(), "vor Level 10 spielbar")
	Save.data["won_levels"].append("N10")
	var energy := Save.energy()
	for i in T.TRIES:
		_check(Save.run_tries_left() == T.TRIES - i and Save.run_pay(), "Versuch %d fehlt" % (i + 1))
	_check(Save.run_tries_left() == 0 and not Save.run_pay() and Save.energy() == energy, "mehr als drei Versuche oder Energie verbraucht")
	Save.run_state()["date"] = "2000-01-01"
	_check(Save.run_tries_left() == T.TRIES, "am nächsten Tag keine neuen Versuche")
	var a := Save.run_record(1, 400.0, false)
	_check(not a["better"] and Save.run_place()["rank"] == 0, "Niederlage bekommt eine Zeit")
	Save.run_record(1, 400.0, true)
	Save.run_record(1, 450.0, true)
	var b := Save.run_record(1, 390.0, true)
	_check(b["better"] and is_equal_approx(b["old"], 400.0) and is_equal_approx(b["total"], 390.0 + 4 * T.LIMIT) and Save.run_place()["rank"] > 0, "Bestzeit falsch: %s" % b)


## Stärke, die im Kampf ankommt
func _power() -> Array:
	var bt: Node = main.battle
	return [bt.hero_damage["dusty"], bt.fence_max, main.bonus.duplicate(), Save.skill_level("dusty", "special"), Save.booster_level("medipack"), main._boosters.duplicate()]


func _fight() -> void:
	# Anfänger und weit ausgebauter Spielstand mit Prime kämpfen gleich stark
	var power := []
	var waves5 := GameData.waves_in_level(5)
	for rich in [false, true]:
		Save.data = Save.default_data()
		Save.data["won_levels"].append("N10")
		if rich:
			Save.data["max_level"] = 120
			Save.data["prime"] = true
			for id in Save.data["heroes"]:
				Save.data["heroes"][id]["level"] = 40
			for d in BaseData.BUILDINGS:
				Save.data["base"][d["id"]] = {"level": 5, "stock": 0, "time": 0}
		var tries := Save.run_tries_left()
		main.menu.time_run_requested.emit(3)
		_check(main.state == "hero_select" and main.time_run == 3 and GameData.time_run == 3, "Strecke startet nicht")
		_check(Save.run_tries_left() == tries - 1, "Versuch nicht abgezogen")
		main._on_pick_back()
		_check(main.state == "menu" and Save.run_tries_left() == tries and GameData.time_run == 0, "Zurück gibt den Versuch nicht wieder")
		main.start_time_run(3)
		main._on_hero_picked("dusty")
		for i in 60:
			await get_tree().process_frame
		_check(main.battle.total_waves == T.WAVES and is_equal_approx(main.battle.hp_scale, 1.0), "Wellen oder Rückenwind falsch")
		_check(not main.mix.videos, "Videos im Zeitlauf")
		power.append(_power())
		var gold := Save.gold()
		var maxl := Save.max_level()
		main._on_level_won()
		_check(main._screen is TimeResult and bool((main._screen as TimeResult).info["better"]), "Ergebnis fehlt")
		_check(Save.gold() > gold and Save.max_level() == maxl and Save.run_state()["best"].has("3"), "Sieg falsch verbucht")
	_check(power[0] == power[1], "Stärke nicht für alle gleich:\n%s\n%s" % power)
	(main._screen as TimeResult).again_pressed.emit()
	_check(main.state == "hero_select" and main.time_run == 3, "„Nochmal“ startet nicht dieselbe Strecke")
	main._on_hero_picked("dusty")
	main._on_level_lost()
	_check(main._screen is TimeResult and not bool((main._screen as TimeResult).info["won"]), "Niederlage ohne Ergebnis")
	Save.run_state()["tries"] = T.TRIES
	(main._screen as TimeResult).again_pressed.emit()
	_check(main.state == "menu" and main.menu._boards[-1] is TimeRunBoard, "ohne Versuch nicht zurück in der Übersicht")
	main.show_menu()
	main.start_level(5)
	_check(main.time_run == 0 and GameData.time_run == 0 and GameData.waves_in_level(5) == waves5, "Abenteuer rechnet noch mit dem Zeitlauf")
	main.show_menu()


## Die nächste Welle kommt erst, wenn kein Gegner mehr da ist, dann aber sofort
func _waves() -> void:
	Save.data = Save.default_data()
	Save.data["won_levels"].append("N10")
	main.start_time_run(1)
	main._on_hero_picked("dusty")
	var b: Node = main.battle
	var early := [0]
	var seen := [0]
	b.wave_started.connect(func(w: int, _n: int) -> void:
		seen[0] = w
		if w > 1 and not b.enemies.is_empty():
			early[0] += 1)
	for i in 6000:
		await get_tree().process_frame
		if main.state == "cards":
			main._on_card_picked(main._auto_choose(main._roll_cards(3)))
		if seen[0] >= 4 or main.state == "result":
			break
		if i % 40 == 0:   # Gegner wegräumen, damit es schnell geht
			for e in b.enemies.duplicate():
				e.take_damage(1e9)
	_check(seen[0] >= 4 and early[0] == 0, "Wellen: bis %d gekommen, %d zu früh" % [seen[0], early[0]])
	main.show_menu()
