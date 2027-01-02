class_name CellsBoard
extends ComicWindow
## Fenster „Kampfzellen“ (Ausdauer des Mehrspielers) nach den Mockups „Kampfzellen“ und „Kampfzellen · Leer“ (Export
## ui_mock/kampfzellen, Zustände main, aus und leer): heute geschenkt und Vorrat, Regeln, drei Pakete zum Nachladen,
## (Testphase) kostenlos auffüllen. Geht heute kein Kampf mehr, zeigt das Fenster „Für heute aufgebraucht“ mit der Zeit
## bis Mitternacht. In der Testphase (Save.free_refill) steht unten der große Knopf „Kostenlos auffüllen“. Ein Paket, das gerade nicht geht (zu wenig Edelsteine, Vorrat voll), sieht aus wie im Zustand „aus“.

## Zeile „Testphase: kostenlos auffüllen“ (Testwerkzeug, nur mit Save.dev_tools): ohne sie ist das Fenster um den
## Bereich zwischen der Zeile „Höchstens … Zellen“ und dem unteren Rand niedriger (Mockup-Punkte)
const TEST_TOP := 634.0
const TEST_END := 738.0
const TEST_BTN := "Testphase: kostenlos auffüllen"

var _cells: Array[TextureRect] = []
var _sec := 0.0
var _refill_btn: FreeRefillButton


func _init(m: MainMenu) -> void:
	super("kampfzellen", m, "main" if Save.cells_block() == "" else "leer")


func _ready() -> void:
	super()
	for id in ["zelle", "zelle_1", "zelle_2"]:
		var tr := live_image(id)
		if tr:
			_cells.append(tr)
	if Save.free_refill or not Save.dev_tools:
		var tb := button(TEST_BTN)
		if tb:
			tb.visible = false
		if Save.free_refill:
			_refill_btn = FreeRefillButton.make(self)
			place_at(_refill_btn, Rect2(34, 672, 322, 52), true)
			_refill_btn.pressed.connect(_fill_free)
		else:
			stretch(TEST_END, TEST_TOP - TEST_END)
	bind()


func _process(delta: float) -> void:
	super(delta)
	_sec += delta
	if _sec >= 1.0 and state == "leer":
		_sec = 0.0
		_timer()


func bind() -> void:
	var block := Save.cells_block()
	var rules := [
		["Jeder Mehrspieler-Kampf kostet 5 Kampfzellen.", L.t("Jeder Mehrspieler-Kampf kostet %d Kampfzellen.") % MetaData.CELL_COST],
		["Um Mitternacht gibt es 10 geschenkt. Was übrig bleibt, verfällt.", L.t("Um Mitternacht gibt es %d geschenkt. Was übrig bleibt, verfällt.") % MetaData.CELL_DAILY],
	]
	for r in rules:
		put(r[0], r[1], 248.0)
	set_text("Höchstens 100 Zellen passen in den Vorrat.", L.t("Höchstens %d Zellen passen in den Vorrat.") % MetaData.CELL_STOCK_MAX)
	if state == "leer":
		if block == "limit":
			# Tagesgrenze für den Vorrat: Zellen wären noch da, dürfen heute aber nicht mehr eingesetzt werden
			set_text("Für heute aufgebraucht", "Für heute ausgeschöpft")
			fit_text("Für heute aufgebraucht", 222.0)
			write("Morgen gibt es wieder 10 Kampfzellen. Oder du lädst jetzt nach.",
				L.t("Heute hast du alle %d Kämpfe aus dem Vorrat gespielt. Morgen geht es weiter!") % (MetaData.CELL_STOCK_DAY / MetaData.CELL_COST), 222.0)
		else:
			put("Morgen gibt es wieder 10 Kampfzellen. Oder du lädst jetzt nach.",
				L.t("Morgen gibt es wieder %d Kampfzellen. Oder du lädst jetzt nach.") % MetaData.CELL_DAILY, 222.0)
		set_text("0", str(Save.cells_free() + Save.cells_stock()))
		_timer()
	else:
		set_text("10", str(Save.cells_free()))
		set_text("0", str(Save.cells_stock()))
		var f := Save.cells_fights()
		set_text("Das reicht heute noch für 2 Kämpfe.", L.f("Das reicht heute noch für %d %s.", [f, "Kampf" if f == 1 else "Kämpfe"]))
		fit_text("Das reicht heute noch für 2 Kämpfe.", 280.0)
	_packs()


## Zeit bis Mitternacht (dann gibt es neue geschenkte Zellen)
func _timer() -> void:
	var t := Time.get_datetime_dict_from_system()
	var left := 86400 - (int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"]))
	var h := left / 3600
	var mi := (left % 3600) / 60
	set_text("Neue Zellen in 5 Std. 12 Min.", L.t("Neue Zellen in %d Std. %d Min.") % [h, mi] if h > 0 else L.t("Neue Zellen in %d Min.") % maxi(1, mi))


## Pakete: Menge, Kämpfe und Preis aus MetaData.CELL_PACKS; gesperrte Pakete grau mit blasser Zelle
func _packs() -> void:
	for k in MetaData.CELL_PACKS.size():
		var p: Dictionary = MetaData.CELL_PACKS[k]
		var b := _pack_button(k)
		if b == null:
			continue
		var ok := Save.cells_pack_block(k) == ""
		look_like(b, state if ok else "aus")
		b.enabled = ok
		var fights := int(p["cells"]) / MetaData.CELL_COST
		for pair in [[["5 Zellen", "15 Zellen", "50 Zellen"][k], L.t("%d Zellen") % int(p["cells"])],
				[["1 Kampf", "3 Kämpfe", "10 Kämpfe"][k], L.f("%d %s", [fights, "Kampf" if fights == 1 else "Kämpfe"])]]:
			set_text(pair[0], pair[1])
		# Preis steht im Knopf; nach look_like kommen seine Texte aus dem anderen Zustand (andere Nummern)
		for t in b.texts():
			_overrides[int(t["i"])] = str(int(p["gems"]))
		if k < _cells.size():
			_cells[k].modulate.a = 1.0 if ok else 0.55
	_redraw_texts()


func _pack_button(k: int) -> MockButton:
	for mb in buttons():
		if int(mb.info["i"]) == k + 1:
			return mb
	return null


func _fill_free() -> void:
	var m := menu
	Save.cells_fill()
	close()
	m.toast("Kampfzellen aufgefüllt (Testphase)")
	m._refresh_boards()


func handle(b: Dictionary) -> bool:
	var i := int(b.get("i", -1))
	if i >= 1 and i <= MetaData.CELL_PACKS.size():
		var k := i - 1
		var m := menu
		close()
		if Save.cells_buy(k):
			m.celebrate("cells", L.t("+%d Kampfzellen") % int(MetaData.CELL_PACKS[k]["cells"]), Color(0.45, 0.95, 0.75))
		m._refresh_boards()
		return true
	if is_btn(b, TEST_BTN) and Save.dev_tools:
		_fill_free()
		return true
	return super(b)
