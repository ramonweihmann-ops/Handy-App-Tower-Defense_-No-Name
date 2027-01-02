class_name Tutorial
extends CanvasLayer
## Geführter Einstieg (freigegeben am 02.01.2027, „Die ersten zwei Kämpfe führen durch alles“; davor Mockup „Tutorial
## 1–6“): In den ersten zwei Kämpfen kommt jede Erklärung einmal, zwischen den Kämpfen und direkt nach dem zweiten die
## Menüs (Helden aufleveln, Tech-Werft ausbauen, Gebäude ausbauen).
## Kampf 1 (Level 1): Schild, Wellen, Plasma; Karte 1 mit einem zweiten Helden; Welle 2 Energiekern; Karte 2 gestellt
## (Superfähigkeit, gleich antippen); Karte 3 Stufen-Kästchen; Welle 4 Luftschlag; Welle 5 Reparatur.
## Kampf 2 (Level 2): Volta und Kalle helfen aus, Pause und Tempo; Karte 1, 3 und 5 gestellt (Kettenblitz,
## Frostsplitter, Symbiose Frostblitz). Bei gestellten Karten lässt sich nur die leuchtende nehmen, alle anderen sind
## eine echte Wahl. Wer verliert, bekommt denselben Ablauf noch einmal. Regeln: guided(), staged_card(), card_blocked().
##
## Aussehen: Abdunklung mit Lichtkegel auf das Ziel, pulsierende Zeigerhand, Hinweisblase mit Pip
## als Erzähler und „Schritt N von 5“. Bei Pflichtschritten geht nur das Ziel (und „Ohne Hilfe
## spielen“), alles andere ist gesperrt.
##
## Fehlt für einen Schritt Material (Energie, Karten, Gold, Sterne), schenkt das Spiel genau den
## Fehlbetrag, damit der Knopf sicher klappt (freigegeben am 05.11.2026).
## Fortschritt in Save.data["tut"]; „Spielstand zurücksetzen“ startet die Führung neu.
##
## Freiwillige Tipps: nur noch für Dinge, die erst später aufgehen (Challenge, weitere Spielmodi). Schild „Tipp“ und
## unten „Alles klar“, nichts ist gesperrt. Ein Tipp kommt nie wieder, sobald man ihm gefolgt ist (Ziel angetippt) oder
## „Alles klar“ getippt hat; ignoriert erscheint er höchstens TIP_MAX_SHOWS-mal.
## Wer im Tutorial „Ohne Hilfe spielen“ wählt, bekommt auch keine Tipps.
##
## Rundgänge (freigegeben 14.12.2026, Seite „Tutorial-Leitfaden“): Bevor ein neuer Bereich geübt wird,
## stellt Pip ihn in wenigen Stationen vor (Begrüßung, Kampfbildschirm vor der ersten Welle, Hauptmenü
## nach Sieg 1, Upgrades und Basislager nach Sieg 2, Lager im Gebäudefenster). Mehrere Stellen
## leuchten gemeinsam auf, alles andere ist gesperrt; weiter geht es mit dem grünen Knopf,
## „Überspringen“ beendet nur den Rundgang. Die Superfähigkeit wird beim ersten „TIPPEN!“ über einem
## Helden einmal als Pflichtschritt gezeigt; bis dahin ist in der Kartenwahl immer eine Superkarte dabei
## (im ersten geführten Kampf erst ab Karte 2).

const W := 390.0
const H := 844.0
const PAD := 8.0
const BUBBLE_W := 354.0
const GOLD := Color("ffd56a")
const CREAM := Color("fff4d8")
const LILAC := Color("d9d2f0")
const DIM_A := 0.62
## Tempo-Feld oben rechts in der Kampfanzeige (Mockup-Punkte)

## Aus in Prüfbildern und automatischen Tests (dort darf nichts den Bildschirm verdecken)
static var enabled := true
const TIP_ORDER := ["challenge", "spielmodi"]
const TIP_MAX_SHOWS := 2
## Schritte der geführten Kämpfe: Nach einer Niederlage kommen sie noch einmal (fight_starts)
const FIGHT_FLAGS := [[], ["tour_kampf", "card", "core", "ult", "stufe", "luft", "heil"], ["tour_hilfe"]]
## Verstärkung im zweiten Kampf: nur für diesen Kampf, freigeschaltet werden beide mit dem Sieg in Level 2
const GUESTS := ["volta", "kalle"]
## Gestellte Karten: Überschrift und Text („*“ = Superfähigkeit des ersten Helden)
const STAGED := {
	"*": ["Diese Karte bringt eine Superfähigkeit.", "Nimm sie, gleich probieren wir sie aus."],
	"volta:special": ["Jeder Held hat eine Spezialfähigkeit.", "Nimm Voltas Kettenblitz. Gleich brauchen wir ihn."],
	"kalle:special": ["Jetzt ist Kalle an der Reihe.", "Nimm Kalles Frostsplitter. Dann passen beide zusammen."],
	"sym:frostblitz": ["Zwei Kräfte, ein neuer Angriff.", "Voltas Blitz und Kalles Frost verbinden sich."],
}
## Sprechblase in der Kartenwahl: ganz unten, damit Karten und NEHMEN frei bleiben
const CARD_Y := 700.0
## Luftschlag vorstellen: so viele Gegner gleichzeitig auf dem Feld (Prüfbilder setzen es herab)
static var guide_crowd := 4
## Ruhe zwischen zwei Hinweisen im Kampf (Sekunden im Kampf)
const GUIDE_REST := 5.0
## Prüfbild eines Schritts (--tutshot=pfad.png,abschnitt): Spielstand nachstellen, Bild speichern
static var shot_path := ""
static var shot_stage := ""
## Rundgänge: „r-<name>-<station>“, z. B. r-kampf-3 (siehe _shot_want)
const SHOT_KEY := {"start": "play1", "auswahl": "go1", "wahl": "pick", "kern": "core", "karte": "card", "super": "ult",
	"sieg": "result", "reiter": "nav#helden", "heldkarte": "herocard", "aufleveln": "levelup",
	"kampf2": "play4", "tech": "tech", "basis": "base01", "bau": "build01", "fertig": "done",
	"k-super": "staged", "k-stufe": "stufe", "k-luft": "luft", "k-heil": "heil", "k-blitz": "staged", "k-frost": "staged",
	"k-symbiose": "staged", "tipp-spielmodi": "tip:spielmodi", "tipp-challenge": "tip:challenge"}

var main: Node   # main.gd
var _root: Control
var _shade: Shade
var _hand: TextureRect
var _bubble: Bubble
var _step := {}
var _key := ""
var _t := 0.0
var _fade := 0.0
var _prev_state := ""
var _tour_i := {}      # Rundgang -> aktuelle Station (nicht gespeichert: nach einem Neustart von vorn)
var _paused := false   # Kampf für einen Hinweis angehalten
var _focused := false  # Basislager einmal auf die Kommandozentrale gezoomt
var _note := ""        # Geschenk zum aktuellen Schritt („Geschenk: +8 Karten“)
var _gift_key := ""
var _tip := ""          # gerade gezeigter freiwilliger Tipp
var _tip_cool := ""     # nach einem Tipp: auf diesem Bildschirm keinen weiteren zeigen
var _battle_no := 0
var _guide_at := -99.0   # Kampfzeit des letzten Hinweises
var _tex := {}


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_shade = Shade.new()
	_shade.tut = self
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_shade)
	_hand = TextureRect.new()
	_hand.texture = _img("zeigerhand")
	_hand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hand.stretch_mode = TextureRect.STRETCH_SCALE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)
	_bubble = Bubble.new()
	_bubble.tut = self
	_root.add_child(_bubble)
	_root.visible = false


func _img(id: String) -> Texture2D:
	if not _tex.has(id):
		_tex[id] = load("res://ui/tutorial/%s.webp" % id)
	return _tex[id]


# --- Spielstand ---------------------------------------------------------------------------

## Läuft die Führung gerade? (nicht im Test, nicht nach „Ohne Hilfe spielen“ oder dem Abschluss)
static func active() -> bool:
	if not enabled or Save.test_mode:
		return false
	var t = Save.data.get("tut", {})
	return t is Dictionary and not bool(t.get("done", false))


func _tut() -> Dictionary:
	if not Save.data.get("tut") is Dictionary:
		Save.data["tut"] = {}
	return Save.data["tut"]


func _flag(k: String) -> void:
	if bool(_tut().get(k, false)):
		return
	_tut()[k] = true
	Save.save_game()


## Held aus der ersten Heldenauswahl merken (an ihm wird später das Aufleveln gezeigt)
static func note_hero(id: String) -> void:
	if not active():
		return
	var t: Dictionary = Save.data["tut"]
	if str(t.get("hero", "")) == "":
		t["hero"] = id
		Save.save_game()


## Welcher geführte Kampf läuft gerade? 1 oder 2, sonst 0 (Abenteuer Level 1 vor dem ersten, Level 2 vor dem zweiten Sieg)
static func guided(m: Node) -> int:
	if not active() or m.mp or m.hard or m.survival or m.time_run > 0 or m.challenge > 0 or not m.test_run.is_empty():
		return 0
	if m.level == _wins() + 1 and m.level <= 2:
		return m.level
	return 0


## Ein geführter Kampf beginnt (auch noch einmal nach einer Niederlage): alle seine Hinweise wieder von vorn
static func fight_starts(m: Node) -> void:
	if shot_path != "":
		return
	for k in FIGHT_FLAGS[guided(m)]:
		Save.data["tut"].erase(k)


## Gestellte Karte nach dieser Welle (Schlüssel) oder "". Was schon da ist, wird nicht noch einmal gestellt.
static func staged_card(m: Node) -> String:
	var mods := {}
	for h in m.battle.heroes:
		mods[h.id] = h.mods
	match guided(m):
		1:
			if m._card_wave >= 2 and not m.battle.heroes.any(func(h: Hero) -> bool: return h.ult_level() > 0):
				return m.battle.heroes[0].id + ":ult"
		2:
			if not (mods.has("volta") and mods.has("kalle")):
				return ""
			if int(mods["volta"]["special"]) == 0:
				return "volta:special"
			if int(mods["kalle"]["special"]) == 0:
				return "kalle:special" if m._card_wave >= 3 else ""
			if m._card_wave >= 5 and not m.battle.symbioses.has("frostblitz"):
				return "sym:frostblitz"
	return ""


## Diese Karte kommt erst später dran und wird bis dahin nicht ausgelost
static func card_blocked(m: Node, key: String) -> bool:
	match guided(m):
		1:
			return key.ends_with(":ult") and not m.battle.heroes.any(func(h: Hero) -> bool: return h.ult_level() > 0)
		2:
			if key.begins_with("sym:"):
				return not m.battle.symbioses.has("frostblitz")
			if key == "kalle:special":
				return m.battle.heroes.any(func(h: Hero) -> bool: return h.id == "kalle" and int(h.mods["special"]) == 0)
	return false


## Der Spieler hat Luftschlag oder Reparatur selbst entdeckt: dann kommt der Hinweis darauf nicht mehr
static func note_booster(m: Node, id: String) -> void:
	var k := str({"luftangriff": "luft", "medipack": "heil"}.get(id, ""))
	if k != "" and guided(m) == 1:
		Save.data["tut"][k] = true


## Hilfe beenden (Abschluss oder „Ohne Hilfe spielen“)
func finish(no_help := false) -> void:
	_tut()["done"] = true
	if no_help:
		_tut()["no_help"] = true   # auch keine freiwilligen Tipps
	Save.save_game()
	var pick = main.get("_screen") if main else null
	if pick is CardPick:
		(pick as CardPick).only = -1   # gestellte Karte: wieder freie Wahl
	_unpause()
	_show({})


## Freiwillige Tipps erlaubt? (nicht im Test, nicht nach „Ohne Hilfe spielen“)
static func tips_on() -> bool:
	if not enabled or Save.test_mode:
		return false
	var t = Save.data.get("tut", {})
	return t is Dictionary and not bool(t.get("no_help", false))


## Erste Heldenauswahl im geführten Einstieg: dort gibt es keinen Weg zurück ins Menü (die Sprechblase steht an dieser Stelle)
static func first_pick() -> bool:
	if not enabled or _wins() > 0:
		return false
	var t = Save.data.get("tut")
	return not (t is Dictionary and bool(t.get("picked", false)))


## Vor dem ersten Sieg im geführten Einstieg: kein „Neu mischen“ (dort steht die Sprechblase, ein Knopf weniger)
static func first_fight() -> bool:
	return enabled and not Save.test_mode and _wins() == 0


static func _wins() -> int:
	return (Save.data.get("won_levels", []) as Array).size()


static func _held_done() -> bool:
	for id in GameData.HERO_IDS:
		if Save.hero_level(id) > 1:
			return true
	return false


static func _base_done() -> bool:
	var b := Save.base()
	for id in b.keys():
		if int((b[id] as Dictionary).get("level", 1)) > 1:
			return true
	return false


# --- Ablauf ---------------------------------------------------------------------------------

func _process(delta: float) -> void:
	var on := active()
	if main == null or not (on or tips_on()):
		if _root.visible:
			_unpause()
			_show({})
		_tip = ""
		return
	_t += delta
	var st: String = main.state
	if _prev_state == "hero_select" and st == "battle":
		_battle_no += 1
		_guide_at = -99.0
		if on:
			_flag("picked")
			if shot_path == "":
				_tour_i.clear()
	if on and _prev_state == "cards" and st != "cards" and _key in ["card", "stufe"]:
		_flag(_key)
	_prev_state = st
	var step := _resolve() if on else {}
	if step.is_empty():
		step = _ult_step()
	if step.is_empty() and tips_on():
		step = _tip_step()
	elif _tip != "":
		_tip = ""   # ein Pflichtschritt geht vor
	_show(step)
	if shot_path != "":
		_shot(delta)
	if _root.visible:
		_fade = minf(1.0, _fade + delta / 0.2)
		_root.modulate.a = _fade
		_animate()


func _resolve() -> Dictionary:
	var t := _tut()
	var wins := _wins()
	if bool(main.get("mp")) or bool(main.get("hard")):
		return {}
	match str(main.state):
		"hero_select":
			if wins == 0 and not bool(t.get("picked", false)):
				return {"key": "pick", "n": 2, "pose": "winken", "y": 636.0, "mode": "none",
					"title": "Wähle deinen ersten Helden.", "body": "Jeder Held kann die Station schützen."}
		"battle":
			return _battle_step(t, guided(main))
		"cards":
			return _card_step(t, guided(main))
		"result":
			return _result_step(wins)
		"menu":
			return _menu_step(wins)
	return {}


func _battle_step(t: Dictionary, g: int) -> Dictionary:
	var hud: BattleHud = main.hud
	if g == 0 or not main.battle.running:
		return {}
	if g == 2:
		# kurz warten, bis alle drei an ihrem Platz stehen
		return {} if bool(t.get("tour_hilfe", false)) or main.battle.elapsed < 1.0 else _tour("hilfe", _hilfe_stops(hud), {"n": 4, "pause": true})
	if not bool(t.get("tour_kampf", false)):
		return _tour("kampf", _kampf_stops(hud), {"n": 2, "pause": true})
	if _key in ["core", "luft", "heil"]:
		pass   # steht schon: bleibt, bis der Spieler tippt
	elif main.battle.elapsed < _guide_at + GUIDE_REST or _key == "ult":
		return {}
	var wave: int = main.battle.wave
	var foes: int = main.battle.enemies.size()
	if not bool(t.get("core", false)) and wave >= 2 and (_key == "core" or foes > 0):
		# von selbst wäre er erst in Welle 4 voll; beim Kennenlernen ist er in Welle 2 bereit
		main.plasma.fill_core()
		var b := _hud_core(hud)
		if b:
			return {"key": "core", "n": 2, "pose": "zeigen", "target": b.get_global_rect(), "circle": true,
				"mode": "catch", "pause": true, "action": _core_tap,
				"title": "Der Energiekern ist bereit!", "body": "Tippe darauf: Er füllt dein Plasma und deine Helden feuern kurz viel schneller."}
	if not bool(t.get("luft", false)) and (_key == "luft" or wave >= 4 and foes >= guide_crowd or wave >= 5 and foes >= 2):
		var d := _booster_step("luftangriff", "luft", "Viele Gegner auf einmal?", "Probiere den Luftangriff aus.")
		if not d.is_empty():
			return d
	if not bool(t.get("heil", false)) and (_key == "heil" or wave >= 5 and foes > 0):
		return _booster_step("medipack", "heil", "So heilst du deinen Schild.", "Tippe auf die Reparatur.")
	return {}


## Luftschlag oder Reparatur einmal selbst auslösen (Kampf hält an), sobald geladen
func _booster_step(id: String, key: String, title: String, body: String) -> Dictionary:
	var i: int = (main._boosters as Array).find(id)
	var b := _hud_booster(main.hud, i)
	if b == null or float(main._booster_cd[i]) > 0.0:
		return {}
	return {"key": key, "n": 2, "pose": "zeigen", "target": b.get_global_rect(), "circle": true, "mode": "catch", "pause": true,
		"action": _booster_tap.bind(i, key), "title": title, "body": body}


func _booster_tap(i: int, key: String) -> void:
	_unpause()
	_guide_at = main.battle.elapsed
	main._use_booster(i)
	_flag(key)


## Hinweise in der Kartenwahl der geführten Kämpfe: gestellte Karte, erste Karte, Stufen-Kästchen
func _card_step(t: Dictionary, g: int) -> Dictionary:
	var pick = main.get("_screen")
	if g == 0 or not pick is CardPick:
		return {}
	var cp := pick as CardPick
	var n := 2 if g == 1 else 4
	if cp.only >= 0:
		var k := str(cp.cards[cp.only]["key"])
		var txt: Array = STAGED["*"] if k.ends_with(":ult") else STAGED.get(k, ["", ""])
		return {"key": "staged:" + k, "n": n, "pose": "zeigen", "y": CARD_Y, "mode": "none", "glow": true, "hand_at": Vector2(0.88, 0.46),
			"holes": [[cp.screen_rect(cp.slot_rect(cp.only)), 16.0 * cp.s], [cp.screen_rect(CardPick.OK_RECT.grow(4.0)), 18.0 * cp.s]],
			"title": txt[0], "body": txt[1]}
	if g == 1 and not bool(t.get("card", false)):
		return {"key": "card", "n": n, "pose": "zeigen", "y": CARD_Y, "mode": "none",
			"title": "Wähle eine Karte für dein Team.", "body": "Nimm einen Helden oder eine Verbesserung."}
	if g == 1 and not bool(t.get("stufe", false)) and main._card_wave >= 3:
		var level := cp.level_rect()
		return {"key": "stufe", "n": n, "pose": "zeigen", "y": CARD_Y, "mode": "none", "dim": false, "hand": false,
			"holes": [] if level.size == Vector2.ZERO else [[cp.screen_rect(level), 10.0 * cp.s]],
			"title": "Die Kästchen zeigen die Stufe einer Karte.", "body": "Nimmst du sie noch einmal, wird sie stärker."}
	return {}


## Rundgang Kampfbildschirm (vor der ersten Welle, der Kampf wartet)
func _kampf_stops(hud: BattleHud) -> Array:
	return [
		{"holes": [_hole(hud, 4, 526, 382, 32, 10)], "y": 340.0, "t": "Das ist dein Schild.",
			"b": "Erreichen Monster die Mauer, verliert er Kraft. Ist er leer, ist der Kampf verloren."},
		{"holes": [_hole(hud, 58, 6, 260, 55, 15)], "y": 100.0, "t": "Oben siehst du die Wellen.",
			"b": "Übersteh alle Wellen, dann hast du das Level geschafft."},
		{"holes": [_hole(hud, 3, 717, 304, 79, 12), _hole(hud, 310, 717, 77, 111, 12)], "y": 480.0, "hand": false, "t": "Plasma ist eure Munition.",
			"b": "Der Generator füllt die Batterie, deine Helden verbrauchen sie. Die Zahl am Kabel zeigt dir, ob gerade Plasma dazukommt oder weniger wird.",
			"go": "Los geht's!"},
	]


## Zweiter Kampf: die Verstärkung, danach Pause und Tempo (vor der ersten Welle, der Kampf wartet)
func _hilfe_stops(hud: BattleHud) -> Array:
	return [
		{"holes": [_hole(hud, 8, 552, 374, 168, 16)], "y_end": 538.0, "hand": false, "pose": "winken", "t": "Volta und Kalle helfen dir heute aus.",
			"b": "Zu dritt könnt ihr eure Kräfte verbinden."},
		{"holes": [_hole(hud, 7, 9, 50, 51, 15), _hole(hud, 319, 9, 64, 51, 15)], "y": 100.0, "t": "Pause und Tempo.",
			"b": "Links hältst du das Spiel an, dort stellst du auch Musik und Töne ein. Rechts schaltest du auf doppeltes Tempo.",
			"go": "Los geht's!"},
	]


## Superfähigkeit: sobald zum ersten Mal „TIPPEN!“ über einem Helden steht, einmal als Pflichtschritt
## (Kampf hält an). Auch nach dem Tutorial, außer nach „Ohne Hilfe spielen“.
func _ult_step() -> Dictionary:
	if str(main.state) != "battle" or bool(main.get("mp")) or bool(_tut().get("ult", false)) \
			or bool(_tut().get("no_help", false)) or not main.battle.running or main.battle.enemies.is_empty():
		return {}
	var vs := _root.size
	var s := minf(vs.x / W, vs.y / H)
	for h in main.battle.heroes:
		if not (h as Hero).ult_ready():
			continue
		# Held mit „TIPPEN!“ darüber (Schild wie in battle_hud gezeichnet)
		var cam: Camera3D = main.battle.camera
		var o: Vector2 = main._world_container.global_position
		var foot := o + cam.unproject_position(h.global_position)
		var head := o + cam.unproject_position(h.global_position + Vector3(0, h.top_height() + 0.2, 0))
		var top := head.y - 46.0 * s
		var box := Rect2(foot.x - 48.0 * s, top, 96.0 * s, maxf(foot.y + 14.0 * s - top, 96.0 * s))
		var d := {"key": "ult", "pose": "zeigen", "target": box,
			"mode": "catch", "pause": true, "action": _ult_tap.bind(h),
			"title": "Dein Held ist bereit für seine Superfähigkeit!", "body": "Tippe auf ihn."}
		if active():
			d["n"] = [2, 4, 5][clampi(_wins(), 0, 2)]
		else:
			d["chip"] = "Neu"
		return d
	return {}


func _ult_tap(h: Hero) -> void:
	_unpause()
	_guide_at = main.battle.elapsed
	_flag("ult")
	if is_instance_valid(h) and h.activate_ult():
		main.hud.show_banner(L.t(Hero.ULTS[h.family()][0]) + "!")


## Kartenwahl: bis die Superfähigkeit einmal gezeigt wurde, soll eine Superkarte dabei sein (main._roll_cards)
static func ult_card_wanted() -> bool:
	if not enabled or Save.test_mode:
		return false
	var t = Save.data.get("tut", {})
	return t is Dictionary and not bool(t.get("ult", false)) and not bool(t.get("no_help", false))


func _hud_core(hud: BattleHud) -> MockView.MockButton:
	for b in hud.buttons():
		if str(b.info.get("label", "")).begins_with("Energiekern"):
			return b
	return null


func _core_tap() -> void:
	_unpause()
	_guide_at = main.battle.elapsed
	main.plasma.try_manual_pull()
	_flag("core")


## Nach dem Sieg: zurück ins Menü, dort geht es mit dem nächsten Bereich weiter
func _result_step(wins: int) -> Dictionary:
	var r = main.get("_screen")
	if not r is ResultScreen or not (r as ResultScreen).won or wins < 1:
		return {}
	var b := (r as ResultScreen).button("Main.dc.html")
	if b == null:
		return {}
	var n := 3 if wins == 1 else 5
	return {"key": "result%d" % wins, "n": n, "pose": "freuen", "target": b.get_global_rect(), "mode": "pass",
		"title": "Geschafft! Das ist deine Beute.", "body": "Tippe auf Zum Menü."} if wins > 1 else \
		{"key": "result1", "n": 3, "pose": "freuen", "target": b.get_global_rect(), "mode": "pass", "y": 570.0,
		"title": "Geschafft! Die Sterne zeigen, wie gut es lief.",
		"body": "Darunter deine Beute: Gold, Sterne, Pass-Punkte und Heldenkarten. Tippe auf Zum Menü."}


func _menu_step(wins: int) -> Dictionary:
	var menu: MainMenu = main.menu
	if not menu.visible or is_instance_valid(menu._modal) or is_instance_valid(menu._success):
		return {}
	var top: Control = null
	for b in menu._boards:
		if is_instance_valid(b) and not b.is_queued_for_deletion():
			top = b
	var t := _tut()
	if wins == 0:
		if not bool(t.get("tour_start", false)) and top == null and menu._mock is HomeScreen:
			return _tour("start", [{"y": 300.0, "pose": "winken", "t": "Willkommen auf der Station!",
				"b": "Monster kommen durch das Wurmloch. Deine Helden halten sie auf.", "go": "Los geht's"}],
				{"n": 1, "link": "Ohne Hilfe spielen", "skip_all": true})
		return _play_step(menu, top, 1, "Bereit für deinen ersten Einsatz?", "Tippe auf Spielen.", "winken")
	if not _held_done():
		if wins == 1 and not bool(t.get("tour_menu", false)) and top == null and menu._mock is HomeScreen:
			return _tour("menu", _menu_stops(menu._mock), {"n": 3, "after": menu.show_tab.bind("sammlung")})
		return _hero_step(menu, top)
	if wins == 1:
		return _play_step(menu, top, 4, "Teste deinen stärkeren Helden.", "Tippe auf Spielen.", "zeigen")
	if Save.tech_count() == 0:
		return _tech_step(menu, top)
	if not _base_done():
		return _base_step(menu, top)
	if top is BuildingWindow and not bool(t.get("tour_lager", false)):
		var lager := _lager_step(top as BuildingWindow)
		if not lager.is_empty():
			return lager
	if top != null:
		return {}
	return {"key": "done", "n": 5, "pose": "freuen", "mode": "close", "done": true, "y": 150.0, "h": 128.0,
		"title": "Du bist bereit für die Station!", "body": "Viel Spaß bei deinem nächsten Einsatz."}


## Knopf in einem Mockup-Bildschirm über sein Ziel, eingeschränkt auf einen Bereich (Mockup-Punkte)
func _find(view: MockView, href: String, y_min := 0.0, y_max := H) -> MockView.MockButton:
	if view == null:
		return null
	for b in view.buttons():
		var r: Array = b.info.get("rect", [0, 0, 0, 0])
		if str(b.info.get("href", "")) == href and float(r[1]) >= y_min and float(r[1]) <= y_max:
			return b
	return null


func _nav_step(menu: MainMenu, href: String, n: int, title: String, body: String) -> Dictionary:
	var b := _find(menu._mock, href, 740.0)
	if b == null:
		return {}
	return {"key": "nav" + href, "n": n, "pose": "winken", "target": b.get_global_rect(), "mode": "pass",
		"title": title, "body": body}


func _play_step(menu: MainMenu, top: Control, n: int, title: String, body: String, pose: String) -> Dictionary:
	if top is ModesBoard:
		# zweiter Tipp: Die Auswahl ist offen, die Kampagne schon ausgewählt
		return {"key": "go%d" % n, "n": n, "pose": pose, "target": _view_rect(top as ModesBoard, HomeScreen.PLAY.grow_side(SIDE_BOTTOM, 5.7)), "mode": "pass",
			"title": "Deine Kampagne ist schon ausgewählt.", "body": "Tippe noch einmal auf Spielen.", "gift": _gift_energy, "regift": true}
	if top != null:
		return {}
	if not menu._mock is HomeScreen:
		return _nav_step(menu, "#kampf", n, "Weiter geht's!", "Öffne den Reiter Kampf.")
	var b := _find(menu._mock, "#kampf", 600.0, 740.0)
	if b == null:
		return {}
	return {"key": "play%d" % n, "n": n, "pose": pose, "target": b.get_global_rect(), "mode": "pass",
		"title": title, "body": body, "gift": _gift_energy, "regift": true}


func _hero_step(menu: MainMenu, top: Control) -> Dictionary:
	if top is HeroBoard:
		var hb := top as HeroBoard
		var up := hb._btn("levelUp")
		if up == null or Save.hero_level(hb.hero) >= MetaData.HERO_MAX_LEVEL:
			return {}
		return {"key": "levelup:" + hb.hero, "n": 3, "pose": "zeigen", "target": up.get_global_rect(), "mode": "pass",
			"title": "Tippe auf Aufleveln.", "body": "So wird dein Held dauerhaft stärker.",
			"gift": _gift_hero.bind(hb)}
	if top != null:
		return {}
	var m: MockScreen = menu._mock
	if menu.current_tab == "sammlung" and m != null and m.get("_cards") is Dictionary:
		var cards: Dictionary = m.get("_cards")
		var open: Array = m.get("_open")
		var hero := str(_tut().get("hero", ""))
		if not open.has(hero):
			hero = str(open[0]) if not open.is_empty() else ""
		if not cards.has(hero):
			return {}
		var r: Rect2 = cards[hero]
		r.position.y -= float(m.get("_scroll"))
		return {"key": "herocard", "n": 3, "pose": "zeigen", "target": _view_rect(m, r), "mode": "pass",
			"title": "Tippe auf deinen ersten Helden.", "body": "Wir schauen uns seinen Ausbau an."}
	return _nav_step(menu, "#helden", 3, "Dein Held kann stärker werden.", "Öffne den Reiter Helden.")


func _tech_step(menu: MainMenu, top: Control) -> Dictionary:
	if top != null:
		return {}
	if menu.current_tab == "upgrades" and menu._mock is UpgradesTab:
		var u := menu._mock as UpgradesTab
		if u.talents or is_instance_valid(u._ammo):
			return {}
		if not bool(_tut().get("tour_upgrades", false)):
			return _tour("upgrades", _upgrade_stops(u), {"n": 5})
		if Save.tech_state(u.selected) != "open":
			# ein ausbaubares Modul vorauswählen (das günstigste offene)
			for a in MetaData.TECH_AREAS:
				for t in MetaData.tech_in_area(a):
					if Save.tech_state(str(t["id"])) == "open" and Save.tech_state(u.selected) != "open":
						u.set_area(a)
						u.select(str(t["id"]))
			if Save.tech_state(u.selected) != "open":
				return {}
		return {"key": "tech:" + u.selected, "n": 5, "pose": "zeigen", "y": 330.0, "target": _view_rect(u, UpgradesTab.BUILD),
			"mode": "pass", "title": "Tippe auf Ausbauen.", "body": "Diese Verbesserung bleibt dir erhalten.",
			"gift": _gift_tech.bind(u)}
	return _nav_step(menu, "#upgrades", 5, "Jetzt stärken wir die Station.", "Öffne Upgrades.")


func _base_step(menu: MainMenu, top: Control) -> Dictionary:
	if top is BuildingWindow:
		var w := top as BuildingWindow
		var b := w._big_button()
		if w.id != "01" or b == null:
			return {}
		return {"key": "build01", "n": 5, "pose": "zeigen", "target": b.get_global_rect(), "mode": "pass",
			"title": "Baue das Gebäude oder baue es aus.", "body": "Es sammelt mit der Zeit Nachschub.",
			"gift": _gift_base.bind(w)}
	if top != null:
		return {}
	if menu.current_tab == "basis" and menu._mock is BaseTab:
		var map := (menu._mock as BaseTab).map
		if map == null or not map._layout.has("01"):
			return {}
		if not _focused:
			_focused = true
			map.focus("01")
		if not bool(_tut().get("tour_basis", false)):
			return _tour("basis", _basis_stops(menu._mock as BaseTab, map), {"n": 5})
		var r := _building_rect(map, "01")
		return {"key": "base01", "n": 5, "pose": "zeigen", "target": r, "mode": "pass",
			"title": "Tippe auf die Kommandozentrale.", "body": "Hier versorgst du deine Station."}
	return _nav_step(menu, "#basis", 5, "Zeit für dein Basislager.", "Öffne den Reiter Basis.")


## Rundgang Hauptmenü (nach Sieg 1, vor dem Helden)
func _menu_stops(home: MockView) -> Array:
	return [
		{"holes": [_hole(home, 64, 14, 280, 42, 14)], "y": 118.0, "t": "Deine Vorräte.",
			"b": L.t("Jeder Kampf kostet %d Energie, sie lädt sich mit der Zeit wieder auf. Gold und Edelsteine brauchst du für Verbesserungen.") % MetaData.ENERGY_COST},
		{"holes": [_hole(home, 8, 62, 374, 46, 14)], "y": 122.0, "t": "Der Battle Pass.",
			"b": "Mit jedem Sieg sammelst du Pass-Punkte und schaltest hier Belohnungen frei."},
		{"holes": [_hole(home, 318, 192, 66, 246, 16)], "y": 520.0, "t": "Täglich vorbeischauen lohnt sich.",
			"b": "Rechts: tägliche Belohnung, Glücksrad, Missionen und Shop."},
		{"holes": [_hole(home, 2, 196, 106, 306, 16)], "y": 520.0, "t": "Angebote.",
			"b": "Links stehen Sonderangebote. Darunter siehst du den Preis."},
		{"holes": [_hole(home, 6, 762, 378, 82, 16)], "y": 520.0, "t": "Unten wechselst du die Bereiche.",
			"b": "Shop, Helden, Kampf, Upgrades und Basis. Schauen wir uns zuerst deinen Helden an!", "go": "Zu den Helden"},
	]


## Rundgang Upgrades (nach Sieg 2, vor dem Ausbauen)
func _upgrade_stops(u: UpgradesTab) -> Array:
	return [
		{"holes": [_hole(u, 18, 100, 354, 40, 14)], "y": 160.0, "t": "Das ist die Tech-Werft.",
			"b": "Hier verbesserst du die Station dauerhaft, in drei Bereichen: Angriff, Schutz und Technik."},
		{"holes": [_hole(u, 193, 620, 141, 44, 14)], "y": 400.0, "t": "Talente.",
			"b": "Für Sterne aus deinen Siegen bekommst du Talente. Sie helfen dir in jedem Kampf."},
		{"holes": [_hole(u, 55, 670, 138, 42, 14), _hole(u, 197, 670, 138, 42, 14)], "y": 400.0, "t": "Munition und Booster.",
			"b": "Bei Munition machst du dein Plasma stärker. Bei Booster wählst und verbesserst du Helfer wie Luftschlag und Reparatur.",
			"go": "Jetzt ausbauen"},
	]


## Rundgang Basislager (nach Sieg 2, Karte auf die Kommandozentrale gezoomt); Gebäude aus der Karte
func _basis_stops(tab: BaseTab, map: BaseMap) -> Array:
	var s := tab.s
	var b := func(id: String, rad: float) -> Array:
		return [_building_rect(map, id), rad * s]
	return [
		{"holes": [_hole(tab, 90, 52, 210, 70, 16)], "y": 150.0, "pose": "winken", "t": "Willkommen im Basislager!",
			"b": "Hier stehen deine Gebäude. Sie arbeiten für dich, auch wenn du gerade nicht spielst."},
		{"holes": [b.call("01", 26.0)], "y": 150.0, "t": "Die Kommandozentrale.",
			"b": "Sie sammelt Gold. Ihre Stufe bestimmt auch, wie weit du alle anderen Gebäude ausbauen kannst."},
		{"holes": [b.call("04", 22.0), b.call("05", 22.0), b.call("02", 22.0)], "y": 120.0, "t": "Zwei Arten von Gebäuden.",
			"b": "Erzeuger sammeln etwas für dich, etwa Gold, Heldenkarten oder Energie. Verstärker machen dich im Kampf stärker."},
		{"holes": [b.call("07", 20.0), b.call("08", 20.0)], "y": 470.0, "t": "Neue Bauplätze.",
			"b": L.t("Mit weiteren Champions und höheren Leveln schaltest du neue Gebäude frei, %d sind es insgesamt.") % BaseData.BUILDINGS.size()},
		{"holes": [b.call("01", 26.0)], "y": 150.0, "pose": "freuen", "t": "Einsammeln und ausbauen.",
			"b": "Tippe auf ein Gebäude: Dort holst du den Nachschub ab und baust es aus. Probier es gleich mit der Kommandozentrale!",
			"go": "Ausprobieren"},
	]


## Gebäude der Basiskarte auf dem Bildschirm, auf den sichtbaren Kartenteil beschnitten
func _building_rect(map: BaseMap, id: String) -> Rect2:
	var area := map.get_global_rect()
	var lr: Array = map._layout[id]["rect"]
	var r := Rect2(area.position + map._to_screen(Vector2(float(lr[0]), float(lr[1]))), Vector2(float(lr[2]), float(lr[3])) * map._zoom)
	return r.intersection(area)


## Hinweis im Gebäudefenster nach dem Ausbauen: Lager und Abholen (kein Pflichtklick)
func _lager_step(w: BuildingWindow) -> Dictionary:
	var col := w._collect_button()
	if w.id != "01" or col == null:
		return {}
	var s := w.s
	return _tour("lager", [{"holes": [[_view_rect(w, BuildingWindow.BOX).grow(4.0 * s), 14.0 * s],
		[col.get_global_rect().grow(4.0 * s), 14.0 * s]], "y": 230.0,
		"t": "Hier siehst du, wie viel schon im Lager liegt.", "b": "Mit Abholen sammelst du es ein.", "go": "Alles klar"}],
		{"n": 5, "link": ""})


## Loch eines Rundgangs: Rechteck in Mockup-Punkten einer Ansicht und Eckenradius
func _hole(v: MockView, x: float, y: float, w: float, h: float, r: float) -> Array:
	return [_view_rect(v, Rect2(x, y, w, h)), r * v.s]


# --- Rundgänge -------------------------------------------------------------------------------

## Station eines Rundgangs als Schritt. stops: [{holes: [[Rect2, Radius]], y, t, b, pose?, go?}];
## extra ergänzt den Schritt (n, pause, link, after = was nach der letzten Station passiert)
func _tour(tour: String, stops: Array, extra := {}) -> Dictionary:
	var i := clampi(int(_tour_i.get(tour, 0)), 0, stops.size() - 1)
	var st: Dictionary = stops[i]
	var last := i == stops.size() - 1
	var holes: Array = st.get("holes", [])
	var d := {"key": "tour:%s:%d" % [tour, i], "tour": tour, "idx": i, "count": stops.size(), "mode": "tour",
		"holes": holes, "hand": not holes.is_empty() and bool(st.get("hand", true)), "title": st["t"], "body": st["b"],
		"pose": str(st.get("pose", "freuen" if last and stops.size() > 1 else "zeigen")),
		"go": str(st.get("go", "Fertig" if last else "Weiter"))}
	for k in ["y", "y_end"]:   # Lage der Blase: Oberkante oder Unterkante
		if st.has(k):
			d[k] = float(st[k])
	d.merge(extra, true)
	return d


## Grüner Knopf: nächste Station, nach der letzten ist der Rundgang erledigt
func tour_next() -> void:
	var tour := str(_step.get("tour", ""))
	if tour == "":
		return
	Sfx.play("click")
	var i := int(_step.get("idx", 0)) + 1
	if i < int(_step.get("count", 1)):
		_tour_i[tour] = i
		return
	var after = _step.get("after")
	_tour_end(tour)
	if after is Callable:
		(after as Callable).call()


## „Überspringen“: nur dieser Rundgang ist erledigt (bei der Begrüßung: „Ohne Hilfe spielen“)
func tour_skip() -> void:
	var tour := str(_step.get("tour", ""))
	if tour == "":
		return
	if bool(_step.get("skip_all", false)):
		finish(true)
		return
	_tour_end(tour)


func _tour_end(tour: String) -> void:
	_tour_i.erase(tour)
	_flag("tour_" + tour)
	_show({})


## Rechteck in Mockup-Punkten einer Ansicht -> Bildschirm
func _view_rect(v: MockView, r: Rect2) -> Rect2:
	var p := v.get_global_rect().position
	return Rect2(p + v.to_screen(r.position), r.size * v.s)


# --- Freiwillige Tipps ---------------------------------------------------------------------

func _tips() -> Dictionary:
	var t := _tut()
	if not t.get("tips") is Dictionary:
		t["tips"] = {}
	return t["tips"]


## Noch zeigen? -1 = erledigt (befolgt oder „Alles klar“), sonst Zahl der Auftritte
func _tip_open(id: String) -> bool:
	var n := int(_tips().get(id, 0))
	return n >= 0 and n < TIP_MAX_SHOWS


## Wo wir gerade sind (ein Tipp pro Ort; derselbe Kampf zählt als ein Ort)
func _ctx() -> String:
	var st := str(main.state)
	if st in ["battle", "cards", "paused"]:
		return "battle:%d" % _battle_no
	if st == "menu":
		return "menu:%s:%d" % [main.menu.current_tab, main.menu._boards.size()]
	return st


func _tip_end(done: bool) -> void:
	if _tip == "":
		return
	if done:
		_tips()[_tip] = -1
		Save.save_game()
	_tip = ""
	_tip_cool = _ctx()


## „Alles klar“ in der Tipp-Blase
func tip_close() -> void:
	_tip_end(true)
	_show({})


func _tip_step() -> Dictionary:
	if _tip != "":
		var cur := _tip_def(_tip, true)
		if cur.is_empty():
			_tip_end(false)       # Bildschirm gewechselt: später noch einmal
		elif bool(cur.get("followed", false)):
			_tip_end(true)        # befolgt: nie wieder
		else:
			return cur
		return {}
	var ctx := _ctx()
	if _tip_cool != "":
		if ctx == _tip_cool:
			return {}
		_tip_cool = ""
	for id in TIP_ORDER:
		if not _tip_open(id):
			continue
		var st := _tip_def(id, false)
		if st.is_empty() or bool(st.get("followed", false)):
			continue
		_tip = id
		_tips()[id] = int(_tips().get(id, 0)) + 1
		Save.save_game()
		return st
	return {}


func _tip_dict(id: String, target: Rect2, title: String, body: String, pose := "zeigen", circle := false) -> Dictionary:
	return {"key": "tip:" + id, "tip": true, "pose": pose, "target": target, "circle": circle, "mode": "none",
		"dim": false, "title": title, "body": body}


## Ein Tipp: Ziel und Texte, oder {} wenn er hier gerade nicht passt. keep: läuft schon (Auslöser egal),
## dann meldet "followed", ob der Spieler ihm gefolgt ist.
func _tip_def(id: String, keep: bool) -> Dictionary:
	# erst nach dem Tutorial, im Menü und ohne offenes Fenster
	if active() or str(main.state) != "menu":
		return {}
	var menu: MainMenu = main.menu
	if not menu.visible or is_instance_valid(menu._modal) or is_instance_valid(menu._success):
		return {}
	var top: Control = null
	for b in menu._boards:
		if is_instance_valid(b) and not b.is_queued_for_deletion():
			top = b
	# Auslöser und Fenster (Teil des Skriptnamens); beide zeigen auf den großen Spielen-Knopf
	var spec := {}
	match id:
		"challenge":
			# neuer Modus (22.12.2026): mit Abdunklung und Schild „Neu“, sobald er offen ist und noch keine Kiste gespielt wurde
			spec = {"board": "spielmodi", "on": Save.challenge_unlocked() and int(Save.chal()["games"]) == 0,
				"title": "Schau mal, die Challenge ist da!", "body": "Knacke drei Kisten auf jedem Planeten.", "pose": "winken", "new": true}
		"spielmodi":
			spec = {"board": "spielmodi", "on": _wins() >= 5 and int(Save.mp()["games"]) == 0,
				"title": "Lust auf eine neue Herausforderung?", "body": "Hier findest du weitere Spielmodi.", "pose": "winken"}
		_:
			return {}
	if top != null:
		var path := str(top.get_script().resource_path) if top.get_script() else ""
		if keep and path.contains("board_" + str(spec["board"])):
			return {"followed": true}
		return {}
	if keep and not bool(spec["on"]):
		return {"followed": true}
	if not bool(spec["on"]) or not menu._mock is HomeScreen:
		return {}
	var hb: MockView.MockButton = _find(menu._mock, "#kampf", 600.0, 740.0)
	if hb == null:
		return {}
	var tip := _tip_dict(id, hb.get_global_rect(), spec["title"], spec["body"], str(spec.get("pose", "zeigen")))
	if spec.has("new"):
		tip["dim"] = true
		tip["chip"] = "Neu"
	return tip


func _hud_booster(hud: BattleHud, i: int) -> MockView.MockButton:
	if i < 0 or i > 1:
		return null
	var pre: String = ["Luftschlag", "Reparatur"][i]
	for b in hud.buttons():
		if str(b.info.get("label", "")).begins_with(pre):
			return b
	return null


# --- Prüfbilder ------------------------------------------------------------------------------

## Spielstand für einen Abschnitt nachstellen (nur für Prüfbilder, wird nicht gespeichert)
static func setup_stage(stage: String) -> void:
	Save.test_mode = false
	Save.data = Save.default_data()
	Save.mark_daily(MainMenu.DAILY_OFFER_KEY)   # das Tagesangebot würde den Hinweis verdecken
	if stage.begins_with("tipp-"):
		_setup_tip(stage.trim_prefix("tipp-"))
		return
	var wins := 0
	var tour := ""   # Rundgang, der im Bild zu sehen sein soll (alle anderen gelten als gesehen)
	var second := shot_second(stage)
	if stage.begins_with("r-"):
		tour = stage.get_slice("-", 1)
		stage = {"start": "start", "kampf": "kern", "hilfe": "kampf2", "menu": "reiter", "upgrades": "tech", "basis": "basis",
			"lager": "fertig"}.get(tour, stage)
	match stage:
		"reiter", "heldkarte", "aufleveln", "kampf2":
			wins = 1
		"tech", "basis", "bau", "fertig":
			wins = 2
	if second:
		wins = 1
	for n in range(1, wins + 1):
		Save.data["won_levels"].append("N%d" % n)
	Save.data["max_level"] = wins + 1
	var hero: String = Save.squad()[0]
	var t := {"hero": hero}
	for k in ["start", "kampf", "hilfe", "menu", "upgrades", "basis", "lager"]:
		if k != tour:
			t["tour_" + k] = true
	if stage not in ["start", "wahl"]:
		t.merge({"picked": true})
	if stage not in ["start", "wahl", "kern"]:
		t["core"] = true
	if stage not in ["start", "wahl", "kern", "karte"]:
		t["card"] = true
	if stage not in ["super", "k-super"]:
		t["ult"] = true
	if stage == "k-heil":
		t["luft"] = true
	guide_crowd = 1
	Save.data["tut"] = t
	if stage == "kampf2" or second or wins >= 2:
		Save.data["heroes"][hero]["level"] = 2
	if stage in ["basis", "bau", "fertig"]:
		Save.data["tech"] = ["shield1"]
	if stage == "fertig":
		Save.base()["01"] = {"level": 2, "stock": 40.0, "time": int(Time.get_unix_time_from_system())}


## Prüfbild im zweiten geführten Kampf (Level 2)?
static func shot_second(stage: String) -> bool:
	return stage in ["k-blitz", "k-frost", "k-symbiose"] or stage.begins_with("r-hilfe")


## Tipp-Prüfbild: Tutorial erledigt, alle anderen Tipps schon gesehen, Auslöser erfüllt
static func _setup_tip(id: String) -> void:
	var wins := 5
	for n in range(1, wins + 1):
		Save.data["won_levels"].append("N%d" % n)
	Save.data["max_level"] = wins + 1
	var tips := {}
	for o in TIP_ORDER:
		if o != id:
			tips[o] = -1
	Save.data["tut"] = {"done": true, "tips": tips, "ult": true}
	if id == "challenge":
		Save.data["max_level"] = 12

var _shot_t := 0.0


func _shot(delta: float) -> void:
	_shot_t += delta
	var st := str(main.state)
	if st == "hero_select" and shot_stage != "wahl" and main.get("_screen") != null:
		main._on_hero_picked(Save.squad()[0])
	elif st == "menu" and shot_stage == "auswahl" and _key.begins_with("play1"):
		main.menu.open_board("Spielmodi.dc.html")
	elif st == "battle" and main.battle.elapsed > 2.0:
		match shot_stage:
			"kern":
				main.battle.wave = 2
				main.plasma._manual_cd = 0.0
			"k-luft", "k-heil":
				main.battle.wave = 4 if shot_stage == "k-luft" else 5
				for i in main._booster_cd.size():
					main._booster_cd[i] = 0.0
			"karte", "k-super", "k-stufe", "k-blitz", "k-frost", "k-symbiose":
				var guest := func(i: int) -> Dictionary: return main.battle.heroes[i].mods
				if shot_stage in ["k-frost", "k-symbiose"]:
					guest.call(1)["special"] = 1
				if shot_stage == "k-symbiose":
					guest.call(2)["special"] = 1
				if shot_stage == "k-stufe":
					guest.call(0)["ult"] = 1
					guest.call(0)["damage"] = 1
				main._card_wave = {"k-super": 2, "k-stufe": 3, "k-frost": 3, "k-symbiose": 5}.get(shot_stage, 1)
				main.pending_levelups = 1
				main._open_card_pick()
			"sieg":
				main._on_level_won()
			"super":
				var h: Hero = main.battle.heroes[0]
				h.mods["ult"] = 1
				h._ult_cd = 0.0
	var want: String = SHOT_KEY.get(shot_stage, "?")
	if shot_stage.begins_with("r-"):
		# Rundgang: gleich zur gewünschten Station springen
		var tour := shot_stage.get_slice("-", 1)
		var idx := maxi(0, int(shot_stage.get_slice("-", 2)) - 1) if shot_stage.get_slice_count("-") > 2 else 0
		_tour_i[tour] = idx
		want = "tour:%s:%d" % [tour, idx]
	if (_key.begins_with(want) and _t > 0.6) or _shot_t > 60.0:
		get_viewport().get_texture().get_image().save_png(shot_path)
		print("BILD gespeichert: ", shot_path, "" if _key.begins_with(want) else " (Schritt %s nicht erreicht, jetzt: %s)" % [want, _key])
		shot_path = ""
		get_tree().quit()


# --- Geschenke: genau der Fehlbetrag ---------------------------------------------------------

func _gift_energy() -> Array:
	var need := MetaData.ENERGY_COST - Save.energy()
	if need <= 0:
		return []
	Save.add("energy", need)
	main.menu._refresh_top()
	return [L.t("+%d Energie") % need]


func _gift_hero(hb: HeroBoard) -> Array:
	var id := hb.hero
	var lvl := Save.hero_level(id)
	var parts := []
	var cards := MetaData.hero_cards_needed(lvl) - Save.hero_cards(id)
	if cards > 0:
		Save.add_hero_cards(id, cards)
		parts.append("+%d Karten" % cards)
	var gold := MetaData.hero_gold_needed(lvl) - Save.gold()
	if gold > 0:
		Save.add("gold", gold)
		parts.append("+%d Gold" % gold)
	if not parts.is_empty():
		hb.refresh()
	return parts


func _gift_tech(u: UpgradesTab) -> Array:
	var gold := int(MetaData.tech(u.selected).get("cost", 0)) - Save.gold()
	if gold <= 0:
		return []
	Save.add("gold", gold)
	u.refresh()
	return [L.t("+%d Gold") % gold]


func _gift_base(w: BuildingWindow) -> Array:
	var c := BaseData.upgrade_cost(w.id, Save.base_level(w.id))
	var parts := []
	var gold := int(c[0]) - Save.gold()
	if gold > 0:
		Save.add("gold", gold)
		parts.append("+%d Gold" % gold)
	var stars := int(c[1]) - Save.stars()
	if stars > 0:
		Save.add("stars", stars)
		parts.append("+%d Sterne" % stars)
	if not parts.is_empty() and w.has_method("refresh"):
		w.refresh()
	return parts


# --- Anzeige ----------------------------------------------------------------------------------

func _unpause() -> void:
	if _paused:
		_paused = false
		if main and str(main.state) == "battle":
			get_tree().paused = false


func _show(step: Dictionary) -> void:
	var key := str(step.get("key", ""))
	if key != _key:
		if shot_path != "":
			print("TUT schritt: ", key, " zustand ", main.state)
		_key = key
		_fade = 0.0
		_t = 0.0
		if not bool(step.get("pause", false)):
			_unpause()
		_note = ""
	# Geschenk beim Erscheinen des Schritts; Energie auch später noch (sie kann inzwischen fehlen)
	if step.has("gift") and (key != _gift_key or bool(step.get("regift", false))):
		_gift_key = key
		var parts: Array = (step["gift"] as Callable).call()
		if not parts.is_empty():
			_note = L.t("Geschenk: ") + ", ".join(parts)
	if bool(step.get("pause", false)) and not _paused:
		_paused = true
		get_tree().paused = true
	step["note"] = _note
	_step = step
	_root.visible = key != ""
	if key == "":
		_shade.mode = "none"
		return
	var vs := _root.size
	var s := minf(vs.x / W, vs.y / H)
	var off := (vs - Vector2(W, H) * s) * 0.5
	var target: Rect2 = step.get("target", Rect2())
	var circle := bool(step.get("circle", false))
	# Löcher: im Rundgang mehrere vorgegeben ([Rechteck, Eckenradius]), sonst das Ziel mit Rand
	var holes: Array = []
	if step.has("holes"):
		holes = step["holes"]
		if target.size == Vector2.ZERO and not holes.is_empty():
			target = holes[0][0]
	elif target.size != Vector2.ZERO:
		if circle:
			var rr := target.size.x * 0.5 + PAD * s
			var hole := Rect2(target.get_center() - Vector2(rr, rr), Vector2(rr, rr) * 2.0)
			holes = [[hole, rr]]
		else:
			holes = [[target.grow(PAD * s), 24.0 * s]]
	var has_target := target.size != Vector2.ZERO
	_shade.mode = str(step.get("mode", "pass"))
	_shade.set_holes(holes,
		DIM_A * (0.75 if _shade.mode == "close" else 1.0) if bool(step.get("dim", true)) else 0.0, 2.0 * s,
		s if bool(step.get("tip", false)) or bool(step.get("glow", false)) else 0.0)
	# Hinweisblase: über dem Ziel, wenn es in der unteren Hälfte liegt, sonst darunter
	var d := Rect2((target.position - off) / s, target.size / s)
	_bubble.setup(step, s)
	var bh := maxf(float(step.get("h", 112.0)), _bubble.needed_h())
	var flip := has_target and d.end.y > 770.0
	var by := 150.0
	if step.has("y"):
		by = minf(float(step["y"]), H - 8.0 - bh)   # lange Sprachen: nie unten aus dem Bild
	elif step.has("y_end"):
		by = float(step["y_end"]) - bh
	elif has_target:
		if d.get_center().y > 422.0:
			by = d.position.y - PAD - 12.0 - bh - (40.0 if flip else 0.0)
		else:
			by = d.end.y + PAD + 20.0
	_bubble.position = off + Vector2(18.0, by) * s
	_bubble.size = Vector2(BUBBLE_W, bh) * s
	_bubble.bh = bh
	# Zeigerhand: Fingerspitze rechts im Ziel; am unteren Rand von oben (gespiegelt)
	_hand.visible = has_target and bool(step.get("hand", true))
	if _hand.visible:
		var hs := 50.0 * s
		var tip: Vector2
		_hand.flip_h = false
		if step.has("hand_at"):
			# feste Stelle im Ziel (Anteil), damit die Hand keine Schrift verdeckt
			tip = target.position + target.size * (step["hand_at"] as Vector2)
			_hand.flip_v = false
			_hand.pivot_offset = Vector2(0.14, 0.1) * hs
		elif flip:
			tip = target.position + Vector2(target.size.x * 0.5 + target.size.x * 0.3, target.size.y * 0.2)
			_hand.flip_v = true
			_hand.pivot_offset = Vector2(0.14, 0.9) * hs
		elif d.get_center().x > 300.0:
			# am rechten Rand: gespiegelt von links, Finger zeigt nach rechts oben
			tip = target.position + Vector2(target.size.x * 0.3, target.size.y * 0.63)
			_hand.flip_v = false
			_hand.flip_h = true
			_hand.pivot_offset = Vector2(0.86, 0.1) * hs
		else:
			tip = Vector2(target.end.x - minf(59.0 * s, target.size.x * 0.25), target.position.y + target.size.y * 0.63)
			_hand.flip_v = false
			_hand.pivot_offset = Vector2(0.14, 0.1) * hs
		_hand.size = Vector2(hs, hs)
		_hand.position = tip - _hand.pivot_offset


func _animate() -> void:
	# Zeigerhand pulsiert sanft (1,1 s), Goldring atmet (1,6 s)
	var k := 0.5 - 0.5 * cos(_t * TAU / 1.1)
	_hand.scale = Vector2.ONE * (1.0 + 0.06 * k)
	_shade.ring_a = 0.7 + 0.3 * (0.5 - 0.5 * cos(_t * TAU / 1.6))
	_shade.update_ring()
	_bubble.anim_t = _t
	_bubble._front.queue_redraw()


## Abdunklung mit Lichtkegel (Shader: bis zu drei abgerundete Löcher mit Goldring). Fängt alle Eingaben ab,
## außer in den Löchern (mode "pass"); "catch": Antippen in einem Loch ruft die Aktion des Schritts auf;
## "close": Antippen irgendwo schließt (Abschluss); "tour": sperrt alles, weiter geht es nur über die
## Blase (Rundgang); "none": sperrt nichts.
class Shade:
	extends ColorRect

	const CODE := """
shader_type canvas_item;
uniform vec2 px_size = vec2(1.0);
uniform vec4 boxes[3];   // je Loch: Lage (xy) und Größe (zw) in Pixeln
uniform float radii[3];
uniform int count = 0;
uniform float dim_a = 0.62;
uniform float ring_a = 1.0;
uniform float ring_w = 2.0;
uniform float glow = 0.0;   // Glanz außen (Tipps): Pixel je Mockup-Punkt, 0 = aus
float sd(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	vec2 p = UV * px_size;
	float d = 1e6;
	for (int i = 0; i < 3; i++) {
		if (i < count) {
			vec4 b = boxes[i];
			d = min(d, sd(p - (b.xy + b.zw * 0.5), b.zw * 0.5, radii[i]));
		}
	}
	float has_box = count > 0 ? 1.0 : 0.0;
	float outside = mix(1.0, smoothstep(-0.75, 0.75, d), has_box);
	float ring = has_box * smoothstep(-ring_w - 0.75, -ring_w + 0.75, d) * (1.0 - smoothstep(-0.75, 0.75, d));
	vec4 dimc = vec4(0.043, 0.027, 0.11, dim_a * outside);
	vec4 gold = vec4(1.0, 0.835, 0.416, ring_a);
	COLOR = mix(dimc, gold, ring);
	if (glow > 0.0 && has_box > 0.0 && d > 0.0) {
		// wie im Mockup: 3 pt heller Saum, dahinter 18 pt weicher Schein (über der Abdunklung, falls es eine gibt)
		float a = d < 3.0 * glow ? 0.22 : 0.0;
		a = max(a, 0.55 * exp(-d / (7.0 * glow))) * ring_a;
		float all = a + dimc.a * (1.0 - a);
		COLOR = vec4((vec3(1.0, 0.835, 0.416) * a + dimc.rgb * dimc.a * (1.0 - a)) / max(all, 0.0001), all);
	}
}
"""

	var tut: Tutorial
	var mode := "none"
	var holes: Array = []   # Rect2 auf dem Bildschirm
	var ring_a := 1.0
	var _mat: ShaderMaterial

	func _ready() -> void:
		color = Color.WHITE
		var sh := Shader.new()
		sh.code = CODE
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		material = _mat
		mouse_filter = Control.MOUSE_FILTER_STOP

	## Löcher setzen: je Loch [Rect2 (Bildschirm), Eckenradius (Pixel)], höchstens drei
	func set_holes(list: Array, dim_a: float, ring_w: float, glow := 0.0) -> void:
		holes = []
		var boxes := PackedVector4Array()
		var radii := PackedFloat32Array()
		for i in 3:
			var r := Rect2()
			var rad := 0.0
			if i < list.size():
				r = list[i][0]
				rad = minf(float(list[i][1]), minf(r.size.x, r.size.y) * 0.5)
				holes.append(r)
			var p := r.position - global_position
			boxes.append(Vector4(p.x, p.y, r.size.x, r.size.y))
			radii.append(rad)
		_mat.set_shader_parameter("glow", glow)
		_mat.set_shader_parameter("px_size", size)
		_mat.set_shader_parameter("boxes", boxes)
		_mat.set_shader_parameter("radii", radii)
		_mat.set_shader_parameter("count", mini(list.size(), 3))
		_mat.set_shader_parameter("dim_a", dim_a)
		_mat.set_shader_parameter("ring_w", ring_w)
		mouse_filter = Control.MOUSE_FILTER_IGNORE if mode == "none" else Control.MOUSE_FILTER_STOP

	func in_hole(p: Vector2) -> bool:
		for r in holes:
			if (r as Rect2).has_point(p):
				return true
		return false

	func update_ring() -> void:
		_mat.set_shader_parameter("ring_a", ring_a)

	func _has_point(p: Vector2) -> bool:
		if mode == "none":
			return false
		if mode == "pass":
			return not in_hole(p + global_position)
		return true

	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
			return
		accept_event()
		if not e.pressed:
			return
		if mode == "catch" and in_hole(get_global_mouse_position()):
			var a = tut._step.get("action")
			if a is Callable:
				(a as Callable).call()
		elif mode == "close":
			tut.finish()


## Hinweisblase: dunkelviolett mit Goldrand, Pip links, Überschrift (Fredoka) und Text (Nunito),
## oben rechts „Schritt N von 5“, unten „Ohne Hilfe spielen“.
class Bubble:
	extends Control

	const BODY := """
shader_type canvas_item;
uniform vec2 px_size = vec2(1.0);
uniform vec2 box_pos;
uniform vec2 box_size;
uniform float radius = 18.0;
uniform float border = 2.0;
uniform float sh_off = 10.0;
uniform float sh_blur = 24.0;
float sd(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	vec2 p = UV * px_size;
	vec2 c = box_pos + box_size * 0.5;
	float d = sd(p - c, box_size * 0.5, radius);
	float ds = sd(p - c - vec2(0.0, sh_off), box_size * 0.5, radius);
	float sh = 0.55 * (1.0 - smoothstep(-sh_blur * 0.3, sh_blur, ds));
	float t = clamp((p.y - box_pos.y) / box_size.y, 0.0, 1.0);
	vec3 c1 = vec3(0.267, 0.188, 0.435);
	vec3 c2 = vec3(0.173, 0.122, 0.345);
	vec3 c3 = vec3(0.137, 0.090, 0.278);
	vec3 g = t < 0.4 ? mix(c1, c2, t / 0.4) : mix(c2, c3, (t - 0.4) / 0.6);
	// feine helle Kante oben innen
	float hi = (1.0 - smoothstep(border, border + 2.5, p.y - box_pos.y)) * 0.12;
	g = mix(g, vec3(1.0), hi);
	float inside = 1.0 - smoothstep(-0.75, 0.75, d);
	float edge = smoothstep(-border - 0.75, -border + 0.75, d);
	vec3 col = mix(g, vec3(1.0, 0.835, 0.416), edge);
	COLOR = mix(vec4(0.0, 0.0, 0.0, sh), vec4(col, 1.0), inside);
}
"""
	const MARGIN := 34.0   # Platz für den Schatten (Mockup-Punkte)

	var tut: Tutorial
	var bh := 112.0
	var anim_t := 0.0
	var _s := 1.0
	var _step := {}
	var _body: ColorRect
	var _mat: ShaderMaterial
	var _pip: TextureRect
	var _title: Label
	var _text: Label
	var _front: Control
	var _link := Rect2()
	var _go := Rect2()   # Rundgang: Knopf „Weiter“

	## Höhe der unteren Zeile (Mockup-Punkte): im Rundgang mit Knopf, sonst nur der Link
	func _row_h() -> float:
		return 46.0 if _step.has("tour") else 26.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		_body = ColorRect.new()
		_body.color = Color.WHITE
		_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sh := Shader.new()
		sh.code = BODY
		_mat = ShaderMaterial.new()
		_mat.shader = sh
		_body.material = _mat
		add_child(_body)
		_pip = TextureRect.new()
		_pip.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_pip.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_pip)
		_title = _label()
		_text = _label()
		_front = Control.new()
		_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_front.set_anchors_preset(Control.PRESET_FULL_RECT)
		_front.draw.connect(_draw_front)
		add_child(_front)

	func _label() -> Label:
		var l := Label.new()
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.label_settings = LabelSettings.new()
		add_child(l)
		return l

	func setup(step: Dictionary, s: float) -> void:
		var changed: bool = step.get("key") != _step.get("key") or not is_equal_approx(s, _s)
		_step = step
		_s = s
		if not changed:
			return
		_pip.texture = tut._img("pip_" + str(step.get("pose", "zeigen")))
		var title := str(step.get("title", ""))
		var ts := _title.label_settings
		ts.font = MockFonts.font("Fredoka", 700)
		ts.font_size = roundi((18.0 if title.length() < 30 else 16.0) * s)
		ts.font_color = Tutorial.CREAM
		ts.line_spacing = -2.0 * s
		ts.shadow_color = Color(10 / 255.0, 6 / 255.0, 30 / 255.0, 0.6)
		ts.shadow_offset = Vector2(0, 2) * s
		ts.shadow_size = 0
		_title.text = title
		var bs := _text.label_settings
		bs.font = MockFonts.font("Nunito", 700)
		bs.font_size = roundi(14.0 * s)
		bs.font_color = Tutorial.CREAM
		_text.text = str(step.get("body", ""))
		_fit()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_fit()

	## Höhe eines Textes bei Breite w (Pixel)
	func _text_h(l: Label, w: float) -> float:
		var ls := l.label_settings
		var sz := ls.font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, w, ls.font_size)
		var lines := maxi(1, roundi(sz.y / maxf(1.0, ls.font.get_height(ls.font_size))))
		return sz.y + ls.line_spacing * (lines - 1)

	func _text_w() -> float:
		return (Tutorial.BUBBLE_W - 96.0 - 14.0) * _s

	## Nötige Höhe der Blase (Mockup-Punkte): Text plus Rand oben und die Zeile unten
	func needed_h() -> float:
		var w := _text_w()
		return (_text_h(_title, w) + 4.0 * _s + _text_h(_text, w)) / _s + _row_h() + 24.0

	func _fit() -> void:
		if _body == null:
			return
		var s := _s
		var m := MARGIN * s
		_body.position = Vector2(-m, -m)
		_body.size = size + Vector2(m, m) * 2.0
		_mat.set_shader_parameter("px_size", _body.size)
		_mat.set_shader_parameter("box_pos", Vector2(m, m))
		_mat.set_shader_parameter("box_size", size)
		_mat.set_shader_parameter("radius", 18.0 * s)
		_mat.set_shader_parameter("border", 2.0 * s)
		_mat.set_shader_parameter("sh_off", 10.0 * s)
		_mat.set_shader_parameter("sh_blur", 24.0 * s)
		var pip := 92.0 * s
		_pip.position = Vector2(2.0 * s, size.y - 6.0 * s - pip)
		_pip.size = Vector2(pip, pip)
		# Text mittig zwischen oben und der Zeile „Ohne Hilfe spielen“
		var x := 96.0 * s
		var w := _text_w()
		var th := _text_h(_title, w)
		var bh2 := _text_h(_text, w)
		_title.size = Vector2(w, th)
		_text.size = Vector2(w, bh2)
		var gap := 4.0 * s
		var top := (size.y - _row_h() * s - (th + gap + bh2)) * 0.5
		_title.position = Vector2(x, top)
		_text.position = Vector2(x, top + th + gap)
		_front.queue_redraw()

	func _draw_front() -> void:
		var s := _s
		var ci := _front
		# „Schritt N von 5“
		var done := bool(_step.get("done", false))
		var is_tip := bool(_step.get("tip", false))
		var tour := _step.has("tour")
		var count := int(_step.get("count", 1))
		var chip := "Tipp" if is_tip else L.f("Schritt %d von 5%s", [int(_step.get("n", 1)), " ✓" if done else ""])
		if tour and count > 1:
			chip = L.t("%d / %d") % [int(_step.get("idx", 0)) + 1, count]
		chip = L.t(str(_step.get("chip", chip)))
		var f := MockFonts.font("Nunito", 800)
		var fs := roundi(11.5 * s)
		var tw := f.get_string_size(chip, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var cr := Rect2(size.x - 16.0 * s - tw - 20.0 * s, -11.0 * s, tw + 20.0 * s, 20.0 * s)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("2c1f58")
		sb.border_color = Tutorial.GOLD
		sb.set_border_width_all(maxi(1, roundi(1.5 * s)))
		sb.set_corner_radius_all(roundi(9.0 * s))
		ci.draw_style_box(sb, cr)
		ci.draw_string(f, Vector2(cr.position.x + 10.0 * s, cr.get_center().y + fs * 0.36), chip, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Tutorial.GOLD)
		# Geschenk zum Schritt: grünes Schild links oben
		var note := L.t(str(_step.get("note", "")))
		if note != "":
			var nw := f.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var nr := Rect2(16.0 * s, -11.0 * s, nw + 20.0 * s, 20.0 * s)
			var nb := StyleBoxFlat.new()
			nb.bg_color = Color("2f8a3a")
			nb.border_color = Tutorial.GOLD
			nb.set_border_width_all(maxi(1, roundi(1.5 * s)))
			nb.set_corner_radius_all(roundi(9.0 * s))
			ci.draw_style_box(nb, nr)
			ci.draw_string(f, Vector2(nr.position.x + 10.0 * s, nr.get_center().y + fs * 0.36), note, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)
		# „Ohne Hilfe spielen“ (beim Abschluss: „Tippen zum Weiterspielen“)
		var lf := MockFonts.font("Nunito", 700)
		var ls := roundi(10.5 * s)   # wie im Mockup (10,5 pt)
		var link := "Alles klar" if is_tip else ("Tippen zum Weiterspielen" if done else "Ohne Hilfe spielen")
		if is_tip and _step.has("chip"):
			ls = roundi(13.0 * s)
		if tour:
			link = str(_step.get("link", "Überspringen"))
			ls = roundi(12.0 * s)
		link = L.t(link)
		var lw := lf.get_string_size(link, HORIZONTAL_ALIGNMENT_LEFT, -1, ls).x
		var base := Vector2(96.0 * s, size.y - 8.0 * s - 3.0 * s)
		_go = Rect2()
		if tour:
			# Rundgang wie im Mockup: links „Überspringen“, Punkte, rechts der grüne Knopf
			var gf := MockFonts.font("Fredoka", 700)
			var gs := roundi(15.0 * s)
			var go := L.t(str(_step.get("go", "Weiter")))
			var gw := gf.get_string_size(go, HORIZONTAL_ALIGNMENT_LEFT, -1, gs).x + 30.0 * s
			var gh := 32.0 * s
			_go = Rect2(size.x - 14.0 * s - gw, size.y - 12.0 * s - gh, gw, gh)
			var sh := StyleBoxFlat.new()
			sh.bg_color = Color("1f7a1f")
			sh.set_corner_radius_all(roundi(9.0 * s))
			ci.draw_style_box(sh, Rect2(_go.position + Vector2(0, 3.0 * s), _go.size))
			var gb := StyleBoxFlat.new()
			gb.bg_color = Color("5fd04c")
			gb.set_corner_radius_all(roundi(9.0 * s))
			ci.draw_style_box(gb, _go)
			var hi := StyleBoxFlat.new()
			hi.bg_color = Color(0.55, 0.94, 0.43, 0.9)
			hi.corner_radius_top_left = roundi(9.0 * s)
			hi.corner_radius_top_right = roundi(9.0 * s)
			ci.draw_style_box(hi, Rect2(_go.position, Vector2(_go.size.x, _go.size.y * 0.48)))
			ci.draw_string(gf, Vector2(_go.position.x + 15.0 * s, _go.get_center().y + gs * 0.36), go,
				HORIZONTAL_ALIGNMENT_LEFT, -1, gs, Color("0e3a10"))
			base.y = _go.get_center().y + ls * 0.36
			# Fortschritt als Punkte zwischen Link und Knopf
			# (nur wenn Platz ist; bei langen Knopftexten fallen sie weg)
			var room := _go.position.x - (base.x + lw) - 16.0 * s
			var step_x := minf(11.0 * s, room / maxf(1.0, count))
			if count > 1 and step_x >= 8.0 * s:
				var dr := 3.4 * s
				var x0 := (base.x + lw + _go.position.x) * 0.5 - step_x * (count - 1) * 0.5
				for k in count:
					ci.draw_circle(Vector2(x0 + k * step_x, _go.get_center().y), dr,
						Tutorial.GOLD if k == int(_step.get("idx", 0)) else Color("5b4a8f"))
		ci.draw_string(lf, base, link, HORIZONTAL_ALIGNMENT_LEFT, -1, ls, Tutorial.LILAC)
		if not done:
			ci.draw_line(base + Vector2(0, 2.0 * s), base + Vector2(lw, 2.0 * s), Tutorial.LILAC, maxf(1.0, 1.0 * s))
		_link = Rect2(base.x - 6.0 * s, base.y - ls - 6.0 * s, lw + 12.0 * s, ls + 14.0 * s)
		# Abschluss: grünes Häkchen
		if done:
			var k := clampf(anim_t / 0.5, 0.0, 1.0)
			var pop := (0.4 + 0.7 * k / 0.7) if k < 0.7 else (1.1 - 0.1 * (k - 0.7) / 0.3)
			var c := Vector2(size.x - 38.0 * s, size.y - 36.0 * s)
			var r := 20.0 * s * pop
			ci.draw_circle(c, r + 5.0 * s, Color(0.47, 0.9, 0.36, 0.25))
			ci.draw_circle(c, r, Color("78e65b"))
			var q := r / 20.0
			var pts := PackedVector2Array([c + Vector2(-7, 0.5) * q, c + Vector2(-2.5, 5) * q, c + Vector2(7, -4.5) * q])
			ci.draw_polyline(pts, Color("14320e"), 3.4 * q, true)

	func link_on() -> bool:
		return str(_step.get("link", "Überspringen")) != ""

	## Bei Tipps lässt die Blase alles durch außer „Alles klar“ (nichts wird gesperrt)
	func _has_point(p: Vector2) -> bool:
		if bool(_step.get("tip", false)):
			return _link.has_point(p)
		return Rect2(Vector2.ZERO, size).has_point(p)

	func _gui_input(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
			return
		accept_event()
		if e.pressed:
			return
		if _step.has("tour"):
			var lp := get_local_mouse_position()
			if _go.grow(6.0 * _s).has_point(lp):
				tut.tour_next()
			elif link_on() and _link.has_point(lp):
				tut.tour_skip()
			return
		if bool(_step.get("done", false)):
			tut.finish()
		elif _link.has_point(get_local_mouse_position()):
			if bool(_step.get("tip", false)):
				tut.tip_close()
			else:
				tut.finish(true)   # „Ohne Hilfe spielen“: auch keine Tipps
