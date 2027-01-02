class_name OfferCard
extends Control
## Angebots-Karte im Shop, Seite „Angebote“, und im Angebots-Fenster (OfferWindow), nach dem Mockup „Angebote und
## Aktionen“ vom 29.12.2026. Der Knopf mit dem Preis kauft, bei den Champion-Paketen wählt ein Tipp auf den Helden.

const W := 362.0
const HALF := 176.0
const FOOT := 60.0
const EDGE := 3.5
## Bauart: hoch = eigene Aufteilung, quer = Bild links und Name rechts, halb = halbe Breite, zu = Level noch nicht erreicht
const HEIGHT := {"starter": 406.0, "quer": 248.0, "kurz": 182.0, "halb": 287.0, "prime": 216.0, "champ": 360.0, "sammlung": 258.0, "zu": 73.0}
const STARS := [[0.04, 0.18, 0.0, 13.0], [0.97, 0.10, 0.41, 13.0], [0.50, 0.01, 0.82, 16.0], [0.99, 0.64, 1.23, 13.0],
	[0.01, 0.70, 1.64, 13.0], [0.28, 0.99, 2.05, 13.0], [0.74, 1.0, 2.46, 10.0]]
const NAME_FONT := 17.5

var id := ""
var kind := ""
var k := 1.0
## Champion-Pakete: gewählter Held
var pick := ""
var on_buy := Callable()    # (Kürzel, gewählter Held)
var _o := {}
var _block := ""
var _bg: ColorRect
var _top: Top
var _live: Live
var _press := Vector2.INF
var _hit := ""
var _t := 0.0


static func kind_of(offer: String) -> String:
	match offer:
		"starter", "prime", "sammlung":
			return offer
		"kartentruhe", "woche":
			return "halb"
		"champ-gross", "champ-klein":
			return "champ"
		"held":
			return "kurz"
	if offer in Offers.LEVEL_PACKS and Save.gift_block(offer) == "level":
		return "zu"
	return "quer"


static func size_of(offer: String) -> Vector2:
	var kd := kind_of(offer)
	return Vector2(HALF if kd in ["halb", "zu"] else W, HEIGHT[kd])


func _init(offer: String) -> void:
	id = offer
	kind = kind_of(offer)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_o = Offers.offer(id)
	_block = Save.gift_block(id) if id != "held" else ""
	if kind == "champ":
		pick = str((Offers.missing(id) + [""])[0])
	_t = float(offer.hash() % 100) * 0.03


func colors() -> String:
	return {"starter": "gr", "kartentruhe": "or", "woche": "vi", "prime": "pr", "champ-gross": "bl", "champ-klein": "gr",
		"sammlung": "gd"}.get(id, "ro")


func _ready() -> void:
	var sz := size_of(id)
	if kind != "zu":
		var ray: Vector2 = {"starter": Vector2(181, 122), "quer": Vector2(65, 74), "kurz": Vector2(65, 62), "halb": Vector2(88, 98),
			"prime": Vector2(80, 80), "champ": Vector2(181, 144), "sammlung": Vector2(181, 116)}[kind]
		_bg = OfferPaint.background(sz, colors(), {"mitte": ray, "fuss": 0.0 if kind == "halb" else FOOT, "versatz": _t * 3.0})
		add_child(_bg)
	_top = Top.new()
	_live = Live.new()
	for c in [_top, _live]:
		c.card = self
		(c as Control).set_anchors_preset(Control.PRESET_FULL_RECT)
		(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	k = size.x / size_of(id).x
	if _bg:
		OfferPaint.place_bg(_bg, k)
	_top.queue_redraw()
	_live.queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if visible and is_visible_in_tree():
		_live.queue_redraw()


## Flächen zum Antippen: {Name: Rect2 in Punkten} – „kauf“ oder ein Held
func hits() -> Dictionary:
	var out := {}
	if kind == "zu":
		return out
	out["kauf"] = button_rect().grow(4.0)
	if kind == "champ":
		var l: Array = _o["heroes"]
		for i in l.size():
			out[l[i]] = _slot(i)
	return out


func _slot(i: int) -> Rect2:
	return Rect2(12.0 + i * 115.3, 47, 107.3, 142)


func button_center() -> Vector2:
	var sz := size_of(id)
	if kind == "halb":
		return Vector2(sz.x * 0.5, sz.y - 34.0)
	return Vector2(sz.x - 16.0 - OfferPaint.button(null, 1.0, button_text(), Vector2.ZERO, 0.0, 21.0, 150.0, id == "held").size.x * 0.5,
		sz.y - EDGE - FOOT * 0.5 - 1.0)


func button_rect() -> Rect2:
	return OfferPaint.button(null, 1.0, button_text(), button_center(), 0.0, 20.0 if kind == "halb" else 21.0, 150.0, id == "held")


## Aufschrift des Knopfs: der Preis, oder warum es das Angebot gerade nicht gibt
func button_text() -> String:
	if id == "held":
		return MetaData.dots(Offers.hero_gems(Offers.sale_hero()))
	if id == "starter" and _block == "" and Save.starter_days() > 0:
		return L.t("ABHOLEN")
	return L.t(str({"once": "GEHOLT", "week": "GEHOLT", "today": "MORGEN", "active": "AKTIV"}.get(_block, _o.get("price", ""))))


func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = e.position / k
	if e.pressed:
		_press = e.global_position
		_hit = ""
		for name in hits():
			if (hits()[name] as Rect2).has_point(p):
				_hit = name
	else:
		# wer wischt, scrollt und kauft nicht
		var ok: bool = _press != Vector2.INF and e.global_position.distance_to(_press) < 10.0 * maxf(1.0, k)
		var hit := _hit
		_press = Vector2.INF
		_hit = ""
		if ok and hit != "":
			tap(hit)


func release() -> void:
	_press = Vector2.INF
	_hit = ""


func tap(hit: String) -> void:
	Sfx.play("click")
	if hit == "kauf":
		on_buy.call(id, pick)
	elif Offers.missing(id).has(hit):
		pick = hit
		_top.queue_redraw()


## Zeile im Fuß neben dem Knopf. „Werbung für immer aus“ steht nur da, wenn das Spiel wirklich Werbung zeigt (Ads.on).
func foot_text() -> String:
	match id:
		"prime":
			var left := Save.prime_days_left()
			return L.t("30 Tage, endet von selbst") if left <= 0 else (L.t("noch 1 Tag") if left == 1 else L.t("noch %d Tage") % left)
		"champ-gross", "champ-klein":
			return L.f("%s, für immer dein", str(GameData.HEROES[pick]["name"])) if pick != "" else ""
		"sammlung":
			return L.f("+ %s Edelsteine", MetaData.dots(Offers.collection_gems()))
		"held":
			return L.f("statt %s Edelsteine", MetaData.dots(MetaData.hero_gems(Offers.sale_hero())))
	if Ads.on and not AdRules.is_free():
		return L.t("Werbung für immer aus")
	match id:
		"starter":
			return L.t("An drei Tagen abholen")
		"wochenende":
			return L.t("Nur bis Sonntag")
	return L.t("Einmal für dich")


## Orange Prime-Karte, leicht gekippt, Mitte c; z = Größe (1 = 112 × 72)
static func prime_card(ci: CanvasItem, k_: float, c: Vector2, z: float, _t: float) -> void:
	ci.draw_set_transform(c * k_, deg_to_rad(-7.0), Vector2(z, z))
	var r := Rect2(-56, -36, 112, 72)
	OfferPaint.box(ci, k_, Rect2(r.position + Vector2(0, 5), r.size), 10, Color(0, 0, 0, 0.3))
	OfferPaint.box(ci, k_, r, 10, Color("#ffe9bb"))
	OfferPaint.box(ci, k_, r.grow(-2), 8, Color("#ffc36b"), Color("#ff8a2a"))
	OfferPaint.text(ci, k_, "PRIME", -46, -15, 20, OfferPaint.CREAM, -1, 90, "Fredoka", 700, [[1.5, Color("#a34a00")]])
	OfferPaint.box(ci, k_, Rect2(-45, 11, 20, 15), 3, Color("#ffe27a"))
	ci.draw_set_transform(Vector2.ZERO)


## Text an Leerzeichen umbrechen
static func wrap(s: String, size_: float, wide: float) -> Array[String]:
	var out: Array[String] = [""]
	for word in s.split(" "):
		var cand := word if out[-1] == "" else out[-1] + " " + word
		if out[-1] != "" and OfferPaint.width(cand, size_, "Nunito", 800) > wide:
			out.append(word)
		else:
			out[-1] = cand
	return out


## Ruhende Teile der Karte
class Top:
	extends Control
	var card: OfferCard
	var k := 1.0

	func _draw() -> void:
		k = card.k
		match card.kind:
			"starter":
				_starter()
			"quer", "kurz":
				_wide()
			"halb":
				_half()
			"prime":
				_prime()
			"champ":
				_champ()
			"sammlung":
				_all()
			"zu":
				_locked()
		if not card.kind in ["halb", "zu"]:
			var b := card.button_rect()
			OfferPaint.text(self, k, card.foot_text(), 18, card.button_center().y, 14, OfferPaint.YELLOW, -1, b.position.x - 28.0, "Fredoka", 700, [])

	func _title(s: String, y: float, sz: float, wide: float) -> void:
		OfferPaint.text(self, k, L.upper(L.t(s)), card.size_of(card.id).x * 0.5, y, sz, Color.WHITE, 0, wide, "Fredoka", 700, OfferPaint.TITLE)

	func _wins(n: int) -> String:
		return L.t("Gold aus 1 Sieg") if n == 1 else L.t("Gold aus %d Siegen") % n

	func _items(list: Array, y: float, wide: float, h: float, x0: float, x1: float, icon_h := 30.0, sz := 13.0, gap := 6.0) -> void:
		var n := list.size()
		var w := minf(wide, (x1 - x0 - gap * (n - 1)) / n)
		var x := (x0 + x1 - w * n - gap * (n - 1)) * 0.5
		for it in list:
			OfferPaint.item(self, k, Rect2(x, y, w, h), str(it["type"]), int(it["amount"]), icon_h, sz)
			x += w + gap

	func _starter() -> void:
		_title("STARTERPAKET", 30, 33, 330)
		OfferPaint.image(self, k, OfferPaint.hero("dusty"), 65, 53, 134)
		OfferPaint.image(self, k, OfferPaint.hero("iska"), 299, 53, 134)
		OfferPaint.image(self, k, OfferPaint.chest(), 181, 116, 74)
		var chips := [L.t("Gold aus %d Siegen") % 3, L.t("Karten aus %d Siegen") % 4]
		var w0 := OfferPaint.width(chips[0], 14) + 24.0
		var w1 := OfferPaint.width(chips[1], 14) + 24.0
		var z := minf(1.0, 330.0 / (w0 + w1))
		var x := 181.0 - (w0 + w1) * z * 0.5 - 4.0
		OfferPaint.chip(self, k, chips[0], x, 192, -1, w0 * z)
		OfferPaint.chip(self, k, chips[1], x + w0 * z + 8.0, 192, -1, w1 * z)
		var days: Array = card._o["days"]
		for d in 3:
			var r := Rect2(12.0 + d * 114.7, 225, 108.7, 108)
			OfferPaint.box(self, k, r, 12, Color(Color("#0a3d22"), 0.53))
			OfferPaint.border(self, k, r, 12, Color(1, 1, 1, 0.27), 1.0)
			OfferPaint.text(self, k, L.t("TAG %d") % (d + 1), r.get_center().x, r.position.y + 13, 13, OfferPaint.YELLOW, 0, 96, "Fredoka", 700, [])
			var got := d < Save.starter_days()
			var y := r.position.y + 36.0
			for it in days[d]:
				var a := 0.45 if got else 1.0
				OfferPaint.image(self, k, OfferPaint.icon(str(it["type"])), r.position.x + 28, y - 12, 24, Color(1, 1, 1, a))
				OfferPaint.text(self, k, MetaData.dots(int(it["amount"])), r.position.x + 46, y, 15, Color(OfferPaint.CREAM, a), -1, 58, "Fredoka", 700, [])
				y += 26.0
			if got:
				_check(r.get_center() + Vector2(0, 8), 15)

	func _check(c: Vector2, r: float) -> void:
		draw_circle(c * k, r * k, Color("#78e65b"), true, -1.0, true)
		draw_polyline(PackedVector2Array([(c + Vector2(-0.43, 0) * r) * k, (c + Vector2(-0.14, 0.32) * r) * k, (c + Vector2(0.46, -0.32) * r) * k]),
			Color("#14320e"), r * 0.22 * k, true)

	## Name, Uhr und Schild rechts neben dem Bild
	func _side(name: String, clock: String, chip: String, y0: float, h: float) -> void:
		var parts := 21.0 + (28.0 if clock != "" else 0.0) + (30.0 if chip != "" else 0.0)
		var y := y0 + (h - parts) * 0.5
		OfferPaint.text(self, k, L.upper(L.t(name)), 134, y + 10, NAME_FONT, OfferPaint.CREAM, -1, 216)
		y += 27.0
		if clock != "":
			OfferPaint.clock(self, k, clock, 134, y, -1, 216)
			y += 28.0
		if chip != "":
			OfferPaint.chip(self, k, chip, 134, y, -1, 216)

	func _wide() -> void:
		var o := card._o
		match card.id:
			"held":
				var h := Offers.sale_hero()
				var tx := OfferPaint.hero(h)
				var hh := minf(104.0, 108.0 * tx.get_height() / tx.get_width())
				OfferPaint.image(self, k, tx, 68, 114.0 - hh, hh)
				_side("Held der Woche", L.f("noch %s", Offers.left_text(Offers.ends_in("held"))), L.f("%s: 20 %% günstiger", str(GameData.HEROES[h]["name"])), 14, 92)
				return
			"wochenende":
				OfferPaint.image(self, k, OfferPaint.icon("gold" if o["theme"] == "gold" else "stars"), 68, 20, 80)
				_side(str(o["name"]), L.f("noch %s", Offers.left_text(Offers.ends_in("wochenende"))),
					_wins(int(o["wins"])) if o.has("wins") else L.t("Für neue Talente"), 14, 92)
			_:
				OfferPaint.image(self, k, OfferPaint.chest(), 68, 25, 70)
				_side(str(o["name"]), "", _wins(int(o.get("wins", 0))), 14, 92)
		_items(o["items"], 114, 120, 62, 12, 350)

	func _half() -> void:
		var o := card._o
		_title(str(o["name"]), 24, 18, 156)
		OfferPaint.clock(self, k, L.f("noch %s", Offers.left_text(Offers.ends_in(card.id))), 88, 39, 0, 160)
		var chip := ""
		if card.id == "kartentruhe":
			OfferPaint.image(self, k, OfferPaint.chest(), 88, 76, 52)
			chip = _wins(int(o["wins"]))
		else:
			var th := str(o["theme"])
			OfferPaint.image(self, k, OfferPaint.icon({"karten": "cards", "gold": "gold", "energie": "energy", "sterne": "stars"}[th]), 88, 67, 66)
			chip = {"karten": L.t("Karten aus %d Siegen") % 3, "gold": _wins(3), "energie": L.t("Energie für 6 Kämpfe"), "sterne": L.t("Für neue Talente")}[th]
		OfferPaint.chip(self, k, chip, 88, 140, 0, 160, 12)
		_items(o["items"], 170, 50, 56, 9, 167, 24, 11.5, 4)

	func _prime() -> void:
		OfferCard.prime_card(self, k, Vector2(68, 80), 1.0, 0.0)
		OfferPaint.text(self, k, L.t("PRIME-KARTE"), 134, 23, NAME_FONT, OfferPaint.CREAM, -1, 216)
		OfferPaint.chip(self, k, L.f("+%s bei jedem Sieg", L.percent("50")), 134, 38, -1, 216)
		var lines := ["4 statt 3 Karten zur Wahl", "Doppelte Belohnung ohne Video"]
		if Ads.on:
			lines.append("Keine Werbung")
		var y := 79.0 if Ads.on else 86.0
		for s in lines:
			draw_circle(Vector2(140, y) * k, 2.4 * k, OfferPaint.CREAM, true, -1.0, true)
			for l in OfferCard.wrap(L.t(s), 13, 200):
				OfferPaint.text(self, k, l, 150, y, 13, OfferPaint.CREAM, -1, 202, "Nunito", 800, [])
				y += 18.6

	func _champ() -> void:
		_title("HOL DIR EINEN HELDEN", 26, 23, 330)
		var l: Array = card._o["heroes"]
		for i in l.size():
			var r := card._slot(i)
			var own := Save.hero_unlocked(l[i])
			var on: bool = l[i] == card.pick
			OfferPaint.box(self, k, r, 14, Color(1, 1, 1, 0.24) if on else Color(0, 0, 0, 0.2))
			if on:
				OfferPaint.border(self, k, r, 14, OfferPaint.YELLOW, 3.0)
			var tx := OfferPaint.hero(l[i])
			var h := minf(108.0 if on else 102.0, 94.0 * tx.get_height() / tx.get_width())
			OfferPaint.image(self, k, tx, r.get_center().x, r.position.y + 114.0 - h, h, Color(0.5, 0.5, 0.6, 0.75) if own else Color.WHITE)
			OfferPaint.text(self, k, L.t(str(GameData.HEROES[l[i]]["name"])), r.get_center().x, r.end.y - 14, 13, OfferPaint.CREAM, 0, 98, "Fredoka", 700, [])
			if own:
				_check(Vector2(r.end.x - 16, r.position.y + 16), 10)
		OfferPaint.chip(self, k, L.t("Neue Stärke für dein Team"), 181, 195, 0, 330)
		_items(card._o["items"], 227, 70, 62, 12, 350)

	func _all() -> void:
		_title("ALLE SECHS HELDEN" if Offers.missing("sammlung").size() == 6 else "ALLE CHAMPIONS", 28, 29, 330)
		var w := 0.0
		for h in Offers.COLLECTION:
			var tx := OfferPaint.hero(h)
			w += 92.0 * tx.get_width() / tx.get_height()
		var x := 10.0
		var step := (342.0 - w) / 5.0
		for h in Offers.COLLECTION:
			var tx := OfferPaint.hero(h)
			var tw := 92.0 * tx.get_width() / tx.get_height()
			OfferPaint.image(self, k, tx, x + tw * 0.5, 51, 92, Color(0.5, 0.5, 0.6, 0.75) if Save.hero_unlocked(h) else Color.WHITE)
			x += tw + step
		var n := Offers.missing("sammlung").size()
		OfferPaint.chip(self, k, L.t("%d neue Helden auf einmal") % n if n > 1 else L.t("Ein neuer Held"), 181, 151, 0, 330)

	func _locked() -> void:
		var r := Rect2(Vector2.ZERO, OfferCard.size_of(card.id))
		OfferPaint.box(self, k, r, 18, Color("#2c2070"))
		OfferPaint.border(self, k, r, 18, Color("#6f5fc4"), 2.0)
		OfferPaint.text(self, k, L.upper(L.t(str(card._o["name"]))), 88, 27, 15, Color("#cfc4ff"), 0, 160, "Fredoka", 700, [])
		OfferPaint.text(self, k, L.t("öffnet sich mit Level %d") % int(card._o["level"]), 88, 48, 12, Color("#cfc4ff"), 0, 160, "Nunito", 800, [])


## Bewegte Teile: schwebende Symbole, Preis-Knopf, Funkeln
class Live:
	extends Control
	var card: OfferCard

	## [Symbol, x, y, Höhe] schweben auf und ab
	func _fly(list: Array) -> void:
		var k := card.k
		for i in list.size():
			var a := 0.5 - 0.5 * cos((card._t + i * 0.53) * TAU / 2.4)
			var tx := OfferPaint.icon(list[i][0])
			var h := float(list[i][3])
			var w := h * tx.get_width() / tx.get_height()
			var c := Vector2(float(list[i][1]) + w * 0.5, float(list[i][2]) + h * 0.5 - 6.0 * a)
			draw_set_transform(c * k, deg_to_rad(8.0 * a), Vector2.ONE)
			draw_texture_rect(tx, Rect2(Vector2(w, h) * -0.5 * k, Vector2(w, h) * k), false)
		draw_set_transform(Vector2.ZERO)

	func _draw() -> void:
		var k := card.k
		match card.kind:
			"zu":
				return
			"starter":
				_fly([["gems", 130, 53, 30], ["gold", 208, 47, 32], ["stars", 170, 41, 30], ["cards", 228, 95, 30], ["energy", 124, 97, 30]])
			"quer":
				if card.id == "wochenende":
					var ic := "gold" if card._o["theme"] == "gold" else "stars"
					_fly([[ic, 14, 60, 34], [ic, 84, 16, 30], [ic, 90, 66, 28]])
				else:
					_fly([["stars", 12, 20, 28], ["gems", 88, 14, 28], ["gold", 92, 68, 26]])
			"halb":
				if card.id == "kartentruhe":
					_fly([["gems", 31, 72, 20], ["gold", 117, 76, 22]])
				else:
					_fly([["gems", 29, 100, 20], ["gems", 121, 72, 20]])
		OfferPaint.button(self, k, card.button_text(), card.button_center(), card._t, 20.0 if card.kind == "halb" else 21.0, 150.0,
			card.id == "held", card._block != "", card._hit == "kauf")
		var sz := OfferCard.size_of(card.id)
		for st in STARS:
			OfferPaint.sparkle(self, k, Vector2(st[0], st[1]) * sz, card._t, st[2], st[3])
