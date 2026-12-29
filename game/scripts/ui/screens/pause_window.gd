class_name PauseWindow
extends ComicWindow
## Pause im Kampf nach den Mockups „Pause“ und „Pause · Mehrspieler“ (Export ui_mock/pause, Zustände main, aus, test
## und mp): Karte mit Level, Welt und Welle (im Mehrspieler Platz und Restzeit), Töne und Musik, Weiter und darunter
## je nach Kampf „Level neu starten“ und „Zum Menü“, auf der Testkarte „Testkarte neu starten“ und „Andere Auswahl“,
## im Mehrspieler „Aufgeben“. Das Fenster läuft, während das Spiel angehalten ist; main.gd entscheidet, was die Knöpfe
## tun (Signal chosen).

## "weiter", "neu", "menu", "auswahl" oder "aufgeben"
signal chosen(what: String)

## Angaben zum Kampf: mode ("level", "survival", "test", "mp", "challenge", "space", "time_run"), level, world, wave, waves; Challenge: tier; Überleben: stage, secs;
## Mehrspieler: place, left (Sekunden), wave
var info := {}


func _init(info_: Dictionary) -> void:
	info = info_
	var mode := str(info_.get("mode", "level"))
	super("pause", null, "mp" if mode in ["mp", "space"] else ("test" if mode == "test" else "main"))


func bind() -> void:
	var on_state := state
	look_like(button("sndFlip"), on_state if bool(Save.data.get("sound", true)) else "aus")
	look_like(button("musFlip"), on_state if bool(Save.data.get("music", true)) else "aus")
	match str(info.get("mode", "level")):
		"mp":
			set_text("Mehrspieler · Platz 2", L.t("Mehrspieler · Platz %d") % int(info.get("place", 1)))
			set_text("Noch 2:14 · Welle 6", L.f("Noch %s · Welle %d", [MpData.time_text(maxf(0.0, float(info.get("left", 0.0)))), int(info.get("wave", 1))]))
		"space":
			set_text("Mehrspieler · Platz 2", L.t("Weltraumschlacht"))
			set_text("Noch 2:14 · Welle 6", L.t("%s · %s · Stufe %d") % [L.t(SpaceData.TIER[str(info.get("tier", "mittel"))]["name"]),
				MpData.time_text(float(info.get("secs", 0.0))), int(info.get("step", 1))])
			set_text("Aufgeben zählt, als wäre deine Station gefallen.", "Aufgeben zählt, als wärst du überrannt worden.")
		"survival":
			var st := int(info.get("stage", 1))
			set_text_center("12", str(mini(st, SurvivalData.LAST_STAGE)) if st <= SurvivalData.LAST_STAGE else "!", 34.0)
			set_text("Frostnebel", "Überleben")
			set_text("Level 12 · Welle 3 von 8", L.t("%s · %s") % [L.t("Endphase") if st > SurvivalData.LAST_STAGE else L.t("Stufe %d") % st,
				MpData.time_text(float(info.get("secs", 0.0)))])
		"time_run":
			var st := int(info.get("stage", 1))
			set_text_center("12", str(st), 34.0)
			set_text("Frostnebel", L.f("Zeitlauf · %s", L.t(TimeRun.stage_name(st))))
			fit_text("Frostnebel", 230.0)
			set_text("Level 12 · Welle 3 von 8", L.t("%s · Welle %d von %d") % [TimeRun.time_text(float(info.get("secs", 0.0))),
				int(info.get("wave", 1)), int(info.get("waves", 1))])
			fit_text("Level 12 · Welle 3 von 8", 230.0)
		"challenge":
			var pl := ChallengeData.planet_of(int(info.get("level", 1)))
			set_text_center("12", str(pl), 34.0)
			set_text("Frostnebel", ChallengeData.planet_name(pl))
			fit_text("Frostnebel", 230.0)
			set_text("Level 12 · Welle 3 von 8", L.t("Challenge %s · Welle %d von %d") % [L.t(ChallengeData.NAMES[int(info.get("tier", 1))]),
				int(info.get("wave", 1)), int(info.get("waves", 1))])
			fit_text("Level 12 · Welle 3 von 8", 230.0)
		_:
			var lvl := int(info.get("level", 1))
			set_text_center("12", str(lvl), 34.0)
			set_text("Frostnebel", str(info.get("world", "")))
			fit_text("Frostnebel", 230.0)
			set_text("Level 12 · Welle 3 von 8", L.t("Level %d · Welle %d von %d") % [lvl, int(info.get("wave", 1)), int(info.get("waves", 1))])
			fit_text("Level 12 · Welle 3 von 8", 230.0)


func handle(b: Dictionary) -> bool:
	match str(b.get("on", "")):
		"sndFlip":
			Sfx.set_sound(not bool(Save.data.get("sound", true)))
			bind()
			return true
		"musFlip":
			Sfx.set_music(not bool(Save.data.get("music", true)))
			bind()
			return true
	var what := ""
	if is_btn(b, "Weiter") or str(b.get("label", "")) == "Schließen":
		what = "weiter"
	elif is_btn(b, "Level neu starten") or is_btn(b, "Testkarte neu starten"):
		what = "neu"
	elif is_btn(b, "Zum Menü"):
		what = "menu"
	elif is_btn(b, "Andere Auswahl"):
		what = "auswahl"
	elif is_btn(b, "Aufgeben"):
		what = "aufgeben"
	if what != "":
		chosen.emit(what)
	return true
