class_name Enemy
extends Node3D
## Ein Gegner: läuft auf den Energiezaun zu und greift ihn an, sobald er ihn erreicht.

## Alle Gegner werden in dieser Größe dargestellt.
const VIS_SCALE := 1.45

var kind := ""
var look := ""   # Boss oder Monster je Welt (GameData.enemy_look), leer = Grundmodell
var data: Dictionary
var battle: Battle
var hp := 1.0
var max_hp := 1.0
var speed := 1.0
var armor := 0.0
var dps := 1.0
var xp := 1
var size := 1.0
var alive := true
var attacking := false

var _t := 0.0
var _phase := 0.0
var _base_x := 0.0
var _burn_dps := 0.0
var _burn_t := 0.0
var _burn_tick := 0.0
var _slow := 0.0
var _slow_t := 0.0
var _flash := 0.0
var _appear := 0.0
var _spawn_cd := 5.0
var _visual: Node3D
var _mats: Array[StandardMaterial3D] = []
var _wiggle: Array[Node3D] = []
var _ice_tint := 0.0
var _last_tint_key := 0.0
## Fertiges 3D-Modell (wenn vorhanden) mit Animationen und Aufblitz-Überlagerung.
var _model: Node3D
var _anim: AnimationPlayer
var _overlay: StandardMaterial3D
var _overlay_on := false
var _anim_name := ""
## Färbung der Welt (Weiß = Originalfarben), vor setup() setzen.
var tint := Color(1, 1, 1)
## Schadensfaktor des Levels (GameData.dps_mult), vor setup() setzen.
var dps_scale := 1.0
## Eigenschaften der Welt (MonsterTraits), vor setup() setzen; leer = Monster wie bisher.
var traits := {}
## Schale: eigener Balken, der zuerst Schaden nimmt und einmal zerbricht (blau im Kampfbildschirm)
var shell := 0.0
var max_shell := 0.0
## Flug: schwebt über der Bahn; Feuerflächen und Schwerkraftfelder erreichen ihn nicht
var flying := false
## Boss-Fähigkeiten (BossSkills), nur im Abenteuer
var skills: BossSkills
## Magmapanzer und Ähnliches: Anteil des Schadens, den er gerade nimmt (1 = voll)
var damage_taken := 1.0
var _shoot_cd := 0.6
var _shooting := false
var _broods: Array = []
var _revived := false
var _stone_t := 0.0
var _raging := false
var _burn_cd := 0.0
## Dauerhaftes Leuchten über dem Modell (Explodierer rot, Wüterich, Magmapanzer), Stärke 0–1
var glow_col := Color(0, 0, 0)
var glow := 0.0
## Schildkugel der Schale (ShieldBubble)
var _shield: ShieldBubble
const FLY_H := 0.9
## Monster-Baukasten, Welten 5–32 (Stand 16.12.2026)
var fogged := false          # hinter einem Nebelhünen und noch weit weg: nicht zielbar (Battle._update_auras)
var lead_boost := 0.0        # Anführer in der Nähe: so viel schneller (Battle._update_auras)
var split_gen := 0           # Teilung: so oft hat sich die Linie schon geteilt
var seed_t := 0.0            # Samen: keimt nach dieser Zeit zu einem normalen Monster
var _seed_dur := 1.0         # Samen oder Ei: ganze Wartezeit
var _egg: Node3D             # Ei der Skarabäus-Königin (statt des verkleinerten Monsters)
var _roll := 1.0             # Schneeball-Roller: so viel größer als am Start
var _eggs := 0               # Skarabäus-Königin: so viele Eier gelegt
var _hidden_t := 0.0         # unter der Erde, im Portal oder in der Phase: nicht angreifbar
var _hide_kind := ""         # "dig", "portal", "phase"
var _vis_mult := 1.0         # Größe des Modells (Samen, Abtauchen, Portal)
var _dig_i := 0
var _bait_t := 0.0           # so lange lockt der Köder schon (nur mit „bait_s“)
var _role_cd := 0.0          # Takt der Rolle (Portal, Sprung, Wurf, Heilen, Schutz, Ring)
var _role_n := 0
var _blink_cd := 0.0         # Phase: Takt
var _dmg_cd := 0.0           # Takt der Schadensart (Gift, Blitz, Fluch, Störung)
var _leap_t := -1.0          # Sprung oder Wurf durch die Luft: Fortschritt 0–1, sonst < 0
var _leap_dur := 0.5
var _leap_from := Vector3.ZERO
var _leap_to := Vector3.ZERO
var _leap_h := 1.2
var _charging := false
var _stolen: Array[String] = []
var _fleeing := false
var _dropped := false
var _since_hit := 0.0
var _guard_t := 0.0          # Schutzschild eines Beschützers läuft ab
var _soak := 0.0             # Schwamm: bläst sich kurz auf
var _fx_cd := 0.0
var _shots := 0
## Boss-Fähigkeiten: Tempo-Schub (Kriegsruf, Glitzerspur, Ereignishorizont) und Schlucken (Schwarzes Loch)
var boost := 0.0
var boost_t := 0.0
var absorb := false
var absorbed := 0.0
## Farbe des Leuchtens je Schadensart (Explodierer, Störung)
const DMG_COL := {"feuer": Color(1.0, 0.45, 0.05), "gift": Color(0.4, 1.0, 0.15), "frost": Color(0.45, 0.82, 1.0),
	"blitz": Color(0.55, 0.7, 1.0), "explo": Color(1.0, 0.12, 0.05), "stoerung": Color(0.75, 0.3, 1.0)}
const GUARD_COL := Color(0.95, 0.45, 0.85)
const HEAL_COL := Color(0.35, 1.0, 0.45)
const LEAD_COL := Color(1.0, 0.8, 0.2)
const DIRT_COL := Color(0.5, 0.38, 0.26)   # aufgewühlte Erde des Gräbers
const CURSE_COL := Color(0.62, 0.2, 0.95)
const WELD_COL := Color(1.0, 0.72, 0.3)       # Schweißstrahl des Mechaniker-Bots
const SNOW_COL := Color(0.9, 0.95, 1.0)
const EGG_COL := Color(0.93, 0.82, 0.52)


func setup(kind_: String, battle_: Battle, hp_mult: float) -> void:
	kind = kind_
	battle = battle_
	data = GameData.ENEMIES[kind]
	max_hp = float(data["hp"]) * hp_mult
	hp = max_hp
	speed = float(data["speed"]) * randf_range(0.92, 1.08) * battle.z_scale
	armor = float(data["armor"])
	dps = float(data["dps"]) * dps_scale
	xp = int(data["xp"])
	size = float(data["size"])
	_phase = randf() * TAU
	_base_x = position.x
	scale = Vector3.ONE * VIS_SCALE
	_build_visual()
	_visual.scale = Vector3.ONE * 0.01
	_apply_traits()


## Eigenschaften der Welt übernehmen (MonsterTraits)
func _apply_traits() -> void:
	if traits.is_empty():
		return
	var life := str(traits.get("life", ""))
	match life:
		"schale":
			# Schale statt Rüstung: etwa genauso zäh wie vorher, aber sichtbar (blauer Balken)
			max_shell = max_hp * MonsterTraits.SHELL_SHARE
			shell = max_shell
			armor = 0.0
			_shield = ShieldBubble.attach(self)
		"schild":
			# Schild: kleiner als die Schale, lädt sich aber wieder auf
			max_shell = max_hp * MonsterTraits.SHIELD_SHARE
			shell = max_shell
			armor = 0.0
			_shield = ShieldBubble.attach(self)
		"flug":
			flying = true
			position.y = FLY_H
		"selbstheilung", "teilung", "schwamm", "phase":
			armor = 0.0
	if life == "phase":
		_blink_cd = MonsterTraits.PHASE_EVERY * (0.15 + 0.35 * fmod(_phase, 1.0))
	if traits.has("body"):
		# weniger Leben für das ganze Monster, die Teile erben es (Schattenkugeln in Welt 30)
		max_hp *= float(traits["body"])
		hp = max_hp
	if traits.has("armor"):
		armor = float(traits["armor"])
	var dm := str(traits.get("dmg", ""))
	match role():
		"explodierer":
			glow_col = DMG_COL.get(dm, DMG_COL["explo"])
			glow = 1.0
		"brueter":
			_broods = [0.75, 0.5, 0.25]
		"flitzer":
			speed *= float(traits.get("fast", MonsterTraits.DASH_SPEED))
		"portal":
			_role_cd = 2.5 + fmod(_phase, 1.0)
		"springer":
			_role_cd = 0.6 + fmod(_phase, 1.0) * MonsterTraits.HOP_EVERY
		"werfer":
			_role_cd = 1.2
		"eierleger":
			_role_cd = 1.0 + fmod(_phase, 1.0)
		"heiler", "beschuetzer", "anfuehrer":
			_role_cd = 0.4 + 0.6 * fmod(_phase, 1.0)
			glow_col = HEAL_COL if role() == "heiler" else (GUARD_COL if role() == "beschuetzer" else LEAD_COL)
			glow = 0.45
		"koeder":
			glow_col = Color(0.85, 0.95, 1.0)
			glow = 0.8
		"nebel":
			MonsterFx.fog(self, size)
	if dm == "stoerung":
		glow_col = DMG_COL["stoerung"]
		glow = 0.6
	_dmg_cd = 1.0 + fmod(_phase, 1.0)


func role() -> String:
	return str(traits.get("role", ""))


## Köder: zieht die Schüsse auf sich. Mit „bait_s“ nur so viele Sekunden, nachdem er zum ersten Mal zu treffen war;
## danach hört er auf zu leuchten und die Helden schießen wieder auf den vordersten Gegner.
func is_luring() -> bool:
	return role() == "koeder" and (not traits.has("bait_s") or _bait_t < float(traits["bait_s"]))


## Innerer Rand der Brücke (Mitte bis Geländer); Gegner bleiben mit ihrer ganzen Breite davor
const LANE_HALF := 4.2
var _fence_fx := 0.0
var _half_w := 0.0


func lane_limit() -> float:
	return maxf(0.0, LANE_HALF - maxf(_half_w, radius()))


func keep_on_bridge() -> void:
	var lim := lane_limit()
	position.x = clampf(position.x, -lim, lim)
	_base_x = clampf(_base_x, -lim, lim)


func is_boss() -> bool:
	return data["tier"] == "boss"


func aim_point() -> Vector3:
	return global_position + Vector3(0, size * 0.55 * VIS_SCALE, 0)


## Höhe über dem Boden für den Lebensbalken.
func top_height() -> float:
	return (size * 1.25 + 0.3) * VIS_SCALE


## Halbe Breite am Boden (für Treffer durch Explosionen).
func radius() -> float:
	return size * 0.5 * VIS_SCALE


func ready_as_target() -> bool:
	return alive and _appear > 0.35 and _stone_t <= 0.0 and _hidden_t <= 0.0 and not fogged and not battle.in_dark(self)


## Sternenstaub (Fünkchen): eine Weile mehr Schaden nehmen
var _vuln := 0.0
var _vuln_t := 0.0


func mark_vulnerable(extra: float, duration: float) -> void:
	_vuln = maxf(_vuln, extra)
	_vuln_t = maxf(_vuln_t, duration)


## Fadenkreuz (Mister Smoking): Wer es trägt, wird vom ganzen Team leichter voll getroffen (Battle.cross_crit) und
## verliert mit dem Talent „Schwachstelle“ Panzerung (Battle.cross_armor_cut). gold = starke Fassung (Im Visier, Zugriff).
var _cross_t := 0.0
var _cross: MeshInstance3D
var _cross_gold := false
var _cross_pop := 1.0
const CROSS_MAX := 2.6


func cross(duration: float, gold := false) -> void:
	if not alive:
		return
	if _cross_t <= 0.0:
		_cross_pop = 0.0
		if armor > 0.0 and battle.cross_armor_cut() > 0.0:
			# Schwachstelle: die Panzerung platzt auf
			Fx.burst(battle, global_position + Vector3(0, top_height() * 0.8, 0), Color(0.62, 0.66, 0.74), 6, 3.4, 0.075, 0.45)
	_cross_t = maxf(_cross_t, duration)
	if not is_instance_valid(_cross) or gold != _cross_gold:
		if is_instance_valid(_cross):
			_cross.queue_free()
		_cross_gold = gold
		_cross = AgentFx.cross_quad(gold, _cross_size())
		_cross.position.y = size * 0.55
		add_child(_cross)
	_cross.visible = true
	_update_cross(0.0)


func in_cross() -> bool:
	return _cross_t > 0.0


## Das Fadenkreuz ist so breit wie der Gegner; bei Bossen bleibt es kleiner, damit man sie noch sieht
func _cross_size() -> float:
	return minf(1.05 * size * VIS_SCALE, CROSS_MAX)


## Fadenkreuz schnappt beim Setzen zu, dreht sich langsam und blendet in der letzten halben Sekunde aus
func _update_cross(delta: float) -> void:
	_cross_t -= delta
	_cross_pop += delta
	if not is_instance_valid(_cross):
		return
	if _cross_t <= 0.0:
		_cross.visible = false
		return
	var pp := maxf(0.0, 1.0 - _cross_pop / 0.16)
	_cross.set_instance_shader_parameter("size", _cross_size() * (1.0 + 0.6 * pp))
	_cross.set_instance_shader_parameter("angle", _t * 0.7 + _phase)
	_cross.set_instance_shader_parameter("alpha", minf(1.0, _cross_t / 0.5) * (1.0 - 0.5 * pp))


## Panzerung, wie sie gerade zählt: im Fadenkreuz um den Anteil der „Schwachstelle“ geringer
func _armor_now() -> float:
	if armor <= 0.0 or _cross_t <= 0.0:
		return armor
	return armor * (1.0 - battle.cross_armor_cut())


func take_damage(amount: float) -> float:
	if not alive:
		return 0.0
	var arm := _armor_now()
	if arm < armor:
		Hero.note("Schwachstelle")
	if _stone_t > 0.0 or _hidden_t > 0.0:
		return 0.0
	if absorb:
		# Schwarzes Loch: der Schuss verschwindet im Schlund und kommt später als Welle zurück
		absorbed += amount
		return 0.0
	var dealt := amount * (1.0 - arm) * (1.0 + (_vuln if _vuln_t > 0.0 else 0.0)) * damage_taken
	if battle.soak_hit and traits.get("life", "") == "schwamm":
		dealt *= _sponge()
	if battle.ink_t > 0.0 and lane_progress() < BossSkills.INK_SHARE:
		dealt *= BossSkills.INK_TAKEN   # Tintenwolke: hinten in der Tinte nur halber Schaden
	_hurt(dealt)
	if field:
		dealt = _passed   # Schadenszahl: nur, was durch das Kraftfeld kam
	_flash = 1.0
	if hp <= 0.0:
		_die()
	return dealt


## Kraftfeld (GameData.has_field): was es gerade noch durchlässt, als Anteil des Lebens
var field := false
var _field := 0.0
var _field_rate := 0.0
var _field_fx: ShieldBubble
var _passed := 0.0
const FIELD_COL := Color(0.1, 1.0, 0.75)


func raise_field(rate: float) -> void:
	field = true
	_field_rate = rate
	_field = rate * GameData.FIELD_BURST


func _refill_field(delta: float) -> void:
	_field = minf(_field_rate * GameData.FIELD_BURST, _field + delta * _field_rate)


func _through_field(dealt: float) -> float:
	var out := minf(dealt, _field * max_hp)
	_field -= out / max_hp
	_passed = out
	if out < dealt * 0.5:
		MonsterTraits.note("kraftfeld")
		if not is_instance_valid(_field_fx):
			_field_fx = ShieldBubble.attach(self, false, FIELD_COL)
			_field_fx.position.y = _body_mid()
		_field_fx.flash()
	return out


## Mitte des sichtbaren Modells über dem Boden (schwebende Monster wie die Schattenkugel sitzen höher)
func _body_mid() -> float:
	var lo := INF
	var hi := -INF
	for n in _visual.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if not m.visible or m.mesh == null:
			continue
		var b := global_transform.affine_inverse() * m.global_transform * m.get_aabb()
		lo = minf(lo, b.position.y)
		hi = maxf(hi, b.end.y)
	return clampf((lo + hi) * 0.5, size * 0.45, size * 1.4) if hi > lo else size * 0.6


## Schaden erst auf die Schale, der Rest aufs Leben; Brüter werfen bei 75/50/25 % ihre Brut ab
func _hurt(dealt: float) -> void:
	if _stone_t > 0.0 or _hidden_t > 0.0:
		return   # Stein (Wiederkehr), unter der Erde, im Portal: auch Brand und Flächenschaden prallen ab
	_since_hit = 0.0
	if field and dealt > 0.0:
		dealt = _through_field(dealt)
	if shell > 0.0:
		shell -= dealt
		if shell > 0.0:
			if _shield and dealt > 0.0:
				_shield.hit()
			return
		dealt = -shell
		shell = 0.0
		_break_shell()
	hp -= dealt
	while not _broods.is_empty() and hp > 0.0 and hp <= max_hp * float(_broods[0]):
		_broods.pop_front()
		_brood()


func _break_shell() -> void:
	MonsterTraits.note("schutz_zerbrochen" if _guard_t > 0.0 else ("schild_zerbrochen" if traits.get("life", "") == "schild" else "schale_zerbrochen"))
	Sfx.play("pop", 0.1)
	if is_instance_valid(_shield):
		_shield.shatter(battle)
	_shield = null


## Brüter: ein kleines Monster platzt aus Rücken oder Bauch
func _brood() -> void:
	var k := str(traits.get("brood", ""))
	if k == "":
		return
	MonsterTraits.note("brueter")
	var p := position + Vector3(0.0, 0.0, 0.7)
	p.y = 0.0
	Fx.burst(battle, aim_point(), Color(1.0, 0.5, 0.1) if traits.get("dmg", "") == "feuer" else Color(0.5, 1.0, 0.4), 14, 3.6, 0.09, 0.4)
	battle.spawn_later(k, p, MonsterTraits.BROOD_HP)


func apply_burn(burn_dps: float, duration: float) -> void:
	_burn_dps = maxf(_burn_dps, burn_dps)
	_burn_t = maxf(_burn_t, duration)


## Zurückstoßen (Rollos Wuchtkanone): starke Gegner weniger, Bosse kaum
func knockback(dist: float) -> void:
	if not alive:
		return
	var k := 0.3 if is_boss() else (0.6 if data["tier"] == "stark" else 1.0)
	position.z = maxf(battle.spawn_z(), position.z - dist * k)
	attacking = false


## Zur Mitte ziehen (Novas Schwerkraftfeld): Anteil f der Strecke zum Punkt c
func pull_to(c: Vector3, f: float) -> void:
	if not alive or is_boss() or flying:
		return
	_base_x = lerpf(_base_x, c.x, f)
	position.x = lerpf(position.x, c.x, f)
	var nz := lerpf(position.z, c.z, f * 0.5)
	if nz < position.z:
		attacking = false
	position.z = nz


## Hack (Nerd): läuft eine Weile rückwärts. Festgezurrt (Biker): steht still und greift nicht an.
## Starke Gegner und Bosse schütteln beides schneller ab (wie beim Zurückstoßen).
var _reverse_t := 0.0
var _hold_t := 0.0
var _hold_ring: Node3D


func _resist() -> float:
	return 0.3 if is_boss() else (0.6 if data["tier"] == "stark" else 1.0)


func hack(duration: float) -> void:
	if not alive:
		return
	_reverse_t = maxf(_reverse_t, duration * _resist())
	attacking = false


func is_hacked() -> bool:
	return _reverse_t > 0.0


func hold(duration: float) -> void:
	if not alive:
		return
	_hold_t = maxf(_hold_t, duration * _resist())
	if not is_instance_valid(_hold_ring):
		# zwei Kettenringe um den Körper, solange er festgezurrt ist
		_hold_ring = Node3D.new()
		var m := Fx.mat(Color(0.82, 0.84, 0.92), 0.15, 0.85, 0.3)
		for k in 2:
			# Maße in der eigenen Größe des Gegners (der Knoten ist schon mit VIS_SCALE vergrößert)
			var ring := Fx.torus(size * 0.5, size * 0.6, m)
			ring.position.y = size * (0.35 + 0.3 * k)
			ring.rotation.z = 0.18 * (1.0 if k == 0 else -1.0)
			_hold_ring.add_child(ring)
		add_child(_hold_ring)
	_hold_ring.visible = true


func is_held() -> bool:
	return _hold_t > 0.0


## Betäubt (Agentenuhr von Mister Smoking): steht still wie festgezurrt, aber ohne Ketten. Ein gelber Ring dreht sich
## um ihn, über ihm steigt „Zzz“ auf. Starke Gegner und Bosse schütteln es schneller ab.
var _stun_t := 0.0
var _stun_ring: MeshInstance3D
var _zz := 0.0


func stun(duration: float) -> void:
	if not alive:
		return
	var d := duration * _resist()
	_hold_t = maxf(_hold_t, d)
	_stun_t = maxf(_stun_t, d)
	_zz = 0.0
	attacking = false
	if not is_instance_valid(_stun_ring):
		_stun_ring = Fx.torus(size * 0.62, size * 0.7, Fx.shared_glow(AgentFx.DOZE))
		_stun_ring.position.y = size * 0.5
		add_child(_stun_ring)
	_stun_ring.visible = true


func is_stunned() -> bool:
	return _stun_t > 0.0


func _update_stun(delta: float) -> void:
	_stun_t -= delta
	if is_instance_valid(_stun_ring):
		_stun_ring.visible = _stun_t > 0.0
		_stun_ring.rotation.y += delta * 2.0
		_stun_ring.rotation.z = 0.12 * sin(_t * 3.0)
	if _stun_t <= 0.0:
		return
	_zz -= delta
	if _zz <= 0.0:
		_zz = 0.7
		AgentFx.label(battle, global_position + Vector3(0, top_height() * 0.75, 0), "Zzz", AgentFx.DOZE)


## Angebellt (Bello): so lange zählt der Gegner zum Kreis dieses Bellens (Mitte, Halbmesser in Feldern). Mit der
## Symbiose „Wachdienst“ ist er dabei sichtbar markiert (türkises Fadenkreuz), Iskas Kugeln treffen ihn stärker;
## mit „Donnerwetter“ springt Voltas Blitz von ihm auf alle anderen in diesem Kreis über.
## Gewittert (Spürnase): grünes Zielkreuz, bis Lynx ihn getroffen hat oder die Zeit um ist.
var _bark_t := 0.0
var bark_center := Vector3.ZERO
var bark_r := 0.0
var _bark_mark: MeshInstance3D
var _sniff_t := 0.0
var _sniff_mark: MeshInstance3D
const WATCH_TINT := Color("#6fe6ff")
const SNIFF_TINT := Color("#9dff6a")


func barked(center: Vector3, r: float, duration: float, mark: bool) -> void:
	if not alive:
		return
	bark_center = center
	bark_r = r
	_bark_t = maxf(_bark_t, duration)
	if mark:
		_bark_mark = _mark_quad(_bark_mark, WATCH_TINT)


func is_barked() -> bool:
	return alive and _bark_t > 0.0


func sniff(duration: float) -> void:
	if not alive:
		return
	_sniff_t = maxf(_sniff_t, duration)
	_sniff_mark = _mark_quad(_sniff_mark, SNIFF_TINT)


func is_sniffed() -> bool:
	return alive and _sniff_t > 0.0


func unsniff() -> void:
	_sniff_t = 0.0
	if is_instance_valid(_sniff_mark):
		_sniff_mark.visible = false


## Kleines Fadenkreuz (Bild von Mister Smoking, eingefärbt) über der Körpermitte
func _mark_quad(q: MeshInstance3D, tint_: Color) -> MeshInstance3D:
	if not is_instance_valid(q):
		q = AgentFx.cross_quad(false, _cross_size() * 0.8)
		q.set_instance_shader_parameter("tint", tint_)
		q.position.y = size * 0.55
		add_child(q)
	q.visible = true
	return q


func _update_bark(delta: float) -> void:
	_bark_t = maxf(0.0, _bark_t - delta)
	_sniff_t = maxf(0.0, _sniff_t - delta)
	for pair in [[_bark_mark, _bark_t], [_sniff_mark, _sniff_t]]:
		var q: MeshInstance3D = pair[0]
		if is_instance_valid(q):
			q.visible = float(pair[1]) > 0.0
			if q.visible:
				q.set_instance_shader_parameter("angle", -_t * 1.4 + _phase)
				q.set_instance_shader_parameter("alpha", minf(1.0, float(pair[1]) / 0.4))


func is_slowed() -> bool:
	return _slow_t > 0.0 and _slow > 0.0


func apply_slow(amount: float, duration: float) -> void:
	_slow = maxf(_slow, amount)
	_slow_t = maxf(_slow_t, duration)


func _process(delta: float) -> void:
	if not alive:
		return
	_t += delta
	_appear = minf(1.0, _appear + delta * 2.2)
	var s := _appear
	_visual.scale = Vector3.ONE * (s * (1.0 + 0.25 * sin(s * PI)) * _vis_mult * (1.0 + 0.3 * _soak))
	if _shield and max_shell > 0.0:
		_shield.set_strength(s * shell / max_shell)
	if not battle.running:
		_animate(delta, false)
		return
	if field:
		_refill_field(delta)
	_update_effects(delta)
	if not alive:
		return
	if flying:
		position.y = FLY_H + sin(_t * 2.4 + _phase) * 0.12
	if _stone_t > 0.0:
		_update_stone(delta)
		return
	if role() == "wueterich" and not _raging and hp < max_hp * 0.5:
		_raging = true
		MonsterTraits.note("wueterich")
		speed *= MonsterTraits.RAGE_SPEED
		glow_col = Color(1.0, 0.2, 0.1)
		glow = 0.7
		Fx.burst(battle, aim_point(), Color(1.0, 0.25, 0.1), 16, 4.0, 0.09, 0.45)
	if skills and skills.tick(delta):
		_animate(delta, false)   # Boss steht für seine Fähigkeit still (Donnerladung)
		return
	if traits.is_empty() and _leap_t >= 0.0:
		_update_leap(delta)      # Sprung eines Bosses (Froschsprung, Sturzflug)
		return
	if not traits.is_empty() and _traits_tick(delta):
		return
	var spd := speed * (1.0 - _slow) * (1.0 - battle.enemy_slow) * _trait_speed()
	if _hold_t > 0.0:
		# festgezurrt: steht still und greift die Mauer nicht an
		_hold_t -= delta
		if _hold_t <= 0.0 and is_instance_valid(_hold_ring):
			_hold_ring.visible = false
		_animate(delta, false)
		return
	if _reverse_t > 0.0:
		# gehackt: läuft rückwärts, höchstens bis zum Eingang
		_reverse_t -= delta
		position.z = maxf(battle.spawn_z(), position.z - speed * 0.9 * delta)
		attacking = false
		if fmod(_t, 0.25) < delta:
			Fx.burst(battle, aim_point(), Color(0.2, 1.0, 0.35), 3, 1.6, 0.05, 0.3)
		_animate(delta, true)
		return
	if (role() == "schuetze" or role() == "werfer") and position.z >= Battle.FENCE_Z + battle.spawn_z() * MonsterTraits.SHOOT_SHARE - radius():
		# Schütze: bleibt vor der Mauer stehen und schießt aus der Ferne; Werfer schleudert von dort kleine Monster
		_shooting = true
		_shoot_cd -= delta
		if _shoot_cd <= 0.0:
			if role() == "werfer":
				_shoot_cd = MonsterTraits.THROW_EVERY
				_throw()
			else:
				_shoot_cd = MonsterTraits.SHOOT_EVERY
				_shoot()
	elif not attacking:
		_shooting = false
		position.z += spd * delta
		if role() == "flitzer":
			# Zickzack quer über die Bahn
			position.x = clampf(_base_x + sin(_t * 3.2 + _phase) * MonsterTraits.ZIGZAG, -lane_limit(), lane_limit())
		elif data["tier"] == "leicht" or data["tier"] == "mittel":
			position.x = clampf(_base_x + sin(_t * 1.4 + _phase) * 0.25, -lane_limit(), lane_limit())
		if position.z >= Battle.FENCE_Z - (0.3 + radius()):
			attacking = true
			if role() == "explodierer":
				_explode_at_wall()
				return
			if role() == "dieb":
				_steal()
				return
			if _charging:
				_ram()
	else:
		battle.damage_fence(dps * delta)
		_wall_damage_types(delta)
		if traits.get("dmg", "") == "feuer":
			# Feuer: setzt die Mauer in Brand
			_burn_cd -= delta
			if _burn_cd <= 0.0:
				_burn_cd = 3.0
				battle.burn_wall(dps * 0.3, 3.0, position.x)
		_fence_fx -= delta
		if _fence_fx <= 0.0:
			# fester Takt (kein Würfeln: der Zufall des Kampfes bleibt unberührt)
			_fence_fx = 0.8 + 0.3 * fmod(_phase, 1.0)
			FxSprite.play(battle, "energiezaun_treffer", Vector3(position.x, 0.7, Battle.FENCE_Z), {"width": maxf(1.15, radius() * 2.0)})
	if is_boss() and not (skills and skills.own_brood()):
		_spawn_cd -= delta
		if _spawn_cd <= 0.0:
			_spawn_cd = 6.5
			for i in 3:
				var p := position + Vector3(randf_range(-1.6, 1.6), 0, randf_range(0.6, 1.4))
				p.x = clampf(p.x, -3.8, 3.8)
				battle.spawn_enemy(String(data.get("minion", "schleimling")), p)
			Fx.burst(battle, aim_point(), Color(0.95, 0.3, 0.85), 18, 5.0, 0.14)
	_animate(delta, true)


func _update_effects(delta: float) -> void:
	if _cross_t > 0.0:
		_update_cross(delta)
	if _stun_t > 0.0:
		_update_stun(delta)
	if _bark_t > 0.0 or _sniff_t > 0.0:
		_update_bark(delta)
	if _burn_t > 0.0:
		_burn_t -= delta
		var dmg := _burn_dps * delta
		if traits.get("life", "") == "schwamm":
			dmg *= _sponge()
		_hurt(dmg * (1.0 - _armor_now()) * damage_taken)
		_burn_tick -= delta
		if _burn_tick <= 0.0:
			_burn_tick = 0.6
			Fx.burst(battle, aim_point(), Color(1.0, 0.5, 0.1), 4, 1.8, 0.07, 0.35)
		if hp <= 0.0:
			_die()
			return
	if _guard_t > 0.0:
		_guard_t -= delta
		if _guard_t <= 0.0:
			shell = 0.0
			max_shell = 0.0
			if is_instance_valid(_shield):
				_shield.fade_out()
			_shield = null
	if boost_t > 0.0:
		boost_t -= delta
	if _vuln_t > 0.0:
		_vuln_t -= delta
		if _vuln_t <= 0.0:
			_vuln = 0.0
	if _slow_t > 0.0:
		_slow_t -= delta
		if _slow_t <= 0.0:
			_slow = 0.0
	_ice_tint = move_toward(_ice_tint, 1.0 if _slow_t > 0.0 else 0.0, delta * 4.0)
	_flash = maxf(0.0, _flash - delta * 7.0)
	# Materialien nur anfassen, wenn sich Aufblitzen, Eis-Färbung oder Betäubung geändert haben
	var doze := 1.0 if _stun_t > 0.0 else 0.0
	var fog := 1.0 if fogged else 0.0
	# Leuchten pulsiert langsam (Explodierer, Wüterich, Magmapanzer, Stein)
	var gl := 0.0
	if glow > 0.0:
		gl = glow * (0.55 + 0.45 * sin(_t * 6.0)) if glow_col.v > 0.5 and _stone_t <= 0.0 else glow
	var key := snappedf(_flash, 0.1) + snappedf(_ice_tint, 0.1) * 10.0 + doze * 100.0 + snappedf(gl, 0.1) * 1000.0 + fog * 100000.0
	if key == _last_tint_key:
		return
	_last_tint_key = key
	if _overlay:
		var c := Color(1, 1, 1) * (_flash * 0.75) + Color(0.15, 0.4, 0.75) * (_ice_tint * 0.6) + Color(0.5, 0.42, 0.08) * (doze * 0.6) + glow_col * (gl * 0.55) + Color(0.42, 0.44, 0.5) * (fog * 0.7)
		_overlay.albedo_color = Color(c.r, c.g, c.b, 1.0)
		var on := key > 0.0
		if on != _overlay_on:
			_overlay_on = on
			Models.set_overlay(_model, _overlay if on else null)
	for m in _mats:
		var base: Color = m.get_meta("base_emission")
		var c := base.lerp(Color(1, 1, 1), _flash * 0.85)
		c = c.lerp(Color(0.3, 0.7, 1.2), _ice_tint * 0.5)
		c = c.lerp(Color(0.9, 0.8, 0.3), doze * 0.45)
		c = c.lerp(glow_col, gl * 0.5)
		c = c.lerp(Color(0.5, 0.52, 0.58), fog * 0.6)
		m.emission = c


func _animate(_delta: float, moving: bool) -> void:
	if _model:
		var d: Dictionary = Models.enemy(kind, look)
		_play(String(d["attack"]) if attacking or _shooting else String(d["walk"]))
		if _anim:
			if d.has("stride") and moving and not attacking:
				# Schritte passend zum echten Tempo: schnelle Gegner laufen sichtbar schneller
				var natural := float(d["stride"]) * float(d["height"]) * VIS_SCALE
				_anim.speed_scale = clampf(speed * (1.0 - _slow) * (1.0 - battle.enemy_slow) / natural, 0.5, 2.2)
			else:
				_anim.speed_scale = (1.0 - _slow) * (1.0 - battle.enemy_slow) * (1.0 if moving else 0.6)
		return
	var t := _t
	match kind:
		"schleimling":
			var hop := absf(sin(t * 7.0 + _phase))
			_visual.position.y = hop * 0.35 if moving else 0.0
			_visual.scale *= Vector3(1.0 + (1.0 - hop) * 0.15, 0.85 + hop * 0.25, 1.0 + (1.0 - hop) * 0.15)
		"tentakler":
			_visual.position.y = sin(t * 3.0 + _phase) * 0.08
			for i in _wiggle.size():
				_wiggle[i].rotation.x = sin(t * 6.0 + i * 1.7) * 0.35
		"panzerkaefer":
			_visual.rotation.z = sin(t * 8.0) * 0.04
			for i in _wiggle.size():
				_wiggle[i].rotation.x = sin(t * 12.0 + i * PI) * 0.5
		"schleimmutter":
			var breathe := sin(t * 2.0)
			_visual.scale *= Vector3(1.0 + breathe * 0.04, 1.0 - breathe * 0.05, 1.0 + breathe * 0.04)
			for i in _wiggle.size():
				_wiggle[i].rotation.z = sin(t * 3.0 + i) * 0.15
		"krabbler", "zombie", "brecher", "koloss":
			# Schlurfen: Beine und Arme schwingen gegenläufig
			var spd := 9.0 if kind == "krabbler" else (5.0 if kind != "koloss" else 3.0)
			_visual.rotation.z = sin(t * spd * 0.5 + _phase) * 0.06
			for i in _wiggle.size():
				var sgn := 1.0 if i % 2 == 0 else -1.0
				_wiggle[i].rotation.x = sin(t * spd + _phase) * 0.5 * sgn if moving else 0.0
	if attacking:
		_visual.position.z = absf(sin(t * 6.0)) * 0.18


func _die() -> void:
	if not alive:
		return
	if traits.get("life", "") == "wiederkehr" and not _revived:
		_turn_to_stone()
		return
	alive = false
	if is_instance_valid(_shield):
		_shield.fade_out()
	_visual.visible = not is_instance_valid(_egg)   # Ei: nur die Schale zerplatzt
	if traits.get("life", "") == "teilung" and split_gen < int(traits.get("split_n", 1)):
		_split()
	if seed_t > 0.0:
		MonsterTraits.note("ei_zerstoert" if is_instance_valid(_egg) else "samen_zerstoert")
		if is_instance_valid(_egg):
			Fx.burst(battle, position + Vector3(0, 0.3, 0), EGG_COL, 10, 2.4, 0.06, 0.3)
			_egg.visible = false
	match role():
		"dieb":
			_give_back()
		"traeger":
			if _dropped:
				pass
			else:
				MonsterTraits.note("traeger")
				_drop_carry()
		"explodierer":
			# vorher abgeschossen: die Explosion trifft die Nachbarn
			_blast_neighbours()
	if is_instance_valid(_cross):
		_cross.visible = false
	if is_instance_valid(_stun_ring):
		_stun_ring.visible = false
	for q in [_bark_mark, _sniff_mark]:
		if is_instance_valid(q):
			(q as MeshInstance3D).visible = false
	Sfx.play("boom" if is_boss() else "pop", 0.15)
	battle.on_enemy_died(self)
	var tw := create_tween()
	tw.tween_property(_visual, "scale", _visual.scale * 1.35, 0.06)
	tw.tween_property(_visual, "scale", Vector3.ONE * 0.01, 0.12)
	tw.tween_callback(queue_free)


# --- Aussehen -------------------------------------------------------------

func _m(color: Color, emission := 0.0, metallic := 0.0, roughness := 0.5) -> StandardMaterial3D:
	var m := Fx.mat(color, emission, metallic, roughness)
	_mats.append(m)
	return m


func _eye(parent: Node3D, pos: Vector3, r: float, pupil_color := Color(0.05, 0.05, 0.08)) -> void:
	var white := Fx.sphere(r, _m(Color(0.97, 0.97, 1.0), 0.05), 10, 6)
	white.position = pos
	parent.add_child(white)
	var pupil := Fx.sphere(r * 0.5, _m(pupil_color), 8, 4)
	pupil.position = pos + Vector3(0, 0, r * 0.7)
	parent.add_child(pupil)


## Zombie aus einfachen Formen: hängende Haltung, Arme nach vorn, gelbe Augen.
func _zombie(s: float, skin: Color, shirt: Color, armored: bool, crawl: bool) -> void:
	var body := Node3D.new()
	_visual.add_child(body)
	body.scale = Vector3.ONE * s
	if crawl:
		body.rotation.x = 0.7
		body.position.y = -0.25 * s
	for sx in [-0.13, 0.13]:
		var pivot := Node3D.new()
		pivot.position = Vector3(sx, 0.48, 0)
		body.add_child(pivot)
		var leg := Fx.capsule(0.1, 0.5, _m(Color(0.25, 0.25, 0.3)))
		leg.position.y = -0.24
		pivot.add_child(leg)
		_wiggle.append(pivot)
	var torso := Fx.capsule(0.26, 0.72, _m(shirt))
	torso.position.y = 0.82
	torso.rotation.x = 0.25
	body.add_child(torso)
	var head := Fx.sphere(0.22, _m(skin, 0.05), 12, 6)
	head.position = Vector3(0.03, 1.3, 0.12)
	body.add_child(head)
	for ex in [-0.08, 0.08]:
		var eye := Fx.sphere(0.045, _m(Color(1.0, 0.9, 0.2), 3.0), 6, 3)
		eye.position = Vector3(ex + 0.03, 1.33, 0.31)
		body.add_child(eye)
	for sx in [-0.28, 0.28]:
		var pivot := Node3D.new()
		pivot.position = Vector3(sx, 1.05, 0.05)
		body.add_child(pivot)
		var arm := Fx.capsule(0.07, 0.5, _m(skin))
		arm.rotation.x = 1.35
		arm.position = Vector3(0, -0.05, 0.25)
		pivot.add_child(arm)
		_wiggle.append(pivot)
	if armored:
		var plate := Fx.box(Vector3(0.6, 0.45, 0.15), _m(Color(0.5, 0.52, 0.55), 0.0, 0.8, 0.35))
		plate.position = Vector3(0, 0.9, 0.24)
		plate.rotation.x = 0.25
		body.add_child(plate)
		var helmet := Fx.sphere(0.24, _m(Color(0.45, 0.47, 0.5), 0.0, 0.8, 0.35), 12, 6)
		helmet.scale = Vector3(1.0, 0.6, 1.0)
		helmet.position = Vector3(0.03, 1.42, 0.12)
		body.add_child(helmet)


func _build_visual() -> void:
	_visual = Node3D.new()
	add_child(_visual)
	if Models.has_enemy(kind):
		_build_model()
		return
	match kind:
		"schleimling":
			var body := Fx.sphere(0.5, _m(Color(0.32, 0.92, 0.42), 0.25, 0.0, 0.2), 14, 8)
			body.scale = Vector3(1.0, 0.82, 1.0)
			body.position.y = 0.42
			_visual.add_child(body)
			_eye(_visual, Vector3(-0.16, 0.62, 0.34), 0.12)
			_eye(_visual, Vector3(0.16, 0.62, 0.34), 0.12)
			var drop := Fx.sphere(0.12, _m(Color(0.4, 1.0, 0.5), 0.3, 0.0, 0.2), 8, 4)
			drop.position = Vector3(0.3, 0.85, -0.1)
			_visual.add_child(drop)
		"tentakler":
			var body := Fx.capsule(0.38, 1.15, _m(Color(0.62, 0.25, 0.85), 0.15, 0.0, 0.35))
			body.position.y = 0.95
			_visual.add_child(body)
			_eye(_visual, Vector3(0, 1.2, 0.3), 0.2, Color(0.9, 0.2, 0.2))
			for i in 4:
				var pivot := Node3D.new()
				var ang := i * TAU / 4.0 + PI / 4.0
				pivot.position = Vector3(cos(ang) * 0.25, 0.55, sin(ang) * 0.25)
				pivot.rotation.y = -ang
				_visual.add_child(pivot)
				var tent := Fx.cylinder(0.05, 0.12, 0.65, _m(Color(0.5, 0.18, 0.75), 0.1))
				tent.position = Vector3(0.12, -0.3, 0)
				tent.rotation.z = 0.5
				pivot.add_child(tent)
				_wiggle.append(pivot)
		"panzerkaefer":
			var shell := Fx.sphere(0.75, _m(Color(0.12, 0.42, 0.48), 0.05, 0.6, 0.3), 16, 8)
			shell.scale = Vector3(1.0, 0.58, 1.25)
			shell.position.y = 0.55
			_visual.add_child(shell)
			var stripe := Fx.box(Vector3(0.08, 0.05, 1.7), _m(Color(0.3, 0.95, 0.9), 1.2))
			stripe.position = Vector3(0, 0.98, 0)
			_visual.add_child(stripe)
			var head := Fx.sphere(0.34, _m(Color(0.1, 0.3, 0.34), 0.0, 0.5, 0.4), 12, 6)
			head.position = Vector3(0, 0.45, 0.92)
			_visual.add_child(head)
			for sx in [-0.14, 0.14]:
				var e := Fx.sphere(0.07, _m(Color(1.0, 0.2, 0.15), 2.5), 6, 4)
				e.position = Vector3(sx, 0.55, 1.2)
				_visual.add_child(e)
			var horn := Fx.cylinder(0.0, 0.1, 0.45, _m(Color(0.85, 0.85, 0.75)))
			horn.position = Vector3(0, 0.62, 1.22)
			horn.rotation.x = deg_to_rad(70)
			_visual.add_child(horn)
			for side in [-1.0, 1.0]:
				for k in 3:
					var pivot := Node3D.new()
					pivot.position = Vector3(0.62 * side, 0.35, -0.5 + k * 0.5)
					_visual.add_child(pivot)
					var leg := Fx.cylinder(0.04, 0.05, 0.55, _m(Color(0.08, 0.2, 0.22)))
					leg.position = Vector3(0.15 * side, -0.18, 0)
					leg.rotation.z = 0.9 * side
					pivot.add_child(leg)
					_wiggle.append(pivot)
		"schleimmutter":
			var body := Fx.sphere(1.0, _m(Color(0.9, 0.22, 0.72), 0.3, 0.0, 0.25), 20, 10)
			body.scale = Vector3(1.25, 1.0, 1.15)
			body.position.y = 1.0
			_visual.add_child(body)
			var eye_pos := [Vector3(-0.45, 1.35, 0.85), Vector3(0.45, 1.35, 0.85), Vector3(0, 1.6, 0.8), Vector3(-0.25, 1.0, 1.05), Vector3(0.25, 1.0, 1.05)]
			for p in eye_pos:
				_eye(_visual, p, 0.17, Color(0.6, 0.0, 0.4))
			for i in 7:
				var pivot := Node3D.new()
				var ang := -PI * 0.5 + (i - 3) * 0.38
				pivot.position = Vector3(sin(ang) * 0.9, 1.0 + cos(ang) * 0.85, -0.1)
				pivot.rotation.z = -ang
				_visual.add_child(pivot)
				var spike := Fx.cylinder(0.0, 0.16, 0.6, _m(Color(1.0, 0.75, 0.95), 0.8))
				spike.position.y = 0.25
				pivot.add_child(spike)
				_wiggle.append(pivot)
			var aura := Fx.torus(1.5, 1.65, Fx.glow_mat(Color(1.0, 0.3, 0.9), 0.5))
			aura.position.y = 0.05
			_visual.add_child(aura)
		"krabbler":
			_zombie(0.62, Color(0.55, 0.7, 0.45), Color(0.45, 0.35, 0.3), false, true)
		"zombie":
			_zombie(0.95, Color(0.5, 0.65, 0.4), Color(0.3, 0.4, 0.6), false, false)
		"brecher":
			_zombie(1.25, Color(0.45, 0.58, 0.35), Color(0.35, 0.3, 0.28), true, false)
		"koloss":
			_zombie(2.1, Color(0.55, 0.75, 0.3), Color(0.4, 0.2, 0.3), true, false)
			var tank := Fx.cylinder(0.45, 0.45, 1.3, _m(Color(0.6, 1.0, 0.3), 1.5, 0.3, 0.3), 12)
			tank.position = Vector3(0, 2.6, -0.7)
			_visual.add_child(tank)
	_visual.scale = Vector3.ONE
	if kind == "schleimmutter":
		_visual.scale = Vector3.ONE


## Fertiges Modell statt einfacher Formen. Zombies bekommen grünliche Haut.
func _build_model() -> void:
	var d: Dictionary = Models.enemy(kind, look)
	_model = Models.make(String(d["file"]), float(d["height"]), false)
	_half_w = Models.half_width(String(d["file"]), float(d["height"])) * VIS_SCALE
	keep_on_bridge()
	_model.position.y = float(d.get("lift", 0.0))
	_visual.add_child(_model)
	if (kind == "krabbler" or kind == "zombie") and not bool(d.get("v2", false)):
		Models.recolor(_model, "Skin", Color(0.52, 0.66, 0.42))
	if tint != Color(1, 1, 1):
		Models.tint_all(_model, tint)
	_anim = Models.player(_model)
	_overlay = Models.add_overlay(_model)
	if d.has("glow"):
		Models.add_glow(_model, d["glow"])
	_play(String(d["walk"]))
	if _anim:
		_anim.seek(randf() * 0.8, true)


func _play(anim_name: String) -> void:
	if _anim == null or anim_name == _anim_name or not _anim.has_animation(anim_name):
		return
	_anim_name = anim_name
	_anim.play(anim_name, 0.15)


# --- Monster-Baukasten: Schütze, Explodierer, Wiederkehr ----------------------

## Schütze: ein Geschoss fliegt zur Mauer; Frost bremst dabei einen Helden, Gift vergiftet die Mauer, Fluch
## schwächt einen Helden; jeder dritte Samen-Schuss wird zu einem Samen vor der Mauer
func _shoot() -> void:
	MonsterTraits.note("schuss")
	_shots += 1
	var dm := str(traits.get("dmg", ""))
	if dm == "samen" and _shots % 3 == 0:
		_spit_seed()
		return
	var frost := dm == "frost"
	var col := Color(0.65, 0.92, 1.0) if frost else Color(1.0, 0.75, 0.3)
	if dm == "fluch":
		col = CURSE_COL
	elif DMG_COL.has(dm):
		col = DMG_COL[dm]
	var from := aim_point()
	var to := Vector3(clampf(position.x, -3.8, 3.8), 0.9, Battle.FENCE_Z - 0.2)
	var dmg := dps * MonsterTraits.SHOOT_EVERY * MonsterTraits.SHOOT_DMG
	var b := battle
	var shot := Fx.sphere(0.12 if frost else 0.1, Fx.shared_glow(col), 8, 4)
	if frost:
		shot.scale = Vector3(0.7, 0.7, 2.2)   # Eiszapfen
	b.add_child(shot)
	shot.global_position = from
	shot.look_at_from_position(from, to, Vector3.UP)
	Fx.over_wall(shot)
	var tw := shot.create_tween()
	tw.tween_property(shot, "global_position", to, 0.3 + from.distance_to(to) * 0.025)
	tw.tween_callback(func() -> void:
		if b.running:
			b.damage_fence(dmg)
			Fx.burst(b, to, col, 8, 2.6, 0.07, 0.35)
			if frost:
				b.frost_hero(MonsterTraits.FROST_SLOW, MonsterTraits.FROST_T)
			elif dm == "gift":
				b.poison_wall(dmg * MonsterTraits.POISON_SHARE / MonsterTraits.SHOOT_EVERY, MonsterTraits.POISON_T, to.x)
			elif dm == "fluch":
				b.curse_hero(to)
		shot.queue_free())


## Explodierer an der Mauer: ein großer Treffer, mit Feuer brennt die Mauer danach; zählt nicht als besiegt
func _explode_at_wall() -> void:
	MonsterTraits.note("explodiert_an_mauer")
	var dm := str(traits.get("dmg", ""))
	battle.damage_fence(dps * MonsterTraits.BLAST_WALL_SECS)
	match dm:
		"feuer":
			battle.burn_wall(dps * MonsterTraits.BURN_SHARE, MonsterTraits.BURN_T, position.x)
		"gift":
			battle.poison_wall(dps * MonsterTraits.POISON_SHARE * 2.0, MonsterTraits.POISON_T * 1.5, position.x)
		"frost":
			# Frostexplosion: alle Helden schießen eine Weile langsamer
			MonsterTraits.note("frostexplosion")
			battle.frost_all(MonsterTraits.FROST_SLOW * 2.0, 3.0)
		"blitz":
			battle.zap_hero(aim_point(), float(traits.get("stun", MonsterTraits.ZAP_STUN)) * 1.5)
	var at := Vector3(position.x, 0.8, Battle.FENCE_Z - 0.4)
	MonsterFx.explosion(battle, at, glow_col, 1.1)
	if traits.get("burst", "") == "eis":
		# Kometling: zerplatzt in Eissplitter
		MonsterFx.shatter(battle, at, Color(0.6, 0.95, 1.0), 1.2)
		MonsterFx.sparkle(battle, at, Color(0.8, 1.0, 1.0), 16, 1.0, 1.2)
	battle.add_shake(0.25)
	Sfx.play("boom", 0.2)
	battle.remove_enemy(self)


func _blast_neighbours() -> void:
	MonsterTraits.note("explodiert_abgeschossen")
	var at := aim_point()
	MonsterFx.explosion(battle, at, glow_col, 0.85)
	var dmg := max_hp * MonsterTraits.BLAST_SHARE
	battle.soak_hit = true
	for o in battle.enemies.duplicate():
		if o == self or not is_instance_valid(o) or not o.alive:
			continue
		if Vector2(o.position.x - position.x, o.position.z - position.z).length() <= MonsterTraits.BLAST_R + o.radius():
			o.take_damage(dmg)
	battle.soak_hit = false


## Wiederkehr: erstarrt zu Stein, kann nicht getroffen werden und steht dann mit halbem Leben wieder auf
func _turn_to_stone() -> void:
	MonsterTraits.note("wiederkehr")
	_revived = true
	hp = 0.01
	_stone_t = MonsterTraits.REVIVE_T
	attacking = false
	_burn_t = 0.0
	glow_col = Color(0.78, 0.76, 0.72)
	glow = 1.0
	Fx.burst(battle, aim_point(), Color(0.55, 0.5, 0.45), 16, 3.0, 0.1, 0.5)


func _update_stone(delta: float) -> void:
	_stone_t -= delta
	_animate(delta, false)
	if _anim:
		_anim.speed_scale = 0.0   # erstarrt
	if _stone_t > 0.0:
		if fmod(_t, 0.4) < delta:
			Fx.burst(battle, aim_point(), Color(1.0, 0.45, 0.1), 3, 1.5, 0.06, 0.3)
		return
	hp = max_hp * MonsterTraits.REVIVE_HP
	glow = 0.0
	if traits.get("molt", false):
		# Häutung: die alte Panzerhaut platzt ab, danach ohne Rüstung
		armor = 0.0
		MonsterTraits.note("haeutung")
		MonsterFx.puff(battle, aim_point(), Color(0.55, 0.6, 0.35), 1.0, true)
	Fx.flash(battle, aim_point(), Color(1.0, 0.5, 0.1), 2.0, 0.3)
	Fx.burst(battle, aim_point(), Color(0.6, 0.55, 0.5), 22, 5.0, 0.12, 0.5)
	Sfx.play("pop", 0.1)


# --- Monster-Baukasten, Welten 5–32 -------------------------------------------------------------------------

## Anteil der Bahn, den das Monster schon geschafft hat (0 am Eingang, 1 an der Mauer)
func lane_progress() -> float:
	return clampf(1.0 - (position.z - Battle.FENCE_Z) / battle.spawn_z(), 0.0, 1.0)


## Tempo-Faktor aus den Eigenschaften (Anführer, Gräber unter der Erde, Ansturm)
func _trait_speed() -> float:
	var f := 1.0 + lead_boost
	if _hide_kind == "dig" and _hidden_t > 0.0:
		f *= MonsterTraits.DIG_SPEED
	if _charging:
		f *= MonsterTraits.CHARGE_SPEED
	if boost_t > 0.0:
		f *= 1.0 + boost
	return f


## Schwamm: Explosionen und Feuer machen weniger Schaden, der Körper bläst sich kurz auf
func _sponge() -> float:
	if _soak <= 0.05:
		MonsterTraits.note("schwamm")
		MonsterFx.sparkle(battle, aim_point(), Color(0.5, 0.9, 1.0), 6, radius(), 1.0)
	_soak = 1.0
	return MonsterTraits.SPONGE


## Eigenschaften im Lauf; true = Bewegung ist in diesem Bild schon erledigt
func _traits_tick(delta: float) -> bool:
	_soak = maxf(0.0, _soak - delta * 3.0)
	if seed_t > 0.0:
		_update_seed(delta)
		return true
	if _leap_t >= 0.0:
		_update_leap(delta)
		return true
	_update_life(delta)
	_update_dmg_type(delta)
	match role():
		"portal":
			_update_portal(delta)
		"springer":
			if not attacking:
				_role_cd -= delta
				if _role_cd <= 0.0 and position.z < Battle.FENCE_Z - 2.0 - radius():
					_role_cd = float(traits.get("hop_every", MonsterTraits.HOP_EVERY))
					MonsterTraits.note("sprung")
					var to := position + Vector3(0, 0, MonsterTraits.HOP_DIST * battle.z_scale)
					to.z = minf(to.z, Battle.FENCE_Z - (0.3 + radius()))
					leap(to, MonsterTraits.HOP_T, 1.3)
					return true
		"koeder":
			if traits.has("bait_s") and is_luring() and ready_as_target():
				_bait_t += delta
				if not is_luring():
					glow = 0.0
		"graeber":
			_update_dig(delta)
		"roller":
			_update_roll(delta)
		"eierleger":
			_update_eggs(delta)
		"heiler":
			_role_cd -= delta
			if _role_cd <= 0.0:
				_role_cd = MonsterTraits.HEAL_EVERY
				_heal_others()
		"beschuetzer":
			_role_cd -= delta
			if _role_cd <= 0.0:
				_role_cd = MonsterTraits.GUARD_EVERY
				_guard_others()
		"anfuehrer":
			_role_cd -= delta
			if _role_cd <= 0.0:
				_role_cd = 2.4
				MonsterTraits.note("anfuehrer")
				MonsterFx.ring(battle, position, MonsterTraits.LEAD_R, LEAD_COL)
		"dieb":
			if _fleeing:
				_flee(delta)
				return true
		"traeger":
			if traits.get("drop", false) and not _dropped and lane_progress() >= 0.75:
				# fliegender Träger: lässt seine Last über der Bahn fallen
				_dropped = true
				MonsterTraits.note("abwurf")
				_drop_carry()
		"ansturm":
			if not _charging and not attacking and lane_progress() >= 1.0 - MonsterTraits.CHARGE_SHARE:
				_charging = true
				MonsterTraits.note("ansturm")
				glow_col = Color(1.0, 0.3, 0.1)
				glow = 0.8
				MonsterFx.puff(battle, position, Color(0.75, 0.62, 0.45), 1.0, true)
			if _charging and not attacking:
				_fx_cd -= delta
				if _fx_cd <= 0.0:
					_fx_cd = 0.12
					MonsterFx.puff(battle, position - Vector3(0, 0, radius()), Color(0.75, 0.62, 0.45), 0.5, false)
	return false


## Selbstheilung, Schild, Phase, Schutzschild eines Beschützers
func _update_life(delta: float) -> void:
	_since_hit += delta
	match str(traits.get("life", "")):
		"selbstheilung":
			if hp < max_hp:
				hp = minf(max_hp, hp + max_hp * MonsterTraits.REGEN * delta)
				_fx_cd -= delta
				if _fx_cd <= 0.0:
					_fx_cd = 0.9
					MonsterTraits.note("selbstheilung")
					MonsterFx.sparkle(battle, aim_point(), HEAL_COL, 8, radius() * 0.8)
		"schild":
			if shell < max_shell and _since_hit >= MonsterTraits.SHIELD_REGEN:
				if not is_instance_valid(_shield):
					MonsterTraits.note("schild_auf")
					_shield = ShieldBubble.attach(self)
				shell = minf(max_shell, shell + max_shell * delta / 1.2)
		"phase":
			_blink_cd -= delta
			if _hide_kind == "phase" and _hidden_t > 0.0:
				_hidden_t -= delta
				_visual.visible = fmod(_t * 14.0, 2.0) < 0.6
				if _hidden_t <= 0.0:
					_hide_kind = ""
					_visual.visible = true
					MonsterFx.sparkle(battle, aim_point(), Color(0.75, 0.6, 1.0), 10, radius())
			elif _blink_cd <= 0.0:   # auch beim Angriff an der Mauer: der Geist flackert weiter
				_blink_cd = MonsterTraits.PHASE_EVERY
				_hidden_t = MonsterTraits.PHASE_T
				_hide_kind = "phase"
				MonsterTraits.note("phase")
				MonsterFx.sparkle(battle, aim_point(), Color(0.75, 0.6, 1.0), 14, radius(), 0.6)


## Störung (Ring aus Störwellen) und Fluch aus der Ferne
func _update_dmg_type(delta: float) -> void:
	var dm := str(traits.get("dmg", ""))
	if dm == "stoerung":
		_dmg_cd -= delta
		if _dmg_cd <= 0.0:
			_dmg_cd = 3.0
			MonsterTraits.note("stoerung")
			MonsterFx.ring(battle, position, 2.2, DMG_COL["stoerung"])
	elif dm == "fluch" and role() != "schuetze" and lane_progress() >= 0.4:
		_dmg_cd -= delta
		if _dmg_cd <= 0.0:
			_dmg_cd = 5.0
			battle.curse_hero(aim_point())


## An der Mauer: Gift stapelt sich, Blitz betäubt einen Helden
func _wall_damage_types(delta: float) -> void:
	var dm := str(traits.get("dmg", ""))
	if dm != "gift" and dm != "blitz":
		return
	_dmg_cd -= delta
	if _dmg_cd > 0.0:
		return
	if dm == "gift":
		_dmg_cd = 2.5
		battle.poison_wall(dps * MonsterTraits.POISON_SHARE, MonsterTraits.POISON_T, position.x)
	else:
		_dmg_cd = MonsterTraits.ZAP_EVERY
		battle.zap_hero(aim_point(), float(traits.get("stun", MonsterTraits.ZAP_STUN)))


## Sprung oder Wurf: im Bogen von hier nach `to`, in der Luft angreifbar, Landung mit Staub
func leap(to: Vector3, duration: float, height: float) -> void:
	_leap_from = position
	_leap_to = to
	_leap_dur = duration
	_leap_h = height
	_leap_t = 0.0
	attacking = false


func _update_leap(delta: float) -> void:
	_leap_t = minf(1.0, _leap_t + delta / _leap_dur)
	var p := _leap_from.lerp(_leap_to, _leap_t)
	p.y += sin(_leap_t * PI) * _leap_h
	position = p
	_base_x = position.x
	_visual.rotation.x = -0.35 * cos(_leap_t * PI)
	_animate(delta, true)
	if _leap_t >= 1.0:
		_leap_t = -1.0
		_visual.rotation.x = 0.0
		position.y = FLY_H if flying else 0.0
		MonsterFx.puff(battle, position, Color(0.7, 0.62, 0.5), 0.6 + 0.3 * size, true)


## Portalspringer: verschwindet in einem Wirbel und taucht 5 m weiter vorn wieder auf
func _update_portal(delta: float) -> void:
	if _hide_kind == "portal" and _hidden_t > 0.0:
		_hidden_t -= delta
		_vis_mult = clampf(1.0 - _hidden_t / 0.4, 0.05, 1.0)
		if _hidden_t <= 0.0:
			_hide_kind = ""
			_vis_mult = 1.0
		return
	_role_cd -= delta
	if _role_cd > 0.0 or _role_n >= MonsterTraits.PORTAL_MAX or attacking:
		return
	var to_z := minf(position.z + MonsterTraits.PORTAL_JUMP * battle.z_scale, Battle.FENCE_Z - 3.0 - radius())
	if to_z <= position.z + 1.0:
		return
	_role_cd = MonsterTraits.PORTAL_EVERY
	_role_n += 1
	MonsterTraits.note("portal")
	var col := Color(0.25, 0.95, 1.0)   # Türkis hebt sich auch auf den lila Welten ab
	MonsterFx.portal(battle, position, col, 0.6 + 0.4 * size)
	position.z = to_z
	MonsterFx.portal(battle, position, col, 0.6 + 0.4 * size)
	_hidden_t = 0.4
	_hide_kind = "portal"
	_vis_mult = 0.05


## Gräber: taucht an festen Stellen der Bahn ab, wühlt sich unter der Erde schneller voran und kommt wieder hoch
func _update_dig(delta: float) -> void:
	if _hide_kind == "dig" and _hidden_t > 0.0:
		_hidden_t -= delta
		_vis_mult = move_toward(_vis_mult, 0.0, delta * 6.0)
		_fx_cd -= delta
		if _fx_cd <= 0.0:
			_fx_cd = 0.12
			MonsterFx.puff(battle, position, DIRT_COL, 0.7, true)
		if _hidden_t <= 0.0 or position.z >= Battle.FENCE_Z - 1.5 - radius():
			_hidden_t = 0.0
			_hide_kind = ""
			MonsterFx.puff(battle, position, DIRT_COL, 1.3 + 0.3 * size, true)
		return
	_vis_mult = move_toward(_vis_mult, 1.0, delta * 5.0)
	if _dig_i >= MonsterTraits.DIG_AT.size() or attacking or lane_progress() < float(MonsterTraits.DIG_AT[_dig_i]):
		return
	_dig_i += 1
	MonsterTraits.note("graeber")
	_hidden_t = MonsterTraits.DIG_T
	_hide_kind = "dig"
	_fx_cd = 0.0
	MonsterFx.puff(battle, position, DIRT_COL, 1.3 + 0.3 * size, true)


## Heiler: grüner Ring, Monster in der Nähe bekommen Leben zurück (nur wenn jemand verletzt ist)
func _heal_others() -> void:
	var healed := false
	for o in battle.enemies:
		if not is_instance_valid(o) or not o.alive or o.hp >= o.max_hp or o._stone_t > 0.0 or o.seed_t > 0.0:
			continue
		if Vector2(o.position.x - position.x, o.position.z - position.z).length() > MonsterTraits.HEAL_R + o.radius():
			continue
		o.hp = minf(o.max_hp, o.hp + o.max_hp * MonsterTraits.HEAL_SHARE * float(traits.get("heal_mult", 1.0)))
		if traits.get("weld", false):
			# Mechaniker-Bot: Schweißstrahl zum reparierten Roboter, Funken an der Schweißstelle
			if o != self:
				MonsterFx.zap(battle, _weld_point(), o.aim_point(), WELD_COL)
			MonsterFx.sparkle(battle, o.aim_point(), WELD_COL, 9, o.radius() * 0.6, 0.9)
		else:
			MonsterFx.sparkle(battle, o.aim_point(), HEAL_COL, 7, o.radius() * 0.8)
		healed = true
	if healed:
		MonsterTraits.note("schweissen" if traits.get("weld", false) else "heiler")
		if not traits.get("weld", false):
			MonsterFx.ring(battle, position, MonsterTraits.HEAL_R, HEAL_COL)


## Mechaniker-Bot: der Strahl beginnt vorn auf Höhe der Arme
func _weld_point() -> Vector3:
	return global_position + Vector3(0, size * 0.5 * VIS_SCALE, size * 0.3 * VIS_SCALE)


## Beschützer: ein Strahl zu jedem Nachbarn, der einen Schutzschild bekommt
func _guard_others() -> void:
	var n := 0
	for o in battle.enemies:
		if o == self or not is_instance_valid(o) or not o.alive or o.is_boss():
			continue
		if Vector2(o.position.x - position.x, o.position.z - position.z).length() > MonsterTraits.GUARD_R + o.radius():
			continue
		if o.give_guard(o.max_hp * MonsterTraits.GUARD_SHARE, MonsterTraits.GUARD_T):
			MonsterFx.stream(battle, aim_point(), o.aim_point(), GUARD_COL, 0.3, 0.45)
			n += 1
			if n >= 4:
				break
	if n > 0:
		MonsterTraits.note("beschuetzer")
		MonsterFx.ring(battle, position, MonsterTraits.GUARD_R, GUARD_COL)


## Schutzschild eines Beschützers: false, wenn das Monster schon eine Schale oder einen Schild hat
func give_guard(amount: float, duration: float) -> bool:
	if max_shell > 0.0 or _stone_t > 0.0 or seed_t > 0.0:
		return false
	max_shell = amount
	shell = amount
	_guard_t = duration
	_shield = ShieldBubble.attach(self, false, GUARD_COL)
	return true


## Dieb: greift ins Lager, die Kugeln springen zu ihm, dann läuft er weg
func _steal() -> void:
	attacking = false
	_fleeing = true
	if battle.ammo:
		_stolen = battle.ammo.take(mini(MonsterTraits.STEAL, battle.ammo.total()))
	MonsterTraits.note("dieb")
	MonsterFx.ammo_hop(battle, Vector3(position.x, 0.8, Battle.FENCE_Z + 0.4), aim_point(), maxi(3, _stolen.size()))
	glow_col = Color(1.0, 0.8, 0.3)
	glow = 0.9


func is_fleeing() -> bool:
	return _fleeing and not _stolen.is_empty()


func _flee(delta: float) -> void:
	position.z -= speed * MonsterTraits.FLEE_SPEED * (1.0 - _slow) * delta
	_visual.rotation.y = PI
	_animate(delta, true)
	if position.z <= battle.spawn_z() + 0.5:
		# entkommen: die Munition ist weg
		MonsterTraits.note("dieb_entkommen")
		MonsterFx.portal(battle, position, Color(0.75, 0.35, 1.0), 0.7)
		battle.remove_enemy(self)


## Wer den Dieb erwischt, bekommt die Munition zurück
func _give_back() -> void:
	if _stolen.is_empty() or not battle.ammo:
		return
	MonsterTraits.note("dieb_erwischt")
	for t in _stolen:
		battle.ammo.add(t)
	MonsterFx.ammo_hop(battle, aim_point(), Vector3(position.x, 0.8, Battle.FENCE_Z + 0.4), _stolen.size())
	_stolen.clear()


## Ansturm: harter Aufprall an der Mauer
func _ram() -> void:
	_charging = false
	glow = 0.0
	MonsterTraits.note("aufprall")
	battle.damage_fence(dps * MonsterTraits.CHARGE_HIT)
	battle.add_shake(0.3)
	Sfx.play("boom", 0.15, -4.0)
	var at := Vector3(position.x, 0.5, Battle.FENCE_Z - 0.3)
	MonsterFx.puff(battle, at, Color(0.75, 0.62, 0.45), 1.3, true)
	MonsterFx.zap(battle, at + Vector3(-0.5, 0.9, 0), at + Vector3(0.5, 0.2, 0.1), Color(1.0, 0.85, 0.5))


## Träger: zwei kleine springen herunter (Ballonfahrer: drei fallen aus dem Korb)
func _drop_carry() -> void:
	var n := int(traits.get("carry_n", 2))
	var balloon: bool = traits.get("balloon", false)
	if balloon:
		MonsterTraits.note("ballon_geplatzt")
		Sfx.play("pop", 0.1, 2.0)
		Fx.burst(battle, aim_point() + Vector3(0, size * 0.5, 0), Color(1.0, 0.45, 0.35), 18, 4.5, 0.1, 0.4)
	for k in n:
		var dx := 0.0 if n == 3 and k == 2 else (0.7 if k % 2 == 0 else -0.7)
		var p := Vector3(clampf(position.x + dx, -3.8, 3.8), 0.0, position.z + (0.6 if n == 3 and k == 2 else 0.3))
		if balloon:
			# fällt im Bogen aus dem Korb
			battle.spawn_later(str(traits.get("carry", "krabbler")), aim_point(), 1.0, {"leap_to": p})
		else:
			battle.spawn_later(str(traits.get("carry", "krabbler")), p)


## Schneeball-Roller: wird mit der Strecke größer; Leben und Schaden wachsen mit (der Anteil am Leben bleibt)
func _update_roll(delta: float) -> void:
	var g := 1.0 + MonsterTraits.ROLL_GROW * lane_progress()
	if g > _roll + 0.01:
		var f := g / _roll
		max_hp *= f
		hp *= f
		dps *= f
		if _roll < 1.4 and g >= 1.4:
			MonsterTraits.note("rollt")
		_roll = g
		size = float(data["size"]) * pow(_roll, 0.6)
		_vis_mult = pow(_roll, 0.6)
	if not attacking:
		_fx_cd -= delta
		if _fx_cd <= 0.0:
			_fx_cd = 0.3
			MonsterFx.puff(battle, position + Vector3(0, 0, -radius() * 0.6), SNOW_COL, 0.35 + 0.25 * _roll, true)


## Skarabäus-Königin: legt beim Laufen hinter sich Eier
func _update_eggs(delta: float) -> void:
	if attacking or _eggs >= MonsterTraits.EGG_MAX:
		return
	var lp := lane_progress()
	if lp < MonsterTraits.EGG_FROM or lp > MonsterTraits.EGG_TO:
		return
	_role_cd -= delta
	if _role_cd > 0.0:
		return
	_role_cd = MonsterTraits.EGG_EVERY
	_eggs += 1
	MonsterTraits.note("ei_gelegt")
	var p := Vector3(clampf(position.x + (0.35 if _eggs % 2 == 0 else -0.35), -3.6, 3.6), 0.0, position.z - radius() * 0.9)
	battle.spawn_later(str(traits.get("egg", GameData.world_kinds(battle.level)[0])), p, MonsterTraits.SEED_HP,
		{"egg": true, "look_level": int(traits.get("egg_look", -1))})
	MonsterFx.puff(battle, p, Color(0.8, 0.68, 0.45), 0.5, true)


## Teilung: zerfällt in zwei kleinere Monster (eigene Art oder die angegebene)
func _split() -> void:
	MonsterTraits.note("teilung")
	var k := str(traits.get("split", kind))
	MonsterFx.puff(battle, aim_point(), Color(0.7, 0.85, 1.0) if k == kind else Color(1.0, 0.7, 0.9), 0.8 + 0.3 * size, false)
	for i in MonsterTraits.SPLIT_N:
		var p := Vector3(clampf(position.x + (0.55 if i == 0 else -0.55), -3.8, 3.8), 0.0, position.z + 0.2)
		var extra := {"gen": split_gen + 1, "small": k == kind}
		if k == kind:
			extra["traits"] = traits   # Teile derselben Art erben die Eigenschaften (auch bei „nur jedes n-te“)
		battle.spawn_later(k, p, MonsterTraits.SPLIT_HP, extra)


## Werfer: schleudert ein kleines Monster der Welt im Bogen bis kurz vor die Mauer
func _throw() -> void:
	MonsterTraits.note("werfer")
	var to := Vector3(clampf(position.x + sin(_t * 1.7 + _phase) * 1.8, -3.4, 3.4), 0.0, Battle.FENCE_Z - MonsterTraits.THROW_TO * battle.z_scale)
	MonsterFx.puff(battle, aim_point() + Vector3(0, 0.4, 0), Color(0.6, 0.8, 1.0), 0.6, false)
	battle.spawn_later(str(traits.get("throw", "krabbler")), aim_point(), 0.7, {"leap_to": to})


## Samen: fliegt im Bogen vor die Mauer; wird er nicht abgeschossen, wächst daraus ein Monster
func _spit_seed() -> void:
	MonsterTraits.note("samen")
	var to := Vector3(clampf(position.x + sin(_t * 2.3 + _phase) * 1.5, -3.4, 3.4), 0.0, Battle.FENCE_Z - 2.5 * battle.z_scale)
	battle.spawn_later(str(traits.get("seed", "rankling")), aim_point(), MonsterTraits.SEED_HP, {"seed": true, "leap_to": to})


func make_seed() -> void:
	seed_t = MonsterTraits.SEED_T
	_seed_dur = seed_t
	traits = {"seed": true}
	_vis_mult = 0.38
	glow_col = Color(0.5, 1.0, 0.3)
	glow = 0.8


## Ei der Skarabäus-Königin: liegt still auf der Bahn; wird es nicht zerschossen, schlüpft daraus ein Monster
func make_egg() -> void:
	seed_t = MonsterTraits.EGG_T
	_seed_dur = seed_t
	traits = {"seed": true}
	_visual.visible = false
	_egg = Fx.sphere(0.3, Fx.mat(EGG_COL, 0.25, 0.0, 0.45), 12, 8)
	_egg.scale = Vector3(0.85, 1.15, 0.85)
	_egg.position = Vector3(0, 0.33, 0)
	add_child(_egg)
	for i in 3:
		var spot := Fx.sphere(0.06, Fx.mat(Color(0.55, 0.4, 0.18)), 6, 4)
		spot.position = Vector3(cos(i * 2.1) * 0.24, 0.05 + 0.1 * i, sin(i * 2.1) * 0.24)
		_egg.add_child(spot)


func _update_seed(delta: float) -> void:
	if _leap_t >= 0.0:
		_update_leap(delta)
		return
	seed_t -= delta
	# Samen pulsiert immer schneller, kurz vor dem Keimen; das Ei wackelt
	var beat := 1.0 + 0.12 * sin(_t * (6.0 + (_seed_dur - seed_t) * 3.0))
	_vis_mult = 0.38 * beat
	if is_instance_valid(_egg):
		_vis_mult = 1.0
		var shake := clampf(1.0 - seed_t / _seed_dur, 0.0, 1.0)
		_egg.rotation.z = sin(_t * (10.0 + 14.0 * shake)) * 0.25 * shake
	_animate(delta, false)
	if seed_t > 0.0:
		return
	if is_instance_valid(_egg):
		MonsterTraits.note("ei_geschluepft")
		Fx.burst(battle, position + Vector3(0, 0.3, 0), EGG_COL, 12, 2.8, 0.07, 0.35)
		_egg.queue_free()
		_egg = null
		_visual.visible = true
	else:
		MonsterTraits.note("samen_gekeimt")
	seed_t = 0.0
	traits = {}
	max_hp /= MonsterTraits.SEED_HP
	hp = max_hp
	glow = 0.0
	_vis_mult = 1.0
	MonsterFx.puff(battle, position, Color(0.45, 0.9, 0.3), 1.0, true)
	MonsterFx.sparkle(battle, aim_point(), Color(0.6, 1.0, 0.4), 14, 0.5)
