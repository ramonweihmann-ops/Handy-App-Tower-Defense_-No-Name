class_name SpaceBattle
extends Control
## Ein Lauf der Weltraumschlacht auf dem Bildschirm: verbindet Ablauf (SpaceSim), Spielfeld (SpaceField), Anzeige
## (SpaceHud), Kartenfenster, Pause und Ergebnis. main.gd öffnet und schließt ihn (left).

## Der Lauf ist vorbei; view = wohin im Menü ("start", "wahl" oder "liga")
signal left(view: String)

## Ab diesem Weg (Mockup-Punkte) lenkt der Finger, ab FULL läuft der Held mit vollem Tempo
const DEAD := 6.0
const FULL := 40.0
## Längster Rechenschritt der Simulation (so misst auch das Balance-Labor)
const STEP := 1.0 / 30.0

var hero := "dusty"
var tier := "mittel"
var mix := Reroll.new()
var sim: SpaceSim
var field: SpaceField
var hud: SpaceHud
var window: Control
var halt := false
var result := {}
## Tempo wie im Abenteuer: ×2 hat jeder, ×3 nur mit dem Shop-Angebot „3× Tempo“
var tempo := 1
var _finger := -1
var _base := Vector2.ZERO
var _keys := Vector2.ZERO
var _end_t := -1.0
var _slow := 0.0


func _init(hero_: String, tier_: String, arena := "", seed_ := 0, boss := "") -> void:
	hero = hero_
	tier = tier_
	sim = SpaceSim.new(hero, tier, arena if arena != "" else SpaceData.ARENAS[0], seed_)
	if boss != "":
		sim.boss_id = boss
	sim.owned = SpaceData.HERO_ORDER.filter(Save.space_hero)
	sim.open_with_mobs()
	sim.cards_due.connect(_cards)
	sim.hero_due.connect(_join)
	sim.boss_came.connect(func() -> void: hud.announce(L.t("%s kommt!") % L.t(sim.boss_call())))
	sim.ended.connect(_ended)
	sim.sound.connect(func(n: String) -> void: Sfx.play(n))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	field = SpaceField.new(false, int(Save.data.get("perf_level", 0)) > 0)
	add_child(field)
	field.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.show_sim(sim)
	hud = SpaceHud.new(sim)
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	var dt := minf(delta, 0.05)
	field.top = hud.off.y
	if not halt:
		sim.steer = _keys if _finger < 0 else hud.pull
		var secs := dt * tempo
		var n := maxi(1, ceili(secs / STEP - 0.05))
		for i in n:
			sim.step(secs / n)
			if halt:   # Kartenwahl oder neuer Held: der Rest des Bildes wartet
				break
		field.frame(secs)
		_watch(delta)
	if _end_t >= 0.0:
		_end_t -= delta
		if _end_t < 0.0:
			_show_result()


## Kommt das Gerät dauerhaft nicht mit, werden die Figuren ohne Kantenglättung gezeichnet
func _watch(delta: float) -> void:
	_slow = clampf(_slow + (delta - 0.028) * 1.0, 0.0, 1.0)
	if _slow >= 0.6 and field.figures.view.msaa_3d != Viewport.MSAA_DISABLED:
		field.figures.view.msaa_3d = Viewport.MSAA_DISABLED


# --- Lenken -------------------------------------------------------------------------------------

func _input(e: InputEvent) -> void:
	if halt or window:
		return
	if e is InputEventScreenTouch:
		_touch(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag:
		_drag(e.index, e.position)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		_touch(0, e.position, e.pressed)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION:
		_drag(0, e.position)
	elif e is InputEventKey and not e.echo:
		_keys = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if _keys != Vector2.ZERO:
			hud.hint = false


func _touch(i: int, p: Vector2, pressed: bool) -> void:
	if not pressed:
		if i == _finger:
			_let_go()
		return
	var what: Variant = hud.at(p)
	if what is String and what == "tempo":
		tempo = tempo % (3 if Save.dev_tools or Save.tempo3_active() else 2) + 1
		hud.tempo = tempo
		Sfx.play("ping")
	elif what is String:
		pause()
	elif what is SpaceSim.Pal:
		if sim.use_ult(what):
			Sfx.play("levelup")
	elif _finger < 0:
		# Der Lenkkreis bleibt, wo der Finger aufgesetzt hat (Wunsch 24.12.2026); neue Stelle nur mit neuem Aufsetzen
		_finger = i
		_base = p
		hud.stick = p
		hud.pull = Vector2.ZERO
		hud.hint = false


func _drag(i: int, p: Vector2) -> void:
	if i != _finger:
		return
	var way: Vector2 = (p - _base) / hud.s
	var far := way.length()
	hud.pull = way / far * minf(1.0, far / FULL) if far >= DEAD else Vector2.ZERO


func _let_go() -> void:
	_finger = -1
	_keys = Vector2.ZERO
	hud.stick = Vector2.INF
	hud.pull = Vector2.ZERO


# --- Fenster ------------------------------------------------------------------------------------

func _open(w: Control) -> void:
	halt = true
	_let_go()
	window = w
	add_child(w)


func _close() -> void:
	if window:
		window.queue_free()
	window = null
	halt = false


func _cards() -> void:
	var l := sim.roll_cards()
	if l.is_empty():
		return
	Sfx.play("levelup")
	var w := SpaceCards.new(l, L.t("STUFE %d ERREICHT!") % sim.level, "Wähle eine Karte")
	w.picked.connect(func(c: Dictionary) -> void:
		sim.take_card(c)
		Sfx.play("ping")
		_close())
	# Neu mischen: einmal je Lauf frei, ohne Videos, weil die Kometen-Liga zählt
	w.mix = mix
	w.reroll.connect(func() -> void: w.deal_new(sim.roll_cards(w.cards)))
	_open(w)


func _join() -> void:
	Sfx.play("levelup")
	var w := SpaceCards.new(sim.join_options().map(func(id: String) -> Dictionary: return {"join": id}),
		L.t("%s GESCHAFFT!") % MpData.time_text(sim.join_time()), "Hol dir Verstärkung")
	w.picked.connect(func(c: Dictionary) -> void:
		sim.join(str(c["join"]))
		Sfx.play("ping")
		_close())
	_open(w)


func pause() -> void:
	if halt or window or sim.over:
		return
	var w := PauseWindow.new({"mode": "space", "secs": sim.t, "tier": tier, "step": sim.level})
	w.chosen.connect(func(what: String) -> void:
		_close()
		if what == "aufgeben":
			_end_t = -1.0
			sim.give_up())
	_open(w)


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT] and hud:
		pause()


## Prüfbilder (--menushot=…,raum:<was>): der Lauf spielt sich bis zur gewünschten Sekunde selbst
func demo_state(what: String, secs: float) -> void:
	sim.auto = true
	sim.demo = secs < SpaceData.END
	if what in ["karten", "held", "sieg", "niederlage", "pause"]:
		secs = 125.0 if what == "held" else 95.0
	while sim.t < secs and not sim.over:
		if sim.demo and sim._joined < SpaceData.JOIN.size() and sim.t >= float(SpaceData.JOIN[sim._joined]):
			sim._joined += 1
			sim.join(sim.join_options()[0])
		sim.step(1.0 / 30.0)
	hud.hint = false
	field.frame(1.0 / 60.0)
	match what:
		"karten":
			_cards()
		"held":
			sim.team.resize(1)
			sim._joined = 1
			_join()
		"pause":
			pause()
		"sieg", "niederlage":
			sim.won = what == "sieg"
			sim.over = true
			sim.t = 281.0 if sim.won else 197.0
			_show_result()


func _ended(won: bool) -> void:
	_end_t = 1.4 if won else 0.8
	_let_go()
	hud.hint = false


func _show_result() -> void:
	result = Save.space_record(tier, sim.t, sim.won)
	result.merge({"won": sim.won, "secs": sim.t, "kills": sim.kills, "level": sim.level, "boss": sim.boss_call(),
		"boss_seen": sim.boss != null, "team": sim.team.map(func(h: SpaceSim.Pal) -> String: return h.id)})
	Sfx.play("win" if sim.won else "lose", 0.0)
	var r := SpaceResult.new(result)
	r.done.connect(func(view: String) -> void: left.emit(view))
	_open(r)
	hud.visible = false
