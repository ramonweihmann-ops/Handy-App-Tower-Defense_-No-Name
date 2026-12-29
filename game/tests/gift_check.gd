extends Node
## Prüft die geschenkten Käufe der Testphase (Offers, Save.gift_*):
##   godot --headless --path game -- --geschenkcheck
## Jedes Echtgeld-Angebot schreibt genau das gut, was im Mockup steht; „einmal“ gibt es einmal, „täglich“ einmal am
## Tag; Edelstein-Pakete beim ersten Mal doppelt; Champion-Pakete schalten den gewählten Helden frei; das
## Starterpaket kommt an drei Tagen; Mengen wachsen in Siegen und sind rund; Aktionen folgen dem Kalender; der Premium-Pass zahlt abgeholte Stufen nach; der Zähler im Spielstand stimmt.
## Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
## Ausgabe „GESCHENKCHECK ok“ oder „GESCHENKCHECK FEHLER …“.

var failed := false


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.data = Save.default_data()
	Save.test_mode = false
	Save.no_write = true
	Offers.fake_now = _at("2026-12-30T12:00:00")   # Mittwoch in der Woche mit dem vierten Montag
	_run()
	Offers.fake_now = 0
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.no_write = false
	print("GESCHENKCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("GESCHENKCHECK FEHLER: ", msg)


func _at(when: String) -> int:
	return Time.get_unix_time_from_datetime_string(when)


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
	for id in Offers.IDS:
		var o := Offers.offer(id)
		_check(o.has("name") and str(o["price"]).ends_with(" €") and str(o["limit"]) in ["once", "daily", "week", "weekend", "starter", "tempo",
			"days", "hero", "all"], "Angebot %s unvollständig" % id)
	_amounts()
	_calendar()
	for k in MetaData.GEM_PACKS.size():
		_check(not Offers.offer("paket%d" % k).is_empty(), "Edelstein-Paket %d fehlt" % k)
	_check(Offers.offer("paket9").is_empty() and Save.gift_block("gibtsnicht") == "none", "unbekanntes Angebot wird angenommen")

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

	# Level-Paket: öffnet sich mit dem Level, bleibt danach kaufbar, einmal
	Save.data["max_level"] = 9
	_check(Save.gift_block("level10") == "level" and Save.gift_take("level10").is_empty(), "Level-10-Paket vor Level 10 zu haben")
	Save.data["max_level"] = 62
	_check(Save.gift_block("level10") == "" and Save.gift_block("level30") == "" and Save.gift_block("level60") == "", "Level-Pakete auf Level 62 gesperrt")
	var cards := _cards()
	var gold := Save.gold()
	gems = Save.gems()
	stars = Save.stars()
	got = Save.gift_take("level10")
	_check(got.size() == 4 and Save.gold() == gold + Offers.gold(10, 62) and _cards() == cards + Offers.cards(3, 62) and Save.gems() == gems + 400
		and Save.stars() == stars + 5, "Level-10-Paket falsch verbucht")
	_check(Save.gift_block("level10") == "once", "Level-10-Paket ein zweites Mal")
	Save.data["max_level"] = 12

	# Champion-Paket: der gewählte Held kommt dazu und bekommt die Karten; jeden gibt es einmal
	gems = Save.gems()
	got = Save.gift_take("champ-gross", "biker")
	_check(Save.hero_unlocked("biker") and not Save.hero_unlocked("nerd") and Save.gems() == gems + 500
		and Save.hero_cards("biker") == Offers.hero_cards(6, 12) and str(got[0].get("hero", "")) == "biker", "Champion-Paket mit Biker falsch verbucht")
	_check(Offers.missing("champ-gross") == ["nerd", "agent"] and Save.gift_block("champ-gross") == "", "Champion-Paket nach dem ersten Kauf gesperrt")
	Save.gift_take("champ-gross", "biker")   # schon im Team: dann kommt der nächste, nie ein doppelter
	_check(Save.data["unlocked"].count("biker") == 1 and Save.hero_unlocked("nerd"), "Champion-Paket gibt einen Helden doppelt")
	Save.gift_take("champ-gross", "agent")
	_check(Save.gift_block("champ-gross") == "once" and Save.gift_take("champ-gross", "agent").is_empty(), "Champion-Paket ohne Helden zu haben")

	# Helden-Sammlung: alle, die noch fehlen; für die drei, die man hat, der Preis in Edelsteinen zurück
	gems = Save.gems()
	got = Save.gift_take("sammlung")
	_check(Save.gems() == gems + 500 + 3 * 1200 and got.size() == 4 and Offers.missing("sammlung").is_empty(), "Helden-Sammlung falsch verbucht")
	_check(Save.gift_block("sammlung") == "once" and Save.gift_block("champ-klein") == "once", "Helden-Sammlung oder Champion-Paket danach noch zu haben")
	for id in Offers.COLLECTION:
		_check(Save.data["unlocked"].count(id) == 1, "%s nicht genau einmal freigeschaltet" % id)
		Save.data["unlocked"].erase(id)

	# Tagesangebot: einmal am Tag, Preis und Inhalt nach dem Monatsplan
	cards = _cards()
	var deal := Offers.offer("kartentruhe")
	_check(str(deal["price"]) == ["1,99 €", "2,99 €"][MetaData.daily_deal_tier()], "Tagesangebot: falscher Preis für heute")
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

	# Starterpaket: drei Tage, je Tag eine Belohnung
	_check(Save.starter_days() == 0, "Starterpaket startet nicht bei null")
	gold = Save.gold()
	cards = _cards()
	got = Save.gift_take("starter")
	_check(Save.gold() == gold + Offers.gold(3, 12) and _cards() == cards + Offers.cards(2, 12) and _sum(got, "gems") == 150 and Save.starter_days() == 1,
		"Starterpaket Tag 1 falsch")
	_check(Save.gift_block("starter") == "today" and Save.gift_take("starter").is_empty(), "Starterpaket zwei Tage auf einmal")
	_next_day()
	_check(Offers.home_big() == "starter", "Starterpaket Tag 2 steht nicht auf der Hauptseite")
	got = Save.gift_take("starter")
	_check(_sum(got, "energy") == 30 and _sum(got, "cards") == Offers.cards(2, 12) and Save.starter_days() == 2, "Starterpaket Tag 2 falsch")
	_next_day()
	stars = Save.stars()
	got = Save.gift_take("starter")
	_check(Save.stars() == stars + 3 and _sum(got, "gems") == 150 and Save.starter_days() == 3, "Starterpaket Tag 3 falsch")
	_next_day()
	_check(Save.gift_block("starter") == "once" and Save.gift_count("starter") == 1, "Starterpaket ein zweites Mal")

	# Prime: 30 Tage, endet von selbst, danach wieder zu haben; wer es ohne Ende hat, behält es
	_check(not Save.has_prime() and is_equal_approx(Save.loot_mult(), 1.0), "Prime im neuen Spielstand schon aktiv")
	got = Save.gift_take("prime")
	_check(Save.has_prime() and got.is_empty() and Save.gift_block("prime") == "active" and Save.prime_days_left() == 30, "Prime falsch verbucht")
	_check(is_equal_approx(Save.loot_mult(), 1.5), "Prime bringt nicht +50 % Gold und Heldenkarten")
	Save.data["prime_until"] = 1
	_check(not Save.has_prime() and Save.gift_block("prime") == "" and is_equal_approx(Save.loot_mult(), 1.0), "abgelaufenes Prime gilt noch")
	Save.data.erase("prime_until")
	_check(Save.has_prime() and Save.prime_days_left() == -1 and Save.gift_block("prime") == "once", "Prime ohne Ende ging verloren")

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


## Mengen: in Siegen festgelegt, rund, wachsen mit dem Level; auf Level 12 genau wie im freigegebenen Mockup
func _amounts() -> void:
	var want := {"starter": "150 gems 5500 gold 180 cards", "level10": "400 gems 18000 gold 280 cards 5 stars", "champ-gross": "500 gems 18000 gold 140 hero",
		"champ-klein": "250 gems 9000 gold 70 hero"}
	for id in want:
		var o := Offers.offer(id, 12)
		var parts := PackedStringArray()
		for it in (o["days"][0] if id == "starter" else o["items"]):
			parts.append("%d %s" % [it["amount"], it["type"]])
		_check(" ".join(parts) == want[id], "%s auf Level 12: %s statt %s" % [id, " ".join(parts), want[id]])
	_check([1, 4, 12, 30].map(func(w: int) -> int: return Offers.gold(w, 12)) == [2000, 7000, 21000, 53000], "Gold-Shop auf Level 12 falsch")
	_check(MetaData.chest_cards(12) == 180 and MetaData.daily_cards(1, 12) == 20 and MetaData.daily_cards(2, 12) == 70, "Heldentruhe oder tägliche Karten falsch")
	var before := {}
	for l in range(1, GameData.LEVEL_COUNT + 1):
		for id in Offers.IDS:
			var o := Offers.offer(id, l)
			var items: Array = (o["days"] as Array).reduce(func(a: Array, d: Array) -> Array: return a + d, []) if o.get("days") is Array else o.get("items", [])
			for i in items.size():
				var n := int(items[i]["amount"])
				var type := str(items[i]["type"])
				var round_ok: bool = (n % 1000 == 0 if n >= 10000 else n % 500 == 0) if type == "gold" else (n % 10 == 0 if type in ["cards", "hero"] else true)
				var key := "%s%d" % [id, i]
				_check(n > 0 and round_ok and n >= int(before.get(key, 0)), "%s auf Level %d: %d %s nicht rund oder kleiner als vorher" % [id, l, n, type])
				before[key] = n


## Kalender: Woche ab Montag, vier Themen reihum, Wochenende Freitag bis Sonntag, Held der Woche einmal im Monat
func _calendar() -> void:
	var was := Offers.fake_now
	Offers.fake_now = _at("2026-12-28T00:00:00")
	var w := Offers.week()
	Offers.fake_now -= 1
	_check(Offers.week() == w - 1 and Offers.weekday() == 6 and Offers.is_weekend(), "Sonntag 23:59 zählt nicht zur alten Woche")
	var themes := {}
	for i in 4:
		Offers.fake_now = _at("2026-12-28T00:00:00") + i * 604800
		themes[Offers.week_theme()] = true
	_check(themes.size() == 4, "In vier Wochen nicht alle vier Themen")
	for pair in [["2026-12-31T23:59:59", false], ["2027-01-01T00:00:00", true], ["2027-01-03T23:59:59", true], ["2027-01-04T00:00:00", false]]:
		Offers.fake_now = _at(pair[0])
		_check(Offers.is_weekend() == pair[1] and (Save.gift_block("wochenende") == "off") != pair[1], "Wochenend-Aktion falsch um " + pair[0])
	# Held der Woche: in jedem Jahr genau zwölf Wochen, jeder Held zweimal; der Preis im Spiel ist dann wirklich niedriger
	for y in [2027, 2028, 2029]:
		var seen := {}
		var last := ""
		for d in range(7, 365):   # die ersten Tage gehören oft noch zur letzten Woche des Vorjahres
			Offers.fake_now = _at("%d-01-01T12:00:00" % y) + d * 86400
			var h := Offers.sale_hero()
			if h != "" and h != last:
				seen[h] = int(seen.get(h, 0)) + 1
			last = h
		_check(seen.size() == 6 and seen.values().max() == 2 and seen.values().min() == 2, "Held der Woche %d ungleich verteilt: %s" % [y, seen])
	Offers.fake_now = _at("2027-02-24T12:00:00")
	_check(Offers.sale_hero() == "fuenkchen" and int(MetaData.hero_price("fuenkchen")[1]) == 440 and int(MetaData.hero_price("nerd")[1]) == 1200,
		"Fünkchen ist in seiner Woche nicht 20 % billiger")
	var had := Save.gems()
	Save.data["gems"] = 440
	_check(Save.unlock_with_gems("fuenkchen") and Save.gems() == 0, "Fünkchen für 440 Edelsteine nicht zu haben")
	Save.data["unlocked"].erase("fuenkchen")
	Save.data["gems"] = had
	# Aktionen verbuchen: einmal je Woche, danach die nächste
	Offers.fake_now = _at("2027-01-02T12:00:00")
	_check(not Save.gift_take("woche").is_empty() and Save.gift_block("woche") == "week", "Aktion der Woche nicht einmal je Woche")
	_check(not Save.gift_take("wochenende").is_empty() and Save.gift_block("wochenende") == "week", "Wochenend-Aktion nicht einmal je Wochenende")
	_check(not "wochenende" in [Offers.home_big()] and not "woche" in Offers.home_small(), "Gekaufte Aktion steht noch auf der Hauptseite")
	Offers.fake_now = _at("2027-01-08T12:00:00")
	_check(Save.gift_block("woche") == "" and Save.gift_block("wochenende") == "", "Aktionen in der nächsten Woche gesperrt")
	Offers.fake_now = was
