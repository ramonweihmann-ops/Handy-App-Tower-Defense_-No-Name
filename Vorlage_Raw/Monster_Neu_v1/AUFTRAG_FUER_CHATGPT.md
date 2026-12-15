# Neun Monster komplett neu entwerfen – Auftrag für ChatGPT, danach Meshy (Stand 15.12.2026)

Wunsch des Nutzers vom 15.12.2026 (Seite „Monsterschau“): Diese neun Figuren gefallen nicht mehr (am selben Tag kamen Goldbrecher, Sturmwolke, Schlangenkönigin, Schlangenzauberin und – nur ausgeschmückt – der Edelsteingolem dazu). Sie wirken
plump und passen nicht zu den übrigen Monstern. Sie werden **nicht nachgebessert, sondern komplett neu entworfen**
(ChatGPT), dann in Meshy gebaut, dann von Claude ins Spiel gebracht. Alle anderen Monster bleiben, wie sie sind.

| Nr. | ID | Name | Welt | Level | Stärke |
|---|---|---|---|---|---|
| 1 | `schleimling` | Schleimling | 1 Schleim-Welt | 1–5 | leicht |
| 2 | `panzerkaefer` | Panzerkäfer | 1 Schleim-Welt | 1–5 | stark |
| 3 | `schleimmutter_krone` | Schleimmutter | 1 Schleim-Welt | 1–5 | Boss |
| 4 | `frost_schleimling` | Frostknäuel | 3 Frostmond | 11–15 | leicht |
| 5 | `gift_schleimling` | Giftkaulquappe | 5 Giftsumpf | 21–25 | leicht |
| 6 | `nebel_schleimling` | Nebelirrlicht | 8 Nebelfelder | 36–40 | leicht |
| 7 | `glitzer_krabbler` | Glitzerwicht | 16 Glitzerschlucht | 76–80 | leicht |
| 8 | `sturm_schleimling` | Gewittertropfen | 17 Wolkenwirbel | 81–85 | leicht |
| 9 | `nest_schleimling` | Schlüpfling | 31 Schlangennest | 151–155 | leicht |
| 10 | `glitzer_brecher` | Goldbrecher | 16 Glitzerschlucht | 76–80 | stark (nachgereicht) |
| 11 | `sturm_wolke` | Sturmwolke | 17 Wolkenwirbel | 81–85 | Boss (nachgereicht) |
| 12 | `schlangen_koenigin` | Schlangenkönigin | 31 Schlangennest | 151–155 | Boss (nachgereicht) |
| 13 | `schlangen_zauberin` | Schlangenzauberin | 32 Thron der Zauberin | 156–160 | Boss (nachgereicht) |
| 14 | `edelstein_golem` | Edelsteingolem | 16 Glitzerschlucht | 76–80 | Boss, nur ausschmücken (nachgereicht) |

Bilder in `Vorlage_Raw/Monster_Neu_v1/bisher/` (die Prompts verlinken sie direkt, ChatGPT öffnet sie selbst):

- `stil_gute_monster.png` – zwölf Monster, die bleiben und gefallen: **so soll das Ergebnis wirken**
- `stil_bosse.png` – sieben Bosse, die bleiben: Maßstab für die neuen Bosse
- `<id>_welt.png` – die ganze Welt der Figur: sie selbst (rot „dieses“) und die Monster, die bleiben
- `<id>_vorn.png`, `<id>_schraeg.png` – so sieht die Figur heute aus (nur zur Orientierung, **nicht übernehmen**)

## Ablauf und Kosten

- **Schritt A1 – zwei Entwürfe je Monster** (nur von vorn), ChatGPT, kostenlos. Der Nutzer wählt je Monster einen.
- **Schritt A2 – drei Ansichten** (vorn, links, hinten) des gewählten Entwurfs, ChatGPT, kostenlos.
- **Schritt B – Meshy:** erst nach Freigabe der Entwürfe **und** der Credits durch den Nutzer. Schätzung nach der
  Boss-Runde vom 14.12. (5 Modelle ≈ 150 Credits): **etwa 420 Credits für vierzehn Modelle**.
- **Danach Claude:** Skelett und Bewegungen, Verkleinern, Prüfbilder neben den heutigen Figuren, Einbau nach Freigabe.

---

## Prompt 0 – einmal zu Beginn

```text
Ich entwickle ein Handyspiel (Tower Defense, kindgerechter Comic-Stil). Du entwirfst mir neun Monster komplett
neu, als Bildvorlagen für 3D-Modelle, die danach in Meshy (Bild-zu-3D) gebaut werden.

Alle Vorlagen liegen im öffentlichen GitHub-Repo „ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name“,
Zweig „claude/amazing-hypatia-yl59v4“, Ordner „Vorlage_Raw/Monster_Neu_v1/bisher/“.
Bitte öffne die Bilder direkt über die Links, die ich dir jeweils angebe.

Stil-Vorbild (bitte jetzt öffnen):
https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_gute_monster.png
Darauf sind zwölf Monster aus dem Spiel, die bleiben und gut ankommen. Genau so sollen die neuen wirken:
- handmodellierter 3D-Comic-Look, kräftige, satte Farben, wenige große Formen statt vieler kleiner Details
- klare, unverwechselbare Silhouette mit einem markanten Merkmal (Flosse, Blüte, Hörner, Panzerplatte …)
- große weiße Augen mit dunklen Pupillen und dicken, dunklen Augenbrauen: frech, angriffslustig, nicht gruselig
- feste, definierte Körper mit Struktur (Platten, Schuppen, Blätter, Facetten), nichts Zerfließendes oder Plumpes
- eine Hauptfarbe, eine Nebenfarbe, ein kräftiger Akzent (wie Türkis mit Orange, Grün mit Lila)

Die alten Figuren wirken plump, formlos und passen nicht zu diesen zwölf. Nichts vom alten Design übernehmen,
nur Name, Welt und Rolle bleiben.

Regeln für jedes Bild:
- eine Figur, ganzer Körper, von vorn, schlichter heller Hintergrund, keine Schrift, kein Boden, kein Schatten
- nichts schwebt frei in der Luft (Funken, Blitze, Nebel, Kronen nur fest am Körper)
- keine dünnen, frei abstehenden Teile (Fäden, Fühler, Ketten, Schwanzspitzen wie Peitschen), die beim 3D-Bau
  abbrechen; lieber dick und rund
- Figuren mit Armen und Beinen in A-Pose: Arme etwa 40 Grad abgespreizt, Hände leer, Beine hüftbreit, klare
  Lücken zwischen Armen, Beinen und Körper
- Tiere mit vielen Beinen: alle Beine sichtbar und voneinander getrennt
- Maul geschlossen oder leicht offen mit kleinen Zähnen

Ich schicke dir jetzt die Monster einzeln, jeweils mit dem Link zum Bild ihrer Welt (rot markiert ist das
Monster, das neu wird; „bleibt“ heißt: daran soll sich das neue anpassen). Pro Monster bitte zwei
unterschiedliche Entwürfe nebeneinander auf einem Bild, links „A“, rechts „B“.
```

## Prompts 1–9 – je Monster eine Nachricht

### 1 · Schleimling

```text
Monster 1: „Schleimling“, Welt 1 „Schleim-Welt“, leichtes Monster (das kleinste und schnellste, kommt in
Scharen, das erste Monster, das Spieler sehen).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schleimling_welt.png
Der Tentakler bleibt; Panzerkäfer und Schleimmutter werden ebenfalls neu entworfen.
Idee: ein kleiner, frecher Schleim mit fester Form, kein Pfützen-Klumpen. Glänzendes, halb durchsichtiges
Türkis-Gelee mit sichtbarem dunklerem Kern oder Bläschen innen, eine klare Grundform (z. B. Gummibonbon- oder
Tropfenform mit eingedrehter Spitze oben), dazu ein Akzent in Lila. Er hüpft: kurze Stummelfüße oder gar keine.
Muss als Junges der Schleimmutter erkennbar sein. Zwei Entwürfe A und B.
```

### 2 · Panzerkäfer

```text
Monster 2: „Panzerkäfer“, Welt 1 „Schleim-Welt“, starkes Monster (langsam, sehr viel Rüstung).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/panzerkaefer_welt.png
Er muss sich deutlich von den anderen Käfern im Spiel unterscheiden: Borkenkäfer (Rinde und Moos),
Kristallkäfer (Kristalle), Skarabäus (Gold).
Idee: ein schwerer, breiter Käfer mit hoch gewölbtem, glänzendem Panzer wie ein Helm, vorn ein großer Rammschild
oder ein kurzes dickes Horn, Panzerplatten in Lila mit türkis leuchtenden Schleim-Fugen, das Gesicht schaut
unter dem Panzerrand hervor. GENAU SECHS kräftige Beine, drei je Seite, gut voneinander getrennt (bitte
nachzählen). Zwei Entwürfe A und B.
```

### 3 · Schleimmutter

```text
Monster 3: „Schleimmutter“, Boss der Welt 1 „Schleim-Welt“. Sie ist die Mutter des Schleimlings aus Monster 1:
gleiches Material, gleiche Farben, aber riesig, mächtig und königlich.
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schleimmutter_krone_welt.png
Idee: ein großer, aufrechter Schleimkörper (höher als breit, keine flache Pfütze) mit zwei kurzen, dicken
Armwülsten, eine goldene Krone fest auf dem Kopf, im Inneren ein großer leuchtender Kern, vielleicht zwei, drei
kleine Schleimlinge, die fest an ihr kleben. Bossig-wütendes Gesicht. Zwei Entwürfe A und B.
```

### 4 · Frostknäuel

```text
Monster 4: „Frostknäuel“, Welt 3 „Frostmond“, leichtes Monster (klein, schnell, in Scharen).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/frost_schleimling_welt.png
Eisschwinge, Gletscherpanzer und Frost-Yeti bleiben, das Frostknäuel muss zu ihnen passen (weißes Fell,
eisblaue Kristalle, kleine Hörner, blaues Gesicht).
Idee: ein kleines, kompaktes Schneewesen mit klarer Form statt einer Fellkugel, z. B. ein Schneeball-Kobold mit
Eiskristall-Kamm auf dem Kopf, blauem Gesicht, zwei kurzen Füßen und kleinen Hörnchen, Fell in wenigen großen
Büscheln. Zwei Entwürfe A und B.
```

### 5 · Giftkaulquappe

```text
Monster 5: „Giftkaulquappe“, Welt 5 „Giftsumpf“, leichtes Monster (klein, schnell).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/gift_schleimling_welt.png
Moorschlurfer, Pilzpanzer und Giftkröte (Boss) bleiben. Die Kaulquappe ist wie ein freches Kind der Giftkröte:
giftgrün, lila Flecken, gelbe Giftpunkte, heller Bauch, kleine lila Pilze.
Idee: eine Kaulquappe mitten in der Verwandlung: großer runder Kopf, kurzer, dicker Ruderschwanz (keine dünne
Spitze), zwei kleine Hinterbeinchen zum Hüpfen, ein kleiner lila Pilz auf dem Kopf, gelbe Augen wie die Kröte.
Zwei Entwürfe A und B.
```

### 6 · Nebelirrlicht

```text
Monster 6: „Nebelirrlicht“, Welt 8 „Nebelfelder“, leichtes Monster (klein, schnell, schwebt).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/nebel_schleimling_welt.png
Geisterflatterer, Nebelhüne und Nebelgeist (Boss) bleiben: Lavendel, Lila, Weiß, weiche Geisterformen.
Es muss sich vom Geisterlein aus einer späteren Welt unterscheiden (grau-türkiser Geist mit Kapuze).
Idee: ein kleines Irrlicht mit Persönlichkeit, z. B. ein Lavendel-Geistchen, dessen Kopf eine kalte, feste
Flamme ist (als Form modelliert, nicht als Effekt), mit kleinen Ärmchen und einem dicken, eingerollten
Nebelschweif statt Beinen. Zwei Entwürfe A und B.
```

### 7 · Glitzerwicht

```text
Monster 7: „Glitzerwicht“, Welt 16 „Glitzerschlucht“, leichtes Monster (klein, flink, läuft auf zwei Beinen).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/glitzer_krabbler_welt.png
Der Facettenfalter bleibt: Saphirblau, Gold, Smaragdgrün, facettierte Edelsteine. Der Goldbrecher (stark)
wird ebenfalls neu entworfen, der Edelsteingolem (Boss) wird überarbeitet; Glitzerwicht und Goldbrecher sollen
wie aus einer Bande wirken.
Idee: ein kleiner, flinker Edelstein-Kobold: kompakter Körper aus facettiertem Saphir, große spitze Ohren,
ein Edelstein auf der Stirn, goldene Armreifen und Gürtel, kurze kräftige Beine. Zweibeiner in A-Pose, Hände
leer. Zwei Entwürfe A und B.
```

### 8 · Gewittertropfen

```text
Monster 8: „Gewittertropfen“, Welt 17 „Wolkenwirbel“, leichtes Monster (klein, schnell).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/sturm_schleimling_welt.png
Sturmflügler, Donnerbrecher und Sturmwolke (Boss) bleiben: Sturmblau, weiße Wolken, gelbe Blitze.
Idee: ein kleiner Gewitter-Wicht in Tropfenform, aber mit Charakter: dunkelblauer Körper mit gelben
Blitz-Adern, eine weiße Wolkenhaube als Haar, ein fester gezackter Blitz als Schwanz oder Horn, kurze
Stummelfüße. Zwei Entwürfe A und B.
```

### 9 · Schlüpfling

```text
Monster 9: „Schlüpfling“, Welt 31 „Schlangennest“, leichtes Monster (klein, schnell).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/nest_schleimling_welt.png
Haubenflatterer und Schuppenpanzer bleiben: lila Schuppen, rosa Leuchtlinien, weiße Fangzähne, goldene
Schmuckringe. Die Schlangenkönigin (Boss) wird als Monster 12 ebenfalls neu entworfen.
Idee: ein frisch geschlüpftes Schlangenbaby, das noch in seiner Eierschale steckt: unten die halbe Schale
(cremeweiß mit rosa leuchtenden Rissen) als Standfuß, oben der Kopf mit großen Babyaugen, kleinen Fangzähnen und
einem Stück Schale als Helm. Klar erkennbar als Kind der Schlangenkönigin. Zwei Entwürfe A und B.
```

### 10 · Goldbrecher (nachgereicht am 15.12.)

```text
Monster 10: „Goldbrecher“, Welt 16 „Glitzerschlucht“, starkes Monster (langsam, robust, viel Lebenspunkte),
läuft auf zwei Beinen.
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/glitzer_brecher_welt.png
So sieht er heute aus (nur zur Orientierung, NICHT übernehmen): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/glitzer_brecher_vorn.png
Der Facettenfalter bleibt: Saphirblau, Gold, Smaragdgrün, facettierte Edelsteine. Der Edelsteingolem (Boss)
wird als Monster 14 überarbeitet. Der Glitzerwicht (Monster 7) wird ebenfalls neu; Goldbrecher und Glitzerwicht sollen wie aus einer Bande wirken,
der Goldbrecher ist der große, schwere Bruder. Er darf kein Mensch im Superhelden-Anzug sein wie heute,
sondern ein Wesen aus der Schlucht.
Idee: ein breiter, gedrungener Edelstein-Schläger: Körper aus rauem Goldgestein mit eingewachsenen blauen und
grünen Kristallen auf Schultern und Rücken, riesige Hände aus Gold (leer, nichts darin), kurze, sehr
dicke Beine, kleiner Kopf tief zwischen den Schultern mit grimmigem Gesicht und einem kurzen Kristallhorn.
Wenige große Formen, keine dünnen Spitzen. Zweibeiner in A-Pose, Hände leer. Zwei Entwürfe A und B.
```

### 11 · Sturmwolke (nachgereicht am 15.12.)

```text
Monster 11: „Sturmwolke“, Boss der Welt 17 „Wolkenwirbel“ (Level 81–85). Bitte ein schönes, neues Boss-Design.
Du musst dich nicht an die heutige Figur halten, aber das Motto bleibt: eine lebendige, wütende Gewitterwolke
mit Blitzen. Und sie muss vom Stil her zu den anderen Monstern passen (Stil-Vorbild aus der ersten Nachricht).
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/sturm_wolke_welt.png
So sieht sie heute aus (nur zur Orientierung): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/sturm_wolke_vorn.png
Sturmflügler und Donnerbrecher bleiben: Sturmblau, weiße Wolken, gelbe Blitz-Adern. Der Gewittertropfen
(Monster 8) wird neu und ist ihr Kind: gleiche Farben, gleiche Blitz-Adern. Sie muss sich klar vom
Donnerriesen aus der nächsten Welt unterscheiden (ein weiß-blauer Riese auf zwei Beinen), also kein Riese
mit Beinen.
Was sie heute nicht hat und braucht: einen festen Körper mit klarer Silhouette, eine Persönlichkeit und
Boss-Präsenz. Nicht nur ein Wattebausch mit Gesicht, und keine Blitze, die lose unter ihr hängen.
Idee: ein mächtiger Gewitterwolken-Boss aus wenigen großen, festen Wolkenballen (oben hell, unten
dunkles Sturmblau bis Violett), großes wütendes Gesicht mit weißen Augen, dicken Brauen und breitem Maul,
zwei kräftige Wolkenarme mit dicken Fäusten, eine Krone oder ein Kamm aus gezackten gelben Blitzen fest
auf dem Kopf, gelbe Blitz-Adern, die über den Körper laufen. Unten läuft der Körper in einen dicken,
gedrehten Wirbel aus (wie ein kleiner Tornado), auf dem sie schwebt. Alles fest verbunden, dicke Formen,
keine dünnen Blitzfäden. Zwei Entwürfe A und B, gern deutlich unterschiedlich.
```

### 12 · Schlangenkönigin (nachgereicht am 15.12.)

```text
Monster 12: „Schlangenkönigin“, Boss der Welt 31 „Schlangennest“ (Level 151–155). Bitte ein neues,
ausgearbeitetes Boss-Design. Sie bleibt eine Königskobra ohne Arme und Beine.
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_koenigin_welt.png
So sieht sie heute aus (nur zur Orientierung, zu glatt und zu einfach): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_koenigin_vorn.png
Boss-Vorbilder, zu denen sie passen muss (gleicher Comic-3D-Stil, ähnliche Detailtiefe, nicht auffälliger
oder realistischer als diese): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_bosse.png
Haubenflatterer und Schuppenpanzer bleiben: lila Schuppen, rosa Leuchtlinien, weiße Fangzähne, goldene
Schmuckringe. Der Schlüpfling (Monster 9) wird neu und ist ihr Kind.

Das ist besonders wichtig:
- eine kräftige, klar erkennbare Kobra-Form: aufgerichteter Oberkörper mit dickem, muskulösem Hals und einer
  großen, weit gespreizten Kobra-Haube (Nackenschild) mit Muster auf der Vorderseite
- der Schwanz liegt als dicke, ordentliche Spirale (zwei Windungen) eng um den Unterkörper, wie ein Sockel;
  die Windungen liegen sauber aufeinander, die Schwanzspitze ist kurz, dick und liegt an, nichts hängt lose
- deutliche Schuppen mit Struktur: große Bauchschuppen-Platten in Hell-Lila, Rückenschuppen in kräftigem
  Violett, rosa leuchtende Linien als Muster
- bissige Schlangenaugen: gelb oder giftgrün mit senkrechten Schlitzpupillen, dicke, böse Brauenwülste
- bissiges Maul: leicht geöffnet, zwei lange Giftzähne plus kleine Zähne, kurze, dicke gespaltene Zunge
- eine große goldene Krone fest auf dem Kopf (mit einem großen Edelstein vorn), gut sichtbar
Sie soll sich nicht zu sehr von den anderen Bossen abheben: freches Comic-Gesicht, wenige große Formen,
satte Farben, kein Horror. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden.
Zwei Entwürfe A und B.
```

### 13 · Schlangenzauberin (nachgereicht am 15.12.)

```text
Monster 13: „Schlangenzauberin“, Boss der Welt 32 „Thron der Zauberin“ (Level 156–160), der letzte und
stärkste Boss des Spiels. Bitte ein neues, ausgearbeitetes Boss-Design im Medusa-Stil: Oberkörper einer
Frau, Unterkörper ein dicker Schlangenschwanz, Schlangen statt Haaren.
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_zauberin_welt.png
So sieht sie heute aus (nur zur Orientierung): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/schlangen_zauberin_vorn.png
Boss-Vorbilder, zu denen sie passen muss (gleicher Comic-3D-Stil, ähnliche Detailtiefe, nicht auffälliger
oder realistischer als diese): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_bosse.png
Haubenwicht, Zirkelzischer und Thronwächter bleiben: Violett, Hell-Lila, rosa Leuchtlinien, goldene Ringe.
Sie ist eine Verwandte der Schlangenkönigin (Monster 12): gleiche Farben, gleiche Schuppen.

Das ist besonders wichtig:
- der Unterkörper ist ein dicker, kräftiger Schlangenschwanz, der in einer sauberen, eng anliegenden Windung
  am Boden liegt (wie ein Sockel), mit großen Bauchschuppen-Platten; die Spitze kurz, dick und anliegend
- ein schöner, weiblicher Oberkörper im Medusa-Stil: schlanke Taille, angedeutete Figur, goldener
  Brust- und Schulterschmuck, ein Gürtel dort, wo der Schwanz beginnt; kindgerecht, nicht freizügig
- Haare aus 5 bis 7 Schlangenköpfen auf dicken, kurzen Hälsen, die vom Kopf nach außen stehen, jede mit
  eigenen bissigen Augen und kleinen Giftzähnen; die Schlangen berühren sich nicht und haben Lücken dazwischen
- das Gesicht bissig und mächtig: Schlangenaugen (gelb oder giftgrün, Schlitzpupillen), böse Brauen,
  ein überlegenes, leicht geöffnetes Lächeln mit kleinen Giftzähnen, ein goldenes Diadem auf der Stirn
- zwei Arme in A-Pose, deutlich vom Körper weg, Hände offen und leer mit fünf klar getrennten Fingern
  (die Arme und Finger sollen sich später bewegen lassen)
Sie soll sich nicht zu sehr von den anderen Bossen abheben: freches Comic-Gesicht, wenige große Formen,
satte Farben, kein Horror. Ganzer Körper, schlichter heller Hintergrund, keine Schrift, kein Boden, keine
Zauber-Effekte in der Luft. Zwei Entwürfe A und B.
```

### 14 · Edelsteingolem (nachgereicht am 15.12.)

```text
Monster 14: „Edelsteingolem“, Boss der Welt 16 „Glitzerschlucht“ (Level 76–80). Hier bitte KEIN neues
Design: Form, Körperbau und Farben bleiben, wie sie sind. Er soll nur ausgeschmückt, plastischer und
hochwertiger werden, damit er zu den überarbeiteten Bossen passt.
So sieht er heute aus (das ist die Vorlage, bitte eng daran halten): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/edelstein_golem_vorn.png
Schräg von der Seite: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/edelstein_golem_schraeg.png
Bild der Welt: https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/edelstein_golem_welt.png
Boss-Vorbilder für Detailtiefe und Stil (nicht auffälliger oder realistischer als diese): https://raw.githubusercontent.com/ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name/claude/amazing-hypatia-yl59v4/Vorlage_Raw/Monster_Neu_v1/bisher/stil_bosse.png
Der Facettenfalter bleibt; Glitzerwicht (Monster 7) und Goldbrecher (Monster 10) werden neu, der Golem ist
ihr Anführer.

Was bleibt: der breite, runde, dunkelgrüne Steinkörper, die goldene Rüstung (Schulterplatten, Armstulpen,
Gürtel mit Lendenschutz), die goldene Krone mit grünen Edelsteinen, der große Smaragd in der Brust, das
grimmige Gesicht mit gelben Augen, die großen Hände und kurzen, dicken Beine.
Was besser werden soll:
- der Steinkörper bekommt Struktur: leichte Felsfacetten, Risse und Kanten statt glattem Plastik, an
  Schultern, Rücken und Unterarmen eingewachsene grüne und blaue Kristalle (dick, fest, keine Spitzen)
- die Rüstung bekommt Gravuren, Nieten und Ränder, sie wirkt wie echtes, schweres Gold
- die Edelsteine sind geschliffen (facettiert) und leuchten von innen
- das Gesicht bissiger: tiefere Augenhöhlen, dicke Steinbrauen, ein breites Maul mit kantigen Steinzähnen
- die Krone größer und prächtiger, fest auf dem Kopf
- die Hände: große Steinhände mit vier dicken, klar getrennten Fingern, offen und leer
Zweibeiner in A-Pose, Arme deutlich vom Körper weg, Beine hüftbreit. Ganzer Körper, schlichter heller
Hintergrund, keine Schrift, kein Boden. Zwei Entwürfe A und B (A näher an heute, B etwas mutiger).
```

---

## Prompt 10 – drei Ansichten (nach der Auswahl des Nutzers)

Für jedes Monster mit dem gewählten Entwurf (A oder B) einzeln senden:

```text
Bitte von Entwurf [A/B] des Monsters „[Name]“ drei einzelne Bilder als Vorlage für Meshy:
1. von vorn, 2. von der linken Seite, 3. von hinten.
Gleiche Figur, gleiche Farben, gleiche Proportionen in allen drei Bildern, ganzer Körper, schlichter heller
Hintergrund, keine Schrift, kein Boden, kein Schatten. Figuren mit Armen in A-Pose, Hände leer. Alle Beine
sichtbar und getrennt.
```

Ablage: `Vorlage_Raw/Monster_Neu_v1/entwurf/` – zuerst `<id>_A.png` und `<id>_B.png` (Schritt A1), nach der Auswahl
`<id>_vorn.png`, `<id>_links.png`, `<id>_hinten.png` (Schritt A2).

---

## Stand 15.12.2026 abends: Auswahl steht

Der Nutzer hat alle 14 Entwürfe in `entwurf/<id>_vorn.png` so freigegeben, wie ChatGPT sie abgelegt hat
(Edelsteingolem = Variante B in `edelstein_golem_vorn.png`, Schlüpfling bleibt ohne Standfläche wie entworfen).

Ansichten: Die Monster sieht man im Spiel fast nur von vorn und schräg oben, nie von hinten. Darum geht
Meshy für zwölf Figuren nur mit der Vorderansicht. Drei Ansichten (vorn, links, hinten) nur für die zwei
Figuren, bei denen Meshy sonst raten müsste, was das Modell kaputt macht:

- `panzerkaefer` – die Zahl der Beine (genau sechs) ist von vorn nicht eindeutig
- `schlangen_zauberin` – sechs Schlangenköpfe rund um den Kopf und die Schwanzwindung hinten

Kleine Fehler an Rücken und Seiten der übrigen zwölf bessert Claude in Blender aus.

```text
Bitte von deinem Entwurf „[Panzerkäfer | Schlangenzauberin]“ (Datei entwurf/[panzerkaefer | schlangen_zauberin]_vorn.png
im selben Repo) zwei weitere einzelne Bilder als Vorlage für Meshy: 1. von der linken Seite, 2. von hinten.
Gleiche Figur, gleiche Farben, gleiche Proportionen wie die Vorderansicht, ganzer Körper, schlichter heller
Hintergrund, keine Schrift, kein Boden, kein Schatten.
Panzerkäfer: genau sechs Beine, drei je Seite, in der Seitenansicht alle drei einer Seite gut getrennt sichtbar.
Schlangenzauberin: alle sechs Schlangenköpfe mit Lücken dazwischen, Arme in A-Pose, Hände offen mit fünf
Fingern, die Schwanzwindung hinten sauber und ohne lose Spitze.
Ablage: Vorlage_Raw/Monster_Neu_v1/entwurf/<id>_links.png und <id>_hinten.png
```

## Teil B: Meshy – Text für ChatGPT (gilt erst, wenn der Nutzer ihn abschickt)

```text
Bitte erzeuge aus den freigegebenen Vorlagen bei Meshy je ein 3D-Modell für 14 Monster und Bosse.
Alles liegt im GitHub-Repo „ramonweihmann-ops/Handy-App-Tower-Defense_-No-Name“, Zweig
„claude/amazing-hypatia-yl59v4“, Ordner „Vorlage_Raw/Monster_Neu_v1/entwurf/“.

KOSTENRAHMEN: höchstens 14 Erzeugungen, etwa 420 Meshy-Credits. Je Figur nur ein Versuch. Wenn eine Figur
misslingt, melden statt neu erzeugen. Wenn Rigging oder Bewegungen extra kosten oder der Rahmen nicht
reicht, vorher melden und nichts ungefragt buchen.

EINGABE
- Für 12 Figuren nur die Vorderansicht „<id>_vorn.png“.
- Für „panzerkaefer“ und „schlangen_zauberin“ die drei Ansichten „<id>_vorn.png“, „<id>_links.png“,
  „<id>_hinten.png“ (Meshy Mehrfachbild zu 3D).
- Beim Edelsteingolem gilt „edelstein_golem_vorn.png“ (Variante B), NICHT „edelstein_golem_A.png“.

EINSTELLUNGEN
Bild zu 3D, Smart Topology, Ziel 10.000 Polygone, Texturen an, Posekorrektur aus, privat.

DIE 14 FIGUREN
| ID                  | Name              | Körperbau                                 | Meshy-Rigging |
| schleimling         | Schleimling       | hüpfender Tropfen, ohne Beine             | nein |
| panzerkaefer        | Panzerkäfer       | Käfer, GENAU sechs Beine                  | nein |
| schleimmutter_krone | Schleimmutter     | Boss, Schleimkörper mit Armen, Krone      | nein |
| frost_schleimling   | Frostknäuel       | kleines Fellwesen, zwei Füße              | nein |
| gift_schleimling    | Giftkaulquappe    | Kaulquappe/Frosch mit Ruderschwanz        | nein |
| nebel_schleimling   | Nebelirrlicht     | schwebt, Schweif statt Beinen             | nein |
| glitzer_krabbler    | Glitzerwicht      | Zweibeiner                                | JA: humanoid, Walking + Attack |
| glitzer_brecher     | Goldbrecher       | Zweibeiner                                | JA: humanoid, Walking + Attack |
| edelstein_golem     | Edelsteingolem    | Boss, Zweibeiner                          | JA: humanoid, Walking + Attack |
| sturm_schleimling   | Gewittertropfen   | Wolkenkugel mit Stummelfüßen              | nein |
| sturm_wolke         | Sturmwolke        | Boss, schwebt auf Wirbel, zwei Arme       | nein |
| nest_schleimling    | Schlüpfling       | kleine Schlange mit Schalenkappe          | nein |
| schlangen_koenigin  | Schlangenkönigin  | Boss, Kobra mit Schwanzwindungen          | nein |
| schlangen_zauberin  | Schlangenzauberin | Boss, Oberkörper, Arme, Schlangenschwanz  | nein |
(„nein“ heißt: Claude baut Skelett und Bewegungen selbst. Meshys Rigging braucht zwei Beine.)

VOR DEM HOCHLADEN PRÜFEN (jedes Modell von vorn, von der Seite und von oben ansehen)
- Panzerkäfer: genau sechs Beine, drei je Seite (die Draufsicht ist die wichtigste Kontrolle;
  Meshy hat früher bei einem Käfer acht Beine erzeugt).
- Glitzerwicht, Goldbrecher, Edelsteingolem: zwei Arme, zwei Beine, Hände nicht mit dem Körper verschmolzen;
  nach dem Rigging prüfen, ob Laufen und Angriff die Arme sauber bewegen.
- Schlangenzauberin: sechs getrennte Schlangenköpfe, fünf Finger je Hand, Arme frei vom Körper.
- Schlangenkönigin und Schlangenzauberin: Schwanzwindungen sauber, nicht zu einem Klumpen verklebt.
- Sturmwolke: Blitzkrone und Wirbel fest am Körper, nichts schwebt lose.
- Nur hochladen, wenn das Modell zur Vorlage passt. Kleine Netzspitzen oder Fehler an Rücken und Seiten nur
  melden, die bessert Claude aus.

ABLAGE: „Vorlage_Raw/Monster_Roh/Modelltests_v8/“ mit je Figur
- <id>_vorlage.png (die tatsächliche Meshy-Eingabe; bei Mehrfachbild die Vorderansicht)
- <id>_statisch_roh.glb (unverändert aus Meshy)
- <id>_meshy_original.zip (der Original-Download aus Meshy)
- bei Glitzerwicht, Goldbrecher und Edelsteingolem zusätzlich <id>_rig_roh.glb mit den mitgelieferten Bewegungen
- <id>_vorschau_vorn.png, <id>_vorschau_seite.png, <id>_vorschau_oben.png
- eine gemeinsame LIESMICH_CLAUDE.md: verbrauchte Credits je Figur und gesamt, Einstellungen, Dreiecke,
  Bewegungsnamen, gezählte Beine/Arme/Finger/Köpfe, Auffälligkeiten

Danach übernimmt Claude: Skelett und Bewegungen, Verkleinern auf das Handy-Maß, Prüfbilder, Einbau ins Spiel
erst nach Freigabe durch mich.
```

## Danach (Claude)

Skelett und Bewegungen (`Walk` bzw. Hüpfen/Schweben, `Attack`), Verkleinern auf das Handy-Maß (Monster 5.000–9.000
Dreiecke, Boss 14.000), Prüfbilder neben den heutigen Figuren und im Kampf, Einbau erst nach Freigabe
(`game/models/enemies_v2/…`). Beim Schleimling und der Schleimmutter gehen auch die Grundmodelle von Welt 1 neu,
beim Panzerkäfer prüft Claude, ob Welten ohne eigenes Modell ihn noch eingefärbt nutzen.
