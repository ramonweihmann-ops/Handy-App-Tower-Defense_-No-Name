extends SceneTree
## Zweiter Nachweis zum Texturfehler der automatischen Tests (08.12.2026), diesmal am Vorlader des Spiels selbst:
## TexCache lädt die Menübilder vor, während der Hauptfaden (wie das Menü beim Aufbau) Texturen anlegt.
##
##   godot --headless --path game --script ../tools/texrace/vorlader_mit_und_ohne_faeden.gd -- threads=1
##       -> in 5 von 5 Läufen „RID allocations … leaked at exit“, in 2 davon „Parameter "t" is null“
##   godot --headless --path game --script ../tools/texrace/vorlader_mit_und_ohne_faeden.gd -- threads=0
##       -> 5 von 5 Läufen sauber (so laufen die Tests seit dem 08.12.)
var _img: Image
var _frames := 0
var _made := 0

func _initialize() -> void:
	TexCache.threaded = not OS.get_cmdline_user_args().has("threads=0")
	_img = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	TexCache.prefetch_main()
	print("AB start threaded=", TexCache.threaded, " warteschlange=", TexCache._queue.size())

func _process(_d: float) -> bool:
	_frames += 1
	TexCache.poll()
	for i in 400:
		var t := ImageTexture.create_from_image(_img)
		_made += 1
	if TexCache._queue.is_empty() and TexCache._pending.is_empty():
		print("AB fertig frames=", _frames, " texturen=", _made, " gehalten_mb=", snappedf(TexCache.held_mb(), 0.1))
		return true
	return false
