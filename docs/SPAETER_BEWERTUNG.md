# Später einbauen: Frage nach einer Bewertung

Idee des Nutzers vom 19.12.2026, noch nicht gebaut, noch nicht entschieden.

## Wunsch

- Wer das Spiel noch nicht bewertet hat, wird **höchstens einmal am Tag** gefragt, jeweils nach dem
  **2. Kampf** des Tages.
- Wer bewertet hat, wird nie wieder gefragt.
- Für die Bewertung eine Belohnung, am liebsten Edelsteine (sonst zufällige Heldenkarten).

## Was die Stores erlauben (vor dem Bau klären)

- **Belohnung für eine Bewertung ist verboten.** Google Play (Richtlinie „Ratings, Reviews, and
  Installs“) und Apple (App Review Guideline 5.6.1) untersagen Anreize für Bewertungen. Folge kann
  das Entfernen von Bewertungen oder der App sein.
- Gefragt wird über das **In-App-Review-Fenster** von Google Play (auf dem iPhone
  `SKStoreReviewController`). Davor darf keine eigene Frage wie „Gefällt dir das Spiel?“ kommen.
- Das Fenster sagt der App **nicht**, ob jemand bewertet hat, und der Store zeigt es nur begrenzt
  oft an (Apple höchstens 3-mal im Jahr). „Nie wieder fragen, wenn bewertet“ lässt sich also nur
  annähern, etwa: nach dem Aufruf eine Weile Pause, nach einigen Aufrufen ganz aufhören.

## Vorschlag für den Bau

1. Nach dem 2. Kampf des Tages, am besten nach einem **Sieg**, einmal am Tag das Store-Fenster
   aufrufen. Nicht während eines Kampfs und nicht im Tutorial.
2. Merken, wann zuletzt aufgerufen wurde und wie oft. Nach einem Aufruf z. B. 7 Tage Pause,
   nach 5 Aufrufen nicht mehr.
3. In den Einstellungen dauerhaft einen Knopf „Spiel bewerten“, der die Store-Seite öffnet.
4. **Keine** Belohnung an die Bewertung koppeln. Erlaubt wäre eine Belohnung für etwas anderes,
   z. B. eine kurze Umfrage im Spiel, die nicht in den Store geht.
