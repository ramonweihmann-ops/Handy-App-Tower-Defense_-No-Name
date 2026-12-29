class_name Hero
extends Node3D
## Ein Held hinter dem Energiezaun: zielt selbst, schießt sein Magazin leer und lädt aus dem
## gemeinsamen Munitionsspeicher nach. Gibt der Speicher nichts her, wartet er.

var id := ""
var data: Dictionary
var battle: Battle
## Stufen der Verbesserungen aus der Kartenauswahl.
## Als Verstärkung dazugerufen (Bonus-Schaden, siehe GameData.HERO_TYPE).
var reinforced := false
var mods := {"damage": 0, "rate": 0, "reload": 0, "mag": 0, "crit": 0, "special": 0, "ult": 0, "skill1": 0, "skill2": 0}
## Kampfkarten der Champions (Fähigkeiten wie auf „Held aufleveln“), je bis 3 Sterne. Bisher für Fünkchen, Pip, Rollo
## und Nova umgesetzt: [Name, Text je Stufe]. Die Wirkung steht an der Stelle des Schusses bzw. in battle.gd.
const SKILLS := {
	"revolver": [["Fächerschuss", "Jeder %s. Schuss teilt sich in drei Kugeln."],
		["Schnellzieher", "In den ersten %s Sekunden jeder Welle feuert Dusty 2x so schnell."]],
	"mg": [["Leuchtspur", "Jede %s. Kugel explodiert und trifft Gegner daneben."],
		["Doppelmagazin", "Nach dem Nachladen sind die ersten 8 Schüsse +%s %% stärker."]],
	"rocket": [["Splitterregen", "Nach jedem Raketentreffer fliegen %s Splitter in die Menge."],
		["Schwerer Treffer", "Raketen werfen große Gegner %s zurück."]],
	"cryo": [["Frostmantel", "Getroffene Gegner sind %s %% langsamer."],
		["Eissplitter", "Gefrorene Gegner zerspringen und treffen %s Nachbarn."]],
	"flamer": [["Brandspur", "Brennende Gegner hinterlassen %s Sekunden lang eine Feuerspur."],
		["Hitzewelle", "Alle %s Sekunden rollt eine Flammenwelle über die ganze Bahn."]],
	"tesla": [["Kettenblitz", "Jeder Blitz springt auf %s weitere Gegner."],
		["Überspannung", "Gegen Bosse +%s %% Blitzschaden."]],
	"shotgun": [["Enterhaken", "Jeder %s. Schuss zieht den vordersten Gegner 2 Felder zurück."],
		["Schrotregen", "Die Breitseite trifft zusätzlich alle Gegner am Rand (%s %% Schaden)."]],
	"sniper": [["Durchschuss", "Jeder Schuss durchschlägt bis zu %s Gegner."],
		["Zielfernrohr", "Gegen Bosse +%s %% kritische Treffer."]],
	"beam": [["Sternenstaub", "Getroffene Gegner nehmen 3 Sekunden lang +%s %% Schaden."],
		["Kometenschweif", "Jeder %s. Atemzug trifft auch die Nachbarreihen."]],
	"drone": [["Notreparatur", "Unter 30 %% Schild repariert Pip %s so schnell."],
		["Ersatzteile", "Jeder %s. besiegte Gegner lässt ein Schildstück fallen (+2 %% Schild)."]],
	"cannon": [["Panzerplatte", "Die Mauer nimmt %s %% weniger Schaden."],
		["Doppelwumms", "Jeder %s. Schuss stößt zweimal zurück."]],
	"gravity": [["Mini-Loch", "Getroffene Gegner werden stärker zusammengezogen (+%s %%)."],
		["Zeitdehnung", "Gegner im Schwerkraftfeld sind %s %% langsamer."]],
	"petal": [["Goldstaub", "Wo ein Blatt zerplatzt, bleibt 2 Sekunden Goldstaub liegen: Gegner darin sind %s %% langsamer."],
		["Doppelblüte", "Blätter treffen Gegner im Goldstaub doppelt: +%s %% Schaden."]],
	"code": [["Hack", "Jeder %s. Treffer hackt den Gegner: Er läuft 2 Sekunden lang rückwärts."],
		["Copy & Paste", "Jeder %s. Schuss wird kopiert und trifft zusätzlich den nächsten Gegner."]],
	"chain": [["Festgezurrt", "Jeder 3. Hieb wickelt die Kette um den Gegner: Er steht %s Sekunden still."],
		["Schwungmasse", "Jeder weitere Hieb auf denselben Gegner +%s %% Schaden (höchstens fünfmal)."]],
	"crossbow": [["Scharfe Kanten", "Mit jedem Sprung wird der Splitter schärfer: +%s %% Schaden je Sprung."],
		["Zwillingsstern", "Jeder %s. Schuss sind zwei Splitter auf einmal."]],
	"pistol": [["Agentenuhr", "Beim Nachladen schießt die Uhr einen Betäubungspfeil: Der vorderste Gegner steht %s still."],
		["Schwachstelle", "Gegner im Fadenkreuz verlieren %s %% ihrer Panzerung, für alle Helden."]],
	"bark": [["Kläffer", "Jedes Bellen kommt %s %% schneller als das davor, bis Bello Luft holt."],
		["Wachhund", "Gegner nah an der Mauer schrecken vom Bellen %s zurück. Bosse bleiben stehen."]],
}


func _breath_is_painted() -> bool:
	return str(FxSprite.info("fuenkchen_geschoss").get("darstellung", "")) == "bogen"


## Fünkchens Atem. Gemalt (Schusseffekte_fuenkchen_v3): Drachenatem vom Maul bis unten vorn an den Gegner (so bleibt
## sein Körper frei), beim Aufprall legen sich Flammenbögen um ihn (Projectile.play_impact). Sonst der alte Strahl.
func _breath_fx(from: Vector3, target: Enemy) -> void:
	if not FxSprite.has("fuenkchen_geschoss"):
		return
	var fi := FxSprite.info("fuenkchen_geschoss")
	if not _breath_is_painted():
		var far := from + (target.aim_point() - from).normalized() * maxf(8.0, from.distance_to(target.aim_point()) + 4.0)
		FxSprite.beam(battle, "fuenkchen_geschoss", from, far, 0.25, 0.6, 0.7)
		return
	var tp := target.global_position
	var flat := Vector3(tp.x - from.x, 0.0, tp.z - from.z).normalized()
	FxSprite.span(battle, "fuenkchen_geschoss", from, tp + Vector3(0, 0.15, 0) - flat * target.radius() * 1.6,
		{"width": float(fi.get("feste_hoehe_m", 1.0)) / FxSprite.SCALE})
	# Flammenbögen, sobald der Atem aufprallt (zweites Bild des Atems)
	var eid := target.get_instance_id()
	get_tree().create_timer(0.08, false).timeout.connect(func() -> void:
		var e := instance_from_id(eid) as Enemy
		if battle and e and is_instance_valid(e) and e.alive:
			Projectile.play_impact(battle, "fuenkchen", e.aim_point(), e.aim_point() - from, e))


## Wirkung beim Einschlag: nach der Flugzeit des Geschosses, nur wenn der Gegner noch lebt
func _after_flight(target: Enemy, from: Vector3, speed: float, fn: Callable) -> void:
	var eid := target.get_instance_id()
	get_tree().create_timer(from.distance_to(target.aim_point()) / speed, false).timeout.connect(func() -> void:
		var e := instance_from_id(eid) as Enemy
		if battle and e and e.alive:
			fn.call(e))


## Nur für Tests (--faehigkeiten=N): alle Kampfkarten der Champions gleich auf Stufe N; note() zählt, wie oft
## jede Fähigkeit gewirkt hat (Ausgabe am Ende des Tests)
static var test_skills := 0
## Nur für Tests (--spezial=N): Spezialfähigkeit aller Champions gleich auf Stufe N
static var test_special := 0
## Nur für Tests (--super=N): Superfähigkeit aller Champions gleich auf Stufe N
static var test_ult := 0
static var skill_count := {}


static func note(name: String) -> void:
	if test_skills > 0:
		skill_count[name] = int(skill_count.get(name, 0)) + 1


func skill(n: int) -> int:
	return int(mods.get("skill%d" % n, 0))


## Schwerer Treffer (Brocken): Rückstoß in Feldern je Stufe
const HEAVY_PUSH := [1.0, 1.5, 2.0]
## Zähler für Doppelmagazin (Iska) und Zeit bis zur nächsten Hitzewelle (Fritzi)
var _fresh_shots := 0
var _heat_t := 0.0


## Grundwert der Kampfkarte auf Kampfstufe lvl (★1–3) als Zahl
static func _skill_base(fam: String, n: int, lvl: int) -> float:
	lvl = clampi(lvl, 1, 3)
	match [fam, n]:
		["revolver", 1]: return 5 - lvl           # jeder 4./3./2. Schuss
		["revolver", 2]: return 3 + 2 * lvl       # 5/7/9 Sekunden
		["mg", 1]: return 12 - 2 * lvl            # jede 10./8./6. Kugel
		["mg", 2]: return 20 + 10 * lvl           # +30/40/50 %
		["rocket", 1]: return 2 + lvl             # 3/4/5 Splitter
		["rocket", 2]: return HEAVY_PUSH[lvl - 1] # 1/1,5/2 Felder
		["cryo", 1]: return 25 + 5 * lvl          # 30/35/40 % langsamer
		["cryo", 2]: return 1 + lvl               # 2/3/4 Nachbarn
		["flamer", 1]: return 2 + lvl             # 3/4/5 Sekunden
		["flamer", 2]: return 12 - 2 * lvl        # alle 10/8/6 Sekunden
		["tesla", 1]: return 2 + lvl              # 3/4/5 weitere Gegner (Grundkette 2 + Stufe)
		["tesla", 2]: return 20 + 20 * lvl        # +40/60/80 %
		["shotgun", 1]: return 7 - lvl            # jeder 6./5./4. Schuss
		["shotgun", 2]: return 35 + 15 * lvl      # 50/65/80 %
		["sniper", 1]: return 1 + lvl             # 2/3/4 Gegner
		["sniper", 2]: return 15 + 10 * lvl       # +25/35/45 %
		["beam", 1]: return 15 + 5 * lvl          # +20/25/30 % Schaden (als Premium-Held angehoben, bisher +15/20/25 %)
		["beam", 2]: return 5 - lvl               # jeder 4./3./2. Atemzug (bisher jeder 5./4./3.)
		["drone", 1]: return 1.5 + 0.5 * lvl      # doppelt / zweieinhalbmal / dreimal so schnell
		["drone", 2]: return 9 - lvl              # jeder 8./7./6. besiegte Gegner
		["cannon", 1]: return 5 + 5 * lvl         # 10/15/20 % weniger Schaden
		["cannon", 2]: return 5 - lvl             # jeder 4./3./2. Schuss
		["gravity", 1]: return 25 * lvl           # Sog +25/50/75 %
		["gravity", 2]: return 15 + 5 * lvl       # 20/25/30 % langsamer
		["petal", 1]: return 20 + 5 * lvl         # 25/30/35 % langsamer
		["petal", 2]: return 35 + 15 * lvl        # +50/65/80 % Schaden
		["code", 1]: return 7 - lvl               # jeder 6./5./4. Treffer
		["code", 2]: return 6 - lvl               # jeder 5./4./3. Schuss
		["chain", 1]: return 1.0 + 0.5 * lvl      # 1,5/2/2,5 Sekunden still
		["chain", 2]: return 5 + 5 * lvl          # +10/15/20 % je Hieb, bis +50/75/100 %
		["crossbow", 1]: return 5 + 5 * lvl       # +10/15/20 % je Sprung
		["crossbow", 2]: return 6 - lvl           # jeder 5./4./3. Schuss
		["pistol", 1]: return 0.5 + 0.5 * lvl     # 1/1,5/2 Sekunden still
		["pistol", 2]: return 25 + 25 * lvl       # 50/75/100 % der Panzerung
		["bark", 1]: return 6 + 2 * lvl           # jedes Bellen 8/10/12 % schneller als das davor
		["bark", 2]: return 0.3 + 0.2 * lvl       # 0,5/0,7/0,9 Felder zurück
	return 0.0


## Obergrenzen, damit hohe Fähigkeitsstufen nichts sprengen (Verlangsamung, Mauerschaden, Panzerung)
const SKILL_CAP := {"cryo1": 60.0, "cannon1": 35.0, "gravity2": 50.0, "pistol2": 100.0, "petal1": 60.0, "bark1": 20.0, "bark2": 1.5}


## Wert der Kampfkarte als Zahl: Kampfstufe lvl (★1–3) und Stärke der Fähigkeitsstufe aus dem Heldenmenü (mult).
## Karten bis Stufe 5 („jeder 4. Schuss“, Anzahl) behalten ihre Zahl; dort wird die ausgelöste Wirkung stärker.
static func skill_num(fam: String, n: int, lvl: int, mult := 1.0) -> float:
	var v := _skill_base(fam, n, lvl)
	if n in MetaData.SKILL_MAX5.get(fam, []):
		return v
	return minf(v * mult, float(SKILL_CAP.get("%s%d" % [fam, n], INF)))


## Zahl wie auf der Karte: ganze Zahlen ohne Komma, sonst eine Stelle (7,1)
static func num_text(v: float) -> String:
	if absf(v - roundf(v)) < 0.05:
		return str(int(roundf(v)))
	return L.dec("%.1f" % v)


## Wert der Fähigkeit wie er auf der Karte steht (Text für die Vorlage in SKILLS)
static func skill_value(fam: String, n: int, lvl: int, mult := 1.0) -> String:
	var v := skill_num(fam, n, lvl, mult)
	match [fam, n]:
		["rocket", 2], ["bark", 2]: return L.t("1 Feld") if absf(v - 1.0) < 0.05 else num_text(v) + L.t(" Felder")
		["drone", 1]:
			var words := {"2": "doppelt", "2,5": "zweieinhalbmal", "3": "dreimal"}
			var word := num_text(v)
			return L.t(words[word]) if words.has(word) else L.f("%s-mal", [word])
		["pistol", 1]: return L.t("1 Sekunde") if absf(v - 1.0) < 0.05 else num_text(v) + L.t(" Sekunden")
	return num_text(v)


## Text der Kampfkarte n dieses Champions: Teile davor, Wert, danach (für das Fähigkeiten-Fenster)
static func skill_parts(fam: String, n: int, lvl: int, mult := 1.0) -> Array:
	var t := L.t(SKILLS[fam][n - 1][1])
	var i := t.find("%s")
	return [t.left(i).replace("%%", "%"), skill_value(fam, n, lvl, mult), t.substr(i + 2).replace("%%", "%")]


## Stärke der Fähigkeitsstufe aus dem Heldenmenü: Kampfkarte n (1, 2) bzw. Superfähigkeit (MetaData.skill_mult)
func sm(n: int) -> float:
	return float(battle.hero_skills.get(id, {}).get("skill%d" % n, 1.0)) if battle else 1.0


func um() -> float:
	return float(battle.hero_skills.get(id, {}).get("ult", 1.0)) if battle else 1.0


## Wert der eigenen Kampfkarte n im Kampf
func sval(n: int) -> float:
	return skill_num(family(), n, skill(n), sm(n))

var magazine: Array[String] = []
var reloading := false
var reload_left := 0.0
var reload_total := 1.0
var waiting_for_ammo := false

var _shot_cd := 0.3
var _shot_n := 0

## Betäubt, eingefroren oder gebremst (Boss-Fähigkeiten und Monster, Monster-Baukasten 16.12.2026).
## Betäubt: schießt und lädt nicht nach. Gebremst: weniger Schüsse pro Sekunde, Nachladen dauert länger;
## Fähigkeiten und Super laden normal weiter. Betäubung höchstens STUN_MAX, danach kurz unempfindlich.
const STUN_MAX := 3.0
const STUN_IMMUNE := 1.5
var _stun_t := 0.0
var _stun_immune := 0.0
var _slow := 0.0
var _slow_t := 0.0
var _stun_fx: Node3D
var _ice_fx: Node3D
var _slow_fx: MeshInstance3D
var _slow_col := Color()


## Betäuben (frozen = im Eisblock). false, wenn der Held gerade unempfindlich ist.
func stun(duration: float, frozen := false) -> bool:
	if _stun_immune > 0.0 or _stun_t > 0.0:
		return false
	_stun_t = minf(duration, STUN_MAX)
	if frozen:
		if not is_instance_valid(_ice_fx):
			_ice_fx = Node3D.new()
			var m := Fx.glow_mat(Color(0.62, 0.9, 1.0), 0.45)
			m.render_priority = Fx.OVER_WALL
			var block := Fx.box(Vector3(0.95, 1.75, 0.8), m)
			block.position.y = 0.88
			_ice_fx.add_child(block)
			var em := Fx.glow_mat(Color(0.9, 0.98, 1.0), 0.8)
			em.render_priority = Fx.OVER_WALL + 1
			var top := Fx.box(Vector3(0.97, 0.05, 0.82), em)
			top.position.y = 1.76
			_ice_fx.add_child(top)
			add_child(_ice_fx)
		_ice_fx.visible = true
		Fx.burst(battle, global_position + Vector3(0, 1.2, 0), Color(0.75, 0.95, 1.0), 14, 3.0, 0.08, 0.5)
	else:
		if not is_instance_valid(_stun_fx):
			_stun_fx = Node3D.new()
			var ring := Fx.torus(0.26, 0.32, Fx.shared_glow(AgentFx.DOZE))
			_stun_fx.add_child(ring)
			for k in 3:
				var star := Fx.sphere(0.06, Fx.shared_glow(Color(1.0, 0.95, 0.6)), 6, 3)
				star.position = Vector3(cos(k * TAU / 3.0), 0.02, sin(k * TAU / 3.0)) * 0.29
				_stun_fx.add_child(star)
			_stun_fx.position.y = 1.78
			add_child(_stun_fx)
		_stun_fx.visible = true
	return true


func is_stunned() -> bool:
	return _stun_t > 0.0


## Bremsen: amount = Anteil weniger Schüsse pro Sekunde (0.3 = 30 %), Farbe des Rings am Boden
func slow(amount: float, duration: float, col := Color(0.55, 0.85, 1.0)) -> void:
	_slow = maxf(_slow if _slow_t > 0.0 else 0.0, clampf(amount, 0.0, 0.8))
	_slow_t = maxf(_slow_t, duration)
	_slow_col = col
	if not is_instance_valid(_slow_fx):
		_slow_fx = Fx.torus(0.42, 0.5, Fx.glow_mat(col, 0.85))
		_slow_fx.scale = Vector3(1.0, 0.25, 1.0)
		_slow_fx.position.y = 0.05
		add_child(_slow_fx)
	(_slow_fx.material_override as StandardMaterial3D).albedo_color = Color(col.r, col.g, col.b, 0.85)
	_slow_fx.visible = true


func is_slowed() -> bool:
	return _slow_t > 0.0


## Fluch (Monster-Baukasten): eine Weile weniger Schaden; violetter Ring am Boden, von oben rieseln Schatten
var _curse := 0.0
var _curse_t := 0.0
var _curse_fx: MeshInstance3D
var _curse_tick := 0.0


func curse(amount: float, duration: float) -> void:
	_curse = maxf(_curse if _curse_t > 0.0 else 0.0, clampf(amount, 0.0, 0.8))
	_curse_t = maxf(_curse_t, duration)
	if not is_instance_valid(_curse_fx):
		_curse_fx = Fx.torus(0.5, 0.58, Fx.glow_mat(Enemy.CURSE_COL, 0.85))
		_curse_fx.scale = Vector3(1.0, 0.25, 1.0)
		_curse_fx.position.y = 0.07
		add_child(_curse_fx)
	_curse_fx.visible = true
	_curse_tick = 0.0


func is_cursed() -> bool:
	return _curse_t > 0.0


func _update_curse(delta: float) -> void:
	_curse_t -= delta
	if is_instance_valid(_curse_fx):
		_curse_fx.visible = _curse_t > 0.0
		_curse_fx.rotation.y -= delta * 2.0
	if _curse_t <= 0.0:
		_curse = 0.0
		return
	_curse_tick -= delta
	if _curse_tick <= 0.0:
		_curse_tick = 0.6
		MonsterFx.sparkle(battle, global_position + Vector3(0, 2.0, 0), Enemy.CURSE_COL, 5, 0.35, -1.2)


## Tempo der Schüsse und des Nachladens (1 = normal)
func _pace() -> float:
	return 1.0 - _slow if _slow_t > 0.0 else 1.0


## true, solange der Held betäubt ist (dann schießt er nicht)
func _update_debuffs(delta: float) -> bool:
	_stun_immune = maxf(0.0, _stun_immune - delta)
	if _curse_t > 0.0:
		_update_curse(delta)
	if _slow_t > 0.0:
		_slow_t -= delta
		if is_instance_valid(_slow_fx):
			_slow_fx.rotation.y += delta * 1.5
			_slow_fx.visible = _slow_t > 0.0
	if _stun_t <= 0.0:
		return false
	_stun_t -= delta
	if is_instance_valid(_stun_fx):
		_stun_fx.rotation.y += delta * 4.0
	if _stun_t <= 0.0:
		_stun_immune = STUN_IMMUNE
		for f in [_stun_fx, _ice_fx]:
			if is_instance_valid(f) and (f as Node3D).visible:
				(f as Node3D).visible = false
				if f == _ice_fx:
					Fx.burst(battle, global_position + Vector3(0, 1.2, 0), Color(0.8, 0.97, 1.0), 16, 4.0, 0.07, 0.45)
		return false
	return true
var _t := 0.0
var _recoil := 0.0
var _body: Node3D
var _weapon: Node3D
var _weapon_base := Vector3.ZERO
var _muzzle: Node3D
var _muzzle_flash: MeshInstance3D
var _flash_t := 0.0
var _pipe_mat: StandardMaterial3D
var _pipe: MeshInstance3D
var _pipe_glow := 0.0
var _target_x := 0.0

# --- Superfähigkeit ------------------------------------------------------------
## Je Waffenfamilie: Name, Beschreibung (für die Karte), Dauer in Sekunden (0 = sofort).
const ULTS := {
	"revolver": ["Kugelhagel", "Dreifach schnell, jeder Schuss fächert auf 2 weitere Gegner. Kein Nachladen.", 6.0],
	"mg": ["Dauerfeuer", "Dreifach schnelles Feuer mit hellen Kugeln, ohne Nachladen.", 7.0],
	"rocket": ["Raketensalve", "Feuert sofort einen Schwarm Raketen auf die Gegner.", 0.0],
	"tesla": ["Gewittersturm", "Ein Blitz trifft alle Gegner auf dem Feld.", 0.0],
	"cryo": ["Eiszeit", "Friert alle Gegner fast ganz ein und macht Frostschaden.", 0.0],
	"shotgun": ["Breitseite", "Drei mächtige Schrotsalven, die alle Gegner vorne treffen.", 0.0],
	"sniper": ["Kopfgeldjagd", "Durchschlagende Volltreffer auf die stärksten Gegner.", 0.0],
	"flamer": ["Feuerwalze", "Flammen erfassen alle Gegner in Reichweite und setzen sie in Brand.", 6.0],
	"beam": ["Sternenschweif", "Jeder Atemzug trifft drei Reihen auf einmal.", 8.0],   # als Premium-Held 8 statt 6 Sekunden
	"drone": ["Geschützturm", "Repariert die Mauer und stellt einen Turm auf, der mitschießt.", 8.0],
	"cannon": ["Dampfwalze", "Schleudert alle Gegner vor der Mauer weit zurück.", 0.0],
	"gravity": ["Schwarzes Loch", "Zieht alle Gegner zu einem Punkt und bremst sie stark.", 0.0],
	"petal": ["Blütensturm", "Ein Wirbel aus Blütenblättern fegt über das Feld, trifft alle Gegner und bremst sie.", 0.0],
	"code": ["Systemabsturz", "Grüner Code-Regen fällt über das ganze Feld: alle Gegner nehmen Schaden und laufen 40 % langsamer.", 0.0],
	"chain": ["Vollgas", "Die Kette glüht: dreifach schnelle Hiebe, jeder Getroffene fliegt zurück.", 6.0],
	"crossbow": ["Prachtstück", "Ihr größter Splitter fliegt in die Gegner, zerspringt und schickt 8 Splitter los, die dreimal weiterspringen.", 0.0],
	"pistol": ["Zugriff", "Ein Laser aus seiner Uhr fährt dreimal quer über die ganze Brücke. Jeder Durchgang trifft alle Gegner wie ein Volltreffer und setzt das Fadenkreuz.", 0.0],
	"bark": ["Ausraster", "6 Sekunden lang hüpft Bello aufgeregt herum und kläfft etwa viermal so schnell.", 6.0],
}
const ULT_CD := 30.0
const ULT_MAX := 3

var _ult_cd := 0.0
var _ult_t := 0.0
var _ult_ring: MeshInstance3D
var _ult_mat: StandardMaterial3D


func ult_level() -> int:
	return int(mods["ult"])


func ult_ready() -> bool:
	return ult_level() > 0 and _ult_cd <= 0.0 and _ult_t <= 0.0


## Tempelfluch (Boss): die Superfähigkeit lädt erst nach dieser Zeit wieder; eine laufende bleibt
func lock_ult(duration: float) -> void:
	if _ult_t <= 0.0 and ult_level() > 0:
		_ult_cd = maxf(_ult_cd, duration)


func ult_active() -> bool:
	return _ult_t > 0.0


## Ladestand der Superfähigkeit 0..1 für den Ring unter dem Champion (Mockup „Kampf“); 0 ohne Superfähigkeit,
## 1 wenn bereit oder gerade aktiv
func ult_charge() -> float:
	var lvl := ult_level()
	if lvl <= 0:
		return 0.0
	if _ult_t > 0.0:
		return 1.0
	return clampf(1.0 - _ult_cd / maxf(1.0, ult_cooldown()), 0.0, 1.0)


## Ladezeit der Superfähigkeit: je Stufe 4 Sekunden kürzer; bei Premium-Helden lädt sie 20 % schneller
## (Vorsprung der Bezahl-Helden, Mockup „Heldenaufstellung“)
const PREMIUM_ULT_RATE := 0.8


func ult_cooldown() -> float:
	return (ULT_CD - 4.0 * (ult_level() - 1)) * (PREMIUM_ULT_RATE if MetaData.is_premium(id) else 1.0)


## Superfähigkeit auslösen (Antippen des Helden). Gibt false zurück, wenn sie nicht bereit ist.
func activate_ult() -> bool:
	if not ult_ready() or battle == null or not battle.running:
		return false
	if family() in ["crossbow", "pistol"] and battle.pick_target() == null:
		return false   # Prachtstück und Zugriff brauchen ein Ziel; ohne Gegner bleiben sie geladen
	var lvl := ult_level()
	# Fähigkeitsstufe aus dem Heldenmenü: +6 % Schaden und Dauer je Stufe
	var power := (1.0 + 0.5 * (lvl - 1)) * um()
	_ult_cd = ult_cooldown()
	var dur: float = ULTS[family()][2]
	if dur > 0.0:
		_ult_t = (dur + 1.0 * (lvl - 1)) * um()
	var from := _muzzle.global_position
	var dmg := damage() * power
	match family():
		"rocket":
			var targets := battle.spread_targets(5 + 2 * lvl, battle.pick_target())
			for e in targets:
				battle.fire_rocket(from, e, dmg * 1.6, true, "fire", float(data["splash"]) * 1.2)
		"tesla":
			for e in battle.enemies.duplicate():
				if is_instance_valid(e) and e.alive:
					battle.fire_chain(from, e, dmg * 2.5, true, "normal", 0, Color(0.85, 0.6, 1.0))
		"cryo":
			for e in battle.enemies.duplicate():
				if is_instance_valid(e) and e.alive:
					e.apply_slow(0.9, 3.0 + lvl)
					battle.apply_hit(e, dmg * 1.5, false, "ice")
			Fx.flash(battle, Vector3(0, 1, -8), Color(0.6, 0.95, 1.0), 9.0, 0.6)
		"shotgun":
			for k in 3:
				get_tree().create_timer(0.35 * k, false).timeout.connect(func() -> void:
					if battle == null:
						return
					for e in battle.enemies.duplicate():
						if is_instance_valid(e) and e.alive and e.position.z > -12.0 * battle.z_scale:
							battle.fire_bullet(_muzzle.global_position, e, dmg * 1.4, false, "normal", 0, 34.0, 0.8)
						elif skill(2) > 0 and is_instance_valid(e) and e.alive and absf(e.position.x) > 1.1:
							note("Schrotregen")
							# Schrotregen: auch die Gegner am Rand weiter hinten
							battle.fire_bullet(_muzzle.global_position, e, dmg * 1.4 * sval(2) / 100.0, false, "normal", 0, 34.0, 0.8))
		"drone":
			battle.repair_fence(0.1 + 0.05 * (lvl - 1), 0.0)
			_show_turret(true)
		"cannon":
			for e in battle.enemies.duplicate():
				if is_instance_valid(e) and e.alive and e.position.z > -14.0 * battle.z_scale:
					battle.apply_hit(e, dmg * 2.0, false, "normal")
					e.knockback((4.0 + lvl) * battle.z_scale)
			Fx.flash(battle, Vector3(0, 1, -4), Color(1.0, 0.7, 0.3), 8.0, 0.5)
		"gravity":
			var t := battle.pick_target()
			var c := t.global_position if t else Vector3(0, 0, -8.0 * battle.z_scale)
			battle.gravity_well(c, 5.0 + lvl, dmg * 2.0, true, "normal", 0.85, 0.7, 3.0 + lvl)
		"petal":
			# Blütensturm: 6 Sekunden (je Stufe +1), alle Gegner nehmen in Abständen Schaden und sind danach 2 s 30 % langsamer
			battle.petal_storm(dmg * 0.35, 6.0 + 1.0 * (lvl - 1), 0.3, 2.0)
		"code":
			# Systemabsturz: 5 Sekunden (je Stufe +1) Code-Regen, alle Gegner nehmen in Abständen Schaden und sind 40 % langsamer
			battle.code_rain(dmg * 0.5, 5.0 + 1.0 * (lvl - 1), 0.4)
		"chain":
			pass   # Vollgas läuft über die Dauer: dreifach schnelle Hiebe (siehe _process), Rückstoß in _whip
		"crossbow":
			_prachtstueck(from, dmg, lvl)
		"pistol":
			_zugriff(dmg, lvl)
		"bark":
			pass   # Ausraster läuft über die Dauer: viermal so schnelles Bellen (siehe _process), Hüpfen in _bark_anim
		"sniper":
			var strong: Array = battle.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.alive)
			strong.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.hp > b.hp)
			for k in mini(4 + lvl, strong.size()):
				# Nur die Kennung merken: der Gegner kann bis zum Schuss schon besiegt sein
				var eid: int = (strong[k] as Enemy).get_instance_id()
				get_tree().create_timer(0.18 * k, false).timeout.connect(func() -> void:
					var e := instance_from_id(eid) as Enemy
					if battle and e and e.alive:
						battle.fire_bullet(_muzzle.global_position, e, dmg * 4.0, true, "normal", 3, 70.0, 1.6))
	battle.add_shake(0.35)
	Fx.flash(battle, global_position + Vector3(0, 1.4, 0), Color(1.0, 0.85, 0.3), 2.5, 0.35)
	var sfx := get_node_or_null("/root/Sfx")
	if sfx:
		sfx.play("whoosh", 0.0, 2.0)
	return true


## Pips Geschützturm (Superfähigkeit): steht neben ihm, solange sie läuft
var _turret: Node3D


func _show_turret(on: bool) -> void:
	if on and _turret == null:
		_turret = Node3D.new()
		var base := Fx.cylinder(0.3, 0.38, 0.35, Fx.mat(Color(0.85, 0.82, 0.75), 0.2, 0.5, 0.4), 10)
		base.position.y = 0.18
		_turret.add_child(base)
		var head := Fx.box(Vector3(0.4, 0.3, 0.45), Fx.mat(Color(0.2, 0.7, 0.75), 0.2, 0.4, 0.4))
		head.position.y = 0.5
		_turret.add_child(head)
		var gun := Fx.cylinder(0.06, 0.06, 0.5, Fx.mat(Color(0.3, 0.32, 0.36), 0.0, 0.8, 0.3), 8)
		gun.rotation.x = PI * 0.5
		gun.position = Vector3(0, 0.5, -0.4)
		_turret.add_child(gun)
		var eye := Fx.box(Vector3(0.24, 0.06, 0.02), Fx.mat(Color(0.3, 1.0, 1.0), 3.0))
		eye.position = Vector3(0, 0.55, -0.23)
		_turret.add_child(eye)
		battle.add_child(_turret)
		_turret.global_position = global_position + Vector3(1.4, 0, -0.6)
		Fx.flash(battle, _turret.global_position + Vector3(0, 0.5, 0), Color(0.3, 1.0, 1.0), 1.5, 0.35)
	elif not on and _turret:
		_turret.queue_free()
		_turret = null


func _exit_tree() -> void:
	if is_instance_valid(_turret):
		_turret.queue_free()


func _update_ult(delta: float) -> void:
	# Störung (Monster-Baukasten): solange ein Störer lebt, lädt die Super langsamer
	_ult_cd = maxf(0.0, _ult_cd - delta * (1.0 + battle.ult_rate_bonus) * battle.jam_factor())
	_ult_t = maxf(0.0, _ult_t - delta)
	if _turret and _ult_t <= 0.0:
		_show_turret(false)
	# Bereitschaft zeigt der Ladering der Kampfanzeige (BattleHud._charge_ring, wie im Mockup); der frühere
	# Leuchtring in der Szene war größer als die Champions und überdeckte die Nachbarn
	if _ult_ring == null or not SHOW_3D_ULT_RING:
		if _ult_ring:
			_ult_ring.visible = false
		return
	var ready := ult_ready()
	_ult_ring.visible = ready or ult_active()
	if _ult_ring.visible:
		var pulse := 1.0 + 0.12 * sin(_t * 6.0)
		_ult_ring.scale = Vector3(pulse, 1.0, pulse) * (1.25 if ult_active() else 1.0)
		_ult_mat.emission_energy_multiplier = 2.5 + (2.0 if ult_active() else sin(_t * 6.0))


const SHOW_3D_ULT_RING := false


func _build_ult_ring() -> void:
	_ult_mat = Fx.mat(Color(1.0, 0.8, 0.25), 3.0)
	_ult_ring = Fx.torus(0.78, 0.9, _ult_mat)
	_ult_ring.position.y = 0.26
	_ult_ring.visible = false
	add_child(_ult_ring)


## Darstellungsgröße der Helden.
const VIS_SCALE := 2.0
## Helden schräg zur Kamera drehen (aus: sie schauen beim Schießen zu den Gegnern)
const FACE_CAMERA := false


## Ton beim Schuss je Waffenfamilie.
const SHOT_SOUND := {"revolver": "shot", "mg": "shot_light", "rocket": "launch", "tesla": "shot_tesla",
	"cryo": "frost", "shotgun": "shot_heavy", "sniper": "shot_heavy", "flamer": "flame",
	"beam": "shot_beam", "drone": "shot_light", "cannon": "shot_heavy", "gravity": "shot_gravity",
	"petal": "shot_petal", "code": "zap", "chain": "shot_chain", "crossbow": "shot_light", "pistol": "shot_light", "bark": "bark"}


func setup(id_: String, battle_: Battle) -> void:
	id = id_
	battle = battle_
	data = GameData.HEROES[id]
	scale = Vector3.ONE * VIS_SCALE * _field_scale()
	_build_visual()
	_build_ult_ring()
	magazine.clear()
	for i in mag_size():
		magazine.append("normal")


# --- Werte (Grundwert plus Karten) -----------------------------------------

func damage() -> float:
	var meta: float = battle.hero_damage.get(id, 1.0) if battle else 1.0
	var team: float = 1.0 + (battle.team_aura if battle else 0.0)
	var join := 1.0 + (GameData.REINFORCE_DAMAGE if reinforced else 0.0)
	var cursed := 1.0 - (_curse if _curse_t > 0.0 else 0.0)
	return float(data["damage"]) * (1.0 + 0.2 * mods["damage"]) * meta * team * join * cursed


func interval() -> float:
	# Energiekern entladen: doppelt so schnell feuern
	var boost := 2.0 if battle and battle.overdrive_left > 0.0 else 1.0
	# Schnellzieher (Dusty): am Anfang jeder Welle doppelt so schnell
	if skill(2) > 0 and family() == "revolver" and battle and battle.wave_age < sval(2):
		boost *= 2.0
	return float(data["interval"]) / (1.0 + 0.15 * mods["rate"]) / boost


func reload_time() -> float:
	var extra: float = battle.bonus_reload if battle else 0.0
	return float(data["reload"]) / (1.0 + 0.25 * mods["reload"] + extra)


func mag_size() -> int:
	var team: int = battle.team_mag if battle else 0
	return int(round(float(data["mag"]) * (1.0 + 0.5 * mods["mag"]))) + team


func ammo_cost() -> int:
	return int(ceil(float(data["cost"]) * (1.0 + 0.5 * mods["mag"])))


## Meisterfähigkeit (CardRules „meister“): Waffenfähigkeit auf Stufe 3
func meister(mod: String) -> bool:
	return CardRules.has("meister") and int(mods[mod]) >= CardRules.MEISTER_LEVEL


## Stufe der Spezialfähigkeit, als Meisterfähigkeit zwei Stufen mehr
func sp() -> int:
	return int(mods["special"]) + (2 if meister("special") else 0)


func sym(id_: String) -> bool:
	return battle != null and battle.symbioses.has(id_)


func crit_chance() -> float:
	var extra: float = battle.bonus_crit if battle else 0.0
	return 0.05 + 0.1 * mods["crit"] + extra


func family() -> String:
	return data["family"]


## Höhe über dem Boden für die Magazinanzeige.
func top_height() -> float:
	return 2.0 * VIS_SCALE * _field_scale()


func _field_scale() -> float:
	return Battle.BACKDROP_HERO_SCALE if battle and battle.field != "" else 1.0


## Für Porträts: Munitionsleitung ausblenden.
func hide_pipe() -> void:
	if _pipe:
		_pipe.visible = false


func slide_to(x: float) -> void:
	_target_x = x


# --- Ablauf ----------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	position.x = move_toward(position.x, _target_x, delta * 6.0)
	_animate(delta)
	if battle == null or not battle.running:
		return
	_update_ult(delta)
	if _update_debuffs(delta):
		return
	if is_instance_valid(_laser):
		return   # Zugriff: solange der Laser läuft, führt er den Arm; Mister Smoking schießt nicht
	if skill(2) > 0 and family() == "flamer":
		_heat_t += delta
		if _heat_t >= sval(2):
			_heat_t = 0.0
			note("Hitzewelle")
			battle.heat_wave(damage() * 0.3 * sm(2))
	if ult_active():
		_shot_cd -= delta
		var t2 := battle.pick_target()
		if t2:
			_aim_at(t2.global_position, delta)
			if _shot_cd <= 0.0:
				_fire(t2)
				_shot_cd = interval() / (RAGE_RATE if family() == "bark" else 3.0)
		return
	if reloading:
		reload_left -= delta * (8.0 if battle.overdrive_left > 0.0 else 1.0) * _pace()
		if reload_left <= 0.0:
			reloading = false
		return
	if magazine.is_empty():
		_try_reload()
		return
	_shot_cd -= delta * _pace()
	var target := _pick_target()
	if target == null:
		return
	_aim_at(target.global_position, delta)
	if _shot_cd <= 0.0:
		_fire(target)
		_shot_cd = interval() * _yap_factor()


## Ziel dieses Helden: der markierte, sonst der vorderste Gegner. Symbiose „Auftragsziel“: Lynx nimmt zuerst Gegner im Fadenkreuz.
func _pick_target() -> Enemy:
	var focus := battle.focus_target()   # Zielmarkierung des Spielers geht allem vor
	if focus:
		return focus
	if family() == "sniper" and sym("auftragsziel"):
		var marked := battle.front_in_cross()
		if marked:
			return marked
	if family() == "sniper" and sym("spuernase"):
		var sniffed := battle.sniffed_target()   # Spürnase: Lynx nimmt den Gegner, den Bello gewittert hat
		if sniffed:
			return sniffed
	return battle.pick_target()


func _try_reload() -> void:
	var cost := ammo_cost()
	var balls := battle.ammo.take(cost)
	if balls.is_empty():
		waiting_for_ammo = true
		return
	waiting_for_ammo = false
	var shots := mag_size()
	magazine.clear()
	for i in shots:
		var idx := mini(int(floor(float(i) * balls.size() / shots)), balls.size() - 1)
		magazine.append(balls[idx])
	reloading = true
	_fresh_shots = 8
	reload_total = reload_time()
	reload_left = reload_total
	# Meisterfähigkeit „Blitzladen“
	if meister("reload") and randf() < 0.3:
		reload_left = 0.05
	_pipe_glow = 1.0
	if family() == "pistol" and skill(1) > 0:
		_stun_dart()
	_yaps = 0   # Bello hat Luft geholt: Kläffer beginnt von vorn


func _fire(target: Enemy) -> void:
	# Während einer Daueraktion (Superfähigkeit) wird keine Munition verbraucht
	var ammo_type := "normal"
	if not ult_active() and not magazine.is_empty():
		# Meisterfähigkeit „Sparmagazin“: manchmal bleibt der Schuss im Magazin
		ammo_type = magazine.front() if meister("mag") and randf() < 0.25 else magazine.pop_front()
	_shot_n += 1
	var cc := crit_chance()
	if skill(2) > 0 and family() == "sniper" and target.is_boss():
		cc += sval(2) / 100.0   # Zielfernrohr
	if target.in_cross():
		cc += battle.cross_crit()   # Fadenkreuz von Mister Smoking: das ganze Team trifft hier öfter voll
	var crit := randf() < cc
	if crit and skill(2) > 0 and family() == "sniper" and target.is_boss():
		note("Zielfernrohr")
	if family() == "sniper" and sym("auftragsziel") and target.in_cross():
		crit = true   # Auftragsziel: auf Gegner im Fadenkreuz landet Lynx immer einen Volltreffer
		note("Auftragsziel")
	var crit_mult := _crit_mult(target)
	var dmg := damage() * (crit_mult if crit else 1.0)
	# Meisterfähigkeit „Wuchttreffer“: jeder 4. Schuss dreifach
	if meister("damage") and _shot_n % 4 == 0:
		dmg *= 3.0
	if _fresh_shots > 0:
		_fresh_shots -= 1
		if skill(2) > 0 and family() == "mg":
			note("Doppelmagazin")
			dmg *= 1.0 + sval(2) / 100.0   # Doppelmagazin
	if skill(2) > 0 and family() == "tesla" and target.is_boss():
		note("Überspannung")
		dmg *= 1.0 + sval(2) / 100.0   # Überspannung
	if skill(2) > 0 and family() == "revolver" and battle.wave_age < sval(2):
		note("Schnellzieher")
	if family() == "mg" and sym("wachdienst") and target.is_barked():
		note("Wachdienst")
		dmg *= 1.0 + WATCH_BONUS   # Wachdienst: Iskas Kugeln treffen angebellte Gegner stärker
	if family() == "sniper" and sym("spuernase") and target.is_sniffed():
		note("Spürnase")
		dmg *= 2.0   # Spürnase: der Schuss auf den gewitterten Gegner trifft doppelt
		target.unsniff()
	var from := _muzzle.global_position
	Sfx.play(SHOT_SOUND.get(family(), "shot"))
	var style := str(FX_STYLE.get(family(), ""))
	battle.shot_style = style
	_muzzle_fx(style, from, target)
	match family():
		"revolver":
			battle.fire_bullet(from, target, dmg, crit, ammo_type, 0, 30.0, 1.0)
			_ricochet(from, target, dmg, ammo_type, 30.0, style)
			if sym("huetehund"):
				_herd_shot(from, dmg, ammo_type)
			if skill(1) > 0 and _shot_n % int(sval(1)) == 0:
				note("Fächerschuss")
				for other in battle.spread_targets(2, target):   # Fächerschuss
					battle.fire_bullet(from, other, dmg * 0.7 * sm(1), false, ammo_type, 0, 30.0, 0.9)
					_ricochet(from, other, dmg * 0.7 * sm(1), ammo_type, 30.0, style)
			if magazine.is_empty() or ult_active():
				var extra := 2 + 2 * sp()
				for other in battle.spread_targets(extra, target):
					battle.fire_bullet(from, other, dmg * 0.8, false, ammo_type, 0, 28.0, 0.9)
					_ricochet(from, other, dmg * 0.8, ammo_type, 28.0, style)
		"mg":
			if ult_active():
				battle.fire_bullet(from, target, dmg, crit, "normal", sp() + 1 + (1 if sym("durchschlagsalve") else 0), 42.0, 1.1)
			else:
				battle.fire_bullet(from, target, dmg, crit, ammo_type, sp() + (1 if sym("durchschlagsalve") else 0), 34.0, 0.75)
			if skill(1) > 0 and _shot_n % int(sval(1)) == 0:
				_after_flight(target, from, 34.0, func(e: Enemy) -> void:   # Leuchtspur
					note("Leuchtspur")
					battle.explode(e.global_position, 1.0, dmg * sm(1), false, ammo_type))
		"rocket":
			var radius: float = float(data["splash"]) * (1.0 + 0.25 * sp())
			battle.fire_rocket(from, target, dmg, crit, ammo_type, radius)
			if skill(1) > 0 or skill(2) > 0:
				var n_split := int(sval(1)) if skill(1) > 0 else 0
				var heavy := sval(2) if skill(2) > 0 else 0.0
				var eid_r := target.get_instance_id()
				var hit_at := target.global_position
				get_tree().create_timer(from.distance_to(target.aim_point()) / Battle.ROCKET_SPEED, false).timeout.connect(func() -> void:
					if battle == null:
						return
					var e := instance_from_id(eid_r) as Enemy
					var alive_e := e != null and is_instance_valid(e) and e.alive
					if n_split > 0:   # Splitterregen: auch wenn die Rakete ihr Ziel schon besiegt hat
						note("Splitterregen")
						battle.splinters(e.global_position if alive_e else hit_at, n_split, dmg * 0.3 * sm(1), ammo_type)
					if heavy > 0.0 and alive_e and (e.is_boss() or e.data["tier"] == "stark"):
						note("Schwerer Treffer")
						e.knockback(heavy * battle.z_scale))   # Schwerer Treffer
			if sym("schwerkraftbombe"):
				var eid3 := target.get_instance_id()
				get_tree().create_timer(from.distance_to(target.aim_point()) / Battle.ROCKET_SPEED, false).timeout.connect(func() -> void:
					var e := instance_from_id(eid3) as Enemy
					if battle and e and e.alive:
						battle.gravity_well(e.global_position, radius * 1.2, 0.0, false, "normal", 0.5, 0.35, 1.0))
		"tesla":
			var t_ammo := "ice" if sym("frostblitz") and ammo_type == "normal" else ammo_type
			var jumps := int(data["chain"]) + sp() + skill(1)   # Kettenblitz: +1/2/3 Sprünge
			if sym("funkensprung"):
				jumps += 1   # Symbiose mit Jaspa: der Blitz erreicht 1 Gegner mehr
			if skill(1) > 0:
				note("Kettenblitz")
			battle.fire_chain(from, target, dmg, crit, t_ammo, jumps, Color(0, 0, 0, 0), 1.3 if sym("kettenexplosion") else 0.0,
				sm(1) if skill(1) > 0 else 1.0, 0.15 if sym("kurzschluss") else 0.0)   # Kurzschluss: +15 % Schaden, 2 s
			if sym("donnerwetter"):
				_thunder(target, dmg, t_ammo)
		"cryo":
			# Frost-Strahl: immer Eismunition, springt mit der Spezialkarte auf Nachbarn über
			var c_jumps := sp()
			if sym("eisblume") and battle.in_gold_dust(target):
				c_jumps += 1   # Eisblume (mit Lilli): im Goldstaub springt der Frost auf 1 Gegner mehr
			battle.fire_chain(from, target, dmg, crit, "ice", c_jumps, Color(0.55, 0.95, 1.0))
			if skill(1) > 0:
				note("Frostmantel")
				target.apply_slow(sval(1) / 100.0 + 0.45, 2.5)   # Frostmantel: stärker und länger
		"shotgun":
			var pellets := int(data["pellets"]) + sp()
			if sym("brandschrot") and ammo_type == "normal":
				ammo_type = "fire"
			# Ankerkette (mit dem Biker): festgehaltene Gegner trifft das Schrot mit 50 % mehr Schaden
			var anchor := sym("ankerkette")
			battle.fire_bullet(from, target, dmg * (1.5 if anchor and target.is_held() else 1.0), crit, ammo_type, 0, 32.0, 0.7)
			if skill(1) > 0 and _shot_n % int(sval(1)) == 0:
				note("Enterhaken")
				battle.hook_front(2.0 * sm(1) * battle.z_scale)   # Enterhaken
			for other in battle.spread_targets(pellets - 1, target):
				battle.fire_bullet(from, other, dmg * (1.5 if anchor and other.is_held() else 1.0), false, ammo_type, 0, 30.0, 0.7)
		"sniper":
			var extra_pierce := int(sval(1)) if skill(1) > 0 else 0   # Durchschuss
			if extra_pierce > 0:
				note("Durchschuss")
			battle.fire_bullet(from, target, dmg, crit, ammo_type, int(data["pierce"]) + sp() + (1 if sym("durchschlagsalve") else 0) + extra_pierce, 60.0, 1.3,
				sm(1) if extra_pierce > 0 else 1.0)
		"flamer":
			var cone: float = float(data["cone"]) * (1.0 + 0.2 * sp()) * (2.2 if ult_active() else 1.0)
			battle.flame(from, target, dmg, crit, ammo_type, cone)
			if skill(1) > 0:
				note("Brandspur")
				battle.fire_patch(target.global_position, 0.9, dmg * 0.25, sval(1))   # Brandspur
		"beam":
			# Sternenatem: durchschlägt die ganze Reihe; mit der Superfähigkeit drei Reihen
			var pierce := int(data["pierce"]) + sp()
			if sym("sternenfeuer") and ammo_type == "normal":
				ammo_type = "fire"
			_breath_fx(from, target)
			battle.fire_bullet(from, target, dmg, crit, ammo_type, pierce, 60.0, 1.3)
			if skill(1) > 0:
				note("Sternenstaub")
				target.mark_vulnerable(sval(1) / 100.0, 3.0)
			var comet := skill(2) > 0 and _shot_n % int(sval(2)) == 0
			if comet:
				note("Kometenschweif")
			if ult_active() or comet:
				for other in battle.spread_targets(2, target):
					if _breath_is_painted():
						_breath_fx(from, other)
					battle.fire_bullet(from, other, dmg * (sm(2) if comet and not ult_active() else 1.0), false, ammo_type, pierce, 60.0, 1.3)
		"drone":
			battle.fire_bullet(from, target, dmg, crit, ammo_type, 0, 34.0, 0.8)
			if sym("bipbop"):
				_bipbop_n += 1
				if _bipbop_n % 5 == 0:
					# Bip-Bop-Update (mit Nerd): jeder 5. Schraubentreffer hackt den Gegner, er läuft 1,5 s rückwärts
					var eid_h := target.get_instance_id()
					get_tree().create_timer(from.distance_to(target.aim_point()) / 34.0, false).timeout.connect(func() -> void:
						var e := instance_from_id(eid_h) as Enemy
						if battle and e and is_instance_valid(e) and e.alive:
							note("Bip-Bop-Update")
							e.hack(1.5))
			var fix := float(data["repair"]) * (1.0 + 0.5 * sp())
			if skill(1) > 0 and battle.fence_hp < battle.fence_max * 0.3:
				fix *= sval(1)   # Notreparatur: doppelt / zweieinhalbmal / dreimal
				note("Notreparatur")
			battle.repair_fence(fix, 0.0)
			_repair_n += 1
			if _repair_n % 4 == 0:
				battle.fence_heal_fx("pip_reparatur", [global_position.x])
			if ult_active() and _turret:
				for other in battle.spread_targets(2, target):
					battle.fire_bullet(_turret.global_position + Vector3(0, 0.6, 0), other, dmg * 1.2, false, "normal", 0, 34.0, 0.8)
		"cannon":
			# Wuchtgeschoss: stößt den getroffenen Gegner zurück (beim Auftreffen)
			battle.fire_bullet(from, target, dmg, crit, ammo_type, 0, 30.0, 1.4)
			var push: float = float(data["push"]) * (1.0 + 0.25 * sp()) * battle.z_scale
			if sym("reparaturwucht"):
				battle.repair_fence(float(GameData.HEROES["pip"]["repair"]) * 0.6, 0.0)
			var eid := target.get_instance_id()
			var travel := from.distance_to(target.aim_point()) / 30.0
			var twice := skill(2) > 0 and _shot_n % int(sval(2)) == 0
			var bande := sym("brummbande")
			get_tree().create_timer(travel, false).timeout.connect(func() -> void:
				var e := instance_from_id(eid) as Enemy
				if e and e.alive:
					if bande and battle:
						# Brumm-Brumm-Bande (mit dem Biker): der Nachbar bekommt halben Schaden und halben Stoß
						var excl: Array[Enemy] = [e]
						var nb := battle._nearest_enemy(e.global_position, 2.0 + e.radius(), excl)
						if nb:
							battle.apply_hit(nb, dmg * 0.5, false, ammo_type)
							if is_instance_valid(nb) and nb.alive:
								nb.knockback(push * 0.5)
					e.knockback(push)
					if twice:
						note("Doppelwumms")
						e.knockback(push * sm(2))   # Doppelwumms
						if battle:
							Fx.flash(battle, e.aim_point(), Color(1.0, 0.65, 0.2), 1.2, 0.2))
		"gravity":
			# Schwerkraftfeld am Ziel: zieht die Gegner dort zusammen und bremst sie
			var r: float = float(data["radius"]) * (1.0 + 0.2 * sp())
			var pull := 0.5 * (1.0 + sval(1) / 100.0) if skill(1) > 0 else 0.5   # Mini-Loch
			pull = minf(pull, 0.95)
			var slow := 0.35 + (sval(2) / 100.0 if skill(2) > 0 else 0.0)   # Zeitdehnung
			battle.fire_bullet(from, target, 0.0, false, ammo_type, 0, 32.0, 1.0)
			var eid2 := target.get_instance_id()
			var travel2 := from.distance_to(target.aim_point()) / 32.0
			get_tree().create_timer(travel2, false).timeout.connect(func() -> void:
				var e := instance_from_id(eid2) as Enemy
				if battle and e and e.alive:
					if skill(1) > 0:
						note("Mini-Loch")
					if skill(2) > 0:
						note("Zeitdehnung")
					battle.gravity_well(e.global_position, r, dmg, crit, ammo_type, pull, slow, 1.2 + (0.5 if skill(2) > 0 else 0.0)))
		"petal":
			# Blütenwirbel: drei Blätter je Wurf, jedes sucht sich einen eigenen Gegner (bei weniger Gegnern treffen
			# mehrere denselben). Spezial „Blütenregen“: jeder 4. Wurf hat 2 (3, 4) Blätter mehr.
			var n_petals := int(data["pellets"])
			if sym("feuerlilie") and ammo_type == "normal":
				ammo_type = "fire"   # Feuerlilie (mit Fritzi): die Blätter setzen Gegner in Brand
			if sp() > 0 and _shot_n % 4 == 0:
				n_petals += 1 + sp()
				note("Blütenregen")
			_throw_petals(target, n_petals, dmg, crit, ammo_type)
		"code":
			# Bitstrom: je Schuss eine „1“ und eine „0“, jede durchschlägt einen Gegner.
			# Spezial „Überlauf“: jeder 4. Schuss ist eine große „1“, die beim Treffer in Nullen zerfällt.
			if sp() > 0 and _shot_n % 4 == 0:
				note("Überlauf")
				_shoot_overflow(from, target, dmg, crit, ammo_type)
			else:
				_shoot_bits(from, target, dmg, crit, ammo_type)
			# Copy & Paste: der Schuss wird kopiert und trifft zusätzlich den nächsten Gegner
			if skill(2) > 0 and _shot_n % int(sval(2)) == 0:
				note("Copy & Paste")
				for other in battle.spread_targets(1, target):
					_shoot_bits(from, other, dmg * sm(2), false, ammo_type)
		"chain":
			# Kettenhieb: trifft das Ziel und streift den nächsten Gegner daneben.
			# Spezial „Rundumschlag“: jeder 4. Hieb zieht einen Halbkreis und trifft alle Gegner vor ihm.
			if sp() > 0 and _shot_n % 4 == 0:
				note("Rundumschlag")
				_chain_sweep(dmg, ammo_type)
			else:
				_whip(target, dmg, crit, ammo_type)
		"crossbow":
			# Sternensplitter: trifft das Ziel und springt zum nächsten Gegner weiter (60 % Schaden je Sprung).
			# Spezial „Querschläger“: je Stufe 1 Sprung mehr.
			if sp() > 0:
				note("Querschläger")
			_shoot_star(from, target, dmg, crit, ammo_type)
			# Zwillingsstern: jeder 5. (4., 3.) Schuss sind zwei Splitter, der zweite nimmt den nächsten Gegner
			if skill(2) > 0 and _shot_n % int(sval(2)) == 0:
				note("Zwillingsstern")
				for other in battle.spread_targets(1, target):
					_shoot_star(from + Vector3(0.18, 0.06, 0), other, dmg * sm(2), false, ammo_type)
		"pistol":
			# Doppeltipp: zwei Kugeln kurz nacheinander. Die erste trifft normal (mit der üblichen Chance voll), die
			# zweite ist immer ein Volltreffer und setzt das Fadenkreuz. Fällt das Ziel vorher, nimmt sie den Vordersten.
			_tap(from, target, dmg, crit, ammo_type)
			var plain := dmg / (crit_mult if crit else 1.0)
			var eid_p := target.get_instance_id()
			get_tree().create_timer(float(data.get("tap_gap", 0.14)), false).timeout.connect(func() -> void:
				if battle == null or not battle.running or not is_instance_valid(_muzzle):
					return
				var e := instance_from_id(eid_p) as Enemy
				if e == null or not is_instance_valid(e) or not e.alive:
					e = battle.pick_target()
				if e == null:
					return
				Sfx.play("shot_light")
				_tap(_muzzle.global_position, e, plain * _crit_mult(e), true, ammo_type)
				_recoil = 1.0
				_flash_t = 0.06
				_shot_anim())
		"bark":
			# Bellen: Schallstrahl vom Maul zum Ziel, am Ziel eine Druckwelle, die alle Gegner im Kreis trifft.
			# Ausraster: wild zwischen den drei vordersten Gegnern hin und her.
			var t := target
			if ult_active():
				var front := battle.spread_targets(2, target)
				front.push_front(target)
				t = front[randi() % front.size()]
			else:
				_yaps += 1
			_bark(t, Vector3.INF, dmg, crit, ammo_type, ult_active(), false)
	# Meisterfähigkeit „Doppelschuss“: jeder 3. Schuss trifft zusätzlich einen zweiten Gegner
	if meister("rate") and _shot_n % 3 == 0 and not ult_active():
		for other in battle.spread_targets(1, target):
			if family() == "beam" and _breath_is_painted():
				_breath_fx(from, other)
			if family() == "petal":
				_throw_petals(other, 1, maxf(dmg, damage()) * 0.8, false, ammo_type)
				continue
			if family() == "code":
				_shoot_bits(from, other, maxf(dmg, damage()) * 0.8, false, ammo_type)
				continue
			if family() == "chain":
				_whip(other, maxf(dmg, damage()) * 0.8, false, ammo_type)
				continue
			if family() == "crossbow":
				_shoot_star(from, other, maxf(dmg, damage()) * 0.8, false, ammo_type)
				continue
			if family() == "pistol":
				_tap(from, other, maxf(dmg, damage()) * 0.8, false, ammo_type)
				continue
			if family() == "bark":
				_bark(other, Vector3.INF, maxf(dmg, damage()) * 0.8, false, ammo_type, false, false)
				continue
			battle.fire_bullet(from, other, maxf(dmg, damage()) * 0.8, false, ammo_type, 0, 34.0, 0.8)
	battle.shot_style = ""
	_recoil = 1.0
	_flash_t = 0.0 if FxSprite.has(style + "_muendung") or family() in ["petal", "code", "chain", "crossbow", "bark"] else 0.06
	_shot_anim()


## Lillis Blütenblätter: Sie lösen sich im Wurf (kurz nach Beginn der Wurfbewegung) vor der rechten Hand.
## Bis dahin kann ein Ziel schon besiegt sein, dann nimmt das Blatt den vordersten Gegner.
const PETAL_RELEASE := 0.1


func _throw_petals(main: Enemy, n: int, dmg: float, crit: bool, ammo_type: String) -> void:
	var ids: Array[int] = [main.get_instance_id()]
	for other in battle.spread_targets(n - 1, main):
		ids.append(other.get_instance_id())
	var slow := sval(1) / 100.0 if skill(1) > 0 else 0.0
	if sym("eisblume"):
		slow = maxf(slow, 0.25)   # Eisblume (mit Kalle): der Goldstaub bremst auch ohne das Talent
	var bonus := sval(2) / 100.0 if skill(2) > 0 else 0.0
	get_tree().create_timer(PETAL_RELEASE, false).timeout.connect(func() -> void:
		if battle == null or not is_instance_valid(_muzzle):
			return
		var from := _muzzle.global_position
		for i in ids.size():
			var e := instance_from_id(ids[i]) as Enemy
			if e == null or not is_instance_valid(e) or not e.alive:
				e = battle.pick_target()
			if e == null:
				continue
			var p := PetalShot.new()
			battle.add_child(p)
			p.dust_slow = slow
			p.dust_bonus = bonus
			p.launch(battle, from, e, dmg, crit and i == 0, ammo_type, (i - (ids.size() - 1) * 0.5) * 0.9))


# --- Mister Smoking: Doppeltipp, Fadenkreuz, Agentenuhr, Zugriff -------------

## Betäubungspfeil der Agentenuhr: Stillstand in Sekunden je Stufe
const STUN_T := [1.0, 1.5, 2.0]
## Zeit vom Heben des Arms bis zum Pfeil und Dauer der Armhaltung (wie im Mockup)
const DART_DELAY := 0.45
const DART_POSE := 0.85
var _laser: AgentFx


## Faktor eines Volltreffers: doppelt, als Meisterfähigkeit dreifach. Symbiose „Eiskalt erwischt“ (mit Kalle):
## Mister Smoking trifft verlangsamte Gegner noch einmal so viel stärker.
func _crit_mult(target: Enemy) -> float:
	var m := 3.0 if meister("crit") else 2.0
	if family() == "pistol" and sym("eiskalt") and is_instance_valid(target) and target.is_slowed():
		m += 1.0
	return m


## So lange bleibt sein Fadenkreuz auf einem Gegner
func cross_time() -> float:
	return float(data.get("cross_t", 4.0))


## Ort der Uhr am linken Handgelenk (GLB-Knoten „Watch“): von hier gehen Laser und Betäubungspfeil aus
func watch_point() -> Vector3:
	if _glb_watch and is_instance_valid(_glb_watch):
		return _glb_watch.global_position
	return _muzzle.global_position


## Eine Kugel der Dienstpistole mit Leuchtspur: hell bei normalen Treffern, rot beim Volltreffer
func _tap(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	var p := Projectile.new()
	battle.add_child(p)
	p.tracer = true
	if crit:
		p.tint = AgentFx.SHOT_RED
	elif ammo_type == "normal":
		p.tint = AgentFx.SHOT_PLAIN
	p.on_hit = func(e: Enemy) -> void: _tap_hit(e, dmg, crit)
	p.launch(battle, "bullet", from, target, dmg, crit, ammo_type, 34.0, 1.0)
	# Hülse fliegt weg
	Fx.burst(battle, from, Color("#e6a83d"), 1, 1.8, 0.03, 0.35)


## Wirkung beim Einschlag (vor dem Schaden): Jeder Volltreffer aus seiner Pistole setzt das Fadenkreuz
func _tap_hit(e: Enemy, dmg: float, crit: bool) -> void:
	if battle == null:
		return
	var at := e.aim_point()
	if not crit:
		Fx.flash(battle, at, Color(1.0, 0.91, 0.65), 0.45, 0.12)
		return
	if sp() > 0:
		note("Im Visier")
	e.cross(cross_time(), sp() > 0)
	if sym("eiskalt") and e.is_slowed():
		note("Eiskalt erwischt")
		Fx.flash(battle, at, Color(0.56, 0.85, 1.0), 1.1, 0.2)
		Fx.burst(battle, at, Color(0.75, 0.92, 1.0), 6, 3.2, 0.07, 0.4)
	else:
		Fx.flash(battle, at, AgentFx.RED, 0.8, 0.16)
		Fx.burst(battle, at, AgentFx.RED, 5, 2.6, 0.06, 0.3)
	if sym("rosenkavalier"):
		_rose_petals(e, dmg)


## Symbiose „Rosenkavalier“ (mit Lilli): Der Volltreffer zerplatzt in drei Rosenblätter, die auf die nächsten
## Nachbarn fliegen (höchstens 2,5 Felder weit) und dort 30 % des Treffers machen.
func _rose_petals(e: Enemy, dmg: float) -> void:
	var seen: Array[Enemy] = [e]
	var from := e.aim_point()
	for k in 3:
		var n := battle.nearest_in_fields(e.global_position, 2.5, seen)
		if n == null:
			break
		seen.append(n)
		var p := PetalShot.new()
		battle.add_child(p)
		p.rose = true
		p.launch(battle, from, n, dmg * 0.3, false, "normal", 0.0)
	if seen.size() > 1:
		note("Rosenkavalier")
		Fx.burst(battle, from, PetalShot.ROSE, 6, 2.4, 0.05, 0.3)


## Talent „Agentenuhr“: Beim Nachladen hebt er den Arm mit der Uhr und schießt dem vordersten Gegner einen
## Betäubungspfeil entgegen. Der Gegner steht 1 (1,5 / 2) Sekunden still.
func _stun_dart() -> void:
	var secs := sval(1)
	_watch_pose(DART_POSE)
	get_tree().create_timer(DART_DELAY, false).timeout.connect(func() -> void:
		if battle == null or not battle.running or not is_instance_valid(_muzzle):
			return
		var e := battle.pick_target()
		if e == null:
			return
		var from := watch_point()
		Fx.flash(battle, from, Color(0.85, 1.0, 0.55), 0.5, 0.1)
		Sfx.play("shot_light", 0.1, -5.0)
		var p := Projectile.new()
		battle.add_child(p)
		p.tracer = true
		p.tint = AgentFx.DART
		p.on_hit = func(t: Enemy) -> void:
			note("Agentenuhr")
			t.stun(secs)
			if battle:
				Fx.flash(battle, t.aim_point(), AgentFx.DOZE, 0.7, 0.16)
		p.launch(battle, "bullet", from, e, 0.0, false, "normal", 26.0, 0.8))


## Superfähigkeit „Zugriff“: Laser aus der Uhr, dreimal von links nach rechts quer über die ganze Brücke
## (AgentFx). Jeder Durchgang trifft alle Gegner wie ein Volltreffer und setzt das Fadenkreuz.
func _zugriff(dmg: float, lvl: int) -> void:
	_zugriff_cross = 6.0 + 1.0 * (lvl - 1)
	_laser = AgentFx.new()
	battle.add_child(_laser)
	_laser.start(self, dmg)
	_watch_pose(AgentFx.total_time() + 0.2)


## Fadenkreuz nach dem Laser: 6 Sekunden, je Stufe der Superfähigkeit 1 Sekunde mehr
var _zugriff_cross := 6.0


## Ein Treffer des Lasers (von AgentFx gerufen, sobald der Strahl über den Gegner fährt)
func zugriff_hit(e: Enemy, dmg: float) -> void:
	if battle == null or not is_instance_valid(e) or not e.alive:
		return
	e.cross(_zugriff_cross, true)
	battle.apply_hit(e, dmg * _crit_mult(e), true, "normal")


## Der Laser ist durch: Arm wieder herunter, zurück in den Anschlag
func zugriff_done() -> void:
	_laser = null
	_watch_t = minf(_watch_t, 0.01)


# --- Bello: Bellen, Großes Wuff, Ausraster, Kläffer, Wachhund, Symbiosen ------

## Ausraster: so viel schneller bellt Bello (0,7 s / 4,1 ≈ 0,17 s, wie im Mockup)
const RAGE_RATE := 4.1
## Wachhund: so nah an der Mauer (in Feldern) schrecken Gegner vom Bellen zurück
const WATCH_ZONE := 3.0
## Symbiosen: Dauer der Wirkungen (Sekunden), Bremsen (Schlittenhund), Zusatzschaden an Angebellten (Wachdienst),
## Sog zur Mitte (Hütehund), Witterung (Spürnase), Anteil des überspringenden Blitzes (Donnerwetter)
const BARK_T := 2.5
const SLED_SLOW := 0.3
const WATCH_BONUS := 0.25
const HERD_PULL := 0.6
const SNIFF_T := 4.0
const THUNDER_SHARE := 0.8
## Großes Wuff ab Stufe 3: so viel breiter wird die Druckwelle zur Seite (auf Stufe 3: 2,4 Felder zur Seite × 1,6 ≈ 3,8 Felder)
const BARK_WIDE := 1.6
## Maul im Raum des Kopfknochens (Modell 2,0 hoch, Kopf bei 1,3; Maul 1,30–1,36 und 0,33 vor der Schädelmitte,
## tools/heroes/fliegerhund_premium.py); etwas davor, damit der Strahl vor der Schnauze beginnt
const MOUTH_OFFSET := Vector3(0.0, 0.02, 0.44)
## Bellen seit dem letzten Luftholen (Kläffer)
var _yaps := 0
var _bark_pose: BarkFx.Pose


## Halbmesser des Trefferkreises in Feldern: Grundwert, mit „Großes Wuff“ 20 % je Stufe größer
func bark_radius() -> float:
	return float(data.get("radius", 1.5)) * (1.0 + 0.2 * sp())


## Großes Wuff ab Stufe 3: Die Druckwelle reicht zur Seite bis in die Nachbarbahnen (Kreis wird zum breiten Oval)
func bark_wide() -> float:
	return BARK_WIDE if sp() >= 3 else 1.0


## Kläffer: Jedes Bellen kommt so viel schneller als das davor, bis Bello Luft holt (höchstens doppelt so schnell)
func _yap_factor() -> float:
	if family() != "bark" or skill(1) <= 0 or _yaps <= 0:
		return 1.0
	note("Kläffer")
	return maxf(0.5, pow(1.0 - sval(1) / 100.0, _yaps))


## Farbe des Bellens: Ausraster zackig in Gelb und Rot, sonst die Farbe einer Symbiose (Frost, Feuer, Blitz)
func _bark_kind(rage: bool) -> String:
	if rage:
		return "wut"
	if sym("schlittenhund"):
		return "eis"
	if sym("feueralarm"):
		return "feuer"
	if sym("donnerwetter"):
		return "blitz"
	return "norm"


## Ein Bellen auf ein Ziel oder (at) auf eine feste Stelle; die Wirkung kommt, wenn der Strahl ankommt (bark_burst)
func _bark(target: Enemy, at: Vector3, dmg: float, crit: bool, ammo_type: String, rage: bool, fast: bool) -> void:
	var fx := BarkFx.new()
	battle.add_child(fx)
	fx.dmg = dmg
	fx.crit = crit
	fx.ammo_type = ammo_type
	fx.wide = bark_wide()
	fx.start(self, target, at, bark_radius(), _bark_kind(rage), rage, fast)
	if _bark_pose:
		_bark_pose.kick(rage)


## Symbiose „Beifahrer“ (mit dem Biker): Nach jedem Kettenschlag bellt Bello sofort hinterher, auf dieselbe Stelle,
## ohne Wartezeit und ohne einen Schuss aus dem Magazin
func bark_now(at: Vector3) -> void:
	if battle == null or not battle.running or not is_instance_valid(_muzzle):
		return
	note("Beifahrer")
	Sfx.play("bark", 0.05)
	var crit := randf() < crit_chance()
	_bark(null, at, damage() * (_crit_mult(null) if crit else 1.0), crit, "normal", false, true)


## Beifahrer, von der Kette des Bikers aus gerufen
func _side_bark(at: Vector3) -> void:
	if not sym("beifahrer"):
		return
	var dog := battle.dog()
	if dog:
		dog.bark_now(at)


## Die Druckwelle ist am Ziel (BarkFx): Sie trifft alle Gegner im Kreis. Dazu Wachhund und die Symbiosen.
func bark_burst(fx: BarkFx, center: Vector3) -> void:
	if battle == null or not battle.running:
		return
	var r := fx.radius
	var hits: Array[Enemy] = []
	for e in battle.enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var d := e.global_position - center
		if Vector2(d.x / fx.wide, d.z / battle.z_scale).length() <= r + e.radius() * 0.5:
			hits.append(e)
	if hits.is_empty():
		return
	if sp() > 0:
		note("Großes Wuff")
	var near := Battle.FENCE_Z - WATCH_ZONE * battle.z_scale
	var sniff: Enemy = null
	var herd: Array[Enemy] = []
	for e in hits:
		if sym("huetehund"):
			e.pull_to(center, HERD_PULL)   # Hütehund: die Druckwelle treibt die Gegner zur Mitte zusammen
		battle.apply_hit(e, fx.dmg, fx.crit, fx.ammo_type)
		BarkFx.sparks(battle, e.aim_point(), 9 if not fx.rage else 5, 2.6, 1.0)
		if not is_instance_valid(e) or not e.alive:
			continue
		e.barked(center, r, BARK_T, sym("wachdienst"))
		if skill(2) > 0 and not e.is_boss() and e.position.z > near:
			note("Wachhund")
			e.knockback(sval(2) * battle.z_scale)
		if sym("schlittenhund"):
			note("Schlittenhund")
			e.apply_slow(SLED_SLOW, BARK_T)
		if sym("feueralarm"):
			note("Feueralarm")
			e.apply_burn(fx.dmg * 0.35 * (1.0 + battle.burn_bonus), BARK_T)
		if sym("spuernase") and (sniff == null or e.hp > sniff.hp):
			sniff = e
		herd.append(e)
	if sniff:
		sniff.sniff(SNIFF_T)   # Spürnase: der stärkste Gegner im Kreis ist gewittert, Lynx nimmt ihn sich vor
	if sym("huetehund") and herd.size() >= 2:
		battle.set_herd(herd)
	var main := instance_from_id(fx.main_id) as Enemy if fx.main_id != 0 else null
	if not fx.rage and main != null and is_instance_valid(main) and main.alive:
		FxSprite.play(battle, "bello_einschlag", main.aim_point())


## Symbiose „Hütehund“ (Dusty mit Bello): Dustys nächste Kugel nach dem Zusammentreiben durchschlägt die ganze Gruppe
func _herd_shot(from: Vector3, dmg: float, ammo_type: String) -> void:
	var group := battle.take_herd()
	if group.size() < 2:
		return
	note("Hütehund")
	var c := Vector3.ZERO
	for e in group:
		c += e.aim_point()
	c /= float(group.size())
	# Strahl endet am hintersten Gegner der Gruppe, nicht dahinter (Schüsse enden immer an den Gegnern, 14.12.)
	var last := c
	for e in group:
		if from.distance_to(e.aim_point()) > from.distance_to(last):
			last = e.aim_point()
	BarkFx.beam(battle, from, last, Color("#ffd76a"), 0.06, 0.16)
	var ids: Array[int] = []
	for e in group:
		ids.append(e.get_instance_id())
	get_tree().create_timer(from.distance_to(c) / 30.0, false).timeout.connect(func() -> void:
		if battle == null:
			return
		for eid in ids:
			var e := instance_from_id(eid) as Enemy
			if e != null and is_instance_valid(e) and e.alive:
				battle.apply_hit(e, dmg, false, ammo_type)
				BarkFx.sparks(battle, e.aim_point(), 5, 2.0, 0.8, 0.0, [Color("#ffd76a"), Color("#fff3d6")]))


## Symbiose „Donnerwetter“ (Volta mit Bello): Trifft Voltas Blitz einen angebellten Gegner, springt er auf alle anderen
## Gegner in dessen Bellkreis über
func _thunder(target: Enemy, dmg: float, ammo_type: String) -> void:
	if not is_instance_valid(target) or not target.is_barked():
		return
	var c := target.bark_center
	var others: Array[Enemy] = []
	for e in battle.enemies:
		if e != target and is_instance_valid(e) and e.alive and battle.field_dist(e.global_position, c) <= target.bark_r + e.radius() * 0.5:
			others.append(e)
	if others.is_empty():
		return
	note("Donnerwetter")
	others.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.global_position.distance_squared_to(target.global_position) < b.global_position.distance_squared_to(target.global_position))
	var from := target.aim_point()
	for e in others:
		var at := e.aim_point()
		battle.fire_chain(from, e, dmg * THUNDER_SHARE, false, ammo_type, 0, Color(0.56, 0.42, 1.0))
		from = at


## Bello im Kampf bewegen: beim Ausraster hüpft er (Bewegung „Victory“, doppelt so schnell), sonst läuft „Idle“; beim
## Bellen ruckt er nach vorn (BarkFx.Pose bewegt Kopf und Brust), beim Ausraster wackelt er dazu hin und her
func _bark_anim() -> void:
	if _anim:
		var want := "Victory" if ult_active() else "Idle"
		if _anim.has_animation(want) and _anim.current_animation != want:
			_anim.play(want, 0.12)
		_anim.speed_scale = 2.0 if want == "Victory" else 1.0
	if _bark_pose and _model:
		var k: float = _model.get_meta("model_scale", 0.775)
		_model.position.z = -0.12 * k * _bark_pose.amount()
		# Wackeln beim Ausraster; danach weich in die Ruhelage statt mit einem Sprung
		var wag := sin(_t * 26.0) * 0.07 if ult_active() else 0.0
		_model.rotation.y = lerpf(_model.rotation.y, wag, minf(1.0, get_process_delta_time() * 30.0))


## Bello: Maul als Mündung (am Kopfknochen, folgt jeder Bewegung) und die Bell-Bewegung
func _setup_bark_model() -> void:
	var sk := Models.skeleton(_model)
	if sk == null:
		return
	_bark_pose = BarkFx.Pose.new()
	sk.add_child(_bark_pose)
	if sk.find_bone("Head") >= 0:
		var att := BoneAttachment3D.new()
		att.bone_name = "Head"
		sk.add_child(att)
		var mouth := Node3D.new()
		mouth.name = "Maul"
		att.add_child(mouth)
		mouth.position = MOUTH_OFFSET
		_glb_muzzle = mouth
	if _anim and _anim.has_animation("Victory"):
		_anim.get_animation("Victory").loop_mode = Animation.LOOP_LINEAR


# --- Nerd: Bitstrom ---------------------------------------------------------

## Zähler der Treffer für „Hack“
var _code_hits := 0


## Wirkung jedes Ziffern-Treffers: „Hack“ lässt jeden 6. (5., 4.) getroffenen Gegner rückwärts laufen
func _code_hit(e: Enemy) -> void:
	if skill(1) <= 0 or not is_instance_valid(e) or not e.alive:
		return
	_code_hits += 1
	if _code_hits % int(sval(1)) == 0:
		note("Hack")
		e.hack(2.0 * sm(1))
		if battle:
			CodeShot.pixels(battle, e.aim_point(), 14, 4.0)


## Ein Schuss des Bitstroms: eine „1“ und eine „0“ nebeneinander aus dem Zeichen auf dem Laptopdeckel
func _shoot_bits(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	var side := (target.aim_point() - from).cross(Vector3.UP).normalized() * 0.2
	var n := int(data.get("pellets", 2))
	for i in n:
		var c := CodeShot.new()
		battle.add_child(c)
		c.pierce = int(data.get("pierce", 1))
		c.on_hit = _code_hit
		c.launch(battle, from, target, dmg, crit and i == 0, ammo_type, "1" if i % 2 == 0 else "0", CodeShot.SIZE,
			side * (float(i) - float(n - 1) * 0.5) * 2.0)


## Überlauf: eine große „1“ mit dem Schaden beider Ziffern; beim Treffer platzen 3 (4, 5) Nullen heraus und treffen
## die nächsten Gegner dahinter
func _shoot_overflow(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	var zeros := 2 + mini(sp(), 3) + (1 if sp() > 3 else 0)
	var c := CodeShot.new()
	battle.add_child(c)
	c.pierce = 0
	c.on_hit = func(e: Enemy) -> void:
		_code_hit(e)
		if battle == null:
			return
		var at := e.aim_point()
		for other in battle.spread_targets(zeros, e):
			if other == e and battle.enemies.size() > 1:
				continue
			var z := CodeShot.new()
			battle.add_child(z)
			z.pierce = 0
			z.on_hit = _code_hit
			z.launch(battle, at, other, dmg, false, ammo_type, "0", CodeShot.SIZE * 0.9)
	c.launch(battle, from, target, dmg * float(data.get("pellets", 2)), crit, ammo_type, "1", CodeShot.SIZE * 1.9)


# --- Jaspa: Sternensplitter -------------------------------------------------

## Ein Sternensplitter mit allem, was Jaspa gerade kann: Sprünge (Grundwert, Querschläger, Funkensprung),
## Scharfe Kanten, Polarstern (Frost von Kalle), Sternenwirbel (kreist in Novas Schwerkraftfeld)
func _new_star(dmg: float, crit: bool, ammo_type: String) -> StarShot:
	var s := StarShot.new()
	battle.add_child(s)
	s.dmg = dmg
	s.crit = crit
	s.ammo_type = ammo_type
	s.jumps = int(data.get("jumps", 1)) + sp() + (1 if sym("funkensprung") else 0)
	s.share = float(data.get("jump_share", 0.6))
	s.reach = float(data.get("jump_range", 3.0))
	if skill(1) > 0:
		s.sharp = sval(1) / 100.0
	if sym("polarstern"):
		s.slow = 0.3
		s.slow_t = 2.5
		s.kind = "eis"
	elif sym("funkensprung"):
		s.kind = "blitz"
	s.orbit = sym("sternenwirbel")
	return s


func _shoot_star(from: Vector3, target: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	_new_star(dmg, crit, ammo_type).launch(battle, from, target)


## Prachtstück: Der größte Splitter fliegt im hohen Bogen mitten in die Gegner (zum dritten von vorn), zerspringt,
## trifft alle im Umkreis und schickt 8 Splitter los (je Stufe 2 mehr), die dreimal weiterspringen.
const PRACHT_RADIUS := 1.7
const PRACHT_JUMPS := 3


func _prachtstueck(from: Vector3, dmg: float, lvl: int) -> void:
	var front: Array[Enemy] = []
	for e in battle.enemies:
		if e.ready_as_target():
			front.append(e)
	if front.is_empty():
		return
	front.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.position.z > b.position.z)
	var count := 8 + 2 * (lvl - 1)
	var big := _new_star(dmg, false, "normal")
	big.big = true
	big.size = 2.5
	big.kind = "norm"
	big.on_blast = func(c: Vector3) -> void:
		if battle == null:
			return
		StarShot.blast_fx(battle, c)
		battle.add_shake(0.3)
		Sfx.play("boom", 0.12, -3.0)
		for e in battle.enemies.duplicate():
			if is_instance_valid(e) and e.alive and battle.field_dist(e.global_position, c) <= PRACHT_RADIUS + e.radius():
				battle.apply_hit(e, dmg * 1.5, false, "normal")
		# die Splitter verteilen sich rundum auf die Gegner
		var all: Array[Enemy] = []
		for e in battle.enemies:
			if e.ready_as_target():
				all.append(e)
		if all.is_empty():
			return
		all.sort_custom(func(a: Enemy, b: Enemy) -> bool:
			return atan2(a.position.z - c.z, a.position.x - c.x) < atan2(b.position.z - c.z, b.position.x - c.x))
		for k in count:
			var s := _new_star(dmg, false, "normal")
			s.jumps = PRACHT_JUMPS + (1 if sym("funkensprung") else 0)
			s.jumped = 1
			s.size = 0.85
			s.launch(battle, c + Vector3(0, 0.5, 0), all[(k * all.size() / count) % all.size()], {"arc": 0.9, "dur": 0.3 + 0.03 * k})
	big.launch(battle, from, front[mini(2, front.size() - 1)], {"arc": 2.3, "dur": 0.75})


## Symbiose „Abpraller“ (Dusty mit Jaspa): Jede Kugel prallt einmal zum nächsten Gegner ab (höchstens 3 Felder weit)
## und trifft dort mit halbem Schaden.
func _ricochet(from: Vector3, target: Enemy, dmg: float, ammo_type: String, speed: float, style: String) -> void:
	if not sym("abpraller"):
		return
	var eid := target.get_instance_id()
	var at := target.aim_point()
	get_tree().create_timer(from.distance_to(at) / speed, false).timeout.connect(func() -> void:
		if battle == null:
			return
		# auch wenn die Kugel ihr Ziel gerade besiegt hat, prallt sie von dort weiter
		var e := instance_from_id(eid) as Enemy
		var exclude: Array[Enemy] = []
		if e != null and is_instance_valid(e):
			exclude.append(e)
			if e.alive:
				at = e.aim_point()
		var next := battle.nearest_in_fields(at, float(GameData.HEROES["jaspa"]["jump_range"]), exclude)
		if next == null:
			return
		note("Abpraller")
		battle.shot_style = style
		battle.fire_bullet(at, next, dmg * 0.5, false, ammo_type, 0, speed, 0.8)
		battle.shot_style = "")


# --- Biker: Stahlkette ------------------------------------------------------

## Der Hieb beginnt mit dem Ausholen; die Kette schnellt los, wenn die Faust nach vorn kommt
const WHIP_RELEASE := 0.1
## Anteil des Schadens am zweiten Gegner, den die Kette trifft (voll, seit der Stichprobe vom 30.11.), und Reichweite dafür
const WHIP_GRAZE := 1.0
const WHIP_GRAZE_REACH := 2.4
var _swing_id := 0
var _swing_n := 0
var _whip_n := 0
## Symbiose „Bip-Bop-Update“ (Pip mit Nerd): Zähler der Schraubentreffer
var _bipbop_n := 0


## Schwungmasse: jeder Hieb auf denselben Gegner macht mehr Schaden (bis zum Fünffachen des Zuwachses)
func _swing_bonus(e: Enemy) -> float:
	if skill(2) <= 0:
		return 1.0
	var eid := e.get_instance_id()
	if eid != _swing_id:
		_swing_id = eid
		_swing_n = 0
	var bonus := 1.0 + sval(2) / 100.0 * float(_swing_n)
	if _swing_n > 0:
		note("Schwungmasse")
	_swing_n = mini(_swing_n + 1, 5)
	return bonus


func _whip(main: Enemy, dmg: float, crit: bool, ammo_type: String) -> void:
	var eid := main.get_instance_id()
	var hot := ult_active()
	_whip_n += 1
	var wrap := skill(1) > 0 and _whip_n % 3 == 0
	var hold_t := sval(1) if wrap else 0.0
	# Ankerkette (mit Margot): jeder 4. Hieb hält den Gegner mindestens 1 Sekunde fest
	var anchor := sym("ankerkette") and _whip_n % 4 == 0
	if anchor:
		hold_t = maxf(hold_t, 1.0)
	get_tree().create_timer(WHIP_RELEASE, false).timeout.connect(func() -> void:
		if battle == null or not is_instance_valid(_muzzle):
			return
		var e := instance_from_id(eid) as Enemy
		if e == null or not is_instance_valid(e) or not e.alive:
			e = battle.pick_target()
		if e == null:
			return
		var tid := e.get_instance_id()
		var w := ChainWhip.new()
		battle.add_child(w)
		w.on_hit = func() -> void:
			var t := instance_from_id(tid) as Enemy
			if battle == null or t == null or not is_instance_valid(t) or not t.alive:
				return
			var at := t.global_position
			# erst den Nachbarn suchen (der Getroffene kann gleich besiegt sein)
			var exclude: Array[Enemy] = [t]
			var next := battle._nearest_enemy(at, WHIP_GRAZE_REACH + t.radius(), exclude)
			battle.apply_hit(t, dmg * _swing_bonus(t), crit, ammo_type)
			_side_bark(at)   # Beifahrer: Bello bellt sofort hinterher
			if is_instance_valid(t) and t.alive:
				if hot:
					t.knockback(1.3 * battle.z_scale)   # Vollgas: jeder Getroffene fliegt zurück
				if wrap or anchor:
					note("Festgezurrt" if wrap else "Ankerkette")
					t.hold(hold_t)
			if next:
				battle.apply_hit(next, dmg * WHIP_GRAZE, false, ammo_type)
				Fx.burst(battle, next.aim_point(), Color(1.0, 0.8, 0.35), 5, 3.0, 0.05, 0.25)
				if hot and is_instance_valid(next) and next.alive:
					next.knockback(0.8 * battle.z_scale)
		w.strike(battle, _muzzle, e, hot))


## Rundumschlag: Halbkreis vor dem Biker, trifft alle Gegner in Reichweite (je Stufe weiter)
func _chain_sweep(dmg: float, ammo_type: String) -> void:
	var hot := ult_active()
	var reach := (8.0 + 2.0 * float(mini(sp(), 5))) * battle.z_scale
	get_tree().create_timer(WHIP_RELEASE, false).timeout.connect(func() -> void:
		if battle == null or not is_instance_valid(_muzzle):
			return
		var w := ChainWhip.new()
		battle.add_child(w)
		w.on_hit = func() -> void:
			if battle == null:
				return
			for e in battle.enemies.duplicate():
				if is_instance_valid(e) and e.alive and e.ready_as_target() and e.position.z > Battle.FENCE_Z - reach:
					battle.apply_hit(e, dmg, false, ammo_type)
					Fx.burst(battle, e.aim_point(), Color(0.86, 0.78, 1.0), 4, 2.6, 0.05, 0.25)
					if hot and is_instance_valid(e) and e.alive:
						e.knockback(1.3 * battle.z_scale)
			battle.add_shake(0.12)
			var front := battle.pick_target()
			if front:
				_side_bark(front.global_position)   # Beifahrer: Bello bellt sofort hinterher
		w.sweep(battle, _muzzle, minf(reach, 7.0), rotation.y, hot))


## Bildfolgen je Held (Präfix in game/fx): Mündung, Geschoss, Einschlag
const FX_STYLE := {"revolver": "dusty_jo", "mg": "iska", "rocket": "brocken", "tesla": "volta", "cryo": "kalle",
	"shotgun": "margot", "sniper": "lynx", "flamer": "fritzi", "beam": "fuenkchen", "drone": "pip", "cannon": "rollo",
	"gravity": "nova"}
var _repair_n := 0
var _muzzle_n := 0


## Mündungsfeuer als Bildfolge in Schussrichtung (Brocken: Rauchstoß nach hinten); Iska wechselt drei Varianten
func _muzzle_fx(style: String, from: Vector3, target: Enemy) -> void:
	if style == "":
		return
	var name := style + "_muendung"
	if style == "iska" and not bool(FxSprite.info("iska_muendung").get("v2", false)):
		_muzzle_n += 1
		var v := _muzzle_n % 3
		if v > 0 and FxSprite.has("iska_muendung_variante_%d" % (v + 1)):
			name = "iska_muendung_variante_%d" % (v + 1)
	if not FxSprite.has(name):
		return
	var d := target.aim_point() - from
	var mi := FxSprite.info(name)
	# gemalte Mündung (v2, z. B. Brockens Rakete v2) zeigt nach vorn zum Ziel, ohne 3D-Rückstoß
	var painted := bool(mi.get("v2", false))
	if FxSprite.enabled and Fx3D.has(style) and not painted:
		# räumliche Schüsse: Brocken Rückstoß-Rauch, Fritzi zeichnet ihren Effekt selbst
		if style == "brocken":
			Fx3D.rocket_launch(battle, from, d)
		return
	if style == "brocken" and not painted:
		d = -d
	FxSprite.play(battle, name, from, {"dir": d, "speed": float(mi.get("tempo", 2.4)), "scale": 1.0 if mi.get("v2", false) else 0.8})


func _aim_at(target_pos: Vector3, delta: float) -> void:
	var d := target_pos - global_position
	var yaw := atan2(-d.x, -d.z)
	# Wie im Mockup: Held schräg zur Kamera gedreht (Gesicht und Waffe sichtbar), zum Ziel hin geneigt
	if FACE_CAMERA:
		yaw += PI * 0.78 * (1.0 if d.x >= 0.0 else -1.0)
	rotation.y = lerp_angle(rotation.y, yaw, minf(1.0, delta * 12.0))


func _animate(delta: float) -> void:
	_settle_anim()
	if family() == "bark":
		_bark_anim()
	if _glb_muzzle and is_instance_valid(_glb_muzzle):
		_muzzle.global_position = _glb_muzzle.global_position
	_body.position.y = 0.22 + sin(_t * 2.2) * 0.015
	_recoil = maxf(0.0, _recoil - delta * 9.0)
	var kick := 0.22 if family() == "rocket" else 0.12
	_weapon.position = _weapon_base + Vector3(0, 0, _recoil * kick)
	if reloading:
		var p := 1.0 - reload_left / reload_total
		_weapon.rotation.x = -sin(p * PI) * 0.9
	else:
		_weapon.rotation.x = move_toward(_weapon.rotation.x, 0.0, delta * 6.0)
	_flash_t -= delta
	_muzzle_flash.visible = _flash_t > 0.0
	if _muzzle_flash.visible:
		_muzzle_flash.scale = Vector3.ONE * Fx.vis_rng.randf_range(0.8, 1.3)
	if _pipe_glow > 0.0:
		_pipe_glow = maxf(0.0, _pipe_glow - delta * 1.5)
		_pipe_mat.emission = Color(0.2, 0.8, 1.0) * (0.4 + _pipe_glow * 3.0)


# --- Aussehen --------------------------------------------------------------

func _build_visual() -> void:
	var col: Color = data["color"]
	var skin: Color = data["skin"]
	var dark := Color(0.16, 0.17, 0.22)
	# Geschützsockel der Station
	# (Sockel entfällt: im Mockup stehen die Helden frei vor der Mauer, den Ring zeichnet die Anzeige)
	var base := Fx.cylinder(0.72, 0.82, 0.22, Fx.mat(Color(0.25, 0.27, 0.33), 0.0, 0.7, 0.35), 6)
	base.position.y = 0.11
	base.visible = false
	add_child(base)
	var rim := Fx.cylinder(0.74, 0.74, 0.04, Fx.mat(Color(0.2, 0.85, 1.0), 2.0), 6)
	rim.position.y = 0.23
	rim.visible = false
	add_child(rim)
	# Munitionsleitung zur Kugelbahn
	_pipe_mat = Fx.mat(Color(0.2, 0.8, 1.0), 0.4, 0.3, 0.3)
	var pipe := Fx.cylinder(0.08, 0.08, 6.0, _pipe_mat, 8)
	_pipe = pipe
	pipe.visible = false
	pipe.rotation.x = PI * 0.5
	pipe.position = Vector3(0, 0.08, 3.2)
	add_child(pipe)

	_body = Node3D.new()
	add_child(_body)
	var big := 1.12 if family() == "rocket" else 1.0
	_body.scale = Vector3.ONE * big
	if Models.has_hero(id):
		_build_model()
	else:
		_build_simple_body(col, skin, dark)

	# Waffe
	_weapon = Node3D.new()
	_body.add_child(_weapon)
	_muzzle = Node3D.new()
	_weapon.add_child(_muzzle)
	var metal := Fx.mat(Color(0.3, 0.32, 0.36), 0.0, 0.85, 0.3)
	match family():
		"revolver":
			_weapon_base = Vector3(0.24, 0.92, -0.42)
			var grip := Fx.box(Vector3(0.07, 0.16, 0.08), Fx.mat(Color(0.45, 0.25, 0.1)))
			grip.position = Vector3(0, -0.08, 0.06)
			grip.rotation.x = 0.3
			_weapon.add_child(grip)
			var drum := Fx.cylinder(0.065, 0.065, 0.11, metal, 8)
			drum.rotation.x = PI * 0.5
			_weapon.add_child(drum)
			var barrel := Fx.cylinder(0.03, 0.035, 0.32, metal, 8)
			barrel.rotation.x = PI * 0.5
			barrel.position.z = -0.2
			_weapon.add_child(barrel)
			_muzzle.position = Vector3(0, 0, -0.38)
		"mg":
			_weapon_base = Vector3(0.1, 0.86, -0.4)
			var body := Fx.box(Vector3(0.14, 0.16, 0.62), metal)
			_weapon.add_child(body)
			var mag := Fx.box(Vector3(0.1, 0.18, 0.14), Fx.mat(Color(0.95, 0.75, 0.2)))
			mag.position = Vector3(0, -0.14, -0.05)
			_weapon.add_child(mag)
			var barrel := Fx.cylinder(0.035, 0.04, 0.5, metal, 8)
			barrel.rotation.x = PI * 0.5
			barrel.position.z = -0.52
			_weapon.add_child(barrel)
			_muzzle.position = Vector3(0, 0, -0.8)
		"rocket":
			_weapon_base = Vector3(0.3, 1.15, -0.15)
			var tube := Fx.cylinder(0.13, 0.13, 1.1, Fx.mat(Color(0.3, 0.42, 0.25), 0.0, 0.3, 0.5), 12)
			tube.rotation.x = PI * 0.5
			_weapon.add_child(tube)
			for z in [-0.42, 0.42]:
				var band := Fx.cylinder(0.145, 0.145, 0.08, Fx.mat(Color(0.9, 0.25, 0.15)), 12)
				band.rotation.x = PI * 0.5
				band.position.z = z
				_weapon.add_child(band)
			var sight := Fx.box(Vector3(0.05, 0.1, 0.12), metal)
			sight.position = Vector3(-0.12, 0.08, -0.2)
			_weapon.add_child(sight)
			_muzzle.position = Vector3(0, 0, -0.6)
		"tesla":
			_weapon_base = Vector3(0.18, 0.9, -0.4)
			var body := Fx.box(Vector3(0.12, 0.14, 0.4), metal)
			_weapon.add_child(body)
			var orb := Fx.sphere(0.1, Fx.mat(Color(0.8, 0.5, 1.0), 4.0), 10, 6)
			orb.position.z = -0.28
			_weapon.add_child(orb)
			for k in 2:
				var ring := Fx.torus(0.06, 0.1, Fx.mat(Color(0.75, 0.4, 1.0), 2.0))
				ring.rotation.x = PI * 0.5
				ring.position.z = -0.05 - k * 0.1
				_weapon.add_child(ring)
			_muzzle.position = Vector3(0, 0, -0.36)
	match family():
		"cryo":
			_weapon_base = Vector3(0.18, 0.9, -0.4)
			var body := Fx.cylinder(0.08, 0.1, 0.45, Fx.mat(Color(0.75, 0.85, 0.95), 0.0, 0.6, 0.3), 10)
			body.rotation.x = PI * 0.5
			_weapon.add_child(body)
			var crystal := Fx.sphere(0.1, Fx.mat(Color(0.6, 0.95, 1.0), 3.0), 6, 3)
			crystal.position.z = -0.3
			_weapon.add_child(crystal)
			_muzzle.position = Vector3(0, 0, -0.38)
		"shotgun":
			_weapon_base = Vector3(0.16, 0.88, -0.4)
			for sx in [-0.035, 0.035]:
				var barrel := Fx.cylinder(0.035, 0.035, 0.62, metal, 8)
				barrel.rotation.x = PI * 0.5
				barrel.position = Vector3(sx, 0, -0.2)
				_weapon.add_child(barrel)
			var stock := Fx.box(Vector3(0.1, 0.12, 0.3), Fx.mat(Color(0.45, 0.25, 0.1)))
			stock.position.z = 0.15
			_weapon.add_child(stock)
			_muzzle.position = Vector3(0, 0, -0.52)
		"sniper":
			_weapon_base = Vector3(0.14, 0.92, -0.45)
			var barrel := Fx.cylinder(0.03, 0.035, 1.0, metal, 8)
			barrel.rotation.x = PI * 0.5
			barrel.position.z = -0.35
			_weapon.add_child(barrel)
			var stock := Fx.box(Vector3(0.09, 0.13, 0.4), Fx.mat(Color(0.3, 0.35, 0.25)))
			stock.position.z = 0.12
			_weapon.add_child(stock)
			var scope := Fx.cylinder(0.045, 0.045, 0.3, metal, 8)
			scope.rotation.x = PI * 0.5
			scope.position = Vector3(0, 0.09, -0.05)
			_weapon.add_child(scope)
			_muzzle.position = Vector3(0, 0, -0.86)
		"flamer":
			_weapon_base = Vector3(0.16, 0.86, -0.4)
			var nozzle := Fx.cylinder(0.06, 0.08, 0.55, metal, 10)
			nozzle.rotation.x = PI * 0.5
			nozzle.position.z = -0.12
			_weapon.add_child(nozzle)
			var pilot := Fx.sphere(0.05, Fx.mat(Color(0.4, 0.7, 1.0), 4.0), 6, 3)
			pilot.position = Vector3(0, -0.06, -0.4)
			_weapon.add_child(pilot)
			_muzzle.position = Vector3(0, 0, -0.42)
	match family():
		"beam":
			# Drache: kein Werkzeug, der Atem kommt aus dem Maul
			_weapon_base = Vector3(0, 1.22, -0.3)
			_muzzle.position = Vector3(0, 0, -0.12)
		"drone":
			_weapon_base = Vector3(0.2, 0.9, -0.38)
			var wrench := Fx.box(Vector3(0.06, 0.06, 0.42), metal)
			_weapon.add_child(wrench)
			var jaw := Fx.torus(0.05, 0.1, metal)
			jaw.rotation.x = PI * 0.5
			jaw.position.z = -0.24
			_weapon.add_child(jaw)
			_muzzle.position = Vector3(0, 0, -0.32)
		"cannon":
			_weapon_base = Vector3(0, 1.0, -0.35)
			var barrel := Fx.cylinder(0.1, 0.11, 0.7, metal, 12)
			barrel.rotation.x = PI * 0.5
			barrel.position.z = -0.2
			_weapon.add_child(barrel)
			var ring := Fx.torus(0.09, 0.14, Fx.mat(Color(0.95, 0.55, 0.15)))
			ring.rotation.x = PI * 0.5
			ring.position.z = -0.52
			_weapon.add_child(ring)
			_muzzle.position = Vector3(0, 0, -0.58)
		"petal":
			# Fee: keine Waffe, die Blätter kommen aus der rechten Hand (Mündung des Modells)
			_weapon_base = Vector3(-0.25, 1.05, -0.3)
			_muzzle.position = Vector3(0, 0, -0.1)
		"code":
			# Nerd: die Ziffern kommen aus dem Zeichen auf dem Laptopdeckel (Mündung des Modells)
			_weapon_base = Vector3(0.0, 1.0, -0.4)
			_muzzle.position = Vector3(0, 0, -0.1)
		"chain":
			# Biker: die Kette schnellt aus der rechten Faust (Mündung des Modells)
			_weapon_base = Vector3(-0.3, 0.95, -0.35)
			_muzzle.position = Vector3(0, 0, -0.1)
		"crossbow":
			# Jaspa: der Splitter löst sich vorn an der Armbrust (Mündung des Modells)
			_weapon_base = Vector3(-0.1, 1.0, -0.45)
			_muzzle.position = Vector3(0, 0, -0.1)
		"gravity":
			_weapon_base = Vector3(0.22, 0.9, -0.36)
			var fist := Fx.box(Vector3(0.2, 0.2, 0.24), Fx.mat(Color(0.5, 0.3, 0.85), 0.2, 0.4, 0.4))
			_weapon.add_child(fist)
			var core := Fx.sphere(0.07, Fx.mat(Color(0.3, 1.0, 1.0), 3.5), 8, 4)
			core.position.z = -0.13
			_weapon.add_child(core)
			_muzzle.position = Vector3(0, 0, -0.18)
	if _model:
		_fit_weapon_to_model()
	_weapon.position = _weapon_base
	_muzzle_flash = Fx.sphere(0.11, Fx.glow_mat(Color(1.0, 0.9, 0.5)), 8, 4)
	_muzzle.add_child(_muzzle_flash)
	_muzzle_flash.visible = false


## Einfache Figur aus Grundformen (wenn kein fertiges Modell da ist).
func _build_simple_body(col: Color, skin: Color, dark: Color) -> void:
	for sx in [-0.12, 0.12]:
		var leg := Fx.capsule(0.1, 0.46, Fx.mat(dark))
		leg.position = Vector3(sx, 0.23, 0)
		_body.add_child(leg)
	var torso := Fx.capsule(0.25, 0.72, Fx.mat(col, 0.05, 0.1, 0.55))
	torso.position.y = 0.74
	_body.add_child(torso)
	var belt := Fx.cylinder(0.255, 0.255, 0.07, Fx.mat(Color(0.12, 0.1, 0.08)))
	belt.position.y = 0.55
	_body.add_child(belt)
	var pack := Fx.box(Vector3(0.34, 0.38, 0.16), Fx.mat(Color(0.3, 0.32, 0.38), 0.0, 0.5, 0.4))
	pack.position = Vector3(0, 0.82, 0.24)
	_body.add_child(pack)
	var lamp := Fx.box(Vector3(0.2, 0.05, 0.02), Fx.mat(Color(0.2, 0.9, 1.0), 2.5))
	lamp.position = Vector3(0, 0.92, 0.33)
	_body.add_child(lamp)
	var head := Fx.sphere(0.21, Fx.mat(skin), 14, 8)
	head.position.y = 1.24
	_body.add_child(head)
	for sx in [-1.0, 1.0]:
		var arm := Fx.capsule(0.075, 0.42, Fx.mat(col.darkened(0.15)))
		arm.position = Vector3(0.24 * sx, 0.92, -0.12)
		arm.rotation.x = -1.1
		arm.rotation.z = -0.25 * sx
		_body.add_child(arm)

	match family():
		"revolver":
			var brim := Fx.cylinder(0.4, 0.4, 0.035, Fx.mat(Color(0.45, 0.27, 0.12)), 16)
			brim.position.y = 1.36
			_body.add_child(brim)
			var crown := Fx.cylinder(0.19, 0.22, 0.2, Fx.mat(Color(0.5, 0.3, 0.14)), 12)
			crown.position.y = 1.47
			_body.add_child(crown)
			var scarf := Fx.cylinder(0.2, 0.24, 0.08, Fx.mat(Color(0.85, 0.2, 0.2)))
			scarf.position.y = 1.08
			_body.add_child(scarf)
		"mg":
			var helmet := Fx.sphere(0.235, Fx.mat(Color(0.12, 0.22, 0.45), 0.0, 0.6, 0.3), 14, 8)
			helmet.scale = Vector3(1.0, 0.8, 1.0)
			helmet.position.y = 1.31
			_body.add_child(helmet)
			var visor := Fx.box(Vector3(0.34, 0.07, 0.1), Fx.mat(Color(0.2, 0.9, 1.0), 2.5))
			visor.position = Vector3(0, 1.25, -0.17)
			_body.add_child(visor)
			for sx in [-1.0, 1.0]:
				var pad := Fx.sphere(0.13, Fx.mat(Color(0.12, 0.22, 0.45), 0.0, 0.6, 0.3), 10, 5)
				pad.position = Vector3(0.27 * sx, 1.05, 0)
				_body.add_child(pad)
		"rocket":
			var helmet := Fx.sphere(0.24, Fx.mat(Color(1.0, 0.78, 0.1), 0.05, 0.2, 0.4), 14, 8)
			helmet.scale = Vector3(1.05, 0.75, 1.1)
			helmet.position.y = 1.32
			_body.add_child(helmet)
			var head_lamp := Fx.cylinder(0.06, 0.06, 0.06, Fx.mat(Color(1.0, 1.0, 0.7), 4.0))
			head_lamp.rotation.x = PI * 0.5
			head_lamp.position = Vector3(0, 1.36, -0.24)
			_body.add_child(head_lamp)
			var beard := Fx.sphere(0.14, Fx.mat(Color(0.35, 0.2, 0.1)), 10, 5)
			beard.position = Vector3(0, 1.12, -0.1)
			_body.add_child(beard)
		"tesla":
			var hair := Fx.sphere(0.22, Fx.mat(Color(0.95, 0.95, 1.0), 0.1), 10, 6)
			hair.scale = Vector3(1.2, 0.8, 1.2)
			hair.position.y = 1.36
			_body.add_child(hair)
			for sx in [-0.09, 0.09]:
				var goggle := Fx.cylinder(0.06, 0.06, 0.05, Fx.mat(Color(0.75, 0.4, 1.0), 3.0))
				goggle.rotation.x = PI * 0.5
				goggle.position = Vector3(sx, 1.29, -0.2)
				_body.add_child(goggle)
			var coil := Fx.cylinder(0.05, 0.05, 0.55, Fx.mat(Color(0.5, 0.5, 0.55), 0.0, 0.8, 0.3))
			coil.position = Vector3(0, 1.15, 0.28)
			_body.add_child(coil)
			for k in 3:
				var ring := Fx.torus(0.07, 0.12, Fx.mat(Color(0.75, 0.4, 1.0), 2.5))
				ring.position = Vector3(0, 1.0 + k * 0.13, 0.28)
				_body.add_child(ring)

	match family():
		"cryo":
			var beanie := Fx.sphere(0.23, Fx.mat(Color(0.2, 0.55, 0.85)), 12, 6)
			beanie.scale = Vector3(1.0, 0.7, 1.0)
			beanie.position.y = 1.33
			_body.add_child(beanie)
			var pom := Fx.sphere(0.07, Fx.mat(Color(1, 1, 1)), 8, 4)
			pom.position.y = 1.5
			_body.add_child(pom)
			var tank := Fx.cylinder(0.11, 0.11, 0.4, Fx.mat(Color(0.6, 0.85, 1.0), 1.5), 10)
			tank.position = Vector3(0, 0.85, 0.3)
			_body.add_child(tank)
		"shotgun":
			var cap := Fx.cylinder(0.2, 0.22, 0.14, Fx.mat(Color(0.12, 0.15, 0.3)), 14)
			cap.position.y = 1.4
			_body.add_child(cap)
			var peak := Fx.box(Vector3(0.3, 0.03, 0.16), Fx.mat(Color(0.08, 0.08, 0.1)))
			peak.position = Vector3(0, 1.34, -0.2)
			_body.add_child(peak)
			var badge := Fx.sphere(0.04, Fx.mat(Color(1.0, 0.85, 0.3), 2.0), 6, 3)
			badge.position = Vector3(0, 1.42, -0.2)
			_body.add_child(badge)
			var hair := Fx.sphere(0.2, Fx.mat(Color(0.92, 0.92, 0.95)), 10, 5)
			hair.scale = Vector3(1.1, 0.6, 1.0)
			hair.position = Vector3(0, 1.2, 0.06)
			_body.add_child(hair)
		"sniper":
			var hood := Fx.sphere(0.25, Fx.mat(Color(0.25, 0.35, 0.2)), 12, 6)
			hood.scale = Vector3(1.0, 0.9, 1.05)
			hood.position = Vector3(0, 1.28, 0.03)
			_body.add_child(hood)
			var scope_eye := Fx.cylinder(0.04, 0.04, 0.08, Fx.mat(Color(1.0, 0.25, 0.2), 3.0))
			scope_eye.rotation.x = PI * 0.5
			scope_eye.position = Vector3(0.08, 1.27, -0.22)
			_body.add_child(scope_eye)
		"beam":
			# Drache: Hörner, Flügel, Schwanz an der einfachen Figur
			for sx in [-1.0, 1.0]:
				var horn := Fx.cylinder(0.0, 0.05, 0.2, Fx.mat(Color(0.95, 0.88, 0.7)), 6)
				horn.position = Vector3(0.12 * sx, 1.46, 0.02)
				horn.rotation.z = -0.4 * sx
				_body.add_child(horn)
				var wing := Fx.box(Vector3(0.42, 0.03, 0.3), Fx.mat(Color(0.3, 0.85, 0.85), 0.0, 0.4, 0.4))
				wing.position = Vector3(0.38 * sx, 1.0, 0.22)
				wing.rotation.z = 0.5 * sx
				_body.add_child(wing)
			var tail := Fx.capsule(0.07, 0.55, Fx.mat(Color(0.55, 0.35, 0.85)))
			tail.position = Vector3(0, 0.35, 0.38)
			tail.rotation.x = 1.1
			_body.add_child(tail)
			var star := Fx.sphere(0.06, Fx.mat(Color(1.0, 0.85, 0.3), 2.5), 6, 3)
			star.position = Vector3(0, 1.04, -0.24)
			_body.add_child(star)
		"drone":
			var box_head := Fx.box(Vector3(0.44, 0.36, 0.4), Fx.mat(Color(0.95, 0.9, 0.8)))
			box_head.position.y = 1.26
			_body.add_child(box_head)
			var visor := Fx.box(Vector3(0.36, 0.2, 0.05), Fx.mat(Color(0.08, 0.1, 0.15)))
			visor.position = Vector3(0, 1.26, -0.2)
			_body.add_child(visor)
			for sx in [-0.08, 0.08]:
				var eye := Fx.box(Vector3(0.05, 0.1, 0.02), Fx.mat(Color(0.3, 1.0, 1.0), 3.0))
				eye.position = Vector3(sx, 1.26, -0.23)
				_body.add_child(eye)
			var antenna := Fx.cylinder(0.015, 0.015, 0.2, Fx.mat(Color(0.3, 0.32, 0.36)), 6)
			antenna.position.y = 1.53
			_body.add_child(antenna)
			var tip := Fx.sphere(0.05, Fx.mat(Color(1.0, 0.6, 0.15), 2.0), 6, 3)
			tip.position.y = 1.64
			_body.add_child(tip)
		"cannon":
			# Mini-Panzer: Ketten statt Beine, runde Kuppel als Kopf
			for sx in [-1.0, 1.0]:
				var track := Fx.box(Vector3(0.2, 0.3, 0.8), Fx.mat(Color(0.95, 0.55, 0.15), 0.0, 0.6, 0.4))
				track.position = Vector3(0.28 * sx, 0.15, 0)
				_body.add_child(track)
			var dome := Fx.sphere(0.26, Fx.mat(Color(0.25, 0.3, 0.55)), 14, 8)
			dome.scale = Vector3(1.1, 0.8, 1.1)
			dome.position.y = 1.18
			_body.add_child(dome)
			for sx in [-0.09, 0.09]:
				var eye := Fx.box(Vector3(0.06, 0.1, 0.02), Fx.mat(Color(0.3, 1.0, 1.0), 3.0))
				eye.position = Vector3(sx, 1.2, -0.25)
				_body.add_child(eye)
		"gravity":
			var hair := Fx.sphere(0.28, Fx.mat(Color(0.3, 0.18, 0.12)), 12, 6)
			hair.scale = Vector3(1.15, 0.95, 1.1)
			hair.position = Vector3(0, 1.32, 0.05)
			_body.add_child(hair)
			var band := Fx.torus(0.2, 0.23, Fx.mat(Color(0.2, 0.75, 0.78)))
			band.position.y = 1.4
			_body.add_child(band)
			for sx in [-1.0, 1.0]:
				var pad := Fx.sphere(0.14, Fx.mat(Color(0.5, 0.3, 0.85)), 10, 5)
				pad.position = Vector3(0.27 * sx, 1.05, 0)
				_body.add_child(pad)
		"petal":
			# Fee ohne Modell: Dutt und zwei Flügel an der einfachen Figur
			var bun := Fx.sphere(0.1, Fx.mat(Color(0.8, 0.74, 0.95)), 8, 5)
			bun.position = Vector3(0.12, 1.48, 0.06)
			_body.add_child(bun)
			for sx in [-1.0, 1.0]:
				var wing := Fx.box(Vector3(0.4, 0.5, 0.03), Fx.mat(Color(0.86, 0.82, 0.98), 0.0, 0.2, 0.5))
				wing.position = Vector3(0.34 * sx, 1.0, 0.2)
				wing.rotation.y = 0.5 * sx
				_body.add_child(wing)
		"flamer":
			var helmet := Fx.sphere(0.25, Fx.mat(Color(0.9, 0.15, 0.1), 0.1, 0.3, 0.4), 14, 8)
			helmet.scale = Vector3(1.05, 0.75, 1.15)
			helmet.position.y = 1.33
			_body.add_child(helmet)
			var brim := Fx.cylinder(0.32, 0.32, 0.03, Fx.mat(Color(0.8, 0.12, 0.08)), 14)
			brim.position.y = 1.27
			_body.add_child(brim)
			for sx in [-0.1, 0.1]:
				var tank := Fx.cylinder(0.09, 0.09, 0.5, Fx.mat(Color(0.85, 0.85, 0.2), 0.0, 0.6, 0.3), 10)
				tank.position = Vector3(sx, 0.85, 0.3)
				_body.add_child(tank)


# --- Fertiges 3D-Modell ------------------------------------------------------

## Höhe der Figur in Körper-Einheiten (die einfache Figur ist ebenso groß).
const MODEL_HEIGHT := 1.55
## Zeitpunkt in der Schuss-Animation, an dem der Arm nach vorn zeigt (Zielhaltung).
const AIM_TIME := 0.6

var _model: Node3D
var _anim: AnimationPlayer


func _build_model() -> void:
	_model = Models.make(String(Models.hero_info(id)["file"]), MODEL_HEIGHT * float(Models.hero_info(id).get("size", 1.0)))
	_body.add_child(_model)
	_model.position.y = 0.0
	Models.recolor(_model, "Skin", data["skin"])
	Models.recolor(_model, "Face", Color(0.1, 0.07, 0.12))
	if Models.hero_info(id).has("tint"):
		Models.tint_all(_model, Models.hero_info(id)["tint"])
	_anim = Models.player(_model)
	if Models.is_v2(id):
		_glb_muzzle = _model.find_child("Muzzle", true, false)
		_glb_watch = _model.find_child("Watch", true, false)
	if family() == "bark":
		_setup_bark_model()
	# Lilli schwebt: zwischen den Würfen läuft „Idle“ mit Flügelschlag weiter (statt in der Zielhaltung zu stehen)
	_idle_loop = bool(Models.hero_info(id).get("idle", false)) and _anim != null and _anim.has_animation("Idle")
	if _idle_loop:
		_anim.get_animation("Idle").loop_mode = Animation.LOOP_LINEAR
	_pose_aim()


## Zielhaltung: Schuss-Animation an der Stelle mit ausgestrecktem Arm anhalten.
## Kleine Schussbewegung: ein Stück der Schuss-Animation abspielen, dann zurück in die Zielhaltung.
func _shot_anim() -> void:
	if family() == "bark":
		return   # Bello hat keine Schussbewegung: das Bellen bewegt Kopf und Brust (BarkFx.Pose, _bark_anim)
	if _anim == null or _watch_t > 0.0:
		return   # solange der Arm mit der Uhr vorn ist, bleibt die Haltung stehen (die Pistole ist dabei im Anschlag)
	if _glb_muzzle:
		# Comic-Modell: „Shoot“ beginnt im Anschlag, Rückstoß und zurück (0,4 s)
		_anim.play("Shoot")
		_anim.seek(0.0, true)
		_anim.speed_scale = 1.6
		return
	_anim.play("Shoot_OneHanded")
	_anim.seek(AIM_TIME - 0.12, true)
	_anim.speed_scale = 2.5


var _idle_loop := false
## Mister Smoking: so lange hält er den Arm mit der Uhr nach vorn (Bewegung „Watch“ des Modells)
var _watch_t := 0.0
var _glb_watch: Node3D


## Arm mit der Uhr für so viele Sekunden nach vorn (Laser, Betäubungspfeil); danach zurück in den Anschlag
func _watch_pose(duration: float) -> void:
	if _anim == null or not _anim.has_animation("Watch"):
		return
	_watch_t = maxf(_watch_t, duration)
	if _anim.current_animation != "Watch" or not _anim.is_playing():
		_anim.speed_scale = 1.0
		_anim.play("Watch", 0.12)


func _settle_anim() -> void:
	if _watch_t > 0.0:
		_watch_t -= get_process_delta_time()
		if _watch_t <= 0.0 and _anim:
			# weich zurück: das Ende der Schussbewegung läuft aus und bleibt dann im Anschlag stehen
			_anim.speed_scale = 1.0
			_anim.play("Shoot", 0.15)
			_anim.seek(0.22, true)
		return
	if _idle_loop:
		if _anim.current_animation == "Shoot" and (not _anim.is_playing() or _anim.current_animation_position >= 0.38):
			_anim.speed_scale = 1.0
			_anim.play("Idle", 0.08)
		return
	if _glb_muzzle:
		if _anim and _anim.is_playing() and _anim.current_animation_position >= 0.38:
			_anim.seek(0.0, true)
			_anim.pause()
			_anim.speed_scale = 1.0
		return
	if _anim and _anim.is_playing() and _anim.current_animation_position >= AIM_TIME + 0.12:
		_anim.seek(AIM_TIME, true)
		_anim.pause()
		_anim.speed_scale = 1.0


func _pose_aim() -> void:
	if _anim == null:
		return
	if _idle_loop:
		_anim.speed_scale = 1.0
		_anim.play("Idle")
		return
	if _glb_muzzle:
		_anim.play("Shoot")
		_anim.seek(0.0, true)
		_anim.pause()
		return
	_anim.play("Shoot_OneHanded")
	_anim.seek(AIM_TIME, true)
	_anim.pause()


## Waffe an die Figur anpassen: fertiges Waffenmodell statt der einfachen Form, wo vorhanden.
## Mündung des Comic-Modells (GLB-Knoten „Muzzle“); die einfache Waffe bleibt dann unsichtbar
var _glb_muzzle: Node3D


func _fit_weapon_to_model() -> void:
	if _glb_muzzle:
		for c in _weapon.get_children():
			if c != _muzzle and c is Node3D:
				(c as Node3D).visible = false
		return
	var gun_file: String = Models.hero_info(id)["gun"]
	if gun_file != "":
		var gun := Models.make_gun(gun_file)
		if gun:
			for c in _weapon.get_children():
				if c != _muzzle:
					c.queue_free()
			_weapon.add_child(gun)
			_muzzle.position = Vector3(0, 0.03, -float(gun.get_meta("front")))
