class_name OfferWindow
extends SurvivalView
## Fenster zu einem Angebot (Tipp auf eine Kachel der Hauptseite). Die Aktion der Woche hat ihr eigenes Bild (Mockup
## „Das neue Paket für 0,99 €“, 29.12.2026), alle anderen zeigen dieselbe Karte wie im Shop. Roter X-Knopf schließt.

const ICONS := {"karten": "cards", "gold": "gold", "energie": "energy", "sterne": "stars"}

var menu: MainMenu
var id := ""
var _card: OfferCard
var _glow: GradientTexture2D


func _init(m: MainMenu, offer: String) -> void:
	super()
	menu = m
	id = offer
	var g := Gradient.new()
	g.set_color(0, Color("#2a1a63"))
	g.set_color(1, Color("#0c0728"))
	_glow = GradientTexture2D.new()
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.3)
	_glow.fill_to = Vector2(0.5, 0.95)


func _ready() -> void:
	super()
	if id != "woche":
		_show_card()


func _show_card() -> void:
	_card = OfferCard.new(id)
	_card.on_buy = _buy
	var sz := OfferCard.size_of(id)
	place_at(_card, Rect2((Vector2(W, H) - sz) * 0.5 - Vector2(0, 40), sz), true)


func _buy(offer: String, pick: String) -> void:
	if menu.gift(offer, pick):
		menu.close_board(self)


func paint(ci: CanvasItem) -> void:
	var o := off / s + Vector2.ONE
	image(ci, _glow, Rect2(-o.x, -o.y, W + o.x * 2.0, H + o.y * 2.0))
	var close_y := H * 0.5 + 200.0
	if id == "woche":
		_week(ci)
		close_y = 704.0
	elif _card:
		close_y = minf(H - 70.0, (H + OfferCard.size_of(id).y) * 0.5 - 40.0 + 34.0)
	# roter Schließen-Knopf
	var r := Rect2(171, close_y, 48, 48)
	var down := _down == _hits.size()
	_hits.append([r, menu.close_board.bind(self)])
	if not down:
		box(ci, Rect2(r.position + Vector2(0, 4), r.size), 12, Color("#9c1f22"))
	else:
		r.position.y += 3.0
	box(ci, r, 12, Color("#e8433f"))
	for d in [-1.0, 1.0]:
		_round_line(ci, r.get_center() + Vector2(-7, -7 * d), r.get_center() + Vector2(7, 7 * d), 4.0, Color.WHITE)


func _week(ci: CanvasItem) -> void:
	var o := Offers.offer("woche")
	var tx := OfferPaint.icon(ICONS[o["theme"]])
	var bob := 4.0 * sin(t * 2.2)
	for i in 6:
		ci.draw_circle(Vector2(195, 212 + bob) * s, (62.0 + i * 7.0) * s, Color(1.0, 0.83, 0.35, 0.03), true, -1.0, true)
	OfferPaint.image(ci, s, tx, 195, 147.0 + bob, 130)
	var r := Rect2(22, 292, 346, 300)
	box(ci, r, 20, Color("#ffe08a"))
	box(ci, r.grow(-3), 17, Color("#a565f5"), Color("#4a22a8"))
	OfferPaint.text(ci, s, L.t("AKTION DER WOCHE"), 195, 318, 14, OfferPaint.YELLOW, 0, 310, "Fredoka", 700, [])
	OfferPaint.text(ci, s, L.upper(L.t(str(o["name"]))), 195, 349, 33, OfferPaint.CREAM, 0, 320, "Fredoka", 700, [[3.0, Color("#2b0f6a")]])
	OfferPaint.clock(ci, s, L.f("noch %s", Offers.left_text(Offers.ends_in("woche"))), 195, 376, 0, 200)
	var items: Array = o["items"]
	var x := 195.0 - (items.size() * 102.0 - 10.0) * 0.5
	for it in items:
		OfferPaint.item(ci, s, Rect2(x, 424, 92, 94), str(it["type"]), int(it["amount"]), 44, 17)
		x += 102.0
	box(ci, Rect2(12, 560, 366, 74), 14, Color("#8250ff"), Color("#5423d0"))
	var block := Save.gift_block("woche")
	var txt := L.t("GEHOLT") if block != "" else L.t(str(o["price"]))
	var c := Vector2(364, 597)
	var b := OfferPaint.button(null, s, txt, Vector2.ZERO, 0, 24, 170)
	c.x -= b.size.x * 0.5
	b = OfferPaint.button(ci, s, txt, c, t, 24, 170, false, block != "", _down == _hits.size())
	_hits.append([b, _buy.bind("woche", "")])
	var room := b.position.x - 40.0
	var words := L.t("EINMAL\nPRO WOCHE").split("\n")
	for i in words.size():
		OfferPaint.text(ci, s, words[i], 34.0 + minf(room, 112.0) * 0.5, 588.0 + i * 18.0, 16, OfferPaint.YELLOW, 0, room, "Fredoka", 700, [])
	OfferPaint.text(ci, s, L.t("Jeden Montag kommt ein neues Thema."), 195, 660, 12, OfferPaint.CREAM, 0, 350, "Nunito", 800, [])
	for i in 6:
		OfferPaint.sparkle(ci, s, [Vector2(130, 170), Vector2(262, 260), Vector2(250, 158), Vector2(22, 330), Vector2(368, 470), Vector2(140, 266)][i], t, i * 0.43, 15)
