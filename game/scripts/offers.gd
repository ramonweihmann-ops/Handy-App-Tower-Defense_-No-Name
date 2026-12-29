class_name Offers
## Angebote für Echtgeld (Preise und Inhalte vom Nutzer am 29.12.2026 freigegeben) und die wechselnden Aktionen.
##
## Gold und Karten sind in Siegen festgelegt und wachsen deshalb mit dem höchsten Level; angezeigt und gutgeschrieben
## wird dieselbe runde Zahl (Karten auf Zehner, Gold auf 500, ab 10.000 auf volle Tausender). Alle Angebote sind für
## jeden Spieler gleich: Preis und Inhalt hängen nur vom Kalender und vom höchsten Level ab, nie davon, ob jemand zahlt.
## In der Testphase schenkt Save.gift_take das Angebot (MetaData.GIFT_PHASE).
##
## "limit": once = einmal, daily = einmal am Tag, week = einmal je Woche (neue Woche ab Montag 0 Uhr), weekend = einmal
## je Wochenende (Freitag 0 Uhr bis Sonntag 24 Uhr), starter = drei Tage nacheinander, tempo = läuft eine Zeit lang,
## days = läuft "days" Tage, hero = ein Held aus "heroes" zur Wahl (jeden gibt es einmal), all = Helden-Sammlung.

const PRIME_DAYS := 30
## Champion-Pakete: Hier sucht sich der Spieler den Helden aus
const CHAMP_BIG := ["nerd", "biker", "agent"]
const CHAMP_SMALL := ["lilli", "fuenkchen", "bello"]
## Helden-Sammlung: alle sechs; wer schon welche hat, bekommt deren Preis in Edelsteinen zurück
const COLLECTION := ["lilli", "nerd", "fuenkchen", "biker", "bello", "agent"]
## Aktion der Woche (0,99 €): vier Themen reihum, jeden Montag das nächste
const WEEKS := ["karten", "gold", "energie", "sterne"]
const WEEK_NAMES := {"karten": "Karten-Woche", "gold": "Gold-Woche", "energie": "Energie-Woche", "sterne": "Sterne-Woche"}
## Held der Woche: in der Woche mit dem vierten Montag des Monats 20 % billiger. Jeden Monat ein anderer, also jeder Held
## genau zweimal im Jahr (Januar und Juli Fünkchen, Februar und August Lilli …), damit der normale Preis echt bleibt.
const SALE_ORDER := ["fuenkchen", "lilli", "nerd", "bello", "biker", "agent"]
const SALE_PERCENT := 20
const DAY := 86400

## Tests und Prüfbilder: so tun, als sei es diese Ortszeit (Unix-Sekunden, 0 = echte Uhr)
static var fake_now := 0


## Ortszeit als Unix-Sekunden (die Aktionen wechseln um Mitternacht beim Spieler)
static func now() -> int:
	if fake_now > 0:
		return fake_now
	return int(Time.get_unix_time_from_system()) + int(Time.get_time_zone_from_system().get("bias", 0)) * 60


## Laufende Nummer der Woche, wechselt montags um 0 Uhr Ortszeit (der 1.1.1970 war ein Donnerstag)
static func week(t := 0) -> int:
	return floori(((now() if t == 0 else t) + 3 * DAY) / 604800.0)


static func week_end() -> int:
	return (week() + 1) * 604800 - 3 * DAY


## Wochentag 0 = Montag … 6 = Sonntag
static func weekday() -> int:
	return posmod(floori(now() / float(DAY)) + 3, 7)


static func is_weekend() -> bool:
	return weekday() >= 4


static func week_theme() -> String:
	return WEEKS[posmod(week(), WEEKS.size())]


## Held der Woche oder "" (nur in der Woche mit dem vierten Montag des Monats)
static func sale_hero() -> String:
	var monday := Time.get_datetime_dict_from_unix_time(week() * 604800 - 3 * DAY)
	if int(monday["day"]) < 22 or int(monday["day"]) > 28:
		return ""
	return SALE_ORDER[(int(monday["month"]) - 1) % SALE_ORDER.size()]


## Preis eines Helden in Edelsteinen, in seiner Woche 20 % weniger (immer eine glatte Zehnerzahl)
static func hero_gems(id: String) -> int:
	var full := MetaData.hero_gems(id)
	return roundi(full * (100 - SALE_PERCENT) / 1000.0) * 10 if id == sale_hero() else full


# --- Mengen -------------------------------------------------------------------------------

## Gold aus so vielen Siegen auf diesem Level, rund
static func gold(wins: float, level: int) -> int:
	var raw := wins * MetaData.win_gold(maxi(1, level))
	return roundi(raw / 1000.0) * 1000 if raw >= 10000.0 else maxi(500, roundi(raw / 500.0) * 500)


## Heldenkarten aus so vielen Siegen (vier Helden im Kampf), auf Zehner
static func cards(wins: float, level: int) -> int:
	return tens(wins * 4 * MetaData.win_cards(maxi(1, level)))


## Karten eines einzelnen Helden aus so vielen Siegen, auf Zehner
static func hero_cards(wins: float, level: int) -> int:
	return tens(wins * MetaData.win_cards(maxi(1, level)))


static func tens(raw: float) -> int:
	return maxi(10, roundi(raw / 10.0) * 10)


static func _i(type: String, amount: int) -> Dictionary:
	return {"type": type, "amount": amount}


# --- Angebote -----------------------------------------------------------------------------

## Alle Kürzel außer den Edelstein-Paketen (paket0 … paket5)
const IDS := ["starter", "kartentruhe", "woche", "wochenende", "prime", "champ-gross", "champ-klein", "level10", "level30",
	"level60", "sammlung", "pass", "talentsterne", "tempo0", "tempo1", "tempo2"]
const LEVEL_PACKS := ["level10", "level30", "level60"]


## Angebot zu seinem Kürzel für dieses höchste Level (-1 = das des Spielers); leer = gibt es nicht
static func offer(id: String, level := -1) -> Dictionary:
	var l: int = _save().max_level() if level < 0 else level
	match id:
		"starter":
			return {"name": "Starterpaket", "price": "1,99 €", "limit": "starter", "days": [
				[_i("gems", 150), _i("gold", gold(3, l)), _i("cards", cards(2, l))],
				[_i("energy", 30), _i("cards", cards(2, l))],
				[_i("gems", 150), _i("stars", 3)]]}
		"kartentruhe":   # Tagesangebot: 1,99 € oder 2,99 € nach dem Monatsplan (MetaData.daily_deal_tier)
			if MetaData.daily_deal_tier() == 0:
				return {"name": "Tagesangebot", "price": "1,99 €", "limit": "daily", "wins": 4,
					"items": [_i("gold", gold(4, l)), _i("cards", cards(2, l)), _i("gems", 80)]}
			return {"name": "Tagesangebot", "price": "2,99 €", "limit": "daily", "wins": 6,
				"items": [_i("gold", gold(6, l)), _i("cards", cards(3, l)), _i("gems", 120)]}
		"woche":
			var theme := week_theme()
			return {"name": WEEK_NAMES[theme], "price": "0,99 €", "limit": "week", "theme": theme, "items": week_items(theme, l)}
		"wochenende":   # Gold und Sterne im Wechsel
			if posmod(week(), 2) == 0:
				return {"name": "Gold-Wochenende", "price": "2,99 €", "limit": "weekend", "theme": "gold", "wins": 8,
					"items": [_i("gold", gold(8, l)), _i("cards", cards(2, l)), _i("gems", 100)]}
			return {"name": "Sterne-Wochenende", "price": "2,99 €", "limit": "weekend", "theme": "sterne",
				"items": [_i("stars", 10), _i("cards", cards(2, l)), _i("gems", 100)]}
		"prime":
			return {"name": "Prime-Karte", "price": "2,99 €", "term": "für 30 Tage", "limit": "days", "days": PRIME_DAYS, "flag": "prime"}
		"champ-gross":
			return {"name": "Champion-Paket", "price": "9,99 €", "limit": "hero", "heroes": CHAMP_BIG,
				"items": [_i("gems", 500), _i("gold", gold(10, l)), _i("hero", hero_cards(6, l))]}
		"champ-klein":
			return {"name": "Champion-Paket", "price": "4,99 €", "limit": "hero", "heroes": CHAMP_SMALL,
				"items": [_i("gems", 250), _i("gold", gold(5, l)), _i("hero", hero_cards(3, l))]}
		"level10":
			return _level_pack(10, "4,99 €", 400, 10, 3, 5, l)
		"level30":
			return _level_pack(30, "9,99 €", 900, 15, 5, 10, l)
		"level60":
			return _level_pack(60, "14,99 €", 1500, 20, 8, 15, l)
		"sammlung":
			return {"name": "Helden-Sammlung", "price": "19,99 €", "limit": "all", "heroes": COLLECTION, "items": [_i("gems", 500)]}
		"pass":
			return {"name": "Premium-Pass", "price": "4,99 €", "term": "je Saison", "limit": "once", "flag": "pass_premium"}
		"talentsterne":
			return {"name": "Talentstern-Angebot", "price": "1,99 €", "limit": "daily", "items": [_i("stars", 5)]}
		# 2× Tempo hat jeder kostenlos, 3× Tempo kostet (Entscheidung des Nutzers vom 08.12.2026). "tempo_secs": so lange
		# läuft es (-1 = für immer). Die Edelsteine gibt es nur zum Erstkauf.
		"tempo0":
			return {"name": "3× Tempo · 24 Std.", "price": "0,49 €", "limit": "tempo", "tempo_secs": DAY, "items": [_i("gems", 20)]}
		"tempo1":
			return {"name": "3× Tempo · 7 Tage", "price": "1,99 €", "limit": "tempo", "tempo_secs": 7 * DAY, "items": [_i("gems", 50)]}
		"tempo2":
			return {"name": "3× Tempo · für immer", "price": "4,99 €", "limit": "tempo", "tempo_secs": -1, "items": [_i("gems", 100)]}
	if id.begins_with("paket") and id.length() == 6 and id.right(1).is_valid_int():
		var k := int(id.right(1))
		if k < MetaData.GEM_PACKS.size():
			var pack: Dictionary = MetaData.GEM_PACKS[k]
			return {"name": L.f("%s Edelsteine", MetaData.dots(int(pack["gems"]))), "price": str(pack["price"]), "limit": "daily",
				"first_double": true, "items": [_i("gems", int(pack["gems"]))]}
	return {}


## Inhalt der Aktion der Woche
static func week_items(theme: String, l: int) -> Array:
	match theme:
		"karten":
			return [_i("cards", cards(3, l)), _i("gems", 50)]
		"gold":
			return [_i("gold", gold(3, l)), _i("gems", 30)]
		"energie":
			return [_i("energy", 30), _i("gold", gold(2, l)), _i("gems", 60)]
	return [_i("stars", 3), _i("gems", 80)]


static func _level_pack(lv: int, price: String, gems: int, wins: int, card_wins: int, stars: int, l: int) -> Dictionary:
	l = maxi(l, lv)
	return {"name": L.f("Level-%d-Paket", lv), "price": price, "limit": "once", "level": lv, "wins": wins,
		"items": [_i("gems", gems), _i("gold", gold(wins, l)), _i("cards", cards(card_wins, l)), _i("stars", stars)]}


## Helden eines Champion-Pakets oder der Sammlung, die der Spieler noch nicht hat
static func missing(id: String) -> Array:
	var out := []
	for h in offer(id).get("heroes", []):
		if not _save().hero_unlocked(h):
			out.append(h)
	return out


## Edelsteine der Sammlung: 500 und für jeden Helden, den man schon hat, seinen vollen Preis
static func collection_gems() -> int:
	var n := 500
	for h in COLLECTION:
		if _save().hero_unlocked(h):
			n += int(MetaData.HERO_PREMIUM[h])
	return n


## Restzeit: „2 Tage 11 Std.“, am letzten Tag „11 Std. 6 Min.“
static func left_text(secs: int) -> String:
	secs = maxi(0, secs)
	var d := secs / DAY
	var h := (secs % DAY) / 3600
	if d == 1:
		return L.t("1 Tag %d Std.") % h
	if d > 1:
		return L.t("%d Tage %d Std.") % [d, h]
	return L.t("%d Std. %d Min.") % [h, (secs % 3600) / 60]


## Sekunden, bis das Angebot endet (0 = hat kein Ende)
static func ends_in(id: String) -> int:
	match id:
		"kartentruhe":
			return DAY - posmod(now(), DAY)
		"woche", "wochenende", "held":
			return week_end() - now()
	return 0


# --- Hauptseite ---------------------------------------------------------------------------

## Das große Angebot auf der Hauptseite: Kürzel, "held" = Held der Woche, "" = keins. Neue Spieler sehen bis Level 10 das
## Starterpaket, danach geht vor, was bald endet; was man hat, verschwindet, und das nächste rückt nach.
static func home_big() -> String:
	if _save().starter_days() > 0 and _save().gift_block("starter") == "":
		return "starter"   # Tag 2 oder Tag 3 liegt bereit
	var order := []
	if _save().max_level() < 10:
		order.append("starter")
	order.append_array(["wochenende", "held", "level60", "level30", "level10", "starter", "champ-klein", "champ-gross", "sammlung", "prime"])
	for id in order:
		if id == "held":
			if sale_hero() != "" and not _save().hero_unlocked(sale_hero()):
				return id
		elif _save().gift_block(id) == "" and not (id == "starter" and _save().starter_days() > 0):
			return id
	return ""


## Die beiden kleinen Kacheln darunter: Tagesangebot und Aktion der Woche; ist eins geholt, rückt das nächste nach
static func home_small() -> Array:
	var big := home_big()
	var out := []
	for id in ["kartentruhe", "woche", "prime", "champ-klein", "champ-gross"]:
		if out.size() < 2 and id != big and _save().gift_block(id) == "":
			out.append(id)
	return out


## Der Spielstand, zur Laufzeit geholt: MetaData braucht diese Datei auch in Prüfskripten, die ohne Autoloads starten
static func _save() -> Node:
	return (Engine.get_main_loop() as SceneTree).root.get_node("Save")
