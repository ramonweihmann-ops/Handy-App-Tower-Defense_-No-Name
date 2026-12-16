class_name BossSkills
extends RefCounted
## Fähigkeiten der Bosse (Monster-Baukasten, im Mockup abgestimmt am 16.12.2026). Etwa alle 12 s die
## Haupt-Fähigkeit, ab halbem Leben die Wutphase: Sie startet sofort und wechselt sich danach mit der
## Haupt-Fähigkeit ab. Vor jedem Treffer warnt etwa 1 s lang ein Ring am Boden, der Name steht über dem Boss.
## Ohne Würfeln: Ziele werden reihum gewählt. Gilt im Abenteuer (Modus „level“).

const EVERY := 12.0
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

var boss: Enemy
var battle: Battle
var main_id := ""
var main_name := ""
var wut_id := ""
var wut_name := ""
var world := 0
var _cd := FIRST
var _wut := false
var _next_wut := false
var _brood_cd := 2.0
var _armor_t := 0.0
var _target_n := 0
## Name der gerade benutzten Fähigkeit, als Schild über dem Boss-Balken (battle_hud.gd)
var banner := ""
var banner_t := 0.0
const BANNER_T := 1.6


func setup(boss_: Enemy, battle_: Battle, def: Dictionary, level: int) -> void:
	boss = boss_
	battle = battle_
	world = GameData.world_of(level)
	main_id = str(def["main"][0])
	main_name = str(def["main"][1])
	wut_id = str(def["wut"][0])
	wut_name = str(def["wut"][1])


func in_rage() -> bool:
	return _wut


## Schleim-Welt in der Wutphase: die Brut ersetzt das gewohnte Erscheinen der kleinen Monster
func own_brood() -> bool:
	return wut_id == "brut" and _wut


func tick(delta: float) -> void:
	banner_t = maxf(0.0, banner_t - delta)
	if _armor_t > 0.0:
		_armor_t -= delta
		if _armor_t <= 0.0:
			boss.damage_taken = 1.0
			boss.glow = 0.0
			if is_instance_valid(_lava_skin):
				_lava_skin.fade_out()
			_lava_skin = null
	if boss.is_stunned() or boss.is_held() or boss.is_hacked():
		return
	if not _wut and boss.hp <= boss.max_hp * 0.5:
		_wut = true
		_enter_rage()
	if own_brood():
		_brood_cd -= delta
		if _brood_cd <= 0.0:
			_brood_cd = BROOD_EVERY
			_brood()
	if main_id == "schleimteilung":
		return   # ihre Haupt-Fähigkeit kommt einmal bei halbem Leben
	_cd -= delta
	if _cd <= 0.0:
		_cd = EVERY
		if _wut and _next_wut:
			_use(wut_id, wut_name)
		else:
			_use(main_id, main_name)
		_next_wut = not _next_wut


func _enter_rage() -> void:
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.25, 0.2), 4.0, 0.4)
	battle.add_shake(0.4)
	if main_id == "schleimteilung":
		_use(main_id, main_name)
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
	_armor_t = ARMOR_T
	boss.damage_taken = ARMOR_TAKEN
	boss.glow_col = Color(1.0, 0.45, 0.05)
	boss.glow = 1.0
	Fx.flash(battle, boss.aim_point(), Color(1.0, 0.5, 0.1), 4.0, 0.4)
	if not is_instance_valid(_lava_skin):
		_lava_skin = ShieldBubble.attach(boss, true)
