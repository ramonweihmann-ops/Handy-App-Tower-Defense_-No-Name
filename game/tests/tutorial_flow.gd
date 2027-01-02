extends Node
## Spielt das Tutorial einmal ganz durch (ohne Fenster): nach dem Zurücksetzen Begrüßung und „Spielen“, den ersten
## geführten Kampf (Schild/Wellen/Plasma, Karte 1 mit Held, Energiekern, gestellte Superkarte, Superfähigkeit,
## Stufen-Kästchen, Luftschlag, Reparatur), eine Niederlage mit demselben Ablauf noch einmal, Rundgang Hauptmenü, Helden
## aufleveln, den zweiten geführten Kampf (Volta und Kalle, gestellte Karten bis zur Symbiose), Upgrades und Basislager
## nach dem zweiten Sieg bis zum Abschluss. Prüft jeden Schritt, die Sperren, die Geschenke (genau der Fehlbetrag) und
## die gestellten Karten mit jedem Starthelden.
## Aufruf: godot --headless --fixed-fps 60 --path game -- --tutflow

var main: Node
var tut: Tutorial
var _step := 0
var _wait := 0
var _fails: Array[String] = []
var _board: Control
var _again := false   # Schritt im nächsten Durchlauf wiederholen (Rundgänge, Warten)
var _count := 0
var _jump := -1       # nächster Schritt außer der Reihe
var _keep := {}       # Spielstand während der echten Kämpfe
var _log: Array = []  # dort gezeigte Hinweise mit Welle
var _log_key := ""
var _lost := false    # Niederlage im ersten Kampf schon durchgespielt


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
	_step = _jump if _jump >= 0 else _step + 1
	_jump = -1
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


func _pick() -> CardPick:
	return main._screen as CardPick


func _team() -> Array:
	return main.battle.heroes.map(func(h: Hero) -> String: return h.id)


func _pool_has(part: String) -> bool:
	return main._card_pool().any(func(c: Dictionary) -> bool: return str(c["key"]).contains(part))


## Kartenwahl nach dieser Welle öffnen
func _open_cards(wave: int) -> void:
	main._card_wave = wave
	main.pending_levelups = 1
	main._open_card_pick()


func _tap(pick: CardPick, r: Rect2) -> void:
	var tap := InputEventMouseButton.new()
	tap.button_index = MOUSE_BUTTON_LEFT
	tap.pressed = true
	tap.position = pick.off + r.get_center() * pick.s
	pick._gui_input(tap)


## Freie Wahl: die erste Karte dieser Art nehmen („“ = irgendeine außer der Spezialfähigkeit)
func _take(kind: String) -> void:
	for c in _pick().cards:
		if (kind == "" and not str(c["key"]).ends_with(":special")) or c["kind"] == kind:
			main._on_card_picked(c)
			return
	main._on_card_picked(_pick().cards[0])


## Wirkung, Titel und Meisterzeile jeder Karte jedes Helden sind in allen Sprachen übersetzt (nichts bleibt deutsch)
func _card_languages(pick: CardPick) -> void:
	var was := L.lang
	var seen := {}
	var left: Array = []
	for code in ["de", "en", "fr", "es", "it", "pt_BR", "nl", "pl", "tr"]:
		L._apply(code)
		var cards: Array = main._machine_cards() + [main._card_repair()]
		for id in GameData.HERO_IDS:
			var h := Hero.new()
			h.id = id
			h.data = GameData.HEROES[id]
			for mod in ["damage", "rate", "reload", "mag", "crit", "special"]:
				h.mods[mod] = 0
			cards.append_array(main._hero_cards(h))
			cards.append(main._card_add_hero(id))
			h.free()
		for c in cards:
			var txt: String = pick.face(c)["text"]
			if code == "de":
				seen[c["key"]] = txt
			elif _letters(txt) == _letters(seen[c["key"]]):
				left.append("%s %s" % [code, c["key"]])
	L._apply(was)
	_check(left.is_empty(), "karten-in-allen-sprachen %d %s" % [seen.size(), left.slice(0, 12)])


func _letters(s: String) -> String:
	return RegEx.create_from_string("[^A-Za-zÄÖÜäöüß]").sub(s, "", true)


## Gestellte Karte prüfen: richtig, in der Mitte, nur sie lässt sich nehmen, kein „Neu mischen“, Blase unter NEHMEN
func _staged(key: String) -> void:
	_expect("staged:" + key)
	var pick := _pick()
	_check(pick != null and pick.only == 1 and pick.cards.size() == 3 and str(pick.cards[1]["key"]) == key, "gestellt " + key)
	if pick == null or pick.only < 0:
		return
	_check(pick.mix == null and tut._shade.holes.size() == 2, "gestellt-kein-mischen")
	_check(tut._bubble.position.y >= pick.off.y + CardPick.OK_RECT.end.y * pick.s, "gestellt-blase-unter-nehmen")
	_tap(pick, pick.slot_rect(0))
	_tap(pick, pick.slot_rect(2))
	_check(main._screen == pick and pick._sel == 1, "gestellt-andere-gesperrt")
	_tap(pick, CardPick.OK_RECT)
	_check(main._screen != pick and main.cards_taken[-1] == key, "gestellt-genommen")


## Auf einen Pflichtschritt im laufenden Kampf warten (höchstens 20 s); true, sobald er da ist
func _reach(key: String) -> bool:
	if not tut._key.begins_with(key) and _count < 1200:
		_count += 1
		_again = true
		return false
	_expect(key)
	return true


## Echten Kampf beginnen (Spielstand nur für diesen Kampf)
func _play_start(lvl: int, hero: String) -> void:
	_keep = _keep.duplicate(true)
	Save.data["won_levels"] = ["N1"] if lvl == 2 else []
	Save.data["tut"] = {"picked": true}
	Save.data["energy"] = 50
	_log = []
	main.start_level(lvl)
	main._on_hero_picked(hero)
	main._apply_speed(1)


## Spielt den Kampf Bild für Bild: folgt jedem Hinweis nach kurzem Lesen und nimmt Karten. true = Kampf vorbei.
func _play_on() -> bool:
	_count += 1
	if main.state == "result" or _count > 30000:
		_check(main.state == "result", "echter-kampf-zu-ende")
		return true
	_again = true
	var key: String = tut._key
	if key != "" and key != _log_key:
		_log.append("%s %d" % [key.get_slice(":", 0) if key.begins_with("staged") else key.trim_suffix(":0"), main._card_wave if main.state == "cards" else main.battle.wave])
	_log_key = key
	if tut._t < 0.5 and key != "":
		return false
	if main.state == "cards":
		var pick := _pick()
		if pick and pick._age > pick._deal_end():
			main._on_card_picked(pick.cards[maxi(pick.only, 0)])
	elif tut._step.has("tour"):
		tut.tour_next()
	elif tut._step.get("action") is Callable:
		(tut._step["action"] as Callable).call()
	return false


func _log_has(want: Array) -> bool:
	return want.all(func(w: String) -> bool: return _log.has(w))


## Gestellte Karten mit jedem möglichen Starthelden, beide Kämpfe (ohne Anzeige, nur die Kartenlogik)
func _all_starters() -> void:
	var keep := Save.data.duplicate(true)
	var bad: Array = []
	for lvl in [1, 2]:
		for id in ["dusty", "iska", "brocken"]:
			if lvl == 1 and id == "brocken":
				continue
			Save.data["won_levels"] = ["N1"] if lvl == 2 else []
			Save.data["tut"] = {"picked": true}
			Save.data["energy"] = 50
			main.start_level(lvl)
			main._on_hero_picked(id)
			var got: Array = []
			for w in range(1, main.battle.total_waves):
				main._card_wave = w
				main.pending_levelups = 1
				main._open_card_pick()
				var pick := _pick()
				if pick.only >= 0:
					got.append(str(pick.cards[pick.only]["key"]))
				main._on_card_picked(pick.cards[maxi(pick.only, 0)])
			if got != ([id + ":ult"] if lvl == 1 else ["volta:special", "kalle:special", "sym:frostblitz"]):
				bad.append([lvl, id, got])
			main.battle.running = false
			main.show_menu()
	Save.data = keep
	_check(bad.is_empty(), "gestellt-alle-starthelden %s" % [bad])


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
			_check(Tutorial.guided(main) == 1, "geführter-kampf-1")
			_check(get_tree().paused and tut._shade.mode == "tour", "rundgang-kampf-pause-sperre")
		5:
			if _tour_through("kampf", 3):
				_check(not get_tree().paused, "rundgang-kampf-weiter")
				main.plasma._manual_cd = 0.0
		6:
			_check(tut._key == "", "kern-erst-ab-welle-2")
			_open_cards(1)
		7:
			_expect("card")
			# Kartenwahl (Entwurf B): jede mögliche Karte hat Kategorie, Titel, Wirkung; Antippen wählt aus
			var pick := _pick()
			_check(pick.cards.size() >= 2 and pick.only == -1, "kartenwahl-frei")
			_check(pick.cards.any(func(c: Dictionary) -> bool: return c["kind"] == "add_hero"), "karte-1-mit-held")
			_check(not pick.cards.any(func(c: Dictionary) -> bool: return str(c["key"]).ends_with(":ult")), "superkarte-noch-nicht")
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
			_card_languages(pick)
			_tap(pick, pick.slot_rect(0))
			_check(pick._sel == 0, "karte-antippen-waehlt")
			_take("add_hero")
		8:
			_check(bool(Save.data["tut"].get("card", false)) and main.battle.heroes.size() == 2, "karte-gewählt")
			main.battle.wave = 2
			main.plasma._manual_cd = 20.0   # muss trotzdem bereit sein
		9:
			if not _reach("core"):
				return false
			_check(get_tree().paused and tut._shade.mode == "catch", "kern-pause-sperre")
			tut._core_tap()
		10:
			_check(not get_tree().paused and bool(Save.data["tut"].get("core", false)), "kern-ausgelöst")
			_open_cards(2)
		11:
			_staged(main.battle.heroes[0].id + ":ult")
		12:
			# Superfähigkeit: Pflichtschritt, sobald „TIPPEN!“ erscheint (wartet auf die ersten Gegner)
			if not _reach("ult"):
				return false
			_check(get_tree().paused and tut._shade.mode == "catch", "super-pause-sperre")
			(tut._step["action"] as Callable).call()
		13:
			_check(not get_tree().paused and bool(Save.data["tut"].get("ult", false)) and tut._key != "ult", "super-ausgelöst")
			_open_cards(3)
		14:
			_expect("stufe")
			var p3 := _pick()
			_check(int(p3.cards[1]["stars"]) > 0 and p3.only == -1, "karte-3-mit-stufe")
			_take("")
		15:
			_check(bool(Save.data["tut"].get("stufe", false)), "stufe-gesehen")
			Tutorial.guide_crowd = 1
			main.battle.wave = 4
			tut._guide_at = -99.0
			main._booster_cd.fill(0.0)
		16:
			if not _reach("luft"):
				return false
			_check(get_tree().paused and tut._shade.mode == "catch", "luftschlag-pause-sperre")
			(tut._step["action"] as Callable).call()
		17:
			_check(not get_tree().paused and float(main._booster_cd[0]) > 0.0 and tut._key == "", "luftschlag-ausgelöst")
			main.battle.wave = 5
			tut._guide_at = -99.0
		18:
			if not _reach("heil"):
				return false
			(tut._step["action"] as Callable).call()
		19:
			_check(not get_tree().paused and float(main._booster_cd[1]) > 0.0, "reparatur-ausgelöst")
			if not _lost:
				# verloren: derselbe Ablauf kommt noch einmal
				_lost = true
				main._on_level_lost()
				main.show_menu()
				_jump = 43
		20:
			main._on_level_won()
		21:
			_expect("result1")
			main.show_menu()
		22:
			_expect("tour:menu:0")
		23:
			# letzte Station „Zu den Helden“ öffnet den Reiter Helden
			if _tour_through("menu", 5):
				_check(m.current_tab == "sammlung", "rundgang-menue-zu-den-helden")
		24:
			_expect("herocard")
			HeroBoard.start_hero = str(Save.data["tut"].get("hero", Save.squad()[0]))
			m.open_board("Artboard-seqx-c6i2.dc.html")
		25:
			_expect("levelup")
			_board = m._boards[-1]
			var id: String = (_board as HeroBoard).hero
			_check(Save.can_level_hero(id), "helden-geschenk")
			(_board as HeroBoard)._level_up()
		26:
			_check(Tutorial._held_done(), "held-aufgelevelt")
			m.close_board(_board)
			m.show_tab("kampf")
		27:
			_expect("play4")
			Save.data["energy"] = 50
			main.menu.play_selected()
			main._on_hero_picked("brocken" if Save.squad().has("brocken") else Save.squad()[0])
			_check(Tutorial.guided(main) == 2 and _team() == ["brocken", "volta", "kalle"], "kampf-2-verstärkung %s" % [_team()])
			_check(not Save.squad().has("volta") and not Save.squad().has("kalle"), "verstärkung-nur-geliehen")
		28:
			if not _reach("tour:hilfe:0"):
				return false
			_check(get_tree().paused, "verstärkung-pause")
		29:
			if _tour_through("hilfe", 2):
				_open_cards(1)
		30:
			_staged("volta:special")
		31:
			_open_cards(2)
		32:
			_check(tut._key == "" and _pick().only == -1 and not _pool_has("sym:") and not _pool_has("kalle:special"), "kampf-2-karte-2-frei")
			_take("")
		33:
			_open_cards(3)
		34:
			_staged("kalle:special")
		35:
			_open_cards(4)
		36:
			_check(_pick().only == -1 and not _pool_has("sym:"), "kampf-2-karte-4-frei")
			_take("")
		37:
			_open_cards(5)
		38:
			_staged("sym:frostblitz")
		39:
			_check(main.battle.symbioses.has("frostblitz"), "symbiose-aktiv")
			_open_cards(6)
		40:
			_check(_pick().only == -1, "kampf-2-karte-6-frei")
			_take("")
		41:
			main._on_level_won()
		42:
			_jump = 46
		43:
			# nach der Niederlage
			Save.data["energy"] = 50
			m.close_all_boards()
			m._close_modal()
			main.menu.play_selected()
			main._on_hero_picked("iska")
		44:
			_check(Tutorial.guided(main) == 1 and not bool(Save.data["tut"].get("core", false)), "nach-niederlage-von-vorn")
			_expect("tour:kampf:0")
			tut.tour_skip()
			_open_cards(2)
		45:
			_staged("iska:ult")
			_jump = 20
		46:
			_expect("result2")
			main.show_menu()
		47:
			_expect("nav#upgrades")
			Save.data["gold"] = 0   # Geschenk prüfen: Gold fürs Ausbauen
			m.show_tab("upgrades")
		48:
			# Rundgang Upgrades: „Überspringen“ beendet nur den Rundgang
			_expect("tour:upgrades:0")
			tut.tour_skip()
		49:
			_check(bool(Save.data["tut"].get("tour_upgrades", false)) and Tutorial.active(), "rundgang-upgrades-übersprungen")
			_expect("tech")
			var u := m._mock as UpgradesTab
			_check(Save.can_buy_tech_id(u.selected), "werft-geschenk")
			u.buy_selected()
		50:
			_check(Save.tech_count() == 1, "werft-ausgebaut")
		51:
			_expect("nav#basis")
			Save.data["gold"] = 0
			m.show_tab("basis")
		52:
			_expect("tour:basis:0")
		53:
			if _tour_through("basis", 5):
				_expect("base01")
				m.open_building("01")
		54:
			_expect("build01")
			_check(Save.base_can_upgrade("01"), "basis-geschenk")
			Save.base_upgrade("01")
		55:
			# Hinweis im Gebäudefenster: Lager und Abholen (kein Pflichtklick, „Alles klar“)
			_expect("tour:lager")
			_check(tut._shade.holes.size() == 2, "lager-zwei-stellen")
			tut.tour_next()
		56:
			_check(bool(Save.data["tut"].get("tour_lager", false)), "lager-hinweis-gesehen")
			m.close_board(m._boards[-1])
		57:
			_expect("done")
			tut.finish()
		58:
			_check(not Tutorial.active(), "abgeschlossen")
			m.show_tab("kampf")
		59:
			# Was die Führung schon erklärt hat, kommt nicht noch einmal als Tipp
			_check(tut._key == "", "keine-alten-tipps")
			for n in range(3, 7):
				Save.data["won_levels"].append("N%d" % n)
		60:
			# freiwilliger Tipp auf später Freigeschaltetes: „Alles klar“ = nie wieder
			_expect("tip:spielmodi")
			tut.tip_close()
		61:
			_check(int(Save.data["tut"]["tips"].get("spielmodi", 0)) == -1 and tut._key == "", "tipp-alles-klar")
			_all_starters()
			Tutorial.guide_crowd = 4
			_keep = Save.data
			_play_start(1, "dusty")
		62:
			# echter erster Kampf ohne Eingriff: Jeder Hinweis kommt von selbst und in der richtigen Welle
			if not _play_on():
				return false
			_check(_log_has(["tour:kampf 1", "card 1", "core 2", "staged 2", "ult 3", "stufe 3", "luft 4", "heil 5"]), "echter-kampf-1 %s" % [_log])
			_play_start(2, "iska")
		63:
			if not _play_on():
				return false
			_check(_log_has(["tour:hilfe 1", "staged 1", "staged 3", "staged 5"]), "echter-kampf-2 %s" % [_log])
			main.show_menu()
			Save.data = _keep
		64:
			# „Spielstand zurücksetzen“ (Einstellungen) startet die Führung wieder von vorn
			m.open_settings()
		65:
			_check(tut._key == "", "einstellungen-frei")
			Save.reset()
			m.selected_level = 1
			m.close_all_boards()
			m.show_tab("kampf")
		66:
			# Begrüßung: „Ohne Hilfe spielen“ schaltet die Führung und auch die Tipps ab
			_expect("tour:start", "(nach dem Zurücksetzen)")
			tut.tour_skip()
		67:
			_check(not Tutorial.active() and not Tutorial.tips_on() and tut._key == "", "ohne-hilfe-keine-tipps")
			return true
	return false
