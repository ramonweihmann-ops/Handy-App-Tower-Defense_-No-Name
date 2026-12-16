class_name MonsterTraits
## Eigenschaften der Monster je Welt (Monster-Baukasten, docs/MONSTER_BAUKASTEN.md, vom Nutzer im Mockup
## abgestimmt am 16.12.2026). Die Grundwerte (Leben, Tempo, Schaden) bleiben die der Gegnerart; hier steht nur,
## was ein Monster in dieser Welt zusätzlich kann. Gilt im Abenteuer (Modus „level“).
##
## Rollen:   explodierer, traeger, wueterich, schwarm, schuetze, brueter
## Schaden:  nah (normal), frost (Helden schießen langsamer), feuer (Mauer brennt), explo (ein großer Treffer)
## Leben:    ruestung (dauerhaft weniger Schaden), schale (eigener blauer Balken, bricht einmal),
##           wiederkehr (steht einmal mit halbem Leben wieder auf), flug (schwebt über Bodenflächen)

## Welt (0 = Welt 1) → Stärke → Eigenschaften. „every“ = nur jedes n-te Monster dieser Art bekommt die Rolle.
const WORLD := {
	# Welt 1 · Schleim-Welt: Monster wie bisher, nur der Boss bekommt Fähigkeiten
	0: {},
	# Welt 2 · Zombie-Kolonie
	1: {
		"leicht": {"role": "explodierer", "dmg": "explo", "every": 3},
		"mittel": {"role": "traeger", "carry": "krabbler"},
		"stark": {"role": "wueterich"},
	},
	# Welt 3 · Frostmond
	2: {
		"leicht": {"role": "schwarm"},
		"mittel": {"role": "schuetze", "dmg": "frost", "life": "flug"},
		"stark": {"life": "schale"},
	},
	# Welt 4 · Lava-Kolonie
	3: {
		"leicht": {"role": "explodierer", "dmg": "feuer"},
		"mittel": {"role": "brueter", "dmg": "feuer", "brood": "krabbler"},
		"stark": {"life": "wiederkehr"},
	},
}

## Boss-Fähigkeiten je Welt: Haupt-Fähigkeit und Wutphase (ab halbem Leben). Name = Anzeige über dem Boss.
const BOSS := {
	0: {"main": ["schleimteilung", "Schleimteilung"], "wut": ["brut", "Brut"]},
	1: {"main": ["stampfer", "Stampfer"], "wut": ["zombiewelle", "Zombiewelle"]},
	2: {"main": ["eisatem", "Eisatem"], "wut": ["schneesturm", "Schneesturm"]},
	3: {"main": ["lavabrocken", "Lavabrocken"], "wut": ["magmapanzer", "Magmapanzer"]},
}

## Schwarm: so viele kommen zusammen, jedes mit diesem Anteil an Leben und Schaden
const SWARM_N := 3
const SWARM_SHARE := 0.4
## Schütze: bleibt so weit vor der Mauer stehen (Meter) und schießt in diesem Takt (Sekunden)
## Schütze bleibt stehen, sobald er so weit vor der Mauer ist (Anteil der Bahnlänge)
const SHOOT_SHARE := 0.5
const SHOOT_EVERY := 1.6
## Frost-Treffer: ein Held schießt so viel langsamer, so lange
const FROST_SLOW := 0.15
const FROST_T := 2.0
## Explodierer: Treffer an der Mauer (Sekunden seines Schadens) und Umkreis der Explosion, wenn er vorher fällt
const BLAST_WALL_SECS := 3.0
const BLAST_R := 1.9
const BLAST_SHARE := 1.5
## Feuer: Brand an der Mauer (Anteil des Schadens pro Sekunde, Dauer)
const BURN_SHARE := 0.35
const BURN_T := 4.0
## Schale: Anteil des Lebens als eigener Balken
const SHELL_SHARE := 0.5
## Wiederkehr: Dauer der Steinstarre, Leben danach
const REVIVE_T := 2.0
const REVIVE_HP := 0.5
## Brüter: Leben der Brut im Verhältnis zum normalen Monster
const BROOD_HP := 0.5
## Wüterich: Tempo unter halbem Leben
const RAGE_SPEED := 2.0


## Zähler für Tests und das Balance-Labor: wie oft eine Eigenschaft oder Fähigkeit im Kampf vorkam
static var seen := {}


static func note(key: String) -> void:
	seen[key] = int(seen.get(key, 0)) + 1


static func for_enemy(level: int, kind: String) -> Dictionary:
	var w := GameData.world_of(level)
	var tier: String = GameData.ENEMIES[kind]["tier"]
	if tier == "boss" or not GameData.world_kinds(level).has(kind):
		return {}
	return WORLD.get(w, {}).get(tier, {})


static func boss_skills(level: int) -> Dictionary:
	return BOSS.get(GameData.world_of(level), {})
