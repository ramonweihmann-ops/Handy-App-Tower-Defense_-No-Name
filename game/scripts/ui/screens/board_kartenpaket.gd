extends OfferBoard
## Kartentruhe (Mockup „Kartenpaket“): Angebot des Tages, läuft bis Mitternacht.


func _init(m: MainMenu) -> void:
	super("kartenpaket", m)
	timer_text = "Nur heute · 8 Std. 40 Min."
	timer_prefix = "Nur heute · "
	offer = "kartentruhe"


func bind() -> void:
	super()
	# Karten selbst verteilen gibt es noch nicht: Sie gehen wie bei der Heldentruhe an die Aufstellung
	set_text("Die Karten verteilst du selbst auf die Helden, die du aufleveln möchtest.",
		"Die Karten gehen an die Helden deiner Aufstellung.")
