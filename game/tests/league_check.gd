extends Node
## Prüft die Ligen des Mehrspielers (MpData.LEAGUES, Save.mp_*; Regeln: docs/WETTBEWERB.md, Abschnitt 2):
##   godot --headless --path game -- --ligacheck
## Sieben Ligen mit Stufen III · II · I, Abstiegsschutz, Pokale je Platz, Aufstieg (Stufe oder Liga), Gruppe der
## Rangliste aus derselben Stufe, Saisonwechsel (Truhe der höchsten Liga, Pokale über 1.000 sinken).
## Der echte Spielstand bleibt unberührt. Ausgabe „LIGACHECK ok“ oder „LIGACHECK FEHLER …“.

var failed := false


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.data = Save.default_data()
	Save.test_mode = false
	Save.no_write = true
	_run()
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.no_write = false
	print("LIGACHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("LIGACHECK FEHLER: ", msg)


func _run() -> void:
	var L: Array = MpData.LEAGUES
	_check(L.size() == 7 and MetaData.MP_SEASON_CHEST.size() == 7 and MpData.BOT_SKILL.size() == 7, "es sind nicht sieben Ligen (oder Truhen, Gegnerstärken)")
	var names := []
	var last := -1
	for l in L:
		names.append(str(l["name"]))
		_check(int(l["from"]) == int(l["tiers"][0]), "%s: Beginn der Liga ist nicht Stufe III" % l["name"])
		for t in l["tiers"]:
			_check(int(t) > last, "%s: Stufen steigen nicht an" % l["name"])
			last = int(t)
		for kind in ["liga_", "rahmen_"]:
			_check(MpPaint.liga_tex(kind + str(l["id"])) != null, "Bild %s%s fehlt" % [kind, l["id"]])
	_check(names == ["Bronze-Liga", "Silber-Liga", "Gold-Liga", "Diamant-Liga", "Kristall-Liga", "Galaxie-Liga", "Legende"], "Namen oder Reihenfolge der Ligen falsch")
	# Stufen und Namen
	_check(MpData.rank_name(0, 0) == "Bronze-Liga III" and MpData.rank_name(130, 0) == "Bronze-Liga II" and MpData.rank_name(399, 0) == "Bronze-Liga I", "Stufen der Bronze-Liga falsch")
	_check(MpData.rank_name(650, 1) == "Silber-Liga II" and MpData.rank_name(6000, 6) == "Legende", "Name mit Stufe falsch")
	_check(MpData.league_index(399) == 0 and MpData.league_index(400) == 1 and MpData.league_index(5500) == 6, "Grenzen der Ligen falsch")
	# Abstiegsschutz: erst 50 Pokale unter der Grenze geht es eine Liga zurück; aufwärts sofort
	_check(MpData.league_held(380, 1) == 1 and MpData.league_held(350, 1) == 1 and MpData.league_held(349, 1) == 0, "Abstiegsschutz greift nicht bei 50 Pokalen")
	_check(MpData.league_held(1000, 1) == 2 and MpData.league_held(100, 3) == 0, "Liga folgt den Pokalen nicht")
	_check(MpData.rank_name(380, 1) == "Silber-Liga III", "im Schutzbereich nicht Stufe III")
	# Pokale je Platz: unten schneller aufwärts, Legende mit eigener Zeile
	_check(MpData.trophy_delta(100, 4) == -5 and MpData.trophy_delta(2000, 4) == -20 and MpData.trophy_delta(4500, 2) == 8, "Pokale je Platz falsch")
	_check(MpData.trophy_delta(6000, 1) == 25 and MpData.trophy_delta(6000, 4) == -25, "Pokale in der Legende falsch")
	_check(MpData.trophy_delta(3, 4) == -3, "Pokale fallen unter null")
	_check(MpData.trophy_delta(390, 4, 1) == -10, "im Schutzbereich gelten nicht die Pokale der gehaltenen Liga")
	# Aufstieg in eine Stufe, dann in eine Liga
	Save.data["trophies"] = 110
	Save.mp_record(1, [])
	_check(Save.trophies() == 140 and int(Save.mp()["rank_up"]) == 1 and Save.mp_rank_name() == "Bronze-Liga II", "Aufstieg in eine Stufe nicht erkannt")
	Save.mp_record(1, [])
	_check(int(Save.mp()["rank_up"]) == 0, "Aufstieg gemeldet, obwohl die Stufe gleich blieb")
	Save.data["trophies"] = 380
	Save.mp_record(1, [])
	_check(Save.mp_league() == 1 and int(Save.mp()["rank_up"]) == 2 and int(Save.mp()["league_up"]) == MetaData.CELL_LEAGUE_UP, "Aufstieg in eine Liga nicht erkannt")
	# Verlieren knapp unter die Grenze: Liga bleibt, darunter nicht mehr
	Save.data["trophies"] = 405
	Save.mp_record(4, [])
	_check(Save.trophies() == 395 and Save.mp_league() == 1 and Save.mp_rank_name() == "Silber-Liga III", "Liga nach knapper Niederlage nicht gehalten")
	Save.data["trophies"] = 355
	Save.mp_record(4, [])
	_check(Save.trophies() == 345 and Save.mp_league() == 0 and Save.mp_rank_name() == "Bronze-Liga I", "Abstieg 50 Pokale unter der Grenze bleibt aus")
	# Rangliste: 30 Kommandanten aus derselben Stufe
	Save.data["trophies"] = 650
	Save.mp()["league"] = 1
	var rows := Save.leaderboard()
	var in_tier := true
	for r in rows:
		if not r["me"] and (int(r["trophies"]) < 600 or int(r["trophies"]) >= 800):
			in_tier = false
	_check(rows.size() == 30 and in_tier, "Rangliste enthält Kommandanten aus einer anderen Stufe")
	# Saisonwechsel: Truhe der höchsten Liga der Saison, Pokale über 1.000 sinken um ein Viertel des Überschusses
	_check(MpData.season_reset(3000) == 2500 and MpData.season_reset(900) == 900, "Pokale nach der Saison falsch")
	var now := int(Time.get_unix_time_from_system())
	Save.data["trophies"] = 3000
	var m := Save.mp()
	m["league"] = 4
	m["season"] = MpData.season(now) - 1
	m["season_games"] = 3
	m["season_best"] = 4
	Save.data["cells"]["stock"] = 0
	var gems := Save.gems()
	var got := Save.mp_season_check(now)
	var chest: Array = MetaData.MP_SEASON_CHEST[4]
	_check(got.size() == chest.size() and Save.gems() == gems + int(chest[0]["amount"]), "Saisontruhe der Kristall-Liga nicht ausgezahlt")
	_check(Save.cells_stock() == int(chest[3]["amount"]), "Kampfzellen aus der Saisontruhe fehlen")
	_check(Save.trophies() == 2500 and Save.mp_league() == 3, "Pokale oder Liga nach dem Saisonwechsel falsch")
	_check(Save.mp_season_check(now).is_empty(), "Saisontruhe gibt es zweimal")
	# Wer in der Saison nicht gespielt hat, bekommt keine Truhe
	m["season"] = MpData.season(now) - 1
	m["season_games"] = 0
	_check(Save.mp_season_check(now).is_empty(), "Saisontruhe ohne einen Kampf in der Saison")
