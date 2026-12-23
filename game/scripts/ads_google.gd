class_name AdsGoogle
extends Node
## Echte Anzeigen von Google (AdMob) als Quelle für Ads. Spricht die Android-Bibliothek aus addons/ads_google direkt an;
## ohne sie (alle Bauten ohne Werbung, Rechner, Tests) gibt es diese Quelle nicht.
##
## Ablauf: start() fragt zuerst Googles Einwilligung ab (EU: ein Fenster von Google), erst danach wird die Bibliothek
## gestartet und je eine Anzeige vorgeladen. Wer unter 18 ist (Pips Altersfrage, AdRules.age), bekommt nur Werbung ohne
## persönlichen Zuschnitt und ohne Werbe-ID. Ohne Antwort oder ohne Netz gibt es keine Werbung, das Spiel läuft weiter.

## Erst beim Einschalten für Spieler auf true: bis dahin kommen nur Googles Testanzeigen. Eigene echte Anzeigen darf
## niemand zum Testen antippen, sonst sperrt Google das Konto (docs/WERBUNG.md).
const OWN_LIVE := false
const OWN_UNITS := {"pflicht": "ca-app-pub-6138969095510032/3255950072", "video": "ca-app-pub-6138969095510032/4412109915"}
const TEST_UNITS := {"pflicht": "ca-app-pub-3940256099942544/1033173712", "video": "ca-app-pub-3940256099942544/5224354917"}
const PLUGIN := {"pflicht": "PoingGodotAdMobInterstitialAd", "video": "PoingGodotAdMobRewardedAd"}
const SIGNALS := {"pflicht": "on_interstitial_ad_", "video": "on_rewarded_ad_"}
## Inhalte höchstens „mit elterlicher Begleitung“: keine Glücksspiel- oder Partnersuche-Werbung
const RATING := "PG"
## Einwilligung nach Google (UMP): 1 = nicht nötig, 3 = beantwortet; Fenster zum Ändern nötig = 2
const CONSENT_FREE := [1, 3]
const PRIVACY_NEEDED := 2
## Vorgeladene Anzeigen verfallen bei Google nach einer Stunde
var max_age_ms := 55 * 60 * 1000
## Lädt nichts, wird mit wachsendem Abstand neu versucht (Sekunden)
const RETRY := [30.0, 60.0, 120.0, 300.0, 600.0]
## Erscheint die Anzeige so lange nicht, geht das Spiel weiter
const SHOW_SECS := 8.0
## Nach einem Fehlschlag frühestens so bald neu laden, wenn ein guter Anlass kommt (Menü, Rückkehr ins Spiel, Video
## angetippt); ohne Anlass gelten die Abstände aus RETRY
var retry_early_ms := 30 * 1000
## So lange wird nach dem Schließen eines Videos auf die Bestätigung der Prämie gewartet
const REWARD_SECS := 0.5

const UNITS := OWN_UNITS if OWN_LIVE else TEST_UNITS

enum {OFF, ASKING, STARTING, RUNNING}

var state := OFF
var _get_plugin: Callable
var _ads: Object
var _consent: Object
var _forms: Object
var _unit := {}      # Art -> {plugin, uid, loaded (Zeit oder -1), failed (Zeit oder -1), tries}
var _minor := true   # Altersangabe, mit der gerade gefragt und geladen wird
var _inited := false
var _show := {}      # laufende Anzeige: {kind, uid, done, seen, earned, over}


## Gibt es die Bibliothek in diesem Bau?
static func available() -> bool:
	return Engine.has_singleton("PoingGodotAdMob")


## find liefert die Teile der Bibliothek nach Namen (Tests setzen hier einen Nachbau ein)
func _init(find := Engine.get_singleton) -> void:
	_get_plugin = find
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_ads = _get_plugin.call("PoingGodotAdMob")
	_consent = _get_plugin.call("PoingGodotAdMobConsentInformation")
	_forms = _get_plugin.call("PoingGodotAdMobUserMessagingPlatform")
	_on(_ads, "on_initialization_complete", _started)
	_on(_consent, "on_consent_info_updated_success", _consent_known)
	_on(_consent, "on_consent_info_updated_failure", func(_e: Dictionary) -> void: _begin())
	_on(_forms, "on_consent_form_load_success_listener", func(uid: int) -> void: _forms.show(uid))
	_on(_forms, "on_consent_form_load_failure_listener", func(_e: Dictionary) -> void: _begin())
	_on(_forms, "on_consent_form_dismissed", _form_closed)
	for kind in UNITS:
		var p: Object = _get_plugin.call(PLUGIN[kind])
		_unit[kind] = {"plugin": p, "uid": -1, "loaded": -1, "failed": -1, "tries": 0}
		var s: String = SIGNALS[kind]
		_on(p, s + "loaded", _loaded.bind(kind))
		_on(p, s + "failed_to_load", _load_failed.bind(kind))
		_on(p, s + "showed_full_screen_content", _shown.bind(kind))
		_on(p, s + "dismissed_full_screen_content", _closed.bind(kind))
		_on(p, s + "failed_to_show_full_screen_content", _show_failed.bind(kind))
	_on(_unit["video"]["plugin"], "on_rewarded_ad_user_earned_reward", _earned)


## Die Bibliothek meldet sich aus fremden Threads: immer erst im nächsten Bild behandeln
func _on(p: Object, sig: String, to: Callable) -> void:
	p.connect(sig, to, CONNECT_DEFERRED)


## Einwilligung prüfen und Werbung vorbereiten; darf beliebig oft gerufen werden (nach einem Fehlschlag neuer Versuch).
## Ohne Altersangabe geschieht nichts. Hat sich die Angabe geändert, wird Vorgeladenes verworfen und neu gefragt.
func start() -> void:
	if AdRules.age() == "":
		return
	if state == RUNNING and _minor != AdRules.is_minor() and _show.is_empty():
		for kind in _unit:
			var u: Dictionary = _unit[kind]
			if u["uid"] >= 0:
				u["plugin"].destroy(u["uid"])
			u["uid"] = -1
			u["loaded"] = -1
			u["failed"] = -1
		state = OFF
	if state == RUNNING:
		refresh()
	if state != OFF:
		return
	state = ASKING
	_minor = AdRules.is_minor()
	_consent.update({"tag_for_under_age_of_consent": _minor, "consent_debug_settings": null})


## Damit immer eine Anzeige bereitliegt: fast verfallene gegen eine frische tauschen, nach einem Fehlschlag (kein Netz)
## nicht erst die lange Pause abwarten
func refresh() -> void:
	if state != RUNNING or not _show.is_empty() or _minor != AdRules.is_minor():
		return
	var now := Time.get_ticks_msec()
	for kind in _unit:
		var u: Dictionary = _unit[kind]
		if u["loaded"] >= 0 and now - int(u["loaded"]) > max_age_ms * 0.8:
			u["plugin"].destroy(u["uid"])
			_load(kind)
		elif u["failed"] >= 0 and now - int(u["failed"]) > retry_early_ms:
			_load(kind)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		refresh()


## Altersangabe geändert, während Google noch antwortet: mit der neuen Angabe von vorn
func _outdated() -> bool:
	if _minor == AdRules.is_minor():
		return false
	state = OFF
	start()
	return true


func _form_closed(_uid: int, _e: Dictionary) -> void:
	Ads.thank()
	_begin()


func _consent_known() -> void:
	if state != ASKING or _outdated():
		return
	if int(_consent.get_consent_status()) in CONSENT_FREE:
		_begin()
	else:
		_forms.load_consent_form()


func _begin() -> void:
	if state != ASKING or _outdated():
		return
	if not int(_consent.get_consent_status()) in CONSENT_FREE:
		state = OFF   # keine Antwort: keine Werbung, beim nächsten Mal im Menü neu fragen
		return
	state = STARTING
	if _inited:
		_started({})
	else:
		_ads.initialize()


func _started(_status: Dictionary) -> void:
	if state != STARTING:
		return
	_inited = true
	if _outdated():
		return
	state = RUNNING
	_ads.set_request_configuration({"max_ad_content_rating": RATING, "tag_for_child_directed_treatment": -1,
		"tag_for_under_age_of_consent": 1 if _minor else -1}, PackedStringArray())
	for kind in UNITS:
		_load(kind)


## Muss die Einwilligung in den Einstellungen änderbar sein? (EU, von Google vorgegeben)
func privacy_needed() -> bool:
	return state != OFF and int(_consent.get_privacy_options_requirement_status()) == PRIVACY_NEEDED


func open_privacy() -> void:
	_forms.show_privacy_options_form()


func _load(kind: String) -> void:
	var u: Dictionary = _unit[kind]
	u["loaded"] = -1
	u["failed"] = -1
	u["uid"] = int(u["plugin"].create())
	u["plugin"].load(UNITS[kind], {"mediation_extras": {}, "extras": {}, "google_request_agent": ""}, PackedStringArray(), u["uid"])


func _loaded(uid: int, kind: String) -> void:
	var u: Dictionary = _unit[kind]
	if uid == u["uid"]:
		u["loaded"] = Time.get_ticks_msec()
		u["tries"] = 0


func _load_failed(uid: int, _error: Dictionary, kind: String) -> void:
	var u: Dictionary = _unit[kind]
	if uid != u["uid"]:
		return
	var wait: float = RETRY[mini(int(u["tries"]), RETRY.size() - 1)]
	u["tries"] = int(u["tries"]) + 1
	u["failed"] = Time.get_ticks_msec()
	await get_tree().create_timer(wait, true, false, true).timeout
	if uid == u["uid"]:
		_load(kind)


func ready(kind: String) -> bool:
	if state != RUNNING or _minor != AdRules.is_minor() or not _show.is_empty():
		return false
	var u: Dictionary = _unit[kind]
	if u["loaded"] < 0:
		return false
	if Time.get_ticks_msec() - int(u["loaded"]) > max_age_ms:
		u["plugin"].destroy(u["uid"])
		_load(kind)
		return false
	return true


func show_ad(kind: String, done: Callable) -> void:
	var u: Dictionary = _unit[kind]
	var s := {"kind": kind, "uid": u["uid"], "done": done, "seen": false, "earned": false}
	_show = s
	_ads.set_app_muted(not bool(Save.data.get("sound", true)))
	u["plugin"].show(u["uid"])
	await get_tree().create_timer(SHOW_SECS, true, false, true).timeout
	if is_same(_show, s) and not s["seen"]:
		_finish(false)


func _is_current(uid: int, kind: String) -> bool:
	return not _show.is_empty() and _show["kind"] == kind and _show["uid"] == uid


func _shown(uid: int, kind: String) -> void:
	if _is_current(uid, kind):
		_show["seen"] = true


func _earned(uid: int, _item: Dictionary) -> void:
	if _is_current(uid, "video"):
		_show["earned"] = true


func _closed(uid: int, kind: String) -> void:
	if not _is_current(uid, kind):
		return
	_show["seen"] = true
	if kind == "video" and not _show["earned"]:
		await get_tree().create_timer(REWARD_SECS, true, false, true).timeout
		if not _is_current(uid, kind):
			return
	_finish(kind == "pflicht" or _show["earned"])


func _show_failed(uid: int, _error: Dictionary, kind: String) -> void:
	if _is_current(uid, kind):
		_finish(false)


func _finish(ok: bool) -> void:
	var s := _show
	_show = {}
	_load(s["kind"])
	s["done"].call(ok)
