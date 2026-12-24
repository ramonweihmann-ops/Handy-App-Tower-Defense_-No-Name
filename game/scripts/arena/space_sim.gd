class_name SpaceSim
extends RefCounted
## Ablauf eines Laufs in der Weltraumschlacht, ohne Anzeige: Helden, Monster, Schüsse, Kristalle, Karten, Boss.
## Feldeinheiten: der Heldenstart ist (0, 0), Wege nach oben und unten sind um SpaceData.TILT verkürzt.
## Die Anzeige (SpaceField) liest nur; SpaceBattle ruft step() auf und beantwortet cards_due und hero_due.

signal cards_due
signal hero_due
signal boss_came
signal ended(won: bool)
signal sound(name: String)

const TILT := SpaceData.TILT
const MAX_GEMS := 130
const MAX_FX := 160
const MAX_NUMS := 26


class Pal:
	var id := ""
	var pos := Vector2.ZERO
	## Weg seit dem letzten Bild und Richtung zum Ziel (für die Laufbewegung, SpaceFigures)
	var moved := Vector2.ZERO
	var look := Vector2.ZERO
	var walks := false
	var cd := 0.3
	var shots := 0
	var aim := 0.0
	var flash := 0.0
	var ult_cd := 0.0
	var ult_t := 0.0
	var lv := {"dmg": 0, "rate": 0, "crit": 0, "s1": 0, "s2": 0, "ult": 0}


class Mob:
	var kind := ""
	var pos := Vector2.ZERO
	var push := Vector2.ZERO
	var hp := 1.0
	var max_hp := 1.0
	var v := 50.0
	var r := 17.0
	var px := 58.0
	var ep := 1
	var dmg := 5.0
	var stride := 46.0
	var beat := 0.0
	var color := Color.WHITE
	var air := false
	var boss := false
	var dead := false
	## Blickrichtung (0 = zum Betrachter, positiv nach links) und Stelle in der Laufbewegung (1 = eine Runde)
	var face := 0.0
	var frame := 0.0
	var moved := Vector2.ZERO
	var hit := 0.0
	var grow := 0.0
	## Weg durch das Tor: Ziel hinter dem Rand; solange gilt die Laufgrenze nicht
	var enter := false
	var enter_to := Vector2.ZERO
	var enter_t := 0.0
	# nur Boss
	var act := 2.6
	var act_nr := 0
	var rush_t := 0.0
	var rush := Vector2.ZERO


class Shot:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var dmg := 0.0
	var by: Pal
	var life := 0.62
	var pierce := 0
	var color := Color.WHITE
	var len := 16.0
	var evil := false
	var rocket := false
	var target: Mob
	var blast := 0.0
	var split := 0
	var seen: Array[Mob] = []


class Gem:
	var pos := Vector2.ZERO
	var ep := 1
	var t := 0.0
	var phase := 0.0
	var pulled := false


class Spark:
	var kind := "dot"   # dot, ring, bolt
	var pos := Vector2.ZERO
	var to := Vector2.ZERO
	var vel := Vector2.ZERO
	var r := 4.0
	var color := Color.WHITE
	var t := 0.0
	var dur := 0.4
	var seed := 0


class Num:
	var pos := Vector2.ZERO
	var val := 0
	var crit := false
	var t := 0.0


class Warn:
	var lane := false
	var pos := Vector2.ZERO
	var angle := 0.0
	var size := 56.0
	var length := 420.0
	var t := 0.0
	var dur := 1.0


var arena := "neon"
var tier := "mittel"
var d: Dictionary
var rng := RandomNumberGenerator.new()
var t := 0.0
var real := 0.0
var level := 1
var ep := 0.0
var hp := SpaceData.HERO_HP
var max_hp := SpaceData.HERO_HP
var kills := 0
var team: Array[Pal] = []
var mobs: Array[Mob] = []
var shots: Array[Shot] = []
var gems: Array[Gem] = []
var fx: Array[Spark] = []
var nums: Array[Num] = []
var warns: Array[Warn] = []
var boss: Mob
var boss_time := 0.0
var move := {"flink": 0, "magnet": 0}
## Leuchten der acht Tore (0–1), wenn ein Monster hereinkommt
var glow := PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0])
var over := false
var won := false
## Lenkung −1..1, gesetzt von der Anzeige
var steer := Vector2.ZERO
var red := 0.0
var shake := 0.0
## Automatik: steuert und wählt selbst (Vorschau im Startbildschirm, Messungen)
var auto := false
var lag := 0.0
var _think := 0.0
## Vorschau: läuft endlos, niemand stirbt, kein Boss
var demo := false
var _hit_pause := 0.0
var _spawn := 0.6
var _joined := 0
var _trail: Array[Vector2] = []
var _edge := PackedFloat32Array()
var _gates: Array = []
var _bot := Vector2.ZERO
var _in_view := Vector2(300, 620)


func _init(hero: String, tier_: String, arena_: String, seed_ := 0) -> void:
	tier = tier_
	arena = arena_
	d = (SpaceData.TIER[tier] as Dictionary).duplicate()
	if seed_ != 0:
		rng.seed = seed_
	else:
		rng.randomize()
	_edge = edge_table()
	for g in SpaceData.geo()["arenen"][arena]["tore"]:
		_gates.append([Vector2(g[0][0], g[0][1]) * SpaceData.SCALE, Vector2(g[1][0], g[1][1]) * SpaceData.SCALE])
	_add_pal(hero, Vector2.ZERO)


## Ein paar Schleimlinge stehen schon da, damit sofort etwas los ist
func open_with_mobs() -> void:
	for i in 7:
		var a := i * TAU / 7.0 + rng.randf_range(-0.2, 0.2)
		_mob("schleim", Vector2(cos(a), sin(a) * TILT) * 330.0)


# --- Laufgrenze ---------------------------------------------------------------------------------

static var _edge_cache := PackedFloat32Array()


## Laufgrenze je Winkelgrad als Anteil der Ellipse
static func edge_table() -> PackedFloat32Array:
	if not _edge_cache.is_empty():
		return _edge_cache
	var pts: Array = []
	for p in SpaceData.geo()["grenze"]:
		var u := float(p[0]) / 632.0
		var v := float(p[1]) / 345.0
		pts.append(Vector2(atan2(v, u), Vector2(u, v).length()))
	pts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	var out := PackedFloat32Array()
	for i in 360:
		var w := -PI + i * TAU / 360.0
		var j := 0
		while j < pts.size() and pts[j].x < w:
			j += 1
		var b: Vector2 = pts[j % pts.size()]
		var a: Vector2 = pts[(j + pts.size() - 1) % pts.size()]
		var span := fposmod(b.x - a.x, TAU)
		out.append(lerpf(a.y, b.y, clampf(fposmod(w - a.x, TAU) / maxf(span, 0.0001), 0.0, 1.0)))
	_edge_cache = out
	return out


## 1 = genau auf der Laufgrenze, darüber draußen
func edge(p: Vector2) -> float:
	var q := Vector2(p.x / (632.0 * SpaceData.SCALE), p.y / (345.0 * SpaceData.SCALE))
	return q.length() / _edge[posmod(roundi((q.angle() + PI) / TAU * 360.0), 360)]


# --- Hilfen -------------------------------------------------------------------------------------

func chief() -> Pal:
	return team[0]


## Halbe Größe des sichtbaren Ausschnitts (für Gewittersturm: „alle Monster auf dem Bildschirm“)
func set_view(half: Vector2) -> void:
	_in_view = half


## Mitte eines Tors, dort leuchtet es, wenn Monster hereinkommen
func gate(i: int) -> Vector2:
	return (_gates[i][0] as Vector2).lerp(_gates[i][1], 0.4)


## Blickrichtung für einen Weg auf dem Bildschirm (0 = zum Betrachter, PI = weg, positiv = nach links)
static func facing(v: Vector2) -> float:
	return atan2(-v.x, v.y / SpaceData.LOOK)


func _add_pal(id: String, at: Vector2) -> void:
	var h := Pal.new()
	h.id = id
	h.pos = at
	team.append(h)


func ring(at: Vector2, r: float, color: Color, dur := 0.45) -> void:
	var f := Spark.new()
	f.kind = "ring"
	f.pos = at
	f.r = r
	f.color = color
	f.dur = dur
	fx.append(f)


func _puff(at: Vector2, color: Color, n := 7) -> void:
	if fx.size() >= MAX_FX:
		return
	for i in n:
		var a := rng.randf() * TAU
		var v := rng.randf_range(40, 130)
		var f := Spark.new()
		f.pos = at - Vector2(0, 12)
		f.vel = Vector2(cos(a) * v, sin(a) * v * TILT - 40.0)
		f.color = color
		f.dur = rng.randf_range(0.3, 0.55)
		f.r = rng.randf_range(3.0, 6.5)
		fx.append(f)


func _bolt(from: Vector2, to: Vector2, color: Color, dur: float) -> void:
	var f := Spark.new()
	f.kind = "bolt"
	f.pos = from
	f.to = to
	f.color = color
	f.dur = dur
	f.seed = rng.randi() % 997
	fx.append(f)


## Die n nächsten Monster im Umkreis r
func _near(at: Vector2, r: float, n := 1, without: Array[Mob] = []) -> Array[Mob]:
	var out: Array[Mob] = []
	var far := PackedFloat32Array()
	var rr := r * r
	for m in mobs:
		if m.dead or m.grow < 0.3 or absf(m.pos.x - at.x) > r:
			continue
		var dy := (m.pos.y - at.y) / TILT
		var dx := m.pos.x - at.x
		var q := dx * dx + dy * dy
		if q >= rr or (out.size() == n and q >= far[n - 1]) or without.has(m):
			continue
		var i := out.size()
		while i > 0 and far[i - 1] > q:
			i -= 1
		out.insert(i, m)
		far.insert(i, q)
		if out.size() > n:
			out.resize(n)
			far.resize(n)
	return out


# --- Karten -------------------------------------------------------------------------------------

## Drei zufällige Karten: {hero, key, lvl, cat}; hero leer = für die ganze Gruppe
func roll_cards() -> Array:
	var pool: Array = []
	for h in team:
		var own: Dictionary = SpaceData.HEROES[h.id]["cards"]
		for k in SpaceData.COMMON:
			if int(h.lv[k]) < int(SpaceData.COMMON[k][1]):
				pool.append([1.0, {"hero": h.id, "key": k, "lvl": int(h.lv[k]), "cat": "waffe"}])
		for k in own:
			if int(h.lv[k]) < int(own[k][1]):
				var w := (0.6 if int(h.lv[k]) > 0 else 1.5) if k == "ult" else 1.4
				pool.append([w, {"hero": h.id, "key": k, "lvl": int(h.lv[k]), "cat": "super" if k == "ult" else "waffe"}])
	for k in SpaceData.MOVE:
		if hp < max_hp * 0.7 if k == "heil" else int(move[k]) < int(SpaceData.MOVE[k][1]):
			pool.append([0.75, {"hero": "", "key": k, "lvl": 0 if k == "heil" else int(move[k]), "cat": "lauf"}])
	var out: Array = []
	while out.size() < 3 and not pool.is_empty():
		var sum := 0.0
		for p in pool:
			sum += float(p[0])
		var z := rng.randf() * sum
		var i := 0
		while i < pool.size() - 1:
			z -= float(pool[i][0])
			if z <= 0.0:
				break
			i += 1
		out.append(pool[i][1])
		pool.remove_at(i)
	return out


func take_card(c: Dictionary) -> void:
	var key := str(c["key"])
	if key == "heil":
		hp = minf(max_hp, hp + max_hp * 0.5)
	elif str(c["hero"]) != "":
		for h in team:
			if h.id == str(c["hero"]):
				h.lv[key] = int(h.lv[key]) + 1
				if key == "ult" and int(h.lv[key]) == 1:
					h.ult_cd = 0.0
	else:
		move[key] = int(move[key]) + 1


## Helden, die noch dazukommen können
func join_options() -> Array:
	var out: Array = []
	for id in SpaceData.HERO_ORDER:
		var there := false
		for h in team:
			there = there or h.id == id
		if not there:
			out.append(id)
	return out


func join(id: String) -> void:
	var c := chief()
	hp = minf(max_hp, hp + SpaceData.HEAL_JOIN)
	_add_pal(id, c.pos + Vector2(-30, 20))
	ring(c.pos, 120, SpaceData.HEROES[id]["color"])
	for m in mobs:
		if not m.boss:
			_shove(m, c.pos, 120)


## Zeit, die beim Dazuholen angezeigt wird
func join_time() -> float:
	return float(SpaceData.JOIN[clampi(_joined - 1, 0, SpaceData.JOIN.size() - 1)])


# --- Treffer ------------------------------------------------------------------------------------

func _shove(m: Mob, from: Vector2, force: float) -> void:
	m.push += (m.pos - from).normalized() * force


func _hurt(m: Mob, dmg: float, by: Pal, force := 26.0) -> void:
	if m.dead:
		return
	var crit := rng.randf() < int(by.lv["crit"]) * 0.1
	if crit:
		dmg *= 2.0
	m.hp -= dmg
	m.hit = 0.09
	if not m.boss:
		_shove(m, by.pos, force * 0.3 if m.kind == "brecher" else force)
	if nums.size() < MAX_NUMS:
		var n := Num.new()
		n.pos = m.pos + Vector2(rng.randf_range(-8, 8), -(90.0 if m.boss else m.px * 0.55))
		n.val = roundi(dmg)
		n.crit = crit
		nums.append(n)
	if m.hp > 0.0:
		return
	m.dead = true
	kills += 1
	_puff(m.pos, m.color, 40 if m.boss else 7)
	sound.emit("boom" if m.boss else "pop")
	if m.boss:
		_end(true)
	else:
		_drop(m.pos, m.ep)


func _drop(at: Vector2, amount: int) -> void:
	if gems.size() >= MAX_GEMS:
		gems[0].ep += amount
		return
	var g := Gem.new()
	g.pos = at / maxf(1.0, edge(at) / 0.96)   # immer erreichbar, auch wenn das Monster im Tor stand
	g.ep = amount
	g.phase = rng.randf() * 9.0
	gems.append(g)


func power(h: Pal) -> float:
	return float(SpaceData.HEROES[h.id]["dmg"]) * (1.0 + int(h.lv["dmg"]) * 0.2)


func _blast(at: Vector2, r: float, dmg: float, by: Pal, color: Color) -> void:
	ring(at, r, color, 0.35)
	_puff(at, color, 6)
	sound.emit("boom")
	for m in mobs:
		if m.dead or absf(m.pos.x - at.x) > r + m.r:
			continue
		var q := Vector2(m.pos.x - at.x, (m.pos.y - at.y) / TILT)
		if q.length_squared() < (r + m.r) * (r + m.r):
			_hurt(m, dmg, by, 60)


func _shot(h: Pal, a: float) -> Shot:
	var k := Shot.new()
	k.pos = h.pos + Vector2(cos(a) * 24.0, sin(a) * 18.0 - 20.0)
	k.vel = Vector2(cos(a), sin(a) * TILT) * 620.0
	k.dmg = power(h)
	k.by = h
	k.color = SpaceData.HEROES[h.id]["color"]
	shots.append(k)
	return k


func _rocket(h: Pal, a: float, target: Mob) -> void:
	var k := _shot(h, a)
	k.vel = Vector2(cos(a), sin(a) * TILT) * 330.0
	k.life = 1.3
	k.rocket = true
	k.target = target
	k.blast = 62.0 * (1.0 + int(h.lv["s1"]) * 0.25)
	k.split = int(h.lv["s2"]) + 1 if int(h.lv["s2"]) > 0 else 0


func _lightning(h: Pal, m: Mob, dmg: float, jumps: int) -> void:
	var from := h.pos - Vector2(0, 26)
	var seen: Array[Mob] = []
	for i in jumps + 1:
		if m == null:
			return
		var to := m.pos - Vector2(0, 14)
		_bolt(from, to, Color("#d9a4ff"), 0.2)
		seen.append(m)
		_hurt(m, dmg, h, 10)
		dmg *= 0.88
		from = to
		var next := _near(from, 130, 1, seen)
		m = next[0] if not next.is_empty() else null


func _fire(h: Pal, dt: float) -> void:
	var data: Dictionary = SpaceData.HEROES[h.id]
	var ult := h.ult_t > 0.0
	h.ult_t -= dt
	h.ult_cd -= dt
	h.flash -= dt
	h.cd -= dt * (1.0 + int(h.lv["rate"]) * 0.15) * (3.0 if ult else 1.0)
	var found := _near(h.pos, float(data["range"]))
	if found.is_empty():
		h.aim -= dt
		if h.aim <= 0.0:
			h.look = Vector2.ZERO
		return
	var m := found[0]
	var to := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / TILT)
	h.look = m.pos - h.pos
	h.aim = 0.4
	if h.cd > 0.0:
		return
	h.cd = float(data["iv"])
	h.shots += 1
	h.flash = 0.06
	sound.emit(str(data["sound"]))
	var a := to.angle()
	match h.id:
		"dusty":
			var fan := ult or (int(h.lv["s1"]) > 0 and h.shots % (5 - int(h.lv["s1"])) == 0)
			for o in ([-0.2, 0.0, 0.2] if fan else [0.0]):
				_shot(h, a + o).len = 18.0
		"iska":
			var hot := int(h.lv["s2"]) > 0 and h.shots % (10 - int(h.lv["s2"]) * 2) == 0
			var k := _shot(h, a + rng.randf_range(-0.06, 0.06))
			k.pierce = int(h.lv["s1"])
			k.len = 12.0
			if hot:
				k.blast = 46.0
				k.color = Color("#fff2a0")
		"brocken":
			_rocket(h, a, m)
		_:
			_lightning(h, m, power(h), 2 + int(h.lv["s1"]))


static func ult_wait(h: Pal) -> float:
	return 20.0 - int(h.lv["ult"]) * 2.0


## Superfähigkeit auslösen; false, wenn sie noch nicht bereit ist
func use_ult(h: Pal) -> bool:
	var l := int(h.lv["ult"])
	if over or l == 0 or h.ult_cd > 0.0:
		return false
	h.ult_cd = ult_wait(h)
	shake = 0.25
	ring(h.pos, 150, SpaceData.HEROES[h.id]["color"], 0.5)
	sound.emit("whoosh")
	match h.id:
		"dusty":
			h.ult_t = 5.0 + l
		"iska":
			h.ult_t = 6.0 + l
		"brocken":
			var n := 6 + l * 3
			var goals := _near(h.pos, 420, n)
			for i in n:
				_rocket(h, i * TAU / n, goals[i % goals.size()] if not goals.is_empty() else null)
		_:
			sound.emit("zap")
			for m in mobs.duplicate():
				if absf(m.pos.x - h.pos.x) < _in_view.x and absf(m.pos.y - h.pos.y) < _in_view.y:
					_bolt(m.pos + Vector2(rng.randf_range(-30, 30), -260), m.pos - Vector2(0, 10), Color("#e9c8ff"), 0.32)
					_hurt(m, power(h) * (2 + l), h, 20)
	return true


func _hurt_us(dmg: float, from_boss := false) -> void:
	if over or _hit_pause > 0.0:
		return
	red = 0.25
	_hit_pause = SpaceData.HIT_PAUSE
	if demo:
		return
	hp -= dmg * float(d["dmg"]) * float(SpaceData.plan(t)["dmg"]) * SpaceData.DMG_TUNE * (float(d["boss"]) if from_boss else 1.0)
	sound.emit("clack")
	if hp <= 0.0:
		hp = 0.0
		_end(false)


## Aufgeben aus der Pause: zählt wie überrannt
func give_up() -> void:
	_end(false)


func boss_name() -> String:
	return str(SpaceData.BOSS["name"])


## Mit Artikel, für ganze Sätze
func boss_call() -> String:
	return str(SpaceData.BOSS["call"])


func _end(win: bool) -> void:
	if over:
		return
	over = true
	won = win
	shake = 0.5
	ended.emit(win)


# --- Monster ------------------------------------------------------------------------------------

func _mob(kind: String, at: Vector2) -> Mob:
	var b: Dictionary = SpaceData.MOBS[kind]
	var m := Mob.new()
	m.kind = kind
	m.pos = at
	m.max_hp = float(b["hp"]) * float(SpaceData.plan(t)["hp"]) * float(d["hp"])
	m.hp = m.max_hp
	m.v = float(b["v"]) * rng.randf_range(0.9, 1.12) * (1.0 + t / SpaceData.END * 0.15)
	m.r = b["r"]
	m.px = b["px"]
	m.ep = b["ep"]
	m.dmg = b["dmg"]
	m.stride = b["stride"]
	m.beat = b.get("beat", 0.0)
	m.color = b["color"]
	m.air = b.has("air")
	m.frame = rng.randf()
	m.face = facing(chief().pos - at)
	mobs.append(m)
	return m


## Monster kommen durch eines der acht Tore, nahe Tore etwas öfter, nie direkt neben dem Helden
func _through_gate(kind: String) -> void:
	var c := chief().pos
	var w := PackedFloat32Array()
	var sum := 0.0
	for g in _gates:
		var e: Vector2 = g[1]
		var far := Vector2(e.x - c.x, (e.y - c.y) / TILT).length()
		w.append(0.0 if far < 230.0 else 1.0 / (far + 150.0))
		sum += w[-1]
	var z := rng.randf() * sum
	var i := 0
	while i < 7:
		z -= w[i]
		if z <= 0.0 and w[i] > 0.0:
			break
		i += 1
	var from: Vector2 = _gates[i][0]
	var to: Vector2 = _gates[i][1]
	var way := Vector2(to.x - from.x, (to.y - from.y) / TILT).normalized()
	var side := Vector2(-way.y, way.x * TILT) * rng.randf_range(-34, 34)
	glow[i] = 1.0
	var m := _mob(kind, from + side)
	m.enter = true
	m.enter_to = to + side


func _pick_kind() -> String:
	var w := {}
	var sum := 0.0
	for k in SpaceData.MOBS:
		var from := float(SpaceData.MOBS[k]["from"])
		if from <= t:
			# neue Arten kommen in ihrer ersten Minute öfter
			w[k] = float(SpaceData.MOBS[k]["w"]) * (1.0 + maxf(0.0, 1.0 - (t - from) / 60.0) * (1.2 if from > 0.0 else 0.0))
			sum += float(w[k])
	var z := rng.randf() * sum
	for k in w:
		z -= float(w[k])
		if z <= 0.0:
			return k
	return "schleim"


func _bring_boss() -> void:
	for m in mobs:
		_puff(m.pos, m.color, 4)
		_drop(m.pos, m.ep)
	mobs.clear()
	hp = minf(max_hp, hp + SpaceData.HEAL_JOIN)
	var b: Dictionary = SpaceData.BOSS
	var m := Mob.new()
	m.boss = true
	m.kind = "boss"
	m.pos = Vector2(chief().pos.x, maxf(-345.0 * SpaceData.SCALE * 0.8, chief().pos.y - 380.0))
	var q := edge(m.pos)
	if q > 0.9:
		m.pos *= 0.9 / q
	m.max_hp = float(b["hp"]) * float(d["hp"])
	m.hp = m.max_hp
	m.v = b["v"]
	m.r = b["r"]
	m.px = b["px"]
	m.dmg = b["dmg"]
	m.color = b["color"]
	boss = m
	mobs.append(m)
	ring(m.pos, 220, Color("#ff5d7a"), 0.8)
	shake = 0.6
	boss_came.emit()


func _boss_acts(b: Mob, dt: float) -> void:
	b.act -= dt
	if b.rush_t > 0.0:
		b.rush_t -= dt
		b.pos += b.rush * dt
		if b.rush_t <= 0.0:
			b.v = SpaceData.BOSS["v"]
	if b.act > 0.0:
		return
	b.act = 2.7 if b.hp < b.max_hp * 0.5 else 3.5
	var c := chief().pos
	var nr := b.act_nr % 3
	b.act_nr += 1
	if nr == 0:
		# Ansturm auf einer angekündigten Bahn
		b.v = 0.0
		var w := Warn.new()
		w.lane = true
		w.pos = b.pos
		w.angle = Vector2(c.x - b.pos.x, (c.y - b.pos.y) / TILT).angle()
		w.size = 46.0
		w.dur = 0.95
		warns.append(w)
	elif nr == 1:
		for i in 6:
			var w := Warn.new()
			w.pos = c + (Vector2(rng.randf_range(-170, 170), rng.randf_range(-170, 170)) if i > 0 else Vector2.ZERO)
			w.t = -i * 0.09
			w.dur = 1.15
			warns.append(w)
	else:
		for i in 14:
			var a := i * TAU / 14.0 + b.act_nr
			var k := Shot.new()
			k.evil = true
			k.pos = b.pos - Vector2(0, 34)
			k.vel = Vector2(cos(a), sin(a) * TILT) * 125.0
			k.life = 4.0
			shots.append(k)
		sound.emit("launch")


func _warn_done(w: Warn) -> void:
	if w.lane:
		if boss and not boss.dead:
			boss.rush = Vector2(cos(w.angle), sin(w.angle) * TILT) * 520.0
			boss.rush_t = 0.75
		shake = 0.3
		sound.emit("whoosh")
		return
	ring(w.pos, w.size, Color("#ff5d7a"), 0.35)
	_puff(w.pos, Color("#ff7b5c"), 9)
	sound.emit("boom")
	var q := chief().pos - w.pos
	if Vector2(q.x, q.y / TILT).length() < w.size + 8.0:
		_hurt_us(17, true)


# --- Ein Schritt --------------------------------------------------------------------------------

func step(dt: float) -> void:
	var c := chief()
	real += dt
	if not over:
		t += dt
		if boss:
			boss_time += dt
	red -= dt
	shake -= dt
	_hit_pause -= dt
	_walk(c, dt)
	_supply(dt)
	_move_mobs(c, dt)
	for i in 8:
		glow[i] = maxf(0.0, glow[i] - dt * 1.1)
	_move_shots(c, dt)
	for w in warns:
		w.t += dt
		if w.t >= w.dur:
			_warn_done(w)
	warns = warns.filter(func(w: Warn) -> bool: return w.t < w.dur)
	_collect(c, dt)
	_age(dt)
	if over:
		return
	if ep >= SpaceData.need(level):
		ep -= SpaceData.need(level)
		level += 1
		hp = minf(max_hp, hp + SpaceData.HEAL_LEVEL)
		ring(c.pos, 90, Color("#ffd367"), 0.5)
		if auto:
			var l := roll_cards()
			if not l.is_empty():
				take_card(l[rng.randi() % l.size()])
		else:
			cards_due.emit()
	elif _joined < SpaceData.JOIN.size() and t >= float(SpaceData.JOIN[_joined]) and not boss and not demo:
		_joined += 1
		if auto:
			var l := join_options()
			join(l[rng.randi() % l.size()])
		else:
			hero_due.emit()


func _walk(c: Pal, dt: float) -> void:
	var j := steer
	if auto:
		# Reaktionszeit: die Automatik lenkt nur alle „lag“ Sekunden neu, wie ein Mensch
		_think -= dt
		if _think <= 0.0:
			_think = lag
			for i in maxi(1, roundi(lag * 30.0)):
				bot_steer()
		j = _bot
	j = j.limit_length(1.0)
	if over and not won:
		j = Vector2.ZERO
	var v := SpaceData.HERO_SPEED * (1.0 + int(move["flink"]) * 0.1)
	var before := c.pos
	c.pos += Vector2(j.x, j.y * TILT * 1.12) * v * dt
	c.walks = j.length() > 0.12
	var q := edge(c.pos)
	if q > 1.0:
		c.pos /= q
	if c.walks and (_trail.is_empty() or c.pos.distance_to(_trail[0]) > 7.0):
		_trail.push_front(c.pos)
		if _trail.size() > 30:
			_trail.pop_back()
	c.moved += c.pos - before
	for i in team.size():
		var h := team[i]
		if i > 0:
			# die Mitläufer folgen der Spur des ersten Helden
			var goal := _trail[i * 7] if _trail.size() > i * 7 else c.pos + Vector2(-34, 20) * i
			var way := goal - h.pos
			var far := way.length()
			h.walks = far > 5.0
			if far > 3.0:
				var by := way / far * minf(far, v * 1.25 * dt)
				h.pos += by
				h.moved += by
		if not over:
			_fire(h, dt)


func _supply(dt: float) -> void:
	if over:
		return
	var p := SpaceData.plan(t)
	_spawn -= dt
	var most := 12.0 if boss else float(p["n"]) * float(d["n"])
	if _spawn <= 0.0 and mobs.size() < most:
		_spawn = 1.0 / (float(p["rate"]) * float(d["n"]) * (0.35 if boss else 1.0))
		_through_gate(_pick_kind())
	if not boss and not demo and t >= SpaceData.END:
		_bring_boss()


func _move_mobs(c: Pal, dt: float) -> void:
	# nach x sortiert (Einfügen, weil sich von Schritt zu Schritt kaum etwas ändert): so prüft jedes Monster nur Nachbarn
	for i in range(1, mobs.size()):
		var m := mobs[i]
		var k := i - 1
		while k >= 0 and mobs[k].pos.x > m.pos.x:
			mobs[k + 1] = mobs[k]
			k -= 1
		mobs[k + 1] = m
	var fade := exp(-dt * 9.0)
	for m in mobs:
		m.grow = minf(1.0, m.grow + dt * 2.4)
		m.hit -= dt
		var before := m.pos
		var to := Vector2(c.pos.x - m.pos.x, (c.pos.y - m.pos.y) / TILT)
		var far := maxf(1.0, to.length())
		if m.boss and not over:
			_boss_acts(m, dt)
		var rush := 1.0 if m.boss else 1.0 + clampf((far - 300.0) / 260.0, 0.0, 1.0) * SpaceData.RUSH
		if m.enter:
			var way := Vector2(m.enter_to.x - m.pos.x, (m.enter_to.y - m.pos.y) / TILT)
			var l := maxf(1.0, way.length())
			var v := maxf(95.0, m.v * rush) * dt
			m.pos += Vector2(way.x, way.y * TILT) / l * v
			m.enter_t += dt
			if l < 16.0 or m.enter_t > 2.5:
				m.enter = false
		elif far > m.r * 0.6:
			m.pos += Vector2(to.x, to.y * TILT) / far * m.v * rush * dt
		var by := m.pos - before
		if by != Vector2.ZERO:
			m.moved += by
			m.frame = fposmod(m.frame + Vector2(by.x, by.y / SpaceData.LOOK).length() / m.stride + dt * m.beat, 1.0)
			m.face = rotate_toward(m.face, facing(by), dt * 7.0)
		elif m.v > 0.0:
			m.face = rotate_toward(m.face, facing(c.pos - m.pos), dt * 7.0)
		m.pos += Vector2(m.push.x, m.push.y * TILT) * dt * 5.0
		m.push *= fade
		if far < m.r + 13.0 and m.grow > 0.8:
			_hurt_us(m.dmg, m.boss)
	# auseinanderschieben
	for i in mobs.size():
		var m := mobs[i]
		var reach := 78.0 if m.boss else 67.0
		for k in range(i + 1, mobs.size()):
			var n := mobs[k]
			var dx := n.pos.x - m.pos.x
			if dx > reach:
				break
			var dy := (n.pos.y - m.pos.y) / TILT
			var r := (m.r + n.r) * 0.86
			var q := dx * dx + dy * dy
			if q >= r * r or q < 0.01:
				continue
			var g := sqrt(q)
			var push := Vector2(dx, dy * TILT) * ((r - g) * 0.5 / g)
			m.pos -= push * (0.0 if m.boss else (2.0 if n.boss else 1.0))
			n.pos += push * (0.0 if n.boss else (2.0 if m.boss else 1.0))
	for m in mobs:
		if not m.enter:
			var q := edge(m.pos)
			if q > 1.02:
				m.pos *= 1.02 / q


## Erste Stelle in mobs (nach x sortiert) mit pos.x >= x; die Verschiebungen eines Schritts gleicht der Rand aus
func _first_from(x: float) -> int:
	var a := 0
	var b := mobs.size()
	while a < b:
		var m := (a + b) / 2
		if mobs[m].pos.x < x:
			a = m + 1
		else:
			b = m
	return a


func _move_shots(c: Pal, dt: float) -> void:
	for i in shots.size():   # neue Splitter hängen hinten und fliegen ab dem nächsten Schritt
		var k := shots[i]
		if k.rocket and k.target and not k.target.dead:
			var a := Vector2(k.target.pos.x - k.pos.x, (k.target.pos.y - 14.0 - k.pos.y) / TILT).angle()
			k.vel += (Vector2(cos(a), sin(a) * TILT) * 380.0 - k.vel) * minf(1.0, dt * 6.0)
		k.pos += k.vel * dt
		k.life -= dt
		if k.evil:
			if Vector2(k.pos.x - c.pos.x, (k.pos.y + 20.0 - c.pos.y) / TILT).length() < 17.0:
				_hurt_us(11, true)
				k.life = 0.0
			continue
		var hit := false
		if boss and not boss.dead and not k.seen.has(boss):
			var bq := Vector2(boss.pos.x - k.pos.x, (boss.pos.y - 34.0 - k.pos.y) / TILT)
			hit = bq.length_squared() < 59.0 * 59.0 and _strike(k, boss)
		if not hit:
			for n in range(_first_from(k.pos.x - 46.0), mobs.size()):
				var m := mobs[n]
				if m.pos.x > k.pos.x + 46.0:
					break
				if m.dead or m.boss:
					continue
				var r := m.r + 9.0
				var q := Vector2(m.pos.x - k.pos.x, (m.pos.y - 12.0 - k.pos.y) / TILT)
				if q.length_squared() < r * r and not k.seen.has(m):
					hit = _strike(k, m)
					break
		if k.life <= 0.0 and k.rocket and not hit:
			_blast(k.pos + Vector2(0, 12), k.blast, k.dmg * 0.6, k.by, Color("#ff9d4a"))
	shots = shots.filter(func(k: Shot) -> bool: return k.life > 0.0)
	mobs = mobs.filter(func(m: Mob) -> bool: return not m.dead)


func _strike(k: Shot, m: Mob) -> bool:
	if k.blast > 0.0:
		_blast(k.pos + Vector2(0, 12), k.blast, k.dmg, k.by, Color("#ff9d4a") if k.rocket else Color("#fff2a0"))
		for i in k.split:
			var s := _shot(k.by, rng.randf() * TAU)
			s.pos = k.pos
			s.dmg = k.dmg * 0.35
			s.life = 0.3
			s.len = 9.0
	else:
		_hurt(m, k.dmg, k.by)
	if k.pierce > 0:
		k.pierce -= 1
		k.seen.append(m)
	else:
		k.life = 0.0
	return true


func _collect(c: Pal, dt: float) -> void:
	var reach := 78.0 + int(move["magnet"]) * 46.0
	var got := false
	for g in gems:
		g.t += dt
		var way := c.pos - g.pos
		var far := way.length()
		if far >= reach and not g.pulled:
			continue
		g.pulled = true
		if far > 0.01:
			g.pos += way / far * minf(far, (260.0 + g.t * 60.0) * dt)
		if far < 18.0:
			ep += g.ep * (0.4 if boss else 1.0)
			g.ep = 0
			got = true
	if got:
		gems = gems.filter(func(g: Gem) -> bool: return g.ep > 0)
		sound.emit("ding")


func _age(dt: float) -> void:
	for f in fx:
		f.t += dt
		if f.kind == "dot":
			f.pos += f.vel * dt
			f.vel.y += 190.0 * dt
	fx = fx.filter(func(f: Spark) -> bool: return f.t < f.dur)
	for n in nums:
		n.t += dt
	nums = nums.filter(func(n: Num) -> bool: return n.t < 0.6)


# --- Automatik ----------------------------------------------------------------------------------

## Lenkung der Automatik: Abstand halten, Warnflächen und Kugeln ausweichen, Kristalle holen
func bot_steer() -> Vector2:
	var c := chief().pos
	var v := Vector2(-c.x / 980.0, -c.y / (980.0 * TILT)) * 0.7
	for m in mobs:
		var q := c - m.pos
		var far := maxf(1.0, q.length())
		if far < (195.0 if m.boss else 135.0):
			v += q / far * (5.0 if m.boss else 1.6) * (1.0 - far / 200.0)
	for w in warns:
		if not w.lane:
			var q := c - w.pos
			var far := maxf(1.0, q.length())
			if far < 80.0:
				v += q / far * 4.0
	for k in shots:
		if k.evil:
			var q := c - k.pos - Vector2(0, 20)
			var far := maxf(1.0, q.length())
			if far < 60.0:
				v += q / far * 2.0
	var best := 230.0
	var gem := Vector2.ZERO
	for g in gems:
		var far := g.pos.distance_to(c)
		if far < best:
			best = maxf(1.0, far)
			gem = (g.pos - c) / best
	v += gem * 1.1
	_bot += (v - _bot) * 0.14
	for h in team:
		if int(h.lv["ult"]) > 0 and h.ult_cd <= 0.0 and mobs.size() > 9:
			use_ult(h)
	return _bot
