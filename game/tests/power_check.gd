extends Node
## Prüft die Kampfkraft (Save.power, MpData.power, docs/WETTBEWERB.md 1.) und die Tabelle des typischen Spielers:
##   godot --headless --path game -- --kkcheck
## 1. Jede Art Aufwertung (Heldenstufe, Technik, Talent, Plasma-Ausbau, Booster, Basislager) hebt die Kampfkraft.
## 2. MpData.POWER_TYPICAL passt zur Formel: Profil „durchschnitt“ ergibt auf jeder Station etwa 1,0.
## 3. Profil „zahlend“ liegt deutlich darüber (Ziel wie im Labor: etwa 1,3), „anfaenger“ darunter.
## Gibt die Tabelle neu aus („KKTABELLE …“), falls sie nach einer Änderung der Formel neu eingetragen werden muss.
## Der echte Spielstand bleibt unberührt. Ausgabe „KKCHECK ok“ oder „KKCHECK FEHLER …“.

const Profiles := preload("res://tests/balance_profiles.gd")
const STATIONS := [1, 2, 3, 4, 5, 7, 10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 150, 160]

var failed := false


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	var saved_sim: bool = Save.sim
	Save.test_mode = false
	Save.sim = true
	Save.no_write = true
	_run()
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.sim = saved_sim
	Save.no_write = false
	print("KKCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("KKCHECK FEHLER: ", msg)


## Kampfkraft eines Profils auf einer Station
static func profile_power(profile: String, station: int) -> int:
	Save.data = Save.default_data()
	Profiles.mp_stand = true
	Profiles.apply(Save, profile, station)
	return Save.power()


func _run() -> void:
	# 1. Aufwertungen heben die Kampfkraft
	Save.data = Save.default_data()
	Profiles.mp_stand = true
	Profiles.apply(Save, "durchschnitt", 12)
	var base := Save.power()
	var id: String = Save.squad()[0]
	for h in Save.squad():
		Save.data["heroes"][h]["level"] = int(Save.data["heroes"][h]["level"]) + 1
	var p := Save.power()
	_check(absf(float(p) / base - MetaData.HERO_GROWTH) < 0.01, "eine Heldenstufe mehr ergibt nicht +7 %% (%d → %d)" % [base, p])
	var steps := {
		"Technik": func() -> void: Save.data["tech"] = MetaData.TECH.size(),
		"Talent": func() -> void: Save.data["talents"]["feuerkraft"] = int(Save.data["talents"].get("feuerkraft", 0)) + 1,
		"Plasma-Ausbau": func() -> void: Save.data["ammo_up"]["rate"] = int(Save.data["ammo_up"].get("rate", 0)) + 1,
		"Booster": func() -> void:
			for b in Save.booster_slots():
				Save.data["boosters"][b] = mini(MetaData.BOOSTER_MAX, Save.booster_level(b) + 1),
	}
	for k in steps:
		var before := Save.power()
		(steps[k] as Callable).call()
		_check(Save.power() > before, "%s hebt die Kampfkraft nicht (%d → %d)" % [k, before, Save.power()])
	# Basislager: Verstärker bauen
	var before_base := Save.power()
	for d in BaseData.BUILDINGS:
		if d["kind"] == "boost":
			Save.data["base"][d["id"]] = {"level": 5, "stock": 0.0, "time": 0}
	_check(Save.power() >= before_base, "Basislager senkt die Kampfkraft")
	print("KKCHECK Basislager (Verstärker Stufe 5): %d → %d" % [before_base, Save.power()])

	# 2. Tabelle des typischen Spielers
	var table := {}
	for st in STATIONS:
		table[st] = profile_power("durchschnitt", st)
	print("KKTABELLE ", JSON.stringify(table))
	if MpData.POWER_TYPICAL.is_empty():
		_check(false, "MpData.POWER_TYPICAL ist leer (Tabelle oben eintragen)")
	else:
		for st in STATIONS:
			var r := float(table[st]) / MpData.power_typical(st)
			_check(absf(r - 1.0) < 0.03, "Tabelle passt nicht mehr: Station %d typisch %d, Tabelle %.0f (neu eintragen)" % [st, table[st], MpData.power_typical(st)])
		# Zwischen den Stützstellen (gleitend übergeblendet) höchstens 6 % daneben
		for st in [6, 12, 33, 57, 85, 155]:
			var r2 := float(profile_power("durchschnitt", st)) / MpData.power_typical(st)
			_check(absf(r2 - 1.0) < 0.06, "Station %d: typischer Spieler bei %.2f statt 1,0" % [st, r2])

	# 3. Profile im Verhältnis zum typischen Spieler
	var line := "KKCHECK Verhältnis zum typischen Spieler (Station: anfaenger / zahlend):"
	for st in [5, 15, 25, 35, 45, 80, 120, 160]:
		var a := MpData.power_rel(profile_power("anfaenger", st), st)
		var z := MpData.power_rel(profile_power("zahlend", st), st)
		line += " %d: %.2f / %.2f ·" % [st, a, z]
		# (ab etwa Station 150 sind alle Helden auf der höchsten Stufe, dann holt der typische Spieler auf)
		if st >= 15 and st <= 120:
			_check(z > 1.2 and z < 1.6, "Station %d: zahlend bei %.2f (Ziel etwa 1,3)" % [st, z])
			_check(a < 0.95, "Station %d: anfaenger bei %.2f (soll unter dem typischen Spieler liegen)" % [st, a])
	print(line.trim_suffix(" ·"))
	print("KKCHECK neuer Spielstand: %d" % profile_power("durchschnitt", 1))
