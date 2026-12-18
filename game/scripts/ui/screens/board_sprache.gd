class_name LanguageBoard
extends ComicWindow
## Fenster „Sprache“ (freigegeben am 18.12.2026, Mockup „Sprachwahl Mockup“): Liste der Sprachen in einer Karte, jede in
## ihrer eigenen Schreibweise; die Sprache des Handys trägt die Unterzeile „Sprache des Handys“, noch nicht fertige
## Sprachen (L.READY) „Vorschau“. Antippen wählt,
## „Übernehmen“ schaltet um (L.choose) und baut das Spiel neu auf; X führt ohne Änderung zurück in die Einstellungen.
## Rahmen aus dem Export des Hinweis-Fensters (ui_mock/hinweis): Kopfleiste, rundes Feld für das Symbol, Karte, grüner
## Knopf. Die Karte wächst mit der Zahl der Sprachen (stretch). Gezeigt werden nur Sprachen mit Übersetzung (L.available).

## Höhe einer Zeile und Abstand in der Karte (Mockup-Punkte)
const ROW_H := 44.0
const ROW_GAP := 4.0
const PAD := 4.0
## Platz für das ganze Fenster: oben und unten je so viel frei (Mockup-Punkte)
const SCREEN_MARGIN := 24.0

var _list: LangList


func _init(m: MainMenu) -> void:
	super("hinweis", m)


func _ready() -> void:
	super()
	var tr := live_rect("text")
	_list = LangList.new()
	_list.codes = L.available()
	_list.selected = L.lang
	var rows := maxi(2, _list.codes.size())   # Karte nie niedriger als für zwei Zeilen
	var want := PAD * 2.0 + rows * ROW_H + (rows - 1) * ROW_GAP
	var extra := minf(want - tr.size.y, (page_h - SCREEN_MARGIN * 2.0) - frame_height())
	stretch(tr.position.y + tr.size.y * 0.5, extra)
	place("text", _list)
	var badge := Badge.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place("bild", badge)
	bind()


func bind() -> void:
	set_text_center(0, L.t("SPRACHE"), 240.0)
	set_text_center(7, L.t("Übernehmen"), 280.0)


func handle(b: Dictionary) -> bool:
	if str(b.get("label", "")) == "Schließen":
		go("Einstellungen.dc.html")   # X führt zurück in die Einstellungen
		return true
	# grüner Knopf: übernehmen
	var code := _list.selected if _list else L.lang
	var m := menu
	close()
	if code != L.lang:
		L.choose(code)
		L.just_changed = true
		# Alles neu aufbauen, damit jeder Text (auch selbst gezeichnete und schon umgebrochene) in der neuen Sprache steht
		if m and m.is_inside_tree():
			m.get_tree().reload_current_scene()
	return true


## Liste der Sprachen: Zeile mit Kürzel im dunklen Feld, Name, Haken bei der gewählten
class LangList:
	extends Control
	var codes: Array = []
	var selected := ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(queue_redraw)

	func _k() -> float:
		return size.x / 286.0   # Breite der Karte im Mockup

	func _row_rect(i: int) -> Rect2:
		var k := _k()
		return Rect2(PAD * k, (PAD + i * (ROW_H + ROW_GAP)) * k, size.x - PAD * 2.0 * k, ROW_H * k)

	func _gui_input(e: InputEvent) -> void:
		var mb := e as InputEventMouseButton
		var st := e as InputEventScreenTouch
		var pos := Vector2.ZERO
		if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			pos = mb.position
		elif st and st.pressed:
			pos = st.position
		else:
			return
		for i in codes.size():
			if _row_rect(i).has_point(pos):
				if selected != str(codes[i]):
					selected = str(codes[i])
					Sfx.play("click")
					queue_redraw()
				accept_event()
				return

	func _draw() -> void:
		var k := _k()
		var phone := L.phone_lang()
		var name_font := MockFonts.font("Nunito", 800)
		var sub_font := MockFonts.font("Nunito", 700)
		var code_font := MockFonts.font("Fredoka", 700)
		for i in codes.size():
			var code := str(codes[i])
			var r := _row_rect(i)
			if code == selected:
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color("#ffd463")
				sb.border_color = Color("#e6a21f")
				sb.set_border_width_all(maxi(1, roundi(2.0 * k)))
				sb.set_corner_radius_all(roundi(12.0 * k))
				draw_style_box(sb, r)
			# Kürzel im dunklen Feld (wie die Symbolfelder der Einstellungen)
			var tile := Rect2(r.position + Vector2(6.0, 4.0) * k, Vector2(36.0, 36.0) * k)
			var tb := StyleBoxFlat.new()
			tb.bg_color = Color(57 / 255.0, 46 / 255.0, 130 / 255.0)
			tb.set_corner_radius_all(roundi(10.0 * k))
			draw_style_box(tb, tile)
			var short := code.get_slice("_", 0).to_upper()
			var cs := roundi(13.0 * k)
			var cw := code_font.get_string_size(short, HORIZONTAL_ALIGNMENT_LEFT, -1, cs).x
			var cbase := tile.position + Vector2((tile.size.x - cw) * 0.5, (tile.size.y + code_font.get_ascent(cs) - code_font.get_descent(cs)) * 0.5)
			draw_string(code_font, cbase, short, HORIZONTAL_ALIGNMENT_LEFT, -1, cs, Color("#ffe38a"))
			# Name in der eigenen Sprache, darunter ggf. „Sprache des Handys“
			var nx := tile.end.x + 10.0 * k
			var ns := roundi(15.0 * k)
			var name_y := r.position.y + r.size.y * 0.5
			var notes: PackedStringArray = []
			if code == phone:
				notes.append(L.t("Sprache des Handys"))
			if L.is_preview(code):
				notes.append(L.t("Vorschau"))
			if notes.size() > 0:
				name_y -= 6.0 * k
				var ss := roundi(11.0 * k)
				draw_string(sub_font, Vector2(nx, name_y + 15.0 * k), " · ".join(notes), HORIZONTAL_ALIGNMENT_LEFT, r.end.x - 40.0 * k - nx, ss, Color(138 / 255.0, 106 / 255.0, 74 / 255.0))
			draw_string(name_font, Vector2(nx, name_y + (name_font.get_ascent(ns) - name_font.get_descent(ns)) * 0.5), L.name_of(code), HORIZONTAL_ALIGNMENT_LEFT, -1, ns, Color(74 / 255.0, 58 / 255.0, 122 / 255.0))
			if code == selected:
				var c := Vector2(r.end.x - 20.0 * k, r.position.y + r.size.y * 0.5)
				draw_circle(c, 12.0 * k, Color("#3fcf5a"))
				var w := maxf(2.0, 3.0 * k)
				draw_polyline(PackedVector2Array([c + Vector2(-5.5, 0.5) * k, c + Vector2(-1.5, 4.5) * k, c + Vector2(6.0, -4.0) * k]), Color.WHITE, w, true)


## Symbol im runden Feld: „Aa“ in Gold wie das „i“ im Hinweis
class Badge:
	extends Control

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var f := MockFonts.font("Fredoka", 700)
		var fs := maxi(1, roundi(size.y * 0.58))
		var w := f.get_string_size("Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var base := Vector2((size.x - w) * 0.5, (size.y + f.get_ascent(fs) - f.get_descent(fs)) * 0.5)
		draw_string_outline(f, base, "Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(2, roundi(size.y * 0.1)), Color("#a86a00"))
		draw_string(f, base, "Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#ffd34d"))
