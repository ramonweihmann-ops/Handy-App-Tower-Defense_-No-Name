class_name ComicWindow
extends MockScreen
## Fenster im Comic-Stil nach den freigegebenen Mockups der Arbeitsfläche „Menü-Entwürfe Wurmloch“ (Reihen „Profil und
## Einstellungen · neu“ und „Fenster im neuen Stil“, Dezember 2026): goldener Rahmen mit Kopfleiste und X, helle Karten.
## Der Export (tools/mock2game, cfg/profil.json usw.) enthält nur den Rahmen; dahinter liegt das Menü bzw. der Kampf
## weichgezeichnet und abgedunkelt wie im Mockup.
## Gemeinsam für alle Fenster: Schließen, Wechsel zu einem anderen Fenster (ersetzt das offene, wie früher die Dialoge),
## Schalter und Knöpfe im Aussehen eines zweiten Export-Zustands (look_like), Texte mit Zeilenumbruch (write) und
## Fenster, die mit ihrem Text in der Höhe wachsen (stretch).

## Abdunklung wie im Mockup: rgba(8, 6, 24, 0.62) über dem weichgezeichneten Bild
const SHADE := Color(8 / 255.0, 6 / 255.0, 24 / 255.0, 0.62)

## Nummern der Texte, die look_like aus einem anderen Zustand übernimmt (ALT_TEXT + Nummer dort)
const ALT_TEXT := 700000

## So weit reicht der weiche Schatten im Hintergrundbild über den goldenen Rahmen hinaus (Mockup-Punkte)
const SHADOW_TOP := 19.0
const SHADOW_BOTTOM := 55.0

var _shade: ColorRect
var _free := {}   # Text-Nummer im Mockup -> eigener Text mit Zeilenumbruch (write)


func _init(screen_name: String, m: MainMenu, state_name := "main") -> void:
	super(screen_name, m)
	state = state_name


func _ready() -> void:
	super()
	_fill.visible = false
	_shade = ColorRect.new()
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/hintergrund_weich.gdshader")
	mat.set_shader_parameter("shade", SHADE)
	_shade.material = mat
	add_child(_shade)
	move_child(_shade, 0)
	resized.connect(_blur)
	_blur()
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.12)


func _blur() -> void:
	(_shade.material as ShaderMaterial).set_shader_parameter("radius", 4.0 * maxf(s, 1.0))


## Standard der Fenster: X und „Main.dc.html“ schließen, ein anderes Mockup öffnet dieses Fenster an Stelle des offenen.
## Die Fenster überschreiben handle() und rufen am Ende super(b) für alles Übrige.
func handle(b: Dictionary) -> bool:
	var href := str(b.get("href", ""))
	if str(b.get("label", "")) == "Schließen" or href == "Main.dc.html":
		close()
		return true
	if href.ends_with(".dc.html"):
		go(href)
		return true
	return true   # nichts anderes (kein „Kommt bald“ für Schalter ohne Ziel)


func close() -> void:
	if menu:
		menu.close_board(self)
	else:
		queue_free()


## Dieses Fenster schließen und ein anderes öffnen (z. B. Profil -> Kontoname)
func go(href: String) -> void:
	var m := menu
	close()
	if m:
		m.open_board(href)


## Wurde der Knopf key (Ziel, Handlung, Name oder Beschriftung, siehe MockView.button) gedrückt?
func is_btn(b: Dictionary, key: String) -> bool:
	var mb := button(key)
	return mb != null and int(mb.info["i"]) == int(b.get("i", -1))


## Knopf gesperrt zeigen (blass, ohne Wirkung) oder wieder freigeben
func set_enabled(mb: MockButton, on: bool) -> void:
	if mb:
		mb.enabled = on
		mb.modulate.a = 1.0 if on else 0.55


# --- Knöpfe aus einem anderen Export-Zustand ------------------------------------------------

## Knopf b so zeigen wie im Export-Zustand state_name (Bild und Beschriftung), an seiner jetzigen Stelle. So stehen
## Schalter unabhängig voneinander an oder aus: Der Export liefert einen Zustand „alles an“ und einen „alles aus“.
func look_like(b: MockButton, state_name: String) -> void:
	if b == null:
		return
	var other: Dictionary = MockView.layout_of(screen).get("states", {}).get(state_name, {})
	var i := int(b.info["i"])
	for ob in other.get("buttons", []):
		if int(ob["i"]) != i:
			continue
		var cur: Array = b.info["rect"]
		var o: Array = ob["rect"]
		var d := Vector2(float(cur[0]) - float(o[0]), float(cur[1]) - float(o[1]))
		var info: Dictionary = b.info.duplicate(true)
		if ob.has("img_rect") and str(ob.get("img", "")) != "":
			var ir: Array = ob["img_rect"]
			info["img_rect"] = [float(ir[0]) + d.x, float(ir[1]) + d.y, ir[2], ir[3]]
			b.texture = load("res://ui_mock/%s/%s" % [screen, ob["img"]])
		else:
			b.texture = null   # dort ohne eigenes Bild (z. B. die nicht gewählte Seite eines Umschalters)
		b.info = info
		var alt := []
		for t in other.get("texts", []):
			if int(t["button"]) == i:
				var t2: Dictionary = t.duplicate(true)
				# eigene Nummer: im gezeigten Zustand kann dieselbe Nummer ein anderer Text sein
				t2["i"] = ALT_TEXT + int(t["i"])
				for ln in t2["lines"]:
					var r: Array = ln["rect"]
					r[0] = float(r[0]) + d.x
					r[1] = float(r[1]) + d.y
				alt.append(t2)
		b.alt_texts = alt
		b.queue_redraw()
		return


# --- Texte mit Zeilenumbruch ----------------------------------------------------------------

## Daten eines Mockup-Textes (über Nummer oder ursprünglichen Wortlaut)
func text_info(key: Variant) -> Dictionary:
	var i := _find_text(key)
	for t in data.get("texts", []):
		if int(t["i"]) == i:
			return t
	return {}


## Text in Zeilen von höchstens width Mockup-Punkten aufteilen; "\n" beginnt eine neue Zeile, eine leere Zeile bleibt
## als "" stehen (Absatz)
static func wrap_lines(text: String, font: Font, size: float, width: float) -> PackedStringArray:
	var fs := maxi(1, roundi(size * 4.0))   # vierfach messen: genauer als in kleinen Schriftgrößen
	var out := PackedStringArray()
	for para in text.split("\n"):
		if para.strip_edges() == "":
			out.append("")
			continue
		var line := ""
		for w in para.split(" ", false):
			var cand := w if line == "" else line + " " + w
			if line != "" and font.get_string_size(cand, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 4.0 > width:
				out.append(line)
				line = w
			else:
				line = cand
		out.append(line)
	return out


static func font_of(t: Dictionary, scale := 1.0) -> Font:
	return MockFonts.font(str(t["family"]), int(t["weight"]), roundi(float(t.get("ls", 0.0)) * scale))


## Text an die Stelle eines Mockup-Textes schreiben, umgebrochen auf höchstens width Punkte (Schrift, Farbe, Schatten und
## Ausrichtung wie im Mockup). Zeilenabstand wie im Mockup; bei einzeiligen Mockup-Texten pitch angeben. center_v: den
## Block senkrecht auf die Mitte der Mockup-Zeilen setzen (wenn es mehr oder weniger Zeilen werden). Gibt die Zeilen zurück.
func write(key: Variant, value: String, width: float, pitch := 0.0, center_v := false) -> PackedStringArray:
	var t := text_info(key)
	if t.is_empty():
		return PackedStringArray()
	var i := int(t["i"])
	var src: Array = t["lines"]
	var r0: Array = src[0]["rect"]
	var h0 := float(r0[3])
	if pitch <= 0.0:
		pitch = float(src[1]["rect"][1]) - float(r0[1]) if src.size() > 1 else h0
	var lines := wrap_lines(value, font_of(t, 4.0), float(t["size"]), width)
	var align := str(t.get("align", "start"))
	var x0 := float(r0[0])
	if align == "center":
		var cx := x0 + float(r0[2]) * 0.5
		x0 = cx - width * 0.5
	elif align in ["end", "right"]:
		x0 = float(r0[0]) + float(r0[2]) - width
	var y0 := float(r0[1])
	if center_v:
		var last: Array = src[src.size() - 1]["rect"]
		var mid := (float(r0[1]) + float(last[1]) + float(last[3])) * 0.5
		y0 = mid - (pitch * (lines.size() - 1) + h0) * 0.5
	var t2: Dictionary = t.duplicate(true)
	t2["i"] = 900000 + i   # eigene Nummer: die Zeilen stehen in _overrides, Ausrichtung wie bei ersetzten Texten
	var nl := []
	for k in lines.size():
		nl.append({"rect": [x0, y0 + pitch * k, width, h0], "text": lines[k]})
	t2["lines"] = nl
	_overrides[900000 + i] = "\n".join(lines)
	_free[i] = t2
	_hidden[i] = true
	_redraw_texts()
	return lines


## Text ersetzen und dabei rechtsbündig an der rechten Kante des Mockup-Textes halten (z. B. „7/16“ im Eingabefeld)
func set_text_right(key: Variant, value: String) -> void:
	var t := text_info(key)
	if t.is_empty():
		return
	set_text(key, value)
	var fs := maxi(1, roundi(float(t["size"]) * 4.0))
	var w_new := font_of(t, 4.0).get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 4.0
	shift_text(key, float(t["lines"][0]["rect"][2]) - w_new)


## Text ersetzen und dabei auf der Mitte des Mockup-Textes halten (Überschriften, die im Mockup links ausgerichtet
## exportiert sind); höchstens max_w Punkte breit, sonst kleiner
func set_text_center(key: Variant, value: String, max_w: float) -> void:
	var t := text_info(key)
	if t.is_empty():
		return
	set_text(key, value)
	fit_text(key, max_w)
	var fs := maxi(1, roundi(float(t["size"]) * 4.0))
	var w_new := minf(max_w, font_of(t, 4.0).get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 4.0)
	shift_text(key, (float(t["lines"][0]["rect"][2]) - w_new) * 0.5)


## Text nur dann neu umbrechen, wenn er sich vom Mockup unterscheidet (sonst bleiben die Zeilen genau wie dort)
func put(key: Variant, value: String, width: float) -> void:
	var t := text_info(key)
	if t.is_empty():
		return
	if str(t["text"]) == value:
		_free.erase(int(t["i"]))
		_hidden.erase(int(t["i"]))
		_redraw_texts()
		return
	write(key, value, width)


## Alle Änderungen an den Texten vergessen (vor dem Wechsel in einen anderen Zustand: die Nummern der Texte sind dort
## andere)
func reset_texts() -> void:
	_overrides.clear()
	_hidden.clear()
	_free.clear()
	_fit_w.clear()
	_text_dx.clear()
	_colors.clear()
	_redraw_texts()


func _draw_free_texts() -> void:
	super()
	for t in _free.values():
		draw_text(_text_layer, t, off)


# --- Fenster in der Höhe anpassen -------------------------------------------------------------

## Fenster um extra Mockup-Punkte höher (oder bei negativem Wert niedriger) machen: Der Rahmen wird bei cut_y gedehnt
## (dort muss er gleichmäßig sein, z. B. mitten in einer Textkarte), alles darunter rückt nach unten, und das Fenster
## steht wieder mittig. Betrifft Hintergrund, Texte, Knöpfe und Live-Elemente.
func stretch(cut_y: float, extra: float) -> void:
	if absf(extra) < 0.5:
		return
	var f := func(y: float) -> float:
		return y + (extra if y >= cut_y else 0.0) - extra * 0.5
	var fr := func(r: Array) -> Array:
		var y0: float = f.call(float(r[1]))
		var y1: float = f.call(float(r[1]) + float(r[3]))
		return [r[0], y0, r[2], y1 - y0]
	# Hintergrund: Streifen oberhalb, gedehnter Streifen (eine Bildzeile), Streifen unterhalb
	var rows: Array = []
	var line := 1.0 / float(MockView.layout_of(screen).get("scale", 3))
	for r in _bg_rows.rows:
		var y0 := float(r[0])
		var y1 := float(r[1])
		var src := float(r[2]) if r.size() > 2 else y0
		if y1 <= cut_y or y0 >= cut_y:
			var dy := -extra * 0.5 if y1 <= cut_y else extra * 0.5
			var moved := [y0 + dy, y1 + dy, src]
			if r.size() > 3:
				moved.append(r[3])   # schon gedehnter Streifen bleibt eine Bildzeile
			rows.append(moved)
			if extra > 0.0 and absf(y1 - cut_y) < 0.01:
				# Schnitt genau an der Kante eines Streifens (zweite Zeile an derselben Stelle): seine letzte Bildzeile dehnen
				rows.append([cut_y - extra * 0.5, cut_y + extra * 0.5, src if r.size() > 3 else src + y1 - y0 - line, line])
			continue
		if r.size() > 3:
			rows.append([y0 - extra * 0.5, y1 + extra * 0.5, src, r[3]])
			continue
		var top_h := cut_y - y0 + minf(extra, 0.0)
		rows.append([y0 - extra * 0.5, y0 - extra * 0.5 + top_h, src])
		if extra > 0.0:
			rows.append([cut_y - extra * 0.5, cut_y + extra * 0.5, src + cut_y - y0, line])
		rows.append([cut_y + extra * 0.5, y1 + extra * 0.5, src + cut_y - y0])
	_bg_rows.rows = rows
	# Texte
	data = data.duplicate(true)
	for t in data.get("texts", []):
		for ln in t["lines"]:
			ln["rect"] = fr.call(ln["rect"])
	for t in _free.values():
		for ln in t["lines"]:
			ln["rect"] = fr.call(ln["rect"])
	# Knöpfe (eigene Kopie der Angaben, die Texte der Knöpfe stehen schon verschoben in data)
	for mb in _buttons:
		var info: Dictionary = mb.info.duplicate(true)
		info["rect"] = fr.call(info["rect"])
		if info.has("img_rect"):
			var ir: Array = info["img_rect"]
			var dy: float = float(info["rect"][1]) - float(mb.info["rect"][1])
			info["img_rect"] = [ir[0], float(ir[1]) + dy, ir[2], ir[3]]
		mb.info = info
		for t in mb.alt_texts:
			for ln in t["lines"]:
				ln["rect"] = fr.call(ln["rect"])
	# Live-Elemente und frei gesetzte Elemente
	for id in _live.keys():
		var r: Rect2 = _live[id]
		var a: Array = fr.call([r.position.x, r.position.y, r.size.x, r.size.y])
		_live[id] = Rect2(a[0], a[1], a[2], a[3])
		if _live_info.has(id):
			var l: Dictionary = _live_info[id].duplicate(true)
			l["rect"] = a
			if l.has("img_rect"):
				var ir: Array = l["img_rect"]
				l["img_rect"] = [ir[0], float(ir[1]) + float(a[1]) - r.position.y, ir[2], ir[3]]
			_live_info[id] = l
	# höher als der Bildschirm (viele Zeilen mit Testwerkzeugen): alles etwas kleiner statt abgeschnitten
	var half := 0.0
	for r in _bg_rows.rows:
		half = maxf(half, page_h * 0.5 - float(r[0]) - SHADOW_TOP)
		half = maxf(half, float(r[1]) - SHADOW_BOTTOM - page_h * 0.5)
	grow_h = maxf(0.0, half * 2.0 + 8.0 - page_h)
	_layout()


## Höhe des Rahmens im Hintergrund (Mockup-Punkte, mit Schatten)
func frame_height() -> float:
	var h := 0.0
	for r in _bg_rows.rows:
		h += float(r[1]) - float(r[0])
	return h


# --- Fließtext in einer Karte (Hinweis-Fenster) -----------------------------------------------

## Absätze mit Zeilenumbruch in einer Karte; ist der Text länger als die Karte, lässt er sich mit dem Finger
## verschieben (Bildlaufleiste wie im Mockup „Hinweis mit langem Text“). „**…**“ hebt Wörter hervor wie im Mockup
## (fetter und lila, z. B. „**10 Kampfzellen**“); "\n\n" beginnt einen neuen Absatz.
class TextBlock:
	extends Control
	var view: MockView
	var text := ""
	var family := "Nunito"
	var weight := 700
	var size_pt := 14.0
	var color := Color("#5a3a1a")
	var bold_weight := 900
	var bold_color := Color("#4a3a7a")
	var line_h := 20.3      # Zeilenhöhe (Mockup-Punkte): 14 px · 1,45
	var para_gap := 8.0     # Abstand zwischen Absätzen
	var width := 286.0      # Breite der Textspalte (Mockup-Punkte)
	var pad := Vector2.ZERO # Innenabstand links/oben (Mockup-Punkte)
	var pad_bottom := 0.0
	var thumb_x := -1.0     # Bildlaufleiste: linke Kante (Mockup-Punkte im Block), < 0 = rechts am Rand
	var scroll := 0.0
	var _lines: Array = []  # [[[Text, fett, x], …], Oberkante]
	var _h := 0.0
	var _drag := false

	func _ready() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)
		relayout()

	func _font(bold: bool) -> Font:
		return MockFonts.font(family, bold_weight if bold else weight)

	func _w(t: String, bold: bool) -> float:
		var fs := maxi(1, roundi(size_pt * 4.0))   # vierfach messen: genauer als in kleinen Schriftgrößen
		return _font(bold).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 4.0

	## Ein Wort in Stücke normal/fett zerlegen; bold = Zustand am Anfang des Wortes. Gibt [Stücke, Zustand am Ende]
	func _pieces(word: String, bold: bool) -> Array:
		var out := []
		var parts := word.split("**")
		for k in parts.size():
			if k > 0:
				bold = not bold
			if parts[k] != "":
				out.append([parts[k], bold])
		return [out, bold]

	func relayout() -> void:
		_lines.clear()
		var y := 0.0
		var bold := false
		var paras := text.split("\n")
		var first := true
		for para in paras:
			if para.strip_edges() == "":
				if not first:
					y += para_gap
				first = true
				continue
			first = false
			var line: Array = []
			var x := 0.0
			for word in para.split(" ", false):
				var r := _pieces(word, bold)
				var pcs: Array = r[0]
				var ww := 0.0
				for pc in pcs:
					ww += _w(str(pc[0]), bool(pc[1]))
				var gap := _w(" ", bold) if not line.is_empty() else 0.0
				if not line.is_empty() and x + gap + ww > width:
					_lines.append([line, y])
					y += line_h
					line = []
					x = 0.0
					gap = 0.0
				x += gap
				for pc in pcs:
					line.append([pc[0], pc[1], x])
					x += _w(str(pc[0]), bool(pc[1]))
				bold = r[1]
			if not line.is_empty():
				_lines.append([line, y])
				y += line_h
		_h = y
		queue_redraw()

	## Höhe des ganzen Textes mit Innenabstand (Mockup-Punkte)
	func content_height() -> float:
		return _h + pad.y + pad_bottom

	func _max_scroll() -> float:
		# ein Punkt Spiel für Rundungen: passt der Text, gibt es keine Bildlaufleiste
		var ms := content_height() - size.y / maxf(view.s, 0.01)
		return ms if ms > 1.0 else 0.0

	func _draw() -> void:
		var sc := view.s
		var fs := maxi(1, roundi(size_pt * sc))
		var font := _font(false)
		var asc := font.get_ascent(fs)
		var box := asc + font.get_descent(fs)
		for e in _lines:
			var top: float = (float(e[1]) + pad.y - scroll) * sc
			if top > size.y or top + line_h * sc < 0.0:
				continue
			var base := top + (line_h * sc - box) * 0.5 + asc
			for pc in e[0]:
				var b := bool(pc[1])
				draw_string(_font(b), Vector2((pad.x + float(pc[2])) * sc, base), str(pc[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
					bold_color if b else color)
		var ms := _max_scroll()
		mouse_filter = Control.MOUSE_FILTER_STOP if ms > 0.0 else Control.MOUSE_FILTER_IGNORE
		if ms > 0.0:
			var track := size.y - 20.0 * sc
			var th := maxf(30.0 * sc, track * (size.y / sc) / content_height())
			var x := (thumb_x if thumb_x >= 0.0 else size.x / sc - 10.0) * sc
			var y := 10.0 * sc + (track - th) * (scroll / ms)
			draw_rect(Rect2(x, y, 5.0 * sc, th), Color("#f0c070"))

	func _gui_input(e: InputEvent) -> void:
		var ms := _max_scroll()
		if ms <= 0.0:
			return
		if e is InputEventMouseButton:
			var mb := e as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				_drag = mb.pressed
			elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				scroll = clampf(scroll + (-40.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 40.0), 0.0, ms)
				queue_redraw()
			accept_event()
		elif e is InputEventMouseMotion and _drag:
			scroll = clampf(scroll - (e as InputEventMouseMotion).relative.y / maxf(view.s, 0.01), 0.0, ms)
			queue_redraw()
			accept_event()
