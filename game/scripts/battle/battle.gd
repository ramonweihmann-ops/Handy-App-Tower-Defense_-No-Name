class_name Battle
extends Node3D
## Das Schlachtfeld in 3D: Stationsdeck, Energiezaun, Wurmloch, Helden, Gegner und Wellen.

signal enemy_killed(enemy: Enemy, xp: int)
signal wave_started(wave: int, total: int)
signal fence_changed(hp: float, max_hp: float)
signal damage_dealt(pos: Vector3, amount: float, crit: bool)
signal level_won
signal level_lost
## Modus Überleben: eine neue Stufe beginnt (warning = true: Ansage 10 Sekunden vorher); stage 5 = Endphase
signal survival_stage(stage: int, warning: bool)
## Modus Überleben: Zweiter Atem aus der Werkstatt hat das Schild wieder aufgefüllt
signal second_wind_used
## Testkarte: die gewählte Welle beginnt von vorn (Durchgang 2, 3, …)
signal test_round(round: int)

## Fluggeschwindigkeit der Rakete (Brocken); vorher 11, dann kam sie gefühlt eine Sekunde nach allen anderen Schüssen an
const ROCKET_SPEED := 24.0
const FENCE_Z := 0.0
const SPAWN_Z := -27.0
## Gemaltes Schlachtfeld (Battlefields): Die Brücke im Bild ist doppelt so lang wie die frühere
## 3D-Bahn. Gegner starten deshalb am oberen Ende und laufen doppelt so schnell, die Zeit bis zur
## Mauer bleibt gleich (Balance unverändert).
const BACKDROP_Z := 2.0
## Kamera passend zur gemalten Brücke (aus der Mockup-Vorlage, auf die Bahnbreite umgerechnet):
## Mauer bei 1140 von 1688 Bildpunkten, oberes Brückenende (z = -56,8) bei 294.
const BACKDROP_CAM_POS := Vector3(0, 15.96, 19.51)
const BACKDROP_CAM_LOOK := Vector3(0, 0, -8.87)
const BACKDROP_CAM_FOV := 52.0
const HERO_Z := 3.3
## Auf dem gemalten Schlachtfeld stehen die Helden vor der Mauer auf der Plattform (Füße bei
## 1356 von 1688 Bildpunkten, Vorgabe 1360) und sind etwas kleiner, damit sie die Mauer nicht verdecken.
const BACKDROP_HERO_Z := 4.0
const BACKDROP_HERO_SCALE := 0.8
const MAX_HEROES := 3
const DECK_HALF_W := 4.7

var level := 1
## Gemaltes Schlachtfeld aktiv (sonst die frühere 3D-Station); Tiefenfaktor siehe BACKDROP_Z
var field := ""
var z_scale := 1.0
var _decor: Array[Node3D] = []
var _shadow_floor: MeshInstance3D
var ammo: AmmoStore
## Energiekern entladen: so viele Sekunden feuern alle Helden doppelt so schnell
var overdrive_left := 0.0
## Karte „+2 Schuss“: zusätzliche Schüsse im Magazin für alle Helden
var team_mag := 0
## Symbiosen, die in diesem Kampf gewählt wurden (CardRules.SYMBIOSES)
var symbioses := {}
var camera: Camera3D
var enemies: Array[Enemy] = []
var heroes: Array[Hero] = []
var fence_hp := 1000.0
var fence_max := 1000.0
var running := false
## Testkarte (nur Entwickler): diese Welle wiederholt sich endlos; test_god = Station nimmt keinen Schaden
var test_wave := 0
var test_god := false
var test_rounds := 0
## Zähler für Pips „Ersatzteile“
var _parts_n := 0
## Sekunden seit Beginn der aktuellen Welle (Dustys „Schnellzieher“)
var wave_age := 0.0
## Feuerspuren (Fritzis „Brandspur“): [Ort, Radius, Brandschaden je Sekunde, Restzeit]
var _patches: Array = []
var wave := 0
var total_waves := 0
var kills := 0
## Besiegte Bosse (Multiplayer-Wertung)
var bosses := 0
var elapsed := 0.0
## "level" = Abenteuer, "mp" = Multiplayer (Wellen nach Zeit, Nachschub beim Besiegen, MpData)
var mode := "level"
## Modus Überleben (SurvivalData): Bosse bisher, gemeldete Stufe, angesagte Stufe, Werkstatt-Wirkungen
var _surv_bosses := 0
var _surv_stage := 0
var _surv_warned := 0
## Endphase vorbereiten: so viele Sekunden vorher anfangen, alle PRELOAD_STEP Sekunden eine Welt (höchstens 32 Welten)
const PRELOAD_AHEAD := 170.0
const PRELOAD_STEP := 5.0
var _surv_loaded := 0
var _surv_rng := RandomNumberGenerator.new()
## Sekunden, um die jede Kartenwahl früher kommt (Werkstatt „Schnellere Karten“)
var card_offset := 0.0
## Mehr Schaden gegen Bosse (Werkstatt „Bossjäger“)
var boss_bonus := 0.0
## Einmal je Lauf: Schild füllt sich zu diesem Anteil wieder auf, wenn es fällt (Werkstatt „Zweiter Atem“)
var second_wind := 0.0
var _wind_used := false
var _mp_boss_done := false
var _mp_rng := RandomNumberGenerator.new()
## Boni aus Spielstand und Schwierigkeit (setzt main.gd beim Levelstart)
var hp_scale := 1.0
var bonus_crit := 0.0
var bonus_reload := 0.0
## Basislager: mehr Schaden gegen starke Gegner und Bosse, stärkerer Frost und Brand
var heavy_bonus := 0.0
var frost_bonus := 0.0
var burn_bonus := 0.0
## Talent „Funkenherz“ (Fünkchen): Superfähigkeiten laden um diesen Anteil schneller
var ult_rate_bonus := 0.0
## Talent „Schwerefeld“ (Nova): alle Gegner laufen um diesen Anteil langsamer
var enemy_slow := 0.0
var hero_damage := {}
## Fähigkeiten-Stufen aus dem Heldenmenü: Held -> {"ult", "skill1", "skill2"} -> Stärke (MetaData.skill_mult)
var hero_skills := {}
## Schadensbonus für alle Helden durch dazugerufene Verstärkungs-Helden.
var team_aura := 0.0
## Für Auswertungen: Heldensekunden ohne Munition und Heldensekunden insgesamt.
var hero_wait_time := 0.0
var hero_time := 0.0
## Für Auswertungen: mittlere Füllung des Munitionsspeichers und Zeit mit vollem Speicher
var fill_sum := 0.0
var full_time := 0.0

var _spawn_queue: Array[String] = []
## Alle Wellen des Levels, im Voraus gewürfelt (für die Vorschau).
var _plan: Array = []
var _spawn_timer := 0.0
var _wave_timer := 0.0
var _shake := 0.0
var _cam_base := Transform3D.IDENTITY
var _fence_mat: ShaderMaterial
var _fence_flash := 0.0
var _wormhole_mat: ShaderMaterial
var _pulse := 0.0
var _wormhole_ring: Node3D
var _asteroids: Array[Node3D] = []
var _target_cache: Enemy
## Zielmarkierung: vom Spieler angetippter Gegner, den alle Helden zuerst nehmen (set_focus, FocusMark)
var focus: Enemy
var _focus_mark: FocusMark
var _flame_tick := 0
var _env: Environment
var _rim: OmniLight3D
var _sun: DirectionalLight3D
var _target_frame := -1
## Effekt-Stil des gerade feuernden Helden (Präfix der Bildfolgen, z. B. „lynx“); setzt hero.gd vor jedem Schuss
var shot_style := ""
## Test-Schalter --fx-neu / --fx-bisher: Effekt-Stil unabhängig vom Spielstand
static var fx_test := ""


## Effekt-Stil im Kampf: „bilder“ (Bildfolgen von ChatGPT) oder „bisher“ (Einstellungen)
static func fx_style() -> String:
	if fx_test != "":
		return fx_test
	# Standard sind die Bildfolgen von ChatGPT (abgeschwächt, entschieden 04.11.2026); „bisher“ bleibt wählbar
	return "bisher" if str(Save.data.get("fx_stil", "")) == "bisher" else "bilder"


func _ready() -> void:
	_build_world()
	apply_quality()


## Farben des Wurmlochs und Licht passend zur Welt.
func _apply_world() -> void:
	var w: Dictionary = GameData.WORLDS[GameData.world_of(level)]
	if _wormhole_mat:
		_wormhole_mat.set_shader_parameter("c1", w["c1"])
		_wormhole_mat.set_shader_parameter("c2", w["c2"])
	if _rim:
		_rim.light_color = w["rim"]


## Grafikstufe aus den Einstellungen: Hoch = Leuchten, Schatten und Stations-Inseln,
## Sparsam = ohne (spart Rechenzeit auf älteren Handys).
static var test_boss_preview := false
## Nur für Tests (--symbiosen=a,b): diese Symbiosen gelten vom Start an
static var test_symbioses: PackedStringArray = []
static var test_monster_preview := false


func spawn_z() -> float:
	return SPAWN_Z * z_scale


## Gemaltes Schlachtfeld einschalten (id aus Battlefields) oder ausschalten (""): Die 3D-Station
## verschwindet, das Bild liegt hinter dem Kampf (main.gd), sichtbar bleiben Gegner, Helden,
## Schüsse, Effekte, der Energiezaun und die Schatten auf der Brücke.
func set_field(id: String) -> void:
	field = id
	var on := id != ""
	z_scale = BACKDROP_Z if on else 1.0
	for n in _decor:
		n.visible = not on
	if _shadow_floor:
		_shadow_floor.visible = on
	if _env:
		_env.background_mode = Environment.BG_CLEAR_COLOR if on else Environment.BG_SKY
		_env.background_color = Color(0, 0, 0, 0)
	if on:
		camera.fov = BACKDROP_CAM_FOV
		camera.keep_aspect = Camera3D.KEEP_HEIGHT
		camera.position = BACKDROP_CAM_POS
		camera.look_at(BACKDROP_CAM_LOOK, Vector3.UP)
		if _rim:
			_rim.position = Vector3(0, 4, spawn_z())
			_rim.light_color = Battlefields.FIELDS.get(id, {}).get("rim", Color(0.7, 0.35, 1.0))
	else:
		camera.fov = 34.0
		camera.keep_aspect = Camera3D.KEEP_WIDTH
		camera.position = Vector3(0, 15.5, 13.5)
		camera.look_at(Vector3(0, 0, -8.5), Vector3.UP)
		if _rim:
			_rim.position = Vector3(0, 4, -27)
	_cam_base = camera.transform
	apply_quality()


## Grafikstufe: „sparsam“ (Einstellungen) ohne Leuchten und Schatten; dazu die automatische Stufe
## (Save „perf_level“, main.gd senkt sie, wenn das Gerät im Kampf nicht mitkommt):
## 1 = ohne Schatten, 2 = dazu ohne Leuchten, 3 = dazu 3D-Szene in 85 % Auflösung. Die geringere Auflösung kommt
## zuletzt: Dünne Strahlen (Fünkchens Atem) zerfallen sonst in Blöcke (vorher Stufe 1 mit 75 %, Rückmeldung 22.11.2026).
func apply_quality() -> void:
	var high: bool = Save.data.get("quality", "hoch") == "hoch"
	var lvl := int(Save.data.get("perf_level", 0))
	if _env:
		_env.glow_enabled = high and lvl < 2
	if _sun:
		_sun.shadow_enabled = high and lvl < 1
	var vp := get_viewport()
	if vp and vp != get_tree().root:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		vp.scaling_3d_scale = 0.85 if lvl >= 3 else 1.0
	for o in _islands:
		o.visible = high and field == ""


# --- Ablauf ----------------------------------------------------------------

## challenge: Kiste der Challenge (ChallengeData.EASY … HARD), 0 = gewöhnlicher Kampf
## time_run: Strecke im Monats-Event „Zeitlauf“ (TimeRun, 1–5): Die nächste Welle kommt erst, wenn die letzte besiegt ist
func setup(level_: int, ammo_: AmmoStore, challenge := 0, time_run := 0) -> void:
	clear()
	GameData.challenge = challenge
	GameData.time_run = time_run
	test_wave = 0
	test_god = false
	test_rounds = 0
	_parts_n = 0
	wave_age = 0.0
	_patches.clear()
	_trait_n.clear()
	_frost_n = 0
	for b in _wall_burns:
		if is_instance_valid(b[2]):
			(b[2] as Node).queue_free()
	_wall_burns.clear()
	# Kampfeffekte: Bildfolgen (Standard) oder die bisherigen einfachen Effekte
	FxSprite.enabled = fx_style() == "bilder"
	FxSprite.preload_all()
	BarkFx.prewarm()   # Bellos Ringe, Farben und Bodenbilder laden (beim ersten Mal; danach liegen sie bereit)
	level = level_
	ammo = ammo_
	fence_max = GameData.fence_base(level)
	fence_hp = fence_max
	total_waves = GameData.waves_in_level(level)
	_apply_world()
	_plan.clear()
	for w in range(1, total_waves + 1):
		_plan.append(GameData.wave_spawns(level, w))
	wave = 0
	kills = 0
	bosses = 0
	mode = "level"
	_mp_boss_done = false
	overdrive_left = 0.0
	team_mag = 0
	symbioses = {}
	for sid in test_symbioses:
		symbioses[sid] = true
	elapsed = 0.0
	hero_wait_time = 0.0
	hero_time = 0.0
	fill_sum = 0.0
	full_time = 0.0
	running = false
	fence_changed.emit(fence_hp, fence_max)


## Multiplayer: gleiche Station wie im Abenteuer, aber Wellen nach Zeit (MpData.WAVE_TIME), ständig
## Nachschub, sobald Platz auf der Bahn ist, und der Boss schon in Welle MpData.BOSS_WAVE.
func setup_mp(level_: int, ammo_: AmmoStore, seed_: int) -> void:
	setup(level_, ammo_)
	mode = "mp"
	total_waves = MpData.WAVES
	_plan.clear()
	_mp_rng.seed = seed_


## Modus Überleben: Station wie im Mehrspieler, Gegner ohne Ende nach Zeit (SurvivalData), nie ein Sieg.
## wave zählt die Minuten (nach jeder Minute eine Kartenwahl).
func setup_survival(level_: int, ammo_: AmmoStore, seed_: int) -> void:
	setup(level_, ammo_)
	mode = "survival"
	total_waves = 99
	_plan.clear()
	_surv_rng.seed = seed_
	_surv_bosses = 0
	_surv_stage = 0
	_surv_warned = 0
	_surv_loaded = 0
	card_offset = 0.0
	boss_bonus = 0.0
	second_wind = 0.0
	_wind_used = false


func clear() -> void:
	running = false
	GameData.time_run = 0
	GameData.challenge = 0   # setup() setzt es für eine Kiste neu; im Menü gelten die Wellen des Abenteuers
	set_focus(null)
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for h in heroes:
		if is_instance_valid(h):
			h.queue_free()
	heroes.clear()
	for c in get_children():
		if c is Projectile or c is PetalShot or c is CodeShot or c is ChainWhip or c is StarShot or c is AgentFx or c is BarkFx or c is CPUParticles3D:
			c.queue_free()
	_dust.clear()
	_wells.clear()
	_storm_left = 0.0
	if is_instance_valid(_storm):
		_storm.queue_free()
	_storm = null
	_rain_left = 0.0
	if is_instance_valid(_rain):
		_rain.queue_free()
	_rain = null
	_spawn_queue.clear()


func start() -> void:
	running = true
	if mode == "mp" or mode == "survival":
		_spawn_timer = 0.6
		return
	if test_wave > 0:
		# Testkarte: gleich mit der gewählten Welle beginnen (Leben der Gegner wie in dieser Welle)
		wave = clampi(test_wave, 1, total_waves) - 1
	_next_wave()
	if test_boss_preview:
		# Labor (--boss-vorschau): Boss der Welt gleich nah an der Mauer, sehr zäh, für Prüfbilder
		var e := spawn_enemy(str(GameData.world_kinds(level)[3]), Vector3(0, 0, spawn_z() * 0.3))
		e.hp *= 50.0
		e.max_hp *= 50.0
	if test_monster_preview:
		# Labor (--monster-vorschau): die drei Monster der Welt nebeneinander nah an der Mauer, sehr zäh, für Prüfbilder
		var ks: Array = GameData.world_kinds(level)
		for i in 3:
			var m := spawn_enemy(str(ks[i]), Vector3(-2.2 + 2.2 * i, 0, spawn_z() * (0.28 + 0.05 * i)))
			m.hp *= 50.0
			m.max_hp *= 50.0
		if GameData.world_feature(level) != "":
			# Feature-Monster der Welt davor in der Mitte
			var f := spawn_enemy(GameData.world_feature(level), Vector3(0, 0, spawn_z() * 0.18))
			f.hp *= 50.0
			f.max_hp *= 50.0


## joined: per Karte im Kampf dazugerufen (nicht der erste Held).
func add_hero(id: String, joined := false) -> Hero:
	var h := Hero.new()
	add_child(h)
	h.position = Vector3(0, 0, BACKDROP_HERO_Z if field != "" else HERO_Z)
	h.reinforced = joined and GameData.is_reinforcer(id)
	if h.reinforced:
		team_aura += GameData.TEAM_AURA
	h.setup(id, self)
	if Hero.test_skills > 0:
		h.mods["skill1"] = Hero.test_skills
		h.mods["skill2"] = Hero.test_skills
	if Hero.test_special > 0:
		h.mods["special"] = Hero.test_special
	if Hero.test_ult > 0:
		h.mods["ult"] = Hero.test_ult
	heroes.append(h)
	_layout_heroes(true)
	Fx.flash(self, h.global_position + Vector3(0, 0.8, 0), Color(0.3, 0.9, 1.0), 1.4, 0.35)
	Fx.burst(self, h.global_position + Vector3(0, 0.6, 0), Color(0.4, 0.95, 1.0), 20, 4.0, 0.08)
	return h


func has_hero(id: String) -> bool:
	for h in heroes:
		if h.id == id:
			return true
	return false


func _layout_heroes(snap_new: bool) -> void:
	var n := heroes.size()
	var spacing := 3.4
	for i in n:
		var x := (i - (n - 1) * 0.5) * spacing
		heroes[i].slide_to(x)
		if snap_new and i == n - 1:
			heroes[i].position.x = x


func _process(delta: float) -> void:
	_animate_world(delta)
	if not running:
		return
	elapsed += delta
	wave_age += delta
	_update_patches(delta)
	_update_wells(delta)
	_update_wall_burns(delta)
	_update_auras()
	shield_guard = maxf(0.0, shield_guard - delta)
	dark_t = maxf(0.0, dark_t - delta)
	ink_t = maxf(0.0, ink_t - delta)
	overdrive_left = maxf(0.0, overdrive_left - delta)
	if ammo:
		var ratio := float(ammo.total()) / maxf(1.0, ammo.cap)
		fill_sum += ratio * delta
		if ratio >= 0.95:
			full_time += delta
	for h in heroes:
		hero_time += delta
		if h.waiting_for_ammo:
			hero_wait_time += delta
	_update_spawning(delta)


func _update_spawning(delta: float) -> void:
	if mode == "mp":
		_update_mp(delta)
		return
	if mode == "survival":
		_update_survival(delta)
		return
	if not _spawn_queue.is_empty():
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			var kind: String = _spawn_queue.pop_front()
			spawn_enemy(kind)
			var tier: String = GameData.ENEMIES[kind]["tier"]
			_spawn_timer = randf_range(0.45, 0.95) * (1.8 if tier == "stark" else 1.0)
		return
	_wave_timer += delta
	if test_wave > 0:
		# Testkarte: dieselbe Welle immer wieder, kein Sieg und keine Kartenwahl
		if enemies.size() <= 2 or _wave_timer > GameData.wave_pause():
			test_rounds += 1
			_spawn_queue.assign(_plan[wave - 1])
			_spawn_timer = 0.6
			_wave_timer = 0.0
			test_round.emit(test_rounds + 1)
		return
	if wave < total_waves:
		if GameData.time_run > 0:
			if enemies.is_empty():
				_next_wave()
		elif enemies.size() <= 2 or _wave_timer > GameData.wave_pause(wave + 1 == total_waves):
			_next_wave()
	elif enemies.is_empty():
		running = false
		level_won.emit()


func _update_mp(delta: float) -> void:
	if elapsed >= MpData.MATCH_TIME:
		running = false
		level_won.emit()
		return
	var w := MpData.wave_at(elapsed)
	if w != wave:
		wave = w
		wave_started.emit(wave, total_waves)
		_pulse = 1.0
		if wave == MpData.BOSS_WAVE and not _mp_boss_done:
			_mp_boss_done = true
			spawn_enemy(MpData.boss_kind(level))
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and enemies.size() < MpData.alive_target(wave):
		spawn_enemy(MpData.pick_kind(level, wave, _mp_rng.randf()))
		_spawn_timer = MpData.SPAWN_GAP


func _update_survival(delta: float) -> void:
	# Minuten (Kartenwahl nach jeder Minute; „Schnellere Karten“ zieht sie vor)
	var minute := 1 + int((elapsed + card_offset) / 60.0)
	if minute != wave:
		wave = minute
		wave_started.emit(wave, total_waves)
	# Stufen und Ansage vorher
	var st := SurvivalData.stage(elapsed)
	if st != _surv_stage:
		_surv_stage = st
		_pulse = 1.0
		survival_stage.emit(st, false)
	var nxt := SurvivalData.next_stage_in(elapsed)
	if nxt > 0.0 and nxt <= SurvivalData.WARN_BEFORE and _surv_warned != st + 1:
		_surv_warned = st + 1
		survival_stage.emit(st + 1, true)
	# Endphase: Gegner aus allen Welten. Ihre Modelle schon vorher holen, alle paar Sekunden eine Welt (BattleWarm)
	var ahead := int((elapsed - SurvivalData.END_FROM + PRELOAD_AHEAD) / PRELOAD_STEP)
	if ahead > _surv_loaded and ahead <= GameData.world_of(level):
		_surv_loaded = ahead
		var ll := (ahead - 1) * GameData.LEVELS_PER_WORLD + 1 + (level - 1) % GameData.LEVELS_PER_WORLD
		BattleWarm.prefetch_level(ll, GameData.world_kinds(ll))
	# Bosse nach Plan (6 min, zwei bei 9 min, in der Endphase jede Minute)
	while _surv_bosses < SurvivalData.bosses_due(elapsed):
		_surv_bosses += 1
		var lvl := _survival_kind_level()
		spawn_enemy(str(GameData.world_kinds(lvl)[3]), Vector3.INF, lvl)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and enemies.size() < SurvivalData.alive_target(elapsed):
		var lvl := _survival_kind_level()
		spawn_enemy(SurvivalData.pick_kind(lvl, elapsed, _surv_rng.randf()), Vector3.INF, lvl)
		_spawn_timer = SurvivalData.SPAWN_GAP


## Aus welcher Welt der nächste Gegner kommt: bis zur Endphase die eigene Station, danach gemischt
func _survival_kind_level() -> int:
	if SurvivalData.in_endphase(elapsed):
		return SurvivalData.mix_level(level, _surv_rng.randf())
	return level


## Faktor auf das Gegnerleben gerade jetzt (für Schaden, der mit den Gegnern wächst, z. B. Luftangriff)
func cur_hp_mult() -> float:
	match mode:
		"mp":
			return MpData.hp_mult(level, maxi(wave, 1))
		"survival":
			return SurvivalData.hp_mult(level, elapsed)
	return GameData.hp_mult(level, maxi(wave, 1))


## Alle Gegnerarten, die in diesem Kampf auftauchen können (zum Vorbereiten, BattleWarm)
func coming_kinds() -> Array:
	var out: Array = GameData.world_kinds(level).duplicate()
	if GameData.world_feature(level) != "":
		out.append(GameData.world_feature(level))
	if mode == "mp":
		out.append(MpData.boss_kind(level))
	for w in _plan:
		for k in w:
			if not out.has(k):
				out.append(k)
	return out


func _next_wave() -> void:
	wave_age = 0.0
	wave += 1
	_spawn_queue.assign(_plan[wave - 1])
	_spawn_timer = 0.6
	_wave_timer = 0.0
	wave_started.emit(wave, total_waves)
	_pulse = 1.0


## Text für die Vorschau: welche Gegner in der nächsten Welle kommen.
func next_wave_text() -> String:
	if mode == "mp":
		return L.t("Boss in Welle %d") % MpData.BOSS_WAVE if wave < MpData.BOSS_WAVE else "Halte bis zum Schluss durch!"
	if mode == "survival":
		return "Halte so lange durch, wie du kannst!"
	if test_wave > 0:
		return L.t("Testkarte: Welle %d kommt immer wieder") % wave
	if wave >= total_waves:
		return "Letzte Welle – halte durch!"
	var counts := {}
	var order: Array[String] = []
	for kind in _plan[wave]:
		if not counts.has(kind):
			order.append(kind)
		counts[kind] = int(counts.get(kind, 0)) + 1
	var parts: Array[String] = []
	var kinds: Array = GameData.world_kinds(level).duplicate()
	if GameData.world_feature(level) != "":
		kinds.append(GameData.world_feature(level))
	kinds.reverse()
	for kind in kinds:
		if counts.has(kind):
			var n: int = counts[kind]
			# türkisch steht nach einer Zahl die Einzahl, polnisch „3× …“ (Vorlage)
			parts.append(L.t("%d %s") % [n, L.t(GameData.enemy_name(kind, level, n != 1 and L.lang != "tr"))])
	var prefix := L.t("Erste Welle: ") if wave == 0 else L.t("Als Nächstes: ")
	return prefix + " · ".join(PackedStringArray(parts))


## look_level: Level, nach dessen Welt der Gegner aussieht (Überleben in der Endphase: Gegner anderer Welten)
## traits_over: Eigenschaften statt der der Welt (null = die der Welt)
func spawn_enemy(kind: String, pos := Vector3.INF, look_level := -1, swarm_member := false, traits_over: Variant = null) -> Enemy:
	var e := Enemy.new()
	add_child(e)
	var in_wave := pos == Vector3.INF
	if in_wave:
		pos = Vector3(randf_range(-3.6, 3.6), 0, spawn_z() + randf_range(-1.0, 1.0))
	e.position = pos
	var ll := look_level if look_level > 0 else level
	if traits_over != null:
		e.traits = traits_over
	elif mode == "level":
		e.traits = _traits_for(ll, kind)
	var swarm: bool = e.traits.get("role", "") == "schwarm" and (in_wave or swarm_member)
	e.look = GameData.enemy_look(ll, kind) if mode != "mp" else ""
	e.tint = Color(1, 1, 1) if Models.has_look(e.look) else GameData.world_tint(ll, kind)
	e.dps_scale = GameData.dps_mult(level, mode == "level")
	var hp := cur_hp_mult() * hp_scale
	if mode == "level":
		hp *= CardRules.team_easing(level, wave, heroes.size())
	if GameData.ENEMIES[kind]["tier"] == "boss":
		match mode:
			"mp":
				hp *= GameData.boss_hp(level) * MpData.BOSS_HP * MpData.boss_tune(level)
			"survival":
				hp *= GameData.boss_hp(level) * SurvivalData.BOSS_HP * MpData.boss_tune(level)
			_:
				hp *= GameData.boss_hp(level) * GameData.world_boss_hp(ll)
				if GameData.short_waves:
					hp *= GameData.SW_BOSS_UNIT
	var swarm_share := float(e.traits.get("swarm_share", MonsterTraits.SWARM_SHARE))
	if swarm:
		hp *= swarm_share
	e.setup(kind, self, hp)
	if swarm:
		e.dps *= swarm_share
		if swarm_member:
			e.xp = 0
	if mode == "level" and GameData.has_field(level) and not e.is_boss():
		e.raise_field(GameData.field_rate(level))
	if mode == "survival" and SurvivalData.stage(elapsed) >= SurvivalData.FAST_FROM_STAGE:
		e.speed *= SurvivalData.FAST
	enemies.append(e)
	if e.is_boss() and mode == "level" and not MonsterTraits.boss_skills(ll).is_empty():
		e.skills = BossSkills.new()
		e.skills.setup(e, self, MonsterTraits.boss_skills(ll), ll)
	if swarm and in_wave:
		# Schwarm: kommen zu dritt (manche Welten zu sechst), dicht beieinander
		MonsterTraits.note("schwarm")
		for k in int(e.traits.get("swarm_n", MonsterTraits.SWARM_N)) - 1:
			var p := pos + Vector3((0.75 if k % 2 == 0 else -0.75) * (1.0 if k < 2 else 0.5), 0.0, -0.6 - 0.35 * k)
			p.x = clampf(p.x, -3.8, 3.8)
			spawn_enemy(kind, p, look_level, true)
	if pos.z < spawn_z() + 3.0:
		# Auftauchen aus dem Wurmloch
		Fx.flash(self, pos + Vector3(0, 0.8, 0), Color(0.75, 0.35, 1.0), 1.6, 0.4)
	if GameData.ENEMIES[kind]["tier"] == "boss":
		Fx.flash(self, pos + Vector3(0, 1.5, 0), Color(1.0, 0.3, 0.9), 5.0, 0.6)
		add_shake(0.5)
	return e


# --- Monster-Baukasten (MonsterTraits, BossSkills) ----------------------------

## Wie oft eine Gegnerart in diesem Kampf schon erschienen ist (für „jeder dritte …“, ohne Würfeln)
var _trait_n := {}
var _frost_n := 0


func _traits_for(ll: int, kind: String) -> Dictionary:
	var t: Dictionary = MonsterTraits.for_enemy(ll, kind)
	if t.has("every"):
		_trait_n[kind] = int(_trait_n.get(kind, 0)) + 1
		if int(_trait_n[kind]) % int(t["every"]) != 0:
			return {}
	return t


## Neues Monster am Ende des Bildes (Brut, Träger, Teilung, Wurf, Samen): nicht mitten in einer Schleife über die Gegner
## hp_share: Anteil am normalen Leben (Brut ist kleiner). extra: "gen" (Teilung: Generation), "small" (kleiner),
## "leap_to" (fliegt im Bogen dorthin), "seed" (liegt als Samen und keimt später), "traits" (Eigenschaften statt der der Welt)
func spawn_later(kind: String, pos: Vector3, hp_share := 1.0, extra := {}) -> void:
	call_deferred("_spawn_if_running", kind, pos, hp_share, extra)


func _spawn_if_running(kind: String, pos: Vector3, hp_share: float, extra: Dictionary) -> void:
	if not running:
		return
	var egg: bool = extra.get("egg", false)
	var e := spawn_enemy(kind, Vector3(pos.x, 0.0, pos.z), int(extra.get("look_level", -1)), false,
		{} if extra.get("seed", false) or egg else extra.get("traits"))
	if hp_share != 1.0:
		e.max_hp *= hp_share
		e.hp = e.max_hp
		e.xp = 0
	if extra.has("gen"):
		e.split_gen = int(extra["gen"])
		# split_dmg: Teile schlagen schwächer zu (Schattenkugeln in Welt 30)
		e.dps *= pow(float(e.traits.get("split_dmg", 1.0)), e.split_gen)
		if extra.get("small", false):
			var f := pow(0.8, e.split_gen)
			e.scale *= f
			e.size *= f
	if extra.get("seed", false):
		e.make_seed()
	elif egg:
		e.make_egg()
	if extra.has("leap_to"):
		e.position = pos
		e.leap(extra["leap_to"], 0.85, 3.0)


## Gegner verschwindet ohne Belohnung (Explodierer an der Mauer)
func remove_enemy(e: Enemy) -> void:
	e.alive = false
	enemies.erase(e)
	e.queue_free()


## Frost: der nächste Held der Reihe schießt eine Weile langsamer (reihum, kein Würfeln)
func frost_hero(amount: float, duration: float) -> void:
	if heroes.is_empty():
		return
	_frost_n += 1
	var h := heroes[_frost_n % heroes.size()]
	if is_instance_valid(h):
		h.slow(amount, duration, Color(0.55, 0.85, 1.0))


## Brennende Mauer (Feuer-Monster, Lavabrocken): Schaden pro Sekunde für eine Weile, mit Flammen an der Stelle.
## Gift (poison_wall) läuft genauso, nur grün und blubbernd; mehrere Treffer stapeln sich.
var _wall_burns: Array = []
const POISON_COL := Color(0.4, 1.0, 0.15)


func burn_wall(burn_dps: float, duration: float, x: float, poison := false) -> void:
	if not running:
		return
	var fx := Node3D.new()
	var col := POISON_COL if poison else Color(1.0, 0.42, 0.08)
	var disc := Fx.cylinder(0.75, 0.75, 0.02, Fx.shared_glow(col, 0.5 if poison else 0.55), 16)
	fx.add_child(disc)
	add_child(fx)
	fx.position = Vector3(clampf(x, -3.6, 3.6), 0.05, FENCE_Z - 0.55)
	Fx.over_wall(fx)
	if poison:
		MonsterFx.bubbles(fx, duration)
	if _wall_burns.size() > 10:
		var old: Array = _wall_burns.pop_front()
		if is_instance_valid(old[2]):
			(old[2] as Node).queue_free()
	_wall_burns.append([burn_dps, duration, fx, 0.0 if not poison else 999.0])


## Gift an der Mauer: verliert danach noch eine Weile Leben (Gift-Monster, Giftschüsse)
func poison_wall(poison_dps: float, duration: float, x: float) -> void:
	MonsterTraits.note("gift")
	burn_wall(poison_dps, duration, x, true)


## Frostexplosion: alle Helden schießen eine Weile langsamer
func frost_all(amount: float, duration: float) -> void:
	for h in heroes:
		if is_instance_valid(h):
			h.slow(amount, duration, Color(0.55, 0.85, 1.0))


## Blitz: der Held, der dem Monster am nächsten steht, ist kurz betäubt (Sterne über dem Kopf)
func zap_hero(from: Vector3, duration: float) -> void:
	var best: Hero = null
	var best_d := INF
	for h in heroes:
		if is_instance_valid(h) and absf(h.global_position.x - from.x) < best_d:
			best = h
			best_d = absf(h.global_position.x - from.x)
	if best == null:
		return
	MonsterTraits.note("blitz")
	MonsterFx.zap(self, from, best.global_position + Vector3(0, 1.4, 0))
	if best.stun(duration):
		MonsterTraits.note("held_betaeubt_blitz")


## Fluch: der nächste Held der Reihe macht ein paar Sekunden weniger Schaden (reihum, kein Würfeln)
var _curse_n := 0


func curse_hero(from: Vector3) -> void:
	if heroes.is_empty():
		return
	_curse_n += 1
	var h := heroes[_curse_n % heroes.size()]
	if not is_instance_valid(h):
		return
	MonsterTraits.note("fluch")
	var at := h.global_position + Vector3(0, 1.3, 0)
	MonsterFx.stream(self, from, at, Enemy.CURSE_COL, 0.4, 0.5, func() -> void:
		if is_instance_valid(h):
			h.curse(MonsterTraits.CURSE, MonsterTraits.CURSE_T))


## Boss-Fähigkeiten: Dunkelheit (nur Monster nahe der Mauer zielbar) und Tintenwolke (hinten halber Schaden)
var dark_t := 0.0
var ink_t := 0.0


func in_dark(e: Enemy) -> bool:
	return dark_t > 0.0 and e.lane_progress() < BossSkills.DARK_SHARE


## Störung: so viele Störer leben gerade; Fähigkeiten und Super laden dann langsamer
var jam := 0
## Schwamm: gerade fällt Explosions- oder Feuerschaden (Enemy.take_damage halbiert ihn dann)
var soak_hit := false
var _auras_on := false


func jam_factor() -> float:
	return 1.0 - MonsterTraits.JAM if jam > 0 else 1.0


## Anführer (schneller in seiner Nähe), Nebel (dahinter nicht zielbar), Störung: einmal je Bild für alle
func _update_auras() -> void:
	if mode != "level":
		return
	var leaders: Array[Enemy] = []
	var fogs: Array[Enemy] = []
	jam = 0
	for e in enemies:
		if not e.alive or e.traits.is_empty():
			continue
		match e.role():
			"anfuehrer":
				leaders.append(e)
			"nebel":
				fogs.append(e)
		if e.traits.get("dmg", "") == "stoerung":
			jam += 1
	if leaders.is_empty() and fogs.is_empty():
		if _auras_on:
			_auras_on = false
			for e in enemies:
				e.lead_boost = 0.0
				e.fogged = false
		return
	_auras_on = true
	var far_z := FENCE_Z + spawn_z() * MonsterTraits.FOG_NEAR
	for e in enemies:
		var was_fogged := e.fogged
		e.lead_boost = 0.0
		e.fogged = false
		for l in leaders:
			if l != e and Vector2(l.position.x - e.position.x, l.position.z - e.position.z).length() <= MonsterTraits.LEAD_R:
				e.lead_boost = MonsterTraits.LEAD_BOOST
				break
		if e.is_boss() or e.position.z > far_z:
			continue
		for f in fogs:
			# Nebel quillt nach hinten: hüllt Monster hinter dem Nebelhünen und knapp neben ihm ein
			var dz := f.position.z - e.position.z
			if f != e and dz > -1.5 and dz <= MonsterTraits.FOG_R * z_scale and absf(f.position.x - e.position.x) < 3.2:
				if not was_fogged:
					MonsterTraits.note("nebel")
				e.fogged = true
				break


func _update_wall_burns(delta: float) -> void:
	if _wall_burns.is_empty():
		return
	var total := 0.0
	for b in _wall_burns:
		b[1] = float(b[1]) - delta
		total += float(b[0])
		b[3] = float(b[3]) - delta
		var fx: Node3D = b[2]
		if is_instance_valid(fx) and float(b[3]) <= 0.0 and float(b[3]) > -100.0:
			b[3] = 0.18
			Fx.burst(self, fx.position + Vector3(0, 0.35, 0), Color(1.0, 0.55, 0.12), 3, 1.6, 0.07, 0.4)
	damage_fence(total * delta)
	for b in _wall_burns:
		if float(b[1]) <= 0.0 and is_instance_valid(b[2]):
			(b[2] as Node).queue_free()
	_wall_burns = _wall_burns.filter(func(b: Array) -> bool: return float(b[1]) > 0.0)


## Farbe des Zerplatzens je Gegner (Bildfolgen gegner_besiegt_*)
const DEATH_COLOR := {"schleimling": "gruen", "tentakler": "lila", "panzerkaefer": "gruen", "schleimmutter": "rosa",
	"krabbler": "gruen", "zombie": "gruen", "brecher": "lila", "koloss": "gruen"}


func on_enemy_died(e: Enemy) -> void:
	enemies.erase(e)
	kills += 1
	if e.is_boss():
		bosses += 1
	var col := Color(0.4, 1.0, 0.5)
	match e.kind:
		"tentakler":
			col = Color(0.75, 0.35, 1.0)
		"panzerkaefer":
			col = Color(0.3, 0.95, 0.9)
		"schleimmutter":
			col = Color(1.0, 0.35, 0.85)
		"krabbler", "zombie":
			col = Color(0.55, 0.75, 0.35)
		"brecher":
			col = Color(0.6, 0.6, 0.55)
		"koloss":
			col = Color(0.7, 1.0, 0.3)
	var splat := "boss_besiegt" if e.is_boss() else "gegner_besiegt_" + str(DEATH_COLOR.get(e.kind, "gruen"))
	if FxSprite.has(splat):
		var w := maxf(float(FxSprite.info(splat).get("groesse_m", 1.0)), e.radius() * (2.2 if e.is_boss() else 2.6))
		FxSprite.play(self, splat, e.aim_point(), {"width": w})
	else:
		Fx.burst(self, e.aim_point(), col, 10 + int(e.size * 10), 4.0 + e.size * 2.0, 0.08 + e.size * 0.05)
	if e.is_boss():
		if not FxSprite.has(splat):
			Fx.flash(self, e.aim_point(), col, 6.0, 0.5)
		add_shake(0.8)
	# Eissplitter (Kalle): gefrorene Gegner zerspringen und treffen Nachbarn
	if e.is_slowed():
		for h in heroes:
			if is_instance_valid(h) and h.family() == "cryo" and h.skill(2) > 0:
				var near: Array[Enemy] = []
				var ex: Array[Enemy] = [e]
				for k in int(h.sval(2)):
					var n := _nearest_enemy(e.global_position, 2.5, ex)
					if n == null:
						break
					ex.append(n)
					near.append(n)
				for n in near:
					Hero.note("Eissplitter")
					apply_hit(n, h.damage() * 0.6 * h.sm(2), false, "ice")
				if not near.is_empty():
					Fx.burst(self, e.aim_point(), Color(0.7, 0.95, 1.0), 12, 4.0, 0.07, 0.4)
				break
	# Datenleck (Mister Smoking mit Nerd): Fällt ein Gegner im Fadenkreuz, springt es auf den nächsten ohne Fadenkreuz
	if e.in_cross() and symbioses.has("datenleck"):
		var ag := agent()
		if ag:
			var marked: Array[Enemy] = []
			for o in enemies:
				if o.in_cross():
					marked.append(o)
			var nx := nearest_in_fields(e.global_position, 3.0, marked)
			if nx:
				Hero.note("Datenleck")
				AgentFx.leak(self, e.aim_point(), nx, ag.cross_time(), ag.sp() > 0)
	# Ersatzteile (Pip): jeder n-te besiegte Gegner lässt ein Schildstück fallen
	for h in heroes:
		if is_instance_valid(h) and h.family() == "drone" and h.skill(2) > 0:
			_parts_n += 1
			if _parts_n % int(h.sval(2)) == 0:
				repair_fence(0.02 * h.sm(2), 0.0)
				Hero.note("Ersatzteile")
				fence_heal_fx("pip_reparatur", [e.position.x])
			break
	enemy_killed.emit(e, e.xp)


func damage_fence(amount: float) -> void:
	if not running or shield_guard > 0.0:
		return
	if test_god:
		_fence_flash = minf(1.0, _fence_flash + amount * 0.02)
		return
	# Panzerplatte (Rollo): die Mauer nimmt weniger Schaden
	var plate := 0.0
	for h in heroes:
		if is_instance_valid(h) and h.family() == "cannon" and h.skill(1) > 0:
			plate = maxf(plate, h.sval(1))
	if plate > 0.0:
		Hero.note("Panzerplatte")
		amount *= 1.0 - plate / 100.0
	# Überleben: in der Endphase schlagen die Gegner jede Minute härter zu (SurvivalData.END_DMG_PER_MIN)
	if mode == "survival":
		amount *= SurvivalData.dmg_factor(elapsed)
	fence_hp -= amount
	_fence_flash = minf(1.0, _fence_flash + amount * 0.02)
	if fence_hp <= 0.0 and second_wind > 0.0 and not _wind_used:
		# Zweiter Atem (Werkstatt, Überleben): einmal je Lauf füllt sich das Schild wieder auf
		_wind_used = true
		fence_hp = fence_max * second_wind
		fence_heal_fx("pip_reparatur", [-2.6, 0.0, 2.6])
		fence_changed.emit(fence_hp, fence_max)
		second_wind_used.emit()
		return
	if fence_hp <= 0.0:
		fence_hp = 0.0
		running = false
		fence_changed.emit(fence_hp, fence_max)
		level_lost.emit()
		return
	fence_changed.emit(fence_hp, fence_max)


## Booster: Bomben auf fünf Stellen der Bahn. Mit den Bildfolgen fliegen drei Raumjäger von unten über die
## Brücke und werfen die Bomben dort ab, wo sie gerade sind; ohne Bildfolgen explodiert es wie bisher.
const JET_TIME := 1.3
const JET_START_Z := 5.0


func booster_air_strike(power: float) -> void:
	var spots: Array[Vector3] = []
	# Zuerst dort, wo Gegner stehen
	for e in enemies:
		if spots.size() >= 5:
			break
		if e.ready_as_target():
			spots.append(e.global_position)
	while spots.size() < 5:
		spots.append(Vector3(randf_range(-3.5, 3.5), 0, randf_range(-20.0, -4.0) * z_scale))
	var dmg := 140.0 * power * cur_hp_mult()
	# Abwurfzeitpunkte sind in allen Effekt-Stilen gleich (der Stil ist reine Optik)
	var sprites := FxSprite.has("luftangriff_raumjaeger")
	var end_z := spawn_z() - 4.0
	for x in ([-2.6, 0.0, 2.6] if sprites else []):
		var jet := Node3D.new()
		add_child(jet)
		FxSprite.attach(jet, "luftangriff_raumjaeger", {"dir": Vector3(0, 0, -1), "width": 2.75, "solid": true, "wichtig": true})
		var trail := Node3D.new()
		trail.position = Vector3(0, -0.15, 1.0)
		jet.add_child(trail)
		FxSprite.attach(trail, "luftangriff_triebwerk", {"width": 1.0, "wichtig": true})
		jet.position = Vector3(x, 3.6, JET_START_Z + absf(x) * 0.4)
		var tw := jet.create_tween()
		tw.tween_property(jet, "position:z", end_z, JET_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tw.tween_callback(jet.queue_free)
	if sprites:
		Sfx.play("whoosh", 0.05)
	for p in spots:
		# Abwurf, wenn der Jäger über der Stelle ist
		var u := clampf((JET_START_Z - p.z) / (JET_START_Z - end_z), 0.0, 1.0)
		var t := JET_TIME * sqrt(u)
		var pos := p
		get_tree().create_timer(t).timeout.connect(func() -> void:
			var bomb: Node3D = FxSprite.play(self, "luftangriff_bombe", pos + Vector3(0, 3.4, 0), {"loop": true, "life": 0.3, "wichtig": true}) if sprites else null
			if bomb:
				var bt := bomb.create_tween()
				bt.tween_property(bomb, "position:y", pos.y + 0.3, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			get_tree().create_timer(0.28).timeout.connect(func() -> void:
				FxSprite.wichtig = true
				explode(pos, 2.3, dmg, false, "fire")
				FxSprite.wichtig = false))


## Booster: alle Gegner verlangsamen
func booster_slow(power: float) -> void:
	for e in enemies:
		e.apply_slow(clampf(0.6 * power, 0.0, 0.85), 5.0)
	Fx.flash(self, Vector3(0, 1, -12), Color(0.5, 0.85, 1.0), 12.0, 0.5)


## Booster: Schild kurz unverwundbar
var shield_guard := 0.0


func booster_dome(power: float) -> void:
	shield_guard = 4.0 * power
	_fence_flash = 1.0


## Heilung am Zaun sichtbar machen: name = medipack_heilung (Booster) oder pip_reparatur (Pip), xs = Lagen
func fence_heal_fx(name: String, xs: Array) -> void:
	for x in xs:
		var at := Vector3(float(x), 0.6, FENCE_Z + 0.4)
		FxSprite.play(self, name, at)


func repair_fence(fraction: float, raise_max: float) -> void:
	fence_max *= 1.0 + raise_max
	fence_hp = minf(fence_max, fence_hp + fence_max * fraction)
	fence_changed.emit(fence_hp, fence_max)
	_fence_flash = 0.6


## Anteil der Zeit, in der Helden auf Munition warten mussten.
## Energiekern entladen: alle Helden feuern einige Sekunden doppelt so schnell und laden sofort nach
func overdrive(seconds: float) -> void:
	overdrive_left = seconds
	for h in heroes:
		h.reload_left = 0.0


func ammo_wait_ratio() -> float:
	return hero_wait_time / maxf(0.001, hero_time)


func add_shake(amount: float) -> void:
	_shake = minf(1.0, _shake + amount)


# --- Zielwahl und Treffer --------------------------------------------------

## Zielmarkierung setzen oder (null) aufheben. Antippen in main.gd: derselbe Gegner noch einmal hebt sie auf.
func set_focus(e: Enemy) -> void:
	focus = e
	_target_frame = -1
	if e == null and not is_instance_valid(_focus_mark):
		return
	if not is_instance_valid(_focus_mark):
		_focus_mark = FocusMark.create()
		add_child(_focus_mark)
	_focus_mark.show_on(e)


## Markierter Gegner, solange er lebt und gerade getroffen werden kann (sonst null; die Markierung bleibt,
## bis er tot ist, und gilt wieder, sobald er aus Nebel, Dunkel oder Versteck auftaucht)
func focus_target() -> Enemy:
	if focus == null:
		return null
	if not is_instance_valid(focus) or not focus.alive:
		focus = null
		return null
	return focus if focus.ready_as_target() else null


## Vorderster Gegner, also der, der dem Zaun am nächsten ist. Ein markierter Gegner (Zielmarkierung) geht vor.
func pick_target() -> Enemy:
	var marked := focus_target()
	if marked:
		return marked
	var frame := Engine.get_process_frames()
	if frame == _target_frame and is_instance_valid(_target_cache) and _target_cache.alive:
		return _target_cache
	var best: Enemy = null
	var best_z := -INF
	var bait := false
	for e in enemies:
		if not e.ready_as_target():
			continue
		# Köder zieht die Schüsse auf sich, solange er lockt (Enemy.is_luring); ein fliehender Dieb mit Munition ebenso
		var is_bait := e.is_luring() or e.is_fleeing()
		if is_bait and not bait:
			bait = true
			best = null
			best_z = -INF
		elif bait and not is_bait:
			continue
		if e.position.z > best_z:
			best = e
			best_z = e.position.z
	if bait and best != _target_cache:
		MonsterTraits.note("koeder")
	_target_cache = best
	_target_frame = frame
	return best


# --- Mister Smoking: Fadenkreuz ---------------------------------------------

## Mister Smoking, wenn er im Team steht (Waffenfamilie „pistol“)
func agent() -> Hero:
	for h in heroes:
		if is_instance_valid(h) and h.family() == "pistol":
			return h
	return null


## So viel öfter landet das ganze Team Volltreffer auf Gegner im Fadenkreuz: Grundwert, je Stufe der
## Spezialfähigkeit „Im Visier“ noch einmal so viel (als Meisterfähigkeit zwei Stufen mehr, siehe Hero.sp)
func cross_crit() -> float:
	var h := agent()
	return float(h.data.get("cross_crit", 0.05)) * (1.0 + h.sp()) if h else 0.0


## Talent „Schwachstelle“: Anteil der Panzerung, den Gegner im Fadenkreuz verlieren (für alle Helden)
func cross_armor_cut() -> float:
	var h := agent()
	if h == null or h.skill(2) <= 0:
		return 0.0
	return h.sval(2) / 100.0


## Vorderster Gegner im Fadenkreuz (Symbiose „Auftragsziel“: Lynx nimmt ihn zuerst aufs Korn)
func front_in_cross() -> Enemy:
	var best: Enemy = null
	var best_z := -INF
	for e in enemies:
		if e.ready_as_target() and e.in_cross() and e.position.z > best_z:
			best = e
			best_z = e.position.z
	return best


# --- Bello: Hund im Team, Spürnase, Hütehund ----------------------------------

## Bello, wenn er im Team steht (Waffenfamilie „bark“)
func dog() -> Hero:
	for h in heroes:
		if is_instance_valid(h) and h.family() == "bark":
			return h
	return null


## Symbiose „Spürnase“: der vorderste Gegner, den Bello gewittert hat (Lynx nimmt ihn zuerst aufs Korn)
func sniffed_target() -> Enemy:
	var best: Enemy = null
	var best_z := -INF
	for e in enemies:
		if e.ready_as_target() and e.is_sniffed() and e.position.z > best_z:
			best = e
			best_z = e.position.z
	return best


## Symbiose „Hütehund“: die Gruppe, die Bellos Druckwelle zuletzt zusammengetrieben hat (Kennungen), und wie lange
## Dustys nächste Kugel sie noch durchschlagen kann
var _herd: Array[int] = []
var _herd_until := 0.0
const HERD_T := 3.0


func set_herd(group: Array[Enemy]) -> void:
	_herd.clear()
	for e in group:
		_herd.append(e.get_instance_id())
	_herd_until = elapsed + HERD_T


## Gruppe für Dustys Kugel abholen (danach ist sie weg): nur Gegner, die noch leben
func take_herd() -> Array[Enemy]:
	var out: Array[Enemy] = []
	if elapsed <= _herd_until:
		for eid in _herd:
			var e := instance_from_id(eid) as Enemy
			if e != null and is_instance_valid(e) and e.alive:
				out.append(e)
	_herd.clear()
	return out


## Weitere Ziele für Streuschüsse, möglichst nicht das Hauptziel.
func spread_targets(n: int, main: Enemy) -> Array[Enemy]:
	var pool: Array[Enemy] = []
	for e in enemies:
		if e.ready_as_target() and e != main:
			pool.append(e)
	pool.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.position.z > b.position.z)
	var out: Array[Enemy] = []
	for i in n:
		if pool.is_empty():
			if is_instance_valid(main) and main.alive:
				out.append(main)
		else:
			out.append(pool[i % pool.size()])
	return out


func fire_bullet(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String,
		pierce: int, speed: float, size: float, pierce_mult := 1.0) -> void:
	var p := Projectile.new()
	add_child(p)
	p.pierce = pierce
	p.pierce_mult = pierce_mult
	p.style = shot_style
	p.launch(self, "bullet", from, target, dmg, crit, ammo_type, speed, size)


func fire_rocket(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String, radius: float) -> void:
	var p := Projectile.new()
	add_child(p)
	p.splash = radius
	p.style = shot_style
	p.launch(self, "rocket", from, target, dmg, crit, ammo_type, ROCKET_SPEED, 1.0)


## jump_mult: Stärke der Sprünge (Kettenblitz-Stufe aus dem Heldenmenü)
func fire_chain(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String, jumps: int, color := Color(0, 0, 0, 0), boom := 0.0,
		jump_mult := 1.0, vulnerable := 0.0) -> void:
	var hit: Array[Enemy] = [target]
	var points: Array[Vector3] = [from, target.aim_point()]
	var current := target
	var boom_at: Array[Vector3] = [target.global_position]
	apply_hit(target, dmg, crit, ammo_type)
	var d := dmg
	for i in jumps:
		d *= 0.8
		var nxt := _nearest_enemy(current.global_position, 4.5, hit)
		if nxt == null:
			break
		hit.append(nxt)
		points.append(nxt.aim_point())
		boom_at.append(nxt.global_position)
		apply_hit(nxt, d * jump_mult, false, ammo_type)
		current = nxt
	# Symbiose „Kurzschluss“ (Volta mit Nerd): jeder getroffene Gegner nimmt 2 Sekunden lang mehr Schaden
	if vulnerable > 0.0:
		for e in hit:
			if is_instance_valid(e) and e.alive:
				e.mark_vulnerable(vulnerable, 2.0)
	# Symbiose „Explosiver Kettenblitz“: jeder getroffene Gegner explodiert
	if boom > 0.0:
		for p in boom_at:
			explode(p, boom, dmg * 0.45, false, ammo_type)
	var col := Color(0.8, 0.5, 1.0)
	if ammo_type == "fire":
		col = Color(1.0, 0.5, 0.2)
	elif ammo_type == "ice":
		col = Color(0.5, 0.9, 1.0)
	if color.a > 0.0:
		col = color
	var beam := shot_style + "_geschoss"
	var arc := shot_style + "_blitzbogen"
	# Kalles Froststrahl (Schusseffekte_kalle_v1): Geschoss mit Darstellung „bogen“ wird wie Voltas Blitzbogen gespannt
	if shot_style != "" and not FxSprite.has(arc) and str(FxSprite.info(beam).get("darstellung", "")) == "bogen":
		arc = beam
	if shot_style != "" and FxSprite.has(arc):
		# Kettenblitz als gemalte Bögen (Schusseffekte_Volta_v1): je Verbindung ein Bogen, Folgebögen später und
		# gedämpft, Einschlag am Trefferpunkt
		var ai := FxSprite.info(arc)
		var ei := FxSprite.info(shot_style + "_einschlag")
		for i in points.size() - 1:
			var a := points[i]
			var b := points[i + 1]
			var first := i == 0
			var delay := 0.083 * i
			var go := func() -> void:
				var w := float(ai.get("feste_hoehe_m", 0.7)) / FxSprite.SCALE
				# immer gespannt: endet auf dem Bildschirm genau an Mündung und Gegner. Früher (ohne „bogen“) mittig
				# gesetzt und in die Tiefe verkürzt – bei weit entfernten Gegnern schoss der Blitz dann über sie hinaus
				# bis ans Ende der Brücke (Fehler 14.12.)
				FxSprite.span(self, arc, a, b, {"width": w, "alpha": 1.0 if first else 0.68})
				var eo := {"alpha": 1.0 if first else 0.72, "scale": 1.0 if first else 0.82}
				if bool(ei.get("gerichtet", false)):
					eo.merge({"dir": b - a, "speed": float(ei.get("tempo", 1.0))}, true)
				FxSprite.play(self, shot_style + "_einschlag", b, eo)
			if delay <= 0.0:
				go.call()
			else:
				get_tree().create_timer(delay, false).timeout.connect(go)
	elif FxSprite.enabled and Fx3D.has(shot_style):
		Fx3D.lightning(self, points, col if color.a > 0.0 or ammo_type != "normal" else Color(0.45, 0.8, 1.0))
	elif shot_style != "" and FxSprite.has(beam):
		for i in points.size() - 1:
			FxSprite.beam(self, beam, points[i], points[i + 1], 0.2)
			FxSprite.play(self, shot_style + "_einschlag", points[i + 1], {"speed": 1.6})
	else:
		Fx.lightning(self, points, col)


## Flammenwerfer: trifft alle Gegner im Umkreis des Ziels und setzt sie in Brand.
func flame(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String, radius: float) -> void:
	var center := target.global_position
	for e in enemies.duplicate():
		if not is_instance_valid(e) or not e.alive:
			continue
		if Vector2(e.position.x - center.x, e.position.z - center.z).length() <= radius + e.radius():
			apply_hit(e, dmg, crit, ammo_type)
			e.apply_burn(dmg * 0.6 * (1.0 + burn_bonus), 2.5)
	_flame_tick += 1
	var fg := FxSprite.info(shot_style + "_geschoss") if shot_style != "" else {}
	if bool(fg.get("v2", false)) and str(fg.get("darstellung", "")) == "bogen":
		_flame_painted(from, target, radius)
	elif FxSprite.enabled and Fx3D.has(shot_style):
		Fx3D.flame_burst(self, from, target.aim_point(), radius)
	elif FxSprite.has("fritzi_geschoss"):
		# Brandflinte: je Schuss zwei Feuerkugeln mit Flammenschweif, gestreut über den Kegel; jede zweite
		# setzt beim Aufschlag ein kleines Feuer (reine Optik, der Schaden ist schon verrechnet)
		var to := target.aim_point()
		var side := (to - from).cross(Vector3.UP).normalized()
		for k in 2:
			var off := side * Fx.vis_rng.randf_range(-radius, radius) * 0.7 + Vector3(0, Fx.vis_rng.randf_range(-0.15, 0.25), 0)
			var burn := k == 0 and _flame_tick % 2 == 0
			if k == 0:
				_fire_pellet(from, to + off, burn)
			else:
				# zweite Kugel kurz danach, damit es ein Feuerstoß ist und keine Zwillingsflamme
				get_tree().create_timer(0.09, false).timeout.connect(func() -> void: _fire_pellet(from, to + off, burn))
	elif _flame_tick % 3 == 0:
		var mid := from.lerp(target.aim_point(), 0.7)
		Fx.flash(self, mid, Color(1.0, 0.55, 0.15), 0.9, 0.2)
		Fx.flash(self, target.aim_point(), Color(1.0, 0.35, 0.1), radius * 0.8, 0.25)


## Gemalter Flammenstrahl (Schusseffekte_fritzi_v4): von der Düse bis an den zugewandten Körperrand des Ziels
## gespannt; dort ein kleiner Flammenkontakt, der in Schussrichtung um den Körper ausläuft und mit dem Gegner
## mitwandert. Weitere Gegner im Trefferkreis bekommen einen kleineren Kontakt ohne eigenen Strahl. Der Trefferkreis
## selbst wird nicht gezeichnet (Radius, Schaden und Brand bleiben Spielwerte).
func _flame_painted(from: Vector3, target: Enemy, radius: float) -> void:
	var gname := shot_style + "_geschoss"
	var gi := FxSprite.info(gname)
	FxSprite.span(self, gname, from, _flame_contact(from, target), {"width": float(gi.get("feste_hoehe_m", 2.0)) / FxSprite.SCALE})
	var ename := shot_style + "_einschlag"
	if not FxSprite.has(ename):
		return
	var ei := FxSprite.info(ename)
	var others: Array[Enemy] = []
	for e in enemies:
		if e != target and is_instance_valid(e) and e.alive \
				and Vector2(e.position.x - target.position.x, e.position.z - target.position.z).length() <= radius + e.radius():
			others.append(e)
	others.sort_custom(func(x: Enemy, y: Enemy) -> bool:
		return x.position.distance_squared_to(target.position) < y.position.distance_squared_to(target.position))
	var hit := [target] + others.slice(0, 3)   # höchstens drei Nebenkontakte, Fritzi schießt schnell
	var ids := hit.map(func(e: Enemy) -> int: return e.get_instance_id())
	get_tree().create_timer(0.08, false).timeout.connect(func() -> void:
		for i in ids.size():
			var e := instance_from_id(ids[i]) as Enemy
			if e == null or not is_instance_valid(e) or not e.alive:
				continue
			var f := float(ei.get("kontakt", 1.3)) * (1.0 if i == 0 else float(ei.get("kontakt_neben", 0.8)))
			var at := _flame_contact(from, e)
			# flacher als geliefert (laenge_anteil): die Gabeln umfassen die untere Körperhälfte, das Gesicht bleibt frei
			var w := e.radius() * 2.0 * f
			var s := FxSprite.play(e, ename, at, {"dir": at - from, "width": w / FxSprite.SCALE,
				"length": w * float(ei.get("laenge_anteil", 1.0)), "stretch": false, "speed": float(ei.get("tempo", 1.0))})
			if s:
				s.global_position = at)


## Zugewandter Körperrand des Gegners in Richtung des Schützen, unten vorn (wie in ChatGPTs Vorschau), damit Gesicht
## und Körpermitte frei bleiben; die Flammen laufen von dort in Schussrichtung am Körper entlang
func _flame_contact(from: Vector3, e: Enemy) -> Vector3:
	var base := e.global_position
	var c := base.lerp(e.aim_point(), 0.2)
	var flat := Vector3(c.x - from.x, 0.0, c.z - from.z)
	if flat.length() < 0.001:
		return c
	return c - flat.normalized() * e.radius() * 1.1


## Eine Feuerkugel der Brandflinte: heller Kern, Flammen als Schweif nach hinten, fliegt von a nach b
func _fire_pellet(a: Vector3, b: Vector3, burn: bool) -> void:
	var p := Node3D.new()
	add_child(p)
	p.global_position = a
	# Kugel und Schweif als eine Form: heller Kern mit orangem Schein, der Flammenansatz liegt darauf
	# (der Anker der Bildfolge sitzt unter dem Flammenansatz, darum die Flamme ein Stück nach vorn)
	var fwd := (b - a).normalized()
	var halo := Fx.inst(Fx.unit_sphere(), Fx.shared_glow(Color(1.0, 0.55, 0.12), 0.55))
	halo.scale = Vector3.ONE * 0.2
	p.add_child(halo)
	var core := Fx.inst(Fx.unit_sphere(), Fx.shared_glow(Color(1.0, 0.92, 0.55)))
	core.scale = Vector3.ONE * 0.11
	p.add_child(core)
	var tail := FxSprite.attach(p, "fritzi_geschoss", {"dir": a - b, "scale": 0.45, "alpha": 0.95, "speed": 1.6, "sort": -0.1})
	if tail:
		tail.position = fwd * 0.3
	var t := clampf(a.distance_to(b) / 22.0, 0.15, 0.55)
	var tw := p.create_tween()
	tw.tween_property(p, "global_position", b, t)
	tw.tween_callback(func() -> void:
		if burn:
			FxSprite.play(self, "fritzi_einschlag", b + Vector3(0, -0.1, 0), {"life": 0.4, "width": 0.75, "alpha": 0.85})
		p.queue_free())


## Splitterregen (Brocken): n Splitter fliegen von pos zu den nächsten Gegnern
func splinters(pos: Vector3, n: int, dmg: float, ammo_type: String) -> void:
	var ex: Array[Enemy] = []
	for k in n:
		var e := _nearest_enemy(pos, 3.5, ex)
		if e == null:
			break
		ex.append(e)
		apply_hit(e, dmg, false, ammo_type)
		Fx.burst(self, e.aim_point(), Color(1.0, 0.7, 0.3), 5, 2.5, 0.05, 0.25)


## Enterhaken (Margot): der vorderste Gegner (am nächsten an der Mauer) wird zurückgestoßen
func hook_front(dist: float) -> void:
	var front: Enemy = null
	for e in enemies:
		if is_instance_valid(e) and e.alive and (front == null or e.position.z > front.position.z):
			front = e
	if front:
		front.knockback(dist)
		Fx.flash(self, front.aim_point(), Color(0.9, 0.8, 0.5), 1.0, 0.2)


## Hitzewelle (Fritzi): alle Gegner auf der Bahn fangen Feuer
func heat_wave(burn_dps: float) -> void:
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			e.apply_burn(burn_dps * (1.0 + burn_bonus), 3.0)
	Fx.flash(self, Vector3(0, 1, -6), Color(1.0, 0.5, 0.15), 9.0, 0.5)
	add_shake(0.25)


## Brandspur (Fritzi): eine Feuerstelle auf der Bahn, die Gegner darauf in Brand setzt
func fire_patch(pos: Vector3, radius: float, burn_dps: float, duration: float) -> void:
	if _patches.size() > 12:
		_patches.pop_front()
	_patches.append([pos, radius, burn_dps, duration])


## Goldstaub (Lilli): bleibt kurz liegen, wo ein Blütenblatt zerplatzt ist. slow > 0 (Talent „Goldstaub“): Gegner
## darin laufen langsamer. Der Staub ist immer zu sehen; die „Doppelblüte“ fragt mit in_gold_dust() danach.
var _dust: Array = []


func gold_dust(pos: Vector3, radius: float, slow: float, duration: float) -> void:
	# ein neuer Treffer an fast derselben Stelle frischt den Staub auf, statt einen zweiten daneben zu legen
	for d in _dust:
		if (d[0] as Vector3).distance_to(pos) < radius * 0.6:
			d[2] = maxf(float(d[2]), slow)
			d[3] = maxf(float(d[3]), duration)
			return
	if _dust.size() > 14:
		_dust.pop_front()
	_dust.append([pos, radius, slow, duration])


func in_gold_dust(e: Enemy) -> bool:
	for d in _dust:
		var c: Vector3 = d[0]
		if Vector2(e.position.x - c.x, e.position.z - c.z).length() <= float(d[1]) + e.radius():
			return true
	return false


func _update_dust(delta: float) -> void:
	if _dust.is_empty():
		return
	for d in _dust:
		d[3] = float(d[3]) - delta
		var c: Vector3 = d[0]
		if float(d[2]) > 0.0:
			for e in enemies:
				if is_instance_valid(e) and e.alive and not e.flying and Vector2(e.position.x - c.x, e.position.z - c.z).length() <= float(d[1]) + e.radius():
					e.apply_slow(float(d[2]), 0.25)
		if randf() < delta * 7.0:
			var r := float(d[1])
			Fx.burst(self, c + Vector3(randf_range(-r, r) * 0.7, 0.12, randf_range(-r, r) * 0.7), PetalShot.GOLD, 2, 0.9, 0.045, 0.45)
	_dust = _dust.filter(func(d: Array) -> bool: return float(d[3]) > 0.0)


## Blütensturm (Lillis Superfähigkeit): ein Wirbel aus Blütenblättern fegt die Bahn hinauf. Solange er läuft,
## nehmen alle Gegner in Abständen Schaden; jeder Getroffene ist danach slow_t Sekunden langsamer.
var _storm: Node3D
var _storm_left := 0.0
var _storm_total := 1.0
var _storm_tick := 0.0
var _storm_dmg := 0.0
var _storm_slow := 0.0
var _storm_slow_t := 0.0
var _storm_petals: Array = []
const STORM_TICK := 0.5
const STORM_PETALS := 34


func petal_storm(tick_dmg: float, duration: float, slow: float, slow_t: float) -> void:
	_storm_left = duration
	_storm_total = duration
	_storm_tick = 0.0
	_storm_dmg = tick_dmg
	_storm_slow = slow
	_storm_slow_t = slow_t
	if is_instance_valid(_storm):
		_storm.queue_free()
	_storm = Node3D.new()
	add_child(_storm)
	_storm_petals.clear()
	for i in STORM_PETALS:
		var q := PetalShot.make_quad(Fx.vis_rng.randf_range(0.45, 0.8))
		_storm.add_child(q)
		_storm_petals.append([q, Fx.vis_rng.randf_range(0.0, TAU), Fx.vis_rng.randf(), Fx.vis_rng.randf_range(0.5, 2.6), Fx.vis_rng.randf_range(6.0, 12.0)])
	Fx.over_wall(_storm)
	Fx.flash(self, Vector3(0, 1.2, -4.0 * z_scale), Color(1.0, 0.95, 0.75), 6.0, 0.5)


func _update_storm(delta: float) -> void:
	if _storm_left <= 0.0:
		return
	_storm_left -= delta
	if _storm_left <= 0.0 or not is_instance_valid(_storm):
		if is_instance_valid(_storm):
			_storm.queue_free()
		_storm = null
		_storm_left = 0.0
		return
	# der Wirbel wandert vom Zaun die Bahn hinauf und pendelt leicht zur Seite
	var p := 1.0 - _storm_left / _storm_total
	var cz := lerpf(-2.5, spawn_z() * 0.8, fmod(p * 2.0, 1.0))
	var cx := sin(p * TAU * 1.5) * 1.6
	_storm.position = Vector3(cx, 0.0, cz)
	for sp in _storm_petals:
		var q: MeshInstance3D = sp[0]
		sp[1] = float(sp[1]) + delta * (7.5 - float(sp[3]) * 1.4)
		sp[2] = fmod(float(sp[2]) + delta * 0.6, 1.0)
		var r := float(sp[3]) * (0.3 + float(sp[2]) * 0.9)     # Trichter: unten schmal, oben breit
		q.position = Vector3(cos(float(sp[1])) * r, 0.2 + float(sp[2]) * 3.6, sin(float(sp[1])) * r)
		q.rotate_object_local(Vector3.FORWARD, float(sp[4]) * delta)
		q.rotate_object_local(Vector3.RIGHT, float(sp[4]) * 0.5 * delta)
	if randf() < delta * 14.0:
		Fx.burst(self, _storm.position + Vector3(randf_range(-1.5, 1.5), randf_range(0.3, 2.4), randf_range(-1.5, 1.5)), PetalShot.GOLD, 3, 1.6, 0.05, 0.5)
	_storm_tick -= delta
	if _storm_tick <= 0.0:
		_storm_tick = STORM_TICK
		for e in enemies.duplicate():
			if is_instance_valid(e) and e.alive and e.ready_as_target():
				apply_hit(e, _storm_dmg, false, "normal")
				e.apply_slow(_storm_slow, _storm_slow_t)


## Systemabsturz (Superfähigkeit des Nerds): grüner Code-Regen fällt über das ganze Feld. Solange er läuft, nehmen
## alle Gegner in Abständen Schaden und laufen langsamer.
var _rain: Node3D
var _rain_left := 0.0
var _rain_tick := 0.0
var _rain_dmg := 0.0
var _rain_slow := 0.0
var _rain_drops: Array = []
const RAIN_TICK := 0.5
const RAIN_COLUMNS := 26
const RAIN_PER_COLUMN := 5
const RAIN_TOP := 6.5


func code_rain(tick_dmg: float, duration: float, slow: float) -> void:
	_rain_left = duration
	_rain_tick = 0.0
	_rain_dmg = tick_dmg
	_rain_slow = slow
	if is_instance_valid(_rain):
		_rain.queue_free()
	_rain = Node3D.new()
	add_child(_rain)
	_rain_drops.clear()
	# Spalten aus fallenden Ziffern, über die Bahn verteilt; der Kopf jeder Spalte ist hell, die folgenden blasser
	for c in RAIN_COLUMNS:
		var x := Fx.vis_rng.randf_range(-3.9, 3.9)
		var z := lerpf(-1.5, spawn_z() * 0.9, (float(c) + Fx.vis_rng.randf()) / float(RAIN_COLUMNS))
		var speed := Fx.vis_rng.randf_range(5.0, 8.5)
		var y0 := Fx.vis_rng.randf_range(0.0, RAIN_TOP)
		for k in RAIN_PER_COLUMN:
			var q := CodeShot.make_quad("1" if Fx.vis_rng.randf() < 0.5 else "0", 0.75 - 0.07 * k, [1.0, 0.8, 0.6, 0.4, 0.25][k])
			_rain.add_child(q)
			_rain_drops.append([q, x, z, y0 + 0.72 * k, speed])
	Fx.over_wall(_rain)
	Fx.flash(self, Vector3(0, 1.5, -6.0 * z_scale), Color(0.3, 1.0, 0.45), 9.0, 0.5)


func _update_rain(delta: float) -> void:
	if _rain_left <= 0.0:
		return
	_rain_left -= delta
	if _rain_left <= 0.0 or not is_instance_valid(_rain):
		if is_instance_valid(_rain):
			_rain.queue_free()
		_rain = null
		_rain_left = 0.0
		return
	for d in _rain_drops:
		var q: MeshInstance3D = d[0]
		d[3] = float(d[3]) - float(d[4]) * delta
		if float(d[3]) < 0.0:
			d[3] = float(d[3]) + RAIN_TOP
		q.position = Vector3(float(d[1]), float(d[3]), float(d[2]))
	_rain_tick -= delta
	if _rain_tick <= 0.0:
		_rain_tick = RAIN_TICK
		for e in enemies.duplicate():
			if is_instance_valid(e) and e.alive and e.ready_as_target():
				apply_hit(e, _rain_dmg, false, "normal")
				e.apply_slow(_rain_slow, RAIN_TICK + 0.3)
				if is_instance_valid(e) and e.alive:
					Fx.burst(self, e.aim_point(), CodeShot.GREEN, 3, 2.0, 0.05, 0.3)


func _update_patches(delta: float) -> void:
	_update_dust(delta)
	_update_storm(delta)
	_update_rain(delta)
	if _patches.is_empty():
		return
	for p in _patches:
		p[3] = float(p[3]) - delta
		var c: Vector3 = p[0]
		for e in enemies:
			if is_instance_valid(e) and e.alive and not e.flying and Vector2(e.position.x - c.x, e.position.z - c.z).length() <= float(p[1]) + e.radius():
				e.apply_burn(float(p[2]) * (1.0 + burn_bonus), 1.0)
		if randf() < delta * 6.0:
			Fx.burst(self, c + Vector3(randf_range(-0.4, 0.4), 0.1, randf_range(-0.4, 0.4)), Color(1.0, 0.45, 0.1), 2, 1.2, 0.05, 0.3)
	_patches = _patches.filter(func(p: Array) -> bool: return float(p[3]) > 0.0)


## Schwerkraftfeld (Nova): trifft alle im Umkreis, zieht sie zum Mittelpunkt und bremst sie
func gravity_well(center: Vector3, radius: float, dmg: float, crit: bool, ammo_type: String, pull: float, slow: float, slow_t: float) -> void:
	# so lange das Feld bremst, gilt es als aktiv (Symbiose Sternenwirbel: Jaspas Splitter kreist darin)
	_wells.append({"c": center, "r": radius, "t": slow_t})
	for e in enemies.duplicate():
		if not is_instance_valid(e) or not e.alive:
			continue
		if Vector2(e.position.x - center.x, e.position.z - center.z).length() <= radius + e.radius():
			if dmg > 0.0:
				apply_hit(e, dmg, crit, ammo_type)
			e.pull_to(center, pull)
			e.apply_slow(slow, slow_t)
	if FxSprite.has("nova_einschlag"):
		# Einmaliger Schwerkraftimpuls (Explosionen_v2, 24 fps); Dauer, Sog und Bremsen des Felds bleiben unverändert
		FxSprite.play(self, "nova_einschlag", center + Vector3(0, 0.3, 0), FxSprite.area_opts("nova_einschlag", radius,
			maxf(1.6, radius * 2.0), float(FxSprite.info("nova_einschlag").get("tempo", 1.0))))
	else:
		Fx.flash(self, center + Vector3(0, 0.6, 0), Color(0.6, 0.35, 1.0), radius * 0.9, 0.35)


## Aktive Schwerkraftfelder (Mitte, Radius, Restzeit)
var _wells: Array = []


func _update_wells(delta: float) -> void:
	for i in range(_wells.size() - 1, -1, -1):
		_wells[i]["t"] = float(_wells[i]["t"]) - delta
		if float(_wells[i]["t"]) <= 0.0:
			_wells.remove_at(i)


## Schwerkraftfeld, in dem dieser Ort liegt ({"c": Mitte, "r": Radius}), sonst leer
func well_at(pos: Vector3) -> Dictionary:
	for w in _wells:
		var c: Vector3 = w["c"]
		if Vector2(pos.x - c.x, pos.z - c.z).length() <= float(w["r"]) + 0.2:
			return w
	return {}


## Abstand zweier Orte in Feldern: Auf dem gemalten Schlachtfeld ist die Tiefe gestreckt (z_scale), ein Feld nach
## hinten ist dort so viele Meter lang. So reichen Sprünge nach hinten so weit wie zur Seite.
func field_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, (a.z - b.z) / z_scale).length()


## Nächster Gegner in so vielen Feldern Umkreis (Jaspas Sprünge, Symbiose Abpraller)
func nearest_in_fields(pos: Vector3, max_fields: float, exclude: Array[Enemy]) -> Enemy:
	var best: Enemy = null
	var best_d := max_fields
	for e in enemies:
		if not e.ready_as_target() or exclude.has(e):
			continue
		var d := field_dist(e.global_position, pos)
		if d <= best_d:
			best = e
			best_d = d
	return best


func _nearest_enemy(pos: Vector3, max_dist: float, exclude: Array[Enemy]) -> Enemy:
	var best: Enemy = null
	var best_d := max_dist
	for e in enemies:
		if not e.ready_as_target() or exclude.has(e):
			continue
		var d := e.global_position.distance_to(pos)
		if d < best_d:
			best = e
			best_d = d
	return best


func apply_hit(e: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	if not is_instance_valid(e) or not e.alive:
		return
	var at := e.aim_point()
	if heavy_bonus > 0.0 and e.data["tier"] in ["stark", "boss"]:
		dmg *= 1.0 + heavy_bonus
	if boss_bonus > 0.0 and e.data["tier"] == "boss":
		dmg *= 1.0 + boss_bonus
	var soak := soak_hit
	if ammo_type == "fire":
		soak_hit = true
	var dealt := e.take_damage(dmg)
	soak_hit = soak
	if ammo_type == "fire":
		e.apply_burn(dmg * 0.35 * (1.0 + burn_bonus), 3.0)
	elif ammo_type == "ice":
		e.apply_slow(minf(0.85, 0.45 * (1.0 + frost_bonus)), 2.0)
	damage_dealt.emit(at, dealt, crit)
	if crit:
		if FxSprite.has("kritischer_treffer"):
			FxSprite.play(self, "kritischer_treffer", at + Vector3(0, 0.4, 0), {"speed": 1.4})
		else:
			Fx.burst(self, at, Projectile.AMMO_COLORS.get(ammo_type, Color.WHITE), 5, 2.5, 0.06, 0.3)


func pierce_behind(main: Enemy, count: int, dmg: float, ammo_type: String) -> void:
	var behind: Array[Enemy] = []
	for e in enemies:
		if e != main and e.ready_as_target() and absf(e.position.x - main.position.x) < 0.8 and e.position.z < main.position.z:
			behind.append(e)
	behind.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.position.z > b.position.z)
	for i in mini(count, behind.size()):
		apply_hit(behind[i], dmg, false, ammo_type)


func explode(pos: Vector3, radius: float, dmg: float, crit: bool, ammo_type: String) -> void:
	soak_hit = true
	for e in enemies.duplicate():
		if not is_instance_valid(e) or not e.alive:
			continue
		var d := Vector2(e.position.x - pos.x, e.position.z - pos.z).length()
		if d <= radius + e.radius():
			var falloff := 1.0 if d < radius * 0.5 else 0.7
			apply_hit(e, dmg * falloff, crit, ammo_type)
	soak_hit = false
	var col: Color = Projectile.AMMO_COLORS.get(ammo_type, Color.WHITE)
	if ammo_type == "normal":
		col = Color(1.0, 0.6, 0.2)
	Sfx.play("boom", 0.12, -3.0)
	if FxSprite.has("brocken_explosion"):
		# Freigegebene Explosion (Explosionen_v2): einmal mit 24 fps, volle Deckkraft, Größe begrenzt (FxSprite.area_opts);
		# gilt auch für Iskas Leuchtspur, den Luftangriff und den Explosiven Kettenblitz (kleinere Radien, kompakter)
		FxSprite.play(self, "brocken_explosion", pos + Vector3(0, 0.5, 0), FxSprite.area_opts("brocken_explosion", radius, maxf(2.5, radius * 1.45), 1.15))
	else:
		Fx.flash(self, pos, col, radius, 0.28)
		Fx.burst(self, pos, col, 14, 6.0, 0.12, 0.5)
	add_shake(0.22)


# --- Welt ------------------------------------------------------------------

func _animate_world(delta: float) -> void:
	if camera:
		_shake = maxf(0.0, _shake - delta * 2.5)
		var s := _shake * _shake * 0.35
		# Optik-Zufall: läuft je gezeichnetem Bild, darf den Spielverlauf nicht verändern
		var offset := Vector3(Fx.vis_rng.randf_range(-s, s), Fx.vis_rng.randf_range(-s, s), 0)
		camera.transform = _cam_base.translated_local(offset)
	_fence_flash = maxf(0.0, _fence_flash - delta * 3.0)
	if shield_guard > 0.0:
		_fence_flash = maxf(_fence_flash, 0.6 + 0.3 * sin(Time.get_ticks_msec() * 0.01))
	if _fence_mat:
		_fence_mat.set_shader_parameter("hit", _fence_flash)
		_fence_mat.set_shader_parameter("health", fence_hp / maxf(1.0, fence_max))
	_pulse = maxf(0.0, _pulse - delta * 1.5)
	if _wormhole_mat:
		_wormhole_mat.set_shader_parameter("pulse", _pulse)
	if _wormhole_ring:
		_wormhole_ring.rotation.z += delta * 0.4
	for i in _asteroids.size():
		_asteroids[i].rotate_y(delta * (0.1 + 0.05 * i))
		_asteroids[i].rotate_x(delta * 0.07)
	# Stations-Inseln schweben leicht auf und ab
	var t := Time.get_ticks_msec() * 0.001
	for o in _islands:
		if not o.visible:
			continue
		o.position.y = float(o.get_meta("base_y")) + sin(t * 0.6 + float(o.get_meta("phase"))) * 0.18


func _build_world() -> void:
	# Umgebung: Weltraum mit Sternen, Licht, leichtes Leuchten
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = preload("res://shaders/nebula_sky.gdshader")
	sky.sky_material = sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55, 0.6, 0.85)
	e.ambient_light_energy = 0.75
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.glow_enabled = true
	e.glow_intensity = 0.7
	e.glow_bloom = 0.05
	e.glow_hdr_threshold = 0.9
	env.environment = e
	add_child(env)
	_env = e

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-58, -35, 0)
	sun.light_energy = 1.15
	sun.light_color = Color(1.0, 0.95, 0.9)
	sun.shadow_enabled = true
	# Eine Schattenstufe reicht für die feste Kamera über der Brücke (vier Stufen zeichnen jede Figur
	# viermal zusätzlich – auf dem Handy der größte Einzelposten im Kampf)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 40.0
	_sun = sun
	add_child(sun)

	var rim := OmniLight3D.new()
	rim.position = Vector3(0, 4, -27)
	rim.light_color = Color(0.7, 0.35, 1.0)
	rim.light_energy = 2.5
	rim.omni_range = 22.0
	add_child(rim)
	_rim = rim

	camera = Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = 34.0
	camera.position = Vector3(0, 15.5, 13.5)
	add_child(camera)
	camera.look_at(Vector3(0, 0, -8.5), Vector3.UP)
	_cam_base = camera.transform
	camera.current = true

	# Stationsdeck
	var deck_mesh := PlaneMesh.new()
	deck_mesh.size = Vector2(DECK_HALF_W * 2.0, 46.0)
	var deck_mat := ShaderMaterial.new()
	deck_mat.shader = preload("res://shaders/deck_mock.gdshader")
	# Zaun liegt bei z = 0; das Deck reicht von z = +9 bis z = -37.
	deck_mat.set_shader_parameter("fence_v", (FENCE_Z - (-37.0)) / 46.0)
	var deck := Fx.inst(deck_mesh, deck_mat)
	deck.position = Vector3(0, 0, -14.0)
	add_child(deck)
	var under := Fx.box(Vector3(DECK_HALF_W * 2.0 + 0.4, 0.8, 46.0), Fx.mat(Color(0.1, 0.11, 0.16), 0.0, 0.6, 0.4))
	under.position = Vector3(0, -0.42, -14.0)
	add_child(under)

	# Geländer mit Leuchtstreifen
	for side in [-1.0, 1.0]:
		var rail := Fx.box(Vector3(0.3, 0.45, 46.0), Fx.mat(Color(0.22, 0.24, 0.3), 0.0, 0.7, 0.3))
		rail.position = Vector3(side * (DECK_HALF_W + 0.1), 0.22, -14.0)
		add_child(rail)
		var strip := Fx.box(Vector3(0.08, 0.06, 46.0), Fx.mat(Color(0.2, 0.85, 1.0), 2.2))
		strip.position = Vector3(side * (DECK_HALF_W + 0.1), 0.47, -14.0)
		add_child(strip)
		for k in 9:
			var post := Fx.box(Vector3(0.32, 0.9, 0.32), Fx.mat(Color(0.18, 0.2, 0.26), 0.0, 0.7, 0.3))
			post.position = Vector3(side * (DECK_HALF_W + 0.1), 0.45, 6.0 - k * 5.0)
			add_child(post)
			var light := Fx.sphere(0.1, Fx.mat(Color(1.0, 0.65, 0.2), 3.0), 8, 4)
			light.position = Vector3(side * (DECK_HALF_W + 0.1), 0.95, 6.0 - k * 5.0)
			add_child(light)

	# Energiezaun
	for k in 8:
		var x := -DECK_HALF_W + 0.25 + k * (DECK_HALF_W * 2.0 - 0.5) / 7.0
		var post := Fx.box(Vector3(0.22, 1.3, 0.22), Fx.mat(Color(0.28, 0.3, 0.36), 0.0, 0.8, 0.3))
		post.position = Vector3(x, 0.65, FENCE_Z)
		post.visible = false   # die Mauer zeichnet die Kampfanzeige (Mockup)
		add_child(post)
		var cap := Fx.sphere(0.13, Fx.mat(Color(0.2, 0.85, 1.0), 3.0), 8, 4)
		cap.position = Vector3(x, 1.36, FENCE_Z)
		cap.visible = false
		add_child(cap)
	var fence_quad := QuadMesh.new()
	fence_quad.size = Vector2(DECK_HALF_W * 2.0 - 0.4, 1.25)
	_fence_mat = ShaderMaterial.new()
	_fence_mat.shader = preload("res://shaders/energy_fence.gdshader")
	var field_inst := Fx.inst(fence_quad, _fence_mat)
	field_inst.position = Vector3(0, 0.66, FENCE_Z)
	add_child(field_inst)

	# Wurmloch am Ende des Decks
	var hole := QuadMesh.new()
	hole.size = Vector2(13, 13)
	_wormhole_mat = ShaderMaterial.new()
	_wormhole_mat.shader = preload("res://shaders/wormhole.gdshader")
	var hole_inst := Fx.inst(hole, _wormhole_mat)
	hole_inst.position = Vector3(0, 3.6, -34.0)
	add_child(hole_inst)
	_wormhole_ring = Node3D.new()
	_wormhole_ring.position = Vector3(0, 3.6, -33.6)
	_wormhole_ring.visible = false   # im Mockup nur der Wirbel, ohne Rahmen
	add_child(_wormhole_ring)
	var ring := Fx.torus(5.0, 5.5, Fx.mat(Color(0.35, 0.3, 0.45), 0.0, 0.8, 0.3))
	ring.rotation.x = PI * 0.5
	_wormhole_ring.add_child(ring)
	for k in 6:
		var a := k * TAU / 6.0
		var node := Fx.box(Vector3(0.7, 0.7, 0.7), Fx.mat(Color(0.75, 0.4, 1.0), 2.5))
		node.position = Vector3(cos(a) * 5.25, sin(a) * 5.25, 0)
		_wormhole_ring.add_child(node)

	# Stationsaufbauten neben dem Deck, nahe bei den Helden
	var props := [
		[Vector3(-6.2, 0.6, 3.0), Vector3(1.4, 1.2, 1.4), Color(0.85, 0.55, 0.15)],
		[Vector3(-6.0, 1.6, 3.2), Vector3(1.0, 0.8, 1.0), Color(0.75, 0.75, 0.8)],
		[Vector3(6.3, 0.9, 2.0), Vector3(1.2, 1.8, 2.4), Color(0.3, 0.35, 0.45)],
		[Vector3(6.1, 0.5, -3.5), Vector3(1.0, 1.0, 1.0), Color(0.85, 0.55, 0.15)],
	]
	for p in props:
		var crate := Fx.box(p[1], Fx.mat(p[2], 0.0, 0.4, 0.5))
		crate.position = p[0]
		crate.visible = false   # im Mockup stehen keine Kisten neben der Brücke
		add_child(crate)
	var mast := Fx.cylinder(0.08, 0.12, 4.0, Fx.mat(Color(0.5, 0.52, 0.58), 0.0, 0.8, 0.3))
	mast.position = Vector3(6.3, 3.6, 2.0)
	mast.visible = false
	add_child(mast)
	var beacon := Fx.sphere(0.2, Fx.mat(Color(1.0, 0.2, 0.2), 4.0), 8, 4)
	beacon.position = Vector3(6.3, 5.7, 2.0)
	beacon.visible = false
	add_child(beacon)

	# Felsbrocken (Modelle aus dem Weltraum-Paket, grau-violett wie im Mockup)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for k in 12:
		var side := -1.0 if k % 2 == 0 else 1.0
		var rock := _station_model("Rock_%d" % (k % 4 + 1), rng.randf_range(0.25, 0.6))
		rock.position = Vector3(side * rng.randf_range(8.0, 15.0), rng.randf_range(-5.0, 3.0), rng.randf_range(-36.0, 4.0))
		rock.rotation = Vector3(rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU)
		_tint_rock(rock)
		add_child(rock)
		_asteroids.append(rock)
	_stations()
	# Planeten wie im Mockup: großer Lava-Planet links, Eisplanet mit Ring rechts oben
	var lava := _noise_tex(3, 0.012, PackedColorArray([Color(0.35, 0.08, 0.06), Color(0.85, 0.35, 0.15), Color(1.0, 0.75, 0.45), Color(0.6, 0.2, 0.12)]), PackedFloat32Array([0.0, 0.4, 0.6, 1.0]))
	_planet(Vector3(-27.0, -6.0, -40.0), 17.0, lava, Color(1.0, 0.55, 0.35))
	var ice := _noise_tex(9, 0.018, PackedColorArray([Color(0.1, 0.25, 0.6), Color(0.3, 0.6, 0.95), Color(0.85, 0.95, 1.0), Color(0.2, 0.45, 0.85)]), PackedFloat32Array([0.0, 0.45, 0.62, 1.0]))
	var p2 := _planet(Vector3(19.0, 16.0, -62.0), 5.0, ice, Color(0.5, 0.8, 1.0))
	var pring := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(22, 22)
	pring.mesh = q
	var rm := ShaderMaterial.new()
	rm.shader = preload("res://shaders/planet_ring.gdshader")
	pring.material_override = rm
	pring.rotation_degrees = Vector3(14, 0, -18)
	p2.add_child(pring)
	# Alles bis hierher (außer Licht, Kamera, Umgebung und Energiezaun) ist Deko der 3D-Station
	for c in get_children():
		if c is Node3D and not (c is Camera3D or c is Light3D or c is WorldEnvironment) and c != field_inst:
			_decor.append(c)
	# Schattenfänger: unsichtbarer Boden, der nur die Schatten der Figuren auf die gemalte Brücke legt
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(16.0, 80.0)
	var fm := StandardMaterial3D.new()
	fm.shadow_to_opacity = true
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.albedo_color = Color(0.05, 0.03, 0.12, 0.55)
	_shadow_floor = Fx.inst(floor_mesh, fm)
	_shadow_floor.position = Vector3(0, 0.01, -30.0)
	_shadow_floor.visible = false
	add_child(_shadow_floor)


## Schwebende Felsinseln mit Stationsteilen neben der Brücke (wie im Mockup „Kampf“):
## links Basis mit Radar, Kuppel und Solarfeld, rechts Wohnmodule mit Antenne und Solarpanels,
## weiter hinten zwei kleine Inseln. Teile: [Modell, Lage auf der Insel, Größe, Drehung]
const ISLANDS := [
	[Vector3(-7.4, -0.6, -11.5), 35.0, 0.36, [["Base_Large", Vector3(-1, 0, -0.5), 0.6, 0.0], ["GeodesicDome", Vector3(2.6, 0, 1.6), 0.42, 0.0], ["SolarPanel_Structure", Vector3(-1.2, 0, 3.4), 0.5, 30.0], ["Roof_Radar", Vector3(-1, 2.95, -0.5), 0.55, 40.0]]],
	[Vector3(8.4, -0.8, -16.0), -30.0, 0.4, [["Building_L", Vector3(-1.5, 0, -0.5), 0.5, 0.0], ["House_Cylinder", Vector3(2.2, 0, 1.8), 0.6, 0.0], ["SolarPanel_Ground", Vector3(0.0, 0, 3.4), 0.6, 15.0], ["Roof_Antenna", Vector3(-1.5, 2.15, -0.5), 0.6, 0.0]]],
	[Vector3(-8.0, 2.0, -28.0), 60.0, 0.26, [["GeodesicDome", Vector3(0, 0, 0), 0.45, 0.0]]],
	[Vector3(8.0, 2.8, -30.0), -50.0, 0.26, [["SolarPanel_Structure", Vector3(0, 0, 0), 0.6, 0.0]]],
]
const ROCK_TINT := Color(0.4, 0.38, 0.52)
var _islands: Array[Node3D] = []


func _stations() -> void:
	for k in ISLANDS.size():
		var d: Array = ISLANDS[k]
		var o := Node3D.new()
		o.position = d[0]
		o.rotation_degrees.y = d[1]
		o.scale = Vector3.ONE * float(d[2])
		o.set_meta("base_y", float(d[0].y))
		o.set_meta("phase", k * 1.7)
		add_child(o)
		var rock := _station_model("Rock_Large_1", 1.25)
		rock.position = Vector3(0, -0.4, 0)
		rock.rotation_degrees = Vector3(180, 0, 0)
		_tint_rock(rock)
		o.add_child(rock)
		for pt in d[3]:
			var m := _station_model(pt[0], pt[2])
			m.position = pt[1]
			m.rotation_degrees.y = pt[3]
			o.add_child(m)
		_islands.append(o)


func _station_model(file: String, sc: float) -> Node3D:
	var n: Node3D = (load("res://models/station/%s.gltf" % file) as PackedScene).instantiate()
	n.scale = Vector3.ONE * sc
	return n


## Felsen ohne Wüstenfarbe: einfarbig grau-violett
func _tint_rock(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var m := StandardMaterial3D.new()
		m.albedo_color = ROCK_TINT
		m.roughness = 1.0
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, m)
	for c in n.get_children():
		_tint_rock(c)


## Rauschtextur für Planetenoberflächen
func _noise_tex(seed: int, freq: float, cols: PackedColorArray, offs: PackedFloat32Array) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.seed = seed
	n.frequency = freq
	n.fractal_octaves = 5
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 256
	t.seamless = true
	t.noise = n
	var g := Gradient.new()
	g.offsets = offs
	g.colors = cols
	t.color_ramp = g
	return t


## Planet mit Oberfläche und leuchtender Atmosphäre
func _planet(pos: Vector3, r: float, tex: Texture2D, atmo: Color) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 48
	sm.rings = 24
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.roughness = 0.85
	mi.material_override = m
	root.add_child(mi)
	var at := MeshInstance3D.new()
	var s2 := SphereMesh.new()
	s2.radius = r * 1.06
	s2.height = r * 2.12
	s2.radial_segments = 48
	s2.rings = 24
	at.mesh = s2
	var am := ShaderMaterial.new()
	am.shader = preload("res://shaders/atmosphere.gdshader")
	am.set_shader_parameter("col", atmo)
	at.material_override = am
	root.add_child(at)
	return root
