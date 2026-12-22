class_name PlasmaView
extends Control
## Plasma-Anzeige im Kampf (Mockup freigegeben am 22.12.2026, https://claude.ai/artifact/QYt3kEEtnuCv7EM35Pbd5y):
## links die Batterie mit dem Vorrat, rechts der Generator, dazwischen ein Kabel auf dem Boden, durch das Plasma zur
## Batterie läuft. Über dem Kabel steht, was pro Sekunde übrig bleibt (Plus), fehlt (Minus) oder „MAX“.
## Das Kabel ist gerechnet, nicht gemalt: Rippen und Goldringe sind kleine Bilder in 18 Drehungen entlang einer Kurve
## (ui/plasma/kabel.webp, gebaut mit Vorlage_Raw/Plasma_Anzeige_v1/bauform_blender/kabel.py), das Glas ist eine Röhre
## aus Dreiecken. Dadurch schwingt es, wird bei jedem Licht kurz dicker und bleibt an beiden Steckern fest.
## Bei Minus liegt es fast still, leuchtet schwach und zeigt keine Blitze, der Generator dreht langsam.
## Alle Maße in Mockup-Punkten (390 × 844).

## Zustand aus dem Spiel: Vorrat, Platz, Erzeugung und Verbrauch pro Sekunde
var total := 0
var cap := 1
var rate := 0.0
var use := 0.0
## Bildschirmpunkte je Mockup-Punkt
var s := 1.0

const FENSTER := Rect2(40.4, 737.6, 96.0, 29.6)
const ZAHL_Y := 759.3
const PILLE := Vector2(243, 734.5)
const NABE := Vector2(346.25, 777.8)
const KUGELN := [Vector2(333, 733.9), Vector2(360.8, 733.9)]
const KNAPP := 0.15
const MAX_ENDE := 0.94     # „MAX“ bleibt stehen, bis der Vorrat darunter fällt (sonst flackert es bei jedem Nachladen)
const TAKT := 1.0 / 30.0
const ZICK := 0.085
const R := 5.7             # Halbmesser des Kabels
const STUECK := 10         # Zwischenpunkte je Kurvenabschnitt
const GN := 24             # Abschnitte je Glasstück
const L_RIPPE := 0.58
const L_GOLD := 0.92
## Lage des Kabels von der Batterie zum Generator
## Abstand zum Ladering der Booster (Reparatur: Mitte 272/813) und zum Energiekern mindestens 4 Punkte
const PT := [Vector2(177, 753), Vector2(184, 753.2), Vector2(199, 756.5), Vector2(218, 763.5), Vector2(238, 768), Vector2(252.5, 773.5),
	Vector2(251, 781.5), Vector2(238, 785.5), Vector2(226, 781.5), Vector2(224, 773.5), Vector2(239, 767.5), Vector2(261, 764),
	Vector2(279, 767.5), Vector2(292, 774.8), Vector2(299, 777), Vector2(306, 777.1)]
## Glasstücke (Anfang, Ende) auf den geraden Strecken; dazwischen bleibt das Kabel geriffelt
const GLAS_ORTE := [[Vector2(192, 755), Vector2(215, 762.4)], [Vector2(249, 782.8), Vector2(227, 782.8)],
	[Vector2(231, 769), Vector2(254, 764.6)], [Vector2(270, 765.3), Vector2(290, 773.8)]]
const STECKER := [Vector2(174, 753), Vector2(308.6, 777.1)]
const RAND := Color("2b0a52")

static var _tex := {}

var _t := 0.0
var _warte := 0.0
var _zick_t := 0.0
var _k := 0.5              # Lebendigkeit: −0,5 bei Minus bis 1 bei viel Erzeugung
var _voll := false
var _ph_licht := 0.0
var _ph_fluss := 0.0
var _ph_blasen := 0.0
var _dreh := 0.0
var _hell := 1.0
var _blitze: Array = []
var _bogen := PackedVector2Array()
var _bogen_an := false
var _rng := RandomNumberGenerator.new()

# Kurve des Augenblicks
var _pts := PackedVector2Array()
var _len := PackedFloat32Array()
var _laenge := 1.0
# Aufbau (aus der ruhenden Kurve, fest)
var _glas: Array = []      # [Anfang, Ende] als Anteil der Länge
var _u := PackedFloat32Array()
var _art := PackedInt32Array()      # 0 Rippe, 1 Goldring
var _gold: Array = []
var _unten := 0
var _oben := 0
# Glieder des Augenblicks
var _ort := PackedVector2Array()
var _w := PackedInt32Array()
var _p := PackedFloat32Array()

var _leuchten: Ebene       # addierend: Schein auf dem Boden und am Generator
var _kabel: Ebene
var _schild: Ebene


class Ebene:
	extends Control
	var male: Callable

	func _init(fn: Callable, additiv := false) -> void:
		male = fn
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if additiv:
			var m := CanvasItemMaterial.new()
			m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			material = m

	func _draw() -> void:
		male.call(self)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_rng.randomize()
	_aufbau()


func _ready() -> void:
	_leuchten = Ebene.new(_male_leuchten, true)
	_kabel = Ebene.new(_male_kabel)
	_schild = Ebene.new(_male_schild)
	for e in [_leuchten, _kabel, _schild]:
		add_child(e)
	resized.connect(_neu)
	_rechne()


# --- Zustand -------------------------------------------------------------------------------

## Was pro Sekunde übrig bleibt (gerundet auf eine Stelle, wie angezeigt)
func rest() -> float:
	return roundf((rate - use) * 10.0) / 10.0


func voll() -> bool:
	return _voll


func fuellung() -> float:
	return clampf(float(total) / maxf(1.0, cap), 0.0, 1.0)


func schild_text() -> String:
	if _voll:
		return "MAX"
	var d := rest()
	return ("−" if d < 0.0 else "+") + BattleHud._dec(absf(d))


## Zustand übernehmen; dt in echten Sekunden (unabhängig vom Tempo-Knopf)
func setze(neu_total: int, neu_cap: int, neu_rate: float, neu_use: float) -> void:
	total = neu_total
	cap = neu_cap
	rate = neu_rate
	use = neu_use
	var f := fuellung()
	_voll = f >= 1.0 or (_voll and f >= MAX_ENDE)


func _process(delta: float) -> void:
	_warte += delta / maxf(0.01, Engine.time_scale)
	if _warte < TAKT:
		return
	schritt(minf(_warte, 0.1))
	_warte = 0.0
	_neu()


func schritt(dt: float) -> void:
	_t += dt
	var ziel := 0.35 if _voll else (-0.5 if rest() < 0.0 else clampf(rate / 7.0, 0.25, 1.0))
	_k = lerpf(_k, ziel, 1.0 - exp(-dt * 5.0))
	_ph_licht = fposmod(_ph_licht + dt * (0.12 if _voll else 0.3 + 0.55 * _k), 1.0)
	_ph_fluss += dt * (0.8 if _voll else 2.0 + 3.0 * _k) * _kraft()
	_ph_blasen = fposmod(_ph_blasen + dt * (0.12 if _voll else 0.3 + 0.5 * _k), 1.0)
	_dreh = fposmod(_dreh - dt * 30.0 * (1.5 if _voll else maxf(1.0, 3.0 + 9.0 * _k)), 360.0)
	_hell = 0.35 if _voll else 0.55 + 0.45 * _k
	_zick_t += dt
	if _zick_t >= ZICK:
		_zick_t = 0.0
		_neue_blitze()
	_rechne()


func _kraft() -> float:
	return (0.3 if _voll else 0.6) + 0.4 * _k


func _neue_blitze() -> void:
	_blitze.clear()
	for j in 2:
		if _rng.randf() < (0.05 if _voll else 0.12 + 0.38 * _k):
			var i := _rng.randi_range(0, _gold.size() - 2)
			var n := mini(_gold.size() - 1, i + 1 + (1 if _rng.randf() < 0.4 else 0))
			var z := PackedVector2Array()
			for q in 10:
				z.append(Vector2(_rng.randf() - 0.5, _rng.randf() - 0.5))
			_blitze.append({"a": _gold[n], "b": _gold[i], "h": 3.0 + _rng.randf() * 5.0, "z": z})
	_bogen_an = _rng.randf() < 0.3 + 0.6 * _k
	_bogen.clear()
	for i in 7:
		var q: Vector2 = (KUGELN[0] as Vector2).lerp(KUGELN[1], i / 6.0)
		_bogen.append(q + Vector2(0, (_rng.randf() - 0.5) * 10.0 if i % 6 else 0.0))


func _neu() -> void:
	queue_redraw()
	if _kabel:
		_leuchten.queue_redraw()
		_kabel.queue_redraw()
		_schild.queue_redraw()


# --- Kurve und Glieder ----------------------------------------------------------------------

func _kurve(t: float, k: float) -> void:
	var n := PT.size() - 1
	var q := PackedVector2Array()
	for i in n + 1:
		var e := 0.0 if i < 2 or i > n - 2 else sin(PI * (i - 1) / float(n - 2))
		q.append((PT[i] as Vector2) + Vector2(sin(t * 1.3 + i * 1.1) * 1.1, sin(t * 1.9 + i * 0.9) * 1.3) * e * k)
	_pts.clear()
	_len.clear()
	var l := 0.0
	for i in n:
		var a := q[maxi(0, i - 1)]
		var d := q[mini(n, i + 2)]
		for j in STUECK:
			var p := q[i].cubic_interpolate(q[i + 1], a, d, j / float(STUECK))
			if not _pts.is_empty():
				l += p.distance_to(_pts[-1])
			_pts.append(p)
			_len.append(l)
	l += q[n].distance_to(_pts[-1])
	_pts.append(q[n])
	_len.append(l)
	_laenge = l


## Punkt und Richtung bei Anteil u der Länge: (Ort, Richtung) als Rect2, das spart ein Array je Aufruf
func _an(u: float) -> Rect2:
	var l := clampf(u, 0.0, 1.0) * _laenge
	var i := clampi(_len.bsearch(l), 1, _pts.size() - 1)
	var a := _pts[i - 1]
	var b := _pts[i]
	var d := _len[i] - _len[i - 1]
	return Rect2(a.lerp(b, (l - _len[i - 1]) / d if d > 0.0 else 0.0), (b - a).normalized())


func _nah(p: Vector2) -> float:
	var best := 0.0
	var dist := INF
	for i in 501:
		var u := i / 500.0
		var e := _an(u).position.distance_to(p)
		if e < dist:
			dist = e
			best = u
	return best


## Reihenfolge der Glieder einmal festlegen: Rippen füllen die Strecken zwischen den Glasstücken
func _aufbau() -> void:
	_kurve(0.0, 0.0)
	var w := _laenge / R
	var h := L_GOLD * 0.5 / w
	var p := 0.3 / w
	for g in GLAS_ORTE:
		var a := _nah(g[0])
		var b := _nah(g[1])
		_glas.append([a, b])
		_rippen(p, a - h, w)
		for u in [a, b]:
			_u.append(u)
			_art.append(1)
			_gold.append(u)
		p = b + h
	_rippen(p, 1.0 - 0.3 / w, w)
	# tiefster Punkt der Schlaufe und höchster Punkt danach: teilen das Kabel in drei Stränge (hinten nach vorn)
	for i in _u.size():
		if _an(_u[i]).position.y > _an(_u[_unten]).position.y:
			_unten = i
	_oben = _unten
	for i in range(_unten, _u.size() - 3):
		if _an(_u[i]).position.y < _an(_u[_oben]).position.y:
			_oben = i
	_ort.resize(_u.size())
	_w.resize(_u.size())
	_p.resize(_u.size())


func _rippen(a: float, b: float, w: float) -> void:
	var n := maxi(1, roundi((b - a) * w / L_RIPPE))
	for i in n:
		_u.append(a + (b - a) * (i + 0.5) / n)
		_art.append(0)


## Helligkeit an der Stelle u: drei Lichter wandern vom Generator zur Batterie
func _puls(u: float) -> float:
	var x := 0.0
	for i in 3:
		var d := (u - 1.12 + fposmod(_ph_licht + i / 3.0, 1.0) * 1.24) / 0.055
		if absf(d) < 3.0:
			x += exp(-d * d)
	return minf(1.0, x)


func _rechne() -> void:
	_kurve(_t, 0.15 if _voll else 0.35 + 0.65 * _k)
	for i in _u.size():
		var q := _an(_u[i])
		_ort[i] = q.position
		_w[i] = 0 if absi(i - _unten) < 2 else posmod(roundi(rad_to_deg(atan2(-q.size.y / 0.53, q.size.x)) / 10.0), 18)
		_p[i] = _puls(_u[i])


# --- Zeichnen ------------------------------------------------------------------------------

static func bild(id: String) -> Texture2D:
	if not _tex.has(id):
		_tex[id] = load("res://ui/plasma/%s.webp" % id)
	return _tex[id]


## Verlauf als kleine Textur: senkrecht oder als runder Schein
static func _verlauf(id: String, stufen: Array, rund := false) -> Texture2D:
	if not _tex.has(id):
		var g := Gradient.new()
		g.offsets = PackedFloat32Array(stufen.map(func(x: Array) -> float: return x[0]))
		g.colors = PackedColorArray(stufen.map(func(x: Array) -> Color: return x[1]))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 64 if rund else 4
		t.height = 64
		t.fill_from = Vector2(0.5, 0.5) if rund else Vector2.ZERO
		t.fill_to = Vector2(1.0, 0.5) if rund else Vector2(0, 1)
		t.fill = GradientTexture2D.FILL_RADIAL if rund else GradientTexture2D.FILL_LINEAR
		_tex[id] = t
	return _tex[id]


func _sr(r: Rect2) -> Rect2:
	return Rect2(r.position * s, r.size * s)


func _schein(ci: CanvasItem, c: Vector2, r: float, col: Color) -> void:
	ci.draw_texture_rect(_verlauf("_rund", [[0.0, Color.WHITE], [1.0, Color(1, 1, 1, 0)]], true),
		_sr(Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0)), false, col)


## Batterie, Generator und Schatten
func _draw() -> void:
	draw_set_transform(Vector2(88, 784) * s, 0.0, Vector2(1, 4.0 / 70.0))
	draw_circle(Vector2.ZERO, 70 * s, Color(0, 0, 0, 0.45))
	draw_set_transform(Vector2(347, 822) * s, 0.0, Vector2(1, 5.0 / 37.0))
	draw_circle(Vector2.ZERO, 37 * s, Color(0, 0, 0, 0.45))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_draw_batterie()
	draw_texture_rect(bild("generator"), _sr(Rect2(311.7, 728, 71.3, 96.06)), false)
	draw_set_transform(NABE * s, deg_to_rad(_dreh), Vector2.ONE)
	draw_texture_rect(bild("rotor"), _sr(Rect2(-21.5, -21.5, 43, 43)), false)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# Schatten des Kabels
	for x in [[19.0, 0.08, 5.5], [16.0, 0.1, 5.0], [13.0, 0.13, 4.5], [10.0, 0.16, 4.0]]:
		var q := PackedVector2Array()
		for i in range(0, _pts.size(), 2):
			q.append((_pts[i] + Vector2(1, x[2])) * s)
		draw_polyline(q, Color(10 / 255.0, 4 / 255.0, 30 / 255.0, x[1]), float(x[0]) * s)


func _draw_batterie() -> void:
	var f := fuellung()
	var r := FENSTER
	var knapp := f < KNAPP and not _voll
	draw_rect(_sr(r), Color("141034"))
	var x := r.position.x + r.size.x * f
	var e := 0.0 if f >= 1.0 else 5.0 + sin(_t * 4.0) * 1.2
	var poly := PackedVector2Array([r.position])
	var uv := PackedVector2Array([Vector2.ZERO])
	var kante := PackedVector2Array()
	for i in 13:
		var a := -PI * 0.5 + PI * i / 12.0
		var v := (1.0 + sin(a)) * 0.5
		var y := r.position.y + r.size.y * v
		poly.append(Vector2(maxf(r.position.x, x - e + cos(a) * e), y))
		uv.append(Vector2(0.5, v))
		kante.append(Vector2(maxf(r.position.x, x - e - cos(a) * e), y))
	poly.append(Vector2(r.position.x, r.end.y))
	uv.append(Vector2(0, 1))
	var farbe: Texture2D
	if _voll:
		farbe = _verlauf("_voll", [[0.0, Color("d4ffb0")], [0.5, Color("5df06f")], [1.0, Color("12a765")]])
	elif knapp:
		farbe = _verlauf("_knapp", [[0.0, Color("ffc19a")], [1.0, Color("ff3d4f")]])
	else:
		farbe = _verlauf("_plasma", [[0.0, Color("8ff4ff")], [0.5, Color("2cc5ff")], [1.0, Color("1a63e8")]])
	if f > 0.02:
		for i in poly.size():
			poly[i] *= s
		draw_colored_polygon(poly, Color.WHITE, uv, farbe)
		if e > 0.0:
			# helle Oberfläche des Plasmas
			var o := PackedVector2Array(poly.slice(1, 14))
			kante.reverse()
			for q in kante.slice(1, 12):
				o.append(q * s)
			if f * r.size.x > e * 2.0:
				draw_colored_polygon(o, Color(1, 1, 1, 0.45))
		for i in 7:
			var u := fposmod(_t * 0.35 + i * 0.37, 1.0)
			var rb := 1.5 + i % 3
			var c := Vector2(r.position.x + fposmod(i * 0.61, 1.0) * r.size.x * f, r.end.y - u * r.size.y)
			c = c.clamp(r.position + Vector2(rb, rb), r.end - Vector2(rb, rb))
			draw_circle(c * s, rb * s, Color(1, 1, 1, 0.55 * minf(1.0, minf(u, 1.0 - u) * 6.0)))
	var dunkel := Color("0a0626")
	draw_texture_rect(_verlauf("_rundung", [[0.0, Color(dunkel, 0.45)], [0.3, Color(dunkel, 0.0)], [0.62, Color(dunkel, 0.0)],
		[1.0, Color(dunkel, 0.6)]]), _sr(r), false)
	draw_texture_rect(bild("batterie"), _sr(Rect2(5, 726, 168.6, 58.07)), false)
	var g := StyleBoxFlat.new()
	g.bg_color = Color(1, 1, 1, 0.38)
	g.set_corner_radius_all(roundi(2.5 * s))
	draw_style_box(g, _sr(Rect2(r.position + Vector2(3, 5), Vector2(r.size.x - 6, 5))))
	if _voll or knapp:
		var b := StyleBoxFlat.new()
		b.draw_center = false
		b.border_color = Color(Color("7dff8a"), 0.95) if _voll else Color(Color("ff4d5e"), 0.35 + 0.6 * absf(sin(_t * 4.0)))
		b.set_border_width_all(maxi(1, roundi(2.5 * s)))
		b.set_corner_radius_all(roundi(4 * s))
		draw_style_box(b, _sr(r.grow_individual(2.2, 0.2, 2.2, 0.2)))
	_schrift(self, str(total), Vector2(r.get_center().x, ZAHL_Y), 21, Color.WHITE, 4.5)


## Schrift mittig um x auf der Grundlinie y, mit dunkler Kontur wie im Mockup
func _schrift(ci: CanvasItem, txt: String, p: Vector2, groesse: float, col: Color, kontur := 0.0) -> void:
	var font := MockFonts.font("Fredoka", 700)
	var fs := maxi(1, roundi(groesse * s))
	var q := Vector2(p.x * s - font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, p.y * s)
	if kontur > 0.0:
		ci.draw_string_outline(font, q, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, roundi(kontur * s), Color("140d30"))
	ci.draw_string(font, q, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _male_leuchten(ci: Control) -> void:
	var blau := Color("6fe8ff")
	_schein(ci, NABE, 21, Color(blau, 0.75 * (0.35 + 0.65 * _k)))
	_schein(ci, NABE, 13, Color(blau, 0.6))
	for q in KUGELN:
		_schein(ci, q, 9, Color(blau, 0.75))
	for g in _glas:
		for i in 7:
			var u := lerpf(g[0], g[1], i / 6.0)
			var h := _puls(u)
			if h > 0.1:
				_schein(ci, _an(u).position + Vector2(0, 3), 17, Color(40 / 255.0, 190 / 255.0, 1.0, 0.2 * h * _hell))


func _glied(ci: CanvasItem, i: int, rand: bool) -> void:
	var u := _u[i]
	var d := 3.0 * R * (1.0 + 0.17 * _p[i] * (0.4 if _voll else 1.0) * minf(1.0, minf(u, 1.0 - u) * 14.0))
	var z := _art[i] + (2 if rand else 0)
	ci.draw_texture_rect_region(bild("kabel"), _sr(Rect2(_ort[i] - Vector2(d, d) * 0.5, Vector2(d, d))), Rect2(_w[i] * 96, z * 96, 96, 96))


func _male_stecker(ci: CanvasItem, rand: bool) -> void:
	for i in 2:
		ci.draw_texture_rect_region(bild("stecker"), _sr(Rect2((STECKER[i] as Vector2) - Vector2(2, 2) * R, Vector2(4, 4) * R)),
			Rect2(i * 192, 192 if rand else 0, 192, 192))


## Die drei Stränge von hinten nach vorn, je zuerst mit dunkler Außenlinie. Glas kommt nach dem Goldring, aus dem es
## nach vorn heraustritt, und vor dem Ring, in dem es endet.
func _male_kabel(ci: Control) -> void:
	var n := _u.size()
	var a := range(0, _unten + 1)
	var b := range(_oben, _unten - 1, -1)
	var c := range(_oben, n)
	_male_stecker(ci, true)
	for i in a:
		_glied(ci, i, true)
	_rohr(ci, _glas[0], false, false, true)
	_strang(ci, a, _glas[0], false)
	for i in b + c:
		_glied(ci, i, true)
	for g in [_glas[2], _glas[3], _glas[1]]:
		_rohr(ci, g, false, false, true)
	for i in a:
		if _u[i] > float(_glas[1][0]) - 0.05:
			_glied(ci, i, false)
	_strang(ci, b, _glas[2], true)
	_strang(ci, c, _glas[3], false)
	_rohr(ci, _glas[1], true, true)
	_male_stecker(ci, false)
	_male_blitze(ci)


func _strang(ci: CanvasItem, folge: Array, g: Array, rueck: bool) -> void:
	for i in folge:
		_glied(ci, i, false)
		if _art[i] == 1 and is_equal_approx(_u[i], g[1] if rueck else g[0]):
			_rohr(ci, g, not rueck, rueck)


## Ein Glasstück als Röhre. va/vb: Anfang/Ende tritt nach vorn aus dem Goldring heraus.
func _rohr(ci: CanvasItem, g: Array, va: bool, vb: bool, nur_rand := false) -> void:
	var ab := 0.49 * R / _laenge
	var a := float(g[0]) + (ab if va else 0.0)
	var b := float(g[1]) - (ab if vb else 0.0)
	var ro := Rohr.new()
	ro.s = s
	for i in GN + 1:
		var u := lerpf(a, b, i / float(GN))
		var q := _an(u)
		var d := q.size
		var h := _puls(u)
		ro.ort.append(q.position)
		ro.quer.append(Vector2(-d.y, d.x) if d.x >= 0.0 else Vector2(d.y, -d.x))
		ro.dick.append(0.95 * R * (1.0 + 0.13 * h * (0.4 if _voll else 1.0)))
		ro.licht.append(0.06 + _hell * 1.25 * h)
	if nur_rand:
		ro.band(-1.25, 1.25, RAND)
		ro.zeichne(ci)
		return
	if va:
		ro.kappen.append([0, _an(a).size])
	if vb:
		ro.kappen.append([GN, _an(b).size])
	ro.band(-1.0, 1.0, Color("3a1f9e"), 0.0, true)
	ro.band(-0.86, 0.86, Color("1b1c78"))
	ro.band(-0.55, 0.62, Color("0d1052"))
	ro.band(0.66, 0.86, Color("2c6cff"))
	ro.band(-1.0, 1.0, Color("0a8cf0"), 1.0, true)
	ro.band(-0.8, 0.8, Color("28dcff"), 1.0)
	ro.band(-0.42, 0.46, Color("ebfeff"), 0.95)
	var kr := _kraft()
	for x in [[0, 5.2, Color("1e78ff"), 0.4], [0, 3.2, Color("28c8ff"), 0.55], [1, 1.5, Color("46e1ff"), 0.6], [0, 1.2, Color("e8fdff"), 0.95]]:
		var mitte := PackedFloat32Array()
		for i in GN + 1:
			var w := lerpf(a, b, i / float(GN)) * _laenge
			var e := minf(1.0, minf(i, GN - i) / 5.0)
			mitte.append((sin(w * 0.21 + _ph_fluss + x[0] * 2.3) + 0.45 * sin(w * 0.47 + _ph_fluss * 1.7 + x[0])) * R * 0.3 * e)
		ro.strom(mitte, x[1], Color(x[2] as Color, minf(1.0, float(x[3]) * kr)))
	for i in 4:
		var z := fposmod(i / 4.0 - _ph_blasen, 1.0) * GN
		var j := mini(GN - 1, int(z))
		ro.punkt(ro.ort[j].lerp(ro.ort[j + 1], z - j) + Vector2(0, sin(i * 9.0 + _t * 3.0) * 1.9), 0.75 + i % 2 * 0.45, Color(0.94, 1, 1, 0.9))
	ro.band(-0.78, -0.52, Color(236 / 255.0, 228 / 255.0, 1.0, 0.72))
	ro.band(-0.42, -0.34, Color(236 / 255.0, 228 / 255.0, 1.0, 0.3))
	ro.zeichne(ci)


## Sammelt alle Schichten eines Glasstücks in einer Dreiecksliste (ein Zeichenauftrag, Reihenfolge bleibt erhalten).
## Jede Schicht bekommt einen weichen Saum, weil die Oberfläche ohne Kantenglättung gezeichnet wird.
class Rohr:
	var s := 1.0
	var ort := PackedVector2Array()
	var quer := PackedVector2Array()
	var dick := PackedFloat32Array()
	var licht := PackedFloat32Array()
	var kappen: Array = []
	var _v := PackedVector2Array()
	var _c := PackedColorArray()
	var _i := PackedInt32Array()

	## Streifen quer zur Röhre von o1 bis o2 (−1 oben, 1 unten); mal > 0: Deckkraft folgt dem wandernden Licht
	func band(o1: float, o2: float, col: Color, mal := 0.0, kappe := false) -> void:
		var mitte := PackedFloat32Array()
		var halb := PackedFloat32Array()
		var farben := PackedColorArray()
		for i in ort.size():
			mitte.append((o1 + o2) * 0.5 * dick[i])
			halb.append((o2 - o1) * 0.5 * dick[i])
			farben.append(Color(col, minf(1.0, mal * licht[i])) if mal > 0.0 else col)
		_streifen(mitte, halb, farben)
		if kappe:
			for k in kappen:
				_kappe(k[0], k[1], farben[k[0]])

	func strom(mitte: PackedFloat32Array, breite: float, col: Color) -> void:
		var halb := PackedFloat32Array()
		var farben := PackedColorArray()
		for i in ort.size():
			halb.append(breite * 0.5)
			farben.append(col)
		_streifen(mitte, halb, farben)

	func _streifen(mitte: PackedFloat32Array, halb: PackedFloat32Array, farben: PackedColorArray) -> void:
		var saum := 0.6 / s
		var st := _v.size()
		for i in ort.size():
			var h := maxf(0.05, halb[i] - saum * 0.5)
			var klar := Color(farben[i], 0.0)
			for o in [-h - saum, -h, h, h + saum]:
				_v.append((ort[i] + quer[i] * (mitte[i] + float(o))) * s)
			_c.append_array([klar, farben[i], farben[i], klar])
		for i in ort.size() - 1:
			for j in 3:
				var a := st + i * 4 + j
				_i.append_array([a, a + 1, a + 4, a + 1, a + 5, a + 4])

	## Rundes Ende: die Öffnung liegt schräg zur Kamera (32° von oben), deshalb eine Ellipse
	func _kappe(i: int, richtung: Vector2, col: Color) -> void:
		var tiefe := richtung.y / 0.53
		var schmal := maxf(0.3, 0.85 * absf(tiefe / Vector2(richtung.x, tiefe).length()) * dick[i])
		_ellipse(ort[i], richtung * schmal, quer[i] * dick[i], col)

	func punkt(p: Vector2, r: float, col: Color) -> void:
		_ellipse(p, Vector2(r, 0), Vector2(0, r), col)

	func _ellipse(p: Vector2, x: Vector2, y: Vector2, col: Color) -> void:
		var st := _v.size()
		_v.append(p * s)
		_c.append(col)
		for i in 16:
			var q := x * cos(TAU * i / 16.0) + y * sin(TAU * i / 16.0)
			_v.append((p + q) * s)
			_c.append(col)
			_v.append((p + q) * s + q.normalized() * 0.6)
			_c.append(Color(col, 0.0))
		for i in 16:
			var a := st + 1 + i * 2
			var b := st + 1 + (i + 1) % 16 * 2
			_i.append_array([st, a, b, a, a + 1, b, a + 1, b + 1, b])

	func zeichne(ci: CanvasItem) -> void:
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _i, _v, _c)


func _male_blitze(ci: CanvasItem) -> void:
	for b in _blitze:
		var z: PackedVector2Array = b["z"]
		var q := PackedVector2Array()
		for i in 10:
			var p := _an(lerpf(b["a"], b["b"], i / 9.0)).position
			var h := sin(PI * i / 9.0)
			q.append((p + Vector2(z[i].x * h * 3.0, -h * float(b["h"]) + (z[i].y * 4.0 if i % 9 else 0.0))) * s)
		ci.draw_polyline(q, Color(60 / 255.0, 200 / 255.0, 1.0, 0.55), 3.4 * s, true)
		ci.draw_polyline(q, Color.WHITE, 1.1 * s, true)
	if not _blitze.is_empty():
		var z: PackedVector2Array = _blitze[0]["z"]
		var e := _an(_blitze[0]["b"]).position
		for i in 4:
			ci.draw_circle((e + Vector2(z[i].x * 14.0, -4.0 + z[i + 4].y * 10.0)) * s, 0.8 * s, Color("e8fdff"))
	if _bogen_an and _bogen.size() > 1:
		var q := PackedVector2Array()
		for p in _bogen:
			q.append(p * s)
		ci.draw_polyline(q, Color("c9f7ff"), 1.8 * s, true)


## Schild über dem Kabel: Plus grün, Minus orange, MAX gold. Dazu blitzt der Anschluss auf, wenn ein Licht ankommt.
func _male_schild(ci: Control) -> void:
	var a := _p[0] * _hell * 0.6
	if a > 0.05:
		_schein(ci, Vector2(176, 753), 14, Color(190 / 255.0, 250 / 255.0, 1.0, a))
	var txt := schild_text()
	var col := Color("ffd84d") if _voll else (Color("ffb03d") if rest() < 0.0 else Color("7dff8a"))
	var w := MockPaint.text_width(txt, "Fredoka", 700, 17) + 21.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("1c1145")
	sb.border_color = col
	sb.set_border_width_all(maxi(1, roundi(2 * s)))
	sb.set_corner_radius_all(roundi(13 * s))
	ci.draw_style_box(sb, _sr(Rect2(PILLE - Vector2(w * 0.5 + 1, 13), Vector2(w + 2, 26))))
	_schrift(ci, txt, PILLE + Vector2(0, 6), 17, col)
