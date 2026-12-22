extends Node
## Prüfbilder der Plasma-Anzeige mit drei Helden darüber und ladenden Boostern.
## Aufruf (mit Fenster): godot --fixed-fps 12 --path game -- --autotest --level=24 --plasma-show=<ordner>
## Nach 7 s Kampf: ohne.png (ohne Anzeige), plus.png, minus.png, max.png, knapp.png, dann misst es das Neuberechnen und endet.

const FAELLE := [["plus", 50, 5.0, 0.0], ["minus", 41, 3.0, 6.0], ["max", 100, 5.0, 0.0], ["knapp", 9, 3.0, 8.2]]

var main: Node
var out_dir := ""
var _t := 0.0
var _an := false


func _process(delta: float) -> void:
	if main.state != "battle" or _an:
		return
	for id in ["dusty", "volta", "margot", "iska", "fritzi"]:
		if main.battle.heroes.size() < 3 and not main.battle.heroes.any(func(h: Node) -> bool: return h.id == id):
			main.battle.add_hero(id, true)
	_t += delta
	if _t > 7.0:
		_an = true
		_bilder()


func _bilder() -> void:
	var hud: BattleHud = main.hud
	var v := hud.plasma_view
	hud.set_process(false)
	v.set_process(false)
	hud._booster_ready = [0.55, 0.7]
	hud._booster_secs = [12.0, 8.0]
	v.visible = false
	await _bild("ohne")
	v.visible = true
	# der wirkliche Augenblick (41 von 100), zum Vergleich mit anderen Ständen der Anzeige
	print("ECHT Erzeugung %.2f Verbrauch %.2f" % [main.plasma.rate_per_sec(), hud.plasma_use()])
	for f in [["echt", 41, main.plasma.rate_per_sec(), hud.plasma_use()]] + FAELLE:
		v.setze(f[1], 100, f[2], f[3])
		for i in 40:
			v.schritt(1.0 / 30.0)
		v._neu()
		await _bild(f[0])
	var t0 := Time.get_ticks_usec()
	for i in 200:
		v._rechne()
	var t1 := Time.get_ticks_usec()
	print("PLASMA Rechnen je Bild: %.2f ms" % ((t1 - t0) / 200000.0))
	get_tree().quit()


func _bild(n: String) -> void:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out_dir, n])
