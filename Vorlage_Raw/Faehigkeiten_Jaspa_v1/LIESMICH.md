# Fähigkeiten-Logos und Symbiose-Motive für Jaspa, Entwurf 1 (06.12.2026)

Acht Motive, von Claude selbst gezeichnet (wie bei der Fee, `Faehigkeiten_Fee_v1`). **Entwurf zur Abstimmung, noch
nicht freigegeben und nicht im Spiel.** Gezeigt im Mockup „Jaspa Sternensplitter“, Stand 5. Kosten: keine.

Kernmotiv ist ihr Sternensplitter: vierzackiger Kristallstern in Cyan mit goldener Mitte.

- `crossbow_special.png` – Querschläger: der Splitter prallt zweimal ab und fliegt im Zickzack weiter.
- `crossbow_ult.png` – Prachtstück: ihr größter Splitter mit goldener Fassung, vier kleine springen davon weg.
- `crossbow_skill1.png` – Scharfe Kanten: drei Splitter, jeder größer, die Kante wird rosa geschliffen.
- `crossbow_skill2.png` – Zwillingsstern: zwei gleiche Splitter fliegen nebeneinander los.
- `sym_polarstern.png` – Polarstern (mit Kalle): Splitter aus Eis mit Eiskristall-Ästen.
- `sym_abpraller.png` – Abpraller (mit Dusty Jo): goldene Revolverkugel prallt an einem Splitter ab.
- `sym_sternenwirbel.png` – Sternenwirbel (mit Nova): der Splitter kreist um das Schwerkraftfeld.
- `sym_funkensprung.png` – Funkensprung (mit Volta): vom Splitter springt ein Blitz zum nächsten Stern.

Je 512 × 512, PNG mit echter Transparenz, Rand rund 8,5 Prozent (Messwerte in `DATEIPRUEFUNG.json`). Die
Symbiosen tragen den mintgrünen Rand der Symbiose-Familie.
Gezeichnet, nicht generiert: `logos_bauen.py` schreibt die SVG-Dateien und lässt sie von `rendern.js` (Playwright)
zu PNG rendern; das Skript passt jedes Motiv selbst mittig auf den Rand ein. Aufruf: `python3 logos_bauen.py`.
`uebersicht_56px.png`: alle acht in Kartengröße auf #28203F.

Alternative: gemalt von ChatGPT, Auftrag in `Vorlage_Raw/FAEHIGKEITEN_JASPA_FUER_CHATGPT.md`.
Einbau nach Freigabe: auf 320 × 320 verkleinern und als `game/ui/karten/<Name>.webp` ablegen.
