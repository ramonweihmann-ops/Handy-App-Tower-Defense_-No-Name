extends Node
## Prüft die Weltraumschlacht (SpaceData, SpaceSim, Save.space_*, SpaceBattle):
##   godot --headless --fixed-fps 60 --path game -- --raumcheck
## Freischaltung, freie Läufe und Kampfzellen, Arena-Wechsel, Kometen und Ligen, Kartenangebot, zweiter und dritter Held,
## Boss, Aufgeben; danach ein ganzer Lauf über die Oberfläche mit Karten, Lenkkreis, Pause und Ergebnis.
## Der echte Spielstand bleibt unberührt. Ausgabe „RAUMCHECK ok“ oder „RAUMCHECK FEHLER …“.

var main: Node
var failed := false


func _ready() -> void:
	Save.no_write = true
	Save.data = Save.default_data()
	Save.test_mode = false
	_rules()
	_sim()
	await _bosses()
	await _screen()
	print("RAUMCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("RAUMCHECK FEHLER: ", msg)


func _rules() -> void:
	var D := SpaceData
	_check(not Save.space_unlocked(), "ohne Level 30 offen")
	Save.data["won_levels"].append("N30")
	_check(Save.space_unlocked(), "nach Level 30 nicht offen")
	# zwei freie Läufe, danach Kampfzellen; nie zweimal dieselbe Arena hintereinander
	_check(Save.space_free_left() == 2, "nicht zwei freie Läufe")
	var last := ""
	for i in 2:
		var a := Save.space_start("iska", "mittel")
		_check(a in D.ARENAS and a != last, "Arena %s nach %s" % [a, last])
		last = a
	# auch der Boss wechselt, jede Stufe hat ihre eigenen drei
	var seen := {}
	for tier in D.TIERS:
		_check((D.TIER[tier]["bosses"] as Array).size() == 3, "%s hat nicht drei Bosse" % tier)
		var before := ""
		for i in 12:
			Save.test_mode = true
			Save.space_start("iska", tier)
			Save.test_mode = false
			var b := Save.space_boss(tier)
			_check(b != before and b in D.TIER[tier]["bosses"], "Boss %s nach %s auf %s" % [b, before, tier])
			before = b
			seen[b] = tier
	_check(seen.size() == D.BOSSES.size(), "nicht jeder Boss kommt vor")
	last = str(Save.space()["arena"])
	var cells := Save.cells_free()
	_check(Save.space_free_left() == 0 and Save.space_start("iska", "mittel") != "" and Save.cells_free() == cells - MetaData.CELL_COST, "dritter Lauf kostet keine Kampfzellen")
	_check(str(Save.space()["hero"]) == "iska" and str(Save.space()["tier"]) == "mittel", "Wahl nicht gemerkt")
	Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 0, "used": 0}
	_check(not Save.space_can_start() and Save.space_start("iska", "mittel") == "", "Lauf ohne Kampfzellen möglich")
	Save.space()["runs_date"] = "2000-01-01"
	_check(Save.space_free_left() == 2, "neuer Tag bringt keine freien Läufe")
	# Kometen
	_check(D.comets_for("einfach", 290.0, true) == 20 and D.comets_for("mittel", 290.0, true) == 40 and D.comets_for("schwer", 290.0, true) == 60, "Kometen für den Sieg falsch")
	_check(D.comets_for("schwer", 200.0, false) == 15 and D.comets_for("schwer", 150.0, false) == 0 and D.comets_for("schwer", 100.0, false) == -10, "Kometen nach einer Niederlage falsch")
	_check(D.comets_after(4, "einfach", 60.0, false) == 0, "Kometen unter null")
	_check(D.comets_after(490, "einfach", 290.0, true) == 500 and D.comets_after(800, "einfach", 290.0, true) == 800, "Einfach zählt über Silber hinaus")
	_check(D.comets_after(1390, "mittel", 290.0, true) == 1400 and D.comets_after(2900, "schwer", 290.0, true) == 2960, "Grenze für Mittel oder Schwer falsch")
	_check(D.comets_after(800, "einfach", 60.0, false) == 790, "Niederlage auf Einfach zieht oben nichts ab")
	var froms := [0, 200, 500, 900, 1400, 2000, 2800]
	for i in froms.size():
		_check(D.league(froms[i]) == i and (i == 0 or D.league(froms[i] - 1) == i - 1), "Liga ab %d falsch" % froms[i])
	Save.space()["comets"] = 185
	var rec := Save.space_record("mittel", 281.0, true)
	_check(int(rec["before"]) == 185 and int(Save.space()["comets"]) == 225 and int(Save.space()["wins"]) == 1, "Lauf falsch gewertet")
	for id in D.LEAGUES:
		_check(ResourceLoader.exists("res://ui/liga/liga_%s.webp" % id["id"]), "Liga-Bild fehlt: %s" % id["id"])


func _sim() -> void:
	for hero in SpaceData.HERO_ORDER:
		var sim := SpaceSim.new(hero, "einfach", SpaceData.ARENAS[0], 7)
		var l := sim.roll_cards()
		var keys := {}
		for c in l:
			keys["%s|%s" % [c["hero"], c["key"]]] = true
		_check(l.size() == 3 and keys.size() == 3, "%s: nicht drei verschiedene Karten" % hero)
		var o := sim.join_options()
		_check(o.size() == 3 and not hero in o, "%s: falsche Auswahl für den zweiten Helden" % hero)
		sim.join(o[0])
		_check(sim.team.size() == 2 and sim.join_options().size() == 2, "%s: zweiter Held nicht dabei" % hero)
	# alle Karten bis zum Ende nehmen: jede hat Text und Bild, keine geht über ihre letzte Stufe
	var sim := SpaceSim.new("dusty", "mittel", "lava", 3)
	sim.join("iska")
	sim.join("volta")
	var view := SpaceCards.new([], "", "")
	for i in 120:
		var l := sim.roll_cards()
		if l.is_empty():
			break
		for c in l:
			var f := view.face(c)
			_check(str(f["text"]) != "" and str(f["title"]) != "" and ResourceLoader.exists(str(f["image"])), "Karte %s unvollständig" % c["key"])
			_check(int(f["stars"]) < int(f["max"]) or f.get("once", false), "Karte %s über die letzte Stufe" % c["key"])
		sim.take_card(l[i % l.size()])
	view.free()
	# ohne Lenken endet der Lauf von selbst, Aufgeben sofort
	var quiet := SpaceSim.new("volta", "schwer", "frost", 5)
	quiet.open_with_mobs()
	while not quiet.over and quiet.t < 400.0:
		if quiet.t > 1.0 and quiet.hp < 0.0:
			break
		quiet.step(1.0 / 30.0)
	_check(quiet.over and not quiet.won, "Stehenbleiben auf Schwer überlebt")
	var q := SpaceSim.new("volta", "schwer", "frost", 5)
	var said := [0]
	q.ended.connect(func(won: bool) -> void: said[0] = 1 if won else -1)
	q.give_up()
	_check(q.over and said[0] == -1, "Aufgeben beendet den Lauf nicht")


## Jeder Boss kämpft eine Weile im echten Spielfeld: alle Angriffe laufen, alles wird gezeichnet, er lässt sich besiegen
func _bosses() -> void:
	for tier in SpaceData.TIERS:
		for id in SpaceData.TIER[tier]["bosses"]:
			var data: Dictionary = SpaceData.BOSSES[id]
			_check(ResourceLoader.exists("res://models/enemies_v2/%s.glb" % data["model"]), "%s: Modell fehlt" % id)
			var sim := SpaceSim.new("dusty", tier, "neon", 11)
			sim.boss_id = id
			sim.auto = true
			sim.max_hp = 1e9
			sim.hp = 1e9
			sim.t = SpaceData.END
			var field := SpaceField.new(false, true)
			add_child(field)
			field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			field.show_sim(sim)
			sim.step(1.0 / 30.0)
			_check(sim.boss != null and sim.boss_name() == str(data["name"]), "%s kommt nicht" % id)
			sim.boss.max_hp = 1e9
			var hurt := false
			var left := {}
			for i in 900:
				# erste Hälfte ruhig, zweite Hälfte gereizt
				sim.boss.hp = 1e9 if i < 450 else 4e8
				if i % 30 == 0 or sim.boss.hidden:
					field.frame(1.0 / 30.0)
					if i % 90 == 0:
						await get_tree().process_frame
				var hp := sim.boss.hp
				if sim.boss.hidden:
					sim._blast(sim.boss.pos, 60, 50, sim.chief(), Color.WHITE)
					_check(sim.boss.hp == hp, "%s wird getroffen, während er verschwunden ist" % id)
				sim.step(1.0 / 30.0)
				hurt = hurt or sim.hp < 1e9
				for k in [["pool", not sim.pools.is_empty()], ["block", not sim.blocks.is_empty()], ["weg", sim.boss.hidden], ["hoch", sim.boss.lift > 20.0], ["bahn", sim.warns.any(func(w: SpaceSim.Warn) -> bool: return w.lane)]]:
					if k[1]:
						left[k[0]] = true
				_check(sim.edge(sim.boss.pos) < 1.05 and sim.edge(sim.chief().pos) < 1.05, "%s: jemand steht außerhalb der Arena" % id)
			_check(sim.boss.act_nr >= 6, "%s greift nur %d-mal an" % [id, sim.boss.act_nr])
			var want: Array = {"kroete": ["pool", "hoch"], "schlund": ["bahn"], "magma": ["pool"], "donner": ["bahn"], "kristall": ["block"], "schatten": ["weg"]}.get(id, [])
			for w in want:
				_check(left.has(w), "%s: Angriff fehlt (%s)" % [id, w])
			sim.boss.hidden = false
			sim.boss.hp = 1.0
			for i in 3000:
				if sim.over:
					break
				sim.step(1.0 / 30.0)
			_check(sim.over and sim.won, "%s lässt sich nicht besiegen" % id)
			field.queue_free()
	# Schneeball bremst, ein Kristall versperrt den Weg
	var q := SpaceSim.new("iska", "einfach", "frost", 2)
	q.steer = Vector2.RIGHT
	q.step(0.1)
	var free := q.chief().pos.x
	q.slow = 2.0
	q.step(0.1)
	_check(q.chief().pos.x - free < free * 0.7, "Schneeball bremst nicht")
	q.slow = 0.0
	var b := SpaceSim.Block.new()
	b.pos = q.chief().pos + Vector2(60, 0)
	q.blocks.append(b)
	for i in 30:
		q.step(1.0 / 30.0)
	_check(q.chief().pos.x < b.pos.x - 20.0, "Held läuft durch den Kristall")


func _screen() -> void:
	while main.get("state") != "menu" or main.get("menu") == null:
		await get_tree().process_frame
	var m: MainMenu = main.menu
	Save.data["won_levels"].append("N30")
	Save.space()["runs_date"] = "2000-01-01"
	m.open_space("wahl")
	var b := m._boards[-1] as SpaceBoard
	b.hero = "brocken"
	b.tier = "einfach"
	await get_tree().process_frame
	b._go()
	await get_tree().process_frame
	var run: SpaceBattle = main.space
	_check(run != null and main.get("state") == "space" and not m.visible and run.sim.chief().id == "brocken", "Lauf startet nicht")
	if run == null:
		return
	# Lenkkreis: bleibt liegen, wo der Finger aufgesetzt hat
	var at := run.size * Vector2(0.5, 0.75)
	run._touch(0, at, true)
	run._drag(0, at + Vector2(300, 0))
	_check(run.hud.stick == at and run.hud.pull.is_equal_approx(Vector2.RIGHT), "Lenkkreis wandert oder lenkt falsch")
	var x0 := run.sim.chief().pos.x
	for i in 30:
		await get_tree().process_frame
	_check(run.sim.chief().pos.x > x0 + 30.0, "Held läuft nicht dem Finger nach")
	run._touch(0, at, false)
	_check(run.hud.stick == Vector2.INF and run.hud.pull == Vector2.ZERO, "Loslassen hält nicht an")
	# Pause hält alles an
	run.pause()
	var t0 := run.sim.t
	for i in 10:
		await get_tree().process_frame
	_check(run.window is PauseWindow and run.sim.t == t0, "Pause hält nicht an")
	(run.window as PauseWindow).chosen.emit("weiter")
	_check(run.window == null and not run.halt, "Weiter geht nicht weiter")
	# ganzer Lauf: die Automatik lenkt, Karten und Helden kommen über die Fenster
	run.sim.max_hp = 100000.0
	run.sim.hp = 100000.0
	var cards := 0
	var joins := 0
	for i in 40000:
		if run.window is SpaceCards:
			var w := run.window as SpaceCards
			if (w.cards[0] as Dictionary).has("join"):
				joins += 1
			else:
				cards += 1
			w.picked.emit(w.cards[0])
			continue
		if run.sim.over:
			break
		run.sim.steer = Vector2.RIGHT.rotated(run.sim.t * 0.9)
		run.sim.step(1.0 / 30.0)
	_check(joins == 2 and run.sim.team.size() == 3, "nicht zwei Helden dazugeholt (%d)" % joins)
	_check(cards >= 5, "zu wenige Karten im Lauf (%d)" % cards)
	_check(run.sim.over and run.sim.won, "Boss nicht besiegt")
	var before := int(Save.space()["comets"])
	for i in 200:
		await get_tree().process_frame
		if run.window is SpaceResult:
			break
	_check(run.window is SpaceResult and int(Save.space()["comets"]) == before + 20, "Ergebnis oder Kometen fehlen")
	if run.window is SpaceResult:
		(run.window as SpaceResult).done.emit("liga")
	await get_tree().process_frame
	await get_tree().process_frame
	_check(main.get("state") == "menu" and m.visible and (m._boards[-1] as SpaceBoard).view == "liga" and not get_viewport().disable_3d, "nach dem Ergebnis nicht in der Liga")
