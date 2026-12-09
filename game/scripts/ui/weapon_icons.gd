class_name WeaponIcons
extends RefCounted
## Kleine Waffensymbole (Heldenauswahl beim Kampfstart), je Waffenart als SVG im Stil des Mockups
## „Kampf · Heldenauswahl beim Start“: graues Metall mit dunkler Kontur, farbige Akzente.
## Raketenwerfer, Frostpistole und Maschinengewehr stammen aus dem Mockup, die übrigen im selben Stil.
## Seitenverhältnis 22 × 18 (wie im Mockup), Ausgabe als Textur in der gewünschten Breite.

const STROKE := "stroke=\"#2a3048\" stroke-width=\"1.2\" stroke-linejoin=\"round\""
const METAL := "#9aa4b8"

static var _cache := {}


static func svg(family: String) -> String:
	var body := ""
	match family:
		"rocket":
			body = "<rect x=\"6\" y=\"2\" width=\"15\" height=\"6\" rx=\"2\" fill=\"#d9443e\" stroke=\"#5a1410\" stroke-width=\"1.2\"/><rect x=\"6\" y=\"9\" width=\"15\" height=\"6\" rx=\"2\" fill=\"#c8393a\" stroke=\"#5a1410\" stroke-width=\"1.2\"/><circle cx=\"5\" cy=\"5\" r=\"3.2\" fill=\"#ef6a5a\" stroke=\"#5a1410\" stroke-width=\"1.2\"/><circle cx=\"5\" cy=\"5\" r=\"1.3\" fill=\"#3a0a08\"/><circle cx=\"5\" cy=\"12\" r=\"3.2\" fill=\"#ef6a5a\" stroke=\"#5a1410\" stroke-width=\"1.2\"/><circle cx=\"5\" cy=\"12\" r=\"1.3\" fill=\"#3a0a08\"/>"
		"cryo":
			body = "<path d=\"M3 4h14l2 2v3H9l-1 7H4l1-7H3z\" fill=\"%s\" %s/><rect x=\"16\" y=\"5\" width=\"5\" height=\"4\" rx=\"1\" fill=\"#6fe8ff\" stroke=\"#1a5a7a\" stroke-width=\"1\"/>" % [METAL, STROKE]
		"mg":
			body = "<path d=\"M1 9l3-3h12l2-2h3v3h1v2h-5l-2 2h-3l-1 5H7l1-5H4z\" fill=\"%s\" %s/><rect x=\"10\" y=\"10\" width=\"2.5\" height=\"5\" rx=\"1\" fill=\"#5a6478\"/>" % [METAL, STROKE]
		"revolver":
			body = "<path d=\"M2 5h15l3 2v2H10l-1 1-1 6H4l1-6-3-1z\" fill=\"%s\" %s/><circle cx=\"11\" cy=\"7.5\" r=\"2.6\" fill=\"#c8a060\" stroke=\"#5a3a10\" stroke-width=\"1\"/>" % [METAL, STROKE]
		"tesla":
			body = "<path d=\"M3 5h12l2 2v2H9l-1 7H4l1-7H3z\" fill=\"%s\" %s/><path d=\"M18 2l-2 4h3l-3 5\" fill=\"none\" stroke=\"#ffe27a\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>" % [METAL, STROKE]
		"shotgun":
			body = "<path d=\"M1 8h20v3H8l-2 5H2l1-5H1z\" fill=\"%s\" %s/><rect x=\"9\" y=\"5\" width=\"12\" height=\"2.4\" rx=\"1\" fill=\"#7a5a3a\" stroke=\"#3a2410\" stroke-width=\"1\"/>" % [METAL, STROKE]
		"sniper":
			body = "<path d=\"M1 9h21v2H9l-2 5H3l1-5H1z\" fill=\"%s\" %s/><rect x=\"8\" y=\"4\" width=\"8\" height=\"3\" rx=\"1.5\" fill=\"#5a6478\" stroke=\"#2a3048\" stroke-width=\"1\"/><circle cx=\"16.5\" cy=\"5.5\" r=\"1.2\" fill=\"#6fe8ff\"/>" % [METAL, STROKE]
		"flamer":
			body = "<path d=\"M1 8h14v3H8l-2 5H2l1-5H1z\" fill=\"%s\" %s/><path d=\"M15 9.5c2-3 4-2 4-5 2 2 3 4 2 6-1 2-3 2-6-1z\" fill=\"#ff8a2a\" stroke=\"#a83a00\" stroke-width=\"1\" stroke-linejoin=\"round\"/>" % [METAL, STROKE]
		"beam":
			body = "<path d=\"M11 1.5l2.4 5 5.4.6-4 3.7 1.1 5.4L11 13.5l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z\" fill=\"#ffe27a\" stroke=\"#8a5a00\" stroke-width=\"1.2\" stroke-linejoin=\"round\"/>"
		"drone":
			body = "<path d=\"M4 4h9v4H4z\" fill=\"%s\" %s/><path d=\"M8 8v8M5 11h6M5 14h6\" stroke=\"#5a6478\" stroke-width=\"1.6\" stroke-linecap=\"round\"/><circle cx=\"17\" cy=\"7\" r=\"3\" fill=\"#6fe0e8\" stroke=\"#1a5a6a\" stroke-width=\"1\"/>" % [METAL, STROKE]
		"cannon":
			body = "<rect x=\"6\" y=\"4\" width=\"15\" height=\"7\" rx=\"3\" fill=\"%s\" %s/><circle cx=\"7\" cy=\"12\" r=\"4.5\" fill=\"#7a5a3a\" stroke=\"#3a2410\" stroke-width=\"1.2\"/><circle cx=\"7\" cy=\"12\" r=\"1.5\" fill=\"#3a2410\"/>" % [METAL, STROKE]
		"gravity":
			body = "<path d=\"M3 6a3 3 0 0 1 3-3h6a3 3 0 0 1 3 3v6a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3z\" fill=\"#a88aff\" stroke=\"#3a2470\" stroke-width=\"1.2\"/><path d=\"M15 9h6M17 6l3 3-3 3\" fill=\"none\" stroke=\"#ff9a3d\" stroke-width=\"1.8\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"
		"petal":
			# Blüte mit fünf Blättern und goldener Mitte (Lilli wirft Blütenblätter, keine Waffe)
			body = "<g fill=\"#f3ecff\" stroke=\"#3a2470\" stroke-width=\"1.1\"><ellipse cx=\"11\" cy=\"4.3\" rx=\"3\" ry=\"3.4\"/><ellipse cx=\"15.6\" cy=\"7.6\" rx=\"3\" ry=\"3.4\" transform=\"rotate(72 15.6 7.6)\"/><ellipse cx=\"13.8\" cy=\"13\" rx=\"3\" ry=\"3.4\" transform=\"rotate(144 13.8 13)\"/><ellipse cx=\"8.2\" cy=\"13\" rx=\"3\" ry=\"3.4\" transform=\"rotate(216 8.2 13)\"/><ellipse cx=\"6.4\" cy=\"7.6\" rx=\"3\" ry=\"3.4\" transform=\"rotate(288 6.4 7.6)\"/></g><circle cx=\"11\" cy=\"9\" r=\"2.6\" fill=\"#ffd24a\" stroke=\"#8a5a00\" stroke-width=\"1.1\"/>"
		"code":
			# Laptop mit grüner „1“ und „0“ auf dem Bildschirm
			body = "<rect x=\"4\" y=\"2.5\" width=\"14\" height=\"9.5\" rx=\"1.6\" fill=\"#2a2148\" stroke=\"#3a2470\" stroke-width=\"1.2\"/><path d=\"M8 5v4.5M7 6l1-1\" fill=\"none\" stroke=\"#3dff6a\" stroke-width=\"1.5\" stroke-linecap=\"round\"/><ellipse cx=\"13\" cy=\"7.2\" rx=\"1.7\" ry=\"2.2\" fill=\"none\" stroke=\"#3dff6a\" stroke-width=\"1.5\"/><path d=\"M2 13.2h18l-1.4 2.3H3.4z\" fill=\"%s\" %s/>" % [METAL, STROKE]
		"chain":
			# drei Kettenglieder, abwechselnd gedreht
			body = "<g fill=\"none\" stroke=\"#3a2470\" stroke-width=\"3.6\"><ellipse cx=\"5.5\" cy=\"9\" rx=\"3.4\" ry=\"2.6\"/><ellipse cx=\"16.5\" cy=\"9\" rx=\"3.4\" ry=\"2.6\"/></g><g fill=\"none\" stroke=\"%s\" stroke-width=\"1.7\"><ellipse cx=\"5.5\" cy=\"9\" rx=\"3.4\" ry=\"2.6\"/><ellipse cx=\"16.5\" cy=\"9\" rx=\"3.4\" ry=\"2.6\"/></g><rect x=\"7.6\" y=\"7.6\" width=\"6.8\" height=\"2.8\" rx=\"1.4\" fill=\"%s\" %s/>" % [METAL, METAL, STROKE]
		"pistol":
			# Dienstpistole von Mister Smoking: kompakte Pistole, rotes Fadenkreuz vor der Mündung
			body = "<path d=\"M2 4.5h12.5l1.5 1.4V9H9.4l-.9 1.3L7.7 16H3.6l1-6.2H2z\" fill=\"%s\" %s/><rect x=\"4\" y=\"5.6\" width=\"8.5\" height=\"1.5\" rx=\"0.7\" fill=\"#5a6478\"/><g fill=\"none\" stroke=\"#e8324a\" stroke-width=\"1.3\" stroke-linecap=\"round\"><circle cx=\"18.2\" cy=\"7\" r=\"2.3\"/><path d=\"M18.2 3.3v1.6M18.2 9.1v1.6M14.5 7h1.6M20.3 7h1.4\"/></g>" % [METAL, STROKE]
		"bark":
			# Bellos Bellen: kleine Hundeschnauze links, davor drei orange Schallbögen
			body = "<path d=\"M2 6.5c0-2 1.6-3.2 3.6-3.2h2.6c1.4 0 2.4.8 3 2l.9 1.9c.4.8-.2 1.8-1.1 1.8H9.6l-.8 1.8c-.4.9-1.3 1.4-2.3 1.4H5.2C3.4 12.2 2 10.8 2 9z\" fill=\"#e8913a\" stroke=\"#6a3410\" stroke-width=\"1.2\" stroke-linejoin=\"round\"/><circle cx=\"10.6\" cy=\"6.2\" r=\"1.1\" fill=\"#2a1a10\"/><g fill=\"none\" stroke=\"#ff9a3d\" stroke-width=\"1.6\" stroke-linecap=\"round\"><path d=\"M14 5.2a4 4 0 0 1 0 6.4\"/><path d=\"M16.6 3.4a6.6 6.6 0 0 1 0 10\"/><path d=\"M19.2 1.8a9 9 0 0 1 0 13.2\"/></g>"
		"crossbow":
			# Sternensplitter: vierzackiger Kristallstern in Cyan mit goldener Mitte (Jaspas Schüsse)
			body = "<path d=\"M11 0.8 L13.1 6.9 L20.2 9 L13.1 11.1 L11 17.2 L8.9 11.1 L1.8 9 L8.9 6.9 Z\" fill=\"#25bdf2\" stroke=\"#0e4f7a\" stroke-width=\"1.2\" stroke-linejoin=\"round\"/><path d=\"M11 0.8 L13.1 6.9 L11 9 L8.9 6.9 Z M1.8 9 L8.9 6.9 L11 9 Z\" fill=\"#9fe9fd\"/><circle cx=\"11\" cy=\"9\" r=\"1.9\" fill=\"#ffd24a\" stroke=\"#0e4f7a\" stroke-width=\"0.8\"/>"
		_:
			return ""
	return "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"22\" height=\"18\" viewBox=\"0 0 22 18\">%s</svg>" % body


## Textur in Breite w (Pixel); null, wenn es für die Waffenart kein Symbol gibt
static func texture(family: String, w: int) -> Texture2D:
	var key := "%s:%d" % [family, w]
	if _cache.has(key):
		return _cache[key]
	var s := svg(family)
	var tex: Texture2D = null
	if s != "":
		var img := Image.new()
		if img.load_svg_from_string(s, float(w) / 22.0) == OK:
			tex = ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex
