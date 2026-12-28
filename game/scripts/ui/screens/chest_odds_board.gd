class_name ChestOddsBoard
extends ComicWindow
## Fenster „… · Chancen“ nach den Mockups „Truhen-Chancen-Gratis/-Held/-Silber/-Gold“ (Arbeitsfläche „Menü-Entwürfe
## Wurmloch“, 09.12.2026; Export ui_mock/truhen_chancen, ein Zustand je Truhe). Öffnet sich über das „i“ auf jeder Truhe
## im Shop (Seite Truhen). Google Play verlangt vor Käufen mit Zufall, dass die Chancen sichtbar sind.
## Die Zeilen mit den Chancen zeichnet das Spiel (OddsRows) aus denselben Werten, mit denen die Truhen verlost werden
## (MetaData, TabShop), das Fenster wächst oder schrumpft mit ihnen (stretch). Gratis-Truhe: die Anzahl hängt vom
## höchsten Level ab (Einleitung und Zeilen); Heldentruhe: eine Zeile je Held der Aufstellung. Die Einleitung von
## Gratis- und Silbertruhe schreibt das Spiel (Live-Element „intro“), bei Held und Gold steht sie im Bild.

const KINDS := ["gratis", "held", "silber", "gold"]

## Platz für das ganze Fenster: oben und unten je so viel frei (Mockup-Punkte)
const SCREEN_MARGIN := 24.0

var kind := "gold"
var _intro: ComicWindow.TextBlock


func _init(m: MainMenu, kind_ := "gold") -> void:
	kind = kind_ if kind_ in KINDS else "gold"
	super("truhen_chancen", m, kind)


func _ready() -> void:
	super()
	var o := odds(kind, Save.max_level(), _squad_names())
	var rows: Array = o["rows"]
	var rr := live_rect("rows")
	var extra := OddsRows.height(rows.size()) - rr.size.y
	extra = minf(extra, (page_h - SCREEN_MARGIN * 2.0) - frame_height())
	stretch(rr.position.y + rr.size.y * 0.5, extra)
	var oc := OddsRows.new()
	oc.items = rows
	place("rows", oc)
	var foot := _foot_key()
	if foot >= 0:
		put(foot, str(o["foot"]), 318.0)
	if str(o["intro"]) != "" and live_rect("intro").size.x > 0.0:
		_intro = ComicWindow.TextBlock.new()
		_intro.view = self
		_intro.text = str(o["intro"])
		_intro.width = live_rect("intro").size.x
		_intro.line_h = 19.6   # 14 px · 1,4 wie im Mockup
		_intro.relayout()
		place("intro", _intro)
	elif L.lang != "de":
		_flow_intro()


## Einleitung von Helden- und Goldtruhe in anderen Sprachen: Der Edelstein steht fest im Bild, der übersetzte Text
## endet vor ihm („For 150“) und fließt dahinter weiter; das Mockup hat dafür vier einzelne Texte.
func _flow_intro() -> void:
	var parts := []
	for t in data.get("texts", []):
		if float(t["size"]) == 14.0 and float(t["lines"][0]["rect"][1]) < 400.0:
			parts.append(t)
			hide_text(int(t["i"]))
	if parts.size() < 4:
		return
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:
		var first: Array = parts[0]["lines"][0]["rect"]
		var gem_l := float(first[0]) + float(first[2])
		var x := float(parts[1]["lines"][0]["rect"][0])
		var y := float(first[1])
		var left := float(first[0])
		var line_h := 19.6
		for k in parts.size():
			var t: Dictionary = parts[k]
			var font := MockFonts.font(str(t["family"]), int(t["weight"]), 0)
			var fs := roundi(14.0 * s)
			var col := MockFonts.color(str(t["color"]))
			var txt := L.t(str(t["text"])).strip_edges()
			var base := (line_h * s - font.get_height(fs)) * 0.5 + font.get_ascent(fs)
			if k == 0:
				var w0 := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / s
				c.draw_string(font, Vector2(maxf(gem_l - 2.0 - w0, left - 8.0), y) * s + Vector2(0, base), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
				continue
			var space := font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / s
			var glue := txt.left(1) in [".", ",", ":"]   # Satzzeichen ohne Lücke
			for w in txt.split(" ", false):
				var ww := font.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / s
				if glue:
					x -= space
					glue = false
				if x + ww > 354.0:
					x = left
					y += line_h
				c.draw_string(font, Vector2(x, y) * s + Vector2(0, base), w, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
				x += ww + space)
	place_at(c, Rect2(0, 0, W, H), true)


func _squad_names() -> Array:
	var out := []
	for id in Save.squad():
		out.append(str(GameData.HEROES[id]["name"]))
	return out


## Nummer des Textes unter den Zeilen („Jede einzelne Anzahl …“, „Im Schnitt …“)
func _foot_key() -> int:
	for t in data.get("texts", []):
		var s := str(t["text"])
		if s.begins_with("Jede") or s.begins_with("Im Schnitt"):
			return int(t["i"])
	return -1


func handle(_b: Dictionary) -> bool:
	# „Verstanden“ und X schließen (im Mockup führen beide zurück zum Shop)
	close()
	return true


# --- Chancen ------------------------------------------------------------------------------

## Chancen einer Truhe: {"rows": [[Beschriftung, Prozent], …], "foot": Text unter den Zeilen, "intro": Einleitung mit
## „**…**“ (Gratis- und Silbertruhe, sonst ""). max_level und names (Helden der Aufstellung) wie im Spielstand.
static func odds(k: String, max_level: int, names: Array) -> Dictionary:
	match k:
		"gratis":
			var top := MetaData.free_chest_max(max_level)
			var lo := ceili(top * 0.5)   # wie TabShop._free_chest
			var n := top - lo + 1
			return {"rows": bands(lo, top, "Karte", "Karten"),
				"foot": L.f("Jede einzelne Anzahl: 1 zu %d (%s). Jede Karte geht an einen zufälligen freigeschalteten Helden.", [n, pct(100.0 / n)]),
				"intro": L.t("Einmal am Tag gratis: **%d bis %d Heldenkarten**. Je höher dein Level, desto mehr. Jede Anzahl ist gleich wahrscheinlich.") % [lo, top]}
		"held":
			var rows := []
			for nm in names:
				rows.append([str(nm), 100.0 / maxf(1.0, names.size())])
			var hier := "1 Held" if names.size() == 1 else L.t("%d Helden") % names.size()
			return {"rows": rows, "intro": "",
				"foot": L.f("Jede Karte geht mit gleicher Chance an einen Helden deiner Aufstellung (hier %s).", hier)}
		"silber":
			var p: Array = MetaData.SILVER_CHEST_PARTS
			return {"rows": bands(p[0], p[1], "Teil", "Teile"),
				"intro": L.t("Einmal am Tag gratis: **%d bis %d Booster-Teile**. Jede Anzahl ist gleich wahrscheinlich.") % [p[0], p[1]],
				"foot": L.f("Im Schnitt %s Booster-Teile.", dec((p[0] + p[1]) * 0.5))}
		_:
			var g: Array = MetaData.GOLD_CHEST_PARTS
			var n2: int = g[1] - g[0] + 1
			return {"rows": bands(g[0], g[1], "Teil", "Teile"), "intro": "",
				"foot": L.f("Jede einzelne Anzahl: 1 zu %d (%s). Im Schnitt %s Booster-Teile.", [n2, pct(100.0 / n2), dec((g[0] + g[1]) * 0.5)])}


## Gleich wahrscheinliche Anzahlen lo … hi: bis fünf eine Zeile je Anzahl, sonst drei Bereiche (die größeren hinten,
## wie im Mockup 15–19 / 20–24 / 25–30)
static func bands(lo: int, hi: int, one: String, many: String) -> Array:
	var n := hi - lo + 1
	var out := []
	if n <= 5:
		for v in range(lo, hi + 1):
			out.append([L.f("%d %s", [v, one if v == 1 else many]), 100.0 / n])
		return out
	var base := int(n / 3.0)
	var rest := n % 3
	var a := lo
	for k in 3:
		var c := base + (1 if k >= 3 - rest else 0)
		out.append([L.f("%d–%d %s", [a, a + c - 1, many]), 100.0 * c / n])
		a += c
	return out


## Prozent wie im Mockup: genau mit bis zu zwei Stellen (31,25 %, 25 %), sonst eine Stelle (33,3 %)
static func pct(p: float) -> String:
	var r2 := snappedf(p, 0.01)
	var s := "%.1f" % p
	if absf(p - r2) < 0.000001:
		s = ("%.2f" % r2).rstrip("0").trim_suffix(".")
	return L.percent(L.dec(s))


static func dec(x: float) -> String:
	return L.dec(("%.1f" % x).trim_suffix(".0"))


## Zeilen mit Beschriftung, Balken und Prozent wie im Mockup: je 33 Punkte hoch, 10 Punkte Abstand, weiße Karte mit
## Schatten #e8c890, Balken #f1e2bd mit lila Verlauf; die wahrscheinlichste Zeile hell hinterlegt (#fff0c8), wenn
## nicht alle gleich sind.
class OddsRows:
	extends Control
	const W := 318.0
	const ROW_H := 33.0
	const GAP := 10.0
	var items: Array = []

	static func height(n: int) -> float:
		return ROW_H * n + GAP * maxi(0, n - 1)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		if items.is_empty():
			return
		var k := size.x / W
		var hi := 0.0
		var lo := 1000.0
		for it in items:
			hi = maxf(hi, float(it[1]))
			lo = minf(lo, float(it[1]))
		var pitch := (size.y / k + GAP) / items.size()   # gleich verteilt, falls das Fenster gestaucht wurde
		var name_font := MockFonts.font("Nunito", 800)
		var pct_font := MockFonts.font("Fredoka", 700)
		for j in items.size():
			var it: Array = items[j]
			var p := float(it[1])
			var y := j * pitch
			var row := Rect2(0, y, W, ROW_H)
			_box(Rect2(row.position + Vector2(0, 2), row.size), 10.0, Color("#e8c890"), k)
			_box(row, 10.0, Color("#fff0c8") if hi - lo > 0.001 and p >= hi - 0.001 else Color.WHITE, k)
			var cy := y + ROW_H * 0.5
			# Beschriftung (höchstens 92 Punkte breit, sonst kleiner)
			var fs := maxi(1, roundi(13.0 * k))
			var label := str(it[0])
			while fs > 6 and name_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 92.0 * k:
				fs -= 1
			_text(name_font, label, Vector2(10.0, cy), fs, Color("#5a3a1a"), k)
			# Balken
			var track := Rect2(110.0, cy - 5.0, 132.0, 10.0)
			_box(track, 5.0, Color("#f1e2bd"), k)
			var fill := Rect2(track.position, Vector2(track.size.x * clampf(p / 100.0, 0.0, 1.0), track.size.y))
			if fill.size.x > 0.5:
				_grad(fill, 5.0, Color("#b07bff"), Color("#7a3fd0"), k)
			# Prozent rechtsbündig bis 10 Punkte vor dem Rand
			var ps := ChestOddsBoard.pct(p)
			var pfs := maxi(1, roundi(15.0 * k))
			var pw := pct_font.get_string_size(ps, HORIZONTAL_ALIGNMENT_LEFT, -1, pfs).x / k
			_text(pct_font, ps, Vector2(308.0 - pw, cy), pfs, Color("#4a3a7a"), k)

	func _box(r: Rect2, rad: float, col: Color, k: float) -> void:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_corner_radius_all(roundi(rad * k))
		sb.anti_aliasing = true
		sb.corner_detail = 8
		draw_style_box(sb, Rect2(r.position * k, r.size * k))

	## Abgerundeter Balken mit waagerechtem Verlauf (wie linear-gradient(90deg, a, b) über die Breite des Balkens)
	func _grad(r: Rect2, rad: float, a: Color, b: Color, k: float) -> void:
		rad = minf(rad, minf(r.size.x, r.size.y) * 0.5)
		var pts := PackedVector2Array()
		var cols := PackedColorArray()
		var x0 := r.position.x
		var x1 := r.end.x
		var y0 := r.position.y
		var y1 := r.end.y
		var centers := [Vector2(x1 - rad, y0 + rad), Vector2(x1 - rad, y1 - rad), Vector2(x0 + rad, y1 - rad), Vector2(x0 + rad, y0 + rad)]
		for c in 4:
			for s in 7:
				var ang := -PI * 0.5 + c * PI * 0.5 + s * PI * 0.5 / 6.0
				var q: Vector2 = centers[c] + Vector2(cos(ang), sin(ang)) * rad
				if not pts.is_empty() and (pts[pts.size() - 1] - q * k).length() < 0.05:
					continue   # Bögen stoßen aneinander (Balken so hoch wie sein Radius): doppelte Punkte weglassen
				pts.append(q * k)
				cols.append(a.lerp(b, clampf((q.x - x0) / maxf(0.001, r.size.x), 0.0, 1.0)))
		if pts.size() > 2 and (pts[0] - pts[pts.size() - 1]).length() < 0.05:
			pts.remove_at(pts.size() - 1)
			cols.remove_at(cols.size() - 1)
		draw_polygon(pts, cols)

	## Text senkrecht auf der Mitte cy (Mockup-Punkte), x = linke Kante
	func _text(f: Font, t: String, at: Vector2, fs: int, col: Color, k: float) -> void:
		t = L.t(t)
		var base := Vector2(at.x * k, at.y * k + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5)
		draw_string(f, base, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
