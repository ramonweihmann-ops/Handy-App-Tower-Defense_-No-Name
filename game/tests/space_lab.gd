extends SceneTree
## Messung der Weltraumschlacht mit der Automatik (SpaceSim.auto):
##   godot --headless --path game --script tests/space_lab.gd -- <Stufe> <Läufe> [erste Zufallszahl] [hp,dmg,n,lag,boss]
## Mit dem vierten Wert lassen sich Leben, Schaden und Menge der Stufe zum Ausprobieren ersetzen; lag = Reaktionszeit.
## Ausgabe je Lauf und am Ende „RAUM <Stufe>: Siege …“.


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var tier := a[0]
	var n := int(a[1])
	var first := int(a[2]) if a.size() > 2 else 1
	var alt := a[3].split_floats(",") if a.size() > 3 else PackedFloat64Array()
	var wins := 0
	var boss := 0
	var times: Array[String] = []
	var cost := 0
	var steps := 0
	for i in n:
		var hero: String = SpaceData.HERO_ORDER[i % 4]
		var sim := SpaceSim.new(hero, tier, SpaceData.ARENAS[i % 3], first + i)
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
		var t0 := Time.get_ticks_usec()
		while not sim.over and sim.t < 480.0:
			sim.step(1.0 / 30.0)
			steps += 1
		cost += Time.get_ticks_usec() - t0
		wins += int(sim.won)
		boss += int(sim.boss != null)
		times.append("%s %s%s L%d" % [hero, MpData.time_text(sim.t), "+" if sim.won else "", sim.level])
	print("RAUM %s %s: Siege %d/%d, Boss erreicht %d/%d, %.2f ms je Schritt | %s" % [tier, a[3] if a.size() > 3 else "", wins, n, boss, n, cost / 1000.0 / steps, ", ".join(times)])
	quit()
