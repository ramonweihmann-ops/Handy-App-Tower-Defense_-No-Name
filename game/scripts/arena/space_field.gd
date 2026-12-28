class_name SpaceField
extends Control
## Spielfeld der Weltraumschlacht: zeichnet, was SpaceSim ausrechnet (Arena, Tore, Kristalle, Figuren, Schüsse, Effekte,
## Zahlen). Maße in Feldeinheiten; die Kamera folgt dem ersten Helden und zeigt nie etwas neben dem Arenabild.

const TILT := SpaceData.TILT
## Ausschnitt: weit genug, dass man sieht, woher die Monster kommen (Wunsch 24.12.2026)
const ZOOM := 0.7
## Platz für die Anzeige über dem Arenabild (Mockup-Punkte)
const HUD_H := 112.0
const ATLAS := 64.0
const INK := Color("#1a1238")

var sim: SpaceSim
var zoom := ZOOM
## Vorschau im Startbildschirm: fester Kasten statt ganzer Bildschirm
var preview := false
var top := 0.0
var _low := false
var figures: SpaceFigures
var _world: Node2D
var _layers := {}
var _tex := {}
var _arena_tex: Texture2D
var _fx_tex: Texture2D
var _font: Font
var _bg: Texture2D
var _seen := Vector2.ZERO   # Kameramitte im Feld
var _half := Vector2(300, 620)


## low = Gerät ist langsam (Save „perf_level“): Figuren gröber
func _init(preview_ := false, low := false) -> void:
	preview = preview_
	_low = low
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func _ready() -> void:
	figures = SpaceFigures.new(144 if _low or preview else 208)
	figures.boss_early = not preview
	add_child(figures)
	_fx_tex = load("res://ui/arena/effekte.webp")
	_font = MockFonts.font("Fredoka", 700, 0)
	for k in ["fuenkchen_geschoss.webp", "bello_ring_norm.png", "bello_ring_wut.png", "lilli_blatt.png", "agent_fadenkreuz.png"]:
		_tex[k] = load("res://fx/" + k)
	for k in SpaceData.MOBS:
		_tex[k] = load("res://ui/arena/%s.webp" % k)
	_tex["schuetze_los"] = load("res://ui/arena/schuetze_los.webp")   # holt aus und schießt
	_world = Node2D.new()
	add_child(_world)
	for l in ["arena", "glow", "floor", "actors", "flash", "air", "nums"]:
		var n := Node2D.new()
		if l in ["glow", "flash"]:
			var m := CanvasItemMaterial.new()
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			n.material = m
		_world.add_child(n)
		_layers[l] = n
		n.draw.connect(Callable(self, "_draw_" + l).bind(n))
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color("#1c0f4d"), Color("#0c0628")])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(1, 1)
	_bg = gt


func show_sim(s: SpaceSim) -> void:
	sim = s
	_arena_tex = load("res://ui/arena/arena_%s.webp" % s.arena)
	(_layers["arena"] as Node2D).queue_redraw()


## Ein Bild: Bewegungen weiter, Kamera nachführen, neu zeichnen
func frame(dt: float) -> void:
	if sim == null or size.x < 1.0:
		return
	figures.update(sim, dt)
	var sc := (size.x / 346.0 if preview else minf(size.x / 390.0, size.y / 844.0))
	var z := zoom * sc
	var start: Array = SpaceData.geo()["arenen"][sim.arena]["start"]
	var lo := -Vector2(start[0], start[1]) * SpaceData.SCALE + Vector2(8, 0)
	var hi := lo + SpaceData.IMAGE * SpaceData.SCALE - Vector2(16, 8)
	if preview:
		lo.y += 100.0
	var c := sim.chief().pos
	# der Held steht etwas unter der Mitte, damit oben Platz für die Anzeige und den Boss bleibt
	var o := size * Vector2(0.5, 0.5 if preview else 0.54) - c * z
	var head := 0.0 if preview else top + HUD_H * sc
	o.x = clampf(o.x, size.x - hi.x * z, -lo.x * z) if (hi.x - lo.x) * z > size.x else size.x * 0.5 - (lo.x + hi.x) * 0.5 * z
	o.y = clampf(o.y, size.y - hi.y * z, head - lo.y * z) if (hi.y - lo.y) * z > size.y - head else size.y * 0.5 - (lo.y + hi.y) * 0.5 * z
	_seen = (size * 0.5 - o) / z
	_half = size * 0.5 / z
	sim.set_view(_half + Vector2(20, 20))
	if sim.shake > 0.0:
		o += Vector2(randf_range(-4, 4), randf_range(-4, 4)) * sc
	_world.position = o
	_world.scale = Vector2(z, z)
	queue_redraw()
	for l in _layers:
		if l != "arena":
			(_layers[l] as Node2D).queue_redraw()


func _visible(p: Vector2, m := 130.0) -> bool:
	return absf(p.x - _seen.x) < _half.x + m and absf(p.y - _seen.y) < _half.y + m + 20.0


func _draw() -> void:
	draw_texture_rect(_bg, Rect2(Vector2.ZERO, size), false)


# --- Bausteine ----------------------------------------------------------------------------------

## Bild aus dem Effektblatt, Mitte at
func _fx(n: CanvasItem, cell: int, at: Vector2, sz: Vector2, mod := Color.WHITE) -> void:
	n.draw_texture_rect_region(_fx_tex, Rect2(at - sz * 0.5, sz), Rect2(cell * ATLAS, 0, ATLAS, ATLAS), mod)


func _shadow(n: CanvasItem, at: Vector2, r: float, a := 0.42) -> void:
	_fx(n, 2, at, Vector2(r, r * TILT) * 2.35, Color(1, 1, 1, a))


## Liegender Ring auf dem Boden
func _oval(n: CanvasItem, at: Vector2, r: float, w: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var a := TAU * i / 32.0
		pts.append(at + Vector2(cos(a), sin(a) * TILT) * r)
	n.draw_polyline(pts, col, w, true)


func _oval_fill(n: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 32:
		var a := TAU * i / 32.0
		pts.append(at + Vector2(cos(a), sin(a) * TILT) * r)
	n.draw_colored_polygon(pts, col)


# --- Angriffe der Bosse ---------------------------------------------------------------------------

## Giftpfütze oder brennender Boden
func _pool(n: CanvasItem, p: SpaceSim.Pool) -> void:
	if not _visible(p.pos):
		return
	var a := minf(1.0, p.t * 5.0) * clampf((p.dur - p.t) / 0.8, 0.0, 1.0)
	var r := p.r * (0.6 + 0.4 * minf(1.0, p.t * 5.0))
	var lava := p.kind == "lava"
	_oval_fill(n, p.pos, r, Color(Color("#5c1408") if lava else Color("#1f5a1c"), 0.8 * a))
	_oval_fill(n, p.pos, r * 0.84, Color(Color("#e8501c") if lava else Color("#58b52c"), 0.85 * a))
	_oval_fill(n, p.pos + Vector2(-r * 0.08, -r * 0.03), r * 0.55, Color(Color("#ffb03a") if lava else Color("#a6ec4a"), 0.8 * a))
	for i in 5:
		# Blasen steigen auf und zerplatzen
		var k := fposmod(sim.real * 0.9 + i * 0.37, 1.0)
		var w := i * 2.4 + floorf(sim.real * 0.9 + i * 0.37) * 1.7
		var at := p.pos + Vector2(cos(w), sin(w) * TILT) * r * 0.6 - Vector2(0, k * (16.0 if lava else 8.0))
		var d := (4.0 + 7.0 * k) * (1.0 if k < 0.85 else 0.5)
		_fx(n, 3, at, Vector2(d, d), Color(Color("#ffe08a") if lava else Color("#dcff9e"), a * (1.0 - k * 0.7)))


const SHARDS := [[0.0, 74.0, 15.0], [-17.0, 46.0, 11.0], [17.0, 52.0, 12.0]]

## Kristall einer Wand: wächst schnell aus dem Boden, bebt vor dem Zersplittern
func _crystal(n: CanvasItem, b: SpaceSim.Block) -> void:
	if not _visible(b.pos):
		return
	var up := minf(1.0, b.t * 7.0)
	var left := b.dur - b.t
	var at := b.pos + (Vector2(sin(sim.real * 70.0) * 2.0, 0) if left < 0.6 else Vector2.ZERO)
	_shadow(n, b.pos + Vector2(0, 2), b.r)
	for i in [1, 2, 0]:
		var s: Array = SHARDS[i]
		var lean: float = (b.seed % 7 - 3.0) * 1.6 + float(s[0]) * 0.35
		var foot := at + Vector2(s[0], 5.0 if i == 0 else 1.0)
		var h: float = s[1] * up * (0.88 + (b.seed % (5 + i)) * 0.05)
		var w: float = s[2]
		var tip := foot + Vector2(lean, -h)
		var l := foot + Vector2(-w + lean * 0.6, -h * 0.68)
		var r := foot + Vector2(w + lean * 0.6, -h * 0.68)
		var bl := foot + Vector2(-w * 0.75, 0)
		var br := foot + Vector2(w * 0.75, 0)
		var mid := foot + Vector2(-w * 0.15 + lean * 0.6, -h * 0.62)
		n.draw_colored_polygon(PackedVector2Array([tip, r, br, bl, l]), Color("#d64fd0"))
		n.draw_colored_polygon(PackedVector2Array([tip, mid, foot, bl, l]), Color("#ff9bea"))
		n.draw_colored_polygon(PackedVector2Array([tip, mid, l]), Color("#ffe0fa"))
		n.draw_polyline(PackedVector2Array([tip, r, br, bl, l, tip]), INK, 3.0, true)


## Kometling: leuchtet beim Ausholen immer heller, zieht beim Sturz einen Schweif hinter sich her
func _dive(n: CanvasItem, m: SpaceSim.Mob) -> void:
	var at := m.pos - Vector2(0, 20.0 + m.px * 0.36)
	if not m.fired:
		var k := clampf(m.act_t / float(SpaceData.DIVE["draw"]), 0.0, 1.0)
		var d := m.px * (0.9 + 1.0 * k)
		_fx(n, 5, at, Vector2(d, d) * 1.25, Color(Color("#38e0ff"), 0.9 * k))
		_fx(n, 5, at, Vector2(d, d) * 0.8, Color(1, 1, 1, 0.8 * k))
		return
	var dir := Vector2(cos(m.dir), sin(m.dir) * TILT)
	for i in 7:
		var p := at - dir * (10.0 + i * 15.0)
		var d := m.px * (1.05 - i * 0.12)
		_fx(n, 5, p, Vector2(d, d) * 1.25, Color(Color("#2fc4ff").lerp(Color("#8a5cff"), i / 6.0), 0.75 - i * 0.09))
		_fx(n, 3, p + Vector2(sin(i * 2.4 + sim.real * 30.0) * 9.0, cos(i * 3.1) * 6.0), Vector2(7, 7) * (1.0 - i * 0.1), Color(Color("#e6fdff"), 0.9 - i * 0.12))


func _evil(n: CanvasItem, k: SpaceSim.Shot) -> void:
	match k.skin:
		"pfeil":
			# Giftpfeil: grüner Schaft mit dunklem Rand, lila Federn, helle Spitze, darunter der Schatten
			_shadow(n, k.pos + Vector2(0, 24), 9.0, 0.35)
			var dir := k.vel.normalized()
			var side := Vector2(-dir.y, dir.x)
			for i in 3:
				_fx(n, 5, k.pos - dir * (16.0 + i * 9.0), Vector2(26, 26) * (1.0 - i * 0.22), Color(Color("#a6f04a"), 0.6 - i * 0.16))
			n.draw_line(k.pos - dir * 15.0, k.pos + dir * 11.0, INK, 9.0, true)
			n.draw_line(k.pos - dir * 14.0, k.pos + dir * 10.0, Color("#8fe04a"), 4.5, true)
			var feder := PackedVector2Array([k.pos - dir * 9.0, k.pos - dir * 20.0 + side * 8.0, k.pos - dir * 16.0, k.pos - dir * 20.0 - side * 8.0])
			n.draw_colored_polygon(feder, Color("#f03cd8"))
			feder.append(feder[0])
			n.draw_polyline(feder, INK, 2.0, true)
			var tip := PackedVector2Array([k.pos + dir * 20.0, k.pos + dir * 8.0 + side * 7.0, k.pos + dir * 8.0 - side * 7.0])
			n.draw_colored_polygon(tip, Color("#f4ffd0"))
			tip.append(tip[0])
			n.draw_polyline(tip, INK, 2.0, true)
		"spore":
			# weiche Wolke mit ein paar leuchtenden Sporen darin
			var a := clampf(k.life * 1.5, 0.0, 1.0) * clampf((7.5 - k.life) * 3.0, 0.0, 1.0)
			_shadow(n, k.pos + Vector2(0, 34), 20.0, 0.3 * a)
			_fx(n, 5, k.pos, Vector2(104, 92), Color(Color("#7a2f08"), a))
			for i in 6:
				var w := i * TAU / 6.0 + sim.real * 0.7
				var d := 60.0 + sin(sim.real * 2.4 + i * 2.0) * 7.0
				_fx(n, 5, k.pos + Vector2(cos(w) * 17.0, sin(w) * 12.0), Vector2(d, d), Color(Color("#ffc46a") if i % 2 else Color("#ff8f2e"), 0.85 * a))
			for i in 6:
				var w := i * TAU / 6.0 - sim.real * 1.3
				var far := 9.0 + 9.0 * (i % 3)
				_fx(n, 3, k.pos + Vector2(cos(w) * far, sin(w) * far * 0.8), Vector2(6, 6), Color(Color("#fff3cf"), a))
		"schnee":
			_ball(n, k.pos, 25.0, Color("#2b5f94"), Color("#dff4ff"), Color.WHITE)
		"gift":
			_ball(n, k.pos, 22.0, Color("#1f5a1c"), Color("#7ddb35"), Color("#e4ffb0"))
		"splitter":
			var dir := Vector2(k.vel.x, k.vel.y).normalized()
			var side := Vector2(-dir.y, dir.x)
			var tip := k.pos + dir * 17.0
			var end := k.pos - dir * 13.0
			var l := k.pos + side * 7.0
			var r := k.pos - side * 7.0
			n.draw_colored_polygon(PackedVector2Array([tip, r, end, l]), Color("#d64fd0"))
			n.draw_colored_polygon(PackedVector2Array([tip, k.pos, end, l]), Color("#ffc2f3"))
			n.draw_polyline(PackedVector2Array([tip, r, end, l, tip]), INK, 2.5, true)
		_:
			_fx(n, 4, k.pos, Vector2(22, 22))


func _ball(n: CanvasItem, at: Vector2, d: float, edge: Color, fill: Color, light: Color) -> void:
	_fx(n, 3, at, Vector2(d, d) * 1.14, edge)
	_fx(n, 3, at, Vector2(d, d) * 0.92, fill)
	_fx(n, 3, at + Vector2(-d, -d) * 0.13, Vector2(d, d) * 0.38, light)


## Lavabrocken im Flug vom Boss zur angekündigten Stelle
func _rock(n: CanvasItem, w: SpaceSim.Warn) -> void:
	var k := clampf(w.t / w.dur, 0.0, 1.0)
	var at := w.from.lerp(w.pos, k) - Vector2(0, sin(PI * k) * 170.0)
	for i in 3:
		var j := maxf(0.0, k - 0.035 * (i + 1))
		_fx(n, 3, w.from.lerp(w.pos, j) - Vector2(0, sin(PI * j) * 170.0), Vector2(30, 30) * (1.0 - i * 0.22), Color(Color("#ff8a2a"), 0.45 - i * 0.12))
	n.draw_set_transform(at, k * 9.0, Vector2.ONE)
	var pts := PackedVector2Array()
	for i in 8:
		pts.append(Vector2.RIGHT.rotated(i * TAU / 8.0) * (20.0 if i % 2 else 16.0))
	n.draw_colored_polygon(pts, Color("#6b3420"))
	n.draw_polyline(PackedVector2Array([Vector2(-12, -6), Vector2(-2, 1), Vector2(4, -9)]), Color("#ffb03a"), 4.0, true)
	n.draw_polyline(PackedVector2Array([Vector2(-3, 1), Vector2(6, 9)]), Color("#ff7a2a"), 4.0, true)
	pts.append(pts[0])
	n.draw_polyline(pts, INK, 3.0, true)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# --- Angriffe der Helden zum Freischalten (SpaceArms) ------------------------------------------------

const STEEL := Color("#d4d8ea")
const HOT := Color("#ff9a3d")
const CODE := Color("#5dff84")


## Punkt auf dem Boden im Abstand r und Winkel a, wie ihn die schräge Kamera sieht
func _flat(a: float, r: float) -> Vector2:
	return Vector2(cos(a), sin(a) * TILT) * r


func _digit(n: CanvasItem, txt: String, at: Vector2, fs: int, col: Color) -> void:
	var w := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := at + Vector2(-w * 0.5, fs * 0.36)
	n.draw_string_outline(_font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(3, fs / 5), Color(Color("#06361a"), col.a))
	n.draw_string(_font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _petal(n: CanvasItem, at: Vector2, a: float, sz: float, alpha := 1.0) -> void:
	n.draw_set_transform(at, a, Vector2.ONE)
	n.draw_texture_rect(_tex["lilli_blatt.png"], Rect2(-sz * 0.5, -sz * 0.5, sz, sz), false, Color(1, 1, 1, alpha))
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Schüsse mit eigenem Aussehen
func _arm_shot(n: CanvasItem, k: SpaceSim.Shot) -> void:
	match k.skin:
		"blatt":
			for i in 2:
				_petal(n, k.pos - k.vel * 0.028 * (i + 1), sim.real * 13.0 - i * 0.5, 22.0 - i * 5.0, 0.4 - i * 0.16)
			_petal(n, k.pos, sim.real * 13.0, 27.0)
		"bit0", "bit1":
			_digit(n, k.skin.right(1), k.pos - k.vel * 0.035, 21, Color(CODE, 0.35))
			_fx(n, 5, k.pos, Vector2(34, 34), Color(CODE, 0.35))
			_digit(n, k.skin.right(1), k.pos, 26, CODE)
		"eins":
			_fx(n, 5, k.pos, Vector2(70, 70), Color(CODE, 0.5))
			_digit(n, "1", k.pos, 40, Color("#c8ffd4"))
		_:
			# Kristallsplitter mit Lichtspur
			var big := 2.1 if k.skin == "prachtstueck" else 1.0
			var dir := k.vel.normalized()
			var side := Vector2(-dir.y, dir.x)
			for i in 3:
				var d := 13.0 - i * 3.5
				_fx(n, 5, k.pos - dir * (12.0 + i * 13.0) * big, Vector2(d, d) * 2.0 * big, Color(Color("#38c8ff"), 0.5 - i * 0.14))
			var tip := k.pos + dir * 15.0 * big
			var end := k.pos - dir * 13.0 * big
			var l := k.pos + side * 6.5 * big
			var q := k.pos - side * 6.5 * big
			n.draw_colored_polygon(PackedVector2Array([tip, q, end, l]), Color("#1fa9e0"))
			n.draw_colored_polygon(PackedVector2Array([tip, k.pos, end, l]), Color("#b8f6ff"))
			n.draw_polyline(PackedVector2Array([tip, q, end, l, tip]), INK, 2.5, true)


func _arm_fx(n: CanvasItem, f: SpaceSim.Spark) -> void:
	var k := f.t / f.dur
	match f.kind:
		"atem":
			# Flammenzunge aus dem Maul; das Blatt hat acht Bilder, die Spitze der Flamme liegt unten in der Mitte
			var way := _flat(f.angle, f.r)
			var at := f.by.pos + figures.mouth(f.by.id, (100.0 if f.by == sim.chief() else 90.0) / SpaceFigures.SPAN)
			var goal := f.by.pos + way * 1.06 - Vector2(0, 14)
			var len := at.distance_to(goal) * minf(1.0, 0.45 + k * 2.6)
			var cell := mini(7, int(k * 8.0))
			var sc := len / 217.0
			n.draw_set_transform(at, (goal - at).angle() + PI * 0.5, Vector2(maxf(sc, 0.55) * 1.35, sc))
			n.draw_texture_rect_region(_tex["fuenkchen_geschoss.webp"], Rect2(-133, -236, 256, 256), Rect2(cell % 4 * 256, cell / 4 * 256, 256, 256), Color(1.15, 1.1, 1.15))
			n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"bellen":
			# Schallbögen vom Maul zum Ziel, dort geht die Druckwelle auf
			var from := f.by.pos - Vector2(0, 30)
			var to := f.pos - Vector2(0, 14)
			var a := (to - from).angle()
			var col := Color("#ff5a3c") if not f.wild else Color("#ffc53a")
			for i in 3:
				var u := k * 2.4 - i * 0.16
				if u > 0.0 and u < 1.0:
					n.draw_arc(from.lerp(to, u) - Vector2.from_angle(a) * 20.0, 14.0 + 14.0 * u, a - 0.85, a + 0.85, 12, Color(INK, 0.7 * (1.0 - u * 0.4)), 8.0, true)
					n.draw_arc(from.lerp(to, u) - Vector2.from_angle(a) * 20.0, 14.0 + 14.0 * u, a - 0.8, a + 0.8, 12, Color(Color("#fff0dc"), 1.0 - u * 0.4), 4.5, true)
			var w := clampf((k - 0.12) / 0.88, 0.0, 1.0)
			if w > 0.0:
				var r := f.r * (0.3 + 0.7 * sqrt(w)) * 1.1
				_oval_fill(n, f.pos, r * 0.9, Color(col, 0.24 * (1.0 - w)))
				n.draw_set_transform(f.pos, 0.0, Vector2(1.0, TILT))
				n.draw_texture_rect(_tex["bello_ring_wut.png" if f.wild else "bello_ring_norm.png"], Rect2(-r * 1.06, -r * 1.06, r * 2.12, r * 2.12), false, Color(1, 1, 1, 1.0 - w * w))
				n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				if not f.wild:
					_oval(n, f.pos, r, 7.0 * (1.0 - w) + 2.0, Color(col, 1.0 - w * w))
					_oval(n, f.pos, r * 0.78, 3.0, Color(Color("#fff0dc"), 0.8 * (1.0 - w)))
		"kette":
			_chain(n, f, k)
		"goldstaub":
			for i in 9:
				var a := i * 2.4 + f.pos.x
				var d := f.r * (0.25 + 0.75 * fposmod(i * 0.37, 1.0)) * minf(1.0, 0.4 + k * 3.0)
				var z := 5.0 + 3.0 * sin(sim.real * 9.0 + i * 2.0)
				_fx(n, 3, f.pos + _flat(a, d) - Vector2(0, 6.0 * k), Vector2(z, z), Color(Color("#ffd75a"), 1.0 - k))


## Kette: schwingt vom Handgelenk aus durch den Bogen, die Glieder hängen der Spitze etwas nach
func _chain(n: CanvasItem, f: SpaceSim.Spark, k: float) -> void:
	var span := TAU if f.whole else 2.7
	var turn := (1.0 if f.seed == 0 else -1.0)
	var u := smoothstep(0.0, 0.85, k)
	var now := f.angle + turn * (u - 0.5) * span
	var hand := f.by.pos - Vector2(0, 24)
	var a := 1.0 - smoothstep(0.75, 1.0, k)
	var col := HOT if f.wild else STEEL
	# Schweif hinter der Spitze
	var pts := PackedVector2Array()
	var back := PackedVector2Array()
	var trail := minf(1.15, u * span)
	for i in 13:
		var w := now - turn * trail * i / 12.0
		pts.append(hand + _flat(w, f.r) + Vector2(0, 16))
		back.append(hand + _flat(w, f.r * lerpf(0.45, 0.98, i / 12.0)) + Vector2(0, 16))
	back.reverse()
	pts.append_array(back)
	if trail > 0.1:
		n.draw_colored_polygon(pts, Color(col, 0.28 * a))
	for i in range(1, 15):
		var j := i / 14.0
		var at := hand + _flat(now - turn * 0.5 * (1.0 - j) * j * 2.0, f.r * j) + Vector2(0, 16.0 * j)
		var next := hand + _flat(now - turn * 0.5 * (1.0 - j - 0.05) * (j + 0.05) * 2.0, f.r * (j + 0.05)) + Vector2(0, 16.0 * (j + 0.05))
		n.draw_set_transform(at, (next - at).angle(), Vector2(1.0, 0.62 if i % 2 else 0.3))
		n.draw_circle(Vector2.ZERO, 7.4, Color(INK, a))
		n.draw_circle(Vector2.ZERO, 5.6, Color(col, a))
		if i % 2:
			n.draw_circle(Vector2.ZERO, 2.6, Color(INK, a))
	var tip := hand + _flat(now, f.r) + Vector2(0, 16)
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_ball(n, tip, 15.0, Color(INK, a), Color(col, a), Color(1, 1, 1, a))
	if f.wild:
		_fx(n, 5, tip, Vector2(60, 60), Color(HOT, 0.7 * a))


## Superfähigkeiten, die eine Weile laufen
func _ults(n: CanvasItem, over: bool) -> void:
	for h in sim.team:
		if h.ult_t <= 0.0:
			continue
		var a := clampf(h.ult_t * 2.5, 0.0, 1.0)
		match h.id:
			"lilli":
				for i in 34:
					var r := SpaceArms.STORM_R * (0.28 + 0.72 * fposmod(i * 0.618, 1.0))
					var w := sim.real * (3.4 - r / SpaceArms.STORM_R * 1.5) + i * 2.4
					if (sin(w) > 0.0) != over:
						continue
					var up := 12.0 + 46.0 * fposmod(i * 0.37 + sim.real * 0.6, 1.0)
					_petal(n, h.pos + _flat(w, r) - Vector2(0, up), w * 2.0 + i, 16.0 + 9.0 * fposmod(i * 0.41, 1.0), a * 0.95)
			"nerd":
				if not over:
					continue
				for i in 26:
					var v := 340.0 + 160.0 * fposmod(i * 0.29, 1.0)
					var x := h.pos.x - _half.x + fposmod(i * 0.618, 1.0) * _half.x * 2.0
					var y := h.pos.y - _half.y + fposmod(sim.real * v + i * 211.0, _half.y * 2.0)
					for j in 5:
						_digit(n, "1" if (i * 7 + j * 3 + int(sim.real * 9.0)) % 3 else "0", Vector2(x, y - j * 21.0), 19, Color(Color("#dcffe4") if j == 0 else CODE, a * (0.95 - j * 0.18)))
			"agent":
				if not over:
					continue
				var from := h.pos - Vector2(0, 28)
				for i in 7:
					var to := h.pos + _flat(h.beat - i * 0.05, SpaceArms.LASER_R) - Vector2(0, 14)
					n.draw_line(from, to, Color(Color("#ff2a48"), a * (0.5 if i == 0 else 0.16 - i * 0.02)), 17.0 if i == 0 else 14.0, true)
				var end := h.pos + _flat(h.beat, SpaceArms.LASER_R) - Vector2(0, 14)
				n.draw_line(from, end, Color(Color("#ff5d72"), a), 8.0, true)
				n.draw_line(from, end, Color(1, 1, 1, a), 3.0, true)
				_fx(n, 5, from, Vector2(46, 46), Color(Color("#ffb0bc"), a))


## Zeichen über gebremsten, festgehaltenen, gehackten und anvisierten Monstern
func _states(n: CanvasItem) -> void:
	for m in sim.mobs:
		if not _visible(m.pos):
			continue
		var top_ := m.pos - Vector2(0, m.px * 0.72)
		if m.held > 0.0:
			for i in 12:
				var p := m.pos - Vector2(0, 15) + _flat(i * TAU / 12.0, m.r * 0.95)
				n.draw_circle(p, 3.6, INK)
				n.draw_circle(p, 2.3, STEEL)
		if m.back > 0.0:
			for i in 3:
				_digit(n, str(i % 2), top_ + Vector2((i - 1) * 13.0, sin(sim.real * 8.0 + i) * 3.0), 16, CODE)
		if m.mark > 0.0:
			var d := (92.0 if m.boss else 46.0) + 3.0 * sin(sim.real * 7.0)
			n.draw_texture_rect(_tex["agent_fadenkreuz.png"], Rect2(m.pos - Vector2(d * 0.5, d * 0.5 + (60.0 if m.boss else 18.0)), Vector2(d, d)), false, Color(1, 1, 1, 0.85 * clampf(m.mark, 0.0, 1.0)))


# --- Ebenen -------------------------------------------------------------------------------------

func _draw_arena(n: Node2D) -> void:
	if sim == null:
		return
	var start: Array = SpaceData.geo()["arenen"][sim.arena]["start"]
	n.draw_texture_rect(_arena_tex, Rect2(-Vector2(start[0], start[1]) * SpaceData.SCALE, SpaceData.IMAGE * SpaceData.SCALE), false)


func _draw_glow(n: Node2D) -> void:
	if sim == null:
		return
	var col := Color(str(SpaceData.geo()["arenen"][sim.arena]["farbe"]))
	for i in 8:
		if sim.glow[i] > 0.0:
			var at := sim.gate(i)
			_fx(n, 5, at, Vector2(240, 240 * TILT), Color(col, 0.75 * sim.glow[i]))


func _draw_floor(n: Node2D) -> void:
	if sim == null:
		return
	for p in sim.pools:
		_pool(n, p)
	for w in sim.warns:
		if w.t < 0.0:
			continue
		var k := clampf(w.t / w.dur, 0.0, 1.0)
		if not w.lane:
			_oval_fill(n, w.pos, w.size, Color(1.0, 0.235, 0.353, 0.24))
			_oval_fill(n, w.pos, maxf(1.0, w.size * k), Color(1.0, 0.235, 0.353, 0.4))
			_oval(n, w.pos, w.size, 3.0, Color(1.0, 0.373, 0.478, 0.95))
			continue
		var dir := Vector2(cos(w.angle), sin(w.angle))
		var side := Vector2(-dir.y, dir.x) * w.size
		var flat := func(p: Vector2) -> Vector2: return w.pos + Vector2(p.x, p.y * TILT)
		var full := PackedVector2Array([flat.call(-side), flat.call(dir * w.length - side), flat.call(dir * w.length + side), flat.call(side)])
		n.draw_colored_polygon(full, Color(1.0, 0.235, 0.353, 0.24))
		if k > 0.02:
			n.draw_colored_polygon(PackedVector2Array([flat.call(-side), flat.call(dir * w.length * k - side), flat.call(dir * w.length * k + side), flat.call(side)]), Color(1.0, 0.235, 0.353, 0.4))
		full.append(full[0])
		n.draw_polyline(full, Color(1.0, 0.373, 0.478, 0.95), 3.0, true)
	for g in sim.gems:
		if not _visible(g.pos, 30.0):
			continue
		var big := 1.55 if g.ep >= 9 else (1.25 if g.ep >= 3 else 1.0)
		_shadow(n, g.pos + Vector2(0, 3), 6.0 * big)
		_fx(n, 1 if g.ep >= 3 else 0, g.pos - Vector2(0, 6.0 - sin(sim.real * 4.0 + g.phase) * 2.0), Vector2(24, 24) * big)


func _mob_rect(m: SpaceSim.Mob) -> Array:
	var px := m.px * (0.5 + 0.5 * m.grow)
	var up := 20.0 + sin(m.frame * TAU) * 4.0 if m.air else 0.0
	var foot := float(SpaceData.geo()["fuss"][m.kind])
	var r := Rect2(m.pos - Vector2(px * 0.5, px * foot + up), Vector2(px, px))
	# neun Blickrichtungen von vorn über links nach hinten, rechts gespiegelt
	var row := clampi(roundi(absf(m.face) / (PI / 8.0)), 0, 8)
	var tex: Texture2D = _tex[m.kind]
	var z := tex.get_width() / 12.0
	var src := Rect2(int(m.frame * 12.0) % 12 * z, row * z, z, z)
	if m.act_t >= 0.0:
		if m.skill == "pfeil":
			tex = _tex["schuetze_los"]
			src.position.x = mini(11, int(m.act_t / float(SpaceData.ARROW["act"]) * 12.0)) * z
		elif not m.fired:   # bebt vor dem Sturz
			r.position.x += sin(sim.real * 75.0) * 2.5 * m.act_t / float(SpaceData.DIVE["draw"])
	elif m.still and m.skill == "pfeil":   # steht mit beiden Füßen am Boden
		tex = _tex["schuetze_los"]
		src.position.x = 0.0
	if m.face < 0.0:
		r.size.x = -r.size.x   # gespiegelt
	return [tex, r, src]


func _draw_actors(n: Node2D) -> void:
	if sim == null:
		return
	_ults(n, false)
	var all: Array = []
	for m in sim.mobs:
		if _visible(m.pos):
			all.append(m)
	all.append_array(sim.team)
	all.append_array(sim.blocks)
	all.sort_custom(func(a: Variant, b: Variant) -> bool: return a.pos.y < b.pos.y)
	for a in all:
		if a is SpaceSim.Block:
			_crystal(n, a as SpaceSim.Block)
		elif a is SpaceSim.Mob:
			var m := a as SpaceSim.Mob
			_shadow(n, m.pos + Vector2(0, 2), m.r * (0.7 if m.air else 1.0) * m.grow * (1.0 - m.lift / 400.0), 0.42 * m.fade)
			if m.boss:
				_boss(n, m, Color(1.06, 1.06, 1.06, m.grow * m.fade))
				continue
			var d := _mob_rect(m)
			if m.skill == "sturz" and m.act_t >= 0.0:
				_dive(n, m)
			n.draw_texture_rect_region(d[0], d[1], d[2], Color(1, 1, 1, m.grow))
		else:
			_hero(n, a as SpaceSim.Pal)


func _boss(n: CanvasItem, m: SpaceSim.Mob, mod: Color) -> void:
	if figures.boss == null:
		return
	var px := m.px * (0.5 + 0.5 * m.grow)
	n.draw_texture_rect_region(figures.view.get_texture(), Rect2(m.pos - Vector2(px * 0.5, px * SpaceFigures.FOOT_BOSS + m.lift), Vector2(px, px)),
		figures.boss_region(), mod)


func _hero(n: CanvasItem, h: SpaceSim.Pal) -> void:
	var first := h == sim.chief()
	_shadow(n, h.pos + Vector2(0, 2), 22.0 if first else 18.0)
	if first:
		_oval(n, h.pos + Vector2(0, 2), 22.0, 2.5, Color("#ffd367"))
	if h.ult_t > 0.0:
		_oval(n, h.pos + Vector2(0, 2), 27.0 + sin(sim.real * 14.0) * 3.0, 4.0, SpaceData.HEROES[h.id]["color"])
	if figures.runners.has(h.id):
		var px := 100.0 if first else 90.0
		n.draw_texture_rect_region(figures.view.get_texture(), Rect2(h.pos - Vector2(px * 0.5, px * SpaceFigures.FOOT), Vector2(px, px)), figures.region(h.id),
			Color(0.55, 0.82, 1.0) if sim.slow > 0.0 else Color.WHITE)
	if not first or preview:
		return
	var at := h.pos + Vector2(-24, 15)
	MockPaint.rrect(n, Rect2(at - Vector2(2, 2), Vector2(52, 9)), 4.5, Color("#120a33"))
	var p := sim.hp / sim.max_hp
	if p > 0.02:
		MockPaint.rrect(n, Rect2(at, Vector2(maxf(5.0, 48.0 * p), 5)), 2.5, Color("#7be04f") if p > 0.5 else (Color("#ffb14a") if p > 0.25 else Color("#ff5d7a")))


## Aufleuchten getroffener Monster und Mündungsfeuer
func _draw_flash(n: Node2D) -> void:
	if sim == null:
		return
	for m in sim.mobs:
		if m.hit <= 0.0 or not _visible(m.pos):
			continue
		if m.boss:
			_boss(n, m, Color(0.2, 0.2, 0.2, m.grow * m.fade))
		else:
			var d := _mob_rect(m)
			n.draw_texture_rect_region(d[0], d[1], d[2], Color(0.7, 0.7, 0.7, m.grow))
	for h in sim.team:
		if h.flash > 0.0 and h.look != Vector2.ZERO:
			var to := Vector2(h.look.x, h.look.y).normalized()
			_fx(n, 5, h.pos + Vector2(to.x * 34.0, to.y * 26.0 - 27.0), Vector2(34, 34), Color(SpaceData.HEROES[h.id]["color"], 0.9))


func _draw_air(n: Node2D) -> void:
	if sim == null:
		return
	for k in sim.shots:
		if not _visible(k.pos, 40.0):
			continue
		if k.evil:
			_evil(n, k)
			continue
		if k.skin != "":
			n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			_arm_shot(n, k)
			continue
		n.draw_set_transform(k.pos, k.vel.angle(), Vector2.ONE)
		if k.rocket:
			_fx(n, 7, Vector2(-7, 0), Vector2(36, 26))
		else:
			var l := k.len * 1.6
			_fx(n, 6, Vector2(-l * 0.42, 0), Vector2(l, 13), k.color)
			_fx(n, 6, Vector2(-l * 0.25, 0), Vector2(l * 0.62, 6))
	n.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_ults(n, true)
	_states(n)
	for w in sim.warns:
		if w.kind == "fels" and w.t > 0.0:
			_rock(n, w)
	for f in sim.fx:
		var k := f.t / f.dur
		match f.kind:
			"ring":
				var r := f.r * (0.35 + 0.65 * sqrt(k))
				_oval_fill(n, f.pos, r, Color(f.color, (1.0 - k) * 0.22))
				_oval(n, f.pos, r, 9.0 * (1.0 - k) + 1.0, Color(f.color, 1.0 - k))
			"dot":
				var d := f.r * (1.0 - k * 0.6) * 2.2
				_fx(n, 3, f.pos, Vector2(d, d), Color(f.color, 1.0 - k))
			"bolt":
				var pts := PackedVector2Array([f.pos])
				var s := f.seed
				for i in range(1, 6):
					s = (s * 16807 + 1) % 997
					var a := s / 997.0 - 0.5
					s = (s * 16807 + 1) % 997
					pts.append(f.pos.lerp(f.to, i / 6.0) + Vector2(a, s / 997.0 - 0.5) * 24.0)
				pts.append(f.to)
				n.draw_polyline(pts, Color(f.color, 1.0 - k), 8.0, true)
				n.draw_polyline(pts, Color(1, 1, 1, 1.0 - k), 3.0, true)
			_:
				_arm_fx(n, f)


func _draw_nums(n: Node2D) -> void:
	if sim == null or preview:
		return
	for z in sim.nums:
		var k := z.t / 0.6
		var a := 1.0 if k < 0.6 else (1.0 - k) / 0.4
		var fs := 27 if z.crit else 19
		var txt := str(z.val)
		var w := _font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var at := z.pos - Vector2(w * 0.5, 26.0 * k)
		n.draw_string_outline(_font, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(INK, a))
		n.draw_string(_font, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(Color("#ffd367") if z.crit else Color.WHITE, a))
