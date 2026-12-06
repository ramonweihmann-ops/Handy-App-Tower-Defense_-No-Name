extends Node
## Prüffilm aller Effekte eines Champions (Mockup „Effekte der Champions“): zuerst Grundangriff mit Spezialfähigkeit
## und Talenten, danach die Superfähigkeit. Aufruf (mit Fenster, feste Bildrate):
##   godot --fixed-fps 30 --path game -- --autotest --level=12 --profile=zahlend --squad=<held> --super=1 --spezial=3
##     --faehigkeiten=3 --effekt-schau=<ordner>[:<symbiose>]
##   → <ordner>/a_000.jpg … (Angriff, 3 s) und <ordner>/u_000.jpg … (Superfähigkeit, 5 s), je 15 Bilder pro Sekunde
## Fünf zähe, langsame Gegner stehen auf der Brücke, die Wellen und die Booster bleiben aus, die Superfähigkeit löst
## erst im zweiten Teil aus. Mit „:<symbiose>“ (Kennung aus CardRules.SYMBIOSES) ist diese Symbiose von Anfang an aktiv.

const EVERY := 2
const A_COUNT := 45
const U_COUNT := 75

var main: Node
var out_dir := ""
var _t := 0.0
var _spawned := false
var _phase := 0
var _frame := 0
var _tick := 0


func _process(delta: float) -> void:
	if main.state != "battle":
		return
	var b: Battle = main.battle
	_t += delta
	var sym := out_dir.get_slice(":", 1) if out_dir.contains(":") else ""
	if sym != "":
		b.symbioses[sym] = true
	for i in main._booster_cd.size():
		main._booster_cd[i] = 999.0
	if not _spawned:
		if _t < 1.0:
			return
		_spawned = true
		_clear_others(b)
		var kinds: Array = GameData.world_kinds(b.level)
		var spots := [Vector3(-1.6, 0, 0.5), Vector3(0.0, 0, 0.56), Vector3(1.6, 0, 0.62), Vector3(-0.8, 0, 0.3), Vector3(0.9, 0, 0.36)]
		for i in spots.size():
			var s: Vector3 = spots[i]
			var e := b.spawn_enemy(kinds[i % kinds.size()], Vector3(s.x, 0, b.spawn_z() * s.z))
			e.hp = 1e9
			e.max_hp = 1e9
			e.speed *= 0.3
		_t = 0.0
		return
	_clear_others(b)
	if _phase == 0:
		for h in b.heroes:
			h._ult_cd = 999.0
		if _t < 0.8:
			return
		_shoot("a")
		if _frame >= A_COUNT:
			_phase = 1
			_frame = 0
			_tick = 0
			for h in b.heroes:
				h._ult_cd = 0.0
				h.activate_ult()
	else:
		_shoot("u")
		if _frame >= U_COUNT:
			get_tree().quit()


## Nachrückende Gegner der Welle entfernen, damit nur die fünf zähen Ziele stehen
func _clear_others(b: Battle) -> void:
	for e in b.enemies.duplicate():
		if e.max_hp < 1e8:
			b.enemies.erase(e)
			e.queue_free()


func _shoot(prefix: String) -> void:
	_tick += 1
	if _tick % EVERY == 0:
		get_viewport().get_texture().get_image().save_jpg("%s/%s_%03d.jpg" % [out_dir.get_slice(":", 0), prefix, _frame], 0.92)
		_frame += 1
