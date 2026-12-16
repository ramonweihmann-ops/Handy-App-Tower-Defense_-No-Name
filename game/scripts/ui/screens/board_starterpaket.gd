extends OfferBoard
## Starterpaket Brocken (Mockup „Starterpaket“): drei Tage Belohnungen, ohne Restzeit. In der Testphase
## geschenkt: einmal holen (Tag 1 gleich dazu), an den nächsten Tagen Tag 2 und Tag 3 abholen.


func _init(m: MainMenu) -> void:
	super("starterpaket", m)
	offer = "starter"


## Preis, „TAG 2 ABHOLEN“ / „TAG 3 ABHOLEN“, „MORGEN“ (heute schon abgeholt) oder „GEHOLT“ (alle drei Tage)
func price_text() -> String:
	var days := Save.starter_days()
	if days > 0 and Save.gift_block(offer) == "":
		return L.t("TAG %d ABHOLEN") % (days + 1)
	return super()
