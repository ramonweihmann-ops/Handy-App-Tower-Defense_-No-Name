extends Node
## Rundgang gegen Sackgassen: öffnet jeden Reiter und jedes Fenster des Menüs, drückt dort jeden Mockup-Knopf einmal und
## meldet, welcher bei „Kommt bald“ endet oder an keinen Empfänger angeschlossen ist. Knöpfe ohne erkennbare Wirkung
## werden nur zur Durchsicht aufgelistet (viele ändern etwas, das von außen nicht messbar ist).
## Kämpfe starten dabei nicht, der Spielstand auf der Platte bleibt unberührt.
## Aufruf: godot --headless --fixed-fps 60 --path game -- --deadends
## Nicht erfasst: Flächen, die ein Bildschirm selbst zeichnet (Heldenkarten, Gebäude im Basislager, Stufen im Battle Pass).

## Erlaubte Sackgassen (Ort · Knopf); leer halten. Ein Eintrag braucht einen Grund als Kommentar.
const ALLOWED: Array[String] = []
## Nicht drücken: fragt den Server im Netz
const SKIP: Array[String] = ["Nach Updates suchen"]

var main: Node
var _frames := 0
var _done := false
var _dead: Array[String] = []
var _loose: Array[String] = []
var _silent: Array[String] = []
var _known: Array[String] = []
var _pressed := 0
var _where := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run()


func _process(_delta: float) -> void:
	_frames += 1
	if _frames > 40000 and not _done:
		print("DEADENDS abgebrochen bei ", _where)
		get_tree().quit()


func _places(m: MainMenu) -> Array:
	var out: Array = []
	out.append(["Reiter Kampf", func() -> void: m.show_tab("kampf")])
	for page in ["angebote", "truhen", "aufladen", "event"]:
		out.append(["Reiter Shop · " + page, func() -> void:
			m.sub_tab["shop"] = page
			m.show_tab("shop")])
	out.append(["Reiter Helden", func() -> void: m.show_tab("sammlung")])
	for page in ["tech", "talente", "munition", "booster"]:
		out.append(["Reiter Upgrades · " + page, func() -> void:
			m.sub_tab["upgrades"] = page
			m.show_tab("upgrades")])
	out.append(["Reiter Basis", func() -> void: m.show_tab("basis")])
	# alle Fenster, für die es scripts/ui/screens/board_<name>.gd gibt
	var dir := DirAccess.open("res://scripts/ui/screens")
	var files: Array[String] = []
	for f in dir.get_files():
		var n := f.trim_suffix(".remap")
		if n.begins_with("board_") and n.ends_with(".gd") and not files.has(n):
			files.append(n)
	files.sort()
	for n in files:
		var slug := n.trim_prefix("board_").trim_suffix(".gd")
		if slug == "testkarte":
			out.append(["Fenster testkarte", func() -> void: m.open_test_map()])
		elif slug == "hinweis":
			out.append(["Fenster hinweis", func() -> void: m.info("Hinweis", "Text")])
			out.append(["Fenster hinweis lang", func() -> void: m.info("Hinweis", "Text", "gems", "Unterzeile")])
		else:
			out.append(["Fenster " + slug, func() -> void: m.open_board(slug + ".dc.html")])
	out.append(["Fenster Battle Pass", func() -> void: m.open_battle_pass()])
	# „Held aufleveln“ mit geöffnetem Fähigkeiten-Fenster (Superfähigkeit und die beiden Kampfkarten)
	for kind in ["supe", "kett", "luft"]:
		out.append(["Held aufleveln · Fähigkeit " + kind, func() -> void:
			m.open_board("Artboard-seqx-c6i2.dc.html")
			(m._boards[-1] as HeroBoard)._open_skill(kind)])
	for view in ["start", "werkstatt", "rangliste"]:
		out.append(["Überleben · " + view, func() -> void: m.open_survival(view)])
	for view in ["start", "wahl", "liga"]:
		out.append(["Weltraumschlacht · " + view, func() -> void: m.open_space(view)])
	out.append(["Challenge", func() -> void: m.open_challenge()])
	for view in ["start", "strecken"]:
		out.append(["Zeitlauf · " + view, func() -> void: m.open_time_run(view)])
	out.append(["Was ist neu?", func() -> void: m.open_news()])
	out.append(["Gebäudefenster", func() -> void:
		m.show_tab("basis")
		m.open_building("01")])
	return out


func _run() -> void:
	while main.get("state") != "menu" or main.get("menu") == null:
		await get_tree().process_frame
	var m: MainMenu = main.menu
	Save.no_write = true
	Tutorial.enabled = false
	Save.data = Save.default_data()
	# Kämpfe sollen nicht starten: die Wünsche des Menüs gehen im Test ins Leere
	for sig in ["play_requested", "test_requested", "mp_requested", "survival_requested", "challenge_requested", "space_requested", "time_run_requested"]:
		for c in m.get_signal_connection_list(sig):
			m.disconnect(sig, c["callable"])
	# Selbstprüfung: ein Knopf ohne Ziel muss bei „Kommt bald“ landen, sonst misst der Rundgang nichts
	m.show_tab("kampf")
	await get_tree().process_frame
	m._toast.text = ""
	(m._mock as MockView).button_pressed.emit({"label": "Gibt es nicht", "href": "", "i": -1})
	if not m._toast.text.to_lower().contains("kommt bald"):
		print("DEADENDS FEHLER Selbstprüfung: Knopf ohne Ziel wird nicht erkannt")
	var places := _places(m)
	for p in places:
		_where = str(p[0])
		await _open(m, p)
		var jobs: Array = []
		var views := _views(m)
		for vi in views.size():
			var v: MockView = views[vi]
			if v.buttons().is_empty():
				continue
			if v.button_pressed.get_connections().is_empty():
				_loose.append("%s (Ansicht %s/%s)" % [p[0], v.screen, v.state])
				continue
			for bi in v.buttons().size():
				jobs.append([vi, bi])
		var p0 := _pressed
		for job in jobs:
			await _open(m, p)
			views = _views(m)
			if int(job[0]) >= views.size():
				continue
			var v: MockView = views[job[0]]
			if int(job[1]) >= v.buttons().size():
				continue
			var b: MockView.MockButton = v.buttons()[job[1]]
			if not b.is_visible_in_tree() or not b.enabled:
				continue
			var name := _name(b)
			if name in SKIP:
				continue
			_where = "%s · %s" % [p[0], name]
			m._toast.text = ""
			var before := _signature(m, v)
			v.button_pressed.emit(b.info)
			_pressed += 1
			await get_tree().process_frame
			var toast: String = m._toast.text
			if toast.to_lower().contains("kommt bald"):
				if _where in ALLOWED:
					if not _where in _known:
						_known.append(_where)
				elif not _where in _dead:
					_dead.append(_where)
			elif _signature(m, v) == before and not _where in _silent:
				_silent.append(_where)
		print("DEADENDS ort %s: ansichten=%d knöpfe=%d gedrückt=%d" % [p[0], views.size(), jobs.size(), _pressed - p0])
	_done = true
	for s in _silent:
		print("DEADENDS ohne erkennbare Wirkung: ", s)
	for s in _known:
		print("DEADENDS bekannte Sackgasse (erlaubt): ", s)
	for s in ALLOWED:
		if not s in _known:
			print("DEADENDS FEHLER erlaubte Sackgasse gibt es nicht mehr, bitte aus der Liste nehmen: ", s)
	for s in _loose:
		print("DEADENDS FEHLER nicht angeschlossen: ", s)
	for s in _dead:
		print("DEADENDS FEHLER Sackgasse: ", s)
	print("DEADENDS orte=%d gedrückt=%d sackgassen=%d bekannt=%d nicht_angeschlossen=%d ohne_wirkung=%d" % [
		places.size(), _pressed, _dead.size(), _known.size(), _loose.size(), _silent.size()])
	get_tree().quit()


## Menü aufräumen, Vorräte auffüllen, Ort öffnen und zwei Bilder warten (Fenster bauen sich beim Einhängen auf)
func _open(m: MainMenu, p: Array) -> void:
	m._success_queue.clear()
	if is_instance_valid(m._success):
		m._success.queue_free()
	m._success = null
	m.close_all_boards()
	m._close_modal()
	Save.data["gold"] = 500000
	Save.data["gems"] = 50000
	Save.data["stars"] = 30
	(p[1] as Callable).call()
	await get_tree().process_frame
	await get_tree().process_frame


## Alle sichtbaren Mockup-Ansichten des offenen Orts: das oberste Fenster, sonst der Reiter
func _views(m: MainMenu) -> Array:
	var root: Node = m._boards[-1] if not m._boards.is_empty() else m._mock
	var out: Array = []
	if root != null and is_instance_valid(root):
		_collect(root, out)
	return out


func _collect(n: Node, out: Array) -> void:
	if n is MockView and (n as MockView).is_visible_in_tree():
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _name(b: MockView.MockButton) -> String:
	var label := str(b.info.get("label", ""))
	if label != "":
		return label
	for t in b.texts():
		if str(t.get("text", "")).strip_edges() != "":
			return "„%s“" % str(t["text"]).strip_edges().replace("\n", " ")
	var href := str(b.info.get("href", ""))
	return href if href != "" else "Knopf %d" % int(b.info.get("i", -1))


## Alles, woran sich von außen eine Wirkung ablesen lässt
func _signature(m: MainMenu, v: Variant) -> String:
	var parts: Array = [m._boards.size(), m.current_tab, str(m.sub_tab), m._toast.text, Save.data.hash(), m.get_child_count(),
		m.selected_level, Save.account]
	if is_instance_valid(v):
		var view: MockView = v
		parts.append(view.state)
		parts.append(view.get_child_count())
		parts.append(view.is_queued_for_deletion())
		var txt := ""
		for b in view.buttons():
			for t in b.texts():
				txt += str(t.get("text", ""))
		parts.append(txt.hash())
	else:
		parts.append("weg")
	return str(parts)
