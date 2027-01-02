class_name MockView
extends Control
## Baut einen Bildschirm genau wie im Mockup auf (Vorlage: Design-Entwurf „Menü-Entwürfe Wurmloch“).
## Das Werkzeug tools/mock2game zerlegt jedes Mockup in ein Hintergrundbild, Knöpfe als einzelne
## Bilder und alle Texte (Schrift, Größe, Farbe, Schatten, Lage). Hier wird das wieder
## zusammengesetzt: auf 390 × 844 Mockup-Punkte gerechnet und auf den Bildschirm skaliert.
## Texte bleiben echte Texte (Werte wie Gold lassen sich austauschen), Knöpfe echte Knöpfe.

signal button_pressed(btn: Dictionary)

const W := 390.0
const H := 844.0

var screen := ""
var state := ""
var overlay := ""      # gesetzt: diese Ansicht ist ein Popup über einem Bildschirm
var data: Dictionary = {}
var s := 1.0
var off := Vector2.ZERO

var _fill: FillBands   # Ränder außerhalb des Mockups (anderes Seitenverhältnis), nur die Streifen
var _bg: TextureRect
var _bg_rows: RowBands   # durchsichtige Hintergründe: nur die Streifen mit Inhalt zeichnen
var _live_layer: Control
var _text_layer: Control
var _btn_layer: Control
var _buttons: Array[MockButton] = []
var _overrides := {}   # Text-Nummer -> neuer Text
var _hidden := {}      # Text-Nummer -> true
var _text_dx := {}   # waagerechte Verschiebung einzelner Texte (Mockup-Punkte)
var _colors := {}      # Text-Nummer -> andere Farbe (z. B. je Planet)
var _live := {}        # Live-Kennung -> Rect2 (Mockup-Punkte)
var _placed := {}      # Live-Kennung -> Control
var _live_info := {}   # Live-Kennung -> Daten aus dem Export (Bild, Drehung)
## Höhe des Mockups in Punkten: 844, bei langen Seiten zum Scrollen mehr (layout.json „size“)
var page_h := H
var grow_h := 0.0   # so viel höher als die Seite ist der Inhalt (ComicWindow.stretch): dann wird verkleinert
## Streifen oben, der frei bleibt (Selfie-Kamera im Handy-Bildschirm), in Bildschirmpunkten; setzt main.gd
static var safe_top := 0.0
## Größte Breite je Text (Mockup-Punkte): längere Werte werden kleiner geschrieben (Zahlen in der Kopfleiste)
var _fit_w := {}
var _centered := {}   # Texte, die um die Mitte ihres Mockup-Feldes stehen (auch wenn das Mockup sie links ausrichtet)

static var _layouts := {}


static func layout_of(screen_name: String) -> Dictionary:
	if not _layouts.has(screen_name):
		var path := "res://ui_mock/%s/layout.json" % screen_name
		var f := FileAccess.open(path, FileAccess.READ)
		_layouts[screen_name] = JSON.parse_string(f.get_as_text()) if f else {}
	return _layouts[screen_name]


func _init(screen_name := "", state_name := "main", overlay_name := "") -> void:
	screen = screen_name
	state = state_name
	overlay = overlay_name


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_fill = FillBands.new()
	_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill.modulate = Color(0.55, 0.55, 0.6)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.visible = overlay == ""
	add_child(_fill)
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	_bg_rows = RowBands.new()
	_bg_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg_rows)
	_live_layer = _plain()
	_text_layer = _plain()
	_text_layer.draw.connect(_draw_free_texts)
	_btn_layer = _plain()
	resized.connect(_layout)
	if screen != "":
		show_state(state)


func _plain() -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c


## Einen anderen Zustand des Bildschirms zeigen (z. B. „Rad dreht“), Ersetzungen bleiben.
func show_state(state_name: String) -> void:
	state = state_name
	var lay := layout_of(screen)
	if overlay != "":
		data = lay.get("overlays", {}).get(overlay, {})
	else:
		data = lay.get("states", {}).get(state_name, {})
	if overlay == "":
		page_h = float((lay.get("size", [W, H]) as Array)[1])
	var dir := "res://ui_mock/%s/" % screen
	var tex: Texture2D = load(dir + str(data.get("bg", ""))) if str(data.get("bg", "")) != "" else null
	if tex:
		TexCache.hold(dir + str(data["bg"]), tex)
	_bg.texture = tex
	_bg_rows.texture = tex
	_bg_rows.rows = data.get("bg_rows", [])
	_bg_rows.page_h = page_h
	_bg_rows.visible = not _bg_rows.rows.is_empty()
	_bg.visible = not _bg_rows.visible
	if overlay == "":
		_fill.rows = _bg_rows.rows
		_fill.page_h = page_h
		_fill.sides = _side_textures(dir, state_name)
		_fill.texture = tex
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	for b in data.get("buttons", []):
		var mb := MockButton.new()
		mb.view = self
		mb.info = b
		if str(b.get("img", "")) != "":
			mb.texture = load(dir + str(b["img"]))
			TexCache.hold(dir + str(b["img"]), mb.texture)
		_btn_layer.add_child(mb)
		_buttons.append(mb)
	# frei gesetzte Elemente (place_at) behalten ihre Lage, nur die des Mockups wechseln
	for id in _live.keys():
		if not str(id).begins_with("_frei_"):
			_live.erase(id)
	_live_info.clear()
	for l in data.get("live", []):
		var r: Array = l["rect"]
		_live[str(l["id"])] = Rect2(r[0], r[1], r[2], r[3])
		_live_info[str(l["id"])] = l
		if bool(l.get("badge", false)) and int(l.get("button", -1)) >= 0:
			for mb in _buttons:
				if int(mb.info["i"]) == int(l["button"]):
					mb.badge_rect = Rect2(r[0], r[1], r[2], r[3])
	_layout()


## Gemalte Fortsetzung des Bilds links und rechts (<zustand>_rand_l/_r.webp, tools/mock2game/rand_home.py), leer = keine
func _side_textures(dir: String, state_name: String) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for side in ["l", "r"]:
		var path := "%s%s_rand_%s.webp" % [dir, state_name, side]
		if screen == "" or not ResourceLoader.exists(path):
			return []
		out.append(load(path))
		TexCache.hold(path, out[-1])
	return out


func _layout() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	# Kamera-Aussparung oben freihalten (nur Bildschirme, die oben am Rand beginnen)
	var top := safe_top if global_position.y < 1.0 else 0.0
	var avail_h := maxf(1.0, size.y - top)
	s = minf(size.x / W, avail_h / (page_h + grow_h))
	off = Vector2((size.x - W * s) * 0.5, top + (avail_h - page_h * s) * 0.5)
	if overlay != "" and data.has("rect"):
		var br: Array = data["rect"]
		_bg.position = to_screen(Vector2(br[0], br[1]))
		_bg.size = Vector2(br[2], br[3]) * s
	else:
		_bg.position = off
		_bg.size = Vector2(W, page_h) * s
	_fill.inner = Rect2(_bg.position, _bg.size)
	_fill.queue_redraw()
	_bg_rows.position = _bg.position
	_bg_rows.size = _bg.size
	_bg_rows.queue_redraw()
	for b in _buttons:
		b.fit()
	for id in _placed.keys():
		var c: Control = _placed[id]
		if is_instance_valid(c) and _live.has(id):
			var r: Rect2 = _live[id]
			c.position = to_screen(r.position)
			c.size = r.size * s
			if c.has_meta("pivot_frac"):
				c.pivot_offset = c.size * (c.get_meta("pivot_frac") as Vector2)
	_text_layer.queue_redraw()


func to_screen(p: Vector2) -> Vector2:
	return off + p * s


# --- Texte ---------------------------------------------------------------------------------

## Texte über die Nummer oder den ursprünglichen Wortlaut finden
## Prüfung (--texte-pruefen): meldet Texte, die das Spiel ersetzen will, die es im Mockup aber nicht (mehr) gibt.
## So fiel am 03.12.2026 auf, dass die Erfolgsmeldung nach einem Neuexport immer „×10“ zeigte.
static var audit_texts := false
static var _audited := {}


func _find_text(key: Variant) -> int:
	if key is int:
		return key
	for t in data.get("texts", []):
		if str(t["text"]) == str(key):
			return int(t["i"])
	if audit_texts and not data.is_empty():
		var k := "%s/%s/%s: %s" % [screen, state, overlay, str(key)]
		if not _audited.has(k):
			_audited[k] = true
			print("TEXT FEHLT ", k)
	return -1


func set_text(key: Variant, value: String) -> void:
	var i := _find_text(key)
	if i < 0:
		return
	_overrides[i] = value
	_redraw_texts()


## Text höchstens max_w Mockup-Punkte breit zeichnen (sonst kleiner), z. B. Gold vor dem Plus-Knopf
func fit_text(key: Variant, max_w: float) -> void:
	var i := _find_text(key)
	if i < 0:
		return
	_fit_w[i] = max_w
	_redraw_texts()


## Ersetzten Text um die Mitte seines Mockup-Feldes setzen (statt links an den alten Wortlaut), z. B. Namen auf Karten
func center_text(key: Variant) -> void:
	var i := _find_text(key)
	if i < 0:
		return
	_centered[i] = true
	_redraw_texts()


func set_text_color(key: Variant, col: Color) -> void:
	var i := _find_text(key)
	if i < 0:
		return
	_colors[i] = col
	_redraw_texts()


## Einen Text waagerecht verschieben (Mockup-Punkte), z. B. „/s“ hinter eine breitere Zahl
func shift_text(key: Variant, dx: float) -> void:
	var i := _find_text(key)
	if i < 0 or is_equal_approx(float(_text_dx.get(i, 0.0)), dx):
		return
	_text_dx[i] = dx
	_redraw_texts()


func hide_text(key: Variant, hide := true) -> void:
	var i := _find_text(key)
	if i < 0:
		return
	if hide:
		_hidden[i] = true
	else:
		_hidden.erase(i)
	_redraw_texts()


func _redraw_texts() -> void:
	_text_layer.queue_redraw()
	for b in _buttons:
		b.queue_redraw()


func _draw_free_texts() -> void:
	for t in data.get("texts", []):
		if int(t["button"]) < 0:
			draw_text(_text_layer, t, off)  # Bildschirmpunkt von Mockup-(0,0)


## Fortlaufender Satz aus zwei Texten in einer Zeile (farbiger Anfang, dann der Rest): 1 = Anfang, 2 = Rest, 0 = keins.
## Nur für Übersetzungen: beide werden an ihrer Nahtstelle ausgerichtet, damit sie sich nicht überlappen.
func _inline_part(t: Dictionary) -> int:
	var texts: Array = data.get("texts", [])
	var at := texts.find(t)
	if at < 0 or str(t.get("align", "center")) != "center":
		return 0
	for step in [1, -1]:
		if at + step < 0 or at + step >= texts.size():
			continue
		var a: Dictionary = t if step == 1 else texts[at - 1]
		var b: Dictionary = texts[at + 1] if step == 1 else t
		if a["lines"].size() != 1 or b["lines"].is_empty() or int(a["button"]) >= 0 or int(b["button"]) >= 0:
			continue
		var ra: Array = a["lines"][0]["rect"]
		var rb: Array = b["lines"][0]["rect"]
		if absf(float(ra[1]) - float(rb[1])) < 1.5 and absf(float(ra[0]) + float(ra[2]) - float(rb[0])) < 1.0:
			return 1 if step == 1 else 2
	return 0


## Feste Breite aus TRANSLATED_ROOM für den Text im Spiel oder seinen Wortlaut im Mockup, 0 = keine
func _tight_room(t: Dictionary) -> float:
	var own := str(_overrides.get(int(t["i"]), ""))
	if TRANSLATED_ROOM.has(own):
		return TRANSLATED_ROOM[own]
	var src := str(t["text"]) if t.has("text") else (str(t["lines"][0]["text"]) if t["lines"].size() == 1 else "")
	return float(TRANSLATED_ROOM.get(src, 0.0))


## Kleine Schriften der Mockups anheben, damit sie auf dem Handy gut lesbar sind (Tester-Rückmeldung, freigegeben
## 02.01.2027). Felder und Bilder bleiben gleich groß. Ganz kleine Zeilen stehen in engen Kästchen und wachsen nur auf
## 10, gesperrte Überschriften auf 11, alles andere auf 12 Mockup-Punkte. Selbst gezeichnete Texte (MockPaint.text)
## nennen ihre Größe selbst, denn viele werden dort an ihren Platz angepasst.
static func readable(size: float, letter_spacing := 0.0) -> float:
	if size >= 12.0:
		return size
	if size < 9.5:
		return maxf(size, 10.0)
	return maxf(size, 11.0) if letter_spacing > 0.0 and size < 11.0 else 12.0


## Einen Mockup-Text zeichnen; origin = Bildschirmpunkt, der Mockup-Punkt (0,0) entspricht
func draw_text(ci: CanvasItem, t: Dictionary, origin: Vector2) -> void:
	var i := int(t["i"])
	if _hidden.has(i):
		return
	origin.x += float(_text_dx.get(i, 0.0)) * s
	var lines: Array = t["lines"]
	if lines.is_empty():
		return
	# Übersetzung (scripts/i18n/lang.gd): ganzer Text auf einmal, danach auf die Zeilen des Mockups verteilt
	var translated := false
	if not _overrides.has(i) and t.has("text"):
		var src := str(t["text"])
		var tt := L.t(src)
		if tt != src:
			translated = true
			lines = _rewrap(tt, lines)
	if _overrides.has(i):
		var ov := str(_overrides[i])
		var ot := L.t(ov)
		translated = ot != ov
		var parts: PackedStringArray = ot.split("\n")
		if parts.size() > 1 and parts.size() == lines.size():
			var nl := []
			for k in parts.size():
				nl.append({"rect": lines[k]["rect"], "text": parts[k]})
			lines = nl
		elif lines.size() > 1:
			# mehrere Zeilen im Mockup, eine im Spiel: mittig über alle Zeilen
			var r0: Array = lines[0]["rect"]
			var r1: Array = lines[lines.size() - 1]["rect"]
			var x0 := minf(r0[0], r1[0])
			var x1 := maxf(r0[0] + r0[2], r1[0] + r1[2])
			lines = [{"rect": [x0, (r0[1] + r1[1]) * 0.5, x1 - x0, r0[3]], "text": " ".join(parts)}]
		else:
			lines = [{"rect": lines[0]["rect"], "text": " ".join(parts)}]
	var pt := float(t["size"])
	if int(t.get("i", -1)) >= 0:
		pt = readable(pt, float(t.get("ls", 0.0)))
	var fs := maxi(1, roundi(pt * s))
	var font := MockFonts.font(str(t["family"]), int(t["weight"]), roundi(float(t.get("ls", 0.0)) * s))
	var col: Color = _colors.get(i, MockFonts.color(str(t["color"])))
	col.a *= float(t.get("opacity", 1.0))
	var align := str(t.get("align", "center"))
	var in_button := int(t["button"]) >= 0
	var rot := float(t.get("rot", 0.0))
	var sh := MockFonts.shadows(str(t.get("shadow", "")))
	if absf(rot) > 0.1:
		var r0: Array = lines[0]["rect"]
		var c0 := origin + Vector2(r0[0] + r0[2] * 0.5, r0[1] + r0[3] * 0.5) * s
		ci.draw_set_transform(c0, deg_to_rad(rot), Vector2.ONE)
		origin -= c0
	# Überschrift, die im Mockup mittig steht (dort aber links ausgerichtet ist): Übersetzung um dieselbe Mitte
	var mid_title := false
	# Text neben einem Zeichen in einem breiten Knopf (Zeile in den Einstellungen): links bündig lassen
	var row_left := false
	if L.lang != "de" and align in ["start", "left"] and not _centered.has(i):
		var r1: Array = lines[0]["rect"]
		var mid := float(r1[0]) + float(r1[2]) * 0.5
		mid_title = not in_button and lines.size() == 1 and (absf(mid - W * 0.5) <= 12.0 and float(t["size"]) >= 15.0)
		if in_button:
			for b in data.get("buttons", []):
				if int(b["i"]) == int(t["button"]):
					row_left = absf(float(b["rect"][0]) + float(b["rect"][2]) * 0.5 - mid) > 16.0
	if translated and lines.size() > 1 and not _fit_w.has(i):
		# mehrere Zeilen: alle gleich groß, gemessen an der breitesten Zeile des Mockups
		var bw := 0.0
		for ln in lines:
			bw = maxf(bw, float(ln["rect"][2]))
		var fmin := maxi(6, roundi(fs * 0.7))
		for ln in lines:
			while fs > fmin and font.get_string_size(str(ln["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > bw * TRANSLATED_SLACK * s:
				fs -= 1
	var inline := _inline_part(t) if translated and rot == 0.0 else 0
	for ln in lines:
		var r: Array = ln["rect"]
		var txt := str(ln["text"])
		var line_tr := translated
		if not translated and not _overrides.has(i):
			# Texte ohne Gesamtwortlaut: Zeile für Zeile übersetzen
			var lt := L.t(txt)
			if lt != txt:
				txt = lt
				line_tr = true
		var rect := Rect2(origin + Vector2(r[0], r[1]) * s, Vector2(r[2], r[3]) * s)
		var fs0 := fs
		if _fit_w.has(i):
			var max_px := float(_fit_w[i]) * s
			while fs > 6 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_px:
				fs -= 1
		elif line_tr and not _is_stars(txt) and not (translated and lines.size() > 1):
			# übersetzt und breiter als der deutsche Text: etwas Luft lassen, dann kleiner (höchstens auf 70 %)
			var tight := _tight_room(t) * s
			var max_t := tight if tight > 0.0 else rect.size.x * (1.1 if mid_title else TRANSLATED_SLACK)
			while fs > maxi(6, roundi(fs0 * (0.6 if tight > 0.0 else 0.7))) and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_t:
				fs -= 1
		var joined := inline == 1 or (inline == 2 and is_same(ln, lines[0]))
		if joined:
			var room := rect.size.x - (3.0 * s if inline == 1 else 0.0)
			while fs > maxi(6, roundi(fs0 * 0.7)) and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
				fs -= 1
		var asc := font.get_ascent(fs)
		var desc := font.get_descent(fs)
		var base_y := rect.position.y + (rect.size.y - (asc + desc)) * 0.5 + asc
		if _is_stars(txt):
			_draw_stars(ci, txt, rect, col, sh)
			continue
		var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if line_tr:
			var room := (float(_fit_w[i]) * s if _fit_w.has(i) else (_tight_room(t) if _tight_room(t) > 0.0 else float(r[2]) * TRANSLATED_SLACK) * s) if lines.size() == 1 else W * s
			L.note_fit(txt, tw / maxf(room, 1.0), fs / maxf(1.0, float(t["size"]) * s))
		var x := rect.position.x + (rect.size.x - tw) * 0.5
		if joined:
			x = rect.end.x - 3.0 * s - tw if inline == 1 else rect.position.x
		elif row_left:
			x = rect.position.x
		elif not in_button and not mid_title and (_overrides.has(i) or line_tr) and not _centered.has(i):
			if align in ["start", "left"]:
				x = rect.position.x
			elif align in ["end", "right"]:
				x = rect.end.x - tw
		var p := Vector2(x, base_y)
		for d in sh:
			var sc: Color = d[0]
			sc.a *= col.a
			var blur: float = d[2]
			if blur > 1.0:
				ci.draw_string_outline(font, p + d[1] * s, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, roundi(blur * s * 0.7)), Color(sc, sc.a * 0.6))
			else:
				ci.draw_string(font, p + d[1] * s, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, sc)
		ci.draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		fs = fs0
	if absf(rot) > 0.1:
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Übersetzte Texte dürfen so viel breiter sein als der deutsche im Mockup, bevor sie kleiner werden
const TRANSLATED_SLACK := 1.2

## Texte, neben denen im Mockup gleich etwas anderes steht (Knopf, Rand, Schildkante): so breit darf eine Übersetzung
## höchstens werden (Mockup-Punkte), gesucht über den deutschen Wortlaut im Spiel oder im Mockup
const TRANSLATED_ROOM := {
	"+50 % Gold & Heldenkarten": 138.0, "4 statt 3 Karten zur Wahl": 138.0, "1× AM TAG": 56.0,
	"WOCHEN-EVENT": 104.0, "noch 160 bis Stufe 4": 110.0, "+1, bis 20 je Level": 101.0,
	"GRATIS-TRUHE · CHANCEN": 222.0, "HELDENTRUHE · CHANCEN": 222.0, "SILBERTRUHE · CHANCEN": 217.0,
	"GOLDTRUHE · CHANCEN": 212.0, "Stufe 2": 48.0, "TROSTPREIS": 104.0, "KAMPF": 74.0, "NOCHMAL": 118.0, "NEU": 32.0,
	"Werkstatt": 200.0, "HELD": 38.0, "GEKAUFT": 72.0, "GEHOLT": 72.0, "AKTIV": 72.0, "wird gesucht …": 92.0,
}


## Übersetzten Text auf so viele Zeilen verteilen, wie das Mockup hat (möglichst gleich lang, Wörter bleiben ganz)
static func _rewrap(text: String, lines: Array) -> Array:
	var n := lines.size()
	var parts: PackedStringArray = text.split("\n")
	if n <= 1 or parts.size() == n:
		if n <= 1:
			return [{"rect": lines[0]["rect"], "text": " ".join(parts)}]
		var out := []
		for k in n:
			out.append({"rect": lines[k]["rect"], "text": parts[k]})
		return out
	var words := " ".join(parts).split(" ", false)
	var total := 0
	for w in words:
		total += w.length() + 1
	var out := []
	var cur := ""
	var k := 0
	var done := 0
	for wi in words.size():
		var w: String = words[wi]
		var left_lines := n - k
		var target := float(total - done) / float(left_lines)
		if cur != "" and k < n - 1 and (cur.length() + 1 + w.length() * 0.5) > target:
			out.append({"rect": lines[k]["rect"], "text": cur})
			done += cur.length() + 1
			k += 1
			cur = w
		else:
			cur = w if cur == "" else cur + " " + w
	out.append({"rect": lines[mini(k, n - 1)]["rect"], "text": cur})
	return out


func _is_stars(txt: String) -> bool:
	if txt.is_empty():
		return false
	for ch in txt:
		if ch != "★" and ch != "☆":
			return false
	return true


## Sterne selbst zeichnen (die Schriften haben kein Sternzeichen)
func _draw_stars(ci: CanvasItem, txt: String, rect: Rect2, col: Color, sh: Array) -> void:
	var n := txt.length()
	var r := rect.size.y * 0.42
	var step := rect.size.x / float(n)
	for k in n:
		var c := Vector2(rect.position.x + step * (k + 0.5), rect.position.y + rect.size.y * 0.52)
		var pts := PackedVector2Array()
		for j in 10:
			var rr := r if j % 2 == 0 else r * 0.45
			pts.append(c + Vector2.from_angle(-PI * 0.5 + j * PI / 5.0) * rr)
		for d in sh:
			if float(d[2]) <= 1.0:
				var moved := PackedVector2Array()
				for q in pts:
					moved.append(q + d[1] * s)
				ci.draw_colored_polygon(moved, d[0])
		ci.draw_colored_polygon(pts, col if txt[k] == "★" else Color(col, col.a * 0.35))


# --- Knöpfe --------------------------------------------------------------------------------

func buttons() -> Array[MockButton]:
	return _buttons


## Knopf über Ziel („#shop“, „Missionen.dc.html“), Handlungsnamen oder Beschriftung finden
func button(key: String) -> MockButton:
	for b in _buttons:
		var i: Dictionary = b.info
		if str(i.get("href", "")) == key or str(i.get("on", "")) == key or str(i.get("label", "")) == key:
			return b
	for b in _buttons:
		for t in b.texts():
			if str(t["text"]) == key:
				return b
	return null


func texts_of_button(i: int) -> Array:
	var out := []
	for t in data.get("texts", []):
		if int(t["button"]) == i:
			out.append(t)
	return out


# --- Live-Elemente (stellt das Spiel selbst dar) -------------------------------------------

func live_rect(id: String) -> Rect2:
	return _live.get(id, Rect2())


## Bild eines Live-Elements (falls beim Export mit aufgenommen) als TextureRect an seiner Stelle;
## der Drehpunkt liegt in der Mitte des Elements (z. B. für das Glücksrad).
func live_image(id: String, front := false) -> TextureRect:
	var l: Dictionary = _live_info.get(id, {})
	if str(l.get("img", "")) == "":
		return null
	var tr := TextureRect.new()
	tr.texture = load("res://ui_mock/%s/%s" % [screen, l["img"]])
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ir: Array = l["img_rect"]
	var r := Rect2(ir[0], ir[1], ir[2], ir[3])
	place_at(tr, r, front)
	var lr: Rect2 = _live[id]
	tr.set_meta("pivot_frac", (lr.get_center() - r.position) / r.size)
	tr.pivot_offset = tr.size * (tr.get_meta("pivot_frac") as Vector2)
	return tr


## Ein Popup über diesem Bildschirm öffnen; schließt sich über close_overlay()
func open_overlay(name: String) -> MockView:
	var v := MockView.new(screen, state, name)
	add_child(v)
	v.button_pressed.connect(func(b: Dictionary) -> void: button_pressed.emit(b))
	v.modulate.a = 0.0
	v.create_tween().tween_property(v, "modulate:a", 1.0, 0.15)
	return v


func close_overlay(v: MockView) -> void:
	if is_instance_valid(v):
		v.queue_free()


## Ein eigenes Element an die Stelle eines Live-Elements aus dem Mockup setzen
func place(id: String, c: Control, front := false) -> void:
	if not _live.has(id):
		return
	_placed[id] = c
	(_btn_layer if front else _live_layer).add_child(c)
	var r: Rect2 = _live[id]
	c.position = to_screen(r.position)
	c.size = r.size * s


## Etwas frei an Mockup-Koordinaten setzen (Rechteck in Mockup-Punkten)
func place_at(c: Control, r: Rect2, front := false) -> void:
	var id := "_frei_%d" % _placed.size()
	_live[id] = r
	_placed[id] = c
	(_btn_layer if front else _live_layer).add_child(c)
	c.position = to_screen(r.position)
	c.size = r.size * s


## Hintergrund für die Ränder, die das Mockup bei anderem Seitenverhältnis frei lässt: dasselbe Bild
## bildschirmfüllend, aber nur in den Streifen außerhalb des Mockups gezeichnet (nicht noch einmal unter
## dem ganzen Bild – das kostet auf dem Handy eine volle Bildschirmfläche pro Bild).
## Schmale Streifen links und rechts (bis SEAMLESS des Bildschirms) setzen stattdessen den Rand des Bildes fort,
## ohne Abdunklung: Auf Handys mit Kamera-Aussparung wird das Mockup etwas schmaler als der Bildschirm, und die
## abgedunkelte Kopie stand dort wie ein zweiter Hintergrund hinter dem ersten (Meldung 10.12.2026).
class FillBands:
	extends Control
	const SEAMLESS := 0.07
	var texture: Texture2D:
		set(v):
			texture = v
			queue_redraw()
	var inner := Rect2()
	## Streifen-Hintergrund (RowBands): [[oben, unten, Lage im Bild, Höhe im Bild], …] in Mockup-Punkten, leer = ganzes Bild
	var rows: Array = []
	var page_h := H
	## Gemalte Fortsetzung links und rechts (MockView._side_textures): nichts wird gespiegelt, Planeten laufen über den Rand
	var sides: Array[Texture2D] = []
	## So viele Bildpunkte liegen die gemalten Streifen unter dem Bild (rand_home.py, UNTER)
	const UNDER := 3.0
	## Breite Ränder leer lassen: im Kampf liegt dort das Schlachtfeld, das Anzeigebild enthält nur einzelne Teile
	var leer := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Sind die Streifen links und rechts so schmal, dass der Bildrand einfach weiterlaufen kann?
	func seamless_sides() -> bool:
		var gap := maxf(inner.position.x, size.x - inner.end.x)
		return inner.size != Vector2.ZERO and gap > 0.5 and gap <= size.x * SEAMLESS

	func _draw() -> void:
		if texture == null or size.x <= 0.0 or size.y <= 0.0:
			return
		var ts := texture.get_size()
		var k := maxf(size.x / ts.x, size.y / ts.y)
		var cover := Rect2((size - ts * k) * 0.5, ts * k)
		var bands: Array[Rect2] = []
		var seamless := seamless_sides()
		if inner.size == Vector2.ZERO:
			bands.append(Rect2(Vector2.ZERO, size))
		else:
			if inner.position.y > 0.5:
				_draw_top(ts, inner.position.y + 1.0)
			if inner.end.y < size.y - 0.5:
				bands.append(Rect2(0, inner.end.y - 1.0, size.x, size.y - inner.end.y + 1.0))
			if seamless:
				_draw_sides(ts)
			else:
				if inner.position.x > 0.5:
					bands.append(Rect2(0, inner.position.y, inner.position.x + 1.0, inner.size.y))
				if inner.end.x < size.x - 0.5:
					bands.append(Rect2(inner.end.x - 1.0, inner.position.y, size.x - inner.end.x + 1.0, inner.size.y))
		for b in ([] if leer else bands):
			draw_texture_rect_region(texture, b, Rect2((b.position - cover.position) / k, b.size / k))

	## Schmale Streifen links und rechts: den Bildrand gespiegelt fortsetzen (bei Streifen-Hintergründen je Streifen),
	## Kante an Kante ohne Sprung, damit Himmel und Planeten bis zum Bildschirmrand laufen. Gespiegelt werden nur die
	## äußersten EDGE Mockup-Punkte, bei breiteren Streifen hin und her: Knöpfe und Felder, die im Bild weiter innen
	## liegen, erscheinen so nie doppelt. (Die Randspalte bloß zu verlängern zieht Planeten zu Schlieren.)
	const EDGE := 8.0

	func _draw_sides(ts: Vector2) -> void:
		var undim := Color(1.0 / modulate.r, 1.0 / modulate.g, 1.0 / modulate.b, 1.0)
		if sides.size() == 2:
			var kb := inner.size.x / ts.x   # Bildschirmpunkte je Bildpunkt
			for side in 2:
				var wide := sides[side].get_width() * kb
				var x := inner.position.x + UNDER * kb - wide if side == 0 else inner.end.x - UNDER * kb
				draw_texture_rect(sides[side], Rect2(x, inner.position.y, wide, inner.size.y), false, undim)
			return
		var parts: Array = []   # [oben auf dem Bildschirm, Höhe, oben im Bild, Höhe im Bild]
		if rows.is_empty():
			parts.append([inner.position.y, inner.size.y, 0.0, ts.y])
		else:
			var kx := ts.x / W
			var sc := inner.size.y / page_h
			for r in rows:
				var y0 := float(r[0])
				var y1 := float(r[1])
				var src_y := float(r[2]) if r.size() > 2 else y0
				var src_h := float(r[3]) if r.size() > 3 else y1 - y0
				parts.append([inner.position.y + y0 * sc, (y1 - y0) * sc, src_y * kx, src_h * kx])
		var px := inner.size.x / W        # Bildschirmpunkte je Mockup-Punkt
		var tw := EDGE * ts.x / W         # Breite des Randstücks im Bild
		var step := EDGE * px             # … und auf dem Bildschirm
		for side in 2:
			var gap := inner.position.x if side == 0 else size.x - inner.end.x
			if gap <= 0.5:
				continue
			# Das Bild liegt auf ganzen Bildschirmpunkten, der Streifen nicht: die Randspalte darunterlegen, sonst bleibt
			# an der Naht eine feine dunkle Linie (Meldung 23.12.2026)
			for p in parts:
				draw_texture_rect_region(texture, Rect2((inner.position.x if side == 0 else inner.end.x) - 1.5, p[0], 3.0, p[1]),
					Rect2(0.0 if side == 0 else ts.x - 1.0, p[2], 1.0, p[3]), undim)
			var n := int(ceil(gap / step))
			for i in n:
				# Stück i liegt i Schritte außerhalb des Mockups; gerade Stücke gespiegelt, ungerade wie im Bild
				var flip := i % 2 == 0
				var near := (inner.position.x - i * step) if side == 0 else (inner.end.x + i * step)
				var dir := -1.0 if side == 0 else 1.0
				# x-Achse des Stücks: 0 = Bildrand (Spalte 0 bzw. die letzte), step = EDGE Punkte weiter innen
				var origin := near if flip else near + dir * step
				var sx := -1.0 if flip else 1.0
				draw_set_transform(Vector2(origin, 0), 0.0, Vector2(sx, 1))
				var src_x := 0.0 if side == 0 else ts.x - tw
				for p in parts:
					if side == 0:
						draw_texture_rect_region(texture, Rect2(0, p[0], step + 0.5, p[1]), Rect2(src_x, p[2], tw, p[3]), undim)
					else:
						draw_texture_rect_region(texture, Rect2(-step - 0.5, p[0], step + 0.5, p[1]), Rect2(src_x, p[2], tw, p[3]), undim)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	## Streifen über dem Mockup (Kamera-Aussparung, MockView.safe_top): die oberste Bildzeile nach oben verlängern,
	## damit der Hintergrund dort einfach weiterläuft. Nicht das Bild selbst, sonst stünde die Kopfleiste des
	## Bildes noch einmal verschwommen dahinter (Meldung 23.11.2026). Ohne die Abdunklung der übrigen Ränder.
	func _draw_top(ts: Vector2, h: float) -> void:
		var undim := Color(1.0 / modulate.r, 1.0 / modulate.g, 1.0 / modulate.b, 1.0)
		var y := 1.0
		draw_texture_rect_region(texture, Rect2(inner.position.x, 0, inner.size.x, h), Rect2(0, y, ts.x, 1), undim)
		if inner.position.x > 0.5:
			draw_texture_rect_region(texture, Rect2(0, 0, inner.position.x + 1.0, h), Rect2(0, y, 1, 1), undim)
		if inner.end.x < size.x - 0.5:
			draw_texture_rect_region(texture, Rect2(inner.end.x - 1.0, 0, size.x - inner.end.x + 1.0, h), Rect2(ts.x - 1, y, 1, 1), undim)


## Durchsichtiger Hintergrund, der nur in einigen Streifen Inhalt hat (Kopf- und Reiterleiste):
## nur diese Streifen zeichnen. rows = [[oben, unten, Lage im Bild], …] in Mockup-Punkten; das Bild
## enthält die Streifen untereinander (tools/mock2game/bg_rows.py). Ein vierter Wert ist die Höhe im Bild, wenn sie
## von der Höhe auf dem Bildschirm abweicht (gedehnter Streifen: Fenster, die mit ihrem Text wachsen, ComicWindow).
class RowBands:
	extends Control
	var texture: Texture2D
	var rows: Array = []
	var page_h := H

	func _draw() -> void:
		if texture == null or size.x <= 0.0:
			return
		var ts := texture.get_size()
		var k := ts.x / W   # Bildpunkte je Mockup-Punkt (die Breite bleibt beim Verkleinern gleich)
		var sc := size.y / page_h
		for r in rows:
			var y0 := float(r[0])
			var y1 := float(r[1])
			var src_y := float(r[2]) if r.size() > 2 else y0
			var src_h := float(r[3]) if r.size() > 3 else y1 - y0
			draw_texture_rect_region(texture, Rect2(0, y0 * sc, size.x, (y1 - y0) * sc), Rect2(0, src_y * k, ts.x, src_h * k))


class MockButton:
	extends Control
	## Ein Knopf aus dem Mockup: sein Bild, seine Texte, drückt sich beim Antippen leicht ein.
	var view: MockView
	var info: Dictionary
	var texture: Texture2D
	var enabled := true
	var badge := false:
		set(v):
			badge = v
			queue_redraw()
	var badge_rect := Rect2()   # Lage des roten Punkts im Mockup (Mockup-Punkte)
	## Beschriftung aus einem anderen Export-Zustand (z. B. Schalter „Aus“ statt „An“, ComicWindow.look_like); leer = die
	## Texte des gezeigten Zustands
	var alt_texts: Array = []
	## Eigene Zeichnung des Knopfbilds (Knopf, origin) statt des Bilds aus dem Mockup, z. B. schmaler (HeroBoard)
	var draw_body := Callable()
	var _down := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func texts() -> Array:
		return alt_texts if not alt_texts.is_empty() else view.texts_of_button(int(info["i"]))

	func fit() -> void:
		var hit: Array = info["rect"]
		position = view.to_screen(Vector2(hit[0], hit[1]))
		size = Vector2(hit[2], hit[3]) * view.s
		pivot_offset = size * 0.5
		queue_redraw()

	func _draw() -> void:
		var hit: Array = info["rect"]
		var origin := -Vector2(hit[0], hit[1]) * view.s
		if draw_body.is_valid():
			draw_body.call(self, origin)
		elif texture and info.has("img_rect"):
			var ir: Array = info["img_rect"]
			draw_texture_rect(texture, Rect2(origin + Vector2(ir[0], ir[1]) * view.s, Vector2(ir[2], ir[3]) * view.s), false)
		for t in texts():
			view.draw_text(self, t, origin)
		if badge:
			var br := badge_rect if badge_rect.size != Vector2.ZERO else Rect2(hit[0] + hit[2] - 10.0, hit[1] - 2.0, 12.0, 12.0)
			var p := origin + br.get_center() * view.s
			var r := br.size.x * 0.5 * view.s
			draw_circle(p, r, Color(1, 1, 1))
			draw_circle(p, r - 2.0 * view.s, Color(1.0, 0.23, 0.19))

	func _gui_input(e: InputEvent) -> void:
		var press := false
		var release := false
		if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			press = e.pressed
			release = not e.pressed
		if press and enabled:
			_down = true
			_squash(0.93)
			accept_event()
		elif release and _down:
			_down = false
			_squash(1.0)
			accept_event()
			if Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
				view.button_pressed.emit(info)

	func _squash(to: float) -> void:
		var tw := create_tween()
		tw.tween_property(self, "scale", Vector2.ONE * to, 0.08)
