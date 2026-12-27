extends Node
## Prüft die Regeln der Kampfzellen (Ausdauer des Mehrspielers, MetaData.CELL_*, Save.cells_*):
##   godot --headless --path game -- --zellencheck
## Geschenkte Zellen je Tag (verfallen), Kosten je Kampf, Vorrat, Tagesgrenze für den Vorrat, Pakete gegen Edelsteine,
## Zellen als Belohnung nur über eine Tagesmission per Zufall (nicht beim Aufstieg, nicht in der Saisontruhe).
## Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
## Ausgabe „ZELLENCHECK ok“ oder „ZELLENCHECK FEHLER …“.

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
	print("ZELLENCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("ZELLENCHECK FEHLER: ", msg)


## So tun, als sei ein neuer Tag angebrochen
func _next_day() -> void:
	Save.data["cells"]["date"] = "2000-01-01"


func _run() -> void:
	var cost := MetaData.CELL_COST
	var daily := MetaData.CELL_DAILY
	_check(daily % cost == 0, "die geschenkten Zellen gehen nicht in ganzen Kämpfen auf")
	for p in MetaData.CELL_PACKS:
		_check(int(p["cells"]) % cost == 0, "ein Paket geht nicht in ganzen Kämpfen auf")
	# Neuer Spielstand: geschenkte Zellen, kein Vorrat, keine Erklärung
	_check(Save.cells_free() == daily and Save.cells_stock() == 0, "neuer Spielstand startet nicht mit den geschenkten Zellen")
	_check(Save.cells_fights() == daily / cost, "Zahl der freien Kämpfe stimmt nicht")
	_check(not Save.cells_notice(), "neuer Spielstand zeigt die Erklärung für alte Spielstände")
	# Freie Kämpfe verbrauchen, danach ist Schluss
	for i in daily / cost:
		_check(Save.use_cells(), "freier Kampf %d geht nicht" % (i + 1))
	_check(Save.cells_free() == 0 and not Save.use_cells() and Save.cells_block() == "leer", "nach den freien Kämpfen geht noch einer")
	# Paket kaufen: Edelsteine weg, Zellen im Vorrat
	Save.data["gems"] = 100
	_check(Save.cells_pack_block(2) == "gems", "großes Paket ohne genug Edelsteine erlaubt")
	_check(Save.cells_buy(0) and Save.gems() == 100 - int(MetaData.CELL_PACKS[0]["gems"]) and Save.cells_stock() == int(MetaData.CELL_PACKS[0]["cells"]), "kleines Paket falsch verbucht")
	_check(Save.use_cells() and Save.cells_stock() == 0 and int(Save.cells()["used"]) == cost, "Kampf aus dem Vorrat falsch verbucht")
	# Neuer Tag: geschenkte Zellen neu (nicht angespart), Vorrat bleibt
	Save.data["cells"]["free"] = 10
	Save.data["cells"]["stock"] = 20
	_next_day()
	_check(Save.cells_free() == daily, "neuer Tag: geschenkte Zellen werden angespart oder fehlen")
	_check(Save.cells_stock() == 20 and int(Save.cells()["used"]) == 0, "neuer Tag: Vorrat oder Tageszähler falsch")
	# Geschenkte zuerst, dann der Vorrat
	_check(Save.use_cells() and Save.cells_free() == daily - cost and Save.cells_stock() == 20, "geschenkte Zellen werden nicht zuerst verbraucht")
	# Tagesgrenze für den Vorrat
	Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 100, "used": MetaData.CELL_STOCK_DAY - cost}
	_check(Save.use_cells(), "letzter Kampf vor der Tagesgrenze geht nicht")
	_check(not Save.use_cells() and Save.cells_block() == "limit", "Tagesgrenze für den Vorrat greift nicht")
	_next_day()
	_check(Save.cells_can_pay(), "am nächsten Tag geht es nicht weiter")
	# Vorrat: Kaufen nur bis zur Obergrenze, Gewinne dürfen darüber hinaus
	Save.data["gems"] = 1000
	Save.data["cells"]["stock"] = MetaData.CELL_STOCK_MAX - 10
	_check(Save.cells_pack_block(1) == "voll" and not Save.cells_buy(1) and Save.gems() == 1000, "Kauf über die Obergrenze erlaubt")
	_check(Save.cells_pack_block(0) == "" and Save.cells_buy(0), "Kauf bis zur Obergrenze abgelehnt")
	Save.add("cells", 30)
	_check(Save.cells_stock() == MetaData.CELL_STOCK_MAX - 10 + int(MetaData.CELL_PACKS[0]["cells"]) + 30, "gewonnene Zellen gehen nicht in den Vorrat")
	# Aufstieg in eine Liga bringt keine Zellen, die Saisontruhen enthalten keine (Entscheidung vom 02.12.2026)
	var silver: int = MpData.LEAGUES[1]["from"]
	Save.data["cells"]["stock"] = 0
	Save.data["trophies"] = silver - 10
	Save.mp_record(1, [])
	_check(Save.trophies() >= silver and Save.cells_stock() == 0, "Aufstieg in eine Liga bringt Kampfzellen")
	for chest in MetaData.MP_SEASON_CHEST:
		for r in chest:
			_check(str(r["type"]) != "cells", "Saisontruhe enthält Kampfzellen")
	# Tagesmission: nur die ausgeloste Mission bringt Zellen, und nur beim Abholen
	var ms := Save.missions()
	var ids: Array = ms["ids"]
	ms["cell"] = ids[1]
	_check(Save.mission_cells(str(ids[1])) == MetaData.CELL_MISSION_AMOUNT and Save.mission_cells(str(ids[0])) == 0, "falsche Mission trägt die Kampfzellen")
	for id in ids:
		ms["progress"][id] = int(Save.mission_def(id)["goal"])
	_check(Save.claim_mission(str(ids[0])) and Save.cells_stock() == 0, "Mission ohne Zellen bringt welche")
	_check(Save.claim_mission(str(ids[1])) and Save.cells_stock() == MetaData.CELL_MISSION_AMOUNT, "ausgeloste Mission bringt keine Kampfzellen")
	_check(not Save.claim_mission(str(ids[1])) and Save.cells_stock() == MetaData.CELL_MISSION_AMOUNT, "Mission lässt sich zweimal abholen")
	ms["cell"] = ""
	_check(Save.claim_mission(str(ids[2])) and Save.cells_stock() == MetaData.CELL_MISSION_AMOUNT, "ohne Glückstag gibt es trotzdem Zellen")
	# Wie oft es einen Glückstag gibt: über viele Tage etwa der eingestellte Anteil
	var lucky := 0
	for day in 400:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash("2027-%03d" % day)
		for i in range(MetaData.MISSIONS.size() - 1, 0, -1):
			rng.randi_range(0, i)
		rng.randi_range(0, MetaData.MISSIONS_PER_DAY - 1)
		if rng.randf() < MetaData.CELL_MISSION_CHANCE:
			lucky += 1
	_check(absf(lucky / 400.0 - MetaData.CELL_MISSION_CHANCE) < 0.1, "Glückstage weichen stark vom eingestellten Anteil ab (%d von 400)" % lucky)
	# Im automatischen Test kostet nichts
	Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 0, "used": 0}
	Save.test_mode = true
	_check(Save.use_cells() and Save.cells_can_pay(), "im Test kostet ein Kampf Zellen")
	Save.test_mode = false
	# Höchstens 10 kostenlose Zellen am Tag: das tägliche Geschenk, dazu höchstens eine Mission mit Zellen
	_check(daily + (MetaData.CELL_MISSION_AMOUNT if MetaData.CELL_MISSION_CHANCE > 0.0 else 0) <= 10, "mehr als 10 kostenlose Kampfzellen am Tag möglich")
	# Pip soll etwas dauern: mit den freien Kämpfen frühestens am vierten Tag
	_check(int(MetaData.HERO_MODE_UNLOCK["pip"]["need"]) > 3 * daily / cost, "Pip ist mit den freien Kämpfen schon nach drei Tagen frei")
	# „Zurück zum Menü“ in der Heldenauswahl gibt das Bezahlte zurück (Save.pay_snapshot / pay_restore)
	Save.data["cells"] = {"date": Save.today(), "free": daily, "stock": 6, "used": 0}
	var e0 := Save.energy()
	var snap := Save.pay_snapshot()
	_check(Save.use_energy(MetaData.ENERGY_COST) and Save.energy() == e0 - MetaData.ENERGY_COST, "Energie wird beim Start nicht abgezogen")
	Save.pay_restore(snap)
	_check(Save.energy() == e0, "Zurück gibt die Energie nicht zurück")
	snap = Save.pay_snapshot()
	_check(Save.use_cells(), "Mehrspieler-Start geht nicht")
	Save.pay_restore(snap)
	_check(Save.cells_free() == daily and Save.cells_stock() == 6, "Zurück gibt die Kampfzellen nicht zurück")
	snap = Save.pay_snapshot()
	var runs0 := int(Save.surv().get("runs", 0)) if str(Save.surv().get("runs_date", "")) == Save.today() else 0
	_check(Save.survival_pay(), "Überleben-Start geht nicht")
	Save.pay_restore(snap)
	var runs1 := int(Save.surv().get("runs", 0)) if str(Save.surv().get("runs_date", "")) == Save.today() else 0
	_check(runs1 == runs0 and Save.cells_free() == daily, "Zurück gibt den freien Überleben-Lauf nicht zurück")
	Save.pay_restore({})
	_check(Save.energy() == e0, "leerer Stand ändert etwas")
	_offer()


## Heldenauswahl: Rein und raus lost nicht neu, erst ein begonnener Kampf (Save.start_offer / start_offer_used)
func _offer() -> void:
	for id in GameData.HERO_IDS:
		if not Save.data["unlocked"].has(id):
			Save.data["unlocked"].append(id)
	var team := Save.squad().slice(0, 7)
	Save.data["squad"] = Array(team)
	Save.start_offer_used()
	var first := Save.start_offer()
	_check(first.size() == 3 and first.all(func(id: String) -> bool: return team.has(id)), "Angebot hat nicht drei Helden der Aufstellung: %s" % [first])
	for i in 20:
		Save.pay_restore(Save.pay_snapshot())
		_check(Save.start_offer() == first, "Zurück und neu starten bringt andere Starthelden")
	# Umweg über die Aufstellung: ein Held raus rückt nur den nächsten nach, wieder rein stellt das Angebot wieder her
	Save.toggle_squad(first[0])
	var less := Save.start_offer()
	_check(not less.has(first[0]) and less[0] == first[1] and less[1] == first[2] and less.size() == 3, "Held aus der Aufstellung genommen: falsches Angebot %s" % [less])
	Save.toggle_squad(first[0])
	_check(Save.start_offer() == first, "Held raus und wieder rein lost neu")
	# Bleibt auch nach dem Schließen der App stehen: Spielstand einmal in den Text der Datei und zurück
	var cfg := ConfigFile.new()
	cfg.set_value("spiel", "data", Save.data)
	var again := ConfigFile.new()
	_check(again.parse(cfg.encode_to_text()) == OK, "Spielstand nicht lesbar")
	Save.data = again.get_value("spiel", "data")
	_check(Save.start_offer() == first, "Neustart der App lost neu")
	# „Neu mischen“: drei andere Helden, bleibt auch nach Zurück so; das freie Mischen kommt erst mit dem nächsten Kampf wieder
	var second := Save.start_offer_next(1)
	_check(second.size() == 3 and second.all(func(id: String) -> bool: return not first.has(id)), "Neu mischen zeigt wieder dieselben Helden: %s" % [second])
	_check(Save.start_offer() == second and int(Save.data["pick_mixed"]) == 1, "Neu mischen bleibt nicht stehen")
	Save.start_offer_used()
	_check(int(Save.data["pick_mixed"]) == 0, "freies Mischen kommt nach dem Kampfstart nicht wieder")
	# vier Helden in der Aufstellung: der eine andere ist sicher dabei
	Save.data["squad"] = Array(team.slice(0, 4))
	var four := Save.start_offer()
	var rest: Array = Save.squad().filter(func(id: String) -> bool: return not four.has(id))
	_check(rest.size() == 1 and Save.start_offer_next(1).has(rest[0]), "bei vier Helden fehlt der vierte nach dem Mischen")
	Save.start_offer_used()
	# Regeln: einmal frei, ohne Werbung danach nichts mehr
	var r := Reroll.new(true)
	_check(r.mode() == "frei", "erstes Mischen nicht frei")
	r.used = 1
	_check(r.mode() == ("video" if Ads.on else "leer"), "nach dem freien Mischen falscher Knopf: " + r.mode())
	# Kleine Aufstellung: nur so viele Karten wie Helden
	Save.data["squad"] = [first[1]]
	_check(Save.start_offer() == [first[1]], "Aufstellung mit einem Helden: falsches Angebot")
	Save.data["squad"] = Array(team)
	# Nach einem begonnenen Kampf wird neu gelost, und jeder Held kommt gleich oft dran
	var seen := {}
	for i in 1400:
		Save.data["pick_order"] = []
		for id in Save.start_offer():
			seen[id] = int(seen.get(id, 0)) + 1
	for id in team:
		_check(absf(int(seen.get(id, 0)) - 600.0) < 110.0, "%s kommt nicht gleich oft: %d statt etwa 600" % [id, int(seen.get(id, 0))])
	Save.start_offer_used()
	_check((Save.data["pick_order"] as Array).is_empty(), "nach dem Kampfstart bleibt das alte Angebot stehen")
