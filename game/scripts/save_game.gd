extends Node
## Spielstand (als Autoload „Save“ überall erreichbar): Währungen, Energie, Helden, Tech-Baum,
## Talente, Basislager, Missionen und Battle Pass. Wird in user://spielstand.cfg gespeichert.
##
## Im automatischen Test (test_mode) ist alles freigeschaltet, es gibt keine Boni und es
## wird nichts gespeichert, damit die Balance-Tests vergleichbar bleiben.

signal changed

const PATH := "user://spielstand.cfg"

var test_mode := false
## Nur für Prüfungen (tests/cells_check.gd): Regeln laufen wie im echten Spiel, aber nichts wird auf die Platte geschrieben
var no_write := false
## Testwerkzeuge (Testkonto, Testkarte, kostenlos auffüllen, Tempo ×3 ohne Kauf, Tempo im Mehrspieler): in der Ausgabe für Google
## Play (Merkmal „play“) versteckt, in der Pilot-Ausgabe sichtbar. Umschalten: in den Einstellungen siebenmal auf die
## Versionszeile tippen. Gilt für das Gerät, nicht für den Spielstand.
var dev_tools := true
## Testphase: Energie und Kampfzellen kostenlos auffüllen (FreeRefillButton), für alle, auch in der Ausgabe für Google Play.
## Endet zusammen mit den geschenkten Käufen. Variable statt Konstante, damit die Tests beide Fälle prüfen.
var free_refill: bool = MetaData.GIFT_PHASE
## Balance-Labor: Im Test wird ein Spielerprofil (Stufen, Upgrades, Helden) nachgestellt.
## Dann gelten die Werte aus data statt der neutralen Testwerte; gespeichert wird trotzdem nichts.
var sim := false
## Testkonto für die Testphase: "normal" (ohne Käufe) oder "voll" (alles freigeschaltet).
## Beide haben einen eigenen Spielstand in derselben Datei.
var account := "normal"
var data := {}


func _ready() -> void:
	L.setup()   # Sprache vor allem anderen (scripts/i18n/lang.gd)
	load_game()


func _exit_tree() -> void:
	L.close()


func default_data() -> Dictionary:
	var heroes := {}
	for id in GameData.HERO_IDS:
		heroes[id] = {"level": 1, "cards": 0}
	return {
		# Kontoname (MpNames): zufällig aus den Wortlisten, bis der Spieler selbst einen wählt
		"name": MpNames.random_name(),
		"gold": 300,
		"gems": 100,
		"stars": 1,
		"energy": MetaData.ENERGY_MAX,
		"energy_time": _now(),
		"max_level": 1,
		"won_levels": [],
		"hard_unlocked": false,
		"heroes": heroes,
		"tech": [],
		"talents": {},
		"base": {},
		"missions": {"date": "", "ids": [], "progress": {}, "claimed": {}},
		"pass_points": 0,
		"pass_claimed": [],
		"daily_date": "",
		"daily_streak": 0,
		"wheel_date": "",
		"shop_free_date": "",
		"shop_gold_date": "",
		"shop_chest_date": "",
		"shop_daily": {},
		"shop_silver_date": "",
		"booster_parts": 0,
		"video_date": "",
		"video_used": 0,
		"planets_seen": [],
		# Geführter Einstieg (scripts/ui/tutorial.gd): erledigte Schritte; leer = startet von vorn
		"tut": {},
		# Zuletzt gezeigtes Fenster „Was ist neu?“; wer neu anfängt, bekommt es erst beim nächsten Update
		"news_seen": NewsBoard.ID,
		"unlocked": [],
		# Pip und Nova kommen seit 0.10.56 aus dem Mehrspieler; neue Spielstände tragen das Zeichen gleich
		"modus_helden": true,
		# Fünkchen ist Premium: neue Spielstände tragen das Zeichen gleich (ältere bekommen ihn beim Laden einmal gutgeschrieben)
		"fk_premium": true,
		"squad": [],
		# Ausgeloste Reihenfolge der Helden für die nächste Heldenauswahl (start_offer); leer = beim nächsten Start neu losen
		"pick_order": [],
		# So oft wurde für den nächsten Kampf schon neu gemischt (Reroll.used); bleibt wie die Reihenfolge stehen
		"pick_mixed": 0,
		"ammo_up": {},
		"quality": "hoch",
		"sound": true,
		"menu_sound": true,
		"battle_sound": true,
		"music": true,
		"boosters": {},
		"booster_slots": ["luftangriff", "medipack"],
		"prime": false,
		"pass_premium": false,
		"trophies": 0,
		"mp": {"games": 0, "wins": 0, "history": [], "season": -1, "season_games": 0},
		# Kampfzellen (Ausdauer des Mehrspielers): geschenkte des Tages, Vorrat, heute aus dem Vorrat eingesetzt
		"cells": {"date": "", "free": 0, "stock": 0, "used": 0},
	}


func load_game() -> void:
	data = default_data()
	var cfg := ConfigFile.new()
	dev_tools = not (OS.has_feature("play") or OS.has_feature("ios"))   # Store-Ausgaben: Testwerkzeuge versteckt
	if cfg.load(PATH) == OK:
		account = String(cfg.get_value("meta", "account", "normal"))
		dev_tools = bool(cfg.get_value("meta", "dev_tools", dev_tools))
		var stored = cfg.get_value(_section(), "data", {})
		if stored is Dictionary and not stored.is_empty():
			for k in stored.keys():
				data[k] = stored[k]
			# Spielstände von vor dem Tutorial: diese Spieler kennen das Spiel schon
			if not stored.has("tut"):
				data["tut"] = {"done": true}
			# Leistungsstufe neu gezählt (0.10.44: geringere Auflösung erst zuletzt): einmal zurück auf volle Grafik
			if not stored.has("perf_v2"):
				data["perf_level"] = 0
				data["perf_v2"] = true
			# Fünkchen ist seit 0.10.52 Premium: wer ihn schon erspielt hatte (Level 7 gewonnen), behält ihn
			if not stored.has("fk_premium"):
				keep_old_fuenkchen()
			# Pip und Nova kommen seit 0.10.56 aus dem Mehrspieler: wer ihr früheres Level gewonnen hat, behält sie
			if not stored.has("modus_helden"):
				keep_old_heroes()
			# Kampfzellen gibt es seit Dezember 2026: wer schon gespielt hat, bekommt einmal einen Vorrat geschenkt
			# und beim nächsten Öffnen des Menüs eine kurze Erklärung
			if not stored.has("cells"):
				data["cells"] = {"date": "", "free": 0, "stock": MetaData.CELL_START_GIFT, "used": 0}
				data["cells_notice"] = true
			# Fenster „Was ist neu?“ (seit 22.12.2026): ältere Spielstände haben noch keins gesehen
			if not stored.has("news_seen"):
				data["news_seen"] = ""
			# Konto „alles frei“: später dazugekommene Talente (z. B. die der vier neueren Champions) gleich voll
			if account == "voll":
				for id in MetaData.TALENTS.keys():
					if not data["talents"].has(id):
						data["talents"][id] = MetaData.TALENT_MAX
		elif account == "voll":
			data = full_data()
	_ensure_heroes()
	ensure_account_name()


## Spielstand aus der Zeit, als Fünkchen gratis mit Level 7 kam: Wer das Level gewonnen hat, behält ihn als Premium-Held
func keep_old_fuenkchen() -> void:
	var old := L.t("N%d") % MetaData.FUENKCHEN_OLD_LEVEL
	var old_s := L.t("S%d") % MetaData.FUENKCHEN_OLD_LEVEL
	if (data["won_levels"].has(old) or data["won_levels"].has(old_s)) and not data["unlocked"].has("fuenkchen"):
		data["unlocked"].append("fuenkchen")
	data["fk_premium"] = true


## Spielstand aus der Zeit, als Pip (Level 13) und Nova (Level 16) über Level kamen: wer das Level gewonnen hat, behält sie
func keep_old_heroes() -> void:
	for id in MetaData.HERO_MODE_UNLOCK.keys():
		var lv := int(MetaData.HERO_MODE_UNLOCK[id]["old_level"])
		if (data["won_levels"].has("N%d" % lv) or data["won_levels"].has("S%d" % lv)) and not data["unlocked"].has(id):
			data["unlocked"].append(id)
	data["modus_helden"] = true


## Fortschritt zur Freischaltung eines Modus-Helden: [erreicht, nötig]
func mode_progress(id: String) -> Array:
	var u: Dictionary = MetaData.HERO_MODE_UNLOCK.get(id, {})
	if u.is_empty():
		return [0, 0]
	var have := 0
	match str(u["kind"]):
		"mp_games":
			have = int(mp()["games"])
		"trophies":
			have = maxi(trophies(), int(mp().get("best_trophies", 0)))
	return [have, int(u["need"])]


func _section() -> String:
	return "spiel" if account == "normal" else "spiel_" + account


## Zwischen den Testkonten wechseln; der Stand des bisherigen Kontos bleibt erhalten.
func switch_account(kind: String) -> void:
	if kind == account:
		return
	if test_mode or no_write:
		# Tests ohne Platte: Konto nur im Speicher wechseln, mit frischem Stand (sonst bliebe das Konto auf dem Gerät
		# umgestellt zurück)
		account = kind
		data = full_data() if kind == "voll" else default_data()
		return
	save_game()
	account = kind
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("meta", "account", account)
	cfg.save(PATH)
	load_game()
	save_game()


## Konto „Alles freigeschaltet“: so, als hätte jemand alles gekauft und lange gespielt.
func full_data() -> Dictionary:
	var d := default_data()
	d["gold"] = 250000
	d["gems"] = 25000
	d["stars"] = 40
	d["energy"] = MetaData.ENERGY_MAX
	d["max_level"] = GameData.LEVEL_COUNT
	d["hard_unlocked"] = true
	d["tut"] = {"done": true}
	d["prime"] = true
	d["pass_premium"] = true
	d["tempo3_until"] = -1
	d["unlocked"] = GameData.HERO_IDS.duplicate()
	for id in GameData.HERO_IDS:
		d["heroes"][id] = {"level": 15, "cards": 40}
	var all_tech: Array = []
	for t in MetaData.TECH:
		all_tech.append(t["id"])
	d["tech"] = all_tech
	var ups := {}
	for u in MetaData.AMMO_UPGRADES:
		ups[u["id"]] = int(u["max"])
	d["ammo_up"] = ups
	var tal := {}
	for id in MetaData.TALENTS.keys():
		tal[id] = MetaData.TALENT_MAX
	d["talents"] = tal
	var bl := {}
	for id in MetaData.BOOSTERS.keys():
		bl[id] = MetaData.BOOSTER_MAX
	d["boosters"] = bl
	# Basislager: alle 30 Gebäude gebaut, Stufe 5
	var bs := {}
	for b in BaseData.BUILDINGS:
		bs[b["id"]] = {"level": 5, "stock": 0.0, "time": _now()}
	d["base"] = bs
	var won := []
	for n in range(1, GameData.LEVEL_COUNT):
		won.append("N" + str(n))
	d["won_levels"] = won
	return d


## Prime läuft 30 Tage und endet von selbst (seit 29.12.2026). prime_until = Ende als Unix-Zeit; 0 = ohne Ende
## (Testkonto und wer Prime vor dem 29.12.2026 in der Testphase geholt hat).
func has_prime() -> bool:
	var u := int(data.get("prime_until", 0))
	return bool(data.get("prime", false)) and (u == 0 or u > _now())


## Angefangene Tage, die Prime noch läuft; -1 = ohne Ende, 0 = läuft nicht
func prime_days_left() -> int:
	if not has_prime():
		return 0
	var u := int(data.get("prime_until", 0))
	return -1 if u == 0 else ceili((u - _now()) / 86400.0)


## Faktor auf Gold und Heldenkarten aus Kämpfen (Abenteuer, Mehrspieler, Challenge-Trostgold): mit Prime +50 %
func loot_mult() -> float:
	return 1.0 + (MetaData.PRIME_LOOT if has_prime() else 0.0)


## Neutrale Testwerte (alles frei, keine Boni) – nur im Test ohne Spielerprofil.
func _neutral() -> bool:
	return test_mode and not sim


func save_game() -> void:
	if test_mode or no_write:
		return
	var cfg := ConfigFile.new()
	cfg.load(PATH)  # das andere Testkonto nicht überschreiben
	cfg.set_value("meta", "account", account)
	cfg.set_value(_section(), "data", data)
	cfg.save(PATH)
	changed.emit()


## Testwerkzeuge zeigen oder verstecken (siehe dev_tools). Beim Verstecken zurück zum normalen Spielstand, sonst käme
## niemand mehr vom Testkonto „Alles frei“ weg.
func set_dev_tools(on: bool) -> void:
	dev_tools = on
	if not on and account == "voll":
		switch_account("normal")
	if test_mode or no_write:
		return
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("meta", "dev_tools", on)
	cfg.save(PATH)


func reset() -> void:
	data = full_data() if account == "voll" else default_data()
	save_game()


func _ensure_heroes() -> void:
	for id in GameData.HERO_IDS:
		if not data["heroes"].has(id):
			data["heroes"][id] = {"level": 1, "cards": 0}


static func _now() -> int:
	return int(Time.get_unix_time_from_system())


static func today() -> String:
	return Time.get_date_string_from_system()


# --- Währungen --------------------------------------------------------------

func gold() -> int:
	return int(data["gold"])


func gems() -> int:
	return int(data["gems"])


func stars() -> int:
	return int(data["stars"])


func add(type: String, amount: int) -> void:
	match type:
		"gold", "gems", "stars":
			data[type] = int(data[type]) + amount
		"energy":
			_update_energy()
			data["energy"] = int(data["energy"]) + amount
		"cells":
			# gewonnene Kampfzellen gehen in den Vorrat (verfallen nicht)
			var c := cells()
			c["stock"] = int(c["stock"]) + amount
		"shards":
			# Sternensplitter (nur Modus Überleben)
			var sv := surv()
			sv["shards"] = int(sv["shards"]) + amount
		"cards":
			# Karten für zufällige freigeschaltete Helden
			var ids := unlocked_heroes()
			for i in amount:
				var id: String = ids[randi() % ids.size()]
				data["heroes"][id]["cards"] = int(data["heroes"][id]["cards"]) + 1
	save_game()


func spend(type: String, amount: int) -> bool:
	if int(data[type]) < amount:
		return false
	data[type] = int(data[type]) - amount
	save_game()
	return true


# --- Shop ---------------------------------------------------------------------

## Tägliche Angebote: drei eigene Helden, jeden Tag neu gewürfelt (Mockup „Shop · Angebote“)
func shop_daily() -> Dictionary:
	var d = data.get("shop_daily", {})
	if not d is Dictionary or str(d.get("date", "")) != today():
		d = {"date": today(), "heroes": _daily_heroes(3), "bought": [false, false, false], "mixed": false}
		data["shop_daily"] = d
		save_game()
	return d


func _daily_heroes(n: int) -> Array:
	var ids: Array = unlocked_heroes()
	ids.shuffle()
	var out := []
	for k in n:
		out.append(ids[k % ids.size()])
	return out


## Einmal am Tag „Neu mischen“: noch nicht gekaufte Angebote bekommen neue Helden
func shop_daily_mix() -> bool:
	var d := shop_daily()
	if bool(d.get("mixed", false)):
		return false
	var fresh := _daily_heroes(3)
	for k in 3:
		if not bool(d["bought"][k]):
			d["heroes"][k] = fresh[k]
	d["mixed"] = true
	save_game()
	return true


## Ein Tagesangebot kaufen (das erste ist gratis): {} wenn es nicht geht
func shop_daily_buy(k: int) -> Dictionary:
	var d := shop_daily()
	var offer: Dictionary = MetaData.DAILY_OFFERS[k]
	if bool(d["bought"][k]) or not spend("gems", int(offer.get("gems", 0))):
		return {}
	var id := str(d["heroes"][k])
	var n := MetaData.daily_cards(k, max_level())
	add_hero_cards(id, n)
	d["bought"][k] = true
	save_game()
	return {"hero": id, "amount": n}


## Wartet im Shop etwas Kostenloses? (roter Punkt am Reiter)
func shop_free_ready() -> bool:
	return daily_ready("shop_free_date") or daily_ready("shop_gold_date") or daily_ready("shop_chest_date") \
		or daily_ready("shop_silver_date") \
		or not bool(shop_daily()["bought"][0])


# --- Energie ----------------------------------------------------------------

func _update_energy() -> void:
	var now := _now()
	var e := int(data["energy"])
	var t := int(data["energy_time"])
	if e >= energy_max():
		data["energy_time"] = now
		return
	var gained := (now - t) / MetaData.ENERGY_REGEN
	if gained > 0:
		e = mini(energy_max(), e + gained)
		t += gained * MetaData.ENERGY_REGEN
		data["energy"] = e
		data["energy_time"] = now if e >= energy_max() else t


func energy() -> int:
	_update_energy()
	return int(data["energy"])


## Testphase: Energie auf den vollen Stand; was darüber liegt (Belohnungen), bleibt
func energy_fill() -> void:
	data["energy"] = maxi(energy(), energy_max())
	save_game()


## Testphase: die geschenkten Kampfzellen des Tages neu, die Tagesgrenze für den Vorrat beginnt von vorn
func cells_fill() -> void:
	var c := cells()
	c["free"] = maxi(int(c["free"]), MetaData.CELL_DAILY)
	c["used"] = 0
	save_game()


## Sekunden bis zum nächsten Energiepunkt (0, wenn voll).
func energy_next() -> int:
	_update_energy()
	if int(data["energy"]) >= energy_max():
		return 0
	return MetaData.ENERGY_REGEN - (_now() - int(data["energy_time"]))


func use_energy(amount: int) -> bool:
	if test_mode:
		return true
	_update_energy()
	if int(data["energy"]) < amount:
		return false
	if int(data["energy"]) >= energy_max():
		data["energy_time"] = _now()
	data["energy"] = int(data["energy"]) - amount
	save_game()
	return true


## Stand von Energie, Kampfzellen und freien Überleben-Läufen vor dem Bezahlen eines Kampfstarts
func pay_snapshot() -> Dictionary:
	var sv := surv()
	return {"energy": data.get("energy", 0), "energy_time": data.get("energy_time", 0),
		"cells": cells().duplicate(), "time_run": run_state().duplicate(true), "runs": sv.get("runs", 0), "runs_date": sv.get("runs_date", "")}


## Kampfstart abgebrochen (Zurück in der Heldenauswahl): das Bezahlte zurückgeben
func pay_restore(snap: Dictionary) -> void:
	if snap.is_empty():
		return
	data["energy"] = snap["energy"]
	data["energy_time"] = snap["energy_time"]
	data["cells"] = (snap["cells"] as Dictionary).duplicate()
	data["time_run"] = (snap["time_run"] as Dictionary).duplicate(true)
	var sv := surv()
	sv["runs"] = snap["runs"]
	sv["runs_date"] = snap["runs_date"]
	save_game()


# --- Kampfzellen: Ausdauer des Mehrspielers (MetaData.CELL_*) -------------------

## Stand der Kampfzellen: {date, free, stock, used}. Mit einem neuen Tag gibt es die geschenkten Zellen neu
## (nicht genutzte verfallen) und der Tageszähler für den Vorrat beginnt von vorn.
func cells() -> Dictionary:
	var c = data.get("cells")
	if not c is Dictionary:
		c = {"date": "", "free": 0, "stock": 0, "used": 0}
		data["cells"] = c
	if str(c.get("date", "")) != today():
		c["date"] = today()
		c["free"] = MetaData.CELL_DAILY
		c["used"] = 0
	return c


func cells_free() -> int:
	return int(cells()["free"])


func cells_stock() -> int:
	return int(cells()["stock"])


## Zellen, die heute noch aus dem Vorrat eingesetzt werden dürfen
func cells_stock_today() -> int:
	var c := cells()
	return clampi(MetaData.CELL_STOCK_DAY - int(c["used"]), 0, int(c["stock"]))


## So viele Mehrspieler-Kämpfe gehen heute noch (geschenkte Zellen zuerst, dann Vorrat bis zur Tagesgrenze)
func cells_fights() -> int:
	return (cells_free() + cells_stock_today()) / MetaData.CELL_COST


func cells_can_pay(amount := MetaData.CELL_COST) -> bool:
	return test_mode or cells_free() + cells_stock_today() >= amount


## Warum gerade kein Kampf geht: "" (geht), "limit" (Tagesgrenze für den Vorrat erreicht) oder "leer"
func cells_block() -> String:
	if cells_can_pay():
		return ""
	var c := cells()
	if int(c["free"]) + int(c["stock"]) >= MetaData.CELL_COST and int(c["used"]) + MetaData.CELL_COST > MetaData.CELL_STOCK_DAY:
		return "limit"
	return "leer"


## Kampfzellen für einen Kampf abziehen: erst die geschenkten, den Rest aus dem Vorrat
func use_cells(amount := MetaData.CELL_COST) -> bool:
	if test_mode:
		return true
	if not cells_can_pay(amount):
		return false
	var c := cells()
	var from_free := mini(int(c["free"]), amount)
	c["free"] = int(c["free"]) - from_free
	var rest := amount - from_free
	c["stock"] = int(c["stock"]) - rest
	c["used"] = int(c["used"]) + rest
	save_game()
	return true


## Darf dieses Paket gekauft werden? "" (ja), "gems" (zu wenig Edelsteine) oder "voll" (Vorrat wäre über der Grenze)
func cells_pack_block(k: int) -> String:
	var p: Dictionary = MetaData.CELL_PACKS[k]
	if cells_stock() + int(p["cells"]) > MetaData.CELL_STOCK_MAX:
		return "voll"
	if gems() < int(p["gems"]):
		return "gems"
	return ""


## Paket k kaufen (Edelsteine gegen Kampfzellen im Vorrat)
func cells_buy(k: int) -> bool:
	if cells_pack_block(k) != "":
		return false
	var p: Dictionary = MetaData.CELL_PACKS[k]
	if not spend("gems", int(p["gems"])):
		return false
	var c := cells()
	c["stock"] = int(c["stock"]) + int(p["cells"])
	save_game()
	return true


## Einmalige Erklärung für Spielstände von vor den Kampfzellen: true, solange sie noch nicht gezeigt wurde
func cells_notice() -> bool:
	return bool(data.get("cells_notice", false))


func cells_notice_done() -> void:
	data.erase("cells_notice")
	save_game()


# --- Level -------------------------------------------------------------------

func max_level() -> int:
	if test_mode:
		return GameData.LEVEL_COUNT
	return int(data["max_level"])


func level_won(level: int, hard: bool) -> bool:
	var key := ("S" if hard else "N") + str(level)
	var first: bool = not data["won_levels"].has(key)
	if first:
		data["won_levels"].append(key)
	if level >= int(data["max_level"]) and level < GameData.LEVEL_COUNT:
		data["max_level"] = level + 1
	if level >= GameData.LEVELS_PER_WORLD:
		data["hard_unlocked"] = true
	save_game()
	return first


## Rückenwind (seit 20.12.2026, Vorschlag C): Nach jeder Niederlage im selben Level haben die Gegner beim nächsten
## Versuch 10 % weniger Leben, höchstens 40 %. Ein Sieg setzt es zurück. Gezählt je Level und Schwierigkeit.
const TAILWIND_STEP := 0.1
const TAILWIND_MAX := 4

func tailwind(level: int, hard: bool) -> int:
	var t: Dictionary = data.get("tailwind", {})
	return int(t.get(("S" if hard else "N") + str(level), 0))


func tailwind_result(level: int, hard: bool, won: bool) -> void:
	var t: Dictionary = data.get("tailwind", {})
	var key := ("S" if hard else "N") + str(level)
	if won:
		t.erase(key)
	else:
		t[key] = mini(TAILWIND_MAX, int(t.get(key, 0)) + 1)
	data["tailwind"] = t


func hard_unlocked() -> bool:
	return test_mode or bool(data["hard_unlocked"])


# --- Helden ------------------------------------------------------------------

func hero_unlocked(id: String) -> bool:
	if _neutral():
		return true
	var need: int = MetaData.HERO_UNLOCK.get(id, 0)
	if need == 0 or data["unlocked"].has(id):
		return true
	if MetaData.is_premium(id):
		return false   # Premium-Helden gibt es nur für Edelsteine
	if MetaData.is_shard_hero(id):
		return false   # Jaspa gibt es nur für Sternensplitter aus dem Modus Überleben
	if MetaData.is_mode_hero(id):
		var pr := mode_progress(id)
		return int(pr[0]) >= int(pr[1])   # Modus-Helden: Leistung im Mehrspieler (zählt nur hoch, bleibt also frei)
	return data["won_levels"].has("N" + str(need)) or data["won_levels"].has("S" + str(need))


func unlocked_heroes() -> Array[String]:
	var out: Array[String] = []
	for id in GameData.HERO_IDS:
		if hero_unlocked(id):
			out.append(id)
	return out


func unlock_with_gems(id: String) -> bool:
	if MetaData.is_shard_hero(id):
		return false
	if hero_unlocked(id) or not spend("gems", Offers.hero_gems(id)):
		return false
	data["unlocked"].append(id)
	save_game()
	return true


## Jaspa mit Sternensplittern aus dem Modus Überleben holen
func unlock_with_shards(id: String) -> bool:
	var p := MetaData.hero_shards(id)
	var s := surv()
	if p <= 0 or hero_unlocked(id) or int(s["shards"]) < p:
		return false
	s["shards"] = int(s["shards"]) - p
	data["unlocked"].append(id)
	save_game()
	return true


## Was man von der Währung hat, mit der dieser Held gekauft wird (Edelsteine oder Sternensplitter)
func price_have(id: String) -> int:
	return survival_shards() if MetaData.is_shard_hero(id) else gems()


## Gesperrten Helden mit seiner Währung sofort holen
func unlock_now(id: String) -> bool:
	return unlock_with_shards(id) if MetaData.is_shard_hero(id) else unlock_with_gems(id)


## Helden in der Aufstellung (nur freigeschaltete). Leer gespeichert heißt: alle freigeschalteten.
func squad() -> Array[String]:
	var out: Array[String] = []
	var chosen: Array = data["squad"]
	for id in unlocked_heroes():
		if _neutral() or chosen.is_empty() or chosen.has(id):
			out.append(id)
	return out


## Angebot der Heldenauswahl beim Kampfstart: die ersten Helden der ausgelosten Reihenfolge, die in der Aufstellung sind.
## Die Reihenfolge bleibt gespeichert, bis ein Kampf wirklich beginnt (start_offer_used). „Zurück zum Menü“ gibt die
## Energie zurück und zeigt danach dieselben Helden, auch in einem anderen Level oder Modus und nach einem Neustart.
## Gemerkt wird die ganze Reihenfolge, nicht nur das Angebot: Einen Helden aus der Aufstellung nehmen und wieder
## hineinsetzen lost also auch nicht neu.
func start_offer(count := 3) -> Array:
	var order: Array = data.get("pick_order", [])
	var team := squad()
	var before := order.size()
	if order.is_empty():
		order = Array(team)
		order.shuffle()
	else:
		for id in team:
			if not order.has(id):
				order.insert(randi_range(0, order.size()), id)
	if order.size() != before:
		data["pick_order"] = order
		save_game()
	return order.filter(func(id: String) -> bool: return team.has(id)).slice(0, count)


## „Neu mischen“ (Reroll) in der Heldenauswahl: Die gezeigten Helden rücken ans Ende der Reihenfolge, die nächsten
## stehen vorn. used = so oft wurde für diesen Kampf jetzt gemischt; das bleibt auch bei „Zurück zum Menü“ stehen.
func start_offer_next(used: int) -> Array:
	var shown := start_offer()
	var order: Array = data["pick_order"]
	data["pick_order"] = order.filter(func(id: String) -> bool: return not shown.has(id)) + shown
	data["pick_mixed"] = used
	save_game()
	return start_offer()


## Der Kampf hat begonnen: Die nächste Heldenauswahl wird neu ausgelost, und das freie Mischen ist wieder da
func start_offer_used() -> void:
	data["pick_mixed"] = 0
	data["pick_order"] = []
	save_game()


func in_squad(id: String) -> bool:
	return squad().has(id)


## Nimmt einen Helden in die Aufstellung auf oder heraus. Mindestens 1 bleibt drin.
func toggle_squad(id: String) -> String:
	var current := squad()
	if current.has(id):
		if current.size() <= 1:
			return "Mindestens ein Held muss in der Aufstellung bleiben."
		current.erase(id)
	else:
		if current.size() >= MetaData.SQUAD_MAX:
			return L.t("Die Aufstellung ist voll (höchstens %d Helden).") % MetaData.SQUAD_MAX
		current.append(id)
	data["squad"] = current
	save_game()
	return ""


func hero_level(id: String) -> int:
	if GameData.time_run > 0:
		return TimeRun.HERO_LEVEL   # Zeitlauf: für alle gleich
	if _neutral():
		return 1
	return int(data["heroes"][id]["level"])


func hero_cards(id: String) -> int:
	return int(data["heroes"][id]["cards"])


func can_level_hero(id: String) -> bool:
	var lvl := hero_level(id)
	return lvl < hero_cap() and hero_cards(id) >= MetaData.hero_cards_needed(lvl) and gold() >= MetaData.hero_gold_needed(lvl)


## Höchste Heldenstufe, die die Kommandozentrale gerade erlaubt (2 × Stufe + 10)
func hero_cap() -> int:
	if _neutral():
		return MetaData.HERO_MAX_LEVEL
	return MetaData.hero_cap(base_level("01"))


## Stufe der Kommandozentrale, die für die nächste Stufe dieses Helden nötig ist (0 = keine Grenze)
func hq_needed(id: String) -> int:
	var lvl := hero_level(id)
	if lvl < hero_cap() or lvl >= MetaData.HERO_MAX_LEVEL:
		return 0
	return int(ceil((lvl + 1 - 10) / 2.0))


func level_hero(id: String) -> bool:
	if not _level_hero_once(id):
		return false
	save_game()
	return true


func _level_hero_once(id: String) -> bool:
	if not can_level_hero(id):
		return false
	var lvl := hero_level(id)
	data["heroes"][id]["cards"] = hero_cards(id) - MetaData.hero_cards_needed(lvl)
	data["gold"] = gold() - MetaData.hero_gold_needed(lvl)
	data["heroes"][id]["level"] = lvl + 1
	return true


## „Maximales Level“: so viele Stufen nacheinander, wie Karten, Gold und Kommandozentrale gerade erlauben.
## Gibt {levels, gold} zurück, ohne etwas zu kaufen.
func hero_max_plan(id: String) -> Dictionary:
	var lvl := hero_level(id)
	var cards := hero_cards(id)
	var g := gold()
	var n := 0
	var spent := 0
	while lvl + n < hero_cap() and lvl + n < MetaData.HERO_MAX_LEVEL:
		var c := MetaData.hero_cards_needed(lvl + n)
		var cost := MetaData.hero_gold_needed(lvl + n)
		if cards < c or g < cost:
			break
		cards -= c
		g -= cost
		spent += cost
		n += 1
	return {"levels": n, "gold": spent}


## Kauft alle Stufen aus hero_max_plan auf einmal; gibt die Zahl der gekauften Stufen zurück.
func level_hero_max(id: String) -> int:
	var n := 0
	while _level_hero_once(id):
		n += 1
	if n > 0:
		save_game()
	return n


# --- Fähigkeiten-Stufen (MetaData.SKILL_KINDS: supe, kett, luft) -----------------------------------------------

func skill_level(id: String, kind: String) -> int:
	if GameData.time_run > 0:
		return clampi((TimeRun.HERO_LEVEL + 5) / 4, 1, skill_max(id, kind))   # was auf dieser Heldenstufe möglich ist
	if _neutral() or not data["heroes"].has(id):
		return 1
	var s: Dictionary = data["heroes"][id].get("skills", {})
	return clampi(int(s.get(kind, 1)), 1, skill_max(id, kind))


func skill_max(id: String, kind: String) -> int:
	return MetaData.skill_max(str(GameData.HEROES[id]["family"]), kind)


## Stärke der Fähigkeit im Kampf (1,0 auf Stufe 1)
func skill_mult(id: String, kind: String) -> float:
	return MetaData.skill_mult(str(GameData.HEROES[id]["family"]), kind, skill_level(id, kind))


## Warum die Fähigkeit gerade nicht verbessert werden kann: "" (es geht), "max", "locked" (Held nicht freigeschaltet),
## "hero" (Heldenstufe zu klein) oder "gold"
func skill_block(id: String, kind: String) -> String:
	var lvl := skill_level(id, kind)
	if lvl >= skill_max(id, kind):
		return "max"
	if not hero_unlocked(id):
		return "locked"
	if hero_level(id) < MetaData.skill_hero_level(lvl + 1):
		return "hero"
	if gold() < MetaData.skill_gold(lvl + 1):
		return "gold"
	return ""


func level_skill(id: String, kind: String) -> bool:
	if skill_block(id, kind) != "":
		return false
	var lvl := skill_level(id, kind)
	data["gold"] = gold() - MetaData.skill_gold(lvl + 1)
	var s: Dictionary = data["heroes"][id].get("skills", {})
	s[kind] = lvl + 1
	data["heroes"][id]["skills"] = s
	save_game()
	return true


## Karten zufällig auf die Helden der Aufstellung verteilen (Heldentruhe): {Held: Anzahl}
func add_squad_cards(n: int) -> Dictionary:
	var ids := squad()
	if ids.is_empty():
		ids = unlocked_heroes()
	var got := {}
	for i in n:
		var id: String = ids[randi() % ids.size()]
		got[id] = int(got.get(id, 0)) + 1
	for id in got:
		data["heroes"][id]["cards"] = hero_cards(id) + int(got[id])
	save_game()
	return got


## Werbevideo: Siegbelohnung verdoppeln, VIDEO_DOUBLE_PER_DAY-mal am Tag
## „Neuer Planet entdeckt“: vor dem ersten Level eines neuen Planeten (11, 21 … 141) einmal zeigen
func planet_new(level: int) -> bool:
	if level <= 1 or (level - 1) % 10 != 0:
		return false
	return not (data.get("planets_seen", []) as Array).has(Battlefields.for_level(level))


## Planet als gesehen merken und das Entdecker-Geschenk gutschreiben (nur einmal)
func discover_planet(level: int) -> bool:
	var id := Battlefields.for_level(level)
	if not data.has("planets_seen"):
		data["planets_seen"] = []
	if (data["planets_seen"] as Array).has(id):
		return false
	data["planets_seen"].append(id)
	data["gems"] = gems() + MetaData.PLANET_GIFT_GEMS
	save_game()
	return true


func videos_left() -> int:
	if str(data.get("video_date", "")) != today():
		return MetaData.VIDEO_DOUBLE_PER_DAY
	return maxi(0, MetaData.VIDEO_DOUBLE_PER_DAY - int(data.get("video_used", 0)))


func use_video() -> bool:
	if videos_left() <= 0:
		return false
	if str(data.get("video_date", "")) != today():
		data["video_date"] = today()
		data["video_used"] = 0
	data["video_used"] = int(data["video_used"]) + 1
	save_game()
	return true


func add_hero_cards(id: String, n: int) -> void:
	data["heroes"][id]["cards"] = hero_cards(id) + n


# --- Tech-Baum ---------------------------------------------------------------

## Gekaufte Module der Tech-Werft. Ältere Spielstände speichern nur die Anzahl (Kauf der Reihe
## nach); die werden hier in die Module der alten Reihenfolge übersetzt, Gekauftes bleibt erhalten.
func tech_ids() -> Array:
	if _neutral():
		return []
	var t = data.get("tech", 0)
	if t is Array:
		return t
	var out: Array = []
	for i in clampi(int(t), 0, MetaData.TECH.size()):
		out.append(MetaData.TECH[i]["id"])
	return out


func tech_count() -> int:
	return tech_ids().size()


func has_tech(id: String) -> bool:
	return tech_ids().has(id)


## Zustand eines Moduls: "done" (erforscht), "open" (Voraussetzung erfüllt), "lock"
func tech_state(id: String) -> String:
	if has_tech(id):
		return "done"
	var need := str(MetaData.tech(id).get("needs", ""))
	return "open" if need == "" or has_tech(need) else "lock"


func can_buy_tech_id(id: String) -> bool:
	var t := MetaData.tech(id)
	return not t.is_empty() and tech_state(id) == "open" and gold() >= int(t["cost"])


func buy_tech(id: String) -> bool:
	if tech_state(id) != "open":
		return false
	if not spend("gold", int(MetaData.tech(id)["cost"])):
		return false
	var ids := tech_ids().duplicate()
	ids.append(id)
	data["tech"] = ids
	save_game()
	return true


# --- Booster ---------------------------------------------------------------------

func booster_unlocked(id: String) -> bool:
	var need: int = MetaData.BOOSTERS[id]["unlock"]
	if _neutral() or need == 0:
		return true
	return data["won_levels"].has("N" + str(need)) or data["won_levels"].has("S" + str(need))


func booster_level(id: String) -> int:
	if GameData.time_run > 0:
		return TimeRun.BOOSTER_LEVEL
	return int(data["boosters"].get(id, 1))


func booster_slots() -> Array[String]:
	var out: Array[String] = []
	for id in data["booster_slots"]:
		if MetaData.BOOSTERS.has(id) and booster_unlocked(id):
			out.append(id)
	return out


## Rüstet einen Booster aus oder ab (höchstens 2).
func toggle_booster(id: String) -> String:
	var slots: Array = data["booster_slots"]
	if slots.has(id):
		slots.erase(id)
	else:
		if slots.size() >= MetaData.BOOSTER_SLOTS:
			return L.t("Es passen nur %d Booster in einen Kampf. Nimm zuerst einen heraus.") % MetaData.BOOSTER_SLOTS
		slots.append(id)
	save_game()
	return ""


func booster_parts() -> int:
	return int(data.get("booster_parts", 0))


func add_booster_parts(n: int) -> void:
	data["booster_parts"] = booster_parts() + n
	save_game()


func upgrade_booster(id: String) -> bool:
	if not can_upgrade_booster(id):
		return false
	var lvl := booster_level(id)
	data["gold"] = gold() - MetaData.booster_cost(lvl)
	data["booster_parts"] = booster_parts() - MetaData.booster_parts_cost(lvl)
	data["boosters"][id] = lvl + 1
	save_game()
	return true


# --- Munition ----------------------------------------------------------------

func ammo_level(id: String) -> int:
	if _neutral():
		return 0
	return int(data["ammo_up"].get(id, 0))


func buy_ammo_upgrade(id: String) -> bool:
	for u in MetaData.AMMO_UPGRADES:
		if u["id"] == id:
			var lvl := ammo_level(id)
			if lvl >= int(u["max"]) or not spend("gold", MetaData.ammo_cost(u, lvl)):
				return false
			data["ammo_up"][id] = lvl + 1
			save_game()
			return true
	return false


# --- Hinweise fürs Menü: Wo kann gerade etwas aufgewertet oder abgeholt werden? ---

func can_buy_tech() -> bool:
	for t in MetaData.TECH:
		if can_buy_tech_id(str(t["id"])):
			return true
	return false


func can_buy_ammo(id: String) -> bool:
	for u in MetaData.AMMO_UPGRADES:
		if u["id"] == id:
			var lvl := ammo_level(id)
			return lvl < int(u["max"]) and gold() >= MetaData.ammo_cost(u, lvl)
	return false


func any_ammo_upgrade() -> bool:
	for u in MetaData.AMMO_UPGRADES:
		if can_buy_ammo(String(u["id"])):
			return true
	return false


func can_draw_talent() -> bool:
	if stars() <= 0:
		return false
	for id in MetaData.TALENTS.keys():
		if talent_level(id) < MetaData.TALENT_MAX:
			return true
	return false


func can_upgrade_booster(id: String) -> bool:
	var lvl := booster_level(id)
	return booster_unlocked(id) and lvl < MetaData.BOOSTER_MAX and gold() >= MetaData.booster_cost(lvl) \
		and booster_parts() >= MetaData.booster_parts_cost(lvl)


func any_booster_upgrade() -> bool:
	for id in MetaData.BOOSTERS.keys():
		if can_upgrade_booster(id):
			return true
	return false


func any_hero_ready() -> bool:
	for id in unlocked_heroes():
		if can_level_hero(id) or any_skill_ready(id):
			return true
	return false


## Eine Fähigkeit des Helden lässt sich jetzt verbessern (Heldenstufe reicht, Gold reicht)
func can_level_skill(id: String, kind: String) -> bool:
	return skill_block(id, kind) == ""


## Irgendeine der drei Fähigkeiten (Superfähigkeit, zwei Kampfkarten) lässt sich verbessern
func any_skill_ready(id: String) -> bool:
	if not hero_unlocked(id):
		return false
	for kind in ["supe", "kett", "luft"]:
		if can_level_skill(id, kind):
			return true
	return false


func any_building_ready() -> bool:
	for d in BaseData.BUILDINGS:
		var id: String = d["id"]
		if base_state(id) == "buildable" and gold() >= int(d["gold"]):
			return true
		if d["kind"] == "prod" and base_built(id) and base_stock(id) >= maxf(1.0, base_store_cap(id) * 0.5):
			return true
	return false


## Mehrere Talente auf einmal ziehen (z. B. 5 Sterne). Gibt die gezogenen IDs zurück.
func draw_talents(n: int) -> Array[String]:
	var out: Array[String] = []
	for i in n:
		var id := draw_talent()
		if id == "":
			break
		out.append(id)
	return out


## Das günstigste Modul kaufen, das gerade offen ist (für Tests und das einfache Menü)
func buy_next_tech() -> bool:
	for t in MetaData.TECH:
		if tech_state(str(t["id"])) == "open":
			return buy_tech(str(t["id"]))
	return false


# --- Talente -------------------------------------------------------------------

func talent_level(id: String) -> int:
	if _neutral():
		return 0
	return int(data["talents"].get(id, 0))


## Zieht ein zufälliges Talent für einen Stern. Gibt die ID zurück oder "".
func draw_talent(free := false) -> String:
	var pool: Array[String] = []
	for id in MetaData.TALENTS.keys():
		if talent_level(id) < MetaData.TALENT_MAX:
			pool.append(id)
	if pool.is_empty() or (not free and not spend("stars", 1)):
		return ""
	var id: String = pool[randi() % pool.size()]
	data["talents"][id] = talent_level(id) + 1
	save_game()
	return id


# --- Basislager --------------------------------------------------------------

# --- Basislager (BaseData): 30 Gebäude ------------------------------------------------

func base() -> Dictionary:
	if not data.has("base") or not data["base"] is Dictionary:
		data["base"] = {}
		# Früher hatte jeder Held ein Quartier, das Heldenkarten herstellt: das geht in der Werkstatt auf
		var old: Dictionary = data.get("buildings", {})
		if not old.is_empty():
			var lv := 0
			var stock := 0.0
			for k in old.keys():
				lv = maxi(lv, int(old[k].get("level", 1)))
				stock += float(old[k].get("stock", 0.0))
			data["base"]["03"] = {"level": clampi(lv, 1, BaseData.MAX_LEVEL), "stock": stock, "time": _now()}
	return data["base"]


## Champions zählen für die Gebäude 01–12 (mindestens die fünf Startgebäude)
func base_champions() -> int:
	return maxi(BaseData.START_COUNT, unlocked_heroes().size())


func base_built(id: String) -> bool:
	if BaseData.by_champion(id):
		return int(id) <= base_champions()
	return base().has(id)


func _base_entry(id: String) -> Dictionary:
	var b := base()
	if not b.has(id):
		b[id] = {"level": 1, "stock": 0.0, "time": _now()}
	return b[id]


func base_level(id: String) -> int:
	return int(_base_entry(id)["level"]) if base_built(id) else 0


## Zustand eines Bauplatzes: built, buildable (Level und Vorgänger erfüllt), locked
func base_state(id: String) -> String:
	if base_built(id):
		return "built"
	if BaseData.by_champion(id):
		return "locked"
	var d := BaseData.info(id)
	var prev := "%02d" % (int(id) - 1)
	if base_built(prev) and max_level() >= int(d["level"]):
		return "buildable"
	return "locked"


## Warum ein Platz noch gesperrt ist (für die Anzeige)
func base_lock_text(id: String) -> String:
	if BaseData.by_champion(id):
		return L.t("mit dem %d. Champion") % int(id)
	var d := BaseData.info(id)
	if max_level() < int(d["level"]):
		return L.t("ab Level %d") % int(d["level"])
	return L.t("erst Gebäude %02d bauen") % (int(id) - 1)


func base_build(id: String) -> bool:
	if base_state(id) != "buildable" or not spend("gold", int(BaseData.info(id)["gold"])):
		return false
	base()[id] = {"level": 1, "stock": 0.0, "time": _now()}
	save_game()
	return true


func base_store_cap(id: String) -> float:
	var bonus := 0.0
	if base_built("28"):
		bonus = BaseData.value("28", base_level("28"))
	return BaseData.value(id, base_level(id)) * BaseData.store_hours(id) * (1.0 + bonus)


## Lager eines Erzeugers auf den aktuellen Stand bringen
func base_stock(id: String) -> float:
	if not base_built(id) or BaseData.info(id)["kind"] != "prod":
		return 0.0
	var b := _base_entry(id)
	var now := _now()
	var hours := maxf(0.0, (now - int(b["time"])) / 3600.0)
	b["stock"] = minf(base_store_cap(id), float(b["stock"]) + hours * BaseData.value(id, int(b["level"])))
	b["time"] = now
	return float(b["stock"])


## Lager abholen: {type, amount} (amount 0 = nichts da)
func base_collect(id: String) -> Dictionary:
	var n := int(floor(base_stock(id)))
	var item := str(BaseData.info(id).get("item", "gold"))
	if n <= 0:
		return {"type": item, "amount": 0}
	_base_entry(id)["stock"] = base_stock(id) - n
	add(item, n)
	save_game()
	return {"type": item, "amount": n}


## Ausbau: Gold (ab Stufe 6 auch Sterne); kein Gebäude höher als die Kommandozentrale
func base_can_upgrade(id: String) -> bool:
	var lvl := base_level(id)
	if lvl <= 0 or lvl >= BaseData.MAX_LEVEL:
		return false
	if id != "01" and lvl >= base_level("01"):
		return false
	var c := BaseData.upgrade_cost(id, lvl)
	return gold() >= int(c[0]) and stars() >= int(c[1])


func base_upgrade(id: String) -> bool:
	if not _base_upgrade_once(id):
		return false
	save_game()
	return true


func _base_upgrade_once(id: String) -> bool:
	if not base_can_upgrade(id):
		return false
	var c := BaseData.upgrade_cost(id, base_level(id))
	base_stock(id)
	data["gold"] = gold() - int(c[0])
	data["stars"] = stars() - int(c[1])
	_base_entry(id)["level"] = base_level(id) + 1
	return true


## „Maximales Level“ im Gebäudefenster: so viele Ausbaustufen nacheinander, wie Gold und Sterne reichen
## (und die Kommandozentrale erlaubt). Gibt {levels, gold, stars} zurück, ohne etwas zu kaufen.
func base_max_plan(id: String) -> Dictionary:
	var lvl := base_level(id)
	var res := {"levels": 0, "gold": 0, "stars": 0}
	if lvl <= 0:
		return res
	var top := BaseData.MAX_LEVEL if id == "01" else mini(BaseData.MAX_LEVEL, base_level("01"))
	var g := gold()
	var st := stars()
	while lvl < top:
		var c := BaseData.upgrade_cost(id, lvl)
		if g < int(c[0]) or st < int(c[1]):
			break
		g -= int(c[0])
		st -= int(c[1])
		res["gold"] = int(res["gold"]) + int(c[0])
		res["stars"] = int(res["stars"]) + int(c[1])
		res["levels"] = int(res["levels"]) + 1
		lvl += 1
	return res


## Kauft alle Stufen aus base_max_plan auf einmal; gibt die Zahl der gekauften Stufen zurück.
func base_upgrade_max(id: String) -> int:
	var n := 0
	while _base_upgrade_once(id):
		n += 1
	if n > 0:
		save_game()
	return n


## Summe der Kampf- und Spielboni aller gebauten Verstärker
func base_bonus() -> Dictionary:
	var out := {}
	for d in BaseData.BUILDINGS:
		var id: String = d["id"]
		if d["kind"] == "boost" and base_built(id):
			var k: String = d["bonus"]
			out[k] = float(out.get(k, 0.0)) + BaseData.value(id, base_level(id))
	return out


func energy_max() -> int:
	return MetaData.ENERGY_MAX + int(round(float(base_bonus().get("energy_max", 0.0))))


# --- Missionen und Battle Pass -------------------------------------------------

func missions() -> Dictionary:
	var m: Dictionary = data["missions"]
	if m["date"] != today():
		# Jeden Tag drei andere Missionen, abhängig vom Datum
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(today())
		var idx: Array = range(MetaData.MISSIONS.size())
		for i in range(idx.size() - 1, 0, -1):
			var j := rng.randi_range(0, i)
			var tmp = idx[i]
			idx[i] = idx[j]
			idx[j] = tmp
		var ids: Array = []
		for i in MetaData.MISSIONS_PER_DAY:
			ids.append(MetaData.MISSIONS[idx[i]]["id"])
		# an manchen Tagen trägt eine der drei Missionen zusätzlich Kampfzellen (MetaData.CELL_MISSION_*)
		var cell := str(ids[rng.randi_range(0, ids.size() - 1)]) if rng.randf() < MetaData.CELL_MISSION_CHANCE else ""
		data["missions"] = {"date": today(), "ids": ids, "progress": {}, "claimed": {}, "cell": cell}
		m = data["missions"]
	return m


## Kampfzellen, die diese Tagesmission heute zusätzlich bringt (meist 0)
func mission_cells(id: String) -> int:
	return MetaData.CELL_MISSION_AMOUNT if id != "" and str(missions().get("cell", "")) == id else 0


func mission_def(id: String) -> Dictionary:
	for d in MetaData.MISSIONS:
		if d["id"] == id:
			return d
	return {}


func track(id: String, amount: int = 1) -> void:
	if test_mode:
		return
	var m := missions()
	if not m["ids"].has(id):
		return
	m["progress"][id] = int(m["progress"].get(id, 0)) + amount


func claim_mission(id: String) -> bool:
	var m := missions()
	var d := mission_def(id)
	if m["claimed"].has(id) or int(m["progress"].get(id, 0)) < int(d["goal"]):
		return false
	m["claimed"][id] = true
	event_add(int(MetaData.EVENT_POINTS["mission"]))   # Wöchentliches Event: +30 je Mission
	if mission_cells(id) > 0:
		add("cells", mission_cells(id))
	add_pass_points(int(d["points"]))
	return true


func add_pass_points(n: int) -> void:
	if test_mode:
		return
	data["pass_points"] = int(data["pass_points"]) + n
	save_game()


func pass_level() -> int:
	return mini(MetaData.PASS_LEVELS, int(data["pass_points"]) / MetaData.PASS_POINTS_PER_LEVEL)


func pass_progress() -> int:
	if pass_level() >= MetaData.PASS_LEVELS:
		return MetaData.PASS_POINTS_PER_LEVEL
	return int(data["pass_points"]) % MetaData.PASS_POINTS_PER_LEVEL


func pass_claimable() -> Array[int]:
	var out: Array[int] = []
	for l in range(1, pass_level() + 1):
		if not data["pass_claimed"].has(l):
			out.append(l)
	return out


func claim_pass(level: int) -> Dictionary:
	if level > pass_level() or data["pass_claimed"].has(level):
		return {}
	var r := MetaData.pass_reward(level, false)
	data["pass_claimed"].append(level)
	add(r["type"], int(r["amount"]))
	if bool(data.get("pass_premium", false)):
		var pr := MetaData.pass_reward(level, true)
		add(pr["type"], int(pr["amount"]))
	return r


# --- Täglich -------------------------------------------------------------------

# --- Tägliche Belohnung (7-Tage-Kalender und Treue-Serie) ------------------------------

static func _yesterday() -> String:
	return Time.get_date_string_from_unix_time(_now() - 86400)


## Heute schon abgeholt?
func daily_claimed_today() -> bool:
	return str(data.get("daily_date", "")) == today()


## Aktuelle Serie: abgeholte Tage am Stück (bricht ab, wenn ein Tag fehlt)
func daily_streak() -> int:
	var last := str(data.get("daily_date", ""))
	if last == today() or last == _yesterday():
		return int(data.get("daily_streak", 0))
	return 0


## Tag im 7-Tage-Kalender, der heute dran ist (oder heute schon abgeholt wurde), 1..7
func daily_day() -> int:
	var st := daily_streak()
	if daily_claimed_today():
		return (st - 1) % 7 + 1
	return st % 7 + 1


## Tagesbelohnung abholen; gibt die Gewinne für die Erfolgsmeldungen zurück
func claim_daily() -> Array:
	if daily_claimed_today():
		return []
	var day := daily_day()
	var streak := daily_streak() + 1
	data["daily_streak"] = streak
	data["daily_date"] = today()
	var got: Array = []
	for r in MetaData.DAILY_REWARDS[day - 1]:
		got.append(grant(r))
	if streak % 7 == 0:
		for r in MetaData.LOYALTY_CHEST:
			var g := grant(r)
			g["source"] = L.t("Treue-Truhe · %d Tage") % streak
			got.append(g)
	save_game()
	return got


## Einen Gewinn gutschreiben: {type, amount, hero}
func grant(r: Dictionary) -> Dictionary:
	var t := str(r["type"])
	var n := int(r.get("amount", 1))
	match t:
		"hero":
			add_hero_cards(str(r["hero"]), n)
		"pass":
			add_pass_points(n)
		_:
			add(t, n)
	return r.duplicate()


func daily_ready(key: String) -> bool:
	return data.get(key, "") != today()


func mark_daily(key: String) -> void:
	data[key] = today()
	save_game()


# --- Geschenkte Käufe in der Testphase (Offers.offer, Entscheidung vom 07.12.2026) ----------

## Was sich dieser Spielstand hat schenken lassen: {"count": {Angebot: wie oft}, "day": {Angebot: zuletzt am}, "week": {Angebot: zuletzt in Woche},
## "starter": {"days": abgeholte Tage, "date": zuletzt am}}. Der Zähler bleibt im Spielstand, damit man nach dem
## Test sehen kann, welche Angebote jemand haben wollte.
func gifts() -> Dictionary:
	var g = data.get("gifts")
	if not g is Dictionary:
		g = {}
		data["gifts"] = g
	for k in ["count", "day", "week"]:
		if not g.get(k) is Dictionary:
			g[k] = {}
	if not g.get("starter") is Dictionary:
		g["starter"] = {"days": 0, "date": ""}
	return g


## 3× Tempo im Kampf (Shop-Angebot, in der Testphase geschenkt): läuft bis zu dieser Unix-Zeit, -1 = für immer,
## 0 = nie geholt. 2× Tempo hat jeder (Entscheidung des Nutzers vom 08.12.2026).
func tempo3_until() -> int:
	return int(data.get("tempo3_until", 0))


func tempo3_active() -> bool:
	var u := tempo3_until()
	return u == -1 or u > _now()


func gift_count(id: String) -> int:
	return int(gifts()["count"].get(id, 0))


## Abgeholte Tage des Starterpakets (0 = noch nicht geholt, 3 = alles abgeholt)
func starter_days() -> int:
	return int(gifts()["starter"].get("days", 0))


## Warum es das Angebot gerade nicht gibt: "" = zu haben, "once" = schon geholt (gibt es nur einmal), "today" = heute
## schon geholt (morgen wieder), "week" = diese Woche schon geholt, "active" = läuft noch, "level" = Level noch nicht
## erreicht, "off" = läuft gerade nicht (Wochenend-Aktion unter der Woche), "none" = kein solches Angebot
func gift_block(id: String) -> String:
	var o := Offers.offer(id)
	if o.is_empty():
		return "none"
	var g := gifts()
	match str(o["limit"]):
		"tempo":
			if tempo3_until() == -1:
				return "once"
			return "active" if tempo3_active() else ""
		"days":
			var left := prime_days_left()
			return "" if left == 0 else ("once" if left < 0 else "active")
		"once":
			# Premium-Pass schon aktiv (z. B. im Testkonto „Alles freigeschaltet“)
			if o.has("flag") and bool(data.get(str(o["flag"]), false)):
				return "once"
			if max_level() < int(o.get("level", 0)):
				return "level"
			return "once" if gift_count(id) > 0 else ""
		"daily":
			return "today" if str(g["day"].get(id, "")) == today() else ""
		"week", "weekend":
			if str(o["limit"]) == "weekend" and not Offers.is_weekend():
				return "off"
			return "week" if int(g["week"].get(id, -1)) == Offers.week() else ""
		"hero":
			return "once" if Offers.missing(id).is_empty() else ""
		"all":
			return "once" if gift_count(id) > 0 or Offers.missing(id).is_empty() else ""
		"starter":
			if starter_days() >= (o["days"] as Array).size():
				return "once"
			return "today" if starter_days() > 0 and str(g["starter"].get("date", "")) == today() else ""
	return "none"


## Angebot schenken und gutschreiben. Zurück kommen die Belohnungen für die Erfolgsmeldung
## ({type, amount} oder Held); leer = gerade nicht zu haben oder (Prime) nichts zum Zeigen.
## pick = gewählter Held eines Champion-Pakets (leer = der erste, den man noch nicht hat).
func gift_take(id: String, pick := "") -> Array:
	if gift_block(id) != "":
		return []
	var o := Offers.offer(id)
	var g := gifts()
	var items: Array = []
	var first := gift_count(id) == 0
	var list: Array = o.get("items", [])
	match str(o["limit"]):
		"tempo":
			if not first:
				list = []   # Edelsteine nur zum Erstkauf
		"starter":
			list = o["days"][starter_days()]
			g["starter"]["days"] = starter_days() + 1
			g["starter"]["date"] = today()
		"hero":
			var free := Offers.missing(id)
			if not free.has(pick):
				pick = str(free[0])
			_gift_hero(pick, items)
		"all":
			list = [{"type": "gems", "amount": Offers.collection_gems()}]   # vor dem Freischalten gerechnet
			for h in Offers.missing(id):
				_gift_hero(h, items)
	for it in list:
		var amount := int(it["amount"])
		if bool(o.get("first_double", false)) and first:
			amount *= 2
		_gift_add(str(it["type"]), amount, pick, items)
	if o.has("tempo_secs"):
		var secs := int(o["tempo_secs"])
		data["tempo3_until"] = -1 if secs < 0 else _now() + secs
	match str(o.get("flag", "")):
		"prime":
			data["prime"] = true
			data["prime_until"] = _now() + int(o["days"]) * 86400
		"pass_premium":
			# Premium-Spur: Stufen, die schon abgeholt sind, bekommen ihre Premium-Belohnung nachträglich
			data["pass_premium"] = true
			var sum := {}
			for l in data["pass_claimed"]:
				var pr := MetaData.pass_reward(int(l), true)
				sum[pr["type"]] = int(sum.get(pr["type"], 0)) + int(pr["amount"])
			for t in ["gold", "gems", "cards", "stars"]:
				if sum.has(t):
					_gift_add(t, int(sum[t]), "", items)
	if first or str(o["limit"]) != "starter":
		g["count"][id] = gift_count(id) + 1
	g["day"][id] = today()
	g["week"][id] = Offers.week()
	save_game()
	AdRules.bought(str(o.get("price", "0")))
	return items


## Held aus einem Paket freischalten
func _gift_hero(id: String, items: Array) -> void:
	data["unlocked"].append(id)
	items.append({"type": "hero", "hero": id, "amount": 1,
		"label": L.f("%s ist jetzt im Team!", str(GameData.HEROES[id]["name"]))})


func _gift_add(type: String, amount: int, hero: String, items: Array) -> void:
	match type:
		"hero":
			add_hero_cards(hero, amount)
			items.append({"type": "hero", "hero": hero, "amount": amount})
		"cards":
			add_squad_cards(amount)   # wie die Heldentruhe: nur Helden der Aufstellung
			items.append({"type": "cards", "amount": amount})
		_:
			add(type, amount)
			items.append({"type": type, "amount": amount})


# --- Wöchentliches Event ------------------------------------------------------------

## Stand der Event-Woche: {week, points, claimed}; mit einer neuen Woche beginnt alles von vorn
func event() -> Dictionary:
	var week := MetaData.event_week(Time.get_unix_time_from_system())
	var e = data.get("event")
	if not e is Dictionary or int(e.get("week", -1)) != week:
		e = {"week": week, "points": 0, "claimed": []}
		data["event"] = e
	return e


func event_theme() -> Dictionary:
	return MetaData.event_theme(int(event()["week"]))


func event_points() -> int:
	return int(event()["points"])


## Erreichte Stufen (0–10)
func event_stage() -> int:
	return mini(MetaData.EVENT_REWARDS.size(), event_points() / MetaData.EVENT_STEP)


## Zustand einer Stufe (0-basiert): done (abgeholt), ready (erreicht), lock
func event_state(k: int) -> String:
	if event()["claimed"].has(k):
		return "done"
	return "ready" if k < event_stage() else "lock"


## Erreichte, noch nicht abgeholte Stufen (roter Punkt am Shop und am Reiter Event)
func event_ready() -> int:
	var n := 0
	for k in event_stage():
		if not event()["claimed"].has(k):
			n += 1
	return n


func event_add(points: int) -> void:
	if test_mode or points <= 0:
		return
	var e := event()
	e["points"] = int(e["points"]) + points


## Stufe k abholen; gibt den Gewinn zurück ({type, amount}; Truhen: Booster-Teile) oder {}
func event_claim(k: int) -> Dictionary:
	if event_state(k) != "ready":
		return {}
	var r: Dictionary = MetaData.EVENT_REWARDS[k].duplicate()
	match str(r["type"]):
		"silver_chest":
			r = {"type": "parts", "amount": randi_range(MetaData.SILVER_CHEST_PARTS[0], MetaData.SILVER_CHEST_PARTS[1])}
			add_booster_parts(int(r["amount"]))
		"gold_chest":
			r = {"type": "parts", "amount": randi_range(MetaData.GOLD_CHEST_PARTS[0], MetaData.GOLD_CHEST_PARTS[1])}
			add_booster_parts(int(r["amount"]))
		_:
			add(str(r["type"]), int(r["amount"]))
	event()["claimed"].append(k)
	save_game()
	return r


# --- Multiplayer: Pokale, Liga, letzte Kämpfe, Saison -----------------------------

func trophies() -> int:
	return int(data.get("trophies", 0))


func mp() -> Dictionary:
	if not data.has("mp") or not data["mp"] is Dictionary:
		data["mp"] = {"games": 0, "wins": 0, "history": [], "season": -1, "season_games": 0}
	return data["mp"]


# --- Kampfkraft (verdeckt, docs/WETTBEWERB.md 1.) -----------------------------------

## Kampfkraft: eine Zahl für den Stand von Champions und Station (Heldenstufen der stärksten drei in der Aufstellung,
## Technik, Talente, Plasma-Ausbau, Booster, Basislager; Formel in MpData.power). Im Spiel nicht zu sehen; die
## Gegnersuche nimmt Kommandanten mit ähnlicher Kampfkraft.
func power() -> int:
	var lv: Array = []
	for id in squad():
		# Fähigkeiten-Stufen zählen mit: je 3 Stufen über der ersten wie 1 Heldenstufe (8/8/8: wie gut 6 Stufen)
		var sk := 0
		for k in MetaData.SKILL_KINDS:
			sk += skill_level(id, k) - 1
		lv.append(float(hero_level(id)) + sk / 3.0)
	lv.sort()
	lv.reverse()
	var top: Array = lv.slice(0, MpData.POWER_HEROES)
	var avg := 1.0
	if not top.is_empty():
		avg = 0.0
		for l in top:
			avg += float(l)
		avg /= top.size()
	var slots := booster_slots()
	var bl := 1.0
	if not slots.is_empty():
		bl = 0.0
		for id in slots:
			bl += booster_level(id)
		bl /= slots.size()
	return MpData.power(avg, battle_bonus(), bl)


## Kampfkraft im Verhältnis zu einem typischen Spieler auf derselben Station (1,0 = typisch, 1,3 = deutlich stärker)
func power_rel() -> float:
	return MpData.power_rel(power(), MpData.station_level(max_level()))


# --- Kontoname (docs/WETTBEWERB.md 3., MpNames) -----------------------------------

func account_name() -> String:
	return str(data.get("name", ""))


## Spielstände von vor den Kontonamen hießen alle „Kommandant“: Sie bekommen einen Zufallsnamen aus den Wortlisten,
## ebenso ein Name, der die Regeln nicht (mehr) erfüllt. Ein selbst gewählter gültiger Name bleibt.
func ensure_account_name() -> void:
	var n := account_name()
	if MpNames.check(n) != "" or (n == "Kommandant" and int(data.get("name_set", 0)) == 0):
		data["name"] = MpNames.random_name()


## Darf der Name jetzt geändert werden? Der erste eigene Name ist frei, danach höchstens einmal in 30 Tagen.
## Leer = ja, sonst der Hinweis für die Anzeige.
func name_change_block(now := -1) -> String:
	if now < 0:
		now = _now()
	if int(data.get("name_set", 0)) == 0:
		return ""
	var next := int(data.get("name_time", 0)) + MpNames.CHANGE_DAYS * 86400
	if now >= next:
		return ""
	var d := Time.get_date_dict_from_unix_time(next)
	return L.t("Deinen Namen kannst du ab dem %02d.%02d.%d wieder ändern.") % [d["day"], d["month"], d["year"]]


## Neuen Kontonamen setzen. Leer = gespeichert, sonst der Hinweis, warum nicht.
func set_account_name(name: String, now := -1) -> String:
	if now < 0:
		now = _now()
	var n := MpNames.clean(name)
	if n == account_name():
		return "Das ist schon dein Name."
	var err := MpNames.check(n)
	if err != "":
		return err
	err = name_change_block(now)
	if err != "":
		return err
	data["name"] = n
	data["name_set"] = int(data.get("name_set", 0)) + 1
	data["name_time"] = now
	save_game()
	return ""


## Gegnersuche für diesen Spielstand: Pokale, Kampfkraft, nicht die Gegner des letzten Kampfes (MpMatch)
func mp_find(level: int, seed: int, hero := "") -> MpMatch:
	return MpMatch.new(level, trophies(), seed, hero, power_rel(), mp_last_opponents())


## Namen der Gegner im letzten Mehrspieler-Kampf (die nächste Suche meidet sie)
func mp_last_opponents() -> Array:
	return (mp().get("last_opp", []) as Array).duplicate()


## Liga, in der der Spieler steht (mit Abstiegsschutz: MpData.league_held); wird im Spielstand mitgeführt
func mp_league() -> int:
	var m := mp()
	var held := MpData.league_held(trophies(), int(m.get("league", MpData.league_index(trophies()))))
	m["league"] = held
	return held


## Liga und Stufe als Name, z. B. „Silber-Liga II“
func mp_rank_name() -> String:
	return MpData.rank_name(trophies(), mp_league())


## Ergebnis eines Kampfes speichern: Pokale, Liga und Stufe, Verlauf (die letzten 10). Gibt die Pokal-Änderung zurück.
## Danach steht in mp(): „rank_up“ (0 = kein Aufstieg, 1 = höhere Stufe, 2 = höhere Liga).
func mp_record(place: int, standings: Array) -> int:
	var m := mp()
	var before := trophies()
	var league_before := mp_league()
	var d := MpData.trophy_delta(before, place, league_before)
	if not test_mode:
		var step_before := MpData.rank_step(before, league_before)
		var best_league := maxi(int(m.get("best_league", 0)), MpData.league_index(maxi(int(m.get("best_trophies", 0)), before)))
		data["trophies"] = before + d
		var league_after := mp_league()
		m["rank_up"] = 2 if league_after > league_before else (1 if MpData.rank_step(before + d, league_after) > step_before else 0)
		m["season_best"] = maxi(int(m.get("season_best", 0)), league_after)
		m.erase("league_up")      # früher: Kampfzellen beim ersten Aufstieg (02.12.2026 gestrichen)
		m["best_league"] = maxi(best_league, league_after)
		m["best_trophies"] = maxi(int(m.get("best_trophies", 0)), before + d)
		m["games"] = int(m["games"]) + 1
		m["season_games"] = int(m.get("season_games", 0)) + 1
		if place == 1:
			m["wins"] = int(m["wins"]) + 1
		var rows: Array = []
		for e in standings:
			rows.append({"name": e["name"], "hero": e["hero"], "kills": e["kills"], "secs": int(e["secs"]),
				"points": e["points"], "me": e.get("me", false)})
		var hist: Array = m["history"]
		hist.push_front({"date": today(), "place": place, "delta": d, "rows": rows})
		# Die nächste Gegnersuche nimmt nicht dieselben Gegner noch einmal
		m["last_opp"] = standings.filter(func(e: Dictionary) -> bool: return not e.get("me", false)).map(
			func(e: Dictionary) -> String: return str(e["name"]))
		while hist.size() > 10:
			hist.pop_back()
		save_game()
	return d


## Liga-Rangliste der laufenden Saison: 30 Kommandanten derselben Stufe (inkl. Spieler), absteigend.
## Die anderen sind im Pilot Computergegner; ihre Pokale wachsen über die Saison langsam an.
func leaderboard(now := -1) -> Array:
	if now < 0:
		now = _now()
	var season := MpData.season(now)
	var mine := trophies()
	var league := mp_league()
	var span: Array = MpData.tier_range(mine, league)
	var lo: int = span[0]
	var hi: int = span[1]
	var rng := RandomNumberGenerator.new()
	rng.seed = season * 101 + MpData.rank_step(mine, league) * 7 + 3
	var used: Array = []
	var progress := 1.0 - float(MpData.season_left(now)) / float(MpData.SEASON_DAYS * 86400)
	var rows: Array = []
	for i in 29:
		var n := MpNames.bot_name(rng, used)
		used.append(n)
		var base := rng.randf_range(lo, lo + (hi - lo) * 0.85)
		var gain := rng.randf_range(0.0, (hi - lo) * 0.25)
		rows.append({"name": n, "hero": GameData.HERO_IDS[rng.randi_range(0, GameData.HERO_IDS.size() - 1)],
			"trophies": int(base + gain * progress), "me": false})
	var me_hero: String = squad()[0] if not squad().is_empty() else "dusty"
	rows.append({"name": "DU", "hero": me_hero, "trophies": mine, "me": true})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["trophies"] != b["trophies"]:
			return a["trophies"] > b["trophies"]
		return bool(a["me"]))
	for i in rows.size():
		rows[i]["rank"] = i + 1
	return rows


func leaderboard_rank() -> int:
	for r in leaderboard():
		if r["me"]:
			return int(r["rank"])
	return 30


## Saisonwechsel (alle zwei Wochen): Wer in der letzten Saison gespielt hat, bekommt die Truhe der höchsten Liga, die
## er in ihr erreicht hat (MetaData.MP_SEASON_CHEST). Danach sinken Pokale über 1.000 um ein Viertel des Überschusses
## (MpData.season_reset), die Liga richtet sich neu nach den Pokalen. Gibt die Gewinne zurück (leer = nichts).
func mp_season_check(now := -1) -> Array:
	var m := mp()
	if now < 0:
		now = _now()
	var cur := MpData.season(now)
	var last := int(m.get("season", -1))
	if last == cur:
		return []
	var got: Array = []
	if last >= 0:
		if int(m.get("season_games", 0)) > 0:
			var best := clampi(maxi(int(m.get("season_best", 0)), mp_league()), 0, MetaData.MP_SEASON_CHEST.size() - 1)
			for r in MetaData.MP_SEASON_CHEST[best]:
				var g := grant(r)
				g["source"] = L.f("Saison-Truhe · %s", MpData.LEAGUES[best]["name"])
				got.append(g)
		data["trophies"] = MpData.season_reset(trophies())
		m["league"] = MpData.league_index(trophies())
	m["season"] = cur
	m["season_games"] = 0
	m["season_best"] = mp_league()
	save_game()
	return got


# --- Modus Challenge (ChallengeData) ------------------------------------------------

## Stand: geöffnete Kisten („Planet-Kiste“, z. B. „2-3“ = Eiswelt schwer) und Zahl der Kämpfe
func chal() -> Dictionary:
	if not data.get("challenge") is Dictionary:
		data["challenge"] = {}
	var c: Dictionary = data["challenge"]
	if not c.get("done") is Array:
		c["done"] = []
	if not c.has("games"):
		c["games"] = 0
	return c


func challenge_done(planet: int, tier: int) -> bool:
	return (chal()["done"] as Array).has("%d-%d" % [planet, tier])


func challenge_count() -> int:
	return (chal()["done"] as Array).size()


## Planet im Abenteuer geschafft (sein letztes Level gewonnen)?
func _planet_done(planet: int) -> bool:
	var lvl := ChallengeData.level_of(planet)
	return test_mode or data["won_levels"].has("N%d" % lvl) or data["won_levels"].has("S%d" % lvl) or int(data["max_level"]) > lvl


func challenge_unlocked() -> bool:
	return _planet_done(1)


## Warum diese Kiste noch zu ist (leer = spielbar): „mittel“ öffnet den nächsten Planeten, „schwer“ ist nie Pflicht
func challenge_block(planet: int, tier: int) -> String:
	if tier > ChallengeData.EASY:
		if challenge_done(planet, tier - 1):
			return ""
		return L.f("Schaffe zuerst „%s“ auf diesem Planeten.", L.t(ChallengeData.NAMES[tier - 1]))
	if not _planet_done(planet):
		return L.t("Schaffe zuerst Level %d im Abenteuer.") % ChallengeData.level_of(planet)
	if planet > 1 and not challenge_done(planet - 1, ChallengeData.MEDIUM):
		return L.f("Schaffe zuerst „mittel“ auf dem Planeten davor: %s.", L.t(ChallengeData.planet_name(planet - 1)))
	return ""


## Planet, auf dem es weitergeht: der erste mit einer offenen Pflicht-Kiste (einfach, mittel), sonst 0
func challenge_next() -> int:
	for p in range(1, ChallengeData.PLANETS + 1):
		for t in [ChallengeData.EASY, ChallengeData.MEDIUM]:
			if not challenge_done(p, t) and challenge_block(p, t) == "":
				return p
	return 0


## Sieg in einer Kiste: {"first": zum ersten Mal, "new": neu spielbare Kisten [[Planet, Kiste], …]}
func challenge_win(planet: int, tier: int) -> Dictionary:
	if challenge_done(planet, tier):
		return {"first": false, "new": []}
	(chal()["done"] as Array).append("%d-%d" % [planet, tier])
	var fresh: Array = []
	if tier < ChallengeData.HARD:
		fresh.append([planet, tier + 1])
	if tier == ChallengeData.MEDIUM and planet < ChallengeData.PLANETS and not challenge_done(planet + 1, ChallengeData.EASY) \
			and challenge_block(planet + 1, ChallengeData.EASY) == "":
		fresh.append([planet + 1, ChallengeData.EASY])
	save_game()
	return {"first": true, "new": fresh}


# --- Weltraumschlacht (SpaceData) ---------------------------------------------------

## Stand in der Weltraumschlacht: Kometen, Läufe, freie Läufe heute, letzte Arena, zuletzt gewählter Held und Stufe
func space() -> Dictionary:
	var s = data.get("space")
	if not s is Dictionary:
		s = {}
		data["space"] = s
	s.merge({"comets": 0, "games": 0, "wins": 0, "runs": 0, "runs_date": "", "arena": "", "hero": "dusty", "tier": "einfach", "bosses": {},
		# Saison (SpaceLeague): Nummer (-1 = noch nie), Läufe, höchste Liga, bester Sieg und Zeitpunkt des jetzigen Standes;
		# Finale zum Abholen, Abzeichen [[Saison, Liga], …], beste Liga überhaupt, offener Lauf, Hinweis „startet neu“
		"season": -1, "season_games": 0, "season_best": 0, "win": {}, "at": 0, "finale": {}, "badges": [], "best_league": 0,
		"open": "", "notice": false})
	return s


## Saisonwechsel der Kometen-Liga: Wer gespielt hat, bekommt ein Finale zum Abholen und ein Abzeichen, danach beginnt er
## bei null. Beim ersten Mal (Spielstand von vor den Saisons) bleibt die Liga als Abzeichen „Vorsaison“ (Saison 0).
func space_season_check(now := -1) -> void:
	var s := space()
	var cur := SpaceLeague.season(now if now >= 0 else _now())
	var last := int(s["season"])
	if cur <= last:
		return
	if last < 0:
		if int(s["games"]) > 0:
			var had := SpaceData.league(int(s["comets"]))
			s["best_league"] = had
			(s["badges"] as Array).append([0, had])
			s["notice"] = true
	elif int(s["season_games"]) > 0:
		space_claim()   # ein altes, nie abgeholtes Finale geht nicht verloren
		var best := maxi(int(s["season_best"]), SpaceData.league(int(s["comets"])))
		s["finale"] = {"season": last, "league": best, "comets": int(s["comets"]), "rank": space_rank(SpaceLeague.ends(last) - 1)}
		(s["badges"] as Array).append([last, best])
		s["best_league"] = maxi(int(s["best_league"]), best)
	s.merge({"season": cur, "season_games": 0, "season_best": 0, "win": {}, "at": 0, "comets": 0, "open": ""}, true)
	save_game()


## Belohnung des Finales abholen; leer = nichts da
func space_claim() -> Array:
	var s := space()
	var f: Dictionary = s["finale"]
	if f.is_empty():
		return []
	s["finale"] = {}
	var got: Array = []
	for r in SpaceLeague.chest(int(f["league"])):
		got.append(grant(r))
	save_game()
	return got


## Rangliste der eigenen Liga in der laufenden Saison, bester zuerst
func space_board(now := -1) -> Array:
	var s := space()
	return SpaceLeague.board({"name": "DU", "hero": str(s["hero"]), "comets": int(s["comets"]), "win": s["win"], "at": int(s["at"]), "me": true},
		now if now >= 0 else _now())


func space_rank(now := -1) -> int:
	for r in space_board(now):
		if r["me"]:
			return int(r["rank"])
	return 1


## Ein Lauf, der ohne Ergebnis endete (Spiel mitten im Kampf geschlossen), zählt ab Kristall als Niederlage wie „Aufgeben“.
## Gibt die verlorenen Kometen zurück.
func space_aborted() -> int:
	var s := space()
	var tier := str(s["open"])
	if tier == "":
		return 0
	s["open"] = ""
	var before := int(s["comets"])
	if SpaceLeague.loss(before) > 0:
		s["comets"] = SpaceData.comets_after(before, tier, 0.0, false)
		s["at"] = _now()
		s["season_games"] = int(s["season_games"]) + 1
	save_game()
	return before - int(s["comets"])


## Helden der Weltraumschlacht: die vier vom Anfang immer, die übrigen nur, wer sie freigeschaltet hat
func space_hero(id: String) -> bool:
	return id in SpaceData.HERO_BASE or hero_unlocked(id)


func space_unlocked() -> bool:
	var need := SpaceData.UNLOCK_LEVEL
	return test_mode or data["won_levels"].has("N%d" % need) or data["won_levels"].has("S%d" % need) or max_level() > need


## Freie Läufe, die heute noch übrig sind
func space_free_left() -> int:
	var s := space()
	if str(s["runs_date"]) != today():
		return SpaceData.FREE_RUNS
	return maxi(0, SpaceData.FREE_RUNS - int(s["runs"]))


func space_can_start() -> bool:
	return space_free_left() > 0 or cells_can_pay()


## Einen Lauf bezahlen (erst die freien des Tages, danach Kampfzellen) und Arena und Boss auslosen, nie zweimal
## dasselbe hintereinander. Gibt die Arena zurück, "" = nicht bezahlt.
func space_start(hero: String, tier: String) -> String:
	space_season_check()
	var s := space()
	if not test_mode:
		if space_free_left() > 0:
			if str(s["runs_date"]) != today():
				s["runs_date"] = today()
				s["runs"] = 0
			s["runs"] = int(s["runs"]) + 1
		elif not use_cells():
			return ""
	var pool: Array = SpaceData.ARENAS.filter(func(a: String) -> bool: return a != str(s["arena"]))
	s["arena"] = pool.pick_random()
	var foes: Array = (SpaceData.TIER[tier]["bosses"] as Array).filter(func(b: String) -> bool: return b != str(s["bosses"].get(tier, "")))
	s["bosses"][tier] = foes.pick_random()
	s["hero"] = hero
	s["tier"] = tier
	s["open"] = "" if test_mode else tier
	save_game()
	return str(s["arena"])


## Boss des zuletzt gestarteten Laufs auf dieser Stufe (space_start lost ihn aus)
func space_boss(tier: String) -> String:
	return str(space()["bosses"].get(tier, SpaceData.TIER[tier]["bosses"][0]))


## Ein Lauf ist zu Ende: Kometen gutschreiben. capped = die Stufe zählt bei diesem Stand nicht mehr
func space_record(tier: String, secs: float, won: bool) -> Dictionary:
	space_season_check()
	var s := space()
	var before := int(s["comets"])
	var after := SpaceData.comets_after(before, tier, secs, won)
	if not test_mode:
		s["comets"] = after
		s["games"] = int(s["games"]) + 1
		s["wins"] = int(s["wins"]) + int(won)
		s["open"] = ""
		s["season_games"] = int(s["season_games"]) + 1
		s["season_best"] = maxi(int(s["season_best"]), SpaceData.league(after))
		if after != before:
			s["at"] = _now()
		var win := {"tier": SpaceData.TIERS.find(tier), "secs": secs}
		if won and SpaceLeague.better(win, s["win"]):
			s["win"] = win
		save_game()
	return {"before": before, "comets": after, "tier": tier, "capped": not SpaceLeague.counts(tier, before)}


# --- Monats-Event „Zeitlauf“ (TimeRun) ----------------------------------------------

## Stand im Zeitlauf: beste Zeit je Strecke {"1": Sekunden}, wann der jetzige Stand erreicht wurde, Versuche heute, beendete
## Kämpfe, ob die Belohnung am Ende abgeholt ist
func run_state() -> Dictionary:
	var s = data.get("time_run")
	if not s is Dictionary:
		s = {}
		data["time_run"] = s
	s.merge({"best": {}, "at": 0, "tries": 0, "date": "", "games": 0, "claimed": false})
	return s


func run_unlocked() -> bool:
	var need := TimeRun.UNLOCK_LEVEL
	return test_mode or data["won_levels"].has("N%d" % need) or data["won_levels"].has("S%d" % need) or max_level() > need


func run_tries_left() -> int:
	var s := run_state()
	return TimeRun.TRIES if str(s["date"]) != today() else maxi(0, TimeRun.TRIES - int(s["tries"]))


## Einen Versuch nehmen; false = heute keiner mehr oder das Event läuft nicht
func run_pay() -> bool:
	if test_mode:
		return true
	if not run_unlocked() or not TimeRun.running(_now()) or run_tries_left() <= 0:
		return false
	var s := run_state()
	if str(s["date"]) != today():
		s["date"] = today()
		s["tries"] = 0
	s["tries"] = int(s["tries"]) + 1
	save_game()
	return true


## Rangliste des Events, schnellste Gesamtzeit zuerst; nach dem Ende bleibt der Schlussstand stehen
func run_board(now := -1) -> Array:
	var s := run_state()
	var me := {}
	if not (s["best"] as Dictionary).is_empty():
		me = {"name": "DU", "hero": squad()[0], "secs": TimeRun.total(s["best"]), "at": int(s["at"]), "me": true, "done": (s["best"] as Dictionary).size()}
	return TimeRun.board(me, mini(now if now >= 0 else _now(), TimeRun.end() - 1))


## Eigener Platz: {"rank", "count", "top"}; rank 0 = noch keine Zeit
func run_place(now := -1) -> Dictionary:
	var rows := run_board(now)
	for r in rows:
		if r["me"]:
			return {"rank": int(r["rank"]), "count": rows.size(), "top": TimeRun.top_of(int(r["rank"]), rows.size())}
	return {"rank": 0, "count": rows.size(), "top": 0}


## Ein Versuch ist zu Ende. Nur wer das Ziel erreicht, bekommt eine Zeit; ein Kampf, der über das Ende des Events hinausgeht,
## zählt nicht mehr.
func run_record(stage: int, secs: float, won: bool) -> Dictionary:
	var s := run_state()
	var best: Dictionary = s["best"]
	var key := str(stage)
	var before := run_place()
	var old := float(best.get(key, 0.0))
	secs = minf(secs, TimeRun.LIMIT)
	var better: bool = won and TimeRun.running(_now()) and (old <= 0.0 or secs < old)
	s["games"] = int(s["games"]) + 1
	if better:
		best[key] = secs
		s["at"] = _now()
	save_game()
	return {"stage": stage, "secs": secs, "won": won, "old": old, "better": better, "total": TimeRun.total(best), "done": best.size(),
		"before": before, "place": run_place()}


## Wartet nach dem Ende des Events eine Belohnung?
func run_reward_ready(now := -1) -> bool:
	var s := run_state()
	return TimeRun.planned() and (now if now >= 0 else _now()) >= TimeRun.end() and not bool(s["claimed"]) and int(s["games"]) > 0


## Belohnung nach Bereich abholen; wer mitgemacht, aber kein Ziel erreicht hat, bekommt die für alle. Leer = nichts da
func run_claim(now := -1) -> Array:
	if not run_reward_ready(now):
		return []
	var top := int(run_place(now)["top"])
	var r := TimeRun.reward(top if top > 0 else 100)
	run_state()["claimed"] = true
	if bool(r["badge"]):
		event_badges().append(["zeitlauf", top])
	var got: Array = []
	for it in r["items"]:
		got.append(grant(it))
	save_game()
	return got


## Abzeichen aus Monats-Events fürs Profil: [[Event, Bereich], …]
func event_badges() -> Array:
	if not data.get("event_badges") is Array:
		data["event_badges"] = []
	return data["event_badges"]


# --- Modus Überleben (SurvivalData) ------------------------------------------------

## Stand im Modus Überleben: Bestzeit, freie Läufe heute, Sternensplitter, Werkstatt, Woche
func surv() -> Dictionary:
	var s = data.get("survival")
	if not s is Dictionary:
		s = {}
		data["survival"] = s
	for k in ["best", "week_best"]:
		if not s.has(k):
			s[k] = 0.0
	for k in ["runs", "games", "shards", "week_games", "bosses"]:
		if not s.has(k):
			s[k] = 0
	for k in ["week", "reward_week"]:
		if not s.has(k):
			s[k] = -1
	if not s.has("runs_date"):
		s["runs_date"] = ""
	if not s.has("shop") or not s["shop"] is Dictionary:
		s["shop"] = {}
	return s


## Spielbar, sobald Level 25 gewonnen ist (U2: „Planet 2 und ein Boss geschafft“)
func survival_unlocked() -> bool:
	var need := SurvivalData.UNLOCK_LEVEL
	return test_mode or data["won_levels"].has("N%d" % need) or data["won_levels"].has("S%d" % need) or max_level() > need


func survival_best() -> float:
	return float(surv()["best"])


func survival_shards() -> int:
	return int(surv()["shards"])


## Freie Läufe, die heute noch übrig sind
func survival_free_left() -> int:
	var s := surv()
	if str(s["runs_date"]) != today():
		return SurvivalData.FREE_RUNS
	return maxi(0, SurvivalData.FREE_RUNS - int(s["runs"]))


func survival_can_start() -> bool:
	return survival_free_left() > 0 or cells_can_pay()


## Einen Lauf bezahlen: erst die freien Läufe des Tages, danach Kampfzellen
func survival_pay() -> bool:
	if test_mode:
		return true
	var s := surv()
	if str(s["runs_date"]) != today():
		s["runs_date"] = today()
		s["runs"] = 0
	if int(s["runs"]) < SurvivalData.FREE_RUNS:
		s["runs"] = int(s["runs"]) + 1
		save_game()
		return true
	return use_cells()


## Stufe einer Verbesserung in der Werkstatt
func survival_shop_level(id: String) -> int:
	return int(surv()["shop"].get(id, 0))


## Wirkung einer Verbesserung für den nächsten Lauf (SurvivalData.effect)
func survival_effect(id: String) -> float:
	return SurvivalData.effect(id, survival_shop_level(id))


## Nächste Stufe einer Verbesserung kaufen (Sternensplitter)
func survival_buy(id: String) -> bool:
	var lvl := survival_shop_level(id)
	var p := SurvivalData.price(id, lvl)
	var s := surv()
	if p < 0 or int(s["shards"]) < p:
		return false
	s["shards"] = int(s["shards"]) - p
	s["shop"][id] = lvl + 1
	save_game()
	return true


## Ein Lauf ist zu Ende: Zeit, Bestzeit, Woche, Sternensplitter. Gibt die Auswertung für das Ergebnis zurück.
func survival_record(secs: float, bosses: int) -> Dictionary:
	survival_week_check()
	var s := surv()
	var sh := SurvivalData.shards(secs, bosses)
	var out := {"secs": secs, "bosses": bosses, "shards": sh, "best_before": float(s["best"]),
		"new_best": secs > float(s["best"]) + 0.5, "medals": SurvivalData.medals_for(secs),
		"new_medals": maxi(0, SurvivalData.medals_for(secs) - SurvivalData.medals_for(float(s["best"]))),
		"week_rank_before": survival_week_rank() if int(s["week_games"]) > 0 else 0}
	if not test_mode:
		s["shards"] = int(s["shards"]) + int(sh["total"])
		s["games"] = int(s["games"]) + 1
		s["week_games"] = int(s["week_games"]) + 1
		s["bosses"] = int(s["bosses"]) + bosses
		s["best"] = maxf(float(s["best"]), secs)
		s["week_best"] = maxf(float(s["week_best"]), secs)
		save_game()
	out["week_rank"] = survival_week_rank()
	out["best"] = float(s["best"])
	return out


## Wochenliste: 50 Kommandanten mit ähnlicher Kampfkraft (im Pilot Computergegner; ihre Zeiten wachsen über die
## Woche). Gibt die Zeilen absteigend nach Zeit zurück: {name, hero, secs, me, rank}.
func survival_week_board(now := -1.0) -> Array:
	if now < 0.0:
		now = Time.get_unix_time_from_system()
	var s := surv()
	var wk := SurvivalData.week(now)
	var mine := float(s["week_best"]) if int(s["week"]) == wk else 0.0
	# Gruppe nach Kampfkraft: die eigene Bestzeit (sonst 5 Minuten) als Mitte der Gruppe
	var center := clampf(float(s["best"]) if float(s["best"]) > 0.0 else 300.0, 240.0, 760.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = wk * 131 + int(center / 30.0) * 17 + 5
	var progress := clampf((now - (float(wk) * 604800.0 - 3.0 * 86400.0)) / 604800.0, 0.0, 1.0)
	var used: Array = []
	var rows: Array = []
	for i in SurvivalData.GROUP - 1:
		var n := MpNames.bot_name(rng, used)
		used.append(n)
		var full := center * rng.randf_range(0.55, 1.4)
		var t := full * (0.55 + 0.45 * pow(progress, 0.6)) * rng.randf_range(0.97, 1.0)
		rows.append({"name": n, "hero": GameData.HERO_IDS[rng.randi_range(0, GameData.HERO_IDS.size() - 1)],
			"secs": minf(t, 1150.0), "me": false})
	var me_hero: String = squad()[0] if not squad().is_empty() else "dusty"
	rows.append({"name": "DU", "hero": me_hero, "secs": mine, "me": true})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if not is_equal_approx(float(a["secs"]), float(b["secs"])):
			return float(a["secs"]) > float(b["secs"])
		return bool(a["me"]))
	for i in rows.size():
		rows[i]["rank"] = i + 1
	_spread_heroes(rows)
	return rows


## Ranglisten: Die Köpfe der Computergegner sind zufällig gezogen; in sieben Zeilen wiederholen sich dabei oft welche.
## Hier bekommt jede Zeile einen Kopf, den keine der sechs Zeilen darüber hat (die eigene Zeile bleibt, wie sie ist).
## Fest nach der Reihenfolge, also bei gleicher Liste immer gleich (Kommentar aus der Besichtigung, 08.12.2026).
static func _spread_heroes(rows: Array, window := 6) -> void:
	var ids: Array = GameData.HERO_IDS
	for i in rows.size():
		if rows[i]["me"]:
			continue
		var near: Array = []
		for j in range(maxi(0, i - window), i):
			near.append(rows[j]["hero"])
		var k := ids.find(rows[i]["hero"])
		for step in ids.size():
			var h: String = ids[(k + step) % ids.size()]
			if not near.has(h):
				rows[i]["hero"] = h
				break


func survival_week_rank(now := -1.0) -> int:
	for r in survival_week_board(now):
		if r["me"]:
			return int(r["rank"])
	return SurvivalData.GROUP


## Bestenliste: die besten Zeiten aller Kommandanten (im Pilot Computergegner, feste Liste). Die eigene Zeile hat
## „rank“ 0, wenn sie nicht unter den ersten 100 ist.
func survival_best_board() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var used: Array = []
	var rows: Array = []
	var t := 1010.0
	for i in SurvivalData.BEST_LIST:
		var n := MpNames.bot_name(rng, used)
		used.append(n)
		rows.append({"name": n, "hero": GameData.HERO_IDS[rng.randi_range(0, GameData.HERO_IDS.size() - 1)],
			"secs": t, "me": false})
		t -= rng.randf_range(2.0, 6.5) * (1.0 if i < 20 else 0.6)
	var me_hero: String = squad()[0] if not squad().is_empty() else "dusty"
	var mine := survival_best()
	var me := {"name": "DU", "hero": me_hero, "secs": mine, "me": true, "rank": 0}
	rows.append(me)
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["secs"]) > float(b["secs"]))
	for i in rows.size():
		rows[i]["rank"] = i + 1
	_spread_heroes(rows)
	if int(me["rank"]) > SurvivalData.BEST_LIST or mine <= 0.0:
		me["rank"] = 0
		rows.erase(me)
		rows.append(me)
	return rows


## Wochenwechsel: Wer in der letzten Woche gespielt hat, bekommt die Belohnung seines Platzes in der Gruppe
## (SurvivalData.WEEK_REWARDS). Gibt die Gewinne zurück (leer = nichts).
func survival_week_check(now := -1.0) -> Array:
	if now < 0.0:
		now = Time.get_unix_time_from_system()
	var s := surv()
	var cur := SurvivalData.week(now)
	var last := int(s["week"])
	if last == cur:
		return []
	var got: Array = []
	if last >= 0 and int(s["week_games"]) > 0:
		# Platz zum Ende der letzten Woche (die Liste dieses Zeitpunkts nachbilden)
		var end_time := float(last + 1) * 604800.0 - 3.0 * 86400.0 - 1.0
		var rank := survival_week_rank(end_time)
		var r := SurvivalData.week_reward(rank)
		var items: Array = [{"type": "gems", "amount": r[0]}, {"type": "cards", "amount": r[1]}, {"type": "shards", "amount": r[2]}]
		for it in items:
			if int(it["amount"]) > 0:
				var g := grant(it)
				g["source"] = L.t("Überleben · Platz %d der Woche") % rank
				got.append(g)
	s["week"] = cur
	s["week_best"] = 0.0
	s["week_games"] = 0
	save_game()
	return got


# --- Boni für den Kampf (Tech-Baum, Talente) -----------------------------------

## Alle Boni gesammelt, damit main.gd sie beim Levelstart anwenden kann.
func battle_bonus() -> Dictionary:
	if GameData.time_run > 0:
		return TimeRun.BONUS.duplicate(true)
	var shield := 0.04 * talent_level("bollwerk")
	if has_tech("shield1"):
		shield += 0.1
	if has_tech("shield2"):
		shield += 0.1
	if has_tech("shield3"):
		shield += 0.15
	var crit := 0.02 * talent_level("scharfschuetze")
	if has_tech("crit"):
		crit += 0.05
	if has_tech("crit2"):
		crit += 0.05
	var gates: Array[String] = []
	if ammo_level("gate") >= 1:
		gates.append("plus3")
	if ammo_level("gate") >= 2:
		gates.append("x2")
	var bb := base_bonus()
	var out := {
		"shield": shield,
		"start_ammo": 5 * ammo_level("start"),
		"lever": 1.5 * ammo_level("lever"),
		"lever_balls": 2 * ammo_level("lever"),
		"count": ammo_level("count"),
		"rate": 0.06 * ammo_level("rate"),
		"crit": crit,
		"cap": 8 * ammo_level("cap") + 6 * talent_level("munitionslager"),
		"xp": (0.1 if has_tech("xp") else 0.0) + (0.1 if has_tech("xp2") else 0.0) + 0.05 * talent_level("lernfreude"),
		"gates": gates,
		"reload": 0.04 * talent_level("schnelllader"),
		"heal": 0.02 * talent_level("sanitaet") + (0.01 if has_tech("heal") else 0.0),
		"gold": 0.08 * talent_level("kopfgeld") + (0.1 if has_tech("gold") else 0.0),
		"damage": 0.03 * talent_level("feuerkraft") + (0.05 if has_tech("damage") else 0.0),
		"lucky": 0.04 * talent_level("glueckspilz"),
		"ult_rate": 0.04 * talent_level("funkenherz"),
		"booster_cd": 0.04 * talent_level("werkzeugkiste"),
		"enemy_slow": 0.02 * talent_level("schwerefeld"),
	}
	# Basislager: Verstärker kommen dazu (ganze Zahlen bei Plasma-Werten)
	for k in bb.keys():
		var v: float = bb[k]
		if k in ["start_ammo", "cap"]:
			out[k] = int(out.get(k, 0)) + int(round(v))
		else:
			out[k] = float(out.get(k, 0.0)) + v
	return out
