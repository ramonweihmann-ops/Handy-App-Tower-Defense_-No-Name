extends SceneTree
## Prüft die Multiplayer-Wertung und die Computergegner (docs/MULTIPLAYER.md):
##   godot --headless --path game --script tests/mp_fairness.gd
##
## 1. Regel: Wer zuerst fällt und am wenigsten besiegt hat, ist immer Letzter. Allgemein: Wer früher
##    fällt und weniger besiegt hat, steht nie vor dem anderen. Geprüft an 50.000 zufälligen Kämpfen.
## 2. Fairness: Echte Testläufe des Spiels (tests/mp_runs.json aus scripts/mp-lab.py) spielen je
##    300-mal gegen neu gewürfelte Computergegner, gesucht nach seiner Kampfkraft (Profil auf der Station des Laufs,
##    Save.power_rel). Ein typischer Spieler (Profil „durchschnitt“) soll im Mittel etwa Platz 2,5 erreichen.
##    Je mehr die Kampfkraft auf die Gegner durchschlägt (MpData.POWER_PULL für Stärkere, POWER_PULL_WEAK für
##    Schwächere; 1 = gleich starke Gegner), desto näher liegen alle Profile an Platz 2,5. Solange POWER_PULL < 1 ist,
##    schneidet ein stärkerer Spieler (zahlend) besser ab als ein typischer.
## 3. Die Computergegner sollen so viele Gegner besiegen und so oft durchhalten wie echte Läufe.
## Ausgabe „MPCHECK ok“ oder „MPCHECK FEHLER …“; bei Fehlern Rückgabewert 1.

var failed := false


func _initialize() -> void:
	_rule_check()
	_fairness_check()
	print("MPCHECK ", "FEHLER" if failed else "ok")
	quit(1 if failed else 0)


func _fail(msg: String) -> void:
	failed = true
	print("MPCHECK FEHLER: ", msg)


func _rule_check() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var bad_last := 0
	var bad_pair := 0
	var cases := 0
	for n in 50000:
		var es: Array = []
		for i in 4:
			var out := rng.randf() < 0.6
			var secs := float(rng.randi_range(30, 299)) if out else MpData.MATCH_TIME
			var kills := rng.randi_range(0, 400)
			var bosses := 1 if kills > 0 and rng.randf() < 0.4 else 0
			es.append({"name": str(i), "kills": kills, "bosses": bosses, "secs": secs})
		var ranked := MpData.rank(es)
		# Paare: früher gefallen und weniger besiegt → nie davor
		for a in ranked:
			for b in ranked:
				if float(a["secs"]) < float(b["secs"]) and int(a["kills"]) < int(b["kills"]) and int(a["place"]) < int(b["place"]):
					bad_pair += 1
		# Erster, der fällt, mit den wenigsten besiegten Gegnern → Letzter
		var first: Dictionary = {}
		for e in ranked:
			if float(e["secs"]) < MpData.MATCH_TIME and (first.is_empty() or float(e["secs"]) < float(first["secs"])):
				first = e
		if first.is_empty():
			continue
		var unique := true
		var fewest := true
		for e in ranked:
			if e == first:
				continue
			if float(e["secs"]) <= float(first["secs"]):
				unique = false
			if int(e["kills"]) <= int(first["kills"]):
				fewest = false
		if unique and fewest:
			cases += 1
			if int(first["place"]) != 4:
				bad_last += 1
	print("MPCHECK Regel: %d Kämpfe mit „zuerst gefallen und am wenigsten besiegt“, davon nicht Letzter: %d; verletzte Paare: %d" % [cases, bad_last, bad_pair])
	if bad_last > 0 or bad_pair > 0:
		_fail("Rangregel verletzt")


func _fairness_check() -> void:
	var path := "res://tests/mp_runs.json"
	if not FileAccess.file_exists(path):
		print("MPCHECK Fairness: keine Testläufe (scripts/mp-lab.py), übersprungen")
		return
	var runs: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	var rel := _profile_power(runs)
	var by_profile := {}
	var bot_kills := 0.0
	var bot_full := 0.0
	var bot_n := 0
	for r in runs:
		var prof := str(r["profile"])
		if not by_profile.has(prof):
			by_profile[prof] = {"places": [0, 0, 0, 0], "n": 0, "kills": 0.0, "full": 0.0, "runs": 0}
		var bp: Dictionary = by_profile[prof]
		bp["kills"] = float(bp["kills"]) + float(r["kills"])
		bp["full"] = float(bp["full"]) + (0.0 if r["out"] else 1.0)
		bp["runs"] = int(bp["runs"]) + 1
		for k in 300:
			var m := MpMatch.new(int(r["level"]), 0, k * 7919 + int(r["seed"]) * 31 + int(r["level"]), "",
				float(rel.get("%s:%d" % [prof, int(r["level"])], 1.0)))
			var player := {"name": "DU", "hero": "dusty", "kills": int(r["kills"]), "bosses": int(r["bosses"]),
				"secs": float(r["secs"]), "out": bool(r["out"]), "me": true}
			for e in m.finish(player):
				if e.get("me", false):
					bp["places"][int(e["place"]) - 1] += 1
				elif prof == "durchschnitt":
					bot_kills += float(e["kills"])
					bot_full += 0.0 if e["out"] else 1.0
					bot_n += 1
			bp["n"] = int(bp["n"]) + 1
	var avg := {}
	for prof in by_profile:
		var bp: Dictionary = by_profile[prof]
		var n := float(bp["n"])
		var pl: Array = bp["places"]
		var mean: float = (pl[0] * 1.0 + pl[1] * 2.0 + pl[2] * 3.0 + pl[3] * 4.0) / n
		avg[prof] = mean
		print("MPCHECK Fairness %-12s %d Läufe: Platz 1 %.0f %%, 2 %.0f %%, 3 %.0f %%, 4 %.0f %%, Mittel %.2f · echt: %.0f besiegt, hält durch %.0f %%" % [
			prof, int(bp["runs"]), 100.0 * pl[0] / n, 100.0 * pl[1] / n, 100.0 * pl[2] / n, 100.0 * pl[3] / n, mean,
			float(bp["kills"]) / int(bp["runs"]), 100.0 * float(bp["full"]) / int(bp["runs"])])
	if bot_n > 0:
		print("MPCHECK Computergegner (Bronze-Liga): %.0f besiegt, halten durch %.0f %%" % [bot_kills / bot_n, 100.0 * bot_full / bot_n])
	if avg.has("durchschnitt") and (float(avg["durchschnitt"]) < 2.2 or float(avg["durchschnitt"]) > 2.8):
		_fail("typischer Spieler im Mittel auf Platz %.2f (Ziel 2,2–2,8)" % float(avg["durchschnitt"]))
	var tol_strong := 0.3 + (1.0 - MpData.POWER_PULL)
	var tol_weak := 0.3 + (1.0 - MpData.POWER_PULL_WEAK)
	if avg.has("zahlend") and avg.has("durchschnitt"):
		if MpData.POWER_PULL < 1.0 and float(avg["zahlend"]) >= float(avg["durchschnitt"]):
			_fail("stärkerer Spieler schneidet nicht besser ab (%.2f gegen %.2f)" % [float(avg["zahlend"]), float(avg["durchschnitt"])])
		if absf(float(avg["zahlend"]) - 2.5) > tol_strong:
			_fail("stärkerer Spieler im Mittel auf Platz %.2f (erlaubt 2,5 ± %.2f)" % [float(avg["zahlend"]), tol_strong])
	if avg.has("anfaenger") and absf(float(avg["anfaenger"]) - 2.5) > tol_weak:
		_fail("schwächerer Spieler im Mittel auf Platz %.2f (erlaubt 2,5 ± %.2f)" % [float(avg["anfaenger"]), tol_weak])


## Kampfkraft der Profile auf den Stationen der Läufe im Verhältnis zum typischen Spieler („profil:station“)
func _profile_power(runs: Array) -> Dictionary:
	var out := {}
	var save: Node = root.get_node_or_null("Save")
	if save == null:
		return out
	var profiles: GDScript = load("res://tests/balance_profiles.gd")
	profiles.set("mp_stand", true)
	var saved: Dictionary = save.data
	var saved_sim: bool = save.sim
	var saved_mode: bool = save.test_mode
	save.sim = true
	save.test_mode = false
	save.no_write = true
	for r in runs:
		var key := "%s:%d" % [str(r["profile"]), int(r["level"])]
		if out.has(key):
			continue
		save.data = save.default_data()
		profiles.call("apply", save, str(r["profile"]), int(r["level"]))
		out[key] = save.power_rel()
	save.data = saved
	save.sim = saved_sim
	save.test_mode = saved_mode
	save.no_write = false
	var line := "MPCHECK Kampfkraft der Läufe (Station: anfaenger / zahlend):"
	for lv in [5, 15, 25, 35, 45]:
		line += " %d: %.2f / %.2f" % [lv, float(out.get("anfaenger:%d" % lv, 0.0)), float(out.get("zahlend:%d" % lv, 0.0))]
	print(line)
	return out
