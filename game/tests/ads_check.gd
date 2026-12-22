extends Node
## Prüft die Werbung (Ads, AdRules, AdWindow; Plan vom 22.12.2026) mit der Testanzeige ohne Netz:
##   godot --headless --fixed-fps 60 --path game -- --werbungcheck
## Pflichtwerbung erst ab Level 25 und nur nach jedem zweiten Kampf, Abbrüche, ohne Netz sofort weiter, Kauf ab 1,99 €
## schaltet ab, Videos mit Tageskontingent, Energie und Talente. Der Spielstand bleibt unberührt.
## Ausgabe „WERBUNGCHECK ok“ oder „WERBUNGCHECK FEHLER …“.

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
	Tutorial.enabled = false
	_check(Ads.inst != null, "Werbung nicht eingerichtet")
	_rules()
	await _forced()
	await _videos()
	Ads.Placeholder.offline = false
	Save.data = saved_data
	Save.test_mode = saved_mode
	print("WERBUNGCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("WERBUNGCHECK FEHLER: ", msg)


func _fresh() -> void:
	Save.data = Save.default_data()


func _rules() -> void:
	_fresh()
	for i in 6:
		_check(not AdRules.count_fight(24), "Werbung vor Level 25")
	_check(not AdRules.count_fight(25), "Werbung schon nach dem ersten Kampf")
	_check(AdRules.count_fight(25), "keine Werbung nach dem zweiten Kampf")
	_check(AdRules.count_fight(25), "nicht gezeigte Werbung ist verfallen")
	AdRules.reset_count()
	AdRules.count_abort(30, 59.0)
	_check(int(AdRules.state()["fights"]) == 0, "früher Abbruch zählt")
	AdRules.count_abort(30, 61.0)
	_check(int(AdRules.state()["fights"]) == 1, "später Abbruch zählt nicht")
	# Kauf: 1,99 € schaltet ab, 0,99 € nicht
	for x in [["0,49 €", false], ["0,99 €", false], ["1,99 €", true], ["19,99 €", true]]:
		_fresh()
		AdRules.bought(x[0])
		_check(AdRules.is_free() == x[1], "Kauf für %s: werbefrei = %s" % [x[0], AdRules.is_free()])
	_check(not AdRules.count_fight(80) and not AdRules.count_fight(80), "Werbung trotz Kauf")
	_fresh()
	Save.gift_take("paket0")
	_check(not AdRules.is_free(), "0,99-€-Paket schaltet Werbung ab")
	Save.gift_take("tempo1")
	_check(AdRules.is_free(), "Kauf für 1,99 € im Shop schaltet nicht ab")
	# Kontingent je Tag
	_fresh()
	for i in 3:
		_check(AdRules.use("talent"), "Video %d gesperrt" % (i + 1))
	_check(not AdRules.use("talent") and AdRules.left("energie") == 3, "Kontingent stimmt nicht")
	AdRules.state()["date"] = "gestern"
	_check(AdRules.left("talent") == 3, "neues Kontingent am nächsten Tag fehlt")


func _window() -> AdWindow:
	for c in Ads.inst.get_children():
		if c is AdWindow and not c.is_queued_for_deletion():
			return c
	return null


func _wait(secs: float) -> void:
	await get_tree().create_timer(secs, true, false, true).timeout


## Pflichtwerbung nach dem Kampf: Ankündigung, Anzeige, nach 5 Sekunden schließbar, dann das Ergebnis
func _forced() -> void:
	_fresh()
	var n := [0]
	var then := func() -> void: n[0] += 1
	Ads.after_fight(30, true, then)
	_check(n[0] == 1 and _window() == null, "nach dem ersten Kampf geht es nicht sofort weiter")
	Ads.after_fight(30, false, then)
	_check(n[0] == 1 and _window() == null, "Anzeige kommt ohne Ankündigung")
	await _wait(AdRules.NOTE_SECS + 0.2)
	var w := _window()
	_check(w != null and w.kind == "pflicht", "Anzeige fehlt")
	if w == null:
		return
	w.close()
	_check(n[0] == 1, "Anzeige lässt sich sofort schließen")
	await _wait(AdWindow.SECS + 0.3)
	w.close()
	_check(n[0] == 2 and int(AdRules.state()["fights"]) == 0, "nach der Anzeige geht es nicht weiter")
	# ohne Netz: sofort weiter, der Zähler bleibt stehen
	Ads.Placeholder.offline = true
	Ads.after_fight(30, true, then)
	Ads.after_fight(30, true, then)
	_check(n[0] == 4 and _window() == null and int(AdRules.state()["fights"]) == 2, "ohne Netz hängt das Spiel")
	Ads.Placeholder.offline = false


func _finish_video() -> void:
	await get_tree().process_frame
	var w := _window()
	_check(w != null and w.kind == "video", "Video fehlt")
	if w:
		await _wait(AdWindow.SECS + 0.3)
		w.close()
		await get_tree().process_frame


## Freiwillige Videos: Energie im Fenster „Energie“, Talent ohne Stern, Energie zurück nach der Niederlage
func _videos() -> void:
	var menu: MainMenu = main.get("menu")
	_fresh()
	Save.data["energy"] = 3
	AdRules.count_fight(30)
	menu.open_energy()
	var board := menu._boards[-1] as EnergyBoard
	board._ad.pressed.emit()
	await _finish_video()
	_check(Save.energy() == 3 + AdRules.ENERGY and AdRules.left("energie") == 2, "Energie nach dem Video: %d" % Save.energy())
	_check(int(AdRules.state()["fights"]) == 0, "Video setzt den Zähler nicht zurück")
	AdRules.use("energie")
	AdRules.use("energie")
	board.bind()
	_check(not board._ad.visible, "Energie-Knopf trotz verbrauchtem Kontingent")
	board.close()
	_fresh()
	menu.sub_tab["upgrades"] = "talente"
	menu.show_tab("upgrades")
	await get_tree().process_frame
	var tab: Node = menu.find_children("*", "UpgradesTab", true, false).pop_back()
	_check(tab != null, "Talente nicht gefunden")
	if tab:
		tab._draw_by_video()
		await _finish_video()
		var sum := 0
		for id in MetaData.TALENTS.keys():
			sum += Save.talent_level(id)
		_check(sum == 1 and AdRules.left("talent") == 2, "Talent für Video: %d" % sum)
	menu.show_tab("kampf")
	_fresh()
	Save.data["energy"] = 0
	var r := ResultScreen.new(false, {"level": 30, "wave": 3, "waves": 9, "gold": 10, "cards": []})
	add_child(r)
	await get_tree().process_frame
	var b: AdButton = r.find_children("*", "AdButton", true, false).pop_back()
	_check(b != null, "Knopf „Energie zurück“ fehlt")
	if b:
		b.pressed.emit()
		await _finish_video()
		_check(Save.energy() == MetaData.ENERGY_COST and b._done, "Energie nicht zurückbekommen")
	r.queue_free()
