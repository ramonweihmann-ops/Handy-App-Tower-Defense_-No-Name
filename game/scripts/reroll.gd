class_name Reroll
extends RefCounted
## „Neu mischen“ bei den Starthelden und der Kartenwahl (Mockup freigegeben am 27.12.2026,
## https://claude.ai/artifact/8xG723F9gYZuNXxBheyUZH): einmal je Kampf frei, für Helden und Karten zusammen, danach
## höchstens zweimal gegen ein freiwilliges Video. Mehrspieler, Überleben und Weltraumschlacht haben nur das freie,
## weil dort Rangliste oder Liga zählen. Bricht ein Video ab, ist nichts verbraucht.

const FREE := 1
const VIDEOS := 2

var used := 0
## Dürfen in diesem Modus Videos helfen?
var videos := false


func _init(videos_ := false, used_ := 0) -> void:
	videos = videos_
	used = used_


## „frei“, „video“ oder „leer“ (für diesen Kampf verbraucht)
func mode() -> String:
	if used < FREE:
		return "frei"
	return "video" if videos_left() > 0 else "leer"


## Ohne eingeschaltete Werbung oder ohne beantwortete Altersfrage gibt es keine Videos. (Die Frage gehört ins Menü und
## darf nicht mitten im Kampf aufgehen.)
func videos_left() -> int:
	if not videos or not Ads.on or AdRules.age() == "":
		return 0
	return clampi(FREE + VIDEOS - used, 0, VIDEOS)


## Antippen: frei mischt sofort, sonst erst nach dem Video. go mischt; bis dahin ist view gesperrt (view.locked).
func press(button: RerollButton, view: Control, go: Callable) -> void:
	match mode():
		"frei":
			used += 1
			go.call()
		"video":
			view.set("locked", true)
			Ads.video(func(ok: bool) -> void:
				if ok:
					used += 1
				if not is_instance_valid(view) or not view.is_inside_tree():
					return
				view.set("locked", false)
				if ok:
					go.call()
				else:
					button.miss())
