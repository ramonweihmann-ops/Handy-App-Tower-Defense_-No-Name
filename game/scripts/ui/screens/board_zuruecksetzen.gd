class_name ResetBoard
extends ComicWindow
## Rückfrage „Zurücksetzen?“ nach dem Mockup „Zurücksetzen“ (Export ui_mock/zuruecksetzen): Abbrechen und X führen
## zurück zu den Einstellungen, „Zurücksetzen“ löscht den Spielstand (Save.reset) und beginnt wieder bei Level 1.


func _init(m: MainMenu) -> void:
	super("zuruecksetzen", m)


func handle(b: Dictionary) -> bool:
	if is_btn(b, "Zurücksetzen"):
		var m := menu
		Save.reset()
		m.selected_level = 1
		close()
		m.show_tab("kampf")
		m.toast("Spielstand zurückgesetzt")
		return true
	# X und „Abbrechen“ führen im Mockup zurück zu den Einstellungen
	go("Einstellungen.dc.html")
	return true
