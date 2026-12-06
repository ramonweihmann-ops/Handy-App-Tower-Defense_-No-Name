extends Node
## Prüfbilder der Kampfeffekte (Bildfolgen) im echten Kampf. Aufruf (mit Fenster):
## godot --path game -- --autotest --level=10 --fx-neu --fx-show=galerie:<ordner>   alle Effekte auf der Brücke, je 12 pro Bild
## godot --path game -- --autotest --level=10 --fx-neu --fx-show=kampf:<ordner>     laufender Kampf, alle 1,2 s ein Bild
##   (kampf:<ordner>:60 = erst ab 60 s Spielzeit)
## godot --path game -- --autotest --level=10 --seed=1 --fx-show=vergleich:<ordner>:8 [--fx-labor]
##   die drei Explosionen im laufenden Kampf auslösen (ab 8 s Spielzeit): Brocken-Rakete links, Rollo-Einschlag rechts,
##   Luftangriff hinten (heute: drei Brocken-Explosionen nacheinander wie beim Abwurf, mit --fx-labor: die gemalte
##   Explosionsreihe). Jedes zweite Bild 0,9 s lang als vergleich_<nn>.png; zweimal laufen lassen (mit und ohne Labor)
##   und mit tools/effekte/vergleich_bilder.py nebeneinanderlegen

var main: Node
var mode := "galerie"
var out_dir := ""
var _t := 0.0
var _page := -1
var _names: Array[String] = []
var _shots := 0
var _placed: Array[Node] = []
## Kampf-Modus: erst ab dieser Spielzeit (Sekunden) Bilder machen, damit mehr Helden stehen
var start := 0.0
var _game_t := 0.0


func _process(delta: float) -> void:
	if main.state != "battle":
		return
	if mode == "vergleich":
		_vergleich(delta)
		return
	_t += delta / maxf(0.01, Engine.time_scale)
	if mode == "kampf":
		_game_t += delta
		if _game_t < start:
			_t = 0.0
			return
		if _t > 1.2:
			_t = 0.0
			get_viewport().get_texture().get_image().save_png("%s/kampf_%02d.png" % [out_dir, _shots])
			_shots += 1
			if _shots >= 14:
				get_tree().quit()
		return
	var b: Battle = main.battle
	for e in b.enemies.duplicate():
		e.queue_free()
	b.enemies.clear()
	if _names.is_empty():
		for f in ResourceLoader.list_directory(FxSprite.DIR):
			if f.ends_with(".json"):
				_names.append(f.trim_suffix(".json"))
		_names.sort()
	if _page < 0 or _t > 1.0:
		if _page >= 0:
			get_viewport().get_texture().get_image().save_png("%s/galerie_%02d.png" % [out_dir, _page])
		_page += 1
		_t = 0.0
		for n in _placed:
			if is_instance_valid(n):
				n.queue_free()
		_placed.clear()
		if _page * 12 >= _names.size():
			_write_index()
			get_tree().quit()
			return
		for k in 12:
			var i := _page * 12 + k
			if i >= _names.size():
				break
			var col := k % 3
			var row := k / 3
			var pos := Vector3(-2.9 + col * 2.9, 0.6, b.spawn_z() * (0.2 + row * 0.2))
			var s := FxSprite.play(b, _names[i], pos, {"loop": true, "dir": Vector3(0, 0, -1)})
			if s:
				_placed.append(s)


func _write_index() -> void:
	var f := FileAccess.open(out_dir + "/galerie.txt", FileAccess.WRITE)
	for p in ceili(_names.size() / 12.0):
		f.store_line("%d: %s" % [p, ", ".join(_names.slice(p * 12, p * 12 + 12))])



## Modus „vergleich“: einmal auslösen, dann jedes zweite Bild speichern
var _fired := -1
var _frame := 0


func _vergleich(delta: float) -> void:
	_game_t += delta
	if _game_t < start:
		return
	var b: Battle = main.battle
	if _fired < 0:
		_fired = 0
		var z_near := b.spawn_z() * 0.32
		var z_far := b.spawn_z() * 0.62
		b.explode(Vector3(-2.4, 0, z_near), 1.6, 0.0, false, "normal")
		Projectile.play_impact(b, "rollo", Vector3(2.4, 0.6, z_near), Vector3(0, 0, -1), null)
		if FxSprite.labor:
			FxSprite.play(b, "luftangriff_explosionsreihe", Vector3(0, 0.6, z_far))
		else:
			for i in 3:
				var at := Vector3(-2.6 + 2.6 * i, 0, z_far)
				get_tree().create_timer(0.1 * i).timeout.connect(func() -> void: b.explode(at, 2.3, 0.0, false, "fire"))
	if _frame % 2 == 0:
		get_viewport().get_texture().get_image().save_png("%s/vergleich_%02d.png" % [out_dir, _frame / 2])
	_frame += 1
	if _frame >= 54:
		get_tree().quit()
