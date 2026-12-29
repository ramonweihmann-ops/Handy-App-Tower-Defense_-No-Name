extends RefCounted
## Spielerprofile für das Balance-Labor: So weit ist ein Spieler typischerweise, wenn er ein
## Level zum ersten Mal spielt. Die Zahlen sind Annahmen und werden mit echten Testdaten
## nachgeschärft (docs/BALANCE.md).
##
##   anfaenger    – spielt ohne Käufe, wertet wenig auf
##   durchschnitt – spielt ohne Käufe, wertet nach jedem Level auf, was das Gold hergibt
##                  Fähigkeiten-Stufen: anfaenger 1, durchschnitt eine Stufe hinter der Heldenstufen-Sperre, zahlend an ihr
##   zahlend      – wie durchschnitt, dazu gekaufte Helden (alle frei), +4 Heldenstufen (≈ +30 % Kampfkraft, gleichbleibend
##                  in jedem Level, nicht wachsend), Booster +1,
##                  Prime (4 statt 3 Karten bei der Kartenwahl)
##   sparsam      – Spieler ohne Käufe, so weit wie er laut scripts/economy-sim.py beim ersten Versuch wirklich ist:
##                  Heldenstufe und Basislager aus der Tabelle SPARSAM (seit 20.12.2026 mit doppelten Heldenkarten:
##                  Level 50 Stufe 20, Level 100 Stufe 32, Level 160 Stufe 43 statt 60),
##                  sonst wie durchschnitt (18.12.2026, Regel des Nutzers: mindestens 33 % Siege ab Level 31)

const PROFILES := ["anfaenger", "durchschnitt", "zahlend", "sparsam", "kaeufer", "sparsam_neu", "kaeufer_neu", "zahlend_neu"]

## Heldenstufe des Profils „kaeufer“ je Level: Spieler mit Prime-Karte, wenn Prime zusätzlich 50 % mehr Gold und
## 50 % mehr Heldenkarten aus Kämpfen gibt (Vorschlag vom 23.12.2026), gerechnet mit scripts/economy-sim.py
## Seit 29.12.2026 mit den neuen Angeboten (Offers) gerechnet: ein bis zwei Stufen mehr als vorher, Labor p1.
const KAEUFER := [
	1, 3, 4, 5, 6, 6, 7, 8, 8, 9, 9, 10, 11, 11, 11, 11, 12, 12, 12, 12,
	13, 13, 14, 14, 14, 15, 15, 15, 16, 16, 17, 17, 18, 18, 19, 19, 19, 20, 20, 21,
	21, 22, 22, 22, 23, 23, 23, 24, 24, 25, 25, 25, 26, 26, 26, 27, 27, 27, 28, 28,
	28, 29, 29, 29, 30, 30, 30, 30, 31, 31, 31, 32, 32, 32, 33, 33, 33, 34, 34, 34,
	34, 34, 34, 35, 35, 36, 36, 36, 36, 36, 36, 36, 36, 37, 37, 38, 38, 38, 38, 38,
	38, 38, 38, 39, 39, 40, 40, 40, 40, 40, 40, 40, 40, 41, 42, 42, 42, 42, 42, 42,
	42, 43, 43, 44, 44, 44, 44, 44, 44, 44, 45, 45, 46, 46, 46, 46, 46, 46, 46, 46,
	47, 47, 48, 48, 48, 48, 48, 48, 48, 48, 48, 49, 49, 50, 50, 50, 50, 50, 51, 51,
]

## Nur Labor: Heldenstufen, wenn alle Edelsteine in die neuen Shop-Angebote gehen (29.12.2026)
const NEU := {"sparsam_neu": [1, 2, 2, 3, 4, 5, 5, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 10, 10, 10, 10, 11, 11, 11, 12, 12, 12, 13, 13, 13, 14, 14, 14, 15, 15, 15, 16, 16, 16, 17, 17, 17, 18, 18, 18, 19, 19, 19, 20, 20, 20, 21, 21, 21, 22, 22, 22, 23, 23, 23, 24, 24, 24, 25, 25, 25, 25, 26, 26, 26, 27, 27, 27, 27, 28, 28, 28, 28, 29, 29, 29, 29, 30, 30, 30, 31, 31, 31, 31, 31, 32, 32, 32, 32, 33, 33, 33, 33, 34, 34, 34, 34, 35, 35, 35, 35, 36, 36, 36, 36, 36, 37, 37, 37, 37, 38, 38, 38, 38, 38, 38, 38, 39, 39, 40, 40, 40, 40, 40, 40, 40, 40, 40, 41, 41, 42, 42, 42, 42, 42, 42, 42, 42, 42, 43, 43, 44, 44, 44, 44, 44, 44, 44, 44, 44, 45, 45, 46, 46, 46], "kaeufer_neu": [1, 3, 4, 5, 6, 6, 7, 8, 8, 9, 9, 10, 11, 11, 11, 11, 12, 12, 12, 12, 13, 13, 14, 14, 14, 15, 15, 15, 16, 16, 17, 17, 18, 18, 19, 19, 19, 20, 20, 21, 21, 22, 23, 22, 23, 23, 23, 25, 24, 25, 25, 25, 27, 26, 26, 28, 27, 27, 29, 28, 28, 30, 29, 29, 30, 30, 30, 30, 32, 31, 31, 33, 32, 32, 33, 34, 34, 35, 35, 35, 34, 34, 35, 36, 36, 38, 38, 38, 37, 37, 36, 37, 37, 39, 39, 40, 40, 39, 39, 38, 38, 39, 39, 41, 41, 42, 42, 41, 41, 40, 41, 41, 42, 43, 44, 44, 44, 43, 43, 42, 43, 44, 45, 46, 46, 46, 46, 45, 45, 45, 46, 47, 48, 48, 48, 48, 47, 48, 47, 48, 49, 49, 50, 50, 50, 50, 49, 49, 49, 49, 50, 51, 51, 52, 52, 52, 51, 52, 52, 53], "zahlend_neu": [5, 6, 6, 8, 9, 10, 11, 12, 12, 13, 13, 14, 14, 14, 15, 15, 15, 16, 16, 16, 16, 17, 17, 17, 18, 18, 19, 19, 20, 20, 21, 22, 22, 23, 23, 24, 24, 25, 25, 26, 27, 27, 27, 28, 28, 29, 29, 30, 30, 31, 31, 31, 32, 32, 33, 33, 33, 34, 34, 35, 35, 35, 36, 36, 37, 37, 37, 38, 38, 38, 39, 39, 40, 40, 40, 41, 41, 41, 42, 42, 42, 43, 43, 43, 44, 44, 44, 45, 45, 45, 46, 46, 46, 46, 47, 48, 48, 48, 48, 48, 48, 49, 50, 50, 50, 50, 50, 51, 52, 52, 52, 52, 52, 52, 52, 53, 54, 54, 54, 54, 54, 55, 55, 56, 56, 56, 56, 56, 56, 56, 57, 58, 58, 58, 58, 59, 59, 59, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60, 60]}

## Je Level (Index = Level − 1): [Heldenstufe, Zahl der Gebäude, mittlere Gebäudestufe] vor dem ersten Versuch,
## aus python3 scripts/economy-sim.py --levels 160 --gd-table (Stand 20.12.2026: doppelte Heldenkarten, ohne Kürzung)
const SPARSAM := [
	[1, 5, 1.0], [2, 5, 2.0], [2, 5, 2.8], [3, 6, 2.8], [4, 7, 2.9], [5, 8, 2.6], [5, 8, 3.1], [6, 9, 2.9], [6, 9, 3.1], [7, 9, 3.1],
	[7, 10, 2.9], [8, 10, 2.9], [8, 10, 2.9], [8, 11, 2.7], [9, 11, 2.7], [9, 11, 2.7], [9, 12, 2.6], [10, 12, 2.6], [10, 12, 2.6], [10, 12, 2.9],
	[10, 12, 2.9], [11, 12, 2.9], [11, 12, 2.9], [11, 13, 2.9], [12, 13, 2.9], [12, 13, 2.9], [12, 14, 2.8], [13, 14, 2.8], [13, 14, 2.8], [13, 15, 2.7],
	[14, 15, 2.7], [14, 15, 2.7], [14, 16, 2.8], [15, 16, 2.8], [15, 16, 2.8], [15, 17, 2.9], [16, 17, 2.9], [16, 17, 2.9], [16, 18, 2.9], [17, 18, 2.9],
	[17, 18, 2.9], [17, 19, 2.9], [18, 19, 2.9], [18, 19, 2.9], [18, 20, 3.0], [19, 20, 3.0], [19, 20, 3.0], [19, 21, 3.0], [20, 21, 3.0], [20, 21, 3.0],
	[20, 22, 3.0], [20, 23, 3.0], [20, 24, 3.0], [20, 25, 3.0], [20, 26, 2.9], [20, 27, 3.0], [21, 27, 3.0], [22, 27, 3.0], [22, 27, 3.0], [22, 27, 3.0],
	[22, 28, 3.0], [22, 29, 2.9], [22, 30, 2.9], [22, 30, 3.2], [22, 30, 3.6], [23, 30, 3.6], [24, 30, 3.6], [24, 30, 3.6], [24, 30, 3.6], [24, 30, 3.9],
	[25, 30, 3.9], [25, 30, 3.9], [26, 30, 3.9], [26, 30, 3.9], [26, 30, 4.0], [26, 30, 4.4], [27, 30, 4.4], [27, 30, 4.4], [28, 30, 4.4], [28, 30, 4.4],
	[28, 30, 4.4], [28, 30, 4.7], [28, 30, 5.0], [29, 30, 5.0], [29, 30, 5.0], [30, 30, 5.0], [30, 30, 5.0], [30, 30, 5.0], [30, 30, 5.2], [30, 30, 5.5],
	[31, 30, 5.5], [31, 30, 5.5], [32, 30, 5.5], [32, 30, 5.5], [32, 30, 5.5], [32, 30, 5.6], [32, 30, 5.9], [32, 30, 6.1], [32, 30, 6.4], [32, 30, 6.7],
	[33, 30, 6.7], [33, 30, 6.7], [34, 30, 6.7], [34, 30, 6.7], [34, 30, 6.7], [34, 30, 6.7], [34, 30, 7.0], [34, 30, 7.2], [34, 30, 7.5], [34, 30, 7.7],
	[34, 30, 7.9], [35, 30, 7.9], [35, 30, 7.9], [36, 30, 7.9], [36, 30, 7.9], [36, 30, 7.9], [36, 30, 8.0], [36, 30, 8.2], [36, 30, 8.4], [36, 30, 8.6],
	[36, 30, 8.9], [36, 30, 9.1], [36, 30, 9.3], [37, 30, 9.3], [37, 30, 9.3], [38, 30, 9.3], [38, 30, 9.3], [38, 30, 9.3], [38, 30, 9.3], [38, 30, 9.5],
	[38, 30, 9.7], [38, 30, 9.9], [38, 30, 10.1], [38, 30, 10.3], [38, 30, 10.4], [39, 30, 10.4], [39, 30, 10.4], [40, 30, 10.4], [40, 30, 10.4], [40, 30, 10.4],
	[40, 30, 10.5], [40, 30, 10.6], [40, 30, 10.8], [40, 30, 11.0], [40, 30, 11.2], [40, 30, 11.4], [41, 30, 11.4], [41, 30, 11.4], [41, 30, 11.4], [42, 30, 11.4],
	[42, 30, 11.4], [42, 30, 11.4], [42, 30, 11.5], [42, 30, 11.7], [42, 30, 11.8], [42, 30, 12.0], [42, 30, 12.1], [42, 30, 12.3], [43, 30, 12.3], [43, 30, 12.3],
]


## Profil mit Endung „+basis“ (z. B. „durchschnitt+basis“): dazu ein Basislager, wie es ein Spieler
## mit wenigen Kämpfen am Tag bis zu diesem Level hat (der großzügige Fall aus scripts/economy-sim.py,
## docs/BASISLAGER.md): alle bis dahin baubaren Gebäude, alle auf Stufe 3 + (Level − 1) / 12.
## Ohne Endung bleibt das Basislager wie in einem neuen Spielstand (nur die Startgebäude auf Stufe 1).
## Multiplayer-Messungen (mp_runs.json, MpData.POWER_TYPICAL) stammen von „durchschnitt“ und „zahlend“ vor dem 22.12.2026. Seitdem
## stehen beide im Abenteuer-Labor nie hinter „sparsam“; die Multiplayer-Prüfungen setzen mp_stand und rechnen weiter mit dem
## Stand, mit dem gemessen wurde. Nach einer neuen Multiplayer-Messung kann das entfallen.
static var mp_stand := false


static func apply(save: Node, profile: String, level: int) -> void:
	var with_base := profile.ends_with("+basis")
	profile = profile.trim_suffix("+basis")
	# Endung „+prime“ (z. B. „durchschnitt+prime“): derselbe Spielstand, dazu die Prime-Karte (4 statt 3 Karten zur Wahl)
	var with_prime := profile.ends_with("+prime")
	profile = profile.trim_suffix("+prime")
	# Endungen „+<Held>“ (z. B. „kaeufer+lilli“): derselbe Spielstand, dazu diese gekauften Champions
	var bought := profile.split("+")
	profile = bought[0]
	_apply(save, profile, level)
	for i in range(1, bought.size()):
		assert(GameData.HERO_IDS.has(bought[i]))
		save.data["unlocked"].append(bought[i])
	if with_prime:
		save.data["prime"] = true
	var done := level - 1
	var b := {}
	if profile.begins_with("sparsam"):
		# Basislager wie in der Simulation: die ersten Gebäude, alle auf der mittleren Stufe (Kommandozentrale nicht darunter)
		var row: Array = SPARSAM[clampi(done, 0, SPARSAM.size() - 1)]
		var lvl := clampi(int(round(float(row[2]))), 1, BaseData.MAX_LEVEL)
		for i in int(row[1]):
			var id: String = BaseData.BUILDINGS[i]["id"]
			b[id] = {"level": lvl, "stock": 0.0, "time": 0}
		if b.has("01"):
			b["01"]["level"] = maxi(lvl, int(ceil((int(row[0]) - 10) / 2.0)))
	elif not mp_stand and not with_base and not profile.begins_with("anfaenger"):
		# Wer zahlt, hat mindestens das Lager der Nichtzahler, dazu eine bzw. zwei Stufen mehr (22.12.2026)
		var row: Array = SPARSAM[clampi(done, 0, SPARSAM.size() - 1)]
		var lvl := clampi(int(round(float(row[2]))) + (2 if profile == "zahlend" else 1), 1, BaseData.MAX_LEVEL)
		for i in int(row[1]):
			b[BaseData.BUILDINGS[i]["id"]] = {"level": lvl, "stock": 0.0, "time": 0}
		if b.has("01"):
			b["01"]["level"] = maxi(lvl, int(ceil((int(row[0]) - 10) / 2.0)))
	elif with_base:
		var lvl := clampi(3 + done / 12, 1, BaseData.MAX_LEVEL)
		for d in BaseData.BUILDINGS:
			var id: String = d["id"]
			if BaseData.by_champion(id) or level >= int(d["level"]):
				b[id] = {"level": lvl, "stock": 0.0, "time": 0}
	save.data["base"] = b


static func _apply(save: Node, profile: String, level: int) -> void:
	var neu := profile.ends_with("_neu")
	profile = profile.trim_suffix("_neu")
	var done := level - 1
	var d: Dictionary = save.data
	var won: Array = []
	for n in range(1, level):
		won.append("N" + str(n))
	d["won_levels"] = won
	d["max_level"] = level
	var hero_lvl := 1
	var tech := 0
	var ammo := {}
	var talents := 0
	var booster_lvl := 1
	match profile:
		"anfaenger":
			hero_lvl = 1 + done / 4
			tech = done / 2
			ammo = {"rate": done / 4, "cap": done / 4, "start": done / 5, "lever": done / 8}
		_:
			hero_lvl = 1 + int(done / 2.5)
			tech = int(done * 0.8)
			ammo = {"rate": done / 3, "cap": done / 3, "start": done / 4, "lever": done / 5,
				"count": done / 8, "gate": done / 10}
			talents = done / 3
			booster_lvl = 1 + done / 5
	if profile.begins_with("sparsam"):
		var row: Array = SPARSAM[clampi(done, 0, SPARSAM.size() - 1)]
		hero_lvl = int(row[0])
	elif profile == "kaeufer":
		hero_lvl = int(KAEUFER[clampi(done, 0, KAEUFER.size() - 1)])
		d["prime"] = true
	elif profile != "anfaenger" and not mp_stand:
		# Wer zahlt, steht nie hinter einem Nichtzahler (seit den doppelten Heldenkarten lag „sparsam“ bis Level 50 gleichauf
		# oder davor): mindestens zwei Heldenstufen Vorsprung, am Anfang weniger (22.12.2026)
		hero_lvl = maxi(hero_lvl, int(SPARSAM[clampi(done, 0, SPARSAM.size() - 1)][0]) + mini(2, done / 3))
	if profile == "zahlend":
		hero_lvl += 4
		booster_lvl += 1
		d["unlocked"] = GameData.HERO_IDS.duplicate()
		d["prime"] = true
	if neu:
		hero_lvl = int(NEU[profile + "_neu"][clampi(done, 0, 159)])
		print("LABOR ", profile, " neu, Heldenstufe ", hero_lvl)
	for id in GameData.HERO_IDS:
		var hl := clampi(hero_lvl, 1, MetaData.HERO_MAX_LEVEL)
		d["heroes"][id]["level"] = hl
		# Fähigkeiten-Stufen (Held aufleveln): anfaenger bleibt auf Stufe 1; durchschnitt eine Stufe hinter dem, was die
		# Heldenstufe erlaubt (das Gold reicht nicht für alles); zahlend so weit die Heldenstufe erlaubt
		var sk := {}
		for k in MetaData.SKILL_KINDS:
			var allowed := 1
			while allowed < 8 and hl >= MetaData.skill_hero_level(allowed + 1):
				allowed += 1
			var lv := 1 if profile == "anfaenger" else (allowed if profile == "zahlend" else allowed - 1)
			sk[k] = clampi(lv, 1, MetaData.skill_max(str(GameData.HEROES[id]["family"]), k))
		d["heroes"][id]["skills"] = sk
	d["tech"] = clampi(tech, 0, MetaData.TECH.size())
	var ups := {}
	for u in MetaData.AMMO_UPGRADES:
		ups[u["id"]] = clampi(int(ammo.get(u["id"], 0)), 0, int(u["max"]))
	d["ammo_up"] = ups
	# Talente reihum verteilen (fest statt zufällig, damit Läufe vergleichbar bleiben)
	var tal := {}
	var keys: Array = MetaData.TALENTS.keys()
	for i in talents:
		var k: String = keys[i % keys.size()]
		tal[k] = mini(int(tal.get(k, 0)) + 1, MetaData.TALENT_MAX)
	d["talents"] = tal
	var bl := {}
	for id in MetaData.BOOSTERS:
		bl[id] = clampi(booster_lvl, 1, MetaData.BOOSTER_MAX)
	d["boosters"] = bl
	d["squad"] = []
