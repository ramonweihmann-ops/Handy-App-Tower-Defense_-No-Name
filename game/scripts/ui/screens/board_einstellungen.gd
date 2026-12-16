class_name SettingsBoard
extends ComicWindow
## Fenster „Einstellungen“ nach dem freigegebenen Mockup „Einstellungen“ (Export ui_mock/einstellungen): Musik, Kampftöne,
## Menütöne und Alle Töne (Schalter, Kampf- und Menütöne seit 13.12.2026), Darstellung Hoch/Sparsam, Kampfeffekte Neu/Bisher, Testkonto (zwei getrennte Spielstände), Spielstand
## zurücksetzen, nach Updates suchen, Version. Die Schalter kommen aus zwei Export-Zuständen: „main“ (alles an bzw. die
## erste Wahl) und „aus“ (alles aus bzw. die zweite Wahl). „Datenschutz“ kommt erst mit dem Online-Modus.
## Der Abschnitt „Testphase“ (Testkonto) ist ein Testwerkzeug: ohne Save.dev_tools fehlt er, das Fenster ist entsprechend
## niedriger. Siebenmal auf die Versionszeile tippen zeigt oder versteckt die Testwerkzeuge.
## „Nach Updates suchen“ gibt es in beiden Ausgaben (seit 15.12.2026 auch für Google Play: dort fragt es play.json ab und
## der Hinweis verweist auf den Play Store); fehlt der Updater ganz, fehlt der Knopf und das Fenster ist niedriger.

## Abschnitt „Testphase“ im Mockup: von über der Überschrift bis über die Überschrift „Konto“ (Mockup-Punkte)
const TEST_TOP := 497.0
const TEST_END := 604.0
## So oft auf die Versionszeile tippen, mit höchstens so viel Abstand (Sekunden)
const SECRET_TAPS := 7
const SECRET_GAP := 1.5
const VERSION_TEXT := "Version 0.10.57 · Stand 03.12.2026, 18:08"

var _taps := 0
var _last_tap := 0.0


func _init(m: MainMenu) -> void:
	super("einstellungen", m)


func _ready() -> void:
	super()
	if not Save.dev_tools:
		for key in ["TESTPHASE", "Testkonto", "Zwei getrennte Spielstände"]:
			hide_text(key)
		for key in ["accA", "accB"]:
			var b := button(key)
			if b:
				b.visible = false
		stretch(TEST_END, TEST_TOP - TEST_END)
	var up: Updater = menu.updater if menu else null
	var ub := button("Nach Updates suchen")
	if ub and up and not (up.enabled or up.store):
		# Lage des Knopfs, wie sie jetzt ist (nach dem Kürzen oben verschoben)
		var br: Array = ub.info["rect"]
		ub.visible = false
		stretch(float(br[1]) + float(br[3]) + 4.0, -(float(br[3]) + 4.0))
	# unsichtbare Fläche über der Versionszeile für den versteckten Schalter
	var r: Array = text_info(VERSION_TEXT).get("lines", [{"rect": [76, 697, 237, 16]}])[0]["rect"]
	var tap := Control.new()
	tap.mouse_filter = Control.MOUSE_FILTER_STOP
	tap.gui_input.connect(_on_version_input)
	place_at(tap, Rect2(60.0, float(r[1]) - 8.0, 270.0, float(r[3]) + 16.0), true)


func _on_version_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	var st := e as InputEventScreenTouch
	if (mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT) or (st and st.pressed):
		secret_tap()


## Ein Tipp auf die Versionszeile; nach SECRET_TAPS schnellen Tipps wechseln die Testwerkzeuge
func secret_tap() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_taps = _taps + 1 if now - _last_tap <= SECRET_GAP else 1
	_last_tap = now
	if _taps < SECRET_TAPS:
		return
	_taps = 0
	var was_full := Save.account == "voll"
	Save.set_dev_tools(not Save.dev_tools)
	var m := menu
	close()
	if m:
		if was_full and Save.account != "voll":
			m.selected_level = Save.max_level()
			m.show_tab("kampf")
		m.open_settings()
		m.toast("Testwerkzeuge sind jetzt sichtbar" if Save.dev_tools else "Testwerkzeuge sind jetzt versteckt")


func bind() -> void:
	_look("sndFlip", bool(Save.data.get("sound", true)))
	_look("musFlip", bool(Save.data.get("music", true)))
	_look("kmpFlip", Sfx.battle_sound_on())
	_look("mnuFlip", Sfx.menu_sound_on())
	var high: bool = Save.data.get("quality", "hoch") == "hoch"
	_look("gfxA", high)
	_look("gfxB", high)
	var neu := Battle.fx_style() != "bisher"
	_look("fxA", neu)
	_look("fxB", neu)
	var plain := Save.account != "voll"
	_look("accA", plain)
	_look("accB", plain)
	var up: Node = menu.updater if menu else null
	var ver := L.t("Version %s") % (str(up.current_name) if up else "?")
	if up and str(up.current_stamp) != "":
		ver += L.t(" · Stand %s") % up.current_stamp
	set_text(VERSION_TEXT, ver)
	fit_text(VERSION_TEXT, 300.0)


## Knopf wie im Zustand „main“ (an / erste Wahl) oder „aus“ (aus / zweite Wahl)
func _look(on_name: String, first: bool) -> void:
	look_like(button(on_name), "main" if first else "aus")


func handle(b: Dictionary) -> bool:
	match str(b.get("on", "")):
		"sndFlip":
			Sfx.set_sound(not bool(Save.data.get("sound", true)))
		"musFlip":
			Sfx.set_music(not bool(Save.data.get("music", true)))
		"kmpFlip":
			Sfx.set_battle_sound(not Sfx.battle_sound_on())
		"mnuFlip":
			Sfx.set_menu_sound(not Sfx.menu_sound_on())
		"gfxA", "gfxB":
			var want := "hoch" if str(b["on"]) == "gfxA" else "sparsam"
			if Save.data.get("quality", "hoch") != want:
				Save.data["quality"] = want
				# Wer wieder „Hoch“ wählt, bekommt auch die volle Stufe zurück (die Automatik senkt sie bei Bedarf neu)
				Save.data["perf_level"] = 0
				Save.save_game()
				menu.quality_changed.emit()
		"fxA", "fxB":
			# Kampfeffekte: Bildfolgen (Standard, „Neu“) oder die bisherigen einfachen Effekte
			Save.data["fx_stil"] = "bilder" if str(b["on"]) == "fxA" else "bisher"
			Save.data.erase("fx_bilder")
			Save.save_game()
		"accA", "accB":
			# Testphase: zwischen zwei Spielständen wechseln
			var want := "normal" if str(b["on"]) == "accA" else "voll"
			if (Save.account == "voll") != (want == "voll"):
				Save.switch_account(want)
				var m := menu
				m.selected_level = Save.max_level()
				close()
				m.show_tab("kampf")
				m.toast("Testkonto: %s" % ("Alles freigeschaltet" if Save.account == "voll" else "Ohne Käufe"))
				return true
		_:
			if is_btn(b, "Nach Updates suchen"):
				var m := menu
				close()
				if m.updater:
					m.updater.check(true)
				m.toast("Suche nach Updates …")
				return true
			return super(b)
	bind()
	return true
