class_name SettingsBoard
extends ComicWindow
## Fenster „Einstellungen“ nach dem freigegebenen Mockup „Einstellungen“ (Export ui_mock/einstellungen): Töne und Musik
## (Schalter), Darstellung Hoch/Sparsam, Kampfeffekte Neu/Bisher, Testkonto (zwei getrennte Spielstände), Spielstand
## zurücksetzen, nach Updates suchen, Version. Die Schalter kommen aus zwei Export-Zuständen: „main“ (alles an bzw. die
## erste Wahl) und „aus“ (alles aus bzw. die zweite Wahl). „Datenschutz“ kommt erst mit dem Online-Modus.


func _init(m: MainMenu) -> void:
	super("einstellungen", m)


func bind() -> void:
	_look("sndFlip", bool(Save.data.get("sound", true)))
	_look("musFlip", bool(Save.data.get("music", true)))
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
	var ver := "Version %s" % (str(up.current_name) if up else "?")
	if up and str(up.current_stamp) != "":
		ver += " · Stand %s" % up.current_stamp
	set_text("Version 0.10.57 · Stand 03.12.2026, 18:08", ver)
	fit_text("Version 0.10.57 · Stand 03.12.2026, 18:08", 300.0)


## Knopf wie im Zustand „main“ (an / erste Wahl) oder „aus“ (aus / zweite Wahl)
func _look(on_name: String, first: bool) -> void:
	look_like(button(on_name), "main" if first else "aus")


func handle(b: Dictionary) -> bool:
	match str(b.get("on", "")):
		"sndFlip":
			Sfx.set_sound(not bool(Save.data.get("sound", true)))
		"musFlip":
			Sfx.set_music(not bool(Save.data.get("music", true)))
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
