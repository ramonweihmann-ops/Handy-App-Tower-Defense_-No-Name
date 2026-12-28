class_name HeroPickBoard
extends MockView
## Heldenauswahl beim Kampfstart nach dem freigegebenen Mockup „Kampf · Heldenauswahl beim Start“
## (Entwurf Vorlage_Raw/Heldenauswahl_Start_v1). Die Box mit Überschrift, Untertitel und Hinweis kommt aus
## dem Export ui_mock/heldenwahl; die Karten zeichnet das Spiel selbst, weil die angebotenen Helden wechseln:
## Rahmen und Kopf in der Waffenfarbe, Waffensymbol, Figur (ui/heroes2d) auf dem Podest, Name, Beruf,
## Beschreibung, grüner Knopf „Auswählen“. Die ganze Karte ist antippbar. Dahinter bleibt der Kampf sichtbar.

signal picked(id: String)
## „Zurück zum Menü“ unter der Box: versehentlich gestartet (main gibt Energie bzw. Kampfzellen zurück)
signal back
## „Neu mischen“ neben „Zurück zum Menü“ (main lost aus und öffnet die Auswahl neu)
signal reroll

## Karten im Mockup (Punkte): Box links 12, oben 222; Karten 112 × 274, 5 Abstand, oben 325.
## GROW: Box und Karten sind um diese Höhe nach oben größer als im Mockup, damit unter dem Namen das
## Stufenschild Platz hat (Heldenstufe aus der Sammlung, Mockup „Heldenstufe im Kampf“)
const GROW := 22.0
const CARD_W := 112.0
const CARD_H := 274.0 + GROW
const CARD_GAP := 5.0
const CARD_TOP := 325.0 - GROW
## Waffenfarben wie im Mockup; Helden ohne Eintrag nehmen ihre Heldenfarbe
const WEAPON_COL := {"brocken": "#e8642c", "kalle": "#4fd2f2", "iska": "#3f7df0"}
## Lange Waffennamen zweizeilig wie „Maschinen-/gewehr“ im Mockup
const WRAP := {"Maschinengewehr": "Maschinen-\ngewehr", "Präzisionsgewehr": "Präzisions-\ngewehr",
	"Schraubenwerfer": "Schrauben-\nwerfer", "Raketenfäuste": "Raketen-\nfäuste", "Funkenpistole": "Funken-\npistole", "Blütenwirbel": "Blüten-\nwirbel"}

var options: Array = []
var _hint_text := ""
## Im geführten Einstieg (erste Heldenauswahl) aus: dort steht die Sprechblase an dieser Stelle
var show_back := true
## Knopf „Neu mischen“; null = keiner (geführter Einstieg, Aufstellung mit höchstens drei Helden)
var mix: Reroll
var mix_button: RerollButton
## Gerade läuft ein Video: nichts antippbar
var locked := false
## Frisch gemischt: die Karten blättern sich wie bei der Kartenwahl auf
var dealt := false
## Knopf unter der Box (Punkte): Box endet bei 640, die Kampfleiste beginnt bei 690
const BACK_RECT := Rect2(100, 650, 190, 34)
## Beide Knöpfe nebeneinander (Mockup „Neu mischen“)
const BACK_LEFT := Rect2(16, 649, 162, 36)
const REROLL_RECT := Rect2(188, 647, 186, 40)


func _init(ids: Array) -> void:
	super("heldenwahl")
	options = ids


func _ready() -> void:
	super()
	_fill.visible = false
	_grow_box()
	# Hinweis unter den Karten: passt sich an Anzahl und Art der angebotenen Helden an
	var starts := options.filter(func(id: String) -> bool: return GameData.is_starter(id)).size()
	if starts == options.size():
		_hint_text = ["Ein starker Start-Held", "Beide sind starke Start-Helden", "Alle drei sind starke Start-Helden"][clampi(options.size(), 1, 3) - 1]
	else:
		_hint_text = "Verstärkungen im Kampf dazurufen"
	set_text("Alle drei sind starke Start-Helden", _hint_text)
	var n := options.size()
	var total := n * CARD_W + (n - 1) * CARD_GAP
	for i in n:
		var card := Card.new()
		card.board = self
		card.hero_id = str(options[i])
		place_at(card, Rect2(195.0 - total * 0.5 + i * (CARD_W + CARD_GAP), CARD_TOP, CARD_W, CARD_H), true)
		if dealt:
			_deal(card, i)
	if show_back:
		var b := BackButton.new()
		b.board = self
		place_at(b, BACK_LEFT if mix else BACK_RECT, true)
	if mix:
		mix_button = RerollButton.new()
		mix_button.bind(mix)
		mix_button.pressed.connect(func() -> void:
			if not locked:
				mix.press(mix_button, self, reroll.emit))
		place_at(mix_button, REROLL_RECT, true)


## Karte schnell aufblättern, eine nach der anderen, jede mit einem „Fluff“
func _deal(card: Card, i: int) -> void:
	card.scale.x = 0.02
	var tw := create_tween()
	tw.tween_interval(i * CardPick.DEAL_DELAY)
	tw.tween_callback(func() -> void:
		card.pivot_offset = card.size * 0.5
		Sfx.play("flip", 0.05))
	tw.tween_property(card, "scale:x", 1.0, CardPick.DEAL_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Box um GROW nach oben verlängern: Überschriften rücken hoch, ein schlichter Streifen der Box (ohne Rand-
## schmuck, hinter den Karten) wird gedehnt; der untere Teil mit Hinweis und Rand bleibt, wo er war
func _grow_box() -> void:
	data = data.duplicate(true)
	for t in data.get("texts", []):
		if int(t["i"]) <= 2:
			for l in t["lines"]:
				l["rect"][1] = float(l["rect"][1]) - GROW
	# Box im Bild: 205–683 (478 Punkte); gedehnt wird 400–500
	data["bg_rows"] = [[205.0 - GROW, 400.0 - GROW, 0.0, 195.0], [400.0 - GROW, 500.0, 195.0, 100.0], [500.0, 683.0, 295.0, 183.0]]
	_bg_rows.rows = data["bg_rows"]
	_layout()


## Zweitrangiger Knopf „Zurück zum Menü“: dunkel mit hellem Rand, damit „Auswählen“ der Hauptknopf bleibt
class BackButton:
	extends Control
	const TEXT := "Zurück zum Menü"
	var board: HeroPickBoard
	var _pressed := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(e: InputEvent) -> void:
		var down := (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch
		if not down:
			return
		if e.is_pressed():
			_pressed = true
			scale = Vector2.ONE * 0.96
			pivot_offset = size * 0.5
		elif _pressed:
			_pressed = false
			scale = Vector2.ONE
			if Rect2(Vector2.ZERO, size).has_point(e.position) and not board.locked:
				Sfx.play("click")
				board.back.emit()
		accept_event()

	func _draw() -> void:
		var k := size.x / (BACK_LEFT if board.mix else BACK_RECT).size.x
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#241c58")
		sb.set_corner_radius_all(roundi(17 * k))
		sb.border_color = Color("#9d8cf0")
		sb.set_border_width_all(maxi(1, roundi(1.5 * k)))
		sb.shadow_color = Color(0, 0, 0, 0.4)
		sb.shadow_offset = Vector2(0, 3) * k
		sb.shadow_size = roundi(4 * k)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(Vector2.ZERO, size))
		var f := MockFonts.font("Fredoka", 700)
		var fs := maxi(1, roundi((14 if board.mix else 15) * k))
		var label := L.t(TEXT)
		var tw := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var arrow := 12.0 * k
		var x0 := (size.x - tw - arrow) * 0.5
		var cy := size.y * 0.5
		# Pfeil nach links vor dem Text
		var col := Color("#e8e2ff")
		draw_polyline(PackedVector2Array([Vector2(x0 + 6 * k, cy - 5 * k), Vector2(x0 + 1 * k, cy), Vector2(x0 + 6 * k, cy + 5 * k)]), col, 2.2 * k, true)
		draw_string(f, Vector2(x0 + arrow, cy + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## Eine Heldenkarte; zeichnet sich in Mockup-Punkten (k = Bildschirmpunkte je Mockup-Punkt)
class Card:
	extends Control
	var board: HeroPickBoard
	var hero_id := ""
	var _tex: Texture2D
	var _icon: Texture2D
	var _plaque: Texture2D
	var _pressed := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var path := "res://ui/heroes2d/%s.png" % hero_id
		_tex = load(path) if ResourceLoader.exists(path) else null
		_icon = WeaponIcons.texture(str(GameData.HEROES[hero_id].get("family", "")), 64)
		_plaque = load("res://ui/helden_v2/stufe_plakette.webp")

	func _gui_input(e: InputEvent) -> void:
		var down := (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or e is InputEventScreenTouch
		if not down:
			return
		if e.is_pressed():
			_pressed = true
			scale = Vector2.ONE * 0.97
			pivot_offset = size * 0.5
		elif _pressed:
			_pressed = false
			scale = Vector2.ONE
			if Rect2(Vector2.ZERO, size).has_point(e.position) and not board.locked:
				Sfx.play("click")
				board.picked.emit(hero_id)
		accept_event()

	func _col() -> Color:
		var d: Dictionary = GameData.HEROES[hero_id]
		return Color(WEAPON_COL[hero_id]) if WEAPON_COL.has(hero_id) else (d["color"] as Color).lightened(0.12)

	func _box(r: Rect2, fill: Color, radius: float, border := Color(0, 0, 0, 0), bw := 0.0, shadow := Color(0, 0, 0, 0), sh_off := Vector2.ZERO, sh_size := 0.0) -> void:
		var k := size.x / CARD_W
		var sb := StyleBoxFlat.new()
		sb.bg_color = fill
		sb.set_corner_radius_all(roundi(radius * k))
		if bw > 0.0:
			sb.border_color = border
			sb.set_border_width_all(maxi(1, roundi(bw * k)))
		if shadow.a > 0.0:
			sb.shadow_color = shadow
			sb.shadow_offset = sh_off * k
			sb.shadow_size = roundi(sh_size * k)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(r.position * k, r.size * k))

	func _text(t: String, cx: float, top: float, fam: String, weight: int, px: float, col: Color, shadow := Color(0, 0, 0, 0), sh_y := 0.0) -> void:
		t = L.t(t)
		var k := size.x / CARD_W
		var f := MockFonts.font(fam, weight)
		var fs := maxi(1, roundi(px * k))
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var base := top * k + f.get_ascent(fs)
		if shadow.a > 0.0:
			draw_string(f, Vector2(cx * k - w * 0.5, base + sh_y * k), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, shadow)
		draw_string(f, Vector2(cx * k - w * 0.5, base), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

	func _tw(t: String, fam: String, weight: int, px: float) -> float:
		var k := size.x / CARD_W
		return MockFonts.font(fam, weight).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, maxi(1, roundi(px * k))).x / k

	func _draw() -> void:
		var k := size.x / CARD_W
		var d: Dictionary = GameData.HEROES[hero_id]
		var col := _col()
		# Karte: dunkler Grund, Rahmen in der Waffenfarbe, leichter farbiger Schein innen
		_box(Rect2(0, 0, CARD_W, CARD_H), Color("#1d1748"), 14, col, 2.0, Color(0, 0, 0, 0.35), Vector2(0, 4), 6)
		_box(Rect2(2, 2, CARD_W - 4, CARD_H - 4), Color(col.r, col.g, col.b, 0.07), 12)
		# Kopf: Waffenname in der Waffenfarbe, oben etwas heller
		var head := Rect2(4, 4, CARD_W - 8, 34)
		_box(head, col.darkened(0.18), 10)
		_box(Rect2(head.position, Vector2(head.size.x, head.size.y * 0.62)), col, 10)
		draw_line(Vector2(14, 5.2) * k, Vector2(CARD_W - 14, 5.2) * k, Color(1, 1, 1, 0.35), maxf(1.0, k))
		var dark := col.get_luminance() > 0.62
		var tcol := Color("#0b2f4a") if dark else Color.WHITE
		var tsh := Color(1, 1, 1, 0.45) if dark else col.darkened(0.55)
		var weapon := L.t(str(d["weapon"]))
		var lines: PackedStringArray = [weapon]
		var px := 11.5
		var icon_w := 22.0 if _icon else 0.0
		if _tw(weapon, "Fredoka", 700, px) + icon_w > head.size.x - 4:
			if WRAP.has(weapon):
				lines = WRAP[weapon].split("\n")
			elif weapon.contains(" "):
				lines = weapon.split(" ", true, 1)   # Übersetzungen: am Leerzeichen
			while px > 9.0 and _tw(lines[0], "Fredoka", 700, px) + icon_w > head.size.x - 4:
				px -= 0.5
		var tw := 0.0
		for l in lines:
			tw = maxf(tw, _tw(l, "Fredoka", 700, px))
		var x0 := head.get_center().x - (tw + icon_w) * 0.5
		if _icon:
			draw_texture_rect(_icon, Rect2(Vector2(x0, head.get_center().y - 8) * k, Vector2(19, 16) * k), false)
		var lh := px * 1.05
		var ty := head.get_center().y - lh * lines.size() * 0.5 - px * 0.08
		for i in lines.size():
			_text(lines[i], x0 + icon_w + tw * 0.5, ty + i * lh, "Fredoka", 700, px, tcol, tsh, 1.0)
		# Podest: leuchtende Ellipse unter der Figur
		draw_set_transform(Vector2(56, 145) * k, 0.0, Vector2(1.0, 18.0 / 86.0))
		draw_circle(Vector2.ZERO, 43 * k, Color(0.24, 0.47, 0.86, 0.32))
		draw_circle(Vector2.ZERO, 30 * k, Color(0.44, 0.88, 1.0, 0.28))
		draw_arc(Vector2.ZERO, 43 * k, 0, TAU, 48, Color(0.44, 0.88, 1.0, 0.6), 1.5 * k, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Figur: 112 hoch, Füße auf dem Podest
		if _tex:
			var th := 112.0
			var tw2 := th * _tex.get_width() / float(_tex.get_height())
			if tw2 > CARD_W - 6:
				tw2 = CARD_W - 6
				th = tw2 * _tex.get_height() / float(_tex.get_width())
			draw_texture_rect(_tex, Rect2(Vector2(56 - tw2 * 0.5, 152 - th) * k, Vector2(tw2, th) * k), false)
		# Name, Beruf, Beschreibung
		# Name immer ganz in der Karte: lange Namen wie „Käpt'n Margot“ werden kleiner, bleiben aber mittig auf der Zeile
		var name := str(d["name"])
		var npx := 21.0
		while npx > 12.0 and _tw(name, "Fredoka", 700, npx) > CARD_W - 10:
			npx -= 0.5
		_text(name, 56, 158.5 + (21.0 - npx) * 0.55, "Fredoka", 700, npx, Color("#ffd34d"), Color("#7a4a00"), 2.0)
		# Stufenschild wie in der Heldensammlung (gleiches Bild, gleiche Schrift)
		var pl := Rect2(25, 184, 62, 23)
		if _plaque:
			draw_texture_rect(_plaque, Rect2(pl.position * k, pl.size * k), false)
		var f := MockFonts.font("Fredoka", 700)
		var fs := maxi(1, roundi(11.5 * k))
		var lt := L.t("Stufe %d") % Save.hero_level(hero_id)
		var lw := f.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2(pl.get_center().x * k - lw * 0.5, pl.get_center().y * k + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color8(74, 32, 0))
		var role := str(d["role"])
		var rpx := 11.0
		while rpx > 9.0 and _tw(role, "Nunito", 700, rpx) > CARD_W - 6:
			rpx -= 0.5
		_text(role, 56, 185.5 + GROW, "Nunito", 700, rpx, Color("#cfc8f0"))
		_desc(str(d["blurb"]))
		# Knopf „Auswählen“
		var btn := Rect2(7, CARD_H - 8 - 30, CARD_W - 14, 30)
		_box(btn, Color("#3fbf3a"), 10, Color(0, 0, 0, 0), 0, Color("#23802a"), Vector2(0, 3), 0.1)
		_box(Rect2(btn.position, Vector2(btn.size.x, btn.size.y * 0.6)), Color("#7ce85a"), 10)
		draw_line((btn.position + Vector2(10, 1.6)) * k, (btn.position + Vector2(btn.size.x - 10, 1.6)) * k, Color(1, 1, 1, 0.55), maxf(1.0, 1.6 * k))
		_text("Auswählen", 56, btn.position.y + 5, "Fredoka", 700, 15, Color("#0f3d12"))

	## Beschreibung in höchstens zwei Zeilen (10 px wie im freigegebenen Mockup, sonst etwas kleiner)
	func _desc(t: String) -> void:
		var avail := CARD_W - 4
		var px := 10.0
		var lines := _wrap(t, px, avail)
		while lines.size() > 2 and px > 8.5:
			px -= 0.5
			lines = _wrap(t, px, avail)
		var lh := px * 1.38
		for i in mini(lines.size(), 2):
			_text(lines[i], 56, 205 + GROW + i * lh, "Nunito", 800, px, Color.WHITE)

	func _wrap(t: String, px: float, avail: float) -> PackedStringArray:
		var words := L.t(t).split(" ")
		if _tw(t, "Nunito", 800, px) > avail:
			# zwei Zeilen, so gleich lang wie möglich
			var best: PackedStringArray = []
			var best_w := INF
			for i in range(1, words.size()):
				var a := " ".join(words.slice(0, i))
				var b := " ".join(words.slice(i))
				var w := maxf(_tw(a, "Nunito", 800, px), _tw(b, "Nunito", 800, px))
				if w <= avail and w < best_w:
					best_w = w
					best = [a, b]
			if not best.is_empty():
				return best
		var out: PackedStringArray = []
		var cur := ""
		for w in L.t(t).split(" "):
			var test := w if cur == "" else cur + " " + w
			if cur != "" and _tw(test, "Nunito", 800, px) > avail:
				out.append(cur)
				cur = w
			else:
				cur = test
		if cur != "":
			out.append(cur)
		return out
