class_name OfferList
extends Control
## Die Angebots-Karten oben auf der Shop-Seite „Angebote“ (Mockup vom 29.12.2026): was der Spieler gerade kaufen kann,
## in fester Reihenfolge, mit Überschriften. Geholtes verschwindet; Tages- und Wochenangebot bleiben stehen, bis das
## nächste kommt.

const X := 14.0
const TOP := 14.0
const GAP := 20.0
## [Überschrift, Angebote]; "" = ohne Überschrift
const PARTS := [["", ["starter"]], ["AKTIONEN", ["wochenende", "held", "kartentruhe", "woche", "prime"]],
	["CHAMPION-PAKETE", ["champ-gross", "champ-klein"]], ["LEVEL-PAKETE", ["level60", "level30", "level10"]],
	["HELDEN-SAMMLUNG", ["sammlung"]]]

var on_buy := Callable()
## Höhe der ganzen Liste in Mockup-Punkten
var height := 0.0
var k := 1.0
var _cards: Array = []    # [OfferCard, Rect2 in Punkten]
var _heads: Array = []    # [Text, Oberkante]


## Steht dieses Angebot gerade auf der Seite?
static func shown(id: String) -> bool:
	if id == "held":
		return Offers.sale_hero() != "" and not Save.hero_unlocked(Offers.sale_hero())
	var block := Save.gift_block(id)
	return not block in ["off", "none", "once"]


## Ändert sich, wenn eine Karte dazukommt, wegfällt oder anders aussieht (Kauf, neuer Tag, neues Level)
static func key() -> String:
	var out := PackedStringArray([str(Save.max_level()), str(Offers.week()), str(Save.starter_days()), str(Save.prime_days_left()), str(Offers.missing("sammlung"))])
	for part in PARTS:
		for id in part[1]:
			out.append("%s:%s" % [id, Save.gift_block(id) if id != "held" else str(shown(id))])
	return "|".join(out)


## Reihenfolge in einem Abschnitt: Level-Pakete, die man schon kaufen kann, vor den noch gesperrten (kleinste zuerst)
static func _sorted(ids: Array) -> Array:
	var open := ids.filter(func(i: String) -> bool: return shown(i) and OfferCard.kind_of(i) != "zu")
	var shut := ids.filter(func(i: String) -> bool: return shown(i) and OfferCard.kind_of(i) == "zu")
	shut.reverse()
	return open + shut


func _init(buy: Callable) -> void:
	on_buy = buy
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var y := TOP
	for part in PARTS:
		var ids := _sorted(part[1])
		if ids.is_empty():
			continue
		if part[0] != "":
			_heads.append([part[0], y])
			y += 52.0
		var left := true
		for id in ids:
			var sz := OfferCard.size_of(id)
			var half := sz.x < 200.0
			if not half and not left:
				left = true
				y += OfferCard.HEIGHT["halb"] + GAP
			var c := OfferCard.new(id)
			c.on_buy = on_buy
			add_child(c)
			_cards.append([c, Rect2(Vector2(X if left else X + sz.x + 10.0, y), sz)])
			if half:
				left = not left
			if left:
				y += sz.y + GAP
		if not left:
			y += OfferCard.size_of(ids[-1]).y + GAP
	height = y


func fit(scale_: float) -> void:
	k = scale_
	for c in _cards:
		(c[0] as Control).position = (c[1] as Rect2).position * k
		(c[0] as Control).size = (c[1] as Rect2).size * k
	queue_redraw()


## Nur Karten im sichtbaren Bereich zeichnen und bewegen
func _process(_delta: float) -> void:
	var clip := (get_parent() as Control).get_global_rect().grow(20.0 * k)
	for c in _cards:
		(c[0] as Control).visible = clip.intersects((c[0] as Control).get_global_rect())


func release() -> void:
	for c in _cards:
		(c[0] as OfferCard).release()


func card(id: String) -> OfferCard:
	for c in _cards:
		if (c[0] as OfferCard).id == id:
			return c[0]
	return null


func _draw() -> void:
	for h in _heads:
		var r := Rect2(77, float(h[1]), 236, 33)
		OfferPaint.box(self, k, r, 8, Color("#8058d8"))
		OfferPaint.border(self, k, r, 8, Color("#b79cf5"), 1.0)
		OfferPaint.text(self, k, L.t(h[0]), 195, r.get_center().y, 17, Color("#e8e0ff"), 0, 220, "Fredoka", 700, [])
