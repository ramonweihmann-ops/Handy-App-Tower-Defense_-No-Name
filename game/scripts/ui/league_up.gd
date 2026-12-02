class_name LeagueUp
extends Control
## Feier beim Aufstieg im Mehrspieler: Das Abzeichen der Liga fliegt ein, darunter stehen der neue Rang
## („Silber-Liga II“) und – beim ersten Aufstieg in eine Liga – die gewonnenen Kampfzellen.
## Liegt über dem Ergebnis des Kampfes; Antippen schließt.

var league := 0
var rank := ""
var new_league := false
var cells := 0
var _t := 0.0
var _closing := -1.0
var _badge: Texture2D


static func make(league_: int, rank_: String, new_league_: bool, cells_ := 0) -> LeagueUp:
	var l := LeagueUp.new()
	l.league = clampi(league_, 0, MpData.LEAGUES.size() - 1)
	l.rank = rank_
	l.new_league = new_league_
	l.cells = cells_
	return l


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_badge = MpPaint.liga_tex("liga_" + str(MpData.LEAGUES[league]["id"]))
	Sfx.play("levelup")


func _process(delta: float) -> void:
	_t += delta
	if _closing >= 0.0:
		_closing += delta
		if _closing >= 0.2:
			queue_free()
			return
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	var tap := (e is InputEventMouseButton and (e as InputEventMouseButton).pressed) or (e is InputEventScreenTouch and (e as InputEventScreenTouch).pressed)
	if tap and _t > 0.8 and _closing < 0.0:
		Sfx.play("click")
		_closing = 0.0
	accept_event()


## Weiches Ausfedern (über das Ziel hinaus und zurück)
static func _back(x: float) -> float:
	var k := 1.70158
	var y := clampf(x, 0.0, 1.0) - 1.0
	return 1.0 + (k + 1.0) * y * y * y + k * y * y


func _line(font: Font, text: String, y: float, px: float, col: Color, shadow := Color(0.1, 0.05, 0.25)) -> void:
	var fs := int(round(px))
	draw_string(font, Vector2(0, y + px * 0.08), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, Color(shadow, col.a))
	draw_string(font, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, fs, col)


func _draw() -> void:
	var u := minf(size.x / 390.0, size.y / 760.0)     # Einheit wie in den Mockups
	var fade := clampf(_t / 0.25, 0.0, 1.0) * (1.0 - clampf(_closing / 0.2, 0.0, 1.0) if _closing >= 0.0 else 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, 0.02, 0.12, 0.84 * fade))
	var c := size * Vector2(0.5, 0.4)
	# Strahlen in der Farbe der Liga
	var col: Color = MpData.LEAGUES[league]["c1"]
	var rad := 300.0 * u
	for i in 12:
		var a := _t * 0.45 + i * TAU / 12.0
		draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a - 0.11), sin(a - 0.11)) * rad, c + Vector2(cos(a + 0.11), sin(a + 0.11)) * rad]),
			Color(col, 0.15 * fade))
	for i in 10:
		draw_circle(c, (130.0 - i * 9.0) * u, Color(col, 0.035 * fade))
	# Abzeichen: fliegt von oben ein und federt aus
	var k := _back((_t - 0.15) / 0.55) if _t > 0.15 else 0.0
	if _badge and k > 0.0:
		var side := 200.0 * u * (0.35 + 0.65 * k)
		var drop := (1.0 - clampf((_t - 0.15) / 0.55, 0.0, 1.0)) * -240.0 * u
		var bob := sin(_t * 2.2) * 4.0 * u
		draw_texture_rect(_badge, Rect2(c + Vector2(-side * 0.5, -side * 0.5 + drop + bob), Vector2(side, side)), false, Color(1, 1, 1, fade))
	# Texte
	var bold := MockFonts.font("Fredoka", 700)
	var ta := clampf((_t - 0.55) / 0.3, 0.0, 1.0) * fade
	var y := c.y + 150.0 * u
	_line(bold, "NEUE LIGA!" if new_league else "AUFSTIEG!", y, 38.0 * u, Color(1.0, 0.83, 0.3, ta))
	_line(bold, rank, y + 40.0 * u, 27.0 * u, Color(1.0, 0.97, 0.92, ta))
	if cells > 0:
		_line(bold, "+%d Kampfzellen" % cells, y + 76.0 * u, 20.0 * u, Color(0.49, 0.95, 0.76, ta))
	var ha := clampf((_t - 1.3) / 0.4, 0.0, 1.0) * fade * (0.6 + 0.25 * sin(_t * 3.0))
	_line(MockFonts.font("Nunito", 800), "Tippen zum Weiterspielen", size.y - 70.0 * u, 15.0 * u, Color(1.0, 0.97, 0.92, ha), Color(0, 0, 0, 0))
