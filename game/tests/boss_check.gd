extends Node
## Prüfung der Boss-Fähigkeiten für die Welten 5–32 in einem einzigen Kampf (scripts/test.sh).
## Aufruf: godot --headless --fixed-fps 60 --path game -- --autotest --testkarte=25,1,brocken+lynx+fritzi,god
##   --boss-check[=von-bis]   (Welten, Standard 5-32)
## Je Welt: der Boss der Welt steht auf der Bahn, vor ihm und hinter ihm je zwei Monster der Welt. Die Helden schauen
## nur zu. Nach 0,5 s benutzt der Boss seine Haupt-Fähigkeit, nach 10 s (Wutphase) die Wut-Fähigkeit. Beide müssen
## ihre Wirkung zeigen (MonsterTraits.seen „wirkt_…“), ohne Skriptfehler.

var main: Node
var span := "5-32"
var _w := -1
var _t := 0.0
var _fails: Array[String] = []
var _ll := 1
var _boss: Enemy
var _seen_main := false
## Prüfbilder (--boss-frames=<ordner>): alle 0,1 s ein Bild, 5,5 s nach Haupt- und Wut-Fähigkeit
var rec_dir := ""
var _rec_acc := 0.0
var _rec_n := 0
const REC_LEN := 5.5
const MAIN_AT := 0.5
const WUT_AT := 10.0
const KILL_AT := 9.0
const END := 19.0


func _process(delta: float) -> void:
	if main.state != "battle":
		return
	var b: Battle = main.battle
	b._spawn_queue.clear()
	b._wave_timer = 0.0
	if not b.running:
		return
	var from := int(span.get_slice("-", 0))
	var to := int(span.get_slice("-", 1))
	if _w < 0:
		_w = from
		_start(b)
		return
	_t += delta
	b.elapsed = 0.0
	if not is_instance_valid(_boss) or _boss.skills == null:
		_fails.append("W%d:kein_boss" % _w)
		_next(b, to)
		return
	var s: BossSkills = _boss.skills
	s._cd = 999.0   # nur die Prüfung löst aus
	if _t >= MAIN_AT and _t - delta < MAIN_AT:
		MonsterTraits.seen.clear()
		if s.main_id == "ansturm":
			_boss.speed = float(_boss.data["speed"]) * b.z_scale
		s._use(s.main_id, s.main_name)
	if _t >= KILL_AT and _t - delta < KILL_AT:
		# Hauptfähigkeit ausgewertet; ein Monster fällt (für das Spukheer)
		_seen_main = _has_effect()
		for e in b.enemies.duplicate():
			if is_instance_valid(e) and e.alive and not e.is_boss() and e.seed_t <= 0.0:
				e.damage_taken = 1.0
				e.take_damage(e.max_hp * 10.0)
				break
	if _t >= WUT_AT and _t - delta < WUT_AT:
		MonsterTraits.seen.clear()
		s._wut = true
		s._use(s.wut_id, s.wut_name)
	if rec_dir != "":
		var part := "m" if _t >= MAIN_AT and _t < MAIN_AT + REC_LEN else ("w" if _t >= WUT_AT and _t < WUT_AT + REC_LEN else "")
		if part != "":
			_rec_acc += delta
			if _rec_acc >= 0.1 - 0.0001:
				_rec_acc -= 0.1
				get_viewport().get_texture().get_image().save_png(rec_dir.path_join("w%02d_%s_%03d.png" % [_w, part, _rec_n]))
				_rec_n += 1
		else:
			_rec_n = 0
			_rec_acc = 0.0
	if _t < END:
		return
	var ok_wut := _has_effect()
	print("BOSS welt=%d %s/%s haupt=%s wut=%s" % [_w, s.main_id, s.wut_id, _seen_main, ok_wut])
	if not _seen_main:
		_fails.append("W%d:%s" % [_w, s.main_id])
	if not ok_wut:
		_fails.append("W%d:%s" % [_w, s.wut_id])
	_next(b, to)


func _next(b: Battle, to: int) -> void:
	_w += 1
	if _w > to:
		print("BOSS-CHECK fertig: ", "ok" if _fails.is_empty() else "FEHLT " + ", ".join(PackedStringArray(_fails)))
		get_tree().quit()
		return
	_start(b)


func _has_effect() -> bool:
	for k in MonsterTraits.seen:
		if str(k).begins_with("wirkt_"):
			return true
	return false


func _start(b: Battle) -> void:
	_t = 0.0
	_seen_main = false
	for e in b.enemies.duplicate():
		e.queue_free()
	b.enemies.clear()
	b.dark_t = 0.0
	b.ink_t = 0.0
	for h in b.heroes:
		h.set_process(false)
		h._stun_t = 0.0
		h._stun_immune = 0.0
	_ll = (_w - 1) * GameData.LEVELS_PER_WORLD + GameData.LEVELS_PER_WORLD
	var kinds: Array = GameData.world_kinds(_ll)
	var z := b.spawn_z() * 0.4
	_boss = b.spawn_enemy(kinds[3], Vector3(0.0, 0.0, z), _ll)
	_boss.damage_taken = 0.0
	_boss.speed = 0.0   # bleibt stehen (Ansturm, Sturzflug, Sprung bewegen ihn trotzdem)
	_boss._spawn_cd = 999.0
	for i in 4:
		var p := Vector3(-0.8 + 1.6 * (i % 2), 0.0, z + (2.5 if i < 2 else -2.5))
		var e := b.spawn_enemy(kinds[0], p, _ll, false, {})
		e.hp *= 0.5   # angeschlagen (Heilung)
		e.speed = 0.0
