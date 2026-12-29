class_name MockScreen
extends MockView
## Menü-Bildschirm aus einem Mockup mit allem, was alle gemeinsam haben: Kopfleiste (Profil,
## Energie, Gold, Edelsteine, Einstellungen), Reiterleiste unten mit roten Punkten und der
## Wechsel zu anderen Bildschirmen. Die einzelnen Bildschirme erben davon und kümmern sich nur
## um ihren eigenen Inhalt (handle()).

## Ziele der Reiterleiste im Mockup -> Reiter im Menü
const TAB_OF := {"#shop": "shop", "#helden": "sammlung", "#kampf": "kampf", "#upgrades": "upgrades", "#basis": "basis"}

## Einheitliche Reiterleiste (aus dem Kampf-Bildschirm, ui/nav_bar.webp): liegt auf jedem Bildschirm, der im
## Mockup eine eigene Reiterleiste hat, und ersetzt diese (Größe und Symbole überall gleich)
const NAV_TOP := 750.0
const NAV_HITS := {"#shop": Rect2(14, 778, 60, 66), "#helden": Rect2(87, 778, 60, 66), "#kampf": Rect2(163, 758, 64, 68),
	"#upgrades": Rect2(243, 778, 62, 66), "#basis": Rect2(320, 778, 60, 66)}
const NAV_BADGES := {"#shop": Vector2(61, 785), "#helden": Vector2(134, 785), "#kampf": Vector2(216, 768),
	"#upgrades": Vector2(289, 785), "#basis": Vector2(367, 785)}

var menu: MainMenu
var _nav_bar: NavBar
## Ursprüngliche Texte der Kopfleiste in diesem Mockup (zum Austauschen gegen echte Werte)
var top_texts := {}
var _tick := 0.0

## Kampfzellen statt Energie (Bildschirme des Mehrspielers, seit Dezember 2026). Der Blitz gehört im Mockup zum Bild
## und wird deshalb überdeckt bzw. im Knopfbild übermalt.
const CELL_ICON := "res://ui/icons/cells.webp"
## Blitz der Kopfleiste und die ganze Energie-Pille (Mockup-Punkte; in allen Bildschirmen an derselben Stelle)
const TOP_BOLT := Rect2(76, 20, 18, 22)
const TOP_PILL := Rect2(68, 12, 84, 37)
const TOP_PILL_COLOR := Color8(12, 8, 32)
var _cells_top := false
## eigene Kopfleiste (use_top_bar), für Mockups ohne Kopfleiste
var _top_bar: TopBar


func _init(screen_name: String, m: MainMenu, top := {}) -> void:
	super(screen_name)
	menu = m
	top_texts = top


func _ready() -> void:
	super()
	button_pressed.connect(_on_pressed)
	_use_shared_nav()
	_fit_top()
	refresh()


## Zahlen der Kopfleiste nicht in den Plus-Knopf (oder den nächsten Wert) laufen lassen: höchstens so breit,
## wie bis zum nächsten Element rechts in derselben Zeile Platz ist
func _fit_top() -> void:
	for k in top_texts:
		var i := _find_text(top_texts[k])
		if i < 0:
			continue
		var r: Array = []
		for t in data.get("texts", []):
			if int(t["i"]) == i and not (t["lines"] as Array).is_empty():
				r = t["lines"][0]["rect"]
		if r.is_empty():
			continue
		var x0 := float(r[0])
		var cy := float(r[1]) + float(r[3]) * 0.5
		var limit := W
		for t in data.get("texts", []):
			if int(t["i"]) == i or (t["lines"] as Array).is_empty():
				continue
			var o: Array = t["lines"][0]["rect"]
			if float(o[0]) > x0 + 4.0 and absf(float(o[1]) + float(o[3]) * 0.5 - cy) < 12.0:
				# ein „+“ sitzt mittig auf einem runden Knopf (etwa 26 Punkte breit): bis zu dessen linkem Rand
				var left := float(o[0]) + float(o[2]) * 0.5 - 13.0 if str(t["text"]).strip_edges() == "+" else float(o[0])
				limit = minf(limit, left)
		for b in buttons():
			var br: Array = b.info["rect"]
			if float(br[0]) > x0 + 4.0 and float(br[1]) < cy and float(br[1]) + float(br[3]) > cy:
				limit = minf(limit, float(br[0]))
		fit_text(i, limit - x0 - 3.0)


## Eigene Reiterleiste des Mockups ausblenden und die einheitliche darüberlegen (nicht im Kampf-Bildschirm,
## dort ist sie Teil des Hintergrunds)
func _use_shared_nav() -> void:
	if self is HomeScreen:
		# die Leiste gehört hier zum Bild; nur ihre Enden bis zum Bildschirmrand ergänzen (NavBar._draw_sides)
		if _nav_bar == null:
			_nav_bar = NavBar.new()
			_nav_bar.screen = self
			_nav_bar.menu = menu
			_nav_bar.edges_only = true
			place_at(_nav_bar, Rect2(0, NAV_TOP, W, H - NAV_TOP), true)
		return
	var own := false
	var top := 999.0
	for b in _nav_buttons():
		var r: Array = b.info["rect"]
		b.visible = false
		own = true
		var mid := float(r[0]) + float(r[2]) * 0.5
		if str(b.info.get("href", "")) != "#kampf" and not (mid > 150.0 and mid < 240.0):   # nicht der erhöhte Kampf-Knopf
			top = minf(top, float(r[1]))
	if not own or _nav_bar:
		return
	_nav_bar = NavBar.new()
	_nav_bar.screen = self
	_nav_bar.menu = menu
	# eigene Leiste beginnt höher als die einheitliche (Helden, Upgrades): Rand darüber verdecken
	_nav_bar.cover_from = 762.0 if top < 788.0 else 0.0
	place_at(_nav_bar, Rect2(0, NAV_TOP, W, H - NAV_TOP), true)


## Knöpfe der eigenen Reiterleiste im Mockup: mit Reiter-Ziel (#shop …) unten, sonst eine Reihe aus mindestens vier
## Knöpfen ganz unten, die auf andere Zeichenflächen zeigen (ältere Mockups wie „Held aufleveln“)
func _nav_buttons() -> Array:
	var tabs := []
	var row := []
	for b in buttons():
		var href := str(b.info.get("href", ""))
		var r: Array = b.info["rect"]
		if TAB_OF.has(href) and float(r[1]) > 700.0:
			tabs.append(b)
		elif float(r[1]) >= 775.0 and float(r[3]) <= 70.0 and href.ends_with(".dc.html"):
			row.append(b)
	return tabs if not tabs.is_empty() or row.size() < 4 else row


## Ein anderer Zustand legt die Knöpfe neu an: die eigene Reiterleiste wieder ausblenden
func show_state(state_name: String) -> void:
	super(state_name)
	if is_node_ready():
		_use_shared_nav()
		_fit_top()


func _process(delta: float) -> void:
	_tick += delta
	if _tick >= 1.0:
		_tick = 0.0
		refresh_top()


## Alles neu anzeigen (nach Kauf, Wechsel usw.)
func refresh() -> void:
	_fit_top()
	refresh_top()
	bind()
	# bind() darf die Knöpfe ein- und ausblenden; die alte Reiterleiste bleibt trotzdem verborgen
	if _nav_bar:
		_use_shared_nav()


## Von den Bildschirmen überschrieben: eigene Werte eintragen
func bind() -> void:
	pass


## Von den Bildschirmen überschrieben: eigene Knöpfe; true = erledigt
func handle(_b: Dictionary) -> bool:
	return false


## Kopfleiste aus „Upgrades“ oben über den Bildschirm legen (Mockup ohne eigene Kopfleiste)
func use_top_bar() -> void:
	if _top_bar:
		return
	_top_bar = TopBar.new()
	_top_bar.screen = self
	place_at(_top_bar, Rect2(0, 0, W, TopBar.HEIGHT), true)


## Kopfleiste auf Kampfzellen umstellen: Zelle über dem Blitz, Wert „geschenkt+Vorrat“; Antippen öffnet das Nachladen
func use_cells_top() -> void:
	if _cells_top or not top_texts.has("energy"):
		return
	_cells_top = true
	var cover := ColorRect.new()
	cover.color = TOP_PILL_COLOR
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(cover, TOP_BOLT)
	var ic := TextureRect.new()
	ic.texture = load(CELL_ICON)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place_at(ic, Rect2(73, 19, 24, 24))
	var tap := Button.new()
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	tap.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	tap.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	tap.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	tap.pressed.connect(func() -> void:
		Sfx.play("click")
		menu.open_cells())
	place_at(tap, TOP_PILL, true)
	refresh_top()


## Anzeige der Kampfzellen: geschenkte des Tages, dahinter der Vorrat (nur wenn es einen gibt)
static func cells_text() -> String:
	var stock := Save.cells_stock()
	return "%d+%d" % [Save.cells_free(), stock] if stock > 0 else str(Save.cells_free())


## Kosten-Chip eines Knopfes von Energie auf Kampfzellen umstellen. Der Blitz ist Teil des Knopfbildes: Er wird Zeile
## für Zeile mit der Farbe links daneben übermalt (Chip oder Knopf), dann kommt die Zelle an seine Stelle.
## bolt: Rechteck des Blitzes im Knopfbild (Bildpunkte des Bildes, nicht Mockup-Punkte)
func cells_on_button(key: String, bolt: Rect2i) -> void:
	MockScreen.cells_on(button(key), bolt)


## Dasselbe für einen Knopf eines beliebigen Mockup-Bildschirms (z. B. „Nochmal“ im Ergebnis des Mehrspielers)
static func cells_on(b: MockView.MockButton, bolt: Rect2i) -> void:
	if b == null or b.texture == null or b.has_meta("zellen"):
		return
	var img := b.texture.get_image()
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var r := bolt.grow(3).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	for y in range(r.position.y, r.end.y):
		var c := img.get_pixel(maxi(0, r.position.x - 1), y)
		for x in range(r.position.x, r.end.x):
			img.set_pixel(x, y, c)
	var icon := (load(CELL_ICON) as Texture2D).get_image()
	if icon.is_compressed():
		icon.decompress()
	icon.convert(Image.FORMAT_RGBA8)
	var side := bolt.size.y + 4
	icon.resize(side, side, Image.INTERPOLATE_LANCZOS)
	var at := bolt.position + (bolt.size - Vector2i(side, side)) / 2
	img.blend_rect(icon, Rect2i(0, 0, side, side), at)
	b.texture = ImageTexture.create_from_image(img)
	b.set_meta("zellen", true)
	b.queue_redraw()


func refresh_top() -> void:
	if _top_bar:
		_top_bar.queue_redraw()
	if top_texts.has("energy"):
		set_text(top_texts["energy"], cells_text() if _cells_top else "%d/%d" % [Save.energy(), Save.energy_max()])
	if top_texts.has("gold"):
		set_text(top_texts["gold"], num_short(Save.gold()))
	if top_texts.has("gems"):
		set_text(top_texts["gems"], num_short(Save.gems()))
	if top_texts.has("stars"):
		set_text(top_texts["stars"], num_short(Save.stars()))
	if top_texts.has("level"):
		set_text(top_texts["level"], str(Save.max_level()))
	var want := nav_badges()
	for b in buttons():
		var href := str(b.info.get("href", ""))
		if not want.has(href):
			continue
		# Reiterleiste unten, die zum Bild gehört (Kampf-Bildschirm): Punkt an derselben Stelle wie in der
		# einheitlichen Leiste, auch wenn das Mockup dort keinen Punkt vorsieht
		if b.badge_rect.size == Vector2.ZERO and float((b.info["rect"] as Array)[1]) > 700.0 and NAV_BADGES.has(href):
			b.badge_rect = Rect2(NAV_BADGES[href] - Vector2(6, 6), Vector2(12, 12))
		if b.badge_rect.size != Vector2.ZERO:
			b.badge = bool(want[href])
	if _nav_bar:
		_nav_bar.badges = want
		_nav_bar.queue_redraw()


## Rote Punkte an den Reitern unten, auf jedem Bildschirm gleich: Dort wartet etwas (abholen, aufwerten, ziehen)
static func nav_badges() -> Dictionary:
	return {
		"#shop": Save.shop_free_ready() or Save.event_ready() > 0,   # auch: Stufe im Wochen-Event abholbereit
		"#helden": Save.any_hero_ready(),
		"#kampf": not Save.pass_claimable().is_empty() or mission_ready() or Save.daily_ready("daily_date") \
			or Save.daily_ready("wheel_date"),
		"#upgrades": Save.can_buy_tech() or Save.any_ammo_upgrade() or Save.any_booster_upgrade() or Save.can_draw_talent(),
		"#basis": Save.any_building_ready(),
	}


## Eine Tagesmission ist erfüllt und noch nicht abgeholt
static func mission_ready() -> bool:
	var m := Save.missions()
	for id in m["ids"]:
		var d := Save.mission_def(id)
		if not m["claimed"].has(id) and int(m["progress"].get(id, 0)) >= int(d["goal"]):
			return true
	return false


## Kurz für die Kopfleiste: bis 99.999 voll, dann „123K“, ab einer Million „1,23M“
static func num_short(n: int) -> String:
	if absi(n) < 100000:
		return num(n)
	if absi(n) < 1000000:
		return L.t("%dK") % (n / 1000)
	return L.dec("%.2fM" % (n / 1000000.0))


## Zahl mit Tausenderpunkt wie im Mockup („4.573“)
static func num(n: int) -> String:
	var t := str(absi(n))
	var out := ""
	while t.length() > 3:
		out = L.sep(1) + t.right(3) + out
		t = t.left(t.length() - 3)
	return ("-" if n < 0 else "") + t + out


func _on_pressed(b: Dictionary) -> void:
	Sfx.play("click")
	if handle(b):
		return
	var href := str(b.get("href", ""))
	var label := str(b.get("label", ""))
	if TAB_OF.has(href):
		menu.show_tab(TAB_OF[href])
	elif href == "#pass":
		menu.open_battle_pass()
	elif href.ends_with(".dc.html"):
		menu.open_board(href)
	elif label == "Energie kaufen":
		menu.open_energy()
	elif label in ["Gold kaufen", "Edelsteine kaufen"]:
		menu.show_tab("shop")
	elif label == "Profil":
		menu.open_profile()
	elif label == "Einstellungen":
		menu.open_settings()
	elif label == "Schließen":
		menu.close_board(self)
	else:
		menu.toast("Kommt bald")



## Die einheitliche Reiterleiste: Bild aus dem Kampf-Bildschirm, rote Punkte, Antippen wechselt den Reiter,
## der aktive Reiter bekommt eine goldene Marke unter dem Namen
class NavBar:
	extends Control
	var screen: MockView
	var menu: MainMenu
	var badges := {}
	var cover_from := 0.0
	## nur die Enden in den Randstreifen zeichnen (Kampf-Bildschirm: Leiste und Knöpfe kommen dort aus dem Mockup)
	var edges_only := false
	var _tex: Texture2D = preload("res://ui/nav_bar.webp")

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE if edges_only else Control.MOUSE_FILTER_STOP

	func _p(v: Vector2) -> Vector2:
		return (v - Vector2(0, NAV_TOP)) * screen.s

	func _draw() -> void:
		var bg: Texture2D = screen._bg.texture if screen._bg else null
		if edges_only:
			_draw_sides(bg)
			return
		if cover_from > 0.0 and bg:
			# Hintergrund knapp über der alten Leiste nach unten ziehen, damit deren Rand verschwindet
			var k := bg.get_width() / W
			var src := Rect2(0, (cover_from - 1.0) * k, bg.get_width(), 1.0)
			draw_texture_rect_region(bg, Rect2(_p(Vector2(0, cover_from)), Vector2(size.x, 16.0 * screen.s)), src)
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
		if PaintedLabels.needed():
			PaintedLabels.paint(self, PaintedLabels.NAV, PaintedLabels.NAV_SHEET, Vector2(0, NAV_TOP), screen.s)
		_draw_sides(bg)
		var cur := str(menu.current_tab) if menu else ""
		for href in NAV_HITS:
			if TAB_OF[href] == cur and href != "#kampf":
				var r: Rect2 = NAV_HITS[href]
				var c := _p(Vector2(r.get_center().x, 841.5))
				var w := 22.0 * screen.s
				draw_rect(Rect2(c - Vector2(w * 0.5, 1.5 * screen.s), Vector2(w, 3.0 * screen.s)), Color("ffd34d"))
		for href in NAV_BADGES:
			if bool(badges.get(href, false)):
				var p := _p(NAV_BADGES[href])
				draw_circle(p, 6.0 * screen.s, Color(1, 1, 1))
				draw_circle(p, 4.0 * screen.s, Color(1.0, 0.23, 0.19))

	## Schmale Streifen neben dem Mockup (Handys mit Kamera-Aussparung, MockView.FillBands): Die Leiste reicht bis zum
	## Bildschirmrand. Ihr Eckstück (die äußersten CORNER Mockup-Punkte) rückt an den Rand, dazwischen läuft die
	## Leiste glatt weiter; über der Leiste setzt der Hintergrund die alte Leiste des Bildes nicht fort.
	const CORNER := 12.0
	## Himmel im Streifen neben der runden Ecke: ab hier (knapp über der Leiste) bis unter die Ecke (Mockup-Punkte)
	const EDGE_SKY := 770.0
	const EDGE_TO := 790.0

	func _draw_sides(bg: Texture2D) -> void:
		if screen._fill == null or not screen._fill.seamless_sides():
			return
		var k := _tex.get_width() / W
		var th := float(_tex.get_height())
		var cw := CORNER * screen.s
		for side in 2:
			var gap := screen.off.x if side == 0 else screen.size.x - screen.off.x - W * screen.s
			if gap <= 0.5:
				continue
			# x in der Leiste gerechnet: „outer“ ist der Bildschirmrand, „left“ die linke Kante des Streifens
			var outer := -gap if side == 0 else size.x + gap
			var left := -gap if side == 0 else size.x
			if bg and screen._bg_rows.rows.is_empty():
				# im Streifen steht sonst der gespiegelte Rand der Leiste aus dem Bild: bis unter die runde Ecke
				# mit dem Himmel knapp über der Leiste überdecken
				var kb := bg.get_width() / W
				var col := 1.0 if side == 0 else bg.get_width() - 2.0
				var from := cover_from if cover_from > 0.0 else EDGE_SKY
				draw_texture_rect_region(bg, Rect2(left, _p(Vector2(0, from)).y, gap, (EDGE_TO - from) * screen.s),
					Rect2(col, (from - 1.0) * kb, 1.0, 1.0))
			# gerade Spalte der Leiste (bei CORNER) über das alte Eckstück und den Streifen ziehen …
			var col_x := CORNER * k if side == 0 else _tex.get_width() - CORNER * k - 1.0
			draw_texture_rect_region(_tex, Rect2(left + cw if side == 0 else left - cw, 0, gap, size.y), Rect2(col_x, 0, 1.0, th))
			# … und das Eckstück an den Bildschirmrand setzen
			var src_x := 0.0 if side == 0 else _tex.get_width() - CORNER * k
			draw_texture_rect_region(_tex, Rect2(outer if side == 0 else outer - cw, 0, cw, size.y), Rect2(src_x, 0, CORNER * k, th))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var m: Vector2 = (e as InputEventMouseButton).position / screen.s + Vector2(0, NAV_TOP)
			for href in NAV_HITS:
				if (NAV_HITS[href] as Rect2).has_point(m):
					accept_event()
					Sfx.play("click")
					var mm := menu
					mm.close_all_boards()   # in einem Fenster (z. B. „Held aufleveln“): Fenster zu, dann der Reiter
					mm.show_tab(TAB_OF[href])
					return


## Kopfleiste mit Profil, Energie, Gold, Edelsteinen und Einstellungen für Bildschirme, deren Mockup keine hat
## (Reiter „Helden“, Meldung 15.12.2026: beim Freischalten sehen, was man hat). Bild und Maße aus „Upgrades · Tech-Werft“
## (ui_mock/upgrades_tech_neu): die drei Felder freigestellt (ui/kopfleiste/leiste.webp), Knöpfe wie dort; die Werte
## sind live, Antippen wirkt wie in den anderen Reitern.
class TopBar:
	extends Control
	const HEIGHT := 60.0
	const FROM := "upgrades_tech_neu"
	const DIR := "res://ui/kopfleiste/"
	## Knöpfe: Bildfeld und Trefferfeld in Mockup-Punkten, Bezeichnung wie im Mockup (MockScreen._on_pressed)
	const BUTTONS := [
		["knopf0", Rect2(0, 0, 70, 68), Rect2(6, 5, 52, 52), "Profil"],
		["knopf1", Rect2(123, 6, 48, 48), Rect2(131, 12, 32, 36), "Energie kaufen"],
		["knopf2", Rect2(219, 6, 48, 48), Rect2(227, 12, 32, 36), "Gold kaufen"],
		["knopf3", Rect2(309, 6, 48, 48), Rect2(317, 12, 32, 36), "Edelsteine kaufen"],
		["knopf4", Rect2(342, 2, 48, 56), Rect2(350, 10, 40, 42), "Einstellungen"],
	]
	var screen: MockScreen
	var _strip: Texture2D = preload("res://ui/kopfleiste/leiste.webp")
	var _tex := {}
	var _texts: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		for b in BUTTONS:
			_tex[b[0]] = load(DIR + str(b[0]) + ".webp")
		var lay: Dictionary = MockView.layout_of(FROM)
		for t in lay.get("states", {}).get("main", {}).get("texts", []):
			if float(t["lines"][0]["rect"][1]) < HEIGHT:
				_texts.append(t)

	func _values() -> Array:
		var e := "%d/%d" % [Save.energy(), Save.energy_max()]
		return [str(Save.max_level()), e, "+", MockScreen.num_short(Save.gold()), "+", MockScreen.num_short(Save.gems()), "+"]

	func _draw() -> void:
		var s := screen.s
		draw_texture_rect(_strip, Rect2(Vector2.ZERO, Vector2(MockView.W, HEIGHT) * s), false)
		for b in BUTTONS:
			var r: Rect2 = b[1]
			draw_texture_rect(_tex[b[0]], Rect2(r.position * s, r.size * s), false)
		var vals := _values()
		for k in mini(_texts.size(), vals.size()):
			var t: Dictionary = _texts[k]
			var r: Array = t["lines"][0]["rect"]
			var txt := str(vals[k])
			var fs := maxi(1, roundi(float(t["size"]) * s))
			var font := MockFonts.font(str(t["family"]), int(t["weight"]))
			var rect := Rect2(Vector2(r[0], r[1]) * s, Vector2(r[2], r[3]) * s)
			var left := str(t.get("align", "center")) in ["left", "start"]
			if left:
				# Wert bis kurz vor den Plus-Knopf (der nächste Text rechts davon)
				var room := 40.0
				if k + 1 < _texts.size():
					var n: Array = _texts[k + 1]["lines"][0]["rect"]
					room = float(n[0]) + float(n[2]) * 0.5 - 13.0 - float(r[0]) - 3.0
				while fs > 6 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room * s:
					fs -= 1
			var asc := font.get_ascent(fs)
			var base_y := rect.position.y + (rect.size.y - (asc + font.get_descent(fs))) * 0.5 + asc
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var x := rect.position.x if left else rect.position.x + (rect.size.x - tw) * 0.5
			draw_string(font, Vector2(x, base_y), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, MockFonts.color(str(t["color"])))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
				and not (e as InputEventMouseButton).pressed:
			var p := (e as InputEventMouseButton).position / screen.s
			for b in BUTTONS:
				if (b[2] as Rect2).has_point(p):
					accept_event()
					screen._on_pressed({"label": b[3], "href": ""})
					return
