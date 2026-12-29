class_name GameTranslation
extends Translation
## Übersetzung für eine Sprache (siehe L): Tabelle deutsch → Zielsprache, Englisch als Rückfall, Zahlen-Vorlagen.

## deutscher Text → Übersetzung in der gewählten Sprache
var table := {}
## deutscher Text → Englisch (wenn ein Text in der Zielsprache fehlt)
var fallback := {}

## Vorlagen nur mit Zahlen-Platzhaltern (%d, %.1f, %02d), nach ihrer Zahlen-Form: „Welle # / #“ → [Übersetzung]
var _num := {}
var _cache := {}
## Nur mit --sprachlog=<Datei>: alles, was beim Übersetzen angefragt wurde (deutsch → Ergebnis), für tools/i18n_luecken.py
var log_all := false
var log_seen := {}
static var _re_num: RegEx
static var _re_ph: RegEx


func build() -> void:
	if _re_num == null:
		_re_num = RegEx.create_from_string("\\d+(?:[.,]\\d+)?")
		_re_ph = RegEx.create_from_string("%[-+ 0#]*\\d*(?:\\.\\d+)?[dfi]")
	for src in [fallback, table]:   # Zielsprache zuletzt, damit sie gewinnt
		for k in src.keys():
			var key := str(k)
			if not key.contains("%") or key.contains("%s"):
				continue
			var norm := _re_ph.sub(key, "#", true)
			if norm.contains("%") or not RegEx.create_from_string("\\pL").search(norm):
				continue
			_num[norm] = str(src[k])


func _get_message(src_message: StringName, _context: StringName) -> StringName:
	return StringName(lookup(String(src_message)))


func lookup(s: String) -> String:
	if _cache.has(s):
		return _cache[s]
	var out := _find(s)
	if RULES.has(locale):
		if _re_for != locale:
			_re_for = locale
			_re_rules = (RULES[locale] as Array).map(func(r: Array) -> Array: return [RegEx.create_from_string(r[0]), r[1]])
		out = _local_numbers(out)
	if log_all:
		log_seen[s] = out
	if _cache.size() > 4000:
		_cache.clear()
	_cache[s] = out
	return out


## Preise, Mengen und Prozente stehen im Code deutsch („1,99 €“, „1.200“, „4,5“, „50 %“). Hier je Sprache, was anders ist:
## englisch „€1.99“, „1,200“, „4.5“, „50%“; französisch und polnisch „1 200“; türkisch „%50“. Spanisch wie deutsch.
const NBSP := "\u00a0"
const RULES := {
	"en": [["(\\d+),(\\d\\d) €", "€$1.$2"], ["(\\d) %", "$1%"], ["(\\d),(\\d{1,2})(?!\\d)", "$1.$2"],
		["(?<![\\d.])(\\d{1,3})\\.(\\d{3})(?![\\d.])", "$1,$2"]],
	"fr": [["(\\d) %", "$1" + NBSP + "%"], ["(?<![\\d.])(\\d{1,3})\\.(\\d{3})(?![\\d.])", "$1" + NBSP + "$2"]],
	"pl": [["(\\d) %", "$1%"], ["(?<![\\d.])(\\d{1,3})\\.(\\d{3})(?![\\d.])", "$1" + NBSP + "$2"]],
	"it": [["(\\d) %", "$1%"]], "pt_BR": [["(\\d) %", "$1%"]], "nl": [["(\\d) %", "$1%"]],
	"tr": [["(?<![\\d.,%])(\\d[\\d.,]*) %", "%$1"]],
}
static var _re_rules := []
static var _re_for := ""


static func _local_numbers(s: String) -> String:
	for r in _re_rules:
		if s.contains("€") or s.contains("%") or s.contains(",") or s.contains("."):
			s = (r[0] as RegEx).sub(s, r[1], true)
	return s


func _find(s: String) -> String:
	if table.has(s):
		return table[s]
	if fallback.has(s):
		return fallback[s]
	# Zahlen im Text: über die Vorlage suchen und die Zahlen der Reihe nach wieder einsetzen
	if _num.is_empty() or _re_num.search(s) == null:
		return s
	var nums: Array[String] = []
	for m in _re_num.search_all(s):
		nums.append(m.get_string())
	var norm := _re_num.sub(s, "#", true)
	if not _num.has(norm):
		return s
	var tpl: String = _num[norm]
	var i := 0
	var out := ""
	var last := 0
	for m in _re_ph.search_all(tpl):
		out += tpl.substr(last, m.get_start() - last)
		out += nums[i] if i < nums.size() else ""
		i += 1
		last = m.get_end()
	return out + tpl.substr(last)
