class_name SpaceArms
## Angriffe und Superfähigkeiten der sieben Helden, die man freischaltet (25.12.2026): Fünkchen, Bello, Lilli, Nerd, Biker,
## Mister Smoking und Jaspa. Die vier Helden vom Anfang stehen in SpaceSim._fire; hier liegt, was anders angreift.
## Stark sind alle gleich (Labor: tests/space_heroes_lab.gd), sie spielen sich nur anders.
## Bosse lassen sich nicht bremsen, festhalten oder wegstoßen.

## Halbe Breite von Fünkchens Atem
const BREATH_W := 24.0
## Umkreis, in dem Lillis Blütensturm fegt
const STORM_R := 225.0
## Reichweite des Lasers und Zeit für eine Runde
const LASER_R := 470.0
const LASER_T := 0.85
## So viel härter trifft die Stahlkette einen Boss (steht in der Beschreibung des Bikers)
const CHAIN_BOSS := 1.4
const TICK := 0.5


static func reach(h: SpaceSim.Pal) -> float:
	match h.id:
		"fuenkchen": return 215.0 * (1.0 + int(h.lv["s1"]) * 0.15)
	return float(SpaceData.HEROES[h.id]["range"])


## So viel schneller greift der Held während der Superfähigkeit an
static func ult_rate(h: SpaceSim.Pal) -> float:
	match h.id:
		"fuenkchen": return 1.7
		"lilli", "nerd", "agent", "jaspa": return 1.0
	return 3.0


## Ein Angriff auf m in Richtung a
static func fire(sim: SpaceSim, h: SpaceSim.Pal, m: SpaceSim.Mob, a: float) -> void:
	var ult := h.ult_t > 0.0
	var pow_ := sim.power(h)
	var s1 := int(h.lv["s1"])
	var s2 := int(h.lv["s2"])
	match h.id:
		"fuenkchen":
			var fan := ult or (s2 > 0 and h.shots % (6 - s2) == 0)
			for o in ([0.0, -0.42, 0.42] if fan else [0.0]):
				_breath(sim, h, a + o, pow_)
		"bello":
			bark(sim, h, m.pos, 56.0 * (1.0 + s1 * 0.18), pow_, ult)
		"lilli":
			var n := 3 + (1 + s1 if s1 > 0 and h.shots % 4 == 0 else 0)
			var goals := sim._near(h.pos, reach(h), n)
			for i in n:
				var k := sim._shot(h, a + (i - (n - 1) * 0.5) * 0.5)
				k.skin = "blatt"
				k.target = goals[i % goals.size()]
				k.homes = 430.0
				k.vel *= 0.6
				k.life = 1.1
				k.dust = 0.2 + s2 * 0.1 if s2 > 0 else 0.0
		"nerd":
			if s1 > 0 and h.shots % 4 == 0:
				var k := sim._shot(h, a)
				k.skin = "eins"
				k.dmg = pow_ * 2.0
				k.split = 2 + s1
			else:
				for o in [-8.0, 8.0]:
					var k := sim._shot(h, a)
					k.pos += Vector2(-sin(a), cos(a) * SpaceData.TILT) * o
					k.skin = "bit%d" % (sim.rng.randi() % 2)
					k.pierce = 1
					k.hack = 7 - s2 if s2 > 0 else 0
		"biker":
			_whip(sim, h, a, s1 > 0 and h.shots % (5 - s1) == 0, s2 > 0 and h.shots % 3 == 0, pow_, ult)
		"agent":
			# Doppeltipp: Der zweite Schuss sitzt immer
			_bullet(sim, h, a, false)
			h.again = 0.11
			if s1 > 0:
				m.mark = 5.0
				m.mark_by = s1 * 0.10
			if s2 > 0 and h.shots % 8 == 0:
				_stun_dart(sim, h, m, 0.6 + s2 * 0.4)
		"jaspa":
			_shard(sim, h, a, m, pow_, 2 + s1)


## Läuft in jedem Schritt, auch wenn gerade kein Monster in der Nähe ist
static func tick(sim: SpaceSim, h: SpaceSim.Pal, dt: float) -> void:
	if h.again > 0.0:
		h.again -= dt
		if h.again <= 0.0:
			var l := sim._near(h.pos, reach(h) + 40.0)
			if not l.is_empty():
				_bullet(sim, h, Vector2(l[0].pos.x - h.pos.x, (l[0].pos.y - h.pos.y) / SpaceData.TILT).angle(), true)
	if h.ult_t <= 0.0:
		return
	var l := int(h.lv["ult"])
	match h.id:
		"lilli", "nerd":
			h.beat -= dt
			if h.beat > 0.0:
				return
			h.beat = TICK
			for m in sim.mobs.duplicate():
				if m.dead or m.hidden:
					continue
				var q := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / SpaceData.TILT)
				var near := q.length() < STORM_R if h.id == "lilli" else sim.on_screen(m.pos, h.pos)
				if near:
					sim._hurt(m, sim.power(h) * (0.62 if h.id == "lilli" else 0.42), h, 0)
					slow(m, 0.4, 1.0)
		"agent":
			# Der Laser läuft im Kreis: getroffen wird, was er in diesem Schritt überstreicht
			var was := h.beat
			h.beat += dt / LASER_T * TAU
			for m in sim.mobs.duplicate():
				if m.dead or m.hidden:
					continue
				var q := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / SpaceData.TILT)
				if q.length() < LASER_R and fposmod(q.angle() - was, TAU) <= h.beat - was:
					sim._hurt(m, sim.power(h) * (1.6 + 0.2 * l), h, 30, true)


## Superfähigkeit auslösen; Dauer in h.ult_t
static func ult(sim: SpaceSim, h: SpaceSim.Pal) -> void:
	var l := int(h.lv["ult"])
	h.beat = 0.0
	match h.id:
		"fuenkchen", "biker":
			h.ult_t = 5.0 + l
		"bello":
			h.ult_t = 4.0 + l
		"lilli", "nerd":
			h.ult_t = 4.0 + l
		"agent":
			h.beat = h.look.angle() if h.look != Vector2.ZERO else 0.0
			h.ult_t = LASER_T * (2 + l)
			sim.sound.emit("shot_beam")
		"jaspa":
			var goals := sim._near(h.pos, 420.0, 12)
			# dorthin, wo die meisten beieinanderstehen
			var best := 0
			var a := -PI * 0.5
			for g in goals:
				var n: int = sim._near(g.pos, 110.0, 12).size()
				if n > best:
					best = n
					a = Vector2(g.pos.x - h.pos.x, (g.pos.y - h.pos.y) / SpaceData.TILT).angle()
			var k := sim._shot(h, a)
			k.skin = "prachtstueck"
			k.dmg = sim.power(h) * 3.0
			k.split = 6 + l * 2
			k.life = 0.9


static func slow(m: SpaceSim.Mob, by: float, secs: float) -> void:
	if m.boss:
		return
	m.slow_by = maxf(m.slow_by if m.slow > 0.0 else 0.0, by)
	m.slow = maxf(m.slow, secs)


## Was nach einem Treffer noch geschieht: Goldstaub, Hack, Sprung zum nächsten, Zerfall. true = der Schuss fliegt weiter
static func after_hit(sim: SpaceSim, k: SpaceSim.Shot, m: SpaceSim.Mob) -> bool:
	if k.dust > 0.0:
		_dust(sim, m.pos, k.dust)
	if k.hack > 0:
		k.by.hits += 1
		if k.by.hits % k.hack == 0 and not m.boss and not m.dead:
			m.back = 1.6
	if k.split > 0:
		var n := k.split
		var big := k.skin == "prachtstueck"
		if big:
			sim.ring(m.pos, 95, k.color, 0.4)
			sim.sound.emit("boom")
		for i in n:
			var s := sim._shot(k.by, i * TAU / n + 0.3)
			s.pos = k.pos
			s.seen.append(m)
			if big:
				s.skin = "splitter"
				s.dmg = sim.power(k.by) * 0.9
				s.jumps = 3
				s.sharp = int(k.by.lv["s2"]) * 0.12
				s.life = 0.6
			else:
				s.skin = "bit0"
				s.dmg = sim.power(k.by)
				s.life = 0.4
	if k.jumps > 0:
		k.jumps -= 1
		k.seen.append(m)
		var next := sim._near(k.pos, 170.0, 1, k.seen)
		if next.is_empty():
			return false
		k.target = next[0]
		k.homes = 620.0
		var way := Vector2(k.target.pos.x - k.pos.x, (k.target.pos.y - 14.0 - k.pos.y) / SpaceData.TILT).normalized() * 620.0
		k.vel = Vector2(way.x, way.y * SpaceData.TILT)
		k.dmg *= 0.9 + k.sharp
		k.life = 0.5
		return true
	return false


# --- Bausteine ----------------------------------------------------------------------------------

static func _breath(sim: SpaceSim, h: SpaceSim.Pal, a: float, dmg: float) -> void:
	var dir := Vector2(cos(a), sin(a))
	var far := reach(h)
	sim.effect("atem", h, h.pos, a, far, 0.34)
	for m in sim.mobs.duplicate():
		if m.dead or m.hidden:
			continue
		var q := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / SpaceData.TILT)
		var on := q.dot(dir)
		if on > -10.0 and on < far + m.r and absf(q.dot(Vector2(-dir.y, dir.x))) < BREATH_W + m.r:
			sim._hurt(m, dmg, h, 22)


static func bark(sim: SpaceSim, h: SpaceSim.Pal, at: Vector2, r: float, dmg: float, wild: bool) -> void:
	sim.effect("bellen", h, at, h.look.angle(), r, 0.36).wild = wild
	var push := 34.0 + int(h.lv["s2"]) * 34.0
	for m in sim.mobs.duplicate():
		if m.dead or m.hidden:
			continue
		var q := Vector2(m.pos.x - at.x, (m.pos.y - at.y) / SpaceData.TILT)
		if q.length() < r + m.r:
			sim._hurt(m, dmg, h, push)


## Kettenhieb: halber Kreis vor dem Biker, beim Rundumschlag und mit Vollgas ganz herum
static func _whip(sim: SpaceSim, h: SpaceSim.Pal, a: float, round_: bool, hold: bool, dmg: float, hot: bool) -> void:
	var r := reach(h) * (1.25 if round_ else 1.0)
	var f := sim.effect("kette", h, h.pos, a, r, 0.3 if not hot else 0.2)
	f.wild = hot
	f.whole = round_ or hot
	f.seed = h.shots % 2
	for m in sim.mobs.duplicate():
		if m.dead or m.hidden:
			continue
		var q := Vector2(m.pos.x - h.pos.x, (m.pos.y - h.pos.y) / SpaceData.TILT)
		if q.length() < r + m.r and (f.whole or absf(angle_difference(q.angle(), a)) < 1.35):
			sim._hurt(m, dmg * (CHAIN_BOSS if m.boss else 1.0), h, 80 if hot else 30)
			if hold and not m.boss:
				m.held = 0.5 + int(h.lv["s2"]) * 0.5


static func _bullet(sim: SpaceSim, h: SpaceSim.Pal, a: float, sure: bool) -> void:
	var k := sim._shot(h, a)
	k.len = 17.0
	k.sure = sure
	if sure:
		k.color = Color("#ffd367")
		h.flash = 0.06
		sim.sound.emit("shot_light")


## Betäubungspfeil aus der Agentenuhr
static func _stun_dart(sim: SpaceSim, h: SpaceSim.Pal, m: SpaceSim.Mob, secs: float) -> void:
	var goal := m
	for x in sim._near(h.pos, reach(h), 6):
		if not x.boss and x.hp > goal.hp or goal.boss:
			goal = x
	sim._bolt(h.pos - Vector2(0, 24), goal.pos - Vector2(0, 14), Color("#ff5d7a"), 0.18)
	if not goal.boss:
		goal.held = secs


static func _shard(sim: SpaceSim, h: SpaceSim.Pal, a: float, m: SpaceSim.Mob, dmg: float, jumps: int) -> void:
	var k := sim._shot(h, a)
	k.skin = "splitter"
	k.dmg = dmg
	k.target = m
	k.homes = 620.0
	k.jumps = jumps
	k.sharp = int(h.lv["s2"]) * 0.12


static func _dust(sim: SpaceSim, at: Vector2, by: float) -> void:
	sim.effect("goldstaub", null, at, 0.0, 44.0, 1.1)
	for m in sim._near(at, 60.0, 8):
		slow(m, by, 1.6)
