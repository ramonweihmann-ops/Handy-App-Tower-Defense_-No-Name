extends Node
## Prüft die Plasma-Anzeige im Kampf (PlasmaView, vom Nutzer am 22.12.2026 freigegeben):
##   godot --headless --fixed-fps 60 --path game -- --plasmacheck
## Schildtext (+, −, MAX), MAX ohne Flackern, ohne Gegner kein Verbrauch, und die Abstände: Das Schild steht frei zwischen
## Magazinleisten und Kabel, das Kabel hält Abstand zum Ladering der Booster und zum Energiekern, auch beim Schwingen.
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
	print("PLASMA Abstände: Leisten %.1f, Kabel %.1f, Ringe %s" % [schild.x - LEISTEN_UNTEN, oben - KABEL_HALB - schild.y, frei])
	print("PLASMACHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("PLASMACHECK FEHLER ", msg)
