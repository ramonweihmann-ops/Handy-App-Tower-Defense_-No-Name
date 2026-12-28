class_name TimeRun
## Monats-Event „Zeitlauf“ (Mockup https://claude.ai/artifact/L3r5UkaJTH8EmTaY3u7Hwq, Fenster 12, vom Nutzer freigegeben am
## 28.12.2026): fünf Strecken aus dem Abenteuer, je zehn Wellen ohne Pause, gewertet wird die Zeit. Gekämpft wird wie im
## Abenteuer in der Bahn. Für alle gelten dieselbe Heldenstufe und dieselben Boni; Basis, Talente und Prime zählen nicht.
## Je Strecke zählt die beste Zeit, die Summe ergibt den Platz. Eine offene Strecke zählt LIMIT, darum steht man schon nach
## der ersten Strecke in der Rangliste. Die läuft gegen alle; bis zum Livegang sind die anderen Computergegner.
## Stand des Spielers: Save.run_state().

const TITLE := "Zeitlauf"
## In Reserve (Nutzer, 28.12.2026): fertig gebaut, aber für Spieler unsichtbar. Startet mit dem finalen Release bei Google;
## dann kommt hier der Release-Tag hinein (Unix-Zeit, 0 Uhr Weltzeit). 0 = nicht geplant. Prüfungen und Bilder setzen den Wert selbst.
static var start := 0
const DAYS := 28
const UNLOCK_LEVEL := 10
const TRIES := 3
const WAVES := 10
## So viele Sekunden zählt eine Strecke höchstens, auch eine noch offene
const LIMIT := 600.0

## level: Boss-Level des Planeten (Gegner, Schlachtfeld, Boss); hp und dmg: Leben und Schaden der Gegner aus dem Labor;
## mean: mittlere Zeit dort
static var STAGES := [
	{"level": 20, "hp": 3.9, "dmg": 11.0, "mean": 283.0},
	{"level": 40, "hp": 6.5, "dmg": 85.0, "mean": 296.0},
	{"level": 70, "hp": 8.5, "dmg": 115.0, "mean": 284.0},
	{"level": 80, "hp": 5.2, "dmg": 14.0, "mean": 279.0},
	{"level": 150, "hp": 8.0, "dmg": 20.0, "mean": 283.0},
]
## Je Welle so viel mehr Leben: Am Anfang steht erst ein Held da, darum beginnt es sanft und zieht kräftig an
const WAVE_GROWTH := 0.16

# --- Für alle gleich ---
const HERO_LEVEL := 20
const BOOSTER_LEVEL := 4
const BOOSTERS: Array[String] = ["luftangriff", "medipack"]
## Schild der Station wie in diesem Abenteuer-Level
const BASE_LEVEL := 30
const BONUS := {"shield": 0.2, "start_ammo": 15, "lever": 1.5, "lever_balls": 2, "count": 1, "rate": 0.12, "crit": 0.08, "cap": 24,
	"xp": 0.0, "gates": ["plus3"], "reload": 0.08, "heal": 0.02, "gold": 0.0, "damage": 0.12, "lucky": 0.08, "ult_rate": 0.08,
	"booster_cd": 0.08, "enemy_slow": 0.0}

# --- Belohnung nach Bereich: bis zu diesem Anteil der Rangliste (Prozent); 100 = alle, die mitgemacht haben ---
const REWARDS := [
	{"top": 1, "badge": true, "items": [{"type": "gems", "amount": 100}, {"type": "gold", "amount": 4500}, {"type": "cards", "amount": 28}]},
	{"top": 5, "badge": true, "items": [{"type": "gems", "amount": 60}, {"type": "gold", "amount": 3000}, {"type": "cards", "amount": 20}]},
	{"top": 10, "badge": false, "items": [{"type": "gems", "amount": 45}, {"type": "gold", "amount": 2200}, {"type": "cards", "amount": 16}]},
	{"top": 25, "badge": false, "items": [{"type": "gems", "amount": 30}, {"type": "gold", "amount": 1500}, {"type": "cards", "amount": 12}]},
	{"top": 50, "badge": false, "items": [{"type": "gems", "amount": 20}, {"type": "gold", "amount": 1000}, {"type": "cards", "amount": 8}]},
	{"top": 100, "badge": false, "items": [{"type": "gems", "amount": 10}, {"type": "gold", "amount": 400}, {"type": "cards", "amount": 3}]},
]

const BOTS := 400
static var _bots := []


static func planned() -> bool:
	return start > 0


static func end() -> int:
	return start + DAYS * 86400


static func running(now: int) -> bool:
	return planned() and now >= start and now < end()


## „Noch 9 Tage“, am letzten Tag in Stunden
static func left_text(now: int) -> String:
	var left := maxi(0, end() - now)
	if left >= 86400:
		return L.t("Noch %d Tage") % ceili(left / 86400.0)
	var hours := maxi(1, ceili(left / 3600.0))
	return L.t("Noch %d Stunden") % hours if hours > 1 else L.t("Noch 1 Stunde")


static func level_of(stage: int) -> int:
	return int(STAGES[stage - 1]["level"])


static func stage_name(stage: int) -> String:
	return Battlefields.planet_name(level_of(stage))


static func boss_name(stage: int) -> String:
	var lvl := level_of(stage)
	return GameData.enemy_name(str(GameData.world_kinds(lvl)[3]), lvl)


static func hp_mult(stage: int, wave: int) -> float:
	return float(STAGES[stage - 1]["hp"]) * (1.0 + WAVE_GROWTH * (wave - 1))


## Gesamtzeit aus den besten Zeiten {"1": Sekunden, …}; offene Strecken zählen LIMIT
static func total(best: Dictionary) -> float:
	var sum := 0.0
	for i in STAGES.size():
		sum += minf(LIMIT, float(best.get(str(i + 1), LIMIT)))
	return sum


## Minuten und Sekunden, auf ganze Sekunden abgerundet
static func time_text(secs: float) -> String:
	return "%d:%02d" % [int(secs) / 60, int(secs) % 60]


# --- Rangliste ------------------------------------------------------------------------------------

## Bester Bereich dieses Platzes (1, 5, 10, 25, 50 oder 100 Prozent). Die Grenze wird aufgerundet, Platz 1 ist immer „Beste 1 %“.
static func top_of(rank: int, count: int) -> int:
	for r in REWARDS:
		if rank <= ceili(count * int(r["top"]) / 100.0):
			return int(r["top"])
	return 100


static func top_text(top: int) -> String:
	return L.t("Beste %d %%") % top if top < 100 else L.t("Dabei")


static func reward(top: int) -> Dictionary:
	for r in REWARDS:
		if int(r["top"]) == top:
			return r
	return REWARDS[-1]


## Das nächste Ziel über diesem Bereich (0 = noch nicht dabei); in „Beste 1 %“ ist es dieser Bereich selbst
static func goal(top: int) -> int:
	for i in REWARDS.size():
		if int(REWARDS[i]["top"]) == top:
			return int(REWARDS[maxi(0, i - 1)]["top"])
	return 50


## Alle, die bis now eine Strecke geschafft haben, die schnellste Gesamtzeit zuerst: {"rank", "name", "hero", "secs", "at", "me"}
## me: {} = der Spieler war noch nicht dabei
static func board(me: Dictionary, now: int) -> Array:
	var rows: Array = [] if me.is_empty() else [me]
	for b in _players():
		var secs := _bot_total(b, now)
		if secs > 0.0:
			rows.append({"name": b["name"], "hero": b["hero"], "secs": secs, "at": start + int(b["from"]), "me": false,
				"done": mini(STAGES.size(), _bot_runs(b, now))})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		# angezeigt werden ganze Sekunden: Bei gleicher Zeit steht oben, wer sie zuerst geschafft hat
		if int(a["secs"]) != int(b["secs"]):
			return int(a["secs"]) < int(b["secs"])
		return int(a["at"]) < int(b["at"]))
	for i in rows.size():
		rows[i]["rank"] = i + 1
	return rows


static func _players() -> Array:
	if not _bots.is_empty():
		return _bots
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261228
	var used := []
	for i in BOTS:
		var name := MpNames.bot_name(rng, used)
		used.append(name)
		var skill := rng.randfn(0.0, 1.0)
		var laps := []
		for st in STAGES:
			laps.append(float(st["mean"]) * clampf(1.0 + 0.09 * skill + rng.randfn(0.0, 0.035), 0.78, 1.45))
		# die meisten steigen früh ein; einige hören nach ein paar Strecken wieder auf
		_bots.append({"name": name, "hero": GameData.HERO_IDS[rng.randi_range(0, GameData.HERO_IDS.size() - 1)], "laps": laps,
			"from": int(DAYS * 86400 * 0.85 * pow(rng.randf(), 2.2)), "pace": rng.randf_range(0.5, 3.0),
			"stop": 99 if rng.randf() < 0.75 else rng.randi_range(1, 4)})
	return _bots


## Gesamtzeit eines Computergegners bis now (0 = noch nicht dabei): erst kommen die Strecken nacheinander dazu, danach wird
## er mit jedem Versuch etwas schneller, aber immer weniger
## So viele Versuche hat der Computergegner bis dahin gespielt; 0 = noch nicht dabei
static func _bot_runs(b: Dictionary, now: int) -> int:
	var days := float(now - start - int(b["from"])) / 86400.0
	return 0 if days < 0.0 else mini(1 + int(days * float(b["pace"])), int(b["stop"]))


static func _bot_total(b: Dictionary, now: int) -> float:
	var runs := _bot_runs(b, now)
	if runs == 0:
		return 0.0
	var sum := 0.0
	for i in STAGES.size():
		var again := maxi(0, runs - 1 - i) / STAGES.size()   # so oft hat er diese Strecke schon wiederholt
		sum += float(b["laps"][i]) * (1.0 + 0.14 / (1.0 + again)) if i < runs else LIMIT
	return sum
