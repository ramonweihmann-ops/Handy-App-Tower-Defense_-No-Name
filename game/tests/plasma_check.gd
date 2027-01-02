extends Node
## Prüft die Plasma-Anzeige im Kampf (PlasmaView, vom Nutzer am 22.12.2026 freigegeben):
##   godot --headless --fixed-fps 60 --path game -- --plasmacheck
## Schildtext (+, −, MAX), MAX ohne Flackern, ohne Gegner kein Verbrauch, und die Abstände: Das Schild steht frei zwischen
## Magazinleisten und Kabel, das Kabel hält Abstand zum Ladering der Booster und zum Energiekern, auch beim Schwingen.
## Dazu der Kopfbereich (freigegeben 02.01.2027): Teile überlappen sich nicht, Schadenszahlen zählen je Monster hoch, das
## gewählte Tempo gilt im nächsten Kampf weiter (×3 nur, solange der Spieler es hat).
## Ausgabe „PLASMACHECK ok“ oder „PLASMACHECK FEHLER …“.

const LEISTEN_UNTEN := 715.5                       # Unterkante der Magazinleisten der Helden
const KABEL_HALB := 8.0                            # Goldring mit Rand, wenn gerade ein Licht durchläuft
const RINGE := {"Luftschlag": [Vector2(118, 813), 26.2], "Reparatur": [Vector2(272, 813), 26.2], "Energiekern": [Vector2(195, 810), 30.0]}

var failed := false


func _ready() -> void:
	var v := PlasmaView.new()
	add_child(v)
	v.set_process(false)
	for x in [[50, 7.4, 3.3, "+4,1"], [50, 3.0, 6.0, "−3"], [50, 4.0, 4.0, "+0"], [100, 5.0, 2.0, "MAX"], [96, 5.0, 2.0, "MAX"], [90, 5.0, 2.0, "+3"], [96, 5.0, 2.0, "+3"]]:
		v.setze(x[0], 100, x[1], x[2])
		_check(v.schild_text() == x[3], "Schild zeigt „%s“ statt „%s“" % [v.schild_text(), x[3]])
	# drei Lagen (Plus, Minus, MAX) je 20 Sekunden lang schwingen lassen
	var oben := INF
	var frei := {}
	for x in [[50, 9.0, 0.0], [50, 3.0, 6.0], [100, 9.0, 0.0]]:
		v.setze(x[0], 100, x[1], x[2])
		for i in 600:
			v.schritt(1.0 / 30.0)
			for p in v._pts:
				if absf(p.x - PlasmaView.PILLE.x) < 30.0:
					oben = minf(oben, p.y)
				for n in RINGE:
					frei[n] = minf(frei.get(n, INF), p.distance_to(RINGE[n][0]) - RINGE[n][1] - KABEL_HALB)
	var schild := Vector2(PlasmaView.PILLE.y - 13.0, PlasmaView.PILLE.y + 13.0)
	_check(schild.x - LEISTEN_UNTEN >= 5.0, "Schild zu nah an den Magazinleisten: %.1f" % (schild.x - LEISTEN_UNTEN))
	_check(oben - KABEL_HALB - schild.y >= 4.0, "Schild zu nah am Kabel: %.1f" % (oben - KABEL_HALB - schild.y))
	for n in frei:
		_check(frei[n] >= 2.0, "Kabel zu nah an %s: %.1f" % [n, frei[n]])
	_kopf()
	print("PLASMA Abstände: Leisten %.1f, Kabel %.1f, Ringe %s" % [schild.x - LEISTEN_UNTEN, oben - KABEL_HALB - schild.y, frei])
	print("PLASMACHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _kopf() -> void:
	var teile := {"Pause": BattleHud.PAUSE_RECT, "Platte": BattleHud.HEAD_RECT, "Tempo": BattleHud.TEMPO_RECT,
		"Gold": Rect2(250, BattleHud.GOLD_TOP, 130, 26)}
	for a in teile:
		for b in teile:
			_check(a == b or not (teile[a] as Rect2).intersects(teile[b]), "Kopfbereich: %s liegt auf %s" % [a, b])
	_check(BattleHud.HEAD_RECT.encloses(BattleHud.WAVE_BAR), "Wellenbalken ragt aus der Platte")
	var main: Node = get_parent()
	var hud: BattleHud = main.hud
	# Schadenszahlen: dasselbe Monster zählt hoch, ein anderes bekommt eine eigene Zahl
	hud._floaters.clear()
	hud.add_floater(Vector3.ZERO, 100.0, false)
	hud.add_floater(Vector3(0.2, 0, 0), 50.0, true)
	hud.add_floater(Vector3(3, 0, 0), 7.0, false)
	hud.add_floater(Vector3(3, 0, 0), 0.4, false)
	_check(hud._floaters.size() == 2, "Schadenszahlen: %d statt 2" % hud._floaters.size())
	_check(float(hud._floaters[0]["sum"]) == 150.0 and float(hud._floaters[0]["gold"]) > 0.0, "Schadenszahl zählt nicht hoch oder leuchtet nicht")
	hud._floaters.clear()
	# Tempo: bleibt für den nächsten Kampf gemerkt
	var tools := Save.dev_tools
	Save.dev_tools = false
	for x in [[0, 1], [1, 1], [2, 2], [3, 2]]:
		Save.data["tempo"] = x[0]
		main._use_last_tempo()
		_check(main.tempo == x[1] and hud._tempo == x[1], "Tempo %d gemerkt, im Kampf ×%d" % [x[0], main.tempo])
	Save.dev_tools = true
	Save.data["tempo"] = 3
	main._use_last_tempo()
	_check(main.tempo == 3, "×3 wird nicht gemerkt")
	Save.dev_tools = tools
	Save.data.erase("tempo")
	main._use_last_tempo()
	_check(main.tempo == 1, "ohne Wahl nicht ×1")


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("PLASMACHECK FEHLER ", msg)
