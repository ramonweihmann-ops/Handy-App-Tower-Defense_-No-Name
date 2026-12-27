class_name AdRules
extends RefCounted
## Regeln der Werbung ohne Anzeige (Plan vom 22.12.2026), der Stand liegt im Spielstand unter "ads".

## Pflichtwerbung ab diesem Level (Entscheidung des Nutzers, 22.12.2026)
const FROM_LEVEL := 25
const EVERY := 2
## Googles Frage nach der Einwilligung (EU) kommt im Menü, sobald dieses Level frei ist
const CONSENT_LEVEL := 5
## ein abgebrochener Kampf zählt erst ab dieser Dauer
const ABORT_SECS := 60.0
## so lange steht „Kurze Werbung, dann deine Beute“
const NOTE_SECS := 1.5
## Kauf ab diesem Preis (Cent) schaltet die Pflichtwerbung dauerhaft ab
const FREE_FROM_CENTS := 199
## freiwillige Videos am Tag: Energie (zurück und auffüllen zusammen) und Talente
const PER_DAY := {"energie": 3, "talent": 3}
const ENERGY := 5


static func state() -> Dictionary:
	var a = Save.data.get("ads")
	if not a is Dictionary:
		a = {}
		Save.data["ads"] = a
	return a


## Pflichtwerbung durch einen Kauf abgeschaltet? "kauf" = echter Kauf, "test" = geschenkter Kauf der Testphase
## (gilt nur, solange Käufe geschenkt sind, damit später niemand ohne Kauf werbefrei bleibt).
static func is_free() -> bool:
	var f := str(state().get("free", ""))
	return f == "kauf" or (f == "test" and MetaData.GIFT_PHASE)


## Antwort auf Pips Altersfrage: "" = noch keine (dann keine Werbung), "unter18" oder "ab18"
static func age() -> String:
	return str(state().get("age", ""))


static func set_age(a: String) -> void:
	state()["age"] = a
	Save.save_game()


static func is_minor() -> bool:
	return age() != "ab18"


static func cents(price: String) -> int:
	return roundi(price.replace("€", "").strip_edges().replace(".", "").replace(",", ".").to_float() * 100.0)


static func bought(price: String, real := false) -> void:
	if cents(price) < FREE_FROM_CENTS or str(state().get("free", "")) == "kauf":
		return
	state()["free"] = "kauf" if real else "test"
	Save.save_game()


## Kampf zählen; true = jetzt ist Werbung dran. Der Zähler bleibt stehen, bis wirklich eine gezeigt wurde.
static func count_fight(level: int) -> bool:
	if level < FROM_LEVEL or is_free():
		return false
	var a := state()
	a["fights"] = mini(EVERY, int(a.get("fights", 0)) + 1)
	Save.save_game()
	return int(a["fights"]) >= EVERY


static func count_abort(level: int, secs: float) -> void:
	if secs >= ABORT_SECS:
		count_fight(level)


static func reset_count() -> void:
	state()["fights"] = 0
	Save.save_game()


static func left(kind: String) -> int:
	var a := state()
	if str(a.get("date", "")) != Save.today():
		return int(PER_DAY[kind])
	return maxi(0, int(PER_DAY[kind]) - int(a.get(kind, 0)))


static func use(kind: String) -> bool:
	if left(kind) <= 0:
		return false
	var a := state()
	if str(a.get("date", "")) != Save.today():
		a["date"] = Save.today()
		for k in PER_DAY:
			a[k] = 0
	a[kind] = int(a.get(kind, 0)) + 1
	Save.save_game()
	return true
