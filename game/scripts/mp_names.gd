class_name MpNames
## Kontonamen (docs/WETTBEWERB.md, 3. „Kontoname“, Entscheidung 16.11.2026): Regeln, die ein selbst gewählter Name
## erfüllen muss, und zufällige Namen aus Wortlisten („Flinker Komet 27“) für alle, die noch keinen gewählt haben,
## und für die Computergegner. Stufe C prüft im Spiel; mit echten Spielern (Stufe D) prüft der Server dieselben Regeln
## noch einmal, damit niemand die Prüfung im Spiel umgehen kann.

const MIN_LEN := 3
const MAX_LEN := 16
const MAX_DIGITS := 4
## Nach dem ersten eigenen Namen darf man ihn höchstens einmal in so vielen Tagen ändern
const CHANGE_DAYS := 30

const MSG_LENGTH := "Der Name braucht 3 bis 16 Zeichen."
const MSG_CHARS := "Erlaubt sind Buchstaben, Ziffern, Leerzeichen und Bindestriche."
const MSG_CHAIN := "Bindestriche und Leerzeichen bitte nur einzeln zwischen zwei Wörtern."
const MSG_LETTERS := "Der Name braucht mindestens zwei Buchstaben."
const MSG_DIGITS := "Höchstens vier Ziffern, bitte."
const MSG_BAD := "Dieser Name geht leider nicht. Probier einen anderen!"

## Wortlisten für Zufallsnamen. Eigenschaftswörter als Stamm (+er / +e / +es je nach Geschlecht des Hauptworts),
## Hauptwörter nach Geschlecht. Alles kindgerecht und aus dem Bild von Weltraum und Tieren.
const ADJ := ["Flink", "Mutig", "Schnell", "Wild", "Klug", "Kühn", "Froh", "Listig", "Tapfer", "Munter", "Flott",
	"Hell", "Golden", "Stark", "Rasant", "Lustig", "Pfiffig", "Eisern", "Silbern", "Frech", "Zackig",
	"Wendig", "Heiter", "Sonnig", "Schlau", "Treu", "Bunt", "Blau", "Grün", "Mächtig", "Fröhlich", "Kosmisch"]
const NOUN_M := ["Komet", "Stern", "Planet", "Mond", "Meteor", "Pulsar", "Quasar", "Kristall", "Funke", "Falke",
	"Fuchs", "Adler", "Blitz", "Wirbel", "Roboter", "Orbit", "Drache", "Panda", "Tiger", "Pinguin", "Delfin",
	"Otter", "Biber", "Rover", "Luchs", "Igel"]
const NOUN_F := ["Rakete", "Sonne", "Galaxie", "Nova", "Libelle", "Eule", "Katze", "Flamme", "Welle", "Biene",
	"Möwe", "Robbe", "Kapsel", "Sonde", "Spirale", "Wolke", "Lerche"]
const NOUN_N := ["Ufo", "Einhorn", "Licht", "Atom", "Radar", "Pony", "Zebra", "Känguru", "Raumschiff", "Teleskop"]
## Zahlen, die in Zufallsnamen nie vorkommen (Anspielungen)
const SKIP_NUMBERS := [18, 69, 88]

## Sperrliste. Verglichen wird mit einer vereinfachten Form des Namens: klein, ohne Akzente (ä → a), Ziffern als
## Buchstaben (4 → a, 3 → e, 1 → i oder l, 0 → o, 5 → s, 7 → t, 8 → b, 9 → g), ohne Leerzeichen und Bindestriche,
## einmal auch mit zusammengezogenen Doppelbuchstaben („fiiiick“ → „fick“).
## BAD_PART: darf nirgends im Namen stecken (eindeutige Wörter, die in harmlosen Wörtern kaum vorkommen).
const BAD_PART := [
	# Beleidigungen und Schimpfwörter
	"fick", "fotze", "wichs", "hurensohn", "hure", "schlampe", "nutte", "arschloch", "arschgeig", "missgeburt",
	"spast", "schwuchtel", "kanake", "neger", "nigger", "nigga", "fuck", "fck", "shit", "bitch", "whore",
	"slut", "cunt", "asshole", "bastard", "motherf", "wanker", "faggot", "retard", "idiot", "vollpfost", "drecksau",
	"hackfresse", "pisser", "scheis", "scheiss", "kacke", "kackbratze",
	# Erwachsenes
	"porno", "porn", "hentai", "dildo", "penis", "vagina", "titten", "pussy", "erotik", "erotic", "orgasm",
	"onlyfans", "bordell", "stripper", "kondom", "masturb", "blowjob", "vibrator",
	# Gewalt
	"vergewalt", "selbstmord", "suizid", "suicide", "massaker", "terrorist", "amoklauf", "kinderschand",
	"padophil", "paedophil", "pedophil", "murder", "erschiess", "abschlacht", "umbringen",
	# Drogen und Alkohol
	"kokain", "cocaine", "marihuana", "marijuana", "cannabis", "haschisch", "ecstasy", "kiffen", "kiffer",
	"besoffen", "saufen", "wodka", "vodka", "schnaps",
	# Extremismus
	"nazi", "hitler", "nsdap", "1488", "hh88", "holocaust", "wehrmacht", "jihad", "dschihad",
	"taliban", "siegheil",
	# Wirkt wie das Spiel oder seine Mitarbeiter
	"administrator", "support", "moderat", "entwickler", "developer", "offiziell", "official", "gamemaster", "spielleit",
	"kundenservice", "kundendienst", "wurmloch",
	# Persönliche Daten und Kontaktwege
	"whatsapp", "instagram", "tiktok", "snapchat", "telegram", "discord", "youtube", "twitch", "facebook",
	"gmail", "hotmail", "outlook", "icloud", "www", "http", "punktde", "punktcom", "dotcom", "dotde",
]
## BAD_START: darf am Anfang keines Wortes stehen („Arschgesicht“ nein, „Barsch“ ja)
const BAD_START := ["arsch", "wix", "fuk", "fuhrer", "fuehrer", "admin", "insta", "mongo", "rape", "pedo", "killer",
	"mord", "sexy", "horny", "geil", "nackt", "opfer", "behindert", "blod", "bloed", "dumm", "depp", "trottel", "loser", "drogen", "dealer", "terror"]
## BAD_WORD: nur als ganzes Wort gesperrt („Heroin“ nein, „Heroine“ ja; „Anal“ nein, „Analyse“ ja)
const BAD_WORD := ["sex", "anal", "anus", "dick", "cock", "tits", "boobs", "ass", "weed", "joint", "crack", "meth",
	"lsd", "mdma", "koks", "heil", "isis", "kkk", "kz", "ss", "nude", "nudes", "milf", "heroin", "opium",
	"puff", "kill", "mod", "dev", "team", "system", "gm", "service", "staff", "nazis", "69", "420"]


## Name säubern: Ränder ohne Leerzeichen, innen höchstens ein Leerzeichen am Stück
static func clean(name: String) -> String:
	var parts: Array = []
	for p in name.strip_edges().split(" ", false):
		parts.append(p)
	return " ".join(parts)


## Prüft einen Namen; leer = in Ordnung, sonst ein freundlicher Hinweis für die Anzeige.
static func check(name: String) -> String:
	var n := clean(name)
	if n.length() < MIN_LEN or n.length() > MAX_LEN:
		return MSG_LENGTH
	var allowed := RegEx.create_from_string("^[A-Za-zÀ-ÖØ-öø-ÿ0-9 \\-]+$")
	if allowed.search(n) == null:
		return MSG_CHARS
	if n.begins_with("-") or n.ends_with("-") or "--" in n or "- " in n or " -" in n:
		return MSG_CHAIN
	var letters := 0
	var digits := 0
	for c in n:
		if c >= "0" and c <= "9":
			digits += 1
		elif c != " " and c != "-":
			letters += 1
	if letters < 2:
		return MSG_LETTERS
	if digits > MAX_DIGITS:
		return MSG_DIGITS
	if not allowed_content(n):
		return MSG_BAD
	return ""


## Inhalt: Sperrliste, Mitarbeiter-Namen, Kontaktwege, Straße mit Hausnummer
static func allowed_content(name: String) -> bool:
	var low := _plain(name.to_lower())
	# Straße mit Hausnummer („Hauptstr 12“, „Lindenweg 3“)
	var street := RegEx.create_from_string("(str|strasse|weg|gasse|allee|platz)[ \\-]?[0-9]")
	if street.search(low) != null:
		return false
	# Jede Schreibweise einzeln prüfen: wie geschrieben und mit Ziffern als Buchstaben (1 als i und als l)
	for variant in [low, _leet(low, "i"), _leet(low, "l")]:
		var compact: String = variant.replace(" ", "").replace("-", "")
		if _bad_in(compact, BAD_PART, "part"):
			return false
		for w in variant.replace("-", " ").split(" ", false):
			if _bad_in(w, BAD_START, "start") or _bad_in(w, BAD_WORD, "word"):
				return false
	return true


## Steht ein Wort der Liste in s (mode: „part“ irgendwo, „start“ am Anfang, „word“ als ganzes)? Verglichen wird wie
## geschrieben und zusammengezogen („fuuuck“ → „fuck“, „kiiiller“ → „kiler“ = „killer“ zusammengezogen).
## Zusammengezogen vergleicht „part“ nur Listenwörter ohne Doppelbuchstaben (sonst träfe „sonniger“ → „soniger“ ein
## Wort, das gar nicht darin steht); „start“ und „word“ nur, wenn der Name selbst Buchstaben verdoppelt hat (sonst
## wäre „As“ wie „Ass“).
static func _bad_in(s: String, list: Array, mode: String) -> bool:
	var one := _squeeze(s)
	for bad in list:
		var sb := _squeeze(bad)
		match mode:
			"part":
				if bad in s or (sb == bad and bad in one):
					return true
			"start":
				if s.begins_with(bad) or (one != s and one.begins_with(sb)):
					return true
			"word":
				if s == bad or (one != s and one == sb):
					return true
	return false


## Ä → a, ß → ss, Akzente weg
static func _plain(s: String) -> String:
	var map := {"ä": "a", "ö": "o", "ü": "u", "ß": "ss", "à": "a", "á": "a", "â": "a", "ã": "a", "å": "a",
		"æ": "ae", "ç": "c", "è": "e", "é": "e", "ê": "e", "ë": "e", "ì": "i", "í": "i", "î": "i", "ï": "i",
		"ñ": "n", "ò": "o", "ó": "o", "ô": "o", "õ": "o", "ø": "o", "ù": "u", "ú": "u", "û": "u", "ý": "y", "ÿ": "y"}
	var out := ""
	for c in s:
		out += str(map.get(c, c))
	return out


## Ziffern, die wie Buchstaben aussehen, als Buchstaben lesen; „1“ wahlweise als i oder l
static func _leet(s: String, one: String) -> String:
	var map := {"0": "o", "1": one, "3": "e", "4": "a", "5": "s", "7": "t", "8": "b", "9": "g"}
	var out := ""
	for c in s:
		out += str(map.get(c, c))
	return out


## Doppelte Buchstaben zusammenziehen („fiiiick“ → „fick“)
static func _squeeze(s: String) -> String:
	var out := ""
	for c in s:
		if out.is_empty() or out[out.length() - 1] != c:
			out += c
	return out


## Zufälliger Name aus den Wortlisten, z. B. „Flinker Komet 27“ (höchstens 16 Zeichen, erfüllt immer check()).
static func random_name(rng: RandomNumberGenerator = null) -> String:
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.randomize()
	for attempt in 60:
		var g := rng.randi_range(0, 2)
		var nouns: Array = [NOUN_M, NOUN_F, NOUN_N][g]
		var adj: String = ADJ[rng.randi_range(0, ADJ.size() - 1)] + ["er", "e", "es"][g]
		var noun: String = nouns[rng.randi_range(0, nouns.size() - 1)]
		var num := rng.randi_range(2, 99)
		while SKIP_NUMBERS.has(num):
			num = rng.randi_range(2, 99)
		var n := "%s %s %d" % [adj, noun, num]
		if n.length() <= MAX_LEN and check(n) == "":
			return n
	return "Komet %d" % rng.randi_range(100, 999)


## Name eines Computergegners: wie bei echten Spielern teils selbst gewählt (MpData.NAMES), teils zufällig aus den
## Wortlisten (wer noch keinen Namen gewählt hat). Namen aus avoid kommen nicht vor.
static func bot_name(rng: RandomNumberGenerator, avoid: Array = []) -> String:
	for attempt in 40:
		var n: String
		if rng.randf() < 0.55:
			n = MpData.NAMES[rng.randi_range(0, MpData.NAMES.size() - 1)]
		else:
			n = random_name(rng)
		if not avoid.has(n):
			return n
	return random_name(rng)
