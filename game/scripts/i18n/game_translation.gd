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
	if _cache.size() > 4000:
		_cache.clear()
	_cache[s] = out
	return out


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
