extends SceneTree
## Weltraumschlacht: ganze Läufe mit festem Starthelden, der Boss reihum. Je Lauf eine Zeile:
## LAUF;Stufe;Held;Reaktion;Arena;Boss;Sieg;beendet;Dauer;Bosszeit;Karten;Rechenzeit ms;langsamster Schritt µs
##   godot --headless --path game --script tests/space_heroes_lab.gd -- <Stufe> <Held> <Läufe> <erste Zufallszahl> <Reaktionszeit> [alle]
## alle = der Spieler besitzt alle elf Helden, sonst kommen nur die vier vom Anfang dazu
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var foes: Array = SpaceData.TIER[a[0]]["bosses"]
	for i in int(a[2]):
		var sim := SpaceSim.new(a[1], a[0], SpaceData.ARENAS[(i / 3) % 3], int(a[3]) + i)
		sim.auto = true
		sim.lag = float(a[4])
		sim.boss_id = foes[i % 3]
		if a.size() > 5:
			sim.owned = SpaceData.HERO_ORDER
		sim.open_with_mobs()
		var took := Time.get_ticks_usec()
		var worst := 0
		while not sim.over and sim.t < 480.0:
			var q := Time.get_ticks_usec()
			sim.step(1.0 / 30.0)
			worst = maxi(worst, Time.get_ticks_usec() - q)
		print("LAUF;%s;%s;%s;%s;%s;%d;%d;%.0f;%.0f;%d;%d;%d" % [a[0], a[1], a[4], sim.arena, foes[i % 3], int(sim.won), int(sim.over), sim.t, sim.boss_time, sim.level, (Time.get_ticks_usec() - took) / 1000, worst])
	quit()
