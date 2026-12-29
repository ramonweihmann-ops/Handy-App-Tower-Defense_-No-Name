class_name SuccessScreen
extends MockView
## Erfolgsmeldung nach jedem Gewinn von Karten oder Rohstoffen, gebaut nach den freigegebenen Vorlagen
## (Vorlage_Raw/Neue_Erfolgsmeldung, Stand 03.11.2026; Ebenen und Lage: tools/erfolg/erfolg_bauen.py).
## Weltraum als eigener Hintergrund, grünes Schild „ABGEHOLT!“, das Motiv schwebt über einer Plattform, darunter
## Menge, Name, Serienkasten und bei Heldenkarten der Fortschritt; Knopf „SUPER!“ weit unten (darunter bleiben gut
## 60 Mockup-Punkte frei, mehr als jeder Rand für die Wischleiste der Handys).
## Edelstein, Münze und Blitz sind die gemalten Motive der Vorlagen (vom Nutzer übernommen); sie schweben ruhig und
## funkeln, drehen sich aber noch nicht (die Drehfolgen sind angekündigt). Helden stehen als gemaltes Bild auf der
## Plattform, andere Gewinne zeigen ihr Symbol.
##
## item: {type: gems|gold|energy|cards|stars|pass|cells|shards|hero, amount, hero (bei hero), label (optional)}

signal done

## Schein hinter dem Motiv: Farbe und Deckung (außen, innen), an den Vorlagen gemessen (am Rand des Motivs knapp
## halb deckend, rund 80 Punkte weiter verlaufen)
const GLOW := {
	"gems": [Color8(190, 50, 200), 0.62, 0.6],
	"gold": [Color8(230, 130, 70), 0.6, 0.55],
	"energy": [Color8(20, 200, 170), 0.5, 0.5],
	"cells": [Color8(60, 220, 180), 0.5, 0.5],
	"shards": [Color8(110, 200, 255), 0.5, 0.5],
	"hero": [Color8(110, 130, 255), 0.6, 0.5],
	"other": [Color8(170, 120, 255), 0.55, 0.5],
}
const LABEL_COLOR := {"gems": "rgb(248, 171, 232)", "gold": "rgb(250, 224, 92)", "energy": "rgb(146, 247, 175)",
	"hero": "rgb(148, 215, 248)", "cards": "rgb(148, 215, 248)", "stars": "rgb(250, 224, 92)", "pass": "rgb(200, 170, 255)",
	"cells": "rgb(124, 242, 194)", "shards": "rgb(127, 233, 255)"}
const NAMES := {"gems": "Edelsteine", "gold": "Gold", "energy": "Energie", "cards": "Heldenkarten", "stars": "Talentsterne",
	"pass": "Pass-Punkte", "cells": "Kampfzellen", "shards": "Sternensplitter"}
## Symbole als Bilder (gleich wie in Kopfleiste und Shop) für Gewinne ohne eigenes Motiv
const ICON_TEX := {"cards": "res://ui/icons/cards.webp", "stars": "res://ui/icons/stars.webp",
	"cells": "res://ui/icons/cells.webp", "shards": "res://ui/ueberleben/sternensplitter.webp"}
## Lage für Symbole ohne Motiv (Mitte wie beim Edelstein)
const ICON_BOX := Rect2(139, 270, 110, 110)
## Serienkasten-Text: Nunito 800, 14 Punkte; Innenabstand links und rechts
const CHIP_SIZE := 14.4
const CHIP_PAD := 15.0
## Fortschritt der Heldenkarten: Balken, Abstand zum Namen, Mitte unter dem Serienkasten (ohne Kasten an seiner Stelle)
const BAR_W := 229.0
const BAR_H := 16.0
const BAR_GAP := 10.0
const BAR_Y := 652.0
const BAR_Y_NO_CHIP := 597.5

var item := {}
var source := ""
## Zeile im Serienkasten (z. B. „Serie: 10 Tage · noch 4 bis zur Treue-Truhe“), leer = kein Kasten
var chip_text := ""
var _t := 0.0
var _space: TextureRect
var _back: Layer
var _front: Layer
var _object: Control        # gemaltes Motiv oder Symbol
var _object_rect := Rect2()
var _hero_view: Control     # gemaltes Bild (PaintedHero), 3D nur ohne Bild
## Funkelsterne [x, y, Höhe] in Mockup-Punkten
var _sparks: Array = []
## Text der Menge im Mockup („×10“): wird über das „×“ vorn gefunden, nicht über den genauen Text, damit ein
## Neubau mit anderem Beispielwert die Anzeige nicht still auf den Beispielwert zurücksetzt
var _amount_key: Variant = "×10"


func _init(item_: Dictionary, source_ := "", chip := "") -> void:
	item = item_
	source = source_
	chip_text = chip
	super("erfolg")


func _ready() -> void:
	super()
	_fill.visible = false
	var lay := MockView.layout_of("erfolg")
	# Weltraum füllt den ganzen Bildschirm (auch die Ränder bei anderem Seitenverhältnis)
	_space = TextureRect.new()
	_space.texture = load("res://ui_mock/erfolg/%s" % str(lay.get("hintergrund", "weltraum.webp")))
	_space.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_space.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_space.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_space)
	move_child(_space, 0)
	var kind := _kind()
	var objekte: Dictionary = lay.get("objekte", {})
	_sparks = (objekte.get(kind, objekte.get("gems", {})) as Dictionary).get("funkeln", [])
	# Ebenen von hinten nach vorn: Schein, Schild, Plattform, Motiv, dann Funkeln und Texte
	_back = Layer.new()
	_back.view = self
	place_at(_back, Rect2(0, 0, W, H))
	live_image("schild")
	live_image("plattform")
	if kind == "hero":
		var box := live_rect("held")
		_hero_view = PaintedHero.figure(str(item["hero"]), 0.95, 0.99)
		if _hero_view is HeroView3D:
			(_hero_view as HeroView3D).aspect = box.size.x / box.size.y
		_hero_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place_at(_hero_view, box)
		_object_rect = Rect2(box.position.x + 40.0, box.position.y + 10.0, box.size.x - 80.0, box.size.y - 10.0)
	elif kind in ["gems", "gold", "energy"]:
		var r: Array = (objekte[kind] as Dictionary)["rect"]
		_object_rect = Rect2(r[0], r[1], r[2], r[3])
		var tr := TextureRect.new()
		tr.texture = load("res://ui_mock/erfolg/%s" % str(objekte[kind]["img"]))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		_object = tr
	else:
		_object_rect = ICON_BOX
		if ICON_TEX.has(kind):
			var tr := TextureRect.new()
			tr.texture = load(ICON_TEX[kind])
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			_object = tr
		elif kind == "pass":
			var tv := TicketView.new()
			tv.view = self
			_object = tv
		else:
			_object = Icon.make("star", 110)
	if _object:
		_object.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place_at(_object, _object_rect)
	_front = Layer.new()
	_front.view = self
	_front.front = true
	place_at(_front, Rect2(0, 0, W, H))
	# Texte: Herkunft, Menge, Name
	set_text("Tag 3 · Tägliche Belohnung", source)
	fit_text("Tag 3 · Tägliche Belohnung", 330.0)
	for t in data.get("texts", []):
		if str(t["text"]).begins_with("×"):
			_amount_key = int(t["i"])
	set_text(_amount_key, "×" + MockScreen.num(int(item.get("amount", 1))))
	var label: String = item.get("label", "")
	if label == "":
		label = NAMES.get(kind, "")
		if kind == "hero":
			label = L.t("Heldenkarten · ") + L.t(GameData.HEROES[item["hero"]]["name"])
	set_text("Edelsteine", label)
	fit_text("Edelsteine", 340.0)
	set_text_color("Edelsteine", MockFonts.color(LABEL_COLOR.get(kind, "rgb(255, 247, 234)")))
	button_pressed.connect(func(_b: Dictionary) -> void:
		Sfx.play("click")
		done.emit())
	# Auftritt
	pivot_offset = size * 0.5
	scale = Vector2(0.94, 0.94)
	modulate.a = 0.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 0.35)
	tw.tween_property(self, "modulate:a", 1.0, 0.2)
	Sfx.play("reward", 0.0)


func _kind() -> String:
	var t := str(item.get("type", ""))
	if t == "hero" or item.has("hero"):
		return "hero"
	return t


## Schweben des Motivs (Mockup-Punkte); Helden stehen fest auf der Plattform
func bob() -> float:
	return 0.0 if _hero_view else sin(_t * 2.2) * 3.0


func _process(delta: float) -> void:
	_t += delta
	if _object:
		_object.position.y = to_screen(Vector2(0, _object_rect.position.y + bob())).y
	if _back:
		_back.queue_redraw()
	if _front:
		_front.queue_redraw()


## Mittelpunkt des Motivs (Mockup-Punkte, mit Schweben)
func object_center() -> Vector2:
	return _object_rect.get_center() + Vector2(0, bob())


## Fahrschein für Pass-Punkte (3D gezeichnet, dreht sich wie bisher)
class TicketView:
	extends Control
	var view: SuccessScreen

	func _process(_d: float) -> void:
		queue_redraw()

	func _draw() -> void:
		Gem3D.draw_ticket(self, Vector2.ZERO, size.x / 24.0, view._t)


## Zeichenebene über die ganze Seite: hinten der Schein, vorn Funkeln, Schild-Text, Serienkasten und Fortschritt
class Layer:
	extends Control
	var view: SuccessScreen
	var front := false
	static var _soft: ImageTexture

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## weicher runder Fleck (Mitte voll, zum Rand sanft durchsichtig), wird beim Zeichnen eingefärbt
	static func soft() -> ImageTexture:
		if _soft == null:
			var n := 96
			var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
			for y in n:
				for x in n:
					var d := Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length() / (n * 0.5)
					var a := clampf(1.0 - d, 0.0, 1.0)
					img.set_pixel(x, y, Color(1, 1, 1, a * a * (3.0 - 2.0 * a)))
			_soft = ImageTexture.create_from_image(img)
		return _soft

	func _blob(c: Vector2, r: Vector2, col: Color) -> void:
		var s := view.s
		draw_texture_rect(soft(), Rect2((c - r) * s, r * 2.0 * s), false, col)

	func _draw() -> void:
		var kind := view._kind()
		if front:
			_draw_front(kind)
		else:
			_draw_back(kind)

	func _draw_back(kind: String) -> void:
		var g: Array = SuccessScreen.GLOW.get(kind, SuccessScreen.GLOW["other"])
		var half := maxf(view._object_rect.size.x, view._object_rect.size.y) * 0.5
		var c := view.object_center() + Vector2(0, half * 0.1)
		var pulse := 1.0 + sin(view._t * 1.6) * 0.025
		var col: Color = g[0]
		_blob(c, Vector2.ONE * (half + 80.0) * pulse, Color(col, float(g[1])))
		_blob(c, Vector2.ONE * (half + 35.0) * pulse, Color(col, float(g[2])))

	func _draw_front(kind: String) -> void:
		var s := view.s
		var g: Array = SuccessScreen.GLOW.get(kind, SuccessScreen.GLOW["other"])
		var col: Color = g[0]
		# Licht des Motivs auf der Glasscheibe
		var ring: Array = MockView.layout_of("erfolg").get("ring", [193.7, 402.8])
		_blob(Vector2(ring[0], ring[1]), Vector2(72, 9.5), Color(col, 0.35))
		# Funkelsterne
		for i in view._sparks.size():
			var sp: Array = view._sparks[i]
			var tw := 0.9 + 0.1 * sin(view._t * 3.1 + float(i) * 1.9)
			_sparkle(Vector2(sp[0], sp[1]), float(sp[2]) * 0.5 * tw, col)
		_banner_text(s)
		if view.chip_text != "":
			_chip(s)
		if kind == "hero":
			_hero_bar(s)

	## Umriss eines Funkelsterns mit Radius 1: zwei leicht nach innen gewölbte Rauten (waagrecht und senkrecht),
	## die Zacken laufen wie in der Vorlage gleichmäßig spitz zu
	static var _star_unit: PackedVector2Array

	static func star_unit() -> PackedVector2Array:
		if _star_unit.is_empty():
			var w := 0.36  # halbe Dicke der Raute in der Mitte
			var ex := 1.4  # Wölbung der Seiten
			# u*, an dem die Seite einer Zacke die Diagonale zur nächsten Zacke trifft: 1 - u = w·u^ex
			var lo := 0.0
			var hi := 1.0
			for _i in 30:
				var m := (lo + hi) * 0.5
				if 1.0 - m > w * pow(m, ex):
					lo = m
				else:
					hi = m
			var n := 9
			for k in 4:
				var e := Vector2.from_angle(PI * 0.5 * k - PI * 0.5)
				var p := Vector2.from_angle(PI * 0.5 * (k + 1) - PI * 0.5)
				for j in n:  # von der Spitze dieser Zacke bis zur Diagonale
					var u := lo * j / float(n)
					_star_unit.append(e * (1.0 - u) + p * w * pow(u, ex))
				for j in n:  # von der Diagonale zur Spitze der nächsten Zacke
					var u := lo * (n - j) / float(n)
					_star_unit.append(p * (1.0 - u) + e * w * pow(u, ex))
		return _star_unit

	## Vierzackiger Funkelstern (Mitte c, Radius r in Mockup-Punkten) mit Schein
	func _sparkle(c: Vector2, r: float, glow: Color) -> void:
		var s := view.s
		_blob(c, Vector2(r, r) * 1.3, Color(glow.lightened(0.45), 0.55))
		_blob(c, Vector2(r, r) * 0.5, Color(1, 1, 1, 0.5))
		var pts := PackedVector2Array()
		for q in star_unit():
			pts.append((c + q * r) * s)
		var white := Color(1.0, 0.98, 1.0, 0.97)
		draw_colored_polygon(pts, white)
		# weiche Kante, damit die dünnen Spitzen nicht ausfransen
		pts.append(pts[0])
		draw_polyline(pts, Color(white, 0.6), 1.0, true)

	## „ABGEHOLT!“: weiße Fredoka mit grüner Kante und dunklerer Unterkante (Mitte 195, Grundlinie 164,6)
	func _banner_text(s: float) -> void:
		var txt := L.t("ABGEHOLT!")
		var fs := roundi(36.0 * s)
		var font := MockFonts.font("Fredoka", 700)
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := Vector2(195.0 * s - w * 0.5, 164.6 * s)
		var dark := Color8(14, 96, 16)
		draw_string_outline(font, p + Vector2(0, 2.2) * s, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, roundi(4.0 * s), dark)
		draw_string(font, p + Vector2(0, 2.2) * s, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, dark)
		draw_string_outline(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, roundi(2.0 * s), Color8(30, 138, 24))
		draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color8(255, 255, 250))

	## Serienkasten: dunkelviolett mit heller Kante; bei „Serie: …“ steht die Zahl der Tage gelb
	func _chip(s: float) -> void:
		var r := view.live_rect("chip")
		var rs := Rect2(r.position * s, r.size * s)
		MockPaint.rrect(self, rs, 12.0 * s, Color8(30, 23, 88))
		MockPaint.border(self, rs, 12.0 * s, Color8(168, 118, 208), 1.4 * s)
		var parts := chip_parts(view.chip_text)
		var font := MockFonts.font("Nunito", 800)
		var fsz := SuccessScreen.CHIP_SIZE
		var total := 0.0
		for pt in parts:
			total += font.get_string_size(pt[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x * fsz / 64.0 + float(pt[2])
		var avail := r.size.x - SuccessScreen.CHIP_PAD * 2.0
		if total > avail:
			fsz *= avail / total
			total = avail
		var fs := maxi(1, roundi(fsz * s))
		var x := (r.position.x + (r.size.x - total) * 0.5) * s
		var base := (r.get_center().y + fsz * 0.36) * s
		for pt in parts:
			draw_string(font, Vector2(x, base), pt[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, pt[1])
			x += font.get_string_size(pt[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + float(pt[2]) * s

	## [Text, Farbe, Abstand danach] – „Serie:“ weiß, „10 Tage“ gelb, der Rest weiß
	static func chip_parts(txt: String) -> Array:
		var white := Color8(250, 249, 252)
		txt = L.t(txt)
		var head := L.t("Serie: ")
		if txt.begins_with(head) and txt.contains(" · "):
			var rest := txt.substr(head.length())
			var cut := rest.find(" · ")
			return [[head.strip_edges(), white, 6.0], [rest.substr(0, cut), Color8(249, 223, 78), 0.0], [rest.substr(cut), white, 0.0]]
		return [[txt, white, 0.0]]

	## Fortschritt der Heldenkarten: Name links, Balken rechts (Gruppe mittig), Text im Balken
	func _hero_bar(s: float) -> void:
		var id := str(view.item["hero"])
		var lvl := Save.hero_level(id)
		var have := Save.hero_cards(id)
		var need := MetaData.hero_cards_needed(lvl)
		var cy := SuccessScreen.BAR_Y if view.chip_text != "" else SuccessScreen.BAR_Y_NO_CHIP
		var hero_name := String(GameData.HEROES[id]["name"])
		var name_w := MockPaint.text_width(hero_name, "Nunito", 800, 13)
		var x0 := 195.0 - (name_w + SuccessScreen.BAR_GAP + SuccessScreen.BAR_W) * 0.5
		MockPaint.text(view, self, hero_name, Rect2(x0 - 2.0, cy - 10.0, name_w + 4.0, 20.0), "Nunito", 800, 13,
			"rgb(250, 249, 252)", "rgba(10, 8, 40, 0.5) 0px 1px 1px")
		var bar := Rect2(x0 + name_w + SuccessScreen.BAR_GAP, cy - SuccessScreen.BAR_H * 0.5, SuccessScreen.BAR_W, SuccessScreen.BAR_H)
		var bs := Rect2(bar.position * s, bar.size * s)
		MockPaint.rrect(self, bs, 8.0 * s, Color8(20, 15, 58))
		var ratio := 1.0 if lvl >= MetaData.HERO_MAX_LEVEL else clampf(float(have) / float(maxi(1, need)), 0.0, 1.0)
		if ratio * bar.size.x > 1.0:
			var ready := ratio >= 1.0
			var fill := Rect2(bs.position, Vector2(bs.size.x * ratio, bs.size.y))
			var end_col := Color("#3fbf3a") if ready else Color8(30, 132, 254)
			MockPaint.rrect_h(self, fill, 8.0 * s, Color("#7dff8a") if ready else Color8(72, 246, 253), end_col)
			# Füllung am Ende gerade abgeschnitten wie in der Vorlage (nicht ganz am Rand, dort ist der Balken rund)
			if fill.size.x > 8.0 * s and fill.size.x < bs.size.x - 8.0 * s:
				draw_rect(Rect2(fill.end.x - 8.0 * s, fill.position.y, 8.0 * s, fill.size.y), end_col)
		MockPaint.border(self, bs, 8.0 * s, Color8(132, 108, 192), 1.3 * s)
		var txt := "Höchste Stufe" if lvl >= MetaData.HERO_MAX_LEVEL else ("%d/%d · Aufwertbar!" % [have, need] if have >= need else L.t("%d/%d Karten") % [have, need])
		MockPaint.text(view, self, txt, bar, "Nunito", 800, 12.5, "rgb(255, 255, 255)", "rgba(10, 30, 90, 0.45) 0px 1px 1px")
