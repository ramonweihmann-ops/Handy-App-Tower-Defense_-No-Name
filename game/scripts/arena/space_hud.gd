class_name SpaceHud
extends SurvivalView
## Anzeige während der Weltraumschlacht (Mockup 24.12.2026): Stufe mit Erfahrungsbalken, Pause, Uhr mit den Marken für
## den zweiten und dritten Helden, besiegte Monster, Boss-Balken, Superfähigkeiten unten rechts, Lenkkreis unter dem Finger.
## Berührungen verteilt SpaceBattle; hier steht nur, wo die Knöpfe liegen.

const DARK := Color(18 / 255.0, 10 / 255.0, 51 / 255.0, 0.82)
const PAUSE := Rect2(14, 69, 44, 44)
const TEMPO := Rect2(66, 69, 50, 44)

var sim: SpaceSim
var hint := true
var call_text := ""
var call_t := 0.0
## Lenkkreis: Mitte (bleibt, wo der Finger aufgesetzt hat) und Auslenkung −1..1; INF = kein Finger
var stick := Vector2.INF
var pull := Vector2.ZERO
var tempo := 1


func _init(sim_: SpaceSim) -> void:
	super()
	sim = sim_
	see_through = true


func _ready() -> void:
	super()
	(get_child(0) as Control).visible = false   # keine Abdunklung
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	super(delta)
	call_t = maxf(0.0, call_t - delta)


func announce(txt: String) -> void:
	call_text = txt
	call_t = 2.2


## Helden mit Superfähigkeit, von unten nach oben
func supers() -> Array:
	return sim.team.filter(func(h: SpaceSim.Pal) -> bool: return int(h.lv["ult"]) > 0)


func super_rect(i: int, n: int) -> Rect2:
	return Rect2(308, 844 - 26 - 66 - (n - 1 - i) * 78, 66, 66)


## Was liegt an dieser Stelle (Bildschirmpunkte)? "pause", "tempo", ein Held oder null
func at(p: Vector2) -> Variant:
	var q: Vector2 = (p - off) / s
	if PAUSE.grow_individual(8, 8, 4, 8).has_point(q):
		return "pause"
	if TEMPO.grow_individual(4, 8, 4, 8).has_point(q):
		return "tempo"
	var l := supers()
	for i in l.size():
		if super_rect(i, l.size()).grow(5).has_point(q):
			return l[i]
	return null


func paint(ci: CanvasItem) -> void:
	if sim.red > 0.0:
		var g := Color(1.0, 0.2, 0.31, clampf(sim.red * 1.6, 0.0, 0.4))
		for r in [Rect2(0, 0, W, 60), Rect2(0, H - 60, W, 60)]:
			box(ci, r, 0, g if r.position.y == 0.0 else Color(g, 0.0), Color(g, 0.0) if r.position.y == 0.0 else g)
	# Erfahrung und Stufe
	var bar := Rect2(38, 42, 338, 17)
	box(ci, bar, 8.5, Color("#120a33"))
	var p := clampf(sim.ep / SpaceData.need(sim.level), 0.0, 1.0)
	if p > 0.01:
		box(ci, Rect2(41, 45, maxf(11.0, 332.0 * p), 11), 5.5, Color("#a5f8ff"), Color("#36c8ee"))
	disc(ci, Vector2(33.5, 50.5), 19.5, Color("#a5f8ff"))
	disc(ci, Vector2(33.5, 50.5), 16.5, Color("#1c4f9e"))
	label(ci, str(sim.level), Rect2(14, 31, 39, 39), 17)
	# Pause
	box(ci, PAUSE, 12, DARK)
	for x in [29.0, 39.0]:
		box(ci, Rect2(x, 82, 5, 18), 2.5, Color.WHITE)
	# Tempo
	box(ci, TEMPO, 12, DARK)
	label(ci, "x%d" % tempo, Rect2(TEMPO.position.x, 74, TEMPO.size.x, 34), 21, TEXT if tempo == 1 else "rgb(255, 211, 103)")
	# Uhr mit Zeitbalken
	box(ci, Rect2(124, 69, 142, 52), 12, DARK)
	label(ci, "BOSS" if sim.boss else MpData.time_text(sim.t), Rect2(124, 71, 142, 32), 27)
	box(ci, Rect2(136, 105, 118, 7), 3.5, Color("#3b2a7c"))
	var tp := clampf(sim.t / SpaceData.END, 0.0, 1.0)
	if tp > 0.03:
		box(ci, Rect2(136, 105, 118 * tp, 7), 3.5, Color("#ffb14a"))
	for j in SpaceData.JOIN:
		box(ci, Rect2(134 + 118 * float(j) / SpaceData.END, 103, 4, 11), 2, Color("#dfa0fc"))
	# besiegte Monster
	var txt := str(sim.kills)
	var w := maxf(50.0, MockPaint.text_width(txt, "Fredoka", 700, 15) + 24.0)
	box(ci, Rect2(376 - w, 69, w, 44), 12, DARK)
	label(ci, txt, Rect2(376 - w, 71, w, 22), 15)
	label(ci, "besiegt", Rect2(376 - w, 91, w, 16), 11, "rgb(203, 194, 240)", "center", "Nunito", 700)
	# Boss
	if sim.boss:
		label(ci, sim.boss_name(), Rect2(14, 126, 362, 20), 15, TEXT, "center", "Fredoka", 700, "0px 2px 0px #1a1238")
		box(ci, Rect2(14, 148, 362, 15), 7.5, Color("#120a33"))
		var bp := clampf(sim.boss.hp / sim.boss.max_hp, 0.0, 1.0)
		if bp > 0.005:
			box(ci, Rect2(17, 151, maxf(9.0, 356.0 * bp), 9), 4.5, Color("#ff9ab0"), Color("#e8355c"))
	if call_t > 0.0:
		label(ci, call_text, Rect2(20, 212, 350, 40), 26, "rgb(255, 185, 198)", "center", "Fredoka", 700, "0px 3px 0px #3d0820")
	if hint:
		_hint(ci)
	var l := supers()
	for i in l.size():
		_super(ci, l[i], super_rect(i, l.size()))
	if stick != Vector2.INF:
		var c: Vector2 = (stick - off) / s
		disc(ci, c, 46, Color(1, 1, 1, 0.12))
		ci.draw_arc(c * s, 46 * s, 0, TAU, 48, Color(1, 1, 1, 0.55), 2.5 * s, true)
		disc(ci, c + pull * 40.0, 20, Color(1, 1, 1, 0.8))


func _hint(ci: CanvasItem) -> void:
	var c := Vector2(195, 688)
	ci.draw_line((c + Vector2(-30, 12)) * s, (c + Vector2(30, 12)) * s, Color(1, 1, 1, 0.6), 4 * s, true)
	for d in [-1.0, 1.0]:
		for y in [-8.0, 8.0]:
			ci.draw_line((c + Vector2(30 * d, 12)) * s, (c + Vector2(21 * d, 12 + y)) * s, Color(1, 1, 1, 0.6), 4 * s, true)
	var f := c + Vector2(sin(t * 3.4) * 16.0, 0)
	disc(ci, f, 15, Color.WHITE)
	ci.draw_arc(f * s, 22 * s, 0, TAU, 32, Color(1, 1, 1, 0.5), 3 * s, true)
	label(ci, "Finger auflegen und ziehen", Rect2(20, 714, 350, 26), 18, TEXT, "center", "Fredoka", 700, "0px 2px 0px #1a1238")


func _super(ci: CanvasItem, h: SpaceSim.Pal, r: Rect2) -> void:
	var c := r.get_center()
	var wait := clampf(h.ult_cd / SpaceSim.ult_wait(h), 0.0, 1.0)
	disc(ci, c, 33, Color("#7a6bc0") if wait > 0.0 else Color("#ffd367"))
	disc(ci, c, 30, Color("#2a1a6b"))
	image(ci, tex("res://ui/karten/%s.webp" % SpaceData.HEROES[h.id]["cards"]["ult"][2]), r.grow(-5))
	if wait > 0.0:
		var pts := PackedVector2Array([c * s])
		var n := maxi(2, ceili(wait * 40.0))
		for i in n + 1:
			var a := -PI * 0.5 + wait * TAU * i / n
			pts.append((c + Vector2(cos(a), sin(a)) * 30.0) * s)
		ci.draw_colored_polygon(pts, Color(14 / 255.0, 6 / 255.0, 44 / 255.0, 0.78))
