class_name OfferPaint
## Zeichenhilfen der Angebote (Karten im Shop, Kacheln der Hauptseite, Angebots-Fenster) nach dem Mockup „Angebote und
## Aktionen“ vom 29.12.2026. Alle Maße in Mockup-Punkten, k = Bildpunkte je Punkt.

const ICON := {"gold": "gold", "gems": "gems", "cards": "cards", "hero": "cards", "stars": "stars", "energy": "energy"}
const CREAM := Color("#fff7ea")
const YELLOW := Color("#ffe27a")
const BROWN := Color("#5a2400")
## Farben der Karten: oben, unten
const COLORS := {"gr": [Color("#4fd268"), Color("#1c8d4b")], "bl": [Color("#4c7cf0"), Color("#2b41b4")],
	"ro": [Color("#ef5b86"), Color("#b0265f")], "or": [Color("#f0a13a"), Color("#b9590f")],
	"vi": [Color("#a565f5"), Color("#5b2cc4")], "gd": [Color("#ffcf4d"), Color("#d9790f")],
	"pr": [Color("#e23c4e"), Color("#8a2bb0")]}
## Schatten der Schriften: [Versatz nach unten, Farbe]
const DARK := [[2.0, Color(0, 0, 0, 0.4)]]
const TITLE := [[4.0, Color(0, 0, 0, 0.33)], [2.0, Color("#7a3b00")]]

static var _tex := {}


static func tex(path: String) -> Texture2D:
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]


static func icon(type: String) -> Texture2D:
	return tex("res://ui/icons/%s.webp" % ICON.get(type, type))


static func hero(id: String) -> Texture2D:
	return tex("res://ui/portraits/%s.webp" % id)


static func chest() -> Texture2D:
	return tex("res://ui/angebote/truhe.webp")


## Fläche einer Karte als Bildschirm-Element (Shader); in place_bg() auf die Größe bringen
static func background(size: Vector2, colors: String, set := {}) -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/angebot_karte.gdshader")
	m.set_shader_parameter("karte", size)
	m.set_shader_parameter("oben", COLORS[colors][0])
	m.set_shader_parameter("unten", COLORS[colors][1])
	m.set_shader_parameter("quer", colors == "pr")
	for key in set:
		m.set_shader_parameter(key, set[key])
	r.material = m
	r.set_meta("size", size)
	r.set_meta("edge", float(set.get("rand", 14.0)))
	return r


static func place_bg(r: ColorRect, k: float) -> void:
	var e := float(r.get_meta("edge"))
	r.position = Vector2(-e, -e) * k
	r.size = ((r.get_meta("size") as Vector2) + Vector2(e, e) * 2.0) * k


## Text mit der senkrechten Mitte auf y; align -1 = links ab x, 0 = mittig um x, 1 = rechts bis x. Wird kleiner, wenn er
## breiter als wide wäre. Zurück kommt die Breite.
static func text(ci: CanvasItem, k: float, s: String, x: float, y: float, size: float, col := CREAM, align := 0, wide := 0.0,
		family := "Fredoka", weight := 700, shadows := DARK) -> float:
	if s == "":
		return 0.0
	var f := MockFonts.font(family, weight)
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * size / 64.0
	if wide > 0.0 and w > wide:
		size *= wide / w
		w = wide
	var fs := maxi(1, roundi(size * k))
	var at := Vector2((x - w * (0.0 if align < 0 else (0.5 if align == 0 else 1.0))) * k, y * k + size * k * 0.355)
	for sh in shadows:
		ci.draw_string(f, at + Vector2(0, float(sh[0]) * k), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, sh[1])
	ci.draw_string(f, at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	return w


static func width(s: String, size: float, family := "Fredoka", weight := 700) -> float:
	return MockFonts.font(family, weight).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * size / 64.0


## Bild mit der Höhe h: mittig um x, Oberkante y
static func image(ci: CanvasItem, k: float, t: Texture2D, x: float, y: float, h: float, mod := Color.WHITE) -> void:
	if t:
		var w := h * t.get_width() / float(t.get_height())
		ci.draw_texture_rect(t, Rect2((x - w * 0.5) * k, y * k, w * k, h * k), false, mod)


static func box(ci: CanvasItem, k: float, r: Rect2, rad: float, top: Color, bottom := Color(0, 0, 0, -1)) -> void:
	MockPaint.rrect(ci, Rect2(r.position * k, r.size * k), rad * k, top, bottom)


static func border(ci: CanvasItem, k: float, r: Rect2, rad: float, col: Color, w: float) -> void:
	MockPaint.border(ci, Rect2(r.position * k, r.size * k), rad * k, col, w * k)


## Goldenes Schild („Gold aus 3 Siegen“), Höhe 24 (klein 20); x wie bei text(). Zurück kommt die Breite.
static func chip(ci: CanvasItem, k: float, s: String, x: float, top: float, align := 0, wide := 0.0, size := 14.0) -> float:
	var h := size + 10.0 if size > 13.0 else size + 8.0
	var w := width(s, size) + 24.0
	if wide > 0.0:
		w = minf(w, wide)
	var r := Rect2(x - w * (0.0 if align < 0 else 0.5), top, w, h)
	if ci:
		box(ci, k, Rect2(r.position + Vector2(0, 2), r.size), h * 0.5, Color(0, 0, 0, 0.33))
		box(ci, k, r, h * 0.5, Color.WHITE)
		box(ci, k, r.grow(-2.0), h * 0.5 - 2.0, Color("#fff6c9"), Color("#ffd23f"))
		text(ci, k, s, r.get_center().x, r.get_center().y, size, BROWN, 0, w - 16.0, "Fredoka", 700, [])
	return w


## Dunkles Schild mit der Restzeit („noch 2 Tage“)
static func clock(ci: CanvasItem, k: float, s: String, x: float, top: float, align := 0, wide := 150.0) -> void:
	var w := minf(width(s, 12.0, "Nunito", 800) + 22.0, wide)
	var r := Rect2(x - w * (0.0 if align < 0 else 0.5), top, w, 22)
	box(ci, k, r, 11, Color(0, 0, 0, 0.33))
	text(ci, k, s, r.get_center().x, r.get_center().y, 12, YELLOW, 0, w - 16.0, "Nunito", 800, [])


## Kästchen mit Symbol und Menge
static func item(ci: CanvasItem, k: float, r: Rect2, type: String, amount: int, icon_h := 30.0, size := 13.0) -> void:
	box(ci, k, r, 10, Color(0, 0, 0, 0.33))
	border(ci, k, r, 10, Color(1, 1, 1, 0.31), 1.0)
	var c := r.get_center()
	var gap := 4.0
	var top := c.y - (icon_h + gap + size) * 0.5
	image(ci, k, icon(type), c.x, top, icon_h)
	text(ci, k, "×" + MetaData.dots(amount), c.x, top + icon_h + gap + size * 0.5, size, CREAM, 0, r.size.x - 4.0)


## Grüner Preis-Knopf um die Mitte c, er atmet und ein Lichtstreifen läuft darüber (t = Zeit). gem = Edelstein vor dem
## Preis, dim = gerade nicht zu haben (ruhig und blasser). Zurück kommt seine Fläche.
static func button(ci: CanvasItem, k: float, s: String, c: Vector2, t: float, size := 21.0, wide := 0.0, gem := false, dim := false, down := false) -> Rect2:
	var gw := size * 1.15 if gem else 0.0
	var w := width(s, size) + 36.0 + gw
	if wide > 0.0:
		w = minf(w, wide)
	var h := size * 1.15 + 16.0
	var r := Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h))
	if ci == null:
		return r
	var z := 1.0 if dim else (0.95 if down else 1.03 + 0.03 * sin(t * TAU / 1.8))
	var a := 0.6 if dim else 1.0
	ci.draw_set_transform(c * k * (1.0 - z), 0.0, Vector2(z, z))
	box(ci, k, Rect2(r.position + Vector2(0, 4), r.size), 12, Color(Color("#23822a"), a))
	box(ci, k, r, 12, Color(Color("#c9ffb0"), a))
	box(ci, k, Rect2(r.position + Vector2(0, 2), r.size - Vector2(0, 2)), 11, Color(Color("#8bf06a"), a), Color(Color("#45c23a"), a))
	if not dim:
		var ph := fposmod(t, 3.4) / 3.4
		if ph > 0.45 and ph < 0.85:
			var x := r.position.x + lerpf(-0.5, 1.3, smoothstep(0.45, 0.85, ph)) * w
			var band := PackedVector2Array([Vector2(x + 7, r.position.y), Vector2(x + 25, r.position.y), Vector2(x + 13, r.end.y), Vector2(x - 5, r.end.y)])
			for poly in Geometry2D.intersect_polygons(band, MockPaint.rounded(r, 12)):
				for i in poly.size():
					poly[i] *= k
				ci.draw_colored_polygon(poly, Color(1, 1, 1, 0.5))
	var tw := w - 24.0 - gw
	text(ci, k, s, c.x + gw * 0.5, c.y, size, Color("#0f3d12"), 0, tw, "Fredoka", 700, [])
	if gem:
		var real := minf(width(s, size), tw)
		image(ci, k, icon("gems"), c.x - real * 0.5 - 1.0, c.y - size * 0.52, size * 1.05)
	ci.draw_set_transform(Vector2.ZERO)
	return r


## Funkelnder Stern: blitzt alle 2,6 Sekunden einmal auf (delay verschiebt ihn)
static func sparkle(ci: CanvasItem, k: float, at: Vector2, t: float, delay: float, size := 13.0) -> void:
	var ph := fposmod(t - delay, 2.6) / 2.6
	if ph > 0.55:
		return
	var z := (smoothstep(0.0, 0.28, ph) if ph < 0.28 else 1.0 - smoothstep(0.28, 0.55, ph)) * 1.15
	if z < 0.05:
		return
	var pts := PackedVector2Array()
	for i in 8:
		var v := Vector2.UP.rotated(i * PI / 4.0 + minf(ph / 0.28, 1.0) * PI / 4.0)
		pts.append((at + v * size * 0.5 * z * (1.0 if i % 2 == 0 else 0.28)) * k)
	ci.draw_colored_polygon(pts, Color("#fffbe6"))
