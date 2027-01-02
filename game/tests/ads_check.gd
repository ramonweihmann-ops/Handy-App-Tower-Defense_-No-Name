extends Node
## Prüft die Werbung (Ads, AdRules, AdWindow; Plan vom 22.12.2026) mit der Testanzeige ohne Netz:
##   godot --headless --fixed-fps 60 --path game -- --werbungcheck
## Pflichtwerbung erst ab Level 25 und nur nach jedem zweiten Kampf, Abbrüche, ohne Netz sofort weiter, Kauf ab 1,99 €
## schaltet ab, Videos mit Tageskontingent, Energie und Talente. Dazu die Google-Anbindung (AdsGoogle) mit einer
## nachgebauten Android-Bibliothek. Der Spielstand bleibt unberührt.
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
	await _mix()
	await _age()
	await _google()
	Ads.Placeholder.offline = false
	Save.data = saved_data
	Save.test_mode = saved_mode
	print("WERBUNGCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("WERBUNGCHECK FEHLER: ", msg)


func _fresh(age := "ab18") -> void:
	Save.data = Save.default_data()
	if age != "":
		AdRules.set_age(age)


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


## „Neu mischen“ in der Kartenwahl: erst frei, dann zwei Videos, dazwischen ist nichts antippbar; der Kampf ist angehalten
func _mix() -> void:
	_fresh()
	Save.data["won_levels"] = ["N1"]
	main.start_level(1, false)
	main._on_hero_picked("dusty")
	main.pending_levelups = 1
	main._open_card_pick()
	var w := main._screen as CardPick
	_check(w != null and w.mix_button.mode == "frei", "Mischen nicht frei")
	if w == null:
		return
	w.mix_button.pressed.emit()
	_check(w.mix_button.mode == "video" and w.mix_button.left == 2, "nach dem freien Mischen kein Video-Knopf")
	# ohne Netz: nichts verbraucht, Karten bleiben
	var held: Array = main._keys(w.cards)
	Ads.Placeholder.offline = true
	w.mix_button.pressed.emit()
	Ads.Placeholder.offline = false
	_check(main.mix.used == 1 and w.mix_button._miss and not w.locked and main._keys(w.cards) == held, "Video ohne Netz verbraucht etwas")
	for i in 2:
		held = main._keys(w.cards)
		w.mix_button.pressed.emit()
		_check(w.locked and get_tree().paused and main._keys(w.cards) == held, "während des Videos nicht gesperrt")
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = true
		tap.position = w.off + CardPick.OK_RECT.get_center() * w.s
		w._gui_input(tap)
		_check(main._screen == w, "Karte lässt sich während des Videos nehmen")
		await _finish_video()
		_check(main.mix.used == 2 + i and not w.locked and main._keys(w.cards) != held, "Video %d mischt nicht" % (i + 1))
	_check(w.mix_button.mode == "leer", "mehr als zwei Videos je Kampf")
	# Mehrspieler, Überleben und Weltraumschlacht: nur das freie Mischen
	_check(Reroll.new(false, 1).mode() == "leer", "Video trotz Rangliste")
	# ohne beantwortete Altersfrage keine Videos im Kampf
	_fresh("")
	_check(Reroll.new(true, 1).mode() == "leer", "Altersfrage mitten im Kampf")
	get_tree().paused = false
	main.show_menu()
	await get_tree().process_frame


## Freiwillige Videos: Energie im Fenster „Energie“, Talent ohne Stern, Energie zurück nach der Niederlage
func _videos() -> void:
	var menu: MainMenu = main.get("menu")
	_fresh()
	Save.data["energy"] = 3
	AdRules.count_fight(30)
	Save.free_refill = true
	menu.open_energy()
	_check((menu._boards[-1] as EnergyBoard)._ad == null, "Video neben dem kostenlosen Auffüllen")
	menu.close_all_boards()
	Save.free_refill = false   # ab hier wie nach der Testphase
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
	Save.free_refill = MetaData.GIFT_PHASE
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
	# Shop: Die Gratis-Heldenkarte gibt es erst nach dem Video
	menu.show_tab("shop")
	await get_tree().process_frame
	var shop: Node = menu._mock
	var hero := str(Save.shop_daily()["heroes"][0])
	var had := Save.hero_cards(hero)
	shop._buy_daily(0)
	_check(Save.hero_cards(hero) == had, "Gratis-Karte schon vor dem Video")
	await _finish_video()
	_check(Save.hero_cards(hero) > had and bool(Save.shop_daily()["bought"][0]), "Gratis-Karte fehlt nach dem Video")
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


func _ask_board() -> AgeBoard:
	var b := Ads.inst._ask
	return b if is_instance_valid(b) and not b.get_parent().is_queued_for_deletion() else null


## Knopf der Altersfrage wirklich antippen (0 = unter 18, 1 = ab 18)
func _tap_age(i: int, early := false) -> void:
	var b := _ask_board()
	if b == null:
		return
	while early == false and b.t < AgeBoard.LOCK:
		await get_tree().process_frame
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = b.off + (b._hits[i][0] as Rect2).get_center() * b.s
		b._gui_input(e)


## Pips Altersfrage: einmal im Menü ab Level 5, nie über einem anderen Fenster, vor dem ersten Video, änderbar
func _age() -> void:
	var menu: MainMenu = main.get("menu")
	menu.close_all_boards()
	_fresh("")
	Ads.at_menu(menu)
	_check(_ask_board() == null, "Altersfrage schon vor Level 5")
	Save.data["max_level"] = 5
	_check(Save.max_level() == 5, "Level 5 lässt sich nicht nachstellen")
	menu.open_energy()
	Ads.at_menu(menu)
	_check(_ask_board() == null, "Altersfrage über einem offenen Fenster")
	Ads.at_menu(menu)
	menu.close_all_boards()
	_check(is_instance_valid(menu._success), "Feier der Gratis-Karte fehlt")
	await _wait(0.6)
	_check(_ask_board() == null, "Altersfrage platzt in eine Belohnungsfeier")
	while is_instance_valid(menu._success) and not menu._success.is_queued_for_deletion():
		menu._success.done.emit()
	await _wait(0.6)
	_check(_ask_board() != null, "Altersfrage kommt nicht, sobald das Fenster zu ist")
	Ads.at_menu(menu)
	_check(_ask_board() != null and Ads.inst.find_children("*", "AgeBoard", true, false).size() == 1, "Altersfrage fehlt oder doppelt")
	await _frames()
	_tap_age(1, true)
	_check(AdRules.age() == "", "Antwort durch einen zu schnellen Tipp")
	AdRules.count_fight(30)
	var n := [0]
	Ads.after_fight(30, true, func() -> void: n[0] += 1)
	_check(n[0] == 1 and _window() == null, "Pflichtwerbung ohne Altersangabe")
	await _tap_age(0)
	_check(AdRules.age() == "unter18" and AdRules.is_minor() and _ask_board() == null, "Antwort „unter 18“ nicht gespeichert")
	await get_tree().process_frame
	Ads.at_menu(menu)
	_check(_ask_board() == null, "Altersfrage kommt noch einmal")
	# ändern in den Einstellungen
	menu.open_settings()
	await get_tree().process_frame
	var set_ := menu._boards[-1] as SettingsBoard
	# mehrere Zeilen an derselben Stelle: der Rahmen darf keine Lücke haben und nicht über die Seite ragen
	set_._add_row("Probe", Callable())
	var rows: Array = set_._bg_rows.rows.duplicate()
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for i in range(1, rows.size()):
		_check(absf(float(rows[i][0]) - float(rows[i - 1][1])) < 0.1, "Lücke im Rahmen der Einstellungen bei %.1f" % rows[i][0])
	_check(set_.to_screen(Vector2(0, rows[0][0] + ComicWindow.SHADOW_TOP)).y > -1.0 and set_.to_screen(Vector2(0, rows[-1][1] - ComicWindow.SHADOW_BOTTOM)).y < set_.size.y + 1.0, "Einstellungen ragen über den Bildschirm")
	_check(set_._age_row != null and set_._age_row.value == "unter 18", "Zeile „Altersangabe“ fehlt")
	set_._age_row.pressed.emit()
	await _tap_age(1)
	_check(AdRules.age() == "ab18" and set_._age_row.value == "18 oder älter", "Altersangabe lässt sich nicht ändern")
	menu.close_all_boards()
	# freiwilliges Video ohne Angabe: erst die Frage, dann läuft es weiter
	_fresh("")
	var out := []
	Ads.video(func(ok: bool) -> void: out.append(ok))
	_check(_ask_board() != null and _window() == null, "Video ohne Altersfrage")
	await _tap_age(0)
	await _finish_video()
	_check(out == [true], "nach der Altersfrage kein Video: %s" % [out])
	_fresh()


## Nachbau der Android-Bibliothek: gleiche Namen, Meldungen und Aufrufe wie poing-godot-admob 5.1.0
class FakePlugin:
	extends RefCounted
	signal on_initialization_complete(status: Dictionary)
	signal on_consent_info_updated_success
	signal on_consent_info_updated_failure(e: Dictionary)
	signal on_consent_form_load_success_listener(uid: int)
	signal on_consent_form_load_failure_listener(e: Dictionary)
	signal on_consent_form_dismissed(uid: int, e: Dictionary)
	signal on_interstitial_ad_loaded(uid: int)
	signal on_interstitial_ad_failed_to_load(uid: int, e: Dictionary)
	signal on_interstitial_ad_showed_full_screen_content(uid: int)
	signal on_interstitial_ad_dismissed_full_screen_content(uid: int)
	signal on_interstitial_ad_failed_to_show_full_screen_content(uid: int, e: Dictionary)
	signal on_rewarded_ad_loaded(uid: int)
	signal on_rewarded_ad_failed_to_load(uid: int, e: Dictionary)
	signal on_rewarded_ad_showed_full_screen_content(uid: int)
	signal on_rewarded_ad_dismissed_full_screen_content(uid: int)
	signal on_rewarded_ad_failed_to_show_full_screen_content(uid: int, e: Dictionary)
	signal on_rewarded_ad_user_earned_reward(uid: int, item: Dictionary)
	static var calls: Array = []
	static var status := 0
	static var privacy := 0
	static var minor := []   # mit welcher Altersangabe Google gefragt und eingestellt wurde
	var ids := 0

	func initialize() -> void:
		calls.append("initialize")
	func set_request_configuration(c: Dictionary, _ids: PackedStringArray) -> void:
		minor.append(int(c["tag_for_under_age_of_consent"]))
		calls.append("config")
	func set_app_muted(_m: bool) -> void:
		pass
	func update(c: Dictionary) -> void:
		minor.append(c["tag_for_under_age_of_consent"])
		calls.append("update")
	func get_consent_status() -> int:
		return status
	func get_privacy_options_requirement_status() -> int:
		return privacy
	func load_consent_form() -> void:
		calls.append("form")
	func show_privacy_options_form() -> void:
		calls.append("privacy")
	func create() -> int:
		ids += 1
		return ids - 1
	func load(unit: String, _r: Dictionary, _k: PackedStringArray, uid: int) -> void:
		calls.append("load:%s:%d" % [unit.get_slice("/", 1), uid])
	func destroy(uid: int) -> void:
		calls.append("destroy:%d" % uid)
	func show(uid: int) -> void:
		calls.append("show:%d" % uid)


func _frames() -> void:
	for i in 3:
		await get_tree().process_frame


func _called(what: String) -> bool:
	var i := FakePlugin.calls.find(what)
	if i >= 0:
		FakePlugin.calls.remove_at(i)
	return i >= 0


func _google() -> void:
	_check(not AdsGoogle.available(), "Google-Bibliothek ohne Android-Bau gefunden")
	_check(not AdsGoogle.OWN_LIVE and AdsGoogle.UNITS == AdsGoogle.TEST_UNITS, "echte Anzeigen sind schon eingeschaltet")
	var own: Array = AdsGoogle.OWN_UNITS.values()
	_check(own.size() == 2 and own[0] != own[1] and str(own[0]).get_slice("/", 0) == str(own[1]).get_slice("/", 0),
		"eigene Kennungen passen nicht zusammen: %s" % [own])
	var parts := {}
	var g := AdsGoogle.new(func(n: String) -> Object:
		if not parts.has(n):
			parts[n] = FakePlugin.new()
		return parts[n])
	add_child(g)
	var ads: FakePlugin = parts["PoingGodotAdMob"]
	var consent: FakePlugin = parts["PoingGodotAdMobConsentInformation"]
	var forms: FakePlugin = parts["PoingGodotAdMobUserMessagingPlatform"]
	var full: FakePlugin = parts["PoingGodotAdMobInterstitialAd"]
	var video: FakePlugin = parts["PoingGodotAdMobRewardedAd"]
	_check(FakePlugin.calls.is_empty() and not g.ready("pflicht"), "Google wird vor der Einwilligung angesprochen")
	_fresh("")
	g.start()
	_check(FakePlugin.calls.is_empty() and g.state == AdsGoogle.OFF, "Google wird vor der Altersfrage angesprochen")
	_fresh()
	# kein Netz bei der Einwilligung: keine Werbung, später neuer Versuch
	g.start()
	g.start()
	_check(_called("update") and FakePlugin.calls.is_empty(), "Einwilligung nicht genau einmal geprüft")
	consent.on_consent_info_updated_failure.emit({})
	await _frames()
	_check(g.state == AdsGoogle.OFF and FakePlugin.calls.is_empty(), "Werbung ohne geklärte Einwilligung gestartet")
	# Einwilligung nötig: erst das Fenster, dann die Bibliothek
	g.start()
	FakePlugin.status = 2
	consent.on_consent_info_updated_success.emit()
	await _frames()
	_check(_called("update") and _called("form") and FakePlugin.calls.is_empty(), "Einwilligungsfenster nicht geladen")
	forms.on_consent_form_load_success_listener.emit(0)
	await _frames()
	_check(_called("show:0") and not _called("initialize"), "Einwilligungsfenster nicht gezeigt")
	FakePlugin.status = 3
	FakePlugin.privacy = 2
	forms.on_consent_form_dismissed.emit(0, {})
	await _frames()
	_check(_called("initialize") and g.privacy_needed(), "Bibliothek nach der Einwilligung nicht gestartet")
	ads.on_initialization_complete.emit({})
	await _frames()
	_check(_called("config") and _called("load:1033173712:0") and _called("load:5224354917:0"), "Anzeigen nicht vorgeladen")
	_check(not g.ready("pflicht") and not g.ready("video"), "Anzeige bereit, bevor sie geladen ist")
	# Pflichtwerbung: laden, zeigen, schließen, nächste vorladen
	var out := []
	var done := func(ok: bool) -> void: out.append(ok)
	full.on_interstitial_ad_loaded.emit(0)
	video.on_rewarded_ad_loaded.emit(0)
	await _frames()
	_check(g.ready("pflicht") and g.ready("video"), "geladene Anzeige nicht bereit")
	g.show_ad("pflicht", done)
	_check(_called("show:0") and not g.ready("video"), "Anzeige nicht gezeigt oder zweite gleichzeitig möglich")
	full.on_interstitial_ad_showed_full_screen_content.emit(0)
	await _wait(AdsGoogle.SHOW_SECS + 0.5)
	_check(out.is_empty(), "Spiel läuft weiter, während die Anzeige noch offen ist")
	full.on_interstitial_ad_dismissed_full_screen_content.emit(0)
	await _frames()
	_check(out == [true] and _called("load:1033173712:1"), "nach der Anzeige geht es nicht weiter: %s" % [out])
	# Video ohne Prämie, dann mit Prämie (auch wenn sie kurz nach dem Schließen gemeldet wird)
	g.show_ad("video", done)
	video.on_rewarded_ad_showed_full_screen_content.emit(0)
	video.on_rewarded_ad_dismissed_full_screen_content.emit(0)
	await _wait(AdsGoogle.REWARD_SECS + 0.3)
	_check(out == [true, false], "abgebrochenes Video gibt Belohnung: %s" % [out])
	video.on_rewarded_ad_loaded.emit(1)
	await _frames()
	g.show_ad("video", done)
	video.on_rewarded_ad_dismissed_full_screen_content.emit(1)
	await _frames()
	video.on_rewarded_ad_user_earned_reward.emit(1, {})
	await _wait(AdsGoogle.REWARD_SECS + 0.3)
	_check(out == [true, false, true], "Video gibt keine Belohnung: %s" % [out])
	# Anzeige erscheint nie: das Spiel darf nicht hängen
	full.on_interstitial_ad_loaded.emit(1)
	await _frames()
	g.show_ad("pflicht", done)
	await _wait(AdsGoogle.SHOW_SECS + 0.3)
	_check(out == [true, false, true, false], "Spiel hängt, wenn die Anzeige nicht erscheint: %s" % [out])
	# Laden schlägt fehl: neuer Versuch nach einer Pause
	FakePlugin.calls.clear()
	full.on_interstitial_ad_failed_to_load.emit(2, {})
	await _wait(5.0)
	_check(FakePlugin.calls.is_empty(), "neuer Versuch ohne Pause")
	await _wait(AdsGoogle.RETRY[0] - 4.0)
	_check(_called("load:1033173712:3"), "kein neuer Versuch nach dem Fehlschlag")
	# Verfallene Anzeige: weg damit und neu laden
	full.on_interstitial_ad_loaded.emit(3)
	await _frames()
	g.max_age_ms = 0
	OS.delay_msec(5)
	_check(not g.ready("pflicht") and _called("destroy:3") and _called("load:1033173712:4"), "verfallene Anzeige wird noch gezeigt")
	# Rückkehr ins Spiel und Menü: fast verfallene Anzeige gegen eine frische tauschen, frische behalten
	FakePlugin.calls.clear()
	full.on_interstitial_ad_loaded.emit(4)
	await _frames()
	OS.delay_msec(5)
	g.notification(NOTIFICATION_APPLICATION_RESUMED)
	_check(_called("destroy:4") and _called("load:1033173712:5"), "verfallene Anzeige nach der Rückkehr nicht erneuert")
	g.max_age_ms = 55 * 60 * 1000
	full.on_interstitial_ad_loaded.emit(5)
	await _frames()
	g.start()
	_check(g.ready("pflicht") and FakePlugin.calls.is_empty(), "frische Anzeige verworfen: %s" % [FakePlugin.calls])
	# nach einem Fehlschlag: im Menü früh neu laden, aber nicht sofort; die alte Wartezeit lädt nicht noch einmal
	full.on_interstitial_ad_failed_to_load.emit(5, {})
	await _frames()
	g.start()
	_check(FakePlugin.calls.is_empty(), "sofort nach dem Fehlschlag neu geladen")
	g.retry_early_ms = 0
	OS.delay_msec(5)
	g.start()
	g.start()
	_check(_called("load:1033173712:6") and FakePlugin.calls.is_empty(), "nach dem Fehlschlag im Menü nicht genau einmal geladen: %s" % [FakePlugin.calls])
	await _wait(AdsGoogle.RETRY[1] + 1.0)
	_check(FakePlugin.calls.is_empty(), "alte Wartezeit lädt noch einmal")
	g.open_privacy()
	_check(_called("privacy"), "Einwilligung lässt sich nicht ändern")
	# Altersangabe: ab 18 ohne Kennzeichnung; geändert auf unter 18 wird alles verworfen und gekennzeichnet neu geladen
	_check(FakePlugin.minor == [false, false, -1], "Kennzeichnung ab 18 falsch: %s" % [FakePlugin.minor])
	FakePlugin.calls.clear()
	FakePlugin.minor.clear()
	AdRules.set_age("unter18")
	_check(not g.ready("video"), "Anzeige nach geänderter Altersangabe noch bereit")
	g.start()
	_check(_called("destroy:6") and _called("update") and g.state == AdsGoogle.ASKING, "Vorgeladenes nicht verworfen")
	# mitten in der Antwort noch einmal geändert und zurück
	AdRules.set_age("ab18")
	FakePlugin.status = 1
	consent.on_consent_info_updated_success.emit()
	await _frames()
	_check(_called("update") and not _called("config"), "alte Antwort gilt für die neue Altersangabe")
	AdRules.set_age("unter18")
	consent.on_consent_info_updated_success.emit()
	await _frames()
	consent.on_consent_info_updated_success.emit()
	await _frames()
	_check(FakePlugin.minor == [true, false, true, 1] and g.state == AdsGoogle.RUNNING and not _called("initialize"),
		"Kennzeichnung unter 18 falsch: %s" % [FakePlugin.minor])
	_check(_called("load:1033173712:7"), "nach der Änderung wird nichts geladen: %s" % [FakePlugin.calls])
	g.queue_free()
	FakePlugin.calls.clear()
