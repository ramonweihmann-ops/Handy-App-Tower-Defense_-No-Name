extends Node
## Vorführung des Monster-Baukastens (Prüfbilder für den Nutzer): Boss in der Feldmitte, seine Haupt-Fähigkeit,
## danach die Wutphase, dazu die drei Monster der Welt mit ihren Eigenschaften.
## Aufruf (mit Fenster): godot --path game -- --autotest --testkarte=<level>,1,held1+held2+held3,god
##   --baukasten-show=<ordner>   → <ordner>/f_000.png … (alle 0,1 s, 17 s)
## Ablauf: 1,2 s Boss-Fähigkeit · 2,5 s Schale bricht · 3,5/5 s Brüter · 4,5 s leichtes Monster fällt
## · 7 s Wutphase · 9 s mittleres fällt · 10,5 s starkes fällt · 11 s Explodierer läuft zur Mauer

var main: Node
var out_dir := ""
var _t := 0.0
var _spawned := false
var _frame := 0
var _acc := 0.0
var _boss: Enemy
var _mons: Array[Enemy] = []
var _raged := false
var _done := {}
const STEP := 0.1
const FRAMES := 170


func _process(delta: float) -> void:
	if main.state != "battle":
		return
	var b: Battle = main.battle
	b._spawn_queue.clear()
	b._wave_timer = 0.0
	_t += delta
	if not _spawned:
		if _t < 1.0:
			return
		_spawned = true
		for e in b.enemies.duplicate():
			e.queue_free()
		b.enemies.clear()
		var kinds: Array = GameData.world_kinds(b.level)
		var lw := GameData.world_of(b.level) * GameData.LEVELS_PER_WORLD + 5
		_boss = b.spawn_enemy(kinds[3], Vector3(0, 0, b.spawn_z() * 0.62), lw)
		_boss.max_hp = 1e9
		_boss.hp = 1e9
		if _boss.skills:
			_boss.skills._cd = 1.2
		for i in 3:
			var e := b.spawn_enemy(kinds[i], Vector3(-2.4 + 2.4 * i, 0, b.spawn_z() * (0.34 - 0.05 * i)))
			e.max_hp = 1e9
			e.hp = 1e9
			e.speed *= 0.25
			if e.max_shell > 0.0:
				e.max_shell = 1e9 * MonsterTraits.SHELL_SHARE
				e.shell = e.max_shell * 0.55
			if e.role() == "" and i == 0 and GameData.world_of(b.level) == 1:
				# Welt 2: nur jeder dritte Krabbler leuchtet; für das Bild diesen einen zum Explodierer machen
				e.traits = MonsterTraits.WORLD[1]["leicht"]
				e._apply_traits()
			_mons.append(e)
			if e.role() == "schwarm":
				for k in 2:
					var m := b.spawn_enemy(kinds[i], e.position + Vector3(0.8 if k == 0 else -0.8, 0, -0.6 - 0.35 * k), -1, true)
					m.max_hp = 1e9
					m.hp = 1e9
					m.speed *= 0.25
					_mons.append(m)
		_t = 0.0
		return
	_at(2.5, "schale", func() -> void:
		for e in _alive():
			if e.shell > 0.0:
				e.take_damage(e.shell + 1.0))
	_at(3.5, "brut1", _brood_step)
	_at(5.0, "brut2", _brood_step)
	_at(4.5, "leicht", func() -> void: _kill_tier("leicht", 0))
	_at(4.8, "leicht2", func() -> void: _kill_tier("leicht", 1))
	_at(5.1, "leicht3", func() -> void: _kill_tier("leicht", 2))
	_at(7.0, "wut", func() -> void:
		if is_instance_valid(_boss):
			_boss.hp = _boss.max_hp * 0.49
		for e in _alive():
			if e.role() == "wueterich":
				e.hp = e.max_hp * 0.4)
	_at(9.0, "mittel", func() -> void: _kill_tier("mittel", 0))
	_at(10.5, "stark", func() -> void: _kill_tier("stark", 0))
	_at(11.0, "mauer", func() -> void:
		var lw := GameData.world_of(b.level) * GameData.LEVELS_PER_WORLD + 5
		var t: Dictionary = MonsterTraits.WORLD.get(GameData.world_of(b.level), {}).get("leicht", {})
		if t.get("role", "") == "explodierer":
			var e := b.spawn_enemy(GameData.world_kinds(b.level)[0], Vector3(1.2, 0, b.spawn_z() * 0.12), lw)
			e.traits = t
			e._apply_traits()
			e.max_hp = 1e9
			e.hp = 1e9)
	_acc += delta
	if _acc >= STEP:
		_acc = 0.0
		get_viewport().get_texture().get_image().save_png("%s/f_%03d.png" % [out_dir, _frame])
		_frame += 1
		if _frame >= FRAMES:
			print("BAUKASTEN fertig ", MonsterTraits.seen)
			get_tree().quit()


func _at(t: float, key: String, f: Callable) -> void:
	if _t >= t and not _done.has(key):
		_done[key] = true
		f.call()


func _alive() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for e in _mons:
		if is_instance_valid(e) and e.alive:
			out.append(e)
	return out


## n-tes lebendes Monster dieser Stufe fällt (Schale und Leben auf einmal)
func _kill_tier(tier: String, n: int) -> void:
	var list := _alive().filter(func(e: Enemy) -> bool: return e.data["tier"] == tier)
	if list.size() == 0:
		return
	var e: Enemy = list[mini(n, list.size() - 1)] if tier != "leicht" else list[0]
	e.shell = 0.0
	e.hp = 1.0
	e.take_damage(1e6)


func _brood_step() -> void:
	for e in _alive():
		if e.role() == "brueter":
			e.take_damage(e.max_hp * 0.3)
