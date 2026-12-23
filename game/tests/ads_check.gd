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
	var ids := 0

	func initialize() -> void:
		calls.append("initialize")
	func set_request_configuration(_c: Dictionary, _ids: PackedStringArray) -> void:
		calls.append("config")
	func set_app_muted(_m: bool) -> void:
		pass
	func update(_c: Dictionary) -> void:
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
	g.open_privacy()
	_check(_called("privacy"), "Einwilligung lässt sich nicht ändern")
	g.queue_free()
	FakePlugin.calls.clear()
