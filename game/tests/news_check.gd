extends Node
## Prüft „Was ist neu?“ und den Hinweis auf die Challenge (NewsBoard, MainMenu.maybe_show_news, Tutorial „challenge“):
##   godot --headless --fixed-fps 60 --path game -- --newscheck
## Einmal je Update, nur für Spieler von vorher, nie zusammen mit dem Tagesangebot, Blättern, Zeile in den Einstellungen;
## Dazu die Auswahl „Spielmodi“ hinter dem großen Spielen-Knopf (_modes).
## Hinweis erst nach Level 10, höchstens zweimal, wegtippbar, vorbei nach der ersten Kiste. Spielstand bleibt unberührt.
## Ausgabe „NEWSCHECK ok“ oder „NEWSCHECK FEHLER …“.

var main: Node
var failed := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	while main.get("state") != "menu" or main.get("menu") == null:
		await get_tree().process_frame
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.no_write = true
	Save.test_mode = false
	Tutorial.enabled = true
	await _window()
	await _hint()
	await _modes()
	Save.data = saved_data
	Save.test_mode = saved_mode
	print("NEWSCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("NEWSCHECK FEHLER: ", msg)


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Spielstand eines Spielers von vorher: Tutorial fertig, bis Level lvl gewonnen
func _old_player(lvl: int) -> void:
	Save.data = Save.default_data()
	Save.data["tut"] = {"done": true, "ult": true}
	for n in range(1, lvl):
		Save.data["won_levels"].append("N%d" % n)
	Save.data["max_level"] = lvl
	Save.data["news_seen"] = ""


func _top() -> Control:
	var m: MainMenu = main.menu
	return m._boards[-1] if not m._boards.is_empty() else null


func _window() -> void:
	var m: MainMenu = main.menu
	m.close_all_boards()
	# neuer Spieler: kein Fenster, auch nicht nach der Führung
	Save.data = Save.default_data()
	_check(not m.maybe_show_news(), "Fenster beim neuen Spieler in der Führung")
	Save.data["tut"] = {"done": true}
	_check(not m.maybe_show_news(), "Fenster beim neuen Spieler nach der Führung")
	# Spieler von vorher: einmal, und das Tagesangebot kommt erst beim nächsten Mal
	_old_player(5)
	main.show_menu()
	_check(_top() is NewsBoard and m._boards.size() == 1, "Fenster nach dem Update fehlt oder ist nicht allein")
	_check(Save.data["news_seen"] == NewsBoard.ID, "Fenster nicht als gesehen gemerkt")
	if _top() is NewsBoard:
		var nb := _top() as NewsBoard
		await _frames(2)
		_check(nb.max_scroll() > 0.0 and nb._content > 400.0, "Inhalt lässt sich nicht blättern")
		var wheel := InputEventMouseButton.new()
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		wheel.pressed = true
		for i in 40:
			nb._gui_input(wheel)
		_check(is_equal_approx(nb.scroll, nb.max_scroll()), "Blättern endet nicht am Ende")
		nb.close()
		await _frames(2)
	_check(m._boards.is_empty(), "Fenster schließt nicht")
	main.show_menu()
	_check(m._boards.size() == 1 and not _top() is NewsBoard, "beim zweiten Mal nicht das Tagesangebot")
	m.close_all_boards()
	main.show_menu()
	_check(m._boards.is_empty(), "Fenster oder Angebot kommt ein weiteres Mal")
	# noch mitten in der Führung: erst danach
	_old_player(2)
	Save.data["tut"] = {}
	_check(not m.maybe_show_news(), "Fenster mitten in der Führung")
	# Bilder und Texte vollständig
	for sec in NewsBoard.ENTRIES:
		for it in sec[3]:
			_check(str(it[3]) == "" or ResourceLoader.exists(str(it[3])), "Bild fehlt: %s" % it[3])
	for k in NewsBoard.ROWS:
		for f in NewsBoard.ROWS[k][0]:
			_check(ResourceLoader.exists(f), "Bild fehlt: %s" % f)
	# Zeile in den Einstellungen
	_old_player(5)
	m.open_settings()
	var rows := _top().find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is SettingsBoard.NewsRow)
	_check(rows.size() == 1, "Zeile „Was ist neu?“ fehlt in den Einstellungen")
	if rows.size() == 1:
		(rows[0] as SettingsBoard.NewsRow).pressed.emit()
		_check(_top() is NewsBoard and m._boards.size() == 1, "Zeile öffnet das Fenster nicht")
	m.close_all_boards()


## Startmenü frisch aufbauen, etwas warten und den gezeigten Tipp nennen
func _tip_now(tut: Tutorial) -> String:
	tut._tip_end(false)
	tut._tip_cool = ""
	main.menu.show_tab("kampf")
	await _frames(6)
	return tut._tip


func _hint() -> void:
	var tut: Tutorial = null
	for c in main.get_children():
		if c is Tutorial:
			tut = c
	if tut == null:
		_check(false, "Tutorial fehlt")
		return
	var others := {}
	for id in Tutorial.TIP_ORDER:
		if id != "challenge":
			others[id] = -1
	var prep := func(lvl: int) -> void:
		_old_player(lvl)
		Save.data["news_seen"] = NewsBoard.ID
		Save.data["tut"]["tips"] = others.duplicate()
	prep.call(10)
	_check(await _tip_now(tut) == "", "Hinweis vor dem Sieg in Level 10")
	prep.call(11)
	_check(await _tip_now(tut) == "challenge", "Hinweis nach Level 10 fehlt")
	_check(bool(tut._step.get("dim", false)) and str(tut._step.get("chip", "")) == "Neu", "Hinweis ohne Abdunklung oder Schild „Neu“")
	_check(await _tip_now(tut) == "challenge", "Hinweis kommt kein zweites Mal")
	_check(await _tip_now(tut) == "", "Hinweis kommt öfter als zweimal")
	prep.call(11)
	await _tip_now(tut)
	tut.tip_close()
	_check(await _tip_now(tut) == "", "Hinweis kommt nach „Alles klar“ wieder")
	prep.call(11)
	Save.chal()["games"] = 1
	_check(await _tip_now(tut) == "", "Hinweis trotz gespielter Kiste")
	# dem Hinweis gefolgt: Spielmodi geöffnet
	prep.call(11)
	await _tip_now(tut)
	main.menu.open_board("Spielmodi.dc.html")
	await _frames(4)
	_check(int(Save.data["tut"]["tips"].get("challenge", 0)) == -1, "Hinweis nach dem Öffnen der Spielmodi nicht erledigt")
	main.menu.close_all_boards()


# --- Auswahl „Spielmodi“ -------------------------------------------------------------------

## Mitte einer Fläche (Mockup-Punkte) antippen, wie ein Finger
func _tap(b: MockView, at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = b.to_screen(at)
		b._gui_input(e)


## SPIELEN auf der Startseite antippen; gibt die geöffnete Auswahl zurück
func _open_modes() -> ModesBoard:
	var m: MainMenu = main.menu
	m.close_all_boards()
	m.show_tab("kampf")
	await _frames(3)
	for b in m._mock.buttons():
		if str(b.info["href"]) == "#kampf" and float(b.info["rect"][1]) < 740.0:
			m._mock.button_pressed.emit(b.info)
			break
	await _frames(3)
	return _top() as ModesBoard


func _modes() -> void:
	var m: MainMenu = main.menu
	Tutorial.enabled = false
	_old_player(5)
	m.selected_level = 5
	var b := await _open_modes()
	if b == null:
		_check(false, "SPIELEN öffnet die Auswahl nicht")
		return
	for x in m._mock.buttons():
		_check(str(x.info["label"]) != "Spielmodi", "Symbol „Modi“ noch auf der Startseite")
	_check(b.picked == "kampagne", "Kampagne nicht vorausgewählt")
	# gesperrte Modi lassen sich nicht auswählen
	for id in ["challenge", "ueberleben", "raum"]:
		_tap(b, b.card_rect(id).get_center())
		_check(b.picked == "kampagne", "gesperrter Modus auswählbar: " + id)
	_tap(b, b.card_rect("multi").get_center())
	_check(b.picked == "multi", "Mehrspieler nicht auswählbar")
	# neu geöffnet steht wieder die Kampagne da
	b = await _open_modes()
	_check(b.picked == "kampagne", "Auswahl bleibt auf dem letzten Modus stehen")
	# ohne Energie bleibt die Auswahl offen, das Nachladen liegt darüber
	Save.data["energy"] = 0
	Save.data["energy_at"] = Save._now()
	var started: Array = []
	var on_play := func(l: int, h: bool) -> void: started.append([l, h])
	for c in m.play_requested.get_connections():
		m.play_requested.disconnect(c["callable"])
	m.play_requested.connect(on_play)
	_tap(b, HomeScreen.PLAY.get_center())
	_check(started.is_empty() and m._boards.size() == 2 and m._boards[0] == b, "ohne Energie: Auswahl zu oder Kampf gestartet")
	m.close_board(m._boards[-1])
	Save.data["energy"] = 30
	await _frames(2)
	_tap(b, HomeScreen.PLAY.get_center())
	_check(started == [[5, false]] and m._boards.is_empty(), "Kampagne startet nicht das gewählte Level: %s" % [started])
	# jeder Modus öffnet sein Fenster
	_old_player(40)
	Save.cells()["stock"] = 20
	var want_of := {"multi": null, "challenge": ChallengeBoard, "ueberleben": SurvivalBoard, "raum": SpaceBoard}
	for id in want_of:
		b = await _open_modes()
		_tap(b, b.card_rect(id).get_center() - Vector2(0, 20))
		_check(b.picked == id, "nicht auswählbar: " + id)
		await _frames(2)
		_tap(b, HomeScreen.PLAY.get_center())
		var want: Variant = want_of[id]
		_check(m._boards.size() == 1 and _top() != b and (want == null or is_instance_of(_top(), want)), "falsches Fenster: " + id)
	# Werkstatt direkt aus der Karte; Reiterleiste schließt die Auswahl
	b = await _open_modes()
	_tap(b, b.card_rect("ueberleben").end - Vector2(60, 20))
	_check(_top() is SurvivalBoard, "Werkstatt öffnet nicht")
	b = await _open_modes()
	_check(b._nav != null and b._nav.size.y > 0.0, "Reiterleiste fehlt")
	m.close_all_boards()
