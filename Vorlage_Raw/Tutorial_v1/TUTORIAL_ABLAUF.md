# Tutorial – geführter Einstieg über drei erfolgreiche Kämpfe

> **Überarbeitung 14.12.2026 (freigegeben und eingebaut, `game/scripts/ui/tutorial.gd`):** Vor jedem neuen Bereich stellt Pip ihn in einem kurzen **Rundgang** vor: mehrere Stellen leuchten gemeinsam auf, alles andere ist gesperrt, weiter mit dem grünen Knopf, „Überspringen“ beendet nur den Rundgang (Merker `tut.tour_<name>`).
> - **Begrüßung** beim ersten Start (1 Station, „Los geht's“; „Ohne Hilfe spielen“ bleibt möglich).
> - **Kampfbildschirm** nach der Heldenwahl, vor der ersten Welle, Kampf wartet (7 Stationen: Begrüßung, Schild, Wellen, Pause + Tempo, Plasma, Energiekern, Luftschlag + Reparatur). Ersetzt den bisherigen Schritt 3 (`kampf_plasma`).
> - **Superfähigkeit** (neu, Pflicht): beim ersten „TIPPEN!“ über einem Helden hält der Kampf an, „Dein Held ist bereit für seine Superfähigkeit! Tippe auf ihn.“ (Merker `tut.ult`; gilt auch nach dem Tutorial, außer nach „Ohne Hilfe spielen“). Bis dahin ist in jeder Kartenwahl eine Superkarte dabei.
> - **Sieg 1:** „Geschafft! Die Sterne zeigen, wie gut es lief. Darunter deine Beute: Gold, Sterne, Pass-Punkte und Heldenkarten. Tippe auf Zum Menü.“
> - **Hauptmenü** nach Sieg 1 (5 Stationen: Vorräte, Battle Pass, rechte Leiste, Angebote, Reiter; „Zu den Helden“ öffnet den Reiter Helden).
> - **Upgrades** nach Sieg 2 (3 Stationen: Tech-Werft mit drei Bereichen, Talente, Munition + Booster), dann der Pflicht-Ausbau.
> - **Basislager** nach Sieg 3 (5 Stationen: Basislager, Kommandozentrale, Erzeuger/Verstärker, neue Bauplätze, Einsammeln und Ausbauen), dann der Pflicht-Ausbau der Kommandozentrale und im Gebäudefenster ein Hinweis auf Lager und Abholen („Alles klar“, kein Pflichtklick).
> - **Neuer freiwilliger Tipp** ab Kampf 2: „Zu langsam? Oben rechts geht's doppelt so schnell.“
>
> Prüfbilder: `--tutshot=pfad.png,r-<rundgang>-<station>` (z. B. `r-kampf-4`, `r-basis-2`, `r-lager`), `super`, `tipp-tempo`. Ablaufprüfung: `--tutflow`.

**Empfehlung:** fünf kurze Lernabschnitte, verteilt auf drei Siege. Niederlagen können daraus mehr Versuche machen; keinen Sieg garantieren oder neue Kampfwerte einführen. Nach jedem Sieg wird genau ein neuer Bereich praktisch ausprobiert: Helden, Tech-Werft, Basis. Munition und spätere Zusatzangebote bleiben kurze freiwillige Hinweise.

Pip führt als freundlicher Stationshelfer durch den Einstieg. Das schaltet Pip nicht als Kampfheld frei. Die Bilder zeigen seine Erklärrolle, keinen neuen Charakter oder neue Spielmechanik.

## A – Ablaufplan

„Pflicht“ heißt: Die betreffende Aktion wird im geführten Modus einmal selbst ausgeführt; andere Spielaktionen sind kurz gesperrt. Pause/Einstellungen und „Ohne Hilfe spielen“ bleiben erreichbar. Bei freiwilligen Hinweisen läuft die Bedienung normal weiter. Alle Geschenke unten sind ausdrücklich Vorschläge und müssen aus den echten vorhandenen Kosten abgeleitet werden. Keine neuen Preise oder fixen Belohnungsbeträge.

| Schritt | Wann / Auslöser | Bildschirm | Hervorgehoben | Genauer Hinweistext | Pflicht? | Erledigt, wenn … | Geschenk |
|---|---|---|---|---|---|---|---|
| 1 · `start_spielen` | Erster Besuch im Abenteuer-Pfad, Hilfe aktiv | Abenteuer-Pfad | `pfad.spielen` | Bereit für deinen ersten Einsatz?<br>Tippe auf Spielen. | Ja, im geführten Modus | Level 1 startet tatsächlich | **Vorschlag:** Energie – Nur fehlende Energie für den vorhandenen Eintrittspreis von Level 1; optional einen Wiederholungsversuch berücksichtigen, keine neue Eintrittsgebühr. |
| 2 · `kampf_held_waehlen` | Erste Heldenauswahl vor Kampf 1 | Kampf – Heldenauswahl | `kampf.heldenkarten` | Wähle deinen ersten Helden.<br>Alle drei können die Station schützen. | Ja, im geführten Modus | Eine der drei gültigen Karten wurde bestätigt; gewählter Held gespeichert | Keines; normale Spielbeute bleibt unverändert. |
| 3 · `kampf_plasma` | Erster sichtbarer Plasma-Verbrauch, kein anderer Hinweis aktiv | Kampf | `kampf.plasma_anzeige` | Dein Plasma füllt sich wieder auf.<br>Damit schießen deine Helden. | Freiwillig | Hinweis einmal sichtbar gewesen und nach vier Sekunden ausgeblendet | Keines; normale Spielbeute bleibt unverändert. |
| 4 · `kampf_energiekern` | Energiekern in Kampf 1 erstmals bereit | Kampf | `kampf.energiekern` | Der Energiekern ist bereit!<br>Tippe darauf und hol dir Plasma. | Ja, im geführten Modus | Der Kernschuss wurde wirklich ausgelöst; bloßer Tastendruck genügt nicht | Keines; normale Spielbeute bleibt unverändert. |
| 5 · `kampf_wellenkarte` | Erste Kartenwahl nach einer überstandenen Welle | Kampf – Kartenwahl | `kampf.wellenkarten` | Wähle eine Karte für dein Team.<br>Nimm einen Helden oder eine Verbesserung. | Ja, im geführten Modus | Eine tatsächlich angebotene Karte wurde angewendet | Keines; normale Spielbeute bleibt unverändert. |
| 6 · `sieg_beute` | Erster Sieg; reguläre Beute bereits korrekt verbucht | Sieg | `sieg.beute` | Geschafft! Das ist deine Beute.<br>Damit stärkst du deine Station. | Freiwillig | Spieler setzt den normalen Ablauf fort; kein zusätzlicher Abholklick durch das Tutorial | Keines; normale Spielbeute bleibt unverändert. |
| 7 · `helden_reiter` | Siegbildschirm verlassen, erster Heldenausbau noch offen | Abenteuer-Pfad | `navigation.helden` | Dein Held kann stärker werden.<br>Öffne den Reiter Helden. | Ja, im geführten Modus | Heldenübersicht wurde geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 8 · `helden_held_oeffnen` | Heldenübersicht geöffnet | Helden | `helden.starter_karte` | Tippe auf deinen ersten Helden.<br>Wir schauen uns seinen Ausbau an. | Ja, im geführten Modus | Detailseite des im ersten Kampf gewählten Helden ist offen | Keines; normale Spielbeute bleibt unverändert. |
| 9 · `helden_aufleveln` | Gültiger Heldenausbau sichtbar, Hilfsmittel vor dem Hinweis gesichert | Held aufleveln | `held.aufleveln` | Tippe auf Aufleveln.<br>So wird dein Held dauerhaft stärker. | Ja, im geführten Modus | Eine echte Erhöhung der Heldenstufe wurde gespeichert | **Vorschlag:** Gold und Karten für genau diesen Helden – Gold = max(0, aktueller Ausbaupreis − verfügbares Gold). Karten = max(0, benötigte Karten − eigene Karten dieses Helden). Bereits verdiente Siegbeute zuerst berücksichtigen. |
| 10 · `kampf_zwei_start` | Erster Heldenausbau abgeschlossen, zweiter Lernkampf noch offen | Abenteuer-Pfad | `pfad.spielen` | Teste deinen stärkeren Helden.<br>Tippe auf Spielen. | Ja, im geführten Modus | Nächster regulär verfügbarer Kampf startet | **Vorschlag:** Energie – Nur fehlende Energie für den vorhandenen Eintrittspreis des zweiten Lernkampfs. |
| 11 · `kampf_luftangriff` | Kampf 2: Gegnergruppe sichtbar und Luftangriff tatsächlich verfügbar | Kampf | `kampf.luftangriff` | Viele Gegner auf einmal?<br>Probiere den Luftangriff aus. | Freiwillig | Luftangriff wurde wirklich ausgelöst oder Spieler hat den freiwilligen Tipp geschlossen | **Vorschlag:** Ein Probe-Luftangriff – Vorschlag: genau eine Nutzung aus dem vorhandenen Booster-System, nur wenn nötig und freigegeben. Keine private gekaufte Nutzung erzwingen. |
| 12 · `kampf_medipack` | Ab Kampf 2: Schild beschädigt und Medipack verfügbar | Kampf | `kampf.medipack` | Dein Schild braucht Hilfe.<br>Mit dem Medipack kannst du es heilen. | Freiwillig | Medipack wirksam ausgelöst oder Tipp geschlossen | Keines; normale Spielbeute bleibt unverändert. |
| 13 · `upgrades_reiter` | Zweiter Sieg, reguläre Beute verbucht | Abenteuer-Pfad | `navigation.upgrades` | Jetzt stärken wir die Station.<br>Öffne Upgrades. | Ja, im geführten Modus | Upgrades ist geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 14 · `werft_modul_waehlen` | Tech-Werft geöffnet | Tech-Werft | `werft.verfuegbare_module` | Wähle eine verfügbare Verbesserung.<br>Sie hilft dir in jedem Kampf. | Ja, im geführten Modus | Ein tatsächlich ausbaubares Modul ist in der Detailbox ausgewählt | Keines; normale Spielbeute bleibt unverändert. |
| 15 · `werft_ausbauen` | Ausbaubares Modul gewählt; tatsächlicher Fehlbetrag geklärt | Tech-Werft | `werft.ausbauen` | Tippe auf Ausbauen.<br>Diese Verbesserung bleibt dir erhalten. | Ja, im geführten Modus | Eine echte Modulstufe wurde erhöht und gespeichert | **Vorschlag:** Gold – max(0, tatsächlicher Preis der gewählten verfügbaren Modulstufe − verfügbares Gold). Höchstens für den einen Übungsausbau. |
| 16 · `munition_tipp` | Nach dem Werft-Ausbau, bevor Kampf 3 startet | Upgrades | `upgrades.munition` | Hier verbesserst du dein Plasma.<br>Die sechs Punkte baust du unabhängig aus. | Freiwillig | Hinweis geschlossen oder vorhandenes Munitionsfenster geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 17 · `kampf_drei_start` | Werft-Pflichtausbau abgeschlossen, dritter Lernkampf noch offen | Abenteuer-Pfad | `pfad.spielen` | Die Station ist stärker geworden.<br>Starte den nächsten Kampf. | Ja, im geführten Modus | Dritter regulär verfügbarer Lernkampf startet | **Vorschlag:** Energie – Nur Fehlbetrag zum vorhandenen Eintrittspreis des dritten Lernkampfs. |
| 18 · `basis_reiter` | Dritter Sieg, normale Beute verbucht | Abenteuer-Pfad | `navigation.basis` | Zeit für dein Basislager.<br>Öffne den Reiter Basis. | Ja, im geführten Modus | Basislager ist geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 19 · `basis_gebaeude_oeffnen` | Basislager geöffnet | Basis | `basis.verfuegbares_gebaeude` | Tippe auf ein verfügbares Gebäude.<br>Hier versorgst du deine Station. | Ja, im geführten Modus | Baubarer Platz oder ausbaubares vorhandenes Gebäude ist geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 20 · `basis_bauen` | Gebäudedetail geöffnet; tatsächliche Voraussetzungen erfüllt | Basis – Gebäude | `basis.bauen_oder_ausbauen` | Baue das Gebäude oder baue es aus.<br>Es sammelt mit der Zeit Nachschub. | Ja, im geführten Modus | Eine echte Bau-/Ausbaustufe ist gespeichert oder ein im bestehenden Spiel zeitgebundener Bauauftrag wurde bestätigt | **Vorschlag:** Gold – max(0, tatsächlicher vorhandener Bau-/Ausbaupreis − verfügbares Gold). Nur ein Übungsvorgang. |
| 21 · `basis_einsammeln` | Erstmals wirklich abholbarer Lagerinhalt, frühestens beim Basisbesuch | Basis | `basis.lager_einsammeln` | Hier wartet Nachschub.<br>Sammle ihn ein. | Freiwillig | Vorhandener Ertrag wurde tatsächlich ins Inventar gebucht oder freiwilliger Tipp geschlossen | Keines; normale Spielbeute bleibt unverändert. |
| 22 · `abschluss` | Die drei Pflichtkäufe beziehungsweise bereits erledigten passenden Aktionen sind anerkannt | Abenteuer-Pfad oder vorhandener Siegesabschluss | `tutorial.abschliessen` | Du bist bereit für die Station!<br>Viel Spaß bei deinem nächsten Einsatz. | Freiwillig | Abschluss geschlossen; Hauptführung als abgeschlossen gespeichert | **Vorschlag:** Optionaler Abschlussbonus – Nur als Vorschlag: kleinstes bereits konfiguriertes Goldpaket, falls vom Entwickler freigegeben. Andernfalls nur die normale bereits verbuchte Siegesbeute feiern; keine neue Menge festlegen. |
| 23 · `spaeter_taeglich` | Erster späterer Besuch mit wirklich abholbarer Tagesbelohnung | Abenteuer-Pfad | `aktionen.taeglich` | Dein tägliches Geschenk wartet.<br>Du kannst es hier abholen. | Freiwillig | Tipp geschlossen oder bestehende Tagesbelohnung geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 24 · `spaeter_missionen` | Eine erste Mission ist erfüllt und abholbar | Abenteuer-Pfad | `aktionen.missionen` | Du hast eine Aufgabe geschafft.<br>Hier wartet deine Belohnung. | Freiwillig | Tipp geschlossen oder Missionen geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 25 · `spaeter_battlepass` | Pass bereits freigeschaltet und erstmals ein Eintrag abholbar | Abenteuer-Pfad | `aktionen.battle_pass` | Deine Pass-Punkte zählen hier.<br>Schau dir deine Belohnungen an. | Freiwillig | Tipp geschlossen oder vorhandener Pass geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 26 · `spaeter_talente` | Talente vorhanden und erstmals ein Stern regulär nutzbar | Upgrades | `upgrades.talente` | Mit Sternen erhältst du Talente.<br>Hier findest du sie. | Freiwillig | Tipp geschlossen oder Talente geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 27 · `spaeter_gluecksrad` | Erste vorhandene kostenlose Drehung wirklich verfügbar | Abenteuer-Pfad | `aktionen.gluecksrad` | Eine kostenlose Drehung wartet.<br>Du findest sie hier. | Freiwillig | Tipp geschlossen oder Glücksrad geöffnet | Keines; normale Spielbeute bleibt unverändert. |
| 28 · `spaeter_modi` | Spielmodi nach bestehenden Regeln erstmals freigeschaltet | Abenteuer-Pfad | `aktionen.modi` | Lust auf eine neue Herausforderung?<br>Hier findest du weitere Spielmodi. | Freiwillig | Tipp geschlossen oder vorhandene Modi geöffnet | Keines; normale Spielbeute bleibt unverändert. |

### Bedingungen und sichere Abkürzungen

- Der Starter bleibt frei wählbar. Das erste Aufleveln folgt diesem Helden; Brocken auf dem Bild ist nur ein Beispiel. Karten müssen zum betreffenden Helden passen. Bereits passende ausgeführte Aktionen werden anerkannt.
- Tech-Werft: nur wirklich verfügbare Module. Die sechs Munitionsverbesserungen sind parallel und unabhängig; dort wird kein weiterer Pflichtkauf verlangt. Die Werft selbst behält ihre vorhandenen Voraussetzungen.
- Basis: ein nach vorhandenen Regeln baubares oder ausbaubares Gebäude verwenden. Lager erst erklären, wenn Inhalt abholbar ist. Ist es leer, darf der Spieler sofort weiterspielen; der Sammelhinweis kommt später. Keine erfundene Sofortproduktion oder Wartezeitverkürzung.
- Ein Fehlbetrag wird erst direkt vor dem Übungskauf berechnet. Vorhandene Währung und reguläre Beute zählen zuerst. Die Gutschrift und ihr Einmalmerkmal müssen zusammen gespeichert werden. Ein Neustart darf keine zweite Auszahlung erzeugen.
- Nicht erreichbare Zielknöpfe, Maximalstufen oder fehlende Freischaltungen dürfen niemals eine Sperre ohne Ausweg erzeugen. Ziel wechseln, bereits erfülltes Ziel anerkennen oder die Hilfe verlassen lassen.

## B – Empfehlungen zu den offenen Fragen

### Pflicht oder überspringbar?

Für neue Spieler eine klare Führung anbieten: Heldenaufstieg, ein Werft-Ausbau und ein Basis-Bau/Ausbau sind im geführten Modus Pflicht. Gleichzeitig von Anfang an „Ohne Hilfe spielen“ anbieten und zugänglich lassen. So bleiben die drei Kernhandlungen verbindlich, wenn der Spieler die Führung nutzt, und erfahrene Spieler müssen keine erneuten Käufe absolvieren. Freie Starter- und Modulauswahl bewahren. Tägliches Geschenk, Missionen, Talente, Glücksrad, Pass und Modi nie als Pflichtverkauf oder Pflichtbesuch einbauen.

### Kampf pausieren?

Die erste Heldenwahl und die erste Wellenkarte nutzen den ohnehin vorhandenen Entscheidungszustand. Beim ersten bereiten Energiekern kurz vollständig pausieren; der Zielklick löst die Aktion aus und setzt den Kampf fort. Gegnerbewegung, Schaden, Spawns und kampfrelevante Ladezeiten gemeinsam anhalten, sonst entsteht ein unfairer Leerlauf. Keine neue Pause während eines noch ladenden Kerns. Plasma nur beiläufig vier Sekunden erklären; freiwillige Booster-Hinweise ohne Sperre. Bei akuter Gefahr den Tipp verschieben, statt den Kampf mit einem großen Fenster zu verdecken.

### Verlust, Schließen der App, Erfahrung?

**Niederlage:** Siegabhängige Menüabschnitte bleiben offen. Bereits ausprobierte Kern-, Karten- und Auswahlaktionen gelten weiter als gelernt. Beim nächsten Versuch nur fehlende Hinweise zeigen. Keine erneuten Hinweise bei jeder Niederlage und kein Kaufzwang. Ein vorgeschlagener Energie-Startzuschuss muss vorher freigegeben sein und darf keine Endlosschleife von Gratisbelohnungen erzeugen. Ist die vorhandene Energie verbraucht und kein Zuschuss freigegeben, das bestehende Spielverhalten respektieren; Hilfe verlassen bleibt möglich.

**App geschlossen:** Den Fortschritt an bestätigten Spielhandlungen sichern, nicht beim Anzeigen einer Blase. Nach Rückkehr den wirklichen Spielstand prüfen. Eine schon erhöhte Heldenstufe nicht erneut kaufen lassen. Offene Gutschriften anhand ihres Einmalschlüssels abgleichen. Befindet sich die App nicht mehr im Kampf, keinen schwebenden Kern-Hinweis über einem Menü anzeigen. Bei fehlendem Ziel die Sperre lösen.

**Kennt sich aus:** „Ohne Hilfe spielen“ beendet die Führung ohne Strafe. Normale, ohnehin notwendige Helden- und Kartenentscheidungen bleiben Teil des Spiels. Bereits erfüllte Lernziele anerkennen; keine rückwirkende zweite Geschenkserie. Neue freiwillige Hinweise nur zeigen, wenn ihr Inhalt für diesen Spieler wirklich neu und verfügbar ist.

### Wie viele Hinweise im ersten Kampf?

**Vier kurze Einblendungen reichen:** Held wählen, Plasma sehen, den ersten bereiten Kern antippen, erste Wellenkarte wählen. Nur drei davon lenken die Eingabe; zwei fallen ohnehin in Entscheidungsphasen. Keine zusätzlichen Bildschirmseiten. Luftangriff erst im zweiten Kampf bei einer echten Gegnergruppe anbieten, Medipack bei wirklichem Schildschaden und vorhandener Nutzung. Nie zwei Hinweise gleichzeitig.

### Was lässt sich von bekannten Handyspielen ableiten?

Supercell beschreibt für Clash Royale Übungskämpfe gegen Bots ohne Gewinn oder Verlust von Ressourcen. Das belegt einen geschützten Raum zum Ausprobieren, aber keine konkrete Pflicht-Tutorial-Abfolge. Für dieses Spiel leite ich daraus ab: die erste Handlung sicher zeigen und kostspieliges Fehlbedienen vermeiden; **keinen neuen Trainingsmodus erfinden**. [Offizieller Supercell-Support](https://support.clashroyale.com/hc/en-us/articles/49484905512219-Training-Camp-Practice-Mode).

King unterscheidet bei Candy Crush Hilfsmittel vor, während und nach einem Level und weist darauf hin, dass nicht jedes Hilfsmittel in jedem Level verfügbar ist. Daraus leite ich ab: Hinweise am passenden Ort und erst bei verfügbarer Aktion zeigen, statt am Anfang alles zu erklären. Diese Übertragung ist eine Designempfehlung, kein Nachweis einer bestimmten Erfolgsquote. [Offizieller King-Support](https://candycrush.zendesk.com/hc/en-us/articles/360000750998-What-are-Boosters). Keine fremden Grafiken verwenden. Quellen geprüft am 04.11.2026.

## C – Gestaltung in Kürze

Dunkelviolette Hinweisblase mit feinem Goldrand, Pip klein an der Seite, maximal zwei Textzeilen. Nur das Ziel bleibt in einem klar abgegrenzten Lichtfenster sichtbar. Der Rest wird dezent abgedunkelt; nicht die ganze Brücke mit Effekten verdecken. Eine kleine weiße Zeigerhand pulsiert sanft neben dem Ziel, niemals darüber.

„Schritt 1 von 5“ bis „Schritt 5 von 5“ zählt die fünf Lernabschnitte Spielen, Kampf, Helden, Upgrades, Basis. Mehrere kleine Aktionen innerhalb eines Abschnitts ändern diesen Zähler nicht. Spätere freiwillige Tipps tragen keinen widersprüchlichen Sechser-Zähler. Im Abschluss 5/5 und ein ruhiger kurzer Lichtakzent; normale vorhandene Beute feiern. Ein zusätzlicher Abschlussbonus bleibt ein ausdrücklich zu genehmigender Vorschlag ohne neu erfundene Zahl.

Die Einbauvorgaben, Zielpositionen und PNG-Bausteine stehen in `LIESMICH_CLAUDE.md`. Die Entwürfe sind keine lauffähigen Godot-Oberflächen.
