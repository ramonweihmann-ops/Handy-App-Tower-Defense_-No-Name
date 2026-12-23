extends Node
## Prüft die geschenkten Käufe der Testphase (MetaData.TEST_OFFERS, Save.gift_*):
##   godot --headless --path game -- --geschenkcheck
## Jedes Echtgeld-Angebot schreibt genau das gut, was im Mockup steht; „einmal“ gibt es einmal, „täglich“ einmal am
## Tag; Edelstein-Pakete beim ersten Mal doppelt; Champion-Angebote schalten den Helden frei; das Starterpaket
## kommt an drei Tagen; der Premium-Pass zahlt abgeholte Stufen nach; der Zähler im Spielstand stimmt.
## Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
## Ausgabe „GESCHENKCHECK ok“ oder „GESCHENKCHECK FEHLER …“.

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
	print("GESCHENKCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("GESCHENKCHECK FEHLER: ", msg)


## So tun, als sei ein neuer Tag angebrochen
func _next_day() -> void:
	var g := Save.gifts()
	for id in g["day"]:
		g["day"][id] = "2000-01-01"
	g["starter"]["date"] = "2000-01-01"


func _cards() -> int:
	var n := 0
	for id in Save.data["heroes"]:
		n += int(Save.data["heroes"][id]["cards"])
	return n


## Summe einer Belohnungsart in der Liste für die Erfolgsmeldung
func _sum(items: Array, type: String) -> int:
	var n := 0
	for it in items:
		if str(it["type"]) == type and not it.has("label"):
			n += int(it["amount"])
	return n


func _run() -> void:
	# Jedes Angebot hat Name, Preis und eine bekannte Grenze; jeder Preis-Knopf im Shop hat ein Angebot
	for id in MetaData.TEST_OFFERS:
		var o: Dictionary = MetaData.TEST_OFFERS[id]
		_check(o.has("name") and o.has("price") and str(o["limit"]) in ["once", "daily", "starter", "tempo"], "Angebot %s unvollständig" % id)
	for k in MetaData.GEM_PACKS.size():
		_check(not MetaData.test_offer("paket%d" % k).is_empty(), "Edelstein-Paket %d fehlt" % k)
	_check(MetaData.test_offer("paket9").is_empty() and Save.gift_block("gibtsnicht") == "none", "unbekanntes Angebot wird angenommen")

	# Edelstein-Paket: beim ersten Mal doppelt, einmal am Tag, danach einfach
	var gems := Save.gems()
	var got := Save.gift_take("paket2")
	_check(_sum(got, "gems") == 1100 and Save.gems() == gems + 1100, "Paket 550: erstes Mal nicht doppelt")
	_check(Save.gift_block("paket2") == "today" and Save.gift_take("paket2").is_empty() and Save.gems() == gems + 1100, "Paket 550 zweimal am selben Tag")
	_check(Save.gift_block("paket3") == "", "anderes Paket ist mit gesperrt")
	_next_day()
	got = Save.gift_take("paket2")
	_check(_sum(got, "gems") == 550 and Save.gems() == gems + 1650, "Paket 550: am zweiten Tag nicht einfach")
	_check(Save.gift_count("paket2") == 2, "Zähler der Pakete stimmt nicht")

	# Einmalige Angebote: Werbefrei Plus (Gold und Edelsteine), danach nie wieder
	var gold := Save.gold()
	gems = Save.gems()
	got = Save.gift_take("werbefrei-plus")
	_check(Save.gold() == gold + 10000 and Save.gems() == gems + 300 and got.size() == 2, "Werbefrei Plus falsch verbucht")
	_next_day()
	_check(Save.gift_block("werbefrei-plus") == "once" and Save.gift_take("werbefrei-plus").is_empty(), "Werbefrei Plus ein zweites Mal")
	# 3× Tempo: läuft eine Zeit lang, in der Zeit „aktiv“; danach wieder zu haben, Edelsteine nur zum Erstkauf
	Save.data["tempo3_until"] = 0
	_check(not Save.tempo3_active(), "3× Tempo ohne Kauf an")
	gems = Save.gems()
	got = Save.gift_take("tempo0")
	var left := Save.tempo3_until() - int(Time.get_unix_time_from_system())
	_check(_sum(got, "gems") == 20 and Save.tempo3_active() and left > 86000 and left <= 86400, "3× Tempo 24 Std. falsch")
	_check(Save.gift_block("tempo0") == "active" and Save.gift_block("tempo1") == "active" and Save.gift_take("tempo1").is_empty(),
		"3× Tempo ein zweites Mal, während es läuft")
	Save.data["tempo3_until"] = 1   # abgelaufen
	_check(not Save.tempo3_active() and Save.gift_block("tempo0") == "", "abgelaufenes 3× Tempo nicht wieder zu haben")
	got = Save.gift_take("tempo0")
	_check(got.is_empty() and Save.tempo3_active(), "3× Tempo: zweites Mal mit Edelsteinen oder ohne Tempo")
	Save.data["tempo3_until"] = 1
	Save.gift_take("tempo1")
	Save.data["tempo3_until"] = 1
	Save.gift_take("tempo2")
	_check(Save.tempo3_until() == -1 and Save.gift_block("tempo0") == "once" and Save.gift_block("tempo2") == "once",
		"3× Tempo für immer falsch")
	_check(Save.gems() == gems + 20 + 50 + 100, "3× Tempo: Edelsteine zum Erstkauf falsch")

	# Talentsterne: einmal am Tag
	var stars := Save.stars()
	Save.gift_take("talentsterne")
	Save.gift_take("talentsterne")
	_check(Save.stars() == stars + 5 and Save.gift_block("talentsterne") == "today", "Talentsterne nicht einmal am Tag")
	_next_day()
	_check(Save.gift_block("talentsterne") == "", "Talentsterne am nächsten Tag gesperrt")

	# Geschenkpaket: vier Teile, Karten landen bei Helden
	var cards := _cards()
	gold = Save.gold()
	got = Save.gift_take("sonder")
	_check(got.size() == 4 and Save.gold() == gold + 30000 and _cards() == cards + 50, "Geschenkpaket falsch verbucht")

	# Champion-Angebot: Held kommt dazu, Edelsteine und Karten; ein Held, den man schon hat, kommt nicht doppelt
	_check(not Save.hero_unlocked("lynx"), "Lynx ist im neuen Spielstand schon frei")
	gems = Save.gems()
	cards = _cards()
	got = Save.gift_take("lynx")
	_check(Save.hero_unlocked("lynx") and Save.gems() == gems + 750 and _cards() == cards + 60, "Champion-Angebot Lynx falsch verbucht")
	_check(got.size() == 3 and str(got[0].get("hero", "")) == "lynx", "Lynx fehlt in der Erfolgsmeldung")
	Save.data["unlocked"].append("volta")
	got = Save.gift_take("volta")
	_check(got.size() == 2 and Save.data["unlocked"].count("volta") == 1, "Volta doppelt freigeschaltet")

	# Tagesangebot: einmal am Tag, Preis und Inhalt nach dem Monatsplan
	cards = _cards()
	var deal: Dictionary = MetaData.DAILY_DEAL_TIERS[MetaData.daily_deal_tier()]
	_check(MetaData.test_offer("kartentruhe")["price"] == deal["price"], "Tagesangebot: falscher Preis für heute")
	Save.gift_take("kartentruhe")
	_check(_cards() == cards + _sum(deal["items"], "cards") and Save.gift_block("kartentruhe") == "today", "Tagesangebot falsch verbucht")
	# Monatsplan: für alle gleich (gleicher Startwert = gleicher Plan), etwa ⅓ der Tage 2,99 €,
	# höchstens 2 Tage am Stück 2,99 € und 3 Tage am Stück 1,99 €
	var plan_ok := MetaData.daily_deal_plan(2027, 1) == MetaData.daily_deal_plan(2027, 1)
	var differs := false
	for y in range(2026, 2036):
		for mo in range(1, 13):
			var plan := MetaData.daily_deal_plan(y, mo)
			var n := MetaData.days_in_month(y, mo)
			plan_ok = plan_ok and plan.size() == n and plan.count(1) == n / 3 and MetaData._deal_runs_ok(plan)
			differs = differs or plan != MetaData.daily_deal_plan(2027, 1)
	_check(plan_ok and differs, "Monatsplan des Tagesangebots hält die Regeln nicht ein")
	_check(MetaData.days_in_month(2028, 2) == 29 and MetaData.days_in_month(2027, 2) == 28, "Februar falsch")
	print("GIFT tagesangebot heute ", deal["price"], " plan ", plan_ok)

	# Starterpaket: drei Tage, je Tag eine Belohnung, Brocken kommt mit
	_check(Save.starter_days() == 0 and not Save.hero_unlocked("brocken"), "Starterpaket startet nicht bei null")
	var brocken := Save.hero_cards("brocken")
	got = Save.gift_take("starter")
	_check(Save.hero_unlocked("brocken") and Save.hero_cards("brocken") == brocken + 10 and Save.starter_days() == 1, "Starterpaket Tag 1 falsch")
	_check(Save.gift_block("starter") == "today" and Save.gift_take("starter").is_empty(), "Starterpaket zwei Tage auf einmal")
	_next_day()
	var iska := Save.hero_cards("iska")
	got = Save.gift_take("starter")
	_check(Save.hero_cards("iska") == iska + 20 and _sum(got, "energy") == 30 and Save.starter_days() == 2, "Starterpaket Tag 2 falsch")
	_next_day()
	stars = Save.stars()
	got = Save.gift_take("starter")
	_check(Save.stars() == stars + 3 and _sum(got, "gems") == 100 and Save.starter_days() == 3, "Starterpaket Tag 3 falsch")
	_next_day()
	_check(Save.gift_block("starter") == "once" and Save.gift_count("starter") == 1, "Starterpaket ein zweites Mal")

	# Prime: Schalter an, nichts zu zeigen, einmal
	_check(not Save.has_prime() and is_equal_approx(Save.loot_mult(), 1.0), "Prime im neuen Spielstand schon aktiv")
	got = Save.gift_take("prime")
	_check(Save.has_prime() and got.is_empty() and Save.gift_block("prime") == "once" and Save.gift_count("prime") == 1, "Prime falsch verbucht")
	_check(is_equal_approx(Save.loot_mult(), 1.5), "Prime bringt nicht +50 % Gold und Heldenkarten")

	# Premium-Pass: abgeholte Stufen bekommen die Premium-Belohnung nachträglich, spätere Stufen beim Abholen
	Save.data["pass_points"] = 3 * MetaData.PASS_POINTS_PER_LEVEL
	Save.claim_pass(1)   # Stufe 1: Gold
	Save.claim_pass(2)   # Stufe 2: Edelsteine
	gold = Save.gold()
	gems = Save.gems()
	got = Save.gift_take("pass")
	var p1 := int(MetaData.pass_reward(1, true)["amount"])
	var p2 := int(MetaData.pass_reward(2, true)["amount"])
	_check(bool(Save.data["pass_premium"]) and Save.gold() == gold + p1 and Save.gems() == gems + p2, "Premium-Pass zahlt abgeholte Stufen nicht nach")
	_check(_sum(got, "gold") == p1 and _sum(got, "gems") == p2, "Premium-Pass: Erfolgsmeldung stimmt nicht mit der Gutschrift")
	_check(Save.gift_block("pass") == "once", "Premium-Pass ein zweites Mal")

	# Wer Prime und Premium schon hat (Testkonto „Alles freigeschaltet“), bekommt sie nicht noch einmal angeboten
	Save.data = Save.full_data()
	_check(Save.gift_block("prime") == "once" and Save.gift_block("pass") == "once", "Testkonto bekommt Prime oder Premium noch einmal")
	_check(Save.gift_block("paket0") == "", "Testkonto bekommt keine Edelstein-Pakete")
