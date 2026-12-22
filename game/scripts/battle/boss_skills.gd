class_name BossSkills
extends RefCounted
## Fähigkeiten der Bosse (Monster-Baukasten, im Mockup abgestimmt am 16.12.2026). Etwa alle 12 s die
## Haupt-Fähigkeit, ab halbem Leben die Wutphase: Sie startet sofort und wechselt sich danach mit der
## Haupt-Fähigkeit ab. Vor jedem Treffer warnt etwa 1 s lang ein Ring am Boden, der Name steht über dem Boss.
## Ohne Würfeln: Ziele werden reihum gewählt. Gilt im Abenteuer (Modus „level“).

const EVERY := 14.0
const FIRST := 7.0
const WARN := 1.0
## Schleim-Welt: Brut in der Wutphase
const BROOD_EVERY := 6.5
## Werte der Fähigkeiten
const STOMP_STUN := 1.5
const FREEZE_T := 2.5
const STORM_SLOW := 0.3
const STORM_T := 4.0
const ROCK_SECS := 3.0       # Lavabrocken: so viele Sekunden seines Schadens auf einmal
const ROCK_BURN := 0.3
const ROCK_BURN_T := 4.0
const ARMOR_T := 5.0
const ARMOR_TAKEN := 0.5
const WAVE_N := 6
## Dunkelheit: nur Monster ab diesem Anteil der Strecke sind zielbar; Tintenwolke: dahinter so viel Schaden
const DARK_SHARE := 0.45
const INK_SHARE := 0.5
const INK_TAKEN := 0.5

var boss: Enemy
var battle: Battle
var main_id := ""
var main_name := ""
var wut_id := ""
var wut_name := ""
var world := 0
var _cd := FIRST
var _wut := false
## Ab diesem Anteil am Leben ist der Boss in Wut (Challenge „schwer“: von Anfang an)
var _rage_at := 0.5
var _next_wut := false
var _brood_cd := 2.0
var _armor_t := 0.0
var _target_n := 0
## Name der gerade benutzten Fähigkeit, als Schild über dem Boss-Balken (battle_hud.gd)
var banner := ""
var banner_t := 0.0
const BANNER_T := 1.6
## Uhr des Kampfes für diesen Boss (Spukheer: wer in den letzten Sekunden fiel)
var _clock := 0.0
var _deaths: Array = []
## Donnerladung: läuft noch so lange, Leben zu Beginn, Ring am Boden
var _charge_t := 0.0
var _charge_hp := 0.0
var _charge_ring: WarnRing
## Versteckt (Nebelschleier, Nachtflug, Sturzflug)
var _hide_t := 0.0
## Riesenwuchs: so oft schon gewachsen
var _grow_n := 0
## Notreparatur: noch offene Schwellen (Anteil des Lebens)
var _repairs := [0.75, 0.5, 0.25]
## Schwarzes Loch: läuft noch so lange, Kugel um den Boss
var _hole_t := 0.0
var _hole: Node3D
## Glitzerspur: läuft noch so lange
var _trail_t := 0.0
var _trail_cd := 0.0
var _trail: Node3D
var _trail_x := 0.0
var _trail_z0 := 0.0
var _trail_z1 := 0.0


func setup(boss_: Enemy, battle_: Battle, def: Dictionary, level: int) -> void:
	boss = boss_
	battle = battle_
	world = GameData.world_of(level)
	main_id = str(def["main"][0])
	main_name = str(def["main"][1])
	wut_id = str(def["wut"][0])
	wut_name = str(def["wut"][1])
	_rage_at = 1.0 if GameData.challenge == ChallengeData.HARD else 0.5
	if wut_id in ["spukheer", "spukchen"]:
		battle.enemy_killed.connect(_on_killed)


func _on_killed(e: Enemy, _xp: int) -> void:
	if e != boss and not e.is_boss():
		_deaths.append([_clock, e.kind, e.position])


func in_rage() -> bool:
	return _wut


## Schleim-Welt in der Wutphase: die Brut ersetzt das gewohnte Erscheinen der kleinen Monster
func own_brood() -> bool:
	return wut_id == "brut" and _wut


func tick(delta: float) -> bool:
	banner_t = maxf(0.0, banner_t - delta)
	_clock += delta
	var busy := _tick_effects(delta)
	if _armor_t > 0.0:
		_armor_t -= delta
		if _armor_t <= 0.0:
			boss.damage_taken = 1.0
			boss.glow = 0.0
			if is_instance_valid(_lava_skin):
				_lava_skin.fade_out()
			_lava_skin = null
	if boss.is_stunned() or boss.is_held() or boss.is_hacked():
		return false
	if busy:
		return true
	if not _wut and boss.hp <= boss.max_hp * _rage_at:
		_wut = true
		_enter_rage()
	if own_brood():
		_brood_cd -= delta
		if _brood_cd <= 0.0:
			_brood_cd = BROOD_EVERY
			_brood()
	if main_id == "schleimteilung":
		return false   # ihre Haupt-Fähigkeit kommt einmal bei halbem Leben
	if main_id == "notreparatur":
		# Notreparatur bei 75, 50 und 25 % Leben; dazwischen in der Wutphase der Schrottregen im Takt
		while not _repairs.is_empty() and boss.hp <= boss.max_hp * float(_repairs[0]):
			_repairs.pop_front()
			_use(main_id, main_name)
		if not _wut:
			return false
		_cd -= delta
		if _cd <= 0.0:
			_cd = EVERY
			_use(wut_id, wut_name)
		return false
	_cd -= delta
	if _cd <= 0.0:
		_cd = EVERY
		if _wut and _next_wut:
			_use(wut_id, wut_name)
		else:
			_use(main_id, main_name)
		_next_wut = not _next_wut
	return _charge_t > 0.0


func _enter_rage() -> void:
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.25, 0.2), 4.0, 0.4)
	battle.add_shake(0.4)
	if main_id == "schleimteilung":
		_use(main_id, main_name)
		return
	if main_id == "notreparatur":
		_cd = EVERY * 0.5   # erst die Reparatur bei halbem Leben (tick), der Schrottregen kurz danach
		return
	_use(wut_id, wut_name)
	_cd = EVERY * 0.5
	_next_wut = false


func _use(id: String, title: String) -> void:
	MonsterTraits.note(id)
	announce(title)
	match id:
		"schleimteilung":
			_split()
		"stampfer":
			_stomp()
		"zombiewelle":
			_zombie_wave()
		"eisatem":
			_ice_breath()
		"schneesturm":
			_snow_storm()
		"lavabrocken":
			_lava_rock()
		"magmapanzer":
			_magma_armor()
		# Planet 3: Giftsumpf, Kristallhöhle
		"giftwolke":
			_poison_cloud()
		"froschsprung":
			_frog_leap()
		"kristallpanzer":
			_skin(4.0, 0.1, Color(0.45, 0.95, 1.0))
		"splitterregen":
			_fan(7, Color(0.55, 0.95, 1.0), 0.45, "splitter")
		# Planet 4: Steppe, Nebelwald
		"ansturm":
			_charge()
		"kriegsruf":
			_war_cry()
		"nebelschleier":
			_veil()
		"spukgestalten":
			_wisps()
		# Planet 5: Schattenreich, Kristallgipfel
		"schattenklone":
			_clones(2, Color(0.35, 0.1, 0.55))
		"dunkelheit":
			_darkness()
		"kristallregen":
			_crystal_rain()
		"wurmloch":
			_wormhole()
		# Planet 6: Urwald
		"wurzelgriff":
			_grip(1 if world == 10 else 2, "wurzel")
		"rankenschutz":
			_skin(5.0, 0.5, Color(0.45, 1.0, 0.35))
		"wildwuchs":
			_wild_growth()
		# Planet 7: Tiefsee
		"tentakelgriff":
			_grip(1 if world == 12 else 2, "tentakel")
		"tintenwolke":
			_ink()
		"tiefenruf":
			_summon("tentakler", 4, Color(0.4, 0.6, 1.0))
		# Planet 8: Juwelenwelt
		"glitzerspur":
			_glitter_trail()
		"juwelenhaus":
			_jewel_house()
		"splitterschuss":
			_fan(5, Color(1.0, 0.45, 0.85), 0.6, "splitter")
		"edelsteinpanzer":
			_gem_shell()
		# Planet 9: Gewitterwelt
		"blitzschlag":
			_strike(1, 1.5)
		"wirbelsturm":
			_whirlwind()
		"donnerladung":
			_thunder_charge()
		"gewitterwolke":
			_storm_cloud()
		# Planet 10: Schrottwelt
		"notreparatur":
			_repair()
		"schrottregen":
			_scrap_rain()
		"fliessband":
			_conveyor()
		"ueberladung":
			_overload()
		# Planet 11: Himmelsinseln
		"sturzflug":
			_dive()
		"federsturm":
			_fan(7, Color(1.0, 0.92, 0.7), 0.4, "feder")
		"schlafgesang":
			_lullaby()
		"nachtflug":
			_night_flight()
		# Planet 12: Pilzwald
		"sporenflug":
			_spores()
		"pilzkrone":
			_mushroom_crown()
		"sporenstampfer":
			_spore_stomp()
		"riesenwuchs":
			_grow()
		# Planet 13: Mondwelt
		"mondsegen":
			_moon_blessing(world == 25)
		"spukheer":
			_ghost_army()
		# Kinderbosse (Welten 25, 27, 29; 17.12.2026): abgeschwächte Fassungen der großen Bosse
		"mondsegen_klein":
			_moon_blessing(false, MOON_HEAL_KID, "mondsegen_klein")
		"spukchen":
			_ghost_army(GHOST_KID, 2, "spukchen")
		# Planet 14: Tempelwelt
		"steinhaut":
			_stone_skin()
		"steinhaut_klein":
			_stone_skin(STONE_T_KID, STONE_STUN_KID, "steinhaut_klein")
		"tempelwache":
			_summon("panzerkaefer", 1, Color(0.95, 0.62, 0.3))
		"tempelwaechter":
			_summon("panzerkaefer", 2, Color(0.75, 0.68, 0.5))
		"tempelfluch":
			_temple_curse()
		# Planet 15: Schlund
		"schwarzes_loch":
			_black_hole()
		"ereignishorizont":
			_event_horizon()
		"schwarzes_loechlein":
			_black_hole(HOLE_T_KID, HOLE_SHARE_KID)
		"mini_horizont":
			_event_horizon(false)
		"sternenfresser":
			_star_eater()
		# Planet 16: Schlangenhöhle
		"giftspucke":
			_venom_spit()
		"eier_legen":
			_eggs()
		"hypnose":
			_hypnosis()
		"spiegelbilder":
			_clones(2, Color(0.85, 0.6, 1.0))


func _alive() -> bool:
	return is_instance_valid(boss) and boss.alive and battle.running


## Name der Fähigkeit als Schild über dem Boss-Balken, dazu ein kurzes Aufleuchten am Boss
func announce(title: String) -> void:
	banner = title
	banner_t = BANNER_T
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.85, 0.4), 2.2, 0.2)


# --- Schleim-Welt ---------------------------------------------------------------

## Schleimteilung: zwei große Schleime lösen sich vom Boss
func _split() -> void:
	for k in 2:
		var p := boss.position + Vector3(1.6 if k == 0 else -1.6, 0.0, 0.8)
		p.x = clampf(p.x, -3.4, 3.4)
		p.y = 0.0
		var e := battle.spawn_enemy("schleimling", p)
		e.max_hp *= 4.0
		e.hp = e.max_hp
		e.size *= 1.6
		e.scale *= 1.6
		e.dps *= 2.5
		e.xp = 3
		Fx.burst(battle, p + Vector3(0, 0.8, 0), Color(1.0, 0.45, 0.85), 18, 4.0, 0.12, 0.5)
	Sfx.play("pop", 0.1)


## Brut: Der Boss spuckt drei Schleimlinge aus dem Mund, sie fliegen im Bogen nach vorn
func _brood() -> void:
	MonsterTraits.note("brut")
	announce(wut_name)
	var from := boss.global_position + Vector3(0, boss.top_height() * 0.6, 0.4)
	var kind := str(boss.data.get("minion", "schleimling"))
	for k in 3:
		var to := Vector3(clampf(boss.position.x + (k - 1) * 1.5, -3.6, 3.6), 0.0, boss.position.z + 1.6 + 0.3 * k)
		_lob(from, to, 0.55 + 0.08 * k, Color(1.0, 0.5, 0.85), 0.22, func() -> void:
			if battle.running:
				battle.spawn_enemy(kind, to)
				Fx.burst(battle, to + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.85), 10, 2.6, 0.08, 0.35))


## Etwas im Bogen werfen (Brut, Lavabrocken)
func _lob(from: Vector3, to: Vector3, t: float, col: Color, r: float, hit: Callable) -> void:
	var ball := Fx.sphere(r, Fx.shared_glow(col), 10, 5)
	battle.add_child(ball)
	ball.global_position = from
	Fx.over_wall(ball)
	var h := 1.5 + from.distance_to(to) * 0.18
	var tw := ball.create_tween()
	tw.tween_method(func(p: float) -> void:
		ball.global_position = from.lerp(to, p) + Vector3(0, sin(p * PI) * h, 0), 0.0, 1.0, t)
	tw.tween_callback(func() -> void:
		hit.call()
		ball.queue_free())


# --- Zombie-Kolonie --------------------------------------------------------------

## Stampfer: holt mit dem Fuß aus (roter Ring), stampft – alle Helden kurz betäubt
func _stomp() -> void:
	var at := boss.position
	WarnRing.spawn(battle, at, 2.6, WARN, Color(1.0, 0.22, 0.18), func() -> void:
		if not _alive():
			return
		battle.add_shake(0.9)
		Sfx.play("boom", 0.1)
		Fx.flash(battle, boss.global_position + Vector3(0, 0.3, 0), Color(1.0, 0.55, 0.3), 4.5, 0.35)
		for k in 8:
			var d := Vector3(cos(k * TAU / 8.0), 0.0, sin(k * TAU / 8.0)) * 2.0
			Fx.burst(battle, boss.global_position + d + Vector3(0, 0.2, 0), Color(0.55, 0.45, 0.35), 5, 2.5, 0.1, 0.5)
		for h in battle.heroes:
			if is_instance_valid(h):
				if h.stun(STOMP_STUN):
					MonsterTraits.note("held_betaeubt"))


## Zombiewelle: der Boden reißt auf, sechs Krabbler kriechen heraus
func _zombie_wave() -> void:
	var c := boss.position + Vector3(0, 0, 2.4)
	c.x = clampf(c.x, -2.4, 2.4)
	c.y = 0.0
	WarnRing.spawn(battle, c, 2.2, WARN, Color(0.75, 0.5, 0.25), func() -> void:
		if not _alive():
			return
		battle.add_shake(0.5)
		var kind := str(boss.data.get("minion", "krabbler"))
		for k in WAVE_N:
			var p := c + Vector3(cos(k * TAU / WAVE_N), 0.0, sin(k * TAU / WAVE_N)) * 1.4
			p.x = clampf(p.x, -3.8, 3.8)
			battle.spawn_enemy(kind, p)
			Fx.burst(battle, p + Vector3(0, 0.2, 0), Color(0.5, 0.4, 0.3), 8, 2.8, 0.1, 0.5))


# --- Frostmond -------------------------------------------------------------------

## Eisatem: atmet über einen Helden (reihum), der steckt 2,5 s im Eisblock
func _ice_breath() -> void:
	var list: Array[Hero] = []
	for h in battle.heroes:
		if is_instance_valid(h):
			list.append(h)
	if list.is_empty():
		return
	_target_n += 1
	var h: Hero = list[_target_n % list.size()]
	WarnRing.spawn(battle, h.global_position, 1.3, WARN, Color(0.25, 0.65, 1.0), func() -> void:
		if not _alive() or not is_instance_valid(h):
			return
		var from := boss.global_position + Vector3(0, boss.top_height() * 0.7, 0.5)
		var to := h.global_position + Vector3(0, 1.0, 0)
		MonsterFx.frost_breath(battle, from, to)
		if h.stun(FREEZE_T, true):
			MonsterTraits.note("held_eingefroren"))


## Schneesturm: alle Helden schießen 4 s lang 30 % langsamer
func _snow_storm() -> void:
	for h in battle.heroes:
		if is_instance_valid(h):
			h.slow(STORM_SLOW, STORM_T, Color(0.85, 0.95, 1.0))
	var b := battle
	var tw := b.create_tween()
	for i in 10:
		tw.tween_callback(func() -> void:
			if not is_instance_valid(b) or not b.running:
				return
			for k in 4:
				var p := Vector3(-3.6 + 2.4 * k + 0.7 * (i % 2), 1.6 + 0.4 * (k % 2), -18.0 + 2.0 * i)
				Fx.burst(b, p, Color(0.95, 0.98, 1.0), 6, 2.2, 0.06, 0.7))
		tw.tween_interval(STORM_T / 10.0)


# --- Lava-Kolonie ----------------------------------------------------------------

## Lavabrocken: wirft aus der Ferne einen glühenden Brocken auf die Mauer, die danach brennt
func _lava_rock() -> void:
	var x := clampf(boss.position.x, -3.0, 3.0)
	var to := Vector3(x, 0.0, Battle.FENCE_Z - 0.9)
	var dmg := boss.dps * ROCK_SECS
	var burn := boss.dps * ROCK_BURN
	var b := battle
	WarnRing.spawn(b, to, 1.3, WARN, Color(1.0, 0.35, 0.1), Callable())
	_lob(boss.global_position + Vector3(0, boss.top_height() * 0.8, 0), to + Vector3(0, 0.4, 0), WARN, Color(1.0, 0.45, 0.1), 0.38, func() -> void:
		if not b.running:
			return
		b.damage_fence(dmg)
		b.burn_wall(burn, ROCK_BURN_T, x)
		b.add_shake(0.5)
		Sfx.play("boom", 0.1)
		MonsterFx.explosion(b, to + Vector3(0, 0.5, 0), Color(1.0, 0.45, 0.08), 1.3))


## Magmapanzer: glüht 5 s lang auf und nimmt nur halben Schaden
## Lavahaut während des Magmapanzers (ShieldBubble mit lava = true)
var _lava_skin: ShieldBubble


func _magma_armor() -> void:
	_skin(ARMOR_T, ARMOR_TAKEN, Color(1.0, 0.45, 0.05), true)


## Panzer, Schutz oder Haus: eine Weile weniger Schaden (taken = Anteil, der noch ankommt), Haut in der Farbe
func _skin(t: float, taken: float, col: Color, lava := false) -> void:
	_armor_t = t
	boss.damage_taken = taken
	boss.glow_col = col
	boss.glow = 1.0
	Fx.flash(battle, boss.aim_point(), col, 4.0, 0.4)
	MonsterFx.sparkle(battle, boss.aim_point(), col, 16, boss.radius())
	if is_instance_valid(_lava_skin):
		_lava_skin.fade_out()
	_lava_skin = ShieldBubble.attach(boss, lava, Color(0, 0, 0, 0) if lava else col)
	_hit("panzer")


# --- Hilfen für die Welten 5–32 --------------------------------------------------

## Wirkung ist eingetreten (für die Prüfung tests/boss_check.gd)
func _hit(id: String) -> void:
	MonsterTraits.note("wirkt_" + id)


func _heroes() -> Array[Hero]:
	var list: Array[Hero] = []
	for h in battle.heroes:
		if is_instance_valid(h):
			list.append(h)
	return list


## Die nächsten n Helden der Reihe (ohne Würfeln)
func _next_heroes(n: int) -> Array[Hero]:
	var list := _heroes()
	var out: Array[Hero] = []
	if list.is_empty():
		return out
	for k in mini(n, list.size()):
		_target_n += 1
		out.append(list[_target_n % list.size()])
	return out


## Später ausführen, solange der Boss lebt (Tween am Boss)
func _after(t: float, fn: Callable) -> void:
	var tw := boss.create_tween()
	tw.tween_interval(t)
	tw.tween_callback(func() -> void:
		if _alive():
			fn.call())


func _others() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for e in battle.enemies:
		if is_instance_valid(e) and e.alive and e != boss and not e.is_boss():
			out.append(e)
	return out


func _front_z(e: Enemy) -> float:
	return Battle.FENCE_Z - (0.3 + e.radius())


## Ein Monster der Welt neben dem Boss rufen, es taucht mit einer Staubwolke auf
func _summon(kind: String, n: int, col: Color) -> void:
	for k in n:
		var side := (k % 2) * 2 - 1
		var p := boss.position + Vector3(side * (1.4 + 0.5 * (k / 2)), 0.0, 1.0 + 0.6 * (k / 2))
		p.x = clampf(p.x, -3.6, 3.6)
		p.z = minf(p.z, Battle.FENCE_Z - 2.0)
		p.y = 0.0
		MonsterFx.puff(battle, p, col, 0.9, true)
		battle.spawn_later(kind, p)
	MonsterFx.ring(battle, boss.position, 2.4, col)
	battle.add_shake(0.25)
	_hit("ruf")


## Fächer aus Geschossen auf die Mauer (Splitterregen, Splitterschuss, Federsturm): secs = Sekunden Schaden je Treffer
func _fan(n: int, col: Color, secs: float, style: String) -> void:
	var from := boss.global_position + Vector3(0, boss.top_height() * 0.7, 0.4)
	var dmg := boss.dps * secs
	var b := battle
	for k in n:
		var x := -3.3 + 6.6 * float(k) / float(maxi(1, n - 1))
		var to := Vector3(x, 0.7, Battle.FENCE_Z - 0.2)
		var delay := 0.06 * k
		boss.create_tween().tween_interval(delay).finished.connect(func() -> void:
			if not b.running:
				return
			MonsterFx.stream(b, from, to, col, 0.45, 0.35 if style == "feder" else 0.3, func() -> void:
				if not b.running:
					return
				b.damage_fence(dmg)
				if style == "feder":
					MonsterFx.puff(b, to, col, 0.45, false)
				else:
					MonsterFx.shatter(b, to, col, 0.35)
				_hit("faecher")))
	Sfx.play("pop", 0.1)


## Blitz von oben auf einen Punkt
func _bolt(at: Vector3, col := Color(0.6, 0.85, 1.0)) -> void:
	var pts: Array[Vector3] = [at + Vector3(0.4, 9.0, -1.0), at + Vector3(-0.3, 5.5, -0.4), at + Vector3(0.25, 2.5, 0.0), at + Vector3(0, 0.3, 0)]
	Fx.lightning(battle, pts, col)
	Fx.flash(battle, at + Vector3(0, 0.6, 0), col, 2.6, 0.25)
	MonsterFx.sparkle(battle, at + Vector3(0, 0.3, 0), col, 12, 0.5, 2.4)
	MonsterFx.ring(battle, at, 1.0, col)
	Sfx.play("boom", 0.1, -6.0)


## Wolkenfeld über der Bahn zwischen den Anteilen p0 und p1 der Strecke (Dunkelheit, Tinte, Giftwolke)
func _cloud_field(p0: float, p1: float, col: Color, t: float, alpha := 0.75) -> void:
	var z0 := Battle.FENCE_Z + battle.spawn_z() * (1.0 - p0)
	var z1 := Battle.FENCE_Z + battle.spawn_z() * (1.0 - p1)
	# eigenes Teilchenfeld (MonsterFx._one_shot räumt nach seiner Lebensdauer ab, das Feld bleibt aber länger)
	var f := CPUParticles3D.new()
	f.amount = int(18 + absf(z1 - z0) * 1.6)
	f.lifetime = 1.6
	f.local_coords = false
	f.use_fixed_seed = true
	Fx._seed += 1
	f.seed = Fx._seed
	f.anim_offset_max = 1.0
	f.draw_order = CPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	battle.add_child(f)
	f.global_position = Vector3(0, 0.9, (z0 + z1) * 0.5)
	f.preprocess = 0.8
	f.mesh = MonsterFx._cloud_quad(3.2, false)
	f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	f.emission_box_extents = Vector3(4.6, 0.6, absf(z1 - z0) * 0.5)
	f.direction = Vector3(0, 0.3, 1)
	f.spread = 60.0
	f.initial_velocity_min = 0.2
	f.initial_velocity_max = 0.7
	f.gravity = Vector3.ZERO
	f.angle_max = 360.0
	f.angular_velocity_min = -25.0
	f.angular_velocity_max = 25.0
	f.scale_amount_curve = Fx3D._curve([Vector2(0, 0.6), Vector2(0.5, 1.1), Vector2(1, 1.4)])
	f.color_ramp = Fx3D._ramp([Color(col.r, col.g, col.b, 0.0), Color(col.r, col.g, col.b, alpha), Color(col.r, col.g, col.b, alpha * 0.8), Color(col.r, col.g, col.b, 0.0)], [0.0, 0.25, 0.7, 1.0])
	f.emitting = true
	var tw := f.create_tween()
	tw.tween_interval(t)
	tw.tween_callback(func() -> void: f.emitting = false)
	tw.tween_interval(1.8)
	tw.tween_callback(f.queue_free)


## Laufende Wirkungen; true = der Boss steht still
func _tick_effects(delta: float) -> bool:
	if _hide_t > 0.0:
		_hide_t -= delta
		boss._hidden_t = maxf(boss._hidden_t, 0.05)
		if _hide_t <= 0.0:
			boss._hidden_t = 0.0
			boss._hide_kind = ""
			boss._visual.visible = true
			MonsterFx.sparkle(battle, boss.aim_point(), Color(0.85, 0.9, 1.0), 16, boss.radius())
		elif boss._hide_kind == "nebel":
			boss._visual.visible = fmod(boss._t * 10.0, 2.0) < 0.35
	if _hole_t > 0.0:
		_hole_t -= delta
		if is_instance_valid(_hole):
			_hole.rotation.y += delta * 5.0
			_hole.scale = Vector3.ONE * (1.0 + 0.08 * sin(boss._t * 9.0))
		if _hole_t <= 0.0:
			_release_hole()
	if _trail_t > 0.0:
		_trail_t -= delta
		_place_trail()
		_trail_cd -= delta
		if _trail_cd <= 0.0:
			_trail_cd = 0.2
			# Glitzer an zufälligen Stellen der Bahn
			for k in 5:
				var at := Vector3(_trail_x + randf_range(-0.5, 0.5) * TRAIL_W, 0.25, lerpf(_trail_z0, _trail_z1, randf()))
				MonsterFx.sparkle(battle, at, [TRAIL_COL, Color(1.0, 1.0, 1.0), TRAIL_GOLD][k % 3], 3, 0.3, 0.6)
			for e in _others():
				if absf(e.position.x - _trail_x) < TRAIL_W * 0.5 + 0.4 and e.position.z > _trail_z0 - 1.0 and e.position.z < _trail_z1:
					if e.boost_t <= 0.0:
						MonsterFx.sparkle(battle, e.aim_point(), TRAIL_COL, 5, e.radius())
						_hit("glitzerspur")
					e.boost = maxf(e.boost, 0.3)
					e.boost_t = maxf(e.boost_t, 1.0)
	if boss._charging and not boss.attacking:
		_trail_cd -= delta
		if _trail_cd <= 0.0:
			_trail_cd = 0.1
			MonsterFx.puff(battle, boss.position - Vector3(0, 0, boss.radius()), Color(0.75, 0.62, 0.5), 0.8, false)
	if _charge_t > 0.0:
		_charge_t -= delta
		_trail_cd -= delta
		if _trail_cd <= 0.0:
			# Je näher die Entladung, desto dichter knistern die Blitzbögen
			var f := 1.0 - _charge_t / CHARGE_T
			_trail_cd = lerpf(0.16, 0.07, f)
			var r := boss.radius() * lerpf(1.1, 1.6, f)
			for k in 2:
				var a := boss._t * 7.0 + PI * k
				MonsterFx.zap(battle, boss.aim_point() + Vector3(cos(a) * r, 0.8, sin(a) * r), boss.aim_point() + Vector3(cos(a + 2.2) * r, -0.4, sin(a + 2.2) * r), Color(0.6, 0.85, 1.0))
			if randf() < 0.35:
				MonsterFx.sparkle(battle, boss.aim_point(), Color(0.75, 0.9, 1.0), 6, r, 1.4)
			boss.glow = 0.7 + 0.6 * f
		if _charge_hp - boss.hp >= boss.max_hp * CHARGE_BREAK:
			_break_charge()
			return false
		if _charge_t <= 0.0:
			_discharge()
		return true
	return false


# --- Planet 3: Giftsumpf (Giftkröte), Kristallhöhle (Kristallkäfer) ---------------

const POISON_SLOW := 0.4
const POISON_T := 4.0
const FROG_STUN := 2.0


## Giftwolke: grüne Wolken quellen über die Helden, alle schießen 4 s lang 40 % langsamer
func _poison_cloud() -> void:
	var from := boss.global_position + Vector3(0, boss.top_height() * 0.6, 0.6)
	for h in _heroes():
		var at := h.global_position + Vector3(0, 1.1, 0)
		MonsterFx.stream(battle, from, at, Battle.POISON_COL, 0.6, 0.9, func() -> void:
			if not is_instance_valid(h):
				return
			MonsterFx.puff(battle, at, Battle.POISON_COL, 1.1, false)
			h.slow(POISON_SLOW, POISON_T, Battle.POISON_COL)
			_hit("giftwolke"))
	_cloud_field(0.88, 1.0, Battle.POISON_COL, POISON_T, 0.35)


## Froschsprung: großer Satz nach vorn, beim Aufprall sind alle Helden 2 s betäubt
func _frog_leap() -> void:
	var to := boss.position + Vector3(0, 0, 4.0 * battle.z_scale)
	to.z = minf(to.z, _front_z(boss))
	to.y = 0.0
	WarnRing.spawn(battle, to, 2.6, 0.9, Color(0.5, 1.0, 0.2), Callable())
	boss.leap(to, 0.9, 4.0)
	_after(0.9, func() -> void:
		battle.add_shake(1.0)
		Sfx.play("boom", 0.1)
		MonsterFx.puff(battle, boss.position, Color(0.45, 0.7, 0.3), 2.0, true)
		MonsterFx.ring(battle, boss.position, 3.2, Color(0.5, 1.0, 0.2))
		for h in _heroes():
			if h.stun(FROG_STUN):
				MonsterTraits.note("held_betaeubt")
		_hit("froschsprung"))


# --- Planet 4: Steppe (Nashorn-Krieger), Nebelwald (Nebelgeist) -------------------

const CRY_BOOST := 0.4
const CHARGE_BOOST := 1.0
const CRY_T := 5.0
const VEIL_T := 2.5
const WISP_SLOW := 0.4
const WISP_T := 3.0


## Ansturm: senkt den Kopf und rennt bis zur Mauer, harter Aufprall (steht er schon dort: rammt sofort)
func _charge() -> void:
	boss.glow_col = Color(1.0, 0.3, 0.1)
	boss.glow = 0.9
	MonsterFx.puff(battle, boss.position, Color(0.75, 0.62, 0.45), 1.4, true)
	if boss.attacking:
		boss._ram()
		_hit("ansturm")
		return
	boss._charging = true
	boss.boost = CHARGE_BOOST   # dazu der Ansturm-Faktor der Monster: rund 3,6-mal so schnell (Labor 17.12.)
	boss.boost_t = 8.0
	var tw := boss.create_tween()
	tw.tween_interval(0.2)
	tw.tween_callback(func() -> void:
		_watch_ram())


## wartet, bis der Ansturm an der Mauer ankommt (Enemy._ram setzt _charging zurück)
func _watch_ram() -> void:
	if not _alive():
		return
	if boss._charging:
		_after(0.2, _watch_ram)
		return
	boss.glow = 0.0
	boss.boost_t = 0.0
	_hit("ansturm")


## Kriegsruf: alle Monster laufen 5 s lang schneller, rote Kreise am Boden
func _war_cry() -> void:
	battle.add_shake(0.5)
	Sfx.play("boom", 0.1, -6.0)
	MonsterFx.ring(battle, boss.position, 3.5, Color(1.0, 0.3, 0.15))
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.35, 0.15), 4.0, 0.35)
	var n := 0
	for e in _others():
		e.boost = maxf(e.boost, CRY_BOOST)
		e.boost_t = maxf(e.boost_t, CRY_T)
		if n < 10:
			MonsterFx.sparkle(battle, e.aim_point(), Color(1.0, 0.4, 0.2), 6, e.radius(), 2.0)
			n += 1
	_hit("kriegsruf")


## Nebelschleier: löst sich in Nebel auf, 2,5 s lang nicht zu treffen
func _veil() -> void:
	_hide_t = VEIL_T
	boss._hide_kind = "nebel"
	boss._hidden_t = VEIL_T
	for k in 3:
		MonsterFx.puff(battle, boss.position + Vector3((k - 1) * 0.9, boss.size * 0.6, 0), Color(0.82, 0.85, 0.92), 1.4, false)
	_hit("nebelschleier")


## Spukgestalten: drei Irrlichter stürzen sich auf die Helden, die schießen 3 s langsamer
func _wisps() -> void:
	var from := boss.aim_point() + Vector3(0, 1.0, 0)
	var k := 0
	for h in _next_heroes(3):
		var at := h.global_position + Vector3(0, 1.3, 0)
		var delay := 0.25 * k
		k += 1
		_after(delay, func() -> void:
			MonsterFx.stream(battle, from, at, Color(0.7, 0.9, 1.0), 0.55, 0.55, func() -> void:
				if not is_instance_valid(h):
					return
				MonsterFx.sparkle(battle, at, Color(0.75, 0.92, 1.0), 12, 0.4, 1.0)
				h.slow(WISP_SLOW, WISP_T, Color(0.6, 0.85, 1.0))
				_hit("spukgestalten")))


# --- Planet 5: Schattenreich (Schattenwesen), Kristallgipfel (Kristallriese) ------

const CLONE_HP := 0.08
const DARK_T := 3.0
const CRYSTAL_STUN := 1.0
const WORMHOLE := 3.0


## Schattenklone, Spiegelbilder: zwei schwache Abbilder des Bosses
func _clones(n: int, col: Color) -> void:
	for k in n:
		var p := boss.position + Vector3((1.8 if k % 2 == 0 else -1.8), 0.0, 0.5)
		p.x = clampf(p.x, -3.4, 3.4)
		p.y = 0.0
		MonsterFx.portal(battle, p, col, 0.8)
		var e := battle.spawn_enemy(boss.kind, p)
		e.skills = null
		e.data = e.data.duplicate()
		e.data["tier"] = "stark"   # kein Boss: kein Balken, keine Begleiter
		e.max_hp = boss.max_hp * CLONE_HP
		e.hp = e.max_hp
		e.dps = boss.dps * 0.4
		e.xp = 0
		e.scale *= 0.72
		e.size *= 0.72
		e.glow_col = col
		e.glow = 0.7
	_hit("klone")


## Dunkelheit: 3 s lang ist es hinten auf der Bahn finster, nur Monster nahe der Mauer sind zu treffen
func _darkness() -> void:
	battle.dark_t = DARK_T
	_cloud_field(0.0, DARK_SHARE, Color(0.04, 0.02, 0.08), DARK_T, 0.9)
	Fx.flash(battle, boss.aim_point(), Color(0.3, 0.1, 0.5), 5.0, 0.4)
	_hit("dunkelheit")


## Kristallregen: über jedem Helden ein Warnring, dann fällt ein Kristall – kurz betäubt
func _crystal_rain() -> void:
	for h in _heroes():
		var at := h.global_position
		WarnRing.spawn(battle, at, 1.0, WARN, Color(0.55, 0.9, 1.0), Callable())
		_lob(at + Vector3(0.6, 8.0, -1.5), at + Vector3(0, 1.2, 0), WARN, Color(0.6, 0.95, 1.0), 0.3, func() -> void:
			if not is_instance_valid(h):
				return
			MonsterFx.shatter(battle, at + Vector3(0, 1.2, 0), Color(0.6, 0.95, 1.0), 0.6)
			if h.stun(CRYSTAL_STUN):
				MonsterTraits.note("held_betaeubt")
			_hit("kristallregen"))


## Wurmloch: alle Monster werden 3 m nach vorn gerissen
func _wormhole() -> void:
	MonsterFx.portal(battle, boss.position + Vector3(0, 0, 1.5), Color(0.75, 0.35, 1.0), 1.4)
	_push_all(WORMHOLE, Color(0.75, 0.35, 1.0))
	_hit("wurmloch")


## Alle Monster ein Stück nach vorn (Wurmloch, Wirbelsturm, Ereignishorizont)
func _push_all(dist: float, col: Color) -> void:
	var n := 0
	for e in _others():
		if e.flying or e.seed_t > 0.0:
			continue
		var nz := minf(e.position.z + dist * battle.z_scale, _front_z(e))
		if nz <= e.position.z:
			continue
		if n < 8:
			MonsterFx.sparkle(battle, e.aim_point(), col, 6, e.radius(), 0.8)
			n += 1
		e.position.z = nz


# --- Planet 6: Urwald (Urwaldriese) -----------------------------------------------

const GRIP_ROOT_T := 3.0
const GRIP_TENTACLE_T := 2.0


## Wurzelgriff / Tentakelgriff: Wurzeln oder Tentakel schießen aus dem Boden und halten Helden fest
func _grip(n: int, style: String) -> void:
	var col := Color(0.55, 0.85, 0.3) if style == "wurzel" else Color(0.7, 0.35, 0.95)
	var t := GRIP_ROOT_T if style == "wurzel" else GRIP_TENTACLE_T
	var k := 0
	for h in _next_heroes(n):
		var delay := 1.2 * k if style == "tentakel" else 0.0
		k += 1
		_after(delay, func() -> void:
			if not is_instance_valid(h):
				return
			var at := h.global_position
			WarnRing.spawn(battle, at, 0.9, WARN, col, func() -> void:
				if not _alive() or not is_instance_valid(h):
					return
				_grip_fx(h, col, t, style)
				if h.stun(t):
					MonsterTraits.note("held_festgehalten")
				_hit(style + "griff")))


## Ranken oder Tentakel wachsen um den Helden: fünf dicke Arme schießen aus dem Boden, krümmen sich über ihm zu
## einem Käfig (Ranken mit Blättern, Tentakel mit Saugnäpfen), wiegen sich und ziehen sich wieder zurück
func _grip_fx(h: Hero, col: Color, t: float, style: String) -> void:
	var root := Node3D.new()
	battle.add_child(root)
	root.global_position = h.global_position
	var wurzel := style == "wurzel"
	var m := Fx.mat(col.darkened(0.45) if wurzel else col.darkened(0.2), 0.2, 0.0, 0.7)
	var m2 := Fx.mat(col.darkened(0.2) if wurzel else col.lightened(0.35), 0.35, 0.0, 0.6)
	var leaf := Fx.mat(Color(0.35, 0.85, 0.25), 0.4, 0.0, 0.6)
	var tip := Fx.glow_mat(col.lightened(0.35), 0.95)
	const SEGS := 9
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		var arm := Node3D.new()
		arm.rotation.y = -a
		root.add_child(arm)
		for k in SEGS:
			var f := float(k) / float(SEGS - 1)
			# Bogen: erst nach außen, dann über den Helden nach innen
			var x := 0.62 + 0.18 * sin(f * PI) - 0.75 * f * f
			var y := 1.9 * f
			var r := lerpf(0.17, 0.05, f) if wurzel else lerpf(0.2, 0.045, f)
			var seg := Fx.sphere(r, tip if k == SEGS - 1 else (m if k % 2 == 0 else m2), 10, 5)
			seg.position = Vector3(x, y, 0)
			seg.scale = Vector3(1.0, 1.35, 1.0)
			arm.add_child(seg)
			if wurzel and k in [2, 5]:
				var l := Fx.sphere(0.13, leaf, 8, 4)
				l.position = Vector3(x + 0.12, y, 0.08)
				l.scale = Vector3(1.4, 0.35, 0.8)
				l.rotation.z = 0.6
				arm.add_child(l)
			elif not wurzel and k % 2 == 1 and k < SEGS - 1:
				var cup := Fx.sphere(r * 0.45, m2, 8, 4)
				cup.position = Vector3(x - r * 0.8, y, 0)
				arm.add_child(cup)
		arm.scale = Vector3(1, 0.01, 1)
		var tw := arm.create_tween()
		tw.tween_interval(0.05 * i)
		tw.tween_property(arm, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var sway := 0.12 if wurzel else 0.22
		var n := maxi(1, int(t / 0.5))
		for j in n:
			tw.tween_property(arm, "rotation:z", sway * (1.0 if j % 2 == 0 else -1.0), (t - 0.35) / n).set_trans(Tween.TRANS_SINE)
		tw.tween_property(arm, "scale", Vector3(1, 0.01, 1), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	Fx.over_wall(root)
	MonsterFx.puff(battle, h.global_position, Color(0.5, 0.4, 0.3) if wurzel else Color(0.35, 0.3, 0.6), 1.1, true)
	MonsterFx.ring(battle, h.global_position, 0.9, col)
	root.create_tween().tween_interval(t + 0.6).finished.connect(root.queue_free)


## Wildwuchs: heilt sich um 15 % und lässt Ranklinge und Blütenschnapper wachsen
func _wild_growth() -> void:
	_heal(boss, 0.15)
	_summon("rankling", 4, Color(0.45, 0.85, 0.3))
	_summon("bluetenschnapper", 2, Color(1.0, 0.5, 0.7))
	_hit("wildwuchs")


func _heal(e: Enemy, share: float) -> void:
	e.hp = minf(e.max_hp, e.hp + e.max_hp * share)
	MonsterFx.sparkle(battle, e.aim_point(), Enemy.HEAL_COL, 14 if e.is_boss() else 6, e.radius())


## Lichtsäule: ein leuchtender Mantel wächst am Monster hoch, drei Ringe steigen auf und verblassen
func _aura(e: Enemy, col: Color, t := 1.2) -> void:
	var root := Node3D.new()
	battle.add_child(root)
	root.global_position = e.global_position
	var r := e.radius() * 1.2
	var h := maxf(1.2, (e.aim_point().y - e.global_position.y) * 2.1)
	var stem := Node3D.new()
	root.add_child(stem)
	var cyl := Fx.cylinder(r * 0.8, r, 1.0, Fx.glow_mat(col, 0.3), 24)
	(cyl.mesh as CylinderMesh).cap_top = false
	(cyl.mesh as CylinderMesh).cap_bottom = false
	cyl.position.y = 0.5
	stem.add_child(cyl)
	stem.scale = Vector3(1.0, 0.01, 1.0)
	var rings: Array[MeshInstance3D] = []
	for k in 3:
		var ring := Fx.torus(r * 0.92, r * 1.05, Fx.glow_mat(col.lightened(0.35), 0.95))
		ring.visible = false
		root.add_child(ring)
		rings.append(ring)
	Fx.over_wall(root)
	var tw := root.create_tween().set_parallel()
	tw.tween_property(stem, "scale:y", h, t * 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(cyl.material_override, "albedo_color:a", 0.0, t * 0.45).set_delay(t * 0.55)
	for k in 3:
		var ring := rings[k]
		var d := t * 0.18 * k
		tw.tween_callback(func() -> void: ring.visible = true).set_delay(d)
		tw.tween_property(ring, "position:y", h, t * 0.6).set_delay(d).set_trans(Tween.TRANS_SINE)
		tw.tween_property(ring, "scale", Vector3.ONE * 0.55, t * 0.6).from(Vector3.ONE * 1.25).set_delay(d)
		tw.tween_property(ring.material_override, "albedo_color:a", 0.0, t * 0.35).set_delay(d + t * 0.3)
	tw.chain().tween_callback(root.queue_free)
	MonsterFx.sparkle(battle, e.aim_point(), col.lightened(0.4), 10 if e.is_boss() else 5, r, 2.2)


# --- Planet 7: Tiefsee (Tiefseekrake) ---------------------------------------------

const INK_T := 4.0


## Tintenwolke: die hintere Hälfte der Bahn liegt 4 s lang in Tinte, Treffer dort machen halben Schaden
func _ink() -> void:
	battle.ink_t = INK_T
	_cloud_field(0.0, INK_SHARE, Color(0.06, 0.05, 0.22), INK_T, 0.8)
	MonsterFx.puff(battle, boss.aim_point(), Color(0.1, 0.08, 0.3), 2.0, false)
	_hit("tintenwolke")


# --- Planet 8: Juwelenwelt (Juwelenschnecke, Edelsteingolem) ----------------------

const TRAIL_T := 5.0
const TRAIL_W := 2.2
const TRAIL_LEN := 9.0
const TRAIL_GROW := 0.9
const TRAIL_ROWS := 16
const TRAIL_SHARDS := 8
const TRAIL_GEMS := 10
const TRAIL_COL := Color(1.0, 0.6, 0.88)
const TRAIL_GOLD := Color(1.0, 0.8, 0.35)
const TRAIL_TILE_COLS := [Color(0.95, 0.42, 0.78), Color(0.78, 0.18, 0.6), Color(0.55, 0.3, 0.92), Color(0.92, 0.3, 0.55)]
const TRAIL_SHARD_COLS := [Color(1.0, 0.38, 0.8), Color(0.66, 0.36, 1.0), Color(1.0, 0.72, 0.94)]
const TRAIL_GEM_COLS := [Color(1.0, 0.3, 0.75), Color(0.3, 0.85, 1.0), Color(0.65, 0.4, 1.0)]
const HOUSE_T := 5.0
const GEM_SHELL := 0.15


## Glitzerspur: die Schnecke legt vor sich ein Pflaster aus Rosenkristall aus, bis kurz vor die Mauer –
## Rauten mit Facetten, Goldrand mit Nieten, Kristallsplitter an den Seiten wie an der Brücke,
## schwebende Edelsteine und eine Glanzwelle, die immer wieder darüberläuft. Monster darauf laufen 30 % schneller.
func _glitter_trail() -> void:
	_trail_t = TRAIL_T
	_trail_cd = 0.0
	_trail_x = boss.position.x
	_trail_z0 = boss.position.z
	_trail_z1 = maxf(_trail_z0 + 1.0, minf(_trail_z0 + TRAIL_LEN * battle.z_scale, Battle.FENCE_Z - 1.6))
	MonsterFx.sparkle(battle, boss.aim_point(), TRAIL_COL, 18, boss.radius())
	Fx.flash(battle, boss.aim_point(), TRAIL_COL, 3.0, 0.3)
	if is_instance_valid(_trail):
		_trail.queue_free()
	_trail = Node3D.new()
	battle.add_child(_trail)
	_trail.position = Vector3(_trail_x, 0.03, _trail_z0)
	var span := _trail_z1 - _trail_z0
	var row := span / float(TRAIL_ROWS)
	var step := TRAIL_W / 3.0
	# Formen einmal anlegen und teilen (neue Formen je Effekt kosten am Handy Zeit)
	var tile_mesh := Fx.shared_mesh("trail_tile", func() -> Mesh: return _trail_mesh(0.32, 0.5, 0.08, 4))
	var shard_mesh := Fx.shared_mesh("trail_shard", func() -> Mesh: return _trail_mesh(0.0, 0.5, 1.0, 6))
	var stud_mesh := Fx.shared_mesh("trail_stud", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 6
		m.rings = 3
		return m)
	var gem_mesh := Fx.shared_mesh("trail_gem", func() -> Mesh:
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 4
		m.rings = 2
		return m)
	var tiles: Array[StandardMaterial3D] = []
	for c: Color in TRAIL_TILE_COLS:
		tiles.append(Fx.mat(c, 0.38, 0.0, 0.55))
	var shards: Array[StandardMaterial3D] = []
	for c: Color in TRAIL_SHARD_COLS:
		shards.append(Fx.mat(c, 0.45, 0.1, 0.35))
	var gold := Fx.mat(TRAIL_GOLD, 0.55, 0.9, 0.25)
	# Kristallpflaster: Rauten in versetzten Reihen, die ineinandergreifen
	for r in TRAIL_ROWS:
		var u := (float(r) + 0.5) / float(TRAIL_ROWS)
		var cols := 2 if r % 2 == 1 else 3
		for c in cols:
			var dx := (float(c) - float(cols - 1) * 0.5) * step
			var tile := Fx.inst(tile_mesh, tiles[(r * 3 + c * 2 + randi() % 2) % tiles.size()])
			_trail_part(tile, "tile", u, dx, 0.04, Vector3(step * 0.94, 1.0, row * 1.9))
		# Goldnieten am Rand, eine je Reihe
		for side in [-1.0, 1.0]:
			_trail_part(Fx.inst(stud_mesh, gold), "tile", u, side * (TRAIL_W * 0.5 + 0.04), 0.08, Vector3.ONE * 0.13)
	# Goldrand links und rechts
	for side in [-1.0, 1.0]:
		var rim := Fx.inst(Fx.unit_box(), gold)
		_trail_part(rim, "rim", 0.0, side * (TRAIL_W * 0.5 + 0.04), 0.05, Vector3(0.07, 0.06, 1.0))
	# Kristallsplitter an den Seiten, schräg nach außen wie an der Brücke
	for side in [-1.0, 1.0]:
		for i in TRAIL_SHARDS:
			var u := clampf((float(i) + randf_range(0.25, 0.75)) / float(TRAIL_SHARDS), 0.02, 0.98)
			for k in 3:
				var h := randf_range(0.8, 1.5) * (1.0 if k == 1 else 0.65)
				var sh := Fx.inst(shard_mesh, shards[(i + k) % shards.size()])
				var rad := randf_range(0.13, 0.2)
				_trail_part(sh, "shard", u + randf_range(-0.02, 0.02), side * (TRAIL_W * 0.5 + 0.14 + k * 0.14), h * 0.42, Vector3(rad * 2.0, h, rad * 2.0))
				sh.rotation = Vector3(randf_range(-0.25, 0.25), randf() * TAU, -side * randf_range(0.2, 0.55))
	# Schwebende Edelsteine, die sich drehen und blinken
	for k in TRAIL_GEMS:
		var gem := Fx.inst(gem_mesh, Fx.mat(TRAIL_GEM_COLS[k % TRAIL_GEM_COLS.size()], 0.8, 0.2, 0.3))
		_trail_part(gem, "gem", (float(k) + 0.5) / float(TRAIL_GEMS), randf_range(-0.35, 0.35) * TRAIL_W, 0.5, Vector3(0.46, 0.64, 0.46))
	# Glanzwelle, die über die Bahn läuft
	var shine := Fx.inst(Fx.unit_box(), Fx.glow_mat(Color(1.0, 0.94, 1.0)))
	_trail_part(shine, "shine", 0.0, 0.0, 0.1, Vector3(TRAIL_W * 0.96, 0.02, 0.14))
	_trail.set_meta("grow", 0.0)
	_place_trail()
	var tw := _trail.create_tween()
	tw.tween_method(func(v: float) -> void:
		if is_instance_valid(_trail):
			_trail.set_meta("grow", v)
			_place_trail(), 0.0, 1.0, TRAIL_GROW).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(TRAIL_T - TRAIL_GROW)
	tw.tween_property(_trail, "scale:x", 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(_trail.queue_free)


static func _trail_mesh(top: float, bottom: float, h: float, segments: int) -> Mesh:
	var m := CylinderMesh.new()
	m.top_radius = top
	m.bottom_radius = bottom
	m.height = h
	m.radial_segments = segments
	m.rings = 1
	return m


func _trail_part(n: Node3D, kind: String, u: float, dx: float, y: float, s: Vector3) -> void:
	n.set_meta("kind", kind)
	n.set_meta("u", u)
	n.set_meta("dx", dx)
	n.set_meta("y", y)
	n.set_meta("s", s)
	n.scale = s
	_trail.add_child(n)


## Kurzes Überschwingen beim Erscheinen
static func _pop(p: float) -> float:
	return p + 0.35 * sin(p * PI)


## Bahn auslegen: wächst von der Schnecke nach vorn; Teile ploppen hinter der Front auf,
## die Glanzwelle hebt Rauten und Splitter kurz an
func _place_trail() -> void:
	if not is_instance_valid(_trail):
		return
	var g: float = _trail.get_meta("grow", 1.0)
	var span := _trail_z1 - _trail_z0
	var t: float = boss._t
	var wave := fmod(t * 0.8, 1.5) - 0.25
	for c in _trail.get_children():
		var n := c as Node3D
		if n == null or not n.has_meta("kind"):
			continue
		var kind: String = n.get_meta("kind")
		var u: float = n.get_meta("u")
		var s: Vector3 = n.get_meta("s")
		var pos := Vector3(n.get_meta("dx"), n.get_meta("y"), u * span)
		if kind == "rim":
			pos.z = span * g * 0.5
			n.scale = Vector3(s.x, s.y, maxf(span * g, 0.05))
			n.position = pos
			continue
		if kind == "shine":
			n.visible = wave > 0.0 and wave < g
			pos.z = clampf(wave, 0.0, 1.0) * span
			n.position = pos
			continue
		var pop := clampf((g - u) * 8.0, 0.0, 1.0)
		n.visible = pop > 0.0
		if not n.visible:
			continue
		var near := maxf(0.0, 1.0 - absf(u - wave) * 7.0)
		var f := _pop(pop)
		match kind:
			"tile":
				pos.y += 0.07 * near
				n.scale = s * (f * (1.0 + 0.1 * near))
			"shard":
				n.scale = s * (f * (1.0 + 0.18 * near))
			"gem":
				pos.y += 0.1 * sin(t * 4.0 + u * 20.0) + 0.15 * near
				n.rotation.y = t * 3.0 + u * 7.0
				n.scale = s * (f * (0.85 + 0.3 * absf(sin(t * 5.0 + u * 13.0))))
		n.position = pos


## Juwelenhaus: zieht sich 5 s ins Haus zurück (unverwundbar) und heilt 10 %
func _jewel_house() -> void:
	_skin(HOUSE_T, 0.0, Color(1.0, 0.5, 0.9))
	_heal(boss, 0.1)
	_hit("juwelenhaus")


## Edelsteinpanzer: eine Schale aus Edelstein, die erst zerschossen werden muss
func _gem_shell() -> void:
	if boss.max_shell > 0.0:
		boss.shell = boss.max_shell
	else:
		boss.give_guard(boss.max_hp * GEM_SHELL, 12.0)
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.45, 0.85), 4.0, 0.35)
	MonsterFx.sparkle(battle, boss.aim_point(), Color(1.0, 0.6, 0.9), 18, boss.radius())
	_hit("edelsteinpanzer")


# --- Planet 9: Gewitterwelt (Sturmwolke, Donnerriese) -----------------------------

const STORM_STRIKES := 3
const CHARGE_T := 3.0
const CHARGE_BREAK := 0.1
const CHARGE_STAGGER := 2.0
const CHARGE_SECS := 8.0


## Blitzschlag: Warnring unter einem Helden, dann schlägt ein Blitz ein
func _strike(n: int, stun_t: float) -> void:
	for h in _next_heroes(n):
		var at := h.global_position
		WarnRing.spawn(battle, at, 1.0, WARN, Color(0.6, 0.85, 1.0), func() -> void:
			if not _alive() or not is_instance_valid(h):
				return
			_bolt(at)
			if h.stun(stun_t):
				MonsterTraits.note("held_betaeubt_blitz")
			_hit("blitzschlag"))


## Wirbelsturm: ein Sturm schiebt alle Monster 3 m nach vorn, dazu wirbeln drei Gewittertropfen heran
func _whirlwind() -> void:
	for k in 4:
		MonsterFx.puff(battle, boss.position + Vector3(-3.0 + 2.0 * k, 0.4, 1.5), Color(0.8, 0.85, 0.95), 1.2, false)
	_push_all(3.0, Color(0.8, 0.9, 1.0))
	_summon("schleimling", 3, Color(0.7, 0.8, 1.0))
	_hit("wirbelsturm")


## Donnerladung: lädt 3 s lang auf (Ring am Boden). Wer ihm in der Zeit 10 % seines Lebens nimmt, stört die Ladung,
## dann taumelt er 2 s. Sonst trifft ein gewaltiger Blitz die Mauer.
func _thunder_charge() -> void:
	_charge_t = CHARGE_T
	_charge_hp = boss.hp
	_trail_cd = 0.0
	_charge_ring = WarnRing.spawn(battle, boss.position, 2.4, CHARGE_T, Color(0.55, 0.8, 1.0), Callable())
	boss.glow_col = Color(0.5, 0.75, 1.0)
	boss.glow = 1.0


func _break_charge() -> void:
	_charge_t = 0.0
	boss.glow = 0.0
	if is_instance_valid(_charge_ring):
		_charge_ring.queue_free()
	MonsterTraits.note("ladung_gestoert")
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.95, 0.6), 3.0, 0.3)
	MonsterFx.sparkle(battle, boss.aim_point(), Color(0.7, 0.85, 1.0), 20, boss.radius(), 2.5)
	boss.stun(CHARGE_STAGGER / boss._resist())
	_hit("donnerladung_gestoert")


func _discharge() -> void:
	boss.glow = 0.0
	var at := Vector3(clampf(boss.position.x, -3.0, 3.0), 0.0, Battle.FENCE_Z - 0.4)
	var pts: Array[Vector3] = [boss.aim_point() + Vector3(0, 1.5, 0), boss.aim_point().lerp(at, 0.35) + Vector3(0.6, 3.0, 0), boss.aim_point().lerp(at, 0.7) + Vector3(-0.5, 2.0, 0), at + Vector3(0, 0.8, 0)]
	Fx.lightning(battle, pts, Color(0.6, 0.85, 1.0))
	_bolt(at)
	MonsterFx.explosion(battle, at + Vector3(0, 0.5, 0), Color(0.55, 0.8, 1.0), 1.2)
	battle.damage_fence(boss.dps * CHARGE_SECS)
	battle.add_shake(0.9)
	_hit("donnerladung")


## Gewitterwolke: 6 s lang schlägt alle 2 s ein Blitz bei einem Helden ein
func _storm_cloud() -> void:
	_cloud_field(0.85, 1.0, Color(0.25, 0.27, 0.35), 2.0 * STORM_STRIKES, 0.5)
	for k in STORM_STRIKES:
		_after(2.0 * k, func() -> void:
			_strike(1, 1.0))


# --- Planet 10: Schrottwelt (Schrottkoloss, Fabrikmutter) --------------------------

const REPAIR := 0.1
const OVERLOAD := 0.3
const OVERLOAD_T := 5.0


## Notreparatur: Funken sprühen, der Koloss flickt sich um 10 %
func _repair() -> void:
	_heal(boss, REPAIR)
	# Schrottteile fliegen von der Bahn heran und werden angeschweißt
	for k in 6:
		var a := k * TAU / 6.0 + 0.4
		var from := boss.global_position + Vector3(cos(a) * 3.2, 0.2, sin(a) * 2.2)
		MonsterFx.stream(battle, from, boss.aim_point(), Color(0.85, 0.6, 0.35), 0.5, 0.45)
	for k in 4:
		var a := k * TAU / 4.0
		MonsterFx.zap(battle, boss.aim_point() + Vector3(cos(a), 0.6, sin(a)) * boss.radius(), boss.aim_point() + Vector3(cos(a + 1.0), -0.2, sin(a + 1.0)) * boss.radius(), Color(1.0, 0.75, 0.3))
	_after(0.45, func() -> void:
		Fx.burst(battle, boss.aim_point(), Color(1.0, 0.8, 0.35), 26, 6.0, 0.08, 0.6)
		_aura(boss, Color(1.0, 0.7, 0.25), 1.3))
	_hit("notreparatur")


## Schrottregen: wirft vier Schrottwichte im Bogen über die Bahn
func _scrap_rain() -> void:
	var kind := str(boss.data.get("minion", "krabbler"))
	for k in 4:
		var to := Vector3(-3.0 + 2.0 * k, 0.0, clampf(boss.position.z + (4.0 + 2.0 * (k % 2)) * battle.z_scale, battle.spawn_z(), Battle.FENCE_Z - 3.0))
		battle.spawn_later(kind, boss.aim_point() + Vector3(0, 1.0, 0), 0.7, {"leap_to": to})
	MonsterFx.puff(battle, boss.aim_point() + Vector3(0, 0.8, 0), Color(0.6, 0.55, 0.5), 1.0, true)
	_hit("schrottregen")


## Fließband: drei Federbots rollen aus der Fabrik
func _conveyor() -> void:
	var kind := str(boss.data.get("minion", "schleimling"))
	for k in 3:
		var to := Vector3(clampf(boss.position.x + (k - 1) * 1.4, -3.6, 3.6), 0.0, minf(boss.position.z + 1.8, Battle.FENCE_Z - 2.0))
		_after(0.3 * k, func() -> void:
			MonsterFx.zap(battle, boss.aim_point(), to + Vector3(0, 0.4, 0), Color(1.0, 0.8, 0.35))
			MonsterFx.puff(battle, to, Color(0.7, 0.7, 0.75), 0.6, false)
			battle.spawn_later(kind, to))
	_hit("fliessband")


## Überladung: alle Roboter bekommen 5 s lang einen Schild
func _overload() -> void:
	var n := 0
	for e in _others():
		if e.give_guard(e.max_hp * OVERLOAD, OVERLOAD_T) and n < 8:
			MonsterFx.zap(battle, boss.aim_point(), e.aim_point(), Color(0.4, 0.85, 1.0))
			n += 1
	Fx.flash(battle, boss.aim_point(), Color(0.4, 0.85, 1.0), 4.0, 0.35)
	_hit("ueberladung")


# --- Planet 11: Himmelsinseln (Greifenwächter, Wolkeneule) ------------------------

const DIVE_TO := 6.0
const SLEEP_T := 2.0
const NIGHT_T := 3.0


## Sturzflug: steigt hoch in die Wolken (nicht zu treffen) und landet 6 m vor der Mauer
func _dive() -> void:
	var z := Battle.FENCE_Z - DIVE_TO * battle.z_scale
	if boss.position.z >= z:
		_fan(5, Color(1.0, 0.92, 0.7), 0.4, "feder")   # schon nah: stattdessen Federn
		return
	var to := Vector3(boss.position.x, 0.0, z)
	WarnRing.spawn(battle, to, 2.2, 1.6, Color(1.0, 0.85, 0.4), Callable())
	_hide_t = 1.3
	boss._hide_kind = "flug"
	boss._hidden_t = 1.3
	boss.leap(to, 1.6, 9.0)
	MonsterFx.puff(battle, boss.position, Color(0.95, 0.92, 0.85), 1.4, false)
	_after(1.6, func() -> void:
		battle.add_shake(0.8)
		MonsterFx.puff(battle, boss.position, Color(0.95, 0.9, 0.8), 2.0, true)
		MonsterFx.ring(battle, boss.position, 2.6, Color(1.0, 0.85, 0.4))
		_hit("sturzflug"))


## Schlafgesang: leise Töne schweben zu den Helden, alle schlafen 2 s ein
func _lullaby() -> void:
	var from := boss.aim_point() + Vector3(0, 0.8, 0)
	for h in _heroes():
		var at := h.global_position + Vector3(0, 1.5, 0)
		MonsterFx.stream(battle, from, at, Color(0.7, 0.65, 1.0), 0.9, 0.5, func() -> void:
			if not is_instance_valid(h):
				return
			AgentFx.label(battle, at + Vector3(0, 0.4, 0), "Zzz", AgentFx.DOZE)
			if h.stun(SLEEP_T):
				MonsterTraits.note("held_schlaeft")
			_hit("schlafgesang"))


## Nachtflug: 3 s unsichtbar, taucht weiter vorn wieder auf und bringt zwei Glocklinge mit
func _night_flight() -> void:
	_hide_t = NIGHT_T
	boss._hide_kind = "nacht"
	boss._hidden_t = NIGHT_T
	boss._visual.visible = false
	MonsterFx.puff(battle, boss.aim_point(), Color(0.25, 0.22, 0.45), 1.6, false)
	_after(NIGHT_T, func() -> void:
		boss.position.z = minf(boss.position.z + 4.0 * battle.z_scale, _front_z(boss))
		MonsterFx.portal(battle, boss.position, Color(0.5, 0.45, 0.95), 1.2)
		_summon(str(boss.data.get("minion", "schleimling")), 2, Color(0.6, 0.55, 1.0))
		_hit("nachtflug"))


# --- Planet 12: Pilzwald (Pilzkönigin, Pilzriese) ----------------------------------

const CROWN_HEAL := 0.25
const SPORE_STUN := 1.0
const GROW := 1.2
const GROW_ARMOR := 0.15


## Sporenflug: vier Sporen schweben über die Bahn, wo sie landen, wächst ein Bovistling
func _spores() -> void:
	var from := boss.aim_point() + Vector3(0, 1.0, 0)
	var kind := str(boss.data.get("minion", "schleimling"))
	for k in 4:
		var to := Vector3(-3.0 + 2.0 * k, 0.0, clampf(boss.position.z + (3.0 + 1.5 * k) * battle.z_scale, battle.spawn_z(), Battle.FENCE_Z - 3.0))
		_lob(from, to + Vector3(0, 0.3, 0), 1.0 + 0.15 * k, Color(0.95, 0.85, 0.55), 0.2, func() -> void:
			if not battle.running:
				return
			MonsterFx.puff(battle, to, Color(0.9, 0.82, 0.55), 0.8, false)
			battle.spawn_later(kind, to)
			_hit("sporenflug"))


## Pilzkrone: alle Pilzmonster heilen sich (25 %), Sporen steigen auf
func _mushroom_crown() -> void:
	for e in _others():
		_heal(e, CROWN_HEAL)
	_heal(boss, 0.05)
	MonsterFx.ring(battle, boss.position, 3.0, Enemy.HEAL_COL)
	_aura(boss, Color(0.6, 1.0, 0.45), 1.4)
	for e in _others():
		MonsterFx.stream(battle, boss.aim_point() + Vector3(0, 0.8, 0), e.aim_point(), Color(0.65, 1.0, 0.45), 0.5, 0.4)
		var wr: WeakRef = weakref(e)
		_after(0.4, func() -> void:
			var m: Enemy = wr.get_ref()
			if m and m.alive:
				_aura(m, Color(0.6, 1.0, 0.45), 1.1))
	_hit("pilzkrone")


## Sporenstampfer: stampft, alle Helden kurz betäubt, danach hängt eine Sporenwolke über ihnen
func _spore_stomp() -> void:
	WarnRing.spawn(battle, boss.position, 2.6, WARN, Color(0.75, 0.9, 0.3), func() -> void:
		if not _alive():
			return
		battle.add_shake(0.8)
		Sfx.play("boom", 0.1)
		MonsterFx.puff(battle, boss.position, Color(0.75, 0.8, 0.4), 2.0, true)
		for h in _heroes():
			if h.stun(SPORE_STUN):
				MonsterTraits.note("held_betaeubt")
			h.slow(0.3, POISON_T, Color(0.75, 0.9, 0.3))
		_cloud_field(0.88, 1.0, Color(0.75, 0.85, 0.35), POISON_T, 0.35)
		_hit("sporenstampfer"))


## Riesenwuchs: wächst ein Stück und bekommt mehr Panzer (höchstens zweimal)
func _grow() -> void:
	if _grow_n < 2:
		_grow_n += 1
		var tw := boss.create_tween()
		tw.tween_property(boss, "scale", boss.scale * GROW, 0.5).set_trans(Tween.TRANS_BACK)
		boss.size *= GROW
		boss.armor = minf(0.6, boss.armor + GROW_ARMOR)
	else:
		_heal(boss, 0.05)
	MonsterFx.puff(battle, boss.position, Color(0.75, 0.6, 0.4), 1.6, true)
	MonsterFx.ring(battle, boss.position, boss.radius() * 2.2, Color(0.95, 0.75, 0.35))
	_aura(boss, Color(1.0, 0.6, 0.3), 1.2)
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.85, 0.5), boss.radius() * 1.6, 0.3)
	battle.add_shake(0.4)
	_hit("riesenwuchs")


# --- Planet 13: Mondwelt (Mondgeist) -----------------------------------------------

const MOON_HEAL := 0.1
const MOON_HEAL_KID := 0.05   # Mondgeistchen (Kinderboss Welt 25)
const MOON_SHIELD := 0.2
const MOON_SHIELD_T := 3.0
const GHOST_BACK := 10.0
const GHOST_MAX := 6
const GHOST_KID := 3          # Spukchen: die drei zuletzt besiegten Monster


## Mondsegen: ein Mondstrahl fällt herab, alle Monster heilen 10 % (Welt 26: dazu ein Schild für 3 s)
func _moon_blessing(shield: bool, heal := MOON_HEAL, id := "mondsegen") -> void:
	var col := Color(0.85, 0.9, 1.0)
	var beam := Fx.cylinder(0.9, 1.3, 14.0, Fx.glow_mat(col, 0.35), 16)
	battle.add_child(beam)
	beam.global_position = boss.global_position + Vector3(0, 7.0, 0)
	Fx.over_wall(beam)
	var tw := beam.create_tween()
	tw.tween_property(beam, "scale", Vector3(0.05, 1.0, 0.05), 0.9).from(Vector3(1.0, 1.0, 1.0))
	tw.tween_callback(beam.queue_free)
	_heal(boss, heal)
	for e in _others():
		_heal(e, heal)
		if shield:
			e.give_guard(e.max_hp * MOON_SHIELD, MOON_SHIELD_T)
	MonsterFx.ring(battle, boss.position, 3.4, col)
	_hit(id)


## Spukheer: Geisterlein, die in den letzten 10 s gefallen sind, steigen wieder auf (Spukchen: höchstens drei,
## sonst zwei aus dem Boden)
func _ghost_army(most := GHOST_MAX, none := 3, id := "spukheer") -> void:
	var n := 0
	for i in range(_deaths.size() - 1, -1, -1):
		var d: Array = _deaths[i]
		if _clock - float(d[0]) > GHOST_BACK or n >= most:
			break
		var p: Vector3 = d[2]
		p.y = 0.0
		MonsterFx.sparkle(battle, p + Vector3(0, 0.4, 0), Color(0.85, 0.85, 1.0), 12, 0.5, 2.0)
		MonsterFx.puff(battle, p, Color(0.8, 0.82, 0.95), 0.8, false)
		battle.spawn_later(str(d[1]), p, 0.5)
		n += 1
	_deaths.clear()
	if n == 0:
		# niemand gefallen: drei Geisterlein steigen aus dem Boden
		_summon(str(boss.data.get("minion", "krabbler")), none, Color(0.85, 0.85, 1.0))
	_hit(id)


# --- Planet 14: Tempelwelt (Tempelkoloss) ------------------------------------------

const STONE_T := 3.0
const STONE_STUN := 1.5
const STONE_T_KID := 2.0      # Tempelkolösschen (Kinderboss Welt 27)
const STONE_STUN_KID := 0.75
const CURSE_LOCK := 5.0


## Steinhaut + Beben: 3 s aus Stein (kaum Schaden), dann stampft er – alle Helden 1,5 s betäubt
func _stone_skin(t := STONE_T, stun := STONE_STUN, id := "beben") -> void:
	_skin(t, 0.2, Color(0.75, 0.7, 0.6))
	_after(t - WARN, func() -> void:
		WarnRing.spawn(battle, boss.position, 2.8 if t >= STONE_T else 2.2, WARN, Color(1.0, 0.6, 0.25), func() -> void:
			if not _alive():
				return
			battle.add_shake(1.0)
			Sfx.play("boom", 0.1)
			MonsterFx.puff(battle, boss.position, Color(0.7, 0.62, 0.5), 2.2, true)
			MonsterFx.ring(battle, boss.position, 3.4, Color(1.0, 0.6, 0.25))
			for h in _heroes():
				if h.stun(stun):
					MonsterTraits.note("held_betaeubt")
			_hit(id)))


## Tempelfluch: violette Runen über allen Helden, ihre Superfähigkeit lädt 5 s lang nicht
func _temple_curse() -> void:
	for h in _heroes():
		var at := h.global_position + Vector3(0, 1.4, 0)
		MonsterFx.stream(battle, boss.aim_point(), at, Enemy.CURSE_COL, 0.6, 0.6, func() -> void:
			if not is_instance_valid(h):
				return
			MonsterFx.sparkle(battle, at + Vector3(0, 0.6, 0), Enemy.CURSE_COL, 12, 0.4, -1.2)
			MonsterFx.ring(battle, h.global_position, 0.8, Enemy.CURSE_COL)
			h.lock_ult(CURSE_LOCK)
			_hit("tempelfluch"))


# --- Planet 15: Schlund (Schlundwächter) -------------------------------------------

const HOLE_T := 3.0
const HOLE_BACK := 0.15
const HOLE_MAX_SECS := 6.0
const PULL := 2.0
const HORIZON_BOOST := 0.3
const HOLE_T_KID := 1.5       # Schlundwächterchen (Kinderboss Welt 29): kürzer, nur die Hälfte geht an die Mauer
const HOLE_SHARE_KID := 0.5
var _hole_share := 1.0
const EAT_N := 3


## Schwarzes Loch: 3 s lang verschluckt er alle Schüsse, danach rollen sie als Welle auf die Mauer zu
func _black_hole(t := HOLE_T, share := 1.0) -> void:
	_hole_t = t
	_hole_share = share
	boss.absorb = true
	boss.absorbed = 0.0
	if not is_instance_valid(_hole):
		_hole = Node3D.new()
		var core := Fx.sphere(1.0, Fx.glow_mat(Color(0.02, 0.0, 0.05), 0.85), 20, 10)
		_hole.add_child(core)
		var rim := Fx.torus(1.05, 1.3, Fx.glow_mat(Color(0.7, 0.35, 1.0), 0.75))
		rim.rotation.x = 0.35
		_hole.add_child(rim)
		boss.add_child(_hole)
		Fx.over_wall(_hole)
	_hole.position = Vector3(0, boss.size * 0.6, 0)
	_hole.visible = true
	var r := boss.size * 0.85
	_hole.get_child(0).scale = Vector3.ONE * r
	_hole.get_child(1).scale = Vector3.ONE * r
	MonsterFx.portal(battle, boss.position, Color(0.6, 0.25, 1.0), 1.4)


func _release_hole() -> void:
	boss.absorb = false
	if is_instance_valid(_hole):
		_hole.visible = false
	var dmg := clampf(boss.absorbed * HOLE_BACK, boss.dps, boss.dps * HOLE_MAX_SECS) * _hole_share
	var b := battle
	Fx.flash(b, boss.aim_point(), Color(0.7, 0.35, 1.0), 4.0, 0.35)
	for k in 5:
		var to := Vector3(-3.2 + 1.6 * k, 0.6, Battle.FENCE_Z - 0.2)
		MonsterFx.stream(b, boss.aim_point(), to, Color(0.65, 0.3, 1.0), 0.6, 0.7, func() -> void:
			if b.running:
				b.damage_fence(dmg / 5.0)
				MonsterFx.puff(b, to, Color(0.6, 0.3, 1.0), 0.6, false))
	if boss.absorbed > 0.0:
		MonsterTraits.note("schuesse_verschluckt")
	_hit("schwarzes_loch" if _hole_share >= 1.0 else "schwarzes_loechlein")


## Ereignishorizont: über dem Schlundwächter öffnet sich ein schwarzes Loch mit glühender Scheibe, Funken
## stürzen hinein; dann kollabiert es, eine Schockwelle läuft über die Bahn und reißt alle Monster nach vorn
## (Lichtschweif von alt nach neu). Danach tragen sie 5 s einen kreisenden Wirbelring und laufen schneller.
const HORIZON_WIND := 0.9
const HORIZON_COL := Color(0.62, 0.3, 1.0)
const HORIZON_HOT := Color(1.0, 0.7, 0.95)


func _event_horizon(boost := true) -> void:
	var at := boss.aim_point() + Vector3(0, boss.size * 1.35, 0.2)
	var hole := Node3D.new()
	battle.add_child(hole)
	hole.global_position = at
	var core := Fx.sphere(0.55, Fx.glow_mat(Color(0.02, 0.0, 0.04)), 16, 8)
	hole.add_child(core)
	var photon := Fx.torus(0.55, 0.66, Fx.glow_mat(Color(1.0, 0.95, 1.0)))
	photon.rotation.x = PI * 0.5
	hole.add_child(photon)
	var disks: Array[Node3D] = []
	for k in 3:
		var d := Node3D.new()
		var ring := Fx.torus(0.7 + 0.32 * k, 0.86 + 0.36 * k, Fx.glow_mat([HORIZON_HOT, Color(0.85, 0.4, 1.0), HORIZON_COL][k]))
		ring.scale.y = 0.25
		d.add_child(ring)
		d.rotation = Vector3(0.35 + 0.12 * k, 0.0, -0.2 + 0.2 * k)
		hole.add_child(d)
		disks.append(d)
	Fx.over_wall(hole)
	hole.scale = Vector3.ONE * 0.05
	var tw := hole.create_tween()
	tw.tween_property(hole, "scale", Vector3.ONE * 1.4, HORIZON_WIND).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(hole, "scale", Vector3.ONE * 0.2, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(hole, "scale", Vector3.ONE * 1.8, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.9)
	tw.tween_property(hole, "scale", Vector3.ZERO, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(hole.queue_free)
	# Scheiben drehen sich, Funken stürzen spiralförmig hinein
	var spin := hole.create_tween().set_loops(int((HORIZON_WIND + 1.8) / 0.1))
	spin.tween_callback(func() -> void:
		for i in disks.size():
			disks[i].rotate_object_local(Vector3.UP, 0.5 + 0.25 * i)
		var a := randf() * TAU
		var from := at + Vector3(cos(a) * 3.2, randf_range(-1.0, 1.2), sin(a) * 1.6)
		MonsterFx.stream(battle, from, at, [HORIZON_COL, HORIZON_HOT, Color(1, 1, 1)][randi() % 3], 0.25, 0.35, Callable())).set_delay(0.1)
	_after(HORIZON_WIND, _horizon_burst.bind(at, boost))
	_hit("ereignishorizont" if boost else "mini_horizont")


## Der Kollaps: Lichtblitz, zwei Schockringe über die ganze Bahn, Sog auf alle Monster
func _horizon_burst(at: Vector3, boost := true) -> void:
	Fx.flash(battle, at, HORIZON_HOT, 5.0, 0.35)
	battle.add_shake(0.5)
	MonsterFx.portal(battle, boss.position + Vector3(0, 0, 1.0), HORIZON_COL, 1.8)
	for k in 2:
		var ring := Fx.torus(0.93, 1.0, Fx.glow_mat(HORIZON_HOT if k == 0 else HORIZON_COL))
		battle.add_child(ring)
		ring.global_position = Vector3(boss.position.x, 0.12, boss.position.z)
		ring.scale = Vector3(0.5, 0.15, 0.5)
		Fx.over_wall(ring)
		var rt := ring.create_tween()
		rt.tween_interval(0.12 * k)
		rt.tween_property(ring, "scale", Vector3(16.0, 0.15, 16.0), 1.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		rt.parallel().tween_property(ring, "scale:y", 0.01, 0.5).set_delay(0.5)
		rt.tween_callback(ring.queue_free)
	var olds := {}
	for e in _others():
		olds[e] = e.position
	_push_all(PULL, Color(0.7, 0.4, 1.0))
	for e: Enemy in olds:
		if not is_instance_valid(e):
			continue
		var a: Vector3 = olds[e]
		if e.position.z - a.z > 0.2:
			_horizon_streak(a, e.position, e.radius())
		if not boost:
			continue   # Mini-Horizont: nur der Sog, kein Schub
		_horizon_aura(e)
		e.boost = maxf(e.boost, HORIZON_BOOST)
		e.boost_t = maxf(e.boost_t, CRY_T)


## Lichtschweif vom alten zum neuen Platz eines Monsters
func _horizon_streak(a: Vector3, b: Vector3, r: float) -> void:
	var st := Node3D.new()
	battle.add_child(st)
	st.global_position = (a + b) * 0.5 + Vector3(0, r * 0.8, 0)
	var len_z := b.z - a.z
	for k in 2:
		var bar := Fx.box(Vector3(r * (0.7 if k == 0 else 0.3), r * (0.5 if k == 0 else 0.25), len_z), Fx.glow_mat(HORIZON_COL if k == 0 else HORIZON_HOT))
		st.add_child(bar)
	Fx.over_wall(st)
	var tw := st.create_tween()
	tw.tween_property(st, "scale", Vector3(0.0, 0.0, 1.0), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(st.queue_free)


## Wirbelring am Monster, solange der Schub hält: zwei gegenläufige Ringe, die pulsieren
func _horizon_aura(e: Enemy) -> void:
	var old := e.get_node_or_null("horizon_aura")
	if old != null:
		old.free()
	var aura := Node3D.new()
	aura.name = "horizon_aura"
	e.add_child(aura)
	var r := e.radius()
	for k in 2:
		var ring := Fx.torus(r * (0.95 + 0.35 * k), r * (1.18 + 0.35 * k), Fx.glow_mat(Color(0.75, 0.4, 1.0) if k == 0 else HORIZON_HOT))
		ring.position.y = 0.08 + 0.12 * k
		ring.scale.y = 0.6
		aura.add_child(ring)
	var steps := int(CRY_T / 0.05)
	var tw := aura.create_tween().set_loops(steps)
	tw.tween_callback(func() -> void:
		aura.get_child(0).rotation.y += 0.35
		aura.get_child(1).rotation.y -= 0.5
		aura.scale = Vector3.ONE * (1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.012))).set_delay(0.05)
	var end := aura.create_tween()
	end.tween_interval(CRY_T - 0.3)
	end.tween_property(aura, "scale", Vector3.ZERO, 0.3)
	end.tween_callback(aura.queue_free)


## Sternenfresser: verschlingt die drei nächsten Monster und heilt sich mit ihrem Leben
func _star_eater() -> void:
	var list := _others()
	list.sort_custom(func(a: Enemy, c: Enemy) -> bool:
		return a.position.distance_squared_to(boss.position) < c.position.distance_squared_to(boss.position))
	var gain := 0.0
	for k in mini(EAT_N, list.size()):
		var e: Enemy = list[k]
		MonsterFx.stream(battle, e.aim_point(), boss.aim_point(), Color(0.75, 0.45, 1.0), 0.45, 0.6)
		MonsterFx.puff(battle, e.position, Color(0.5, 0.3, 0.8), 0.7, false)
		gain += e.hp
		battle.remove_enemy(e)
	boss.hp = minf(boss.max_hp, boss.hp + minf(gain * 2.0, boss.max_hp * 0.1))
	MonsterFx.sparkle(battle, boss.aim_point(), Color(0.8, 0.55, 1.0), 16, boss.radius())
	_hit("sternenfresser")


# --- Planet 16: Schlangenhöhle (Schlangenkönigin, Schlangenzauberin) ---------------

const SPIT_SECS := 0.5
const SPIT_T := 6.0
const EGG_N := 4
const HYPNO_T := 3.0


## Giftspucke: spuckt einen Giftklumpen an die Mauer, das Gift wirkt nach (mehrere stapeln sich)
func _venom_spit() -> void:
	var x := clampf(boss.position.x, -3.0, 3.0)
	var to := Vector3(x, 0.4, Battle.FENCE_Z - 0.6)
	var b := battle
	var dps := boss.dps * SPIT_SECS
	WarnRing.spawn(b, Vector3(x, 0, Battle.FENCE_Z - 0.9), 1.1, WARN, Battle.POISON_COL, Callable())
	_lob(boss.aim_point() + Vector3(0, 0.6, 0.4), to, WARN, Battle.POISON_COL, 0.3, func() -> void:
		if not b.running:
			return
		b.poison_wall(dps, SPIT_T, x)
		MonsterFx.puff(b, to, Battle.POISON_COL, 1.0, false)
		_hit("giftspucke"))


## Eier legen: vier Eier fliegen auf die Bahn; wer sie nicht rechtzeitig zerschießt, bekommt Schlüpflinge
func _eggs() -> void:
	var kind := str(boss.data.get("minion", "schleimling"))
	for k in EGG_N:
		var to := Vector3(-2.7 + 1.8 * k, 0.0, clampf(boss.position.z + (3.0 + 1.0 * (k % 2)) * battle.z_scale, battle.spawn_z(), Battle.FENCE_Z - 3.0))
		battle.spawn_later(kind, boss.aim_point(), MonsterTraits.SEED_HP, {"seed": true, "leap_to": to})
	MonsterFx.puff(battle, boss.position, Color(0.9, 0.85, 0.6), 1.0, false)
	_hit("eier_legen")


## Hypnose: Spiralringe kreisen über einem Helden, er steht 3 s gebannt
func _hypnosis() -> void:
	for h in _next_heroes(1):
		var at := h.global_position + Vector3(0, 1.4, 0)
		MonsterFx.stream(battle, boss.aim_point(), at, Color(0.85, 0.5, 1.0), 0.6, 0.6, func() -> void:
			if not is_instance_valid(h):
				return
			var root := Node3D.new()
			h.add_child(root)
			root.position = Vector3(0, 2.0, 0)
			for k in 3:
				var ring := Fx.torus(0.18 + 0.12 * k, 0.22 + 0.12 * k, Fx.glow_mat(Color(0.9, 0.45, 1.0).lerp(Color(1, 1, 1), 0.2 * k), 0.85))
				ring.position.y = 0.1 * k
				root.add_child(ring)
			var tw := root.create_tween()
			tw.tween_property(root, "rotation:y", TAU * HYPNO_T * 0.8, HYPNO_T)
			tw.tween_callback(root.queue_free)
			if h.stun(HYPNO_T):
				MonsterTraits.note("held_hypnotisiert")
			_hit("hypnose"))
