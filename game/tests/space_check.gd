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
	_season()
	_sim()
	_owned()
	_feet()
	_special()
	await _arms()
	await _bosses()
	await _screen()
	await _windows()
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
		for i in 40:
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
	_check(D.comets_after(800, "einfach", 60.0, false) == 800, "Einfach kostet in Gold noch Kometen")
	# ab Diamant zählt für die Niederlage nur noch die Liga, egal wie lange der Lauf ging
	for e in [[600, 590], [1000, 1000], [1500, 1485], [2100, 2075], [2800, 2765], [3100, 3055], [3400, 3345]]:
		_check(D.comets_after(e[0], "schwer", 60.0, false) == e[1], "Niederlage bei %d Kometen: %d" % [e[0], D.comets_after(e[0], "schwer", 60.0, false)])
	_check(D.comets_after(1500, "schwer", 235.0, false) == 1485 and D.comets_after(1500, "mittel", 60.0, false) == 1500, "Niederlage in Kristall falsch")
	var froms := [0, 200, 500, 900, 1400, 2000, 2800]
	for i in froms.size():
		_check(D.league(froms[i]) == i and (i == 0 or D.league(froms[i] - 1) == i - 1), "Liga ab %d falsch" % froms[i])
	Save.space()["comets"] = 185
	var rec := Save.space_record("mittel", 281.0, true)
	_check(int(rec["before"]) == 185 and int(Save.space()["comets"]) == 225 and int(Save.space()["wins"]) == 1, "Lauf falsch gewertet")
	for id in D.LEAGUES:
		_check(ResourceLoader.exists("res://ui/liga/liga_%s.webp" % id["id"]), "Liga-Bild fehlt: %s" % id["id"])


## Saison der Kometen-Liga: Umstellung alter Spielstände, Rangliste mit Gleichstand, Finale, Neustart, Abzeichen
func _season() -> void:
	var keep: Dictionary = Save.data["space"]
	var t1: int = SpaceLeague.START + 86400 * 10
	_check(SpaceLeague.season(SpaceLeague.START - 5000) == 1 and SpaceLeague.season(t1) == 1 and SpaceLeague.season(SpaceLeague.ends(1)) == 2, "Saison falsch gezählt")
	_check(SpaceLeague.left_text(t1) == "Finale in 18 Tagen" and SpaceLeague.left_text(SpaceLeague.ends(1) - 3600) == "Finale in 1 Stunde", "Zeit bis zum Finale falsch")
	# Spielstand von vor den Saisons: Stand auf null, alte Liga als Abzeichen, einmal der Hinweis
	Save.data["space"] = {"comets": 950, "games": 12, "wins": 5}
	Save.space_season_check(t1)
	var s := Save.space()
	_check(int(s["comets"]) == 0 and s["notice"] and s["badges"] == [[0, 3]] and int(s["best_league"]) == 3 and (s["finale"] as Dictionary).is_empty(), "alter Spielstand falsch umgestellt")
	# neuer Spieler: kein Hinweis
	Save.data["space"] = {}
	Save.space_season_check(t1)
	_check(not Save.space()["notice"] and (Save.space()["badges"] as Array).is_empty(), "Hinweis für neue Spieler")
	# Gleichstand: besserer Sieg, dann wer zuerst da war
	var a := {"comets": 100, "win": {"tier": 2, "secs": 280.0}, "at": 50, "me": false}
	var b := {"comets": 100, "win": {"tier": 1, "secs": 250.0}, "at": 10, "me": true}
	_check(SpaceLeague._before(a, b) and not SpaceLeague._before(b, a), "höhere Schwierigkeit zählt nicht mehr")
	b["win"] = {"tier": 2, "secs": 270.0}
	_check(SpaceLeague._before(b, a), "kürzere Zeit zählt nicht mehr")
	b["win"] = a["win"]
	_check(SpaceLeague._before(b, a) and not SpaceLeague._before(a, b), "wer zuerst da war, steht nicht vorn")
	# Rangliste: nur die eigene Liga, richtig sortiert, der Spieler immer im Ausschnitt
	for day in [1, 4, 14, 27]:
		var sizes := []
		for c in [0, 300, 700, 1000, 1500, 2200, 2900]:
			s = Save.space()
			s["comets"] = c
			var rows := Save.space_board(SpaceLeague.START + day * 86400)
			sizes.append(rows.size())
			var ok := true
			for i in rows.size():
				ok = ok and int(rows[i]["rank"]) == i + 1 and SpaceData.league(int(rows[i]["comets"])) == SpaceData.league(c)
				ok = ok and (i == 0 or int(rows[i - 1]["comets"]) >= int(rows[i]["comets"]))
			_check(ok, "Rangliste an Tag %d bei %d Kometen falsch" % [day, c])
			var shown := SpaceLeague.window(rows)
			_check(shown.size() <= 6 and shown.filter(func(e: Dictionary) -> bool: return not e.is_empty() and e["me"]).size() == 1, "Spieler fehlt im Ausschnitt")
		print("Rangliste Tag ", day, ": Kommandanten je Liga ", sizes)
	# Lauf, der mitten im Kampf geschlossen wurde: kostet ab Kristall wie Aufgeben, darunter nichts
	s["comets"] = 1500
	s["open"] = "schwer"
	_check(Save.space_aborted() == 15 and int(s["comets"]) == 1485 and Save.space_aborted() == 0, "abgebrochener Lauf in Kristall falsch")
	s["comets"] = 700
	s["open"] = "schwer"
	_check(Save.space_aborted() == 0 and int(s["comets"]) == 700, "abgebrochener Lauf in Gold kostet etwas")
	# Finale: die höchste Liga der Saison zählt, abholen geht einmal
	s.merge({"comets": 1385, "season_games": 20, "season_best": 4, "win": {"tier": 2, "secs": 270.0}}, true)
	var t2: int = SpaceLeague.ends(1) + 100
	Save.space_season_check(t2)
	var f: Dictionary = s["finale"]
	_check(int(f["season"]) == 1 and int(f["league"]) == 4 and int(f["comets"]) == 1385 and int(f["rank"]) >= 1, "Finale falsch: %s" % f)
	_check(int(s["comets"]) == 0 and int(s["season_games"]) == 0 and (s["win"] as Dictionary).is_empty() and s["badges"] == [[1, 4]] and int(s["best_league"]) == 4, "Neustart der Saison falsch")
	var gems := int(Save.data["gems"])
	_check(Save.space_claim().size() == 3 and int(Save.data["gems"]) == gems + 55 and Save.space_claim().is_empty(), "Belohnung im Finale falsch")
	# nicht gespielt: kein Finale, kein Abzeichen
	Save.space_season_check(SpaceLeague.ends(2) + 100)
	_check((s["finale"] as Dictionary).is_empty() and (s["badges"] as Array).size() == 1, "Finale ohne einen Lauf")
	Save.data["space"] = keep


func _sim() -> void:
	for hero in SpaceData.HERO_ORDER:
		var sim := SpaceSim.new(hero, "einfach", SpaceData.ARENAS[0], 7)
		var base: bool = hero in SpaceData.HERO_BASE
		var l := sim.roll_cards()
		var keys := {}
		for c in l:
			keys["%s|%s" % [c["hero"], c["key"]]] = true
		_check(l.size() == 3 and keys.size() == 3, "%s: nicht drei verschiedene Karten" % hero)
		var o := sim.join_options()
		_check(o.size() == 3 and not hero in o, "%s: falsche Auswahl für den zweiten Helden" % hero)
		sim.join(o[0])
		_check(sim.team.size() == 2 and sim.join_options().size() == (2 if base else 3), "%s: zweiter Held nicht dabei" % hero)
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
	# Magnet: Die Prozentzahl auf der Karte ist genau die größere Reichweite
	for lvl in [1, 2, 3]:
		var plus: int = lvl * 60
		_check(("%d %%" % plus) in SpaceData.card_text("magnet", lvl), "Magnet Stufe %d: falsche Zahl auf der Karte" % lvl)
		for off in [-1.0, 1.0]:
			var m := SpaceSim.new("dusty", "einfach", "lava", 9)
			m.move["magnet"] = lvl
			var g := SpaceSim.Gem.new()
			g.pos = m.team[0].pos + Vector2(78.0 * (1.0 + plus / 100.0) + off, 0)
			m.gems.assign([g])
			m._collect(m.team[0], 0.001)
			_check(g.pulled == (off < 0.0), "Magnet Stufe %d: Reichweite passt nicht zur Karte" % lvl)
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


## Helden zum Freischalten gibt es nur für den, der sie hat: bei der Heldenwahl und beim zweiten und dritten Helden
func _owned() -> void:
	var free := SpaceData.HERO_ORDER.filter(Save.space_hero)
	_check(free == SpaceData.HERO_BASE, "ohne Freischalten nicht genau die vier vom Anfang wählbar: %s" % [free])
	Save.data["unlocked"].append("lilli")
	_check(Save.space_hero("lilli") and not Save.space_hero("fuenkchen"), "freigeschalteter Held fehlt oder fremder dabei")
	for i in 60:
		var sim := SpaceSim.new("dusty", "einfach", SpaceData.ARENAS[0], i)
		sim.owned = SpaceData.HERO_ORDER.filter(Save.space_hero)
		var o := sim.join_options()
		_check(o.size() == 3 and "lilli" in o and not "dusty" in o and o.all(Save.space_hero), "Auswahl enthält fremde Helden oder den eigenen nicht: %s" % [o])
		sim = SpaceSim.new("dusty", "einfach", SpaceData.ARENAS[0], i)
		sim.owned = SpaceData.HERO_ORDER
		o = sim.join_options()
		_check(o.size() == 3 and o.any(func(id: String) -> bool: return not id in SpaceData.HERO_BASE), "keiner der freigeschalteten Helden zur Wahl")
	Save.data["unlocked"].erase("lilli")


## Jeder Held zum Freischalten kämpft mit allen Karten auf der letzten Stufe im echten Spielfeld, auch als Gruppe
func _arms() -> void:
	var view := SpaceCards.new([], "", "")
	for hero in SpaceData.HERO_ORDER:
		var data: Dictionary = SpaceData.HEROES[hero]
		_check(str(data["text"]) != "" and ResourceLoader.exists("res://ui/heroes2d/%s.png" % hero), "%s: Beschreibung oder Bild fehlt" % hero)
		if hero in SpaceData.HERO_BASE:
			continue
		var sim := SpaceSim.new(hero, "mittel", "neon", 21)
		sim.max_hp = 1e9
		sim.hp = 1e9
		sim.demo = true
		sim.t = 170.0
		var h := sim.chief()
		for key in data["cards"]:
			for lvl in int(data["cards"][key][1]):
				var f := view.face({"cat": "champion", "key": key, "hero": hero, "lvl": lvl})
				_check(str(f["text"]) != "" and not "%s" in str(f["text"]) and not "%d" in str(f["text"]) and not "%%" in str(f["text"]) and ResourceLoader.exists(str(f["image"])), "%s: Karte %s Stufe %d unvollständig" % [hero, key, lvl + 1])
			h.lv[key] = int(data["cards"][key][1])
		var field := SpaceField.new(false, true)
		add_child(field)
		field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		field.show_sim(sim)
		sim.steer = Vector2.RIGHT * 0.4
		var used := false
		for i in 900:
			if i == 300:
				h.ult_cd = 0.0
				used = sim.use_ult(h)
			sim.step(1.0 / 30.0)
			if i % 3 == 0:
				field.frame(1.0 / 10.0)
			if i % 90 == 0:
				await get_tree().process_frame
		_check(sim.kills > 20 and h.shots > 20, "%s besiegt nur %d Monster" % [hero, sim.kills])
		_check(used, "%s: Superfähigkeit löst nicht aus" % hero)
		var r: SpaceRunner = field.figures.runners[hero]
		_check(absf(r._twist) <= SpaceRunner.TWIST + 0.01, "%s verdreht den Oberkörper" % hero)
		field.queue_free()
	view.free()


## Jeder Boss kämpft eine Weile im echten Spielfeld: alle Angriffe laufen, alles wird gezeichnet, er lässt sich besiegen
## Jeder Held setzt beim Laufen wirklich die Füße: Sie wandern vor und zurück, heben ab und wechseln sich ab
## (Rückmeldung 26.12.2026: Fünkchens Pfoten bewegten sich nicht, nur der Körper hüpfte)
func _feet() -> void:
	for id in SpaceData.HERO_ORDER:
		var r := SpaceRunner.new()
		add_child(r)
		r.setup(id, "res://models/%s.glb" % Models.HEROES[id]["file"])
		var n := r.feet().size()
		_check(n == (4 if id == "fuenkchen" else 2), "%s: %d Füße" % [id, n])
		for back in [false, true]:
			var lo := []
			var hi := []
			var top := []
			for i in 120:
				r.move(1.0 / 60.0, Vector2(0, 0.062), Vector2(0, -1 if back else 1))
				if i < 40:
					continue
				var f := r.feet()
				for k in f.size():
					if lo.size() <= k:
						lo.append(f[k])
						hi.append(f[k])
					lo[k] = (lo[k] as Vector3).min(f[k])
					hi[k] = (hi[k] as Vector3).max(f[k])
			for k in lo.size():
				var way: Vector3 = hi[k] - lo[k]
				_check(way.z > 0.3 and way.y > 0.12, "%s: Fuß %d bewegt sich nicht (%s)" % [id, k, way])
		r.queue_free()


## Giftpfeilschütze und Kometling: Zeitpunkt, Höchstzahl, Abstand, Vorwarnung, Ausweichen, Schaden
func _special() -> void:
	var alone := func(kind: String, at: Vector2) -> SpaceSim:
		var s := SpaceSim.new("dusty", "mittel", "neon", 5)
		s.t = 150.0
		s.max_hp = 1e6
		s.hp = 1e6
		s._spawn = 1e9
		s.mobs.clear()
		var m := s._mob(kind, at)
		m.hp = 1e9
		m.wait = 0.5
		return s
	for kind in ["schuetze", "komet"]:
		var from := float(SpaceData.MOBS[kind]["from"])
		var most := int(SpaceData.MOBS[kind]["most"])
		var s := SpaceSim.new("dusty", "mittel", "neon", 5)
		s.t = from - 1.0
		for i in 300:
			_check(s._pick_kind() != kind, "%s kommt zu früh" % kind)
		s.t = from + 1.0
		var came := 0
		for i in 300:
			var k := s._pick_kind()
			if k == kind:
				came += 1
				s._mob(k, Vector2(300, 0))
		_check(came == most, "%s: %d gleichzeitig statt %d" % [kind, came, most])
		# steht der Held still, trifft der Angriff mit dem Schaden des Monsters (ohne den Boss-Zuschlag)
		s = alone.call(kind, Vector2(210, 0))
		var mob: SpaceSim.Mob = s.mobs[0]
		var want := float(SpaceData.ARROW["dmg"] if kind == "schuetze" else mob.dmg) * float(s.d["dmg"]) * float(SpaceData.plan(150.0)["dmg"]) * SpaceData.DMG_TUNE
		var warned := 0.0
		var fast := 0.0
		var near := 1e9
		for i in 180:
			var was := mob.pos
			s.step(1.0 / 30.0)
			if mob.warn:
				_check(mob.pos.distance_to(was) < 1.0, "Kometling rast vor dem Ende der Warnung los")
				warned += 1.0 / 30.0
			fast = maxf(fast, mob.pos.distance_to(was) * 30.0)
			near = minf(near, mob.pos.distance_to(s.chief().pos))
			if s.hp < 1e6:
				break
		_check(absf(1e6 - s.hp - want) < want * 0.1, "%s: Schaden %.2f statt %.2f" % [kind, 1e6 - s.hp, want])
		if kind == "komet":
			_check(warned > 0.8, "Kometling warnt nur %.2f s" % warned)
			_check(fast > SpaceData.HERO_SPEED * 2.0, "Kometling rast nur mit %.0f" % fast)
		else:
			_check(near > 120.0, "Giftpfeilschütze kommt bis auf %.0f heran" % near)
			_check(float(SpaceData.ARROW["v"]) < SpaceData.HERO_SPEED * 1.3, "Giftpfeil fliegt zu schnell")
		# wer quer zum Angriff läuft, wird nicht getroffen
		s = alone.call(kind, Vector2(210, 0))
		s.steer = Vector2.UP
		for i in 75:
			s.step(1.0 / 30.0)
		_check(s.hp == 1e6, "%s trifft, obwohl der Held ausweicht" % kind)
	# besiegt, gebremst oder vom Boss abgelöst: keine Warnbahn bleibt liegen
	for how in ["besiegt", "boss", "gebremst"]:
		var s: SpaceSim = alone.call("komet", Vector2(210, 0))
		var mob: SpaceSim.Mob = s.mobs[0]
		for i in 60:
			s.step(1.0 / 30.0)
			if mob.warn:
				break
		_check(mob.warn != null, "Kometling warnt nicht")
		if how == "gebremst":
			mob.slow = 9.0
			mob.slow_by = 0.5
			while mob.act_t >= 0.0 and not mob.fired:
				_check(s.warns.size() == 1, "gebremst: Bahn verschwindet vor dem Sturz")
				s.step(1.0 / 30.0)
			s.step(1.0 / 30.0)
			_check(s.warns.is_empty(), "Bahn bleibt nach dem Start liegen")
			continue
		if how == "besiegt":
			mob.hp = 1.0
			s._hurt(mob, 50.0, s.chief())
		else:
			s._bring_boss()
		s.step(1.0 / 30.0)
		_check(not s.warns.any(func(w: SpaceSim.Warn) -> bool: return w.kind == "sturz"), "%s: Bahn bleibt liegen" % how)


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
			# besiegen muss ihn eine Gruppe wie nach vier Minuten (drei Helden, elf Karten); ein Held ohne Karten kommt gegen
			# das Gefolge oft nicht durch, das entschied früher nur der Zufall
			sim.join("iska")
			sim.join("brocken")
			sim.team[0].lv.merge({"dmg": 3, "rate": 2, "s1": 2}, true)
			for h in [sim.team[1], sim.team[2]]:
				h.lv.merge({"dmg": 1, "rate": 1}, true)
			sim.boss.hidden = false
			sim.boss.hp = 1.0
			for i in 600:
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
	# gesperrter Held: Tippen öffnet das Fenster zum Freischalten und wählt ihn nicht
	b._open_locked("lilli")
	_check(b.hero in SpaceData.HERO_BASE and HeroLockBoard.hero == "lilli" and m._boards[-1] != b, "Fenster zum Freischalten fehlt")
	m.close_board(m._boards[-1])
	await get_tree().process_frame
	Save.space()["hero"] = "jaspa"
	_check(SpaceBoard.new(m, "wahl").hero == SpaceData.HERO_ORDER[0], "gesperrter Held bleibt vorausgewählt")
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
	# Tempo: die Uhr läuft in echten Sekunden, ×2 verdoppelt sie, ×3 nur mit dem Shop-Angebot
	_check(is_equal_approx(Engine.time_scale, 1.0), "Weltraumschlacht läuft gebremst (%s)" % Engine.time_scale)
	var knopf: Vector2 = SpaceHud.TEMPO.get_center() * run.hud.s + run.hud.off
	var laps := []
	var tools := Save.dev_tools
	Save.dev_tools = false   # die Testwerkzeuge schalten x3 immer frei
	for k in 2:
		var from := run.sim.t
		for i in 30:
			await get_tree().process_frame
		laps.append(run.sim.t - from)
		run._touch(0, knopf, true)
		run._touch(0, knopf, false)
	_check(absf(laps[0] - 0.5) < 0.05 and absf(laps[1] - 1.0) < 0.08, "Tempo stimmt nicht: %s Sekunden in einer halben" % [laps])
	_check(run.tempo == 1 and run.hud.tempo == 1, "x3 ohne Shop-Angebot")
	Save.dev_tools = tools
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
				if cards == 1:
					# einmal frei neu mischen, danach ohne Video verbraucht
					var old := w.cards.duplicate()
					w.mix_button.pressed.emit()
					_check(w.cards.size() == 3 and w.cards.all(func(c: Dictionary) -> bool: return not old.any(func(o: Dictionary) -> bool: return o["key"] == c["key"] and o["hero"] == c["hero"])), "Neu mischen zeigt dieselben Karten")
					_check(w.mix_button.mode == "leer", "mehr als einmal frei gemischt")
				elif cards == 2:
					_check(w.mix_button.mode == "leer", "freies Mischen kommt im selben Lauf wieder")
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


## Hinweis, Liga-Finale und neue Saison nacheinander: jeder Knopf führt weiter, am Ende ist nichts mehr offen
func _windows() -> void:
	var m: MainMenu = main.menu
	m.close_all_boards()
	var s := Save.space()
	s.merge({"season": SpaceLeague.season(Save._now()), "notice": true, "best_league": 4,
		"finale": {"season": 1, "league": 4, "comets": 1385, "rank": 12}}, true)
	m.open_space()
	await get_tree().process_frame
	var w := m._boards[-1] as SpaceSeasonBoard
	_check(w != null and w.view == "hinweis" and m._boards.size() == 2, "Hinweis zur neuen Liga fehlt")
	if w == null:
		return
	w._seen()
	await get_tree().process_frame
	w = m._boards[-1] as SpaceSeasonBoard
	_check(w != null and w.view == "finale" and not s["notice"], "Finale kommt nicht nach dem Hinweis")
	if w == null:
		return
	w._claim()
	await get_tree().process_frame
	_check(w.view == "saison" and (s["finale"] as Dictionary).is_empty() and is_instance_valid(m._success), "Abholen führt nicht zur neuen Saison")
	w._close()
	await get_tree().process_frame
	_check(m._boards.size() == 1 and m._boards[-1] is SpaceBoard, "nach der neuen Saison bleibt ein Fenster offen")
	# Rangliste und Ligen auf dem Bildschirm
	var b := m._boards[-1] as SpaceBoard
	b.view = "liga"
	for id in ["rang", "ligen"]:
		b.tab = id
		for i in 3:
			await get_tree().process_frame
	m.close_all_boards()
