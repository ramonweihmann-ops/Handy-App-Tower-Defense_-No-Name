class_name Ads
extends Node
## Werbung (Plan des Nutzers vom 22.12.2026). Bleibt aus, bis der Schalter „werbung“ gesetzt ist: Export-Merkmal
## „werbung“ oder Startschalter --werbung. Ausgeschaltet ändert sich am Spiel nichts.
##
## Pflichtwerbung: ab Level AdRules.FROM_LEVEL nach jedem zweiten Kampf (Siege, Niederlagen, Challenge), immer zwischen
## Kampfende und Beute, nie vor einem Level (Vorgabe von Google). Mehrspieler und Überleben bleiben frei.
## Freiwillige Videos gibt es für alle; sie setzen den Zähler zurück. Ein Kauf ab 1,99 € schaltet die Pflicht dauerhaft ab.
## Lädt keine Werbung, geht es sofort weiter, ohne Strafe.
##
## Vor der allerersten Werbung fragt Pip einmal nach dem Alter (AgeBoard); ohne Antwort gibt es keine Werbung.
##
## Woher die Anzeige kommt, regelt `source`: Google (AdsGoogle), wenn der Bau die Bibliothek enthält, sonst der
## Platzhalter (AdWindow). Eine Quelle hat start(), privacy_needed(), open_privacy(), ready(art) und
## show_ad(art, fertig); fertig bekommt true, wenn die Anzeige zu sehen war (beim Video: bis zum Ende).

static var on := false
static var inst: Ads

var source: Object
var _busy := false
var _ask: AgeBoard          # offene Altersfrage
var _waiting := false       # Altersfrage kommt, sobald das offene Fenster zu ist
static var _menu: MainMenu


static func setup(parent: Node) -> Ads:
	on = on or OS.has_feature("werbung")
	if not on:
		return null
	inst = Ads.new()
	if AdsGoogle.available():
		inst.source = AdsGoogle.new()
		inst.add_child(inst.source)
	else:
		inst.source = Placeholder.new(inst)
	parent.add_child(inst)
	return inst


## Im Menü: erst einmal nach dem Alter fragen, dann Einwilligung und Vorladen; neue Spieler erst einmal in Ruhe spielen
## lassen. Ist gerade ein Fenster offen (Neuigkeiten, Tagesangebot), kommt die Frage, sobald es zu ist: Wer danach nur
## noch „Weiter“ tippt, käme sonst lange nicht mehr ins Menü.
static func at_menu(menu: MainMenu) -> void:
	_menu = menu
	if not on or inst == null or Tutorial.active() or Save.max_level() < AdRules.CONSENT_LEVEL:
		return
	if AdRules.age() != "":
		inst.source.start()
	elif not _covered(menu):
		ask_age()
	else:
		inst._ask_later(menu)


## Liegt gerade ein Fenster oder eine Belohnungsfeier über dem Menü?
static func _covered(menu: MainMenu) -> bool:
	return not menu._boards.is_empty() or is_instance_valid(menu._modal) or is_instance_valid(menu._success)


func _ask_later(menu: MainMenu) -> void:
	if _waiting:
		return
	_waiting = true
	while is_instance_valid(menu) and menu.is_visible_in_tree() and _covered(menu):
		await get_tree().create_timer(0.4, true, false, true).timeout
	_waiting = false
	if is_instance_valid(menu) and menu.is_visible_in_tree():
		at_menu(menu)


## Pips Altersfrage zeigen (auch zum Ändern aus den Einstellungen); then folgt nach der Antwort
static func ask_age(then := Callable()) -> void:
	if is_instance_valid(inst._ask):
		return
	inst._ask = AgeBoard.open(inst, func(a: String) -> void:
		inst._ask = null
		AdRules.set_age(a)
		inst.source.start()
		# ab 18 folgt Googles Fenster, der Dank kommt danach (AdsGoogle)
		if AdRules.is_minor() or inst.source is Placeholder:
			thank()
		if then.is_valid():
			then.call())


static func thank() -> void:
	if is_instance_valid(_menu) and _menu.is_visible_in_tree():
		_menu.toast("Danke! Viel Spaß beim Spielen.")


## Einstellungen: Zeile „Einwilligung für Werbung“ nötig?
static func privacy_needed() -> bool:
	return on and inst != null and inst.source.privacy_needed()


## Nach einem Kampf: Pflichtwerbung zeigen, wenn sie dran ist, danach (oder sofort) then
static func after_fight(level: int, won: bool, then: Callable) -> void:
	if not on or inst == null or not AdRules.count_fight(level) or AdRules.age() == "" or not inst.source.ready("pflicht"):
		then.call()
		return
	inst._forced(won, then)


## Freiwilliges Video; then(true) nur, wenn es bis zum Ende lief
static func video(then: Callable) -> void:
	if not on or inst == null:
		then.call(true)
		return
	if inst._busy:
		return
	if AdRules.age() == "":
		ask_age(func() -> void: video(then))
		return
	if not inst.source.ready("video"):
		inst.source.start()
		then.call(false)
		return
	inst._busy = true
	inst.source.show_ad("video", func(ok: bool) -> void:
		inst._busy = false
		if ok:
			AdRules.reset_count()
		then.call(ok))


func _forced(won: bool, then: Callable) -> void:
	_busy = true
	var note := AdWindow.announce(self, won)
	await get_tree().create_timer(AdRules.NOTE_SECS, true, false, true).timeout
	source.show_ad("pflicht", func(ok: bool) -> void:
		_busy = false
		note.queue_free()
		if ok:
			AdRules.reset_count()
		then.call())


## Testanzeige ohne Netz: ein Fenster im Spiel mit Rückwärtszähler
class Placeholder:
	extends RefCounted
	var host: Node
	static var offline := false   # nur Tests: so tun, als gäbe es kein Netz

	func _init(h: Node) -> void:
		host = h

	func start() -> void:
		pass

	func privacy_needed() -> bool:
		return false

	func open_privacy() -> void:
		pass

	func ready(_kind: String) -> bool:
		return not offline

	func show_ad(kind: String, done: Callable) -> void:
		AdWindow.open(host, kind, done)
