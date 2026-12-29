class_name HeroLockBoard
extends MockScreen
## Fenster „Champion noch gesperrt“ nach dem freigegebenen Mockup „Helden · Meldung: Champion noch gesperrt“
## (Export ui_mock/helden_meldung, durchsichtig). Öffnet sich beim Antippen eines gesperrten Champions auf der
## Heldenseite und füllt sich für jeden Helden selbst: Name, Bildfeld in der Farbe des Helden mit der Figur,
## Rolle, Waffe, Stärke, Bedingung („Kommt mit Level …“), Beschreibung und FREISCHALTEN für Edelsteine.
## Dahinter liegt die Heldenseite weichgezeichnet und abgedunkelt (shaders/hintergrund_weich.gdshader).

## Held, den das Fenster zeigt (vor menu.open_board("Helden-Meldung.dc.html") setzen)
static var hero := "fritzi"

## Stärke je Waffenart, kurz wie im Mockup („Feuerkegel · setzt in Brand“)
const STRENGTH := {
	"revolver": "Sechs Schuss · der letzte fächert auf",
	"mg": "Dauerfeuer",
	"rocket": "Flächenschaden",
	"tesla": "Kettenblitz · trifft die Nachbarn",
	"cryo": "Friert ein · bremst",
	"shotgun": "Stark aus der Nähe",
	"sniper": "Durchschlägt mehrere Gegner",
	"flamer": "Feuerkegel · setzt in Brand",
	"beam": "Strahl durch die ganze Reihe",
	"drone": "Repariert den Schild",
	"cannon": "Stößt Gegner zurück",
	"gravity": "Zieht zusammen · bremst",
	"petal": "Drei Blätter · drei Gegner",
	"code": "Durchschlägt · hackt Gegner",
	"chain": "Trifft zwei · hält fest",
	"crossbow": "Springt von Gegner zu Gegner",
	"pistol": "Zwei Schüsse · Fadenkreuz fürs Team",
	"bark": "Druckwelle trifft alle im Kreis",
}
## Werte rechtsbündig in den Zeilen (rechter Innenrand) und Zeilenmitten (Mockup-Punkte)
const VALUE_RIGHT := 338.0
const ROW_Y := {"role": 423.5, "weapon": 465.5, "strength": 507.5}
const HINT := Rect2(40, 538, 310, 40)
const DESC := Rect2(53, 592, 284, 60)

var _layer: Layer
var _view: Control       # gemaltes Bild (PaintedHero), 3D nur ohne Bild
var _lock_tex: Texture2D
var _chip: ShardChip
var _bg_name := "violett"
var _bg_tex: Texture2D   # festhalten: Ein nur beim Zeichnen geladenes Bild ist beim Malen schon wieder weg (weißer Kasten)


func _init(m: MainMenu) -> void:
	super("helden_meldung", m, {"energy": "25/30", "gold": "4.674", "gems": "350"})


func _ready() -> void:
	super()
	_fill.visible = false
	# weichgezeichnete, abgedunkelte Heldenseite dahinter
	var back := ColorRect.new()
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/hintergrund_weich.gdshader")
	mat.set_shader_parameter("radius", 4.0 * s * 1.5)
	back.material = mat
	add_child(back)
	move_child(back, 0)
	var sammlung: Script = load("res://scripts/ui/screens/tab_sammlung.gd")
	_bg_name = str(sammlung.BG.get(hero, "violett"))
	_bg_tex = load("res://ui/helden_v2/portrait_hintergrund_%s.webp" % _bg_name)
	var l: Dictionary = _live_info.get("schloss", {})
	_lock_tex = load("res://ui_mock/helden_meldung/" + str(l["img"])) if str(l.get("img", "")) != "" else null
	_layer = Layer.new()
	_layer.board = self
	place_at(_layer, Rect2(0, 0, W, H))
	# Figur im Bildfeld: das gemalte Heldenbild von vorn, in Farbe und ganz
	var r := live_rect("bild").grow(-2.0)
	_view = PaintedHero.figure(hero, 0.9, 0.98)
	place_at(_view, r)
	live_image("schloss", true)
	bind()
	await get_tree().process_frame
	if is_instance_valid(_layer):
		_layer.queue_redraw()


func _data() -> Dictionary:
	return GameData.HEROES.get(hero, {})


func bind() -> void:
	var d := _data()
	if d.is_empty():
		return
	set_text("Fritzi", str(d["name"]))
	for t in ["Feuerwehrfrau", "Brandflinte", "Feuerkegel · setzt in Brand", "🔒 Kommt mit Level 5 · du bist auf Level 4",
			"Heizt der ersten Reihe richtig ein. Gewinne Level 5, dann ist Fritzi dabei – oder schalte Fritzi gleich frei."]:
		hide_text(t)
	for b in buttons():
		if str(b.info.get("href", "")) == "Artboard-seqx.dc.html" and str(b.info.get("label", "")) == "":
			b.modulate.a = 1.0 if Save.price_have(hero) >= int(MetaData.hero_price(hero)[1]) else 0.6
	set_text("150", str(MetaData.hero_gems(hero)))
	# Preis in Sternensplittern: Der Edelstein steckt im Knopfbild, deshalb kommt ein eigenes Preisschild darüber
	var shard := MetaData.is_shard_hero(hero)
	hide_text("150", shard)
	shift_text("150", 2.5 if MetaData.hero_gems(hero) >= 1000 else 0.0)   # vierstellig: Abstand zum Edelstein
	shift_text("FREISCHALTEN", -9.5 if shard else 0.0)
	for b in buttons():
		if str(b.info.get("href", "")) == "Artboard-seqx.dc.html" and str(b.info.get("label", "")) == "":
			if shard and _chip == null:
				b.texture = ShardChip.plain(b.texture)
				b.queue_redraw()
				_chip = ShardChip.new()
				_chip.board = self
				_chip.button = b
				_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.add_child(_chip)
			if _chip:
				_chip.visible = shard
				_chip.queue_redraw()
	if is_instance_valid(_layer):
		_layer.queue_redraw()


func handle(b: Dictionary) -> bool:
	var href := str(b.get("href", ""))
	var label := str(b.get("label", ""))
	if href == "Artboard-seqx.dc.html":
		if label == "Schließen":
			menu.close_board(self)
		else:
			_unlock()
		return true
	if TAB_OF.has(href):
		menu.close_board(self)
		menu.show_tab(TAB_OF[href])
		return true
	return false


func _unlock() -> void:
	var d := _data()
	var name := str(d.get("name", hero))
	var price := int(MetaData.hero_price(hero)[1])
	if Save.price_have(hero) < price:
		menu.toast(L.f("Dafür fehlen noch %s %s", [MetaData.dots(price - Save.price_have(hero)), MetaData.price_word(hero)]))
		return
	if Save.unlock_now(hero):
		menu.close_board(self)
		menu.reward_success([{"type": "hero", "hero": hero, "amount": 1, "label": L.f("%s ist jetzt im Team!", name)}], "Neuer Held")


## Preisschild für Sternensplitter auf dem Knopf FREISCHALTEN: deckt das Edelstein-Schild des Knopfbilds mit dem
## Knopfverlauf ab und zeichnet ein breiteres Schild mit Sternensplitter und Preis. Hängt am Knopf und drückt sich mit ein.
class ShardChip:
	extends Control
	const SHARD := preload("res://ui/ueberleben/sternensplitter.webp")
	## Lage im Knopfbild (Bildpunkte, dreifache Größe): Edelstein-Schild und ein glatter Streifen links davon
	const OLD := Rect2i(596, 76, 182, 88)
	const CLEAN_X := 570
	## neues Schild und Inhalt (Mockup-Punkte)
	const CHIP := Rect2(238.5, 660.0, 76.0, 23.7)
	var board: HeroLockBoard
	var button: MockView.MockButton

	## Knopfbild ohne Edelstein-Schild: Der Knopf ist waagerecht gleichmäßig, also füllt eine glatte Spalte die Stelle.
	static func plain(tex: Texture2D) -> Texture2D:
		if tex == null:
			return tex
		var img := tex.get_image()
		if img == null or img.get_width() < OLD.end.x or img.get_height() < OLD.end.y:
			return tex
		if img.is_compressed():
			img.decompress()
		var col := img.get_region(Rect2i(CLEAN_X, OLD.position.y, 1, OLD.size.y))
		for x in range(OLD.position.x, OLD.end.x):
			img.blit_rect(col, Rect2i(0, 0, 1, OLD.size.y), Vector2i(x, OLD.position.y))
		return ImageTexture.create_from_image(img)

	func _draw() -> void:
		var b := board
		var s := b.s
		var hit: Array = button.info["rect"]
		var origin := -Vector2(hit[0], hit[1])
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.45, 0.28, 0.0, 0.2)
		sb.set_corner_radius_all(roundi(CHIP.size.y * 0.5 * s))
		draw_style_box(sb, Rect2((origin + CHIP.position) * s, CHIP.size * s))
		var txt := MetaData.dots(MetaData.hero_shards(HeroLockBoard.hero))
		var tw := b.text_width(txt, "Fredoka", 700, 16.0)
		var icon := 19.0
		var x0 := CHIP.get_center().x - (icon + 3.0 + tw) * 0.5
		var cy := CHIP.get_center().y
		draw_texture_rect(SHARD, Rect2((origin + Vector2(x0, cy - icon * 0.5)) * s, Vector2(icon, icon) * s), false)
		b.label(self, txt, origin + Vector2(x0 + icon + 3.0, cy), "Fredoka", 700, 16.0, Color("#4a2000"), -1)


## Was sich je Held ändert: Bildfeld, Werte, Bedingung, Beschreibung
class Layer:
	extends Control
	var board: HeroLockBoard

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var b := board
		var s := b.s
		var d := b._data()
		if d.is_empty():
			return
		# Bildfeld: Hintergrund in der Farbe des Helden, heller Rand
		var box := b.live_rect("bild")
		if b._bg_tex:
			draw_texture_rect(b._bg_tex, Rect2(box.position * s, box.size * s), false)
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.border_color = Color(1, 1, 1, 0.35)
		sb.set_border_width_all(maxi(1, roundi(2 * s)))
		sb.set_corner_radius_all(roundi(18 * s))
		draw_style_box(sb, Rect2(box.position * s, box.size * s))
		# Rolle, Waffe, Stärke rechtsbündig
		var light: Color = (d.get("color", Color(1.0, 0.69, 0.44)) as Color).lerp(Color.WHITE, 0.35)
		_value(str(d["role"]), ROW_Y["role"], "Fredoka", 700, 15.0, Color("#fff7ea"))
		_value(str(d["weapon"]), ROW_Y["weapon"], "Fredoka", 700, 15.0, Color("#fff7ea"))
		_value(str(STRENGTH.get(str(d.get("family", "")), "")), ROW_Y["strength"], "Fredoka", 700, 12.0, light)
		# Bedingung mit Schloss
		var need := int(MetaData.HERO_UNLOCK.get(b.hero, 0))
		var premium := MetaData.is_premium(b.hero)
		var hint := L.f("%s · nur mit Edelsteinen", MetaData.premium_word(b.hero)) if premium else L.t("Kommt mit Level %d · du bist auf Level %d") % [need, Save.max_level()]
		var mode := MetaData.is_mode_hero(b.hero)
		if mode:
			var pr := Save.mode_progress(b.hero)
			hint = L.f("%s · %d/%d", [MetaData.HERO_MODE_UNLOCK[b.hero]["hint"], mini(int(pr[0]), int(pr[1])), int(pr[1])])
			if str(MetaData.HERO_MODE_UNLOCK[b.hero]["kind"]) == "trophies":
				hint = L.f("%s · %d/%d Pokale", [MetaData.HERO_MODE_UNLOCK[b.hero]["hint"], mini(int(pr[0]), int(pr[1])), int(pr[1])])
		var shard := MetaData.is_shard_hero(b.hero)
		if shard:
			hint = L.f("Sternensplitter · %s/%s", [MetaData.dots(mini(Save.survival_shards(), MetaData.hero_shards(b.hero))), MetaData.dots(MetaData.hero_shards(b.hero))])
		var fs := 12.0
		var tw := b.text_width(hint, "Nunito", 800, fs)
		var icon := 16.0
		var x0 := HINT.get_center().x - (icon + 6.0 + tw) * 0.5
		var cy := HINT.get_center().y
		if b._lock_tex:
			draw_texture_rect(b._lock_tex, Rect2(Vector2(x0, cy - icon * 0.5) * s, Vector2(icon, icon) * s), false)
		b.label(self, hint, Vector2(x0 + icon + 6.0, cy), "Nunito", 800, fs, Color("#ffe27a"), -1)
		# Beschreibung, umbrochen und mittig
		var text := L.f("%s Gewinne Level %d, dann ist %s dabei – oder schalte %s gleich frei.", [d["blurb"], need, d["name"], d["name"]])
		if mode:
			text = L.f("%s %s, dann ist %s dabei – oder schalte %s gleich frei.", [d["blurb"], MetaData.hero_unlock_sentence(b.hero), d["name"], d["name"]])
		if shard:
			text = L.f("%s Sammle im Modus Überleben %s Sternensplitter, dann holst du %s ins Team.", [d["blurb"], MetaData.dots(MetaData.hero_shards(b.hero)), d["name"]])
		if premium:
			text = L.f("%s %s kämpft nur mit, wenn du %s mit Edelsteinen ins Team holst.", [d["blurb"], d["name"], "sie" if bool(d.get("heldin", false)) else "ihn"])
		# höchstens zwei Zeilen (sonst reicht der Text an den Knopf): bei langen Namen etwas kleiner
		var size_pt := 12.0
		var lines := b.wrap(text, "Nunito", 700, size_pt, DESC.size.x)
		while lines.size() > 2 and size_pt > 10.5:
			size_pt -= 0.5
			lines = b.wrap(text, "Nunito", 700, size_pt, DESC.size.x + 12.0)
		var lh := size_pt * 1.4 if lines.size() <= 2 else 14.0
		for k in lines.size():
			b.label(self, lines[k], Vector2(DESC.get_center().x, DESC.position.y + lh * 0.5 + lh * k), "Nunito", 700, size_pt, Color("#cfc8f0"), 0)

	func _value(txt: String, y: float, family: String, weight: int, size_pt: float, col: Color) -> void:
		var b := board
		var fs := size_pt
		while fs > 9.0 and b.text_width(txt, family, weight, fs) > 190.0:
			fs -= 0.5
		b.label(self, txt, Vector2(VALUE_RIGHT, y), family, weight, fs, col, 1)


# --- Text-Hilfen (Mockup-Punkte) -----------------------------------------------------------

func text_width(txt: String, family: String, weight: int, size_pt: float) -> float:
	txt = L.t(txt)
	var fs := maxi(1, roundi(size_pt * s))
	return MockFonts.font(family, weight).get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / s


## Text mit Ankerpunkt p (Mockup-Punkte): align −1 links, 0 Mitte, 1 rechts; y = Mitte der Zeile
func label(ci: CanvasItem, txt: String, p: Vector2, family: String, weight: int, size_pt: float, col: Color, align := 0) -> void:
	txt = L.t(txt)
	var fs := maxi(1, roundi(size_pt * s))
	var font := MockFonts.font(family, weight)
	var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := p.x * s - (tw * 0.5 if align == 0 else (tw if align > 0 else 0.0))
	var base := p.y * s + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
	ci.draw_string(font, Vector2(x, base), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func wrap(txt: String, family: String, weight: int, size_pt: float, width: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for w in L.t(txt).split(" ", false):
		var test := w if line == "" else line + " " + w
		if line != "" and text_width(test, family, weight, size_pt) > width:
			out.append(line)
			line = w
		else:
			line = test
	if line != "":
		out.append(line)
	return out
