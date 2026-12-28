class_name NameBoard
extends ComicWindow
## Fenster „Kontoname“ nach den Mockups „Kontoname“, „Kontoname · Fehler“ und „Kontoname · Wartezeit“ (Export
## ui_mock/kontoname mit den Zuständen main, fehler und warte). Regeln: MpNames.check; der erste Wechsel ist frei,
## danach geht es einmal in MpNames.CHANGE_DAYS Tagen (Save.name_change_block). Das Eingabefeld ist ein echtes
## Eingabefeld über dem Bild des Mockups; ein Name, der nicht geht, zeigt den Hinweis und sperrt „Speichern“.

## Vorgabe für das Eingabefeld (vor menu.open_board("Kontoname.dc.html") setzen, z. B. für Prüfbilder); leer = jetziger Name
static var start_text := ""

## Eingabefeld im Mockup: Text mittig, links und rechts 52 Punkte frei (rechts steht der Zähler „15/16“)
const FIELD_PAD := 46.0

var _edit: LineEdit
var _field: TextureRect
var _err := ""
var _block := ""


func _init(m: MainMenu) -> void:
	_block = Save.name_change_block()
	super("kontoname", m, "warte" if _block != "" else "main")


func _ready() -> void:
	super()
	if state == "warte":
		return
	_edit = LineEdit.new()
	_edit.text = start_text if start_text != "" else Save.account_name()
	start_text = ""
	_edit.max_length = MpNames.MAX_LEN
	_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_edit.placeholder_text = "Dein Name"
	_edit.context_menu_enabled = false
	for st in ["normal", "focus", "read_only"]:
		_edit.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	_edit.add_theme_font_override("font", MockFonts.font("Fredoka", 600))
	_edit.add_theme_color_override("font_color", Color("#4a3a7a"))
	_edit.add_theme_color_override("font_placeholder_color", Color("#b08a5a"))
	_edit.add_theme_color_override("caret_color", Color("#4a3a7a"))
	_edit.add_theme_color_override("selection_color", Color(1.0, 0.71, 0.24, 0.45))
	_edit.text_changed.connect(_on_text)
	_edit.text_submitted.connect(func(_t: String) -> void: _save())
	var r := live_rect("feld")
	place_at(_edit, Rect2(r.position.x + FIELD_PAD, r.position.y + 3.0, r.size.x - FIELD_PAD * 2.0, r.size.y - 6.0), true)
	resized.connect(_font_size)
	_font_size()
	_dress()
	_on_text(_edit.text)


func _font_size() -> void:
	if _edit:
		_edit.add_theme_font_size_override("font_size", maxi(8, roundi(23.0 * s)))


## Nach jedem Zustandswechsel: Das Feld ist im Mockup ein Knopf (onText) und bekommt hier sein Bild je Zustand
## (orange bzw. rot umrandet); darüber liegt das echte Eingabefeld.
func _dress() -> void:
	var fb := button("onText")
	if fb:
		fb.visible = false
	if is_instance_valid(_field):
		_field.queue_free()
	_field = live_image("feld")


func _on_text(t: String) -> void:
	var err := MpNames.check(t)
	# Zu kurze Namen erst beim Speichern bemängeln (sonst meckert das Fenster schon beim ersten Buchstaben)
	_show(err if err != "" and MpNames.clean(t).length() >= MpNames.MIN_LEN else "")


func _show(err: String) -> void:
	_err = err
	var want := "fehler" if err != "" else "main"
	if want != state:
		reset_texts()
		show_state(want)
		_dress()
	bind()


func bind() -> void:
	if state == "warte":
		set_text("Sonnige Eule 60", Save.account_name())
		fit_text("Sonnige Eule 60", 230.0)
		write("Deinen Namen kannst du ab dem 03.01.2027 wieder ändern.", _block, 244.0)
		put("Ein neuer Name geht einmal in 30 Tagen.", L.t("Ein neuer Name geht einmal in %d Tagen.") % MpNames.CHANGE_DAYS, 244.0)
		return
	if _edit == null:
		return
	set_text_right(3, "%d/%d" % [_edit.text.length(), MpNames.MAX_LEN])
	if state == "fehler":
		write(4, _err, 264.0, 0.0, true)
	put("3 bis 16 Zeichen", L.t("%d bis %d Zeichen") % [MpNames.MIN_LEN, MpNames.MAX_LEN], 270.0)
	put("Erster Wechsel frei, danach alle 30 Tage", L.t("Erster Wechsel frei, danach alle %d Tage") % MpNames.CHANGE_DAYS, 270.0)


func handle(b: Dictionary) -> bool:
	if state != "warte":
		if str(b.get("on", "")) == "dice":
			_edit.text = MpNames.random_name()
			_edit.caret_column = _edit.text.length()
			_on_text(_edit.text)
			return true
		if is_btn(b, "Speichern"):
			_save()
			return true
	return super(b)


func _save() -> void:
	if state != "main":
		return
	var r := Save.set_account_name(_edit.text)
	if r != "":
		_show(r)
		return
	menu.toast(L.f("Dein neuer Name: %s", Save.account_name()))
	go("Profil.dc.html")
