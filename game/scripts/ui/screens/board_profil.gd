class_name ProfileBoard
extends ComicWindow
## Fenster „Profil“ nach dem freigegebenen Mockup „Profil“ (Export ui_mock/profil, cfg/profil.json): Spielerbild mit dem
## Rahmen der Liga, Kontoname, Liga und Pokale, „Name ändern“, vier Erfolge (Mehrspieler-Kämpfe, Siege, höchste Liga,
## Bestzeit im Überleben) und der Weg zu den Einstellungen. Der Bereich „Online“ des Mockups kommt erst mit dem
## Online-Modus; der Export nimmt ihn heraus.

## Spielerbild im Mockup: Rundbild 74 Punkte, Rahmen 104 Punkte (Live-Element „av“)
const AVATAR_D := 74.0
const FRAME_D := 104.0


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
