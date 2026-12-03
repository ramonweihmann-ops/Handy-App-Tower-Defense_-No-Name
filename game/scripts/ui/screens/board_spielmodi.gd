extends MockScreen
## Spielmodi (Mockup „Spielmodi · Auswahl“), geöffnet über die Kachel „Modi“ im Hauptbildschirm:
## Multiplayer (4 Kommandanten), Überleben (im Mockup noch „Universumsode“, seit 03.12.2026 spielbar ab Level 25),
## Weltraumschlacht (kommt bald).
## Dazu der Knopf „Testkarte“ (Werkzeug zum Testen, nicht im Mockup; solange der Nutzer der einzige Tester
## ist, immer sichtbar).

var _test_btn: Button


func _init(m: MainMenu) -> void:
	super("spielmodi", m, {"energy": "25/30", "gold": "4.674"})


func bind() -> void:
	set_text("1.228", MockScreen.num(Save.trophies()))
	# Mehrspieler kostet Kampfzellen statt Energie: Kopfleiste und Kosten am Knopf umstellen
	use_cells_top()
	cells_on_button("MP-Gegnersuche.dc.html", Rect2i(428, 91, 26, 35))
	set_text("5", str(MetaData.CELL_COST))
	# Kachel „Überleben“ (im Mockup „Universumsode“ mit Rekord in Wellen): Name, Text, Bestzeit, Werkstatt
	set_text("UNIVERSUMSODE", "ÜBERLEBEN")
	var open := Save.survival_unlocked()
	# zwei Zeilen wie im Mockup (der Text bricht nicht von selbst um)
	set_text("Endlose Wellen, sie werden immer stärker. Wie lange hält deine Station?",
		"Gegner ohne Ende, alle 3 Minuten\nstärker. Wie lange hält deine Station?" if open
		else "Gegner ohne Ende, alle 3 Minuten\nstärker. Spielbar ab Level %d." % SurvivalData.UNLOCK_LEVEL)
	set_text("Rekord:", "Bestzeit:")
	# „Bestzeit:“ ist breiter als „Rekord:“: die Zeit dahinter mit Abstand nach rechts schieben
	shift_text("Welle 23", MockPaint.text_width("Bestzeit:", "Nunito", 800, 11) - MockPaint.text_width("Rekord:", "Nunito", 800, 11) + 3.0)
	var best := Save.survival_best()
	set_text("Welle 23", SurvivalData.time_text(best) if best > 0.0 else "–")
	set_text("Preis ab Welle 30 ›", "Werkstatt ›" if open else "ab Level %d" % SurvivalData.UNLOCK_LEVEL)
	if _test_btn == null:
		_test_btn = Button.new()
		_test_btn.text = "TESTKARTE"
		_test_btn.focus_mode = Control.FOCUS_NONE
		_test_btn.add_theme_font_size_override("font_size", 30)
		_test_btn.add_theme_color_override("font_color", Color(1, 1, 1))
		_test_btn.add_theme_stylebox_override("normal", UiKit.box(Color(0.75, 0.2, 0.25, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
		_test_btn.add_theme_stylebox_override("hover", UiKit.box(Color(0.85, 0.28, 0.3, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
		_test_btn.add_theme_stylebox_override("pressed", UiKit.box(Color(0.6, 0.15, 0.2, 0.95), 12, 3, Color(1, 1, 1, 0.85)))
		_test_btn.pressed.connect(menu.open_test_map)
		place_at(_test_btn, Rect2(16, 774, 136, 40), true)


func handle(b: Dictionary) -> bool:
	var href := str(b.get("href", ""))
	if str(b.get("label", "")) == "Schließen":
		menu.close_board(self)
		return true
	if href == "MP-Gegnersuche.dc.html":
		if not Save.cells_can_pay():
			menu.open_cells()
			return true
		menu.close_board(self)
		menu.open_mp_search()
		return true
	if href == "Main.dc.html" or href == "Universumsode-Preis.dc.html":
		if not Save.survival_unlocked():
			menu.toast("Überleben öffnet sich, sobald du Level %d gewonnen hast." % SurvivalData.UNLOCK_LEVEL)
			return true
		menu.close_board(self)
		menu.open_survival("werkstatt" if href == "Universumsode-Preis.dc.html" else "start")
		return true
	return false
