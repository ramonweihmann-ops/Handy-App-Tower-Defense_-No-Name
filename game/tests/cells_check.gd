extends Node
## Prüft die Regeln der Kampfzellen (Ausdauer des Mehrspielers, MetaData.CELL_*, Save.cells_*):
##   godot --headless --path game -- --zellencheck
## Geschenkte Zellen je Tag (verfallen), Kosten je Kampf, Vorrat, Tagesgrenze für den Vorrat, Pakete gegen Edelsteine,
## Gewinn beim ersten Aufstieg in eine Liga. Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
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
	# Aufstieg in eine Liga: einmal Zellen, beim zweiten Mal nicht
	var silver: int = MpData.LEAGUES[1]["from"]
	Save.data["cells"]["stock"] = 0
	Save.data["trophies"] = silver - 10
	Save.mp_record(1, [])
	_check(Save.trophies() >= silver and Save.cells_stock() == MetaData.CELL_LEAGUE_UP, "Aufstieg bringt keine Kampfzellen")
	Save.data["trophies"] = silver - 10
	Save.mp_record(1, [])
	_check(Save.cells_stock() == MetaData.CELL_LEAGUE_UP and int(Save.mp()["league_up"]) == 0, "zweiter Aufstieg in dieselbe Liga bringt noch einmal Zellen")
	# Im automatischen Test kostet nichts
	Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 0, "used": 0}
	Save.test_mode = true
	_check(Save.use_cells() and Save.cells_can_pay(), "im Test kostet ein Kampf Zellen")
	Save.test_mode = false
	# Pip: mit den freien Kämpfen nach drei Tagen im Team
	_check(int(MetaData.HERO_MODE_UNLOCK["pip"]["need"]) == 3 * daily / cost, "Pip ist mit den freien Kämpfen nicht nach drei Tagen frei")
