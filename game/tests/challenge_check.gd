extends Node
## Prüft den Modus Challenge (ChallengeData, Save.challenge_*, main.start_challenge, ChallengeBoard, ChallengeResult):
##   godot --headless --fixed-fps 60 --path game -- --challengecheck
## Freischalt-Kette, Belohnung nur einmal, Energie, Wellen und Gegnerleben im echten Kampf, kein Fortschritt im
## Abenteuer, Niederlage und „Nochmal“, Blättern in der Liste. Der echte Spielstand bleibt unberührt.
## Ausgabe „CHALLENGECHECK ok“ oder „CHALLENGECHECK FEHLER …“.

const D := preload("res://scripts/challenge_data.gd")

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
	Save.data = Save.default_data()
	Tutorial.enabled = false
	_rules()
	Save.data = Save.default_data()
	await _fight()
	Save.data = saved_data
	Save.test_mode = saved_mode
	print("CHALLENGECHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("CHALLENGECHECK FEHLER: ", msg)


func _open() -> Array:
	var out: Array = []
	for p in range(1, D.PLANETS + 1):
		for t in range(1, 4):
			if Save.challenge_block(p, t) == "":
				out.append("%d-%d" % [p, t])
	return out


func _rules() -> void:
	_check(D.level_of(D.PLANETS) == GameData.LEVEL_COUNT, "Planeten und Level passen nicht zusammen")
	_check(_open() == [] and not Save.challenge_unlocked(), "neuer Spielstand hat offene Kisten")
	Save.data["won_levels"].append("N10")
	_check(_open() == ["1-1"] and Save.challenge_unlocked(), "nach Level 10 ist nicht genau eine Kiste offen")
	var r := Save.challenge_win(1, 1)
	_check(r["first"] and r["new"] == [[1, 2]] and _open() == ["1-1", "1-2"], "einfach öffnet nicht (nur) mittel: %s" % r)
	_check(not Save.challenge_win(1, 1)["first"] and Save.challenge_count() == 1, "Kiste ein zweites Mal gezählt")
	# mittel öffnet schwer und den nächsten Planeten nur, wenn er im Abenteuer geschafft ist
	_check(Save.challenge_win(1, 2)["new"] == [[1, 3]] and not _open().has("2-1"), "nächster Planet ohne Abenteuer offen")
	Save.data["won_levels"].append("N20")
	_check(_open().has("2-1") and Save.challenge_next() == 2, "nächster Planet nach dem Abenteuer nicht offen")
	Save.data["max_level"] = GameData.LEVEL_COUNT
	Save.data["won_levels"].append("N%d" % GameData.LEVEL_COUNT)
	Save.challenge_win(2, 1)
	_check(Save.challenge_win(2, 2)["new"] == [[2, 3], [3, 1]], "mittel öffnet nicht schwer und den nächsten Planeten")
	_check(not _open().has("4-1"), "Kette übersprungen")
	# ganze Kette ohne „schwer“: bis zum letzten Planeten spielbar
	for p in range(3, D.PLANETS + 1):
		_check(Save.challenge_next() == p, "Planet %d ohne „schwer“ nicht erreichbar" % p)
		Save.challenge_win(p, 1)
		Save.challenge_win(p, 2)
	_check(Save.challenge_next() == 0 and Save.challenge_count() == 2 * D.PLANETS, "Ende der Kette falsch")
	# Werte und Belohnungen
	for p in range(1, D.PLANETS + 1):
		var hp := [D.hp(p, 1), D.hp(p, 2), D.hp(p, 3)]
		_check(hp[0] < hp[1] and hp[1] < hp[2] and hp[2] > 1.0, "Planet %d: Gegnerleben steigen nicht: %s" % [p, hp])
		for t in range(1, 4):
			var w := D.rewards(p, t)
			_check(w[0] == ["stars", [3, 6, 9][t - 1]] and int(w[1][1]) > 0 and int(w[2][1]) > 0, "Belohnung falsch: %s" % [w])
		_check(D.boss_name(p) != "" and D.planet_name(p) != "", "Planet %d ohne Namen" % p)


func _purse() -> Dictionary:
	var cards := 0
	for id in Save.data["heroes"]:
		cards += int(Save.data["heroes"][id]["cards"])
	return {"stars": Save.stars(), "gold": Save.gold(), "gems": Save.gems(), "parts": Save.booster_parts(), "cards": cards,
		"max": Save.max_level(), "won": Save.data["won_levels"].size(), "energy": Save.energy()}


## Kiste starten und die Startheldin wählen; der Kampf läuft kurz an
func _go(p: int, t: int) -> void:
	main.start_challenge(p, t)
	_check(main.state == "hero_select" and main.challenge == t and GameData.challenge == t, "Kiste %d-%d startet nicht" % [p, t])
	main._on_hero_picked("dusty")
	for i in 90:
		await get_tree().process_frame
	_check(main.battle.total_waves == int(D.WAVES[t]), "Wellen: %d statt %d" % [main.battle.total_waves, D.WAVES[t]])
	_check(is_equal_approx(main.battle.hp_scale, D.hp(p, t)), "Gegnerleben im Kampf falsch: %s" % main.battle.hp_scale)


func _fight() -> void:
	var m: MainMenu = main.menu
	var waves20 := GameData.waves_in_level(20)
	main.start_challenge(1, 1)
	_check(main.state == "menu", "gesperrte Kiste lässt sich starten")
	Save.data["max_level"] = 25
	Save.data["energy"] = 60
	# Rückenwind aus dem Abenteuer darf hier nicht wirken
	m.challenge_requested.emit(1, 1)
	_check(main.challenge == 1, "Menü startet die Kiste nicht")
	main.show_menu()
	Save.data["energy"] = 60
	for t in range(1, 4):
		var a := _purse()
		await _go(1, t)
		main._on_level_won()
		var b := _purse()
		_check(main._screen is ChallengeResult and bool((main._screen as ChallengeResult).info["first"]), "Ergebnis der Kiste fehlt")
		var want := {}
		for r in D.rewards(1, t):
			want[r[0]] = int(r[1])
		for k in ["stars", "gold", "gems", "parts", "cards"]:
			_check(b[k] - a[k] == int(want.get(k, 0)), "Kiste %d: %s +%d statt +%d" % [t, k, b[k] - a[k], int(want.get(k, 0))])
		_check(b["max"] == a["max"] and b["won"] == a["won"], "Challenge zählt als Abenteuer-Level")
		_check(a["energy"] - b["energy"] == MetaData.ENERGY_COST, "Energie falsch abgezogen")
	# offene Kiste noch einmal: nur Gold
	var c := _purse()
	await _go(1, 1)
	main._on_level_won()
	var d := _purse()
	_check(d["stars"] == c["stars"] and d["cards"] == c["cards"] and d["gold"] > c["gold"], "Wiederholung gibt mehr als Gold")
	# Niederlage, danach „Nochmal“; ein gewöhnliches Level danach hat wieder seine eigenen Wellen
	await _go(2, 1)
	main._on_level_lost()
	var res := main._screen as ChallengeResult
	_check(res != null and not bool(res.info["won"]) and not Save.challenge_done(2, 1), "Niederlage falsch verbucht")
	res.again_pressed.emit()
	_check(main.state == "hero_select" and main.challenge == 1 and main.level == 20, "„Nochmal“ startet nicht dieselbe Kiste")
	main.show_menu()
	_check(GameData.challenge == 0 and GameData.waves_in_level(20) == waves20, "Menü rechnet noch mit den Wellen der Kiste")
	main.start_level(5)
	_check(main.challenge == 0 and is_equal_approx(main.battle.hp_scale, 1.0), "Abenteuer nach der Challenge falsch")
	# Prime: +50 % Gold und Heldenkarten aus demselben Kampf
	main._on_hero_picked("dusty")
	Save.data["prime"] = false
	var ohne: Dictionary = main._grant_rewards(false)
	Save.data["prime"] = true
	var mit: Dictionary = main._grant_rewards(false)
	Save.data["prime"] = false
	_check(absi(int(mit["gold"]) - roundi(int(ohne["gold"]) * 1.5)) <= 1 and int(ohne["gold"]) > 0 and not (ohne["cards"] as Array).is_empty(), "Prime-Gold: %s statt %s" % [mit["gold"], ohne["gold"]])
	for i in (ohne["cards"] as Array).size():
		_check(absi(int(mit["cards"][i]["amount"]) - roundi(int(ohne["cards"][i]["amount"]) * 1.5)) <= 1, "Prime-Heldenkarten falsch")
	print("Prime: Gold ", ohne["gold"], " -> ", mit["gold"], ", Karten ", ohne["cards"], " -> ", mit["cards"])
	main.show_menu()
	# zu wenig Energie: Fenster „Energie“ statt Kampf
	Save.data["energy"] = 0
	Save.data["energy_time"] = Time.get_unix_time_from_system()
	m.open_challenge()
	var board := m._boards[-1] as ChallengeBoard
	board._start(2, 1)
	_check(main.state == "menu" and not m._boards[-1] is ChallengeBoard, "Start ohne Energie")
	m.close_all_boards()
	# Liste: Blättern löst keine Kiste aus
	m.open_challenge()
	board = m._boards[-1] as ChallengeBoard
	board.scroll = 0.0
	await get_tree().process_frame
	var at := board.to_screen(Vector2(78, ChallengeBoard.TOP + 110))
	_mouse(board, at, true)
	var mv := InputEventMouseMotion.new()
	mv.position = at + Vector2(0, -120) * board.s
	board._gui_input(mv)
	_mouse(board, mv.position, false)
	_check(board.scroll > 100.0 and board.picked.is_empty(), "Blättern geht nicht (%.0f, %s)" % [board.scroll, board.picked])
	m.close_all_boards()
	# Zurückpfeil oben links: ein Tipp darauf schließt jeden der drei Bildschirme
	for open_it in [func() -> void: m.open_board("Spielmodi.dc.html"), m.open_challenge, m.open_survival.bind("start")]:
		open_it.call()
		var view := m._boards[-1] as SurvivalView
		var count := m._boards.size()
		await get_tree().process_frame
		await get_tree().process_frame
		var arrow := view.off + Vector2(38, 37) * view.s
		_mouse(view, arrow, true)
		_mouse(view, arrow, false)
		_check(m._boards.size() == count - 1, "Zurückpfeil schließt nicht: " + str(view.get_script().resource_path))
		m.close_all_boards()


func _mouse(b: Control, at: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = at
	b._gui_input(e)
