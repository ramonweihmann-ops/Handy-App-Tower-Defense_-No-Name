extends Node
## Prüft Töne und Musik (Autoload Sfx):
##   godot --headless --path game -- --musikcheck
## 1. Jeder Ton aus Sfx.SOUNDS und jeder Schusston der Helden (Hero.SHOT_SOUND) ist geladen.
## 2. Beide Musiktitel sind da; Wechsel Menü -> Kampf -> Menü blendet über und lässt am Ende
##    genau einen Spieler mit dem richtigen Titel laufen.
## 3. Kurz vor dem Ende eines Titels beginnt er von vorn (nahtlose Schleife).
## 4. Sieg/Niederlage macht die Musik kurz leiser, danach wieder normal.
## 5. Belohnungs- und Fanfarentöne (Sfx.STEADY) haben keine gestreute Tonhöhe.
## 6. Menütöne: Klick zählt immer dazu, sonst alles außerhalb des Kampfs. Kampftöne: Schüsse und Treffer im
##    Kampf, nicht Klick und nicht Sieg/Niederlage. Beide Schalter werden gespeichert.
## Den Titel wählt main.gd nach seinem Zustand; die Prüfung setzt den Zustand wie im Spiel.
## Ohne Fenster ist Sfx stumm; das Starten der Musik ruft die Prüfung deshalb direkt auf.
## Ausgabe „MUSIKCHECK ok“ oder „MUSIKCHECK FEHLER …“.

var failed := false
var main: Node


func _ready() -> void:
	_run()


func _fail(msg: String) -> void:
	failed = true
	print("MUSIKCHECK FEHLER: ", msg)


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func _playing() -> Array:
	var out := []
	for m in Sfx._mus:
		if m.playing:
			out.append(m)
	return out


func _run() -> void:
	for n in Sfx.SOUNDS:
		if not Sfx._streams.has(n):
			_fail("Ton fehlt: " + n)
	for fam in Hero.SHOT_SOUND:
		if not Sfx._streams.has(Hero.SHOT_SOUND[fam]):
			_fail("Schusston fehlt für " + fam)
	# Belohnungs- und Fanfarentöne klingen immer gleich hoch (Wunsch 15.12.2026), Schüsse dürfen streuen
	for n in Sfx.STEADY:
		for i in 20:
			if Sfx.pitch_for(n, 0.08) != 1.0:
				_fail("Tonhöhe von %s streut" % n)
				break
	var spread := false
	for i in 20:
		spread = spread or Sfx.pitch_for("shot", 0.08) != 1.0
	if not spread:
		_fail("Schüsse streuen nicht mehr")
	for t in ["menu", "battle"]:
		if not Sfx._music_streams.has(t):
			_fail("Musik fehlt: " + t)
	if failed:
		_end()
		return
	while main.state != "menu":   # Laden abwarten
		await _wait(0.2)
	Sfx.stop_music()
	Sfx._track = "menu"
	Sfx._start_on(Sfx._active, 0.1)
	await _wait(0.3)
	if _playing().size() != 1 or Sfx._mus[Sfx._active].stream != Sfx._music_streams["menu"]:
		_fail("Menümusik startet nicht")
	main.state = "battle"
	await _wait(0.4)
	if _playing().size() != 2:
		_fail("beim Wechsel laufen nicht beide Titel zum Überblenden")
	await _wait(Sfx.MUSIC_FADE + 0.3)
	var p := _playing()
	if p.size() != 1 or p[0].stream != Sfx._music_streams["battle"]:
		_fail("nach dem Überblenden läuft nicht nur die Kampfmusik")
	elif absf(p[0].volume_db - Sfx.MUSIC_DB) > 0.5:
		_fail("Kampfmusik nicht auf voller Lautstärke: %.1f dB" % p[0].volume_db)
	# Schleife: ans Ende springen, der Titel muss von vorn darüber einsetzen
	var cur: AudioStreamPlayer = Sfx._mus[Sfx._active]
	cur.seek(cur.stream.get_length() - Sfx.LOOP_FADE - 0.5)
	await _wait(1.0)
	var fresh: AudioStreamPlayer = Sfx._mus[Sfx._active]
	if fresh == cur or not fresh.playing or fresh.stream != Sfx._music_streams["battle"] \
			or fresh.get_playback_position() > 1.5:
		_fail("Titel beginnt am Ende nicht von vorn")
	main.state = "result"   # Ergebnis-Bildschirm: schon wieder Menümusik
	await _wait(Sfx.LOOP_FADE + 0.5)
	p = _playing()
	if p.size() != 1 or p[0].stream != Sfx._music_streams["menu"]:
		_fail("zurück im Menü läuft nicht nur die Menümusik")
	# Menütöne
	var keep: bool = Sfx.menu_sound_on()
	var no_write: bool = Save.no_write
	Save.no_write = true
	Sfx.set_menu_sound(false)
	if Sfx.menu_sound_on():
		_fail("Schalter Menütöne bleibt nicht aus")
	if not Sfx.is_menu_sound("click") or not Sfx.is_menu_sound("ding"):
		_fail("Klick und Shop-Ton zählen im Menü nicht zu den Menütönen")
	Sfx.set_track("battle")
	if Sfx.is_menu_sound("shot") or not Sfx.is_menu_sound("click"):
		_fail("im Kampf werden Schüsse als Menütöne behandelt")
	if not Sfx.is_battle_sound("shot") or not Sfx.is_battle_sound("pop") or Sfx.is_battle_sound("click") \
			or Sfx.is_battle_sound("win"):
		_fail("Kampftöne falsch abgegrenzt")
	var keep_b: bool = Sfx.battle_sound_on()
	Sfx.set_battle_sound(false)
	if Sfx.battle_sound_on():
		_fail("Schalter Kampftöne bleibt nicht aus")
	Sfx.set_battle_sound(keep_b)
	Sfx.set_track("menu")
	if Sfx.is_battle_sound("ding"):
		_fail("Shop-Ton zählt zu den Kampftönen")
	Sfx.set_menu_sound(keep)
	Save.no_write = no_write
	Sfx._duck()
	if absf(AudioServer.get_bus_volume_db(Sfx._bus) - Sfx.DUCK_DB) > 0.1:
		_fail("Musik wird bei Sieg/Niederlage nicht leiser")
	await _wait(Sfx.DUCK_TIME + 1.5)
	if absf(AudioServer.get_bus_volume_db(Sfx._bus)) > 0.1:
		_fail("Musik kommt nach Sieg/Niederlage nicht zurück")
	_end()


func _end() -> void:
	Sfx.stop_music()
	main.state = "menu"
	await _wait(0.3)   # dem Audioserver Zeit geben, die angehaltenen Titel freizugeben
	for m in Sfx._mus:
		m.stream = null
	await _wait(0.1)
	print("MUSIKCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)
