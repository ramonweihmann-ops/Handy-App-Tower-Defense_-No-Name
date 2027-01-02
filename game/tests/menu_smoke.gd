extends Node
## Rundgang durchs Menü ohne Fenster: öffnet alle Reiter und Dialoge und spielt ein Level an.
## Aufruf: godot --headless --fixed-fps 60 --path game -- --smoke

var main: Node
var frame := 0
var step := 0
var mp_step := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Fester Tag ohne „Held der Woche“: sonst wäre jeden Monat eine Woche lang ein Preis 20 % niedriger als erwartet
	Offers.fake_now = Time.get_unix_time_from_datetime_string("2027-01-06T12:00:00")


func _process(_delta: float) -> void:
	if _run():
		get_tree().quit()


func _run() -> bool:
	frame += 1
	if frame > 6000:
		print("SMOKE abgebrochen in Schritt ", step)
		return true
	if main.state != "menu" and step == 0:
		return false
	var save = Save
	var m: MainMenu = main.menu
	match step:
		0:
			# immer vom normalen Konto aus (falls ein abgebrochener Lauf „Alles frei“ zurückgelassen hat)
			if save.account != "normal":
				save.switch_account("normal")
			save.reset()
			# Das Tagesangebot kann sich beim Start schon geöffnet haben (erstes Öffnen am Tag)
			m.close_all_boards()
			save.data["gold"] = 5000
			save.data["gems"] = 500
			save.data["stars"] = 3
			save.add_hero_cards("dusty", 20)
			print("SMOKE menü da, Reiter: ", m.current_tab)
		1:
			# Tutorial: nach „Spielstand zurücksetzen“ startet die Führung neu mit Pips Begrüßung
			# (danach zeigt sie auf „Spielen“)
			var tut: Tutorial = null
			for c in main.get_children():
				if c is Tutorial:
					tut = c
			var play_ok := false
			if tut and tut._key.begins_with("tour:start"):
				play_ok = tut._shade.mode == "tour"
			elif tut and tut._key == "play1":
				var b := tut._find(m._mock, "#kampf", 600.0, 740.0)
				play_ok = b != null and not tut._shade.holes.is_empty() and (tut._shade.holes[0] as Rect2).encloses(b.get_global_rect())
			print("SMOKE tutorial nach zurücksetzen: aktiv ", Tutorial.active(), " schritt ", tut._key if tut else "-", " spielen hervorgehoben ", play_ok,
				" voll-konto erledigt ", bool(save.full_data()["tut"].get("done", false)))
			if not Tutorial.active() or not play_ok:
				print("SMOKE FEHLER: Tutorial startet nach dem Zurücksetzen nicht")
			# für den restlichen Rundgang aus (er tippt nicht wie ein Spieler)
			Tutorial.enabled = false
			_report(m._content, 0)
			for t in ["shop", "sammlung", "upgrades", "basis", "kampf"]:
				m.show_tab(t)
			# Levelbilder: Boss der ersten Welt, Zombie-Welt, Boss der zweiten Welt
			for lvl in [5, 7, 10, 1]:
				m.selected_level = lvl
				m.show_tab("kampf")
			m.sub_tab["sammlung"] = "booster"
			m.show_tab("sammlung")
			m.sub_tab["upgrades"] = "talente"
			m.show_tab("upgrades")
			print("SMOKE alle Reiter gebaut")
			# einheitliche Reiterleiste: auf jedem Reiter dieselbe Leiste, Antippen wechselt den Reiter
			var nav_ok := true
			for t in ["shop", "sammlung", "upgrades", "basis"]:
				m.show_tab(t)
				var ms := m._mock as MockScreen
				if ms == null or ms._nav_bar == null:
					nav_ok = false
					print("SMOKE FEHLER: Reiter ohne einheitliche Leiste: ", t)
					continue
				for b in ms.buttons():
					if MockScreen.TAB_OF.has(str(b.info.get("href", ""))) and b.visible and float((b.info["rect"] as Array)[1]) > 700.0:
						nav_ok = false
						print("SMOKE FEHLER: alte Reiterleiste sichtbar auf ", t)
			m.show_tab("shop")
			var nb: Control = (m._mock as MockScreen)._nav_bar
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = (Vector2(115, 810) - Vector2(0, MockScreen.NAV_TOP)) * (m._mock as MockScreen).s
			nb._gui_input(ev)
			print("SMOKE reiterleiste einheitlich: ", nav_ok, " antippen Helden -> ", m.current_tab)
			if m.current_tab != "sammlung":
				print("SMOKE FEHLER: Reiterleiste wechselt nicht")
			_check_close_buttons(m)
			_check_dev_tools(m)
			_check_language(m)
			# Basislager: Lager-Blase einsammeln und „Alle Lager einsammeln“
			m.show_tab("basis")
			var bt: BaseTab = m._mock
			save.base()["01"] = {"level": 1, "stock": 50.0, "time": Time.get_unix_time_from_system()}
			var g0: int = save.gold()
			bt._collect("01")
			save.base()["01"]["stock"] = 30.0
			bt.collect_all()
			print("SMOKE lager eingesammelt: ", save.gold() - g0, " noch bereit ", bt.ready_buildings().size())
			_check_collected(m, save)
		2:
			# Handybreite nachstellen (720 Pixel), damit nichts über den Rand ragt
			m._frame.offset_left = -360.0
			m._frame.offset_right = 360.0
			print("SMOKE held aufwerten: ", save.level_hero("dusty"), " stufe ", save.hero_level("dusty"))
			print("SMOKE tech kaufen: ", save.buy_next_tech(), " anzahl ", save.tech_count())
			print("SMOKE talent: ", save.draw_talent())
			save.data["stars"] = 7
			m.sub_tab["upgrades"] = "talente"
			m.show_tab("upgrades")
			var gold_normal := save.gold()
			save.switch_account("voll")
			print("SMOKE testkonto voll: prime ", save.has_prime(), " level ", save.max_level(), " helden ", save.unlocked_heroes().size())
			save.switch_account("normal")
			print("SMOKE testkonto zurück: gold gleich ", save.gold() == gold_normal, " prime ", save.has_prime())
			m.celebrate("gold", "+100 Gold")
			m.show_rewards("Test", "Belohnungen", [{"type": "gold", "text": "+10 Gold"}, {"type": "stars", "text": "+1 Stern"}])
			m._close_modal()
			print("SMOKE 5 talente: ", save.draw_talents(5).size(), " sterne übrig ", save.stars(), " hinweise: tech ", save.can_buy_tech(), " held ", save.any_hero_ready())
			save.base_stock("03")
			save.base()["03"]["time"] = int(Time.get_unix_time_from_system()) - 7200
			print("SMOKE basislager werkstatt abholen: ", save.base_collect("03"), " zentrale ausbauen: ", save.base_upgrade("01"),
				" werkstatt ausbauen: ", save.base_upgrade("03"), " gebaut: ", save.base_built("05"), " boni: ", save.base_bonus())
			# Gebäudefenster (Mockup „Basislager · Gebäude“/„Bauplatz“): alle Zustände öffnen, Knöpfe drücken
			m.show_tab("basis")
			for bid in ["01", "03", "02", "09", "13", "16"]:
				m.open_building(bid)
				var bw: BuildingWindow = m._boards.back()
				var act: Dictionary = bw.action()
				print("SMOKE gebäudefenster ", bid, " ", bw.state, " ", bw.subtitle(), " | ", act["text"], " ", act["gold"], " | ", bw.requirement(), " ", bw.hint())
				bw.handle({"on": "collect"})
				bw.handle({"on": "main"})
				for b in m._boards.duplicate():
					m.close_board(b)
			save.add_pass_points(250)
			print("SMOKE pass stufe ", save.pass_level(), " holbar ", save.pass_claimable())
			print("SMOKE pass holen: ", save.claim_pass(1))
			print("SMOKE missionen: ", save.missions()["ids"])
			print("SMOKE munition kaufen: ", save.buy_ammo_upgrade("rate"), " stufe ", save.ammo_level("rate"))
			print("SMOKE kalle freischalten: ", save.unlock_with_gems("kalle"), " aufstellung ", save.squad())
			# Premium-Heldin Lilli: kein Level schaltet sie frei, nur 550 Edelsteine; Hybrid aus Start und Verstärkung.
			# Danach wieder gesperrt und Edelsteine wie vorher, damit der Rest des Rundgangs gleich bleibt.
			var g0: int = save.gems()
			var lilli_zu: bool = not save.hero_unlocked("lilli") and not save.unlock_with_gems("lilli") and save.gems() == g0
			save.data["gems"] = g0 + 600
			var lilli_kauf: bool = save.unlock_with_gems("lilli") and save.gems() == g0 + 50 and save.hero_unlocked("lilli")
			save.data["unlocked"].erase("lilli")
			save.data["gems"] = g0
			var hybrid: bool = GameData.is_starter("lilli") and GameData.is_reinforcer("lilli")
			print("SMOKE lilli: gesperrt ohne edelsteine ", lilli_zu, " kauf für 550 ", lilli_kauf, " hybrid ", hybrid)
			if not (lilli_zu and lilli_kauf and hybrid):
				print("SMOKE FEHLER: Lilli")
			# Fünkchen ist Premium (550 Edelsteine). Ein alter Spielstand, der Level 7 gewonnen hat, behält ihn; ohne das
			# Level bleibt er gesperrt. Danach alles wie vorher.
			var won0: Array = save.data["won_levels"].duplicate()
			var unl0: Array = save.data["unlocked"].duplicate()
			save.data["unlocked"].erase("fuenkchen")
			save.data["won_levels"] = ["N1", "N2"]
			save.keep_old_fuenkchen()
			var fk_zu: bool = not save.hero_unlocked("fuenkchen") and MetaData.hero_gems("fuenkchen") == 550
			save.data["won_levels"] = ["N1", "N7"]
			save.keep_old_fuenkchen()
			var fk_alt: bool = save.hero_unlocked("fuenkchen")
			save.data["won_levels"] = won0
			save.data["unlocked"] = unl0
			print("SMOKE fuenkchen: premium gesperrt ", fk_zu, " alter stand behält ihn ", fk_alt)
			if not (fk_zu and fk_alt):
				print("SMOKE FEHLER: fuenkchen")
			# Modus-Helden: Pip nach 10 Mehrspieler-Kämpfen, Nova mit 400 Pokalen (Silber-Liga); ein alter Spielstand, der
			# Level 13 gewonnen hat, behält Pip. Danach alles wie vorher.
			var mp0: Dictionary = save.mp().duplicate(true)
			var tr0: int = save.trophies()
			save.data["unlocked"].erase("pip")
			save.data["unlocked"].erase("nova")
			save.data["won_levels"] = ["N1", "N13", "N16"]
			save.mp()["games"] = 3
			save.mp()["best_trophies"] = 0
			save.data["trophies"] = 0
			var pip_zu: bool = not save.hero_unlocked("pip") and not save.hero_unlocked("nova")
			save.mp()["games"] = 10
			save.mp()["best_trophies"] = 420
			var mode_frei: bool = save.hero_unlocked("pip") and save.hero_unlocked("nova")
			save.mp()["games"] = 0
			save.mp()["best_trophies"] = 0
			save.keep_old_heroes()
			var alt_frei: bool = save.hero_unlocked("pip") and save.hero_unlocked("nova")
			save.data["won_levels"] = won0
			save.data["unlocked"] = unl0
			save.data["mp"] = mp0
			save.data["trophies"] = tr0
			print("SMOKE modus-helden: gesperrt ", pip_zu, " freigespielt ", mode_frei, " alter stand behält sie ", alt_frei)
			if not (pip_zu and mode_frei and alt_frei):
				print("SMOKE FEHLER: modus-helden")
			# Premium-Helden Nerd, Biker und Mister Smoking: nur mit 1.200 Edelsteinen; Nerd und Mister Smoking sind
			# Verstärkung, Biker Start-Held
			for pid in ["nerd", "biker", "agent"]:
				var zu: bool = not save.hero_unlocked(pid) and not save.unlock_with_gems(pid) and save.gems() == g0
				save.data["gems"] = g0 + 1250
				var kauf: bool = save.unlock_with_gems(pid) and save.gems() == g0 + 50 and save.hero_unlocked(pid)
				save.data["unlocked"].erase(pid)
				save.data["gems"] = g0
				var typ: bool = GameData.is_reinforcer(pid) and not GameData.is_starter(pid) if pid != "biker" else GameData.is_starter(pid) and not GameData.is_reinforcer(pid)
				print("SMOKE ", pid, ": gesperrt ohne edelsteine ", zu, " kauf für 1200 ", kauf, " typ ", typ)
				if not (zu and kauf and typ):
					print("SMOKE FEHLER: ", pid)
			# Mister Smoking: Name und Rufname, Fähigkeiten, vier Symbiosen, schnellere Superfähigkeit als Premium-Held
			var ag: Dictionary = GameData.HEROES["agent"]
			var a_name: bool = ag["name"] == "Mister Smoking" and GameData.short_name(ag) == "Mr. Smoking" and GameData.short_name(GameData.HEROES["dusty"]) == "Dusty"
			var a_karten: bool = Hero.ULTS.has("pistol") and Hero.SKILLS.has("pistol") and str(Hero.skill_value("pistol", 1, 3)) == "2 Sekunden" and int(Hero.skill_value("pistol", 2, 3)) == 100
			var a_sym := true
			for sid in ["eiskalt", "auftragsziel", "datenleck", "rosenkavalier"]:
				a_sym = a_sym and CardRules.SYMBIOSES.has(sid) and CardRules.SYMBIOSES[sid]["a"] == "pistol" and CardRules.SYMBIOSE_SHORT.has(sid)
			var a_preis: bool = MetaData.is_premium("agent") and int(MetaData.HERO_PREMIUM["agent"]) == 1200
			print("SMOKE mister smoking: name ", a_name, " karten ", a_karten, " symbiosen ", a_sym, " premium 1200 ", a_preis)
			if not (a_name and a_karten and a_sym and a_preis):
				print("SMOKE FEHLER: mister smoking")
			# Neue Symbiosen vom 09.12.2026: Biker, Lilli und Nerd mit Gratis-Helden; beide Waffenfamilien gibt es
			var fams := {}
			for hid in GameData.HEROES:
				fams[str(GameData.HEROES[hid]["family"])] = true
			var n_sym := true
			for sid in ["ankerkette", "brummbande", "feuerlilie", "eisblume", "bipbop", "kurzschluss"]:
				n_sym = n_sym and CardRules.SYMBIOSES.has(sid) and CardRules.SYMBIOSE_SHORT.has(sid) \
					and fams.has(CardRules.SYMBIOSES[sid]["a"]) and fams.has(CardRules.SYMBIOSES[sid]["b"])
			print("SMOKE neue symbiosen: ", n_sym)
			if not n_sym:
				print("SMOKE FEHLER: neue symbiosen")
			# Bello: Premium-Held für 550 Edelsteine, Start-Held, Bellen mit Druckwelle, zwei Talente, sieben Symbiosen
			var b_zu: bool = not save.hero_unlocked("bello") and not save.unlock_with_gems("bello") and save.gems() == g0
			save.data["gems"] = g0 + 600
			var b_kauf: bool = save.unlock_with_gems("bello") and save.gems() == g0 + 50 and save.hero_unlocked("bello")
			save.data["unlocked"].erase("bello")
			save.data["gems"] = g0
			var bh: Dictionary = GameData.HEROES["bello"]
			var b_werte: bool = bh["family"] == "bark" and is_equal_approx(float(bh["damage"]), 30.0) and is_equal_approx(float(bh["interval"]), 0.7) \
				and int(bh["mag"]) == 6 and is_equal_approx(float(bh["reload"]), 1.4) and is_equal_approx(float(bh["radius"]), 1.5)
			var b_typ: bool = GameData.is_starter("bello") and not GameData.is_reinforcer("bello") and MetaData.is_premium("bello") \
				and int(MetaData.HERO_PREMIUM["bello"]) == 550
			var b_karten: bool = Hero.ULTS.has("bark") and Hero.SKILLS.has("bark") and str(Hero.skill_value("bark", 1, 1)) == "8" \
				and str(Hero.skill_value("bark", 2, 1)) == "0,5 Felder"
			var b_sym := true
			for sid in ["huetehund", "wachdienst", "feueralarm", "spuernase", "schlittenhund", "donnerwetter", "beifahrer"]:
				b_sym = b_sym and CardRules.SYMBIOSES.has(sid) and CardRules.SYMBIOSES[sid]["a"] == "bark" and CardRules.SYMBIOSE_SHORT.has(sid) \
					and ResourceLoader.exists("res://ui/karten/sym_%s.webp" % sid)
			var b_bild: bool = ResourceLoader.exists("res://ui/portraits/bello.webp") and ResourceLoader.exists("res://models/heroes_v2/bello.glb") \
				and WeaponIcons.texture("bark", 44) != null
			print("SMOKE bello: gesperrt ", b_zu, " kauf für 550 ", b_kauf, " werte ", b_werte, " typ ", b_typ, " karten ", b_karten,
				" symbiosen ", b_sym, " bilder ", b_bild)
			if not (b_zu and b_kauf and b_werte and b_typ and b_karten and b_sym and b_bild):
				print("SMOKE FEHLER: bello")
			# Fähigkeiten-Stufen (Held aufleveln): bis 5 oder 8, Gold, Sperre über die Heldenstufe, Stärke und Kartentext
			var sk_hero: Dictionary = save.data["heroes"]["dusty"].duplicate(true)
			var sk_gold := save.gold()
			save.data["heroes"]["dusty"].erase("skills")
			save.data["heroes"]["dusty"]["level"] = 2
			save.data["gold"] = 100000
			var sk_max: bool = save.skill_max("dusty", "supe") == 8 and save.skill_max("dusty", "kett") == 5 \
				and save.skill_max("dusty", "luft") == 8 and save.skill_max("nerd", "luft") == 5 and save.skill_level("dusty", "supe") == 1
			var sk_sperre: bool = save.skill_block("dusty", "supe") == "hero" and not save.level_skill("dusty", "supe")
			save.data["heroes"]["dusty"]["level"] = 3
			var sk_kauf: bool = save.level_skill("dusty", "supe") and save.skill_level("dusty", "supe") == 2 and save.gold() == 100000 - 200
			save.data["heroes"]["dusty"]["level"] = 60
			var sk_n := 0
			while save.level_skill("dusty", "kett"):
				sk_n += 1
			var sk_bis5: bool = sk_n == 4 and save.skill_level("dusty", "kett") == 5 and save.skill_block("dusty", "kett") == "max"
			save.data["gold"] = 0
			var sk_gold_fehlt: bool = save.skill_block("dusty", "luft") == "gold" and not save.level_skill("dusty", "luft")
			var sk_staerke: bool = is_equal_approx(MetaData.skill_mult("revolver", "supe", 8), 1.42) \
				and is_equal_approx(MetaData.skill_mult("revolver", "kett", 5), 1.4) and is_equal_approx(save.skill_mult("dusty", "kett"), 1.4)
			var sk_text: bool = Hero.skill_value("revolver", 2, 1, 1.42) == "7,1" and Hero.skill_value("revolver", 1, 1, 1.4) == "4" \
				and Hero.skill_value("pistol", 2, 3, 1.42) == "100" and Hero.skill_value("drone", 1, 1) == "doppelt" \
				and Hero.skill_parts("revolver", 2, 1, 1.0)[0] == "In den ersten "
			save.data["heroes"]["dusty"] = sk_hero
			save.data["gold"] = sk_gold
			print("SMOKE fähigkeiten-stufen: höchststufen ", sk_max, " sperre ", sk_sperre, " kauf ", sk_kauf, " bis 5 ", sk_bis5,
				" gold fehlt ", sk_gold_fehlt, " stärke ", sk_staerke, " text ", sk_text)
			if not (sk_max and sk_sperre and sk_kauf and sk_bis5 and sk_gold_fehlt and sk_staerke and sk_text):
				print("SMOKE FEHLER: fähigkeiten-stufen")
			# Ranglisten von Überleben: in je sieben Zeilen hintereinander kein Kopf doppelt, die eigene Zeile genau einmal
			var koepfe_ok := true
			for board in [save.survival_week_board(), save.survival_best_board()]:
				var mine := 0
				for i in board.size():
					mine += 1 if board[i]["me"] else 0
					for j in range(maxi(0, i - 6), i):
						if not board[i]["me"] and not board[j]["me"] and board[i]["hero"] == board[j]["hero"]:
							koepfe_ok = false
				koepfe_ok = koepfe_ok and mine == 1
			print("SMOKE ueberleben-rangliste: köpfe verschieden, du einmal ", koepfe_ok)
			if not koepfe_ok:
				print("SMOKE FEHLER: Köpfe oder eigene Zeile in der Rangliste von Überleben")
			# Jaspa: nur mit 2.500 Sternensplittern aus dem Modus Überleben, nicht mit Edelsteinen; Typ Verstärkung
			var sh0: int = save.survival_shards()
			save.surv()["shards"] = 2499
			save.data["gems"] = g0 + 9000
			var j_zu: bool = not save.hero_unlocked("jaspa") and not save.unlock_with_shards("jaspa") and not save.unlock_with_gems("jaspa") and save.gems() == g0 + 9000
			save.surv()["shards"] = 2600
			var j_kauf: bool = save.unlock_now("jaspa") and save.survival_shards() == 100 and save.hero_unlocked("jaspa") and save.gems() == g0 + 9000
			save.data["unlocked"].erase("jaspa")
			save.surv()["shards"] = sh0
			save.data["gems"] = g0
			var j_typ: bool = GameData.is_reinforcer("jaspa") and not GameData.is_starter("jaspa")
			var j_text: bool = MetaData.hero_unlock_text("jaspa") == "2.500 Sternensplitter" and CardRules.SYMBIOSES.has("polarstern") and CardRules.SYMBIOSES.has("abpraller") and CardRules.SYMBIOSES.has("sternenwirbel") and CardRules.SYMBIOSES.has("funkensprung")
			print("SMOKE jaspa: gesperrt ohne 2500 splitter ", j_zu, " kauf für 2500 splitter ", j_kauf, " typ ", j_typ, " texte und symbiosen ", j_text)
			if not (j_zu and j_kauf and j_typ and j_text):
				print("SMOKE FEHLER: jaspa")
			print("SMOKE aufstellung ändern: '", save.toggle_squad("iska"), "' jetzt ", save.squad())
			print("SMOKE boni: ", save.battle_bonus())
			print("SMOKE booster: ", save.booster_slots(), " aufwerten ", save.upgrade_booster("medipack"), " tauschen '", save.toggle_booster("zeitlupe"), "'")
			# Booster-Teile: ohne Teile kein Ausbau, mit Teilen geht es
			save.data["gold"] = 5000
			var b_lvl: int = save.booster_level("luftangriff")
			save.data["booster_parts"] = 0
			var ohne := save.can_upgrade_booster("luftangriff")
			save.add_booster_parts(MetaData.booster_parts_cost(b_lvl))
			var mit := save.upgrade_booster("luftangriff")
			print("SMOKE booster-teile: ohne ", ohne, " mit ", mit, " teile übrig ", save.booster_parts())
			if ohne or not mit or save.booster_parts() != 0:
				print("SMOKE FEHLER: Booster-Teile werden nicht richtig verlangt")
			m.sub_tab["upgrades"] = "booster"
			m.show_tab("upgrades")
			m.sub_tab["upgrades"] = "tech"
			# Kommandozentrale begrenzt die Heldenstufe (2 × Stufe + 10)
			var hq: int = save.base_level("01")
			save.data["heroes"]["dusty"]["level"] = save.hero_cap()
			save.add_hero_cards("dusty", 99999)
			save.data["gold"] = 999999
			var gesperrt := not save.can_level_hero("dusty") and save.hq_needed("dusty") == hq + 1
			save.base()["01"]["level"] = hq + 1
			var frei := save.can_level_hero("dusty") and save.hq_needed("dusty") == 0
			print("SMOKE heldenstufe begrenzt: zentrale ", hq, " grenze ", MetaData.hero_cap(hq), " gesperrt ", gesperrt, " nach ausbau frei ", frei)
			if not gesperrt or not frei:
				print("SMOKE FEHLER: Kommandozentrale begrenzt die Heldenstufe nicht")
			save.base()["01"]["level"] = hq
			save.data["heroes"]["dusty"]["level"] = 1
			# Heldentruhe: Karten nur für Helden der Aufstellung
			var got: Dictionary = save.add_squad_cards(30)
			var fremd := got.keys().filter(func(h: String) -> bool: return not save.squad().has(h))
			print("SMOKE heldentruhe: ", got, " nur aufstellung ", fremd.is_empty())
			if not fremd.is_empty():
				print("SMOKE FEHLER: Heldentruhe gibt Karten außerhalb der Aufstellung")
			# Werbevideo: höchstens 5× am Tag
			var vids := 0
			while save.use_video() and vids < 10:
				vids += 1
			print("SMOKE videos am tag: ", vids, " übrig ", save.videos_left())
			if vids != MetaData.VIDEO_DOUBLE_PER_DAY:
				print("SMOKE FEHLER: Werbevideos nicht auf 5 am Tag begrenzt")
			save.data["video_used"] = 0
			# „Neuer Planet entdeckt“: nur vor dem ersten Level eines neuen Planeten, Geschenk nur einmal
			var pn_ok: bool = save.planet_new(11) and save.planet_new(51) and not save.planet_new(12) and not save.planet_new(1)
			var ps := PlanetScreen.new(51)
			main.add_child(ps)
			var gem0: int = save.gems()
			var first_gift: bool = save.discover_planet(51)
			var again: bool = save.discover_planet(51)
			pn_ok = pn_ok and first_gift and not again and save.gems() - gem0 == MetaData.PLANET_GIFT_GEMS and not save.planet_new(51)
			print("SMOKE neuer planet: ", pn_ok, " geschenk +", save.gems() - gem0, " fenster ", ps.get_child_count() > 0)
			if not pn_ok:
				print("SMOKE FEHLER: Neuer Planet entdeckt stimmt nicht")
			ps.queue_free()
		3:
			# Reiter aus den Mockups liegen nicht in _content, sondern als eigener Bildschirm darüber
			var page: Control = m._content.get_child(m._content.get_child_count() - 1) if m._content.get_child_count() > 0 else m._mock
			print("SMOKE reiter breite ", page.size.x, " inhalt ", m._content.size.x)
			if m._mock and m._mock.has_method("grid_ids"):
				print("SMOKE talente im raster: ", m._mock.grid_ids().size())
				m._mock._draw_talents(1)
			var top: Control = m._frame.get_child(0)
			var parts := []
			for c in top.get_child(0).get_children():
				parts.append("%d-%d" % [c.position.x, c.position.x + c.size.x])
			print("SMOKE kopfleiste breite ", top.size.x, " rahmen ", m._frame.size.x, " teile ", parts)
			m._fit()
			m.open_battle_pass()
			var bp = m._boards.back()
			print("SMOKE battle pass: stufe ", save.pass_level(), " leuchtet ", bp.current_level(), " scroll bis ", bp.max_scroll())
			# ohne Fenster darf nichts im Hintergrund laden: der fensterlose Renderer verträgt das nicht (tex_cache.gd)
			if DisplayServer.get_name() == "headless" and TexCache.threaded:
				print("SMOKE FEHLER: Bilder werden im fensterlosen Test im Hintergrund geladen")
			# Restzeit der Saison: nach dem Ende kein „0 T · 0 Std“ (stand so im Spiel, als die Saison am 28.11. ablief)
			if bp.pass_end_text(0) != "Saison beendet" or bp.pass_end_text(90000) != "Endet in 1 T · 1 Std" \
					or bp.pass_end_text(1800) != "Endet in unter 1 Std":
				print("SMOKE FEHLER: Restzeit im Battle Pass")
			var pass_days := (MetaData.PASS_END - int(Time.get_unix_time_from_system())) / 86400
			if pass_days < 21:
				print("SMOKE HINWEIS: Die Battle-Pass-Saison endet in ", pass_days, " Tagen (MetaData.PASS_END)")
			bp.claim(1)
			bp.handle({"on": "claim_all"})
			bp.handle({"on": "mission"})
			bp._scroll = bp.max_scroll()
			bp.queue_redraw_all()
		4:
			for b in m._boards.duplicate():
				m.close_board(b)
			m._open_daily()
		5:
			m._open_wheel()
		6:
			# Fenster im Comic-Stil (ComicWindow): jedes öffnet sich als Fenster über dem Menü und schließt wieder
			var opened := []
			for f in [m.open_energy, m.open_cells, m.open_settings, m.open_profile, m.open_name_edit, m.open_test_map,
					func() -> void: m.info("Test", "Ein **kurzer** Hinweis.", "cells"),
					func() -> void: m.info("Test", "Ein langer Hinweis.\n\nZweiter Absatz.", "liga", "Mit Unterzeile")]:
				f.call()
				var top: Control = m._boards[-1] if not m._boards.is_empty() else null
				opened.append(top.get_script().get_global_name() if top is ComicWindow else "FEHLT")
				m.close_all_boards()
			print("SMOKE fenster: ", ", ".join(PackedStringArray(opened)))
			if "FEHLT" in opened:
				print("SMOKE FEHLER: Fenster")
			# Tagesangebot (10.12.2026): einmal am Tag von selbst, nicht wenn es heute schon geholt ist
			Save.data.erase(MainMenu.DAILY_OFFER_KEY)
			var to_was := Tutorial.enabled
			var to_tut = Save.data.get("tut")
			Save.data["tut"] = {"done": true}
			Tutorial.enabled = true
			var to_due := m.daily_offer_due()
			var to_open: bool = m.maybe_show_daily_offer() and m._boards.size() == 1 and m._boards[-1].get_script().resource_path.ends_with("board_kartenpaket.gd")
			m.close_all_boards()
			var to_again := not m.maybe_show_daily_offer() and m._boards.is_empty()
			Tutorial.enabled = to_was
			if to_tut == null:
				Save.data.erase("tut")
			else:
				Save.data["tut"] = to_tut
			var to_name: bool = str(Offers.offer("kartentruhe").get("name", "")) == "Tagesangebot"
			print("SMOKE tagesangebot: fällig ", to_due, " öffnet ", to_open, " nur einmal ", to_again, " name ", to_name)
			if not (to_due and to_open and to_again and to_name):
				print("SMOKE FEHLER: tagesangebot")
			m.open_energy()
		7:
			m.close_all_boards()
			m.open_settings()
			m._open_hero("kalle")
			m._open_hero("fritzi")
			# Fenster „Held aufleveln“: blättern, Fähigkeit ansehen, aufleveln, schließen
			HeroBoard.start_hero = "dusty"
			m.open_board("Artboard-seqx-c6i2.dc.html")
			var hb: HeroBoard = m._boards[-1]
			hb._set_hero("kalle")
			hb._open_skill("kett")
			hb._close_skill()
			hb._set_hero("dusty")
			hb._level_up()
			print("SMOKE heldenfenster: ", hb.hero, " stufe ", save.hero_level("dusty"))
			m.close_board(hb)
			# Fenster „Champion noch gesperrt“ (gesperrter Held)
			HeroLockBoard.hero = "nova"
			m.open_board("Helden-Meldung.dc.html")
			var lb: Control = m._boards[-1]
			print("SMOKE helden-meldung: ", lb is HeroLockBoard, " ", lb.hero)
			m.close_board(lb)
			m.sub_tab["upgrades"] = "munition"
			m.show_tab("upgrades")
			# Tech-Werft: jeden Bereich zeigen, jedes Modul wählen, das gewählte ausbauen, Munition
			# alter Spielstand (nur Anzahl gespeichert) wird in Module übersetzt
			var old_tech = save.data["tech"]
			save.data["tech"] = 3
			print("SMOKE alter tech-stand: ", save.has_tech("shield2"), " ", save.tech_state("shield3"), " ", save.tech_state("gold"))
			save.data["tech"] = old_tech
			if m._mock and m._mock.has_method("buy_selected"):
				for a in MetaData.TECH_AREAS:
					m._mock.set_area(a)
					for t in MetaData.tech_in_area(a):
						m._mock.select(str(t["id"]))
				m._mock.set_area("schutz")
				m._mock.buy_selected()
				# Munition nach dem Mockup: Fenster offen, Antippen eines Kaufknopfs kauft genau eine Stufe
				var ap = m._mock._ammo
				var before := save.ammo_level("cap")
				if ap is UpgradesTab.AmmoPanel:
					var ev := InputEventMouseButton.new()
					ev.button_index = MOUSE_BUTTON_LEFT
					ev.pressed = true
					ev.position = ap.off + UpgradesTab.AmmoPanel.button_rect(1).get_center() * ap.s
					ap._gui_input(ev)
				print("SMOKE munition-fenster: ", ap is UpgradesTab.AmmoPanel, " tank ", before, " -> ", save.ammo_level("cap"))
				if not (ap is UpgradesTab.AmmoPanel) or save.ammo_level("cap") != before + 1:
					print("SMOKE FEHLER: Munition-Fenster kauft nicht")
				m._mock.close_ammo()
				print("SMOKE tech-baum: gebaut ", save.tech_count())
		8:
			var u: Updater = main.updater
			u.current_code = 100
			var body := JSON.stringify({"code": 200, "name": "0.2.0", "stamp": "heute", "apk": "x.apk", "notes": "Test"}).to_utf8_buffer()
			u._on_check_done(HTTPRequest.RESULT_SUCCESS, 200, PackedStringArray(), body)
			print("SMOKE update erkannt: ", u.has_update(), " hinweis sichtbar: ", m._banner.visible)
			m._open_bestiary()
			m.show_rewards("Test", "Text", [{"type": "gold", "text": "+5 Gold"}])
		9:
			# Tägliche Belohnung: abholen, Erfolgsmeldung muss erscheinen
			m.open_daily()
			var board = m._boards[-1]
			var gold_before: int = save.gold()
			board._claim()
			print("SMOKE täglich: tag ", save.daily_day(), " serie ", save.daily_streak(), " abgeholt ", save.daily_claimed_today(),
				" erfolgsmeldung ", is_instance_valid(m._success), " gold +", save.gold() - gold_before)
			m._success_queue.clear()
			if is_instance_valid(m._success):
				m._success.queue_free()
			m.close_board(board)
			# Shop: lange Seiten mit Scrollen, Gold-Shop, Tagesangebot, Gratis-Truhe
			m.show_tab("shop")
			var shop = m._mock
			shop.show_page("aufladen")
			var g0: int = save.gold()
			shop._buy_gold(0)
			var free_ok: bool = save.gold() == g0 + 200 and not save.daily_ready("shop_free_date")
			var gems0: int = save.gems()
			var gold1: int = save.gold()
			shop._buy_gold(2)
			var paid_ok: bool = save.gems() == gems0 - 60 and save.gold() == gold1 + 1000
			shop._set_scroll(99999.0)
			var scroll_ok: bool = shop._scroll > 100.0 and shop._scroll == shop._max_scroll()
			shop.show_page("angebote")
			var daily: Dictionary = save.shop_daily()
			var hero := str(daily["heroes"][0])
			var c0: int = save.hero_cards(hero)
			shop._buy_daily(0)
			var daily_ok: bool = save.hero_cards(hero) == c0 + 5 and bool(save.shop_daily()["bought"][0])
			shop.show_page("truhen")
			shop._free_chest()
			var chest_ok: bool = not save.daily_ready("shop_chest_date")
			shop = _check_offers(m, shop)
			# Knöpfe der langen Seite wirklich drücken: Seite und Rahmen zählen getrennt (Meldung 23.12.2026: 39,99 €,
			# Gratis-Heldenkarte und „i“ der Goldtruhe führten zu „Truhen“)
			var press_ok := true
			for pair in [["aufladen", "#paket5"], ["angebote", "#tages0"], ["truhen", "Truhen-Chancen-Gold.dc.html"]]:
				shop.show_page(pair[0])
				save.shop_daily()["bought"][0] = false
				var had: int = save.gift_count("paket5")
				var open_before: int = m._boards.size()
				shop._page_view.button_pressed.emit(shop._page_view.button(pair[1]).info)
				var did: bool = {"#paket5": save.gift_count("paket5") == had + 1, "#tages0": bool(save.shop_daily()["bought"][0]),
					"Truhen-Chancen-Gold.dc.html": m._boards.size() == open_before + 1}[pair[1]]
				if shop.page != pair[0] or not did:
					press_ok = false
					print("SMOKE FEHLER: Shop-Knopf ", pair[1], " auf ", pair[0], " landet auf ", shop.page, ", ausgeführt: ", did)
			for b in m._boards.duplicate():
				m.close_board(b)
			for word in ["TRUHEN", "AUFLADEN", "ANGEBOTE"]:
				shop.button_pressed.emit(shop._tab_button(word).info)
				if shop.page != str(word).to_lower():
					press_ok = false
					print("SMOKE FEHLER: Shop-Reiter ", word, " zeigt ", shop.page)
			print("SMOKE shop-knöpfe: ", press_ok)
			print("SMOKE shop: gratis-gold ", free_ok, " gold für edelsteine ", paid_ok, " scrollen ", scroll_ok,
				" tagesangebot ", daily_ok, " gratis-truhe ", chest_ok, " seite ", shop._page_view != null)
			if not (free_ok and paid_ok and scroll_ok and daily_ok and chest_ok):
				print("SMOKE FEHLER: Shop")
			m._success_queue.clear()
			if is_instance_valid(m._success):
				m._success.queue_free()
		10:
			m._close_modal()
			# Rein und raus in der Heldenauswahl: Energie zurück, aber dieselben Starthelden (Save.start_offer)
			var e0: int = save.energy()
			main.start_level(1, false)
			var offer: Array = save.start_offer()
			var same := true
			for i in 6:
				main._on_pick_back()
				same = same and main.state == "menu" and save.energy() == e0
				main.start_level(1 + i % 2, false)
				same = same and main.state == "hero_select" and _offered(main) == offer
			main._on_pick_back()
			main.start_level(1, false)
			print("SMOKE starthelden bleiben: ", same, " ", offer)
			if not same or offer.is_empty():
				print("SMOKE FEHLER: Rein und raus lost neue Starthelden oder kostet Energie")
			_check_mix(main, save, e0)
			_check_field(main)
			print("SMOKE level gestartet, zustand ", main.state, " energie ", save.energy())
		11:
			# Heldenauswahl nach dem Mockup: Box, Karten je angebotenem Held, Antippen wählt
			var pick: HeroPickBoard = null
			if main._screen:
				for c in main._screen.get_children():
					if c is HeroPickBoard:
						pick = c
			var cards := 0
			if pick:
				for id in pick._placed:
					if pick._placed[id] is HeroPickBoard.Card:
						cards += 1
			print("SMOKE heldenauswahl: ", pick != null, " karten ", cards, " hinweis ", pick._hint_text if pick else "")
			if pick == null or cards == 0:
				print("SMOKE FEHLER: Heldenauswahl fehlt")
			main._on_hero_picked("dusty")
			if not (save.data["pick_order"] as Array).is_empty():
				print("SMOKE FEHLER: Nach dem Kampfstart bleiben die alten Starthelden stehen")
		200:
			main._booster_cd[0] = 0.0
			main._booster_cd[1] = 0.0
			main._use_booster(0)
			main._use_booster(1)
			print("SMOKE booster eingesetzt: ", main._boosters, " cd ", main._booster_cd)
		_:
			if step > 10 and step < 600:
				pass
			elif step == 600:
				main.battle.fence_hp = 1.0
				main.battle.damage_fence(5.0)
			elif step == 620:
				print("SMOKE ergebnis, zustand ", main.state, " gold ", save.gold(), " karten dusty ", save.hero_cards("dusty"),
					" fenster ", main._screen.get_class() if main._screen else "keins", " ", (main._screen as ResultScreen) != null)
				main._show_result(true, {"gold": 1200, "stars": 3, "pass": 20, "cards": [{"hero": "dusty", "amount": 7}, {"hero": "iska", "amount": 7}]})
			elif step == 630:
				print("SMOKE sieg-fenster: ", (main._screen as ResultScreen) != null)
				# „Belohnung verdoppeln“: Gold und Karten noch einmal, nur einmal je Sieg
				var rs := main._screen as ResultScreen
				if rs:
					var g0: int = save.gold()
					var k0: int = save.hero_cards("dusty")
					var v0: int = save.videos_left()
					rs.double_pressed.emit()
					rs.double_pressed.emit()
					var ok: bool = save.gold() - g0 == 1200 and save.hero_cards("dusty") - k0 == 7 and save.videos_left() == v0 - 1 \
						and bool(rs.info.get("doubled", false)) and int(rs.info["gold"]) == 2400
					print("SMOKE verdoppeln: gold +", save.gold() - g0, " karten +", save.hero_cards("dusty") - k0, " videos ", v0, "->", save.videos_left())
					if not ok:
						print("SMOKE FEHLER: Belohnung verdoppeln stimmt nicht")
				# Mehrere Level geschafft, gestartet bei Level 1: zurück im Menü muss das aktuelle Level gewählt sein
				save.data["max_level"] = maxi(save.max_level(), 4)
				m.selected_level = 1
				main.show_menu()
			elif step == 640:
				print("SMOKE zurück im menü: ", main.menu.visible, " ", main.state)
				print("SMOKE pfad zeigt aktuelles level: ", m.selected_level == save.max_level(), " (", m.selected_level, ")")
				if m.selected_level != save.max_level():
					print("SMOKE FEHLER: Pfad zeigt nicht das aktuelle Level")
				# Multiplayer: Spielmodi, Rangliste, Gegnersuche, Kampf, Ergebnis
				m.open_board("Spielmodi.dc.html")
			elif step == 645:
				print("SMOKE spielmodi offen: ", m._boards.size() > 0)
				m.close_board(m._boards[-1])
				m.open_board("Rangliste.dc.html")
			elif step == 650:
				var rb = m._boards[-1]
				print("SMOKE rangliste: plätze ", rb.rows.size(), " eigener platz ", save.leaderboard_rank(), " liga ", MpData.league_name(save.trophies()))
				m.close_board(rb)
				m.open_mp_search()
			elif step > 650 and mp_step < 0:
				if main.state == "hero_select":
					print("SMOKE gegner gefunden: ", main.mp_match.bots.map(func(b: Dictionary) -> String: return b["name"]))
					main._on_hero_picked("dusty")
					mp_step = step
				elif step > 1400:
					print("SMOKE FEHLER: Gegnersuche endet nicht")
					return true
			elif mp_step > 0 and step == mp_step + 400:
				print("SMOKE multiplayer läuft: ", main.mp, " zeit ", int(main.battle.elapsed), " rangliste ", main.hud._mp_rows.size(), " gegner ", main.battle.enemies.size())
				# Pause im Mehrspieler (Mockup „Pause · Mehrspieler“): Fenster mit Platz und Restzeit, „Weiter“ geht zurück
				main._on_pause()
				var pw = main._screen
				var pinfo: Dictionary = pw.info if pw is PauseWindow else {}
				print("SMOKE pause mehrspieler: ", pw is PauseWindow, " zustand ", pw.state if pw is PauseWindow else "", " platz ", pinfo.get("place", -1), " angehalten ", main.get_tree().paused)
				if pw is PauseWindow:
					(pw as PauseWindow).chosen.emit("weiter")
				print("SMOKE pause weiter: ", main.state, " angehalten ", main.get_tree().paused)
				main.battle.fence_hp = 1.0
				main.battle.damage_fence(5.0)
			elif mp_step > 0 and step == mp_step + 420:
				var rs = main._screen
				print("SMOKE multiplayer-ergebnis: ", rs is MpResultScreen, " platz ", rs.info.get("place") if rs is MpResultScreen else -1, " pokale ", save.trophies(), " kämpfe ", save.mp()["games"])
				main.show_menu()
			elif mp_step > 0 and step == mp_step + 430:
				print("SMOKE fertig")
				return true
	step += 1
	return false



## Meldet Elemente, die breiter als der Bildschirm sein wollen.
func _report(n: Node, depth: int) -> void:
	if n is Control:
		var c := n as Control
		var w := c.get_combined_minimum_size().x
		if w > 700.0 and depth < 12:
			print("SMOKE breit: ", "  ".repeat(depth), c.get_class(), " ", c.name, " min=", w)
	for ch in n.get_children():
		_report(ch, depth + 1)



func _sizes(n: Node, depth: int) -> void:
	if depth > 6:
		return
	if n is Control:
		var c := n as Control
		print("SMOKE größe: ", "  ".repeat(depth), c.get_class(), " pos=", c.position, " size=", c.size, " min=", c.get_combined_minimum_size())
	for ch in n.get_children():
		_sizes(ch, depth + 1)


## Jedes Fenster öffnen, seinen Schließen-/Zurück-Knopf drücken und prüfen, dass es wirklich zu ist
const CLOSE_LABELS := ["Schließen", "Zurück"]
const BOARDS := ["Kartenpaket.dc.html",
	"Missionen.dc.html", "Rangliste.dc.html", "Spielmodi.dc.html", "Taegliche-Belohnung.dc.html", "Artboard-zqpq.dc.html",
	"Artboard-seqx-c6i2.dc.html", "Helden-Meldung.dc.html", "Battle-Pass-Comic.dc.html"]


## Testphase: großer Knopf „Kostenlos auffüllen“ in beiden Fenstern, füllt wirklich auf (auch bei erreichter Tagesgrenze),
## nimmt nichts weg und verschwindet, wenn die Testphase endet
func _free_refill(m: MainMenu) -> Array[String]:
	var bad: Array[String] = []
	var was: bool = Save.free_refill
	var data: Dictionary = Save.data.duplicate(true)
	for dev in [false, true]:
		Save.dev_tools = dev
		for on in [true, false]:
			Save.free_refill = on
			for case in [[0, 0, 0], [99999, 50, MetaData.CELL_STOCK_DAY]]:
				Save.data["energy"] = case[0]
				Save.cells().merge({"free": 0, "stock": case[1], "used": case[2]}, true)
				for href in ["Energie.dc.html", "Kampfzellen.dc.html"]:
					m.open_board(href)
					var w := m._boards[-1] as ComicWindow
					var b: FreeRefillButton = w.get("_refill_btn")
					var name := "%s frei=%s werkzeuge=%s %s" % [href, on, dev, case]
					if (b != null) != on:
						bad.append(name + ": Knopf falsch")
					elif on:
						if w.button("Testphase: kostenlos auffüllen").visible:
							bad.append(name + ": zwei Knöpfe")
						for press in [true, false]:
							var ev := InputEventMouseButton.new()
							ev.button_index = MOUSE_BUTTON_LEFT
							ev.pressed = press
							ev.position = b.size * 0.5
							b._gui_input(ev)
						if href.begins_with("Energie") and Save.energy() != maxi(case[0], Save.energy_max()):
							bad.append(name + ": Energie %d" % Save.energy())
						if href.begins_with("Kampf") and (Save.cells_free() != MetaData.CELL_DAILY or Save.cells_stock() != case[1] \
								or Save.cells_block() != ""):
							bad.append(name + ": Zellen %s" % Save.cells())
						if m._boards.has(w):
							bad.append(name + ": Fenster bleibt offen")
					m.close_all_boards()
	Save.free_refill = was
	Save.dev_tools = false
	Save.data = data
	return bad


## Testwerkzeuge versteckt (Save.dev_tools aus): kein Testkonto in den Einstellungen, keine Testkarte, kein kostenloses
## Auffüllen; siebenmal auf die Versionszeile getippt zeigt sie wieder
func _check_dev_tools(m: MainMenu) -> void:
	var was: bool = Save.dev_tools
	var nw: bool = Save.no_write
	Save.no_write = true
	Save.dev_tools = false
	var bad: Array[String] = []
	m.show_tab("kampf")
	m.open_settings()
	var sb := m._boards[-1] as SettingsBoard
	var h_off := sb.frame_height()
	if sb.button("accA").visible or sb.button("accB").visible:
		bad.append("Testkonto sichtbar")
	for i in SettingsBoard.SECRET_TAPS - 1:
		sb.secret_tap()
	if Save.dev_tools:
		bad.append("Schalter reagiert zu früh")
	sb.secret_tap()
	if not Save.dev_tools:
		bad.append("Schalter zeigt die Testwerkzeuge nicht")
	var sb2 := (m._boards[-1] if not m._boards.is_empty() else null) as SettingsBoard
	if sb2 == null or sb2 == sb:
		bad.append("Einstellungen öffnen sich nach dem Schalter nicht neu")
	elif not sb2.button("accA").visible or sb2.frame_height() <= h_off + 50.0:
		bad.append("Testkonto fehlt nach dem Schalter")
	m.close_all_boards()
	Save.dev_tools = false
	for href in ["Energie.dc.html", "Kampfzellen.dc.html"]:
		m.open_board(href)
		var w := m._boards[-1] as ComicWindow
		var tb := w.button("Testphase: kostenlos auffüllen")
		if tb != null and tb.visible:
			bad.append(href + ": kostenlos auffüllen sichtbar")
		m.close_all_boards()
	bad.append_array(_free_refill(m))
	m.open_board("Spielmodi.dc.html")
	if m._boards[-1].get("_test_btn") != null:
		bad.append("Testkarte sichtbar")
	m.close_all_boards()
	# Ausgabe für Google Play: ohne Selbst-Updater kein Knopf „Nach Updates suchen“, und der Updater fragt nichts ab
	var up: Updater = main.updater
	up.enabled = false
	m.open_settings()
	var sb3 := m._boards[-1] as SettingsBoard
	if sb3.button("Nach Updates suchen").visible or sb3.frame_height() >= h_off - 30.0:
		bad.append("Update-Knopf in der Play-Ausgabe sichtbar")
	m.close_all_boards()
	var last: float = up._last_check
	up.check(true)
	if up._last_check != last:
		bad.append("Updater fragt in der Play-Ausgabe ab")
	up.enabled = true
	# Hinweis auf eine neue Version: erscheint im Menü, eine ältere Antwort blendet ihn nicht aus, und wer aus dem
	# Hintergrund ins Menü zurückkommt, bekommt eine frische Abfrage
	var had := up.latest
	var code_was := up.current_code
	up.current_code = 100
	up.latest = {}
	up.store = true
	m._banner.visible = false
	up._found({"code": 100, "name": "1.0.6"})
	if m._banner.visible:
		bad.append("Update-Hinweis ohne neue Version")
	up._found({"code": 200, "name": "1.0.7"})
	up._found({"code": 100, "name": "1.0.6"})
	if not m._banner.visible or not up.has_update() or not m._banner_label.text.contains("1.0.7"):
		bad.append("Update-Hinweis fehlt oder wird von einer älteren Antwort verdrängt")
	up.latest = {}
	up._last_check = -1000.0
	m.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if up._last_check < 0.0:
		bad.append("Keine Abfrage nach neuer Version beim Zurückkehren ins Menü")
	up._check_req.cancel_request()
	m._banner.visible = false
	up.store = false
	up.latest = had
	up.current_code = code_was
	Save.dev_tools = was
	Save.no_write = nw
	print("SMOKE testwerkzeuge versteckt, versteckter Schalter, Play-Ausgabe ohne Updater: fehler ", bad)
	if not bad.is_empty():
		print("SMOKE FEHLER: Testwerkzeuge: ", bad)


## Sprache: in den Einstellungen die Zeile „Sprache“ (nur mit mehr als einer Sprache), sie öffnet das Fenster „Sprache“
## mit allen Sprachen mit Übersetzung; X führt zurück in die Einstellungen. Die Handysprache wählt nur fertige Sprachen.
func _check_language(m: MainMenu) -> void:
	var bad: Array[String] = []
	m.close_all_boards()
	m.open_settings()
	var sb := m._boards[-1] as SettingsBoard
	var rows := sb.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is SettingsBoard.LangRow)
	var langs := L.available()
	if langs.size() < 2:
		if not rows.is_empty():
			bad.append("Zeile Sprache ohne zweite Sprache")
	elif rows.size() != 1:
		bad.append("Zeile Sprache fehlt")
	else:
		(rows[0] as SettingsBoard.LangRow).pressed.emit()
		var lb := (m._boards[-1] if not m._boards.is_empty() else null) as LanguageBoard
		if lb == null:
			bad.append("Fenster Sprache öffnet sich nicht")
		else:
			if lb._list.codes != langs or lb._list.selected != L.lang:
				bad.append("Liste der Sprachen falsch: %s" % [lb._list.codes])
			lb.handle({"label": "Schließen"})
			if m._boards.is_empty() or not (m._boards[-1] is SettingsBoard):
				bad.append("X führt nicht zurück in die Einstellungen")
	if not L.device_lang() in L.READY and L.device_lang() != L.SOURCE:
		bad.append("Handysprache wählt eine Vorschau-Sprache")
	# Sprache des Handys → Sprache des Spiels; fremde Sprachen ohne fertige Übersetzung spielen Englisch
	for c in [["de_DE", "de"], ["de_AT", "de"], ["de-CH", "de"], ["de", "de"], ["en_US", "en"], ["en_GB", "en"], ["ja_JP", "en"], ["", "en"]]:
		if L.device_lang(c[0]) != c[1]:
			bad.append("Handysprache „%s“ wählt „%s“ statt „%s“" % [c[0], L.device_lang(c[0]), c[1]])
	for l in L.LANGS:
		if not l[0] in L.READY and L.device_lang(l[0]) != "en":
			bad.append("„%s“ ist nicht fertig, spielt aber nicht Englisch" % l[0])
	bad.append_array(_language_rules())
	m.close_all_boards()
	print("SMOKE sprache: %d Sprachen, fehler %s" % [langs.size(), bad])
	if not bad.is_empty():
		print("SMOKE FEHLER: Sprache: ", bad)


## Regeln je Sprache: Zahlen, Großschreibung, Monsternamen mit Vorsilbe; jede Schrift kennt jeden Buchstaben der Tabellen
func _language_rules() -> Array[String]:
	var bad: Array[String] = []
	var was := L.lang
	var want := {"en": ["Frost Slime", "50% 1,200", "50%"], "fr": ["", "50\u00a0% 1\u00a0200", "50\u00a0%"], "es": ["", "50 % 1.200", "50 %"],
		"it": ["", "50% 1.200", "50%"], "pt_BR": ["", "50% 1.200", "50%"], "nl": ["", "50% 1.200", "50%"],
		"pl": ["", "50% 1\u00a0200", "50%"], "tr": ["", "%50 1.200", "%50"]}
	for code in want.keys():
		if not L.usable(code):
			continue
		L._apply(code)
		var w: Array = want[code]
		if L.t("50 % 1.200") != w[1] or L.percent("50") != w[2]:
			bad.append("%s: Zahlen „%s“ und „%s“" % [code, L.t("50 % 1.200"), L.percent("50")])
		var frost := L.join_name("Frost-", "slime")
		if not frost.contains("Slime") or frost.contains("{") or frost == "Slime" or (w[0] != "" and frost != w[0]):
			bad.append("%s: Vorsilbe „%s“" % [code, frost])
		var fonts := [MockFonts.font("Fredoka", 700), MockFonts.font("Nunito", 700)]
		var miss := {}
		for v in L._tr.table.values():
			for c in str(v):
				if c.unicode_at(0) > 32 and not miss.has(c):
					for f in fonts:
						if not (f as Font).has_char(c.unicode_at(0)):
							miss[c] = str(v).left(24)
		for c in ["★", "☆", "→", "✓", "🔒", "▲"]:   # zeichnet das Spiel selbst oder mit der Schrift des Geräts
			miss.erase(c)
		if not miss.is_empty():
			bad.append("%s: Zeichen fehlt in der Schrift: %s" % [code, miss])
	if L.usable("tr"):
		L._apply("tr")
		if L.upper("ışıl i") != "IŞIL İ":
			bad.append("tr: Großschreibung „%s“" % L.upper("ışıl i"))
	L._apply(was)
	return bad


func _check_close_buttons(m: MainMenu) -> void:
	var bad: Array[String] = []
	var n := 0
	for href in BOARDS:
		m.show_tab("kampf")
		var before := m._boards.size()
		m.open_board(href)
		if m._boards.size() <= before:
			bad.append(href + " (öffnet nicht)")
			continue
		var board: Control = m._boards[-1]
		var close: Dictionary = {}
		if board is MockView:
			for b in (board as MockView).buttons():
				var lab := str(b.info.get("label", ""))
				var h := str(b.info.get("href", ""))
				if lab in CLOSE_LABELS or (h == "Main-v4.dc.html" and href == "Battle-Pass-Comic.dc.html"):
					close = b.info
					break
		if close.is_empty():
			bad.append(href + " (kein Schließen-Knopf)")
			m.close_board(board)
			continue
		(board as MockView)._on_pressed(close)
		n += 1
		if m._boards.has(board) or m._boards.size() != before:
			bad.append(href)
			while m._boards.size() > before:
				m.close_board(m._boards[-1])
	# Gebäudefenster
	m.show_tab("basis")
	var nb := m._boards.size()
	m.open_building("01")
	var w: Control = m._boards[-1]
	for b in (w as MockView).buttons():
		if str(b.info.get("label", "")) == "Schließen":
			(w as MockView)._on_pressed(b.info)
			n += 1
			break
	if m._boards.size() != nb:
		bad.append("Gebäudefenster")
		while m._boards.size() > nb:
			m.close_board(m._boards[-1])
	print("SMOKE schließen geprüft: ", n, " fenster, fehler ", bad)


## Fenster „Alles eingesammelt!“ (CollectBoard): Summen je Sorte stimmen, passt auch mit fast allen Erzeugern und allen fünf Sorten auf den
## Bildschirm, Doppeltipp schließt es nicht, Tipp daneben schließt es
func _check_collected(m: MainMenu, save: Node) -> void:
	var cb := m._boards[-1] as CollectBoard if not m._boards.is_empty() else null
	if cb == null or cb.got != [["01", "gold", 30]] or cb.sums != [["gold", 30]]:
		print("SMOKE FEHLER: Fenster „Alles eingesammelt!“ fehlt oder zeigt falsche Mengen")
		return
	m.close_all_boards()
	for d in BaseData.BUILDINGS:
		if d["kind"] == "prod":
			save.base()[d["id"]] = {"level": 3, "stock": 1.0e6, "time": Time.get_unix_time_from_system()}
	var all := (m._mock as BaseTab).ready_buildings()
	var before := {"gold": save.gold(), "gems": save.gems(), "stars": save.stars(), "energy": save.energy()}
	(m._mock as BaseTab).collect_all()
	cb = m._boards[-1] as CollectBoard
	var now := {"gold": save.gold(), "gems": save.gems(), "stars": save.stars(), "energy": save.energy()}
	var ok := all.size() >= 7 and cb.got.size() == all.size() and cb.sums.size() == 5
	for x in cb.sums:
		if now.has(x[0]) and int(now[x[0]]) - int(before[x[0]]) != int(x[1]):
			ok = false
	cb.t = 99.0
	for i in cb.sums.size():
		ok = ok and cb.shown(i) == int(cb.sums[i][1])
	for g in cb.got:
		ok = ok and ResourceLoader.exists("res://ui/base/bild_%s.webp" % g[0]) and CollectBoard.NAMES.has(g[1])
	ok = ok and Rect2(0, 0, MockView.W, MockView.H).grow(-8.0).encloses(cb._win)
	var tap := func() -> void:
		for down in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = down
			ev.position = cb.off + Vector2(195, cb._win.position.y * 0.4) * cb.s
			cb._gui_input(ev)
	cb.t = 0.1
	tap.call()
	ok = ok and not cb._closed
	cb.t = 1.0
	tap.call()
	ok = ok and cb._closed and m._boards.is_empty()
	print("SMOKE alles eingesammelt: ", cb.sums, " ok ", ok)
	if not ok:
		print("SMOKE FEHLER: Fenster „Alles eingesammelt!“")


## Helden, die die offene Heldenauswahl gerade anbietet
func _offered(main: Node) -> Array:
	if main._screen:
		for c in main._screen.get_children():
			if c is HeroPickBoard:
				return c.options
	return []


## Schlachtfeld reicht auf jedem Handy bis an alle Bildschirmränder (Meldung 28.12.2026: Erde oben gespiegelt), die
## Brücke bleibt unter dem Wellenbalken; auf breiten Bildschirmen reicht es wenigstens von oben bis unten
func _check_field(main: Node) -> void:
	var bad: Array = []
	for f in [[1080, 2400, 114], [1080, 2340, 90], [1080, 2520, 120], [1080, 2640, 130], [1080, 2160, 0], [1179, 2556, 177],
			[1080, 1920, 0], [1240, 2000, 0], [1240, 2000, 80]]:
		var hs := Vector2(f[0], f[1])
		var r: Rect2 = main.field_frame(hs, float(f[2]))
		var full := hs.x / hs.y <= 0.501
		if r.position.y > 0.1 or r.end.y < hs.y - 0.1 or (full and (r.position.x > 0.1 or r.end.x < hs.x - 0.1)):
			bad.append("%s: Lücke am Rand %s" % [f, r])
		if r.position.y < -main.FIELD_CUT * r.size.x / MockView.W - 0.1:
			bad.append("%s: Brücke zu hoch %s" % [f, r])
	print("SMOKE Schlachtfeld bis zum Rand: ", "ok" if bad.is_empty() else "FEHLER")
	for x in bad:
		print("SMOKE FEHLER: Schlachtfeld: ", x)


## „Neu mischen“ über die Knöpfe: Starthelden einmal frei, danach ohne Werbung verbraucht, auch nach Zurück und in den Karten
func _check_mix(main: Node, save: Node, e0: int) -> void:
	var bad: Array = []
	var a := _offered(main)
	_picker(main).mix_button.pressed.emit()
	var b := _offered(main)
	# so viele neue Helden, wie die Aufstellung außer den gezeigten noch hat
	var fresh := b.filter(func(id: String) -> bool: return not a.has(id)).size()
	if b.size() != a.size() or fresh != mini(3, save.squad().size() - 3) or fresh == 0 or _picker(main).mix_button.mode != "leer":
		bad.append("Helden nicht neu: %s -> %s" % [a, b])
	_picker(main).mix_button.pressed.emit()
	main._on_pick_back()
	if save.energy() != e0:
		bad.append("Energie fehlt")
	main.start_level(1, false)
	if _offered(main) != b or _picker(main).mix_button.mode != "leer":
		bad.append("nach Zurück ist das Mischen wieder frei")
	main._on_hero_picked(b[0])
	main.pending_levelups = 1
	main._open_card_pick()
	if (main._screen as CardPick).mix_button.mode != "leer":
		bad.append("Karten trotz verbrauchtem Mischen frei")
	# neuer Kampf: wieder frei, diesmal bei den Karten; keine der gezeigten kommt noch einmal
	main.start_level(1, false)
	main._on_hero_picked(_offered(main)[0])
	for i in 40:
		main.mix.used = 0
		main.state = "battle"
		main.pending_levelups = 1
		main._open_card_pick()
		var w := main._screen as CardPick
		var old: Array = main._keys(w.cards)
		w.mix_button.pressed.emit()
		var new: Array = main._keys(w.cards)
		if new.size() != old.size() or new.any(func(k: String) -> bool: return old.has(k)) or w.mix_button.mode != "leer" or main._screen != w:
			bad.append("Karten nicht neu: %s -> %s" % [old, new])
			break
	main.start_level(1, false)
	print("SMOKE neu mischen: ", "ok" if bad.is_empty() else "FEHLER")
	for x in bad:
		print("SMOKE FEHLER: Neu mischen: ", x)


func _picker(main: Node) -> HeroPickBoard:
	for c in main._screen.get_children():
		if c is HeroPickBoard:
			return c
	return null


## Angebots-Karten und Kacheln mit dem Finger: Antippen kauft, Wischen scrollt nur, die Kacheln öffnen ihr Fenster
func _check_offers(m: MainMenu, shop: Control) -> Control:
	var bad: Array[String] = []
	var was: Dictionary = Save.data.duplicate(true)
	var nw: bool = Save.no_write
	_clear(m)
	Save.no_write = true
	Save.gifts()["week"].erase("woche")
	shop.show_page("angebote")
	shop.refresh()
	var list: OfferList = shop._offers
	var c: OfferCard = list.card("woche")
	# Karte in die Mitte holen, dann erst wischen, dann tippen
	shop._set_scroll(c.position.y / shop.s - 200.0)
	list._process(0.0)
	var at: Vector2 = c.get_global_transform() * (c.button_center() * c.k)
	var scroll0: float = shop._scroll
	_finger(at, at + Vector2(0, -120))
	if Save.gift_block("woche") != "" or is_equal_approx(shop._scroll, scroll0):
		bad.append("Wischen über den Knopf kauft oder scrollt nicht")
	shop._vel = 0.0
	at = c.get_global_transform() * (c.button_center() * c.k)
	_finger(at, at)
	if Save.gift_block("woche") != "week":
		bad.append("Antippen der Aktion der Woche kauft nicht")
	_clear(m)
	# Champion-Paket: den zweiten Helden wählen und genau den bekommen
	list = shop._offers
	c = list.card("champ-gross")
	if c != null and Offers.missing("champ-gross").size() > 1:
		var hero: String = Offers.missing("champ-gross")[1]
		shop._set_scroll(c.position.y / shop.s - 100.0)
		list._process(0.0)
		at = c.get_global_transform() * ((c.hits()[hero] as Rect2).get_center() * c.k)
		_finger(at, at)
		if c.pick != hero:
			bad.append("Held lässt sich im Champion-Paket nicht wählen")
		at = c.get_global_transform() * (c.button_center() * c.k)
		_finger(at, at)
		if not Save.hero_unlocked(hero):
			bad.append("Champion-Paket gibt nicht den gewählten Helden")
	_clear(m)
	Save.data = was
	# Kacheln der Hauptseite: jede öffnet genau ein Fenster
	m.show_tab("kampf")
	_clear(m)
	var home: Control = m._mock
	home._build_tiles()
	var n: int = home._tiles.size()
	for i in n:
		var tile: OfferTile = home._tiles[i]
		at = tile.get_global_transform() * (tile.size * 0.5)
		_finger(at, at)
		if m._boards.size() != 1:
			bad.append("Kachel %s öffnet kein Fenster" % tile.id)
		_clear(m)
	m.show_tab("shop")
	Save.no_write = nw
	print("SMOKE angebote: karten und kacheln (", n, ") ", "ok" if bad.is_empty() and n > 0 else "SMOKE FEHLER: " + ", ".join(bad))
	return m._mock


## Alle Fenster sofort weg (erst verstecken: sonst fangen sie bis zum nächsten Bild noch Berührungen ab)
func _clear(m: MainMenu) -> void:
	for b in m._boards.duplicate():
		(b as Control).hide()
		m.close_board(b)
	for b in [m._modal, m._success]:
		if is_instance_valid(b):
			(b as Control).hide()
			b.free()
	# Alte Reiter warten noch auf das Löschen am Ende des Bildes und lägen sonst über dem neuen
	for c in m._mock.get_parent().get_children():
		if c is Control and c != m._mock and c.is_queued_for_deletion():
			(c as Control).hide()


func _finger(from: Vector2, to: Vector2) -> void:
	var vp := get_viewport()
	for step_ in 4:
		var e: InputEventMouse
		if step_ == 0 or step_ == 3:
			var b := InputEventMouseButton.new()
			b.button_index = MOUSE_BUTTON_LEFT
			b.pressed = step_ == 0
			e = b
		else:
			e = InputEventMouseMotion.new()
			e.button_mask = MOUSE_BUTTON_MASK_LEFT
		var p := from.lerp(to, step_ / 3.0)
		e.position = p
		e.global_position = p
		vp.push_input(e, true)
