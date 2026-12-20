extends Node
## Prüffilm Luftschlag (Fehlerbericht 20.12.2026: manchmal fehlen Raumjäger, vor allem bei Tempo 2).
## Aufruf (mit Fenster): godot --path game -- --autotest --level=50 --profile=zahlend --tempo=2 --airstrike-show=<ordner>
##   (oder <ordner>@40 für 40 s) → nach 6 s Kampf Luftschlag, dann <ordner>/f_000.png … (jedes Bild, 45 Stück) und je Bild eine Zeile
##     „JETS t=… sichtbar=… “ mit der Zahl der Raumjäger, die gerade wirklich gezeichnet werden.

var main: Node
var out_dir := ""
## Zeitpunkt des Luftschlags in Spielsekunden (--airstrike-show=<ordner>@40)
var at := 6.0
var _t := 0.0
var _fired := false
var _frame := 0


func _process(delta: float) -> void:
	if main.state != "battle":
		return
	_t += delta
	if not _fired:
		if out_dir.contains("@"):
			at = float(out_dir.get_slice("@", 1))
			out_dir = out_dir.get_slice("@", 0)
		if _t < at:
			return
		_fired = true
		# @voll: das Effekt-Limit vorher fast ausschöpfen (nur 2 Plätze frei), wie in großen Kämpfen mit vielen Helden
		var fill := 0
		if "--airstrike-voll" in OS.get_cmdline_user_args():
			fill = maxi(0, FxSprite.MAX_LIVE - 2 - FxSprite._live)
		FxSprite._live += fill
		main.battle.booster_air_strike(1.0)
		FxSprite._live -= fill
		return
	var jets := 0
	var drawn := 0
	for s in main.battle.find_children("*", "FxSprite", true, false):
		if s.fx_name == "luftangriff_raumjaeger":
			jets += 1
			if s.is_visible_in_tree():
				drawn += 1
	print("JETS t=%.2f vorhanden=%d sichtbar=%d live=%d" % [_t, jets, drawn, FxSprite._live])
	get_viewport().get_texture().get_image().save_png("%s/f_%03d.png" % [out_dir, _frame])
	_frame += 1
	if _frame >= 45:
		get_tree().quit()
