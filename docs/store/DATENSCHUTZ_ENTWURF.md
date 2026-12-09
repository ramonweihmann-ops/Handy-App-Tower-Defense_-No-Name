# Datenschutzerklärung „Station am Wurmloch“ (Entwurf, 09.12.2026)

**Entwurf zum Durchsehen, keine Rechtsberatung.** Vor dem Veröffentlichen von einer fachkundigen Person prüfen lassen.
Google verlangt für jede App eine öffentlich erreichbare Adresse (URL) der Datenschutzerklärung, also z. B. eine Seite
auf GitHub Pages oder unter der eigenen Domain. Alles in [eckigen Klammern] muss der Anbieter selbst einsetzen.

Der Text hat zwei Teile: **Teil A** gilt für die App, wie sie heute ist (ohne Spielserver). **Teil B** kommt dazu,
sobald der Spielserver angebunden ist; bis dahin bleibt er weg.

Grundlage (Stand im Code, 09.12.2026): Die Play-Ausgabe baut keine Netzwerkverbindung auf (`game/scripts/updater.gd`:
Selbst-Updater in der Play-Ausgabe aus). Keine Werbung, keine Analyse, keine Absturzberichte, keine Drittanbieter-SDKs,
keine echten Käufe. Android-Recht nur „Internet“ (`game/export_presets.cfg`, Vorgabe „Android Play“). Spielstand nur
auf dem Gerät (`user://spielstand.cfg`), Android-Datensicherung aus.

---

## Teil A – gilt ab dem ersten Hochladen

### 1. Wer ist verantwortlich?

[Name des Anbieters]
[Anschrift]
[E-Mail-Adresse für Datenschutzfragen]

### 2. Kurz gesagt

„Station am Wurmloch“ sammelt keine personenbezogenen Daten. Die App enthält keine Werbung, keine Analyse- oder
Tracking-Werkzeuge und keine Werkzeuge für Absturzberichte. Sie verlangt kein Konto, keine E-Mail-Adresse und keinen
Zugriff auf Kontakte, Fotos, Mikrofon, Kamera oder Standort.

### 3. Was auf deinem Gerät gespeichert wird

Dein Spielstand (Level, Helden, Gold, Edelsteine, Einstellungen und ein selbst gewählter oder zufälliger Spielername)
liegt nur auf deinem Gerät. Er wird nicht an uns oder an andere übertragen. Wenn du die App löschst oder ihre Daten
in den Android-Einstellungen löschst, ist der Spielstand weg.

### 4. Google Play

Die App wird über Google Play verteilt. Beim Herunterladen und bei Aktualisierungen verarbeitet Google Daten nach
seinen eigenen Bestimmungen (https://policies.google.com/privacy). Darauf haben wir keinen Einfluss, und wir
bekommen daraus keine Daten über dich.

### 5. Käufe

In der Testphase gibt es keine echten Käufe: Angebote im Shop werden verschenkt. [Sobald echte Käufe über Google Play
kommen: Der Kauf läuft über Google Play. Wir erhalten von Google nur die Bestätigung des Kaufs (welches Angebot, eine
Bestellnummer), keine Zahlungsdaten.]

### 6. Kinder

Das Spiel richtet sich an alle Altersgruppen [Zielgruppe in der Play-Konsole festlegen]. Es gibt keinen Chat und
keine freien Nachrichten zwischen Spielern.

### 7. Deine Rechte

Du hast nach der DSGVO das Recht auf Auskunft, Berichtigung, Löschung, Einschränkung, Datenübertragbarkeit und
Widerspruch sowie das Recht, dich bei einer Datenschutz-Aufsichtsbehörde zu beschweren. Weil wir keine Daten über dich
speichern, gibt es bei uns heute nichts zu beauskunften oder zu löschen. Fragen gern an [E-Mail-Adresse].

### 8. Änderungen

Wenn sich die App ändert (zum Beispiel durch den Mehrspieler-Modus mit Server), passen wir diese Erklärung an und
sagen das in der App. Stand: [Datum].

---

## Teil B – erst einfügen, wenn der Spielserver angebunden ist

### Mehrspieler, Ranglisten und Überleben

Für „4 Kommandanten“, die Ranglisten und die Bestzeiten im Modus Überleben spricht die App mit unserem Spielserver
(`[Server-Adresse]`). Dafür legt sie beim ersten Mal ein Spielkonto an.

**Was wir speichern:**
- eine zufällige Spielerkennung und einen geheimen Zugangsschlüssel (auf dem Server nur als Prüfsumme),
- deinen Spielernamen (3–16 Zeichen, mit Prüfregeln; Wechsel höchstens alle 30 Tage, mit dem vorherigen Namen),
- dein Spielerbild (der gewählte Held),
- Spielwerte: Pokale, Liga, Saison, Anzahl Kämpfe und Siege, Kampfkraft, Station, letzte Ergebnisse,
  Bestzeiten im Modus Überleben, Wochenwertung und Belohnungen,
- einen Wert für Auffälligkeiten (Schutz vor Schummeln) und Meldungen anderer Spieler zu deinem Namen,
- wann das Konto angelegt wurde und wann du zuletzt gespielt hast.

**Was wir nicht speichern:** keine E-Mail-Adresse, keine Geräte-Kennung, keinen Klarnamen, keinen Standort. Deine
IP-Adresse wird nur kurz im Arbeitsspeicher genutzt, um zu viele Anfragen abzuwehren, und nicht gespeichert. Die
Protokolle des Servers enthalten keine Namen, Schlüssel oder IP-Adressen.

**Wer das sieht:** Andere Spieler sehen deinen Spielernamen, dein Spielerbild, Pokale und Punkte in Ranglisten und
während eines Kampfes. In den Ranglisten stehen auch Computergegner.

**Wo und wie lange:** Der Server steht in Deutschland [prüfen] beim Anbieter. Die Verbindung läuft verschlüsselt über
Cloudflare (Cloudflare, Inc.; dabei verarbeitet Cloudflare technisch deine IP-Adresse). Die Daten bleiben, bis du dein
Konto löschst. Gelöschte Konten sind noch bis zu 14 Tage in den verschlüsselten nächtlichen Sicherungen enthalten.

**Konto löschen:** [In der App unter Einstellungen → „Konto löschen“ – dieser Knopf muss vor dem Serverstart gebaut
werden; der Server kann es schon (`DELETE /api/me`).] Google verlangt außerdem eine Web-Adresse, über die man die
Löschung auch ohne App anfordern kann: [Adresse/E-Mail].

**Rechtsgrundlage:** Art. 6 Abs. 1 lit. b DSGVO (damit du online mitspielen kannst) und lit. f (Schutz vor Missbrauch
und Schummeln).
