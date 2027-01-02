extends Node
## Spielablauf des Piloten: Menü → Held wählen → Kampf mit Kartenauswahl → Ergebnis.
##
## Automatischer Test (ohne Fenster):
##   godot --headless --fixed-fps 60 --path game -- --autotest --level=1 [--seed=1] [--pull]
## Multiplayer im automatischen Test (Messung für die Computergegner, scripts/mp-lab.py):
##   godot --headless --fixed-fps 60 --path game -- --autotest --mp --level=12 --profile=durchschnitt

const SAVE_PATH := "user://pilot.cfg"
const START_AMMO := 20
const START_CAP := 50
## Grundtempo des Spiels (1.0 wäre die Rechengeschwindigkeit); x2 per Knopf.
## Später (etwa ab Level 100) soll x3 dazukommen.
const BASE_SPEED := 0.6
## Tatsächliches Tempo je Stufe: x1 etwas flotter als das Grundtempo (Wunsch aus dem Test),
## x2 und x3 bleiben beim Doppelten und Dreifachen des Grundtempos, damit der Abstand klar bleibt.
const TEMPO_SCALE := {1: 0.68, 2: 1.2, 3: 1.8}
## Breiteste erlaubte Spalte im Verhältnis zur Höhe (Querformat am PC wird zur Hochformat-Spalte).
const MAX_ASPECT := 0.62
## Energiekern entladen: so lange feuern alle Helden doppelt so schnell
const OVERDRIVE_TIME := 6.0
## Tempo im Multiplayer: x1 etwas flotter als im Abenteuer. In der Testphase per Knopf x1/x2/x3;
## später ein festes Tempo für alle (etwa das 2- bis 2,3-Fache des Abenteuer-x1), im Balance-Labor bestimmt.
const MP_SPEED := 1.0
const MP_TEMPO_SCALE := {1: MP_SPEED, 2: MP_SPEED * 2.0, 3: MP_SPEED * 3.0}

var battle: Battle
var plasma: PlasmaCore
var hud: BattleHud
var ammo := AmmoStore.new()

var level := 1
var max_unlocked := 1
var xp := 0
var xp_needed := 8
var levelups := 0
var pending_levelups := 0
var card_levels := {}
var cards_taken: Array[String] = []
var state := "menu"
var tempo := 1

var hard := false
## Multiplayer-Kampf läuft (MpMatch hält die Computergegner)
var mp := false
## Laufende Weltraumschlacht
var space: SpaceBattle
## Modus Überleben (SurvivalData): endlos, gewertet wird die Zeit
var survival := false
var mp_match: MpMatch
var _mp_seed := 0
var _mp_curve: Array[int] = []
var _mp_hud_t := 0.0
var bonus := {}
var updater: Updater
var _update_preview := false
var menu: MainMenu
var _xp_carry := 0.0
var _card_wave := 1
## Wie viele der offenen Karten Zusatzkarten sind (bonus["xp"]); sie kommen nach der normalen Karte
var _extra_cards := 0
var _boosters: Array[String] = []
var _booster_cd: Array[float] = []

var _overlay: Control
var _column: VBoxContainer
var _screen: Control
var _autotest := false
var _auto_pull := false
## Boss-Prüfung: der Test setzt keine Booster ein (der Luftangriff verdeckt sonst die Aufnahmen)
var _auto_no_boosters := false
var _auto_pull_t := 0.0
## Balance-Labor: Spielerprofil für den automatischen Test (tests/balance_profiles.gd).
var _profile := ""
## Labor: --profil-level=N stellt das Spielerprofil auf den Stand vor Level N (0 = das gespielte Level), z. B. für die
## Challenge mit Helden, die schon viel weiter sind
var _profile_level := 0
## Challenge (ChallengeData): Kiste des Kampfes, 0 = keine. Labor: --challenge=1|2|3 mit --level=Boss-Level des Planeten,
## --challenge-hp=x ändert das Gegnerleben zusätzlich
var challenge := 0
var _challenge_hp_test := 1.0
## Monats-Event „Zeitlauf“ (TimeRun): Strecke des Kampfes, 0 = keine. Labor: --zeitlauf=1…5, danach --zeitlauf-werte=Leben,Schaden
var time_run := 0
## Labor (--werkstatt=): Stufe aller Werkstatt-Verbesserungen im Überleben, -1 = wie im Spielstand
var _test_workshop := -1
## Nur für Tests mit Fenster: nach 8 Sekunden Kampf ein Bild speichern und beenden (--shot=pfad.png).
var _shot_path := ""
## Nur für Tests: nach so vielen Sekunden Kampf den größten Gegner antippen wie mit dem Finger (--fokus=s)
var _focus_test := -1.0
## Bilderfolge zu --shot (nur Prüfbilder): Anzahl, Abstand in Sekunden
var _shot_series := 0
var _shot_series_dt := 0.05
var _shot_series_i := 0
var _shot_series_next := 0.0
var _boost_override: Array[String] = []
## Nur für Tests mit Fenster: Menübild speichern (--menushot=pfad.png[,reiter[,lager-voll|eingesammelt:<n>|held:<id>|bau:<id>[:leer]|unterreiter]]
## oder ,erfolg:<id>) und beenden.
var _menu_shot := ""
var _squad := ""
## Labor: Kamera-Aussparung nachstellen (--kamera=26 = 26 Mockup-Punkte oben frei) und Goldstand fürs Bild (--gold=16684)
var _cam_test := -1.0
var _field_test := ""   # Labor: --feld=<id> zeigt dieses Schlachtfeld statt dem des Levels
## Labor: Kampf mit festem Tempo (--tempo=2) und dauerhaft entladenem Energiekern (--dauerboost) für Prüfbilder
var _test_tempo := 0
var _no_dev_tools := false
var _test_boost := false
var _test_perf := -1
var _test_gold := -1
## Labor: fester Startchampion im automatischen Test (--start=iska); weitere Champions kommen wie sonst über Karten
var _start_hero := ""
## Balance-Labor: Talente fest auf eine Stufe setzen (--talente=funkenherz:5,bollwerk:0 oder --talente=neu:5 für die vier
## Talente von Fünkchen, Pip, Rollo und Nova), nach dem Profil
var _talent_override := ""
## Wöchentliches Event: in diesem Kampf schon gezählte Thema-Gegner (höchstens EVENT_POINTS["foe_cap"])
var _event_foes := 0
var _pick_shot := ""
## Stand vor dem Bezahlen des laufenden Kampfstarts (Save.pay_snapshot), für „Zurück zum Menü“ in der Heldenauswahl
var _pay_undo: Dictionary = {}
## „Neu mischen“ in diesem Kampf, für Starthelden und Karten zusammen
var mix := Reroll.new()
## Labor (--mischen=N): so oft mischt die Automatik je Kampf neu, wenn keine gute Karte dabei ist
var _mix_test := 0
var _card_shot := ""
var _tailwind_test := -1   # Labor: --rueckenwind=N spielt mit N Stufen Rückenwind (0–4)
var _tail_note := ""       # Rückenwind-Hinweis, der beim Start von Welle 1 erscheint
var _tut_shot := false   # --tut: Tutorial auch in Prüfbildern zeigen
var _world_holder: Control
var _world_container: SubViewportContainer
## Gemaltes Schlachtfeld hinter dem Kampf; _field_fill füllt Ränder bei anderem Seitenverhältnis
var _field_bg: TextureRect
var _field_fill: TextureRect
## So viele Mockup-Punkte vom oberen Bildrand dürfen aus dem Bildschirm laufen (Brücke beginnt bei 147, Wellenbalken endet bei 75)
const FIELD_CUT := 70.0
## Auf dieser Mockup-Höhe (Helden hinter der Mauer) deckt sich das Kampfbild genau mit der Anzeige
const FIELD_HOLD := 600.0
var _menu_shot_t := 0
## Testkarte (nur Entwickler, Spielmodi): {"level", "wave", "heroes", "god"}; leer = normaler Kampf
var test_run := {}
var _side_bg: ColorRect   # Rand neben dem Spielfeld; im Menü verdeckt


## Balance-Labor: Talentstufen aus --talente setzen („neu“ steht für die Talente der vier neueren Champions)
func _apply_talent_override() -> void:
	for part in _talent_override.split(","):
		var id := part.get_slice(":", 0)
		var lvl := clampi(int(part.get_slice(":", 1)), 0, MetaData.TALENT_MAX)
		var ids: Array = []
		if id == "neu":
			for k in MetaData.TALENTS.keys():
				if MetaData.TALENTS[k].has("hero"):
					ids.append(k)
		elif MetaData.TALENTS.has(id):
			ids.append(id)
		else:
			push_error("FEHLER: unbekanntes Talent %s" % id)
		for k in ids:
			Save.data["talents"][k] = lvl


func _ready() -> void:
	# Hängt das Handy kurz, lieber kurz langsamer werden als viele Schritte nachholen
	Engine.max_physics_steps_per_frame = 3
	_parse_args()
	Save.test_mode = _autotest
	if _no_dev_tools:
		Save.dev_tools = false
	Sfx.muted = _autotest
	if _autotest:
		Save.data = Save.default_data()
		if _profile != "":
			Save.sim = true
			load("res://tests/balance_profiles.gd").apply(Save, _profile, _profile_level if _profile_level > 0 else level)
			if _squad != "":
				Save.data["squad"] = Array(_squad.split(","))
				# im Test stehen die genannten Champions bereit, auch wenn das Profil sie noch nicht hätte
				for hid in _squad.split(","):
					if not Save.data["unlocked"].has(hid):
						Save.data["unlocked"].append(hid)
		if _talent_override != "":
			_apply_talent_override()
	if _test_gold >= 0:
		Save.data["gold"] = _test_gold
	if _test_perf >= 0:
		Save.data["perf_level"] = _test_perf
	_build_layout()
	# Geführter Einstieg; in Prüfbildern nur mit --tut
	Tutorial.enabled = not _autotest and (_tut_shot or (_menu_shot == "" and _pick_shot == "" and _shot_path == ""))
	var tut := Tutorial.new()
	tut.main = self
	add_child(tut)
	if Tutorial.shot_path != "":
		_tut_stage()
	elif _autotest and mp:
		start_mp(level)
	elif _autotest and survival:
		start_survival(level)
	elif _autotest and time_run > 0:
		start_time_run(time_run)
	elif _autotest and not test_run.is_empty():
		start_test(test_run)
	elif _autotest:
		start_level(level)
	elif _menu_shot != "":
		show_menu()
	else:
		_warm_up()


## Prüfbild eines Tutorial-Schritts: Spielstand nachstellen und den passenden Bildschirm öffnen
func _tut_stage() -> void:
	var stage := Tutorial.shot_stage
	Tutorial.setup_stage(stage)
	if stage in ["wahl", "kern", "karte", "sieg", "super"] or stage.begins_with("k-") or stage.begins_with("r-kampf") \
			or Tutorial.shot_second(stage):
		start_level(2 if Tutorial.shot_second(stage) else 1)
		return
	show_menu()
	await _frames(5)
	match stage:
		"heldkarte":
			menu.show_tab("sammlung")
		"aufleveln":
			menu.show_tab("sammlung")
			HeroBoard.start_hero = Save.squad()[0]
			menu.open_board("Artboard-seqx-c6i2.dc.html")
		"tech":
			menu.show_tab("upgrades")
		"basis":
			menu.show_tab("basis")
		"r-lager":
			menu.show_tab("basis")
			menu.open_building("01")
		"bau":
			menu.show_tab("basis")
			menu.open_building("01")
		"fertig":
			menu.show_tab("basis")
		_:
			if stage.begins_with("r-upgrades"):
				menu.show_tab("upgrades")
			elif stage.begins_with("r-basis"):
				menu.show_tab("basis")


## Setzt das Spieltempo (x1 oder x2). Die Physik bleibt bei 60 Schritten pro Spielsekunde,
## weniger Schritte lassen schnelle Kugeln durch die Wände der Kugelbahn rutschen.
func _apply_speed(t: int) -> void:
	if mp and state in ["battle", "cards", "paused"]:
		Engine.time_scale = float(MP_TEMPO_SCALE.get(t, MP_SPEED))
	else:
		Engine.time_scale = float(TEMPO_SCALE.get(t, BASE_SPEED * float(t)))


## Ladebildschirm: Jede Figur und jeder Effekt wird einmal unsichtbar dahinter gezeigt,
## damit das Handy die Grafik vorbereitet, bevor gespielt wird (verhindert Ruckler beim
## ersten Schuss, der ersten Explosion usw.).
func _warm_up() -> void:
	state = "loading"
	hud.visible = false
	Sfx.muted = true  # die Probeschüsse hinter dem Ladebildschirm bleiben still
	var screen := LoadingScreen.new()
	_set_screen(screen)
	var steps := [
		[0.1, "Wurmloch wird geöffnet …"],
		[0.35, "Crew bezieht Stellung …"],
		[0.55, "Schleimwesen werden gezählt …"],
		[0.75, "Energiezaun lädt …"],
		[0.9, "Energiekern lädt …"],
	]
	screen.set_progress(steps[0][0], steps[0][1])
	await _frames(20)
	# Alles, was gleich gezeigt wird, hinterlässt je Materialart ein Muster (BattleWarm.keep)
	get_tree().node_added.connect(BattleWarm.keep)
	battle.setup(1, ammo)
	# Schlachtfeld wie im Kampf: Ohne es stimmen Himmel, Kamera und Licht nicht, und die Grafik würde für einen
	# Zustand vorbereitet, den es im Spiel nicht gibt
	_set_field(Battlefields.for_level(1))
	screen.set_progress(steps[1][0], steps[1][1])
	for id in GameData.HERO_IDS:
		battle.add_hero(id)
		await _frames(4)
	screen.set_progress(steps[2][0], steps[2][1])
	var targets: Array[Enemy] = []
	for kind in GameData.ENEMIES.keys():
		var foe := battle.spawn_enemy(kind, BattleWarm.foe_spot(battle, targets.size()))
		foe.max_hp = 1e12   # hält die Probeschüsse aus: Niemand stirbt, nichts wird gezählt
		foe.hp = foe.max_hp
		targets.append(foe)
		await _frames(4)
	await _frames(15)
	screen.set_progress(steps[3][0], steps[3][1])
	var from := Vector3(0, 1.5, 1.5)
	for type in ["normal", "fire", "ice"]:
		battle.fire_bullet(from, targets[0], 0.0, true, type, 0, 30.0, 1.0)
		battle.fire_bullet(from, targets[1], 0.0, false, type, 0, 34.0, 0.75)
		battle.fire_rocket(from, targets[2], 0.0, false, type, 2.0)
		battle.fire_chain(from, targets[1], 0.0, false, type, 2)
		await _show_frames(4)
	BarkFx.prewarm(battle, Vector3(0, 0.3, -6.0))   # Bellen in allen Farben (Wut, Eis, Feuer, Blitz)
	Fx.flash(battle, Vector3(0, 1, -6), Color(1.0, 0.3, 0.9), 3.0, 0.4)
	Fx.burst(battle, Vector3(0, 1, -6), Color(0.4, 1.0, 0.5), 12, 4.0, 0.1)
	for step in BattleWarm.effect_steps(battle, targets):
		step.call()
		await _show_frames(3)
	for i in battle.heroes.size():
		BattleWarm.hero_shot(battle, battle.heroes[i], targets, -2.4 + 1.2 * (i % 5))
		await _show_frames(2)
	await _show_frames(20)
	screen.set_progress(steps[4][0], steps[4][1])
	plasma.active = true
	await _frames(20)
	screen.set_progress(1.0, "Bereit!")
	await _frames(25)
	get_tree().node_added.disconnect(BattleWarm.keep)
	plasma.reset()
	Sfx.muted = false
	Sfx.start_music()
	show_menu()
	print("LADEN_FERTIG")


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## n Spielbilder zeigen, ohne dass Effekte dabei verloren gehen: Auf dem Handy dauert ein Bild beim ersten Zeichnen
## eines Effekts oft länger als der Effekt selbst. Liefe die Zeit weiter, wären kurze Effekte vorbei, bevor sie zu sehen
## waren. Deshalb steht sie jedes zweite Bild still; das lange Bild davor zählt so nicht mit.
func _show_frames(n: int) -> void:
	for i in n:
		Engine.time_scale = 0.0001
		await get_tree().process_frame
		Engine.time_scale = 1.0
		await get_tree().process_frame


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "--autotest":
			_autotest = true
		elif arg.begins_with("--shop-scroll="):
			load("res://scripts/ui/screens/tab_shop.gd").debug_scroll = float(arg.get_slice("=", 1))
		elif arg == "--tut":
			_tut_shot = true
		elif arg.begins_with("--tutshot="):
			# Prüfbild eines Tutorial-Schritts: --tutshot=pfad.png,abschnitt (siehe Tutorial.SHOT_KEY)
			var spec := arg.get_slice("=", 1)
			Tutorial.shot_path = spec.get_slice(",", 0)
			Tutorial.shot_stage = spec.get_slice(",", 1)
			_tut_shot = true
		elif arg == "--tutflow":
			var tf: Node = load("res://tests/tutorial_flow.gd").new()
			tf.set("main", self)
			add_child.call_deferred(tf)
		elif arg == "--smoke":
			var smoke: Node = load("res://tests/menu_smoke.gd").new()
			smoke.set("main", self)
			add_child.call_deferred(smoke)
		elif arg == "--ohne-testwerkzeuge":
			# Prüfbilder und Tests: so, wie es Spieler ohne die Testwerkzeuge sehen (ohne den Spielstand anzufassen)
			_no_dev_tools = true
		elif arg == "--update-vorschau":
			# Prüfbilder: so tun, als gäbe es eine neue Version (Hinweis oben im Menü)
			_update_preview = true
		elif arg == "--ausgabe-play":
			# Prüfbilder und Tests: wie die Ausgabe für Google Play (kein Selbst-Updater, keine Testwerkzeuge)
			Updater.force_play = true
			_no_dev_tools = true
		elif arg == "--deadends":
			var de: Node = load("res://tests/dead_ends.gd").new()
			de.set("main", self)
			add_child.call_deferred(de)
		elif arg == "--perf":
			var pp: Node = load("res://tests/perf_probe.gd").new()
			pp.set("main", self)
			add_child.call_deferred(pp)
		elif arg == "--vorbereitencheck":
			var vc: Node = load("res://tests/warm_check.gd").new()
			vc.set("main", self)
			add_child.call_deferred(vc)
		elif arg == "--eventcheck":
			var ec: Node = load("res://tests/event_check.gd").new()
			ec.set("main", self)
			add_child.call_deferred(ec)
		elif arg == "--ueberlebencheck":
			var uc2: Node = load("res://tests/survival_check.gd").new()
			add_child.call_deferred(uc2)
		elif arg == "--raumcheck":
			var rc: Node = load("res://tests/space_check.gd").new()
			rc.set("main", self)
			add_child.call_deferred(rc)
		elif arg == "--zeitlaufcheck":
			var zc: Node = load("res://tests/time_run_check.gd").new()
			zc.main = self
			add_child.call_deferred(zc)
		elif arg == "--challengecheck":
			var hc: Node = load("res://tests/challenge_check.gd").new()
			hc.set("main", self)
			add_child.call_deferred(hc)
		elif arg == "--plasmacheck":
			add_child.call_deferred(load("res://tests/plasma_check.gd").new())
		elif arg == "--werbung":
			Ads.on = true
		elif arg == "--werbungcheck":
			Ads.on = true
			var wc: Node = load("res://tests/ads_check.gd").new()
			wc.set("main", self)
			add_child.call_deferred(wc)
		elif arg == "--newscheck":
			var nc: Node = load("res://tests/news_check.gd").new()
			nc.set("main", self)
			add_child.call_deferred(nc)
		elif arg == "--ligacheck":
			var lc: Node = load("res://tests/league_check.gd").new()
			add_child.call_deferred(lc)
		elif arg == "--musikcheck":
			var mc: Node = load("res://tests/music_check.gd").new()
			mc.set("main", self)
			add_child.call_deferred(mc)
		elif arg == "--maxcheck":
			add_child.call_deferred(load("res://tests/max_level_check.gd").new())
		elif arg == "--zellencheck":
			var zc: Node = load("res://tests/cells_check.gd").new()
			add_child.call_deferred(zc)
		elif arg == "--chancencheck":
			var cc: Node = load("res://tests/chest_odds_check.gd").new()
			add_child.call_deferred(cc)
		elif arg == "--geschenkcheck":
			var gc: Node = load("res://tests/gift_check.gd").new()
			add_child.call_deferred(gc)
		elif arg == "--kkcheck":
			var kc: Node = load("res://tests/power_check.gd").new()
			add_child.call_deferred(kc)
		elif arg == "--namenscheck":
			var nc: Node = load("res://tests/names_check.gd").new()
			add_child.call_deferred(nc)
		elif arg == "--ultcheck":
			var uc: Node = load("res://tests/ult_check.gd").new()
			uc.set("main", self)
			add_child.call_deferred(uc)
		elif arg.begins_with("--monster-show="):
			var ms: Node = load("res://tests/monster_show.gd").new()
			var spec := arg.get_slice("=", 1)
			ms.set("main", self)
			ms.set("kinds", spec.get_slice(":", 0).split(","))
			ms.set("out_dir", spec.get_slice(":", 1))
			add_child.call_deferred(ms)
		elif arg.begins_with("--baukasten-check"):
			var bc: Node = load("res://tests/baukasten_check.gd").new()
			bc.set("main", self)
			if arg.contains("="):
				bc.set("span", arg.get_slice("=", 1))
			for a2 in OS.get_cmdline_user_args():
				if a2.begins_with("--baukasten-frames="):
					var fr := a2.get_slice("=", 1)
					bc.set("rec_dir", fr.get_slice(":", 0))
					if fr.contains(":"):
						var win := fr.get_slice(":", 1)
						bc.set("rec_from", float(win.get_slice("-", 0)))
						bc.set("rec_to", float(win.get_slice("-", 1)))
				elif a2.begins_with("--baukasten-only="):
					bc.set("only", int(a2.get_slice("=", 1)))
			add_child.call_deferred(bc)
		elif arg.begins_with("--boss-check"):
			var bk: Node = load("res://tests/boss_check.gd").new()
			bk.set("main", self)
			_auto_no_boosters = true
			if arg.contains("="):
				bk.set("span", arg.get_slice("=", 1))
			for a2 in OS.get_cmdline_user_args():
				if a2.begins_with("--boss-frames="):
					bk.set("rec_dir", a2.get_slice("=", 1))
			add_child.call_deferred(bk)
		elif arg.begins_with("--baukasten-show="):
			var bs: Node = load("res://tests/baukasten_show.gd").new()
			bs.set("main", self)
			bs.set("out_dir", arg.get_slice("=", 1))
			add_child.call_deferred(bs)
		elif arg.begins_with("--airstrike-show="):
			var asw: Node = load("res://tests/airstrike_show.gd").new()
			asw.set("main", self)
			asw.set("out_dir", arg.get_slice("=", 1))
			add_child.call_deferred(asw)
		elif arg.begins_with("--plasma-show="):
			var ps: Node = load("res://tests/plasma_show.gd").new()
			ps.set("main", self)
			ps.set("out_dir", arg.get_slice("=", 1))
			add_child.call_deferred(ps)
		elif arg.begins_with("--shot-show="):
			var ss: Node = load("res://tests/shot_show.gd").new()
			ss.set("main", self)
			ss.set("out_dir", arg.get_slice("=", 1))
			add_child.call_deferred(ss)
		elif arg.begins_with("--effekt-schau="):
			var es: Node = load("res://tests/effekt_schau.gd").new()
			es.set("main", self)
			es.set("out_dir", arg.get_slice("=", 1))
			add_child.call_deferred(es)
		elif arg.begins_with("--fx-show="):
			var fs: Node = load("res://tests/fx_show.gd").new()
			var spec := arg.get_slice("=", 1)
			fs.set("main", self)
			fs.set("mode", spec.get_slice(":", 0))
			fs.set("out_dir", spec.get_slice(":", 1))
			if spec.get_slice_count(":") > 2:
				fs.set("start", float(spec.get_slice(":", 2)))
			add_child.call_deferred(fs)
		elif arg == "--fx-neu":
			Battle.fx_test = "bilder"
		elif arg == "--fx-bisher":
			Battle.fx_test = "bisher"
		elif arg == "--fx-labor":
			FxSprite.labor = true   # Labor: gemalte Explosionen aus Effekte_ChatGPT_v2 (nur zum Vergleichen)
		elif arg == "--wellen-alt":
			GameData.short_waves = false   # Labor: bisheriger Wellenablauf (bis 0.10.40)
		elif arg == "--wellen-neu" or arg.begins_with("--wellen-neu="):
			# Labor: kürzere Level, z. B. --wellen-neu=w7/7/7/7/9,p6,hp0.9,bhp0.85
			GameData.short_waves = true
			for part in (arg.get_slice("=", 1).split(",") if "=" in arg else PackedStringArray()):
				if part.begins_with("w"):
					GameData.SW_WAVES = Array(part.substr(1).split("/")).map(func(x: String) -> int: return int(x))
				elif part.begins_with("bu"):
					GameData.SW_BOSS_UNIT = float(part.substr(2))
				elif part.begins_with("bhp"):
					GameData.SW_BOSS_HP = float(part.substr(3))
				elif part.begins_with("hp"):
					GameData.SW_HP = float(part.substr(2))
				elif part.begins_with("p"):
					GameData.SW_PAUSE = float(part.substr(1))
		elif arg.begins_with("--tempo="):
			_test_tempo = int(arg.get_slice("=", 1))
		elif arg.begins_with("--leistung="):
			_test_perf = int(arg.get_slice("=", 1))   # Labor: Grafikstufe der Leistungsanpassung nachstellen
		elif arg == "--dauerboost":
			_test_boost = true
		elif arg.begins_with("--kamera="):
			_cam_test = float(arg.get_slice("=", 1))
		elif arg.begins_with("--gold="):
			_test_gold = int(arg.get_slice("=", 1))
		elif arg.begins_with("--mauer="):
			BattleHud.wall_test = arg.get_slice("=", 1)   # Labor: Mauerbild von außerhalb zeigen
		elif arg == "--karten-alt":
			CardRules.disable_all()   # Labor: Kartenregeln wie vor 0.10.31 (ohne Meisterfähigkeit)
		elif arg == "--karten-neu" or arg.begins_with("--karten-neu="):
			# Neues Kartensystem im Balance-Labor (CardRules), optional nur einzelne Teile
			CardRules.enable(arg.get_slice("=", 1) if arg.contains("=") else "")
		elif arg.begins_with("--solo-hp="):
			CardRules.SOLO_HP = float(arg.get_slice("=", 1))   # Labor: Gegnerleben mit einem Champion
		elif arg.begins_with("--duo-hp="):
			CardRules.DUO_HP = float(arg.get_slice("=", 1))   # Labor: Gegnerleben mit zwei Champions
		elif arg.begins_with("--talente="):
			_talent_override = arg.get_slice("=", 1)
		elif arg.begins_with("--faehigkeiten="):
			Hero.test_skills = int(arg.get_slice("=", 1))   # alle Kampfkarten der Champions auf diese Stufe (Test)
		elif arg.begins_with("--super="):
			Hero.test_ult = int(arg.get_slice("=", 1))   # Superfähigkeit aller Champions auf diese Stufe (Test, löst im Autotest gleich aus)
		elif arg.begins_with("--symbiosen="):
			Battle.test_symbioses = arg.get_slice("=", 1).split(",", false)   # diese Symbiosen gelten vom Start an (Test)
		elif arg.begins_with("--spezial="):
			Hero.test_special = int(arg.get_slice("=", 1))   # Spezialfähigkeit aller Champions auf diese Stufe (Test)
		elif arg == "--boss-vorschau":
			GameData.test_boss_looks = true   # Boss je Welt gleich nah an der Mauer (Prüfbilder)
			Battle.test_boss_preview = true
		elif arg == "--boss-neu":
			GameData.test_boss_looks = true   # Bosse je Welt (noch nicht freigegeben) für Prüfbilder
		elif arg == "--monster-neu":
			GameData.test_monster_looks = true   # Monster je Welt (noch nicht freigegeben) für Prüfbilder
		elif arg == "--monster-vorschau":
			Battle.test_monster_preview = true   # die drei Monster der Welt nah an der Mauer (Prüfbilder)
		elif arg == "--neue-monster":
			Models.test_new = true   # noch nicht freigegebene Gegnermodelle zeigen (Prüfbilder)
		elif arg == "--mp":
			mp = true
		elif arg == "--texte-pruefen":
			MockView.audit_texts = true
		elif arg == "--survival":
			survival = true   # Test: ein Lauf im Modus Überleben auf Station --level (Ausgabe SURVIVAL …)
		elif arg.begins_with("--werkstatt="):
			# Labor: Werkstatt im Überleben auf dieser Stufe (Zahl) oder ganz ausgebaut („voll“)
			var w := arg.get_slice("=", 1)
			_test_workshop = 99 if w == "voll" else int(w)
		elif arg.begins_with("--surv-hp="):
			SurvivalData.HP_TUNE = float(arg.get_slice("=", 1))   # Labor: Gegnerleben im Überleben
		elif arg == "--pull":
			_auto_pull = true
		elif arg.begins_with("--boss-aussehen="):
			GameData.test_boss_look = arg.get_slice("=", 1)   # Labor: Boss mit diesem Aussehen (Prüfbilder)
		elif arg.begins_with("--monster-aussehen="):
			for pair in arg.get_slice("=", 1).split(","):   # Labor: art:look,… (Prüfbilder noch nicht zugeordneter Monster)
				GameData.test_looks[pair.get_slice(":", 0)] = pair.get_slice(":", 1)
		elif arg.begins_with("--feld="):
			_field_test = arg.get_slice("=", 1)   # Labor: dieses Schlachtfeld statt dem des Levels (Prüfbilder)
		elif arg.begins_with("--level="):
			level = clampi(int(arg.get_slice("=", 1)), 1, GameData.LEVEL_COUNT)
		elif arg.begins_with("--seed="):
			seed(int(arg.get_slice("=", 1)))
		elif arg.begins_with("--hpeasy="):
			GameData.HP_GROWTH_EASY = float(arg.get_slice("=", 1))   # Labor: Lebenszuwachs Level 21–30
		elif arg.begins_with("--wavegrow="):
			GameData.WAVE_GROWTH_EASY = float(arg.get_slice("=", 1))   # Labor: Zuwachs je Welle Level 21–30
		elif arg.begins_with("--bosstune="):
			# Labor: Feinabstimmung einzelner Boss-Level ausprobieren, z. B. --bosstune=130:1.15,140:1.2
			for pair in arg.get_slice("=", 1).split(","):
				GameData.BOSS_TUNE[int(pair.get_slice(":", 0))] = float(pair.get_slice(":", 1))
		elif arg.begins_with("--anfang="):
			GameData.EARLY_TUNE[level] = float(arg.get_slice("=", 1))   # Labor: Gegnerleben im Level 11–30 (nach --level angeben)
		elif arg.begins_with("--boss30="):
			GameData.BOSS_TUNE_EASY[30] = float(arg.get_slice("=", 1))   # Labor: Boss-Level 30
		elif arg.begins_with("--haerter="):
			GameData.HARDEN = float(arg.get_slice("=", 1))   # Labor: Gegnerleben ab Level 36 (GameData.harden)
		elif arg.begins_with("--ausgleich="):
			# Labor: Ausgleich für Monster-Eigenschaften, z. B. --ausgleich=0.8,0.7 (GameData.trait_ease)
			var v := arg.get_slice("=", 1).split(",")
			GameData.TRAIT_EASE = float(v[0])
			GameData.TRAIT_EASE_P3 = float(v[v.size() - 1])
		elif arg.begins_with("--hpg="):
			GameData.HP_GROWTH = float(arg.get_slice("=", 1))
		elif arg.begins_with("--dpsg="):
			GameData.DPS_GROWTH = float(arg.get_slice("=", 1))
		elif arg.begins_with("--herog="):
			MetaData.HERO_GROWTH = float(arg.get_slice("=", 1))
		elif arg.begins_with("--kraftfeld="):
			var kf := arg.get_slice("=", 1).split_floats(",")
			GameData.FIELD_FROM = int(kf[0])
			if kf.size() > 3:
				GameData.FIELD_RATE_FIXED = kf[1]
				GameData.FIELD_BURST = kf[2] / kf[1]
				GameData.FIELD_HP = kf[3]
		elif arg.begins_with("--hpstep="):
			GameData.HP_STEP = float(arg.get_slice("=", 1))
		elif arg.begins_with("--hpstep3="):
			GameData.HP_STEP3 = float(arg.get_slice("=", 1))
		elif arg.begins_with("--hpg3="):
			GameData.HP_GROWTH_P3 = float(arg.get_slice("=", 1))
		elif arg.begins_with("--hplate="):
			GameData.HP_GROWTH_LATE = float(arg.get_slice("=", 1))
		elif arg.begins_with("--dpsstep="):
			GameData.DPS_STEP = float(arg.get_slice("=", 1))
		elif arg.begins_with("--dpslate="):
			GameData.DPS_GROWTH_LATE = float(arg.get_slice("=", 1))
		elif arg.begins_with("--bosshp="):
			GameData.HARD_BOSS_HP = float(arg.get_slice("=", 1))
		elif arg.begins_with("--mphp="):
			MpData.HP_WAVE = float(arg.get_slice("=", 1))
		elif arg.begins_with("--mptune="):
			MpData.HP_TUNE_FIXED = float(arg.get_slice("=", 1))
		elif arg.begins_with("--mpboss="):
			MpData.BOSS_TUNE_FIXED = float(arg.get_slice("=", 1))
		elif arg.begins_with("--boosters="):
			# nur für Prüfbilder: diese Booster mitnehmen, z. B. --boosters=zeitlupe,kuppel
			for b in arg.get_slice("=", 1).split(","):
				_boost_override.append(b)
		elif arg.begins_with("--ohne="):
			# Balance-Labor: Eigenschaften abschalten („traits“, „skills“ oder einzelne Rollen/Lebensarten)
			MonsterTraits.off = arg.get_slice("=", 1).split(",")
		elif arg.begins_with("--rueckenwind="):
			_tailwind_test = int(arg.get_slice("=", 1))
		elif arg.begins_with("--zeitlauf="):
			time_run = clampi(int(arg.get_slice("=", 1)), 0, TimeRun.STAGES.size())
		elif arg.begins_with("--zeitlauf-werte="):   # Leben,Schaden der Strecke
			TimeRun.STAGES[time_run - 1].merge({"hp": float(arg.get_slice("=", 1).get_slice(",", 0)), "dmg": float(arg.get_slice(",", 1))}, true)
		elif arg.begins_with("--challenge="):
			challenge = clampi(int(arg.get_slice("=", 1)), 0, ChallengeData.HARD)
		elif arg.begins_with("--challenge-hp="):
			_challenge_hp_test = float(arg.get_slice("=", 1))
		elif arg.begins_with("--profil-level="):
			_profile_level = int(arg.get_slice("=", 1))
		elif arg.begins_with("--profile="):
			_profile = arg.get_slice("=", 1)
		elif arg.begins_with("--karten-zeit="):
			CardPick.shot_age = float(arg.get_slice("=", 1))   # Prüfbild: Aufblättern der Kartenwahl bei dieser Zeit
		elif arg.begins_with("--cardshot="):
			# Prüfbild der Kartenwahl beim Aufleveln: --cardshot=bild.png,plasma|mix (mit --autotest --level=N)
			_card_shot = arg.get_slice("=", 1)
		elif arg.begins_with("--mischen="):
			_mix_test = int(arg.get_slice("=", 1))
		elif arg.begins_with("--pickshot="):
			_pick_shot = arg.get_slice("=", 1)
		elif arg.begins_with("--testkarte="):
			# Testkarte im automatischen Test: --testkarte=level,welle,held1+held2[,unverwundbar]
			var tk := arg.get_slice("=", 1).split(",")
			test_run = {"level": int(tk[0]), "wave": int(tk[1]), "heroes": Array(tk[2].split("+")), "god": tk.size() > 3}
		elif arg.begins_with("--squad="):
			# nur mit --profile: feste Heldenauswahl für Prüfbilder, z. B. --squad=iska,fritzi
			_squad = arg.get_slice("=", 1)
		elif arg.begins_with("--start="):
			_start_hero = arg.get_slice("=", 1)
		elif arg.begins_with("--menushot="):
			_menu_shot = arg.get_slice("=", 1)
		elif arg.begins_with("--shot="):
			_shot_path = arg.get_slice("=", 1)
		elif arg.begins_with("--fokus="):
			_focus_test = float(arg.get_slice("=", 1))
		elif arg.begins_with("--bildfolge="):
			_shot_series = int(arg.get_slice("=", 1).get_slice(",", 0))
			_shot_series_dt = float(arg.get_slice("=", 1).get_slice(",", 1))


func _build_layout() -> void:
	var theme := UiKit.make_theme()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.theme = theme
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var side_bg := ColorRect.new()
	_side_bg = side_bg
	side_bg.color = Color(0.02, 0.02, 0.05)
	side_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	side_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(side_bg)
	var column := VBoxContainer.new()
	_column = column
	column.add_theme_constant_override("separation", 0)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(column)

	var world_holder := Control.new()
	_world_holder = world_holder
	world_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	world_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(world_holder)
	_field_fill = TextureRect.new()
	_field_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	_field_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_field_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_field_fill.modulate = Color(0.45, 0.42, 0.6)
	_field_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_holder.add_child(_field_fill)
	_field_bg = TextureRect.new()
	_field_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_field_bg.stretch_mode = TextureRect.STRETCH_SCALE
	_field_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_holder.add_child(_field_bg)
	var container := SubViewportContainer.new()
	_world_container = container
	container.stretch = true
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_holder.add_child(container)
	world_holder.resized.connect(_fit_world)
	var viewport := SubViewport.new()
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	container.add_child(viewport)
	battle = Battle.new()
	viewport.add_child(battle)
	hud = BattleHud.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.battle = battle
	world_holder.add_child(hud)

	# Plasma-Erzeuger und Energiekern (ersetzen die Kugelbahn): laufen ohne eigene Ansicht,
	# angezeigt werden sie in der Kampfanzeige (BattleHud)
	plasma = PlasmaCore.new()
	plasma.ammo = ammo
	add_child(plasma)
	hud.plasma = plasma

	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.theme = theme
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_overlay)

	updater = Updater.new()
	add_child(updater)
	Ads.setup(self)
	menu = MainMenu.new()
	menu.updater = updater
	if _update_preview:
		var fake := {"code": 999999999, "name": "1.0.3", "stamp": "15.12. 20:00",
			"notes": "Neu: Karten blättern sich auf, goldener Knopf „MAX LEVELN“, neuer Boss-Lebensbalken."}
		(func() -> void:
			updater.latest = fake
			updater.update_available.emit(fake)).call_deferred()
	menu.visible = false
	_overlay.add_child(menu)
	menu.play_requested.connect(start_level)
	menu.test_requested.connect(start_test)
	menu.mp_requested.connect(func(m: MpMatch) -> void: start_mp(0, m))
	menu.survival_requested.connect(func() -> void: start_survival())
	menu.space_requested.connect(start_space)
	menu.challenge_requested.connect(start_challenge)
	menu.time_run_requested.connect(start_time_run)
	menu.quality_changed.connect(battle.apply_quality)

	get_viewport().size_changed.connect(_fit_column)
	_fit_column()

	battle.enemy_killed.connect(_on_enemy_killed)
	battle.survival_stage.connect(func(st: int, warning: bool) -> void:
		var name := "Endphase" if st > SurvivalData.LAST_STAGE else L.t("Stufe %d") % st
		if warning:
			hud.show_banner(L.f("In 10 Sekunden: %s!", name), 3.0)
		elif st > 1:
			hud.show_banner("Endphase! Jede Minute ein Boss" if st > SurvivalData.LAST_STAGE else L.t(name) + "!", 2.5)
			Sfx.play("levelup", 0.0))
	battle.second_wind_used.connect(func() -> void:
		hud.show_banner("Zweiter Atem!")
		Sfx.play("levelup", 0.0))
	battle.wave_started.connect(func(w: int, total: int) -> void:
		if battle.mode != "survival":
			hud.set_wave(level, w, total)
		if w == 1 and _tail_note != "":
			hud.show_banner(_tail_note, 3.0)
			_tail_note = ""
		hud.set_next_wave(battle.next_wave_text())
		if w > 1 and test_run.is_empty():
			Save.track("waves")
			# Nach jeder geschafften Welle eine Karte wählen (Mockup „Karte nach der Welle“)
			pending_levelups += 1
			_card_wave = w - 1
			# Lernfreude, Kampfsimulator, Gefechtsübung, Hologrammakademie: mit Glück eine zweite Karte
			var chance := float(bonus.get("xp", 0.0))
			if chance > 0.0 and randf() < chance:
				pending_levelups += 1
				_extra_cards += 1
			_open_card_pick.call_deferred()
			var heal := float(bonus.get("heal", 0.0))
			if heal > 0.0:
				battle.repair_fence(heal, 0.0)
	)
	plasma.manual_pulled.connect(func() -> void:
		if test_run.is_empty():
			Save.track("pulls")
		battle.overdrive(OVERDRIVE_TIME)
		hud.show_banner("Energiekern!")
		Sfx.play("whoosh", 0.05))
	battle.fence_changed.connect(hud.set_fence)
	battle.damage_dealt.connect(hud.add_floater)
	battle.level_won.connect(_on_level_won)
	battle.test_round.connect(func(r: int) -> void:
		hud.show_banner("Welle %d · Durchgang %d" % [battle.wave, r])
		if _autotest:
			print("TESTKARTE Durchgang %d, Welle %d, Zeit %.0f s, Station %.0f/%.0f" % [r, battle.wave, battle.elapsed, battle.fence_hp, battle.fence_max]))
	battle.level_lost.connect(_on_level_lost)
	hud.pause_pressed.connect(_on_pause)
	hud.booster_pressed.connect(_use_booster)
	hud.tempo_pressed.connect(_toggle_tempo)


## Kampfbild auf den Rahmen der Anzeige legen (390 × 844, wie die Mockups): Bei gemaltem Schlachtfeld
## deckt das 3D-Bild genau das gemalte Bild ab, damit die Gegner auf der gemalten Brücke laufen.
## Der Rahmen füllt den ganzen Bildschirm, auch hinter der Selfie-Kamera: Planeten laufen einfach über den Rand,
## nichts wird gespiegelt oder angesetzt (Vorgabe 23.12.2026, Meldung 28.12.2026). Die Anzeige bleibt unter der Kamera.
func _fit_world() -> void:
	if _world_container == null or _world_holder == null:
		return
	var hs := _world_holder.size
	var on := battle != null and battle.field != ""
	var frame := field_frame(hs, MockView.safe_top)
	if not on:
		frame = Rect2(Vector2.ZERO, hs)
	_world_container.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_world_container.position = frame.position
	_world_container.size = frame.size
	_field_bg.position = frame.position
	_field_bg.size = frame.size
	_field_bg.visible = on
	_field_fill.visible = on
	if hud:
		hud.world_frame = frame


## Lage des Schlachtfelds auf einem Bildschirm der Größe hs mit top Bildpunkten Kamera-Aussparung
static func field_frame(hs: Vector2, top: float) -> Rect2:
	# Anzeige wie MockView._layout: unter der Kamera, mittig. Auf der Höhe der Helden liegen Bild und Anzeige aufeinander
	var hud_h := maxf(1.0, hs.y - top)
	var hud_sc := minf(hs.x / MockView.W, hud_h / MockView.H)
	var feet := top + (hud_h - MockView.H * hud_sc) * 0.5 + FIELD_HOLD * hud_sc
	# so groß, dass das Bild oben und unten bis zum Bildschirmrand reicht …
	var sc := maxf(feet / FIELD_HOLD, (hs.y - feet) / (MockView.H - FIELD_HOLD))
	# … und auch links und rechts; nur auf breiten Bildschirmen (Tablet, Fenster) steht daneben das abgedunkelte (_field_fill)
	var wide := maxf(sc, hs.x / MockView.W)
	if FIELD_HOLD - feet / wide <= FIELD_CUT:
		sc = wide
	return Rect2((hs.x - MockView.W * sc) * 0.5, feet - FIELD_HOLD * sc, MockView.W * sc, MockView.H * sc)


func _set_field(id: String) -> void:
	battle.set_field(id)
	var tex := Battlefields.texture(id) if id != "" else null
	if id != "" and tex == null:
		battle.set_field("")
	_field_bg.texture = tex
	_field_fill.texture = tex
	_fit_world()


## Selfie-Kamera (Display-Aussparung) oben: so viel Platz lassen die Bildschirme frei (MockView.safe_top)
func _update_safe_top() -> void:
	var vp := get_viewport().get_visible_rect().size
	var top := 0.0
	if _cam_test >= 0.0:
		top = _cam_test * vp.y / MockView.H   # Labor: --kamera=<Mockup-Punkte>
	elif OS.has_feature("mobile"):
		var win := Vector2(DisplayServer.window_get_size())
		var k := vp.y / maxf(1.0, win.y)
		for r in DisplayServer.get_display_cutouts():
			if r.position.y < win.y * 0.2:
				top = maxf(top, r.end.y * k + 3.0)
		if OS.has_feature("ios"):
			# iPhone: Notch/Dynamic Island meldet iOS nicht als Ausschnitt, sondern über den sicheren Bereich
			var safe := DisplayServer.get_display_safe_area()
			if safe.size.y > 0 and safe.position.y < win.y * 0.2:
				top = maxf(top, safe.position.y * k + 3.0)
	MockView.safe_top = top


func _fit_column() -> void:
	_update_safe_top()
	var vp := get_viewport().get_visible_rect().size
	var w := minf(vp.x, vp.y * MAX_ASPECT)
	_column.anchor_left = 0.5
	_column.anchor_right = 0.5
	_column.anchor_top = 0.0
	_column.anchor_bottom = 1.0
	_column.offset_left = -w * 0.5
	_column.offset_right = w * 0.5
	_column.offset_top = 0.0
	_column.offset_bottom = 0.0


var _perf_t := 0.0


func _update_boosters(delta: float) -> void:
	for i in _boosters.size():
		var id := _boosters[i]
		var full := MetaData.booster_cd(id, Save.booster_level(id)) * (1.0 - float(bonus.get("booster_cd", 0.0)))
		_booster_cd[i] = maxf(0.0, _booster_cd[i] - delta * battle.jam_factor())
		hud.set_booster_ready(i, 1.0 - _booster_cd[i] / full, _booster_cd[i])


func _use_booster(i: int) -> void:
	if state != "battle" or i >= _boosters.size() or _booster_cd[i] > 0.0 or not battle.running:
		return
	var id := _boosters[i]
	Tutorial.note_booster(self, id)
	var lvl := Save.booster_level(id)
	var power := MetaData.booster_power(lvl)
	match id:
		"luftangriff":
			battle.booster_air_strike(power * (1.0 + float(bonus.get("airstrike", 0.0))))
		"medipack":
			battle.repair_fence(0.25 * power * (1.0 + float(bonus.get("medipack", 0.0))), 0.0)
			battle.fence_heal_fx("medipack_heilung", [-2.8, 0.0, 2.8])
		"zeitlupe":
			battle.booster_slow(power)
		"kuppel":
			battle.booster_dome(power)
		"munition":
			ammo.add("normal", int(25 * power))
	_booster_cd[i] = MetaData.booster_cd(id, lvl) * (1.0 - float(bonus.get("booster_cd", 0.0)))
	Sfx.play("whoosh", 0.05)
	hud.show_banner(L.t(MetaData.BOOSTERS[id]["title"]) + "!")


## Antippen im Kampfbild: nächster Held mit bereiter Superfähigkeit löst sie aus.
func _unhandled_input(event: InputEvent) -> void:
	if state != "battle" or not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var local := mb.position - _world_container.global_position
	if not Rect2(Vector2.ZERO, _world_container.size).has_point(local):
		return
	var best: Hero = null
	var best_d := 110.0
	for h in battle.heroes:
		if not h.ult_ready():
			continue
		var p := battle.camera.unproject_position(h.global_position + Vector3(0, 1.2, 0))
		var dist := p.distance_to(local)
		if dist < best_d:
			best = h
			best_d = dist
	if best and best.activate_ult():
		hud.show_banner(L.t(Hero.ULTS[best.family()][0]) + "!")
		get_viewport().set_input_as_handled()
		return
	_tap_focus(local)


## Zielmarkierung: Antippen eines Gegners lässt alle Helden ihn zuerst beschießen; derselbe noch einmal hebt
## die Markierung auf, ein anderer übernimmt sie. Getroffen ist, wer nah genug am Fingerpunkt steht.
func _tap_focus(local: Vector2) -> void:
	var cam := battle.camera
	var pick: Enemy = null
	var pick_d := INF
	for e in battle.enemies:
		if not is_instance_valid(e) or not e.alive or cam.is_position_behind(e.aim_point()):
			continue
		var p := cam.unproject_position(e.aim_point())
		var edge := cam.unproject_position(e.aim_point() + cam.global_transform.basis.x * e.radius())
		var reach := maxf(38.0, p.distance_to(edge) * 1.3)
		var dist := p.distance_to(local)
		if dist < reach and dist < pick_d:
			pick = e
			pick_d = dist
	if pick == null:
		return
	battle.set_focus(null if pick == battle.focus else pick)
	get_viewport().set_input_as_handled()


## Automatische Grafikstufe: Kommt das Gerät im Kampf nicht mit (Median der Bildzeit über 2 s
## über 22 ms, also unter etwa 45 Bildern pro Sekunde), eine Stufe herunter (battle.apply_quality).
## Die ersten Sekunden nach dem Start zählen nicht (Laden, erste Effekte).
const PERF_LIMIT_MS := 22.0
const PERF_MAX_LEVEL := 3
var _perf_frames: PackedFloat32Array = []
var _perf_last := 0
var _perf_skip := 0.0


func _watch_performance(delta: float) -> void:
	var now := Time.get_ticks_usec()
	var ms := (now - _perf_last) / 1000.0
	_perf_last = now
	if state != "battle" or _autotest or get_tree().paused:
		_perf_frames.clear()
		_perf_skip = 3.0
		return
	if _perf_skip > 0.0:
		_perf_skip -= delta / maxf(0.01, Engine.time_scale)
		return
	_perf_frames.append(ms)
	if _perf_frames.size() < 120:
		return
	var sorted := _perf_frames.duplicate()
	sorted.sort()
	var median: float = sorted[sorted.size() / 2]
	_perf_frames.clear()
	var lvl := int(Save.data.get("perf_level", 0))
	if median > PERF_LIMIT_MS and lvl < PERF_MAX_LEVEL and Save.data.get("quality", "hoch") == "hoch":
		Save.data["perf_level"] = lvl + 1
		Save.save_game()
		battle.apply_quality()
		_perf_skip = 1.0   # Umstellen selbst kostet kurz


func _process(delta: float) -> void:
	# Das Menü liegt bildschirmfüllend darüber: den Rand darunter nicht zeichnen
	_side_bg.visible = not menu.visible
	_watch_performance(delta)
	if state in ["hero_select", "battle", "cards"]:
		BattleWarm.poll(battle)
	# Kampfmusik nur im laufenden Kampf (auch Pause und Kartenwahl), sonst die ruhige Menümusik
	Sfx.set_track("battle" if state in ["battle", "paused", "cards", "space"] else "menu")
	if state == "battle":
		_update_boosters(delta)
		if mp and mp_match:
			_update_mp(delta)
	# Leistungsmessung für Tests im Browser (erscheint in der Browser-Konsole)
	_perf_t += delta / maxf(0.01, Engine.time_scale)
	if _perf_t >= 2.0 and state == "battle":
		_perf_t = 0.0
		print("PERF fps=%d tempo=%d gegner=%d kugeln=%d knoten=%d physik_ms=%.1f bild_ms=%.1f" % [
			Engine.get_frames_per_second(), tempo, battle.enemies.size(), plasma.ball_count(),
			Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
			Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	if _menu_shot != "" and (state == "menu" or _menu_shot_t > 0):
		_menu_shot_t += 1
		var parts := _menu_shot.split(",")
		if _menu_shot_t == 40 and parts.size() > 1 and parts[1] == "sieg-doppelt" and _screen is ResultScreen:
			(_screen as ResultScreen).double_pressed.emit()
		if _menu_shot_t == 5 and parts.size() > 1:
			if parts[1].begins_with("planet:"):
				# „Neuer Planet entdeckt“ fürs Bild, z. B. --menushot=bild.png,planet:51
				show_planet(int(parts[1].get_slice(":", 1)), show_menu)
			elif parts[1] == "sieg" or parts[1] == "sieg-doppelt":
				# Siegfenster fürs Bild (wie im Mockup: Level 4, drei Helden); „sieg-doppelt“ tippt „Verdoppeln“
				level = 4
				Save.add_hero_cards("dusty", 30)
				_show_result(true, {"gold": 1366, "stars": 3, "pass": 20, "cards": [{"hero": "dusty", "amount": 7},
					{"hero": "iska", "amount": 7}, {"hero": "margot", "amount": 7}]})
			elif parts[1] == "niederlage":
				level = 45
				_show_result(false, {"gold": 540, "stars": 0, "pass": 0, "cards": [{"hero": "dusty", "amount": 7},
					{"hero": "iska", "amount": 7}, {"hero": "margot", "amount": 7}]})
			elif parts[1].begins_with("werbung") and Ads.on:
				# Ankündigung der Pflichtwerbung („werbung“) oder die Testanzeige („werbung:anzeige“)
				if parts[1].ends_with(":anzeige"):
					AdWindow.open(self, "pflicht", Callable())
				else:
					AdWindow.announce(self, true)
			elif parts[1] == "alter" and Ads.on:
				Ads.ask_age()
			elif parts[1].begins_with("feier"):
				# Belohnungs-Feier fürs Bild, z. B. --menushot=bild.png,feier oder feier:parts (Booster-Teile)
				if parts[1] == "feier:parts":
					menu.celebrate("parts", "+6 Booster-Teile", Color(1.0, 0.65, 0.25))
				else:
					menu.celebrate("gold", "+150 Gold")
			elif parts[1] == "profil":
				menu.open_profile()
			elif parts[1].begins_with("einstellungen"):
				# „einstellungen:aus“: alle Schalter auf aus bzw. die zweite Wahl (ändert den Spielstand)
				if parts[1].ends_with(":aus"):
					Save.data["sound"] = false
					Save.data["music"] = false
					Save.data["menu_sound"] = false
					Save.data["battle_sound"] = false
					Save.data["quality"] = "sparsam"
					Save.data["fx_stil"] = "bisher"
				menu.open_settings()
			elif parts[1].begins_with("neu"):
				# Fenster „Was ist neu?“, z. B. --menushot=bild.png,neu oder neu:unten (ganz nach unten geblättert)
				menu.show_tab("kampf")
				menu.open_news()
				if parts[1].ends_with(":unten"):
					var nb := menu._boards[-1] as NewsBoard
					nb.scroll = nb.max_scroll()
			elif parts[1] == "gegner":
				# langer Hinweis ohne Unterzeile: Fenster so hoch wie möglich, der Text lässt sich verschieben
				menu._open_bestiary()
			elif parts[1] == "energie":
				menu.open_energy()
			elif parts[1].begins_with("pause"):
				# Pausenfenster fürs Bild mit den Werten des Mockups, z. B. --menushot=bild.png,pause[:test|:mp|:survival]
				var how := parts[1].get_slice(":", 1) if ":" in parts[1] else "level"
				_set_screen(PauseWindow.new({"mode": how, "level": 12, "world": "Frostnebel", "wave": 6 if how == "mp" else 3,
					"waves": 8, "place": 2, "left": 134.0, "stage": 2, "secs": 552.0}))
			elif parts[1] == "liga-info":
				# Hinweis mit langem Text fürs Bild (Rangliste: „So funktioniert die Liga“)
				load("res://scripts/ui/screens/board_rangliste.gd").show_league_info(menu)
			elif parts[1].begins_with("name"):
				# Namensfenster fürs Bild, z. B. --menushot=bild.png,name:Hitler (zeigt den Hinweis); „name-warte“: Name eben
				# geändert, der nächste Wechsel geht erst in 30 Tagen (ändert den Spielstand)
				if parts[1] == "name-warte":
					Save.data["name_set"] = 1
					Save.data["name_time"] = int(Time.get_unix_time_from_system())
				menu.open_name_edit(parts[1].get_slice(":", 1) if ":" in parts[1] else "")
			elif parts[1].begins_with("erfolg:"):
				# Erfolgsmeldung fürs Bild wie in den freigegebenen Vorlagen (Vorlage_Raw/Neue_Erfolgsmeldung), z. B.
				# --menushot=bild.png,erfolg:gems|gold|energy|iska (Heldenkarten, 20/30); erfolg:fritzi:ohne = ohne Serie
				var what := parts[1].get_slice(":", 1)
				var chip := "" if parts[1].ends_with(":ohne") else "Serie: 10 Tage · noch 4 bis zur Treue-Truhe"
				match what:
					"gems":
						menu.reward_success([{"type": "gems", "amount": 10}], "Tag 3 · Tägliche Belohnung", chip)
					"gold":
						menu.reward_success([{"type": "gold", "amount": 300}], "Tag 5 · Tägliche Belohnung", chip)
					"energy":
						menu.reward_success([{"type": "energy", "amount": 10}], "Tag 6 · Tägliche Belohnung", chip)
					_:
						Save.data["unlocked"] = GameData.HERO_IDS.duplicate()
						# Karten wie in der Vorlage (20 von gut 30 für die nächste Stufe)
						Save.data["heroes"][what]["level"] = 7
						Save.data["heroes"][what]["cards"] = 20
						menu.reward_success([{"type": "hero", "hero": what, "amount": 5}], "Tag 4 · Tägliche Belohnung", chip)
			else:
				if parts.size() > 2 and parts[2] == "lager-voll":
					# Testzustand fürs Bild: alle Champions, Gebäude 1–15 gebaut, Lager voll
					Save.data["unlocked"] = GameData.HERO_IDS.duplicate()
					Save.data["max_level"] = 20
					for i in range(1, 16):
						var bid := "%02d" % i
						if not BaseData.by_champion(bid):
							Save.base()[bid] = {"level": 2, "stock": 999.0, "time": Time.get_unix_time_from_system()}
					menu.show_tab(parts[1])
				elif parts.size() > 2 and parts[2].begins_with("eingesammelt"):
					# Fenster „Alles eingesammelt!“ mit den ersten n Gebäuden des Mockups (eingesammelt:1, :4, :8)
					menu.show_tab(parts[1])
					var demo := [["01", "gold", 960], ["03", "cards", 12], ["05", "energy", 6], ["13", "gems", 3],
						["07", "gold", 1440], ["25", "gold", 2400], ["26", "cards", 22], ["16", "stars", 1]]
					menu.open_collected(demo.slice(0, maxi(1, parts[2].get_slice(":", 1).to_int())))
				elif parts.size() > 2 and parts[2] == "munition-beispiel":
					# Beispielstand wie im Mockup: drei Zustände (kaufbar, zu teuer, MAX), 662 Gold
					Save.data["ammo_up"] = {"rate": 6, "cap": 4, "start": 10, "lever": 3, "count": 0, "gate": 0}
					Save.data["gold"] = 662
					menu.sub_tab[parts[1]] = "munition"
					menu.show_tab(parts[1])
				elif parts.size() > 2 and parts[2].begins_with("bau:"):
					# Gebäudefenster fürs Bild: bau:<id>, gebaut mit halbvollem Lager (bau:<id>:leer = noch nicht gebaut)
					Save.data["max_level"] = 20
					var bid2 := parts[2].get_slice(":", 1)
					if parts[2].get_slice(":", 2) == "reich":
						# bau:<id>:reich = viel Gold und Sterne, Kommandozentrale auf 12 (Knopf „Maximales Level“)
						Save.base()["01"] = {"level": 12, "stock": 0.0, "time": Time.get_unix_time_from_system()}
						Save.base()[bid2] = {"level": 2, "stock": 3.0, "time": Time.get_unix_time_from_system()}
						Save.data["gold"] = 9000
						Save.data["stars"] = 40
					elif parts[2].get_slice_count(":") < 3:
						Save.base()[bid2] = {"level": 2, "stock": 3.0, "time": Time.get_unix_time_from_system()}
					menu.show_tab(parts[1])
					menu.open_building(bid2)
				elif parts.size() > 2 and parts[2].begins_with("chancen:"):
					# Chancen einer Truhe über der Shop-Seite „Truhen“, z. B. --menushot=bild.png,shop,chancen:gold
					# (gratis, held, silber, gold); mit Level dahinter für die Gratis-Truhe, z. B. chancen:gratis:12
					if parts[2].get_slice_count(":") > 2:
						Save.data["max_level"] = clampi(int(parts[2].get_slice(":", 2)), 1, GameData.LEVEL_COUNT)
					menu.sub_tab[parts[1]] = "truhen"
					menu.show_tab(parts[1])
					menu.open_board("Truhen-Chancen-%s.dc.html" % parts[2].get_slice(":", 1).capitalize())
				elif parts.size() > 2 and parts[2].begins_with("board:"):
					# beliebiges Fenster fürs Bild, z. B. --menushot=bild.png,kampf,board:Spielmodi.dc.html[:test]
					menu.show_tab(parts[1])
					menu.open_board(parts[2].get_slice(":", 1))
					if parts[2].get_slice_count(":") > 2:
						menu.open_test_map()
				elif parts.size() > 2 and parts[2].begins_with("geschenk:"):
					# Geschenkte Käufe der Testphase fürs Bild, z. B. --menushot=bild.png,shop,geschenk:paket2 (zeigt die
					# Erfolgsmeldung); geschenk:paket2+werbefrei:still = nur verbuchen (Shop danach); dahinter optional ein
					# Fenster oder Unterreiter, z. B. geschenk:kartentruhe:still:Kartenpaket.dc.html oder
					# geschenk:paket0:still:aufladen (ändert den Spielstand)
					var still := parts[2].get_slice(":", 2) == "still"
					var extra := parts[2].get_slice(":", 3) if parts[2].get_slice_count(":") > 3 else ""
					if extra != "" and not extra.ends_with(".dc.html"):
						menu.sub_tab[parts[1]] = extra
					menu.show_tab(parts[1])
					for gid in parts[2].get_slice(":", 1).split("+"):
						if still:
							Save.gift_take(gid)
						else:
							menu.gift(gid)
					if still:
						menu.show_tab(parts[1])
					if extra.ends_with(".dc.html"):
						menu.open_board(extra)
				elif parts.size() > 2 and parts[2].begins_with("angebot:"):
					# Angebote fürs Bild: angebot:<Level>[:<Datum JJJJ-MM-TT>][:<Kürzel>] = Hauptseite oder Shop mit diesem Level an
					# diesem Tag (12 Uhr), mit Kürzel das Fenster dazu, z. B. --menushot=bild.png,kampf,angebot:12:2027-01-02:woche
					Save.data["max_level"] = clampi(int(parts[2].get_slice(":", 1)), 1, GameData.LEVEL_COUNT)
					menu.selected_level = int(Save.data["max_level"])
					if parts[2].get_slice_count(":") > 2:
						Offers.fake_now = Time.get_unix_time_from_datetime_string(parts[2].get_slice(":", 2) + "T12:00:00")
					menu.show_tab(parts[1])
					if parts[2].get_slice_count(":") > 3:
						menu.open_offer(parts[2].get_slice(":", 3))
				elif parts.size() > 2 and parts[2].begins_with("aufleveln:"):
					# „Held aufleveln“ fürs Bild, z. B. --menushot=bild.png,sammlung,aufleveln:volta; mit drittem Teil das
					# Fähigkeiten-Fenster dazu: aufleveln:volta:supe (Superfähigkeit), :kett oder :luft (Kampfkarten)
					menu.show_tab(parts[1])
					HeroBoard.start_hero = parts[2].get_slice(":", 1)
					if parts[2].get_slice(":", 2) == "reich":
						# aufleveln:<held>:reich = Karten, Gold und Kommandozentrale für den Knopf „Maximales Level“
						Save.base()["01"] = {"level": 6, "stock": 0.0, "time": Time.get_unix_time_from_system()}
						Save.data["heroes"][HeroBoard.start_hero]["cards"] = 120
						Save.data["gold"] = 5000
					elif parts[2].get_slice(":", 2) == "faehig":
						# aufleveln:<held>:faehig = Heldenstufe 5 und Gold: Fähigkeiten lassen sich verbessern (grüner Hinweis)
						Save.data["heroes"][HeroBoard.start_hero]["level"] = 5
						Save.data["gold"] = 5000
					elif parts[2].get_slice(":", 2) == "eins":
						# aufleveln:<held>:eins = genau eine Stufe bezahlbar (kein Knopf „MAX LEVELN“)
						var hl := Save.hero_level(HeroBoard.start_hero)
						Save.data["heroes"][HeroBoard.start_hero]["cards"] = MetaData.hero_cards_needed(hl)
						Save.data["gold"] = MetaData.hero_gold_needed(hl) + 10
					menu.open_board("Artboard-seqx-c6i2.dc.html")
					if parts[2].get_slice_count(":") > 2 and not parts[2].get_slice(":", 2) in ["reich", "eins", "faehig"]:
						(menu._boards[-1] as HeroBoard)._open_skill(parts[2].get_slice(":", 2))
				elif parts.size() > 2 and parts[2].begins_with("forschung:"):
					# Bereich der Tech-Werft fürs Bild, z. B. --menushot=bild.png,upgrades,forschung:technik
					menu.sub_tab["upgrades"] = "technik"
					menu.sub_tab["tech_area"] = parts[2].get_slice(":", 1)
					menu.show_tab(parts[1])
				elif parts.size() > 2 and parts[2].begins_with("talentinfo:"):
					# Talent-Fenster fürs Bild, z. B. --menushot=bild.png,upgrades,talentinfo:schnelllader:3
					var tid := parts[2].get_slice(":", 1)
					Save.data["talents"][tid] = int(parts[2].get_slice(":", 2))
					menu.sub_tab["upgrades"] = "talente"
					menu.show_tab(parts[1])
					(menu._mock as UpgradesTab).open_talent_info(tid)
				elif parts.size() > 2 and parts[2].begins_with("held:"):
					menu.show_tab(parts[1])
					HeroLockBoard.hero = parts[2].get_slice(":", 1)
					menu.open_board("Helden-Meldung.dc.html")
				elif parts.size() > 2 and parts[2].begins_with("stand:"):
					# Spielstand fürs Bild: bis zu diesem Level gespielt, z. B. --menushot=bild.png,kampf,stand:155;
					# mit „:planet“ dahinter die Meldung „Neuer Planet entdeckt“ dieses Levels
					var lv := clampi(int(parts[2].get_slice(":", 1)), 1, GameData.LEVEL_COUNT)
					Save.data["max_level"] = lv
					menu.selected_level = lv
					menu.show_tab(parts[1])
					if parts[2].get_slice_count(":") > 2:
						show_planet(lv, func() -> void: pass)
				elif parts.size() > 2 and parts[2].begins_with("modi:"):
					# Auswahl „Spielmodi“ fürs Bild: modi:<Level>[:<Modus>], Modus wie in ModesBoard.picked (ändert den Spielstand)
					var mp := parts[2].split(":")
					Save.data["max_level"] = int(mp[1])
					menu.selected_level = int(mp[1])
					Save.data["won_levels"].append("N%d" % (int(mp[1]) - 1))
					menu.show_tab(parts[1])
					menu.open_board("Spielmodi.dc.html")
					if mp.size() > 2:
						(menu._boards[-1] as ModesBoard).pick(mp[2])
				elif parts.size() > 2 and parts[2].begins_with("ueberleben"):
					# Modus Überleben fürs Bild, z. B. --menushot=bild.png,kampf,ueberleben:werkstatt (start, werkstatt,
					# rangliste, vorn, beste, ergebnis, kachel); setzt einen Beispielstand (ändert den Spielstand).
					# „vorn“: Rangliste mit einer Wochenzeit, die unter den ersten sieben liegt
					var sv := Save.surv()
					sv["best"] = 626.0
					sv["shards"] = 740
					sv["shop"] = {"schild": 3, "plasma": 2, "karten": 1, "bossjaeger": 5}
					sv["week"] = SurvivalData.week(Time.get_unix_time_from_system())
					sv["week_best"] = 581.0
					sv["week_games"] = 3
					Save.data["won_levels"].append("N25")
					var what := parts[2].get_slice(":", 1) if parts[2].get_slice_count(":") > 1 else "start"
					if what == "vorn":
						sv["week_best"] = 1100.0
						what = "rangliste"
					menu.show_tab(parts[1])
					if what == "kachel":
						menu.open_board("Spielmodi.dc.html")
					elif what == "ergebnis":
						menu.visible = false
						_column.visible = true
						var rec := {"secs": 626.0, "bosses": 3, "shards": SurvivalData.shards(626.0, 3), "best_before": 581.0,
							"new_best": true, "medals": 3, "new_medals": 0, "week_rank_before": 7, "week_rank": 5, "best": 626.0, "kills": 512}
						_set_screen(SurvivalResult.new(rec))
						return
					else:
						menu.open_survival("rangliste" if what == "beste" else what)
						if what == "beste":
							(menu._boards[-1] as SurvivalBoard).list = "best"
				elif parts.size() > 2 and parts[2].begins_with("raum"):
					# Weltraumschlacht fürs Bild (setzt einen Beispielstand): raum:kachel, raum:start, raum:wahl, raum:liga,
					# raum:kampf:<Arena>:<Sekunde>[:<Boss>[:<Held>]], raum:karten, raum:held, raum:pause, raum:sieg, raum:niederlage
					Save.data["won_levels"].append("N30")
					# mit Liga: raum:liga:<Kometen>[:rang|ligen[:<Tag>]], raum:start:<Kometen>, raum:hinweis, raum:finale, raum:saison,
					# raum:ergebnis:<vorher>:<Stufe>:<Sekunden>:<gewonnen 0/1>, raum:abzeichen
					var rs := Save.space()
					rs.merge({"comets": 185, "season": SpaceLeague.season(Save._now()), "season_games": 9, "games": 9, "win": {"tier": 2, "secs": 268.0}, "at": Save._now()}, true)
					Save.data["won_levels"].append_array(["N1", "N2"])
					for id in ["fuenkchen", "bello"]:   # zwei freigeschaltet, die übrigen mit Schloss
						if not Save.data["unlocked"].has(id):
							Save.data["unlocked"].append(id)
					var rp := parts[2].split(":")
					menu.show_tab(parts[1])
					if rp[1] == "kachel":
						menu.open_board("Spielmodi.dc.html")
					elif rp[1] in ["start", "wahl", "liga"]:
						if rp.size() > 2:
							rs["comets"] = int(rp[2])
							rs["tier"] = "schwer"
						menu.open_space(rp[1])
						if rp.size() > 3:
							(menu._boards[-1] as SpaceBoard).tab = rp[3]
						if rp.size() > 4:   # Rangliste an diesem Tag der Saison
							(menu._boards[-1] as SpaceBoard)._rows = SpaceLeague.window(Save.space_board(SpaceLeague.START + int(rp[4]) * 86400))
							(menu._boards[-1] as SpaceBoard)._rows_t = 1e9
					elif rp[1] in ["hinweis", "finale", "saison"]:
						rs["notice"] = rp[1] == "hinweis"
						if rp[1] != "hinweis":
							rs["finale"] = {"season": 1, "league": 4, "comets": 1720, "rank": 5}
							rs["best_league"] = 4
						menu.show_space_season()
						if rp[1] == "saison":
							(menu._boards[-1] as SpaceSeasonBoard).view = "saison"
					elif rp[1] == "abzeichen":
						rs["badges"] = [[0, 3], [1, 4], [2, 2]]
						menu.open_profile()
					elif rp[1] == "ergebnis":
						rs["comets"] = int(rp[2])
						var res := Save.space_record(rp[3], float(rp[4]), rp[5] == "1")
						res.merge({"won": rp[5] == "1", "secs": float(rp[4]), "kills": 214, "level": 13, "boss": "Der Kristallriese", "boss_seen": true, "team": ["dusty", "iska", "brocken"]})
						_set_screen(SpaceResult.new(res))
					elif rp[1] == "schloss":   # Fenster zum Freischalten über der Heldenwahl: raum:schloss:<Held>
						menu.open_space("wahl")
						(menu._boards[-1] as SpaceBoard)._open_locked(rp[2] if rp.size() > 2 else "lilli")
					else:
						start_space(rp[5] if rp.size() > 5 else "dusty", "mittel", rp[2] if rp.size() > 2 else "neon", rp[4] if rp.size() > 4 else "")
						space.demo_state(rp[1], float(rp[3]) if rp.size() > 3 else 90.0)
						return
				elif parts.size() > 2 and parts[2].begins_with("zeit"):
					# Monats-Event „Zeitlauf“ fürs Bild (setzt einen Beispielstand): zeit:kachel, zeit:start, zeit:strecken,
					# zeit:neu, zeit:ende (Belohnung), zeit:abzeichen, zeit:ergebnis:<Sekunden>:<gewonnen 0/1>, zeit:kampf
					TimeRun.start = Save._now() - 86400
					Save.data["won_levels"].append("N10")
					var zp := parts[2].split(":")
					var zr := Save.run_state()
					zr.merge({"at": Save._now(), "tries": 1, "date": Save.today(), "games": 6}, true)
					zr["best"] = {} if zp[1] == "neu" else {"1": 312.0, "2": 335.0, "3": 298.0, "4": 341.0}
					menu.show_tab(parts[1])
					match zp[1]:
						"kachel":
							menu.open_board("Spielmodi.dc.html")
						"ende":
							menu.add_child(TimeReward.new(menu))
						"abzeichen":
							Save.space()["badges"] = [[1, 4], [2, 2]]
							Save.event_badges().append(["zeitlauf", 5])
							menu.open_profile()
						"ergebnis":
							var zi := Save.run_record(2, float(zp[2]), zp[3] == "1")
							zi.merge({"wave": 7, "gold": 640})
							menu.visible = false
							_column.visible = true
							_show_time_result(zi)
							return
						"kampf":
							start_time_run(3)
							return
						_:
							menu.open_time_run("strecken" if zp[1] == "strecken" else "start")
							(menu._boards[-1] as TimeRunBoard).now_test = TimeRun.start + 19 * 86400
				elif parts.size() > 2 and parts[2].begins_with("challenge"):
					# Modus Challenge fürs Bild, z. B. --menushot=bild.png,kampf,challenge (Liste), challenge:<Planet>:<Kiste>
					# (Fenster der Kiste), challenge:kachel, challenge:sieg:<Planet>:<Kiste>, challenge:niederlage:<Planet>:<Kiste>;
					# setzt einen Beispielstand: Abenteuer bis Level 34, sechs Kisten offen (ändert den Spielstand)
					Save.data["max_level"] = 34
					Save.chal()["done"] = ["1-1", "1-2", "1-3", "2-1", "2-2", "3-1"]
					var cp := parts[2].split(":")
					menu.show_tab(parts[1])
					if cp.size() == 2 and cp[1] == "kachel":
						menu.open_board("Spielmodi.dc.html")
					elif cp.size() == 4:
						var cinfo := {"won": cp[1] == "sieg", "planet": int(cp[2]), "tier": int(cp[3]), "wave": 5, "waves": 7,
							"first": cp[1] == "sieg", "new": [], "rewards": [["gold", 520]]}
						if cp[1] == "sieg":
							cinfo["rewards"] = ChallengeData.rewards(int(cp[2]), int(cp[3]))
							cinfo.merge(Save.challenge_win(int(cp[2]), int(cp[3])), true)
							cinfo["first"] = true
						menu.visible = false
						_column.visible = true
						_set_screen(ChallengeResult.new(cinfo))
						return
					else:
						menu.open_challenge()
						if cp.size() == 3:
							(menu._boards[-1] as ChallengeBoard).picked = [int(cp[1]), int(cp[2])]
				elif parts.size() > 2 and parts[2].begins_with("rad:"):
					# Glücksrad fürs Bild mit festem Gewinn, z. B. --menushot=bild.png,kampf,rad:0[:abholen]
					# (Eintrag aus MetaData.WHEEL; „abholen“ tippt danach ABHOLEN und zeigt die Erfolgsmeldung)
					menu.show_tab(parts[1])
					var wb_script: GDScript = load("res://scripts/ui/screens/board_artboard-zqpq.gd")
					wb_script.set("test_prize", int(parts[2].get_slice(":", 1)))
					Save.data["wheel_date"] = ""
					menu.open_board("Artboard-zqpq.dc.html")
					var wb: Variant = menu._boards[-1]
					# rad:-1 zeigt das Rad ungedreht (Felder mit Mengen lesbar)
					if int(parts[2].get_slice(":", 1)) >= 0:
						wb._spin()
						wb._finish()
					if parts[2].get_slice_count(":") > 2:
						wb.handle({"href": "Main.dc.html"})
				elif parts.size() > 2 and parts[2].begins_with("holen:"):
					# Abholen fürs Bild (Prüfung der Belohnungen): holen:tag:<1..7> tippt in der täglichen Belohnung auf
					# Abholen, holen:mission:<0..2> holt die Mission dieser Zeile (vorher als geschafft markiert)
					menu.show_tab(parts[1])
					var what := parts[2].get_slice(":", 1)
					var n := int(parts[2].get_slice(":", 2))
					if what == "tag":
						Save.data["daily_streak"] = n - 1
						Save.data["daily_date"] = Save._yesterday() if n > 1 else ""
						menu.open_daily()
						menu._boards[-1]._claim()
					else:
						var id := str(Save.missions()["ids"][n])
						Save.missions()["progress"][id] = int(Save.mission_def(id)["goal"])
						menu.open_board("Missionen.dc.html")
						menu._boards[-1].refresh()
						menu._boards[-1].row_pressed(n)
				elif parts.size() > 2 and parts[2] == "mission-zelle":
					# Tagesmissionen mit Glückstag fürs Bild: die zweite Mission trägt eine Kampfzelle
					menu.show_tab(parts[1])
					Save.missions()["cell"] = Save.missions()["ids"][1]
					menu.open_board("Missionen.dc.html")
				elif parts.size() > 2 and parts[2].begins_with("zellen"):
					# Fenster „Kampfzellen“ fürs Bild, z. B. --menushot=bild.png,kampf,zellen[:leer|:hinweis];
					# „leer“: Zellen aufgebraucht, „hinweis“: die einmalige Erklärung (nur für Prüfbilder: ändert den Spielstand)
					menu.show_tab(parts[1])
					menu.open_board("Spielmodi.dc.html")
					var how := parts[2].get_slice(":", 1) if parts[2].get_slice_count(":") > 1 else ""
					if how == "hinweis":
						Save.data["cells_notice"] = true
						menu.show_cells_notice()
					else:
						if how == "leer":
							Save.data["cells"] = {"date": Save.today(), "free": 0, "stock": 0, "used": 0}
						menu.open_cells()
				elif parts.size() > 2 and parts[2].begins_with("liga:"):
					# Liga fürs Bild: so viele Pokale, z. B. --menushot=bild.png,kampf,liga:650[:suche|:aufstieg|:neu]
					# (Rangliste, Gegnersuche, Feier beim Aufstieg in eine Stufe bzw. in eine neue Liga; ändert den Spielstand)
					Save.data["trophies"] = int(parts[2].get_slice(":", 1))
					Save.mp()["league"] = MpData.league_index(Save.trophies())
					menu.show_tab(parts[1])
					var what := parts[2].get_slice(":", 2) if parts[2].get_slice_count(":") > 2 else ""
					if what == "ergebnis":
						# Ergebnis eines Kampfes mit erfundenen Werten (Platz 1)
						var tr := Save.trophies()
						var rows: Array = [
							{"name": "DU", "hero": "dusty", "kills": 212, "bosses": 1, "secs": 300.0, "me": true, "trophies": tr},
							{"name": "Fröhliche Eule 9", "hero": "nova", "kills": 187, "bosses": 1, "secs": 300.0, "trophies": tr + 20},
							{"name": "Kapitän Keks", "hero": "pip", "kills": 141, "bosses": 0, "secs": 244.0, "trophies": tr - 15},
							{"name": "Mächtiges Ufo 42", "hero": "iska", "kills": 96, "bosses": 0, "secs": 171.0, "trophies": tr + 5}]
						menu.visible = false
						_column.visible = true
						_set_screen(MpResultScreen.new({"place": 1, "standings": MpData.rank(rows), "delta": 30, "gold": 850, "pass": 30,
							"trophies": tr, "rank": Save.mp_rank_name()}))
						return
					menu.open_board("MP-Gegnersuche.dc.html" if what == "suche" else "Rangliste.dc.html")
					if what == "aufstieg" or what == "neu":
						menu.add_child(LeagueUp.make(Save.mp_league(), Save.mp_rank_name(), what == "neu"))
				elif parts.size() > 2 and parts[2].begins_with("scroll:"):
					# Liste eines Reiters verschieben fürs Bild, z. B. --menushot=bild.png,sammlung,scroll:400
					menu.show_tab(parts[1])
					if is_instance_valid(menu._mock) and menu._mock.has_method("scroll_to"):
						menu._mock.scroll_to(float(parts[2].get_slice(":", 1)))
				else:
					if parts.size() > 2:
						menu.sub_tab[parts[1]] = parts[2]
					menu.show_tab(parts[1])
		if _menu_shot_t == (25 if parts.size() > 1 and parts[1].begins_with("feier") else 90):
			get_viewport().get_texture().get_image().save_png(parts[0])
			print("BILD gespeichert: ", parts[0])
			get_tree().quit()
	if _card_shot != "" and state == "battle" and battle.elapsed > 6.0:
		_show_card_shot()
	if _focus_test >= 0.0 and state == "battle" and battle.elapsed > _focus_test:
		var big: Enemy = null
		for e in battle.enemies:
			if e.alive and e.ready_as_target() and (big == null or e.size > big.size):
				big = e
		if big:
			_focus_test = -1.0
			_tap_focus(battle.camera.unproject_position(big.aim_point()))
			print("FOKUS gesetzt: ", big.kind, " ok=", battle.focus == big)
	# Prüfbild: --shot=pfad.png (nach 8 s Kampf) oder --shot=pfad.png@45 (nach 45 s)
	if _shot_path != "" and _shot_series == 0 and battle != null:
		# bis kurz vor dem Bild nichts zeichnen, das spart ohne Grafikkarte Minuten (braucht --fixed-fps)
		RenderingServer.render_loop_enabled = battle.elapsed > float(_shot_path.get_slice("@", 1) if "@" in _shot_path else "8") - 0.5
	if _shot_path != "" and state == "battle" and battle.elapsed > (float(_shot_path.get_slice("@", 1)) if "@" in _shot_path else 8.0):
		var sp := _shot_path.get_slice("@", 0)
		if _shot_series > 0:
			# Bilderfolge (--bildfolge=anzahl,abstand): ein Bild je Abstand, danach Ende
			if battle.elapsed >= _shot_series_next:
				if _shot_series_next <= 0.0:
					_shot_series_next = battle.elapsed
				_shot_series_next += _shot_series_dt
				get_viewport().get_texture().get_image().save_png(sp.replace(".png", "_%02d.png" % _shot_series_i))
				_shot_series_i += 1
				if _shot_series_i >= _shot_series:
					print("BILD gespeichert: ", sp)
					get_tree().quit()
		else:
			get_viewport().get_texture().get_image().save_png(sp)
			print("BILD gespeichert: ", sp)
			get_tree().quit()
	if _autotest and state == "battle":
		if battle.elapsed > (1800.0 if survival else 900.0):
			_finish_autotest("timeout")
		# Booster setzt der Test immer ein, sobald sie bereit sind; den Hebel nur mit --pull
		_auto_pull_t -= delta
		if _auto_pull_t <= 0.0:
			_auto_pull_t = 1.0
			if _auto_pull:
				plasma.try_manual_pull()
			for i in (0 if _auto_no_boosters else _boosters.size()):
				_use_booster(i)
			for h in battle.heroes:
				h.activate_ult()


# --- Bildschirme ----------------------------------------------------------

func _set_screen(screen: Control) -> void:
	if _screen:
		_screen.queue_free()
	_screen = screen
	if screen:
		_overlay.add_child(screen)


func _full_screen() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	return c


func _centered(parent: Control, separation := 18) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", separation)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	return v


func show_menu() -> void:
	state = "menu"
	mp = false
	get_tree().paused = false
	_apply_speed(1)
	battle.clear()
	plasma.reset()
	hud.visible = false
	_set_screen(null)
	_column.visible = false
	menu.visible = true
	# Zurück im Menü: der Abenteuer-Pfad zeigt immer das aktuelle (höchste freie) Level, nicht das zuletzt gewählte
	menu.selected_level = Save.max_level()
	menu.refresh()
	# „Was ist neu?“ einmal nach einem Update; sonst das Tagesangebot einmal am Tag (nie beide am selben Start)
	if not menu.maybe_show_news() and not menu.maybe_show_space_season() and not menu.maybe_show_time_reward():
		menu.maybe_show_daily_offer()
	Ads.at_menu(menu)
	if L.just_changed:
		# gerade im Fenster „Sprache“ umgeschaltet (das Spiel wurde dafür neu aufgebaut)
		L.just_changed = false
		menu.toast(L.t("Sprache") + ": " + L.name_of(L.lang))


## Alter Startbildschirm (nicht mehr verwendet).
func _old_menu() -> void:
	var s := _full_screen()
	s.add_child(UiKit.dim(0.55))
	var v := _centered(s, 16)
	v.custom_minimum_size = Vector2(620, 0)
	var title := UiKit.label("Station am Wurmloch", 52, UiKit.C_GOLD)
	title.add_theme_constant_override("outline_size", 10)
	v.add_child(title)
	v.add_child(UiKit.label("Pilot · Arbeitstitel", 24, UiKit.C_MUTED))
	var how := UiKit.wrap_label(
		"Aus dem Wurmloch kommen Schleimwesen. Deine Crew hinter dem Energiezaun schießt von selbst.\n\n"
		+ "Die Munition ist Plasma: Der Vorrat unten füllt sich von selbst, jeder Held lädt sein Magazin daraus nach. "
		+ "Ist der Energiekern in der Mitte voll, tippe ihn an: Dann gibt es einen Schwall Plasma und alle feuern doppelt so schnell.\n\n"
		+ "Bei jedem Aufstieg wählst du eine von drei Karten.", 22, UiKit.C_TEXT)
	how.custom_minimum_size = Vector2(600, 0)
	v.add_child(how)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	v.add_child(spacer)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 14)
	v.add_child(grid)
	for n in range(1, GameData.LEVEL_COUNT + 1):
		var lvl := n
		var text := L.t("Level %d") % n
		if n == GameData.LEVEL_COUNT:
			text += " · Boss"
		var b := UiKit.button(text, func() -> void: start_level(lvl), 290)
		if n > Save.max_level():
			b.disabled = true
			b.text = L.t("Level %d · gesperrt") % n
		grid.add_child(b)
	v.add_child(UiKit.label("Grafik: Platzhalter aus einfachen Formen", 18, UiKit.C_MUTED))
	_set_screen(s)


## Weltraumschlacht (SpaceBattle): läuft für sich auf der Oberfläche, die 3D-Station dahinter ruht so lange.
func start_space(hero: String, tier: String, arena := "", boss := "") -> void:
	if arena == "":
		arena = Save.space_start(hero, tier)
		boss = Save.space_boss(tier)
	if arena == "":
		menu.open_cells()
		return
	menu.visible = false
	_column.visible = false
	hud.visible = false
	state = "space"
	# Die Uhr läuft in echten Sekunden, nicht im gebremsten Tempo des Abenteuers; ×2 und ×3 rechnet SpaceBattle selbst
	Engine.time_scale = 1.0
	get_viewport().disable_3d = true
	space = SpaceBattle.new(hero, tier, arena, 0, boss)
	space.left.connect(_leave_space)
	_set_screen(space)


func _leave_space(view: String) -> void:
	get_viewport().disable_3d = false
	space = null
	show_menu()
	menu.open_space(view)


## Modus Überleben starten (SurvivalData): Station nach dem Fortschritt im Abenteuer, Gegner ohne Ende.
func start_survival(station := 0) -> void:
	_start(station if station > 0 else SurvivalData.station_level(Save.max_level()), false, false, null, true)


## Kiste der Challenge starten (ChallengeData): Boss-Level des Planeten mit eigenen Wellen und eigenem Gegnerleben
func start_challenge(planet: int, tier: int) -> void:
	if Save.challenge_block(planet, tier) != "":
		return
	test_run = {}
	_start(ChallengeData.level_of(planet), false, false, null, false, tier)


## Strecke im Zeitlauf starten (TimeRun): Boss-Level des Planeten, zehn Wellen, für alle dieselbe Stärke
func start_time_run(stage: int) -> void:
	test_run = {}
	_start(TimeRun.level_of(stage), false, false, null, false, 0, stage)


## Multiplayer starten: Station nach dem Fortschritt im Abenteuer, drei Kommandanten als Gegner.
## found: schon gefundene Gegner (Gegnersuche); leer = neue würfeln
func start_mp(station := 0, found: MpMatch = null) -> void:
	var lvl := station if station > 0 else (found.level if found else MpData.station_level(Save.max_level()))
	_start(lvl, false, true, found)


## Testkarte (nur Entwickler): gewählte Champions, eine Welle endlos, ohne Energie, Belohnung und Fortschritt
func start_test(cfg: Dictionary) -> void:
	test_run = cfg.duplicate()
	_start(int(cfg["level"]), false, false)


func start_level(n: int, hard_mode := false) -> void:
	test_run = {}
	# Erstes Level eines neuen Planeten: vorher einmal „Neuer Planet entdeckt“ (mit Entdecker-Geschenk)
	if not _autotest and Save.planet_new(n):
		show_planet(n, func() -> void: _start(n, hard_mode, false))
		return
	_start(n, hard_mode, false)


## Meldung „Neuer Planet entdeckt“; „Los geht's“ schreibt das Geschenk gut und ruft then auf
func show_planet(n: int, then: Callable) -> void:
	state = "planet"
	get_tree().paused = false
	hud.visible = false
	menu.visible = false
	_column.visible = true
	var ps := PlanetScreen.new(n)
	ps.go_pressed.connect(func() -> void:
		if Save.discover_planet(n):
			Sfx.play("levelup")
		then.call())
	_set_screen(ps)


func _start(n: int, hard_mode: bool, multi: bool, found: MpMatch = null, surv := false, tier := 0, stage := 0) -> void:
	if multi or surv:
		test_run = {}
	# Abenteuer kostet Energie, der Mehrspieler Kampfzellen (eigene Ausdauer, seit Dezember 2026), Überleben erst die
	# freien Läufe des Tages, danach Kampfzellen
	_pay_undo = {}
	if test_run.is_empty() and not _autotest:
		_pay_undo = Save.pay_snapshot()
		# Der Zeitlauf hat eigene Versuche am Tag und kostet sonst nichts
		var paid := Save.use_cells() if multi else (Save.survival_pay() if surv else (Save.run_pay() if stage > 0 else Save.use_energy(MetaData.ENERGY_COST)))
		if not paid:
			show_menu()
			if stage > 0:
				menu.open_time_run()
			if multi or surv:
				menu.open_cells()
			return
	mp = multi
	survival = surv
	if not _autotest:
		challenge = tier   # im Labor bleibt es bei --challenge
	time_run = stage
	GameData.time_run = stage   # schon hier: Heldenstufe und Boni sind im Zeitlauf für alle gleich
	mp_match = found
	level = n
	hard = hard_mode
	state = "hero_select"
	menu.visible = false
	_column.visible = true
	get_tree().paused = false
	tempo = 1
	_apply_speed(1)
	bonus = Save.battle_bonus()
	ammo.reset(START_CAP + int(bonus["cap"]), START_AMMO + int(bonus["start_ammo"]))
	_xp_carry = 0.0
	_event_foes = 0
	xp = 0
	levelups = 0
	xp_needed = GameData.xp_needed(0)
	pending_levelups = 0
	_extra_cards = 0
	card_levels.clear()
	cards_taken.clear()
	if mp:
		_mp_seed = mp_match.match_seed if mp_match else randi()
		battle.setup_mp(n, ammo, _mp_seed)
	elif survival:
		if _test_workshop >= 0:
			for it in SurvivalData.WORKSHOP:
				Save.surv()["shop"][it["id"]] = mini(_test_workshop, int(it["max"]))
		battle.setup_survival(n, ammo, randi())
		# Werkstatt (wirkt nur hier): mehr Plasma, frühere Karten, Bossjäger, Zweiter Atem
		var extra := int(Save.survival_effect("plasma"))
		ammo.reset(START_CAP + int(bonus["cap"]) + extra, START_AMMO + int(bonus["start_ammo"]) + extra)
		battle.card_offset = Save.survival_effect("karten")
		battle.boss_bonus = Save.survival_effect("bossjaeger")
		battle.second_wind = Save.survival_effect("atem")
	else:
		battle.setup(n, ammo, challenge, time_run)
	if not test_run.is_empty():
		battle.test_wave = clampi(int(test_run["wave"]), 1, battle.total_waves)
		battle.test_god = bool(test_run.get("god", false))
	var field := Battlefields.for_mode("mp", n) if mp else ("ringed_planet" if survival else Battlefields.for_level(n))
	var wish := str(test_run.get("field", _field_test))   # Testkarte oder Labor: anderes Schlachtfeld ansehen
	if wish != "" and Battlefields.FIELDS.has(wish):
		field = wish
	_set_field(field)
	BattleWarm.prefetch_level(n, battle.coming_kinds())   # lädt, während die Heldenwahl offen ist
	battle.hp_scale = 1.5 if hard else 1.0
	if challenge > 0:
		battle.hp_scale = ChallengeData.hp(ChallengeData.planet_of(n), challenge) * _challenge_hp_test
	# Rückenwind nach Niederlagen im selben Level (Save.tailwind, nur Abenteuer)
	var tail := 0
	_tail_note = ""
	if not mp and not survival and challenge == 0 and time_run == 0 and test_run.is_empty():
		tail = _tailwind_test if _tailwind_test >= 0 else Save.tailwind(level, hard)
		tail = clampi(tail, 0, Save.TAILWIND_MAX)
		battle.hp_scale *= 1.0 - Save.TAILWIND_STEP * tail
	battle.bonus_crit = float(bonus["crit"])
	battle.bonus_reload = float(bonus["reload"])
	battle.heavy_bonus = float(bonus.get("heavy_dmg", 0.0))
	battle.frost_bonus = float(bonus.get("frost", 0.0))
	battle.burn_bonus = float(bonus.get("burn", 0.0))
	battle.ult_rate_bonus = float(bonus.get("ult_rate", 0.0))
	battle.enemy_slow = float(bonus.get("enemy_slow", 0.0))
	battle.hero_damage = {}
	for id in GameData.HERO_IDS:
		battle.hero_damage[id] = MetaData.hero_damage_mult(Save.hero_level(id)) * (1.0 + float(bonus["damage"]))
		var sk := {}
		for k in MetaData.SKILL_KINDS:
			sk[MetaData.SKILL_MOD[k]] = Save.skill_mult(id, k)
		battle.hero_skills[id] = sk
	battle.fence_max *= 1.0 + float(bonus["shield"]) + (Save.survival_effect("schild") if survival else 0.0)
	battle.fence_hp = battle.fence_max
	plasma.reset()
	plasma.lucky = float(bonus["lucky"])
	plasma.manual_cd_bonus = float(bonus["lever"])
	plasma.manual_extra = int(bonus["lever_balls"])
	plasma.rate_bonus = float(bonus["rate"])
	plasma.update_interval()
	plasma.base_count_bonus = int(bonus["count"])
	plasma.balls_per_launch += int(bonus["count"])
	for g in bonus["gates"]:
		plasma.add_gate(g)
	hud.visible = true
	_boosters = (TimeRun.BOOSTERS.duplicate() if time_run > 0 else Save.booster_slots()) if _boost_override.is_empty() else _boost_override.duplicate()
	_booster_cd.clear()
	for id in _boosters:
		# Zu Beginn sind Booster halb geladen
		_booster_cd.append(MetaData.booster_cd(id, Save.booster_level(id)) * 0.5)
	hud.reset(level, battle.total_waves)
	hud.set_mp(mp)
	hud.set_survival(survival)
	hud.set_time_run(time_run)
	if not test_run.is_empty():
		hud.show_banner("Testkarte · Level %d · Welle %d" % [level, battle.test_wave])
	else:
		if survival:
			hud.show_banner("Überleben · Halte durch!")
		elif time_run > 0:
			hud.show_banner(L.f("Zeitlauf · %s", L.t(TimeRun.stage_name(time_run))))
		elif challenge > 0:
			hud.show_banner(L.f("Challenge · %s · %s", [L.t(ChallengeData.planet_name(ChallengeData.planet_of(level))), L.t(ChallengeData.NAMES[challenge])]))
		else:
			hud.show_banner("Multiplayer · Station %d" % level if mp else L.f("%d · %s", [level, GameData.level_name(level)]))
			# Das Banner „Welle 1“ würde den Hinweis sofort überdecken: deshalb erst beim Start von Welle 1 zeigen
			_tail_note = L.t("Rückenwind: Gegner %d %% schwächer") % int(round(Save.TAILWIND_STEP * tail * 100.0)) if tail > 0 else ""
	hud.set_boosters(_boosters)
	hud.set_next_wave(battle.next_wave_text())
	hud.set_xp(0, xp_needed)
	hud.set_fence(battle.fence_hp, battle.fence_max)
	if not test_run.is_empty():
		# Testkarte: gewählte Champions sofort auf die Station, keine Heldenauswahl
		_set_screen(null)
		var first := true
		for id in test_run["heroes"]:
			battle.add_hero(str(id), not first)
			first = false
		state = "battle"
		battle.start()
		plasma.active = true
		return
	var options: Array
	if _autotest:
		options = Save.squad()
		options.shuffle()
		options = options.slice(0, 3)
	else:
		# Bleibt gleich, bis ein Kampf beginnt: Rein und raus bringt keine neuen Starthelden
		options = Save.start_offer()
	mix = Reroll.new(not mp and not survival and time_run == 0, 0 if _autotest else int(Save.data.get("pick_mixed", 0)))
	if _pick_shot != "":
		# Prüfbild der Heldenauswahl: --pickshot=pfad.png[,held1,held2,held3]
		var parts := _pick_shot.split(",")
		if parts.size() > 1:
			options = Array(parts.slice(1))
		_show_hero_picker(options)
		get_tree().create_timer(1.5).timeout.connect(func() -> void:
			get_viewport().get_texture().get_image().save_png(parts[0])
			print("BILD gespeichert: ", parts[0])
			get_tree().quit())
		return
	if _autotest:
		_set_screen(null)
		_on_hero_picked(_start_hero if _start_hero != "" else options[0])
		return
	_show_hero_picker(options)


func _show_hero_picker(options: Array, dealt := false) -> void:
	# Heldenauswahl nach dem freigegebenen Mockup (screens/hero_pick.gd); der Kampf bleibt dahinter sichtbar
	var s := _full_screen()
	s.add_child(UiKit.dim(0.2))
	var board := HeroPickBoard.new(options)
	board.picked.connect(_on_hero_picked)
	board.back.connect(_on_pick_back)
	board.show_back = not Tutorial.first_pick()
	board.dealt = dealt
	if not Tutorial.first_fight() and Save.squad().size() > options.size():
		board.mix = mix
		board.reroll.connect(func() -> void: _show_hero_picker(Save.start_offer_next(mix.used), true))
	s.add_child(board)
	_set_screen(s)


## „Zurück zum Menü“ in der Heldenauswahl: versehentlich gestartet – Energie, Kampfzellen oder freier Lauf zurück.
## Die angebotenen Helden bleiben dabei stehen (Save.start_offer), sonst könnte man kostenlos neu losen
func _on_pick_back() -> void:
	if state != "hero_select":
		return
	Save.pay_restore(_pay_undo)
	_pay_undo = {}
	show_menu()


func _on_hero_picked(id: String) -> void:
	_pay_undo = {}
	if not _autotest:
		Save.start_offer_used()
	_set_screen(null)
	Tutorial.note_hero(id)
	battle.add_hero(id)
	cards_taken.append("start:" + id)
	Tutorial.fight_starts(self)
	if Tutorial.guided(self) == 2:
		# Zweiter geführter Kampf: Volta und Kalle helfen aus, damit die Symbiose sicher gezeigt werden kann
		for g in Tutorial.GUESTS:
			if not battle.has_hero(g) and battle.heroes.size() < Battle.MAX_HEROES:
				battle.add_hero(g, true)
	state = "battle"
	if mp:
		if mp_match == null:
			mp_match = Save.mp_find(level, _mp_seed, id)
		_mp_curve.clear()
		_apply_speed(1)
	else:
		_use_last_tempo()
	if _autotest:
		tempo = clampi(_test_tempo, 1, 3) if _test_tempo > 0 else 1
		_apply_speed(tempo)
		hud.set_tempo(tempo)
	battle.start()
	plasma.active = true
	if _test_boost:
		battle.overdrive(9999.0)
	# Überleben, Werkstatt „Startkarte“: so viele Karten gleich zu Beginn
	var start_cards := int(Save.survival_effect("startkarte")) if survival else 0
	if start_cards > 0:
		pending_levelups += start_cards
		_card_wave = 0
		_open_card_pick.call_deferred()


# --- Erfahrung und Karten ---------------------------------------------------

func _on_enemy_killed(e: Enemy, gained: int) -> void:
	plasma.on_kill(e.is_boss())
	if test_run.is_empty():
		Save.track("kills")
		if e.is_boss():
			Save.track("boss")
		if not mp:
			# Wöchentliches Event: Gegner des Wochenthemas +1, Boss +50 (Siege +20 bei der Belohnung)
			if MetaData.event_counts(Save.event_theme(), e.kind, str(e.data.get("tier", "")), e.is_slowed()) \
					and _event_foes < int(MetaData.EVENT_POINTS["foe_cap"]):
				_event_foes += 1
				Save.event_add(int(MetaData.EVENT_POINTS["foe"]))
			if e.is_boss():
				Save.event_add(int(MetaData.EVENT_POINTS["boss"]))
	_xp_carry += gained
	var whole := int(floor(_xp_carry))
	_xp_carry -= whole
	xp += whole
	while xp >= xp_needed:
		xp -= xp_needed
		levelups += 1
		xp_needed = GameData.xp_needed(levelups)
	hud.set_xp(xp, xp_needed)


## Kartenwahl mit festen Karten für Prüfbilder (--cardshot), „plasma“: nur Plasma-Karten,
## „mix“: Waffen-Karte eines Helden, Superfähigkeit und ein neuer Champion
func _show_card_shot() -> void:
	var parts := _card_shot.split(",")
	_card_shot = ""
	var want := parts[1] if parts.size() > 1 else "plasma"
	var cards: Array = []
	if want.contains("+"):
		# feste Auswahl über Schlüssel, z. B. gate:ice+plasma:mag+station:repair (Held: :damage für Held 1);
		# mit @N steht die Fähigkeit vorher schon auf Stufe N, z. B. fritzi:special@2 (Meisterfähigkeit im Bild)
		var keys: Array = []
		for k0 in want.split("+"):
			# „!“ vorn: Held nur dazuholen bzw. Fähigkeit setzen, ohne seine Karte zu zeigen (z. B. für Symbiosen)
			var only_setup := k0.begins_with("!")
			var k := k0.trim_prefix("!")
			# Heldenkarte eines Helden, der nicht im Kampf ist: Held dazuholen
			var hid := k.get_slice(":", 0)
			if GameData.HEROES.has(hid) and not battle.has_hero(hid) and battle.heroes.size() < Battle.MAX_HEROES:
				battle.add_hero(hid)
			if k.contains("@"):
				for h in battle.heroes:
					if h.id == hid:
						h.mods[k.get_slice("@", 0).get_slice(":", 1)] = int(k.get_slice("@", 1))
			if not only_setup:
				keys.append(k.get_slice("@", 0))
		var pool: Array = _machine_cards() + [_card_repair()]
		for h in battle.heroes:
			pool.append_array(_hero_cards(h))
		pool.append_array(_symbiosis_cards())
		for id in GameData.HERO_IDS:
			if not battle.has_hero(id):
				pool.append(_card_add_hero(id))
		for k in keys:
			for c in pool:
				var ck := str(c["key"])
				if ck == k or (k.begins_with(":") and ck.ends_with(k) and ck.begins_with(battle.heroes[0].id)):
					cards.append(c)
					break
	elif want == "plasma":
		for c in _machine_cards():
			if str(c["key"]) in ["gate:fire", "gate:x2", "machine:tank"]:
				cards.append(c)
	else:
		var h: Hero = battle.heroes[0]
		for c in _hero_cards(h):
			if str(c["key"]).ends_with(":special") or str(c["key"]).ends_with(":ult"):
				cards.append(c)
		for id in GameData.HERO_IDS:
			if not battle.has_hero(id):
				cards.append(_card_add_hero(id))
				break
	state = "cards"
	get_tree().paused = true
	var pick := CardPick.new(cards, 3, parts.has("extra"))   # „extra“: als Zusatzkarte
	pick.mix = mix
	_set_screen(pick)
	if parts.size() > 2 and parts[2].is_valid_int():
		pick.select(int(parts[2]))   # dritte Angabe: gewählte Karte
	get_tree().create_timer(1.2, true).timeout.connect(func() -> void:
		get_viewport().get_texture().get_image().save_png(parts[0])
		print("BILD gespeichert: ", parts[0])
		get_tree().quit())


func _open_card_pick() -> void:
	if state != "battle" or pending_levelups <= 0 or not battle.running:
		return
	# Prime: 4 statt 3 Karten zur Auswahl
	var n := 4 if Save.has_prime() and time_run == 0 else 3
	# Geführte Kämpfe: manche Karten sind gestellt, dann lässt sich nur diese eine nehmen
	var staged := _staged_cards(n)
	var cards := staged if not staged.is_empty() else _guide_cards(_roll_cards(n))
	if cards.is_empty():
		pending_levelups = 0
		return
	state = "cards"
	get_tree().paused = true
	if _autotest:
		while mix.used < _mix_test and _auto_best(cards) < AUTO_MIX_BELOW and _other_cards(cards):
			mix.used += 1
			cards = _roll_cards(cards.size(), _keys(cards))
		_on_card_picked(_auto_choose(cards))
		return
	# keine Fanfare: die Karten blättern sich mit je einem „Fluff“ auf (CardPick, Wunsch 15.12.2026)
	var pick := CardPick.new(cards, _card_wave, pending_levelups <= _extra_cards)
	pick.picked.connect(_on_card_picked)
	if not staged.is_empty():
		pick.only = STAGED_AT
	elif not Tutorial.first_fight() and _other_cards(cards):
		pick.mix = mix
		pick.reroll.connect(func() -> void: pick.deal_new(_roll_cards(pick.cards.size(), _keys(pick.cards))))
	_set_screen(pick)


## Platz der gestellten Karte: in der Mitte, dort ist sie gleich ausgewählt
const STAGED_AT := 1


## Gestellte Karte der geführten Kämpfe (Tutorial.staged_card) zwischen zwei gewöhnlichen; leer = freie Wahl
func _staged_cards(n: int) -> Array:
	var key := Tutorial.staged_card(self)
	if key == "":
		return []
	var pool := _card_pool(true)
	var found := pool.filter(func(c: Dictionary) -> bool: return str(c["key"]) == key)
	if found.is_empty():
		return []
	# daneben nichts, was erst später erklärt wird oder besonders verlockend ist
	pool = pool.filter(func(c: Dictionary) -> bool:
		var k := str(c["key"])
		return c["kind"] not in ["add_hero", "symbiosis"] and not k.ends_with(":ult") and not k.ends_with(":special"))
	pool.shuffle()
	var cards := pool.slice(0, n - 1)
	cards.insert(mini(STAGED_AT, cards.size()), found[0])
	return cards


## Erster geführter Kampf: Karte 1 hat sicher einen zweiten Helden dabei, Karte 3 eine Karte mit weiterer Stufe
func _guide_cards(cards: Array) -> Array:
	if Tutorial.guided(self) != 1 or cards.size() < 2:
		return cards
	var keys := _keys(cards)
	if _card_wave == 1:
		var heroes := _card_pool().filter(func(c: Dictionary) -> bool: return c["kind"] == "add_hero")
		if not heroes.is_empty() and not cards.any(func(c: Dictionary) -> bool: return c["kind"] == "add_hero"):
			cards[cards.size() - 1] = heroes[0]
	elif _card_wave == 3:
		var more := _card_pool().filter(func(c: Dictionary) -> bool: return int(c["stars"]) > 0)
		# lieber eine gewöhnliche Karte als noch einmal die Superfähigkeit
		more.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return not str(a["key"]).ends_with(":ult") and str(b["key"]).ends_with(":ult"))
		if not more.is_empty():
			var at := keys.find(str(more[0]["key"]))
			if at >= 0:
				cards[at] = cards[STAGED_AT]
			cards[STAGED_AT] = more[0]
	return cards


## Kartenwahl im automatischen Test: grob wie ein vernünftiger Spieler.
func _auto_choose(cards: Array) -> Dictionary:
	var best: Dictionary = cards[0]
	var best_score := -1.0
	for c in cards:
		var score := _auto_score(c) + randf()
		if score > best_score:
			best_score = score
			best = c
	return best


## Mischt die Automatik (--mischen=N), dann nur, wenn die beste Karte weniger wert ist als das
const AUTO_MIX_BELOW := 6.0


func _auto_best(cards: Array) -> float:
	return cards.map(_auto_score).max()


func _auto_score(c: Dictionary) -> float:
	var score := 3.0
	var key: String = c["key"]
	if c["kind"] == "add_hero":
		score = 10.0 if battle.heroes.size() < 3 else 6.0
	elif c["kind"] == "machine":
		score = 7.0 if battle.ammo_wait_ratio() > 0.25 else 3.5
	elif c["kind"] == "station":
		score = 9.0 if battle.fence_hp < battle.fence_max * 0.5 else 1.0
	elif c["kind"] == "symbiosis":
		score = 8.0
	elif key.ends_with(":ult"):
		score = 6.5 if int(c["stars"]) == 0 else 4.0
	elif key.ends_with(":damage") or key.ends_with(":special"):
		score = 5.0
	elif key.ends_with(":rate"):
		score = 4.0
	if CardRules.has("meister") and c["kind"] == "hero" and not key.ends_with(":ult") and int(c["stars"]) == CardRules.MEISTER_LEVEL - 1:
		score += 1.5   # Meisterfähigkeit fertig machen
	return score


func _on_card_picked(card: Dictionary) -> void:
	_set_screen(null)
	var apply: Callable = card["apply"]
	apply.call()
	card_levels[card["key"]] = int(card_levels.get(card["key"], 0)) + 1
	Save.track("cards")
	cards_taken.append(card["key"])
	pending_levelups -= 1
	_extra_cards = mini(_extra_cards, pending_levelups)
	get_tree().paused = false
	state = "battle"
	if pending_levelups > 0:
		_open_card_pick.call_deferred()


## Alle Karten, die gerade kommen können. all: auch die, die in den geführten Kämpfen erst später dran sind
func _card_pool(all := false) -> Array:
	var pool: Array = []
	var heroes_ok := not CardRules.has("held5") or _card_wave >= CardRules.HERO_FROM_WAVE \
		or battle.mode == "mp" or battle.level < CardRules.HELD5_FROM_LEVEL
	if battle.heroes.size() < Battle.MAX_HEROES and heroes_ok:
		for id in Save.squad():
			if not battle.has_hero(id):
				pool.append(_card_add_hero(id))
	for h in battle.heroes:
		pool.append_array(_hero_cards(h))
	pool.append_array(_machine_cards())
	pool.append(_card_repair())
	if CardRules.has("symbiose"):
		pool.append_array(_symbiosis_cards())
	return pool.filter(func(c: Dictionary) -> bool: return int(c["stars"]) < int(c["max"]) and bool(c.get("available", true)) \
		and (all or not Tutorial.card_blocked(self, str(c["key"]))))


static func _keys(cards: Array) -> Array:
	return cards.map(func(c: Dictionary) -> String: return str(c["key"]))


## Gibt es außer den gezeigten Karten noch andere? Sonst wäre „Neu mischen“ sinnlos.
func _other_cards(shown: Array) -> bool:
	var keys := _keys(shown)
	return _card_pool().any(func(c: Dictionary) -> bool: return not keys.has(str(c["key"])))


## n Karten auslosen. avoid = Schlüssel der eben gezeigten Karten („Neu mischen“): Sie kommen nur wieder dran, wenn es
## nicht genug andere gibt.
func _roll_cards(n: int, avoid: Array = []) -> Array:
	var pool := _card_pool()
	var seen: Array = []
	if not avoid.is_empty():
		seen = pool.filter(func(c: Dictionary) -> bool: return avoid.has(str(c["key"])))
		pool = pool.filter(func(c: Dictionary) -> bool: return not avoid.has(str(c["key"])))
	var picked: Array = []
	var has_add := false
	while picked.size() < n and not (pool.is_empty() and seen.is_empty()):
		if pool.is_empty():
			pool = seen
			seen = []
		var total := 0.0
		for c in pool:
			total += float(c["weight"])
		var r := randf() * total
		var chosen: Dictionary = pool[pool.size() - 1]
		for c in pool:
			r -= float(c["weight"])
			if r <= 0.0:
				chosen = c
				break
		pool.erase(chosen)
		if chosen["kind"] == "add_hero":
			if has_add:
				continue
			has_add = true
		picked.append(chosen)
	# Geführter Einstieg: bis die Superfähigkeit einmal gezeigt wurde, ist eine Superkarte dabei
	# (Tutorial: Pflichtschritt beim ersten „TIPPEN!“)
	if battle.mode != "mp" and Tutorial.ult_card_wanted() and not battle.heroes.any(func(h: Hero) -> bool: return h.ult_level() > 0) \
			and not picked.any(func(c: Dictionary) -> bool: return str(c["key"]).ends_with(":ult")):
		var ults: Array = (pool + seen).filter(func(c: Dictionary) -> bool: return str(c["key"]).ends_with(":ult"))
		for k in range(picked.size() - 1, -1, -1):
			if not ults.is_empty() and picked[k]["kind"] != "add_hero":
				picked[k] = ults[0]
				break
	return picked


func _card_add_hero(id: String) -> Dictionary:
	var d: Dictionary = GameData.HEROES[id]
	return {
		"key": "add:" + id, "kind": "add_hero", "target": "Neu im Team", "color": d["color"],
		"title": d["name"], "desc": L.f("%s mit %s.\n%s\n%s\n+10 Munition", [d["role"], d["weapon"], d["blurb"], GameData.hero_type_text(id)]),
		"stars": 0, "max": 1, "emblem": String(d["name"]).left(1), "hero_id": id,
		"weight": 4.0 if battle.heroes.size() < 2 else 2.2,
		"apply": _apply_add_hero.bind(id),
	}


func _apply_add_hero(id: String) -> void:
	# Höchstens drei Helden gleichzeitig auf dem Feld
	if battle.heroes.size() >= Battle.MAX_HEROES:
		return
	battle.add_hero(id, true)
	ammo.add("normal", 10)


func _hero_cards(h: Hero) -> Array:
	var d := h.data
	var list: Array = []
	var stats := [
		["damage", "Mehr Schaden", "Schaden +20 %", 5],
		["rate", "Schneller feuern", "Feuerrate +15 %", 5],
		["reload", "Schneller nachladen", "Nachladen 25 % schneller", 3],
		["mag", "Größeres Magazin", "Magazin +50 %\n(braucht mehr Munition)", 3],
		["crit", "Kritische Treffer", "+10 % Chance auf doppelten Schaden", 4],
	]
	var special := {
		"revolver": ["Fächerfeuer", "Der letzte Schuss im Magazin feuert 2 Kugeln mehr", 3],
		"mg": ["Durchschlag", "Kugeln treffen 1 Gegner mehr", 2],
		"rocket": ["Größere Explosion", "Explosionsradius +25 %", 3],
		"tesla": ["Kettenblitz", "Der Blitz springt 1 Gegner weiter", 3],
		"cryo": ["Frostsplitter", "Der Frost-Strahl springt auf 1 Gegner mehr über", 3],
		"shotgun": ["Mehr Schrot", "+1 Kugel pro Schuss", 3],
		"sniper": ["Durchschlag", "Die Kugel durchschlägt 1 Gegner mehr", 3],
		"flamer": ["Breitere Flamme", "Fritzis Flammenwerfer trifft einen breiteren Bereich: Flammenbereich +20 %.", 3],
		"beam": ["Längerer Atem", "Der Atem durchschlägt 1 Gegner mehr", 3],
		"drone": ["Feinmechanik", "Repariert 50 % mehr Mauer je Schuss", 3],
		"cannon": ["Mehr Wucht", "Stößt 25 % weiter zurück", 3],
		"gravity": ["Größeres Feld", "Schwerkraftfeld +20 %", 3],
		"petal": ["Blütenregen", "Jeder 4. Wurf hat 2 Blütenblätter mehr (je Stufe 1 weiteres)", 3],
		"code": ["Überlauf", "Jeder 4. Schuss ist eine große „1“, die in 3 Nullen zerfällt (je Stufe 1 weitere)", 3],
		"chain": ["Rundumschlag", "Jeder 4. Hieb trifft alle Gegner vor ihm (je Stufe weiter)", 3],
		"crossbow": ["Querschläger", "Der Splitter springt 1 Gegner weiter", 3],
		"pistol": ["Im Visier", "Das Fadenkreuz bringt dem Team +5 % Volltreffer mehr", 3],
		"bark": ["Großes Wuff", "Strahl, Druckwelle und Trefferkreis 20 % größer (je Stufe), ab Stufe 3 bis in die Nachbarbahnen", 3],
	}
	var sp: Array = special[h.family()]
	stats.append(["special", sp[0], sp[1], sp[2]])
	var ult: Array = Hero.ULTS[h.family()]
	var ult_desc := L.f("SUPERFÄHIGKEIT: %s\nTippe danach auf %s, um sie auszulösen.", [ult[1], GameData.short_name(d)])
	if h.ult_level() > 0:
		ult_desc = L.f("%s stärker, länger und schneller wieder bereit.", ult[0])
	if CardRules.has("meister"):
		# Waffenfähigkeiten höchstens Stufe 3, die dritte Stufe macht sie zur Meisterfähigkeit
		# (Zusatzzeile steht in der Karte unter „meister“, die Kartenwahl zeigt sie gold)
		for s in stats:
			s[3] = CardRules.MEISTER_LEVEL
	if CardRules.has("plaetze"):
		# höchstens 3 verschiedene Waffenfähigkeiten je Champion
		var taken: Array = CardRules.WEAPON_MODS.filter(func(m: String) -> bool: return int(h.mods[m]) > 0)
		if taken.size() >= CardRules.SLOTS:
			stats = stats.filter(func(s: Array) -> bool: return s[0] in taken)
	# Kampfkarten des Champions (wie auf „Held aufleveln“), je bis 3 Sterne; Text zeigt den Wert der nächsten Stufe
	if Hero.SKILLS.has(h.family()):
		for n in [1, 2]:
			var sk: Array = Hero.SKILLS[h.family()][n - 1]
			var next := mini(h.skill(n) + 1, 3)
			stats.append(["skill%d" % n, sk[0], L.f(str(sk[1]), Hero.skill_value(h.family(), n, next, h.sm(n))), 3])
	stats.append(["ult", ult[0], ult_desc, Hero.ULT_MAX])
	for s in stats:
		var mod: String = s[0]
		list.append({
			"key": "%s:%s" % [h.id, mod], "kind": "hero", "target": d["name"], "color": d["color"],
			"title": s[1], "desc": s[2], "stars": int(h.mods[mod]), "max": s[3],
			"emblem": "★" if mod == "ult" else String(d["name"]).left(1),
			"weight": (1.5 if h.ult_level() == 0 else 0.9) if mod == "ult" else (1.2 if mod == "special" else 1.0),
			"apply": _apply_hero_mod.bind(h, mod),
		})
		if CardRules.has("meister") and mod in CardRules.WEAPON_MODS and int(h.mods[mod]) == CardRules.MEISTER_LEVEL - 1:
			list[-1]["meister"] = CardRules.meister_line(mod, h.family())
		if CardRules.has("plaetze") and mod in CardRules.WEAPON_MODS:
			list[-1]["slots"] = CardRules.WEAPON_MODS.filter(func(m: String) -> bool: return int(h.mods[m]) > 0).size()
	return list


func _apply_hero_mod(h: Hero, mod: String) -> void:
	h.mods[mod] = int(h.mods[mod]) + 1
	if mod == "ult" and h.mods[mod] == 1:
		hud.show_banner(L.f("Tippe auf %s: %s!", [GameData.short_name(h.data), Hero.ULTS[h.family()][0]]))


## Symbiose-Karten: zwei Champions im Team, beide mit ihrer Spezialfähigkeit (CardRules.SYMBIOSES)
func _symbiosis_cards() -> Array:
	var list: Array = []
	var fam := {}
	for h in battle.heroes:
		fam[h.family()] = h
	for id in CardRules.SYMBIOSES:
		var s: Dictionary = CardRules.SYMBIOSES[id]
		if not (fam.has(s["a"]) and fam.has(s["b"])):
			continue
		# es reicht, wenn einer der beiden seine Spezialfähigkeit hat (Entscheidung 16.11.2026)
		if int(fam[s["a"]].mods["special"]) < 1 and int(fam[s["b"]].mods["special"]) < 1:
			continue
		list.append({
			"key": "sym:" + id, "kind": "symbiosis", "target": "Symbiose", "color": Color("7cf2c2"),
			"title": s["title"], "desc": s["desc"], "stars": 1 if battle.symbioses.has(id) else 0, "max": 1,
			"emblem": "∞", "weight": 6.0, "heroes": [fam[s["a"]].id, fam[s["b"]].id],
			"apply": func() -> void: battle.symbioses[id] = true,
		})
	return list


func _machine_cards() -> Array:
	var free := plasma.free_slots() > 0
	var gates := [
		["x2", "Plasma-Verdichter", "Der Erzeuger liefert dauerhaft etwa 12 % mehr Plasma.", 3],
		["plus3", "Großer Verdichter", "Der Erzeuger liefert dauerhaft etwa 20 % mehr Plasma.", 2],
		["fire", "Feuer-Plasma", "Ein Teil des Plasmas wird zu Brandmunition: Getroffene Gegner brennen.", 1],
		["ice", "Eis-Plasma", "Ein Teil des Plasmas wird zu Frostmunition: Getroffene Gegner werden langsamer.", 1],
	]
	var list: Array = []
	for g in gates:
		var type: String = g[0]
		var count := 0
		for t in plasma._gate_types:
			if t == type:
				count += 1
		list.append({
			"key": "gate:" + type, "kind": "machine", "target": "Plasma", "color": UiKit.C_MACHINE,
			"title": g[1], "desc": g[2], "stars": count, "max": g[3], "available": free,
			"emblem": PlasmaCore.GATE_INFO[type]["label"], "weight": 1.3,
			"apply": func() -> void: plasma.add_gate(type),
		})
	list.append({
		"key": "machine:rate", "kind": "machine", "target": "Plasma", "color": UiKit.C_MACHINE,
		"title": "Schneller laden", "desc": "Der Plasma-Vorrat füllt sich 25 % schneller.",
		"stars": plasma.rate_level, "max": 4, "emblem": "»", "weight": 1.2,
		"apply": func() -> void: plasma.upgrade_rate(),
	})
	list.append({
		"key": "machine:count", "kind": "machine", "target": "Plasma", "color": UiKit.C_MACHINE,
		"title": "Mehr Plasma", "desc": "+1 Plasma pro Ladung.",
		"stars": plasma.balls_per_launch - PlasmaCore.BASE_COUNT - plasma.base_count_bonus, "max": 3, "emblem": "+1", "weight": 1.2,
		"apply": func() -> void: plasma.upgrade_count(),
	})
	list.append({
		"key": "machine:tank", "kind": "machine", "target": "Plasma", "color": UiKit.C_MACHINE,
		"title": "Größerer Tank", "desc": "Plasma-Vorrat +30, dazu sofort 15 Plasma.",
		"stars": int(card_levels.get("machine:tank", 0)), "max": 3, "emblem": "+30", "weight": 0.8,
		"apply": _apply_tank,
	})
	list.append({
		"key": "plasma:mag", "kind": "machine", "target": "Magazin", "color": UiKit.C_MACHINE,
		"title": "+2 Schuss", "desc": "+2 Schuss im Magazin für alle Helden.",
		"stars": int(card_levels.get("plasma:mag", 0)), "max": 3, "emblem": "+2", "weight": 1.1,
		"apply": func() -> void: battle.team_mag += 2,
	})
	list.append({
		"key": "plasma:reload", "kind": "machine", "target": "Nachladen", "color": UiKit.C_MACHINE,
		"title": "−20 %", "desc": "Alle Helden laden 20 % schneller nach.",
		"stars": int(card_levels.get("plasma:reload", 0)), "max": 3, "emblem": "↻", "weight": 1.1,
		"apply": func() -> void: battle.bonus_reload += 0.25,
	})
	list.append({
		"key": "plasma:core", "kind": "machine", "target": "Kern", "color": UiKit.C_MACHINE,
		"title": "+30 %", "desc": "Der Energiekern lädt 30 % schneller auf.",
		"stars": int(card_levels.get("plasma:core", 0)), "max": 3, "emblem": "⚡", "weight": 1.0,
		"apply": func() -> void: plasma.core_speed *= 1.3,
	})
	return list


func _apply_tank() -> void:
	ammo.raise_cap(30)
	ammo.add("normal", 15)


func _card_repair() -> Dictionary:
	var low := battle.fence_hp / maxf(1.0, battle.fence_max) < 0.6
	return {
		"key": "station:repair", "kind": "station", "target": "Station", "color": UiKit.C_STATION,
		"title": "Schild flicken", "desc": "Schild +35 % und Maximum +10 %.",
		"stars": int(card_levels.get("station:repair", 0)), "max": 3, "emblem": "+",
		"weight": 2.5 if low else 0.5,
		"apply": func() -> void: battle.repair_fence(0.35 * (1.0 + float(bonus.get("repair_card", 0.0))), 0.1),
	}


func _card_button(card: Dictionary, on_pick: Callable) -> Control:
	var col: Color = card["color"]
	# Die Karte wächst mit ihrem Inhalt, damit Bild und Text immer im Rahmen bleiben
	var b := PanelContainer.new()
	b.custom_minimum_size = Vector2(214, 0)
	b.size_flags_vertical = Control.SIZE_FILL
	var normal := UiKit.box(Color(0.1, 0.12, 0.22), 18, 3, col)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 10
	normal.content_margin_bottom = 14
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.14, 0.17, 0.3)
	b.add_theme_stylebox_override("panel", normal)
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	b.mouse_entered.connect(func() -> void: b.add_theme_stylebox_override("panel", hover))
	b.mouse_exited.connect(func() -> void: b.add_theme_stylebox_override("panel", normal))
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			b.accept_event()
			on_pick.call(card))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(v)
	var head := PanelContainer.new()
	head.add_theme_stylebox_override("panel", UiKit.box(col, 10))
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var head_label := UiKit.label(card["target"], 18, Color(0.08, 0.08, 0.12))
	head_label.add_theme_constant_override("outline_size", 0)
	head.add_child(head_label)
	v.add_child(head)
	if card.has("hero_id"):
		var portrait := HeroPortrait.make(String(card["hero_id"]), 140)
		portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		v.add_child(portrait)
	else:
		v.add_child(Emblem.new(col, String(card.get("emblem", ""))))
	v.add_child(_card_text(card["title"], 26, UiKit.C_GOLD))
	if card.has("role"):
		v.add_child(_card_text(card["role"], 16, UiKit.C_MUTED))
	var desc := _card_text(card["desc"], 17, UiKit.C_TEXT)
	desc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(desc)
	if card.has("note"):
		v.add_child(_card_text(card["note"], 15, col.lightened(0.35)))
	if int(card["max"]) > 1:
		v.add_child(UiKit.StarRow.new(int(card["stars"]), int(card["max"])))
	return b


## Text auf einer Karte: bricht nur zwischen Wörtern um, nie mitten im Wort
func _card_text(text: String, font_size: int, color: Color) -> Label:
	var l := UiKit.wrap_label(text, font_size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size.x = 190
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## Rundes Abzeichen oben auf einer Karte.
class Emblem extends Control:
	var color: Color
	var text: String

	func _init(color_: Color, text_: String) -> void:
		color = color_
		text = text_
		custom_minimum_size = Vector2(0, 86)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.5)
		draw_circle(c, 40.0, Color(color.r, color.g, color.b, 0.25))
		draw_circle(c, 33.0, color)
		draw_circle(c, 33.0, Color(1, 1, 1, 0.35), false, 3.0)
		var font := ThemeDB.fallback_font
		var fs := 34 if text.length() <= 2 else 20
		draw_string_outline(font, Vector2(c.x - 60, c.y + fs * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, 120, fs, 6, Color(0, 0, 0, 0.6))
		draw_string(font, Vector2(c.x - 60, c.y + fs * 0.36), text, HORIZONTAL_ALIGNMENT_CENTER, 120, fs, Color(1, 1, 1))


# --- Pause, Tempo, Ende ---------------------------------------------------

## Multiplayer: Computergegner weiterrechnen, Rangliste und Restzeit in der Kampfanzeige
func _update_mp(delta: float) -> void:
	mp_match.step(battle.elapsed)
	while _mp_curve.size() < int(battle.elapsed / 10.0):
		_mp_curve.append(battle.kills)
	_mp_hud_t -= delta
	if _mp_hud_t <= 0.0:
		_mp_hud_t = 0.25
		hud.set_mp_state(mp_match.live(_mp_player(false)), MpData.MATCH_TIME - battle.elapsed, battle.wave)


func _mp_player(out: bool) -> Dictionary:
	var hero: String = battle.heroes[0].id if not battle.heroes.is_empty() else "dusty"
	return {"name": "DU", "hero": hero, "kills": battle.kills, "bosses": battle.bosses,
		"secs": minf(battle.elapsed, MpData.MATCH_TIME), "out": out, "me": true, "trophies": Save.trophies()}


func _toggle_tempo() -> void:
	# ×2 hat jeder, ×3 nur mit dem Shop-Angebot „3× Tempo“ (Save.tempo3_active). Mit den Testwerkzeugen
	# (Save.dev_tools) gibt es ×3 immer und das Tempo auch im Mehrspieler.
	if Save.dev_tools:
		tempo = tempo % 3 + 1
	elif mp:
		hud.show_banner("Im Mehrspieler läuft die Zeit für alle gleich schnell")
		return
	else:
		tempo = tempo % (3 if Save.tempo3_active() else 2) + 1
	_apply_speed(tempo)
	hud.set_tempo(tempo)
	if not mp:
		Save.data["tempo"] = tempo
		Save.save_game()


## Kampfbeginn: Das zuletzt gewählte Tempo gilt weiter (Tester-Rückmeldung, freigegeben 02.01.2027). ×3 nur, solange
## der Spieler es hat, sonst ×2. Im Mehrspieler läuft die Zeit für alle gleich.
func _use_last_tempo() -> void:
	tempo = clampi(int(Save.data.get("tempo", 1)), 1, 3 if Save.dev_tools or Save.tempo3_active() else 2)
	_apply_speed(tempo)
	hud.set_tempo(tempo)


func _on_pause() -> void:
	if state != "battle":
		return
	state = "paused"
	get_tree().paused = true
	var w := PauseWindow.new(_pause_info())
	w.chosen.connect(_on_pause_choice)
	_set_screen(w)


## Angaben für die Karte im Pausenfenster (Level, Welt und Welle; Überleben: Stufe und Zeit; Mehrspieler: Platz und Restzeit)
func _pause_info() -> Dictionary:
	var info := {"level": level, "world": GameData.world_name(level), "wave": battle.wave, "waves": battle.total_waves}
	if mp and mp_match:
		info["mode"] = "mp"
		info["left"] = MpData.MATCH_TIME - battle.elapsed
		info["place"] = 1
		var rows := mp_match.live(_mp_player(false))
		for k in rows.size():
			if bool((rows[k] as Dictionary).get("me", false)):
				info["place"] = k + 1
	elif not test_run.is_empty():
		info["mode"] = "test"
	elif survival:
		info["mode"] = "survival"
		info["stage"] = SurvivalData.stage(battle.elapsed)
		info["secs"] = battle.elapsed
	elif time_run > 0:
		info["mode"] = "time_run"
		info["stage"] = time_run
		info["secs"] = battle.elapsed
	elif challenge > 0:
		info["mode"] = "challenge"
		info["tier"] = challenge
	else:
		info["mode"] = "level"
	return info


func _on_pause_choice(what: String) -> void:
	# Abgebrochene Kämpfe zählen für die Werbung mit, gezeigt wird sie erst nach dem nächsten beendeten Kampf
	if what in ["neu", "menu"] and Ads.on and test_run.is_empty() and not mp and not survival and time_run == 0:
		AdRules.count_abort(level, battle.elapsed)
	match what:
		"weiter":
			_resume()
		"neu":
			if not test_run.is_empty():
				start_test(test_run)
			elif time_run > 0:
				_again_time_run()
			elif challenge > 0:
				_again_challenge()
			else:
				start_level(level, hard)
		"menu":
			show_menu()
		"auswahl":
			show_menu()
			menu.open_board("Spielmodi.dc.html")
			menu.open_test_map()
		"aufgeben":
			# Im Mehrspieler gibt es keinen Neustart: Aufgeben zählt wie das Fallen der Station
			_set_screen(null)
			get_tree().paused = false
			state = "battle"
			battle.running = false
			plasma.active = false
			_finish_mp(true)


func _resume() -> void:
	_set_screen(null)
	state = "battle"
	get_tree().paused = false


func _on_level_won() -> void:
	plasma.active = false
	if mp:
		_finish_mp(false)
		return
	if _autotest:
		_finish_autotest("win")
		return
	if time_run > 0:
		_finish_time_run(true)
		return
	if challenge > 0:
		_finish_challenge(true)
		return
	state = "result"
	_apply_speed(1)
	Ads.after_fight(level, true, _show_result.bind(true, _grant_rewards(true)))


func _on_level_lost() -> void:
	plasma.active = false
	if survival:
		_finish_survival()
		return
	if not test_run.is_empty():
		# Testkarte: keine Belohnung, kein Fortschritt; gleich wieder zur Auswahl
		show_menu()
		menu.open_board("Spielmodi.dc.html")
		menu.open_test_map()
		menu.toast("Die Station ist gefallen (Testkarte).")
		return
	if mp:
		_finish_mp(true)
		return
	if _autotest:
		_finish_autotest("lost")
		return
	if time_run > 0:
		_finish_time_run(false)
		return
	if challenge > 0:
		_finish_challenge(false)
		return
	state = "result"
	_apply_speed(1)
	Ads.after_fight(level, false, _show_result.bind(false, _grant_rewards(false)))


## Belohnungsfenster nach dem Kampf (Mockups „Belohnung nach dem Sieg / der Niederlage“)
func _show_result(won: bool, rewards: Dictionary) -> void:
	Sfx.play("win" if won else "lose", 0.0)
	var info := rewards.duplicate()
	info["level"] = level
	info["world"] = GameData.world_name(level)
	info["boss"] = GameData.is_boss_level(level)
	info["kills"] = battle.kills
	info["secs"] = int(battle.elapsed)
	info["shield"] = battle.fence_hp / maxf(1.0, battle.fence_max)
	info["wave"] = battle.wave
	info["waves"] = battle.total_waves
	info["last_level"] = level >= GameData.LEVEL_COUNT
	# Kampfanzeige ausblenden, das Fenster liegt über dem abgedunkelten Schlachtfeld
	hud.visible = false
	var r := ResultScreen.new(won, info)
	r.next_pressed.connect(func() -> void: start_level(level + 1, hard))
	r.retry_pressed.connect(func() -> void: start_level(level, hard))
	r.menu_pressed.connect(show_menu)
	r.heroes_pressed.connect(func() -> void:
		show_menu()
		menu.show_tab("sammlung"))
	# Ohne Werbung (Ads.on) und mit Prime verdoppelt das Antippen sofort, sonst erst nach dem Video
	r.double_pressed.connect(func() -> void:
		var go := func(ok: bool) -> void:
			var d := double_rewards(r.info) if ok else {}
			if not d.is_empty():
				r.apply_double(d)
		if Save.has_prime():
			go.call(true)
		else:
			Ads.video(go))
	_set_screen(r)


## Multiplayer zu Ende (out = Station ist gefallen): werten, Pokale und Belohnung, Ergebnis zeigen.
func _finish_mp(out: bool) -> void:
	_mp_curve.append(battle.kills)
	var standings := mp_match.finish(_mp_player(out))
	var place := 4
	for e in standings:
		if e.get("me", false):
			place = int(e["place"])
	if _autotest:
		var me: Dictionary = {}
		for e in standings:
			if e.get("me", false):
				me = e
		var others: Array[String] = []
		for e in standings:
			if not e.get("me", false):
				others.append("%d/%d/%d" % [int(e["kills"]), int(e["secs"]), int(e["points"])])
		print("MPTEST level=%d place=%d kills=%d bosses=%d secs=%.0f out=%s points=%d curve=%s heroes=%d bots=%s" % [
			level, place, battle.kills, battle.bosses, battle.elapsed, str(out), int(me.get("points", 0)),
			",".join(PackedStringArray(_mp_curve.map(func(k: int) -> String: return str(k)))), battle.heroes.size(),
			",".join(PackedStringArray(others))])
		get_tree().quit()
		return
	state = "result"
	var locked_before: Array = MetaData.HERO_MODE_UNLOCK.keys().filter(func(id: String) -> bool: return not Save.hero_unlocked(id))
	var delta := Save.mp_record(place, standings)
	# Modus-Helden (Pip, Nova): nach diesem Kampf frei? Dann sagen wir es gleich
	for id in locked_before:
		if Save.hero_unlocked(id):
			menu.toast(L.f("%s ist jetzt im Team! Freigespielt im Mehrspieler.", GameData.HEROES[id]["name"]))

	var rewards := _grant_mp_rewards(place)
	rewards["delta"] = delta
	rewards["place"] = place
	rewards["standings"] = standings
	rewards["trophies"] = Save.trophies()
	rewards["rank"] = Save.mp_rank_name()
	mp = false
	_apply_speed(1)
	Sfx.play("win" if place <= 2 else "lose", 0.0)
	hud.visible = false
	var r := MpResultScreen.new(rewards)
	r.again_pressed.connect(func() -> void:
		# ohne Kampfzellen zurück ins Menü und dort das Nachladen anbieten
		if Save.cells_can_pay():
			menu.open_mp_search()
		else:
			show_menu()
			menu.open_cells())
	r.ranking_pressed.connect(func() -> void:
		show_menu()
		menu.open_board("Rangliste.dc.html"))
	r.menu_pressed.connect(show_menu)
	_set_screen(r)
	# Aufstieg in eine höhere Stufe oder Liga: Feier über dem Ergebnis
	var up := int(Save.mp().get("rank_up", 0))
	if up > 0:
		r.add_child(LeagueUp.make(Save.mp_league(), Save.mp_rank_name(), up == 2))


## Überleben zu Ende (die Station ist gefallen): Zeit werten, Sternensplitter, Bestzeit und Woche, Ergebnis zeigen.
## Kiste der Challenge zu Ende: Beim ersten Sieg springt sie auf (Inhalt ChallengeData.rewards), sonst gibt es nur Gold
## wie nach einem Abenteuer-Kampf. Kein Rückenwind, kein Fortschritt im Abenteuer.
func _finish_challenge(won: bool) -> void:
	state = "result"
	_apply_speed(1)
	var planet := ChallengeData.planet_of(level)
	var info := {"won": won, "planet": planet, "tier": challenge, "wave": battle.wave, "waves": battle.total_waves,
		"first": false, "new": [], "rewards": []}
	var c := Save.chal()
	c["games"] = int(c["games"]) + 1
	if won:
		info.merge(Save.challenge_win(planet, challenge), true)
		Save.track("wins")
		Save.event_add(int(MetaData.EVENT_POINTS["win"]))
		Save.add_pass_points(MetaData.PASS_WIN_POINTS + int(round(float(bonus.get("pass_bonus", 0.0)))))
	if bool(info["first"]):
		info["rewards"] = ChallengeData.rewards(planet, challenge)
		for r in info["rewards"]:
			match str(r[0]):
				"cards":
					_share_cards(int(r[1]))
				"parts":
					Save.add_booster_parts(int(r[1]))
				_:
					Save.add(str(r[0]), int(r[1]))
	else:
		var gold := int(round((battle.kills * 2 + (MetaData.win_gold(level) if won else MetaData.LOSS_GOLD)) * (1.0 + float(bonus.get("gold", 0.0))) * Save.loot_mult()))
		Save.add("gold", gold)
		info["rewards"] = [["gold", gold]]
	Save.save_game()
	Ads.after_fight(level, won, _show_challenge_result.bind(info))


## Strecke im Zeitlauf zu Ende: Nur wer das Ziel erreicht, bekommt eine Zeit. Gold gibt es wie nach einem Kampf im
## Abenteuer auf dem Stand des Spielers (die Strecke selbst kann viel weiter sein). Ohne Werbung, weil die Rangliste zählt.
func _finish_time_run(won: bool) -> void:
	state = "result"
	_apply_speed(1)
	var info := Save.run_record(time_run, battle.elapsed, won)
	info["wave"] = battle.wave
	info["gold"] = int(round((MetaData.win_gold(Save.max_level()) if won else MetaData.LOSS_GOLD) * Save.loot_mult()))
	Save.add("gold", int(info["gold"]))
	if won:
		Save.track("wins")
		Save.event_add(int(MetaData.EVENT_POINTS["win"]))
		Save.add_pass_points(MetaData.PASS_WIN_POINTS)
	Save.save_game()
	_show_time_result(info)


func _show_time_result(info: Dictionary) -> void:
	Sfx.play("win" if bool(info["won"]) else "lose", 0.0)
	hud.visible = false
	var r := TimeResult.new(info)
	r.again_pressed.connect(_again_time_run)
	r.list_pressed.connect(func() -> void:
		show_menu()
		menu.open_time_run("strecken"))
	r.menu_pressed.connect(func() -> void:
		show_menu()
		menu.open_time_run())
	_set_screen(r)


## Dieselbe Strecke noch einmal; ohne Versuch zurück in die Übersicht
func _again_time_run() -> void:
	if Save.run_tries_left() > 0 and TimeRun.running(Save._now()):
		start_time_run(time_run)
		return
	show_menu()
	menu.open_time_run()
	menu.toast("Morgen hast du neue Versuche.")


func _show_challenge_result(info: Dictionary) -> void:
	Sfx.play("win" if bool(info["won"]) else "lose", 0.0)
	hud.visible = false
	var r := ChallengeResult.new(info)
	r.again_pressed.connect(_again_challenge)
	r.list_pressed.connect(func() -> void:
		show_menu()
		menu.open_challenge())
	r.menu_pressed.connect(show_menu)
	_set_screen(r)


## Dieselbe Kiste noch einmal; reicht die Energie nicht, zurück in die Übersicht mit dem Fenster „Energie“
func _again_challenge() -> void:
	if Save.energy() >= MetaData.ENERGY_COST:
		start_challenge(ChallengeData.planet_of(level), challenge)
		return
	show_menu()
	menu.open_challenge()
	menu.open_energy()


## Heldenkarten der Kiste gleichmäßig auf die Champions des Kampfes verteilen
func _share_cards(n: int) -> void:
	var team := battle.heroes
	if team.is_empty():
		Save.add("cards", n)
		return
	for i in team.size():
		Save.add_hero_cards(team[i].id, n / team.size() + (1 if i < n % team.size() else 0))


func _finish_survival() -> void:
	var secs := battle.elapsed
	if _autotest:
		var names: Array[String] = []
		for h in battle.heroes:
			names.append(h.id)
		print("SURVIVAL level=%d secs=%.0f stage=%s kills=%d bosses=%d heroes=%s cards=%d medals=%d" % [
			level, secs, SurvivalData.stage_name(secs), battle.kills, battle.bosses, ",".join(PackedStringArray(names)),
			cards_taken.size(), SurvivalData.medals_for(secs)])
		get_tree().quit()
		return
	state = "result"
	var rec := Save.survival_record(secs, battle.bosses)
	rec["kills"] = battle.kills
	survival = false
	_apply_speed(1)
	Sfx.play("win" if bool(rec["new_best"]) else "lose", 0.0)
	hud.visible = false
	var r := SurvivalResult.new(rec)
	r.again_pressed.connect(func() -> void:
		if Save.survival_can_start():
			start_survival()
		else:
			show_menu()
			menu.open_cells())
	r.workshop_pressed.connect(func() -> void:
		show_menu()
		menu.open_survival("werkstatt"))
	r.menu_pressed.connect(show_menu)
	_set_screen(r)


## Belohnung nach Platz (MpData): Gold, Heldenkarten für die Helden im Kampf, Pass-Punkte
func _grant_mp_rewards(place: int) -> Dictionary:
	var i := clampi(place, 1, 4) - 1
	var mult := (1.0 + float(bonus.get("gold", 0.0))) * Save.loot_mult()
	var gold := int(round(MetaData.win_gold(level) * float(MpData.GOLD_SHARE[i]) * mult))
	Save.data["gold"] = Save.gold() + gold
	var pass_pts := int(MpData.PASS_POINTS[i]) + int(round(float(bonus.get("pass_bonus", 0.0))))
	var out := {"gold": gold, "pass": pass_pts, "cards": []}
	for h in battle.heroes:
		var n := int(round(MetaData.win_cards(level) * float(MpData.CARD_SHARE[i]) * (1.0 + float(bonus.get("cards_bonus", 0.0))) * Save.loot_mult()))
		Save.add_hero_cards(h.id, n)
		out["cards"].append({"hero": h.id, "amount": n})
	Save.add_pass_points(pass_pts)
	if place == 1:
		Save.track("wins")
	Save.save_game()
	return out


## „Belohnung verdoppeln“ nach einem Sieg (Werbevideo, 5× am Tag; mit Prime ohne Video):
## Gold und Heldenkarten des Kampfes gibt es noch einmal. Gibt die neuen Werte zurück oder {}.
func double_rewards(rewards: Dictionary) -> Dictionary:
	if rewards.get("doubled", false) or not Save.use_video():
		return {}
	var out := rewards.duplicate(true)
	Save.data["gold"] = Save.gold() + int(rewards["gold"])
	out["gold"] = int(rewards["gold"]) * 2
	for c in out["cards"]:
		Save.add_hero_cards(c["hero"], int(c["amount"]))
		c["amount"] = int(c["amount"]) * 2
	out["doubled"] = true
	Save.save_game()
	return out


func _finish_autotest(result: String) -> void:
	if Hero.test_skills > 0:
		print("FAEHIGKEITEN ", JSON.stringify(Hero.skill_count))
	var names: Array[String] = []
	for h in battle.heroes:
		names.append(h.id)
	print("AUTOTEST level=%d result=%s time=%.0f wave=%d/%d kills=%d fence=%d/%d wait=%.2f fill=%.2f full=%.2f collected=%d heroes=%s balls=%d ammo=%d cards=%s" % [
		level, result, battle.elapsed, battle.wave, battle.total_waves, battle.kills,
		int(battle.fence_hp), int(battle.fence_max), battle.ammo_wait_ratio(), battle.fill_sum / maxf(1.0, battle.elapsed), battle.full_time / maxf(1.0, battle.elapsed), plasma.collected_total,
		",".join(PackedStringArray(names)), plasma.ball_count(), ammo.total(),
		",".join(PackedStringArray(cards_taken))])
	print("   plasma: ", plasma.stats)
	print("   fx: peak=%d dropped=%s" % [FxSprite.peak, JSON.stringify(FxSprite.dropped)])
	if not MonsterTraits.seen.is_empty():
		print("   baukasten: ", MonsterTraits.seen)
	get_tree().quit()


# --- Speichern ------------------------------------------------------------

func _load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		max_unlocked = clampi(int(cfg.get_value("progress", "max_level", 1)), 1, GameData.LEVEL_COUNT)


func _save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "max_level", max_unlocked)
	cfg.save(SAVE_PATH)


func _exit_tree() -> void:
	# Gemeinsame Formen vor dem Herunterfahren der Grafik freigeben
	if Engine.has_meta("fx_cache"):
		Engine.remove_meta("fx_cache")



# --- Belohnungen nach dem Kampf ------------------------------------------------

## Vergibt Belohnungen und gibt die Werte für das Belohnungsfenster zurück.
func _grant_rewards(won: bool) -> Dictionary:
	var mult := (1.5 if hard else 1.0) * (1.0 + float(bonus.get("gold", 0.0))) * Save.loot_mult()
	var out := {"gold": 0, "stars": 0, "pass": 0, "cards": []}
	# Abgestimmt mit scripts/economy-sim.py: ohne Käufe reicht das Gold für die Heldenstufen,
	# von denen die Schwierigkeitskurve ausgeht. Bei Niederlage gibt es einen Trostpreis.
	var gold := int(round((battle.kills * 2 + (MetaData.win_gold(level) if won else MetaData.LOSS_GOLD)) * mult))
	Save.data["gold"] = Save.gold() + gold
	out["gold"] = gold
	for h in battle.heroes:
		var n := int(round((MetaData.win_cards(level) if won else MetaData.win_cards(level) / 2) * (1.0 + float(bonus.get("cards_bonus", 0.0))) * Save.loot_mult()))
		Save.add_hero_cards(h.id, n)
		out["cards"].append({"hero": h.id, "amount": n})
	if won:
		var first := Save.level_won(level, hard)
		var stars := 3 if first else 1
		Save.data["stars"] = Save.stars() + stars
		out["stars"] = stars
		Save.track("wins")
		Save.event_add(int(MetaData.EVENT_POINTS["win"]))   # Wöchentliches Event: gewonnenes Level
		var pass_pts := MetaData.PASS_WIN_POINTS + int(round(float(bonus.get("pass_bonus", 0.0))))
		Save.add_pass_points(pass_pts)
		out["pass"] = pass_pts
	if not mp and not survival:
		Save.tailwind_result(level, hard, won)
	Save.save_game()
	return out
