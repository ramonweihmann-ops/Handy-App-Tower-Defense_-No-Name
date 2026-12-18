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
##   sparsam      – wie durchschnitt, aber mit den Heldenstufen, die ein Spieler ohne Käufe laut scripts/economy-sim.py
##                  wirklich erreicht (die Heldenkarten bremsen: bei Level 50 etwa Stufe 15 statt 20), 18.12.2026

const PROFILES := ["anfaenger", "durchschnitt", "zahlend", "sparsam"]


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
	if with_base:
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
	if profile == "sparsam":
		hero_lvl = 1 + int(done / 3.4)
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
