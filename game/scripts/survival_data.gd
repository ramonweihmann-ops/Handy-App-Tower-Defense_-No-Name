class_name SurvivalData
## Modus „Überleben“ (Konzept docs/WETTBEWERB.md, Abschnitt 4; Entscheidungen U1–U8 vom 03.12.2026): ein endloses
## Level auf dem Ringplaneten. Gegner kommen ohne Ende, bis die Station fällt; gewertet wird die Zeit.
## Alle 3 Minuten wird es eine Stufe schwerer, ab Minute 12 beginnt die Endphase, die nur perfekte Läufe überstehen
## (Kommentar des Nutzers vom 02.12.2026: „Die maximale Dauer ist 12 Minuten“).

## Spielbar, sobald dieses Abenteuer-Level gewonnen ist (U2: „Planet 2 und ein Boss geschafft“ = Level 25)
const UNLOCK_LEVEL := 25
## Freie Läufe am Tag, danach kostet ein Lauf Kampfzellen wie ein Mehrspieler-Kampf (E6, U5)
const FREE_RUNS := 2

# --- Ablauf und Schwierigkeit ---------------------------------------------------------

const STAGE_TIME := 180.0
const LAST_STAGE := 4
## Ab hier die Endphase: Gegner aller bisher erreichten Welten gemischt, jede Minute ein Boss und stärker
const END_FROM := 720.0
## Gegnerleben: je Stufe ×1,4, in der Endphase zusätzlich steil wachsend (gleitend). Gemessen am 03.12.2026: mit
## ×1,35 je Minute hielten starke Spieler (Profil „zahlend“) 27 bis 30 Minuten durch; gewollt ist, dass nach etwa
## 12 Minuten Schluss ist und nur Ausnahmeläufe länger schaffen. Mit ×3,4 je Minute (×1,5 alle 20 Sekunden) ist auch
## für sie nach drei bis vier Minuten Endphase Schluss.
const STAGE_HP := 1.4
const END_HP_PER_MIN := 3.4
## In der Endphase schlagen die Gegner auch härter auf das Schild: ×1,8 je Minute (gleitend). Ohne das standen die
## Gegner irgendwann fast unbesiegbar am Schild und machten dort gleichbleibenden Schaden; wie lange man durchhielt,
## hing dann nur an der Stärke des Schilds (gemessen 03.12.2026: mit voller Werkstatt 15 bis über 30 Minuten). Mit
## diesem Anstieg endet jeder Lauf nach 10 bis gut 15 Minuten, mit voller Werkstatt etwa 2 bis 3 Minuten später
## als ohne (Entscheidung des Nutzers vom 03.12.2026, Variante B).
const END_DMG_PER_MIN := 1.8
## Abstimmung (gemessen mit tests/survival_lab.sh): Gegnerleben gegenüber dem Mehrspieler auf derselben Station
static var HP_TUNE := 1.0
## Leben des Bosses gegenüber dem Boss im Abenteuer
static var BOSS_HP := 0.6
## ab Stufe 4 laufen die Gegner so viel schneller
const FAST_FROM_STAGE := 4
const FAST := 1.1
## Gegner gleichzeitig auf der Bahn und Abstand zwischen zwei Gegnern (wie im Mehrspieler)
const ALIVE := [8, 10, 12, 14]
const ALIVE_END := 16
const SPAWN_GAP := 0.34
## Bosse: einer bei 6 Minuten, zwei bei 9 Minuten, danach jede Minute einer
const BOSS_TIMES := [360.0, 540.0, 545.0]
## Ansage vor jeder Stufe (Sekunden vorher)
const WARN_BEFORE := 10.0

# --- Medaillen und Sternensplitter -------------------------------------------------

## Zeitmedaillen (Sekunden), Bild ui/ueberleben/medaille_<n>min.webp
const MEDALS := [180, 360, 540, 720, 900, 1200]
## Sternensplitter je Medaille (in jedem Lauf, in dem man sie erreicht), je überlebter Minute und je Boss (U3)
const MEDAL_SHARDS := [20, 40, 60, 90, 120, 200]
const SHARDS_PER_MIN := 10
const SHARDS_PER_BOSS := 25

# --- Werkstatt (U4): wirkt nur im Modus Überleben ------------------------------------
## Am 03.12.2026 abgeschwächt (Schild 8 → 3 % je Stufe, Plasma 10 → 4, Karten 10 → 5 s, Zweiter Atem 25/40/60 →
## 15/25/35 %, Bossjäger 6 → 4 %): voll ausgebaut hielten durchschnittliche Spieler sonst 16 bis 23 Minuten durch.

const WORKSHOP := [
	{"id": "schild", "name": "Verstärktes Schild", "max": 10, "step": 0.03, "unit": "Schild +%d %%",
		"prices": [100, 150, 200, 250, 300, 350, 400, 450, 500, 550]},
	{"id": "plasma", "name": "Plasma-Vorrat", "max": 10, "step": 4.0, "unit": "Plasma-Vorrat +%d",
		"prices": [80, 120, 160, 200, 240, 280, 320, 360, 400, 440]},
	{"id": "karten", "name": "Schnellere Karten", "max": 5, "step": 5.0, "unit": "Kartenwahl %d s früher",
		"prices": [200, 350, 500, 700, 900]},
	{"id": "atem", "name": "Zweiter Atem", "max": 3, "values": [0.15, 0.25, 0.35], "unit": "Schild einmal zurück auf %d %%",
		"prices": [800, 1800, 3200]},
	{"id": "startkarte", "name": "Startkarte", "max": 3, "step": 1.0, "unit": "Karten zu Beginn: %d",
		"prices": [1000, 2200, 3800]},
	{"id": "bossjaeger", "name": "Bossjäger", "max": 5, "step": 0.04, "unit": "+%d %% Schaden gegen Bosse",
		"prices": [250, 400, 600, 850, 1100]},
]

# --- Rangliste und Wochenbelohnung (U6) -------------------------------------------

## Kommandanten je Gruppe in der Wochenliste (ähnliche Kampfkraft)
const GROUP := 50
## Belohnung am Wochenende nach Platz in der Gruppe: [bis Platz, Edelsteine, Heldenkarten, Sternensplitter]
const WEEK_REWARDS := [[1, 60, 15, 500], [3, 40, 10, 350], [10, 25, 6, 200], [25, 10, 3, 100], [50, 0, 0, 50]]
## Namen der Computergegner in den Listen (wie im Mehrspieler)
const BEST_LIST := 100


static func stage(secs: float) -> int:
	return clampi(int(secs / STAGE_TIME) + 1, 1, LAST_STAGE + 1)


static func in_endphase(secs: float) -> bool:
	return secs >= END_FROM


## Name der Stufe für die Anzeige
static func stage_name(secs: float) -> String:
	return "Endphase" if in_endphase(secs) else L.t("Stufe %d") % stage(secs)


## Sekunden bis zur nächsten Stufe (0 in der Endphase)
static func next_stage_in(secs: float) -> float:
	if in_endphase(secs):
		return 0.0
	return float(stage(secs)) * STAGE_TIME - secs


## Fortschritt in der laufenden Stufe (0..1); in der Endphase der Fortschritt in der laufenden Minute
static func stage_progress(secs: float) -> float:
	if in_endphase(secs):
		return fmod(secs - END_FROM, 60.0) / 60.0
	return fmod(secs, STAGE_TIME) / STAGE_TIME


## Faktor auf den Schaden der Gegner am Schild zur Zeit secs (1 bis zur Endphase)
static func dmg_factor(secs: float) -> float:
	if in_endphase(secs):
		return pow(END_DMG_PER_MIN, (secs - END_FROM) / 60.0)
	return 1.0


## Faktor auf das Gegnerleben zur Zeit secs (ohne Station)
static func hp_factor(secs: float) -> float:
	if in_endphase(secs):
		return pow(STAGE_HP, LAST_STAGE - 1) * pow(END_HP_PER_MIN, (secs - END_FROM) / 60.0)
	return pow(STAGE_HP, stage(secs) - 1)


## Gegnerleben auf der Station level zur Zeit secs (wie MpData.hp_mult, aber nach Stufen statt Wellen)
static func hp_mult(level: int, secs: float) -> float:
	var base := GameData.level_hp(level, false) / float(GameData.BOSS_TUNE.get(level, 1.0))
	return base * MpData.hp_tune(level) * HP_TUNE * hp_factor(secs)


static func alive_target(secs: float) -> int:
	if in_endphase(secs):
		return ALIVE_END
	return int(ALIVE[stage(secs) - 1])


## Wie viele Bosse bis zur Zeit secs gekommen sein sollen
static func bosses_due(secs: float) -> int:
	var n := 0
	for t in BOSS_TIMES:
		if secs >= t:
			n += 1
	if secs >= END_FROM:
		n += 1 + int((secs - END_FROM) / 60.0)
	return n


## Gegnerart: wie im Mehrspieler mit jeder Stufe mehr mittlere und starke Gegner
static func pick_kind(level: int, secs: float, roll: float) -> String:
	return MpData.pick_kind(level, clampi(stage(secs) * 2, 1, MpData.WAVES), roll)


## Station (Gegnerstufe): richtet sich nach dem Fortschritt im Abenteuer
static func station_level(max_level: int) -> int:
	return MpData.station_level(max_level)


## In der Endphase: Gegner einer zufälligen bisher erreichten Welt (gleiche Stärke wie die eigene Station)
static func mix_level(level: int, roll: float) -> int:
	var worlds := GameData.world_of(level) + 1
	var w := clampi(int(roll * worlds), 0, worlds - 1)
	return w * GameData.LEVELS_PER_WORLD + 1 + (level - 1) % GameData.LEVELS_PER_WORLD


# --- Medaillen und Splitter -------------------------------------------------------

## Anzahl der Medaillen, die man mit dieser Zeit erreicht
static func medals_for(secs: float) -> int:
	var n := 0
	for m in MEDALS:
		if secs >= float(m):
			n += 1
	return n


static func medal_minutes(i: int) -> int:
	return int(MEDALS[i]) / 60


## Sternensplitter für einen Lauf: {minutes, bosses, medals, total} (jeweils Splitter)
static func shards(secs: float, bosses: int) -> Dictionary:
	var m := int(secs / 60.0) * SHARDS_PER_MIN
	var b := bosses * SHARDS_PER_BOSS
	var md := 0
	for i in medals_for(secs):
		md += int(MEDAL_SHARDS[i])
	return {"minutes": m, "bosses": b, "medals": md, "total": m + b + md}


# --- Werkstatt -----------------------------------------------------------------------

static func item(id: String) -> Dictionary:
	for it in WORKSHOP:
		if it["id"] == id:
			return it
	return {}


## Wirkung der Werkstatt-Stufe lvl (0 = nichts)
static func effect(id: String, lvl: int) -> float:
	var it := item(id)
	if it.is_empty() or lvl <= 0:
		return 0.0
	lvl = mini(lvl, int(it["max"]))
	if it.has("values"):
		return float(it["values"][lvl - 1])
	return float(it["step"]) * lvl


## Text der Wirkung (für die Werkstatt), z. B. „Schild +24 %“
static func effect_text(id: String, lvl: int) -> String:
	var it := item(id)
	var v := effect(id, lvl)
	if id in ["schild", "atem", "bossjaeger"]:
		v *= 100.0
	return L.f(str(it["unit"]), int(round(v)))


## Preis der nächsten Stufe (-1 = fertig)
static func price(id: String, lvl: int) -> int:
	var it := item(id)
	if it.is_empty() or lvl >= int(it["max"]):
		return -1
	return int(it["prices"][lvl])


static func workshop_total() -> int:
	var n := 0
	for it in WORKSHOP:
		for p in it["prices"]:
			n += int(p)
	return n


# --- Woche ----------------------------------------------------------------------------

## Woche wie beim wöchentlichen Event (Wechsel Montag 0 Uhr UTC)
static func week(now: float) -> int:
	return MetaData.event_week(now)


static func week_left_text(now: float) -> String:
	var end := (float(week(now) + 1) * 604800.0) - 3.0 * 86400.0
	var left := int(end - now)
	var days := left / 86400
	var hours := (left % 86400) / 3600
	if days > 0:
		return L.f("noch %d %s %d Std.", [days, "Tag" if days == 1 else "Tage", hours])
	return L.t("noch %d Std.") % maxi(1, hours)


## Belohnung für einen Platz in der Wochengruppe: [Edelsteine, Heldenkarten, Splitter]
static func week_reward(rank: int) -> Array:
	for r in WEEK_REWARDS:
		if rank <= int(r[0]):
			return [int(r[1]), int(r[2]), int(r[3])]
	return [0, 0, 0]


static func time_text(secs: float) -> String:
	return MpData.time_text(secs)
