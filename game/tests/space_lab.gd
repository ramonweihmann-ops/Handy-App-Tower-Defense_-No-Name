extends SceneTree
## Messung der Weltraumschlacht mit der Automatik (SpaceSim.auto):
##   godot --headless --path game --script tests/space_lab.gd -- <Stufe> <Läufe> [erste Zufallszahl] [hp,dmg,n,lag,boss] [boss:hp:bite …]
## Mit dem vierten Wert lassen sich Leben, Schaden und Menge der Stufe zum Ausprobieren ersetzen; lag = Reaktionszeit;
## „-“ lässt sie, wie sie sind. Jeder Lauf wird bis zum Boss einmal gespielt, danach kämpft derselbe Stand gegen jeden Boss der
## Stufe zweimal, so sind die Bosse genau vergleichbar. Dahinter: Leben und Schaden einzelner Bosse zum Ausprobieren.
## Ausgabe „RAUM <Stufe> <Boss>: Siege … % (vom Boss: … %)“.


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var tier := a[0]
	var n := int(a[1])
	var first := int(a[2]) if a.size() > 2 else 1
	var alt := a[3].split_floats(",") if a.size() > 3 and a[3] != "-" else PackedFloat64Array()
	var tune := {}
	for i in range(4, a.size()):
		var p := a[i].split(":")
		tune[p[0]] = [float(p[1]), float(p[2])]
	var wins := {}
	var secs := {}
	var reached := 0
	var foes: Array = SpaceData.TIER[tier]["bosses"]
	for f in foes:
		wins[f] = 0
		secs[f] = 0.0
	for i in n:
		var sim := SpaceSim.new(SpaceData.HERO_ORDER[i % 4], tier, SpaceData.ARENAS[i % 3], first + i)
		sim.auto = true
		sim.lag = 0.25
		if alt.size() > 2:
			sim.d["hp"] = alt[0]
			sim.d["dmg"] = alt[1]
			sim.d["n"] = alt[2]
		if alt.size() > 3:
			sim.lag = alt[3]
		if alt.size() > 4:
			sim.d["boss"] = alt[4]
		sim.open_with_mobs()
		while not sim.over and sim.t < SpaceData.END - 0.1:
			sim.step(1.0 / 30.0)
		if sim.over:
			continue
		reached += 1
		for f in foes:
			for k in 2:
				var s := _twin(sim, 7919 * (k + 1) + i)
				s.boss_id = f
				var hp := 0.0
				var set_: Array = tune.get(f, [])
				while not s.over and s.t < 480.0:
					s.step(1.0 / 30.0)
					if not set_.is_empty():
						if s.boss and hp == 0.0:
							s.boss.max_hp *= set_[0] / float(s.boss_data()["hp"])
							s.boss.hp = s.boss.max_hp
							s.d["boss"] = float(s.d["boss"]) * set_[1] / float(s.boss_data()["bite"])
							hp = 1.0
				wins[f] += int(s.won)
				secs[f] += s.boss_time
	for f in foes:
		print("RAUM %s %s %s: Siege %.0f %% (vom Boss: %d/%d = %.0f %%), Bosskampf %.0f s, Boss erreicht %d/%d" % [tier, f, " ".join(a.slice(3)),
			50.0 * wins[f] / n, wins[f], reached * 2, 50.0 * wins[f] / maxi(1, reached), secs[f] / maxi(1, reached * 2), reached, n])
	quit()


## Derselbe Stand noch einmal, mit eigenem Zufall (vor dem Boss: keine Boss-Angriffe unterwegs)
func _twin(a: SpaceSim, seed_: int) -> SpaceSim:
	var b := SpaceSim.new(a.chief().id, a.tier, a.arena, seed_)
	b.auto = true
	b.lag = a.lag
	b.d = a.d.duplicate()
	b.team.clear()
	for h in a.team:
		var p := SpaceSim.Pal.new()
		p.id = h.id
		p.pos = h.pos
		p.shots = h.shots
		p.ult_cd = h.ult_cd
		p.ult_t = h.ult_t
		p.lv = h.lv.duplicate()
		b.team.append(p)
	for g in a.gems:
		var q := SpaceSim.Gem.new()
		q.pos = g.pos
		q.ep = g.ep
		b.gems.append(q)
	b.t = a.t
	b.real = a.real
	b.level = a.level
	b.ep = a.ep
	b.hp = a.hp
	b.move = a.move.duplicate()
	b._joined = a._joined
	b._trail = a._trail.duplicate()
	return b
