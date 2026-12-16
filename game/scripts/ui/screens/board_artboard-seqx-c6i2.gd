class_name HeroBoard
extends MockScreen
## Fenster „Held aufleveln“ (Mockups „Held aufleveln · <Held>“, ui_mock/held): der Held als echte
## 3D-Figur auf dem Podest, Name, Typ und Superfähigkeit, Stufe mit Kartenbalken, Werte
## Schaden/Nachladen/Magazin mit Vorschau auf die nächste Stufe und der Aufleveln-Knopf mit
## echtem Goldpreis (Save.level_hero). Pfeile blättern durch die freigeschalteten Helden, das X
## schließt. Die drei Fähigkeiten-Karten (Superfähigkeit und zwei Kampfkarten) öffnen das
## Fähigkeiten-Fenster. Jede Fähigkeit hat eine Stufe (bis 5 oder bis 8, MetaData.skill_max): Die Karte zeigt
## „3/8“ und den Goldpreis der nächsten Stufe, das Fenster die Stufe als Kästchen, die Stärke jetzt und danach
## und „Verbessern“ (Save.level_skill). Gesperrt bis zur nötigen Heldenstufe, ausgebaut „Höchste Stufe“.
##
## Je Held gibt es einen Zustand im Export (Symbole auf den Karten, Talent); gemeinsame Bilder
## liegen nur einmal vor. Zahlen und Balken zeichnet das Spiel selbst.

## Mit welchem Helden das Fenster aufgeht und in welcher Reihenfolge die Pfeile blättern
## (setzt die Heldenübersicht vor dem Öffnen).
static var start_hero := "dusty"
static var hero_order: Array[String] = []

const NAV := {"Shop": "shop", "Helden": "sammlung", "Kampf": "kampf", "Upgrades": "upgrades", "Basis": "basis"}
const SKILLS := ["supe", "kett", "luft"]
## Was mit der Fähigkeitsstufe wächst (Hinweis im Fähigkeiten-Fenster), je Waffenfamilie [Kampfkarte 1, Kampfkarte 2]
const SKILL_GROW := {
	"revolver": ["Mehr Schaden für die Fächerkugeln", "Längeres schnelles Feuer"],
	"mg": ["Mehr Schaden für die Explosion", "Stärkere erste Schüsse"],
	"rocket": ["Mehr Schaden für die Splitter", "Größere Gegner fliegen weiter zurück"],
	"tesla": ["Mehr Schaden für die Sprünge", "Mehr Schaden gegen Bosse"],
	"cryo": ["Gegner werden langsamer (höchstens 60 %)", "Mehr Schaden für die Splitter"],
	"shotgun": ["Der Haken zieht weiter zurück", "Mehr Schaden am Rand"],
	"sniper": ["Mehr Schaden beim Durchschlagen", "Öfter Volltreffer gegen Bosse"],
	"flamer": ["Die Feuerspur brennt länger", "Mehr Schaden für die Welle"],
	"beam": ["Gegner nehmen mehr Schaden", "Mehr Schaden für die Nachbarreihen"],
	"drone": ["Pip repariert schneller", "Größere Schildstücke"],
	"cannon": ["Weniger Schaden an der Mauer (höchstens 35 %)", "Der zweite Stoß wirft weiter"],
	"gravity": ["Stärkerer Sog", "Gegner werden langsamer (höchstens 50 %)"],
	"petal": ["Gegner werden langsamer", "Mehr Schaden im Goldstaub"],
	"code": ["Gehackte Gegner laufen länger rückwärts", "Mehr Schaden für die Kopie"],
	"chain": ["Der Gegner steht länger still", "Mehr Schaden je Hieb"],
	"crossbow": ["Mehr Schaden je Sprung", "Mehr Schaden für den zweiten Splitter"],
	"pistol": ["Der Gegner steht länger still", "Gegner verlieren mehr Panzerung (höchstens 100 %)"],
	"bark": ["Jedes Bellen kommt noch schneller (höchstens 20 %)", "Gegner schrecken weiter zurück (höchstens 1,5 Felder)"],
}
const GOLD_TEXT := "rgb(255, 211, 77)"
const PANEL := Color(74 / 255.0, 69 / 255.0, 114 / 255.0)
## Superfähigkeit: Text vor, hervorgehoben, nach; Hinweis auf den 3. Stern (aus dem Mockup)
const ULT_TEXT := {
	"dusty": ["Dreifach schnelles Feuer, jeder Schuss fächert auf ", "2", " weitere Gegner. Kein Nachladen.", "Mit dem 3. Stern fächert jeder Schuss auf 3 Gegner"],
	"iska": ["Feuert ", "3x", " so schnell mit hellen Kugeln, ganz ohne Nachladen.", "Mit dem 3. Stern hält das Dauerfeuer 2 Sekunden länger"],
	"brocken": ["Feuert sofort einen Schwarm aus ", "8", " Raketen auf die Gegner.", "Mit dem 3. Stern fliegen 12 Raketen"],
	"kalle": ["Friert alle Gegner ", "4 Sekunden", " fast ganz ein und macht Frostschaden.", "Mit dem 3. Stern hält das Eis 6 Sekunden"],
	"fritzi": ["Flammen erfassen alle Gegner in Reichweite und brennen ", "6 Sekunden", " lang.", "Mit dem 3. Stern brennen die Flammen doppelt so heiß"],
	"volta": ["Ein gewaltiger Blitz trifft ", "alle", " Gegner auf dem Feld gleichzeitig.", "Mit dem 3. Stern schlägt der Blitz zweimal ein"],
	"margot": ["Drei mächtige Schrotsalven treffen ", "alle", " Gegner vorne auf der Bahn.", "Mit dem 3. Stern feuert Margot vier Salven"],
	"lynx": ["Durchschlagende Volltreffer auf die ", "3", " stärksten Gegner.", "Mit dem 3. Stern trifft Lynx 5 Ziele"],
	"fuenkchen": ["Jeder Atemzug trifft ", "drei", " Reihen auf einmal.", "Mit dem 3. Stern hält der Schweif 2 Sekunden länger"],
	"pip": ["Repariert die Mauer und stellt einen ", "Turm", " auf, der mitschießt.", "Mit dem 3. Stern bleibt der Turm doppelt so lange"],
	"rollo": ["Schleudert ", "alle", " Gegner vor der Mauer weit zurück.", "Mit dem 3. Stern rollt die Walze zweimal"],
	"nova": ["Zieht ", "alle", " Gegner zu einem Punkt und bremst sie stark.", "Mit dem 3. Stern hält das Loch 2 Sekunden länger"],
	"lilli": ["Ein Wirbel aus Blütenblättern fegt ", "6 Sekunden", " über das Feld, trifft alle Gegner und bremst sie.", "Mit dem 3. Stern fegt der Sturm 8 Sekunden"],
	"nerd": ["Grüner Code-Regen fällt ", "5 Sekunden", " über das ganze Feld: alle Gegner nehmen Schaden und laufen 40 % langsamer.", "Mit dem 3. Stern regnet es 7 Sekunden"],
	"biker": ["Die Kette glüht ", "6 Sekunden", " lang: dreifach schnelle Hiebe, jeder Getroffene fliegt zurück.", "Mit dem 3. Stern glüht sie 8 Sekunden"],
	"jaspa": ["Ihr größter Splitter fliegt in die Gegner, zerspringt und schickt ", "8 Splitter", " los, die dreimal weiterspringen.", "Mit dem 3. Stern springen 12 Splitter los"],
	"agent": ["Ein Laser aus seiner Uhr fährt ", "dreimal", " quer über die ganze Brücke. Jeder Durchgang trifft alle Gegner wie ein Volltreffer und setzt das Fadenkreuz.", "Mit dem 3. Stern hält das Fadenkreuz danach 8 Sekunden"],
	"bello": ["Bello rastet aus: ", "6 Sekunden", " lang hüpft er aufgeregt herum und kläfft etwa viermal so schnell.", "Mit dem 3. Stern rastet er 8 Sekunden aus"],
}
## Zwei Kampfkarten je Held: Name, Text vor, hervorgehoben, nach (aus dem Mockup)
const CARDS := {
	"dusty": [["Fächerschuss", "Jeder ", "4.", " Schuss teilt sich in drei Kugeln."], ["Schnellzieher", "In den ersten 5 Sekunden jeder Welle feuert Dusty ", "2x", " so schnell."]],
	"iska": [["Leuchtspur", "Jede ", "10.", " Kugel explodiert und trifft Gegner daneben."], ["Doppelmagazin", "Nach dem Nachladen sind die ersten 8 Schüsse ", "+30 %", " stärker."]],
	"brocken": [["Splitterregen", "Nach jedem Raketentreffer fliegen ", "3", " Splitter in die Menge."], ["Schwerer Treffer", "Raketen werfen große Gegner ", "1 Feld", " zurück."]],
	"kalle": [["Frostmantel", "Getroffene Gegner sind ", "30 %", " langsamer."], ["Eissplitter", "Gefrorene Gegner zerspringen und treffen ", "2", " Nachbarn."]],
	"fritzi": [["Brandspur", "Brennende Gegner hinterlassen ", "3 Sekunden", " lang eine Feuerspur."], ["Hitzewelle", "Alle ", "10 Sekunden", " rollt eine Flammenwelle über die ganze Bahn."]],
	"volta": [["Kettenblitz", "Jeder Blitz springt auf ", "3", " weitere Gegner."], ["Überspannung", "Gegen Bosse ", "+40 %", " Blitzschaden."]],
	"margot": [["Enterhaken", "Jeder ", "6.", " Schuss zieht den vordersten Gegner 2 Felder zurück."], ["Schrotregen", "Die Breitseite trifft auch die Gegner am Rand mit ", "50 %", " Schaden."]],
	"lynx": [["Durchschuss", "Jeder Schuss durchschlägt bis zu ", "2", " Gegner."], ["Zielfernrohr", "Gegen Bosse ", "+25 %", " kritische Treffer."]],
	# Alle zwölf: im Kampf umgesetzt (Hero.SKILLS), Werte der Stufe 1
	"fuenkchen": [["Sternenstaub", "Getroffene Gegner nehmen 3 Sekunden lang ", "+20 %", " Schaden."], ["Kometenschweif", "Jeder ", "4.", " Atemzug trifft auch die Nachbarreihen."]],
	"pip": [["Notreparatur", "Unter 30 % Schild repariert Pip ", "doppelt", " so schnell."], ["Ersatzteile", "Jeder ", "8.", " besiegte Gegner lässt ein Schildstück fallen."]],
	"rollo": [["Panzerplatte", "Die Mauer nimmt ", "10 %", " weniger Schaden."], ["Doppelwumms", "Jeder ", "4.", " Schuss stößt zweimal zurück."]],
	"nova": [["Mini-Loch", "Getroffene Gegner werden kurz ", "zusammengezogen", "."], ["Zeitdehnung", "Gegner im Schwerkraftfeld sind ", "20 %", " langsamer."]],
	"lilli": [["Goldstaub", "Wo ein Blatt zerplatzt, bleibt Goldstaub liegen: Gegner darin sind ", "25 %", " langsamer."], ["Doppelblüte", "Blätter treffen Gegner im Goldstaub doppelt: ", "+50 %", " Schaden."]],
	"nerd": [["Hack", "Jeder ", "6.", " Treffer hackt den Gegner: Er läuft 2 Sekunden rückwärts."], ["Copy & Paste", "Jeder ", "5.", " Schuss wird kopiert und trifft den nächsten Gegner."]],
	"biker": [["Festgezurrt", "Jeder 3. Hieb wickelt die Kette um den Gegner: Er steht ", "1,5 Sekunden", " still."], ["Schwungmasse", "Jeder weitere Hieb auf denselben Gegner ", "+10 %", " Schaden."]],
	"jaspa": [["Scharfe Kanten", "Mit jedem Sprung wird der Splitter schärfer: ", "+10 %", " Schaden je Sprung."], ["Zwillingsstern", "Jeder ", "5.", " Schuss sind zwei Splitter auf einmal."]],
	"agent": [["Agentenuhr", "Beim Nachladen schießt die Uhr einen Betäubungspfeil: Der vorderste Gegner steht ", "1 Sekunde", " still."], ["Schwachstelle", "Gegner im Fadenkreuz verlieren ", "50 %", " ihrer Panzerung, für alle Helden."]],
	"bello": [["Kläffer", "Jedes Bellen kommt ", "8 %", " schneller als das davor, bis Bello Luft holt."], ["Wachhund", "Gegner nah an der Mauer schrecken vom Bellen ", "0,5 Felder", " zurück. Bosse bleiben stehen."]],
}
const TEXT_SHADOW := "rgb(29, 107, 42) 0px 2px 0px"
## Fähigkeiten-Fenster und Symbolfeld darüber (Mockup-Punkte)
const DIALOG := Rect2(26, 262, 338, 330)
const DIALOG_ICON := Rect2(135, 214, 120, 120)
## Bildausschnitt der 3D-Figur: quadratisch, Füße kurz über der Unterkante des Mockup-Bilds
const VIEW_SIZE := 300.0

var hero := ""
var _info: InfoLayer
var _max: MaxLevelButton
## Knopf „MAX LEVELN“ rechts neben dem Aufleveln (Wunsch 15.12.2026): nur, wenn mindestens zwei Stufen gehen.
## Dann wird der grüne Knopf schmaler (Mockup-Punkte); sonst bleibt alles wie im Mockup.
const LEVEL_FULL := Rect2(76, 706, 300, 46)
const LEVEL_SPLIT := Rect2(76, 706, 158, 46)
const MAX_RECT := Rect2(240, 706, 136, 46)
## Ränder des Knopfbilds (Schatten und Rundung), die beim Schmalermachen nicht gestaucht werden
const LEVEL_CAP := 38.0
var _split := false
var _view3d: HeroView3D
## Gemaltes Porträt (ChatGPT, Vorlage_Raw/Champion_Portraets_v1 und _v2) statt der 3D-Figur, wo es eines gibt:
## ui/portraits/<id>.webp, schon auf das Motiv zugeschnitten. Unterkante auf der Standlinie (Podest).
const PORTRAIT_BOX := Vector2(262, 300)   # Breite: breite Motive (Rollo, Kalle) bleiben zwischen den Fähigkeitskarten
## Höhe relativ zur Box, Abstand über der Standlinie und Versatz: gemeinsam mit den anderen Menüs (PaintedHero.FIT).
## Kalle hält die Waffe weit links: etwas kleiner und nach rechts, damit sie nicht unter der linken Fähigkeitskarte liegt.
const PORTRAIT_FIT := PaintedHero.FIT
var _portrait: TextureRect
var _portrait_id := ""
var _feet := 0.0
var _skill_view: MockView
var _skill_layer: Control
var _skill := ""
var _level_view: MockView
var _tex := {}


func _init(m: MainMenu) -> void:
	super("held", m, {"stars": "2", "gold": "4.974", "gems": "65"})
	hero = start_hero if GameData.HEROES.has(start_hero) else "dusty"
	state = hero if MockView.layout_of("held").get("states", {}).has(hero) else "dusty"


func _ready() -> void:
	super()
	var hr := live_rect("hero")
	var feet := hr.end.y   # Unterkante des Heldenbilds im Mockup (Größe/Lage je Held: HeroView3D.POSES)
	_feet = feet
	_view3d = HeroView3D.make(hero)
	place_at(_view3d, Rect2(W * 0.5 - VIEW_SIZE * 0.5, feet - _view3d.feet * VIEW_SIZE, VIEW_SIZE, VIEW_SIZE))
	_portrait = TextureRect.new()
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_SCALE
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_portrait_id = "_frei_%d" % _placed.size()
	place_at(_portrait, Rect2(0, 0, 1, 1))
	_show_portrait(hero)
	_info = InfoLayer.new()
	_info.board = self
	place_at(_info, Rect2(0, 0, W, H))
	_set_hero(hero)
	await get_tree().process_frame
	_info.queue_redraw()
	for b in buttons():
		b.queue_redraw()


## Pulsierender Hinweis auf verbesserbare Fähigkeiten: die Karten jedes Bild neu zeichnen, solange einer da ist
func _process(delta: float) -> void:
	super(delta)
	if not Save.any_skill_ready(hero):
		return
	for b in buttons():
		if str(b.info.get("on", "")).begins_with("pick_"):
			b.queue_redraw()
			for c in b.get_children():
				(c as CanvasItem).queue_redraw()


func _order() -> Array[String]:
	var out: Array[String] = []
	for id in hero_order:
		if Save.hero_unlocked(id):
			out.append(id)
	if out.is_empty():
		out = Save.unlocked_heroes()
	if not out.has(hero):
		out.append(hero)
	return out


func _set_hero(id: String) -> void:
	hero = id
	_overrides.clear()
	_hidden.clear()
	# Helden ohne eigenen Zustand im Mockup (neue Champions) zeigen die Vorlage von Dusty Jo
	show_state(id if MockView.layout_of("held").get("states", {}).has(id) else "dusty")
	if _view3d and _view3d.hero_id != id:
		_view3d.set_hero(id)
	_show_portrait(id)
	_decorate()
	refresh()


## Porträt zeigen, wenn es für den Helden eines gibt (sonst die 3D-Figur)
func _show_portrait(id: String) -> void:
	if _portrait == null:
		return
	var path := "res://ui/portraits/%s.webp" % id
	var has := ResourceLoader.exists(path)
	_portrait.visible = has
	if _view3d:
		_view3d.visible = not has
	if not has:
		return
	var tex: Texture2D = load(path)
	_portrait.texture = tex
	var fit: Array = PORTRAIT_FIT.get(id, [1.0, 0.0])
	var h := PORTRAIT_BOX.y * float(fit[0])
	var w := h * float(tex.get_width()) / float(tex.get_height())
	if w > PORTRAIT_BOX.x:
		h *= PORTRAIT_BOX.x / w
		w = PORTRAIT_BOX.x
	var dx := float(fit[2]) if fit.size() > 2 else 0.0
	var r := Rect2(W * 0.5 - w * 0.5 + dx, _feet - PORTRAIT_BOX.y * float(fit[1]) - h, w, h)
	_live[_portrait_id] = r
	_portrait.position = to_screen(r.position)
	_portrait.size = r.size * s


## Text im aktuellen Zustand über eine Bedingung finden (Nummer, -1 wenn keiner passt)
func _text_where(d: Dictionary, f: Callable) -> int:
	for t in d.get("texts", []):
		if f.call(t):
			return int(t["i"])
	return -1


func _btn(on: String) -> MockButton:
	for b in buttons():
		if str(b.info.get("on", "")) == on:
			return b
	return null


func bind() -> void:
	if _info == null:
		return
	var d: Dictionary = GameData.HEROES[hero]
	var lvl := Save.hero_level(hero)
	set_text(_text_where(data, func(t: Dictionary) -> bool: return float(t["size"]) == 26.0), String(d["name"]).to_upper())
	var typ := GameData.hero_type_name(hero)
	set_text(_text_where(data, func(t: Dictionary) -> bool: return str(t["text"]).contains("Superfähigkeit")),
		L.t("%s · Superfähigkeit „%s“") % [typ, _ult_name(hero)])
	set_text(_text_where(data, func(t: Dictionary) -> bool: return str(t["text"]).begins_with("STUFE ")), L.t("STUFE %d") % lvl)
	# Silberne Sterne (Währung für Fähigkeiten) gibt es im Spiel noch nicht
	set_text(_text_where(data, func(t: Dictionary) -> bool: return int(t["i"]) == 0), "0")
	# Preise unter den Fähigkeitenkarten zeichnet das Spiel selbst (Gold der nächsten Stufe)
	for t in data.get("texts", []):
		if int(t.get("button", -1)) in [0, 1, 2] and float(t["size"]) == 14.0:
			hide_text(int(t["i"]))
	var up := _btn("levelUp")
	if up:
		for t in up.texts():
			hide_text(int(t["i"]))
		up.modulate = Color.WHITE if Save.can_level_hero(hero) or lvl >= MetaData.HERO_MAX_LEVEL else Color(0.82, 0.82, 0.88)
	if _max:
		var plan := Save.hero_max_plan(hero)
		_max.set_plan(plan)
		_set_split(lvl < MetaData.HERO_MAX_LEVEL and int(plan["levels"]) >= 2)
	var order := _order()
	for on in ["prev", "next"]:
		var b := _btn(on)
		if b:
			b.modulate.a = 1.0 if order.size() > 1 else 0.35
	_info.queue_redraw()
	for b in buttons():
		b.queue_redraw()
		for c in b.get_children():
			(c as CanvasItem).queue_redraw()


func _ult_name(id: String) -> String:
	var fam := String(GameData.HEROES[id].get("family", ""))
	return String(Hero.ULTS.get(fam, ["Superfähigkeit"])[0])


## Zeichnungen auf Knöpfen (wandern beim Antippen mit): Symbole der Fähigkeiten, Aufleveln
func _decorate() -> void:
	# „MAX LEVELN“ rechts neben dem Aufleveln (Wunsch 15.12.2026)
	_max = MaxLevelButton.new()
	_max.big = true
	_max.visible = false
	_max.tapped.connect(_level_max)
	place_at(_max, MAX_RECT, true)
	var up := _btn("levelUp")
	if up:
		up.info = up.info.duplicate()   # Lage wird je nach Plan geändert, das Mockup selbst bleibt unberührt
		up.draw_body = _draw_level_body
	for b in buttons():
		var on := str(b.info.get("on", ""))
		if on.begins_with("pick_") or on == "levelUp":
			var deco := ButtonDeco.new()
			deco.board = self
			deco.btn = b
			b.add_child(deco)


func _tex_of(file: String) -> Texture2D:
	if file == "":
		return null
	if not _tex.has(file):
		_tex[file] = load("res://ui_mock/held/" + file)
	return _tex[file]


## Symbol einer Fähigkeit (aus dem Fähigkeiten-Fenster des Mockups): [Bild, Rahmen, Symbolfläche]
func _skill_icon(id: String, kind: String) -> Array:
	var ov: Dictionary = MockView.layout_of("held").get("overlays", {}).get("ic_%s_%s" % [id, kind], {})
	for l in ov.get("live", []):
		if str(l["id"]) == "sk_icon" and str(l.get("img", "")) != "":
			var ir: Array = l["img_rect"]
			var r: Array = l["rect"]
			return [_tex_of(str(l["img"])), Rect2(ir[0], ir[1], ir[2], ir[3]), Rect2(r[0], r[1], r[2], r[3])]
	# Neue Champions ohne Symbole im Mockup (Lilli): das Kartenmotiv aus ui/karten, quadratisch auf die Symbolfläche
	var fam := str(GameData.HEROES[id].get("family", ""))
	var path := "res://ui/karten/%s_%s.webp" % [fam, {"supe": "ult", "kett": "skill1", "luft": "skill2"}.get(kind, "ult")]
	if ResourceLoader.exists(path):
		if not _tex.has(path):
			_tex[path] = load(path)
		return [_tex[path], Rect2(0, 0, 100, 100), Rect2(0, 0, 100, 100)]
	return []


## Live-Bild des aktuellen Zustands: [Bild, Rahmen, Fläche]
func _live_img(id: String) -> Array:
	var l: Dictionary = _live_info.get(id, {})
	if str(l.get("img", "")) == "":
		return []
	var ir: Array = l["img_rect"]
	var r: Array = l["rect"]
	return [_tex_of(str(l["img"])), Rect2(ir[0], ir[1], ir[2], ir[3]), Rect2(r[0], r[1], r[2], r[3])]


## Bild so zeichnen, dass seine Fläche (src) auf target liegt (Mockup-Punkte, origin = Bildpunkt von (0,0))
func draw_img_at(ci: CanvasItem, img: Array, target: Rect2, origin: Vector2) -> void:
	if img.is_empty() or img[0] == null:
		return
	var src: Rect2 = img[2]
	var ir: Rect2 = img[1]
	var k := target.size.x / src.size.x
	var p := target.position + (ir.position - src.position) * k
	ci.draw_texture_rect(img[0], Rect2(origin + p * s, ir.size * k * s), false)


func _skill_kind(b: MockButton) -> String:
	return str(b.info.get("on", "")).trim_prefix("pick_")


func draw_deco(ci: CanvasItem, b: MockButton) -> void:
	var hit: Array = b.info["rect"]
	var origin := -Vector2(hit[0], hit[1]) * s
	var on := str(b.info.get("on", ""))
	if on.begins_with("pick_"):
		var br := Rect2(hit[0], hit[1], hit[2], hit[3])
		for l in data.get("live", []):
			if str(l["id"]).begins_with("card_icon"):
				var r: Array = l["rect"]
				var ir := Rect2(r[0], r[1], r[2], r[3])
				if br.encloses(ir):
					draw_img_at(ci, _skill_icon(hero, _skill_kind(b)), ir, origin)
		_draw_card_level(ci, b, origin)
	elif on == "levelUp":
		_draw_level_button(ci, b, origin)


## Fähigkeitenkarte: Stufe „3/8“ oben links statt der Sterne, darunter der Goldpreis der nächsten Stufe oder MAX
func _draw_card_level(ci: CanvasItem, b: MockButton, origin: Vector2) -> void:
	var kind := _skill_kind(b)
	var hit: Array = b.info["rect"]
	var x0 := float(hit[0])
	var y0 := float(hit[1])
	var lvl := Save.skill_level(hero, kind)
	var mx := Save.skill_max(hero, kind)
	var tab := Rect2(x0 + 2, y0 + 1.5, 46, 13.5)
	MockPaint.rrect(ci, Rect2(origin + tab.position * s, tab.size * s), 6 * s, Color(40 / 255.0, 33 / 255.0, 105 / 255.0))
	var a := str(lvl)
	var c := "/%d" % mx
	var wa := MockPaint.text_width(a, "Fredoka", 700, 12)
	var wc := MockPaint.text_width(c, "Fredoka", 700, 9.5)
	var x := tab.get_center().x - (wa + wc) * 0.5
	MockPaint.text(self, ci, a, Rect2(x, tab.position.y, wa, tab.size.y), "Fredoka", 700, 12,
		GOLD_TEXT if lvl >= mx else "rgb(255, 255, 255)", "rgba(20, 10, 60, 0.55) 0px 1.5px 0px", 0.0, origin)
	MockPaint.text(self, ci, c, Rect2(x + wa, tab.position.y + 1.2, wc, tab.size.y), "Fredoka", 700, 9.5,
		"rgb(185, 179, 224)", "", 0.0, origin)
	var pill := Rect2(x0 + 2, y0 + 91.5, 80, 21)
	var ready := Save.can_level_skill(hero, kind)
	if ready:
		_draw_card_ready(ci, Rect2(x0, y0, float(hit[2]), 88.0), pill, origin)
	else:
		MockPaint.rrect(ci, Rect2(origin + pill.position * s, pill.size * s), 6 * s, Color(47 / 255.0, 64 / 255.0, 112 / 255.0),
			Color(54 / 255.0, 68 / 255.0, 116 / 255.0))
	if lvl >= mx:
		MockPaint.text(self, ci, "MAX", pill, "Fredoka", 700, 14, GOLD_TEXT, "rgba(20, 10, 60, 0.55) 0px 1.5px 0px", 0.0, origin)
		return
	if Save.skill_block(hero, kind) == "hero":
		_draw_card_gate(ci, pill, MetaData.skill_hero_level(lvl + 1), origin)
		return
	var cost := MockScreen.num(MetaData.skill_gold(lvl + 1))
	var wn := MockPaint.text_width(cost, "Fredoka", 700, 14)
	var cx := pill.get_center().x - (16.0 + 4.0 + wn) * 0.5
	var coin := _coin()
	if not coin.is_empty():
		draw_img_at(ci, coin, Rect2(cx, pill.get_center().y - 8, 16, 16), origin)
	var col := "rgb(255, 255, 255)" if Save.skill_block(hero, kind) == "" else "rgb(185, 179, 224)"
	MockPaint.text(self, ci, cost, Rect2(cx + 20.0, pill.position.y, wn, pill.size.y), "Fredoka", 700, 14, col,
		"rgba(20, 10, 60, 0.55) 0px 1.5px 0px", 0.0, origin)


## Fähigkeit lässt sich jetzt verbessern (Wunsch 16.12.2026: sonst geht das unter): pulsierender grüner Rahmen um
## die Karte, grünes Preisfeld und ein grüner Pfeil nach oben an der Ecke
const READY_COL := Color(0.49, 1.0, 0.54)


func _draw_card_ready(ci: CanvasItem, card: Rect2, pill: Rect2, origin: Vector2) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
	var glow := card.grow(2.0)
	for k in 3:
		var g := glow.grow(1.5 * k)
		var col := Color(READY_COL, (0.55 - 0.17 * k) * (0.45 + 0.55 * pulse))
		MockPaint.border(ci, Rect2(origin + g.position * s, g.size * s), (10.0 + 1.5 * k) * s, col, 2.4 * s)
	var pr := Rect2(origin + pill.position * s, pill.size * s)
	MockPaint.rrect(ci, pr, 6 * s, Color(52 / 255.0, 170 / 255.0, 80 / 255.0), Color(24 / 255.0, 112 / 255.0, 52 / 255.0))
	MockPaint.border(ci, pr, 6 * s, Color(READY_COL, 0.5 + 0.5 * pulse), 1.6 * s)
	# Pfeil-Plakette oben rechts, hüpft leicht
	var c := origin + Vector2(card.end.x - 4.0, card.position.y + 4.0 - 2.0 * pulse) * s
	var r := 10.5 * s
	ci.draw_circle(c, r + 1.8 * s, Color(1, 1, 1))
	ci.draw_circle(c, r, Color(0.16, 0.7, 0.3))
	var w := 5.5 * s
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6.5 * s), c + Vector2(w, -0.5 * s), c + Vector2(-w, -0.5 * s)]), Color.WHITE)
	ci.draw_rect(Rect2(c + Vector2(-2.2 * s, -1.0 * s), Vector2(4.4 * s, 6.5 * s)), Color.WHITE)


## Nächste Fähigkeitsstufe braucht eine höhere Heldenstufe: kleines Schloss und „ab Stufe N“ statt des Preises
func _draw_card_gate(ci: CanvasItem, pill: Rect2, need: int, origin: Vector2) -> void:
	var t := L.t("ab Stufe %d") % need
	var wt := MockPaint.text_width(t, "Fredoka", 700, 12)
	var x := pill.get_center().x - (10.0 + 4.0 + wt) * 0.5
	var cy := pill.get_center().y
	var col := Color(185 / 255.0, 179 / 255.0, 224 / 255.0)
	# Bügel und Körper des Schlosses
	ci.draw_arc(origin + Vector2(x + 5.0, cy - 1.5) * s, 3.2 * s, PI, TAU, 12, col, 1.8 * s, true)
	ci.draw_line(origin + Vector2(x + 1.8, cy - 1.5) * s, origin + Vector2(x + 1.8, cy) * s, col, 1.8 * s, true)
	ci.draw_line(origin + Vector2(x + 8.2, cy - 1.5) * s, origin + Vector2(x + 8.2, cy) * s, col, 1.8 * s, true)
	MockPaint.rrect(ci, Rect2(origin + Vector2(x, cy - 0.5) * s, Vector2(10, 7.5) * s), 2 * s, col)
	MockPaint.text(self, ci, t, Rect2(x + 14.0, pill.position.y, wt, pill.size.y), "Fredoka", 700, 12,
		"rgb(185, 179, 224)", "rgba(20, 10, 60, 0.55) 0px 1.5px 0px", 0.0, origin)


func _draw_level_button(ci: CanvasItem, b: MockButton, origin: Vector2) -> void:
	var hit: Array = b.info["rect"]
	var cy := 717.0
	var lvl := Save.hero_level(hero)
	if lvl >= MetaData.HERO_MAX_LEVEL:
		var t := "HÖCHSTE STUFE"
		MockPaint.text(self, ci, t, Rect2(hit[0], cy, hit[2], 24), "Fredoka", 700, 20, "rgb(255, 255, 255)", TEXT_SHADOW, 0.0, origin)
		return
	var cost := MockScreen.num(MetaData.hero_gold_needed(lvl))
	if _split:
		# Schmal: zwei Zeilen, oben „AUFLEVELN“, darunter der Preis dieser einen Stufe
		var cx := float(hit[0]) + float(hit[2]) * 0.5
		MockPaint.text(self, ci, "AUFLEVELN", Rect2(hit[0], 710, hit[2], 22), "Fredoka", 700, 18, "rgb(255, 255, 255)", TEXT_SHADOW, 0.0, origin)
		var wc := MockPaint.text_width(cost, "Fredoka", 700, 15)
		var x0 := cx - (18.0 + 3.0 + wc) * 0.5
		var c1 := _coin()
		if not c1.is_empty():
			draw_img_at(ci, c1, Rect2(x0, 731, 18, 18), origin)
		MockPaint.text(self, ci, cost, Rect2(x0 + 21.0, 730, wc, 20), "Fredoka", 700, 15, "rgb(255, 246, 192)", TEXT_SHADOW, 0.0, origin)
		return
	var w1 := MockPaint.text_width("AUFLEVELN", "Fredoka", 700, 20)
	var w2 := MockPaint.text_width(cost, "Fredoka", 700, 20)
	var total := w1 + 12.0 + 24.0 + 4.0 + w2
	var x := float(hit[0]) + float(hit[2]) * 0.5 - total * 0.5
	MockPaint.text(self, ci, "AUFLEVELN", Rect2(x, cy, w1, 24), "Fredoka", 700, 20, "rgb(255, 255, 255)", TEXT_SHADOW, 0.0, origin)
	x += w1 + 12.0
	var coin := _coin()
	if not coin.is_empty():
		draw_img_at(ci, coin, Rect2(x, cy, 24, 24), origin)
	x += 28.0
	MockPaint.text(self, ci, cost, Rect2(x, cy, w2, 24), "Fredoka", 700, 20, "rgb(255, 246, 192)", TEXT_SHADOW, 0.0, origin)


## Aufleveln schmal (daneben „MAX LEVELN“) oder in voller Breite wie im Mockup
func _set_split(on: bool) -> void:
	_max.visible = on
	var up := _btn("levelUp")
	if up == null or _split == on:
		return
	_split = on
	var r := LEVEL_SPLIT if on else LEVEL_FULL
	up.info["rect"] = [r.position.x, r.position.y, r.size.x, r.size.y]
	up.fit()
	for c in up.get_children():
		(c as CanvasItem).queue_redraw()


## Grünes Knopfbild in der aktuellen Breite: Ränder unverändert, nur die Mitte gestreckt oder gestaucht
func _draw_level_body(b: MockButton, origin: Vector2) -> void:
	var ir: Array = b.info["img_rect"]
	var hit: Array = b.info["rect"]
	var tex := b.texture
	if tex == null:
		return
	var w := float(ir[2]) - (LEVEL_FULL.size.x - float(hit[2]))
	var k := tex.get_width() / float(ir[2])
	var cap := LEVEL_CAP
	var y := float(ir[1])
	var h := float(ir[3])
	var parts := [[0.0, cap, 0.0, cap], [cap, float(ir[2]) - 2.0 * cap, cap, w - 2.0 * cap], [float(ir[2]) - cap, cap, w - cap, cap]]
	for p in parts:
		var src := Rect2(p[0] * k, 0, p[1] * k, tex.get_height())
		var dst := Rect2(origin + Vector2(float(ir[0]) + p[2], y) * s, Vector2(p[3], h) * s)
		b.draw_texture_rect_region(tex, dst, src)


func _coin() -> Array:
	var d: Dictionary = MockView.layout_of("held")["states"]["dusty"]
	for l in d.get("live", []):
		if str(l["id"]) == "coin":
			var ir: Array = l["img_rect"]
			var r: Array = l["rect"]
			return [_tex_of(str(l["img"])), Rect2(ir[0], ir[1], ir[2], ir[3]), Rect2(r[0], r[1], r[2], r[3])]
	return []


# --- Werte -----------------------------------------------------------------------------------

func _values() -> Dictionary:
	var d: Dictionary = GameData.HEROES[hero]
	var lvl := Save.hero_level(hero)
	var nxt := mini(lvl + 1, MetaData.HERO_MAX_LEVEL)
	var reload := String.num(float(d["reload"]), 2).replace(".", ",")
	if not reload.contains(","):
		reload += ",00"
	elif reload.length() - reload.find(",") == 2:
		reload += "0"
	return {
		"dmg": [str(int(round(float(d["damage"]) * MetaData.hero_damage_mult(lvl)))), str(int(round(float(d["damage"]) * MetaData.hero_damage_mult(nxt))))],
		"rel": [reload, reload],
		"mag": [str(int(d["mag"])), str(int(d["mag"]))],
	}


func draw_info(ci: CanvasItem) -> void:
	var lvl := Save.hero_level(hero)
	# Kartenbalken
	var bar := live_rect("cardbar")
	MockPaint.rrect(ci, Rect2(bar.position * s, bar.size * s), 12 * s, Color("#141038"))
	var have := Save.hero_cards(hero)
	var need := MetaData.hero_cards_needed(lvl)
	var ratio := 1.0 if lvl >= MetaData.HERO_MAX_LEVEL else clampf(float(have) / float(need), 0.0, 1.0)
	if ratio > 0.0:
		var fill := Rect2(bar.position * s, Vector2(bar.size.x * ratio, bar.size.y) * s)
		# Füllung im runden Balken: links rund, rechts gerade (wie overflow: hidden)
		MockPaint.rrect_h(ci, fill, minf(12 * s, fill.size.x * 0.5), Color("#ff9f1c"), Color("#ffe27a"))
		if fill.size.x > 24 * s and ratio < 1.0:
			var tail := Rect2(fill.end.x - 12 * s, fill.position.y, 12 * s, fill.size.y)
			ci.draw_rect(tail, Color("#ff9f1c").lerp(Color("#ffe27a"), (tail.position.x - fill.position.x + 6 * s) / fill.size.x))
	var txt := "MAX" if lvl >= MetaData.HERO_MAX_LEVEL else "%d/%d" % [have, need]
	MockPaint.text(self, ci, txt, bar, "Fredoka", 700, 14, "rgb(255, 247, 234)", "rgba(0, 0, 0, 0.7) 0px 1px 2px")
	var icon := _live_img("cardicon")
	if not icon.is_empty():
		draw_img_at(ci, icon, icon[2], Vector2.ZERO)
	# Talent des Helden (Sechseck links neben den gesperrten Plätzen)
	var talent := _live_img("talent")
	# Champions ohne eigenen Zustand im Mockup zeigen sonst das Talent von Dusty Jo: dann bleibt der Platz leer
	if not talent.is_empty() and MockView.layout_of("held").get("states", {}).has(hero):
		draw_img_at(ci, talent, talent[2], Vector2.ZERO)
	# Werte mit Vorschau
	var v := _values()
	var ids := ["stat", "stat_1", "stat_2"]
	var keys := ["dmg", "rel", "mag"]
	for k in 3:
		var r := live_rect(ids[k])
		MockPaint.rrect(ci, Rect2(r.position * s, r.size * s), 8 * s, Color("#141038"))
		var a: String = v[keys[k]][0]
		var b: String = v[keys[k]][1]
		var wa := MockPaint.text_width(a, "Fredoka", 700, 16)
		var wb := MockPaint.text_width(b, "Fredoka", 700, 16)
		var total := wa + 6.0 + 8.0 + 6.0 + wb
		var x := r.get_center().x - total * 0.5
		MockPaint.text(self, ci, a, Rect2(x, r.position.y, wa, r.size.y), "Fredoka", 700, 16, "rgb(255, 247, 234)")
		x += wa + 6.0
		var cy := r.get_center().y
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, cy - 5) * s, Vector2(x + 8, cy) * s, Vector2(x, cy + 5) * s]), Color("#3a7dff"))
		x += 14.0
		MockPaint.text(self, ci, b, Rect2(x, r.position.y, wb, r.size.y), "Fredoka", 700, 16, "rgb(125, 255, 138)")


# --- Knöpfe ----------------------------------------------------------------------------------

func handle(b: Dictionary) -> bool:
	var on := str(b.get("on", ""))
	if on == "closeSkill":
		# Antippen im Fenster selbst schließt es nicht (nur daneben, das X oder „Verbessern“)
		var p := (get_local_mouse_position() - off) / s
		if float(b["rect"][3]) >= H - 1.0 and (DIALOG.has_point(p) or DIALOG_ICON.has_point(p)):
			return true
		if float(b["rect"][1]) > 500.0 and float(b["rect"][3]) < 200.0:
			return _upgrade_skill()
		_close_skill()
		return true
	if on.begins_with("pick_"):
		_open_skill(on.trim_prefix("pick_"))
		return true
	match on:
		"prev", "next":
			var order := _order()
			if order.size() > 1:
				var i := order.find(hero)
				_set_hero(order[(i + (1 if on == "next" else -1) + order.size()) % order.size()])
			return true
		"levelUp":
			_level_up()
			return true
	if str(b.get("label", "")) == "Schließen":
		menu.close_board(self)
		return true
	for t in texts_of_button(int(b["i"])):
		if NAV.has(str(t["text"])):
			menu.close_board(self)
			menu.show_tab(NAV[str(t["text"])])
			return true
	return false


## „Maximales Level“: alle Stufen, die Karten, Gold und Kommandozentrale gerade erlauben, auf einmal.
## Geht keine, erklärt der normale Aufleveln-Weg, woran es fehlt.
func _level_max() -> void:
	if int(Save.hero_max_plan(hero)["levels"]) <= 0:
		_level_up()
		return
	Save.level_hero_max(hero)
	_show_leveled()


func _level_up() -> void:
	var lvl := Save.hero_level(hero)
	if lvl >= MetaData.HERO_MAX_LEVEL:
		menu.toast("%s hat schon die höchste Stufe" % GameData.HEROES[hero]["name"])
		return
	var hq := Save.hq_needed(hero)
	if hq > 0:
		menu.toast("Für Stufe %d braucht die Kommandozentrale Stufe %d (Basislager)" % [lvl + 1, hq])
		return
	var need := MetaData.hero_cards_needed(lvl)
	if Save.hero_cards(hero) < need:
		menu.toast("Noch %d Karten bis zur nächsten Stufe" % (need - Save.hero_cards(hero)))
		return
	if Save.gold() < MetaData.hero_gold_needed(lvl):
		menu.toast("Dafür fehlen noch %s Gold" % MockScreen.num(MetaData.hero_gold_needed(lvl) - Save.gold()))
		return
	if not Save.level_hero(hero):
		return
	_show_leveled()


## Nach dem Aufleveln: Ton, neue Werte und kurz „Stufe n“ über dem Helden
func _show_leveled() -> void:
	Sfx.play("levelup")
	refresh()
	if is_instance_valid(_level_view):
		_level_view.queue_free()
	_level_view = open_overlay("leveled")
	_level_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_level_view.set_text(_text_where(_level_view.data, func(t: Dictionary) -> bool: return float(t["size"]) == 28.0),
		L.t("Stufe %d") % Save.hero_level(hero))
	# wie im Mockup nach 1,6 Sekunden wieder weg (die Animation hängt am Fenster selbst)
	var tw := _level_view.create_tween()
	tw.tween_interval(1.4)
	tw.tween_property(_level_view, "modulate:a", 0.0, 0.2)
	tw.tween_callback(_level_view.queue_free)


## „Verbessern“ im Fähigkeiten-Fenster: Stufe kaufen; das Fenster bleibt offen und zeigt die neue Stufe.
## Ganz ausgebaut heißt der Knopf „Höchste Stufe“ und schließt nur.
func _upgrade_skill() -> bool:
	var kind := _skill
	var lvl := Save.skill_level(hero, kind)
	match Save.skill_block(hero, kind):
		"max":
			_close_skill()
		"locked":
			menu.toast("Schalte %s zuerst frei" % GameData.HEROES[hero]["name"])
		"hero":
			menu.toast("Stufe %d gibt es ab Heldenstufe %d" % [lvl + 1, MetaData.skill_hero_level(lvl + 1)])
		"gold":
			menu.toast("Dafür fehlen noch %s Gold" % MockScreen.num(MetaData.skill_gold(lvl + 1) - Save.gold()))
		_:
			if Save.level_skill(hero, kind):
				Sfx.play("levelup")
				refresh()
				_refresh_skill()
	return true


## Knopf-Texte des Fensters je nach Zustand (Kaufen: VERBESSERN aus dem Mockup, Preis zeichnet das Spiel)
func _refresh_skill() -> void:
	if not is_instance_valid(_skill_view):
		return
	var ov := _skill_view
	var buy := Save.skill_block(hero, _skill) in ["", "gold"]
	for t in ov.data.get("texts", []):
		if int(t["button"]) >= 0:
			ov.hide_text(int(t["i"]), not (buy and str(t["text"]) == "VERBESSERN"))
	if is_instance_valid(_skill_layer):
		_skill_layer.queue_redraw()
	for b in ov.buttons():
		for c in b.get_children():
			(c as CanvasItem).queue_redraw()


func _open_skill(kind: String) -> void:
	_close_skill()
	_skill = kind
	_skill_view = open_overlay("skill")
	var ov := _skill_view
	# Abdunklung liegt im Mockup unter dem Fenster: als Fläche ganz unten statt als Knopf-Bild oben
	for b in ov.buttons():
		if float(b.info["rect"][3]) >= H - 1.0:
			b.texture = null
	var dim := ColorRect.new()
	dim.color = Color(8 / 255.0, 6 / 255.0, 24 / 255.0, 0.74)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(dim)
	ov.move_child(dim, 0)
	var title := _ult_name(hero) if kind == "supe" else String(CARDS[hero][0 if kind == "kett" else 1][0])
	ov.set_text(_text_where(ov.data, func(t: Dictionary) -> bool: return float(t["size"]) == 20.0 and int(t["button"]) < 0),
		"SUPERFÄHIGKEIT" if kind == "supe" else "KAMPFKARTE")
	ov.set_text(_text_where(ov.data, func(t: Dictionary) -> bool: return float(t["size"]) == 24.0 and int(t["button"]) < 0), title.to_upper())
	# Hinweiszeile des Mockups lag unter dem Knopf: das Spiel zeichnet den Hinweis selbst über dem Knopf
	ov.hide_text(_text_where(ov.data, func(t: Dictionary) -> bool: return float(t["size"]) == 12.0))
	var layer := SkillLayer.new()
	layer.board = self
	layer.view = ov
	ov.place_at(layer, Rect2(0, 0, W, H))
	_skill_layer = layer
	for b in ov.buttons():
		if float(b.info["rect"][1]) > 500.0 and float(b.info["rect"][3]) < 200.0:
			var deco := SkillButtonDeco.new()
			deco.board = self
			deco.btn = b
			b.add_child(deco)
	_refresh_skill()


func _close_skill() -> void:
	if is_instance_valid(_skill_view):
		_skill_view.queue_free()
	_skill_view = null
	_skill_layer = null
	_skill = ""


## Fähigkeiten-Fenster: Symbol, Stufe mit Kästchen, Beschreibung (mit hervorgehobenem Wert), Stärke jetzt und nach dem
## Verbessern, Hinweis, was wächst, und der Knopf je nach Zustand
func draw_skill(ci: CanvasItem, ov: MockView) -> void:
	draw_img_at(ci, _skill_icon(hero, _skill), ov.live_rect("sk_icon"), Vector2.ZERO)
	var fam := str(GameData.HEROES[hero]["family"])
	var lvl := Save.skill_level(hero, _skill)
	var mx := Save.skill_max(hero, _skill)
	var full := lvl >= mx
	var shadow := "rgba(20, 10, 60, 0.55) 0px 1.5px 0px"
	MockPaint.text(self, ci, "HÖCHSTE STUFE" if full else L.t("STUFE %d  VON %d") % [lvl, mx], Rect2(0, 384, W, 18),
		"Fredoka", 700, 15, GOLD_TEXT, shadow, 0.5)
	# Kästchen: erreicht (gold), nächste (grün gestrichelt), offen (dunkel)
	var bw := 26.0 if mx <= 5 else 20.0
	var gap := 6.0 if mx <= 5 else 4.5
	var x0 := W * 0.5 - (mx * bw + (mx - 1) * gap) * 0.5
	for k in mx:
		var r := Rect2((x0 + k * (bw + gap)) * s, 406.0 * s, bw * s, 13.0 * s)
		if k < lvl:
			MockPaint.rrect(ci, r, 4.5 * s, Color("#ffd34d"), Color("#f0a21a"))
			MockPaint.border(ci, r, 4.5 * s, Color("#a86a00"), 1.5 * s)
		else:
			MockPaint.rrect(ci, r, 4.5 * s, Color("#2e2a52"))
			MockPaint.border(ci, r, 4.5 * s, Color("#7dff8a") if k == lvl else Color("#24203f"), 1.5 * s)
	var n := MetaData.skill_card(_skill)
	var now := MetaData.skill_mult(fam, _skill, lvl)
	var parts: Array = ULT_TEXT[hero].slice(0, 3) if _skill == "supe" else Hero.skill_parts(fam, n, 1, now)
	_draw_rich(ci, Rect2(51, 428, 288, 70), parts)
	# Stärke wie die Werte unten auf dem Heldenbildschirm
	MockPaint.text(self, ci, "STÄRKE", Rect2(0, 499, W, 13), "Fredoka", 700, 11, "rgb(104, 207, 185)", "", 0.5)
	var box := Rect2(115, 514, 160, 27)
	MockPaint.rrect(ci, Rect2(box.position * s, box.size * s), 7 * s, Color(20 / 255.0, 16 / 255.0, 56 / 255.0))
	var a := L.t("+%d %%") % roundi((now - 1.0) * 100.0)
	if full:
		MockPaint.text(self, ci, a, box, "Fredoka", 700, 15, "rgb(255, 255, 255)")
	else:
		var b := L.t("+%d %%") % roundi((MetaData.skill_mult(fam, _skill, lvl + 1) - 1.0) * 100.0)
		var wa := MockPaint.text_width(a, "Fredoka", 700, 15)
		var wb := MockPaint.text_width(b, "Fredoka", 700, 15)
		var x := box.get_center().x - (wa + 20.0 + wb) * 0.5
		MockPaint.text(self, ci, a, Rect2(x, box.position.y, wa, box.size.y), "Fredoka", 700, 15, "rgb(255, 255, 255)")
		var cy := box.get_center().y
		x += wa + 6.0
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x, cy - 5) * s, Vector2(x + 8, cy) * s, Vector2(x, cy + 5) * s]), Color("#3a7dff"))
		MockPaint.text(self, ci, b, Rect2(x + 14.0, box.position.y, wb, box.size.y), "Fredoka", 700, 15, "rgb(125, 255, 138)")
	var grow := "Mehr Schaden, länger aktiv" if _skill == "supe" else String(SKILL_GROW.get(fam, ["", ""])[n - 1])
	MockPaint.text(self, ci, grow, Rect2(40, 545, W - 80, 15), "Fredoka", 600, 11, "rgb(185, 179, 224)")


## Knopf unten im Fenster: Kaufen (grün, Münze und Preis), gesperrt (grau, ab Heldenstufe) oder ausgebaut (gold)
func draw_skill_button(ci: CanvasItem, b: MockButton) -> void:
	var hit: Array = b.info["rect"]
	var o := -Vector2(hit[0], hit[1]) * s
	var lvl := Save.skill_level(hero, _skill)
	var block := Save.skill_block(hero, _skill)
	var btn := Rect2(95, 566, 200, 84)
	if block in ["", "gold"]:
		# untere Hälfte des Mockup-Knopfs: Kartensymbol und Preis durch Münze und Goldpreis ersetzen
		ci.draw_rect(Rect2(o + Vector2(100, 604) * s, Vector2(190, 40) * s), Color(62 / 255.0, 191 / 255.0, 59 / 255.0))
		var cost := MockScreen.num(MetaData.skill_gold(lvl + 1))
		var wn := MockPaint.text_width(cost, "Fredoka", 700, 24)
		var x := btn.get_center().x - (24.0 + 8.0 + wn) * 0.5
		var coin := _coin()
		if not coin.is_empty():
			draw_img_at(ci, coin, Rect2(x, 612, 24, 24), o)
		MockPaint.text(self, ci, cost, Rect2(x + 32.0, 609, wn, 30), "Fredoka", 700, 24,
			"rgb(255, 255, 255)" if block == "" else "rgb(214, 255, 205)", "rgba(18, 90, 24, 0.9) 0px 2px 0px", 0.0, o)
		return
	var top := Color("#ffe27a") if block == "max" else Color("#b9b6cf")
	var bot := Color("#e9a722") if block == "max" else Color("#8d89a8")
	var r := Rect2(o + btn.position * s, btn.size * s)
	MockPaint.rrect(ci, Rect2(r.position + Vector2(0, 4) * s, r.size), 13 * s, Color(0, 0, 0, 0.35))
	MockPaint.rrect(ci, r, 13 * s, bot)
	MockPaint.rrect(ci, Rect2(r.position, Vector2(r.size.x, r.size.y * 0.45)), 13 * s, top)
	ci.draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.3), Vector2(r.size.x, r.size.y * 0.15)), top)
	var t1 := "HÖCHSTE STUFE" if block == "max" else "VERBESSERN"
	var t2 := "voll ausgebaut"
	if block == "hero":
		t2 = L.t("ab Heldenstufe %d") % MetaData.skill_hero_level(lvl + 1)
	elif block == "locked":
		t2 = "Held noch gesperrt"
	MockPaint.text(self, ci, t1, Rect2(btn.position.x, 574, btn.size.x, 26), "Fredoka", 700, 20, "rgb(255, 255, 255)",
		"rgba(31, 42, 107, 0.6) 0px 2px 0px", 0.0, o)
	MockPaint.text(self, ci, t2, Rect2(btn.position.x, 612, btn.size.x, 22), "Fredoka", 700, 15, "rgb(255, 255, 255)",
		"rgba(0, 0, 0, 0.3) 0px 1.5px 0px", 0.0, o)


## Absatz mittig umbrechen; der mittlere Teil ist grün hervorgehoben
func _draw_rich(ci: CanvasItem, box: Rect2, parts: Array) -> void:
	var words := []   # [Wort, Farbe, Leerzeichen davor]
	var cols := ["rgb(255, 247, 234)", "rgb(125, 255, 138)", "rgb(255, 247, 234)"]
	var space := false
	for k in parts.size():
		var toks := String(parts[k]).split(" ")
		for j in toks.size():
			if j > 0:
				space = true
			if toks[j] == "":
				continue
			words.append([toks[j], cols[k], space])
			space = false
	var sp := MockPaint.text_width(" ", "Nunito", 800, 16)
	var lines := [[]]
	var lw := 0.0
	for w in words:
		var ww := MockPaint.text_width(w[0], "Nunito", 800, 16)
		var add := ww + (sp if bool(w[2]) and not lines[-1].is_empty() else 0.0)
		if lw + add > box.size.x and not lines[-1].is_empty():
			lines.append([])
			lw = 0.0
			add = ww
		lines[-1].append([w[0], w[1], add - ww, ww])
		lw += add
	var lh := 16.0 * 1.45
	for i in lines.size():
		var total := 0.0
		for w in lines[i]:
			total += float(w[2]) + float(w[3])
		var x := box.get_center().x - total * 0.5
		for w in lines[i]:
			x += float(w[2])
			MockPaint.text(self, ci, w[0], Rect2(x, box.position.y + i * lh, w[3], lh), "Nunito", 800, 16, w[1], "rgba(0, 0, 0, 0.5) 0px 1px 2px")
			x += float(w[3])


class InfoLayer:
	extends Control
	var board: HeroBoard

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		board.draw_info(self)


class ButtonDeco:
	extends Control
	var board: HeroBoard
	var btn: MockView.MockButton

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		board.draw_deco(self, btn)


class SkillButtonDeco:
	extends Control
	var board: HeroBoard
	var btn: MockView.MockButton

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		board.draw_skill_button(self, btn)


class SkillLayer:
	extends Control
	var board: HeroBoard
	var view: MockView

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		board.draw_skill(self, view)
