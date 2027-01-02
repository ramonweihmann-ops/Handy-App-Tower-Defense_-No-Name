class_name EnergyBoard
extends ComicWindow
## Fenster „Energie“ nach dem freigegebenen Mockup „Energie“ (Export ui_mock/energie): Stand mit Balken, Zeit bis zur
## nächsten Energie, Regeln, „Auffüllen“ für Edelsteine und (Testwerkzeug, nur mit Save.dev_tools) kostenlos auffüllen;
## ohne das Testwerkzeug ist das Fenster um diese Zeile niedriger. In der Testphase (Save.free_refill) steht statt beidem
## der große Knopf „Kostenlos auffüllen“ (FreeRefillButton).

## Zeile „Testphase: kostenlos auffüllen“ im Mockup: von unter „Auffüllen“ bis über den unteren Rand (Mockup-Punkte)
const TEST_TOP := 592.0
const TEST_END := 630.0
const TEST_BTN := "Testphase: kostenlos auffüllen"

var _bar: NinePatchRect
var _bar_id := ""
var _bar_full := 0.0   # Breite des ganzen Balkens (Mockup-Punkte); das Mockup zeigt ihn zu 40 % gefüllt
var _pad := 0.0        # Rand um den Balken im Bild (Schatten)
var _sec := 0.0
var _ad: AdButton
var _refill_btn: FreeRefillButton


func _init(m: MainMenu) -> void:
	super("energie", m)


func _ready() -> void:
	super()
	var l: Dictionary = _live_info.get("fuellung", {})
	if not l.is_empty():
		var r := live_rect("fuellung")
		var ir: Array = l["img_rect"]
		_bar_full = r.size.x / 0.4
		_pad = r.position.x - float(ir[0])
		_bar = NinePatchRect.new()
		_bar.texture = load("res://ui_mock/energie/" + str(l["img"]))
		# runde Enden (7 Punkte) und der Rand bleiben beim Kürzen, nur die Mitte wird schmaler oder breiter
		var m := roundi((_pad + 7.0) * _bar.texture.get_width() / float(ir[2]))
		_bar.patch_margin_left = m
		_bar.patch_margin_right = m
		_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		place_at(_bar, Rect2(ir[0], ir[1], ir[2], ir[3]))
		_bar_id = str(_placed.find_key(_bar))
	var test_row: bool = Save.dev_tools and not Save.free_refill
	if not test_row:
		var tb := button(TEST_BTN)
		if tb:
			tb.visible = false
		stretch(TEST_END, TEST_TOP - TEST_END)
	if Save.free_refill:
		button("Auffüllen").visible = false
		_refill_btn = FreeRefillButton.make(self)
		place_at(_refill_btn, Rect2(34, 556.5, 322, 51), true)
		_refill_btn.pressed.connect(_fill_free)
	elif Ads.on:
		# freier Platz zwischen Regeln und „Auffüllen“; ohne Testzeile sitzt alles um deren halbe Höhe tiefer
		_ad = AdButton.make("+%d ENERGIE" % AdRules.ENERGY, "")
		place_at(_ad, Rect2(34, 462 + (0.0 if test_row else (TEST_END - TEST_TOP) * 0.5), 322, 60), true)
		_ad.pressed.connect(func() -> void: Ads.video(_refill))
	bind()


func _fill_free() -> void:
	var m := menu
	Save.energy_fill()
	close()
	m.toast("Energie aufgefüllt (Testphase)")
	m.show_tab(m.current_tab)


## Nach dem freiwilligen Video: 5 Energie, geteiltes Tageskontingent mit „Energie zurück“
func _refill(ok: bool) -> void:
	if not ok:
		menu.toast("Gerade ist kein Video da. Versuch es später noch einmal.")
	elif AdRules.use("energie"):
		Save.add("energy", AdRules.ENERGY)
		Save.save_game()
		Sfx.play("reward")
	bind()


func _process(delta: float) -> void:
	super(delta)
	_sec += delta
	if _sec >= 1.0:
		_sec = 0.0
		bind()


func bind() -> void:
	if _ad:
		_ad.visible = AdRules.left("energie") > 0
		_ad.note = L.t("Kurzes Video · noch %d× heute") % AdRules.left("energie")
		_ad.queue_redraw()
	var e := Save.energy()
	var mx := Save.energy_max()
	set_text("12", str(e))
	# „/ 30“ rückt hinter die Zahl
	var t := text_info("12")
	var fs := roundi(float(t["size"]) * 4.0)
	var w := font_of(t, 4.0).get_string_size(str(e), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 4.0
	set_text("/ 30", L.t("/ %d") % mx)
	shift_text("/ 30", w - float(t["lines"][0]["rect"][2]))
	if _bar:
		var r := live_rect("fuellung")
		var f := clampf(float(e) / float(maxi(1, mx)), 0.0, 1.0)
		_bar.visible = f > 0.0
		_live[_bar_id] = Rect2(r.position.x - _pad, r.position.y - _pad, maxf(14.0, _bar_full * f) + _pad * 2.0, r.size.y + _pad * 2.0)
		_layout()
	var next := Save.energy_next()
	set_text("Nächste Energie in 3:12", L.t("Nächste Energie in %d:%02d") % [next / 60, next % 60] if next > 0 else "Deine Energie ist voll")
	put("Jeder Kampf im Abenteuer kostet 5 Energie.", L.t("Jeder Kampf im Abenteuer kostet %d Energie.") % MetaData.ENERGY_COST, 280.0)
	put("Alle 4 Minuten kommt 1 Energie zurück.", L.t("Alle %d Minuten kommt 1 Energie zurück.") % (MetaData.ENERGY_REGEN / 60), 280.0)
	set_text("20", str(MetaData.SHOP_ENERGY_COST))
	set_enabled(button("Auffüllen"), Save.gems() >= MetaData.SHOP_ENERGY_COST)


func handle(b: Dictionary) -> bool:
	var m := menu
	if is_btn(b, "Auffüllen"):
		close()
		m.buy_energy()
		return true
	if is_btn(b, TEST_BTN) and Save.dev_tools:
		_fill_free()
		return true
	return super(b)
