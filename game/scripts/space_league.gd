class_name SpaceLeague
## Kometen-Liga der Weltraumschlacht als Saison (Mockup https://claude.ai/artifact/L3r5UkaJTH8EmTaY3u7Hwq, Fenster 1–9,
## vom Nutzer freigegeben am 27.12.2026): alle vier Wochen ein Finale mit Belohnung, danach starten alle bei null.
## Die Rangliste läuft gegen alle Kommandanten; gezeigt wird die eigene Liga. Bis zum Livegang sind die anderen
## Computergegner, die über die Saison ohne Zutun wachsen; danach kommen die Plätze vom Server.
## Grenzen der Ligen und Kometen je Sieg stehen in SpaceData, der Stand des Spielers in Save.space().

const DAYS := 28
const SECS := DAYS * 86400
## Beginn von Saison 1: Montag, 28.12.2026, 0 Uhr (Weltzeit). Alles davor zählt schon zu Saison 1.
const START := 1798416000
## Kometen, die eine Niederlage je Liga kostet (Bronze bis Gold: SpaceData.comets_for, dort bringt sie sogar etwas)
const LOSS := {3: 0, 4: 15, 5: 25, 6: 35}
## In der Legende kostet sie je LEGEND_STEP Kometen über der Grenze noch LEGEND_MORE mehr
const LEGEND_STEP := 300
const LEGEND_MORE := 10
const LEGEND := 6

const BOTS := 400
## Endstände der Computergegner: [Anteil, Kometen am Ende der Saison], dazwischen gerade Linien
const SPREAD := [[0.0, 20], [0.25, 200], [0.5, 500], [0.72, 900], [0.86, 1400], [0.94, 2000], [0.985, 2800], [1.0, 3500]]

static var _bots := []
static var _bots_of := -1


static func season(now: int) -> int:
	return maxi(1, floori(float(now - START) / SECS) + 1)


static func ends(n: int) -> int:
	return START + n * SECS


## „Finale in 12 Tagen“, am letzten Tag in Stunden
static func left_text(now: int) -> String:
	var left := clampi(ends(season(now)) - now, 0, SECS)
	if left >= 86400:
		var days := ceili(left / 86400.0)
		return L.t("Finale in %d Tagen") % days
	var hours := maxi(1, ceili(left / 3600.0))
	return L.t("Finale in %d Stunden") % hours if hours > 1 else L.t("Finale in 1 Stunde")


## So viele Kometen kostet eine Niederlage bei diesem Stand; −1 = hier gelten noch die leichten Regeln (bis Gold)
static func loss(comets: int) -> int:
	var lg := SpaceData.league(comets)
	if not LOSS.has(lg):
		return -1
	var n := int(LOSS[lg])
	if lg == LEGEND:
		n += (comets - int(SpaceData.LEAGUES[LEGEND]["from"])) / LEGEND_STEP * LEGEND_MORE
	return n


## Zählt diese Stufe bei diesem Stand noch? Wenn nicht, bringt sie nichts und kostet nichts.
static func counts(tier: String, comets: int) -> bool:
	return comets < int(SpaceData.TIER[tier]["cap"])


## Besserer Sieg: erst die höhere Schwierigkeit, dann die kürzere Zeit. Ein Sieg ist {"tier": 0–2, "secs"}, {} = keiner.
static func better(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return b.is_empty() and not a.is_empty()
	if int(a["tier"]) != int(b["tier"]):
		return int(a["tier"]) > int(b["tier"])
	return float(a["secs"]) < float(b["secs"])


static func win_text(win: Dictionary) -> String:
	if win.is_empty():
		return L.t("Noch kein Sieg")
	return L.t("Bester Sieg: %s · %s") % [L.t(SpaceData.TIER[SpaceData.TIERS[int(win["tier"])]]["name"]), SpaceData.time_text(float(win["secs"]))]


## Reihenfolge: Kometen, dann der bessere Sieg der Saison, dann wer den Stand zuerst erreicht hat
static func _before(a: Dictionary, b: Dictionary) -> bool:
	if int(a["comets"]) != int(b["comets"]):
		return int(a["comets"]) > int(b["comets"])
	if better(a["win"], b["win"]):
		return true
	if better(b["win"], a["win"]):
		return false
	if int(a["at"]) != int(b["at"]):
		return int(a["at"]) < int(b["at"])
	return bool(a["me"]) and not bool(b["me"])


## Rangliste der eigenen Liga zum Zeitpunkt now, bester zuerst: {"rank", "name", "hero", "comets", "win", "at", "me"}
static func board(me: Dictionary, now: int) -> Array:
	var n := season(now)
	var lg := SpaceData.league(int(me["comets"]))
	var p := clampf(float(now - (ends(n) - SECS)) / SECS, 0.02, 1.0)
	var rows: Array = [me]
	for b in _players(n):
		# schneller Anfang, danach langsamer, jeder in seinem Takt: so sind auch in den ersten Tagen alle Ligen besetzt
		var c := int(float(b["final"]) * pow(p, 0.45 + 0.45 * float(b["pace"])) / 5.0) * 5
		if c > 0 and SpaceData.league(c) == lg:
			rows.append({"name": b["name"], "hero": b["hero"], "comets": c, "win": _bot_win(b, c), "at": now - int(72000.0 * float(b["pace"])), "me": false})
	rows.sort_custom(_before)
	for i in rows.size():
		rows[i]["rank"] = i + 1
	return rows


## Zeilen für den Bildschirm: höchstens want, immer mit dem Spieler. Steht er weiter unten, dann die zwei Besten, eine
## Lücke ({}) und die Plätze um ihn herum.
static func window(rows: Array, want := 6) -> Array:
	var at := 0
	for i in rows.size():
		if rows[i]["me"]:
			at = i
	if rows.size() <= want or at < want - 1:
		return rows.slice(0, want)
	var from := mini(at - 1, rows.size() - (want - 3))
	return rows.slice(0, 2) + [{}] + rows.slice(from, from + want - 3)


static func _players(n: int) -> Array:
	if _bots_of == n:
		return _bots
	var rng := RandomNumberGenerator.new()
	rng.seed = n * 7919 + 17
	var used := []
	var out := []
	for i in BOTS:
		var name := MpNames.bot_name(rng, used)
		used.append(name)
		var u := rng.randf()
		var final := 0.0
		for k in SPREAD.size() - 1:
			if u >= float(SPREAD[k][0]):
				final = remap(u, SPREAD[k][0], SPREAD[k + 1][0], SPREAD[k][1], SPREAD[k + 1][1])
		out.append({"name": name, "hero": SpaceData.HERO_ORDER[rng.randi_range(0, SpaceData.HERO_ORDER.size() - 1)], "final": final,
			"brave": rng.randf(), "pace": rng.randf(), "secs": 252.0 + 46.0 * pow(rng.randf(), 0.8)})
	_bots = out
	_bots_of = n
	return out


## Bester Sieg eines Computergegners, passend zu seinem Stand: Einfach zählt nur bis 500, Mittel nur bis 1.400 Kometen
static func _bot_win(b: Dictionary, comets: int) -> Dictionary:
	var tier := 0 if comets <= 500 else (1 if comets <= 1400 else 2)
	if tier < 2 and comets >= 60 and float(b["brave"]) > 0.6:
		tier += 1
	return {} if comets < 20 else {"tier": tier, "secs": float(b["secs"])}


## Belohnung im Finale: dieselbe Truhe wie die Saison im Mehrspieler, nach der höchsten Liga der Saison
static func chest(league: int) -> Array:
	return MetaData.MP_SEASON_CHEST[clampi(league, 0, MetaData.MP_SEASON_CHEST.size() - 1)]
