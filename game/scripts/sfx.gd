extends Node
## Töne und Musik (Autoload „Sfx“). Klänge aus Vorlage_Raw/Toene_v1, aufbereitet mit
## tools/toene_einbauen.py (spring stammt noch aus scripts/make_sounds.py).
## Ein kleiner Pool von Spielern; gleiche Töne werden gedrosselt, damit Salven bei x2/x3
## nicht zu einem Rauschen werden und das Handy nicht überlastet.

const SOUNDS := ["shot", "shot_light", "shot_heavy", "launch", "boom", "zap", "frost", "flame",
	"pop", "clack", "ding", "spring", "click", "whoosh", "levelup", "win", "reward", "lose", "bark",
	"shot_tesla", "shot_beam", "shot_gravity", "shot_petal", "shot_chain", "ping", "flip"]
## Mindestabstand in Sekunden zwischen zwei gleichen Tönen.
const GAP := {"shot": 0.07, "shot_light": 0.06, "shot_heavy": 0.12, "launch": 0.15, "boom": 0.09,
	"zap": 0.1, "frost": 0.12, "flame": 0.18, "pop": 0.05, "clack": 0.04, "ding": 0.06,
	"spring": 0.2, "click": 0.03, "reward": 0.3, "whoosh": 0.1, "bark": 0.09, "shot_tesla": 0.1,
	"shot_beam": 0.1, "shot_gravity": 0.12, "shot_petal": 0.12, "shot_chain": 0.1, "flip": 0.04}
## Lautstärke je Ton in dB.
const VOLUME := {"shot": -14.0, "shot_light": -15.0, "shot_heavy": -11.0, "launch": -10.0,
	"boom": -9.0, "zap": -13.0, "frost": -13.0, "flame": -15.0, "pop": -12.0, "clack": -20.0,
	"ding": -14.0, "spring": -9.0, "click": -10.0, "whoosh": -9.0, "levelup": -6.0, "win": -5.0,
	"reward": -8.0, "lose": -5.0, "bark": -11.0, "shot_tesla": -13.0, "shot_beam": -13.0,
	"shot_gravity": -12.0, "shot_petal": -12.0, "shot_chain": -12.0, "ping": -13.0, "flip": -11.0}
const POOL := 10
## Belohnungs- und Fanfarentöne klingen immer gleich (keine gestreute Tonhöhe, Wunsch 15.12.2026: beim
## schnellen Antippen klang „levelup“ mal tiefer). Ein neuer Ton desselben Namens beendet den vorigen,
## statt sich darüberzulegen: gestapelte Fanfaren klingen dumpf.
const STEADY := ["reward", "levelup", "ding", "win", "lose", "ping"]
## Längere Melodien: senken die Musik kurz ab und zählen nicht zu den Kampftönen.
const MELODIES := ["win", "lose", "reward"]
## Zwei Musiktitel: ruhig im Menü (auch Ergebnis-Bildschirm), treibend im Kampf.
const MUSIC := {"menu": "res://audio/music_menu.ogg", "battle": "res://audio/music_battle.ogg"}
const MUSIC_DB := -16.0
## Überblenden beim Wechsel Menü/Kampf und am Ende eines Titels (nahtlose Schleife).
const MUSIC_FADE := 1.5
const LOOP_FADE := 4.0
## Während Sieg-, Niederlagen- oder Belohnungs-Melodie wird die Musik so viel leiser (dB) und so lange.
const DUCK_DB := -9.0
const DUCK_TIME := 2.4

var _streams := {}
var _last := {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music_streams := {}
var _mus: Array[AudioStreamPlayer] = []   # zwei Spieler zum Überblenden
var _active := 0
var _track := "menu"
var _fades := {}                          # Spieler -> laufendes Überblenden
var _bus := 0
var _duck_tween: Tween
var _time := 0.0
## Während des automatischen Tests stumm, damit nichts Zeit kostet.
var muted := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in SOUNDS:
		var path := "res://audio/%s.wav" % n
		if ResourceLoader.exists(path):
			_streams[n] = load(path)
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	# Eigene Spur für die Musik, damit sie bei Sieg/Niederlage als Ganzes leiser werden kann
	_bus = AudioServer.bus_count
	AudioServer.add_bus(_bus)
	AudioServer.set_bus_name(_bus, "Musik")
	AudioServer.set_bus_send(_bus, "Master")
	for k in MUSIC:
		if ResourceLoader.exists(MUSIC[k]):
			var st: AudioStream = load(MUSIC[k])
			if st is AudioStreamOggVorbis:
				(st as AudioStreamOggVorbis).loop = false   # Schleife über Überblenden
			_music_streams[k] = st
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.bus = "Musik"
		m.volume_db = MUSIC_DB
		add_child(m)
		_mus.append(m)
	# Jeder Knopf im Spiel klickt beim Antippen, ohne dass jede Stelle daran denken muss
	get_tree().node_added.connect(func(n: Node) -> void:
		if n is BaseButton:
			(n as BaseButton).pressed.connect(func() -> void: play("click", 0.06)))


## Beim Beenden alles anhalten und freigeben, sonst hält der Audioserver die Klänge fest.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		for p in _players:
			p.stop()
			p.stream = null
		for m in _mus:
			m.stop()
			m.stream = null
		_streams.clear()
		_music_streams.clear()


func _process(delta: float) -> void:
	_time += delta
	# Überblenden in echter Zeit, auch bei Tempo x2/x3
	_update_music(delta / maxf(0.01, Engine.time_scale))


## Ohne Fenster (automatische Tests) gibt es nichts zu hören.
func _silent() -> bool:
	return muted or DisplayServer.get_name() == "headless"


func sound_on() -> bool:
	return not _silent() and bool(Save.data.get("sound", true))


## Menütöne (Einstellungen): Knopf-Klick überall und alle Töne außerhalb des Kampfs (Shop, Basis,
## Bildwechsel). Sieg/Niederlage nach dem Kampf zählen nicht dazu: sie erklingen, bevor main.gd auf
## die Menümusik wechselt.
func menu_sound_on() -> bool:
	return bool(Save.data.get("menu_sound", true))


func is_menu_sound(name: String) -> bool:
	return name == "click" or _track == "menu"


## Kampftöne (Einstellungen): alles im Kampf außer Knopf-Klick, Sieg-/Niederlagen- und Belohnungs-Melodie,
## also Schüsse, Treffer, Explosionen und Wellenstart. Die Kampfmusik hat ihren eigenen Schalter.
func battle_sound_on() -> bool:
	return bool(Save.data.get("battle_sound", true))


func is_battle_sound(name: String) -> bool:
	return not is_menu_sound(name) and not name in MELODIES


func music_on() -> bool:
	return not _silent() and bool(Save.data.get("music", true))


## Spielt einen kurzen Ton; pitch_var streut die Tonhöhe leicht, damit es lebendig klingt (nicht bei STEADY).
func play(name: String, pitch_var: float = 0.08, volume: float = 0.0) -> void:
	if not sound_on() or not _streams.has(name):
		return
	if not menu_sound_on() and is_menu_sound(name):
		return
	if not battle_sound_on() and is_battle_sound(name):
		return
	var gap: float = GAP.get(name, 0.0)
	if _time - float(_last.get(name, -10.0)) < gap:
		return
	_last[name] = _time
	var p := _players[_next]
	_next = (_next + 1) % POOL
	var steady := name in STEADY
	if steady:
		for q in _players:
			if q.playing and q.stream == _streams[name]:
				q.stop()
	p.stream = _streams[name]
	p.volume_db = float(VOLUME.get(name, -10.0)) + volume
	p.pitch_scale = pitch_for(name, pitch_var)
	p.play()
	if name in MELODIES:
		_duck()


## Tonhöhe eines Tons: Belohnungen und Fanfaren (STEADY) immer 1.0, alles andere leicht gestreut.
func pitch_for(name: String, pitch_var: float) -> float:
	if name in STEADY:
		return 1.0
	return 1.0 + Fx.vis_rng.randf_range(-pitch_var, pitch_var)


## Welcher Titel laufen soll: "menu" oder "battle". Wechselt mit weichem Überblenden.
func set_track(track: String) -> void:
	if track == _track or not MUSIC.has(track):
		return
	_track = track
	if _mus[_active].playing:
		_crossfade(MUSIC_FADE)


func start_music() -> void:
	if music_on() and _music_streams.has(_track) and not _mus[_active].playing:
		_start_on(_active, 0.6)


func stop_music() -> void:
	for m in _mus:
		m.stop()
	_fades.clear()


func music_playing() -> bool:
	return _mus.size() == 2 and (_mus[0].playing or _mus[1].playing)


func current_track() -> String:
	return _track


## Startet den gewünschten Titel auf Spieler i von vorn und blendet ihn ein.
func _start_on(i: int, fade: float) -> void:
	var m := _mus[i]
	m.stream = _music_streams.get(_track)
	if m.stream == null:
		return
	m.volume_db = -60.0
	m.play()
	_fades[m] = {"from": 0.0, "to": 1.0, "t": 0.0, "len": fade}


## Blendet den laufenden Titel aus und den gewünschten (von vorn) auf dem anderen Spieler ein.
func _crossfade(fade: float) -> void:
	var old := _mus[_active]
	_fades[old] = {"from": db_to_linear(old.volume_db - MUSIC_DB), "to": 0.0, "t": 0.0, "len": fade}
	_active = 1 - _active
	_start_on(_active, fade)


func _update_music(delta: float) -> void:
	if _mus.size() < 2:
		return
	for m in _fades.keys():
		var f: Dictionary = _fades[m]
		f["t"] = float(f["t"]) + delta
		var k := clampf(float(f["t"]) / maxf(0.01, float(f["len"])), 0.0, 1.0)
		var lin := lerpf(float(f["from"]), float(f["to"]), k)
		m.volume_db = MUSIC_DB + linear_to_db(maxf(lin, 0.001))
		if k >= 1.0:
			_fades.erase(m)
			if float(f["to"]) <= 0.0:
				m.stop()
	# Kurz vor dem Ende eines Titels von vorn darüberblenden: keine Pause, kein harter Schnitt
	var cur := _mus[_active]
	if cur.playing and cur.stream and not _fades.has(cur):
		if cur.stream.get_length() - cur.get_playback_position() < LOOP_FADE:
			_crossfade(LOOP_FADE)


## Musik kurz leiser, solange eine der Melodien (MELODIES) spielt.
func _duck() -> void:
	if _duck_tween:
		_duck_tween.kill()
	AudioServer.set_bus_volume_db(_bus, DUCK_DB)
	_duck_tween = create_tween().set_ignore_time_scale(true)
	_duck_tween.tween_interval(DUCK_TIME)
	_duck_tween.tween_method(func(v: float) -> void: AudioServer.set_bus_volume_db(_bus, v),
		DUCK_DB, 0.0, 1.2)


func set_sound(on: bool) -> void:
	Save.data["sound"] = on
	Save.save_game()


func set_battle_sound(on: bool) -> void:
	Save.data["battle_sound"] = on
	Save.save_game()


func set_menu_sound(on: bool) -> void:
	Save.data["menu_sound"] = on
	Save.save_game()


func set_music(on: bool) -> void:
	Save.data["music"] = on
	Save.save_game()
	if on:
		start_music()
	else:
		stop_music()
