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
##                  Heldenstufe und Basislager aus der Tabelle SPARSAM (Level 50: Stufe 14 statt 20, Level 160: 31 statt 60),
##                  sonst wie durchschnitt (18.12.2026, Regel des Nutzers: mindestens 33 % Siege ab Level 31)
##   sparsam2x    – wie sparsam, aber mit dem Vorschlag „doppelte Heldenkarten, ohne Kürzung ab Level 21/51“
##                  (Tabelle SPARSAM_2X, scripts/economy-sim.py --cards-mult 2 --no-card-cut)

const PROFILES := ["anfaenger", "durchschnitt", "zahlend", "sparsam", "sparsam2x"]

## Je Level (Index = Level − 1): [Heldenstufe, Zahl der Gebäude, mittlere Gebäudestufe] vor dem ersten Versuch,
## aus python3 scripts/economy-sim.py --levels 160 --gd-table (Stand 18.12.2026)
const SPARSAM := [
	[1, 5, 1.0], [1, 5, 2.4], [2, 5, 2.8], [2, 6, 3.2], [3, 7, 3.1], [3, 8, 3.2], [3, 8, 3.8], [4, 9, 3.7], [4, 9, 3.9], [5, 9, 3.9],
	[5, 10, 3.6], [5, 10, 3.8], [6, 10, 3.8], [6, 11, 3.7], [6, 11, 3.7], [7, 11, 3.7], [7, 12, 3.8], [8, 12, 3.8], [8, 13, 3.7], [8, 14, 3.6],
	[8, 14, 3.6], [9, 14, 3.6], [9, 14, 3.9], [9, 15, 3.9], [9, 15, 4.1], [10, 15, 4.1], [10, 15, 4.3], [10, 16, 4.2], [10, 17, 4.1], [10, 18, 4.0],
	[10, 19, 3.9], [11, 19, 3.9], [11, 19, 4.1], [11, 20, 4.0], [11, 21, 4.0], [11, 22, 3.9], [11, 22, 4.2], [12, 22, 4.2], [12, 22, 4.4], [12, 23, 4.3],
	[12, 24, 4.2], [12, 25, 4.1], [13, 25, 4.1], [13, 25, 4.3], [13, 26, 4.2], [13, 27, 4.2], [13, 27, 4.4], [14, 27, 4.4], [14, 27, 4.6], [14, 28, 4.6],
	[14, 29, 4.5], [14, 29, 4.8], [15, 29, 4.8], [15, 29, 4.9], [15, 30, 4.8], [15, 30, 5.1], [15, 30, 5.3], [15, 30, 5.5], [15, 30, 5.8], [15, 30, 6.0],
	[16, 30, 6.0], [16, 30, 6.2], [16, 30, 6.4], [16, 30, 6.6], [16, 30, 6.8], [16, 30, 7.0], [17, 30, 7.0], [17, 30, 7.2], [17, 30, 7.4], [17, 30, 7.5],
	[17, 30, 7.7], [17, 30, 7.9], [18, 30, 7.9], [18, 30, 8.1], [18, 30, 8.3], [18, 30, 8.4], [18, 30, 8.6], [18, 30, 8.8], [18, 30, 8.9], [19, 30, 8.9],
	[19, 30, 9.1], [19, 30, 9.3], [19, 30, 9.4], [19, 30, 9.6], [19, 30, 9.7], [20, 30, 9.7], [20, 30, 9.9], [20, 30, 10.0], [20, 30, 10.2], [20, 30, 10.3],
	[21, 30, 10.3], [21, 30, 10.5], [21, 30, 10.6], [21, 30, 10.8], [21, 30, 10.9], [21, 30, 11.0], [22, 30, 11.0], [22, 30, 11.2], [22, 30, 11.3], [22, 30, 11.4],
	[22, 30, 11.6], [22, 30, 11.7], [23, 30, 11.7], [23, 30, 11.8], [23, 30, 11.9], [23, 30, 12.1], [23, 30, 12.2], [23, 30, 12.3], [24, 30, 12.3], [24, 30, 12.4],
	[24, 30, 12.5], [24, 30, 12.7], [24, 30, 12.8], [24, 30, 12.9], [24, 30, 13.0], [25, 30, 13.0], [25, 30, 13.1], [25, 30, 13.2], [25, 30, 13.3], [25, 30, 13.4],
	[25, 30, 13.5], [26, 30, 13.5], [26, 30, 13.6], [26, 30, 13.7], [26, 30, 13.8], [26, 30, 13.9], [26, 30, 14.0], [26, 30, 14.1], [27, 30, 14.1], [27, 30, 14.1],
	[27, 30, 14.2], [27, 30, 14.3], [27, 30, 14.4], [27, 30, 14.5], [27, 30, 14.6], [28, 30, 14.6], [28, 30, 14.7], [28, 30, 14.8], [28, 30, 14.8], [28, 30, 14.9],
	[28, 30, 15.0], [28, 30, 15.1], [29, 30, 15.1], [29, 30, 15.2], [29, 30, 15.2], [29, 30, 15.3], [29, 30, 15.4], [29, 30, 15.5], [29, 30, 15.6], [29, 30, 15.7],
	[30, 30, 15.7], [30, 30, 15.7], [30, 30, 15.8], [30, 30, 15.9], [30, 30, 15.9], [30, 30, 16.0], [30, 30, 16.1], [31, 30, 16.1], [31, 30, 16.1], [31, 30, 16.2],
]

## Dasselbe mit dem Vorschlag: python3 scripts/economy-sim.py --levels 160 --gd-table --cards-mult 2 --no-card-cut
const SPARSAM_2X := [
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
static func apply(save: Node, profile: String, level: int) -> void:
	var with_base := profile.ends_with("+basis")
	profile = profile.trim_suffix("+basis")
	_apply(save, profile, level)
	var done := level - 1
	var b := {}
	if profile.begins_with("sparsam"):
		# Basislager wie in der Simulation: die ersten Gebäude, alle auf der mittleren Stufe (Kommandozentrale nicht darunter)
		var row: Array = (SPARSAM_2X if profile == "sparsam2x" else SPARSAM)[clampi(done, 0, SPARSAM.size() - 1)]
		var lvl := clampi(int(round(float(row[2]))), 1, BaseData.MAX_LEVEL)
		for i in int(row[1]):
			var id: String = BaseData.BUILDINGS[i]["id"]
			b[id] = {"level": lvl, "stock": 0.0, "time": 0}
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
		var row: Array = (SPARSAM_2X if profile == "sparsam2x" else SPARSAM)[clampi(done, 0, SPARSAM.size() - 1)]
		hero_lvl = int(row[0])
	if profile == "zahlend":
		hero_lvl += 4
		booster_lvl += 1
		d["unlocked"] = GameData.HERO_IDS.duplicate()
		d["prime"] = true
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
