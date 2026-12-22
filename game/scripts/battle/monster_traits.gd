class_name MonsterTraits
## Eigenschaften der Monster je Welt (Monster-Baukasten, docs/MONSTER_BAUKASTEN.md, vom Nutzer im Mockup
## abgestimmt am 16.12.2026). Die Grundwerte (Leben, Tempo, Schaden) bleiben die der Gegnerart; hier steht nur,
## was ein Monster in dieser Welt zusätzlich kann. Gilt im Abenteuer (Modus „level“).
##
## Rollen:   explodierer, traeger, wueterich, schwarm, schuetze, brueter, flitzer, graeber, portal, springer,
##           werfer, heiler, beschuetzer, anfuehrer, ansturm, dieb, koeder, nebel
## Schaden:  nah (normal), fern (Schütze), frost (Helden schießen langsamer), feuer (Mauer brennt),
##           explo (ein großer Treffer), gift (Mauer verliert danach weiter Leben, stapelt sich),
##           blitz (ein Held kurz betäubt), stoerung (Fähigkeiten und Super laden langsamer), fluch (ein Held macht
##           weniger Schaden), samen (Schuss wird zu einem Samen, aus dem ein Monster wächst)
## Leben:    ruestung (dauerhaft weniger Schaden), schale (eigener blauer Balken, bricht einmal),
##           schild (wie Schale, lädt sich wieder auf), selbstheilung, teilung (zerfällt in zwei kleinere),
##           phase (zeitweise nicht angreifbar), schwamm (Explosionen und Feuer halber Schaden),
##           wiederkehr (steht einmal mit halbem Leben wieder auf), flug (schwebt über Bodenflächen)
## Weitere Schlüssel: every (nur jedes n-te), carry/brood/throw/split (welches Monster), swarm_n/swarm_share,
## armor (feste Rüstung statt der Grundrüstung), split_n (wie oft es sich teilt), stun (Dauer bei Blitz),
## body (Leben im Verhältnis, auch für die Teile), split_dmg (Schaden der Teile je Teilung im Verhältnis),
## bait_s (Köder lockt nur so viele Sekunden), hop_every (eigener Sprungtakt des Springers)
## burst: eis (Explodierer zerplatzt zusätzlich in Eissplitter, nur Aussehen)

## Welt (0 = Welt 1) → Gegnerart oder Stärke → Eigenschaften. Die Gegnerart geht vor (Welt 10 hat zwei mittlere).
const WORLD := {
	# Welt 1 · Schleim-Welt: Monster wie bisher, nur der Boss bekommt Fähigkeiten
	0: {},
	# Welt 2 · Zombie-Kolonie
	1: {
		"leicht": {"role": "explodierer", "dmg": "explo", "every": 3},
		"mittel": {"role": "traeger", "carry": "krabbler"},
		"stark": {"role": "wueterich"},
	},
	# Welt 3 · Frostmond
	2: {
		"leicht": {"role": "schwarm"},
		"mittel": {"role": "schuetze", "dmg": "frost", "life": "flug"},
		"stark": {"life": "schale"},
	},
	# Welt 4 · Lava-Kolonie
	3: {
		"leicht": {"role": "explodierer", "dmg": "feuer"},
		"mittel": {"role": "brueter", "dmg": "feuer", "brood": "krabbler"},
		"stark": {"life": "wiederkehr"},
	},
	# Welt 5 · Giftsumpf
	4: {
		"leicht": {"role": "schwarm", "dmg": "gift", "swarm_n": 6, "swarm_share": 0.25},
		"mittel": {"dmg": "gift"},
		"stark": {"role": "brueter", "brood": "schleimling"},
	},
	# Welt 6 · Kristallhöhlen
	5: {
		"leicht": {"role": "explodierer", "dmg": "explo"},
		"mittel": {"role": "beschuetzer", "life": "flug"},
		"stark": {"life": "schale"},
	},
	# Welt 7 · Sternenwüste
	6: {
		"leicht": {"role": "flitzer"},
		"mittel": {"role": "graeber"},
		"stark": {"role": "ansturm"},
	},
	# Welt 8 · Nebelfelder
	7: {
		"leicht": {"life": "phase"},
		"mittel": {"role": "schuetze", "dmg": "fern", "life": "flug"},
		"stark": {"role": "nebel"},
	},
	# Welt 9 · Schattenreich
	8: {
		"leicht": {"role": "schwarm", "life": "phase"},
		"mittel": {"role": "portal"},
		"stark": {"role": "wueterich"},
	},
	# Welt 10 · Herz des Wurmlochs (zwei mittlere Arten: Tentakler fliegt als Flitzer, Zombie ist der Brüter)
	9: {
		"tentakler": {"role": "flitzer", "life": "flug"},
		"zombie": {"role": "brueter", "brood": "tentakler"},
		"stark": {"life": "schild"},
	},
	# Welt 11 · Rankendickicht
	10: {
		"leicht": {"role": "schwarm"},
		"mittel": {"role": "schuetze", "dmg": "samen", "seed": "rankling"},
		"stark": {"life": "schale"},
	},
	# Welt 12 · Blütenwipfel
	11: {
		"leicht": {"role": "schwarm"},
		"mittel": {"role": "heiler"},
		"stark": {"life": "selbstheilung"},
	},
	# Welt 13 · Korallenriff
	12: {
		"leicht": {"role": "explodierer", "dmg": "explo", "life": "schwamm"},
		"mittel": {"dmg": "blitz", "life": "flug"},
		"stark": {"life": "schale"},
	},
	# Welt 14 · Tiefseegraben
	13: {
		"leicht": {"role": "explodierer", "dmg": "explo", "life": "schwamm"},
		"mittel": {"dmg": "blitz", "life": "flug"},
		"stark": {"role": "werfer", "throw": "blubberfisch"},
	},
	# Welt 15 · Rosenkristalle
	14: {
		"leicht": {"role": "explodierer", "dmg": "explo"},
		"mittel": {"role": "beschuetzer", "armor": 0.35},
		"stark": {"life": "teilung", "split": "schleimling"},
	},
	# Welt 16 · Glitzerschlucht
	15: {
		"leicht": {"role": "dieb"},
		"mittel": {"role": "koeder", "life": "flug"},
		"stark": {"armor": 0.5},
	},
	# Welt 17 · Wolkenwirbel
	16: {
		"leicht": {"role": "schwarm", "dmg": "blitz", "stun": 0.6},
		"mittel": {"role": "flitzer", "life": "flug"},
		"stark": {"dmg": "blitz"},
	},
	# Welt 18 · Blitzfront
	17: {
		"leicht": {"role": "explodierer", "dmg": "blitz"},
		"mittel": {"role": "flitzer", "fast": 1.6},
		"stark": {"life": "schild"},
	},
	# Welt 19 · Schrotthalden
	18: {
		"leicht": {"role": "schwarm"},
		"mittel": {"life": "teilung", "split": "krabbler"},
		"stark": {"life": "wiederkehr"},
	},
	# Welt 20 · Robo-Fabrik
	19: {
		"leicht": {"role": "springer"},
		"mittel": {"role": "schuetze", "dmg": "fern", "life": "flug"},
		"stark": {"dmg": "stoerung"},
	},
	# Welt 21 · Himmelsbrücken
	20: {
		"leicht": {"role": "schwarm", "life": "flug"},
		"mittel": {"role": "traeger", "carry": "krabbler", "life": "flug", "drop": true},
		"stark": {"life": "schild"},
	},
	# Welt 22 · Goldene Türme
	21: {
		"leicht": {"role": "anfuehrer"},
		"mittel": {"role": "schuetze", "dmg": "fern"},
		"stark": {"life": "schale"},
	},
	# Welt 23 · Pilzwald
	22: {
		"leicht": {"role": "explodierer", "dmg": "frost"},
		"mittel": {"role": "brueter", "brood": "schleimling", "life": "flug"},
		"stark": {"life": "selbstheilung"},
	},
	# Welt 24 · Sporennebel
	23: {
		"leicht": {"role": "schwarm", "dmg": "gift"},
		"mittel": {"role": "graeber"},
		"stark": {"life": "schwamm"},
	},
	# Welt 25 · Mondruinen (seit 17.12.2026 eigene Monster und Kinderboss, docs/MONSTER_BAUKASTEN.md):
	# Kerzenwicht, Mondmotte, Wasserspeier
	24: {
		"leicht": {"role": "explodierer", "dmg": "feuer"},
		"mittel": {"dmg": "stoerung", "life": "flug"},
		# springt seit 22.12.2026 halb so oft (Labor: ohne Springer gewann „sparsam“ Level 124 in 2 von 3 statt 0 von 3)
		"stark": {"role": "springer", "life": "schale", "hop_every": 4.4},
	},
	# Welt 26 · Geisterhallen
	25: {
		"leicht": {"role": "schwarm", "life": "wiederkehr"},
		"mittel": {"role": "heiler", "dmg": "fluch", "life": "flug"},
		"stark": {"role": "beschuetzer"},
	},
	# Welt 27 · Tempelschlucht (seit 17.12.2026): Goldmünzling, Sphinxkätzchen, Fackelwächter. Goldmünzlinge seit
	# 21.12.2026 wie die Schattenkugeln in Welt 30 schwächer, die Teile schlagen halb so stark zu (Labor: ohne Teilung
	# hielt „sparsam“ in Level 131–134 etwa 2:00 statt 0:40 durch, auch 40 % Rückenwind half nicht)
	26: {
		"leicht": {"role": "flitzer", "life": "teilung", "split_n": 1, "body": 0.6, "split_dmg": 0.5},
		"mittel": {"role": "anfuehrer"},
		"stark": {"dmg": "feuer", "life": "ruestung"},
	},
	# Welt 28 · Goldenes Heiligtum. Schwarm seit 21.12.2026 aus 4 statt 6 Skarabäen (Labor: ohne Schwarm hielt „sparsam“
	# in Level 139 etwa 2:30 statt 1:05 durch)
	27: {
		"leicht": {"role": "schwarm", "swarm_n": 4, "swarm_share": 0.25},
		"mittel": {"role": "schuetze", "dmg": "fluch", "life": "flug"},
		"stark": {"role": "beschuetzer", "life": "schale"},
	},
	# Welt 29 · Trümmerfeld (seit 17.12.2026): Kometling, Trümmerkrabbe, Sternenstaub-Golem
	28: {
		"leicht": {"role": "explodierer", "burst": "eis"},
		"mittel": {"role": "ansturm", "life": "schale"},
		"stark": {"role": "heiler", "life": "schwamm"},
	},
	# Welt 30 · Schlund des Schwarzen Lochs. Schattenkugeln teilen sich nur einmal, sind dafür schwächer (18.12.2026:
	# mit zweimaliger Teilung und vollem Schaden der Teile fiel die Mauer in Level 147–150 schon in Welle 3–4)
	29: {
		"leicht": {"life": "teilung", "split_n": 1, "body": 0.4, "split_dmg": 0.3},
		"mittel": {"role": "portal", "life": "flug"},
		# lockt seit 22.12.2026 nur 4 Sekunden: solange der zähe Sternenpanzer lebte, ließen die Helden alle anderen
		# durch (Labor: ohne Köder gewann „sparsam“ Level 149 in 3 von 3 statt 0 von 3)
		"stark": {"role": "koeder", "life": "schild", "bait_s": 4.0},
	},
	# Welt 31 · Schlangennest
	30: {
		"leicht": {"role": "schwarm", "dmg": "gift"},
		"mittel": {"role": "schuetze", "dmg": "gift", "life": "flug"},
		"stark": {"life": "wiederkehr", "molt": true},
	},
	# Welt 32 · Thron der Zauberin
	31: {
		"leicht": {"role": "explodierer", "dmg": "gift"},
		"mittel": {"role": "beschuetzer"},
		"stark": {"role": "wueterich"},
	},
}

## Feature-Monster (eigene Arten, GameData „feature“ je Welt, seit 20.12.2026). carry/egg leer = das leichte Monster der
## Welt. roller: wird auf dem Weg größer, zäher und stärker; eierleger: legt beim Laufen Eier, aus denen Monster
## schlüpfen; weld: Heiler mit Schweißstrahl zu jedem, den er repariert.
const FEATURE := {
	"schneeball_roller": {"role": "roller"},
	"giftpfeilschuetze": {"role": "schuetze", "dmg": "gift"},
	# heilt halb so stark wie ein normaler Heiler (Labor 20.12.2026: machte Level 92–95 deutlich schwerer)
	"mechaniker_bot": {"role": "heiler", "weld": true, "heal_mult": 0.5},
	"ballonfahrer": {"role": "traeger", "life": "flug", "carry": "", "carry_n": 3, "balloon": true},
	"skarabaeus_koenigin": {"role": "eierleger", "egg": "schleimling", "egg_look": 136},
}

## Boss-Fähigkeiten je Welt: Haupt-Fähigkeit und Wutphase (ab halbem Leben). Name = Anzeige über dem Boss.
const BOSS := {
	0: {"main": ["schleimteilung", "Schleimteilung"], "wut": ["brut", "Brut"]},
	1: {"main": ["stampfer", "Stampfer"], "wut": ["zombiewelle", "Zombiewelle"]},
	2: {"main": ["eisatem", "Eisatem"], "wut": ["schneesturm", "Schneesturm"]},
	3: {"main": ["lavabrocken", "Lavabrocken"], "wut": ["magmapanzer", "Magmapanzer"]},
	4: {"main": ["giftwolke", "Giftwolke"], "wut": ["froschsprung", "Froschsprung"]},
	5: {"main": ["kristallpanzer", "Kristallpanzer"], "wut": ["splitterregen", "Splitterregen"]},
	6: {"main": ["ansturm", "Ansturm"], "wut": ["kriegsruf", "Kriegsruf"]},
	7: {"main": ["nebelschleier", "Nebelschleier"], "wut": ["spukgestalten", "Spukgestalten"]},
	8: {"main": ["schattenklone", "Schattenklone"], "wut": ["dunkelheit", "Dunkelheit"]},
	9: {"main": ["kristallregen", "Kristallregen"], "wut": ["wurmloch", "Wurmloch"]},
	10: {"main": ["wurzelgriff", "Wurzelgriff"], "wut": ["rankenschutz", "Rankenschutz"]},
	11: {"main": ["wurzelgriff", "Wurzelgriff"], "wut": ["wildwuchs", "Wildwuchs"]},
	12: {"main": ["tentakelgriff", "Tentakelgriff"], "wut": ["tintenwolke", "Tintenwolke"]},
	13: {"main": ["tentakelgriff", "Tentakelgriff"], "wut": ["tiefenruf", "Tiefenruf"]},
	14: {"main": ["glitzerspur", "Glitzerspur"], "wut": ["juwelenhaus", "Juwelenhaus"]},
	15: {"main": ["splitterschuss", "Splitterschuss"], "wut": ["edelsteinpanzer", "Edelsteinpanzer"]},
	16: {"main": ["blitzschlag", "Blitzschlag"], "wut": ["wirbelsturm", "Wirbelsturm"]},
	17: {"main": ["donnerladung", "Donnerladung"], "wut": ["gewitterwolke", "Gewitterwolke"]},
	18: {"main": ["notreparatur", "Notreparatur"], "wut": ["schrottregen", "Schrottregen"]},
	19: {"main": ["fliessband", "Fließband"], "wut": ["ueberladung", "Überladung"]},
	20: {"main": ["sturzflug", "Sturzflug"], "wut": ["federsturm", "Federsturm"]},
	21: {"main": ["schlafgesang", "Schlafgesang"], "wut": ["nachtflug", "Nachtflug"]},
	22: {"main": ["sporenflug", "Sporenflug"], "wut": ["pilzkrone", "Pilzkrone"]},
	23: {"main": ["sporenstampfer", "Sporenstampfer"], "wut": ["riesenwuchs", "Riesenwuchs"]},
	# Kinderbosse (17.12.2026): Mondgeistchen, Tempelkolösschen, Schlundwächterchen
	24: {"main": ["mondsegen_klein", "Kleiner Mondsegen"], "wut": ["spukchen", "Spukchen"]},
	25: {"main": ["mondsegen", "Mondsegen"], "wut": ["spukheer", "Spukheer"]},
	26: {"main": ["steinhaut_klein", "Steinhaut"], "wut": ["tempelwache", "Tempelwache"]},
	27: {"main": ["steinhaut", "Steinhaut"], "wut": ["tempelfluch", "Tempelfluch"]},
	28: {"main": ["schwarzes_loechlein", "Schwarzes Löchlein"], "wut": ["mini_horizont", "Mini-Horizont"]},
	29: {"main": ["schwarzes_loch", "Schwarzes Loch"], "wut": ["sternenfresser", "Sternenfresser"]},
	30: {"main": ["giftspucke", "Giftspucke"], "wut": ["eier_legen", "Eier legen"]},
	31: {"main": ["hypnose", "Hypnose"], "wut": ["spiegelbilder", "Spiegelbilder"]},
}

# Balance-Labor 17.12.2026 (docs/BALANCE_LAUF_2026-12-17.md): Schütze, Ansturm, Beschützer, Wiederkehr, Heiler,
# Störung, Schild, Teilung und der Flitzer der Blitzfront gesenkt; dazu weniger Monster-Leben ab Level 31
# (GameData.trait_ease) und Boss-Fähigkeiten alle 14 statt 12 s.

## Schwarm: so viele kommen zusammen, jedes mit diesem Anteil an Leben und Schaden
const SWARM_N := 3
const SWARM_SHARE := 0.4
## Schütze: bleibt so weit vor der Mauer stehen (Meter) und schießt in diesem Takt (Sekunden)
## Schütze bleibt stehen, sobald er so weit vor der Mauer ist (Anteil der Bahnlänge)
const SHOOT_SHARE := 0.3
const SHOOT_EVERY := 1.6
## Schütze: ein Schuss macht diesen Anteil des Schadens, den er an der Mauer machen würde
const SHOOT_DMG := 0.6
## Frost-Treffer: ein Held schießt so viel langsamer, so lange
const FROST_SLOW := 0.15
const FROST_T := 2.0
## Explodierer: Treffer an der Mauer (Sekunden seines Schadens) und Umkreis der Explosion, wenn er vorher fällt
const BLAST_WALL_SECS := 3.0
const BLAST_R := 1.9
const BLAST_SHARE := 1.5
## Feuer: Brand an der Mauer (Anteil des Schadens pro Sekunde, Dauer)
const BURN_SHARE := 0.35
const BURN_T := 4.0
## Schale: Anteil des Lebens als eigener Balken
const SHELL_SHARE := 0.5
## Wiederkehr: Dauer der Steinstarre, Leben danach
const REVIVE_T := 2.0
const REVIVE_HP := 0.25
## Brüter: Leben der Brut im Verhältnis zum normalen Monster
const BROOD_HP := 0.5
## Wüterich: Tempo unter halbem Leben
const RAGE_SPEED := 2.0
## Flitzer: Tempo und Zickzack (Breite in Metern)
const DASH_SPEED := 1.6
const ZIGZAG := 1.3
## Gräber: taucht bei diesen Anteilen der Strecke ab, bleibt so lange unter der Erde und ist dort schneller
const DIG_AT := [0.3, 0.6]
const DIG_T := 1.4
const DIG_SPEED := 2.2
## Portalspringer: alle so viele Sekunden 5 m (mal Bahnmaßstab) nach vorn, höchstens so oft
const PORTAL_EVERY := 5.0
const PORTAL_JUMP := 5.0
const PORTAL_MAX := 2
## Springer: Sprungtakt, Weite (m) und Dauer eines Sprungs
const HOP_EVERY := 2.2
const HOP_DIST := 2.6
const HOP_T := 0.55
## Werfer: bleibt stehen wie der Schütze und wirft in diesem Takt ein kleines Monster bis kurz vor die Mauer
const THROW_EVERY := 4.5
const THROW_TO := 3.0
## Heiler: Takt, Umkreis und Anteil des Lebens
const HEAL_EVERY := 2.0
const HEAL_R := 3.2
const HEAL_SHARE := 0.03
## Beschützer: Takt, Umkreis, Schild (Anteil des Lebens des Geschützten) und Dauer
const GUARD_EVERY := 6.0
const GUARD_R := 3.2
const GUARD_SHARE := 0.15
const GUARD_T := 5.0
## Anführer: Umkreis und Tempo-Zuschlag
const LEAD_R := 3.5
const LEAD_BOOST := 0.35
## Ansturm: rennt auf dem letzten Anteil der Strecke so viel schneller, Aufprall = so viele Sekunden Schaden
const CHARGE_SHARE := 0.25
const CHARGE_SPEED := 1.8
const CHARGE_HIT := 1.5
## Dieb: so viel Munition nimmt er, so schnell läuft er weg
const STEAL := 8
const FLEE_SPEED := 1.5
## Nebel: Monster dahinter (bis so weit) sind nicht zielbar, bis sie so nah an der Mauer sind (Anteil der Strecke)
const FOG_R := 4.0
const FOG_NEAR := 0.35
## Gift: Anteil des Schadens pro Sekunde, Dauer; mehrere Treffer stapeln sich
const POISON_SHARE := 0.3
const POISON_T := 4.0
## Blitz: Betäubung eines Helden (Sekunden), höchstens alle so viele Sekunden je Monster
const ZAP_STUN := 1.0
const ZAP_EVERY := 4.0
## Störung: Fähigkeiten und Super laden so viel langsamer, solange mindestens einer lebt
const JAM := 0.2
## Fluch: ein Held macht so viel weniger Schaden, so lange
const CURSE := 0.3
const CURSE_T := 4.0
## Roller (Schneeball): so viel mehr Leben und Schaden an der Mauer als am Start (wächst mit der Strecke)
const ROLL_GROW := 0.8
## Eierleger (Skarabäus-Königin): Takt, so lange bis zum Schlüpfen, höchstens so viele Eier, nur auf diesem Teil der Strecke
const EGG_EVERY := 4.0
const EGG_T := 4.0
const EGG_MAX := 2   # 20.12.2026: vorher 4 (Labor: Level 134 deutlich schwerer)
const EGG_FROM := 0.15
const EGG_TO := 0.8
## Samen: so lange, bis daraus ein Monster wächst; Leben des Samens im Verhältnis
const SEED_T := 5.0
const SEED_HP := 0.35
## Schild: Anteil des Lebens, lädt sich nach so vielen Sekunden ohne Treffer wieder auf
const SHIELD_SHARE := 0.2
const SHIELD_REGEN := 4.0
## Selbstheilung: Anteil des Lebens pro Sekunde
const REGEN := 0.025
## Teilung: Leben der Teile im Verhältnis, so viele Teile
const SPLIT_HP := 0.35
const SPLIT_N := 2
## Phase: Takt und wie lange es davon nicht angreifbar ist
const PHASE_EVERY := 5.0
const PHASE_T := 1.2
## Schwamm: Anteil des Schadens durch Explosionen und Feuer
const SPONGE := 0.5


## Zähler für Tests und das Balance-Labor: wie oft eine Eigenschaft oder Fähigkeit im Kampf vorkam
static var seen := {}


static func note(key: String) -> void:
	seen[key] = int(seen.get(key, 0)) + 1


## Balance-Labor (--ohne=…): abgeschaltete Eigenschaften
static var off: PackedStringArray = []


static func for_enemy(level: int, kind: String) -> Dictionary:
	var w := GameData.world_of(level)
	var tier: String = GameData.ENEMIES[kind]["tier"]
	var t: Dictionary
	if FEATURE.has(kind):
		t = FEATURE[kind]
		if str(t.get("carry", "-")) == "":
			t = t.duplicate()
			t["carry"] = GameData.world_kinds(level)[0]
	elif tier == "boss" or not GameData.world_kinds(level).has(kind):
		return {}
	else:
		var world: Dictionary = WORLD.get(w, {})
		t = world.get(kind, world.get(tier, {}))
	if off.is_empty():
		return t
	if off.has("traits") or off.has("welt%d" % (w + 1)):
		return {}
	var out := {}
	for k in t:
		if not off.has(str(t[k])):
			out[k] = t[k]
	return out


static func boss_skills(level: int) -> Dictionary:
	if off.has("skills"):
		return {}
	return BOSS.get(GameData.world_of(level), {})
