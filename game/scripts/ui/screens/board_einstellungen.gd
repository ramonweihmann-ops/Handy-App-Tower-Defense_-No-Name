class_name SettingsBoard
extends ComicWindow
## Fenster „Einstellungen“ nach dem freigegebenen Mockup „Einstellungen“ (Export ui_mock/einstellungen): Musik, Kampftöne,
## Menütöne und Alle Töne (Schalter, Kampf- und Menütöne seit 13.12.2026), Darstellung Hoch/Sparsam, Kampfeffekte Alle/Weniger, Testkonto (zwei getrennte Spielstände), Spielstand
## zurücksetzen, nach Updates suchen, Version. Die Schalter kommen aus zwei Export-Zuständen: „main“ (alles an bzw. die
## erste Wahl) und „aus“ (alles aus bzw. die zweite Wahl). „Datenschutz“ kommt erst mit dem Online-Modus.
## Der Abschnitt „Testphase“ (Testkonto) ist ein Testwerkzeug: ohne Save.dev_tools fehlt er, das Fenster ist entsprechend
## niedriger. Siebenmal auf die Versionszeile tippen zeigt oder versteckt die Testwerkzeuge.
## „Nach Updates suchen“ gibt es in beiden Ausgaben (seit 15.12.2026 auch für Google Play: dort fragt es play.json ab und
## der Hinweis verweist auf den Play Store); fehlt der Updater ganz, fehlt der Knopf und das Fenster ist niedriger.

## Abschnitt „Testphase“ im Mockup: von über der Überschrift bis über die Überschrift „Konto“ (Mockup-Punkte)
const TEST_TOP := 497.0
const TEST_END := 604.0
## So oft auf die Versionszeile tippen, mit höchstens so viel Abstand (Sekunden)
const SECRET_TAPS := 7
const SECRET_GAP := 1.5
const VERSION_TEXT := "Version 0.10.57 · Stand 03.12.2026, 18:08"
## Abschnitt „Sprache“ über „Konto“ (freigegeben am 18.12.2026, Mockup „Sprachwahl Mockup“): so hoch wie ein Abschnitt
## mit Überschrift und einer Karte; eingefügt zwischen der Karte darüber und der Überschrift „Konto“ (Mockup-Punkte)
const LANG_H := 82.0
const LANG_CUT := 608.5
## Zeile „Was ist neu?“ (22.12.2026) zwischen der Karte unter „Konto“ und dem grünen Knopf: Höhe und Lage der Lücke
const NEWS_H := 38.0
const NEWS_CUT := 690.0

var _taps := 0
var _last_tap := 0.0
var _age_row: NewsRow       # nur mit Werbung: Antwort auf Pips Altersfrage ändern


func _init(m: MainMenu) -> void:
	super("einstellungen", m)


func _ready() -> void:
	super()
	if not Save.dev_tools:
		for key in ["TESTPHASE", "Testkonto", "Zwei getrennte Spielstände"]:
			hide_text(key)
		for key in ["accA", "accB"]:
			var b := button(key)
			if b:
				b.visible = false
		stretch(TEST_END, TEST_TOP - TEST_END)
	var up: Updater = menu.updater if menu else null
	var ub := button("Nach Updates suchen")
	if ub and up and not (up.enabled or up.store):
		# Lage des Knopfs, wie sie jetzt ist (nach dem Kürzen oben verschoben)
		var br: Array = ub.info["rect"]
		ub.visible = false
		stretch(float(br[1]) + float(br[3]) + 4.0, -(float(br[3]) + 4.0))
	_add_language_row()
	_add_news_row()
	if Ads.privacy_needed():
		_add_row("Einwilligung für Werbung", Ads.inst.source.open_privacy)
	if Ads.on and Ads.inst:
		_age_row = _add_row("Altersangabe", func() -> void: Ads.ask_age(_show_age))
		_show_age()
	# unsichtbare Fläche über der Versionszeile für den versteckten Schalter
	var r: Array = text_info(VERSION_TEXT).get("lines", [{"rect": [76, 697, 237, 16]}])[0]["rect"]
	var tap := Control.new()
	tap.mouse_filter = Control.MOUSE_FILTER_STOP
	tap.gui_input.connect(_on_version_input)
	place_at(tap, Rect2(60.0, float(r[1]) - 8.0, 270.0, float(r[3]) + 16.0), true)


## Abschnitt „Sprache“ einfügen (nur wenn es mehr als eine Sprache gibt): Fenster an der Lücke über „Konto“ um LANG_H strecken, die Zeile in die Lücke setzen
func _add_language_row() -> void:
	if L.available().size() < 2:
		return   # nur Deutsch im Spiel: nichts zu wählen
	var lines: Array = text_info("KONTO").get("lines", [])
	# Lage der Lücke nach dem Kürzen weiter oben (Testphase, Updates): gleicher Abstand zur Überschrift wie im Mockup
	var cut := (float(lines[0]["rect"][1]) if lines.size() > 0 else 611.0) - (611.0 - LANG_CUT)
	stretch(cut, LANG_H)
	var row := LangRow.new()
	row.pressed.connect(func() -> void:
		Sfx.play("click")
		go("Sprache.dc.html"))
	place_at(row, Rect2(32.0, cut - LANG_H * 0.5, 326.0, LANG_H), true)


## Schmale Zeile „Was ist neu?“ unter der Karte „Spielstand zurücksetzen“ (öffnet NewsBoard)
func _add_news_row() -> void:
	_add_row("Was ist neu?", func() -> void:
		var m := menu
		close()
		m.open_news())


## Jede weitere Zeile rückt an dieselbe Stelle, die früheren rutschen darunter
func _add_row(title: String, action: Callable) -> NewsRow:
	var lines: Array = text_info("KONTO").get("lines", [])
	var cut := (float(lines[0]["rect"][1]) if lines.size() > 0 else 611.0) + NEWS_CUT - 611.0
	stretch(cut, NEWS_H)
	var row := NewsRow.new()
	row.title = title
	row.pressed.connect(func() -> void:
		Sfx.play("click")
		action.call())
	place_at(row, Rect2(32.0, cut - NEWS_H * 0.5 + 3.0, 326.0, NEWS_H - 6.0), true)
	return row


func _show_age() -> void:
	_age_row.value = {"unter18": "unter 18", "ab18": "18 oder älter"}.get(AdRules.age(), "")
	_age_row.queue_redraw()


func _on_version_input(e: InputEvent) -> void:
	var mb := e as InputEventMouseButton
	var st := e as InputEventScreenTouch
	if (mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT) or (st and st.pressed):
		secret_tap()


## Ein Tipp auf die Versionszeile; nach SECRET_TAPS schnellen Tipps wechseln die Testwerkzeuge
func secret_tap() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_taps = _taps + 1 if now - _last_tap <= SECRET_GAP else 1
	_last_tap = now
	if _taps < SECRET_TAPS:
		return
	_taps = 0
	var was_full := Save.account == "voll"
	Save.set_dev_tools(not Save.dev_tools)
	var m := menu
	close()
	if m:
		if was_full and Save.account != "voll":
			m.selected_level = Save.max_level()
			m.show_tab("kampf")
		m.open_settings()
		m.toast("Testwerkzeuge sind jetzt sichtbar" if Save.dev_tools else "Testwerkzeuge sind jetzt versteckt")


func bind() -> void:
	# Kampfeffekte: „Alle“ oder „Weniger“ statt „Neu“ und „Bisher“, damit klar ist, was der Schalter tut (02.01.2027)
	for pair in [["Neu", "Alle", 39.0], ["Bisher", "Weniger", 53.0]]:
		var i := int(text_info(pair[0])["i"])
		for k in [i, ALT_TEXT + i]:   # auch die Beschriftung im anderen Schalterzustand (look_like)
			set_text(k, pair[1])
			fit_text(k, pair[2])
	_look("sndFlip", bool(Save.data.get("sound", true)))
	_look("musFlip", bool(Save.data.get("music", true)))
	_look("kmpFlip", Sfx.battle_sound_on())
	_look("mnuFlip", Sfx.menu_sound_on())
	var high: bool = Save.data.get("quality", "hoch") == "hoch"
	_look("gfxA", high)
	_look("gfxB", high)
	var neu := Battle.fx_style() != "bisher"
	_look("fxA", neu)
	_look("fxB", neu)
	var plain := Save.account != "voll"
	_look("accA", plain)
	_look("accB", plain)
	var up: Node = menu.updater if menu else null
	var ver := L.f("Version %s", (str(up.current_name) if up else "?"))
	if up and str(up.current_stamp) != "":
		ver += L.f(" · Stand %s", up.current_stamp)
	set_text(VERSION_TEXT, ver)
	fit_text(VERSION_TEXT, 300.0)


## Knopf wie im Zustand „main“ (an / erste Wahl) oder „aus“ (aus / zweite Wahl)
func _look(on_name: String, first: bool) -> void:
	look_like(button(on_name), "main" if first else "aus")


func handle(b: Dictionary) -> bool:
	match str(b.get("on", "")):
		"sndFlip":
			Sfx.set_sound(not bool(Save.data.get("sound", true)))
		"musFlip":
			Sfx.set_music(not bool(Save.data.get("music", true)))
		"kmpFlip":
			Sfx.set_battle_sound(not Sfx.battle_sound_on())
		"mnuFlip":
			Sfx.set_menu_sound(not Sfx.menu_sound_on())
		"gfxA", "gfxB":
			var want := "hoch" if str(b["on"]) == "gfxA" else "sparsam"
			if Save.data.get("quality", "hoch") != want:
				Save.data["quality"] = want
				# Wer wieder „Hoch“ wählt, bekommt auch die volle Stufe zurück (die Automatik senkt sie bei Bedarf neu)
				Save.data["perf_level"] = 0
				Save.save_game()
				menu.quality_changed.emit()
		"fxA", "fxB":
			# Kampfeffekte: Bildfolgen (Standard, „Alle“) oder die bisherigen einfachen Effekte
			Save.data["fx_stil"] = "bilder" if str(b["on"]) == "fxA" else "bisher"
			Save.data.erase("fx_bilder")
			Save.save_game()
		"accA", "accB":
			# Testphase: zwischen zwei Spielständen wechseln
			var want := "normal" if str(b["on"]) == "accA" else "voll"
			if (Save.account == "voll") != (want == "voll"):
				Save.switch_account(want)
				var m := menu
				m.selected_level = Save.max_level()
				close()
				m.show_tab("kampf")
				m.toast(L.f("Testkonto: %s", ("Alles freigeschaltet" if Save.account == "voll" else "Ohne Käufe")))
				return true
		_:
			if is_btn(b, "Nach Updates suchen"):
				var m := menu
				close()
				if m.updater:
					m.updater.check(true)
				m.toast("Suche nach Updates …")
				return true
			return super(b)
	bind()
	return true


## Abschnitt „Sprache“: Überschrift wie „Konto“, darunter eine Karte wie „Spielstand zurücksetzen“ mit dunklem Feld
## „Aa“, Titel, Unterzeile und rechts der Name der gewählten Sprache mit Pfeil. Antippen öffnet das Fenster „Sprache“.
class LangRow:
	extends Control
	signal pressed

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(queue_redraw)

	## Karte in Mockup-Punkten (relativ zum Abschnitt): oben 2,5 Überschrift, ab 24,8 die Karte (52 hoch, 3 Schatten)
	func _card(k: float) -> Rect2:
		return Rect2(0.0, 24.8 * k, size.x, 52.0 * k)

	func _gui_input(e: InputEvent) -> void:
		var mb := e as InputEventMouseButton
		var st := e as InputEventScreenTouch
		var pos := Vector2(-1, -1)
		if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			pos = mb.position
		elif st and st.pressed:
			pos = st.position
		if pos.x >= 0.0 and _card(size.x / 326.0).grow(4.0).has_point(pos):
			accept_event()
			pressed.emit()

	func _draw() -> void:
		var k := size.x / 326.0
		var head := MockFonts.font("Nunito", 800)
		var sub := MockFonts.font("Nunito", 700)
		var tile_font := MockFonts.font("Fredoka", 700)
		# Überschrift (wie „KONTO“: 12 pt, Großbuchstaben, etwas gesperrt)
		var hs := roundi(12.0 * k)
		var title := L.t("SPRACHE")
		var x := 4.0 * k
		for ch in title:
			draw_string(head, Vector2(x, (2.5 + 12.0) * k), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, hs, Color(138 / 255.0, 90 / 255.0, 42 / 255.0))
			x += head.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, hs).x + 0.72 * k
		# Karte mit Schatten
		var card := _card(k)
		var sh := StyleBoxFlat.new()
		sh.bg_color = Color(232 / 255.0, 200 / 255.0, 144 / 255.0)
		sh.set_corner_radius_all(roundi(14.0 * k))
		draw_style_box(sh, Rect2(card.position + Vector2(0, 3.0 * k), card.size))
		var cb := StyleBoxFlat.new()
		cb.bg_color = Color.WHITE
		cb.set_corner_radius_all(roundi(14.0 * k))
		draw_style_box(cb, card)
		# dunkles Feld mit „Aa“
		var tile := Rect2(card.position + Vector2(10.0, 6.0) * k, Vector2(40.0, 40.0) * k)
		var tb := StyleBoxFlat.new()
		tb.bg_color = Color(57 / 255.0, 46 / 255.0, 130 / 255.0)
		tb.set_corner_radius_all(roundi(11.0 * k))
		draw_style_box(tb, tile)
		var ts := roundi(18.0 * k)
		var tw := tile_font.get_string_size("Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, ts).x
		draw_string(tile_font, tile.position + Vector2((tile.size.x - tw) * 0.5, (tile.size.y + tile_font.get_ascent(ts) - tile_font.get_descent(ts)) * 0.5), "Aa", HORIZONTAL_ALIGNMENT_LEFT, -1, ts, Color("#ffd34d"))
		# Titel und Unterzeile (wie „Spielstand zurücksetzen“)
		var t15 := roundi(15.0 * k)
		var t11 := roundi(11.0 * k)
		draw_string(head, Vector2(58.0 * k, card.position.y + (8.2 + 15.0) * k), L.t("Sprache"), HORIZONTAL_ALIGNMENT_LEFT, -1, t15, Color(74 / 255.0, 58 / 255.0, 122 / 255.0))
		draw_string(sub, Vector2(58.0 * k, card.position.y + (28.2 + 11.0) * k), L.t("Texte im ganzen Spiel"), HORIZONTAL_ALIGNMENT_LEFT, -1, t11, Color(138 / 255.0, 106 / 255.0, 74 / 255.0))
		# rechts: gewählte Sprache und Pfeil
		var cx := card.end.x - 14.0 * k
		var arrow := MockFonts.font("Nunito", 900)
		var as_ := roundi(22.0 * k)
		var aw := arrow.get_string_size("›", HORIZONTAL_ALIGNMENT_LEFT, -1, as_).x
		var mid := card.position.y + card.size.y * 0.5
		draw_string(arrow, Vector2(cx - aw, mid + (arrow.get_ascent(as_) - arrow.get_descent(as_)) * 0.5 - 1.0 * k), "›", HORIZONTAL_ALIGNMENT_LEFT, -1, as_, Color(138 / 255.0, 106 / 255.0, 74 / 255.0))
		var vs := roundi(13.0 * k)
		var val := L.name_of(L.lang)
		var vw := head.get_string_size(val, HORIZONTAL_ALIGNMENT_LEFT, -1, vs).x
		draw_string(head, Vector2(cx - aw - 8.0 * k - vw, mid + (head.get_ascent(vs) - head.get_descent(vs)) * 0.5), val, HORIZONTAL_ALIGNMENT_LEFT, -1, vs, Color(91 / 255.0, 75 / 255.0, 160 / 255.0))


## Zeile wie „Was ist neu?“: flache weiße Karte mit Titel und Pfeil
class NewsRow:
	extends Control
	signal pressed
	var title := ""
	var value := ""   # rechts vor dem Pfeil

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(queue_redraw)

	func _gui_input(e: InputEvent) -> void:
		var mb := e as InputEventMouseButton
		if mb and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			pressed.emit()

	func _draw() -> void:
		var k := size.x / 326.0
		var card := Rect2(0, 0, size.x, size.y - 3.0 * k)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(roundi(12.0 * k))
		sb.bg_color = Color(232 / 255.0, 200 / 255.0, 144 / 255.0)
		draw_style_box(sb, Rect2(card.position + Vector2(0, 3.0 * k), card.size))
		var top := sb.duplicate() as StyleBoxFlat
		top.bg_color = Color.WHITE
		draw_style_box(top, card)
		var f := MockFonts.font("Nunito", 800)
		var fs := roundi(15.0 * k)
		var mid := card.size.y * 0.5
		draw_string(f, Vector2(14.0 * k, mid + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5), L.t(title), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(74 / 255.0, 58 / 255.0, 122 / 255.0))
		var a := MockFonts.font("Nunito", 900)
		var as_ := roundi(22.0 * k)
		var aw := a.get_string_size("›", HORIZONTAL_ALIGNMENT_LEFT, -1, as_).x
		draw_string(a, Vector2(card.end.x - 14.0 * k - aw, mid + (a.get_ascent(as_) - a.get_descent(as_)) * 0.5 - 1.0 * k), "›", HORIZONTAL_ALIGNMENT_LEFT, -1, as_, Color(138 / 255.0, 106 / 255.0, 74 / 255.0))
		if value != "":
			var vs := roundi(13.0 * k)
			var vt := L.t(value)
			var vw := f.get_string_size(vt, HORIZONTAL_ALIGNMENT_LEFT, -1, vs).x
			draw_string(f, Vector2(card.end.x - 22.0 * k - aw - vw, mid + (f.get_ascent(vs) - f.get_descent(vs)) * 0.5), vt, HORIZONTAL_ALIGNMENT_LEFT, -1, vs, Color(91 / 255.0, 75 / 255.0, 160 / 255.0))
