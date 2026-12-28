class_name SpaceData
## Modus „Weltraumschlacht“ (docs/WELTRAUMSCHLACHT.md, Mockup https://claude.ai/artifact/1V6XZJUVLDKELpPXYYZuJQ,
## freigegeben am 24.12.2026): ein Held in einer großen Arena, gelenkt mit dem Finger, Monster von allen Seiten, keine
## Wellen, nur die Uhr. Nach vier Minuten kommt der Boss. Hier stehen Regeln und Werte; der Ablauf ist SpaceSim.
## Die Heldenstufen aus der Sammlung zählen hier nicht: alle starten gleich.

## Spielbar, sobald dieses Abenteuer-Level gewonnen ist
const UNLOCK_LEVEL := 30
## Freie Läufe am Tag, danach kostet ein Lauf Kampfzellen (wie im Modus Überleben)
const FREE_RUNS := 2

# --- Ablauf -------------------------------------------------------------------------------

## Dauer bis zum Boss (Sekunden)
const END := 240.0
## Zu diesen Zeiten darf man einen weiteren Helden dazuholen
const JOIN := [120.0, 180.0]
const HERO_HP := 100.0
## Lebenspunkte beim Dazukommen eines Helden, beim Erscheinen des Bosses und bei jeder neuen Stufe
const HEAL_JOIN := 40.0
const HEAL_LEVEL := 9.0
## So lange kann man nach einem Treffer nicht noch einmal getroffen werden
const HIT_PAUSE := 0.28
const HERO_SPEED := 138.0

# --- Arena --------------------------------------------------------------------------------

## Blick schräg von oben: senkrechte Wege sind so viel kürzer als waagerechte (Lieferung der Arenen, 345 / 632)
const TILT := 345.0 / 632.0
## So steil schauen Kamera und Figuren nach unten (46°): Umrechnung eines Weges auf dem Bildschirm in eine Blickrichtung
const LOOK := 0.7193
## Maßstab: Bildpunkte der Arena (1536 × 1024) → Feldeinheiten
const SCALE := 980.0 / 632.0
const IMAGE := Vector2(1536, 1024)
const ARENAS := ["neon", "frost", "lava"]

# --- Helden -------------------------------------------------------------------------------

## (Schaden der vier Helden im Labor abgeglichen, 25.12.2026)
## dmg Schaden, iv Sekunden zwischen zwei Schüssen, range Reichweite; cards: Kürzel → [Name, Höchststufe, Bild]
const HEROES := {
	"dusty": {"name": "Dusty Jo", "weapon": "Revolver", "text": "Schießt auf das nächste Monster. Stark gegen einzelne.",
		"color": Color("#ffb14a"), "dmg": 22.0, "iv": 0.34, "range": 330.0,
		"sound": "shot", "cards": {"s1": ["Fächerschuss", 3, "revolver_skill1"], "ult": ["Kugelhagel", 3, "revolver_ult"]}},
	"iska": {"name": "Iska", "weapon": "Maschinengewehr", "text": "Sehr schnelles Feuer, viele kleine Treffer.",
		"color": Color("#5fe3ff"), "dmg": 8.5, "iv": 0.115, "range": 310.0,
		"sound": "shot_light", "cards": {"s1": ["Durchschlag", 3, "mg_special"], "s2": ["Leuchtspur", 3, "mg_skill1"],
			"ult": ["Dauerfeuer", 3, "mg_ult"]}},
	"brocken": {"name": "Brocken", "weapon": "Raketen", "text": "Raketen, die beim Aufprall alles daneben mittreffen.",
		"color": Color("#ff7b5c"), "dmg": 58.0, "iv": 0.95, "range": 340.0,
		"sound": "launch", "cards": {"s1": ["Größere Explosion", 3, "rocket_special"], "s2": ["Splitterregen", 3, "rocket_skill1"],
			"ult": ["Raketensalve", 3, "rocket_ult"]}},
	"volta": {"name": "Volta", "weapon": "Blitze", "text": "Blitze springen von Monster zu Monster.",
		"color": Color("#d58bff"), "dmg": 45.0, "iv": 0.6, "range": 280.0,
		"sound": "shot_tesla", "cards": {"s1": ["Kettenblitz", 3, "tesla_special"], "ult": ["Gewittersturm", 3, "tesla_ult"]}},
	# Helden zum Freischalten: Angriffe in SpaceArms
	"fuenkchen": {"name": "Fünkchen", "weapon": "Sternenatem", "text": "Feuerstoß, der alle Monster in einer Linie trifft.",
		"color": Color("#ff8af0"), "dmg": 41.0, "iv": 0.62, "range": 215.0,
		"sound": "shot_beam", "cards": {"s1": ["Längerer Atem", 3, "beam_special"], "s2": ["Kometenschweif", 3, "beam_skill2"],
			"ult": ["Sternenschweif", 3, "beam_ult"]}},
	"bello": {"name": "Bello", "weapon": "Bellen", "text": "Bellen als Druckwelle: trifft im Kreis und stößt zurück.",
		"color": Color("#ff9a4a"), "dmg": 32.0, "iv": 0.6, "range": 260.0,
		"sound": "bark", "cards": {"s1": ["Großes Wuff", 3, "bark_special"], "s2": ["Wachhund", 3, "bark_skill2"],
			"ult": ["Ausraster", 3, "bark_ult"]}},
	"lilli": {"name": "Lilli", "weapon": "Blütenwirbel", "text": "Drei Blütenblätter, die sich drei Ziele suchen.",
		"color": Color("#c9b2ff"), "dmg": 21.0, "iv": 0.7, "range": 310.0,
		"sound": "shot_petal", "cards": {"s1": ["Blütenregen", 3, "petal_special"], "s2": ["Goldstaub", 3, "petal_skill1"],
			"ult": ["Blütensturm", 3, "petal_ult"]}},
	"nerd": {"name": "Nerd", "weapon": "Bitstrom", "text": "Zwei Ziffern je Schuss, jede durchschlägt ein Monster.",
		"color": Color("#5dff84"), "dmg": 18.0, "iv": 0.5, "range": 320.0,
		"sound": "zap", "cards": {"s1": ["Überlauf", 3, "code_special"], "s2": ["Hack", 3, "code_skill1"],
			"ult": ["Systemabsturz", 3, "code_ult"]}},
	"biker": {"name": "Biker", "weapon": "Stahlkette", "text": "Schwingt die Kette im Halbkreis. Trifft Bosse besonders hart.",
		"color": Color("#ffb35c"), "dmg": 44.0, "iv": 0.62, "range": 144.0,
		"sound": "shot_chain", "cards": {"s1": ["Rundumschlag", 3, "chain_special"], "s2": ["Festgezurrt", 3, "chain_skill1"],
			"ult": ["Vollgas", 3, "chain_ult"]}},
	"agent": {"name": "Mister Smoking", "weapon": "Dienstpistole", "text": "Zwei Schüsse, der zweite ist immer ein Volltreffer.",
		"color": Color("#ff6d86"), "dmg": 20.0, "iv": 0.78, "range": 350.0,
		"sound": "shot_light", "cards": {"s1": ["Im Visier", 3, "pistol_special"], "s2": ["Agentenuhr", 3, "pistol_skill1"],
			"ult": ["Zugriff", 3, "pistol_ult"]}},
	"jaspa": {"name": "Jaspa", "weapon": "Splitterarmbrust", "text": "Ein Splitter, der auf zwei weitere Monster springt.",
		"color": Color("#4fe0ff"), "dmg": 43.0, "iv": 0.65, "range": 330.0,
		"sound": "shot_light", "cards": {"s1": ["Querschläger", 3, "crossbow_special"], "s2": ["Scharfe Kanten", 3, "crossbow_skill1"],
			"ult": ["Prachtstück", 3, "crossbow_ult"]}},
}
## Die vier vom Anfang hat jeder, der bis zur Weltraumschlacht gekommen ist; die übrigen nur, wer sie freigeschaltet hat
const HERO_BASE := ["dusty", "iska", "brocken", "volta"]
const HERO_ORDER := ["dusty", "iska", "brocken", "volta", "fuenkchen", "bello", "lilli", "nerd", "biker", "agent", "jaspa"]
## Karten, die jeder Held hat
const COMMON := {"dmg": ["Mehr Schaden", 5, "held_damage"], "rate": ["Feuerrate", 5, "held_rate"], "crit": ["Volltreffer", 4, "held_crit"]}
## Karten für die ganze Gruppe
const MOVE := {"flink": ["Flinke Stiefel", 3, "lauf_flink"], "magnet": ["Magnet", 3, "lauf_magnet"], "heil": ["Reparatur", 9, "lauf_heil"]}

# --- Monster ------------------------------------------------------------------------------

## hp, v Tempo, px Bildgröße im Feld, r Radius, ep Erfahrung, dmg, from ab wann (s), w Häufigkeit, stride Weg je Bewegungsrunde
## (aus tools/arena/figuren.sh gemessen, damit die Füße nicht rutschen), beat Bewegungsrunden je Sekunde ohne Weg (Flügel)
const MOBS := {
	"schleim": {"hp": 26.0, "v": 50.0, "px": 58.0, "r": 17.0, "ep": 1, "dmg": 5.0, "from": 0.0, "w": 5.0, "color": Color("#4fe9ff"), "stride": 46.0},
	"krabbler": {"hp": 20.0, "v": 84.0, "px": 58.0, "r": 14.0, "ep": 1, "dmg": 5.0, "from": 45.0, "w": 3.0, "color": Color("#b6e84d"), "stride": 27.0},
	"flatterer": {"hp": 24.0, "v": 98.0, "px": 64.0, "r": 15.0, "ep": 2, "dmg": 6.0, "from": 90.0, "w": 2.0, "color": Color("#8ff0c8"), "stride": 400.0, "beat": 1.15, "air": true},
	"zombie": {"hp": 62.0, "v": 60.0, "px": 78.0, "r": 17.0, "ep": 3, "dmg": 8.0, "from": 135.0, "w": 3.0, "color": Color("#b46cff"), "stride": 42.0},
	"brecher": {"hp": 250.0, "v": 42.0, "px": 112.0, "r": 27.0, "ep": 9, "dmg": 14.0, "from": 180.0, "w": 1.0, "color": Color("#a4e04a"), "stride": 57.0},
	"schuetze": {"hp": 40.0, "v": 62.0, "px": 86.0, "r": 16.0, "ep": 4, "dmg": 6.0, "from": 75.0, "w": 1.3, "color": Color("#8fe04a"), "stride": 47.0, "most": 3, "skill": "pfeil"},
	"komet": {"hp": 46.0, "v": 74.0, "px": 74.0, "r": 18.0, "ep": 4, "dmg": 13.0, "from": 135.0, "w": 1.1, "color": Color("#5fe6ff"), "stride": 400.0, "beat": 1.2, "air": true, "most": 2, "skill": "sturz"},
	"schlange": {"hp": 44.0, "v": 92.0, "px": 72.0, "r": 15.0, "ep": 2, "dmg": 7.0, "from": 100000.0, "w": 0.0, "color": Color("#a04ae0"), "stride": 400.0, "beat": 1.3},
}
## Besondere Monster (Wunsch 26.12.2026): most = höchstens so viele gleichzeitig, skill = was sie können (SpaceSim._skill).
## Sie kommen nur vor dem Boss. Giftpfeilschütze: bleibt auf Abstand, holt aus und schießt einen langsamen Pfeil auf die Stelle,
## an der der Held gerade steht. Kometling: zeigt seine Bahn rot an und rast sie dann entlang, schneller als jeder Held.
const ARROW := {"near": 150.0, "far": 235.0, "load": 2.8, "draw": 0.7, "act": 1.1, "v": 165.0, "dmg": 10.0}
const DIVE := {"far": 235.0, "load": 2.6, "draw": 0.95, "v": 400.0, "way": 430.0, "wide": 19.0}
## Gefolge der Schlangenkönigin: kommt nur, wenn sie ruft (from liegt hinter dem Ende)
const SNAKE := "schlange"
## Bosse (Vorschlag vom 24.12.2026, vom Nutzer freigegeben): je Stufe drei, ausgelost, nie zweimal derselbe hintereinander.
## acts = Angriffe reihum (SpaceSim._boss_act), hp und bite = Leben und Schaden im Vergleich, gemessen mit tests/space_lab.gd,
## damit kein Boss einer Stufe leichter ist als der andere; fill = Bildrand (breite Figuren brauchen mehr)
const BOSS_HP := 5000.0
const BOSS_PX := 236.0
const BOSS_R := 50.0
const BOSS_DMG := 20.0
const BOSSES := {
	"pilz": {"name": "Pilzriese", "call": "Der Pilzriese", "model": "bosse/pilz_riese", "v": 50.0, "hp": 1.0, "bite": 1.0,
		"color": Color("#ffa53d"), "acts": ["sporen", "ruf"]},
	"kroete": {"name": "Giftkröte", "call": "Die Giftkröte", "model": "bosse/gift_kroete", "v": 46.0, "hp": 1.0, "bite": 0.8,
		"color": Color("#8fe04a"), "acts": ["sprung"], "fill": 2.17},
	"yeti": {"name": "Frost-Yeti", "call": "Der Frost-Yeti", "model": "bosse/frost_yeti", "v": 54.0, "hp": 1.0, "bite": 0.65,
		"color": Color("#9fe8ff"), "acts": ["schnee", "schneering"]},
	"schlund": {"name": "Schlundwächter", "call": "Der Schlundwächter", "model": "bosse/schlund_waechter", "v": 52.0, "hp": 1.0, "bite": 1.0,
		"color": Color("#a85cff"), "acts": ["ansturm", "einschlag", "kugeln"]},
	"magma": {"name": "Magma-Golem", "call": "Der Magma-Golem", "model": "bosse/magma_golem", "v": 46.0, "hp": 1.0, "bite": 0.5,
		"color": Color("#ff8a3d"), "acts": ["fels"], "fill": 1.4},
	"donner": {"name": "Donnerriese", "call": "Der Donnerriese", "model": "bosse/donner_riese", "v": 54.0, "hp": 1.0, "bite": 0.65,
		"color": Color("#7fc4ff"), "acts": ["blitzstern", "blitzgitter"]},
	"kristall": {"name": "Kristallriese", "call": "Der Kristallriese", "model": "bosse/kristall_riese", "v": 50.0, "hp": 1.0, "bite": 0.6,
		"color": Color("#ff7be0"), "acts": ["wand", "splitter"], "fill": 1.5},
	"schlange": {"name": "Schlangenkönigin", "call": "Die Schlangenkönigin", "model": "bosse/schlangen_koenigin", "v": 52.0, "hp": 0.9, "bite": 1.05,
		"color": Color("#c06cff"), "acts": ["spirale", "schlangen"]},
	"schatten": {"name": "Schattenwesen", "call": "Das Schattenwesen", "model": "bosse/schatten_wesen", "v": 58.0, "hp": 0.9, "bite": 2.2,
		"color": Color("#b07cff"), "acts": ["schatten", "kugeln"]},
}
## Aus der Ferne rennen die Monster bis zu so viel schneller heran, in der Nähe laufen sie normal
const RUSH := 1.5
## Schaden der Monster insgesamt
const DMG_TUNE := 0.42

# --- Schwierigkeit und Liga -----------------------------------------------------------------

const TIERS := ["einfach", "mittel", "schwer"]
## hp Leben, dmg Schaden, n Menge der Monster, boss Schaden des Bosses dazu; win Kometen für den Sieg; cap bis zu diesem Stand zählt die Stufe
const TIER := {
	"einfach": {"name": "Einfach", "bosses": ["pilz", "kroete", "yeti"], "hp": 1.0, "dmg": 0.95, "n": 0.97, "boss": 2.4, "win": 20, "cap": 500,
		"text": "Weniger und schwächere Monster. Zählt in der Liga bis Silber."},
	"mittel": {"name": "Mittel", "bosses": ["schlund", "magma", "donner"], "hp": 1.39, "dmg": 1.38, "n": 1.12, "boss": 3.0, "win": 40, "cap": 1400,
		"text": "So ist das Spiel gedacht. Zählt in der Liga bis Diamant."},
	"schwer": {"name": "Schwer", "bosses": ["kristall", "schlange", "schatten"], "hp": 1.48, "dmg": 1.47, "n": 1.15, "boss": 3.0, "win": 60, "cap": 1000000000,
		"text": "Mehr, stärkere und zähere Monster. Zählt in jeder Liga."},
}
## Kometen-Liga: Wappen wie im Mehrspieler (ui/liga/liga_<id>.webp), eigene Grenzen; need = was man dort spielen muss
const LEAGUES := [
	{"id": "bronze", "name": "Bronze", "from": 0, "need": "ab Einfach"},
	{"id": "silber", "name": "Silber", "from": 200, "need": "ab Einfach"},
	{"id": "gold", "name": "Gold", "from": 500, "need": "ab Mittel"},
	{"id": "diamant", "name": "Diamant", "from": 900, "need": "ab Mittel"},
	{"id": "kristall", "name": "Kristall", "from": 1400, "need": "nur Schwer"},
	{"id": "galaxie", "name": "Galaxie", "from": 2000, "need": "nur Schwer"},
	{"id": "legende", "name": "Legende", "from": 2800, "need": "nur Schwer"},
]
## Bis Gold: Wer nicht bis zum zweiten Helden kommt, verliert so viele Kometen. Ab Diamant gilt SpaceLeague.LOSS.
const LOSS := -10

static var _geo := {}


## Tore, Laufgrenze und Fußpunkte der Figuren (tools/arena/bilder.py)
static func geo() -> Dictionary:
	if _geo.is_empty():
		var f := FileAccess.open("res://data/arena.json", FileAccess.READ)
		_geo = JSON.parse_string(f.get_as_text())
	return _geo


## Versteckter Zeitplan: n Monster gleichzeitig, rate neue je Sekunde, hp und dmg als Faktor
static func plan(t: float) -> Dictionary:
	var m := minf(t, END) / 60.0
	return {"n": 12.0 + 7.0 * m, "rate": 1.7 + 0.8 * m, "hp": 1.0 + 0.26 * m + 0.035 * m * m, "dmg": 1.0 + 0.09 * m}


## Erfahrung bis zur nächsten Stufe
static func need(level: int) -> float:
	return round(6.6 * pow(level, 1.26) + 5.0)


static func league(comets: int) -> int:
	var i := 0
	for k in LEAGUES.size():
		if comets >= int(LEAGUES[k]["from"]):
			i = k
	return i


## Kometen für einen Lauf nach Ergebnis, ohne die Grenze der Stufe
static func comets_for(tier: String, secs: float, won: bool) -> int:
	var win := int(TIER[tier]["win"])
	if won:
		return win
	if secs >= float(JOIN[1]):
		return win / 4
	return 0 if secs >= float(JOIN[0]) else LOSS


## Neuer Stand nach einem Lauf: nie unter 0; eine leichte Stufe hebt höchstens bis zu ihrer Grenze. Ist die erreicht,
## bringt sie nichts und kostet nichts. Ab Diamant hängt die Niederlage nur noch von der Liga ab (SpaceLeague.loss).
static func comets_after(before: int, tier: String, secs: float, won: bool) -> int:
	if not SpaceLeague.counts(tier, before):
		return before
	if not won and SpaceLeague.loss(before) >= 0:
		return before - SpaceLeague.loss(before)
	var d := comets_for(tier, secs, won)
	if d <= 0:
		return maxi(0, before + d)
	return maxi(before, mini(int(TIER[tier]["cap"]), before + d))


## Text der Karte key für Stufe lvl (1 = neu)
static func card_text(key: String, lvl: int, hero := "") -> String:
	match key:
		"dmg": return L.t("Schaden +%d %%.") % (lvl * 20)
		"rate": return L.t("Feuerrate +%d %%.") % (lvl * 15)
		"crit": return L.t("%d %% Chance auf doppelten Schaden.") % (lvl * 10)
		"flink": return L.t("Du läufst %d %% schneller.") % (lvl * 10)
		"magnet": return L.t("Zieht Kristalle aus %d %% größerer Entfernung an.") % (lvl * 60)
		"heil": return "Füllt sofort die Hälfte deiner Lebenspunkte auf."
	match hero + ":" + key:
		"dusty:s1": return L.t("Jeder %d. Schuss teilt sich in drei Kugeln.") % (5 - lvl)
		"dusty:ult": return L.t("%d Sekunden dreifach schnell, jeder Schuss fächert auf.") % (5 + lvl)
		"iska:s1": return L.t("Kugeln treffen %d Monster mehr.") % lvl
		"iska:s2": return L.t("Jede %d. Kugel explodiert und trifft Monster daneben.") % (10 - lvl * 2)
		"iska:ult": return L.t("%d Sekunden dreifach schnelles Feuer.") % (6 + lvl)
		"brocken:s1": return L.t("Explosionsradius +%d %%.") % (lvl * 25)
		"brocken:s2": return L.t("Nach jedem Treffer fliegen %d Splitter in die Menge.") % (lvl + 1)
		"brocken:ult": return L.t("Feuert sofort einen Schwarm aus %d Raketen.") % (6 + lvl * 3)
		"volta:s1": return L.t("Der Blitz springt auf %d Monster weiter.") % (lvl + 2)
		"volta:ult": return "Ein Blitz trifft alle Monster auf dem Bildschirm."
		"fuenkchen:s1": return L.t("Der Atem reicht %d %% weiter.") % (lvl * 15)
		"fuenkchen:s2": return L.t("Jeder %d. Atemzug teilt sich in drei.") % (6 - lvl)
		"fuenkchen:ult": return L.t("%d Sekunden lang drei Atemzüge auf einmal, und das schneller.") % (5 + lvl)
		"bello:s1": return L.t("Die Druckwelle ist %d %% größer.") % (lvl * 18)
		"bello:s2": return L.t("Bellen wirft Monster %s so weit zurück. Bosse bleiben stehen.") % L.t(TIMES[lvl + 1])
		"bello:ult": return L.t("%d Sekunden lang kläfft Bello dreimal so schnell.") % (4 + lvl)
		"lilli:s1": return L.t("Jeder 4. Wurf hat %d Blütenblätter mehr.") % (lvl + 1)
		"lilli:s2": return L.t("Wo ein Blatt trifft, werden Monster %d %% langsamer.") % (20 + lvl * 10)
		"lilli:ult": return L.t("%d Sekunden fegt ein Blütenwirbel um sie herum, trifft alles darin und bremst.") % (4 + lvl)
		"nerd:s1": return L.t("Jeder 4. Schuss ist eine große 1, die in %d Nullen zerfällt.") % (lvl + 2)
		"nerd:s2": return L.t("Jeder %d. Treffer hackt ein Monster: Es läuft rückwärts.") % (7 - lvl)
		"nerd:ult": return L.t("%d Sekunden Code-Regen: Alle Monster auf dem Bildschirm nehmen Schaden und werden langsamer.") % (4 + lvl)
		"biker:s1": return L.t("Jeder %d. Hieb geht ganz herum und reicht weiter.") % (5 - lvl)
		"biker:s2": return L.t("Jeder 3. Hieb hält die Monster %s fest.") % _secs(0.5 + lvl * 0.5)
		"biker:ult": return L.t("%d Sekunden glüht die Kette: dreimal so schnelle Hiebe ringsum.") % (5 + lvl)
		"agent:s1": return L.t("Das Fadenkreuz bleibt am Monster: Alle Helden machen dort %d %% mehr Schaden.") % (lvl * 10)
		"agent:s2": return L.t("Jeder 8. Schuss betäubt ein starkes Monster %s lang.") % _secs(0.6 + lvl * 0.4)
		"agent:ult": return L.t("Der Laser aus seiner Uhr fährt %s im Kreis über das Feld.") % L.t(TIMES[2 + lvl])
		"jaspa:s1": return L.t("Der Splitter springt auf %d Monster weiter.") % (lvl + 2)
		"jaspa:s2": return L.t("Mit jedem Sprung %d %% mehr Schaden.") % (lvl * 12)
		"jaspa:ult": return L.t("Ihr größter Splitter zerspringt in %d kleine, die dreimal weiterspringen.") % (6 + lvl * 2)
	return ""


const TIMES := ["", "einmal", "zweimal", "dreimal", "viermal", "fünfmal"]


static func _secs(v: float) -> String:
	return L.t("1 Sekunde") if absf(v - 1.0) < 0.05 else L.t("%s Sekunden") % String.num(v, 1).trim_suffix(".0").replace(".", ",")


static func time_text(secs: float) -> String:
	return MpData.time_text(secs)
