extends Node
## Prüfung des Monster-Baukastens für die Welten 5–32 in einem einzigen Kampf (scripts/test.sh).
## Aufruf: godot --headless --fixed-fps 60 --path game -- --autotest --testkarte=25,1,brocken+lynx+fritzi,god
##   --baukasten-check[=von-bis]   (Welten, Standard 5-32)
## Je Welt: die drei Monster der Welt kommen zweimal, nach 4 s kurz vor der Mauer, nach 12 s noch einmal am Eingang.
## Zuerst schauen die Helden nur zu (Gift, Dieb, Ansturm, Explodierer an der Mauer), nach 14 s sind alle angeschlagen,
## danach schießen die Helden, ab 26 s räumen sie mit viel Schaden auf (Teilung, Schale, Wiederkehr, Dieb erwischt,
## Köder). Jede Eigenschaft der Welt muss dabei mindestens einmal vorkommen.

var main: Node
var span := "5-32"
## Prüfbilder (--baukasten-frames=<ordner>[:von-bis]): alle 0,1 s ein Bild der ersten Welt, Standard 4 s bis 21 s,
## Dateiname f_<Zehntelsekunde>.png; danach Ende
var rec_dir := ""
var rec_from := GROUP_A
var rec_to := 21.0
## Nur ein Monster der Welt auftreten lassen (--baukasten-only=<0|1|2>, für einen Clip je Monster); -1 = alle drei
var only := -1
## Wann eine Eigenschaft zum ersten Mal auftritt (Ausgabe „BK-SEEN welt zeit schlüssel“, für die Monster-Clips)
var _known := {}
var _rec_n := 0
var _rec_acc := 0.0
var _w := -1
var _t := 0.0
var _fails: Array[String] = []
const GROUP_A := 4.0
const GROUP_B := 12.0
const HURT := 14.0
const WATCH := 26.0
var _ll := 1
var _kinds: Array = []
const CLEAN := 16.0

## Welt (Nummer wie im Spiel) → Schlüssel aus MonsterTraits.seen, die vorkommen müssen
const NEED := {
	5: ["schwarm", "gift", "brueter", "schuss"],
	6: ["explodiert", "beschuetzer", "schale_zerbrochen"],
	7: ["graeber", "ansturm", "aufprall"],
	8: ["phase", "schuss", "nebel"],
	9: ["schwarm", "phase", "portal", "wueterich"],
	10: ["brueter", "schild_zerbrochen"],
	11: ["schwarm", "samen", "schale_zerbrochen"],
	12: ["heiler", "selbstheilung"],
	13: ["explodiert", "schwamm", "blitz", "schale_zerbrochen"],
	14: ["explodiert", "blitz", "werfer"],
	15: ["explodiert", "beschuetzer", "teilung"],
	16: ["dieb", "dieb_erwischt", "koeder"],
	17: ["schwarm", "blitz"],
	18: ["explodiert", "schild_zerbrochen"],
	19: ["schwarm", "teilung", "wiederkehr", "schweissen"],
	20: ["sprung", "schuss", "stoerung", "schweissen"],
	21: ["schwarm", "abwurf", "schild_zerbrochen", "ballon_geplatzt"],
	22: ["anfuehrer", "schuss", "schale_zerbrochen", "ballon_geplatzt"],
	23: ["explodiert", "brueter", "selbstheilung"],
	24: ["schwarm", "gift", "graeber", "schwamm"],
	25: ["explodiert_an_mauer", "stoerung", "sprung", "schale_zerbrochen"],   # Kinderboss-Welt seit 17.12.2026
	26: ["schwarm", "fluch", "beschuetzer", "wiederkehr"],
	27: ["teilung", "anfuehrer", "ei_gelegt"],
	28: ["schwarm", "fluch", "schuss", "beschuetzer", "ei_gelegt"],
	29: ["explodiert_an_mauer", "ansturm", "schale_zerbrochen", "heiler", "schwamm"],
	30: ["teilung", "portal", "koeder"],
	31: ["schwarm", "gift", "schuss", "wiederkehr", "haeutung"],
	32: ["explodiert", "beschuetzer", "wueterich"],
}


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
	b.elapsed = 0.0   # die Zeitgrenze des automatischen Tests gilt je Welt
	if _t >= GROUP_A and _t - delta < GROUP_A:
		# Gruppe A kurz vor der Mauer (Mauer-Eigenschaften, Ansturm, Abwurf); vorher klingen Feuer und Felder
		# der vorigen Welt ab
		for i in 3:
			if only >= 0 and i != only:
				continue
			var e := b.spawn_enemy(_kinds[i], Vector3(-1.4 + 1.4 * i, 0, Battle.FENCE_Z - 6.0 * b.z_scale), _ll)
			e.damage_taken = 0.0   # bis zum Aufräumen unverwundbar (Reste von Feuer und Feldern der vorigen Welt)
		if only < 0 and GameData.world_feature(_ll) != "":
			# Feature-Monster der Welt auf halber Strecke (Giftpfeil schießt, Königin legt Eier, Mechaniker schweißt)
			var f := b.spawn_enemy(GameData.world_feature(_ll), Vector3(0.0, 0, b.spawn_z() * 0.55), _ll)
			f.damage_taken = 0.0
	if _t >= GROUP_B and _t - delta < GROUP_B:
		# Gruppe B am Eingang wie in einer Welle (Schwärme mit Begleitern, Gräber, Portal, Nebel, Dieb), dicht
		# beieinander
		for i in 3:
			if only >= 0 and i != only:
				continue
			var swarm: bool = MonsterTraits.for_enemy(_ll, _kinds[i]).get("role", "") == "schwarm"
			var e := b.spawn_enemy(_kinds[i], Vector3.INF if swarm else Vector3(-1.2 + 1.2 * i, 0, b.spawn_z() + 1.0 + 0.5 * i), _ll)
			e.damage_taken = 0.0
			if e.role() == "portal":
				# erster Sprung sicher vor dem Beschuss (sonst zufällig 2,5–3,5 s: manchmal schon vorher erwischt)
				e._role_cd = minf(e._role_cd, 1.0)
	if _t >= HURT and _t - delta < HURT:
		# alle Monster angeschlagen, wie von einer Explosion (Heiler, Brüter, Selbstheilung, Schwamm)
		b.soak_hit = true
		for e in b.enemies.duplicate():
			if is_instance_valid(e) and e.alive:
				e.damage_taken = 1.0
				e.take_damage(e.max_hp * 0.3)
		b.soak_hit = false
		# ab jetzt schießen die Helden normal (ein fliehender Dieb wird erwischt)
		for h in b.heroes:
			h.set_process(true)
	if _t >= WATCH and _t - delta < WATCH:
		# Aufräumen: die Helden schießen kräftig
		for h in b.heroes:
			b.hero_damage[h.id] = 2.5
	for k in MonsterTraits.seen:
		if not _known.has(k):
			_known[k] = true
			print("BK-SEEN %d %.1f %s" % [_w, _t, k])
	if rec_dir != "" and _t >= rec_from:
		_rec_acc += delta
		if _rec_acc >= 0.1 - 0.0001:
			_rec_acc -= 0.1
			get_viewport().get_texture().get_image().save_png(rec_dir.path_join("f_%04d.png" % roundi(_t * 10.0)))
			_rec_n += 1
			if _t >= rec_to:
				print("BAUKASTEN-BILDER fertig ", MonsterTraits.seen)
				get_tree().quit()
	if _t < WATCH + CLEAN:
		return
	_check()
	_w += 1
	if _w > to:
		_check_field(b)
		print("BAUKASTEN-CHECK fertig: ", "ok" if _fails.is_empty() else "FEHLT " + ", ".join(PackedStringArray(_fails)))
		get_tree().quit()
		return
	_start(b)


func _start(b: Battle) -> void:
	_t = 0.0
	for e in b.enemies.duplicate():
		e.queue_free()
	b.enemies.clear()
	MonsterTraits.seen.clear()
	_known.clear()
	b.ammo.add("normal", 60)
	for h in b.heroes:
		h.set_process(false)
		b.hero_damage[h.id] = 1.0
	_ll = (_w - 1) * GameData.LEVELS_PER_WORLD + 1
	_kinds = GameData.world_kinds(_ll)


func _check() -> void:
	var miss: Array[String] = []
	for key in NEED.get(_w, []):
		var hit := false
		for s in MonsterTraits.seen:
			if str(s).begins_with(key):
				hit = true
				break
		if not hit:
			miss.append(key)
	print("BAUKASTEN welt=%d %s seen=%s" % [_w, "ok" if miss.is_empty() else "fehlt:" + ",".join(PackedStringArray(miss)), MonsterTraits.seen])
	for m in miss:
		_fails.append("W%d:%s" % [_w, m])


## Kraftfeld: ein riesiger Treffer nimmt höchstens FIELD_BURST × Rate des Lebens, nach einer Sekunde kommt
## die Rate dazu; ohne Feld (frühere Level, Bosse) wirkt der Treffer ganz
func _check_field(b: Battle) -> void:
	var e := b.spawn_enemy(GameData.world_kinds(1)[0], Vector3(0, 0, b.spawn_z() * 0.5), 1)
	e.armor = 0.0
	e.shell = 0.0
	e.damage_taken = 1.0
	var rate := 0.3
	var burst := rate * GameData.FIELD_BURST
	e.raise_field(rate)
	var shown := e.take_damage(e.max_hp * 10.0)
	var first := 1.0 - e.hp / e.max_hp
	e.take_damage(e.max_hp * 10.0)
	var second := 1.0 - e.hp / e.max_hp
	e._refill_field(1.0)
	e.take_damage(e.max_hp * rate * 0.5)
	var third := 1.0 - e.hp / e.max_hp
	var ok := is_equal_approx(first, burst) and is_equal_approx(second, first) \
			and is_equal_approx(shown, e.max_hp * burst) \
			and absf(third - first - rate * 0.5) < 0.01
	ok = ok and not GameData.has_field(GameData.FIELD_FROM - 1) and GameData.has_field(GameData.FIELD_FROM)
	e.field = false
	e.take_damage(e.max_hp * 10.0)
	ok = ok and not e.alive
	print("BAUKASTEN kraftfeld ", "ok" if ok else "FEHLER", " %.2f %.2f %.2f" % [first, second, third])
	if not ok:
		_fails.append("Kraftfeld")
