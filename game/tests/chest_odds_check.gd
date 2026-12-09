extends Node
## Prüft die Chancen-Fenster der Truhen (ChestOddsBoard.odds):
##   godot --headless --path game -- --chancencheck
## Für jede Truhe: Die Prozente ergeben zusammen 100 %, die Bereiche decken genau die Anzahlen ab, die der Shop verlost
## (MetaData.GOLD_CHEST_PARTS, SILVER_CHEST_PARTS, free_chest_max wie TabShop._free_chest), jede Anzahl zählt ihren
## Anteil; Heldentruhe: eine Zeile je Held der Aufstellung (1 bis SQUAD_MAX). Dazu die Schreibweise der Prozente.
## Ausgabe „CHANCENCHECK ok“ oder „CHANCENCHECK FEHLER …“.

var failed := false


func _ready() -> void:
	_run()
	print("CHANCENCHECK ", "FEHLER" if failed else "ok")
	get_tree().quit(1 if failed else 0)


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed = true
		print("CHANCENCHECK FEHLER: ", msg)


func _run() -> void:
	for p in [[31.25, "31,25 %"], [100.0 / 3.0, "33,3 %"], [25.0, "25 %"], [6.25, "6,25 %"], [37.5, "37,5 %"],
			[100.0 / 9.0, "11,1 %"], [100.0, "100 %"], [12.5, "12,5 %"]]:
		_check(ChestOddsBoard.pct(p[0]) == p[1], "pct(%s) = %s statt %s" % [p[0], ChestOddsBoard.pct(p[0]), p[1]])
	# Goldtruhe wie im Mockup
	var g := ChestOddsBoard.odds("gold", 1, [])
	var labels := []
	for r in g["rows"]:
		labels.append(r[0])
	_check(labels == ["15–19 Teile", "20–24 Teile", "25–30 Teile"], "Goldtruhe: %s" % [labels])
	_check(str(g["foot"]) == "Jede einzelne Anzahl: 1 zu 16 (6,25 %). Im Schnitt 22,5 Booster-Teile.", "Goldtruhe: " + str(g["foot"]))
	_range("gold", g, MetaData.GOLD_CHEST_PARTS[0], MetaData.GOLD_CHEST_PARTS[1])
	_range("silber", ChestOddsBoard.odds("silber", 1, []), MetaData.SILVER_CHEST_PARTS[0], MetaData.SILVER_CHEST_PARTS[1])
	for lv in [1, 2, 12, 33, 80, 159, GameData.LEVEL_COUNT]:
		var top := MetaData.free_chest_max(lv)
		_range("gratis %d" % lv, ChestOddsBoard.odds("gratis", lv, []), ceili(top * 0.5), top)
	for n in range(1, MetaData.SQUAD_MAX + 1):
		var names := []
		for k in n:
			names.append("Held %d" % k)
		var h := ChestOddsBoard.odds("held", 1, names)
		_check(h["rows"].size() == n, "Heldentruhe mit %d Helden: %d Zeilen" % [n, h["rows"].size()])
		_sum("held %d" % n, h)
		_check(str(h["foot"]).contains("(hier 1 Held)" if n == 1 else "(hier %d Helden)" % n), "Heldentruhe: " + str(h["foot"]))


## Zeilen decken genau lo … hi ab, jede Zeile hat den Anteil ihrer Anzahlen
func _range(what: String, o: Dictionary, lo: int, hi: int) -> void:
	_sum(what, o)
	var n := hi - lo + 1
	var next := lo
	for r in o["rows"]:
		var s := str(r[0]).get_slice(" ", 0)
		var a := int(s.get_slice("–", 0))
		var b := int(s.get_slice("–", 1)) if s.contains("–") else a
		_check(a == next, "%s: Zeile „%s“ beginnt nicht bei %d" % [what, r[0], next])
		_check(absf(float(r[1]) - 100.0 * (b - a + 1) / n) < 0.001, "%s: Zeile „%s“ hat %s %%" % [what, r[0], r[1]])
		next = b + 1
	_check(next == hi + 1, "%s: Zeilen enden bei %d statt %d" % [what, next - 1, hi])


func _sum(what: String, o: Dictionary) -> void:
	var t := 0.0
	for r in o["rows"]:
		t += float(r[1])
	_check(absf(t - 100.0) < 0.001, "%s: zusammen %s %%" % [what, t])
