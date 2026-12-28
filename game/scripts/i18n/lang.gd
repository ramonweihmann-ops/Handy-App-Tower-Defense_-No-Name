class_name L
## Sprachen des Spiels (seit 16.12.2026). Quelltexte im Code und in den Mockups sind deutsch; die Übersetzungen liegen
## je Sprache in data/lang_<code>.json als {"deutscher Text": "Übersetzung"} (erzeugt mit tools/i18n_extract.py,
## übersetzt nach docs/SPRACHEN.md).
##
## Im Editor-Programm (Tests, Prüfbilder) gilt Deutsch, andere Sprachen mit dem Startschalter --sprache=en.
## Beim ersten Start gilt die Sprache des Handys (OS.get_locale), gibt es sie nicht, Englisch. Die Wahl im Fenster
## „Sprache“ (Einstellungen) steht in user://sprache.cfg und gilt für alle Spielstände auf dem Gerät.
##
## Übersetzt wird über Godots TranslationServer: Beschriftungen (Label, Button) übersetzen sich selbst, selbst
## gezeichnete Texte und Vorlagen mit % gehen über L.t(). Fehlt ein Text in der gewählten Sprache, gilt der englische,
## fehlt auch der, bleibt der deutsche. Texte mit Zahlen („Welle 3/7“) findet L auch über ihre Vorlage („Welle %d/%d“).

## Sprachen der Stufe 1: Code, Name in der eigenen Sprache
const LANGS := [
	["de", "Deutsch"], ["en", "English"], ["fr", "Français"], ["es", "Español"], ["it", "Italiano"],
	["pt_BR", "Português (Brasil)"], ["nl", "Nederlands"], ["pl", "Polski"], ["tr", "Türkçe"],
]
const SOURCE := "de"
## Fertig übersetzte und geprüfte Sprachen: nur diese wählt das Spiel von selbst nach der Sprache des Handys. Sprachen
## mit Übersetzungsdatei, die hier fehlen, gibt es zum Ausprobieren im Fenster „Sprache“ (Vorschau, docs/SPRACHEN.md).
const READY := ["de", "en"]   # Englisch vom Nutzer freigegeben am 28.12.2026
const FALLBACK := "en"
const CFG := "user://sprache.cfg"

## gewählte Sprache ("" = noch nicht eingerichtet)
static var lang := ""
## Prüfbilder und Tests: Sprache fest vorgeben (Startschalter --sprache=en), nichts speichern
static var forced := ""
static var _tr: GameTranslation
## Prüfung auf fehlende Übersetzungen: schreibt beim Beenden alle angefragten Texte in diese Datei
static var _log_path := ""
## Gerade im Fenster „Sprache“ umgeschaltet: das Menü zeigt nach dem Neuaufbau einmal eine Meldung
static var just_changed := false


## Sprache einrichten (einmal beim Start, aus Save._ready)
static func setup() -> void:
	if lang != "":
		return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--sprache="):
			forced = a.get_slice("=", 1)
		elif a.begins_with("--sprachlog="):
			_log_path = a.get_slice("=", 1)
	var want := forced
	if want == "" and OS.has_feature("editor"):
		want = SOURCE   # Tests und Prüfbilder (Editor-Programm) laufen deutsch, außer mit --sprache=…
	if want == "":
		var cfg := ConfigFile.new()
		if cfg.load(CFG) == OK:
			want = str(cfg.get_value("sprache", "code", ""))
	if want == "" or not has(want) or (forced == "" and not usable(want)):
		want = device_lang()
	_apply(want)


## Sprache des Handys auf eine unserer Sprachen abbilden (pt → pt_BR, unbekannte → Englisch), ohne Rücksicht darauf,
## ob es sie schon gibt (Fenster „Sprache“: Unterzeile „Sprache des Handys“)
static func phone_lang(loc := OS.get_locale()) -> String:   # z. B. „de_DE“, „pt_BR“, „en_US“
	var base := loc.replace("-", "_").get_slice("_", 0).to_lower()   # z. B. „de“
	if has(loc):
		return loc
	if base == "pt":
		return "pt_BR"
	if has(base):
		return base
	return FALLBACK


## Sprache beim ersten Start: die des Handys, wenn sie fertig ist (READY), sonst Englisch, solange auch das nicht
## fertig ist, Deutsch. Sprachen in der Vorschau wählt man nur von Hand.
static func device_lang(loc := OS.get_locale()) -> String:
	var want := phone_lang(loc)
	if usable(want) and want in READY:
		return want
	return FALLBACK if usable(FALLBACK) and FALLBACK in READY else SOURCE


## Sprache mit Übersetzungsdatei, aber noch nicht fertig (im Fenster „Sprache“ als Vorschau markiert)
static func is_preview(code: String) -> bool:
	return not code in READY


## Gibt es die Sprache im Spiel (Deutsch immer, sonst nur mit Übersetzungsdatei)?
static func usable(code: String) -> bool:
	return has(code) and (code == SOURCE or FileAccess.file_exists("res://data/lang_%s.json" % code))


## Sprachen für das Fenster „Sprache“: nur die mit Übersetzung, in der Reihenfolge von LANGS
static func available() -> Array:
	var out := []
	for l in LANGS:
		if usable(l[0]):
			out.append(l[0])
	return out


static func has(code: String) -> bool:
	for l in LANGS:
		if l[0] == code:
			return true
	return false


static func name_of(code: String) -> String:
	for l in LANGS:
		if l[0] == code:
			return l[1]
	return code


## Sprache wechseln und merken (Fenster „Sprache“); die Oberfläche baut der Aufrufer neu auf
static func choose(code: String) -> void:
	if not has(code):
		return
	if forced == "":
		var cfg := ConfigFile.new()
		cfg.set_value("sprache", "code", code)
		cfg.save(CFG)
	_apply(code)


static func _apply(code: String) -> void:
	lang = code
	if _tr:
		TranslationServer.remove_translation(_tr)
		_tr = null
	if code != SOURCE:
		_tr = GameTranslation.new()
		_tr.locale = code
		_tr.table = _load(code)
		_tr.fallback = _load(FALLBACK) if code != FALLBACK else {}
		_tr.build()
		_tr.log_all = _log_path != ""
		TranslationServer.add_translation(_tr)
	TranslationServer.set_locale(code)


## Beim Beenden des Spiels: Übersetzung abmelden. Sie ist ein Skript und darf das Skriptsystem nicht überleben,
## sonst stürzt das Spiel beim Schließen ab (gefunden am 21.12.2026 mit --sprache=en).
static func close() -> void:
	if _tr:
		if _tr.log_all:
			var file := FileAccess.open(_log_path, FileAccess.WRITE)
			file.store_string(JSON.stringify(_tr.log_seen, " "))
			file = FileAccess.open(_log_path + ".breite", FileAccess.WRITE)
			file.store_string(JSON.stringify(_fit_log, " "))
		TranslationServer.remove_translation(_tr)
		_tr = null


static func _load(code: String) -> Dictionary:
	var path := "res://data/lang_%s.json" % code
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}


## Text übersetzen (auch in statischen Funktionen und Daten-Klassen nutzbar)
static func t(s: String) -> String:
	if _tr == null or s == "":
		return s
	return _tr.lookup(s)


## Zahlen nach Landessitte: [Komma, Tausender-Trenner, Prozentzeichen]; was fehlt, steht wie im Deutschen
const NUMBERS := {"en": [".", ",", "%"], "fr": [",", "\u00a0", "\u00a0%"], "pl": [",", "\u00a0", "%"], "tr": [",", ".", "%"],
	"it": [",", ".", "%"], "pt_BR": [",", ".", "%"], "nl": [",", ".", "%"]}


## Trennzeichen der Sprache: 0 = Dezimalkomma, 1 = Tausender
static func sep(k: int) -> String:
	return (NUMBERS.get(lang, [",", ".", " %"]) as Array)[k]


## „1.5“ (aus dem Rechner) → „1,5“ in den Sprachen mit Dezimalkomma
static func dec(s: String) -> String:
	return s.replace(".", sep(0))


## Zahl mit Prozentzeichen: „30 %“, englisch „30%“, türkisch „%30“
static func percent(s: String) -> String:
	return "%" + s if lang == "tr" else s + sep(2)


## Nur mit --sprachlog: übersetzter Text, der im Mockup kleiner gezeichnet werden muss oder trotzdem übersteht.
## {Text: [Breite im Verhältnis zum Platz, Schriftgröße im Verhältnis zum Deutschen]}
static var _fit_log := {}


static func note_fit(s: String, wide: float, small: float) -> void:
	if _tr and _tr.log_all and (wide > 1.02 or small < 0.82):
		_fit_log[s] = [snappedf(wide, 0.01), snappedf(small, 0.01)]


## Großschreibung nach den Regeln der Sprache (türkisch: i → İ, ı → I)
static func upper(s: String) -> String:
	if lang == "tr":
		s = s.replace("i", "İ").replace("ı", "I")
	return s.to_upper()


## Vorsilbe der Welt („Frost-“) mit einem Namen verbinden. Die Übersetzung nennt mit „{}“ den Platz des Namens:
## „Frost {}“, „{} de givre“.
static func join_name(prefix: String, name: String) -> String:
	var p := t(prefix)
	name = upper(name.left(1)) + name.substr(1)
	return p.replace("{}", name) if p.contains("{}") else p + name


## Vorlage übersetzen und füllen: L.f("%s · Welle %d", [Name, 3]). Eingesetzte Texte (Namen von Welten, Monstern,
## Truhen …) werden mit übersetzt.
static func f(template: String, args: Variant) -> String:
	if _tr == null:
		return template % args
	if args is String:
		args = t(args)
	elif args is Array:
		args = (args as Array).map(func(a: Variant) -> Variant: return t(a) if a is String else a)
	var out := t(template) % args
	if _tr.log_all:
		_tr.log_seen[out] = "="   # fertig zusammengesetzt, keine Lücke
	return out
