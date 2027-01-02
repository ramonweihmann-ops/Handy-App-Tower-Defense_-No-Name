class_name CardPick
extends Control
## Kartenwahl nach jeder Welle, Entwurf B aus dem Mockup („Karten-B-Plasma“ / „Karten-B-Mix“ im
## Schlachtfeld-Bereich, mit den Änderungen des Nutzers): kleine Kärtchen nebeneinander (Kategorie-Band,
## Motiv, Kurztitel, Stufenpunkte, bei Heldenkarten das Porträt), darunter das Detailfeld der gewählten
## Karte und NEHMEN. Alle Maße in Mockup-Punkten (390 × 844), auf den Bildschirm skaliert.
## Die Schriften haben keine Zeichen wie ⚡ ★ ♛ →, deshalb werden diese Symbole als Flächen gezeichnet.

signal picked(card: Dictionary)
## „Neu mischen“ unter NEHMEN: der Besitzer lost aus und ruft deal_new()
signal reroll

const W := 390.0
const H := 844.0

## Kategorien: Name, Farbe, Symbol
const CATS := {
	"plasma": ["PLASMA", Color("ffd367"), "bolt"],
	"waffe": ["WAFFE", Color("42ddf4"), "spark"],
	"super": ["SUPER", Color("ffab52"), "star"],
	"champion": ["CHAMPION", Color("dfa0fc"), "crown"],
	"schild": ["SCHILD", Color("8ff04d"), "shield"],
	"symbiose": ["SYMBIOSE", Color("7cf2c2"), "infinity"],
	"lauf": ["BEWEGUNG", Color("8ff04d"), "bolt"],   # nur Weltraumschlacht (SpaceCards)
}
const GOLD := Color("ffd367")
const GREEN := Color("8ff04d")
const TEXT := Color("fff4d7")
const TEXT_SIDE := Color("d6cfe8")
const INK := Color("1a1238")
const DOT_OFF := Color(1, 1, 1, 0.18)
const PORTRAIT_BG := Color("ffb070")

## Kärtchen und Detailfeld wie im Mockup
const ROW_Y := 214.0
const TILE_H := 132.0
const TILE_GAP := 9.0
## Breite des farbigen Rahmens der Kärtchen
const FRAME := 4.0
const ROW_X := 24.0
const ROW_W := 342.0
const PANEL := Rect2(20, 361, 350, 196)
const OK_RECT := Rect2(95, 579, 200, 50)
const REROLL_AT := Vector2(102, 644)

## Motive je Karte: zuerst res://ui/karten/<Name>.webp (Heldenkarten: <Waffenfamilie>_<Art>, dann
## held_<Art>; Plasma/Schild: Schlüssel mit „_“ statt „:“), sonst diese Ersatzbilder, sonst ein Kreis mit
## Symbol (_fallback_icon). Neue Motive also nur mit dem passenden Namen ablegen.
const KARTEN_DIR := "res://ui/karten/"
const IMAGES := {
	"gate:plus3": "res://ui/karten/gate_x2.webp",
	"station:repair": "res://ui/upgrades_v2/symbol_schild.webp",
}
## Kurztitel auf den Kärtchen (der volle Titel steht im Detailfeld)
const SHORT := {
	"gate:x2": "Verdichter", "gate:plus3": "Großverdichter", "machine:tank": "Tank",
	"machine:rate": "Schneller laden", "plasma:mag": "Magazin +2", "plasma:reload": "Nachladen",
	"plasma:core": "Energiekern", "damage": "Mehr Schaden", "rate": "Feuerrate", "reload": "Nachladen",
	"mag": "Magazin", "crit": "Kritisch",
}
## Kurztitel der Spezialfähigkeiten, wo der volle Titel zu lang fürs Kärtchen ist (Mockup „Karten-Symbiose“)
const SPECIAL_SHORT := {"rocket": "Explosion"}
## Titel im Detailfeld, wo der Kartentitel nur ein Wert ist
const LONG := {
	"plasma:mag": "+2 Schuss für alle", "plasma:reload": "Schneller nachladen",
	"plasma:core": "Energiekern lädt schneller",
}

var cards: Array = []
var wave := 1
## Zusatzkarte (Talent Lernfreude, Technik, Hologrammakademie): eigene Überschrift
var extra := false
## Eigene Überschrift statt „WELLE n GESCHAFFT!“ / „Wähle eine Karte“ (Weltraumschlacht)
var head_small := ""
var head_big := "Wähle eine Karte"
var s := 1.0
var off := Vector2.ZERO
var _sel := 0
## Knopf „Neu mischen“ (vor dem Einhängen setzen); null = keiner
var mix: Reroll
var mix_button: RerollButton
## Gerade läuft ein Video: nichts antippbar
var locked := false
## Gestellte Karte der geführten Kämpfe: nur diese lässt sich wählen und nehmen; -1 = freie Wahl
var only := -1
var _tex := {}
var _level_row := Rect2()   # beim Zeichnen gemerkt (level_rect)
## Aufblättern (Wunsch 15.12.2026): die Karten erscheinen schnell nacheinander, jede mit einem „Fluff“
const DEAL_DELAY := 0.11
const DEAL_TIME := 0.2
var _age := 0.0
var _dealt := 0
## Prüfbilder: Aufblättern bei dieser Zeit anhalten (--karten-zeit=0.15), sonst -1
static var shot_age := -1.0


func _init(cards_: Array, wave_: int, extra_ := false) -> void:
	cards = cards_
	wave = wave_
	extra = extra_


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_sel = 1 if cards.size() >= 3 else 0
	process_mode = Node.PROCESS_MODE_ALWAYS   # der Kampf ist während der Wahl angehalten
	if mix:
		mix_button = RerollButton.new()
		mix_button.bind(mix)
		mix_button.pressed.connect(func() -> void:
			if not locked:
				mix.press(mix_button, self, reroll.emit))
		add_child(mix_button)
	resized.connect(_layout)
	_layout()


## Neue Karten nach „Neu mischen“: wieder von vorn aufblättern. Leer = es gibt keine anderen
func deal_new(cards_: Array) -> void:
	if not cards_.is_empty():
		cards = cards_
		_sel = 1 if cards.size() >= 3 else 0
		_age = 0.0
		_dealt = 0
		set_process(true)
	mix_button.bind(mix)
	queue_redraw()


func _deal_end() -> float:
	return cards.size() * DEAL_DELAY + DEAL_TIME


func _process(dt: float) -> void:
	_age = shot_age if shot_age >= 0.0 else _age + dt
	while _dealt < cards.size() and _age >= _dealt * DEAL_DELAY:
		Sfx.play("flip", 0.05)
		_dealt += 1
	queue_redraw()
	if _age > _deal_end() and shot_age < 0.0:
		set_process(false)


## Fortschritt 0..1 einer Karte beim Aufblättern (i = cards.size(): Detailfeld und NEHMEN danach)
func _deal(i: int) -> float:
	return clampf((_age - i * DEAL_DELAY) / DEAL_TIME, 0.0, 1.0)


## Zeichnen um die Mitte c (Mockup-Punkte) gestaucht: sx/sy, um dy nach unten versetzt
func _pop_transform(c: Vector2, sx: float, sy: float, dy: float) -> void:
	var sc := _p(c)
	var k := Vector2(sx, sy)
	draw_set_transform_matrix(Transform2D(0.0, k, 0.0, sc + Vector2(0, dy * s) - k * sc))


func _layout() -> void:
	s = minf(size.x / W, size.y / H) if size.x > 0.0 and size.y > 0.0 else 1.0
	off = Vector2((size.x - W * s) * 0.5, (size.y - H * s) * 0.5)
	if mix_button:
		mix_button.position = off + REROLL_AT * s
		mix_button.size = RerollButton.SIZE * s
	queue_redraw()


func select(i: int) -> void:
	_sel = i
	queue_redraw()


## Platz eines Kärtchens (Mockup-Punkte); bei vier Karten (Prime) werden sie schmaler
func slot_rect(i: int) -> Rect2:
	var n := maxi(3, cards.size())
	var w := (ROW_W - TILE_GAP * (n - 1)) / n
	var x0 := ROW_X + (ROW_W - (w * cards.size() + TILE_GAP * (cards.size() - 1))) * 0.5
	return Rect2(x0 + i * (w + TILE_GAP), ROW_Y, w, TILE_H)


## Rechteck in Mockup-Punkten -> Bildschirm
func screen_rect(r: Rect2) -> Rect2:
	return Rect2(get_global_rect().position + off + r.position * s, r.size * s)


## Zeile „Kästchen, Stufe 1 → 2 von 3“ im Detailfeld der gewählten Karte (Mockup-Punkte); leer, wenn sie keine Stufen hat
func level_rect() -> Rect2:
	return _level_row


# --- Was auf einer Karte steht ----------------------------------------------------------------

## Alles, was die Karte zeigt: Kategorie, Titel, Kurztitel, Wirkung, Motiv, Held, Stufen
func face(c: Dictionary) -> Dictionary:
	var kind: String = c.get("kind", "")
	var key: String = c.get("key", "")
	var f := {"title": str(c.get("title", "")), "short": str(c.get("title", "")), "hero": "", "new": false,
		"stars": int(c.get("stars", 0)), "max": int(c.get("max", 1)), "emblem": str(c.get("emblem", "")),
		"text": " ".join(L.t(str(c.get("desc", ""))).split("\n")),   # erst übersetzen, unten kommt ein Punkt dazu
		"meister": str(c.get("meister", "")), "slots": int(c.get("slots", -1)),
		"image": _first([KARTEN_DIR + key.replace(":", "_") + ".webp", IMAGES.get(key, "")])}
	match kind:
		"add_hero":
			var id: String = c["hero_id"]
			var d: Dictionary = GameData.HEROES[id]
			f["cat"] = "champion"
			f["new"] = true
			f["champ"] = id
			f["image"] = "res://ui/heroes2d/%s.png" % id
			var extra := "Verstärkung: +30 % Schaden, Team +6 %. " if GameData.is_reinforcer(id) else ""
			f["text"] = L.f("%s mit %s: %s %s+10 Munition.", [d["role"], d["weapon"], d["blurb"], extra])
		"hero":
			var hid := key.get_slice(":", 0)
			var mod := key.get_slice(":", 1)
			var fam: String = GameData.HEROES[hid]["family"]
			var first := GameData.short_name(GameData.HEROES[hid])
			f["hero"] = hid
			f["cat"] = "super" if mod == "ult" else "waffe"
			f["image"] = _first([KARTEN_DIR + "%s_%s.webp" % [fam, mod], KARTEN_DIR + "held_%s.webp" % mod, IMAGES.get(mod, "")])
			f["short"] = SHORT.get(mod, f["title"]) if mod != "special" else SPECIAL_SHORT.get(fam, f["title"])
			if mod == "ult":
				var ult: Array = Hero.ULTS[fam]
				f["text"] = L.f("%s Danach %s antippen.", [ult[1], first]) if f["stars"] == 0 else L.f("%s wird stärker, länger und schneller wieder bereit.", ult[0])
		"station":
			f["cat"] = "schild"
		"symbiosis":
			# Mockup „Karten-Symbiose“: beide Spezialmotive übereinander, Kurztitel, darunter die beiden Champions;
			# liegt ein eigenes Motiv sym_<id>.webp vor (ChatGPT, Prompt 4), steht dieses allein
			f["cat"] = "symbiose"
			var sid := key.get_slice(":", 1)
			f["short"] = str(CardRules.SYMBIOSE_SHORT.get(sid, f["title"]))
			var pair: Array = c.get("heroes", [])
			f["pair_heroes"] = pair
			if pair.size() == 2:
				var na := GameData.short_name(GameData.HEROES[pair[0]]) if pair[0] != "margot" else "Margot"
				var nb := GameData.short_name(GameData.HEROES[pair[1]]) if pair[1] != "margot" else "Margot"
				f["pair_names"] = L.f("%s + %s", [na, nb])
				if f["image"] == "":
					f["pair_images"] = [KARTEN_DIR + "%s_special.webp" % GameData.HEROES[pair[0]]["family"],
						KARTEN_DIR + "%s_special.webp" % GameData.HEROES[pair[1]]["family"]]
		_:
			f["cat"] = "plasma"
			f["short"] = SHORT.get(key, f["title"])
			f["title"] = LONG.get(key, f["title"])
	var tx := str(f["text"]).strip_edges()
	if tx != "" and not tx.right(1) in [".", "!", ")"]:
		tx += "."
	f["text"] = tx
	return f


# --- Zeichnen ----------------------------------------------------------------------------------

func _p(v: Vector2) -> Vector2:
	return off + v * s


func _r(r: Rect2) -> Rect2:
	return Rect2(_p(r.position), r.size * s)


func _font(fam: String, weight: int, size_pt: float, spacing_em := 0.0) -> Font:
	return MockFonts.font(fam, weight, roundi(spacing_em * size_pt * s))


func _fs(size_pt: float) -> int:
	return maxi(1, roundi(size_pt * s))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(16 / 255.0, 13 / 255.0, 34 / 255.0, 0.62))
	# Überschrift
	var f1 := _font("Nunito", 800, 13, 0.06)
	var small := head_small if head_small != "" else L.t("WELLE %d GESCHAFFT!") % wave
	_text_center(f1, L.t("GLÜCK GEHABT: ZUSATZKARTE!") if extra else small, 195, 142, 13, GOLD if extra else GREEN)
	var f2 := _font("Fredoka", 700, 26)
	_text_center(f2, head_big, 195, 162, 26, Color("5a3a00"))
	_text_center(f2, head_big, 195, 160, 26, GOLD)
	for i in cards.size():
		var u := _deal(i)
		if u <= 0.0:
			continue
		# wie eine Karte, die aufgeschlagen wird: erst schmal, dann mit kleinem Überschwung auf volle Breite
		var e := 1.0 + 2.2 * pow(u - 1.0, 3) + 1.2 * pow(u - 1.0, 2)
		_pop_transform(slot_rect(i).get_center(), maxf(0.02, e), lerpf(0.82, 1.0, e), (1.0 - u) * 14.0)
		_draw_tile(i)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	var up := _deal(cards.size())
	if up <= 0.0:
		return
	_pop_transform(PANEL.get_center() + Vector2(0, 60), 1.0, lerpf(0.7, 1.0, 1.0 - pow(1.0 - up, 3)), 0.0)
	if _sel < cards.size():
		var r := slot_rect(_sel)
		var cx := r.get_center().x
		draw_colored_polygon(PackedVector2Array([_p(Vector2(cx, 350)), _p(Vector2(cx + 11, 362)), _p(Vector2(cx - 11, 362))]), GOLD)
		_draw_panel(cards[_sel])
	_draw_ok()
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_tile(i: int) -> void:
	var f := face(cards[i])
	var cat: Array = CATS[f["cat"]]
	var col: Color = cat[1]
	var r := slot_rect(i)
	var sel := i == _sel
	# Rahmen ringsum in voller Kategoriefarbe (Entwurf A, freigegeben 15.12.2026); alles Übrige liegt innerhalb
	var bw := FRAME
	if sel:
		_shadow(r, 14, Color(1, 0.83, 0.4, 0.55), 8, Vector2.ZERO)
	else:
		_shadow(r, 14, Color(0, 0, 0, 0.45), 6, Vector2(0, 5))
	_fill_round(r, 14, _vgrad(Color("33275a"), Color("231a44")))
	# Kategorie-Band oben (innerhalb des Rahmens)
	var inner := r.grow(-bw)
	var band := _round_points(inner, 14 - bw)
	var clip := Geometry2D.intersect_polygons(band, _rect_points(Rect2(inner.position, Vector2(inner.size.x, 22))))
	for poly in clip:
		draw_colored_polygon(_screen_pts(poly), col)
	var k := r.size.x / 108.0
	_label_with_symbol(cat[0], cat[2], Vector2(inner.get_center().x, inner.position.y + 11), 10, 0.06, INK, false)
	_round_border(r, 14, bw, col)
	if sel:
		# gewählt: weißer Ring außen (Gold ginge neben den gelben Plasma-Karten unter), die Farbe bleibt sichtbar
		_round_border(r.grow(3.5), 17.5, 2.5, Color.WHITE)
	# Motiv
	var isz := 66.0 * minf(1.0, k)
	var irect := Rect2(inner.get_center().x - isz * 0.5, inner.position.y + 26, isz, isz)
	if f.has("pair_images"):
		_pair(f, Rect2(inner.position.x + 5 * k, inner.position.y + 26, 62 * k, 62 * k),
			Rect2(inner.end.x - 5 * k - 45 * k, inner.position.y + 43, 45 * k, 45 * k), col)
	else:
		_image(f, irect, col)
	# Kurztitel und Stufen
	# Kurztitel: lange Namen erst etwas kleiner (bis 9), abgeschnitten wird nur, was dann noch nicht passt
	var tsz := 13.0
	var short := str(f["short"])
	while tsz > 9.0 and _font("Fredoka", 700, tsz).get_string_size(short, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(tsz)).x / s > inner.size.x - 8:
		tsz -= 0.5
	var ft := _font("Fredoka", 700, tsz)
	var title := _ellipsis(ft, short, inner.size.x - 8, tsz)
	_text_center(ft, title, inner.get_center().x, inner.position.y + 93 + (13.0 - tsz) * 0.5, tsz, TEXT)
	if f["new"]:
		_text_center(_font("Nunito", 800, 9, 0.04), "NEU IM TEAM", inner.get_center().x, inner.position.y + 109, 9, GREEN)
	elif f.has("pair_names"):
		# beide Namen ganz zeigen: lieber etwas kleiner als abgeschnitten
		var pn := L.upper(L.t(str(f["pair_names"])))
		var psz := 9.0
		while psz > 7.0 and _font("Nunito", 800, psz, 0.04).get_string_size(pn, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(psz)).x / s > inner.size.x - 8:
			psz -= 0.5
		_text_center(_font("Nunito", 800, psz, 0.04), pn, inner.get_center().x, inner.position.y + 109 + (9.0 - psz) * 0.5, psz, col)
	elif not f.get("once", false):
		_dots(f, Vector2(inner.get_center().x, inner.position.y + 115), true)
	if f["hero"] != "":
		_portrait(f["hero"], Rect2(inner.end.x - 31, inner.position.y + 24, 28, 28), 2.5)


func _draw_panel(c: Dictionary) -> void:
	_level_row = Rect2()
	var f := face(c)
	var cat: Array = CATS[f["cat"]]
	var col: Color = cat[1]
	_shadow(PANEL, 18, Color(0, 0, 0, 0.5), 12, Vector2(0, 10))
	_fill_round(PANEL, 18, _vgrad(Color("3a2c68"), Color("241a46")))
	_round_border(PANEL, 18, 2.5, GOLD)
	var o := PANEL.position + Vector2(2.5, 2.5)
	var inner_w := PANEL.size.x - 5.0
	# Motiv im Kästchen mit Leuchten
	var box := Rect2(o + Vector2(12, 14), Vector2(104, 104))
	_fill_round(box, 16, _rgrad(Color(col, 0.33), Color(col, 0.063)))
	if f.has("pair_images"):
		_pair(f, Rect2(box.position + Vector2(4, 10), Vector2(76, 76)), Rect2(box.end - Vector2(4 + 56, 6 + 56), Vector2(56, 56)), col)
	else:
		_image(f, Rect2(box.get_center() - Vector2(49, 49), Vector2(98, 98)), col)
	var pair: Array = f.get("pair_heroes", [])
	if pair.size() == 2:
		# beide Champions oben rechts am Motiv (38 Punkte), der zweite ganz außen, der erste davor (Mockup)
		_portrait(pair[1], Rect2(box.end.x + 6 - 38, box.position.y - 6, 38, 38), 2.5)
		_portrait(pair[0], Rect2(box.end.x - 24 - 38, box.position.y - 6, 38, 38), 2.5)
	var hero_name := ""
	if f["hero"] != "":
		hero_name = String(GameData.HEROES[f["hero"]]["name"])
		_portrait(f["hero"], Rect2(box.end.x + 6 - 43, box.position.y - 6, 43, 43), 2.5)
	# Kategorie-Plakette, daneben der Held
	var x := o.x + 128
	var bf := _font("Nunito", 800, 11, 0.04)
	var bwid := _symbol_label_width(cat[0], bf, 11) + 14
	var pill := Rect2(x, o.y + 14, bwid, 17)
	_fill_round(pill, 8.5, null, col)
	_label_with_symbol(cat[0], cat[2], pill.get_center(), 11, 0.04, INK, false)
	if hero_name != "":
		_text_left(_font("Nunito", 800, 12), hero_name, pill.end.x + 6, o.y + 14 + 0.5, 12, TEXT)
	elif f.has("pair_names"):
		_text_left(_font("Nunito", 800, 12), str(f["pair_names"]), pill.end.x + 6, o.y + 14 + 0.5, 12, TEXT)
	elif f["new"]:
		# Champion-Karte: Name des neuen Champions groß neben der Plakette
		var champ_name := String(GameData.HEROES[f["champ"]]["name"])
		_text_left(_font("Nunito", 800, 15), champ_name, pill.end.x + 6, o.y + 14 - 1.0, 15, TEXT)
	# Titel einzeilig (wird bei langen Namen kleiner), darunter Stufen und bei Heldenkarten die Champion-Zeile
	var tw := inner_w - 128 - 10
	var size_pt := 18.0 if f["cat"] == "symbiose" else 21.0
	while size_pt > 15 and _font("Fredoka", 700, size_pt).get_string_size(L.t(str(f["title"])), HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(size_pt)).x > tw * s:
		size_pt -= 0.5
	_text_left(_font("Fredoka", 700, size_pt), str(f["title"]), x, o.y + 36 + (21.0 - size_pt) * 0.5, size_pt, TEXT, 1.1)
	var row_y := o.y + 64.0
	if f["cat"] == "symbiose":
		# einmalige Karte: Plakette „EINMALIG“ statt Stufen
		var ef := _font("Nunito", 800, 11)
		var ew := ef.get_string_size(L.t("EINMALIG"), HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(11)).x / s + 16
		var er := Rect2(x, row_y, ew, 18)
		_round_border(er, 8, 1.5, col)
		_text_center(ef, "EINMALIG", er.get_center().x, row_y + 1.5, 11, col)
	elif f["new"]:
		# „NEU IM TEAM“ und die Stufe, mit der der Champion dazukommt
		var nf := _font("Nunito", 800, 11)
		var nw := nf.get_string_size(L.t("NEU IM TEAM"), HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(11)).x / s + 16
		var nr := Rect2(x, row_y, nw, 18)
		_round_border(nr, 8, 1.5, GREEN)
		_text_center(nf, "NEU IM TEAM", nr.get_center().x, row_y + 1.5, 11, GREEN)
		if not f.get("plaque", true):
			_effect_text(str(f["text"]), Rect2(o.x + 14, o.y + 128, inner_w - 28, 56))
			return   # Weltraumschlacht: die Heldenstufe zählt dort nicht
		# Heldenstufe als goldenes Schild wie bei der Heldenwahl und in der Sammlung
		var pl := Rect2(nr.end.x + 6, row_y - 4, 70, 26)
		var plaque := _load("res://ui/helden_v2/stufe_plakette.webp")
		if plaque:
			draw_texture_rect(plaque, _r(pl), false)
		var pf := _font("Fredoka", 700, 12.5)
		var lt := L.t("Stufe %d") % Save.hero_level(f["champ"])
		var fs := _fs(12.5)
		var lw := pf.get_string_size(lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pc := _p(pl.get_center())
		draw_string(pf, Vector2(pc.x - lw * 0.5, pc.y + (pf.get_ascent(fs) - pf.get_descent(fs)) * 0.5), lt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color8(74, 32, 0))
	elif not f.get("once", false):
		_level_row = Rect2(x - 5, row_y - 2.5, 0, 20)
		var dw := _dots(f, Vector2(x, row_y + 7.5), false)
		var sf := _font("Nunito", 800, 11)
		var sx := x + dw + 8
		var a := L.t("Stufe %d") % f["stars"]
		var b := "%d" % (int(f["stars"]) + 1) if f["meister"] != "" else L.t("%d von %d") % [int(f["stars"]) + 1, f["max"]]
		sx = _text_left(sf, a, sx, row_y, 11, TEXT_SIDE)
		_arrow(Vector2(sx + 3, row_y + 8.5), 9, TEXT_SIDE)
		sx = _text_left(sf, b, sx + 15, row_y, 11, TEXT_SIDE)
		_level_row.size.x = sx + 7 - _level_row.position.x
		if f["meister"] != "":
			# Plakette: goldener Rand, Stern und MEISTER in Gold
			var mw := _symbol_label_width("MEISTER", sf, 11) + 16
			var mr := Rect2(sx + 6, row_y - 0.5, mw, 18)
			_round_border(mr, 8, 1.5, GOLD)
			_label_with_symbol("MEISTER", "meister", mr.get_center(), 11, 0.0, GOLD, false)
	if hero_name != "":
		var cf := _font("Nunito", 800, 12, 0.04)
		var champ: Array = CATS["champion"]
		# Mit „Plätze 2/3“ rechts daneben reicht der Platz bei langen Namen nicht: dann nur die Krone vor dem Namen
		var word := str(champ[0])
		var room := PANEL.end.x - 2.5 - 10.0 - x
		if int(f["slots"]) >= 0:
			room -= 36.0 + _font("Nunito", 800, 11).get_string_size(L.t("Plätze %d/%d") % [int(f["slots"]), CardRules.SLOTS], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(11)).x / s
		if _symbol_label_width(word, cf, 12) + 6 + _font("Nunito", 800, 12).get_string_size(hero_name, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(12)).x / s > room:
			word = ""
		var w := _symbol_label_width(word, cf, 12)
		_label_with_symbol(word, champ[2], Vector2(x + w * 0.5, o.y + 88 + 8.5), 12, 0.04, champ[1], false)
		_text_left(_font("Nunito", 800, 12), hero_name, x + w + 6, o.y + 88, 12, TEXT)
		if int(f["slots"]) >= 0:
			# „Plätze 2/3“ mit drei Kästchen, rechtsbündig (Platzgrenze, CardRules „plaetze“)
			var pf := _font("Nunito", 800, 11)
			var right := PANEL.end.x - 2.5 - 10.0
			var bx := right - 3 * 10.0
			for k in 3:
				var br := Rect2(bx + k * 10.0 + 2.0, o.y + 88 + 4.5, 8, 8)
				if k < int(f["slots"]):
					_fill_round(br, 2, null, CATS["waffe"][1])
				else:
					_round_border(br, 2, 1.5, CATS["waffe"][1])
			var label := L.t("Plätze %d/%d") % [int(f["slots"]), CardRules.SLOTS]
			var lw := pf.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(11)).x / s
			_text_left(pf, label, bx - lw, o.y + 88 + 1.0, 11, TEXT_SIDE)
	# Wirkung, bei der Meisterfähigkeit darunter die Zusatzzeile in Gold
	_effect_text(str(f["text"]), Rect2(o.x + 14, o.y + 128, inner_w - 28, 56), str(f["meister"]))


func _draw_ok() -> void:
	var r := OK_RECT
	_fill_round(Rect2(r.position + Vector2(0, 5), r.size), 14, null, Color("23802a"))
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	g.colors = PackedColorArray([Color("b6ff8a"), Color("5fd83f"), Color("3fbf3a")])
	_fill_round(r, 14, _grad_tex(g, false))
	draw_line(_p(r.position + Vector2(10, 1.5)), _p(Vector2(r.end.x - 10, r.position.y + 1.5)), Color(1, 1, 1, 0.6), 2.0 * s, true)
	_text_center(_font("Fredoka", 700, 21), "NEHMEN", r.get_center().x, r.position.y + 10.5, 21, Color("0f3d12"))


# --- Bausteine ---------------------------------------------------------------------------------

## Motiv „contain“ ins Rechteck, sonst ein leuchtender Kreis mit Symbol
func _image(f: Dictionary, r: Rect2, col: Color) -> void:
	var path: String = f["image"]
	var t := _load(path)
	if t == null:
		_fallback_icon(f, r, col)
		return
	var ts := t.get_size()
	var k := minf(r.size.x / ts.x, r.size.y / ts.y)
	var sz := ts * k
	draw_texture_rect(t, _r(Rect2(r.get_center() - sz * 0.5, sz)), false)


## Zwei Motive einer Symbiose: das erste groß links oben, das zweite kleiner rechts unten davor
func _pair(f: Dictionary, a: Rect2, b: Rect2, col: Color) -> void:
	var imgs: Array = f["pair_images"]
	for i in 2:
		var g := f.duplicate()
		g["image"] = imgs[i] if ResourceLoader.exists(imgs[i]) else ""
		_image(g, a if i == 0 else b, col)


func _fallback_icon(f: Dictionary, r: Rect2, col: Color) -> void:
	var c := r.get_center()
	var rad := r.size.x * 0.42
	draw_circle(_p(c), rad * s, Color(col, 0.22), true, -1.0, true)
	draw_circle(_p(c), rad * 0.78 * s, Color(col, 0.4), true, -1.0, true)
	var em: String = f["emblem"]
	var font := _font("Fredoka", 700, 20)
	var ok := em != "" and em.length() <= 3
	for ch in em:
		ok = ok and font.has_char(ch.unicode_at(0))
	if ok and f["cat"] != "waffe" and f["cat"] != "super":
		var pt := rad * (0.9 if em.length() <= 2 else 0.7)
		_text_center(_font("Fredoka", 700, pt), em, c.x, c.y - pt * 0.62, pt, Color.WHITE)
	else:
		_symbol(CATS[f["cat"]][2], c, rad * 1.1, Color.WHITE)


## Rundes Porträt mit hellem Rand (rect = Außenmaß einschließlich Rand)
func _portrait(hero_id: String, r: Rect2, border: float) -> void:
	var c := r.get_center()
	var rad := r.size.x * 0.5
	draw_circle(_p(c + Vector2(0, 2)), (rad + 1.0) * s, Color(0, 0, 0, 0.3), true, -1.0, true)
	draw_circle(_p(c), rad * s, TEXT, true, -1.0, true)
	draw_circle(_p(c), (rad - border) * s, PORTRAIT_BG, true, -1.0, true)
	var t := _load("res://ui/avatars/%s.png" % hero_id)
	if t == null:
		return
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var ir := rad - border
	for k in 40:
		var a := TAU * k / 40.0
		var d := Vector2(cos(a), sin(a))
		pts.append(_p(c + d * ir))
		uvs.append(Vector2(0.5, 0.5) + d * 0.5)
	draw_polygon(pts, PackedColorArray([Color.WHITE]), uvs, t)


## Stufenpunkte: gelb = schon genommen, grün = diese Karte, grau = noch offen. Gibt die Breite zurück.
func _dots(f: Dictionary, at: Vector2, centered: bool) -> float:
	var n: int = f["max"]
	var w := n * 12.0 if not centered else n * 9.0 + (n - 1) * 3.0
	var x := at.x - w * 0.5 if centered else at.x
	for i in n:
		var col := GOLD if i < int(f["stars"]) else (GREEN if i == int(f["stars"]) else DOT_OFF)
		var dx := x + (i * 12.0 if centered else 1.5 + i * 12.0)
		if f.get("meister", "") != "" and i == int(f["stars"]):
			_fill_round(Rect2(dx - 1.5, at.y - 6.0, 12, 12), 4.5, null, GOLD)
		_fill_round(Rect2(dx, at.y - 4.5, 9, 9), 3, null, col)
	return w


func _effect_text(txt: String, box: Rect2, extra := "") -> void:
	txt = L.t(txt)
	var size_pt := 13.5
	var lines: Array = []
	var gold: Array = []
	while true:
		lines = _lines(_font("Nunito", 700, size_pt), txt, box.size.x, size_pt)
		gold = _lines(_font("Nunito", 700, size_pt), extra, box.size.x, size_pt) if extra != "" else []
		if (lines.size() + gold.size()) * size_pt * 1.35 <= box.size.y + 1.0 or size_pt <= 11.0:
			break
		size_pt -= 0.5
	var lh := size_pt * 1.35
	var y := box.position.y + (box.size.y - (lines.size() + gold.size()) * lh) * 0.5
	var font := _font("Nunito", 700, size_pt)
	for ln in lines:
		_text_left(font, ln, box.position.x, y, size_pt, TEXT, 1.35)
		y += lh
	for ln in gold:
		_text_left(font, ln, box.position.x, y, size_pt, GOLD, 1.35)
		y += lh


func _lines(font: Font, txt: String, width: float, size_pt: float) -> Array:
	txt = L.t(txt)
	var out: Array = []
	var line := ""
	for w in txt.split(" ", false):
		var test := w if line == "" else line + " " + w
		if line != "" and font.get_string_size(test, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(size_pt)).x > width * s:
			out.append(line)
			line = w
		else:
			line = test
	if line != "":
		out.append(line)
	return out


func _ellipsis(font: Font, txt: String, width: float, size_pt := 13.0) -> String:
	txt = L.t(txt)
	var fs := _fs(size_pt)
	if font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= width * s:
		return txt
	var t := txt
	while t.length() > 1 and font.get_string_size(t + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width * s:
		t = t.left(t.length() - 1)
	return t.strip_edges() + "…"


## Text, dessen Zeilenkasten (wie im Mockup, CSS „top“) bei top beginnt; gibt das rechte Ende zurück
func _text_left(font: Font, txt: String, x: float, top: float, size_pt: float, col: Color, lh := 0.0) -> float:
	txt = L.t(txt)
	var fs := _fs(size_pt)
	var asc := font.get_ascent(fs)
	var h := font.get_height(fs)
	var box := lh * size_pt * s if lh > 0.0 else h
	var base := _p(Vector2(x, top)).y + (box - h) * 0.5 + asc
	draw_string(font, Vector2(_p(Vector2(x, 0)).x, base), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	return x + font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / s


func _text_center(font: Font, txt: String, cx: float, top: float, size_pt: float, col: Color) -> void:
	txt = L.t(txt)
	var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(size_pt)).x / s
	_text_left(font, txt, cx - w * 0.5, top, size_pt, col)


## Breite von Symbol + Leerraum + Wort (Mockup-Punkte)
func _symbol_label_width(label: String, font: Font, size_pt: float) -> float:
	label = L.t(label)
	return size_pt * 0.95 + size_pt * 0.3 + font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(size_pt)).x / s


## Symbol und Wort, mittig um einen Punkt (senkrecht: Mitte der Schrift)
func _label_with_symbol(label: String, sym: String, center: Vector2, size_pt: float, spacing_em: float, col: Color, _left: bool) -> void:
	var font := _font("Nunito", 800, size_pt, spacing_em)
	var w := _symbol_label_width(label, font, size_pt)
	var x := center.x - w * 0.5
	_symbol(sym, Vector2(x + size_pt * 0.47, center.y), size_pt * 0.95, col)
	var fs := _fs(size_pt)
	_text_left(font, label, x + size_pt * 1.25, center.y - font.get_height(fs) / s * 0.5, size_pt, col)


## Symbole als Flächen: Blitz, Funkel-Stern, Stern, Krone, Schild
func _symbol(kind: String, c: Vector2, sz: float, col: Color) -> void:
	var pts: Array = []
	if kind == "meister":
		# gemaltes Meister-Abzeichen (Kartenmotive_v5, 02.12.2026); fehlt das Bild, bleibt der gezeichnete Stern
		var badge := _load(_first([KARTEN_DIR + "meister_abzeichen.webp"]))
		if badge != null:
			var bs := Vector2(sz, sz) * 1.5
			draw_texture_rect(badge, _r(Rect2(c - bs * 0.5, bs)), false)
			return
		kind = "star"
	match kind:
		"bolt":
			pts = [[0.12, -0.5], [-0.3, 0.06], [-0.02, 0.06], [-0.12, 0.5], [0.3, -0.08], [0.02, -0.08]]
		"spark":
			for k in 8:
				var a := -PI * 0.5 + k * PI / 4.0
				var rr := 0.5 if k % 2 == 0 else 0.15
				pts.append([cos(a) * rr, sin(a) * rr])
		"star":
			for k in 10:
				var a := -PI * 0.5 + k * PI / 5.0
				var rr := 0.52 if k % 2 == 0 else 0.22
				pts.append([cos(a) * rr, sin(a) * rr + 0.04])
		"crown":
			pts = [[-0.46, 0.34], [-0.46, -0.28], [-0.22, 0.02], [0.0, -0.4], [0.22, 0.02], [0.46, -0.28], [0.46, 0.34]]
		"shield":
			pts = [[-0.4, -0.42], [0.4, -0.42], [0.4, 0.02], [0.0, 0.5], [-0.4, 0.02]]
		"infinity":
			# liegende Acht als Linie (Lemniskate)
			var line := PackedVector2Array()
			for k in 41:
				var tt := TAU * k / 40.0
				var den := 1.0 + sin(tt) * sin(tt)
				line.append(_p(c + Vector2(0.5 * cos(tt) / den, 0.5 * sin(tt) * cos(tt) / den) * sz * 1.05))
			draw_polyline(line, col, maxf(1.0, sz * 0.16 * s), true)
			return
	var poly := PackedVector2Array()
	for p in pts:
		poly.append(_p(c + Vector2(p[0], p[1]) * sz))
	draw_colored_polygon(poly, col)
	draw_polyline(poly + PackedVector2Array([poly[0]]), col, 0.6 * s, true)


func _arrow(at: Vector2, w: float, col: Color) -> void:
	draw_line(_p(at), _p(at + Vector2(w - 3.5, 0)), col, 1.6 * s, true)
	draw_colored_polygon(PackedVector2Array([_p(at + Vector2(w, 0)), _p(at + Vector2(w - 4.5, -3.2)), _p(at + Vector2(w - 4.5, 3.2))]), col)


func _round_points(r: Rect2, rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	rad = minf(rad, minf(r.size.x, r.size.y) * 0.5)
	var corners := [[r.end.x - rad, r.position.y + rad, -PI * 0.5], [r.end.x - rad, r.end.y - rad, 0.0],
		[r.position.x + rad, r.end.y - rad, PI * 0.5], [r.position.x + rad, r.position.y + rad, PI]]
	for cr in corners:
		for k in 7:
			var a: float = cr[2] + k * PI / 12.0
			pts.append(Vector2(cr[0], cr[1]) + Vector2(cos(a), sin(a)) * rad)
	return pts


func _rect_points(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


func _screen_pts(pts: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(_p(p))
	return out


## Abgerundete Fläche, mit Verlauf (Textur) oder einfarbig
func _fill_round(r: Rect2, rad: float, tex: Texture2D, col := Color.WHITE) -> void:
	var pts := _round_points(r, rad)
	if tex == null:
		draw_colored_polygon(_screen_pts(pts), col)
		draw_polyline(_screen_pts(pts + PackedVector2Array([pts[0]])), col, 0.8, true)
		return
	var uvs := PackedVector2Array()
	for p in pts:
		uvs.append((p - r.position) / r.size)
	draw_polygon(_screen_pts(pts), PackedColorArray([Color.WHITE]), uvs, tex)


func _round_border(r: Rect2, rad: float, w: float, col: Color) -> void:
	var pts := _round_points(r.grow(-w * 0.5), rad - w * 0.5)
	draw_polyline(_screen_pts(pts + PackedVector2Array([pts[0]])), col, w * s, true)


func _shadow(r: Rect2, rad: float, col: Color, blur: float, offset: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, 0.0)
	sb.draw_center = false
	sb.set_corner_radius_all(roundi(rad * s))
	sb.shadow_color = col
	sb.shadow_size = roundi(blur * s)
	sb.shadow_offset = offset * s
	sb.anti_aliasing = true
	draw_style_box(sb, _r(r))


func _vgrad(a: Color, b: Color) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([a, b])
	return _grad_tex(g, false)


func _rgrad(a: Color, b: Color) -> Texture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.7])
	g.colors = PackedColorArray([a, b])
	return _grad_tex(g, true)


func _grad_tex(g: Gradient, radial: bool) -> Texture2D:
	var key := "g:%s:%s" % [str(g.colors), radial]
	if not _tex.has(key):
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 64
		t.height = 64
		if radial:
			t.fill = GradientTexture2D.FILL_RADIAL
			t.fill_from = Vector2(0.5, 0.5)
			t.fill_to = Vector2(1.0, 1.0)   # Radius bis zur Ecke wie CSS „circle“
		else:
			t.fill_from = Vector2(0.5, 0.0)
			t.fill_to = Vector2(0.5, 1.0)
		_tex[key] = t
	return _tex[key]


## Erstes Bild aus der Liste, das es gibt
static func _first(paths: Array) -> String:
	for p in paths:
		if str(p) != "" and ResourceLoader.exists(str(p)):
			return str(p)
	return ""


func _load(path: String) -> Texture2D:
	if path == "":
		return null
	if not _tex.has(path):
		_tex[path] = load(path) if ResourceLoader.exists(path) else null
	return _tex[path]


# --- Antippen ----------------------------------------------------------------------------------

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var p: Vector2 = (e.position - off) / s
	accept_event()
	if locked:
		return
	if _age < _deal_end() and shot_age < 0.0:
		# Antippen während des Aufblätterns: gleich alles zeigen, das Antippen zählt trotzdem
		_age = _deal_end()
	if only >= 0 and only < cards.size():
		_sel = only
		if OK_RECT.grow(4).has_point(p) or slot_rect(only).grow(3).has_point(p):
			picked.emit(cards[only])
		return
	if OK_RECT.grow(4).has_point(p) and _sel < cards.size():
		picked.emit(cards[_sel])
		return
	for i in cards.size():
		if slot_rect(i).grow(3).has_point(p):
			if i == _sel:
				picked.emit(cards[i])
			else:
				select(i)
			return
