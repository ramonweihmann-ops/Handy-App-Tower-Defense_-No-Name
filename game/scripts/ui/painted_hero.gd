class_name PaintedHero
extends Control
## Gemaltes Heldenbild von vorn (ui/portraits/<id>.webp) für die Menüs. Die 3D-Figur gibt es nur noch
## im Kampf (von hinten) und dort, wo ein Held noch kein gemaltes Bild hat.
## Das Bild steht mit der Unterkante auf der Fußlinie und ist in der Box mittig.

## Höhe relativ zur Box und Abstand über der Fußlinie (aus PORTRAET_LAYOUT.json): Lynx kniet, Fritzi springt.
## Dritter Wert (wo nötig): Versatz nach rechts, gemessen in Punkten bei 300 Punkten Boxhöhe.
const FIT := {"lynx": [0.836, 0.0], "fritzi": [0.933, 0.1], "fuenkchen": [0.86, 0.0, 18.0], "pip": [0.94, 0.0],
	"rollo": [0.84, 0.0], "nova": [1.0, 0.0], "kalle": [0.86, 0.0, 26.0]}

var hero_id := ""
var fig := 0.9          # Bildhöhe als Anteil der Boxhöhe
var feet := 0.98        # Fußlinie als Anteil der Boxhöhe von oben
var grayscale := false  # gesperrt: grau und dunkler
var _tex: Texture2D


static func path_of(id: String) -> String:
	return "res://ui/portraits/%s.webp" % id


static func has_for(id: String) -> bool:
	return id != "" and ResourceLoader.exists(path_of(id))


## Gemaltes Bild, wenn es eines gibt, sonst die 3D-Figur von vorn (gleiche Einteilung der Box)
static func figure(id: String, fig_h := 0.9, feet_y := 0.98, locked := false) -> Control:
	if has_for(id):
		var p := PaintedHero.new()
		p.hero_id = id
		p.fig = fig_h
		p.feet = feet_y
		p.grayscale = locked
		return p
	var v := HeroView3D.make(id, true, locked)
	v.fig = fig_h
	v.feet = feet_y
	return v


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex = load(path_of(hero_id)) if has_for(hero_id) else null
	if grayscale:
		var m := ShaderMaterial.new()
		m.shader = HeroView3D._gray_shader()
		material = m
	resized.connect(queue_redraw)


## Rechteck des Bildes in der Box (lokale Koordinaten)
func image_rect() -> Rect2:
	if _tex == null or size.y <= 0.0:
		return Rect2()
	var f: Array = FIT.get(hero_id, [1.0, 0.0])
	var h := size.y * fig * float(f[0])
	var w := h * float(_tex.get_width()) / float(_tex.get_height())
	var max_w := size.x * 0.98
	if w > max_w:
		h *= max_w / w
		w = max_w
	var dx := (float(f[2]) if f.size() > 2 else 0.0) * size.y / 300.0
	var bottom := size.y * feet - size.y * float(f[1]) * fig
	return Rect2(size.x * 0.5 - w * 0.5 + dx, bottom - h, w, h)


func _draw() -> void:
	if _tex != null:
		draw_texture_rect(_tex, image_rect(), false)
