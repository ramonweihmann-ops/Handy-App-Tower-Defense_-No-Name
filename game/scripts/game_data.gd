class_name GameData
extends RefCounted
## Feste Spieldaten des Piloten: Helden, Gegner, Wellen.
## Namen und Werte sind Arbeitsstände und werden beim Balancing angepasst.

const HERO_IDS := ["dusty", "iska", "brocken", "volta", "kalle", "margot", "lynx", "fritzi",
	"fuenkchen", "pip", "rollo", "nova", "lilli", "nerd", "biker", "jaspa", "agent", "bello"]

## Heldentyp: Start-Helden tragen den Anfang eines Kampfes. Verstärkungs-Helden sind als erster
## Held schwächer, werden aber stark, wenn sie im Kampf per Karte dazugerufen werden:
## eigener Schaden +30 %, das ganze Team +6 % (je Verstärkung).
const HERO_TYPE := {"dusty": "start", "iska": "start", "brocken": "start", "kalle": "hybrid", "fritzi": "start",
	"volta": "verstaerkung", "margot": "verstaerkung", "lynx": "verstaerkung",
	"fuenkchen": "start", "rollo": "start", "pip": "verstaerkung", "nova": "verstaerkung",
	# Hybrid (Lilli, entschieden 30.11.2026): zählt als Start-Heldin und bekommt den Verstärkungs-Bonus, wenn sie dazugerufen wird
	"lilli": "hybrid",
	# Premium-Helden vom 30.11.2026: der Nerd verstärkt, der Biker trägt den Anfang
	"nerd": "verstaerkung", "biker": "start",
	# Jaspa (06.12.2026): verstärkt, wie Pip und Nova, die man auch über einen Modus freispielt
	"jaspa": "verstaerkung",
	# Mister Smoking (07.12.2026): verstärkt; sein Fadenkreuz hilft dem ganzen Team
	"agent": "verstaerkung",
	# Bello (09.12.2026): trägt den Anfang, seine Druckwelle trifft gleich mehrere Gegner
	"bello": "start"}
const REINFORCE_DAMAGE := 0.3
const TEAM_AURA := 0.06


## Trägt den Anfang eines Kampfes (Start-Held oder Hybrid)
static func is_starter(id: String) -> bool:
	return HERO_TYPE.get(id, "start") in ["start", "hybrid"]


## Bekommt den Verstärkungs-Bonus, wenn im Kampf dazugerufen (Verstärkung oder Hybrid)
static func is_reinforcer(id: String) -> bool:
	return HERO_TYPE.get(id, "start") in ["verstaerkung", "hybrid"]


## Kurzer Name des Typs für die Menüs
static func hero_type_name(id: String) -> String:
	match str(HERO_TYPE.get(id, "start")):
		"verstaerkung": return "Verstärkung"
		"hybrid": return "Start + Verstärkung"
	return "Start-Held"


## Rufname für kurze Zeilen („Tippe auf Dusty“): das erste Wort des Namens, oder der Eintrag „kurz“
static func short_name(d: Dictionary) -> String:
	return str(d.get("kurz", String(d["name"]).split(" ")[0]))


static func hero_type_text(id: String) -> String:
	match str(HERO_TYPE.get(id, "start")):
		"verstaerkung": return "Verstärkung: im Kampf dazugerufen +30 % Schaden, Team +6 %"
		"hybrid": return "Start und Verstärkung: stark von Anfang an, dazugerufen +30 % Schaden, Team +6 %"
	return "Start-Held: stark von Anfang an"

const HEROES := {
	"dusty": {
		"name": "Dusty Jo",
		"role": "Raumfrachter-Cowboy",
		"weapon": "Revolver",
		"blurb": "Sechs Schuss – und der letzte fächert auf.",
		"family": "revolver",
		"color": Color(0.86, 0.52, 0.22),
		"skin": Color(0.95, 0.76, 0.6),
		"damage": 22.0, "interval": 0.32, "mag": 6, "reload": 1.1, "cost": 3,
	},
	"iska": {
		"name": "Iska",
		"role": "Sicherheitschefin",
		"weapon": "Maschinengewehr",
		"blurb": "Dauerfeuer, bis nichts mehr steht.",
		"family": "mg",
		"color": Color(0.22, 0.52, 0.95),
		"skin": Color(0.78, 0.56, 0.42),
		"damage": 6.5, "interval": 0.09, "mag": 30, "reload": 2.0, "cost": 6,
	},
	"brocken": {
		"name": "Brocken",
		"role": "Bergarbeiter",
		"weapon": "Raketenwerfer",
		"blurb": "Langsam, laut und mit viel Wumms.",
		"family": "rocket",
		"color": Color(0.88, 0.3, 0.22),
		"skin": Color(0.96, 0.8, 0.66),
		"damage": 70.0, "interval": 0.9, "mag": 2, "reload": 2.0, "cost": 4, "splash": 2.2,
	},
	"volta": {
		"name": "Volta",
		"role": "Tesla-Tüftlerin",
		"weapon": "Funkenpistole",
		"blurb": "Trifft einen und schockt die Nachbarn mit.",
		"family": "tesla",
		"color": Color(0.62, 0.36, 0.95),
		"skin": Color(0.9, 0.72, 0.58),
		"damage": 19.0, "interval": 0.5, "mag": 8, "reload": 1.6, "cost": 4, "chain": 2,
	},
	"kalle": {
		"name": "Kalle",
		"role": "Kühltechniker",
		"weapon": "Frostpistole",
		"blurb": "Friert ein, was zu schnell ist.",
		"family": "cryo",
		"color": Color(0.35, 0.8, 0.95),
		"skin": Color(0.92, 0.74, 0.6),
		"damage": 22.0, "interval": 0.6, "mag": 6, "reload": 1.5, "cost": 3,
	},
	"margot": {
		"name": "Käpt'n Margot",
		"role": "Pensionierte Kapitänin",
		"weapon": "Schrotflinte",
		"blurb": "Aus der Nähe trifft sie immer.",
		"family": "shotgun",
		"color": Color(0.2, 0.3, 0.55),
		"skin": Color(0.95, 0.8, 0.68),
		"damage": 13.0, "interval": 0.85, "mag": 3, "reload": 1.4, "cost": 3, "pellets": 4,
	},
	"lynx": {
		"name": "Lynx",
		"role": "Scharfschützin",
		"weapon": "Präzisionsgewehr",
		"blurb": "Ein Schuss, und drei Gegner wundern sich.",
		"family": "sniper",
		"color": Color(0.35, 0.55, 0.3),
		"skin": Color(0.75, 0.55, 0.42),
		"damage": 70.0, "interval": 1.3, "mag": 4, "reload": 1.8, "cost": 3, "pierce": 2,
	},
	"fritzi": {
		"name": "Fritzi",
		"role": "Feuerwehrfrau",
		"weapon": "Brandflinte",
		"blurb": "Heizt der ersten Reihe richtig ein.",
		"family": "flamer",
		"color": Color(0.95, 0.35, 0.15),
		"skin": Color(0.95, 0.78, 0.64),
		"damage": 8.0, "interval": 0.2, "mag": 20, "reload": 1.8, "cost": 5, "cone": 1.7,
	},
	# Ab hier die Champions aus dem zweiten Entwurf (03.11.2026); bis die GLB-Modelle da sind,
	# zeigen die Menüs das Entwurfsbild (ui/heroes2d) und der Kampf eine einfache Figur.
	# Premium-Held seit 30.11.2026 (550 Edelsteine): neues Modell „Sternenschuppen“ (tools/heroes/fuenkchen_premium.py)
	# und höhere Werte (bisher 30 Schaden, Abstand 0,7, Magazin 5, Nachladen 1,6, durchschlägt 4)
	"fuenkchen": {
		"name": "Fünkchen",
		"role": "Weltraumdrache",
		"weapon": "Sternenatem",
		"blurb": "Ein Atemzug, und die ganze Reihe glüht.",
		"family": "beam",
		"color": Color(0.6, 0.38, 0.92),
		"skin": Color(0.62, 0.42, 0.9),
		"damage": 40.0, "interval": 0.65, "mag": 6, "reload": 1.4, "cost": 4, "pierce": 5,
	},
	"pip": {
		"name": "Pip",
		"role": "Cyberbot",
		"weapon": "Schraubenwerfer",
		"blurb": "Repariert die Mauer, während er schraubt.",
		"family": "drone",
		"color": Color(0.2, 0.75, 0.78),
		"skin": Color(0.95, 0.9, 0.8),
		"damage": 12.0, "interval": 0.5, "mag": 8, "reload": 1.4, "cost": 3, "repair": 0.0015,
	},
	"rollo": {
		"name": "Rollo",
		"role": "Mini-Panzer",
		"weapon": "Wuchtkanone",
		"blurb": "Schiebt alles zurück, was zu nah kommt.",
		"family": "cannon",
		"color": Color(0.95, 0.55, 0.15),
		"skin": Color(0.25, 0.3, 0.55),
		"damage": 45.0, "interval": 0.8, "mag": 3, "reload": 1.8, "cost": 4, "push": 1.5,
	},
	"nova": {
		"name": "Nova",
		"role": "Exo-Pilotin",
		"weapon": "Raketenfäuste",
		"blurb": "Zieht die Gegner zusammen und bremst sie aus.",
		"family": "gravity",
		"color": Color(0.5, 0.3, 0.85),
		"skin": Color(0.66, 0.45, 0.32),
		"damage": 20.0, "interval": 0.6, "mag": 6, "reload": 1.6, "cost": 3, "radius": 1.6,
	},
	# Premium-Heldin (30.11.2026): Preis wie Fünkchen als Premium, Schaden pro Sekunde auf einen Gegner ebenso (46),
	# dafür auf drei Gegner verteilt. Modell tools/heroes/fee_premium.py, Angriff battle/petal_shot.gd.
	"lilli": {
		"name": "Lilli",
		"role": "Blütenfee",
		"weapon": "Blütenwirbel",
		"blurb": "Drei Blütenblätter, drei Treffer, und überall glitzert Goldstaub.",
		"family": "petal",
		"color": Color(0.8, 0.72, 1.0),
		"skin": Color(1.0, 0.84, 0.74),
		"damage": 17.0, "interval": 0.6, "mag": 6, "reload": 1.5, "cost": 4, "pellets": 3,
		"heldin": true,
	},
	# Premium-Helden (30.11.2026, 1.200 Edelsteine): Werte aus dem Mockup „Heldenaufstellung“.
	# Nerd: Modell tools/heroes/nerd_premium.py, Angriff battle/code_shot.gd. Je Schuss zwei Ziffern, jede durchschlägt einen Gegner.
	"nerd": {
		"name": "Nerd",
		"role": "Code-Hacker",
		"weapon": "Bitstrom",
		"blurb": "Einsen und Nullen aus dem Laptop, und die Gegner laufen plötzlich rückwärts.",
		"family": "code",
		"color": Color(0.2, 0.9, 0.4),
		"skin": Color(1.0, 0.82, 0.7),
		"damage": 15.0, "interval": 0.4, "mag": 10, "reload": 1.4, "cost": 4, "pellets": 2, "pierce": 1,
	},
	# Biker: Modell tools/heroes/biker_premium.py, Angriff battle/chain_whip.gd. Die Kette trifft das Ziel und streift den Gegner daneben.
	"biker": {
		"name": "Biker",
		"role": "Straßenrocker",
		"weapon": "Stahlkette",
		"blurb": "Eine schwere Kette, ein weiter Schwung, und wer getroffen wird, bleibt erst mal stehen.",
		"family": "chain",
		"color": Color(0.78, 0.76, 0.9),
		"skin": Color(0.95, 0.76, 0.62),
		"damage": 60.0, "interval": 0.75, "mag": 4, "reload": 1.5, "cost": 4,
	},
	# Jaspa (U7, freigegeben 06.12.2026, Mockup „Jaspa Sternensplitter“): Modell tools/heroes/jaspa_premium.py, Angriff
	# battle/star_shot.gd. Der Sternensplitter trifft den vordersten Gegner und springt zum nächsten weiter
	# (jumps Sprünge, je Sprung jump_share des Schadens, höchstens jump_range weit). Freigespielt mit Sternensplittern
	# aus dem Modus Überleben (MetaData.HERO_SHARDS).
	"jaspa": {
		"name": "Jaspa",
		"role": "Kristallsammlerin",
		"weapon": "Splitterarmbrust",
		"blurb": "Ihre Sternensplitter treffen einen Gegner und springen gleich zum nächsten weiter.",
		"family": "crossbow",
		"color": Color(0.3, 0.82, 0.96),
		"skin": Color(1.0, 0.8, 0.66),
		"damage": 34.0, "interval": 0.75, "mag": 4, "reload": 1.5, "cost": 4,
		"jumps": 1, "jump_share": 0.6, "jump_range": 3.0,
		"heldin": true,
	},
	# Mister Smoking (Kennung „agent“, freigegeben 07.12.2026, Mockup „Agent Doppeltipp“): Modell
	# tools/heroes/agent_premium.py, Angriff in battle/hero.gd („pistol“), Laser und Fadenkreuz in battle/agent_fx.gd.
	# Doppeltipp: Jeder Schuss im Magazin sind zwei Kugeln kurz nacheinander (tap_gap), die zweite ist immer ein
	# Volltreffer und setzt cross_t Sekunden lang das Fadenkreuz. Auf Gegner im Fadenkreuz landet das ganze Team
	# öfter Volltreffer (cross_crit, je Stufe der Spezialfähigkeit noch einmal so viel).
	# Premium-Held für 1.200 Edelsteine (MetaData.HERO_PREMIUM).
	"agent": {
		"name": "Mister Smoking",
		"kurz": "Mr. Smoking",
		"role": "Spezialist für Volltreffer",
		"weapon": "Dienstpistole",
		"blurb": "Zweimal kurz, der zweite sitzt. Sein Fadenkreuz zeigt dem Team das Ziel.",
		"family": "pistol",
		"color": Color(0.92, 0.24, 0.34),
		"skin": Color(1.0, 0.8, 0.66),
		"damage": 14.0, "interval": 0.8, "mag": 4, "reload": 1.5, "cost": 4,
		"tap_gap": 0.14, "cross_t": 4.0, "cross_crit": 0.05,
	},
	# Bello (Kennung „bello“, der Fliegerhund; freigegeben 09.12.2026, Mockup „Hundeangriff“): Modell
	# tools/heroes/fliegerhund_premium.py, Angriff in battle/hero.gd („bark“), Strahl und Druckwelle in battle/bark_fx.gd.
	# Bellen: ein Schallstrahl vom Maul zum vordersten Gegner, am Ziel eine Druckwelle, die jeden Gegner im Kreis
	# (radius Felder Halbmesser) mit dem vollen Schaden trifft. Sechsmal bellen, dann Luft holen.
	# Premium-Held für 550 Edelsteine (MetaData.HERO_PREMIUM).
	"bello": {
		"name": "Bello",
		"role": "Fliegerhund",
		"weapon": "Bellen",
		"blurb": "Ein kräftiges Wuff, und die Druckwelle wirbelt alle Gegner im Kreis durcheinander.",
		"family": "bark",
		"color": Color(0.95, 0.55, 0.2),
		"skin": Color(1.0, 0.8, 0.6),
		"damage": 30.0, "interval": 0.7, "mag": 6, "reload": 1.4, "cost": 4,
		"radius": 1.5,
	},
}

## Gegner des ersten Motivs „Schleim-Welt“: leicht, mittel, stark, Boss.
const ENEMIES := {
	"schleimling": {
		"name": "Schleimling", "plural": "Schleimlinge", "tier": "leicht",
		"hp": 28.0, "speed": 2.3, "xp": 1, "dps": 8.0, "size": 0.55, "armor": 0.0,
	},
	"tentakler": {
		"name": "Tentakler", "plural": "Tentakler", "tier": "mittel",
		"hp": 95.0, "speed": 1.45, "xp": 3, "dps": 18.0, "size": 0.8, "armor": 0.0,
	},
	"panzerkaefer": {
		"name": "Panzerkäfer", "plural": "Panzerkäfer", "tier": "stark",
		"hp": 320.0, "speed": 0.85, "xp": 8, "dps": 40.0, "size": 1.0, "armor": 0.35,
	},
	"schleimmutter": {
		"name": "Schleimmutter", "plural": "Schleimmütter", "tier": "boss",
		"hp": 2000.0, "speed": 0.45, "xp": 0, "dps": 90.0, "size": 2.0, "armor": 0.1,
		"minion": "schleimling",
	},
	# Welt 2: Zombie-Kolonie
	"krabbler": {
		"name": "Krabbler", "plural": "Krabbler", "tier": "leicht",
		"hp": 34.0, "speed": 2.6, "xp": 1, "dps": 10.0, "size": 0.6, "armor": 0.0,
	},
	"zombie": {
		"name": "Zombie", "plural": "Zombies", "tier": "mittel",
		"hp": 120.0, "speed": 1.2, "xp": 3, "dps": 22.0, "size": 0.85, "armor": 0.0,
	},
	"brecher": {
		"name": "Brecher", "plural": "Brecher", "tier": "stark",
		"hp": 420.0, "speed": 0.75, "xp": 9, "dps": 50.0, "size": 1.1, "armor": 0.35,
	},
	"koloss": {
		"name": "Zombie-Koloss", "plural": "Zombie-Kolosse", "tier": "boss",
		"hp": 3400.0, "speed": 0.4, "xp": 0, "dps": 120.0, "size": 2.2, "armor": 0.15,
		"minion": "krabbler",
	},
	# Dschungelmond (Level 51–60, freigegeben 10.11.2026): eigene Comic-Gegner mit eigenen Farben und Namen
	# (own_look: keine Färbung, keine Vorsilbe der Welt). Der starke Gegner (Borkenkäfer) folgt; bis dahin
	# eingefärbter Panzerkäfer bzw. Brecher. Werte wie die Gegner gleicher Stärke aus Welt 1, damit die Abstimmung gleich bleibt.
	"rankling": {
		"name": "Rankling", "plural": "Ranklinge", "tier": "leicht", "own_look": true,
		"hp": 28.0, "speed": 2.3, "xp": 1, "dps": 8.0, "size": 0.55, "armor": 0.0,
	},
	"bluetenschnapper": {
		"name": "Blütenschnapper", "plural": "Blütenschnapper", "tier": "mittel", "own_look": true,
		"hp": 95.0, "speed": 1.45, "xp": 3, "dps": 18.0, "size": 0.8, "armor": 0.0,
	},
	"urwaldriese": {
		"name": "Urwaldriese", "plural": "Urwaldriesen", "tier": "boss", "own_look": true,
		"hp": 2000.0, "speed": 0.45, "xp": 0, "dps": 90.0, "size": 2.0, "armor": 0.1,
		"minion": "rankling",
	},
	# Ozeanwelt (Level 61–70, freigegeben 11.11.2026): eigene Comic-Gegner wie im Dschungelmond. Der mittlere
	# Gegner (Quallenflieger) folgt; bis dahin eingefärbter Tentakler.
	"blubberfisch": {
		"name": "Blubberfisch", "plural": "Blubberfische", "tier": "leicht", "own_look": true,
		"hp": 28.0, "speed": 2.3, "xp": 1, "dps": 8.0, "size": 0.55, "armor": 0.0,
	},
	"krabbenpanzer": {
		"name": "Krabbenpanzer", "plural": "Krabbenpanzer", "tier": "stark", "own_look": true,
		"hp": 320.0, "speed": 0.85, "xp": 8, "dps": 40.0, "size": 1.0, "armor": 0.35,
	},
	"tiefseekrake": {
		"name": "Tiefseekrake", "plural": "Tiefseekraken", "tier": "boss", "own_look": true,
		"hp": 2000.0, "speed": 0.45, "xp": 0, "dps": 90.0, "size": 2.0, "armor": 0.1,
		"minion": "blubberfisch",
	},
	# Feature-Monster (Meshy, freigegeben 20.12.2026, Vorlage_Raw/Feature_Monster_v1): eigene Arten, die in ihrer Welt
	# einzeln zwischen den übrigen Monstern auftauchen („feature“ in WORLDS, wave_spawns). Werte wie die Monster gleicher
	# Stärke aus Welt 1; was sie Besonderes können, steht in MonsterTraits.FEATURE.
	"schneeball_roller": {
		"name": "Schneeball-Roller", "plural": "Schneeball-Roller", "tier": "mittel", "own_look": true,
		"hp": 95.0, "speed": 1.35, "xp": 3, "dps": 18.0, "size": 0.8, "armor": 0.0,
	},
	"giftpfeilschuetze": {
		"name": "Giftpfeilschütze", "plural": "Giftpfeilschützen", "tier": "mittel", "own_look": true,
		"hp": 95.0, "speed": 1.45, "xp": 3, "dps": 18.0, "size": 0.8, "armor": 0.0,
	},
	"mechaniker_bot": {
		"name": "Mechaniker-Bot", "plural": "Mechaniker-Bots", "tier": "mittel", "own_look": true,
		"hp": 105.0, "speed": 1.3, "xp": 3, "dps": 18.0, "size": 0.85, "armor": 0.0,
	},
	"ballonfahrer": {
		"name": "Ballonfahrer", "plural": "Ballonfahrer", "tier": "mittel", "own_look": true,
		"hp": 95.0, "speed": 1.15, "xp": 4, "dps": 18.0, "size": 0.95, "armor": 0.0,
	},
	"skarabaeus_koenigin": {
		"name": "Skarabäus-Königin", "plural": "Skarabäus-Königinnen", "tier": "stark", "own_look": true,
		"hp": 320.0, "speed": 0.8, "xp": 9, "dps": 40.0, "size": 1.1, "armor": 0.35,
	},
}

## Welten hinter dem Wurmloch: je 5 Level, Gegner nach Stärke (leicht, mittel, stark, Boss).
## Ab Welt 3 vorerst eingefärbte Varianten und neue Mischungen der vorhandenen Figuren, bis die
## Figuren aus dem Katalog ausgewählt sind. „prefix“ steht vor dem Gegnernamen, „tint“ färbt ein.
const WORLDS := [
	{"name": "Schleim-Welt", "kinds": ["schleimling", "tentakler", "panzerkaefer", "schleimmutter"],
		"boss_looks": {"schleimmutter": "schleimmutter_krone"}, "boss_name": ["Schleimmutter", "Schleimmütter"],
		"c1": Color(0.62, 0.22, 1.0), "c2": Color(0.1, 0.9, 0.85), "rim": Color(0.7, 0.35, 1.0)},
	{"name": "Zombie-Kolonie", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"boss_looks": {"koloss": "zombie_koloss"}, "boss_name": ["Zombie-Koloss", "Zombie-Kolosse"],
		"c1": Color(0.35, 0.85, 0.2), "c2": Color(0.95, 0.85, 0.2), "rim": Color(0.5, 1.0, 0.3)},
	{"name": "Frostmond", "feature": "schneeball_roller", "kinds": ["schleimling", "tentakler", "panzerkaefer", "schleimmutter"],
		"prefix": "Frost-", "tint": Color(0.6, 0.85, 1.25), "boss_looks": {"schleimmutter": "frost_yeti"}, "boss_name": ["Frost-Yeti", "Frost-Yetis"],
		"monster_looks": {"schleimling": "frost_schleimling", "tentakler": "frost_tentakler", "panzerkaefer": "frost_panzerkaefer"},
		"monster_names": {"schleimling": ["Frostknäuel", "Frostknäuel"], "tentakler": ["Eisschwinge", "Eisschwingen"], "panzerkaefer": ["Gletscherpanzer", "Gletscherpanzer"]},
		"c1": Color(0.3, 0.6, 1.0), "c2": Color(0.85, 0.95, 1.0), "rim": Color(0.6, 0.85, 1.0)},
	{"name": "Lava-Kolonie", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Lava-", "tint": Color(1.3, 0.65, 0.45), "boss_looks": {"koloss": "magma_golem"}, "boss_name": ["Magma-Golem", "Magma-Golems"],
		"monster_looks": {"krabbler": "lava_krabbler", "zombie": "lava_zombie", "brecher": "lava_brecher"},
		"monster_names": {"krabbler": ["Glutwicht", "Glutwichte"], "zombie": ["Schlackenwandler", "Schlackenwandler"], "brecher": ["Magmabrecher", "Magmabrecher"]},
		"c1": Color(1.0, 0.35, 0.1), "c2": Color(1.0, 0.8, 0.2), "rim": Color(1.0, 0.5, 0.2)},
	{"name": "Giftsumpf", "feature": "giftpfeilschuetze", "kinds": ["schleimling", "zombie", "panzerkaefer", "schleimmutter"],
		"prefix": "Gift-", "tint": Color(0.75, 1.25, 0.5), "boss_looks": {"schleimmutter": "gift_kroete"}, "boss_name": ["Giftkröte", "Giftkröten"],
		"monster_looks": {"schleimling": "gift_schleimling", "zombie": "gift_zombie", "panzerkaefer": "gift_panzerkaefer"},
		"monster_names": {"schleimling": ["Giftkaulquappe", "Giftkaulquappen"], "zombie": ["Moorschlurfer", "Moorschlurfer"], "panzerkaefer": ["Pilzpanzer", "Pilzpanzer"]},
		"c1": Color(0.4, 0.9, 0.2), "c2": Color(0.8, 0.3, 0.9), "rim": Color(0.6, 1.0, 0.3)},
	{"name": "Kristallhöhlen", "kinds": ["krabbler", "tentakler", "brecher", "koloss"],
		"prefix": "Kristall-", "tint": Color(1.05, 0.8, 1.35), "boss_looks": {"koloss": "kristall_kaefer"}, "boss_name": ["Kristallkäfer", "Kristallkäfer"],
		"monster_looks": {"krabbler": "kristall_krabbler", "tentakler": "kristall_tentakler", "brecher": "kristall_brecher"},
		"monster_names": {"krabbler": ["Splitterwicht", "Splitterwichte"], "tentakler": ["Glimmerflügler", "Glimmerflügler"], "brecher": ["Drusenbrecher", "Drusenbrecher"]},
		"c1": Color(0.95, 0.4, 1.0), "c2": Color(0.4, 1.0, 1.0), "rim": Color(0.9, 0.6, 1.0)},
	{"name": "Sternenwüste", "kinds": ["krabbler", "zombie", "panzerkaefer", "koloss"],
		"prefix": "Sand-", "tint": Color(1.25, 1.05, 0.7), "boss_looks": {"koloss": "nashorn_krieger"}, "boss_name": ["Nashorn-Krieger", "Nashorn-Krieger"],
		"monster_looks": {"krabbler": "sand_krabbler", "zombie": "sand_zombie", "panzerkaefer": "sand_panzerkaefer"},
		"monster_names": {"krabbler": ["Hornling", "Hornlinge"], "zombie": ["Dünenwächter", "Dünenwächter"], "panzerkaefer": ["Nashornkäfer", "Nashornkäfer"]},
		"c1": Color(1.0, 0.75, 0.3), "c2": Color(0.5, 0.8, 1.0), "rim": Color(1.0, 0.85, 0.5)},
	{"name": "Nebelfelder", "kinds": ["schleimling", "tentakler", "brecher", "schleimmutter"],
		"prefix": "Nebel-", "tint": Color(0.8, 0.85, 0.95), "boss_looks": {"schleimmutter": "nebel_geist"}, "boss_name": ["Nebelgeist", "Nebelgeister"],
		"monster_looks": {"schleimling": "nebel_schleimling", "tentakler": "nebel_tentakler", "brecher": "nebel_brecher"},
		"monster_names": {"schleimling": ["Nebelirrlicht", "Nebelirrlichter"], "tentakler": ["Geisterflatterer", "Geisterflatterer"], "brecher": ["Nebelhüne", "Nebelhünen"]},
		"c1": Color(0.6, 0.65, 0.8), "c2": Color(0.95, 0.95, 1.0), "rim": Color(0.75, 0.8, 1.0)},
	{"name": "Schattenreich", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Schatten-", "tint": Color(0.7, 0.55, 1.1), "boss_looks": {"koloss": "schatten_wesen"}, "boss_name": ["Schattenwesen", "Schattenwesen"],
		"monster_looks": {"krabbler": "schatten_krabbler", "zombie": "schatten_zombie", "brecher": "schatten_brecher"},
		"monster_names": {"krabbler": ["Schattenwicht", "Schattenwichte"], "zombie": ["Schattenschleicher", "Schattenschleicher"], "brecher": ["Dornenbrecher", "Dornenbrecher"]},
		"c1": Color(0.45, 0.2, 0.8), "c2": Color(0.9, 0.3, 0.6), "rim": Color(0.7, 0.4, 1.0)},
	{"name": "Herz des Wurmlochs", "kinds": ["tentakler", "zombie", "panzerkaefer", "koloss"],
		"prefix": "Wurmloch-", "tint": Color(1.25, 0.55, 1.2), "boss_looks": {"koloss": "kristall_riese"}, "boss_name": ["Kristallriese", "Kristallriesen"],
		"monster_looks": {"tentakler": "wurm_tentakler", "zombie": "wurm_zombie", "panzerkaefer": "wurm_panzerkaefer"},
		"monster_names": {"tentakler": ["Sternenflatterer", "Sternenflatterer"], "zombie": ["Leerenwandler", "Leerenwandler"], "panzerkaefer": ["Sternenpanzer", "Sternenpanzer"]},
		"c1": Color(1.0, 0.2, 0.6), "c2": Color(0.3, 0.9, 1.0), "rim": Color(1.0, 0.4, 0.9)},
	# --- Level 51–150 (Schritt 2): je Planet zwei Welten, vorerst mit eingefärbten Gegnern ---
	# Planet Dschungelmond (Level 51–60)
	# Starker Gegner seit 02.12.2026 der Borkenkäfer aus dem Entwurf (Meshy-Modell, tools/monsters/build_borkenkaefer.py)
	{"name": "Rankendickicht", "kinds": ["rankling", "bluetenschnapper", "panzerkaefer", "urwaldriese"],
		"prefix": "Ranken-", "tint": Color(0.70, 1.20, 0.60),
		"monster_looks": {"panzerkaefer": "borkenkaefer"},
		"monster_names": {"panzerkaefer": ["Borkenkäfer", "Borkenkäfer"]},
		"c1": Color(0.22, 0.93, 0.07), "c2": Color(0.62, 0.28, 0.92), "rim": Color(0.44, 0.96, 0.34)},
	{"name": "Blütenwipfel", "kinds": ["rankling", "bluetenschnapper", "brecher", "urwaldriese"],
		"prefix": "Blüten-", "tint": Color(1.25, 0.80, 1.00),
		"monster_looks": {"brecher": "borkenkaefer"},
		"monster_names": {"brecher": ["Borkenkäfer", "Borkenkäfer"]},
		"c1": Color(0.93, 0.07, 0.45), "c2": Color(0.28, 0.92, 0.44), "rim": Color(0.96, 0.34, 0.61)},
	# Planet Ozeanwelt (Level 61–70). Mittlerer Gegner seit 02.12.2026 der Quallenflieger aus dem Entwurf (Meshy-Modell,
	# tools/monsters/build_qualle.py); bis dahin lief dort der Rochenflieger (ozean_tentakler, Modell bleibt liegen).
	{"name": "Korallenriff", "kinds": ["blubberfisch", "tentakler", "krabbenpanzer", "tiefseekrake"],
		"prefix": "Riff-", "tint": Color(0.60, 1.15, 1.25),
		"monster_looks": {"tentakler": "quallenflieger"},
		"monster_names": {"tentakler": ["Quallenflieger", "Quallenflieger"]},
		"c1": Color(0.07, 0.79, 0.93), "c2": Color(0.92, 0.28, 0.37), "rim": Color(0.34, 0.87, 0.96)},
	{"name": "Tiefseegraben", "kinds": ["blubberfisch", "tentakler", "brecher", "tiefseekrake"],
		"prefix": "Tiefsee-", "tint": Color(0.50, 0.75, 1.30),
		"monster_looks": {"tentakler": "quallenflieger", "brecher": "ozean_brecher"},
		"monster_names": {"tentakler": ["Quallenflieger", "Quallenflieger"], "brecher": ["Krakenschläger", "Krakenschläger"]},
		"c1": Color(0.07, 0.34, 0.93), "c2": Color(0.92, 0.53, 0.28), "rim": Color(0.34, 0.53, 0.96)},
	# Planet Kristallplanet (Level 71–80)
	{"name": "Rosenkristalle", "kinds": ["schleimling", "zombie", "panzerkaefer", "schleimmutter"],
		"prefix": "Rosen-", "tint": Color(1.30, 0.75, 1.10),
		"boss_looks": {"schleimmutter": "juwelen_schnecke"}, "monster_looks": {"schleimling": "rosen_schleimling", "zombie": "rosen_zombie", "panzerkaefer": "rosen_panzerkaefer"},
		"monster_names": {"schleimling": ["Glitzerling", "Glitzerlinge"], "zombie": ["Rosenritter", "Rosenritter"], "panzerkaefer": ["Juwelenkäfer", "Juwelenkäfer"], "schleimmutter": ["Juwelenschnecke", "Juwelenschnecken"]},
		"c1": Color(0.93, 0.07, 0.62), "c2": Color(0.28, 0.92, 0.32), "rim": Color(0.96, 0.34, 0.74)},
	{"name": "Glitzerschlucht", "kinds": ["krabbler", "tentakler", "brecher", "koloss"],
		"prefix": "Glitzer-", "tint": Color(1.15, 1.00, 1.35),
		"boss_looks": {"koloss": "edelstein_golem"}, "monster_looks": {"krabbler": "glitzer_krabbler", "tentakler": "glitzer_tentakler", "brecher": "glitzer_brecher"},
		"monster_names": {"krabbler": ["Glitzerwicht", "Glitzerwichte"], "tentakler": ["Facettenfalter", "Facettenfalter"], "brecher": ["Goldbrecher", "Goldbrecher"], "koloss": ["Edelsteingolem", "Edelsteingolems"]},
		"c1": Color(0.44, 0.07, 0.93), "c2": Color(0.84, 0.92, 0.28), "rim": Color(0.60, 0.34, 0.96)},
	# Planet Sturmriese (Level 81–90)
	{"name": "Wolkenwirbel", "kinds": ["schleimling", "tentakler", "brecher", "schleimmutter"],
		"prefix": "Sturm-", "tint": Color(1.20, 1.15, 0.70),
		"boss_looks": {"schleimmutter": "sturm_wolke"}, "monster_looks": {"schleimling": "sturm_schleimling", "tentakler": "sturm_tentakler", "brecher": "sturm_brecher"},
		"monster_names": {"schleimling": ["Gewittertropfen", "Gewittertropfen"], "tentakler": ["Sturmflügler", "Sturmflügler"], "brecher": ["Donnerbrecher", "Donnerbrecher"], "schleimmutter": ["Sturmwolke", "Sturmwolken"]},
		"c1": Color(0.93, 0.84, 0.07), "c2": Color(0.28, 0.54, 0.92), "rim": Color(0.96, 0.90, 0.34)},
	{"name": "Blitzfront", "kinds": ["krabbler", "zombie", "panzerkaefer", "koloss"],
		"prefix": "Blitz-", "tint": Color(0.85, 1.00, 1.35),
		"boss_looks": {"koloss": "donner_riese"}, "monster_looks": {"krabbler": "blitz_krabbler", "zombie": "blitz_zombie", "panzerkaefer": "blitz_panzerkaefer"},
		"monster_names": {"krabbler": ["Funkenwicht", "Funkenwichte"], "zombie": ["Blitzläufer", "Blitzläufer"], "panzerkaefer": ["Donnerpanzer", "Donnerpanzer"], "koloss": ["Donnerriese", "Donnerriesen"]},
		"c1": Color(0.07, 0.33, 0.93), "c2": Color(0.92, 0.54, 0.28), "rim": Color(0.34, 0.52, 0.96)},
	# Planet Schrottwelt (Level 91–100)
	{"name": "Schrotthalden", "feature": "mechaniker_bot", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Schrott-", "tint": Color(1.25, 0.85, 0.60),
		"boss_looks": {"koloss": "schrott_koloss"}, "monster_looks": {"krabbler": "schrott_krabbler", "zombie": "schrott_zombie", "brecher": "schrott_brecher"},
		"monster_names": {"krabbler": ["Schrottwicht", "Schrottwichte"], "zombie": ["Rostschlurfer", "Rostschlurfer"], "brecher": ["Schrottbrecher", "Schrottbrecher"], "koloss": ["Schrottkoloss", "Schrottkolosse"]},
		"c1": Color(0.93, 0.40, 0.07), "c2": Color(0.28, 0.87, 0.92), "rim": Color(0.96, 0.58, 0.34)},
	{"name": "Robo-Fabrik", "feature": "mechaniker_bot", "kinds": ["schleimling", "tentakler", "panzerkaefer", "schleimmutter"],
		"prefix": "Robo-", "tint": Color(0.85, 0.95, 1.10),
		"boss_looks": {"schleimmutter": "fabrik_mutter"}, "monster_looks": {"schleimling": "robo_schleimling", "tentakler": "robo_tentakler", "panzerkaefer": "robo_panzerkaefer"},
		"monster_names": {"schleimling": ["Federbot", "Federbots"], "tentakler": ["Drohnenflügler", "Drohnenflügler"], "panzerkaefer": ["Panzerroboter", "Panzerroboter"], "schleimmutter": ["Fabrikmutter", "Fabrikmütter"]},
		"c1": Color(0.07, 0.41, 0.93), "c2": Color(0.92, 0.47, 0.28), "rim": Color(0.34, 0.59, 0.96)},
	# Planet Wolkenstadt (Level 101–110)
	{"name": "Himmelsbrücken", "feature": "ballonfahrer", "kinds": ["krabbler", "tentakler", "brecher", "koloss"],
		"prefix": "Himmels-", "tint": Color(1.15, 1.15, 1.25),
		"boss_looks": {"koloss": "greifen_waechter"}, "monster_looks": {"krabbler": "himmel_krabbler", "tentakler": "himmel_tentakler", "brecher": "himmel_brecher"},
		"monster_names": {"krabbler": ["Federwicht", "Federwichte"], "tentakler": ["Himmelsflatterer", "Himmelsflatterer"], "brecher": ["Wolkenwächter", "Wolkenwächter"], "koloss": ["Greifenwächter", "Greifenwächter"]},
		"c1": Color(0.07, 0.07, 0.93), "c2": Color(0.92, 0.73, 0.28), "rim": Color(0.34, 0.34, 0.96)},
	{"name": "Goldene Türme", "feature": "ballonfahrer", "kinds": ["schleimling", "zombie", "panzerkaefer", "schleimmutter"],
		"prefix": "Gold-", "tint": Color(1.30, 1.10, 0.60),
		"boss_looks": {"schleimmutter": "wolken_eule"}, "monster_looks": {"schleimling": "turm_schleimling", "zombie": "turm_zombie", "panzerkaefer": "turm_panzerkaefer"},
		"monster_names": {"schleimling": ["Glockling", "Glocklinge"], "zombie": ["Turmwächter", "Turmwächter"], "panzerkaefer": ["Turmpanzer", "Turmpanzer"], "schleimmutter": ["Wolkeneule", "Wolkeneulen"]},
		"c1": Color(0.93, 0.68, 0.07), "c2": Color(0.28, 0.65, 0.92), "rim": Color(0.96, 0.79, 0.34)},
	# Planet Sporenwelt (Level 111–120)
	{"name": "Pilzwald", "kinds": ["schleimling", "tentakler", "panzerkaefer", "schleimmutter"],
		"prefix": "Pilz-", "tint": Color(1.30, 0.80, 0.50),
		"boss_looks": {"schleimmutter": "pilz_koenigin"}, "monster_looks": {"schleimling": "pilz_schleimling", "tentakler": "pilz_tentakler", "panzerkaefer": "pilz_panzerkaefer"},
		"monster_names": {"schleimling": ["Bovistling", "Bovistlinge"], "tentakler": ["Sporenflatterer", "Sporenflatterer"], "panzerkaefer": ["Morchelpanzer", "Morchelpanzer"], "schleimmutter": ["Pilzkönigin", "Pilzköniginnen"]},
		"c1": Color(0.93, 0.39, 0.07), "c2": Color(0.28, 0.87, 0.92), "rim": Color(0.96, 0.57, 0.34)},
	{"name": "Sporennebel", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Sporen-", "tint": Color(0.60, 1.25, 1.15),
		"boss_looks": {"koloss": "pilz_riese"}, "monster_looks": {"krabbler": "sporen_krabbler", "zombie": "sporen_zombie", "brecher": "sporen_brecher"},
		"monster_names": {"krabbler": ["Sporenwicht", "Sporenwichte"], "zombie": ["Myzelwandler", "Myzelwandler"], "brecher": ["Schwammbrecher", "Schwammbrecher"], "koloss": ["Pilzriese", "Pilzriesen"]},
		"c1": Color(0.07, 0.93, 0.79), "c2": Color(0.92, 0.28, 0.57), "rim": Color(0.34, 0.96, 0.87)},
	# Planet Geistermond (Level 121–130). Planeten 13–15 seit 02.12.2026 mit eigenen Figuren (tools/monster/geistermond*.py,
	# tempelplanet.py, schlund*.py): je Planet drei Monster und ein Boss für die zweite Welt; die erste Welt hat seit 17.12.2026
	# eigene Monster und einen Kinderboss.
	{"name": "Mondruinen", "kinds": ["krabbler", "tentakler", "brecher", "koloss"],
		"prefix": "Mond-", "tint": Color(0.75, 1.10, 1.10),
		# seit 17.12.2026 eigene Monster und ein Kinderboss (60 % Leben, „boss_hp“), damit sich die beiden Welten des
		# Planeten nicht mehr gleichen; der große Mondgeist wartet in Welt 26 (Vorlage_Raw/Kinderbosse_v1)
		"boss_hp": 0.6,
		"boss_looks": {"koloss": "mondgeistchen"}, "monster_looks": {"krabbler": "kerzenwicht", "tentakler": "mondmotte", "brecher": "wasserspeier"},
		"monster_names": {"krabbler": ["Kerzenwicht", "Kerzenwichte"], "tentakler": ["Mondmotte", "Mondmotten"], "brecher": ["Wasserspeier", "Wasserspeier"], "koloss": ["Mondgeistchen", "Mondgeistchen"]},
		"c1": Color(0.07, 0.92, 0.93), "c2": Color(0.92, 0.28, 0.47), "rim": Color(0.34, 0.96, 0.96)},
	{"name": "Geisterhallen", "kinds": ["schleimling", "zombie", "panzerkaefer", "schleimmutter"],
		"prefix": "Geister-", "tint": Color(0.70, 1.25, 1.00),
		"boss_looks": {"schleimmutter": "mond_geist"}, "monster_looks": {"schleimling": "mond_geisterlein", "zombie": "mond_flatterer", "panzerkaefer": "mond_ritter"},
		"monster_names": {"schleimling": ["Geisterlein", "Geisterlein"], "zombie": ["Laternenflatterer", "Laternenflatterer"], "panzerkaefer": ["Steinritter", "Steinritter"], "schleimmutter": ["Mondgeist", "Mondgeister"]},
		"c1": Color(0.07, 0.93, 0.54), "c2": Color(0.92, 0.28, 0.76), "rim": Color(0.34, 0.96, 0.68)},
	# Planet Tempelplanet (Level 131–140)
	{"name": "Tempelschlucht", "feature": "skarabaeus_koenigin", "kinds": ["krabbler", "zombie", "panzerkaefer", "koloss"],
		"prefix": "Tempel-", "tint": Color(1.20, 1.05, 0.75),
		"boss_hp": 0.6,   # Kinderboss seit 17.12.2026, der große Tempelkoloss wartet in Welt 28
		"boss_looks": {"koloss": "tempelkoloesschen"}, "monster_looks": {"krabbler": "goldmuenzling", "zombie": "sphinxkaetzchen", "panzerkaefer": "fackelwaechter"},
		"monster_names": {"krabbler": ["Goldmünzling", "Goldmünzlinge"], "zombie": ["Sphinxkätzchen", "Sphinxkätzchen"], "panzerkaefer": ["Fackelwächter", "Fackelwächter"], "koloss": ["Tempelkolösschen", "Tempelkolösschen"]},
		"c1": Color(0.93, 0.64, 0.07), "c2": Color(0.28, 0.69, 0.92), "rim": Color(0.96, 0.76, 0.34)},
	{"name": "Goldenes Heiligtum", "feature": "skarabaeus_koenigin", "kinds": ["schleimling", "tentakler", "brecher", "schleimmutter"],
		"prefix": "Hüter-", "tint": Color(1.30, 1.15, 0.55),
		"boss_looks": {"schleimmutter": "tempel_koloss"}, "monster_looks": {"schleimling": "tempel_skarabaeus", "tentakler": "tempel_maske", "brecher": "tempel_waechter"},
		"monster_names": {"schleimling": ["Skarabäus", "Skarabäen"], "tentakler": ["Maskenflieger", "Maskenflieger"], "brecher": ["Steinwächter", "Steinwächter"], "schleimmutter": ["Tempelkoloss", "Tempelkolosse"]},
		"c1": Color(0.93, 0.75, 0.07), "c2": Color(0.28, 0.60, 0.92), "rim": Color(0.96, 0.84, 0.34)},
	# Planet Schwarzes Loch (Level 141–150)
	{"name": "Trümmerfeld", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Trümmer-", "tint": Color(0.90, 0.85, 1.00),
		"boss_hp": 0.6,   # Kinderboss seit 17.12.2026, der große Schlundwächter wartet in Welt 30
		"boss_looks": {"koloss": "schlundwaechterchen"}, "monster_looks": {"krabbler": "kometling", "zombie": "truemmerkrabbe", "brecher": "sternenstaub_golem"},
		"monster_names": {"krabbler": ["Kometling", "Kometlinge"], "zombie": ["Trümmerkrabbe", "Trümmerkrabben"], "brecher": ["Sternenstaub-Golem", "Sternenstaub-Golems"], "koloss": ["Schlundwächterchen", "Schlundwächterchen"]},
		"c1": Color(0.36, 0.07, 0.93), "c2": Color(0.90, 0.92, 0.28), "rim": Color(0.55, 0.34, 0.96)},
	{"name": "Schlund des Schwarzen Lochs", "kinds": ["krabbler", "tentakler", "panzerkaefer", "koloss"],
		"prefix": "Schlund-", "tint": Color(1.10, 0.60, 1.35),
		"boss_looks": {"koloss": "schlund_waechter"}, "monster_looks": {"krabbler": "schlund_kugel", "tentakler": "schlund_fluegler", "panzerkaefer": "schlund_panzer"},
		"monster_names": {"krabbler": ["Schattenkugel", "Schattenkugeln"], "tentakler": ["Leerenflügler", "Leerenflügler"], "panzerkaefer": ["Sternenpanzer", "Sternenpanzer"], "koloss": ["Schlundwächter", "Schlundwächter"]},
		"c1": Color(0.64, 0.07, 0.93), "c2": Color(0.69, 0.92, 0.28), "rim": Color(0.76, 0.34, 0.96)},
	# Planet Schlangenhöhle (Level 151–160, im Spiel seit 30.11.2026): eigene Monster und Bosse, vom Nutzer freigegeben
	# (tools/monster/schlangennest.py, zauberthron.py, schlangenkoenigin.py, schlangenzauberin.py). „looks_live“: die
	# Monster dieser Welt sind schon im Spiel, auch wenn die Monster der übrigen Welten noch nicht freigegeben sind.
	{"name": "Schlangennest", "kinds": ["schleimling", "tentakler", "panzerkaefer", "schleimmutter"],
		"prefix": "Nest-", "tint": Color(0.85, 0.60, 1.20), "looks_live": true,
		"boss_looks": {"schleimmutter": "schlangen_koenigin"}, "monster_looks": {"schleimling": "nest_schleimling", "tentakler": "nest_tentakler", "panzerkaefer": "nest_panzerkaefer"},
		"monster_names": {"schleimling": ["Schlüpfling", "Schlüpflinge"], "tentakler": ["Haubenflatterer", "Haubenflatterer"], "panzerkaefer": ["Schuppenpanzer", "Schuppenpanzer"], "schleimmutter": ["Schlangenkönigin", "Schlangenköniginnen"]},
		"c1": Color(0.55, 0.12, 0.85), "c2": Color(0.95, 0.35, 0.85), "rim": Color(0.80, 0.40, 0.96)},
	{"name": "Thron der Zauberin", "kinds": ["krabbler", "zombie", "brecher", "koloss"],
		"prefix": "Thron-", "tint": Color(0.80, 0.55, 1.25), "looks_live": true,
		"boss_looks": {"koloss": "schlangen_zauberin"}, "monster_looks": {"krabbler": "thron_krabbler", "zombie": "thron_zombie", "brecher": "thron_brecher"},
		"monster_names": {"krabbler": ["Haubenwicht", "Haubenwichte"], "zombie": ["Zirkelzischer", "Zirkelzischer"], "brecher": ["Thronwächter", "Thronwächter"], "koloss": ["Schlangenzauberin", "Schlangenzauberinnen"]},
		"c1": Color(0.45, 0.10, 0.75), "c2": Color(0.98, 0.78, 0.30), "rim": Color(0.90, 0.45, 0.95)},
]
const LEVELS_PER_WORLD := 5
## Namen der Level, je Welt fünf (das fünfte ist der Boss und nennt den Boss, der dort wirklich kommt; teilen sich zwei
## Welten einen Boss, nennt ihn die erste beim Namen und die zweite umschreibt ihn).
const LEVEL_NAMES := [
	["Erster Kontakt", "Glibber im Gang", "Tentakel-Alarm", "Panzer im Schleim", "Die Schleimmutter"],
	["Stille Kolonie", "Schlurfende Schatten", "Krabbelnde Flut", "Die Brecher kommen", "Der Koloss erwacht"],
	["Eisiger Empfang", "Frostnebel", "Gefrorene Tentakel", "Kristallpanzer", "Der Frost-Yeti"],
	["Glühender Boden", "Ascheregen", "Feuerläufer", "Magmabrecher", "Der Magma-Golem"],
	["Blubbernde Tümpel", "Sumpfgas", "Moorzombies", "Giftpanzer", "Die Giftkröte"],
	["Funkelnder Eingang", "Spiegelgänge", "Schwebende Tentakel", "Kristallbrecher", "Der Kristallkäfer"],
	["Sandsturm", "Dünenläufer", "Glühende Mittagssonne", "Panzer im Sand", "Der Nashorn-Krieger"],
	["Dichter Nebel", "Stimmen im Dunst", "Nebeltentakel", "Unsichtbare Brecher", "Der Nebelgeist"],
	["Lichtloses Tor", "Schattenläufer", "Flüsternde Horde", "Brecher der Dunkelheit", "Das Schattenwesen"],
	["Am Ereignishorizont", "Verzerrte Zeit", "Sturm der Tentakel", "Letzte Verteidigung", "Das Herz des Wurmlochs"],
	["Grünes Dickicht", "Lianenpfad", "Schnappende Blüten", "Panzer im Laub", "Der Urwaldriese"],
	["Über den Wipfeln", "Duftende Falle", "Blütenschwarm", "Brecher im Geäst", "Der Riese erwacht"],
	["Brandung", "Korallengärten", "Tentakel im Riff", "Muschelpanzer", "Die Tiefseekrake"],
	["Abtauchen", "Leuchtende Tiefe", "Druckwelle", "Brecher der Tiefe", "Die Krake aus der Tiefe"],
	["Rosa Funkeln", "Kristallregen", "Gläserne Horde", "Facettenpanzer", "Die Juwelenschnecke"],
	["Schluchteingang", "Spiegelwände", "Glitzertentakel", "Splitterbrecher", "Der Edelsteingolem"],
	["Aufwind", "Wirbelsturm", "Tentakel im Wind", "Donnerbrecher", "Die Sturmwolke"],
	["Erstes Grollen", "Elektrische Luft", "Blitzzombies", "Geladene Panzer", "Der Donnerriese"],
	["Rostige Hügel", "Klappernde Teile", "Schrottzombies", "Brecher aus Blech", "Der Schrottkoloss"],
	["Fließband", "Dampf und Funken", "Greifarme", "Stahlpanzer", "Die Fabrikmutter"],
	["Über den Wolken", "Windige Stege", "Tentakel im Himmel", "Wolkenbrecher", "Der Greifenwächter"],
	["Glänzende Kuppeln", "Turmwache", "Goldener Ansturm", "Goldpanzer", "Die Wolkeneule"],
	["Leuchtende Hüte", "Sporenpfad", "Pilztentakel", "Panzer unterm Hut", "Die Pilzkönigin"],
	["Dichte Sporen", "Husten und Niesen", "Sporenzombies", "Moderbrecher", "Der Pilzriese"],
	["Stille Ruinen", "Kerzenschein", "Mottenflug", "Speier auf der Mauer", "Das Mondgeistchen"],
	["Knarrende Tore", "Flackernde Lichter", "Geisterzug", "Spukpanzer", "Der Mondgeist spukt wieder"],
	["Uralte Stufen", "Rollende Münzen", "Fauchen im Säulengang", "Fackelschein", "Das Tempelkolösschen"],
	["Verborgene Kammer", "Goldene Fallen", "Hüter der Tentakel", "Brecher des Heiligtums", "Der Koloss des Heiligtums"],
	["Treibende Wracks", "Kometenschauer", "Scheren im Schrott", "Sternenstaub", "Das Schlundwächterchen"],
	["Sog", "Gekrümmtes Licht", "Letzter Ansturm", "Panzer am Abgrund", "Der Wächter am Abgrund"],
	["Zerbrochene Schalen", "Zischen im Dunkeln", "Schwarm der Flatterer", "Schuppen aus Stein", "Die Schlangenkönigin"],
	["Stufen zum Thron", "Wichte im Kristall", "Der Zirkel zischt", "Wächter des Throns", "Die Schlangenzauberin"],
]
## Anzahl der Level (Welten × 5). Wächst mit jeder neuen Welt.
const LEVEL_COUNT := 160

# --- Level-Baukasten -------------------------------------------------------------
# Jedes Level entsteht aus wenigen Werten: Lebenskurve (level_hp), Wellenzahl und Mischung
# nach Position in der Welt. Die Gegnerzahl wächst nur mäßig (Handy-Leistung), schwerer wird es
# vor allem über die Lebenspunkte. Level 1–10 behalten ihre abgestimmten Werte.

## Ab hier wächst das Gegnerleben je Level um diesen Faktor (vorher linear).
## (static var statt const, damit das Balance-Labor Werte per --hpg= / --dpsg= ausprobieren kann)
static var HP_GROWTH := 1.055
## Ab Level 11 wächst der Schaden der Gegner mit dem Schild der Station mit, dazu dieser Druck je Level.
static var DPS_GROWTH := 1.035
## Level 21–30 bleiben entspannt (Entscheidung 16.11.2026: auch Spieler ohne Käufe gewinnen fast immer):
## das Leben wächst von Level 20 aus um HP_GROWTH_EASY je Level, der Schaden wie in Level 11–20.
## Der Sprung von Phase 2 kommt erst mit Level 31 (EASY_TO + 1); Level 31+ bleiben unverändert.
const EASY_TO := 30
static var HP_GROWTH_EASY := 1.10
## Boss-Level in diesem Bereich (mehr und gemischtere Wellen): Faktor auf das Leben (Labor 16.11.2026)
static var BOSS_TUNE_EASY := {30: 0.65}
## Zuwachs des Gegnerlebens je Welle in Level 21–30 (sonst 4 %): lange Level bleiben auch für Anfänger schaffbar
static var WAVE_GROWTH_EASY := 0.02
## Ab Level 21 (Spiel-Phase 2) ein spürbarer Sprung, danach wächst es im Gleichschritt mit
## einem Spieler, der regelmäßig aufwertet (abgestimmt mit dem Balance-Labor, docs/BALANCE.md).
const PHASE2_FROM := 21
static var HP_STEP := 6.0   # vorher 10; mit der doppelt langen Bahn treffen Flächenwaffen weniger (Labor 06.11.2026)
static var HP_GROWTH_LATE := 1.01
static var DPS_STEP := 1.6
static var DPS_GROWTH_LATE := 1.0
## Ab Level 51 (Geldphase, Schritt 2) wachsen fast nur noch die Heldenstufen (Profil „Durchschnitt“:
## 0,4 Stufen je Level, +7 % je Stufe); das Gegnerleben wächst hier im Gleichschritt (Balance-Labor).
const PHASE3_FROM := 51
static var HP_STEP3 := 1.28
static var HP_GROWTH_P3 := 1.0355
## Ab diesem Level brauchen Bosse ohne Käufe in der Regel einen Versuch mehr (Konzept, Abschnitt 9).
const HARD_BOSS_FROM := 21
static var HARD_BOSS_HP := 0.8
## Feinabstimmung der Boss-Level (Level -> Faktor auf das Leben aller Gegner dieses Levels).
## Boss-Level haben mehr und gemischtere Wellen; verloren wird meist mitten im Level, nicht am
## Boss. Die Welten sind unterschiedlich, ein gemeinsamer Wert trifft die Zielkurve nicht.
## 130–155 am 08.12.2026 angehoben (docs/BALANCE_LAUF_2026-12-08.md): „durchschnitt“ gewann dort 75–100 % statt 35–55 %.
## 55, 85, 95, 120 am 09.12.2026 angehoben (docs/BALANCE_LAUF_2026-12-09.md): dort 70–96 % statt 35–55 %.
## 18.12.2026 nach dem vollen Lauf mit Boss-Fähigkeiten und Kinderbossen (docs/BALANCE_LAUF_2026-12-18.md): zu schwere Bosse
## (35, 90, 95, 105, 130–155) gesenkt, zu leichte (60–85, 110, 115) angehoben; danach zweite Runde nach dem Bestätigungslauf.
## 46–49 am 18.12.2026 gesenkt (docs/BALANCE_LAUF_2026-12-18.md, Nachtrag): Welt 10 hat als „leichte“ Gegner Tentakler
## (95 Leben statt etwa 30) und den Ausgleich world_hp_norm erst ab Level 51; „durchschnitt“ gewann 47 und 49 nie.
## 134, 135 am 21.12.2026 gesenkt (docs/BALANCE_LAUF_2026-12-20.md): „durchschnitt“ gewann 134 nie, „sparsam“ 135 auch
## mit vollem Rückenwind nicht.
## 153, 154 am 22.12.2026 gesenkt: „sparsam“ gewann 154 auch mit vollem Rückenwind nicht (Welt 31 insgesamt zu stark).
static var BOSS_TUNE := {24: 0.7, 25: 0.7, 30: 0.85,
	31: 3.48, 32: 2.14, 33: 2.57, 34: 2.19, 35: 1.57, 36: 4.82, 37: 3.46, 38: 2.87, 39: 1.93, 40: 2.6, 41: 2.7, 42: 3.03,
	43: 1.99, 44: 1.88, 45: 1.82, 46: 1.46, 47: 1.25, 48: 1.26, 49: 1.13, 50: 1.15, 51: 3.49, 52: 3.55, 53: 2.79, 54: 2.39,
	55: 3.15, 56: 3.54, 57: 3.12, 58: 2.61, 59: 2.5, 60: 3.18, 61: 6.31, 62: 3.89, 63: 2.88, 64: 2.77, 65: 2.98, 66: 10.57,
	67: 6.85, 68: 5.08, 69: 4.46, 70: 4.94, 71: 4.61, 72: 3.75, 73: 2.69, 74: 2.04, 75: 2.11, 76: 7.71, 77: 6.28, 78: 5,
	79: 4.31, 80: 3.09, 81: 2.32, 82: 1.77, 83: 1.81, 84: 1.48, 85: 2.21, 86: 3.34, 87: 2.08, 88: 2.03, 89: 1.94, 90: 1.52,
	91: 1.6, 92: 1.38, 93: 1.03, 94: 1.21, 95: 1.23, 96: 2.29, 97: 1.22, 98: 1.6, 99: 1.39, 100: 1.72, 101: 2.91, 102: 2.09,
	103: 2.06, 104: 1.67, 105: 1.28, 106: 3.31, 107: 3.26, 108: 2.78, 109: 2.96, 110: 3.68, 111: 11.19, 112: 4.44, 113: 4.88, 114: 4.15,
	115: 3.28, 116: 2.37, 117: 2.27, 118: 1.24, 119: 1.45, 120: 1.94, 121: 2.44, 122: 1.78, 123: 1.38, 124: 1.2, 125: 1.76, 126: 2.21,
	127: 1.92, 128: 1.51, 129: 1.22, 130: 1.51, 131: 1.21, 132: 1.14, 133: 0.78, 134: 0.84, 135: 1.31, 136: 3.04, 137: 2.84, 138: 1.16,
	139: 1.64, 140: 2.21, 141: 5.16, 142: 3.39, 143: 1.97, 144: 1.43, 145: 2.34, 146: 4.04, 147: 3.23, 148: 2.18, 149: 1.57, 150: 2.48,
	151: 2.23, 152: 2.57, 153: 1.47, 154: 1.08, 155: 1.81, 156: 7.8, 157: 5.3, 158: 2, 159: 1.16, 160: 1.23}


static func world_of(level: int) -> int:
	return clampi((level - 1) / LEVELS_PER_WORLD, 0, WORLDS.size() - 1)


static func level_name(level: int) -> String:
	var w := world_of(level)
	if w >= LEVEL_NAMES.size():
		return ""
	return LEVEL_NAMES[w][(level - 1) % LEVELS_PER_WORLD]


static func world_name(level: int) -> String:
	return WORLDS[world_of(level)]["name"]


static func is_boss_level(level: int) -> bool:
	return level % LEVELS_PER_WORLD == 0


## Färbung der Gegner dieser Welt (Weiß = Originalfarben).
static func world_tint(level: int, kind := "") -> Color:
	if kind != "" and bool(ENEMIES.get(kind, {}).get("own_look", false)):
		return Color(1, 1, 1)
	return WORLDS[world_of(level)].get("tint", Color(1, 1, 1))


## Bosse je Welt (Wunsch 22.11.2026): eigene Aufsätze statt nur Färbung, gebaut mit tools/bosse/boss_aufsatz.py.
## Im Spiel seit dem 30.11.2026 (Wunsch des Nutzers: „die aktualisierten Bosse“). Welten, deren Boss-Modell noch
## nicht gebaut ist (Donnerriese, Greifenwächter, Wolkeneule, Pilzkönigin), zeigen weiter den eingefärbten Boss.
const BOSS_LOOKS_LIVE := true
static var test_boss_looks := false


## Labor (--boss-aussehen=<look>): dieses Aussehen für jeden Boss, auch wenn es noch keiner Welt zugeordnet ist
static var test_boss_look := ""


static func boss_look(level: int, kind: String) -> String:
	if test_boss_look != "" and ENEMIES[kind]["tier"] == "boss":
		return test_boss_look
	if not (BOSS_LOOKS_LIVE or test_boss_looks):
		return ""
	return str(WORLDS[world_of(level)].get("boss_looks", {}).get(kind, ""))


## Monster je Welt (Wunsch 25.11.2026): eigene leichte, mittlere und starke Monster im Stil des Bosses der Welt statt
## eingefärbter Kopien (tools/monster/monster_aufsatz.py, Modelle in enemies_v2/monster/). Werte bleiben die der
## Grundart. Im Spiel seit 01.12.2026 (vom Nutzer in den Mockups „Monster je Welt“ verglichen und kommentiert, alle
## Kommentare umgesetzt); Modelle unter models/enemies_v2/monster/, mit tools/modelle_verkleinern.py auf 5 000 / 7 000 /
## 9 000 Dreiecke (leicht / mittel / stark) gebracht.
const MONSTER_LOOKS_LIVE := true
static var test_monster_looks := false


static func monster_looks_on() -> bool:
	return MONSTER_LOOKS_LIVE or test_monster_looks


## Sind die eigenen Monster der Welt dieses Levels im Spiel? (alle freigegeben oder die Welt trägt „looks_live“)
static func monster_looks_live(level: int) -> bool:
	return monster_looks_on() or bool(WORLDS[world_of(level)].get("looks_live", false))


## Labor (--monster-aussehen=art:look,…): diese Aussehen statt denen der Welt, auch ohne Weltzuordnung (Prüfbilder)
static var test_looks := {}


## Aussehen eines Gegners in der Welt dieses Levels: eigener Boss oder eigenes Monster, leer = Grundmodell
static func enemy_look(level: int, kind: String) -> String:
	if test_looks.has(kind):
		return str(test_looks[kind])
	var b := boss_look(level, kind)
	if b != "" or not monster_looks_live(level):
		return b
	return str(WORLDS[world_of(level)].get("monster_looks", {}).get(kind, ""))


## Gegnerarten der Welt dieses Levels (leicht, mittel, stark, Boss). Mit dem Prüf-Schalter --neue-monster
## die neuen, noch nicht freigegebenen Gegner („kinds_neu“).
static func world_kinds(level: int) -> Array:
	var w: Dictionary = WORLDS[world_of(level)]
	if Models.test_new and w.has("kinds_neu"):
		return w["kinds_neu"]
	return w["kinds"]


## Name eines Gegners in der Welt dieses Levels (mit Vorsilbe der Welt).
static func enemy_name(kind: String, level: int, plural := false) -> String:
	var w: Dictionary = WORLDS[world_of(level)]
	var d: Dictionary = ENEMIES[kind]
	if d["tier"] == "boss":
		# Boss mit eigenem Modell: sein eigener Name; fehlt das Modell noch, bleibt der eingefärbte Boss mit Vorsilbe
		var bl := boss_look(level, kind)
		var bn: Array = w.get("boss_name", w.get("monster_names", {}).get(kind, []))
		if bl != "" and Models.has_look(bl) and bn.size() == 2:
			return str(bn[1] if plural else bn[0])
	else:
		var own: Array = w.get("monster_names", {}).get(kind, []) if monster_looks_live(level) else []
		if own.size() == 2:
			return str(own[1] if plural else own[0])
	var n: String = d["plural"] if plural else d["name"]
	var prefix: String = "" if bool(d.get("own_look", false)) else WORLDS[world_of(level)].get("prefix", "")
	return prefix + n if prefix == "" else prefix + n.substr(0, 1).to_upper() + n.substr(1)


## Challenge: Kiste des laufenden Kampfes (ChallengeData, 0 = keine). Bestimmt die Zahl der Wellen und Feature-Monster;
## gesetzt in Battle.setup und dort bei jedem anderen Kampf wieder gelöscht.
static var challenge := 0


static func waves_in_level(level: int) -> int:
	if challenge > 0:
		return mini(int(ChallengeData.WAVES[challenge]), classic_waves(level))
	if short_waves:
		return mini(int(SW_WAVES[(level - 1) % LEVELS_PER_WORLD]), classic_waves(level))
	return classic_waves(level)


## Wellen im bisherigen Ablauf (6–13 je Level)
static func classic_waves(level: int) -> int:
	return 5 + (level - 1) % LEVELS_PER_WORLD + 1 + mini(world_of(level), 3)


## Kürzere Level (seit 0.10.41, Labor 20./21.11.2026): weniger Wellen, die Steigerung bleibt dieselbe. Die
## Zwischenwellen werden ausgedünnt, die letzte Welle bleibt die große Schlusswelle (mit dem Boss im Boss-Level).
## Ziel bei x2: normale Level im Schnitt etwa 2:30, Boss-Level etwa 3:00, keines mehr als 20 % darüber.
## Labor: --wellen-alt = bisheriger Ablauf (6–13 Wellen, 10 s), --wellen-neu=w9/9/8/8/7,p6,hp0.8,bhp0.75 zum Abstimmen.
static var short_waves := true
## Wellen je Level in der Welt: Level 1–4 der Welt, Boss-Level (nie mehr als bisher, Welt 1 steigt langsam an)
static var SW_WAVES: Array = [9, 9, 8, 8, 7]
## Höchstens so viele Sekunden bis zur nächsten Welle, wenn noch Gegner übrig sind (bisher 10)
static var SW_PAUSE := 6.0
## Ausgleich für das Gegnerleben in normalen Leveln und in Boss-Leveln: weniger Wellen heißt weniger Karten je Kampf,
## mit diesen Werten bleibt die Siegquote wie vorher (Labor 21.11.2026, 600 Kämpfe)
static var SW_HP := 0.8
static var SW_BOSS_HP := 0.75
## Der Boss selbst zusätzlich: vor ihm hat man weniger Karten gewählt als früher (7 statt 13)
static var SW_BOSS_UNIT := 0.8
## Feinabstimmung einzelner Level mit den kürzeren Wellen (zusätzlich zu BOSS_TUNE), Labor 21.11.2026
static var SW_TUNE := {35: 0.85}


## Welle im bisherigen Ablauf, deren Gegner und Leben diese Welle bekommt
static func source_wave(level: int, wave: int) -> int:
	if not short_waves:
		return wave
	var n := waves_in_level(level)
	var old := classic_waves(level)
	if n <= 1 or n >= old:
		return wave
	return 1 + roundi(float(wave - 1) * float(old - 1) / float(n - 1))


## Längste Wartezeit bis zur nächsten Welle, solange noch mehr als zwei Gegner unterwegs sind. Vor der Schlusswelle
## bleibt es bei 10 s: sonst trifft sie auf die Reste der Welle davor (Labor 21.11.2026: verlorene Boss-Level fielen
## alle in der Schlusswelle).
static func wave_pause(before_final := false) -> float:
	return 10.0 if before_final or not short_waves else SW_PAUSE


## Etwas schwerer ab Level 36 (Wunsch des Nutzers vom 01.12.2026: Balance-Lauf zeigte ab Level 40 fast nur Siege des
## Profils „durchschnitt“). Gegnerleben im Abenteuer steigt von Level 36 bis 45 gleichmäßig auf das HARDEN-fache und
## bleibt danach dabei. Nur im Abenteuer (easy = true), der Multiplayer hat seine eigene Abstimmung. Labor: --haerter=x
const HARDEN_FROM := 36
const HARDEN_RAMP := 10
## 1,5 seit 01.12.2026: Siegquote „durchschnitt“ Level 40–150 von etwa 95 % auf etwa 74 % (2,0 wären etwa 46 %)
static var HARDEN := 1.5


## Level 11–30 ziehen langsam an (Vorgabe 22.12.2026: „ab Level 11 langsam anziehen, aber wirklich sehr langsam“): Faktor auf
## das Leben der Gegner, nur im Abenteuer
static var EARLY_TUNE := {
	11: 1.05, 12: 1.1, 13: 1.15, 14: 1.2, 15: 1.25, 16: 1.3, 17: 1.35, 18: 1.4, 19: 1.45, 20: 1.5, 21: 1.75, 22: 2,
	23: 2.25, 24: 2.5, 25: 2.75, 26: 3.05, 27: 3.35, 28: 3.65, 29: 3.95, 30: 4.2}


## Kraftfeld (23.12.2026, docs/BALANCE_LAUF_2026-12-23.md): Ab Level 31 tragen alle Monster außer dem Boss ein Kraftfeld. Es
## lässt höchstens FIELD_BURST × Rate ihres Lebens auf einmal und danach die Rate je Sekunde durch, der Rest prallt ab.
## Dafür haben sie weniger Leben (FIELD_HP). Gilt für alle Spieler gleich. Labor: Mehr Leben allein traf zuerst die
## Schwachen, der Vorsprung der Heldenstufen ist etwa vierfach. --kraftfeld=ab,rate,stoß,leben zum Abstimmen (ab 999 = aus)
static var FIELD_FROM := 31
static var FIELD_BURST := 1.54
static var FIELD_HP := 0.4
## Rate je Level aus dem Labor; FIELD_RATE_FIXED > 0 gilt stattdessen für alle Level (nur Labor)
static var FIELD_RATE_FIXED := 0.0
static var FIELD_RATES := {
	31: 0.253, 32: 0.215, 33: 0.229, 34: 0.259, 35: 0.301, 36: 0.2, 37: 0.205, 38: 0.2, 39: 0.212, 40: 0.231, 41: 0.306, 42: 0.314,
	43: 0.307, 44: 0.386, 45: 0.46, 46: 0.293, 47: 0.35, 48: 0.38, 49: 0.381, 50: 0.406, 51: 0.292, 52: 0.331, 53: 0.279, 54: 0.424,
	55: 0.437, 56: 0.325, 57: 0.307, 58: 0.323, 59: 0.402, 60: 0.408, 61: 0.264, 62: 0.204, 63: 0.213, 64: 0.235, 65: 0.208, 66: 0.202,
	67: 0.2, 68: 0.233, 69: 0.24, 70: 0.209, 71: 0.232, 72: 0.244, 73: 0.26, 74: 0.243, 75: 0.246, 76: 0.245, 77: 0.228, 78: 0.243,
	79: 0.251, 80: 0.234, 81: 0.212, 82: 0.238, 83: 0.262, 84: 0.399, 85: 0.361, 86: 0.209, 87: 0.2, 88: 0.213, 89: 0.258, 90: 0.233,
	91: 0.34, 92: 0.332, 93: 0.315, 94: 0.394, 95: 0.383, 96: 0.225, 97: 0.225, 98: 0.26, 99: 0.252, 100: 0.254, 101: 0.351, 102: 0.383,
	103: 0.456, 104: 0.454, 105: 0.56, 106: 0.274, 107: 0.304, 108: 0.308, 109: 0.352, 110: 0.341, 111: 0.221, 112: 0.245, 113: 0.278, 114: 0.309,
	115: 0.284, 116: 0.269, 117: 0.304, 118: 0.249, 119: 0.343, 120: 0.369, 121: 0.498, 122: 0.537, 123: 0.552, 124: 0.511, 125: 0.476, 126: 0.484,
	127: 0.628, 128: 0.516, 129: 0.598, 130: 0.623, 131: 0.29, 132: 0.314, 133: 0.309, 134: 0.396, 135: 0.39, 136: 0.228, 137: 0.246, 138: 0.217,
	139: 0.252, 140: 0.269, 141: 0.334, 142: 0.362, 143: 0.423, 144: 0.5, 145: 0.448, 146: 0.395, 147: 0.38, 148: 0.405, 149: 0.434, 150: 0.526,
	151: 0.228, 152: 0.319, 153: 0.262, 154: 0.288, 155: 0.349, 156: 0.203, 157: 0.227, 158: 0.231, 159: 0.281, 160: 0.233}


static func has_field(level: int) -> bool:
	return level >= FIELD_FROM


static func field_rate(level: int) -> float:
	return FIELD_RATE_FIXED if FIELD_RATE_FIXED > 0.0 else float(FIELD_RATES.get(level, 0.3))


static func harden(level: int) -> float:
	var t := clampf(float(level - HARDEN_FROM + 1) / float(HARDEN_RAMP), 0.0, 1.0)
	return 1.0 + (HARDEN - 1.0) * t


## Grundleben der Gegner in diesem Level (1 = Level 1). easy = false: ohne die entspannten Level 21–30
## (der Multiplayer ist auf die bisherige Kurve abgestimmt, mp_data.gd).
static func level_hp(level: int, easy := true) -> float:
	return _level_hp(level, easy) * (harden(level) * trait_ease(level) * float(EARLY_TUNE.get(level, 1.0)) if easy else 1.0)


## Ausgleich für die Monster-Eigenschaften und Boss-Fähigkeiten (Paket 2, 17.12.2026): ab Welt 7 haben die Monster
## weniger Leben, weil sie mehr können. Labor: Siegquote „durchschnitt“ sonst weit unter dem Stand davor.
const TRAIT_EASE_FROM := 31
const TRAIT_EASE_LATE := 101
static var TRAIT_EASE := 0.8
static var TRAIT_EASE_P3 := 0.6


static func trait_ease(level: int) -> float:
	if level < TRAIT_EASE_FROM:
		return 1.0
	return TRAIT_EASE_P3 if level >= TRAIT_EASE_LATE else TRAIT_EASE


static func _level_hp(level: int, easy := true) -> float:
	if level <= 10:
		return 1.0 + 0.2 * (level - 1)
	if level < PHASE2_FROM:
		return 2.8 * pow(HP_GROWTH, level - 10)
	if easy and level <= EASY_TO:
		return 2.8 * pow(HP_GROWTH, PHASE2_FROM - 11) * pow(HP_GROWTH_EASY, level - PHASE2_FROM + 1) \
			* float(BOSS_TUNE_EASY.get(level, 1.0))
	var late := pow(HP_GROWTH_LATE, mini(level, PHASE3_FROM - 1) - PHASE2_FROM)
	if level >= PHASE3_FROM:
		late *= HP_STEP3 * pow(HP_GROWTH_P3, level - PHASE3_FROM + 1) * world_hp_norm(level)
		if is_boss_level(level):
			# Boss-Level haben mehr und gemischtere Wellen; je später, desto mehr Ausgleich (Labor)
			late *= clampf(0.78 - 0.0022 * (level - 60), 0.55, 0.78)
	return 2.8 * pow(HP_GROWTH, PHASE2_FROM - 11) * HP_STEP * late * float(BOSS_TUNE.get(level, 1.0))


## Ab Level 51: gleicht aus, dass manche Gegnerarten von Haus aus mehr Leben haben (z. B. Krabbler,
## Zombie, Brecher gegenüber Schleimling, Tentakler, Panzerkäfer), damit keine Welt aus der Reihe fällt.
static func world_hp_norm(level: int) -> float:
	var k: Array = world_kinds(level)
	var hp := 0.5 * float(ENEMIES[k[0]]["hp"]) + 0.35 * float(ENEMIES[k[1]]["hp"]) + 0.15 * float(ENEMIES[k[2]]["hp"])
	var ref := 0.5 * 28.0 + 0.35 * 95.0 + 0.15 * 320.0
	return ref / hp


## Schild der Station in diesem Level (vor Boni).
static func fence_base(level: int) -> float:
	return 1000.0 + 300.0 * (level - 1)


## Schadensfaktor der Gegner: bis Level 10 unverändert, danach wächst er mit dem Schild mit,
## damit Gegner den Schild auch in hohen Leveln gefährden.
static func dps_mult(level: int, easy := true) -> float:
	if level <= 10:
		return 1.0
	var fence := fence_base(level) / fence_base(10)
	if level < PHASE2_FROM or (easy and level <= EASY_TO):
		return fence * pow(DPS_GROWTH, level - 10)
	return fence * pow(DPS_GROWTH, PHASE2_FROM - 11) * DPS_STEP * pow(DPS_GROWTH_LATE, level - PHASE2_FROM)


static func hp_mult(level: int, wave: int) -> float:
	var per_wave := WAVE_GROWTH_EASY if level >= PHASE2_FROM and level <= EASY_TO else 0.04
	var hp := level_hp(level) * (1.0 + per_wave * (source_wave(level, wave) - 1))
	if has_field(level):
		hp *= FIELD_HP
	if short_waves:
		hp *= (SW_BOSS_HP if is_boss_level(level) else SW_HP) * float(SW_TUNE.get(level, 1.0))
	return hp


## Zusätzlicher Lebensfaktor für den Boss dieses Levels.
static func boss_hp(level: int) -> float:
	return HARD_BOSS_HP if level >= HARD_BOSS_FROM else 1.0


## Lebensfaktor des Bosses dieser Welt im Abenteuer (Kinderbosse der Welten 25, 27, 29: 0,6)
static func world_boss_hp(level: int) -> float:
	return float(WORLDS[world_of(level)].get("boss_hp", 1.0))


## Feature-Monster der Welt dieses Levels (leer = keins). Balance-Labor: --ohne=feature schaltet sie ab.
static func world_feature(level: int) -> String:
	if MonsterTraits.off.has("feature"):
		return ""
	return str(WORLDS[world_of(level)].get("feature", ""))


## Stellt die Gegner einer Welle zusammen (Art nach Welt, Menge nach Level in der Welt).
static func wave_spawns(level: int, wave_: int) -> Array[String]:
	var list: Array[String] = []
	var kinds: Array = world_kinds(level)
	var lw := (level - 1) % LEVELS_PER_WORLD + 1
	var extra := mini(world_of(level), 2)
	var wave := source_wave(level, wave_)
	var total := classic_waves(level)
	var light := 2 + int(wave * 0.7) + lw + extra
	var mid := 0
	if wave >= 2:
		mid = int((wave - 1) * 0.55 + (lw - 1) * 0.6) + extra
	var heavy := 0
	if (lw >= 2 or extra > 0) and wave >= 3:
		heavy = int((wave - 2) / 3.0)
		if lw >= 4 and wave % 2 == 0:
			heavy += 1
	if wave == total and not is_boss_level(level):
		heavy += 1
	# Feature-Monster der Welt: ersetzt ab Welle 2 einen mittleren (ab Welle 3 einen starken) Gegner, damit die Welle
	# nicht größer wird; höchstens eins je Welle (20.12.2026, vorher zwei in der letzten Welle der Level 4 und 5)
	var feat := world_feature(level)
	var nf := 0
	if feat != "":
		var strong: bool = ENEMIES[feat]["tier"] == "stark"
		var pool := heavy if strong else mid
		if pool > 0 and wave >= (3 if strong else 2):
			nf = mini(pool, 2) if challenge >= ChallengeData.MEDIUM else 1   # Challenge ab „mittel“: mehr davon
			if strong:
				heavy -= nf
			else:
				mid -= nf
	for i in light:
		list.append(kinds[0])
	for i in mid:
		list.append(kinds[1])
	for i in heavy:
		list.append(kinds[2])
	for i in nf:
		list.append(feat)
	list.shuffle()
	if is_boss_level(level) and wave == total:
		list.append(kinds[3])
	return list


## Erfahrung, die für den nächsten Aufstieg nötig ist.
static func xp_needed(levelups_so_far: int) -> int:
	return 10 + levelups_so_far * 6
