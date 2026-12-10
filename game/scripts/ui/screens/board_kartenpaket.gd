extends OfferBoard
## Tagesangebot (Mockup „Kartenpaket“, früher „Kartentruhe“): läuft bis Mitternacht; öffnet sich einmal am Tag
## von selbst (MainMenu.maybe_show_daily_offer).


func _init(m: MainMenu) -> void:
	super("kartenpaket", m)
	timer_text = "Nur heute · 8 Std. 40 Min."
	timer_prefix = "Nur heute · "
	offer = "kartentruhe"


func bind() -> void:
	super()
	set_text("KARTENTRUHE", "TAGESANGEBOT")   # Name vom Nutzer gewählt (10.12.2026)
	fit_text("KARTENTRUHE", 330.0)
	# Karten selbst verteilen gibt es noch nicht: Sie gehen wie bei der Heldentruhe an die Aufstellung
	set_text("Die Karten verteilst du selbst auf die Helden, die du aufleveln möchtest.",
		"Die Karten gehen an die Helden deiner Aufstellung.")
