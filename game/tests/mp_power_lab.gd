extends SceneTree
## Labor für die Gegnersuche nach Kampfkraft: mittlerer Platz je Profil (echte Läufe aus tests/mp_runs.json, je 80
## neu gewürfelte Gegner) für verschiedene MpData.POWER_PULL / POWER_PULL_WEAK, z. B.
##   godot --headless --path game --script tests/mp_power_lab.gd -- "0,0;0.5,0.65;1,1"
func _initialize() -> void:
	var runs: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/mp_runs.json"))
	var save: Node = root.get_node("Save")
	var profiles: GDScript = load("res://tests/balance_profiles.gd")
	profiles.set("mp_stand", true)
	save.sim = true
	save.test_mode = false
	save.no_write = true
	var rel := {}
	for r in runs:
		var key := "%s:%d" % [r["profile"], int(r["level"])]
		if not rel.has(key):
			save.data = save.default_data()
			profiles.call("apply", save, str(r["profile"]), int(r["level"]))
			rel[key] = save.power_rel()
	var spec: String = OS.get_cmdline_user_args()[0]
	for pair in spec.split(";"):
		MpData.POWER_PULL = float(pair.get_slice(",", 0))
		MpData.POWER_PULL_WEAK = float(pair.get_slice(",", 1))
		var by := {}
		var by_lv := {}
		for r in runs:
			var prof := str(r["profile"])
			for k in 80:
				var m := MpMatch.new(int(r["level"]), 0, k * 7919 + int(r["seed"]) * 31 + int(r["level"]), "", float(rel["%s:%d" % [prof, int(r["level"])]]))
				var player := {"name": "DU", "hero": "dusty", "kills": int(r["kills"]), "bosses": int(r["bosses"]), "secs": float(r["secs"]), "out": bool(r["out"]), "me": true}
				for e in m.finish(player):
					if e.get("me", false):
						by[prof] = by.get(prof, []) + [int(e["place"])]
						var kl := "%s:%d" % [prof, int(r["level"])]
						by_lv[kl] = by_lv.get(kl, []) + [int(e["place"])]
		var line := "PULL %.2f/%.2f:" % [MpData.POWER_PULL, MpData.POWER_PULL_WEAK]
		for p in ["anfaenger", "durchschnitt", "zahlend"]:
			var a: Array = by[p]
			line += " %s %.2f" % [p, a.reduce(func(x, y): return x + y, 0) / float(a.size())]
		var l2 := "   je Station anfaenger:"
		for lv in [5, 15, 25, 35, 45]:
			var a: Array = by_lv["anfaenger:%d" % lv]
			l2 += " %d=%.2f" % [lv, a.reduce(func(x, y): return x + y, 0) / float(a.size())]
		print(line)
		print(l2)
	quit()
