class_name MetaData
extends RefCounted
## Feste Daten für alles außerhalb des Kampfs: Helden-Freischaltung und -Stufen, Tech-Baum,
## Talente, Basislager, Missionen, Battle Pass, Glücksrad, Shop.

const ENERGY_MAX := 30
const ENERGY_COST := 5
## Sekunden pro Energiepunkt
const ENERGY_REGEN := 240

# --- Kampfzellen: eigene Ausdauer nur für den Mehrspieler (Idee des Nutzers vom 02.12.2026, docs/MULTIPLAYER.md) ---
# Die Energie bleibt allein für das Abenteuer. Jeden Tag gibt es geschenkte Zellen (verfallen um Mitternacht),
# dazu einen Vorrat aus gekauften und gewonnenen Zellen (verfällt nicht).
## Geschenkte Kampfzellen je Tag und Kosten je Mehrspieler-Kampf. Zuerst 15 (3 freie Kämpfe); am 02.12.2026 vom
## Nutzer auf höchstens 10 kostenlose Zellen am Tag gesenkt (2 freie Kämpfe), „sonst wird die Fightquote zu hoch“.
const CELL_DAILY := 10
const CELL_COST := 5
## Pakete im Tausch gegen Edelsteine (vom Nutzer am 02.12.2026 entschieden: 40 / 90 / 270)
const CELL_PACKS := [{"cells": 5, "gems": 40}, {"cells": 15, "gems": 90}, {"cells": 50, "gems": 270}]
## Vom Nutzer am 02.12.2026 bestätigt (E4, E8 in docs/MULTIPLAYER.md):
## aus dem Vorrat höchstens so viele Zellen am Tag einsetzen (50 = 10 Kämpfe zusätzlich zu den freien)
const CELL_STOCK_DAY := 50
## mehr als so viele Zellen lassen sich nicht auf Vorrat kaufen (Gewinne dürfen darüber hinausgehen)
const CELL_STOCK_MAX := 100
## einmaliges Geschenk für Spielstände, die es vor den Kampfzellen schon gab
const CELL_START_GIFT := 30
## Kampfzellen als Belohnung (E7, Entscheidung des Nutzers vom 02.12.2026): nur über die Tagesmissionen und nur per
## Zufall – keine beim Aufstieg, keine in der Saisontruhe; sonst gibt es Zellen nur geschenkt (täglich) oder gekauft.
## An so vielen Tagen (Anteil) trägt eine der drei Tagesmissionen zusätzlich Kampfzellen, und zwar so viele.
## Stand 02.12.2026 abends: ausgeschaltet (Anteil 0). Der Nutzer will höchstens 10 kostenlose Zellen am Tag, und die
## kommen schon als tägliches Geschenk; die Mechanik bleibt für später (Anteil > 0 schaltet sie wieder ein).
const CELL_MISSION_CHANCE := 0.0
const CELL_MISSION_AMOUNT := 1
## Seit Schritt 2 (Level 51–150) bis 60; die Kommandozentrale gibt die Grenze vor (hero_cap)
const HERO_MAX_LEVEL := 60

## Welches Level gewonnen sein muss, damit ein Held freigeschaltet ist (0 = von Anfang an).
const HERO_UNLOCK := {"dusty": 0, "iska": 0, "brocken": 1, "kalle": 2, "volta": 2, "margot": 3, "lynx": 4, "fritzi": 5,
	"fuenkchen": 9999, "rollo": 10, "pip": 9000, "nova": 9000, "lilli": 9999, "nerd": 9999, "biker": 9999,
	"jaspa": 9500, "agent": 9999, "bello": 9999}   # 9999 = PREMIUM_ONLY (kein Level schaltet frei), 9500 = SHARD_ONLY (nur Sternensplitter)
## Alternativ sofort freischalten mit Edelsteinen
const HERO_UNLOCK_GEMS := 150
## Premium-Helden: kein Level schaltet sie frei, nur Edelsteine (Preis je Held). Lilli kostet so viel wie Fünkchen als
## Premium-Held kosten soll (550 = Paket für 4,99 €, entschieden 30.11.2026).
const PREMIUM_ONLY := 9999
## Nerd und Biker: 1.200 Edelsteine (Paket für 9,99 €), Werte aus dem Mockup „Heldenaufstellung“.
## Fünkchen ist seit 30.11.2026 Premium (bis dahin gratis mit Level 7); wer ihn schon hatte, behält ihn (Save.load_game).
## Mister Smoking (Kennung „agent“): 1.200 Edelsteine, entschieden am 07.12.2026.
## Bello (Fliegerhund): 550 Edelsteine wie Lilli und Fünkchen, entschieden am 09.12.2026.
const HERO_PREMIUM := {"lilli": 550, "nerd": 1200, "biker": 1200, "fuenkchen": 550, "agent": 1200, "bello": 550}
## Level, mit dem Fünkchen früher gratis kam: Spielstände, die es gewonnen haben, behalten ihn
const FUENKCHEN_OLD_LEVEL := 7


static func is_premium(id: String) -> bool:
	return HERO_PREMIUM.has(id)


## Edelsteine, um den Helden sofort freizuschalten
static func hero_gems(id: String) -> int:
	return int(HERO_PREMIUM.get(id, HERO_UNLOCK_GEMS))


## „Premium-Heldin“ (Lilli) oder „Premium-Held“
static func premium_word(id: String) -> String:
	return "Premium-Heldin" if bool(GameData.HEROES.get(id, {}).get("heldin", false)) else "Premium-Held"


## Helden aus den Spielmodi (Wunsch des Nutzers vom 01.12.2026, bindet Spieler an die Modi): kein Level schaltet sie
## frei, sondern eine Leistung im Modus; sofort freischalten mit Edelsteinen bleibt möglich. Spielstände, die das frühere
## Level schon gewonnen hatten, behalten den Helden (Save.keep_old_heroes). 9000 in HERO_UNLOCK = MODE_ONLY.
## kind „mp_games“: so viele Mehrspieler-Kämpfe gespielt; „trophies“: so viele Pokale einmal erreicht (400 = Silber-Liga).
const MODE_ONLY := 9000
const HERO_MODE_UNLOCK := {
	# bleibt bei 10 Kämpfen (E5, Entscheidung des Nutzers vom 02.12.2026: Pip soll etwas dauern – mit 2 freien
	# Kämpfen am Tag frühestens am fünften Tag)
	"pip": {"kind": "mp_games", "need": 10, "old_level": 13, "short": "10× Mehrspieler", "hint": "Mehrspieler-Kämpfe",
		"long": "Spiele 10 Mehrspieler-Kämpfe"},
	"nova": {"kind": "trophies", "need": 400, "old_level": 16, "short": "Silber-Liga erreichen", "hint": "Silber-Liga",
		"long": "Erreiche im Mehrspieler die Silber-Liga"},
}


static func is_mode_hero(id: String) -> bool:
	return HERO_MODE_UNLOCK.has(id)


## Heldin aus dem Modus Überleben (U7, docs/WETTBEWERB.md; Preis freigegeben am 06.12.2026): Jaspa kauft man mit
## Sternensplittern. Kein Level schaltet sie frei, und mit Edelsteinen gibt es sie nicht.
const SHARD_ONLY := 9500
const HERO_SHARDS := {"jaspa": 2500}


static func is_shard_hero(id: String) -> bool:
	return HERO_SHARDS.has(id)


static func hero_shards(id: String) -> int:
	return int(HERO_SHARDS.get(id, 0))


## Womit man einen gesperrten Helden sofort holt: ["shards", 2500] oder ["gems", 150]
static func hero_price(id: String) -> Array:
	return ["shards", hero_shards(id)] if is_shard_hero(id) else ["gems", hero_gems(id)]


## Name der Währung im Satz: „Sternensplitter“ oder „Edelsteine“
static func price_word(id: String) -> String:
	return "Sternensplitter" if is_shard_hero(id) else "Edelsteine"


## Zahl mit Tausenderpunkt („2.500“)
static func dots(n: int) -> String:
	var t := str(n)
	var out := ""
	while t.length() > 3:
		out = L.sep(1) + t.substr(t.length() - 3) + out
		t = t.substr(0, t.length() - 3)
	return t + out


## Bedingung auf der Heldenkarte: „Level 5 gewinnen“, „10× Mehrspieler“ oder „Premium-Heldin“
static func hero_unlock_text(id: String) -> String:
	if is_premium(id):
		return "Premium · nur mit Edelsteinen"
	if is_mode_hero(id):
		return str(HERO_MODE_UNLOCK[id]["short"])
	if is_shard_hero(id):
		return L.f("%s Sternensplitter", dots(hero_shards(id)))
	return L.t("Level %d gewinnen") % int(HERO_UNLOCK.get(id, 0))


## Bedingung als ganzer Satz (Menüs): „Gewinne Level 5“ oder „Spiele 10 Mehrspieler-Kämpfe“
static func hero_unlock_sentence(id: String) -> String:
	if is_mode_hero(id):
		return str(HERO_MODE_UNLOCK[id]["long"])
	if is_shard_hero(id):
		return L.f("Sammle im Modus Überleben %s Sternensplitter", dots(hero_shards(id)))
	return L.t("Gewinne Level %d") % int(HERO_UNLOCK.get(id, 0))
## Höchstzahl der Helden in der Aufstellung (aus ihnen werden die Karten im Kampf gezogen)
const SQUAD_MAX := 10

const STAGE_NAME := "Schleim-Welt"


## Karten, die ein Held für die nächste Stufe braucht.
## Aufschlag auf Karten und Gold je Heldenstufe (Balancing ab Level 21, freigegeben 06.11.2026):
## Stufe 1–8 wie früher, ab Stufe 9 steigend bis ×2,5 (ab Stufe 10), ab Stufe 21 gleichmäßig je Stufe
## +0,15 (kein Zinseszins). Simulation: scripts/progress-sim.py, Bericht „Balancing ab Level 21“.
static func hero_cost_mult(level: int) -> float:
	if level <= 8:
		return 1.0
	if level <= 20:
		return minf(2.5, 1.0 + 0.75 * (level - 8))
	return 2.5 + 0.15 * (level - 20)


static func hero_cards_needed(level: int) -> int:
	return int(round((4 + level * 4) * hero_cost_mult(level)))


static func hero_gold_needed(level: int) -> int:
	return int(round(60 * level * hero_cost_mult(level) / 10.0)) * 10


# --- Fähigkeiten-Stufen (Held aufleveln, abgestimmt 09.12.2026) -------------------------------------------------
## Jede Fähigkeit eines Helden (Superfähigkeit „supe“, Kampfkarte 1 „kett“, Kampfkarte 2 „luft“) hat eine Stufe,
## die im Heldenmenü mit Gold verbessert wird. Sie ist die Grundstärke im Kampf; dort steigen die Karten weiter ★1–3.
## Bis Stufe 8: Superfähigkeiten und Karten mit Prozent oder Sekunden, +6 % je Stufe auf die hervorgehobene Zahl.
## Bis Stufe 5: Karten mit „jeder 4. Schuss“ oder einer Anzahl; die Zahl bleibt, die ausgelöste Wirkung +10 % je Stufe.
const SKILL_KINDS := ["supe", "kett", "luft"]
const SKILL_MOD := {"supe": "ult", "kett": "skill1", "luft": "skill2"}
## Kampfkarten bis Stufe 5, je Waffenfamilie die Nummer der Karte (1 = kett, 2 = luft)
const SKILL_MAX5 := {"revolver": [1], "mg": [1], "rocket": [1], "tesla": [1], "cryo": [2], "shotgun": [1], "sniper": [1],
	"flamer": [2], "beam": [2], "drone": [2], "cannon": [2], "code": [1, 2], "crossbow": [2]}
## Goldpreis, um diese Stufe zu erreichen (Index = Zielstufe)
const SKILL_GOLD := [0, 0, 200, 500, 1500, 2500, 3500, 5000, 7000]


static func skill_card(kind: String) -> int:
	return {"kett": 1, "luft": 2}.get(kind, 0)


## Höchste Stufe einer Fähigkeit (5 oder 8)
static func skill_max(family: String, kind: String) -> int:
	var n := skill_card(kind)
	return 5 if n > 0 and n in SKILL_MAX5.get(family, []) else 8


static func skill_gold(target: int) -> int:
	return int(SKILL_GOLD[clampi(target, 0, SKILL_GOLD.size() - 1)])


## Heldenstufe, ab der diese Fähigkeitsstufe möglich ist: Stufe 2 ab 3, dann alle 4 Heldenstufen eine mehr (8 ab 27)
static func skill_hero_level(target: int) -> int:
	return 4 * target - 5


## Stärke einer Fähigkeit auf dieser Stufe (1,0 auf Stufe 1)
static func skill_mult(family: String, kind: String, lvl: int) -> float:
	var mx := skill_max(family, kind)
	return 1.0 + (0.10 if mx == 5 else 0.06) * float(clampi(lvl, 1, mx) - 1)


## Höchste Heldenstufe bei dieser Stufe der Kommandozentrale (Basislager, Gebäude 01)
static func hero_cap(hq_level: int) -> int:
	return mini(HERO_MAX_LEVEL, 2 * maxi(1, hq_level) + 10)


## Schadensbonus durch die Heldenstufe: +7 % je Stufe, prozentual (wie das Gegnerleben),
## damit Aufwerten auch in Level 200+ spürbar bleibt.
static var HERO_GROWTH := 1.07


static func hero_damage_mult(level: int) -> float:
	return pow(HERO_GROWTH, level - 1)


# --- Booster: Einsätze im Kampf, 2 davon gleichzeitig ausgerüstet --------------

const BOOSTER_SLOTS := 2
const BOOSTER_MAX := 5
const BOOSTERS := {
	"luftangriff": {"title": "Luftangriff", "desc": "Bomben treffen fünf Stellen der Bahn", "cd": 22.0, "unlock": 0, "icon": "plane"},
	"medipack": {"title": "Medipack", "desc": "Repariert 25 %% des Schilds", "cd": 30.0, "unlock": 0, "icon": "medic"},
	"zeitlupe": {"title": "Zeitlupe", "desc": "Alle Gegner 5 s lang 60 %% langsamer", "cd": 26.0, "unlock": 2, "icon": "clock"},
	"kuppel": {"title": "Schutzkuppel", "desc": "Der Schild nimmt 4 s lang keinen Schaden", "cd": 34.0, "unlock": 3, "icon": "dome"},
	"munition": {"title": "Munitionskiste", "desc": "Sofort 25 Plasma in den Vorrat", "cd": 24.0, "unlock": 1, "icon": "crate"},
}


## Wirkung eines Boosters je Stufe (+15 %) und Abklingzeit (−5 % je Stufe).
static func booster_power(level: int) -> float:
	return 1.0 + 0.15 * (level - 1)


static func booster_cd(id: String, level: int) -> float:
	return float(BOOSTERS[id]["cd"]) * (1.0 - 0.05 * (level - 1))


static func booster_cost(level: int) -> int:
	return 200 * level


## Booster-Teile fürs Verbessern (dazu Gold), Reihenfolge im Booster-Fenster und die Booster-Truhen
static func booster_parts_cost(level: int) -> int:
	return 4 * level
const BOOSTER_ORDER := ["luftangriff", "medipack", "munition", "zeitlupe", "kuppel"]
const SILVER_CHEST_PARTS := [3, 6]       # Silbertruhe: gratis 1× am Tag
const GOLD_CHEST_PARTS := [15, 30]       # Goldtruhe
const GOLD_CHEST_COST := 150             # Edelsteine
## Werbevideo nach einem Sieg: Belohnung verdoppeln, so oft am Tag (mit Prime ohne Video)
const VIDEO_DOUBLE_PER_DAY := 5
## Entdecker-Geschenk beim ersten Besuch eines neuen Planeten (Meldung „Neuer Planet entdeckt“)
const PLANET_GIFT_GEMS := 50


# --- Tech-Werft: drei Bereiche, je ein Grundmodul und zwei Äste, die parallel ausbaubar sind ---
# area: Bereich, branch: "" = Grundmodul, "links"/"rechts" = Ast, needs: Voraussetzung.
# Reihenfolge = alte Kaufreihenfolge (ältere Spielstände speichern nur die Anzahl).

const TECH := [
	{"id": "shield1", "title": "Schildgenerator I", "desc": "Schild +10 % in jedem Kampf", "cost": 100, "area": "schutz", "branch": "", "needs": "", "num": "I"},
	{"id": "crit", "title": "Zielhilfe", "desc": "Kritische Treffer +5 %", "cost": 200, "area": "angriff", "branch": "", "needs": "", "num": "I"},
	{"id": "shield2", "title": "Schildgenerator II", "desc": "Schild +10 % in jedem Kampf", "cost": 350, "area": "schutz", "branch": "links", "needs": "shield1", "num": "II"},
	{"id": "xp", "title": "Kampfsimulator", "desc": "10 % Chance auf eine Zusatzkarte nach jeder Welle", "cost": 550, "area": "technik", "branch": "", "needs": "", "num": "I"},
	{"id": "gold", "title": "Bergungsteam", "desc": "Gold nach dem Kampf +10 %", "cost": 800, "area": "technik", "branch": "rechts", "needs": "xp", "num": ""},
	{"id": "heal", "title": "Reparaturdrohne", "desc": "Schild heilt 1 % nach jeder Welle", "cost": 1100, "area": "schutz", "branch": "rechts", "needs": "shield1", "num": ""},
	{"id": "shield3", "title": "Schildgenerator III", "desc": "Schild +15 % in jedem Kampf", "cost": 1500, "area": "schutz", "branch": "links", "needs": "shield2", "num": "III"},
	{"id": "crit2", "title": "Zielcomputer", "desc": "Kritische Treffer +5 %", "cost": 2000, "area": "angriff", "branch": "links", "needs": "crit", "num": "II"},
	{"id": "damage", "title": "Waffenkammer", "desc": "Schaden aller Helden +5 %", "cost": 2600, "area": "angriff", "branch": "rechts", "needs": "crit", "num": ""},
	{"id": "xp2", "title": "Gefechtsübung", "desc": "+10 % Chance auf eine Zusatzkarte nach jeder Welle", "cost": 3300, "area": "technik", "branch": "links", "needs": "xp", "num": "II"},
]

const TECH_AREAS := ["angriff", "schutz", "technik"]
const TECH_AREA_TITLES := {"angriff": "ANGRIFF", "schutz": "SCHUTZ", "technik": "TECHNIK"}
## Namen der beiden Äste je Bereich (links, rechts)
const TECH_BRANCHES := {
	"angriff": ["Treffsicherheit", "Feuerkraft"],
	"schutz": ["Schildstärke", "Regeneration"],
	"technik": ["Zusatzkarten", "Bergung"],
}


static func tech(id: String) -> Dictionary:
	for t in TECH:
		if t["id"] == id:
			return t
	return {}


## Module eines Bereichs: Grundmodul zuerst, dann die Äste von unten nach oben
static func tech_in_area(area: String) -> Array:
	var out: Array = []
	for t in TECH:
		if t["area"] == area:
			out.append(t)
	return out

# --- Munition: dauerhafte Stufen für Plasma-Erzeuger und Energiekern -----------------------------

const AMMO_UPGRADES := [
	{"id": "rate", "title": "Plasma-Takt", "desc": "Plasma kommt 6 %% schneller nach (je Stufe)", "max": 10, "cost": 80},
	{"id": "cap", "title": "Plasma-Tank", "desc": "+8 Plasma Platz (je Stufe)", "max": 10, "cost": 60},
	{"id": "start", "title": "Startvorrat", "desc": "+5 Plasma zu Beginn (je Stufe)", "max": 10, "cost": 50},
	{"id": "lever", "title": "Energiekern", "desc": "Energiekern 1,5 s schneller bereit und +2 Plasma (je Stufe)", "max": 5, "cost": 150},
	{"id": "count", "title": "Zweiter Erzeuger", "desc": "+1 Plasma pro Ladung (je Stufe)", "max": 3, "cost": 500},
	{"id": "gate", "title": "Start-Tore", "desc": "Stufe 1: +3-Tor, Stufe 2: zweites ×2-Tor von Anfang an", "max": 2, "cost": 1200},
]


## Goldpreis für die nächste Stufe einer Munitionsverbesserung.
static func ammo_cost(upgrade: Dictionary, level: int) -> int:
	return int(upgrade["cost"]) * (level + 1)

# --- Talente: mit Sternen ziehen, gleiche Talente steigen auf ----------------

const TALENT_MAX := 5
const TALENTS := {
	"schnelllader": {"title": "Schnelllader", "desc": "Nachladen +4 % je Stufe", "bonus": "Nachladen +%s", "step": 4, "unit": " %", "color": Color(0.3, 0.8, 1.0)},
	"sanitaet": {"title": "Sanitätskoffer", "desc": "Schild heilt 2 % je Stufe nach jeder Welle", "bonus": "Schild heilt %s nach jeder Welle", "step": 2, "unit": " %", "color": Color(1.0, 0.4, 0.45)},
	"kopfgeld": {"title": "Kopfgeld", "desc": "Gold nach dem Kampf +8 % je Stufe", "bonus": "Gold nach dem Kampf +%s", "step": 8, "unit": " %", "color": Color(1.0, 0.8, 0.25)},
	"scharfschuetze": {"title": "Scharfschütze", "desc": "Kritische Treffer +2 % je Stufe", "bonus": "Kritische Treffer +%s", "step": 2, "unit": " %", "color": Color(1.0, 0.55, 0.2)},
	"munitionslager": {"title": "Munitionslager", "desc": "Plasma-Tank +6 je Stufe", "bonus": "Plasma-Tank +%s", "step": 6, "unit": "", "color": Color(0.95, 0.9, 0.4)},
	"feuerkraft": {"title": "Feuerkraft", "desc": "Schaden +3 % je Stufe", "bonus": "Schaden +%s", "step": 3, "unit": " %", "color": Color(1.0, 0.35, 0.25)},
	"glueckspilz": {"title": "Glückspilz", "desc": "4 % je Stufe: Plasma zählt doppelt", "bonus": "%s Chance: Plasma zählt doppelt", "step": 4, "unit": " %", "color": Color(0.4, 1.0, 0.55)},
	"lernfreude": {"title": "Lernfreude", "desc": "5 % Chance je Stufe auf eine Zusatzkarte", "bonus": "%s Chance auf eine Zusatzkarte je Welle", "step": 5, "unit": " %", "color": Color(0.7, 0.5, 1.0)},
	# Talente der vier neueren Champions (erster Talent-Platz auf „Held aufleveln“), wirken wie alle Talente in jedem Kampf
	"funkenherz": {"title": "Funkenherz", "desc": "Superfähigkeiten laden 4 % schneller je Stufe", "bonus": "Superfähigkeiten laden %s schneller", "step": 4, "unit": " %", "color": Color(1.0, 0.6, 0.88), "hero": "fuenkchen"},
	"werkzeugkiste": {"title": "Werkzeugkiste", "desc": "Booster laden 4 % schneller je Stufe", "bonus": "Booster laden %s schneller", "step": 4, "unit": " %", "color": Color(0.56, 0.91, 0.91), "hero": "pip"},
	"bollwerk": {"title": "Bollwerk", "desc": "Schild +4 % je Stufe", "bonus": "Schild +%s", "step": 4, "unit": " %", "color": Color(1.0, 0.75, 0.44), "hero": "rollo"},
	"schwerefeld": {"title": "Schwerefeld", "desc": "Gegner laufen 2 % langsamer je Stufe", "bonus": "Gegner laufen %s langsamer", "step": 2, "unit": " %", "color": Color(0.82, 0.66, 1.0), "hero": "nova"},
}
const TALENT_SLOTS := 12


## Wirkung eines Talents auf einer Stufe als Satz, z. B. „Nachladen +12 %“ (bonus, step, unit aus TALENTS;
## muss zu Save.bonuses passen)
static func talent_bonus_text(id: String, level: int) -> String:
	var t: Dictionary = TALENTS[id]
	return L.f(str(t["bonus"]), "%d%s" % [int(t["step"]) * level, str(t["unit"])])

# --- Basislager: siehe base_data.gd (30 Gebäude) -----------------------------------

# --- Missionen und Battle Pass -------------------------------------------------

const MISSIONS := [
	{"id": "kills", "text": "Besiege %d Gegner", "goal": 120, "points": 50},
	{"id": "wins", "text": "Gewinne %d Level", "goal": 2, "points": 60},
	{"id": "pulls", "text": "Entlade %d-mal den Energiekern", "goal": 4, "points": 40},
	{"id": "cards", "text": "Wähle %d Fähigkeitskarten", "goal": 12, "points": 40},
	{"id": "waves", "text": "Überstehe %d Wellen", "goal": 25, "points": 50},
	{"id": "boss", "text": "Besiege %d Boss", "goal": 1, "points": 80},
]
const MISSIONS_PER_DAY := 3

const PASS_SEASON := "Saison 1 · Schleim-Welt"
## Saisonende (Unix-Zeit, 01.03.2027 00:00 UTC). Saison 1 läuft über den ganzen geschlossenen Test; einen Wechsel
## der Saison von selbst gibt es noch nicht (offen bis zum richtigen Start).
const PASS_END := 1803859200
const PASS_LEVELS := 30
const PASS_POINTS_PER_LEVEL := 100
## Punkte für einen gewonnenen Kampf
const PASS_WIN_POINTS := 20


## Belohnung auf einer Stufe des Battle Pass: {"type", "amount"}
static func pass_reward(level: int, premium: bool) -> Dictionary:
	var cycle := ["gold", "gems", "cards", "stars", "gold", "gems"]
	var type: String = cycle[(level - 1) % cycle.size()]
	var base := {"gold": 150, "gems": 10, "cards": 4, "stars": 1}
	var amount: int = int(base[type]) * (1 + level / 10)
	if premium:
		amount *= 2
	return {"type": type, "amount": amount}


# --- Wöchentliches Event (Mockup „Shop · Event“, freigegeben 20.11.2026) ------------------
## Jede Woche (Montag 0 Uhr UTC) ein anderes Thema, reihum. „foes“ steht in der Punkteliste, „desc“ im Banner.
## Thema-Gegner: nach Gegnerart (kinds), nach Stärke (tiers) oder alle, die beim Besiegen verlangsamt sind (slowed).
const EVENT_THEMES := [
	{"id": "schleimflut", "title": "Schleimflut", "foes": "Schleim-Gegner", "kinds": ["schleimling", "schleimmutter"],
		"desc": "Besiege Schleim-Gegner, fülle die Leiste und hol dir die Event-Truhe!"},
	{"id": "frostwoche", "title": "Frostwoche", "foes": "Verlangsamte Gegner", "slowed": true,
		"desc": "Besiege verlangsamte Gegner, fülle die Leiste und hol dir die Event-Truhe!"},
	{"id": "zombienacht", "title": "Zombienacht", "foes": "Zombie-Gegner", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"desc": "Besiege Zombie-Gegner, fülle die Leiste und hol dir die Event-Truhe!"},
	{"id": "lavawoche", "title": "Lavawoche", "foes": "Starke Gegner", "tiers": ["stark"],
		"desc": "Besiege starke Gegner, fülle die Leiste und hol dir die Event-Truhe!"},
]
## Punkte je Stufe der Belohnungsleiste (zehn Stufen, die letzte ist die Event-Truhe). Abgestimmt am 20.11.2026: Wer
## jeden Tag etwa 5 Runden spielt, kommt auf rund 2.100 Punkte; für die Truhe (2.500) braucht es an manchen Tagen
## auch 10 Runden. Thema-Gegner zählen höchstens „foe_cap“ je Level, damit die Welt nicht alles entscheidet.
const EVENT_STEP := 250
const EVENT_POINTS := {"win": 20, "foe": 1, "foe_cap": 20, "boss": 50, "mission": 30}
const EVENT_REWARDS := [
	{"type": "gold", "amount": 300}, {"type": "gems", "amount": 10}, {"type": "cards", "amount": 5},
	{"type": "stars", "amount": 1}, {"type": "silver_chest"}, {"type": "gold", "amount": 600},
	{"type": "gems", "amount": 20}, {"type": "cards", "amount": 10}, {"type": "stars", "amount": 2},
	{"type": "gold_chest"},
]


## Nummer der Event-Woche (wechselt montags um 0 Uhr UTC; der 1.1.1970 war ein Donnerstag)
static func event_week(unix: float) -> int:
	return int(floor((unix + 3.0 * 86400.0) / 604800.0))


static func event_theme(week: int) -> Dictionary:
	return EVENT_THEMES[posmod(week, EVENT_THEMES.size())]


## Zählt dieser besiegte Gegner für das Thema der Woche?
static func event_counts(theme: Dictionary, kind: String, tier: String, slowed: bool) -> bool:
	if bool(theme.get("slowed", false)):
		return slowed
	if theme.has("kinds"):
		return kind in theme["kinds"]
	if theme.has("tiers"):
		return tier in theme["tiers"]
	return false


# --- Glücksrad -------------------------------------------------------------

const WHEEL := [
	{"type": "gold", "amount": 100},
	{"type": "gems", "amount": 5},
	{"type": "gold", "amount": 250},
	{"type": "cards", "amount": 3},
	{"type": "energy", "amount": 10},
	{"type": "gems", "amount": 20},
	{"type": "stars", "amount": 1},
	{"type": "gold", "amount": 500},
]

# --- Shop ------------------------------------------------------------------

const SHOP_CHEST_COST := 100


# --- Belohnungen pro Kampf (abgestimmt mit scripts/economy-sim.py) ----------------
## Prime-Karte: so viel mehr Gold und Heldenkarten gibt jeder Kampf (freigegeben am 23.12.2026). Ab etwa Level 50
## sind das 4 bis 6 Heldenstufen Vorsprung; begrenzend ist das Gold, Karten allein brächten nichts.
const PRIME_LOOT := 0.5
const LOSS_GOLD := 400


static func win_gold(level: int) -> int:
	return 800 + 80 * level


## Karten je Held im Kampf bei einem Sieg (Niederlage: die Hälfte).
## Seit 20.12.2026 doppelt so viele und ohne die Kürzung ab Level 21/51 vom 05.11. (Vorschlag A aus
## docs/BALANCE_LAUF_2026-12-19.md): Wer nichts kauft, soll nie stecken bleiben.
static func win_cards(level: int) -> int:
	return int((5 + 0.55 * level) * 2.0)


## Heldentruhe im Shop: wächst mit dem Fortschritt, damit ein Kauf immer gleich viel bringt.
## Seit 05.11.2026 nur für Helden der Aufstellung und deutlich mehr (6 × höchstes Level).
static func chest_cards(max_level: int) -> int:
	return 6 * maxi(5, max_level)
const SHOP_ENERGY_COST := 20
## Edelstein-Shop (Echtgeld, kommt mit dem Play Store; beim ersten Kauf jedes Pakets doppelt)
const GEM_PACKS := [
	{"gems": 100, "price": "0,99 €"},
	{"gems": 320, "price": "2,99 €"},
	{"gems": 550, "price": "4,99 €"},
	{"gems": 1200, "price": "9,99 €"},
	{"gems": 2600, "price": "19,99 €"},
	{"gems": 5500, "price": "39,99 €"},
]
## Solange true, sind alle Echtgeld-Angebote geschenkt. Beim Start der echten Käufe auf false setzen: dann gilt auch die
## Werbefreiheit nur noch für echte Käufe (AdRules.is_free).
const GIFT_PHASE := true

## Echtgeld-Angebote in der Testphase (Entscheidung des Nutzers vom 07.12.2026): Im Test wird nichts mit echtem
## Geld bezahlt. Wer auf einen Preis tippt, bekommt das Angebot sofort geschenkt (Save.gift_take). Die Preise bleiben
## stehen, damit Tester sehen, was ein Angebot später kosten soll.
## "limit": "once" = einmal (was man auch später nur einmal kauft), "daily" = einmal am Tag.
## "items": Belohnungen wie in den Mockups der Angebote ("cards" gehen an die Helden der Aufstellung);
## "unlock": Held, der dazukommt; "flag": Schalter im Spielstand.
## Preise von Prime (2,99 € für 30 Tage, ohne automatische Verlängerung) und Premium-Pass (4,99 € je Saison):
## vom Nutzer am 07.12.2026 festgelegt; "term" ergänzt den Preis im Hinweis.
## Die Edelstein-Pakete (paket0 … paket5) stehen in GEM_PACKS: einmal am Tag, beim ersten Mal doppelt.
const TEST_OFFERS := {
	"prime": {"name": "Prime-Karte", "price": "2,99 €", "term": "für 30 Tage", "limit": "once", "flag": "prime"},
	"pass": {"name": "Premium-Pass", "price": "4,99 €", "term": "je Saison", "limit": "once", "flag": "pass_premium"},
	"werbefrei": {"name": "Werbefrei", "price": "2,99 €", "limit": "once", "items": [{"type": "gold", "amount": 2000}]},
	"werbefrei-plus": {"name": "Werbefrei Plus", "price": "6,99 €", "limit": "once",
		"items": [{"type": "gold", "amount": 10000}, {"type": "gems", "amount": 300}]},
	# 2× Tempo hat jeder kostenlos, 3× Tempo kostet (Entscheidung des Nutzers vom 08.12.2026).
	# "tempo_secs": so lange läuft 3× Tempo (-1 = für immer); in der Zeit ist das Angebot „aktiv“, danach wieder zu haben.
	# Die Edelsteine gibt es nur zum Erstkauf.
	"tempo0": {"name": "3× Tempo · 24 Std.", "price": "0,49 €", "limit": "tempo", "tempo_secs": 86400, "items": [{"type": "gems", "amount": 20}]},
	"tempo1": {"name": "3× Tempo · 7 Tage", "price": "1,99 €", "limit": "tempo", "tempo_secs": 604800, "items": [{"type": "gems", "amount": 50}]},
	"tempo2": {"name": "3× Tempo · für immer", "price": "4,99 €", "limit": "tempo", "tempo_secs": -1, "items": [{"type": "gems", "amount": 100}]},
	"talentsterne": {"name": "Talentstern-Angebot", "price": "1,99 €", "limit": "daily", "items": [{"type": "stars", "amount": 5}]},
	"sonder": {"name": "Level-10-Geschenkpaket", "price": "19,99 €", "limit": "once",
		"items": [{"type": "gems", "amount": 300}, {"type": "gold", "amount": 30000}, {"type": "cards", "amount": 50},
			{"type": "stars", "amount": 5}]},
	"lynx": {"name": "Champion-Angebot Lynx", "price": "29,99 €", "limit": "once", "unlock": "lynx",
		"items": [{"type": "gems", "amount": 750}, {"type": "cards", "amount": 60}]},
	"volta": {"name": "Champion-Angebot Volta", "price": "9,99 €", "limit": "once", "unlock": "volta",
		"items": [{"type": "gems", "amount": 300}, {"type": "cards", "amount": 30}]},
	# Tagesangebot: Preis und Inhalt wechseln je Tag nach dem Monatsplan (daily_deal_tier, DAILY_DEAL_TIERS)
	"kartentruhe": {"name": "Tagesangebot", "price": "1,99 €", "limit": "daily",
		"items": [{"type": "cards", "amount": 40}, {"type": "gold", "amount": 3000}, {"type": "gems", "amount": 50}]},
	# Starterpaket: einmal holen, dann an drei Tagen je eine Belohnung (STARTER_DAYS)
	"starter": {"name": "Starterpaket Brocken", "price": "1,99 €", "limit": "starter", "unlock": "brocken"},
}
## Starterpaket Brocken (Mockup „Starterpaket“): Belohnung je Tag
const STARTER_DAYS := [
	[{"type": "hero", "hero": "brocken", "amount": 10}, {"type": "gems", "amount": 50}, {"type": "gold", "amount": 2000}],
	[{"type": "hero", "hero": "iska", "amount": 20}, {"type": "energy", "amount": 30}],
	[{"type": "gems", "amount": 100}, {"type": "stars", "amount": 3}],
]


## Angebot der Testphase zu seinem Kürzel (auch die Edelstein-Pakete paket0 … paket5); leer = gibt es nicht
static func test_offer(id: String) -> Dictionary:
	if id == "kartentruhe":
		var deal: Dictionary = TEST_OFFERS[id].duplicate(true)
		deal.merge(DAILY_DEAL_TIERS[daily_deal_tier()], true)
		return deal
	if TEST_OFFERS.has(id):
		return TEST_OFFERS[id]
	if id.begins_with("paket") and id.length() == 6 and id.right(1).is_valid_int():
		var k := int(id.right(1))
		if k < GEM_PACKS.size():
			var pack: Dictionary = GEM_PACKS[k]
			return {"name": L.f("%s Edelsteine", dots(int(pack["gems"]))), "price": str(pack["price"]), "limit": "daily",
				"first_double": true, "items": [{"type": "gems", "amount": int(pack["gems"])}]}
	return {}


## Tagesangebot (Entscheidung des Nutzers vom 10.12.2026): immer ein kleiner Kauf, mal 1,99 €, mal 2,99 €.
## Der Preis hängt nur vom Tag ab, nie vom Spieler: Alle sehen am selben Tag dasselbe Angebot. Jeder Inhalt ist
## etwa 1,4× so viel wert wie ein Edelstein-Paket zum gleichen Geld (1 Karte ≈ 2, 5.000 Gold = 250 Edelsteine).
const DAILY_DEAL_TIERS := [
	{"price": "1,99 €", "items": [{"type": "cards", "amount": 40}, {"type": "gold", "amount": 3000}, {"type": "gems", "amount": 50}]},
	{"price": "2,99 €", "items": [{"type": "cards", "amount": 60}, {"type": "gold", "amount": 5000}, {"type": "gems", "amount": 80}]},
]


## Monatsplan des Tagesangebots: Stufe (Index in DAILY_DEAL_TIERS) für jeden Tag des Monats. Jeder Monat wird
## mit Jahr und Monat als Startwert neu gemischt, also auf jedem Gerät gleich und ohne Server. Etwa ⅓ der Tage
## kosten 2,99 €; höchstens 2 Tage am Stück 2,99 € und höchstens 3 Tage am Stück 1,99 €.
static func daily_deal_plan(year: int, month: int) -> Array:
	var cache_key := year * 100 + month
	if not _deal_plans.has(cache_key):
		_deal_plans[cache_key] = _make_deal_plan(year, month)
	return _deal_plans[cache_key]


## Schon gemischte Monate (das Mischen braucht ein paar Hundert Versuche, der Shop fragt oft)
static var _deal_plans := {}


static func _make_deal_plan(year: int, month: int) -> Array:
	var n := days_in_month(year, month)
	var rng := RandomNumberGenerator.new()
	rng.seed = year * 100 + month
	for attempt in 20000:
		var days: Array = []
		for k in n:
			days.append(1 if k < n / 3 else 0)
		for k in range(n - 1, 0, -1):   # Mischen (Fisher-Yates)
			var j := rng.randi_range(0, k)
			var t = days[k]
			days[k] = days[j]
			days[j] = t
		if _deal_runs_ok(days):
			return days
	# Ersatz, falls das Mischen nie passt (kommt praktisch nicht vor): 1,99 · 1,99 · 2,99 im Wechsel
	var fixed: Array = []
	for k in n:
		fixed.append(1 if k % 3 == 2 else 0)
	return fixed


static func _deal_runs_ok(days: Array) -> bool:
	var run := 0
	for k in days.size():
		run = run + 1 if k > 0 and days[k] == days[k - 1] else 1
		if run > (2 if days[k] == 1 else 3):
			return false
	return true


## Stufe des Tagesangebots an einem Tag („JJJJ-MM-TT“, leer = heute)
static func daily_deal_tier(date: String = "") -> int:
	if date == "":
		date = Time.get_date_string_from_system()
	var p := date.split("-")
	return int(daily_deal_plan(int(p[0]), int(p[1]))[int(p[2]) - 1])


static func days_in_month(year: int, month: int) -> int:
	if month == 2:
		return 29 if (year % 4 == 0 and year % 100 != 0) or year % 400 == 0 else 28
	return 30 if month in [4, 6, 9, 11] else 31


## Gold-Shop: zwei Gratis-Pakete am Tag, dann Gold gegen Edelsteine
const GOLD_PACKS := [
	{"gold": 200, "daily": "shop_free_date"},
	{"gold": 500, "daily": "shop_gold_date"},
	{"gold": 1000, "gems": 60},
	{"gold": 5000, "gems": 250},
	{"gold": 15000, "gems": 650},
	{"gold": 40000, "gems": 1500},
]
## Tägliche Angebote im Shop: Heldenkarten für drei zufällige eigene Helden, jeden Tag neu
const DAILY_OFFERS := [
	{"cards": 5, "gems": 0},
	{"cards": 20, "gems": 40},
	{"cards": 60, "gems": 120},
]


## Gratis-Truhe im Shop (1× am Tag): bis zu so viele Heldenkarten, mehr mit jedem Level
static func free_chest_max(max_level: int) -> int:
	return 10 + int(max_level / 2.0)

## Tägliche Belohnung: Gewinne je Tag im 7-Tage-Kalender (Mockup „Tägliche Belohnung“).
## Abgestimmt auf die Wirtschaft (scripts/economy-sim.py): eine volle Woche bringt so viel Gold
## und Edelsteine wie früher die feste Tagesbelohnung (7 × 150 Gold, 7 × 10 Edelsteine), nur mit
## Höhepunkt an Tag 7 und Treue-Truhe. Edelsteine sind die Kaufwährung (80 = 1,99 €) und bleiben
## deshalb knapp; Energie und Karten sind ein kleiner Zusatz (15 Energie = 3 Kämpfe je Woche).
const DAILY_REWARDS := [
	[{"type": "gold", "amount": 150}],
	[{"type": "energy", "amount": 5}],
	[{"type": "gems", "amount": 10}],
	[{"type": "hero", "hero": "iska", "amount": 5}],
	[{"type": "gold", "amount": 300}],
	[{"type": "energy", "amount": 10}],
	[{"type": "gems", "amount": 40}, {"type": "gold", "amount": 600}, {"type": "hero", "hero": "dusty", "amount": 6},
		{"type": "hero", "hero": "margot", "amount": 6}, {"type": "pass", "amount": 30}],
]
## Treue-Truhe alle 7 Tage am Stück (zusammen mit Tag 7: 70 Edelsteine je Woche wie bisher)
const LOYALTY_CHEST := [{"type": "gems", "amount": 20}, {"type": "cards", "amount": 8}]
## Saisontruhe nach der höchsten Liga der Saison (docs/WETTBEWERB.md: Bronze klein … Legende groß), eine Zeile je Liga
## in der Reihenfolge von MpData.LEAGUES. Mengen vom Nutzer am 02.12.2026 bestätigt: Silber und Diamant entsprechen
## der früheren silbernen und goldenen Truhe. Keine Kampfzellen (E7, siehe CELL_MISSION_*).
const MP_SEASON_CHEST := [
	[{"type": "gems", "amount": 10}, {"type": "gold", "amount": 400}, {"type": "cards", "amount": 3}],
	[{"type": "gems", "amount": 15}, {"type": "gold", "amount": 600}, {"type": "cards", "amount": 5}],
	[{"type": "gems", "amount": 25}, {"type": "gold", "amount": 1000}, {"type": "cards", "amount": 8}],
	[{"type": "gems", "amount": 40}, {"type": "gold", "amount": 1500}, {"type": "cards", "amount": 12}],
	[{"type": "gems", "amount": 55}, {"type": "gold", "amount": 2200}, {"type": "cards", "amount": 16}],
	[{"type": "gems", "amount": 70}, {"type": "gold", "amount": 3000}, {"type": "cards", "amount": 20}],
	[{"type": "gems", "amount": 100}, {"type": "gold", "amount": 4500}, {"type": "cards", "amount": 28}],
]

const REWARD_NAMES := {
	"gold": "Gold", "gems": "Edelsteine", "cards": "Heldenkarten", "stars": "Sterne", "energy": "Energie",
	"cells": "Kampfzellen", "shards": "Sternensplitter",
}
