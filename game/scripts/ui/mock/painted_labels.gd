class_name PaintedLabels
extends Control
## Wörter, die im Startbild und in der Reiterleiste zum gemalten Bild gehören (SPIELEN, Täglich, Glücksrad, Reiter …).
## Auf Deutsch bleibt das Bild, wie es ist. In anderen Sprachen liegt ein textfreier Flicken darüber und das Wort wird
## geschrieben. Die Flicken baut tools/i18n/textfrei.py (gleiche Reihenfolge und Lage wie hier).

## [Wort, Flicken im Mockup, Mitte des Worts (x) – oder linke Kante, wenn „links“ –, Schriftgröße, Farbe, Schatten]
const HOME := [
	["Battle Pass · Saison 1", Rect2(56, 71, 140, 19), 58.7, 14.2, Color8(74, 40, 0), Color(1, 1, 1, 0.0)],
	["SPIELEN", Rect2(164, 660, 92, 26), 209.7, 21.4, Color8(92, 52, 0), Color(1, 1, 1, 0.0)],
	["Täglich", Rect2(322, 242, 60, 16), 351.5, 10.4, Color8(255, 255, 255), Color(0.05, 0.02, 0.15, 0.7)],
	["Glücksrad", Rect2(322, 301, 60, 16), 351.5, 10.4, Color8(255, 255, 255), Color(0.05, 0.02, 0.15, 0.7)],
	["Missionen", Rect2(322, 360, 60, 16), 351.5, 10.4, Color8(255, 255, 255), Color(0.05, 0.02, 0.15, 0.7)],
	["Shop", Rect2(322, 419, 60, 16), 351.5, 10.4, Color8(255, 255, 255), Color(0.05, 0.02, 0.15, 0.7)],
	["Modi", Rect2(322, 479, 60, 16), 351.5, 10.4, Color8(255, 255, 255), Color(0.05, 0.02, 0.15, 0.7)],
]
const NAV := [
	["Shop", Rect2(14, 820, 60, 18), 42.0, 12.8, Color8(238, 234, 255), Color(0.05, 0.02, 0.15, 0.6)],
	["Helden", Rect2(87, 820, 60, 18), 117.0, 12.8, Color8(238, 234, 255), Color(0.05, 0.02, 0.15, 0.6)],
	["Kampf", Rect2(163, 817, 64, 20), 195.5, 14.1, Color8(255, 211, 77), Color(0.05, 0.02, 0.15, 0.6)],
	["Upgrades", Rect2(243, 820, 62, 18), 274.0, 12.8, Color8(238, 234, 255), Color(0.05, 0.02, 0.15, 0.6)],
	["Basis", Rect2(320, 820, 60, 18), 350.5, 12.8, Color8(238, 234, 255), Color(0.05, 0.02, 0.15, 0.6)],
]
## preload: Die Bilder müssen geladen bleiben, solange sie gezeichnet sind
const HOME_SHEET: Texture2D = preload("res://ui_mock/home/textfrei.webp")
const NAV_SHEET: Texture2D = preload("res://ui/nav_textfrei.webp")

var view: MockView


static func needed() -> bool:
	return L.lang != "de"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if needed():
		paint(self, HOME, HOME_SHEET, Vector2.ZERO, view.s)
		paint(self, NAV, NAV_SHEET, Vector2.ZERO, view.s)


## Flicken und Wörter zeichnen; „from“ ist der Mockup-Punkt, der auf der Ecke von ci liegt
static func paint(ci: CanvasItem, labels: Array, tex: Texture2D, from: Vector2, s: float) -> void:
	var y := 0.0
	for l in labels:
		var r: Rect2 = l[1]
		ci.draw_texture_rect_region(tex, Rect2((r.position - from) * s, r.size * s), Rect2(Vector2(0, y) * 3.0, r.size * 3.0))
		y += r.size.y
	for l in labels:
		var r: Rect2 = l[1]
		var left := str(l[0]).begins_with("Battle Pass")
		var txt := L.t(str(l[0]))
		var font := MockFonts.font("Fredoka", 700, 0)
		var fs := maxi(1, roundi(float(l[3]) * s))
		var room := (r.size.x + (0.0 if left else 8.0)) * s
		while fs > 6 and font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
			fs -= 1
		var w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var asc := font.get_ascent(fs)
		var p := (Vector2(float(l[2]), r.get_center().y) - from) * s + Vector2(0.0 if left else -w * 0.5, (asc - font.get_descent(fs)) * 0.5)
		var sh: Color = l[5]
		if sh.a > 0.0:
			ci.draw_string_outline(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(1, roundi(1.6 * s)), sh)
		ci.draw_string(font, p, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, l[4])
