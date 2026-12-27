class_name SpaceCards
extends CardPick
## Kartenwahl der Weltraumschlacht im Aussehen der normalen Kartenwahl: neue Stufe (drei Karten) oder ein weiterer Held.
## Karten kommen aus SpaceSim.roll_cards() bzw. sind {"join": Held}.


func _init(cards_: Array, small: String, big: String) -> void:
	super(cards_, 1)
	head_small = small
	head_big = big


func face(c: Dictionary) -> Dictionary:
	var f := {"hero": "", "new": false, "stars": 0, "max": 1, "emblem": "", "meister": "", "slots": -1, "plaque": false}
	if c.has("join"):
		var id := str(c["join"])
		var n := str(SpaceData.HEROES[id]["name"])
		f.merge({"cat": "champion", "new": true, "champ": id, "title": SpaceData.HEROES[id]["weapon"], "short": n,
			"image": "res://ui/heroes2d/%s.png" % id,
			"text": L.t("%s läuft ab jetzt neben dir her und greift mit an. Die nächsten Karten gibt es für alle deine Helden.") % n}, true)
		return f
	var key := str(c["key"])
	var hero := str(c["hero"])
	var d: Array = SpaceData.MOVE[key] if hero == "" else SpaceData.COMMON.get(key, SpaceData.HEROES[hero]["cards"].get(key, []))
	var lvl := int(c["lvl"])
	var txt := SpaceData.card_text(key, lvl + 1, hero)
	if key == "ult" and lvl == 0:
		txt = L.t(txt) + " " + L.t("Du löst sie mit dem Knopf unten rechts aus.")
	var img := "res://ui/arena/%s.svg" % d[2] if hero == "" else KARTEN_DIR + "%s.webp" % d[2]
	f.merge({"cat": c["cat"], "title": d[0], "short": d[0], "hero": hero, "stars": lvl, "max": 1 if key == "heil" else int(d[1]),
		"text": txt, "image": img, "once": key == "heil"}, true)
	return f
