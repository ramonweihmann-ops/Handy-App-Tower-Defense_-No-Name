class_name CardRules
## Neues Kartensystem im Kampf (Vorschlag vom 14.11.2026, noch im Balance-Labor): nur mit dem Schalter
## --karten-neu aktiv, einzelne Teile mit --karten-neu=held5,plaetze,meister,symbiose.
## - held5: Karten für neue Champions erst ab der Karte nach Welle HERO_FROM_WAVE (der Name stammt von der ersten Fassung mit Welle 5)
## - plaetze: höchstens 3 Waffenfähigkeiten je Champion (die Superfähigkeit zum Antippen zählt extra)
## - meister: Waffenfähigkeiten haben höchstens Stufe 3; auf Stufe 3 werden sie zur Meisterfähigkeit
## - symbiose: zwei Champions mit ihren Spezialfähigkeiten ergeben zusammen eine neue Wirkung

const PARTS := ["held5", "plaetze", "meister", "symbiose"]
## ab dieser Welle (Karte danach) können neue Champions kommen. Wunsch 26.11.2026: wieder ab Welle 3 statt 5 – mit
## nur einem Champion bis Welle 5 war der Einstieg zu hart, vor allem mit einem unpassenden ersten Champion.
const HERO_FROM_WAVE := 3
const WEAPON_MODS := ["damage", "rate", "reload", "mag", "crit", "special"]
const SLOTS := 3
const MEISTER_LEVEL := 3
## Ausgleich für held5: ab diesem Level haben die Gegner weniger Leben, solange das Team noch nicht voll ist
## (bis höchstens Welle EASE_TO_WAVE): mit einem Champion SOLO_HP, mit zwei DUO_HP
const SOLO_FROM_LEVEL := 21
const EASE_TO_WAVE := 8
static var SOLO_HP := 0.55
static var DUO_HP := 0.8

## Im normalen Spiel an: Meisterfähigkeit seit 0.10.31 (Mockup „Karten-Meister“ freigegeben am 19.11.2026),
## Platzgrenze seit 0.10.35 (freigegeben am 20.11.2026), Symbiosen seit 0.10.37 (Mockup „Karten-Symbiose“ freigegeben
## am 20.11.2026), neue Champions erst ab Welle 5 seit 0.10.46 (Wunsch 22.11.2026), ab Welle 3 seit 0.10.48
## (Wunsch 26.11.2026); --karten-alt schaltet alles aus (Vergleich im Labor), --karten-neu schaltet Teile dazu
const LIVE := ["meister", "plaetze", "symbiose", "held5"]
static var on := {"meister": true, "plaetze": true, "symbiose": true, "held5": true}
## held5 gilt ab diesem Level: Im ersten Kampf (Tutorial) kommt der zweite Champion weiter schon nach Welle 1,
## damit man das Dazuholen gleich lernt. Im Mehrspieler gilt held5 nicht (dort nicht abgestimmt).
const HELD5_FROM_LEVEL := 2


static func has(part: String) -> bool:
	return on.has(part)


static func enable(spec: String) -> void:
	for p in (PARTS if spec == "" else Array(spec.split(","))):
		on[str(p)] = true


## Labor: ohne die neuen Regeln (wie vor 0.10.31)
static func disable_all() -> void:
	on.clear()


## Faktor für das Gegnerleben (1.0 = kein Ausgleich)
static func team_easing(level: int, wave: int, hero_count: int) -> float:
	if not has("held5") or level < SOLO_FROM_LEVEL or wave > EASE_TO_WAVE:
		return 1.0
	return SOLO_HP if hero_count <= 1 else (DUO_HP if hero_count == 2 else 1.0)


## Zusatz der Meisterfähigkeit je Waffenfähigkeit (Spezialfähigkeit: wirkt wie zwei Stufen mehr)
const MEISTER := {
	"damage": ["Wuchttreffer", "Jeder 4. Schuss macht dreifachen Schaden."],
	"rate": ["Doppelschuss", "Jeder 3. Schuss trifft zusätzlich einen zweiten Gegner."],
	"reload": ["Blitzladen", "30 % Chance, sofort fertig nachgeladen zu haben."],
	"mag": ["Sparmagazin", "25 % Chance, dass ein Schuss keine Munition verbraucht."],
	"crit": ["Volltreffer", "Kritische Treffer machen dreifachen statt doppelten Schaden."],
	"special": ["Meister", "Die Spezialfähigkeit wirkt, als hätte sie zwei Stufen mehr."],
}
## Zusatz der Meister-Spezialfähigkeit je Waffenfamilie (zwei Stufen mehr, Wirkung wie auf der Karte), Mockup „Karten-Meister“
const MEISTER_SPECIAL := {
	"revolver": "der letzte Schuss im Magazin feuert noch einmal 4 Kugeln mehr.",
	"mg": "die Kugeln treffen noch 2 Gegner mehr.",
	"rocket": "noch einmal +50 % Explosionsradius.",
	"tesla": "der Blitz springt noch 2 Gegner weiter.",
	"cryo": "der Frost springt auf noch 2 Gegner mehr über.",
	"shotgun": "noch 2 Kugeln mehr pro Schuss.",
	"sniper": "die Kugel durchschlägt noch 2 Gegner mehr.",
	"flamer": "noch einmal +40 % Flammenbereich.",
	"beam": "der Atem durchschlägt noch 2 Gegner mehr.",
	"drone": "repariert noch einmal doppelt so viel Mauer je Schuss.",
	"cannon": "stößt noch einmal 50 % weiter zurück.",
	"gravity": "noch einmal +40 % Schwerkraftfeld.",
	"petal": "jeder 4. Wurf hat noch einmal 2 Blütenblätter mehr.",
	"code": "der Überlauf zerfällt in noch einmal 1 Null mehr.",
	"chain": "der Rundumschlag reicht noch einmal ein Stück weiter.",
	"crossbow": "der Splitter springt noch 2 Gegner weiter.",
	"pistol": "das Fadenkreuz bringt dem Team noch einmal +10 % Volltreffer.",
	"bark": "noch einmal +40 % Trefferkreis.",
}


## Zusatzzeile der Meisterfähigkeit auf der Karte (gold im Detailfeld)
static func meister_line(mod: String, family: String) -> String:
	if mod == "special":
		return L.t("Meisterfähigkeit: ") + L.t(str(MEISTER_SPECIAL.get(family, MEISTER["special"][1])))
	var m: Array = MEISTER[mod]
	return L.f("Meisterfähigkeit %s: %s", [m[0], m[1]])

## Kurztitel auf dem Kärtchen (der volle Titel steht im Detailfeld), Mockup „Karten-Symbiose“
const SYMBIOSE_SHORT := {
	"kettenexplosion": "Kettenknall", "frostblitz": "Frostblitz", "brandschrot": "Brandschrot",
	"schwerkraftbombe": "Sogbombe", "durchschlagsalve": "Doppelsalve", "reparaturwucht": "Flickwucht",
	"sternenfeuer": "Sternenfeuer",
	"polarstern": "Polarstern", "abpraller": "Abpraller", "sternenwirbel": "Sternenwirbel", "funkensprung": "Funkensprung",
	"eiskalt": "Eiskalt", "auftragsziel": "Auftragsziel", "datenleck": "Datenleck", "rosenkavalier": "Rosenkavalier",
	"ankerkette": "Ankerkette", "brummbande": "Brumm-Bande", "feuerlilie": "Feuerlilie", "eisblume": "Eisblume",
	"bipbop": "Bip-Bop", "kurzschluss": "Kurzschluss",
	"huetehund": "Hütehund", "wachdienst": "Wachdienst", "feueralarm": "Feueralarm", "spuernase": "Spürnase",
	"schlittenhund": "Schlittenhund", "donnerwetter": "Donnerwetter", "beifahrer": "Beifahrer",
}
## Symbiosen: zwei Waffenfamilien im Team, mindestens einer der beiden hat seine Spezialfähigkeit (Entscheidung 16.11.2026)
const SYMBIOSES := {
	"kettenexplosion": {"a": "tesla", "b": "rocket", "title": "Explosiver Kettenblitz",
		"desc": "Voltas Kettenblitz lässt jeden getroffenen Gegner mit Brockens Sprengkraft explodieren."},
	"frostblitz": {"a": "tesla", "b": "cryo", "title": "Frostblitz",
		"desc": "Voltas Blitz trägt Kalles Frost: Getroffene Gegner werden langsamer."},
	"brandschrot": {"a": "shotgun", "b": "flamer", "title": "Brandschrot",
		"desc": "Margots Schrot brennt wie Fritzis Flammen: Getroffene Gegner brennen."},
	"schwerkraftbombe": {"a": "rocket", "b": "gravity", "title": "Schwerkraftbombe",
		"desc": "Brockens Raketen ziehen die Gegner am Einschlag zusammen wie Novas Schwerkraftfeld."},
	"durchschlagsalve": {"a": "mg", "b": "sniper", "title": "Durchschlag-Salve",
		"desc": "Iskas und Lynx' Kugeln durchschlagen je einen Gegner mehr."},
	"reparaturwucht": {"a": "drone", "b": "cannon", "title": "Reparaturwucht",
		"desc": "Jeder Wuchtschuss von Rollo flickt mit Pips Werkzeug das Schild ein wenig."},
	"sternenfeuer": {"a": "beam", "b": "flamer", "title": "Sternenfeuer",
		"desc": "Fünkchens Sternenatem setzt Gegner in Brand wie Fritzis Flammen."},
	# Jaspa (freigegeben 06.12.2026)
	"polarstern": {"a": "crossbow", "b": "cryo", "title": "Polarstern",
		"desc": "Jaspas Sternensplitter tragen Kalles Frost: Jeder getroffene Gegner ist 2,5 Sekunden lang 30 % langsamer."},
	"abpraller": {"a": "crossbow", "b": "revolver", "title": "Abpraller",
		"desc": "Dustys Kugeln lernen von Jaspa: Jede Kugel prallt einmal zum nächsten Gegner ab und trifft dort mit halbem Schaden."},
	"sternenwirbel": {"a": "crossbow", "b": "gravity", "title": "Sternenwirbel",
		"desc": "Springt ein Splitter in Novas Schwerkraftfeld, kreist er eine Runde durch das Feld und trifft alle Gegner darin. Danach springt er weiter."},
	"funkensprung": {"a": "crossbow", "b": "tesla", "title": "Funkensprung",
		"desc": "Beide springen weiter: Jaspas Splitter und Voltas Kettenblitz erreichen je 1 Gegner mehr."},
	# Mister Smoking (freigegeben 07.12.2026)
	"eiskalt": {"a": "pistol", "b": "cryo", "title": "Eiskalt erwischt",
		"desc": "Volltreffer von Mister Smoking auf Gegner, die Kalle verlangsamt hat, treffen dreifach statt doppelt."},
	"auftragsziel": {"a": "pistol", "b": "sniper", "title": "Auftragsziel",
		"desc": "Lynx nimmt zuerst Gegner im Fadenkreuz aufs Korn und landet dort immer einen Volltreffer."},
	"datenleck": {"a": "pistol", "b": "code", "title": "Datenleck",
		"desc": "Fällt ein Gegner im Fadenkreuz, springt das Fadenkreuz auf den nächsten Gegner."},
	"rosenkavalier": {"a": "pistol", "b": "petal", "title": "Rosenkavalier",
		"desc": "Jeder Volltreffer aus seiner Pistole zerplatzt in drei Rosenblätter, die Nachbarn mit 30 % treffen."},
	# Biker, Lilli und Nerd mit den Gratis-Helden (freigegeben 09.12.2026)
	"ankerkette": {"a": "chain", "b": "shotgun", "title": "Ankerkette",
		"desc": "Die Kette vom Biker hält wie eine Ankerkette: Jeder 4. Hieb hält den Gegner 1 Sekunde fest, und Margots Schrot trifft festgehaltene Gegner mit 50 % mehr Schaden."},
	"brummbande": {"a": "chain", "b": "cannon", "title": "Brumm-Brumm-Bande",
		"desc": "Rollo fährt im Windschatten des Bikers: Jeder Wuchtschuss trifft auch den Gegner daneben mit halbem Schaden und schiebt ihn ein Stück zurück."},
	"feuerlilie": {"a": "petal", "b": "flamer", "title": "Feuerlilie",
		"desc": "Lillis Blütenblätter fangen Feuer wie Fritzis Flammen: Getroffene Gegner brennen."},
	"eisblume": {"a": "petal", "b": "cryo", "title": "Eisblume",
		"desc": "Lillis Goldstaub glitzert wie Raureif: Gegner darin sind 25 % langsamer, und Kalles Frost springt dort auf einen Gegner mehr über."},
	"bipbop": {"a": "code", "b": "drone", "title": "Bip-Bop-Update",
		"desc": "Nerd spielt Pip ein Update auf: Jeder 5. Schraubentreffer lässt den Gegner 1,5 Sekunden rückwärts laufen."},
	"kurzschluss": {"a": "code", "b": "tesla", "title": "Kurzschluss",
		"desc": "Voltas Blitz trägt Nerds Code: Jeder getroffene Gegner nimmt 2 Sekunden lang 15 % mehr Schaden."},
	# Bello (freigegeben 09.12.2026)
	"huetehund": {"a": "bark", "b": "revolver", "title": "Hütehund",
		"desc": "Bellos Druckwelle treibt die Gegner zur Mitte zusammen. Dustys nächste Kugel durchschlägt die ganze Gruppe."},
	"wachdienst": {"a": "bark", "b": "mg", "title": "Wachdienst",
		"desc": "Angebellte Gegner sind 2,5 Sekunden markiert. Iskas Kugeln machen an ihnen 25 % mehr Schaden."},
	"feueralarm": {"a": "bark", "b": "flamer", "title": "Feueralarm",
		"desc": "Bellos Schallstrahl trägt Fritzis Feuer: Alle Gegner im Kreis brennen 2,5 Sekunden."},
	"spuernase": {"a": "bark", "b": "sniper", "title": "Spürnase",
		"desc": "Bello wittert den stärksten Gegner im Kreis. Lynx' nächster Schuss auf ihn trifft doppelt."},
	"schlittenhund": {"a": "bark", "b": "cryo", "title": "Schlittenhund",
		"desc": "Bellos Schallstrahl trägt Kalles Frost: Alle Gegner im Kreis sind 2,5 Sekunden lang 30 % langsamer."},
	"donnerwetter": {"a": "bark", "b": "tesla", "title": "Donnerwetter",
		"desc": "Trifft Voltas Blitz einen angebellten Gegner, springt er auf alle anderen im Kreis über."},
	"beifahrer": {"a": "bark", "b": "chain", "title": "Beifahrer",
		"desc": "Nach jedem Kettenschlag des Bikers bellt Bello sofort hinterher, auf dieselbe Stelle und ohne Wartezeit."},
}
