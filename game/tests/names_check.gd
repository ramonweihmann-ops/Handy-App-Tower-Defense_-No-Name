extends Node
## Prüft die Kontonamen (MpNames, Save.account_name …, docs/WETTBEWERB.md 3.):
##   godot --headless --path game -- --namenscheck
## Erlaubte und gesperrte Beispiele (auch Ziffern statt Buchstaben, Doppelbuchstaben, harmlose Wörter, die nur
## ähnlich aussehen), Zufallsnamen, Namen der Computergegner und die Regel für den Namenswechsel.
## Der echte Spielstand bleibt unberührt (eigene Daten, Schreiben aus).
## Ausgabe „NAMENSCHECK ok“ oder „NAMENSCHECK FEHLER …“.

var failed := false

const GOOD := ["Flinker Komet 27", "Luna", "Jörg-Max", "Zoë 2014", "Kilian", "Killian", "Badminton-Bob", "Barsch",
	"Analyse", "Heroine", "Twix", "Kassiopeia", "Sextant", "Dumbo", "Raketen-Rudi", "Ömer", "Max Mustermann",
	"Klasse 4a", "Sternenwolf", "Mia 7", "Ana", "Weltraum-Heldin", "José", "Kapitän Keks", "Assel", "Hassan",
	"Sascha", "Grashüpfer", "Konstantin", "Komet Meteor", "Tom 1999", "Pik As", "Sonniger Mond 4"]
const BAD := {
	"Ab": MpNames.MSG_LENGTH,
	"Ein sehr langer Name": MpNames.MSG_LENGTH,
	"Max_Power": MpNames.MSG_CHARS,
	"max@mail": MpNames.MSG_CHARS,
	"Ich.bin.da": MpNames.MSG_CHARS,
	"Max--Power": MpNames.MSG_CHAIN,
	"-Max": MpNames.MSG_CHAIN,
	"Max -Power": MpNames.MSG_CHAIN,
	"12345": MpNames.MSG_LETTERS,
	"A 1234": MpNames.MSG_LETTERS,
	"Max 12345": MpNames.MSG_DIGITS,
	"Mo 0151 234": MpNames.MSG_DIGITS,
}
## Gesperrt wegen des Inhalts (freundlicher Hinweis MSG_BAD)
const BAD_CONTENT := ["F1ck", "fiiiick", "Arschgesicht", "Admin", "Admin123", "Super Admin", "Support-Team",
	"Moderator", "Hitler", "H1tler", "N4zi", "Hauptstr 12", "Lindenweg 3", "Insta-Lisa", "Sex", "S3x", "Komet 69",
	"Hure", "Schl4mpe", "Kokain", "Kiffer", "Sieg Heil", "Heil", "SS-Mann", "www Seite", "Killer", "Fuuuck", "Sh1t",
	"Team", "Wurmloch", "Nazis", "Arsch", "Kiiiller", "Mörder", "Scheisse", "Scheiße", "Tiktok Tim", "Hh88",
	"Opfer", "Vergewaltiger", "Hurensohn", "Bitch", "Drogendealer", "Kill"]


func _ready() -> void:
	var saved_data: Dictionary = Save.data
	var saved_mode: bool = Save.test_mode
	Save.data = Save.default_data()
	Save.test_mode = false
	Save.no_write = true
	_run()
	Save.data = saved_data
	Save.test_mode = saved_mode
	Save.no_write = false
	print("NAMENSCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("NAMENSCHECK FEHLER: ", msg)


func _run() -> void:
	# 1. Beispiele
	for n in GOOD:
		var r := MpNames.check(n)
		_check(r == "", "„%s“ sollte erlaubt sein (%s)" % [n, r])
	for n in BAD:
		var r := MpNames.check(n)
		_check(r == BAD[n], "„%s“: erwartet „%s“, bekommen „%s“" % [n, BAD[n], r])
	for n in BAD_CONTENT:
		var r := MpNames.check(n)
		_check(r == MpNames.MSG_BAD, "„%s“ sollte gesperrt sein (bekommen „%s“)" % [n, r])
	_check(MpNames.clean("  Flinker   Komet  ") == "Flinker Komet", "Leerzeichen werden nicht bereinigt")

	# 2. Zufallsnamen: immer gültig, höchstens 16 Zeichen, genug Abwechslung
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var seen := {}
	var bad_rand := 0
	for i in 4000:
		var n := MpNames.random_name(rng)
		seen[n] = true
		if MpNames.check(n) != "" or n.length() > MpNames.MAX_LEN:
			bad_rand += 1
			if bad_rand <= 3:
				print("NAMENSCHECK ungültiger Zufallsname: ", n, " ", MpNames.check(n))
	_check(bad_rand == 0, "%d Zufallsnamen ungültig" % bad_rand)
	_check(seen.size() > 2500, "zu wenig Abwechslung: %d verschiedene Zufallsnamen aus 4000" % seen.size())
	# Jede Kombination aus Eigenschaft und Hauptwort ergibt mit einer Zahl einen erlaubten Namen (wenn sie kurz genug ist)
	var combos := 0
	for g in 3:
		var nouns: Array = [MpNames.NOUN_M, MpNames.NOUN_F, MpNames.NOUN_N][g]
		for a in MpNames.ADJ:
			for noun in nouns:
				var n := "%s%s %s 27" % [a, ["er", "e", "es"][g], noun]
				if n.length() <= MpNames.MAX_LEN:
					combos += 1
					_check(MpNames.check(n) == "", "Wortlisten-Name „%s“ wird abgelehnt (%s)" % [n, MpNames.check(n)])
	print("NAMENSCHECK %d Kombinationen aus den Wortlisten passen in 16 Zeichen, %d verschiedene Zufallsnamen" % [combos, seen.size()])

	# 3. Namen der Computergegner halten sich an dieselben Regeln
	for n in MpData.NAMES:
		_check(MpNames.check(n) == "", "Computergegner „%s“ verletzt die Namensregeln (%s)" % [n, MpNames.check(n)])
	var avoid := ["Nebula-Nia", "Kosmo-K"]
	for i in 500:
		var b := MpNames.bot_name(rng, avoid)
		_check(not avoid.has(b), "Computergegner bekommt einen gesperrten Namen: " + b)

	# 4. Spielstand: neuer Spielstand hat einen Zufallsnamen; erster Wechsel frei, danach einmal in 30 Tagen
	var first := Save.account_name()
	_check(MpNames.check(first) == "", "neuer Spielstand ohne gültigen Namen: " + first)
	_check(Save.name_change_block(1000000) == "", "erster Wechsel ist gesperrt")
	_check(Save.set_account_name("Hitler", 1000000) == MpNames.MSG_BAD, "gesperrter Name wird gespeichert")
	_check(Save.account_name() == first, "abgelehnter Name hat den alten überschrieben")
	_check(Save.set_account_name("  Sternen   Pilotin ", 1000000) == "", "gültiger Name wird abgelehnt")
	_check(Save.account_name() == "Sternen Pilotin", "Name nicht bereinigt gespeichert: " + Save.account_name())
	var day := 86400
	_check(Save.name_change_block(1000000 + 29 * day) != "", "zweiter Wechsel schon nach 29 Tagen möglich")
	_check(Save.set_account_name("Mondkind", 1000000 + 29 * day) != "", "zweiter Wechsel nach 29 Tagen gespeichert")
	_check(Save.account_name() == "Sternen Pilotin", "Name trotz Sperre geändert")
	_check(Save.name_change_block(1000000 + 30 * day) == "", "zweiter Wechsel nach 30 Tagen gesperrt")
	_check(Save.set_account_name("Mondkind", 1000000 + 30 * day) == "", "zweiter Wechsel nach 30 Tagen abgelehnt")
	_check(Save.set_account_name("Mondkind", 1000000 + 90 * day) == "Das ist schon dein Name.", "gleicher Name zählt als Wechsel")
	# Alte Spielstände mit dem früheren Standardnamen bekommen einen Zufallsnamen
	Save.data["name"] = "Kommandant"
	Save.data.erase("name_set")
	Save.ensure_account_name()
	_check(Save.account_name() != "Kommandant" and MpNames.check(Save.account_name()) == "", "alter Standardname bleibt stehen")
