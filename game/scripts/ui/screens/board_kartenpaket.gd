extends OfferBoard
## Tagesangebot (Mockup „Kartenpaket“, früher „Kartentruhe“): läuft bis Mitternacht; öffnet sich einmal am Tag
## von selbst (MainMenu.maybe_show_daily_offer). Preis und Inhalt wechseln je Tag zwischen 1,99 € und 2,99 €
## (MetaData.daily_deal_tier, Monatsplan); das Mockup zeigt 4,99 € und die alten Mengen.


func _init(m: MainMenu) -> void:
	super("kartenpaket", m)
	timer_text = "Nur heute · 8 Std. 40 Min."
	timer_prefix = "Nur heute · "
	offer = "kartentruhe"
	mock_price = "4,99 €"


func bind() -> void:
	super()
	set_text("KARTENTRUHE", "TAGESANGEBOT")   # Name vom Nutzer gewählt (10.12.2026)
	fit_text("KARTENTRUHE", 330.0)
	# Mengen des heutigen Angebots (Mockup: ×80 Karten, ×5.000 Gold, ×100 Edelsteine)
	var amounts := {}
	for it in MetaData.test_offer(offer).get("items", []):
		amounts[str(it["type"])] = int(it["amount"])
	for pair in [["×80", "cards"], ["×5.000", "gold"], ["×100", "gems"]]:
		set_text(pair[0], "×" + MetaData.dots(int(amounts.get(pair[1], 0))))
		center_text(pair[0])
	# Karten selbst verteilen gibt es noch nicht: Sie gehen wie bei der Heldentruhe an die Aufstellung
	set_text("Die Karten verteilst du selbst auf die Helden, die du aufleveln möchtest.",
		"Die Karten gehen an die Helden deiner Aufstellung.")
