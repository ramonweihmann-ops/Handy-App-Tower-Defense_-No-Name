extends SceneTree
## Nachweis zum Texturfehler der automatischen Tests (08.12.2026).
## Legt 60 000 kleine Texturen an: die eine Hälfte in einem Nebenfaden, die andere gleichzeitig im Hauptfaden.
##
##   godot --headless --path game --script ../tools/texrace/texturen_in_zwei_faeden.gd
##       -> „Parameter "t" is null“ (dummy/storage/texture_storage.h:85), oft Absturz
##   godot --headless --path game --script ../tools/texrace/texturen_in_zwei_faeden.gd -- threads=0
##       -> sauber
##   dasselbe mit Fenster (echter Renderer wie auf dem Handy), auch mit Nebenfaden
##       -> sauber
##
## Folgerung: Nur der fensterlose Renderer der Engine verträgt das Anlegen von Texturen aus zwei Fäden nicht.
## Deshalb lädt TexCache (game/scripts/ui/tex_cache.gd) ohne Fenster nichts im Hintergrund.
var keep_a: Array = []
var keep_b: Array = []

func _make(n: int, into: Array) -> void:
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	for i in n:
		into.append(ImageTexture.create_from_image(img))

func _initialize() -> void:
	var with_threads := not OS.get_cmdline_user_args().has("threads=0")
	var n := 30000
	if with_threads:
		var id := WorkerThreadPool.add_task(_make.bind(n, keep_a))
		_make(n, keep_b)
		WorkerThreadPool.wait_for_task_completion(id)
	else:
		_make(n, keep_a)
		_make(n, keep_b)
	var bad := 0
	for t in keep_a + keep_b:
		if (t as ImageTexture).get_width() != 4:
			bad += 1
	print("STRESS2 fertig threads=", with_threads, " texturen=", keep_a.size() + keep_b.size(), " kaputt=", bad)
	keep_a.clear()
	keep_b.clear()
	quit()
