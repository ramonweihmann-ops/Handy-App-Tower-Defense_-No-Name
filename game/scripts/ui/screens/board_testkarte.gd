class_name TestMapBoard
extends ComicWindow
## Fenster „Testkarte“ (Werkzeug zum Testen) nach dem Mockup „Testkarte“ (Export ui_mock/testkarte, Zustände main =
## nichts gewählt und an = alles gewählt): Level und Welle mit −10/−1/+1/+10, bis zu drei Champions, Station
## unverwundbar, Schlachtfeld, „Testkarte starten“. Die Wahl steht in menu._test_cfg und bleibt für das nächste Mal.

## Erster Champion-Knopf im Export; die Knöpfe folgen der Reihenfolge von GameData.HERO_IDS
const CHIP0 := 7
const STEPS := {"lvM10": ["level", -10], "lvM1": ["level", -1], "lvP1": ["level", 1], "lvP10": ["level", 10],
	"wvM1": ["wave", -1], "wvP1": ["wave", 1]}


func _init(m: MainMenu) -> void:
	super("testkarte", m)


func _cfg() -> Dictionary:
	var cfg: Dictionary = menu._test_cfg
	cfg["level"] = clampi(int(cfg.get("level", 1)), 1, GameData.LEVEL_COUNT)
	cfg["wave"] = clampi(int(cfg.get("wave", 1)), 1, GameData.waves_in_level(int(cfg["level"])))
	if not cfg.get("heroes") is Array:
		cfg["heroes"] = []
	return cfg


func bind() -> void:
	if menu == null or menu._test_cfg.is_empty():
		return
	var cfg := _cfg()
	var lvl := int(cfg["level"])
	set_text("Level 12 · Frostnebel", L.t("Level %d ·\n%s") % [lvl, GameData.level_name(lvl)])
	fit_text("Level 12 · Frostnebel", 128.0)
	set_text("Welle 3 von 8", L.t("Welle %d von %d") % [int(cfg["wave"]), GameData.waves_in_level(lvl)])
	var chosen: Array = cfg["heroes"]
	set_text("CHAMPIONS (0/3)", L.t("CHAMPIONS (%d/%d)") % [chosen.size(), Battle.MAX_HEROES])
	for k in GameData.HERO_IDS.size():
		var b := _chip(k)
		if b:
			look_like(b, "an" if chosen.has(GameData.HERO_IDS[k]) else "main")
	look_like(button("godFlip"), "an" if bool(cfg.get("god", false)) else "main")
	var f := str(cfg.get("field", ""))
	set_text("wie im Level", "wie im Level" if f == "" or not Battlefields.FIELDS.has(f) else str(Battlefields.FIELDS[f]["name"]))
	fit_text("wie im Level", 220.0)


func _chip(k: int) -> MockButton:
	for mb in buttons():
		if int(mb.info["i"]) == CHIP0 + k:
			return mb
	return null


func handle(b: Dictionary) -> bool:
	var cfg := _cfg()
	var on := str(b.get("on", ""))
	if STEPS.has(on):
		var key: String = STEPS[on][0]
		var hi := GameData.LEVEL_COUNT if key == "level" else GameData.waves_in_level(int(cfg["level"]))
		cfg[key] = clampi(int(cfg[key]) + int(STEPS[on][1]), 1, hi)
		_cfg()
		bind()
		return true
	if on == "h.pick":
		var k := int(b["i"]) - CHIP0
		if k < 0 or k >= GameData.HERO_IDS.size():
			return true
		var id: String = GameData.HERO_IDS[k]
		var chosen: Array = cfg["heroes"]
		if chosen.has(id):
			chosen.erase(id)
		elif chosen.size() < Battle.MAX_HEROES:
			chosen.append(id)
		else:
			menu.toast("Höchstens %d Champions gleichzeitig." % Battle.MAX_HEROES)
			return true
		bind()
		return true
	if on == "godFlip":
		cfg["god"] = not bool(cfg.get("god", false))
		bind()
		return true
	if str(b.get("href", "")) == "Testkarte.dc.html":
		# Schlachtfeld: wie im Level oder ein fertiges Feld, dessen Planet noch nicht geöffnet ist
		var fields: Array = [""] + Battlefields.PREVIEW
		var fi := maxi(0, fields.find(str(cfg.get("field", ""))))
		cfg["field"] = fields[(fi + 1) % fields.size()]
		bind()
		return true
	if is_btn(b, "Testkarte starten"):
		if (cfg["heroes"] as Array).is_empty():
			menu.toast("Bitte mindestens einen Champion wählen.")
			return true
		var m := menu
		close()
		m.close_all_boards()
		m.test_requested.emit(cfg.duplicate(true))
		return true
	return super(b)
