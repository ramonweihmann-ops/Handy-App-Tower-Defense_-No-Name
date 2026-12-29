class_name OfferTile
extends Control
## Angebots-Kachel auf der Hauptseite (Fassung B, freigegeben am 29.12.2026): eine große Aktion und darunter zwei kleine.
## Welche Angebote dort stehen, entscheidet Offers.home_big() und Offers.home_small().

const BIG := Vector2(92, 108)
const SMALL := Vector2(56, 50)
const GAP := 74.0        # Abstand der kleinen Kacheln
## Funkelnde Sterne: Stelle auf der Kachel (Anteil), Verzögerung, Größe
const STARS := [[0.03, 0.72, 0.0, 13.0], [0.97, 0.88, 0.6, 13.0], [0.66, 0.01, 1.2, 16.0], [0.30, 0.99, 1.7, 13.0], [1.0, 0.30, 2.1, 10.0]]

var id := ""
var big := false
var on_tap := Callable()
var k := 1.0
var _bg: ColorRect
var _live: Live
var _press := Vector2.INF
var _t := 0.0


func _init(offer: String, is_big: bool) -> void:
	id = offer
	big = is_big
	mouse_filter = Control.MOUSE_FILTER_STOP


## Farbe, Bild (Truhe, Symbol oder Held) und die beiden Zeilen der großen Kachel
func look() -> Dictionary:
	var o := Offers.offer(id)
	match id:
		"starter":
			return {"c": "gr", "chest": true, "extra": ["gems", "stars"], "name": "STARTER-\nPAKET"}
		"wochenende":
			return {"c": "ro", "icon": "gold" if o["theme"] == "gold" else "stars", "name": "WOCHENEND-\nAKTION"}
		"held":
			return {"c": "ro", "hero": Offers.sale_hero(), "name": "HELD DER\nWOCHE"}
		"level10", "level30", "level60":
			return {"c": "ro", "chest": true, "extra": ["stars", "gems"], "name": L.f("LEVEL-%d-\nPAKET", int(o["level"]))}
		"champ-gross", "champ-klein":
			return {"c": "bl" if id == "champ-gross" else "gr", "hero": Offers.missing(id)[0], "name": "CHAMPION-\nPAKET", "tag": "Held"}
		"sammlung":
			return {"c": "gd", "hero": Offers.missing(id)[0], "name": "HELDEN-\nSAMMLUNG"}
		"prime":
			return {"c": "pr", "card": true, "name": "PRIME-\nKARTE", "tag": "Prime"}
		"kartentruhe":
			return {"c": "or", "chest": true, "extra": ["gold", "gems"], "tag": "Heute"}
		"woche":
			return {"c": "vi", "icon": {"karten": "cards", "gold": "gold", "energie": "energy", "sterne": "stars"}[o["theme"]], "tag": "Woche"}
	return {"c": "vi"}


## Zeile unter der Kachel: der Preis, bei Aktionen mit „bis So“
func price_line() -> String:
	if id == "held":
		return L.f("%s · bis So", MetaData.dots(Offers.hero_gems(Offers.sale_hero())))
	if id == "starter" and Save.starter_days() > 0:
		return L.t("Tag %d abholen!") % (Save.starter_days() + 1)
	var price := L.t(str(Offers.offer(id).get("price", "")))
	return L.f("%s · bis So", price) if id == "wochenende" else price


func _ready() -> void:
	var sz := BIG if big else SMALL
	_bg = OfferPaint.background(sz, look()["c"], {"rand": 13.0, "radius": 17.0 if big else 14.0, "dicke": 3.0 if big else 2.5,
		"mitte": sz * 0.5, "innen": 12.0, "aussen": 82.0, "feld": 30.0, "strahl": 12.0, "kraft": 0.24, "streifen": 1.0,
		"versatz": 0.0 if big else position.y * 0.01})
	add_child(_bg)
	var top := Top.new()
	top.tile = self
	top.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	_live = Live.new()
	_live.tile = self
	_live.set_anchors_preset(Control.PRESET_FULL_RECT)
	_live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_live)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	k = size.x / (BIG if big else SMALL).x
	OfferPaint.place_bg(_bg, k)
	for c in get_children():
		(c as CanvasItem).queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if is_visible_in_tree():
		_live.queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_press = e.global_position
			scale = Vector2(0.95, 0.95)
		else:
			scale = Vector2.ONE
			if _press != Vector2.INF and e.global_position.distance_to(_press) < 14.0 * k:
				Sfx.play("click")
				on_tap.call(id)
			_press = Vector2.INF


## Ruhende Teile: Bild, Name, Schild und Preiszeile
class Top:
	extends Control
	var tile: OfferTile

	func _draw() -> void:
		var k := tile.k
		var o := tile.look()
		var p := OfferPaint
		if tile.big:
			var lines := L.t(str(o["name"])).split("\n")
			for i in lines.size():
				p.text(self, k, lines[i], 46, 16.0 + 13.7 * i, 13, OfferPaint.CREAM, 0, 80, "Fredoka", 700, [[1.5, Color(0, 0, 0, 0.45)]])
			if o.has("hero"):
				var t := p.hero(o["hero"])
				var h := minf(64.0, 64.0 * t.get_height() / t.get_width())
				p.image(self, k, t, 42, 102.0 - h, h)
			elif o.has("card"):
				OfferCard.prime_card(self, k, Vector2(46, 71), 0.62, 0.0)
			elif o.has("chest"):
				p.image(self, k, p.chest(), 43, 40, 58)
			else:
				p.image(self, k, p.icon(o["icon"]), 43, 42, 58)
			var ex: Array = o.get("extra", [])
			if ex.size() == 2:
				p.image(self, k, p.icon(ex[0]), 17, 75, 27)
				p.image(self, k, p.icon(ex[1]), 75, 75, 27)
			if tile.id == "held":
				var c := Vector2(97, 54)
				draw_circle(c * k, 24 * k, Color.WHITE, true, -1.0, true)
				draw_circle(c * k, 22 * k, Color("#ffb735"), true, -1.0, true)
				draw_circle((c + Vector2(-2, -3)) * k, 16 * k, Color("#ffce58"), true, -1.0, true)
				p.text(self, k, "−" + L.percent(str(Offers.SALE_PERCENT)), c.x, c.y, 14, OfferPaint.BROWN, 0, 40, "Fredoka", 700, [])
			var line := tile.price_line()
			var gem := tile.id == "held"
			var w := p.text(self, k, line, 46.0 + (7.0 if gem else 0.0), 119, 11.5, OfferPaint.CREAM, 0, 108, "Nunito", 800, [[1.0, Color(0, 0, 0, 0.6)]])
			if gem:
				p.image(self, k, p.icon("gems"), 46.0 - w * 0.5 - 1.0, 113, 12)
			return
		if o.has("hero"):
			var t := p.hero(o["hero"])
			var h := minf(43.0, 46.0 * t.get_height() / t.get_width())
			p.image(self, k, t, 28, 46.0 - h, h)
		elif o.has("card"):
			OfferCard.prime_card(self, k, Vector2(28, 27), 0.38, 0.0)
		elif o.has("chest"):
			p.image(self, k, p.chest(), 28, 2, 40)
		else:
			p.image(self, k, p.icon(o["icon"]), 28, 4, 38)
		var ex: Array = o.get("extra", [])
		if ex.size() == 2:
			p.image(self, k, p.icon(ex[0]), 13, 26, 19)
			p.image(self, k, p.icon(ex[1]), 43, 26, 19)
		var tag := L.t(str(o.get("tag", "")))
		if tag != "":
			var tw := minf(p.width(tag, 10, "Nunito", 800), 50.0)
			var r := Rect2(-8, -11, tw + 13.0, 16)
			p.box(self, k, r, 8, Color.WHITE)
			p.box(self, k, r.grow(-1.5), 6.5, Color("#ef2f45"))
			p.text(self, k, tag, r.get_center().x, r.get_center().y, 10, Color.WHITE, 0, tw, "Nunito", 800, [])
		p.text(self, k, tile.price_line(), 28, 58, 11, OfferPaint.CREAM, 0, 74, "Nunito", 800, [[1.0, Color(0, 0, 0, 0.6)]])


class Live:
	extends Control
	var tile: OfferTile

	func _draw() -> void:
		var sz := BIG if tile.big else SMALL
		for st in STARS:
			if not tile.big and st[1] < 0.1:
				continue   # dort sitzt das rote Schildchen
			OfferPaint.sparkle(self, tile.k, Vector2(st[0], st[1]) * sz, tile._t + (0.0 if tile.big else 0.9), st[2], st[3])
