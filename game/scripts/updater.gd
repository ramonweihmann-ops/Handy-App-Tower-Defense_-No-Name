class_name Updater
extends Node
## Selbst-Update für die Testphase (später übernimmt das Google Play).
##
## Ablauf:
## 1. Beim Start lädt die App version.json von GitHub Pages und vergleicht die Versionsnummer
##    mit der eigenen (res://build_info.json, wird beim Bauen geschrieben).
## 2. Ist eine neuere da, meldet sie update_available; das Menü zeigt oben „Jetzt aktualisieren“.
## 3. Auf Wunsch lädt die App die APK in ihren eigenen Speicher und öffnet die Android-
##    Installation. Beim nächsten Start wird die Datei gelöscht, damit nichts liegen bleibt.
##
## Ausgabe für Google Play (Export-Merkmal „play“): kein Laden, kein Installieren. Die App fragt stattdessen play.json
## ab (liegt neben version.json, wird erst eingetragen, wenn die neue Version in der Play Console freigegeben ist) und
## zeigt denselben Hinweis; „Jetzt aktualisieren“ öffnet dann nur die Seite des Spiels im Play Store.
## Seit 1.0.4 fragt sie zusätzlich den Play Store selbst (Googles In-App-Update, Bibliothek
## com.google.android.play:app-update, eingebunden über addons/play_update). Meldet Google eine neuere Version,
## öffnet sich einmal pro Start Googles Update-Fenster; „Jetzt aktualisieren“ im Hinweis öffnet es erneut.
## play.json bleibt als zweiter Weg (Google meldet neue Versionen manchmal erst Stunden später).
##
## iPhone-Ausgabe (TestFlight, Merkmal „ios“): ganz aus. Über neue Versionen informiert die TestFlight-App die Tester
## selbst; ein Verweis auf eine Download-Seite oder APK wäre auf dem iPhone nutzlos (und ist dort nicht erlaubt).

signal update_available(info: Dictionary)
signal download_progress(ratio: float)
signal download_failed(message: String)
signal download_done

const BASE_URL := "https://ramonweihmann-ops.github.io/Handy-App-Tower-Defense_-No-Name/pilot/"
const APK_FILE := "update.apk"
const STORE_FILE := "play.json"
## Seite des Spiels im Play Store (App-Kennung der Export-Vorgabe „Android Play“)
const STORE_URL := "https://play.google.com/store/apps/details?id=com.wormholeheroes.game"

var current_code := 0
var current_name := "?"
var current_stamp := ""
var latest: Dictionary = {}
var downloading := false

## Prüfbilder und Tests: so tun, als liefe die Ausgabe für Google Play (Startschalter --ausgabe-play)
static var force_play := false
## Selbst-Updater (Pilot-Ausgabe): lädt und installiert die APK. In der Ausgabe für Google Play aus.
var enabled := true
## Ausgabe für Google Play: fragt play.json ab und verweist zum Aktualisieren auf den Play Store
var store := false

var _check_req: HTTPRequest
var _dl_req: HTTPRequest
var _last_check := -1000.0

## Googles In-App-Update (nur Play-Ausgabe auf Android): Manager, laufende Abfrage, letzte Antwort
const PLAY_PKG := "com.google.android.play.core.appupdate."
const PLAY_UPDATE_AVAILABLE := 2          # UpdateAvailability.UPDATE_AVAILABLE
const PLAY_UPDATE_IN_PROGRESS := 3        # UpdateAvailability.DEVELOPER_TRIGGERED_UPDATE_IN_PROGRESS
const PLAY_TYPE_IMMEDIATE := 1            # AppUpdateType.IMMEDIATE
var _play_mgr = null
var _play_task = null
var _play_info = null
var _play_poll := 0.0
var _play_prompted := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	store = OS.has_feature("play") or force_play
	enabled = not store and not OS.has_feature("ios")
	var f := FileAccess.open("res://build_info.json", FileAccess.READ)
	if f:
		var info = JSON.parse_string(f.get_as_text())
		if info is Dictionary:
			current_code = int(info.get("code", 0))
			current_name = str(info.get("name", "?"))
			current_stamp = str(info.get("stamp", ""))
	# Alte Update-Datei aufräumen (die neue Version läuft ja schon)
	var old := apk_path()
	if FileAccess.file_exists(old):
		DirAccess.remove_absolute(old)
	_check_req = HTTPRequest.new()
	_check_req.timeout = 15.0
	add_child(_check_req)
	_check_req.request_completed.connect(_on_check_done)
	_dl_req = HTTPRequest.new()
	_dl_req.timeout = 600.0
	_dl_req.use_threads = true
	add_child(_dl_req)
	_dl_req.request_completed.connect(_on_download_done)


func apk_path() -> String:
	return OS.get_user_data_dir().path_join(APK_FILE)


## Fragt nach einer neuen Version (höchstens alle 60 Sekunden, außer force).
func check(force := false) -> void:
	if not enabled and not store:
		return
	if current_code == 0 and not force:
		return
	var now := Time.get_ticks_msec() / 1000.0
	if not force and now - _last_check < 60.0:
		if has_update():
			update_available.emit(latest)
		return
	_last_check = now
	_check_req.cancel_request()
	var url := BASE_URL + (STORE_FILE if store else "version.json") + "?t=%d" % int(Time.get_unix_time_from_system())
	_check_req.request(url, ["Cache-Control: no-cache"])
	if store:
		_play_check()


func has_update() -> bool:
	return not latest.is_empty() and int(latest.get("code", 0)) > current_code


func _on_check_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		return
	var info = JSON.parse_string(body.get_string_from_utf8())
	if not (info is Dictionary):
		return
	_found(info)


## Neue Antwort übernehmen. Eine ältere verdrängt nie eine neuere: Hat Google schon 1.0.7 gemeldet, darf ein noch nicht
## nachgezogenes play.json den Hinweis nicht wieder ausblenden.
func _found(info: Dictionary) -> void:
	if latest.is_empty() or int(info.get("code", 0)) >= int(latest.get("code", 0)):
		latest = info
	if has_update():
		update_available.emit(latest)


## Adresse der neuen APK: seit 0.3.4 eine volle Adresse (GitHub Releases, „apk_url“),
## davor ein Dateiname neben version.json („apk“).
func download_url() -> String:
	var full := str(latest.get("apk_url", ""))
	if full.begins_with("https://"):
		return full
	return BASE_URL + str(latest.get("apk", ""))


## Ausgabe für Google Play: Seite des Spiels im Play Store öffnen (dort auf „Aktualisieren“ tippen)
func open_store() -> void:
	if not store:
		return
	if _play_start_flow():
		return
	OS.shell_open(STORE_URL)


func _android_activity():
	if OS.get_name() != "Android" or not Engine.has_singleton("AndroidRuntime"):
		return null
	return Engine.get_singleton("AndroidRuntime").getActivity()


## Fragt den Play Store, ob es eine neuere Version gibt. Die Antwort kommt später (Abfrage in _process).
func _play_check() -> void:
	var activity = _android_activity()
	if activity == null:
		return
	if _play_mgr == null:
		var factory = JavaClassWrapper.wrap(PLAY_PKG + "AppUpdateManagerFactory")
		if factory == null:
			return   # Bibliothek fehlt (z. B. Bau ohne addons/play_update)
		_play_mgr = factory.create(activity)
	if _play_mgr == null:
		return
	_play_task = _play_mgr.getAppUpdateInfo()


func _play_poll_task() -> void:
	if _play_task == null or not _play_task.isComplete():
		return
	var task = _play_task
	_play_task = null
	if not task.isSuccessful():
		return   # z. B. nicht aus dem Play Store installiert
	var info = task.getResult()
	if info == null:
		return
	var avail := int(info.updateAvailability())
	if avail != PLAY_UPDATE_AVAILABLE and avail != PLAY_UPDATE_IN_PROGRESS:
		return
	_play_info = info
	var code := int(info.availableVersionCode())
	if not has_update() or int(latest.get("code", 0)) < code:
		latest = {"code": code, "name": "", "notes": ""}
	update_available.emit(latest)
	# Einmal pro Start Googles Update-Fenster von selbst öffnen (läuft ein Update schon, dort weitermachen)
	if not _play_prompted:
		_play_prompted = true
		_play_start_flow()


## Öffnet Googles Update-Fenster (sofortiges Update: laden, installieren, Spiel startet neu).
func _play_start_flow() -> bool:
	if _play_mgr == null or _play_info == null:
		return false
	if not bool(_play_info.isUpdateTypeAllowed(PLAY_TYPE_IMMEDIATE)):
		return false
	var activity = _android_activity()
	var options_cls = JavaClassWrapper.wrap(PLAY_PKG + "AppUpdateOptions")
	if activity == null or options_cls == null:
		return false
	var options = options_cls.defaultOptions(PLAY_TYPE_IMMEDIATE)
	var started = _play_mgr.startUpdateFlow(_play_info, activity, options)
	# Die Antwort von Google gilt nur für einen Aufruf: beim nächsten Mal frisch fragen
	_play_info = null
	_play_check()
	return started != null


func start_download() -> void:
	if not enabled or downloading or not has_update():
		return
	downloading = true
	var path := apk_path()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	_dl_req.download_file = path
	var err := _dl_req.request(download_url())
	if err != OK:
		downloading = false
		download_failed.emit("Download konnte nicht starten.")


func _process(delta: float) -> void:
	if _play_task != null:
		_play_poll += delta
		if _play_poll >= 0.5:
			_play_poll = 0.0
			_play_poll_task()
	if downloading:
		var total := _dl_req.get_body_size()
		if total > 0:
			download_progress.emit(float(_dl_req.get_downloaded_bytes()) / total)


func _on_download_done(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	downloading = false
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		download_failed.emit("Download hat nicht geklappt – die Download-Seite öffnet sich im Browser.")
		# Ausweg: Download-Seite im Browser öffnen, dort liegt immer die neueste Version
		OS.shell_open(BASE_URL)
		return
	download_done.emit()
	install()


## Öffnet die Android-Installation für die geladene APK. Klappt das nicht, öffnet sich die
## Download-Seite im Browser als Ausweg.
func install() -> void:
	if not enabled:
		return
	var path := apk_path()
	if OS.get_name() == "Android" and FileAccess.file_exists(path):
		var err := OS.shell_open(path)
		if err == OK:
			return
	OS.shell_open(BASE_URL)
