class_name ChallengeResult
extends SurvivalView
## Ende einer Kiste der Challenge (Mockup vom 22.12.2026): Beim Sieg springt die Kiste auf und zeigt Inhalt und neu
## spielbare Kisten; bei einer Niederlage Welle, Trostgold und „Nochmal“. Liegt über dem abgedunkelten Kampf.
##
## info: won, first (zum ersten Mal), planet, tier, wave, waves, new ([[Planet, Kiste], …]), rewards ([[Art, Menge], …])

signal again_pressed
signal list_pressed
signal menu_pressed

var info := {}


func _init(info_: Dictionary) -> void:
	super()
	info = info_
	see_through = true


func paint(ci: CanvasItem) -> void:
	var won := bool(info.get("won", false))
	var p := int(info["planet"])
	var tier := int(info["tier"])
	var first := bool(info.get("first", false))
	label(ci, ("KISTE GEKNACKT!" if first else "GESCHAFFT!") if won else "STATION GEFALLEN", Rect2(16, 52, 358, 44), 31,
		"rgb(255, 228, 138)" if won else TEXT, "center", "Fredoka", 700, "0px 3px 0px #7a4300" if won else SHADOW)
	label(ci, L.t("%s · %s") % [L.t(ChallengeData.planet_name(p)), L.t(str(ChallengeData.NAMES[tier])).capitalize()],
		Rect2(16, 98, 358, 24), 15, TEXT, "center", "Nunito", 800)
	# Kiste mit Leuchten; beim ersten Sieg federt sie kurz auf
	var pop := 1.0 + (0.25 * exp(-t * 5.0) * cos(t * 14.0) if first else 0.0)
	var c := Vector2(195, 256)
	if won:
		for i in 14:
			ci.draw_circle(c * s, (128.0 - i * 6.0) * s, Color(1.0, 0.84, 0.36, 0.03))
	var tx := tex("res://ui/challenge/kiste_%d%s.webp" % [tier, "_offen" if won else ""])
	var side := Vector2(200, 180) * pop
	image(ci, tx, ChallengeBoard.fit(tx, Rect2(c - side * 0.5, side)), Color.WHITE if won else Color(0.75, 0.72, 0.85))
	if not won:
		label(ci, L.t("Welle %d von %d erreicht") % [int(info["wave"]), int(info["waves"])], Rect2(16, 366, 358, 26), 18)
	ChallengeBoard.prizes(self, ci, info.get("rewards", []), 402)
	var y := 490.0
	if first:
		var fresh: Array = info.get("new", [])
		for n in fresh:
			_note(ci, y, L.t("%s · %s") % [L.t(ChallengeData.planet_name(int(n[0]))), L.t(str(ChallengeData.NAMES[int(n[1])])).capitalize()], int(n[1]))
			y += 74.0
		if fresh.is_empty():
			_info_box(ci, y, "Alle Kisten auf diesem Planeten sind geöffnet." if tier == ChallengeData.HARD else "Der nächste Planet öffnet sich, sobald du ihn im Abenteuer schaffst.")
	elif not won:
		_info_box(ci, y, "Stärke deine Champions und versuch es noch einmal. Die Kiste wartet auf dich.")
	if won:
		btn(ci, Rect2(20, 712, 350, 62), "WEITER", "green", func() -> void: list_pressed.emit(), 26)
		return
	btn(ci, Rect2(20, 640, 350, 62), "NOCHMAL", "green", func() -> void: again_pressed.emit(), 26,
		func(k: CanvasItem, q: Rect2) -> float: return chip(k, q, str(MetaData.ENERGY_COST), "res://ui/icons/energy.webp", "rgb(18, 58, 10)"))
	btn(ci, Rect2(20, 720, 171, 50), "ALLE KISTEN", "violet", func() -> void: list_pressed.emit(), 17)
	btn(ci, Rect2(199, 720, 171, 50), "ZUM MENÜ", "violet", func() -> void: menu_pressed.emit(), 17)


func _note(ci: CanvasItem, y: float, name_: String, tier: int) -> void:
	var r := Rect2(20, y, 350, 64)
	box(ci, r, 15, Color("#1d3a4a"))
	frame(ci, r, 15, Color("#4fae46"), 2.0)
	var tx := tex("res://ui/challenge/kiste_%d.webp" % tier)
	image(ci, tx, ChallengeBoard.fit(tx, Rect2(32, y + 9, 46, 46)))
	label(ci, "Neu freigeschaltet:", Rect2(90, y + 10, 270, 18), 13, TEXT, "left", "Nunito", 700)
	label(ci, name_, Rect2(90, y + 29, 270, 24), 17, TEXT, "left")


func _info_box(ci: CanvasItem, y: float, txt: String) -> void:
	var r := Rect2(20, y, 350, 64)
	box(ci, r, 15, Color("#1d3a4a"))
	frame(ci, r, 15, Color("#4fae46"), 2.0)
	para(ci, txt, Rect2(32, y + 13, 326, 40), 14, TEXT, "center")
