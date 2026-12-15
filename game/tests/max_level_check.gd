extends Node
## Prüft den Knopf „Maximales Level“ (Wunsch 15.12.2026; Save.hero_max_plan / level_hero_max,
## Save.base_max_plan / base_upgrade_max):
##   godot --headless --path game -- --maxcheck
## 1. Der Plan rechnet genau so viele Stufen und so viel Gold, wie einzelnes Aufleveln nacheinander ergäbe.
## 2. Ausführen kauft genau diese Stufen, nicht mehr: Karten, Gold, Sterne und Grenzen (Kommandozentrale,
##    Höchststufe) bleiben eingehalten.
## 3. Reicht nichts, passiert nichts.
## Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
## Ausgabe „MAXCHECK ok“ oder „MAXCHECK FEHLER …“.

var failed := false


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.test_mode = false
	Save.no_write = true
	_heroes()
	_buildings()
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.no_write = false
	print("MAXCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("MAXCHECK FEHLER: ", msg)


func _fresh() -> void:
	Save.data = Save.default_data()
	Save._ensure_heroes()


func _heroes() -> void:
	var id := "dusty"
	# viele Fälle: wenig/viel Gold, wenig/viel Karten, Kommandozentrale niedrig/hoch
	for hq in [1, 4, 12, 25]:
		for g in [0, 59, 60, 700, 5000, 999999]:
			for cards in [0, 7, 8, 40, 500, 99999]:
				_fresh()
				Save.base()["01"] = {"level": hq, "stock": 0.0, "time": 0}
				Save.data["gold"] = g
				Save.data["heroes"][id]["cards"] = cards
				var plan := Save.hero_max_plan(id)
				# Vergleich: einzeln aufleveln, so lange es geht
				var before_gold := Save.gold()
				var before_lvl := Save.hero_level(id)
				var copy: Dictionary = Save.data.duplicate(true)
				var n := 0
				while Save.level_hero(id):
					n += 1
				var single := [Save.hero_level(id), Save.gold(), Save.hero_cards(id)]
				Save.data = copy
				var got := Save.level_hero_max(id)
				var tag := "Held hq=%d gold=%d karten=%d" % [hq, g, cards]
				_check(int(plan["levels"]) == n and got == n, "%s: Plan %d, Max %d, einzeln %d Stufen" % [tag, plan["levels"], got, n])
				_check(int(plan["gold"]) == before_gold - single[1], "%s: Plan-Gold %d statt %d" % [tag, plan["gold"], before_gold - single[1]])
				_check([Save.hero_level(id), Save.gold(), Save.hero_cards(id)] == single, "%s: anderes Ergebnis als einzeln" % tag)
				_check(Save.gold() >= 0 and Save.hero_cards(id) >= 0, "%s: ins Minus" % tag)
				_check(Save.hero_level(id) <= maxi(before_lvl, Save.hero_cap()), "%s: über der Grenze der Kommandozentrale" % tag)
				_check(not Save.can_level_hero(id), "%s: danach ginge noch eine Stufe" % tag)


func _buildings() -> void:
	for bid in ["01", "02", "03"]:
		for hq in [1, 3, 10, 25]:
			for lvl in [1, 2, 9, 24, 25]:
				for g in [0, 100, 5000, 50000, 9999999]:
					for st in [0, 5, 500]:
						if bid != "01" and lvl > hq:
							continue
						_fresh()
						Save.base()["01"] = {"level": lvl if bid == "01" else hq, "stock": 0.0, "time": 0}
						Save.base()[bid] = {"level": lvl, "stock": 0.0, "time": 0}
						Save.data["gold"] = g
						Save.data["stars"] = st
						var plan := Save.base_max_plan(bid)
						var copy: Dictionary = Save.data.duplicate(true)
						var n := 0
						while Save.base_upgrade(bid):
							n += 1
						var single := [Save.base_level(bid), Save.gold(), Save.stars()]
						Save.data = copy
						var got := Save.base_upgrade_max(bid)
						var tag := "Gebäude %s hq=%d stufe=%d gold=%d sterne=%d" % [bid, hq, lvl, g, st]
						_check(int(plan["levels"]) == n and got == n, "%s: Plan %d, Max %d, einzeln %d Stufen" % [tag, plan["levels"], got, n])
						_check(int(plan["gold"]) == g - single[1] and int(plan["stars"]) == st - single[2], "%s: Plan-Kosten falsch" % tag)
						_check([Save.base_level(bid), Save.gold(), Save.stars()] == single, "%s: anderes Ergebnis als einzeln" % tag)
						_check(Save.base_level(bid) <= BaseData.MAX_LEVEL, "%s: über der Höchststufe" % tag)
						_check(bid == "01" or Save.base_level(bid) <= Save.base_level("01"), "%s: höher als die Kommandozentrale" % tag)
	# nicht gebaut: nichts
	_fresh()
	Save.data["gold"] = 9999999
	_check(int(Save.base_max_plan("20")["levels"]) == 0 and Save.base_upgrade_max("20") == 0 and Save.base_level("20") == 0,
		"nicht gebautes Gebäude wird ausgebaut")
