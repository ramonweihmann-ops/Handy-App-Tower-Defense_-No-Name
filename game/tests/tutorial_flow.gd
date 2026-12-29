extends Node
## Spielt das Tutorial einmal ganz durch (ohne Fenster): nach dem Zurücksetzen Begrüßung und „Spielen“,
## den ersten Kampf (Heldenwahl, Rundgang Kampfbildschirm, Energiekern, Karte mit Superkarte,
## Superfähigkeit, Sieg), Rundgang Hauptmenü, Helden aufleveln, Rundgang Upgrades (übersprungen),
## Tech-Werft, Rundgang Basislager, Ausbauen, Lager-Hinweis bis zum Abschluss. Prüft jeden Schritt,
## die Sperre im Kampf und die Geschenke (genau der Fehlbetrag).
## Aufruf: godot --headless --fixed-fps 60 --path game -- --tutflow

var main: Node
var tut: Tutorial
var _step := 0
var _wait := 0
var _fails: Array[String] = []
var _board: Control
var _again := false   # Schritt im nächsten Durchlauf wiederholen (Rundgänge, Warten)
var _count := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	if _wait > 0:
		_wait -= 1
		return
	if _step == 0 and main.state != "menu":
		return
	if tut == null:
		for c in main.get_children():
			if c is Tutorial:
				tut = c
	_again = false
	if _run():
		print("TUTFLOW fertig, fehler: ", _fails)
		get_tree().quit()
		return
	if _again:
		_wait = 1
		return
	_step += 1
	_count = 0
	_wait = 4


func _expect(key: String, what := "") -> void:
	var ok := tut._key.begins_with(key)
	print("TUTFLOW %-12s %s %s" % [key, "ok" if ok else "FEHLER (jetzt: %s, zustand %s)" % [tut._key, main.state], what])
	if not ok:
		_fails.append(key)


func _check(ok: bool, what: String) -> void:
	print("TUTFLOW %-12s %s" % [what, "ok" if ok else "FEHLER"])
	if not ok:
		_fails.append(what)


## Rundgang mit dem grünen Knopf durchtippen; true, sobald er erledigt ist (Zahl der Stationen prüfen)
func _tour_through(tour: String, stops: int) -> bool:
	if tut._key.begins_with("tour:" + tour):
		_count += 1
		tut.tour_next()
		_again = _count <= stops
		return false
	_check(_count == stops and bool(Save.data["tut"].get("tour_" + tour, false)), "rundgang-%s %d/%d" % [tour, _count, stops])
	return true


func _play_and_win() -> void:
	main.menu.play_selected()
	main._on_hero_picked(Save.squad()[0])
	main._on_level_won()


## Großen Spielen-Knopf der Startseite antippen (nur, solange kein Fenster offen ist)
func _home_play(m: MainMenu) -> void:
	if not m._boards.is_empty():
		return
	for b in m._mock.buttons():
		if str(b.info["href"]) == "#kampf" and float(b.info["rect"][1]) < 740.0:
			m._mock.button_pressed.emit(b.info)
			return


func _run() -> bool:
	var m: MainMenu = main.menu
	match _step:
		0:
			Save.reset()
			Save.data["energy"] = 0   # Geschenk prüfen: fehlende Energie für den ersten Kampf
			# Fenster vom Start (z. B. Tagesangebot aus dem vorigen Spielstand) schließen
			m.close_all_boards()
			m._close_modal()
			main.show_menu()
		1:
			_expect("tour:start")
			tut.tour_next()
		2:
			if _count == 0:
				_expect("play1")
				_check(Save.energy() >= MetaData.ENERGY_COST, "energie-geschenk")
			# SPIELEN öffnet erst die Auswahl; dort zeigt die Führung noch einmal auf den gelben Knopf
			_home_play(m)
			_again = not tut._key.begins_with("go1") and _count < 30
			_count += 1
			if _again:
				return false
			_expect("go1")
			var modes := m._boards[-1] as ModesBoard
			_check(modes != null and modes.picked == "kampagne", "kampagne-vorausgewählt")
			modes.go()
			_check(m._boards.is_empty(), "auswahl-zu")
		3:
			_expect("pick")
			main._on_hero_picked(Save.squad()[0])
		4:
			_check(bool(Save.data["tut"].get("picked", false)), "held-gewählt")
			_expect("tour:kampf:0")
			_check(get_tree().paused and tut._shade.mode == "tour", "rundgang-kampf-pause-sperre")
		5:
			if _tour_through("kampf", 7):
				_check(not get_tree().paused, "rundgang-kampf-weiter")
				main.plasma._manual_cd = 0.0
		6:
			_expect("core")
			_check(get_tree().paused and tut._shade.mode == "catch", "kern-pause-sperre")
			tut._core_tap()
		7:
			_check(not get_tree().paused and bool(Save.data["tut"].get("core", false)), "kern-ausgelöst")
			main.pending_levelups = 1
			main._open_card_pick()
		8:
			_expect("card")
			# Kartenwahl (Entwurf B): jede mögliche Karte hat Kategorie, Titel, Wirkung; Antippen wählt aus
			var pick: CardPick = main._screen as CardPick
			_check(pick != null and pick.cards.size() >= 2, "kartenwahl-offen")
			if pick:
				var pool: Array = main._machine_cards() + [main._card_repair()]
				for h in main.battle.heroes:
					pool.append_array(main._hero_cards(h))
				for id in GameData.HERO_IDS:
					pool.append(main._card_add_hero(id))
				var bad: Array = []
				for c in pool:
					var f: Dictionary = pick.face(c)
					if not CardPick.CATS.has(f.get("cat", "")) or str(f["title"]) == "" or str(f["short"]) == "" or str(f["text"]) == "":
						bad.append(c["key"])
				_check(bad.is_empty(), "karten-gesichter %d %s" % [pool.size(), bad])
				var tap := InputEventMouseButton.new()
				tap.button_index = MOUSE_BUTTON_LEFT
				tap.pressed = true
				tap.position = pick.off + pick.slot_rect(0).get_center() * pick.s
				pick._gui_input(tap)
				_check(pick._sel == 0, "karte-antippen-waehlt")
			# im Tutorial ist immer eine Superkarte dabei; die nehmen wir
			var ult := {}
			for c in main._roll_cards(3):
				if str(c["key"]).ends_with(":ult"):
					ult = c
			_check(not ult.is_empty(), "superkarte-dabei")
			main._on_card_picked(ult if not ult.is_empty() else main._roll_cards(3)[0])
		9:
			_check(bool(Save.data["tut"].get("card", false)), "karte-gewählt")
		10:
			# Superfähigkeit: Pflichtschritt, sobald „TIPPEN!“ erscheint (wartet auf die ersten Gegner)
			if not tut._key.begins_with("ult") and _count < 900:
				_count += 1
				_again = true
				return false
			_expect("ult")
			_check(get_tree().paused and tut._shade.mode == "catch", "super-pause-sperre")
			(tut._step["action"] as Callable).call()
		11:
			_check(not get_tree().paused and bool(Save.data["tut"].get("ult", false)) and tut._key != "ult", "super-ausgelöst")
			main._on_level_won()
		12:
			_expect("result1")
			main.show_menu()
		13:
			_expect("tour:menu:0")
		14:
			# letzte Station „Zu den Helden“ öffnet den Reiter Helden
			if _tour_through("menu", 5):
				_check(m.current_tab == "sammlung", "rundgang-menue-zu-den-helden")
		15:
			_expect("herocard")
			HeroBoard.start_hero = str(Save.data["tut"].get("hero", Save.squad()[0]))
			m.open_board("Artboard-seqx-c6i2.dc.html")
		16:
			_expect("levelup")
			_board = m._boards[-1]
			var id: String = (_board as HeroBoard).hero
			_check(Save.can_level_hero(id), "helden-geschenk")
			(_board as HeroBoard)._level_up()
		17:
			_check(Tutorial._held_done(), "held-aufgelevelt")
			m.close_board(_board)
			m.show_tab("kampf")
		18:
			_expect("play4")
			_play_and_win()
		19:
			_expect("result2")
			main.show_menu()
		20:
			_expect("nav#upgrades")
			Save.data["gold"] = 0   # Geschenk prüfen: Gold fürs Ausbauen
			m.show_tab("upgrades")
		21:
			# Rundgang Upgrades: „Überspringen“ beendet nur den Rundgang
			_expect("tour:upgrades:0")
			tut.tour_skip()
		22:
			_check(bool(Save.data["tut"].get("tour_upgrades", false)) and Tutorial.active(), "rundgang-upgrades-übersprungen")
			_expect("tech")
			var u := m._mock as UpgradesTab
			_check(Save.can_buy_tech_id(u.selected), "werft-geschenk")
			u.buy_selected()
		23:
			_check(Save.tech_count() == 1, "werft-ausgebaut")
			m.show_tab("kampf")
		24:
			_expect("play5")
			_play_and_win()
		25:
			_expect("result3")
			main.show_menu()
		26:
			_expect("nav#basis")
			Save.data["gold"] = 0
			m.show_tab("basis")
		27:
			_expect("tour:basis:0")
		28:
			if _tour_through("basis", 5):
				_expect("base01")
				m.open_building("01")
		29:
			_expect("build01")
			_check(Save.base_can_upgrade("01"), "basis-geschenk")
			Save.base_upgrade("01")
		30:
			# Hinweis im Gebäudefenster: Lager und Abholen (kein Pflichtklick, „Alles klar“)
			_expect("tour:lager")
			_check(tut._shade.holes.size() == 2, "lager-zwei-stellen")
			tut.tour_next()
		31:
			_check(bool(Save.data["tut"].get("tour_lager", false)), "lager-hinweis-gesehen")
			m.close_board(m._boards[-1])
		32:
			_expect("done")
			tut.finish()
		33:
			_check(not Tutorial.active(), "abgeschlossen")
			m.show_tab("kampf")
		34:
			# freiwilliger Tipp nach dem Tutorial: „Alles klar“ = nie wieder
			_expect("tip:taeglich")
			tut.tip_close()
		35:
			_check(int(Save.data["tut"]["tips"].get("taeglich", 0)) == -1 and tut._key == "", "tipp-alles-klar")
			m.show_tab("shop")
		36:
			m.show_tab("kampf")
		37:
			# nächster Tipp; ihm folgen (Glücksrad öffnen) = nie wieder
			_expect("tip:gluecksrad")
			_check(not tut._key.begins_with("tip:taeglich"), "tipp-kommt-nicht-wieder")
			m.open_board("Artboard-zqpq.dc.html")
		38:
			_check(int(Save.data["tut"]["tips"].get("gluecksrad", 0)) == -1, "tipp-befolgt")
			m.close_board(m._boards[-1])
		39:
			# „Spielstand zurücksetzen“ (Einstellungen) startet die Führung wieder von vorn
			m.open_settings()
		40:
			_check(tut._key == "", "einstellungen-frei")
			Save.reset()
			m.selected_level = 1
			m.close_all_boards()
			m.show_tab("kampf")
		41:
			# Begrüßung: „Ohne Hilfe spielen“ schaltet die Führung und auch die Tipps ab
			_expect("tour:start", "(nach dem Zurücksetzen)")
			tut.tour_skip()
		42:
			_check(not Tutorial.active() and not Tutorial.tips_on() and tut._key == "", "ohne-hilfe-keine-tipps")
			return true
	return false
