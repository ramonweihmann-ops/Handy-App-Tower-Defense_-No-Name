class_name SurvivalBoard
extends SurvivalView
## Modus Überleben im Menü (Mockup vom 02.12.2026): Start mit Bestzeit, Medaillen und Wochenplatz; Werkstatt mit den
## sechs Verbesserungen für Sternensplitter; Rangliste (Woche in der eigenen Gruppe, Bestzeiten aller Kommandanten).
## Geöffnet über die Kachel in „Spielmodi“ (MainMenu.open_survival).

const CELL_ICON := "res://ui/icons/cells.webp"
## Ersatzbilder der Werkstatt, falls ein gemaltes Symbol (ui/ueberleben/werkstatt_<id>.webp) fehlt
const SHOP_ICON := {
	"schild": "res://ui/upgrades_v2/symbol_schild.webp", "plasma": "res://ui/icons/energy.webp",
	"karten": "res://ui/icons/cards.webp", "atem": "res://ui/upgrades_v2/symbol_regeneration.webp",
	"startkarte": "res://ui/upgrades_v2/tal_lernfreude.webp", "bossjaeger": "res://ui/upgrades_v2/tech_crit.webp",
}
const SHOP_COLOR := {"schild": "#2f66e0", "plasma": "#2f9a2a", "karten": "#8a4de0", "atem": "#d8456a",
	"startkarte": "#d99a1a", "bossjaeger": "#c8452a"}

var menu: MainMenu
var view := "start"
var list := "woche"
var _flash := ""
var _flash_t := 0.0


func _init(m: MainMenu, v := "start") -> void:
	super()
	menu = m
	view = v


func _process(delta: float) -> void:
	super(delta)
	_flash_t = maxf(0.0, _flash_t - delta)


func paint(ci: CanvasItem) -> void:
	match view:
		"werkstatt":
			_paint_shop(ci)
		"rangliste":
			_paint_ranks(ci)
		_:
			_paint_start(ci)


func _back() -> void:
	if view == "start":
		menu.close_board(self)
	else:
		view = "start"


# --- Start ----------------------------------------------------------------------------

func _paint_start(ci: CanvasItem) -> void:
	topbar(ci, "ÜBERLEBEN", _back)
	# Titelbild
	var hero := Rect2(16, 70, 358, 192)
	box(ci, hero.grow(2), 18, Color("#6a5ae0"))
	cover(ci, tex("res://ui/ueberleben/titel.webp"), hero)
	# Bestzeit
	var best := Save.survival_best()
	var bm := SurvivalData.medals_for(best) - 1
	var r := Rect2(16, 276, 358, 100)
	card(ci, r)
	image(ci, medal(bm), Rect2(28, 284, 84, 84))
	label(ci, "DEINE BESTZEIT", Rect2(124, 294, 230, 18), 12, MUTED, "left", "Nunito", 800)
	if best > 0.0:
		label(ci, SurvivalData.time_text(best), Rect2(124, 312, 230, 50), 40, TEXT, "left", "Fredoka", 700, SHADOW)
	else:
		label(ci, "Noch kein Lauf", Rect2(124, 316, 230, 40), 26, TEXT, "left")
	# Medaillen als Ziele
	for i in SurvivalData.MEDALS.size():
		var x := 20.0 + i * 59.0
		var got := best >= float(SurvivalData.MEDALS[i])
		image(ci, medal(i), Rect2(x, 388, 52, 52), Color.WHITE if got else Color(0.55, 0.55, 0.65, 0.35))
		label(ci, L.t("%d min") % SurvivalData.medal_minutes(i), Rect2(x - 4, 442, 60, 16), 11, MUTED if got else "rgb(120, 112, 170)", "center", "Nunito", 800)
	# Woche
	var w := Rect2(16, 470, 358, 82)
	card(ci, w)
	var s := Save.surv()
	var now := Time.get_unix_time_from_system()
	var played := int(s["week"]) == SurvivalData.week(now) and int(s["week_games"]) > 0
	label(ci, "DIESE WOCHE", Rect2(32, 484, 200, 18), 12, MUTED, "left", "Nunito", 800)
	if played:
		label(ci, L.t("Platz %d von %d") % [Save.survival_week_rank(), SurvivalData.GROUP], Rect2(32, 504, 200, 32), 22, TEXT, "left")
		label(ci, SurvivalData.time_text(float(s["week_best"])), Rect2(230, 484, 128, 32), 22, TEXT, "right")
	else:
		label(ci, "Noch kein Lauf", Rect2(32, 504, 200, 32), 22, TEXT, "left")
	label(ci, SurvivalData.week_left_text(now), Rect2(200, 518, 158, 20), 12, SHARD, "right", "Nunito", 800)
	# Werkstatt und Rangliste
	btn(ci, Rect2(16, 568, 171, 50), "WERKSTATT", "violet", func() -> void: view = "werkstatt", 18)
	btn(ci, Rect2(203, 568, 171, 50), "RANGLISTE", "violet", func() -> void: view = "rangliste", 18)
	# Start
	var free := Save.survival_free_left()
	var chip_txt := L.t("frei · %d von %d") % [free, SurvivalData.FREE_RUNS] if free > 0 else str(MetaData.CELL_COST)
	var chip_icon := "" if free > 0 else CELL_ICON
	btn(ci, Rect2(16, 640, 358, 72), "START", "green", _start, 30,
		func(c: CanvasItem, cr: Rect2) -> float: return chip(c, cr, chip_txt, chip_icon, "rgb(18, 58, 10)"))
	var note := L.f("Heute noch %d %s, danach %d Kampfzellen je Lauf", [free, "freier Lauf" if free == 1 else "freie Läufe", MetaData.CELL_COST]) \
		if free > 0 else L.t("Freie Läufe für heute verbraucht. Ein Lauf kostet %d Kampfzellen.") % MetaData.CELL_COST
	label(ci, note, Rect2(16, 724, 358, 20), 12, MUTED, "center", "Nunito", 800)
	label(ci, "Alle 3 Minuten stärker. Wie lange hält deine Station?", Rect2(16, 752, 358, 20), 12, MUTED, "center", "Nunito", 800)


func _start() -> void:
	if not Save.survival_can_start():
		menu.open_cells()
		return
	menu.close_board(self)
	menu.survival_requested.emit()


# --- Werkstatt ---------------------------------------------------------------------------

func _paint_shop(ci: CanvasItem) -> void:
	topbar(ci, "WERKSTATT", _back)
	label(ci, "Wirkt nur im Modus Überleben", Rect2(16, 62, 358, 20), 12, MUTED, "center", "Nunito", 800)
	var y := 90.0
	for it in SurvivalData.WORKSHOP:
		_shop_row(ci, it, y)
		y += 106.0
	if _flash_t > 0.0:
		label(ci, _flash, Rect2(16, 730, 358, 24), 15, SHARD, "center")


func _shop_row(ci: CanvasItem, it: Dictionary, y: float) -> void:
	var id: String = it["id"]
	var lvl := Save.survival_shop_level(id)
	var mx := int(it["max"])
	card(ci, Rect2(16, y, 358, 98))
	var own := tex("res://ui/ueberleben/werkstatt_%s.webp" % id)
	if own:
		# gemaltes Symbol (Lieferung Vorlage_Raw/Ueberleben_Bilder_v1), ohne Farbfläche dahinter
		image(ci, own, Rect2(22, y + 11, 76, 76), Color.WHITE if lvl < mx else Color(1, 1, 1, 0.9))
	else:
		box(ci, Rect2(28, y + 17, 64, 64), 16, Color(SHOP_COLOR[id]))
		image(ci, tex(SHOP_ICON[id]), Rect2(34, y + 23, 52, 52))
	label(ci, str(it["name"]), Rect2(104, y + 10, 172, 24), 16, TEXT, "left")
	if lvl > 0:
		label(ci, L.t("Jetzt: ") + SurvivalData.effect_text(id, lvl), Rect2(104, y + 34, 172, 18), 11, MUTED, "left", "Nunito", 800)
	else:
		label(ci, "Noch nicht gebaut", Rect2(104, y + 34, 172, 18), 11, MUTED, "left", "Nunito", 800)
	if lvl < mx:
		label(ci, L.t("Als Nächstes: ") + SurvivalData.effect_text(id, lvl + 1), Rect2(104, y + 51, 172, 18), 11, SHARD, "left", "Nunito", 800)
	else:
		label(ci, "Fertig ausgebaut", Rect2(104, y + 51, 172, 18), 11, GREEN, "left", "Nunito", 800)
	# Stufen
	var pw := minf(14.0, 160.0 / mx - 3.0)
	for k in mx:
		box(ci, Rect2(104 + k * (pw + 3.0), y + 76, pw, 6), 3, Color("#7fe9ff") if k < lvl else Color("#3a3080"))
	# Kaufen
	var price := SurvivalData.price(id, lvl)
	var br := Rect2(284, y + 27, 80, 44)
	if price < 0:
		btn(ci, br, "MAX", "grey", func() -> void: pass, 16)
		return
	var ok := Save.survival_shards() >= price
	btn(ci, br, MockScreen.num(price), "gold" if ok else "grey", func() -> void: _buy(id, price), 15,
		func(c: CanvasItem, cr: Rect2) -> float:
			if c != null:
				shard(c, Rect2(cr.position.x - 4, cr.position.y + 2, 20, 20))
			return 14.0)


func _buy(id: String, price: int) -> void:
	if Save.survival_buy(id):
		Sfx.play("levelup")
		_flash = L.f("%s: Stufe %d", [SurvivalData.item(id)["name"], Save.survival_shop_level(id)])
	else:
		_flash = L.f("Dafür fehlen noch %s Sternensplitter. Die gibt es für jeden Lauf.", MockScreen.num(price - Save.survival_shards()))
	_flash_t = 2.5


# --- Rangliste -----------------------------------------------------------------------------

func _paint_ranks(ci: CanvasItem) -> void:
	topbar(ci, "RANGLISTE", _back, false)
	btn(ci, Rect2(16, 72, 175, 40), "WOCHE", "gold" if list == "woche" else "grey", func() -> void: list = "woche", 16)
	btn(ci, Rect2(199, 72, 175, 40), "BESTZEIT", "gold" if list == "best" else "grey", func() -> void: list = "best", 16)
	var now := Time.get_unix_time_from_system()
	var rows: Array = Save.survival_week_board(now) if list == "woche" else Save.survival_best_board()
	var s := Save.surv()
	var played := int(s["week"]) == SurvivalData.week(now) and int(s["week_games"]) > 0
	var head := L.f("Deine Gruppe: %d mit ähnlicher Kampfkraft · %s", [SurvivalData.GROUP, SurvivalData.week_left_text(now)]) \
		if list == "woche" else "Die besten Zeiten aller Kommandanten"
	label(ci, head, Rect2(16, 120, 358, 20), 12, MUTED, "center", "Nunito", 800)
	var y := 148.0
	var me: Dictionary = {}
	for r in rows:
		if r["me"]:
			me = r
	var shown := 0
	var me_shown := false
	for r in rows:
		# Steht man selbst in der Liste, füllt eine achte Zeile den Platz der unteren eigenen Zeile
		if shown >= (8 if me_shown else 7):
			break
		if r["me"] and (list == "best" and int(r["rank"]) == 0 or list == "woche" and not played):
			continue
		# Steht man selbst unter den ersten sieben, ist die Zeile dort blau und unten nicht noch einmal
		_rank_row(ci, r, y, bool(r["me"]))
		me_shown = me_shown or bool(r["me"])
		y += 58.0
		shown += 1
	# eigener Platz (nur, wenn er nicht schon oben in der Liste steht)
	if me_shown:
		pass
	elif list == "woche" and not played:
		var mr := Rect2(16, 566, 358, 56)
		card(ci, mr, Color("#2f66e0"), Color("#a8c8ff"))
		label(ci, "Spiel einen Lauf, dann stehst du in der Liste.", Rect2(28, 566, 334, 56), 14, TEXT, "center")
	elif not me.is_empty():
		_rank_row(ci, me, 566, true)
	# Belohnung
	var pr := Rect2(16, 640, 358, 76)
	card(ci, pr)
	image(ci, tex("res://ui/liga/saison_truhe.webp"), Rect2(26, 648, 60, 60))
	var txt := ""
	if list == "woche":
		var rank := int(me.get("rank", SurvivalData.GROUP)) if played else 0
		if rank > 0:
			var rw := SurvivalData.week_reward(rank)
			var parts: Array[String] = []
			if int(rw[0]) > 0:
				parts.append("%d Edelsteine" % rw[0])
			if int(rw[1]) > 0:
				parts.append("%d Heldenkarten" % rw[1])
			parts.append("%d Sternensplitter" % rw[2])
			txt = L.f("Am Montag für Platz %d: %s", [rank, ", ".join(PackedStringArray(parts))])
		else:
			txt = "Am Montag gibt es eine Belohnung nach deinem Platz – für Platz 1 sogar 60 Edelsteine."
	else:
		txt = "Die Bestenliste bringt keine Belohnung, nur Ruhm. Deine beste Zeit zählt."
	para(ci, txt, Rect2(96, 652, 266, 60), 13, TEXT)


func _rank_row(ci: CanvasItem, r: Dictionary, y: float, mine: bool) -> void:
	var rr := Rect2(16, y, 358, 52 if not mine or y < 560.0 else 56)
	if mine:
		card(ci, rr, Color("#2f66e0"), Color("#a8c8ff"))
	else:
		card(ci, rr)
	var rank := int(r["rank"])
	label(ci, str(rank) if rank > 0 else "–", Rect2(22, y, 34, rr.size.y), 18, GOLD if rank > 0 and rank <= 3 and not mine else TEXT)
	MpPaint.avatar(ci, Vector2(82, y + rr.size.y * 0.5) * s, 40 * s, str(r["hero"]), Color.WHITE, 2 * s)
	label(ci, str(r["name"]), Rect2(110, y, 150, rr.size.y), 16, TEXT, "left")
	var secs := float(r["secs"])
	label(ci, SurvivalData.time_text(secs) if secs > 0.0 else "–", Rect2(270, y, 92, rr.size.y), 17, TEXT, "right")
	var mi := SurvivalData.medals_for(secs) - 1
	if mi >= 0:
		image(ci, medal(mi), Rect2(286, y + rr.size.y * 0.5 - 15, 30, 30))
