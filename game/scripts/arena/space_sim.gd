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
	var hold := 0.0
	var walks := false
	var cd := 0.3
	var shots := 0
	var aim := 0.0
	var flash := 0.0
	var ult_cd := 0.0
	var ult_t := 0.0
	## Takt der Superfähigkeit oder Winkel des Lasers, zweiter Schuss, gezählte Treffer (SpaceArms)
	var beat := 0.0
	var again := 0.0
	var hits := 0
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
	## Gebremst um slow_by, festgehalten, läuft rückwärts, im Fadenkreuz (+mark_by Schaden): noch so viele Sekunden
	var slow := 0.0
	var slow_by := 0.0
	var held := 0.0
	var back := 0.0
	var mark := 0.0
	var mark_by := 0.0
	## Weg durch das Tor: Ziel hinter dem Rand; solange gilt die Laufgrenze nicht
	var enter := false
	var enter_to := Vector2.ZERO
	var enter_t := 0.0
	## Besondere Monster: Pause bis zum nächsten Angriff, Zeit seit dem Ausholen (−1 = keiner), Richtung, Warnbahn
	var skill := ""
	var wait := 1.2
	var act_t := -1.0
	var dir := 0.0
	var fired := false
	var warn: Warn
	var still := false
	# nur Boss
	var act := 2.6
	var act_nr := 0
	var rush_t := 0.0
	var rush := Vector2.ZERO
	## Sprung (Giftkröte): lift = Höhe über dem Boden
	var leap_t := -1.0
	var leap_from := Vector2.ZERO
	var leap_to := Vector2.ZERO
	var lift := 0.0
	## Serie von Würfen oder Spirale: noch so viele, Abstand, Winkel
	var burst := 0
	var burst_t := 0.0
	var burst_a := 0.0
	var more := 0
	## Verschwinden (Schattenwesen): fade 1 = zu sehen; solange hidden, trifft ihn nichts
	var fade := 1.0
	var hidden := false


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
	## Aussehen der Boss-Geschosse: "" Kugel, schnee, gift, spore, splitter; r Größe, slow = so lange verlangsamt ein Treffer
	var skin := ""
	var r := 0.0
	var slow := 0.0
	var rocket := false
	var target: Mob
	var blast := 0.0
	var split := 0
	## fliegt seinem Ziel mit diesem Tempo nach (0 = geradeaus)
	var homes := 0.0
	## springt noch so oft weiter, Zuwachs je Sprung; Goldstaub, Hack jeder n. Treffer, sicherer Volltreffer (SpaceArms)
	var jumps := 0
	var sharp := 0.0
	var dust := 0.0
	var hack := 0
	var sure := false
	var seen: Array[Mob] = []


class Gem:
	var pos := Vector2.ZERO
	var ep := 1
	var t := 0.0
	var phase := 0.0
	var pulled := false


class Spark:
	var kind := "dot"   # dot, ring, bolt; atem, bellen, kette, goldstaub (effect)
	var by: Pal
	var angle := 0.0
	var wild := false
	var whole := false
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


## Fläche, die eine Weile am Boden bleibt und dem Helden schadet
class Pool:
	var kind := "gift"   # gift, lava
	var pos := Vector2.ZERO
	var r := 60.0
	var t := 0.0
	var dur := 4.0


## Kristall einer Wand: versperrt dem Helden den Weg und zersplittert am Ende
class Block:
	var pos := Vector2.ZERO
	var r := 25.0
	var t := 0.0
	var dur := 2.8
	var seed := 0


## Angekündigte Stelle; was am Ende passiert, sagt kind (_warn_done)
class Warn:
	var kind := ""
	var from := Vector2.ZERO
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
## Helden, die der Spieler besitzt (SpaceBattle setzt sie)
var owned: Array = SpaceData.HERO_BASE
var mobs: Array[Mob] = []
var shots: Array[Shot] = []
var gems: Array[Gem] = []
var fx: Array[Spark] = []
var nums: Array[Num] = []
var warns: Array[Warn] = []
var pools: Array[Pool] = []
var blocks: Array[Block] = []
## So lange läuft der Held noch langsamer (Schneeball)
var slow := 0.0
var boss: Mob
## Welcher Boss am Ende kommt (SpaceData.BOSSES)
var boss_id := ""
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
var _burn_pause := 0.0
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
	boss_id = d["bosses"][0]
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


## Bild eines Angriffs aus SpaceArms: by = Held, dem es folgt, a = Richtung auf dem Boden
func effect(kind: String, by: Pal, at: Vector2, a: float, r: float, dur: float) -> Spark:
	var f := Spark.new()
	f.kind = kind
	f.by = by
	f.pos = at
	f.angle = a
	f.r = r
	f.dur = dur
	fx.append(f)
	return f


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
		if m.dead or m.hidden or m.grow < 0.3 or absf(m.pos.x - at.x) > r:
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

## Drei zufällige Karten: {hero, key, lvl, cat}; hero leer = für die ganze Gruppe. avoid = die eben gezeigten Karten
## („Neu mischen“): Sie kommen nur wieder dran, wenn es nicht genug andere gibt.
func roll_cards(avoid: Array = []) -> Array:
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
	var seen: Array = []
	if not avoid.is_empty():
		var known := func(p: Array) -> bool: return avoid.any(func(a: Dictionary) -> bool: return a["hero"] == p[1]["hero"] and a["key"] == p[1]["key"])
		seen = pool.filter(known)
		pool = pool.filter(func(p: Array) -> bool: return not known.call(p))
	var out: Array = []
	while out.size() < 3 and not (pool.is_empty() and seen.is_empty()):
		if pool.is_empty():
			pool = seen
			seen = []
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


## Helden, die noch dazukommen können: nur eigene, höchstens drei zur Wahl. Wer Helden freigeschaltet hat, bekommt
## immer mindestens einen davon angeboten.
func join_options() -> Array:
	var out: Array = []
	for id in owned:
		var there := false
		for h in team:
			there = there or h.id == id
		if not there:
			out.append(id)
	while out.size() > 3:
		var i := rng.randi() % out.size()
		var more := out.filter(func(id: String) -> bool: return not id in SpaceData.HERO_BASE)
		if more.size() != 1 or out[i] != more[0]:
			out.remove_at(i)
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


func _hurt(m: Mob, dmg: float, by: Pal, force := 26.0, sure := false) -> void:
	if m.dead:
		return
	if m.mark > 0.0:
		dmg *= 1.0 + m.mark_by
	var crit := rng.randf() < int(by.lv["crit"]) * 0.1 or sure
	if crit:
		dmg *= 2.0
	m.hp -= dmg
	m.hit = 0.09
	if not m.boss and (m.skill != "sturz" or m.act_t < 0.0):   # im Sturz bleibt der Kometling in seiner Bahn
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
	_calm(m)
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
		if m.dead or m.hidden or absf(m.pos.x - at.x) > r + m.r:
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
	k.homes = 380.0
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
	h.cd -= dt * (1.0 + int(h.lv["rate"]) * 0.15) * (SpaceArms.ult_rate(h) if ult else 1.0)
	SpaceArms.tick(self, h, dt)
	var found := _near(h.pos, SpaceArms.reach(h))
	if found.is_empty():
		h.aim -= dt
		if h.aim <= 0.0:
			h.look = Vector2.ZERO
		return
	var m := found[0]
	var to := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / TILT)
	# Solange ein Angriff zu sehen ist, bleibt der Blick in seiner Richtung
	h.hold -= dt
	if h.hold <= 0.0 or h.look == Vector2.ZERO:
		h.look = m.pos - h.pos
	h.aim = 0.4
	if h.cd > 0.0:
		return
	h.cd = float(data["iv"])
	h.look = m.pos - h.pos
	h.hold = minf(0.34, h.cd * 0.55 / (SpaceArms.ult_rate(h) if ult else 1.0))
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
		"volta":
			_lightning(h, m, power(h), 2 + int(h.lv["s1"]))
		_:
			SpaceArms.fire(self, h, m, a)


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
		"volta":
			sound.emit("zap")
			for m in mobs.duplicate():
				if not m.hidden and on_screen(m.pos, h.pos):
					_bolt(m.pos + Vector2(rng.randf_range(-30, 30), -260), m.pos - Vector2(0, 10), Color("#e9c8ff"), 0.32)
					_hurt(m, power(h) * (2 + l), h, 20)
		_:
			SpaceArms.ult(self, h)
	return true


func on_screen(p: Vector2, from: Vector2) -> bool:
	return absf(p.x - from.x) < _in_view.x and absf(p.y - from.y) < _in_view.y


## pool = Pfütze am Boden: schadet in eigenem Takt, damit sie nicht vor anderen Treffern schützt
func _hurt_us(dmg: float, from_boss := false, pool := false) -> void:
	if over or (_burn_pause if pool else _hit_pause) > 0.0:
		return
	red = 0.25
	if pool:
		_burn_pause = 0.5
	else:
		_hit_pause = SpaceData.HIT_PAUSE
	if demo:
		return
	hp -= dmg * float(d["dmg"]) * float(SpaceData.plan(t)["dmg"]) * SpaceData.DMG_TUNE * (float(d["boss"]) * float(boss_data()["bite"]) if from_boss else 1.0)
	sound.emit("clack")
	if hp <= 0.0:
		hp = 0.0
		_end(false)


## Aufgeben aus der Pause: zählt wie überrannt
func give_up() -> void:
	_end(false)


func boss_data() -> Dictionary:
	return SpaceData.BOSSES[boss_id]


func boss_name() -> String:
	return str(boss_data()["name"])


## Mit Artikel, für ganze Sätze
func boss_call() -> String:
	return str(boss_data()["call"])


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
	m.skill = b.get("skill", "")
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
	_from_gate(i, kind)


func _from_gate(i: int, kind: String) -> void:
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
		if SpaceData.MOBS[k].has("most") and (boss or mobs.filter(func(m: Mob) -> bool: return m.kind == k).size() >= int(SpaceData.MOBS[k]["most"])):
			continue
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
		_calm(m)
		_puff(m.pos, m.color, 4)
		_drop(m.pos, m.ep)
	mobs.clear()
	hp = minf(max_hp, hp + SpaceData.HEAL_JOIN)
	var b := boss_data()
	var m := Mob.new()
	m.boss = true
	m.kind = "boss"
	m.pos = Vector2(chief().pos.x, maxf(-345.0 * SpaceData.SCALE * 0.8, chief().pos.y - 380.0))
	var q := edge(m.pos)
	if q > 0.9:
		m.pos *= 0.9 / q
	m.max_hp = SpaceData.BOSS_HP * float(b["hp"]) * float(d["hp"])
	m.hp = m.max_hp
	m.v = b["v"]
	m.r = SpaceData.BOSS_R
	m.px = SpaceData.BOSS_PX
	m.dmg = SpaceData.BOSS_DMG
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
			_boss_walks(b)
	if b.leap_t >= 0.0:
		_leaping(b, dt)
	if b.burst > 0:
		b.burst_t -= dt
		if b.burst_t <= 0.0:
			b.burst -= 1
			_burst(b)
	b.fade = move_toward(b.fade, 0.0 if b.hidden else 1.0, dt * (2.6 if b.hidden else 6.0))
	if b.act > 0.0 or b.leap_t >= 0.0 or b.hidden:
		return
	b.act = 2.7 if _angry(b) else 3.5
	var acts: Array = boss_data()["acts"]
	var what := str(acts[b.act_nr % acts.size()])
	b.act_nr += 1
	_boss_act(b, what)


## In der zweiten Hälfte greift der Boss schneller und öfter an
func _angry(b: Mob) -> bool:
	return b.hp < b.max_hp * 0.5


func _boss_walks(b: Mob) -> void:
	b.v = boss_data()["v"]


func _boss_act(b: Mob, what: String) -> void:
	var c := chief().pos
	match what:
		"ansturm":
			b.v = 0.0
			var w := _warn("ansturm", b.pos, 46.0, 0.95)
			w.lane = true
			w.angle = Vector2(c.x - b.pos.x, (c.y - b.pos.y) / TILT).angle()
		"einschlag":
			for i in 6:
				var at := c + (Vector2(rng.randf_range(-170, 170), rng.randf_range(-170, 170)) if i > 0 else Vector2.ZERO)
				_warn("", at, 56.0, 1.15, i * 0.09)
		"kugeln":
			for i in 14:
				_evil(b, i * TAU / 14.0 + b.act_nr, 125.0)
			sound.emit("launch")
		"sporen":
			# langsame Wolken, die dem Helden nachtreiben
			for i in (6 if _angry(b) else 5):
				var k := _evil(b, i * TAU / 5.0 + b.act_nr, 300.0, "spore")   # erst ausschwärmen, dann treiben
				k.r = 30.0
				k.life = 7.5
			sound.emit("launch")
		"ruf":
			for i in (5 if _angry(b) else 4):
				var a := i * TAU / 5.0 + b.act_nr
				var m := _mob("schleim", _inside(b.pos + Vector2(cos(a), sin(a) * TILT) * 95.0))
				_puff(m.pos, b.color, 5)
			ring(b.pos, 130, b.color, 0.5)
			sound.emit("whoosh")
		"sprung":
			b.more = 2 if _angry(b) else 1
			_leap(b)
		"schnee":
			b.burst = 4 if _angry(b) else 3
			b.burst_t = 0.25
		"schneering":
			for i in 12:
				_evil(b, i * TAU / 12.0 + b.act_nr, 135.0, "schnee").slow = 2.0
			sound.emit("launch")
		"fels":
			for i in (5 if _angry(b) else 4):
				var a := rng.randf() * TAU
				var at := c + (Vector2(cos(a), sin(a) * TILT) * rng.randf_range(110, 260) if i > 0 else Vector2.ZERO)
				_warn("fels", _inside(at), 54.0, 1.2, i * 0.12).from = b.pos - Vector2(0, 120)
			sound.emit("launch")
		"blitzstern":
			var a0 := rng.randf() * PI
			for i in (4 if _angry(b) else 3):
				_flash_lane(c, a0 + i * PI / (4.0 if _angry(b) else 3.0), i * 0.22)
		"blitzgitter":
			# fünf gleichlaufende Bahnen, dazwischen ist Platz
			var a := rng.randf() * PI
			var side := Vector2(-sin(a), cos(a))
			for i in 5:
				var o := side * (i - 2) * 140.0
				_flash_lane(c + Vector2(o.x, o.y * TILT), a, 0.0)
		"wand":
			# Bogen hinter dem Helden, zum Boss hin offen
			var back := Vector2(c.x - b.pos.x, (c.y - b.pos.y) / TILT).angle()
			for i in 6:
				var a := back + (i - 2.5) * 0.4
				_warn("wand", c + Vector2(cos(a), sin(a) * TILT) * 130.0, 27.0, 0.75, absf(i - 2.5) * 0.06)
		"splitter":
			b.burst = 3 if _angry(b) else 2
			b.burst_t = 0.2
		"spirale":
			b.burst = 26 if _angry(b) else 20
			b.burst_t = 0.1
			b.burst_a = rng.randf() * TAU
		"schlangen":
			for i in 8:
				if mobs.size() < 22:
					_from_gate(i, SpaceData.SNAKE)
			ring(b.pos, 150, b.color, 0.6)
			sound.emit("whoosh")
		"schatten":
			b.more = 3 if _angry(b) else 2
			_vanish(b)


func _warn(kind: String, at: Vector2, r: float, dur: float, wait := 0.0) -> Warn:
	var w := Warn.new()
	w.kind = kind
	w.pos = at
	w.size = r
	w.dur = dur
	w.t = -wait
	warns.append(w)
	return w


## Blitzbahn quer durch die Arena mit der Mitte at
func _flash_lane(at: Vector2, a: float, wait: float) -> void:
	var w := _warn("blitz", at - Vector2(cos(a), sin(a) * TILT) * 1100.0, 30.0, 1.15, wait)
	w.lane = true
	w.angle = a
	w.length = 2200.0


## Geschoss des Bosses in Richtung a
func _evil(b: Mob, a: float, v: float, skin := "") -> Shot:
	var k := Shot.new()
	k.evil = true
	k.skin = skin
	k.pos = b.pos - Vector2(0, 34)
	k.vel = Vector2(cos(a), sin(a) * TILT) * v
	k.life = 4.0
	shots.append(k)
	return k


## Serien: Schneebälle und Splitter zielen neu, die Spirale dreht weiter
func _burst(b: Mob) -> void:
	var c := chief().pos
	var to := Vector2(c.x - b.pos.x, (c.y - b.pos.y) / TILT).angle()
	match str(boss_data()["acts"][(b.act_nr - 1) % (boss_data()["acts"] as Array).size()]):
		"schnee":
			b.burst_t = 0.42
			for i in 3:
				_evil(b, to + (i - 1) * 0.22, 205.0, "schnee").slow = 2.0
			sound.emit("launch")
		"splitter":
			b.burst_t = 0.5
			for i in 5:
				_evil(b, to + (i - 2) * 0.2, 180.0, "splitter")
			sound.emit("launch")
		"spirale":
			b.burst_t = 0.11
			b.burst_a += 0.37
			for i in 2:
				_evil(b, b.burst_a + i * PI, 118.0, "gift").life = 5.0
			if b.burst % 5 == 0:
				sound.emit("launch")


## Stelle innerhalb der Laufgrenze
func _inside(at: Vector2, most := 0.92) -> Vector2:
	return at / maxf(1.0, edge(at) / most)


## Die Kröte springt dorthin, wo der Held gerade steht
func _leap(b: Mob) -> void:
	b.more -= 1
	b.v = 0.0
	b.leap_t = 0.0
	b.leap_from = b.pos
	b.leap_to = _inside(chief().pos)
	_warn("sprung", b.leap_to, 80.0, 1.1)


func _leaping(b: Mob, dt: float) -> void:
	b.leap_t += dt
	var k := clampf((b.leap_t - 0.3) / 0.8, 0.0, 1.0)   # erst ducken, dann fliegen
	b.pos = b.leap_from.lerp(b.leap_to, k)
	b.lift = sin(PI * k) * 150.0
	if k >= 1.0:
		b.leap_t = -1.0
		b.lift = 0.0
		if b.more > 0:
			_leap(b)
		else:
			_boss_walks(b)


## Das Schattenwesen löst sich auf und taucht hinter dem Helden wieder auf
func _vanish(b: Mob) -> void:
	b.more -= 1
	b.v = 0.0
	b.hidden = true
	_puff(b.pos, b.color, 14)
	sound.emit("whoosh")
	var c := chief()
	var back := -Vector2(steer.x, steer.y) if not auto else -_bot
	if back.length() < 0.15:
		back = c.pos - b.pos
	back = back.normalized()
	_warn("schatten", _inside(c.pos + Vector2(back.x, back.y * TILT) * 70.0), 92.0, 1.0, 0.45)


func _warn_done(w: Warn) -> void:
	if w.kind == "sturz":
		return   # der Kometling rast selbst los (_skill)
	if w.kind == "ansturm":
		if boss and not boss.dead:
			boss.rush = Vector2(cos(w.angle), sin(w.angle) * TILT) * 520.0
			boss.rush_t = 0.75
		shake = 0.3
		sound.emit("whoosh")
		return
	var q := chief().pos - w.pos
	q.y /= TILT
	var hit := q.length() < w.size + 8.0
	match w.kind:
		"blitz":
			var dir := Vector2(cos(w.angle), sin(w.angle))
			hit = absf(q.dot(Vector2(-dir.y, dir.x))) < w.size + 6.0
			var mid := q.dot(dir)
			var at := func(l: float) -> Vector2: return w.pos + Vector2(dir.x, dir.y * TILT) * l
			for i in 6:
				_bolt(at.call(mid + (i - 3) * 230.0), at.call(mid + (i - 2) * 230.0), Color("#8fd0ff"), 0.38)
			shake = 0.2
			sound.emit("zap")
		"wand":
			var b := Block.new()
			b.pos = w.pos
			b.seed = rng.randi() % 997
			blocks.append(b)
			_puff(w.pos, Color("#ff9bea"), 4)
			return   # versperrt nur den Weg
		"fels":
			_pool("lava", w.pos, 52.0, 7.5)
			ring(w.pos, w.size, Color("#ff8a3d"), 0.35)
			_puff(w.pos, Color("#ffb14a"), 8)
			sound.emit("boom")
		"sprung":
			_pool("gift", w.pos, 74.0, 4.5)
			ring(w.pos, w.size, Color("#a6f04a"), 0.4)
			_puff(w.pos, Color("#8fe04a"), 12)
			shake = 0.3
			sound.emit("boom")
		"schatten":
			ring(w.pos, w.size, Color("#c79bff"), 0.4)
			_puff(w.pos, Color("#b07cff"), 14)
			sound.emit("boom")
			if boss and not boss.dead:
				boss.pos = w.pos
				boss.hidden = false
				boss.act = maxf(boss.act, 1.0)
				for i in 10:
					_evil(boss, i * TAU / 10.0 + boss.more, 130.0)
				_boss_walks(boss)
				if boss.more > 0:
					_vanish(boss)
		_:
			ring(w.pos, w.size, Color("#ff5d7a"), 0.35)
			_puff(w.pos, Color("#ff7b5c"), 9)
			sound.emit("boom")
	if hit:
		_hurt_us(17, true)


func _pool(kind: String, at: Vector2, r: float, dur: float) -> void:
	var p := Pool.new()
	p.kind = kind
	p.pos = at
	p.r = r
	p.dur = dur
	pools.append(p)


## Pfützen und Kristalle: schaden, versperren den Weg, vergehen
func _ground(c: Pal, dt: float) -> void:
	_burn_pause -= dt
	for p in pools:
		p.t += dt
		var q := c.pos - p.pos
		if p.t < p.dur - 0.4 and Vector2(q.x, q.y / TILT).length() < p.r - 4.0:
			_hurt_us(6, true, true)
	pools = pools.filter(func(p: Pool) -> bool: return p.t < p.dur)
	for b in blocks:
		b.t += dt
		if b.t < b.dur:
			var q := Vector2(c.pos.x - b.pos.x, (c.pos.y - b.pos.y) / TILT)
			var far := q.length()
			if far < b.r + 13.0:
				q = q / far if far > 0.1 else Vector2.RIGHT
				c.pos = b.pos + Vector2(q.x, q.y * TILT) * (b.r + 13.0)
			continue
		_puff(b.pos, Color("#ff9bea"), 6)
		for i in 4:
			var k := Shot.new()
			var a := i * TAU / 4.0 + b.seed
			k.evil = true
			k.skin = "splitter"
			k.pos = b.pos - Vector2(0, 18)
			k.vel = Vector2(cos(a), sin(a) * TILT) * 130.0
			k.life = 1.5
			shots.append(k)
	if not blocks.is_empty() and blocks[0].t >= blocks[0].dur:
		sound.emit("boom")
	blocks = blocks.filter(func(b: Block) -> bool: return b.t < b.dur)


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
	_ground(c, dt)
	for w in warns.duplicate():   # ein Ende kann die nächste Ankündigung auslösen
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
	slow = maxf(0.0, slow - dt)
	var v := SpaceData.HERO_SPEED * (1.0 + int(move["flink"]) * 0.1) * (0.6 if slow > 0.0 else 1.0)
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
		m.slow -= dt
		m.held -= dt
		m.back -= dt
		m.mark -= dt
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
		elif m.skill != "" and _skill(m, c, far, dt):
			pass
		elif far > m.r * 0.6:
			var pace := 1.0
			if m.held > 0.0:
				pace = 0.0
			elif m.back > 0.0:
				pace = -0.8
			elif m.slow > 0.0:
				pace = 1.0 - m.slow_by
			m.pos += Vector2(to.x, to.y * TILT) / far * m.v * rush * pace * dt
		var by := m.pos - before
		m.still = m.skill != "" and by == Vector2.ZERO
		if m.still:   # Flügelschlag auch im Stehen
			m.frame = fposmod(m.frame + dt * m.beat, 1.0)
		if by != Vector2.ZERO:
			m.moved += by
			m.frame = fposmod(m.frame + Vector2(by.x, by.y / SpaceData.LOOK).length() / m.stride + dt * m.beat, 1.0)
			m.face = rotate_toward(m.face, facing(by if m.skill == "" else (Vector2(cos(m.dir), sin(m.dir) * TILT) if m.act_t >= 0.0 else c.pos - m.pos)), dt * 7.0)
		elif m.v > 0.0:
			m.face = rotate_toward(m.face, facing(c.pos - m.pos), dt * 7.0)
		m.pos += Vector2(m.push.x, m.push.y * TILT) * dt * 5.0
		m.push *= fade
		if far < m.r + 13.0 and m.grow > 0.8 and not m.hidden and m.lift < 30.0:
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


## Angriff abbrechen (besiegt oder festgehalten): Die Warnbahn verschwindet
func _calm(m: Mob) -> void:
	if m.warn:
		m.warn.t = m.warn.dur
		m.warn = null
	m.act_t = -1.0
	m.fired = false


## Besondere Monster: Abstand halten und schießen, oder ausholen und losrasen. true = hat sich selbst bewegt
func _skill(m: Mob, c: Pal, far: float, dt: float) -> bool:
	if over or m.held > 0.0 or m.back > 0.0:
		_calm(m)
		return false
	if m.slow > 0.0:
		dt *= 1.0 - m.slow_by
	var to := Vector2(c.pos.x - m.pos.x, (c.pos.y - m.pos.y) / TILT) / far
	m.wait -= dt
	var pfeil := m.skill == "pfeil"
	var what: Dictionary = SpaceData.ARROW if pfeil else SpaceData.DIVE
	if m.act_t < 0.0:
		if m.wait <= 0.0 and far < float(what["far"]) and m.grow >= 1.0 and on_screen(m.pos, c.pos) and edge(m.pos) < 0.97:
			m.act_t = 0.0
			m.fired = false
			m.dir = to.angle()
			m.wait = float(what["load"]) * rng.randf_range(0.85, 1.25)
			if not pfeil:
				m.push = Vector2.ZERO
				m.warn = _warn("sturz", m.pos, what["wide"], what["draw"])
				m.warn.lane = true
				m.warn.angle = m.dir
				m.warn.length = what["way"]
			return true
		if pfeil and far < float(what["near"]):   # zu nah: zurückweichen
			m.pos -= Vector2(to.x, to.y * TILT) * m.v * 0.8 * dt
			return true
		return far < float(what["far"]) * (0.85 if pfeil else 0.7)
	m.act_t += dt
	if pfeil:
		if not m.fired:
			m.dir = to.angle()
			if m.act_t >= float(what["draw"]):
				m.fired = true
				var k := Shot.new()
				k.evil = true
				k.skin = "pfeil"
				k.dmg = what["dmg"]
				k.pos = m.pos + Vector2(to.x * 16.0, to.y * TILT * 16.0 - 24.0)
				k.vel = Vector2(to.x, to.y * TILT) * float(what["v"])
				k.life = 2.6
				shots.append(k)
				sound.emit("whoosh")
		if m.act_t >= float(what["act"]):
			_calm(m)
		return true
	if m.act_t < float(what["draw"]):
		if m.warn:
			m.warn.pos = m.pos
			m.warn.t = minf(m.act_t, m.warn.dur - 0.05)   # gebremst dauert auch die Warnung länger
		return true
	if not m.fired:
		m.fired = true
		if m.warn:
			m.warn.t = m.warn.dur
			m.warn = null
		sound.emit("whoosh")
	m.pos += Vector2(cos(m.dir), sin(m.dir) * TILT) * float(what["v"]) * dt
	if m.act_t >= float(what["draw"]) + float(what["way"]) / float(what["v"]) or edge(m.pos) > 0.99:
		_calm(m)
	return true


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
		if k.homes > 0.0 and k.target and not k.target.dead:
			var a := Vector2(k.target.pos.x - k.pos.x, (k.target.pos.y - 14.0 - k.pos.y) / TILT).angle()
			k.vel += (Vector2(cos(a), sin(a) * TILT) * k.homes - k.vel) * minf(1.0, dt * (6.0 if k.rocket else 9.0))
		k.pos += k.vel * dt
		k.life -= dt
		if k.evil:
			var way := Vector2(c.pos.x - k.pos.x, (c.pos.y - 20.0 - k.pos.y) / TILT)
			if k.skin == "spore":   # treibt dem Helden langsam nach
				var to := way.normalized() * 78.0
				k.vel += (Vector2(to.x, to.y * TILT) - k.vel) * minf(1.0, dt * 1.3)
			if way.length() < 17.0 + k.r * 0.7:
				_hurt_us(k.dmg if k.skin == "pfeil" else 11.0, k.skin != "pfeil")
				slow = maxf(slow, k.slow)
				k.life = 0.0
			continue
		var hit := false
		if boss and not boss.dead and not boss.hidden and not k.seen.has(boss):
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
		_hurt(m, k.dmg, k.by, 26.0, k.sure)
		if k.skin != "" and SpaceArms.after_hit(self, k, m):
			return true
	if k.pierce > 0:
		k.pierce -= 1
		k.seen.append(m)
	else:
		k.life = 0.0
	return true


func _collect(c: Pal, dt: float) -> void:
	var reach := 78.0 * (1.0 + int(move["magnet"]) * 0.6)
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
		if m.hidden:
			continue
		if far < (195.0 if m.boss else 135.0):
			v += q / far * (5.0 if m.boss else 1.6) * (1.0 - far / 200.0)
	for w in warns:
		if w.t < 0.0 or w.kind == "wand":
			continue
		var q := c - w.pos
		if w.lane:
			# quer aus der Bahn laufen
			var side := Vector2(-sin(w.angle), cos(w.angle))
			var off := Vector2(q.x, q.y / TILT).dot(side)
			var along := Vector2(q.x, q.y / TILT).dot(Vector2(cos(w.angle), sin(w.angle)))
			if absf(off) < w.size + 26.0 and (w.kind != "sturz" or (along > -30.0 and along < w.length + 30.0)):
				v += Vector2(side.x, side.y * TILT) * (3.0 if off >= 0.0 else -3.0)
			continue
		var far := maxf(1.0, q.length())
		if far < w.size + 24.0:
			v += q / far * 4.0
	for b in blocks:
		var q := c - b.pos
		var far := maxf(1.0, q.length())
		if far < 75.0:
			v += q / far * 1.8
	for p in pools:
		var q := c - p.pos
		var far := maxf(1.0, q.length())
		if far < p.r + 22.0:
			v += q / far * 3.0
	for k in shots:
		if k.evil:
			var q := c - k.pos - Vector2(0, 20)
			var far := maxf(1.0, q.length())
			if far < 60.0 + k.r:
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
