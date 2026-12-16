class_name MpData
## Multiplayer „4 Kommandanten“ (Konzept: docs/MULTIPLAYER.md): Regeln, Wertung, Ligen und Belohnungen.
## Im Pilot sind die drei anderen Kommandanten Computergegner (MpMatch), später echte Spieler.

## Dauer eines Kampfes in Sekunden; wer bis dahin durchhält, bekommt die volle Zeit gewertet.
const MATCH_TIME := 300.0
const WAVES := 7
const WAVE_TIME := MATCH_TIME / WAVES
## In dieser Welle kommt der Boss (viel früher als im Abenteuer).
const BOSS_WAVE := 5
## Wertung: Punkte je besiegtem Gegner, je Boss und je Sekunde, die die Station hält.
const POINTS_KILL := 10
const POINTS_BOSS := 100
const POINTS_SEC := 2
## Gegner gleichzeitig auf der Bahn je Welle (wer schneller besiegt, bekommt schneller Nachschub).
const ALIVE_BASE := 8
const ALIVE_PER_WAVE := 2
## Sekunden zwischen zwei Gegnern, solange Platz auf der Bahn ist.
const SPAWN_GAP := 0.32
## Lebensfaktor des Bosses gegenüber dem Boss im Abenteuer (früh, aber schaffbar, nicht immer).
static var BOSS_HP := 0.55
## Gegnerleben wächst je Welle um diesen Faktor (viel schneller als im Abenteuer: kurz und heftig)
static var HP_WAVE := 1.22

## Sieben Ligen nach Pokalen (docs/WETTBEWERB.md, bestätigt 16.11.2026), jede bis auf die Legende mit drei Stufen
## III · II · I. „tiers“: ab so vielen Pokalen beginnt die Stufe; „from“ = Beginn der Liga. „id“ = Bildname in ui/liga.
const LEAGUES := [
	{"id": "bronze", "name": "Bronze-Liga", "from": 0, "tiers": [0, 130, 260], "c1": Color("#e8964a"), "c2": Color("#a8561a")},
	{"id": "silber", "name": "Silber-Liga", "from": 400, "tiers": [400, 600, 800], "c1": Color("#e6eaee"), "c2": Color("#8d949c")},
	{"id": "gold", "name": "Gold-Liga", "from": 1000, "tiers": [1000, 1270, 1540], "c1": Color("#ffe27a"), "c2": Color("#c8901a")},
	{"id": "diamant", "name": "Diamant-Liga", "from": 1800, "tiers": [1800, 2130, 2460], "c1": Color("#8fe8ff"), "c2": Color("#2a8ad8")},
	{"id": "kristall", "name": "Kristall-Liga", "from": 2800, "tiers": [2800, 3200, 3600], "c1": Color("#b48cff"), "c2": Color("#5a3fd8")},
	{"id": "galaxie", "name": "Galaxie-Liga", "from": 4000, "tiers": [4000, 4500, 5000], "c1": Color("#ff9fe0"), "c2": Color("#c2508f")},
	{"id": "legende", "name": "Legende", "from": 5500, "tiers": [5500], "c1": Color("#fff0a0"), "c2": Color("#e0a020")},
]
const TIER_NAMES := ["III", "II", "I"]
## Aus einer Liga fällt man erst, wenn man so viele Pokale unter ihre Grenze rutscht (Schutz gegen Hin und Her)
const LEAGUE_GUARD := 50
## Pokale je Platz 1–4: Bronze, Silber, Gold, ab Diamant; die letzte Zeile gilt in der Legende
## (in den unteren Ligen geht es schneller aufwärts).
const TROPHIES := [[30, 15, 5, -5], [30, 12, 0, -10], [30, 10, -5, -15], [30, 8, -10, -20], [25, 5, -10, -25]]
## Stärke der Computergegner je Liga (1.0 = ein typischer Spieler auf demselben Stand).
const BOT_SKILL := [1.0, 1.04, 1.08, 1.12, 1.16, 1.2, 1.24]
## Saisonende: Pokale über dieser Marke sinken um diesen Anteil des Überschusses (aus 3.000 werden 2.500)
const SEASON_KEEP_FROM := 1000
const SEASON_CUT := 0.25
const BOT_SKILL_SPREAD := 0.1
## Belohnung je Platz: Anteil am Siegesgold eines Levels, Heldenkarten-Faktor, Pass-Punkte
const GOLD_SHARE := [1.0, 0.75, 0.55, 0.4]
const CARD_SHARE := [1.5, 1.25, 1.0, 0.8]
const PASS_POINTS := [30, 20, 15, 10]
## Eine Saison dauert zwei Wochen.
const SEASON_DAYS := 14
## Plätze der Liga-Rangliste über der Linie „Aufstiegszone“ im Mockup (nur Anzeige; die Saisontruhe richtet sich
## seit 02.12.2026 nach der höchsten Liga der Saison, MetaData.MP_SEASON_CHEST)
const GOLD_CHEST_RANKS := 5

## Selbst gewählte Namen der anderen Kommandanten (Pilot: Computergegner, wirken wie echte Spieler). Sie halten sich an
## dieselben Regeln wie Kontonamen (MpNames.check); dazu kommen Zufallsnamen aus den Wortlisten (MpNames.bot_name).
const NAMES := ["Nebula-Nia", "Kosmo-K", "Orion-X", "Sternfuchs", "Sternenwolf", "Luna 98", "Raketen-Rudi",
	"Komet", "Galaxa", "Astro-Ali", "Mondkind", "Quasar-Q", "Polaris", "Vega-V", "Nova77", "Pulsar",
	"Saturnine", "Meteor-Mo", "Andromeda", "Kassiopeia", "Zenit", "Lyra-L", "Plasma-Pia", "Ion-Ivo",
	"Sirius-S", "Comet-Cleo", "Asteroid-Axel", "Nebelparder", "Sonnenwind", "Gamma-Gil", "Titan-T",
	"Rigel", "Juno-J", "Kepler-K", "Halo-Hanna", "Photon-Phil", "Stella-S", "Draco-D", "Ceres-C", "Eris",
	"Mia Sternklar", "Ben Blitz", "Lotta-Luna", "Finn 2015", "Emil Rakete", "Zoe Zackig", "Noah Nebel",
	"Ida Orbit", "Paul Pulsar", "Ella Eule", "Tom Turbo", "Lina Lichtjahr", "Jona 77", "Matti Mond",
	"Sternenkind", "Weltraumheld", "Kometenjäger", "Planetenpilot", "Ufo-Fan", "Kapitän Keks"]


## Kampfkraft (verdeckt, docs/WETTBEWERB.md 1.): so viele Champions zählen (so viele kämpfen gleichzeitig)
const POWER_HEROES := 3
## Kampfkraft eines typischen Spielers je Station (Profil „durchschnitt“ aus tests/balance_profiles.gd), gemessen mit
## „godot --headless --path game -- --kkcheck“; der Test meldet, wenn die Tabelle nicht mehr zur Formel passt.
const POWER_TYPICAL := {1: 100, 2: 100, 3: 103, 4: 122, 5: 126, 7: 143, 10: 167, 15: 228, 20: 320, 25: 407, 30: 520, 35: 619, 40: 773, 45: 891,
	50: 1111, 60: 1572, 70: 2173, 80: 2883, 90: 3860, 100: 5197, 110: 6869, 120: 9107,
	130: 12513, 140: 16402, 150: 21918, 160: 22379}
## Gegnersuche nach Kampfkraft (Stufe C): Die Computergegner haben eine Kampfkraft höchstens so weit (±10 %) um die
## des Spielers (erste Stufe der Suche, docs/WETTBEWERB.md 1.) …
const POWER_RANGE := 0.10
## … und so stark schlägt ihre Kampfkraft auf ihre Stärke durch (1 = ganz: gleich starke Gegner, 0 = gar nicht: Gegner
## wie ein typischer Spieler auf derselben Station, so war es bis 0.10.57). POWER_PULL gilt für Spieler über dem
## typischen Stand, POWER_PULL_WEAK für Spieler darunter. Abgestimmt am 03.12.2026 (tests/mp_power_lab.gd, mittlerer
## Platz Anfänger / Durchschnitt / Zahlend): 0 → 3,25 / 2,33 / 1,58 · 1 → 1,94 / 2,31 / 2,45 · gewählt 0,5 und 0,65 →
## 2,51 / 2,31 / 1,99: Schwächere werden nicht mehr fast immer Letzter, Stärkere behalten einen Vorteil.
static var POWER_PULL := 0.5
static var POWER_PULL_WEAK := 0.65
## Pokale der gefundenen Kommandanten höchstens so weit um die eigenen (erste Stufe der Suche)
const TROPHY_RANGE := 100


## Kampfkraft aus der mittleren Heldenstufe, den Kampfboni (Save.battle_bonus: Technik, Talente, Plasma-Ausbau,
## Basislager) und der mittleren Boosterstufe. Gerechnet in „Heldenstufen“: Eine Heldenstufe bringt +7 % Schaden, also
## zählt +7 % Schaden aus anderen Quellen gleich viel. Was nicht direkt Schaden ist, zählt anteilig.
## 100 = ein neuer Spielstand.
static func power(hero_avg: float, bonus: Dictionary, booster_avg: float) -> int:
	var e := hero_avg
	e += _levels(1.0 + float(bonus.get("damage", 0.0)))
	e += _levels(1.0 + float(bonus.get("crit", 0.0)))
	e += 0.5 * _levels(1.0 + float(bonus.get("rate", 0.0)) + float(bonus.get("reload", 0.0)))
	e += 0.3 * _levels(1.0 + float(bonus.get("shield", 0.0)))
	e += 0.01 * float(bonus.get("cap", 0)) + 0.02 * float(bonus.get("start_ammo", 0))
	e += 0.25 * float(bonus.get("count", 0)) + 0.1 * float(bonus.get("lever", 0.0))
	e += 0.2 * (booster_avg - 1.0)
	return int(round(100.0 * pow(MetaData.HERO_GROWTH, e - 1.0)))


## Faktor in Heldenstufen umrechnen (×1,07 = 1 Stufe)
static func _levels(f: float) -> float:
	return log(maxf(f, 0.01)) / log(MetaData.HERO_GROWTH)


static func power_typical(station: int) -> float:
	if POWER_TYPICAL.is_empty():
		return 100.0
	return _interp(POWER_TYPICAL, station)


static func power_rel(power_: int, station: int) -> float:
	return float(power_) / power_typical(station)


static func points(kills: int, bosses: int, secs: float) -> int:
	return (kills - bosses) * POINTS_KILL + bosses * POINTS_BOSS + int(minf(secs, MATCH_TIME)) * POINTS_SEC


## Ordnet die Teilnehmer nach Punkten; bei Gleichstand zählt die längere Zeit, dann mehr besiegte Gegner.
## entries: [{name, kills, bosses, secs, ...}] → dieselben Einträge, sortiert, mit „points“ und „place“.
static func rank(entries: Array) -> Array:
	var out: Array = []
	for e in entries:
		var d: Dictionary = e.duplicate()
		d["points"] = points(int(d["kills"]), int(d.get("bosses", 0)), float(d["secs"]))
		out.append(d)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["points"] != b["points"]:
			return a["points"] > b["points"]
		if float(a["secs"]) != float(b["secs"]):
			return float(a["secs"]) > float(b["secs"])
		return int(a["kills"]) > int(b["kills"]))
	# Feste Regel: Wer früher gefallen ist UND weniger Gegner besiegt hat, steht immer hinter dem
	# anderen, auch wenn ihn ein Boss nach Punkten nach vorn gebracht hätte. So bleibt, wer zuerst
	# fällt und am wenigsten besiegt hat, sicher Letzter.
	var moved := true
	while moved:
		moved = false
		for i in out.size():
			for j in range(i + 1, out.size()):
				if _beats(out[j], out[i]):
					var e: Dictionary = out[j]
					out.remove_at(j)
					out.insert(i, e)
					moved = true
					break
			if moved:
				break
	for i in out.size():
		out[i]["place"] = i + 1
	return out


## a hat länger durchgehalten und mehr Gegner besiegt als b
static func _beats(a: Dictionary, b: Dictionary) -> bool:
	return float(a["secs"]) > float(b["secs"]) and int(a["kills"]) > int(b["kills"])


static func league_index(trophies: int) -> int:
	var idx := 0
	for i in LEAGUES.size():
		if trophies >= int(LEAGUES[i]["from"]):
			idx = i
	return idx


static func league_name(trophies: int) -> String:
	return LEAGUES[league_index(trophies)]["name"]


## Liga mit Abstiegsschutz: held = die Liga, in der man bisher steht. Aufwärts geht es sofort, abwärts erst
## LEAGUE_GUARD Pokale unter der Grenze der Liga.
static func league_held(trophies: int, held: int) -> int:
	var now := league_index(trophies)
	if now >= held:
		return now
	held = clampi(held, 0, LEAGUES.size() - 1)
	if trophies >= int(LEAGUES[held]["from"]) - LEAGUE_GUARD:
		return held
	return league_held(trophies, held - 1)


## Stufe in der Liga: 0 = III, 1 = II, 2 = I (wer im Schutzbereich unter der Grenze steht, ist in Stufe III).
## Die Legende hat keine Stufen (immer 0).
static func tier_index(trophies: int, league: int) -> int:
	var t := 0
	var tiers: Array = LEAGUES[league]["tiers"]
	for i in tiers.size():
		if trophies >= int(tiers[i]):
			t = i
	return t


## Name mit Stufe: „Silber-Liga II“; die Legende ohne Stufe
static func rank_name(trophies: int, league: int) -> String:
	var l: Dictionary = LEAGUES[league]
	if (l["tiers"] as Array).size() < 2:
		return str(l["name"])
	return L.t("%s %s") % [l["name"], TIER_NAMES[tier_index(trophies, league)]]


## Eine Zahl für den Rang (Liga und Stufe) zum Vergleichen: höher = besser
static func rank_step(trophies: int, league: int) -> int:
	return league * 3 + tier_index(trophies, league)


## Pokalbereich der Stufe [ab, bis): die Gruppe der Rangliste besteht aus Kommandanten derselben Stufe
static func tier_range(trophies: int, league: int) -> Array:
	var tiers: Array = LEAGUES[league]["tiers"]
	var t := tier_index(trophies, league)
	var lo := int(tiers[t])
	var hi := lo + 2000
	if t + 1 < tiers.size():
		hi = int(tiers[t + 1])
	elif league + 1 < LEAGUES.size():
		hi = int(LEAGUES[league + 1]["from"])
	if trophies < lo:
		lo = maxi(0, lo - LEAGUE_GUARD)
	return [lo, hi]


## Pokale nach dem Saisonende: der Überschuss über SEASON_KEEP_FROM sinkt um ein Viertel
static func season_reset(trophies: int) -> int:
	if trophies <= SEASON_KEEP_FROM:
		return trophies
	return trophies - int(round((trophies - SEASON_KEEP_FROM) * SEASON_CUT))


## league: die Liga, in der man steht (mit Abstiegsschutz); -1 = aus den Pokalen
static func trophy_delta(trophies: int, place: int, league := -1) -> int:
	var idx := league if league >= 0 else league_index(trophies)
	var row: Array = TROPHIES[TROPHIES.size() - 1] if idx >= LEAGUES.size() - 1 else TROPHIES[mini(idx, TROPHIES.size() - 2)]
	var d: int = row[clampi(place, 1, 4) - 1]
	# Nie unter null
	return maxi(d, -trophies)


## Gegnerstufe („Station“): richtet sich nach dem Fortschritt im Abenteuer.
static func station_level(max_level: int) -> int:
	return clampi(max_level, 1, GameData.LEVEL_COUNT)


static func wave_at(secs: float) -> int:
	return clampi(int(secs / WAVE_TIME) + 1, 1, WAVES)


static func alive_target(wave: int) -> int:
	return ALIVE_BASE + ALIVE_PER_WAVE * (wave - 1)


## Lebensfaktor der Gegner in Welle w
static func hp_mult(level: int, wave: int) -> float:
	# ohne die Sonderabstimmung der Boss-Level im Abenteuer (GameData.BOSS_TUNE)
	var base := GameData.level_hp(level, false) / float(GameData.BOSS_TUNE.get(level, 1.0))
	return base * hp_tune(level) * pow(HP_WAVE, wave - 1)


## Abstimmung je Levelbereich (gemessen mit scripts/mp-lab.py): Das Abenteuer ist je nach Bereich
## unterschiedlich streng, der Multiplayer soll überall gleich spannend sein. Zwischen den Stützstellen
## wird gleitend übergeblendet.
static var HP_TUNE := {5: 0.85, 15: 1.15, 25: 0.29, 35: 0.31, 45: 0.37}
## Nur für das Labor: fester Faktor statt HP_TUNE (0 = aus)
static var HP_TUNE_FIXED := 0.0


## Leben des Bosses je Levelbereich (zusätzlich zu BOSS_HP), gleitend wie HP_TUNE
static var BOSS_TUNE := {5: 1.0, 15: 1.2, 25: 3.0, 35: 1.9, 45: 1.8}
static var BOSS_TUNE_FIXED := 0.0


static func boss_tune(level: int) -> float:
	if BOSS_TUNE_FIXED > 0.0:
		return BOSS_TUNE_FIXED
	return _interp(BOSS_TUNE, level)


static func hp_tune(level: int) -> float:
	if HP_TUNE_FIXED > 0.0:
		return HP_TUNE_FIXED
	return _interp(HP_TUNE, level)


static func _interp(table: Dictionary, level: int) -> float:
	var keys: Array = table.keys()
	keys.sort()
	if level <= int(keys[0]):
		return float(table[keys[0]])
	for i in range(1, keys.size()):
		var a: int = keys[i - 1]
		var b: int = keys[i]
		if level <= b:
			var f := float(level - a) / float(b - a)
			return exp(lerpf(log(float(table[a])), log(float(table[b])), f))
	return float(table[keys[keys.size() - 1]])


## Nächster Gegner: mit jeder Welle mehr mittlere und starke Gegner.
static func pick_kind(level: int, wave: int, roll: float) -> String:
	var kinds: Array = GameData.world_kinds(level)
	var heavy := 0.0 if wave < 2 else 0.03 + 0.02 * wave
	var mid := 0.15 + 0.035 * wave
	if roll < heavy:
		return kinds[2]
	if roll < heavy + mid:
		return kinds[1]
	return kinds[0]


static func boss_kind(level: int) -> String:
	return GameData.world_kinds(level)[3]


## Nummer der laufenden Saison und Sekunden bis zu ihrem Ende
static func season(now: int) -> int:
	return int(now / (SEASON_DAYS * 86400))


static func season_left(now: int) -> int:
	return (season(now) + 1) * SEASON_DAYS * 86400 - now


static func season_left_text(now: int) -> String:
	var left := season_left(now)
	var days := left / 86400
	var hours := (left % 86400) / 3600
	if days > 0:
		return L.t("Saison endet in %d %s %d Std.") % [days, "Tag" if days == 1 else "Tagen", hours]
	return L.t("Saison endet in %d Std.") % maxi(1, hours)


static func time_text(secs: float) -> String:
	var s := maxi(0, int(ceil(secs)))
	return "%d:%02d" % [s / 60, s % 60]
