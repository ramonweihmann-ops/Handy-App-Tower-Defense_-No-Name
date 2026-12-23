# Google Play: Datensicherheit, Alterseinstufung, Zielgruppe (Entwurf, 09.12.2026)

Vorausgefüllte Antworten für die Formulare in der Play-Konsole. Zum Durchsehen, nichts eingereicht. Grundlage ist der
Stand im Code am 09.12.2026 (Belege in `docs/store/DATENSCHUTZ_ENTWURF.md`, Kopf). Die Fragen sind sinngemäß
wiedergegeben; die genaue Formulierung in der Konsole kann abweichen.

## 1. Datensicherheit („Data safety“)

### Fassung 1: heute (ohne Spielserver)

| Frage | Antwort |
|---|---|
| Erhebt oder teilt die App erforderliche Nutzerdaten? | **Nein** |
| Werden Daten bei der Übertragung verschlüsselt? | entfällt (keine Übertragung) |
| Können Nutzer die Löschung ihrer Daten beantragen? | entfällt; der Spielstand liegt nur auf dem Gerät |
| Unabhängige Sicherheitsprüfung | Nein |

Damit zeigt der Store „Keine Daten erhoben“ und „Keine Daten an Dritte weitergegeben“.

### Fassung 2: sobald der Spielserver angebunden ist

| Datentyp (Google-Kategorie) | Erhoben | Weitergegeben | Pflicht/optional | Zweck |
|---|---|---|---|---|
| Persönliche Daten → Nutzer-IDs (zufällige Spielerkennung) | Ja | Nein | Pflicht für Mehrspieler | App-Funktionen, Betrugsschutz |
| Persönliche Daten → Name (Spielername, Fantasiename) | Ja | Nein* | Pflicht für Mehrspieler | App-Funktionen |
| App-Aktivität → Sonstige Aktionen (Pokale, Liga, Kämpfe, Bestzeiten) | Ja | Nein | Pflicht für Mehrspieler | App-Funktionen, Betrugsschutz |

\* Andere Spieler sehen Name und Werte in Ranglisten. Das gilt bei Google nicht als „Weitergabe an Dritte“.
Cloudflare (Tunnel) ist Dienstleister und zählt ebenfalls nicht als Weitergabe.

Dazu: **Verschlüsselt übertragen: Ja** (HTTPS). **Löschung beantragen: Ja** – Knopf in der App (muss noch gebaut
werden) und eine Web-Adresse für Löschanfragen (Pflicht bei Konten).
Nicht erhoben: Geräte-Kennung, Standort, E-Mail, Kontakte, Fotos, Absturzdaten, Diagnosedaten. Die IP-Adresse wird nur
kurz im Arbeitsspeicher gegen zu viele Anfragen genutzt und nicht gespeichert.

### Fassung 3: sobald eine Ausgabe mit Werbung hochgeladen wird (Entwurf 23.12.2026)

Gilt auch schon für Googles Testanzeigen, weil die Werbebibliothek dann in der App steckt. Vor dem Absenden mit Googles
Seite „Google Play data disclosure“ zum Mobile Ads SDK abgleichen.

| Datentyp (Google-Kategorie) | Erhoben | Weitergegeben | Zweck |
|---|---|---|---|
| Standort → Ungefährer Standort (aus der IP-Adresse) | Ja | Ja | Werbung, Analyse, Betrugsprävention |
| App-Aktivität → App-Interaktionen | Ja | Ja | Werbung, Analyse, Betrugsprävention |
| App-Informationen und -Leistung → Absturzprotokolle, Diagnosedaten | Ja | Ja | Werbung, Analyse, Betrugsprävention |
| Geräte- oder andere IDs (Werbe-ID, App-Set-ID) | Ja | Ja | Werbung, Analyse, Betrugsprävention |

Verschlüsselt übertragen: **Ja**. Konto anlegen möglich: **Nein**.

Dazu in der Play Console unter **App-Inhalte**:

| Formular | Antwort |
|---|---|
| Werbung | **Ja, meine App enthält Werbung** |
| Werbe-ID | **Ja**, Zweck: Werbung oder Marketing (und Analyse, Betrugsprävention) |
| Zielgruppe | bleibt 13–15, 16–17, 18 und älter |
| Datenschutzerklärung | Adresse bleibt, Text vorher auf Teil C umstellen |

## 2. Alterseinstufung (IARC-Fragebogen)

| Bereich | Antwort | Begründung |
|---|---|---|
| Kategorie | Spiel | |
| Gewalt | **Ja, Fantasy-/Comic-Gewalt** gegen nicht menschliche Figuren (Monster) | Helden schießen auf Schleimlinge, Käfer, Golems, Geister; Gegner „ploppen“ weg |
| Realistische Gewalt gegen Menschen | Nein | |
| Blut | Nein | im Spiel nirgends |
| Waffen | Ja, Comic-Waffen (Revolver, MG, Raketenwerfer, Schrotflinte …), nur gegen Monster | |
| Angst/Horror | Nein bis leicht (Comic-Geister, Skelette, Zombies im Kinderbuchstil) | |
| Sexuelle Inhalte, Nacktheit | Nein | |
| Grobe Sprache | Nein | |
| Drogen, Alkohol, Tabak | Nein | Mister Smoking ist ein Name (Anzug), raucht nicht – bitte im Modell prüfen |
| Glücksspiel mit echtem Geld | Nein | |
| Simuliertes Glücksspiel | **Nein** – aber: Glücksrad (täglich gratis) und Truhen mit zufälligem Inhalt, siehe unten | |
| Nutzer können miteinander kommunizieren | **Nein** (kein Chat). Mit Server: Spielername sichtbar, mit Wortfilter und Melden | |
| Teilen des Standorts | Nein | |
| Digitale Käufe | **Ja** (später, Edelsteine und Angebote); in der Testphase geschenkt | |
| Zufällige Gegenstände kaufbar | **Ja**: Goldtruhe (150 Edelsteine, 15–30 Booster-Teile), Heldentruhe (100 Edelsteine, Karten zufällig auf Helden verteilt) | |

Erwartetes Ergebnis: **USK ab 6** bzw. PEGI 7 (Fantasy-Gewalt), mit den Hinweisen „In-Game-Käufe“ und
„In-Game-Käufe (enthält zufällige Objekte)“. Das endgültige Ergebnis legt der Fragebogen fest.

### Pflicht wegen der zufälligen Truhen

Google verlangt bei Lootboxen, die man mit Geld oder mit gekaufter Währung bezahlt, dass die **Wahrscheinlichkeiten vor
dem Kauf** angezeigt werden. Vor dem Verkauf echter Edelsteine also bei Goldtruhe und Heldentruhe einen Hinweis
„Inhalt und Chancen“ einbauen (z. B. „15–30 Booster-Teile, jede Menge gleich wahrscheinlich“). In der geschlossenen
Testphase ohne echte Käufe ist das noch nicht nötig.

Eingebaut am 09.12.2026: Jede der vier Truhen im Shop (Seite „Truhen“) hat ein „i“, das ihre Chancen zeigt
(`game/scripts/ui/screens/chest_odds_board.gd`, Mockups „Truhen-Chancen-Gratis/-Held/-Silber/-Gold“). Die Prozente
rechnet das Spiel aus denselben Werten, mit denen es verlost; `--chancencheck` in `scripts/test.sh` prüft das.

## 3. Zielgruppe und Inhalte

- **Zielgruppe:** Vorschlag „13 bis 15“, „16 bis 17“ und „18 und älter“. Wer „unter 13“ ankreuzt, fällt unter die
  Familienrichtlinien von Google (strengere Regeln für Werbung, Käufe, Daten, Lehrer-Freigabe). Das Spiel ist
  kindgerecht, aber Shop mit Echtgeldpreisen und Lootboxen passt besser zu „ab 13“. Entscheidung des Nutzers.
- **Werbung:** „Enthält die App Werbung?“ → **Nein** (heute). Die Angebote „Werbefrei“ und „Werbefrei Plus“ vorher aus
  dem Shop nehmen oder erst anbieten, wenn es freiwillige Werbung gibt.
- **Nachrichten-App, Glücksspiel-App, Gesundheit, Finanzen, Regierung:** Nein.
- **Zugriff für die Prüfung:** Kein Login nötig; Google kann direkt spielen. Hinweis an die Prüfer: „Mehrspieler und
  Ranglisten laufen in dieser Version gegen Computergegner.“

## 4. Was vor dem ersten Hochladen noch fehlt

1. Datenschutzerklärung mit Anbieter-Angaben ausfüllen und unter einer öffentlichen Adresse ablegen.
2. Zielgruppe festlegen (Abschnitt 3).
3. ~~„Werbefrei“-Angebote ausblenden~~ – erledigt am 09.12.2026 (Mockup und Spiel).
4. Vor echten Käufen: ~~Chancen der Truhen anzeigen~~ (eingebaut am 09.12.2026, alle vier Truhen, wartet auf
   Freigabe der Spielbilder), Google Play Billing einbauen.
5. Vor dem Serverstart: Knopf „Konto löschen“, Web-Adresse für Löschanfragen, Datensicherheit auf Fassung 2.
