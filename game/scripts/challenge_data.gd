class_name ChallengeData
## Modus „Challenge“ (docs/KONZEPT_CHALLENGE.md, Mockup freigegeben am 22.12.2026): drei Kisten je Planet. Jede Kiste
## ist ein Kampf im Boss-Level des Planeten mit eigener Wellenzahl und eigenem Gegnerleben.
## Vorgabe des Nutzers (22.12.2026), gemessen mit Helden, die gerade auf diesem Planeten sind:
##   einfach  – gut schaffbar, auch ohne Käufe
##   mittel   – ohne Käufe beim zweiten oder dritten Versuch
##   schwer   – schwerer als der Boss des Planeten im Abenteuer; auch Bezahler gewinnen höchstens 40–50 %
## Die Gegner richten sich nur nach dem Planeten: Wer mit starken Helden zurückkommt, schafft auch „schwer“.

const EASY := 1
const MEDIUM := 2
const HARD := 3
const PLANETS := 16
const NAMES := {EASY: "einfach", MEDIUM: "mittel", HARD: "schwer"}
const WAVES := {EASY: 6, MEDIUM: 7, HARD: 8}
## Talentsterne je Kiste (Entscheidung des Nutzers vom 22.12.2026)
const STARS := {EASY: 3, MEDIUM: 6, HARD: 9}
## Gegnerleben im Verhältnis zum Boss-Level des Planeten im Abenteuer
static var HP := {EASY: 1.0, MEDIUM: 1.25, HARD: 1.6}
## Feinabstimmung je Planet (1–16) und Kiste aus dem Balance-Labor (23.12.2026, mittel und schwer am 27.12.2026
## nachgestellt, docs/KONZEPT_CHALLENGE.md Abschnitt 3): {Planet: {Kiste: Faktor}}
static var TUNE := {
	1: {EASY: 1.92, MEDIUM: 2.35, HARD: 3.51},
	2: {EASY: 1.47, MEDIUM: 1.49, HARD: 1.86},
	3: {EASY: 1.01, MEDIUM: 1.2, HARD: 1.31},
	4: {EASY: 0.68, MEDIUM: 0.96, HARD: 0.96},
	5: {EASY: 0.66, MEDIUM: 0.75, HARD: 1.29},
	6: {EASY: 0.72, MEDIUM: 0.81, HARD: 0.91},
	7: {EASY: 0.66, MEDIUM: 0.9, HARD: 1.04},
	8: {EASY: 0.7, MEDIUM: 0.81, HARD: 1.07},
	9: {EASY: 0.63, MEDIUM: 0.7, HARD: 1.47},
	10: {EASY: 0.62, MEDIUM: 0.67, HARD: 0.89},
	11: {EASY: 0.62, MEDIUM: 0.58, HARD: 1.12},
	12: {EASY: 0.78, MEDIUM: 0.89, HARD: 1.37},
	13: {EASY: 0.58, MEDIUM: 0.8, HARD: 1.49},
	14: {EASY: 0.54, MEDIUM: 0.72, HARD: 1.35},
	15: {EASY: 0.69, MEDIUM: 0.77, HARD: 2.23},
	16: {EASY: 0.64, MEDIUM: 0.81, HARD: 1.22},
}


## Boss-Level im Abenteuer, auf dem die Kisten dieses Planeten (1–16) beruhen
static func level_of(planet: int) -> int:
	return planet * GameData.LEVELS_PER_WORLD * 2


static func planet_of(level: int) -> int:
	return int((level - 1) / float(GameData.LEVELS_PER_WORLD * 2)) + 1


static func hp(planet: int, tier: int) -> float:
	return float(HP[tier]) * float((TUNE.get(planet, {}) as Dictionary).get(tier, 1.0))


## Name des Bosses am Ende (Kisten eines Planeten haben alle denselben)
static func boss_name(planet: int) -> String:
	var lvl := level_of(planet)
	return GameData.enemy_name(str(GameData.world_kinds(lvl)[3]), lvl)


static func planet_name(planet: int) -> String:
	return Battlefields.planet_name(level_of(planet))


## Inhalt der Kiste, einmalig beim ersten Sieg: [[Art wie in Save.add bzw. „parts“, Menge], …]
static func rewards(planet: int, tier: int) -> Array:
	var lvl := level_of(planet)
	var out: Array = [["stars", int(STARS[tier])], ["gold", MetaData.win_gold(lvl) * [2, 3, 5][tier - 1]],
		["cards", MetaData.win_cards(lvl) * tier]]
	if tier == MEDIUM:
		out.append(["parts", 10])
	elif tier == HARD:
		out.append(["gems", 25])
	return out
