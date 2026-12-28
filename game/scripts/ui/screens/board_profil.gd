class_name ProfileBoard
extends ComicWindow
## Fenster „Profil“ nach dem freigegebenen Mockup „Profil“ (Export ui_mock/profil, cfg/profil.json): Spielerbild mit dem
## Rahmen der Liga, Kontoname, Liga und Pokale, „Name ändern“, vier Erfolge (Mehrspieler-Kämpfe, Siege, höchste Liga,
## Bestzeit im Überleben), die Abzeichen der Kometen-Liga (freigegeben 27.12.2026) und der Weg zu den Einstellungen. Der Bereich „Online“ des Mockups kommt erst mit dem
## Online-Modus; der Export nimmt ihn heraus.

## Spielerbild im Mockup: Rundbild 74 Punkte, Rahmen 104 Punkte (Live-Element „av“)
const AVATAR_D := 74.0
const FRAME_D := 104.0
## Abzeichen: Schnitt im Fenster zwischen Erfolgen und Einstellungen, vier je Reihe, höchstens zwei Reihen (neueste zuerst)
const CUT := 581.0
const BADGE_HEAD := 24.0
const BADGE_ROW := 80.0
const BADGES := 8


func _init(m: MainMenu) -> void:
	super("profil", m)


func _ready() -> void:
	super()
	var av := Avatar.new()
	av.board = self
	place("av", av)
	var liga := _icon(_liga_tex(Save.mp_league()))
	place("liga", liga)
	place("liga_best", _icon(_liga_tex(best_league())))
	var got: Array = (Save.space()["badges"] as Array).duplicate()
	got.append_array(Save.event_badges())
	if not got.is_empty():
		got.reverse()
		var b := Badges.new()
		b.board = self
		b.more = maxi(0, got.size() - BADGES)
		b.list = got.slice(0, BADGES)
		var h := BADGE_HEAD + BADGE_ROW * ceilf(b.list.size() / 4.0)
		stretch(CUT, h)
		place_at(b, Rect2(32, CUT - h * 0.5, 326, h))


func bind() -> void:
	set_text("Sonnige Eule 60", Save.account_name())
	fit_text("Sonnige Eule 60", 188.0)
	set_text("Bronze-Liga II", Save.mp_rank_name())
	set_text("140 Pokale", L.t("%s Pokale") % MockScreen.num(Save.trophies()))
	var m := Save.mp()
	var games := int(m["games"])
	var wins := int(m["wins"])
	set_text("12", MockScreen.num(games))
	set_text("Mehrspieler-Kämpfe", "Mehrspieler-\nKampf" if games == 1 else "Mehrspieler-\nKämpfe")
	set_text("3", MockScreen.num(wins))
	set_text("Siege", "Sieg" if wins == 1 else "Siege")
	set_text("Bronze", str(MpData.LEAGUES[best_league()]["name"]).trim_suffix("-Liga"))
	fit_text("Bronze", 96.0)
	set_text("9:12", MpData.time_text(Save.survival_best()) if Save.survival_best() > 0.0 else "–")


## Höchste Liga, die der Spieler je erreicht hat (oder die jetzige, wenn sie höher ist)
static func best_league() -> int:
	return maxi(int(Save.mp().get("best_league", 0)), Save.mp_league())


static func _liga_tex(league: int) -> Texture2D:
	return MpPaint.liga_tex("liga_" + str(MpData.LEAGUES[clampi(league, 0, MpData.LEAGUES.size() - 1)]["id"]))


func _icon(tex: Texture2D) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


## Spielerbild: der erste Champion der Aufstellung im Rundbild, darüber der Rahmen der jetzigen Liga
class Avatar:
	extends Control
	var board: ProfileBoard

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		var sc := board.s
		var c := size * 0.5
		var sq := Save.squad()
		var hero: String = sq[0] if not sq.is_empty() else "dusty"
		MpPaint.avatar(self, c, AVATAR_D * sc, hero, Color(1, 1, 1, 0), 0.1)
		# MpPaint.frame zeichnet den Rahmen 512/326 so groß wie den übergebenen Durchmesser
		MpPaint.frame(self, c, FRAME_D * sc * 326.0 / 512.0, Save.mp_league())


## „DEINE ABZEICHEN“: je Saison das Wappen der höchsten Liga; Saison 0 ist die Zeit vor den Saisons.
## Abzeichen aus Monats-Events (Save.event_badges) stehen davor
class Badges:
	extends Control
	var board: ProfileBoard
	var list: Array = []
	var more := 0
	var _tex: Array[Texture2D] = []   # behalten, solange das Fenster offen ist (sonst zeichnet Godot weiße Flächen)

	func _ready() -> void:
		for e in list:
			_tex.append(load("res://ui/event/%s_logo.webp" % e[0] if e[0] is String else "res://ui/liga/liga_%s.webp" % SpaceData.LEAGUES[int(e[1])]["id"]))
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _line(txt: String, cx: float, y: float, w: float, pt: float) -> void:
		var tw := minf(w, MockPaint.text_width(txt, "Nunito", 800, pt))
		MockPaint.text(board, self, txt, Rect2(cx - tw * 0.5, y, tw, pt * 1.3), "Nunito", 800, pt, "rgb(138, 90, 42)", "")

	func _draw() -> void:
		var sc := board.s
		var head: String = L.t("DEINE ABZEICHEN")
		if more > 0:
			head += L.t(" · %d weitere") % more
		_line(head, 163.0, 2.0, 320.0, 12.0)
		for i in list.size():
			var cx := 40.75 + (i % 4) * 81.5
			var y := BADGE_HEAD + (i / 4) * BADGE_ROW
			draw_texture_rect(_tex[i], Rect2(Vector2(cx - 21.0, y) * sc, Vector2(42, 42) * sc), false)
			if list[i][0] is String:   # Monats-Event: ["zeitlauf", Bereich]
				_line(L.t("Event"), cx, y + 43.0, 80.0, 11.0)
				_line(L.t(str(list[i][0]).capitalize()), cx, y + 57.0, 80.0, 11.0)
				continue
			_line(L.t("Weltraum"), cx, y + 43.0, 80.0, 11.0)
			_line(L.t("Saison %d") % int(list[i][0]) if int(list[i][0]) > 0 else L.t("Vorsaison"), cx, y + 57.0, 80.0, 11.0)
