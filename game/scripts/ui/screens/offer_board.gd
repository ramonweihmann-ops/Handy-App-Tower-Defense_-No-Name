class_name OfferBoard
extends MockScreen
## Gemeinsame Grundlage der Angebots-Fenster (Champion-Angebote, Starterpaket, Kartentruhe), die
## vom Hauptbildschirm über die Angebots-Knöpfe links geöffnet werden. Alles wie im Mockup. In der
## Testphase schenkt der Preis-Knopf das Angebot sofort (menu.gift, MetaData.TEST_OFFERS); ist es
## schon geholt, steht statt des Preises „GEHOLT“ oder „MORGEN“. Roter X-Knopf schließt.

## Angebot der Testphase (Kürzel in MetaData.TEST_OFFERS)
var offer := ""

## Ursprünglicher Text der Restzeit im Mockup ("" = keine Restzeit)
var timer_text := ""
## Vorsatz vor der Restzeit (z. B. „Nur heute · “)
var timer_prefix := ""
## Preis, wie er im Mockup steht, wenn das Angebot heute einen anderen Preis hat ("" = wie im Angebot)
var mock_price := ""
## Länge eines Angebotszeitraums in Stunden (ab Mitternacht gezählt); 24 = endet um Mitternacht
var period_hours := 24


func _init(screen_name: String, m: MainMenu) -> void:
	super(screen_name, m)


func bind() -> void:
	if timer_text != "":
		set_text(timer_text, L.t(timer_prefix) + time_left())
	var price := str(MetaData.test_offer(offer).get("price", ""))
	if price != "":
		var key := mock_price if mock_price != "" else price
		set_text(key, price_text())
		var btn := button(key)
		if btn:
			btn.modulate.a = 1.0 if Save.gift_block(offer) == "" else 0.55


## Aufschrift des Preis-Knopfs: der Preis, oder warum es das Angebot gerade nicht gibt
func price_text() -> String:
	return {"once": "GEHOLT", "today": "MORGEN"}.get(Save.gift_block(offer), str(MetaData.test_offer(offer).get("price", "")))


func refresh_top() -> void:
	super()
	# Restzeit läuft jede Sekunde mit (MockScreen ruft das sekündlich auf)
	if timer_text != "" and data.size() > 0:
		set_text(timer_text, L.t(timer_prefix) + time_left())


## Restzeit bis zum Ende des aktuellen Angebotszeitraums, z. B. „22 Std. 04 Min.“
func time_left() -> String:
	var t := Time.get_time_dict_from_system()
	var since := int(t["hour"]) * 3600 + int(t["minute"]) * 60 + int(t["second"])
	var span := period_hours * 3600
	var left := span - since % span
	return L.t("%d Std. %02d Min.") % [left / 3600, (left % 3600) / 60]


func handle(b: Dictionary) -> bool:
	if str(b.get("label", "")) == "Schließen":
		menu.close_board(self)
		return true
	if str(b.get("href", "")) == "Main.dc.html":
		# Preis-Knopf: in der Testphase geschenkt
		take()
		return true
	return false


## Angebot abholen (Preis-Knopf)
func take() -> void:
	if menu.gift(offer):
		bind()
