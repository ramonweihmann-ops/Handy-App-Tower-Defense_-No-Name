class_name HintBoard
extends ComicWindow
## Hinweis-Fenster nach den Mockups „Hinweis“ (kurz: Symbol im runden Feld, Text in einer Karte, OK) und „Hinweis mit
## langem Text“ (Symbol links mit Unterzeile, Text in einer Karte zum Verschieben). Ersetzt die früheren Info-Dialoge
## (MainMenu.info). Das kurze Fenster wächst und schrumpft mit seinem Text (stretch); passt er nicht auf den Bildschirm,
## lässt er sich in der Karte verschieben. Mit Unterzeile (sub) kommt das lange Fenster.
## Text: Absätze mit "\n\n", Hervorhebungen mit „**…**“ (siehe ComicWindow.TextBlock).

## Symbole: Name -> Bild (ui/icons) oder ein Bildpfad „res://…“ (Talent-Logos). Dazu „liga“ (Abzeichen der jetzigen Liga), „pokal“ (gezeichnet) und "" (ein „i“).
const ICONS := {"cells": "res://ui/icons/cells.webp", "energy": "res://ui/icons/energy.webp", "gems": "res://ui/icons/gems.webp",
	"gold": "res://ui/icons/gold.webp", "stars": "res://ui/icons/stars.webp", "cards": "res://ui/icons/cards.webp",
	"parts": "res://ui/icons/booster_parts.webp"}

## Platz für das ganze Fenster: oben und unten je so viel frei (Mockup-Punkte)
const SCREEN_MARGIN := 24.0

var title := ""
var text := ""
var icon := ""
var sub := ""
var _block: ComicWindow.TextBlock


func _init(m: MainMenu, title_ := "", text_ := "", icon_ := "", sub_ := "") -> void:
	title = title_
	text = text_
	icon = icon_
	sub = sub_
	super("hinweis_lang" if sub_ != "" else "hinweis", m)


func _ready() -> void:
	super()
	var tr := live_rect("text")
	_block = ComicWindow.TextBlock.new()
	_block.view = self
	_block.text = text
	if sub != "":
		# langes Fenster: Innenabstand 12/18/12/14 wie im Mockup, Absätze 9 Punkte, Leiste an ihrer Stelle im Mockup
		_block.pad = Vector2(14, 12)
		_block.pad_bottom = 12.0
		_block.width = tr.size.x - 14.0 - 18.0
		_block.para_gap = 9.0
		_block.thumb_x = live_rect("balken").position.x - tr.position.x
	else:
		_block.width = tr.size.x
		_block.para_gap = 8.0
	_block.relayout()
	# Fenster an den Text anpassen: die Karte wird in ihrer Mitte gedehnt oder gestaucht
	var extra := _block.content_height() - tr.size.y
	var room := (page_h - SCREEN_MARGIN * 2.0) - frame_height()
	if sub != "":
		extra = minf(extra, 0.0)   # das lange Fenster ist schon so hoch wie möglich, es schrumpft nur
	extra = minf(extra, room)
	stretch(tr.position.y + tr.size.y * 0.5, extra)
	place("text", _block)
	_place_icon()
	bind()


func bind() -> void:
	if _block == null:
		return
	set_text_center(0, L.t(title).to_upper(), 240.0)
	if sub != "":
		write(1, sub, 252.0, 0.0, true)


func _place_icon() -> void:
	var c: Control
	if icon == "liga" or icon == "pokal":
		c = Badge.new()
		(c as Badge).kind = icon
	elif ICONS.has(icon) or icon.begins_with("res://"):
		var tr := TextureRect.new()
		tr.texture = load(ICONS.get(icon, icon))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		c = tr
	else:
		c = Badge.new()
		(c as Badge).kind = "i"
		(c as Badge).view = self
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	place("bild", c)


func handle(_b: Dictionary) -> bool:
	# OK und X schließen
	close()
	return true


## Gezeichnete Symbole: Abzeichen der jetzigen Liga, Pokal oder ein goldenes „i“
class Badge:
	extends Control
	var kind := "i"
	var view: MockView

	func _ready() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		match kind:
			"liga":
				MpPaint.badge(self, r, Save.mp_league())
			"pokal":
				MpPaint.trophy(self, r)
			_:
				var f := MockFonts.font("Fredoka", 700)
				var fs := maxi(1, roundi(size.y * 0.86))
				var w := f.get_string_size("i", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
				var base := Vector2((size.x - w) * 0.5, (size.y + f.get_ascent(fs) - f.get_descent(fs)) * 0.5)
				draw_string_outline(f, base, "i", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(2, roundi(size.y * 0.12)), Color("#a86a00"))
				draw_string(f, base, "i", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#ffd34d"))
