class_name HomeScreen
extends MockScreen
## Hauptbildschirm „Abenteuer-Pfad“ (Mockup „1 · Abenteuer-Pfad“): Welt mit fünf Leveln als Pfad,
## Angebote links, Täglich/Glücksrad/Missionen/Shop rechts, großer Spielen-Knopf: Er öffnet die Auswahl „Spielmodi“
## (ModesBoard) mit vorausgewählter Kampagne (seit 28.12.2026).
## Die Level-Knoten zeichnet das Spiel selbst (geschafft, ausgewählt, gesperrt) mit den Bildern
## aus dem Mockup.

## Boss-Marker im Mockup „1 · Abenteuer-Pfad (neu, Comic v4)“ (Mitte 200, 256)
const BOSS_RECT := Rect2(168, 224, 64, 64)
## Boss der gewählten Welt im Portal (Mockups „Abenteuer-Pfad · Boss Welt 2/4“, freigegeben 20.11.2026): rundes Porträt
## über dem gemalten Portal, ui/bosse/welt_NN.webp (gerendert mit tests/boss_portrait.gd in der Färbung der Welt)
const BOSS_PORTRAIT := Rect2(171.5, 229.5, 57, 57)

var _path: PathLayer
## Angebots-Kacheln links (Fassung B vom 29.12.2026): [große, kleine, kleine] und woraus sie gebaut sind
var _tiles: Array = []
var _tiles_key := ""
## Das Mockup zeigt das Spiel mit Kamera-Leiste (29 Punkte): so viel kleiner ist es dort gezeichnet
const TILE_ZOOM := 390.0 / 376.6
## Goldfläche des Spielen-Knopfs im Startbild (ohne die dunkle Unterkante); in „Spielmodi“ liegt der Knopf genau dort
const PLAY := Rect2(68.7, 653.7, 251, 51.5)

var _play_line: PlayLabel


func _init(m: MainMenu) -> void:
	super("home", m, {"level": "12", "energy": "25/30", "gold": "4.573", "gems": "350"})


func _ready() -> void:
	super()
	_path = PathLayer.new()
	_path.home = self
	place_at(_path, Rect2(0, 0, W, H))
	_path.mouse_filter = Control.MOUSE_FILTER_PASS
	if PaintedLabels.needed():
		var words := PaintedLabels.new()
		words.view = self
		place_at(words, Rect2(0, 0, W, H))
	_play_line = PlayLabel.new()
	_play_line.icon = load("res://ui/icons/energy.webp")
	place_at(_play_line, PLAY, true)
	bind()


func world() -> int:
	return GameData.world_of(menu.selected_level)


func bind() -> void:
	set_text("Stufe 2", L.t("Stufe %d") % Save.pass_level())
	set_text("Abholen!", "Abholen!" if not Save.pass_claimable().is_empty() else "Ansehen")
	if L.lang != "de":
		center_text("Abholen!")
		fit_text("Stufe 2", 46.0)  # sonst stößt „Niveau 0“ an den Knopf
	var w := world()
	set_text("WELT 1", L.t("WELT %d") % (w + 1))
	var name := L.t(GameData.WORLDS[w]["name"])
	var dash := name.find("-")
	var shown := name
	if dash > 0:
		shown = name.substr(0, dash + 1) + "\n" + name.substr(dash + 1)
	elif name.length() > (14 if L.lang == "de" else 12) and name.contains(" "):
		# lange Namen ohne Bindestrich (z. B. „Thron der Zauberin“) am Leerzeichen nahe der Mitte umbrechen
		var best := -1
		for i in name.length():
			if name[i] == " " and (best < 0 or absi(i - name.length() / 2) < absi(best - name.length() / 2)):
				best = i
		shown = name.substr(0, best) + "\n" + name.substr(best + 1)
	set_text("Schleim-Welt", shown)
	if _play_line:
		_play_line.left = L.t("Level %d") % menu.selected_level
		_play_line.right = str(MetaData.ENERGY_COST)
		_play_line.queue_redraw()
	var badges := {"Tägliche Belohnung": Save.daily_ready("daily_date"), "Glücksrad": Save.daily_ready("wheel_date"),
		"Missionen": menu.mission_ready()}
	for b in buttons():
		var lab := str(b.info.get("label", ""))
		if badges.has(lab):
			b.badge = bool(badges[lab])
	var prev := button("Vorherige Welt")
	if prev:
		prev.modulate.a = 1.0 if w > 0 else 0.35
	var next := button("Nächste Welt")
	if next:
		next.modulate.a = 1.0 if (w + 1) * GameData.LEVELS_PER_WORLD < Save.max_level() else 0.35
	if _path:
		_path.queue_redraw()
	_build_tiles()


## Kacheln neu anlegen, wenn sich ein Angebot geändert hat (Kauf, neuer Tag, neues Level)
func _build_tiles() -> void:
	var big := Offers.home_big()
	var small := Offers.home_small()
	var key := "%s|%s|%s|%d|%s" % [big, small, OfferList.key(), Save.starter_days(), L.lang]
	if _path == null or key == _tiles_key:
		return
	_tiles_key = key
	for t in _tiles:
		if is_instance_valid(t):
			t.queue_free()
	_tiles.clear()
	if big != "":
		_add_tile(big, true, Vector2(7.5, 204))
	for i in small.size():
		_add_tile(small[i], false, Vector2(11.7, (349.0 if big != "" else 214.0) + i * OfferTile.GAP * TILE_ZOOM))


func _add_tile(id: String, big: bool, at: Vector2) -> void:
	var t := OfferTile.new(id, big)
	t.on_tap = menu.open_offer
	place_at(t, Rect2(at, (OfferTile.BIG if big else OfferTile.SMALL) * TILE_ZOOM), true)
	_tiles.append(t)


func handle(b: Dictionary) -> bool:
	var label := str(b.get("label", ""))
	var href := str(b.get("href", ""))
	match label:
		"Vorherige Welt":
			_change_world(-1)
			return true
		"Nächste Welt":
			_change_world(1)
			return true
		"Tägliche Belohnung":
			menu.open_daily()
			return true
		"Glücksrad":
			# Der Knopf hat im Mockup kein Ziel; das Glücksrad ist das Mockup „Artboard-zqpq“
			menu.open_board("Artboard-zqpq.dc.html")
			return true
	if href == "#kampf" and b.get("rect", [0, 0, 0, 0])[1] > 600 and b.get("rect")[1] < 760:
		menu.open_board("Spielmodi.dc.html")  # großer Spielen-Knopf: erst die Auswahl, Kampagne vorausgewählt
		return true
	return false


func _change_world(d: int) -> void:
	var w := clampi(world() + d, 0, GameData.WORLDS.size() - 1)
	var first := w * GameData.LEVELS_PER_WORLD + 1
	if first > Save.max_level():
		return
	var last := first + GameData.LEVELS_PER_WORLD - 1
	menu.selected_level = clampi(Save.max_level(), first, last)
	bind()


## Level-Knoten, Sterne, Held und Namensschild – mit den Bildern aus dem Mockup
class PathLayer:
	extends Control
	var home: HomeScreen
	var _cache := {}

	func _ready() -> void:
		# Bilder vorab laden; frisch geladene Bilder sind im ersten Bild noch nicht bereit
		for id in ["node_done", "node_cur", "cur_glow", "map_hero", "lvl_tag", "boss_lock"]:
			_tex(id)
		await get_tree().process_frame
		queue_redraw()

	func _slot_rects() -> Array[Rect2]:
		var out: Array[Rect2] = []
		for id in ["node_done", "node_done_1", "node_done_2", "node_cur"]:
			out.append(home.live_rect(id))
		out.append(BOSS_RECT)
		return out

	## Porträt des Bosses einer Welt (0-basiert); fehlt es, bleibt das gemalte Portal
	func _boss_tex(w: int) -> Texture2D:
		var key := "boss_%d" % w
		if not _cache.has(key):
			var path := "res://ui/bosse/welt_%02d.webp" % (w + 1)
			_cache[key] = load(path) if ResourceLoader.exists(path) else null
		return _cache[key]

	func _tex(id: String) -> Texture2D:
		if not _cache.has(id):
			var l: Dictionary = home._live_info.get(id, {})
			_cache[id] = load("res://ui_mock/home/" + str(l.get("img", ""))) if str(l.get("img", "")) != "" else null
		return _cache[id]

	func _img_rect(id: String) -> Rect2:
		var ir: Array = home._live_info.get(id, {}).get("img_rect", [0, 0, 0, 0])
		return Rect2(ir[0], ir[1], ir[2], ir[3])

	func _r(r: Rect2) -> Rect2:
		return Rect2(r.position * home.s, r.size * home.s)

	## Bild eines Live-Elements so zeichnen, dass seine Mitte bei center liegt
	func _draw_at(id: String, center: Vector2, scale_to := 1.0, mod := Color.WHITE) -> void:
		var tex := _tex(id)
		if tex == null:
			return
		var src := home.live_rect(id)
		var ir := _img_rect(id)
		var k := scale_to
		var off := (ir.position - src.get_center()) * k
		draw_texture_rect(tex, _r(Rect2(center + off, ir.size * k)), false, mod)

	func _draw() -> void:
		var w := home.world()
		var first := w * GameData.LEVELS_PER_WORLD + 1
		var sel := home.menu.selected_level
		var slots := _slot_rects()
		var boss_img := _boss_tex(w)
		if boss_img:
			draw_texture_rect(boss_img, _r(BOSS_PORTRAIT), false)
		_road(slots)
		var cur_src := home.live_rect("node_cur")
		for k in 4:
			var lvl := first + k
			var c := slots[k].get_center()
			var won: bool = Save.data["won_levels"].has("N" + str(lvl))
			var open := lvl <= Save.max_level()
			if lvl == sel:
				_draw_at("cur_glow", c)
				_draw_at("node_cur", c)
				_num(c, lvl, 28, Color(0.35, 0.16, 0.0))
			else:
				var mod := Color.WHITE if open else Color(0.45, 0.45, 0.55)
				_draw_at("node_done", c, 1.0, mod)
				_num(c, lvl, 20, Color(1.0, 0.97, 0.92) if open else Color(0.8, 0.8, 0.85))
			if won:
				_stars(Vector2(c.x, slots[k].end.y + 9.0) if k < 3 or lvl != sel else Vector2(c.x, c.y + 41.0))
		var boss := first + GameData.LEVELS_PER_WORLD - 1
		if boss > Save.max_level():
			_draw_at("boss_lock", home.live_rect("boss_lock").get_center())
		if sel == boss:
			_draw_at("cur_glow", slots[4].get_center(), 1.05)
		# Held und Namensschild am ausgewählten Level. Am Boss-Level kein Namensschild: dort steht schon „BOSS“
		# über dem Portal (Wunsch vom 08.12.2026).
		var idx := clampi(sel - first, 0, 4)
		var sc := slots[idx].get_center()
		var hero_off := home.live_rect("map_hero").get_center() - cur_src.get_center()
		var tag_off := home.live_rect("lvl_tag").get_center() - cur_src.get_center()
		_draw_at("map_hero", sc + hero_off)
		if sel == boss:
			return
		_draw_at("lvl_tag", sc + tag_off)
		var tag_rect := home.live_rect("lvl_tag")
		var name := L.t(GameData.level_name(sel))
		var font := MockFonts.font("Nunito", 800)
		var fs := roundi(12 * home.s)
		var tw := font.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var tc := (sc + tag_off) * home.s
		if tw > tag_rect.size.x * home.s - 16.0 * home.s:
			# längerer Name: Schild breiter zeichnen
			var r := Rect2(tc - Vector2(tw * 0.5 + 10.0 * home.s, tag_rect.size.y * 0.5 * home.s), Vector2(tw + 20.0 * home.s, tag_rect.size.y * home.s))
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.08, 0.05, 0.19, 0.7)
			sb.set_corner_radius_all(roundi(10 * home.s))
			draw_style_box(sb, r)
		draw_string(font, Vector2(tc.x - tw * 0.5, tc.y + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5), name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.97, 0.92))

	## Straße von Level 1 bis zum Boss, durchgehend unter den Knoten und dem Helden. Im Hintergrundbild ist sie dort
	## lückenhaft, wo im Entwurf Knoten, Held und Namensschild standen (beim Freistellen mit weggefallen).
	## Wie im Bild: dunkelviolettes Band mit hellem Rand und hellblauen Mittelstrichen.
	func _road(slots: Array[Rect2]) -> void:
		var s := home.s
		var pts: Array[Vector2] = []
		for r in slots:
			pts.append(r.get_center())
		var line := PackedVector2Array()
		for i in pts.size() - 1:
			var p0: Vector2 = pts[maxi(0, i - 1)]
			var p1: Vector2 = pts[i]
			var p2: Vector2 = pts[i + 1]
			var p3: Vector2 = pts[mini(pts.size() - 1, i + 2)]
			for k in 16:
				var t := k / 16.0
				var t2 := t * t
				var t3 := t2 * t
				var q := 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
				# endet am Rand des Boss-Portals (das Portal ist Teil des Hintergrunds)
				if q.distance_to(pts[-1]) < BOSS_RECT.size.x * 0.5 + 4.0:
					break
				line.append(q * s)
		draw_polyline(line, Color(0.08, 0.05, 0.22, 0.55), 17.0 * s, true)
		draw_polyline(line, Color(0.62, 0.56, 1.0, 0.85), 14.0 * s, true)
		draw_polyline(line, Color(0.25, 0.2, 0.52), 11.0 * s, true)
		# Mittelstriche: 4 Punkte lang, 5 Punkte Abstand
		var dash := PackedVector2Array()
		var acc := 0.0
		for i in line.size() - 1:
			var a0 := line[i]
			var a1 := line[i + 1]
			var seg := a0.distance_to(a1)
			var pos := 0.0
			while pos < seg:
				var phase := fmod(acc + pos, 9.0 * s)
				var on := phase < 4.0 * s
				var step := minf(seg - pos, (4.0 * s - phase) if on else (9.0 * s - phase))
				if on:
					dash.append(a0.lerp(a1, pos / seg))
					dash.append(a0.lerp(a1, (pos + step) / seg))
				pos += maxf(step, 0.01)
			acc += seg
		if dash.size() >= 2:
			draw_multiline(dash, Color(0.45, 0.88, 1.0, 0.95), 2.2 * s, true)

	func _num(c: Vector2, n: int, size: int, col: Color) -> void:
		var font := MockFonts.font("Fredoka", 700)
		var fs := roundi(size * home.s)
		var t := str(n)
		var tw := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := c * home.s + Vector2(-tw * 0.5, (font.get_ascent(fs) - font.get_descent(fs)) * 0.5)
		draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

	func _stars(c: Vector2) -> void:
		for j in 3:
			var p := (c + Vector2((j - 1) * 13.0, 0)) * home.s
			var pts := PackedVector2Array()
			for q in 10:
				var rr := 6.0 * home.s if q % 2 == 0 else 2.7 * home.s
				pts.append(p + Vector2.from_angle(-PI * 0.5 + q * PI / 5.0) * rr)
			draw_colored_polygon(pts, Color(1.0, 0.85, 0.29))

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			var p := get_local_mouse_position() / home.s
			var first := home.world() * GameData.LEVELS_PER_WORLD + 1
			var slots := _slot_rects()
			for k in 5:
				if slots[k].grow(8.0).has_point(p):
					var lvl := first + k
					if lvl <= Save.max_level():
						home.menu.selected_level = lvl
						home.bind()
					else:
						home.menu.toast("Erst das Level davor schaffen")
					accept_event()
					return


## Beschriftung des Spielen-Knopfs (Fassung A, freigegeben 28.12.2026): „SPIELEN“ und darunter eine Zeile, beides genau
## mittig untereinander. Zeile: links ein Text, dann ein Strich und rechts Kosten mit Symbol oder ein kurzer Text.
## Auf der Startseite und in „Spielmodi“ (ModesBoard) dieselbe, damit beide Knöpfe gleich aussehen.
class PlayLabel:
	extends Control
	const INK := Color("#4a2500")
	var left := ""
	var right := ""
	var icon: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		paint(self, Rect2(Vector2.ZERO, size), L.t("SPIELEN"), left, right, icon)

	## r: Fläche des Knopfs in Bildpunkten (51,5 Mockup-Punkte hoch)
	static func paint(ci: CanvasItem, r: Rect2, title: String, a: String, b: String, tx: Texture2D) -> void:
		var k := r.size.y / 51.5
		var room := r.size.x - 36.0 * k
		var f := MockFonts.font("Fredoka", 700)
		var fs := roundi(25.0 * k)
		while fs > 8 and f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			fs -= 1
		_line(ci, f, title, r.get_center().x - f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, r.position.y + 18.5 * k, fs)
		f = MockFonts.font("Nunito", 800)
		var iw := 15.0 * k if tx else 0.0
		var gap := 7.0 * k
		fs = roundi(13.0 * k)
		var wa := 0.0
		var wb := 0.0
		var total := 0.0
		while true:
			wa = f.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			wb = f.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + (iw + 2.0 * k if tx else 0.0)
			total = wa + (gap * 2.0 + 1.5 * k + wb if b != "" else 0.0)
			if total <= room or fs <= 6:
				break
			fs -= 1
		var x := r.get_center().x - total * 0.5
		var y := r.position.y + 38.5 * k
		_line(ci, f, a, x, y, fs)
		if b == "":
			return
		x += wa + gap
		ci.draw_rect(Rect2(x, y - 6.0 * k, 1.5 * k, 12.0 * k), Color(INK, 0.5))
		x += 1.5 * k + gap
		_line(ci, f, b, x, y, fs)
		if tx:
			ci.draw_texture_rect(tx, Rect2(x + wb - iw, y - iw * 0.5, iw, iw), false)

	static func _line(ci: CanvasItem, f: Font, txt: String, x: float, mid: float, fs: int) -> void:
		ci.draw_string(f, Vector2(x, mid + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
