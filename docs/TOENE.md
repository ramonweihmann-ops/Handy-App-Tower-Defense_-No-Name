# Töne und Musik

Stand 14.12.2026. Alle Töne außer `spring` (wird nicht benutzt) kommen von ElevenLabs
(Sound Effects und Music), erzeugt nach den Prompts der Seite „Töne für Wormhole Heroes“.
Ramon hat sie auf der Hörprobe-Seite freigegeben. Die gelieferten Dateien liegen in
`Vorlage_Raw/Toene_v1/`. `tools/toene_einbauen.py` macht daraus `game/audio/`:

- **Kurze Töne:** Stille vorne entfernen, auf die Spiellänge kürzen (Tabelle `MAXLEN`),
  die letzten 40 % weich ausblenden, auf -1 dBFS bringen. Gespeichert als WAV mono 44,1 kHz;
  Godot packt sie beim Import (QOA).
- **Musik:** Lautheit auf -16 LUFS, Ogg Vorbis stereo (Qualität 3), je etwa 2 MB.

Für eine neue Fassung: Datei in `Vorlage_Raw/Toene_v1/` legen, in `FILES` eintragen,
`python3 tools/toene_einbauen.py` ausführen und die Tests laufen lassen. Nur einzelne Töne neu
(ohne die Musik neu zu kodieren): `python3 tools/toene_einbauen.py shot win`.

**Runde 2 (14.12.2026):** neue Fassungen von `shot` (Dusty Jo), `shot_beam` (Fünkchen) und `win`
(Sieg, jetzt gut 2 s lang) sowie der neue Belohnungston `reward`. Bisher lief bei Belohnungen
die Sieg-Melodie; jetzt hat der Sieg nach dem Kampf seine eigene Melodie und alle Belohnungen
klingen nach `reward`.

## Wer welchen Ton benutzt

| Ton | Wofür |
|---|---|
| `shot` | Dusty Jo |
| `shot_light` | Iska, Pip, Jaspa, Mister Smoking |
| `shot_heavy` | Käpt'n Margot, Lynx, Rollo |
| `launch` | Brocken |
| `shot_tesla` | Volta |
| `shot_beam` | Fünkchen |
| `zap` | Nerd, der Laser von Mister Smoking |
| `frost` | Kalle |
| `flame` | Fritzi |
| `shot_gravity` | Nova |
| `shot_petal` | Lilli |
| `shot_chain` | Biker |
| `clack` | Jaspas Sternsplitter beim Abprallen |
| `bark` | Bello |
| `pop` / `boom` | Monster besiegt / Boss besiegt, Explosionen |
| `whoosh` | Wellenstart, vorbeifliegende Jets, Bildwechsel im Menü |
| `click`, `ding`, `levelup` | Knöpfe, Münzen und Käufe, Verbesserungen |
| `win`, `lose` | Sieg, Niederlage am Ende eines Kampfs (auch Mehrspieler und Überleben) |
| `reward` | Belohnungen: Erfolgsmeldung „ABGEHOLT!“, Glücksrad, Truhen, Teile, Event, Tagesangebot, Testangebot |
| `ping` | zurzeit nicht benutzt (bis 15.12.2026 Kartenwahl im Kampf; ersetzt durch `flip`): kurzes, helles Glöckchen (`tools/ping_ton.py`) |
| `flip` | Kartenwahl im Kampf: die Karten blättern sich nacheinander auf, je ein weiches, leicht räumliches „Fluff“ (bis 0,45 s). Vorläufig selbst gebaut (`tools/blaetter_ton.py`); die Fassung von ElevenLabs kommt als `Vorlage_Raw/Toene_v1/flip.wav` und wird mit `python3 tools/toene_einbauen.py flip` eingebaut |

Die Zuordnung je Waffenfamilie steht in `Hero.SHOT_SOUND`, Lautstärke und Mindestabstand
je Ton in `scripts/sfx.gd` (`VOLUME`, `GAP`). Die drei Melodien `win`, `lose` und `reward`
(`MELODIES`) senken die Musik kurz ab und zählen nicht zu den Kampftönen.

Belohnungs- und Fanfarentöne (`STEADY`: `reward`, `levelup`, `ding`, `win`, `lose`, `ping`) klingen
immer gleich hoch; nur Schüsse, Treffer und Klicks streuen leicht in der Tonhöhe. Kommt derselbe
Ton schnell hintereinander, beginnt er neu, statt sich über den vorigen zu legen (Wunsch 15.12.2026:
beim schnellen Aufleveln klang die Fanfare mal tiefer und dumpfer).

## Musik

- `music_menu`: Hauptmenü, Shop, Helden und der Ergebnis-Bildschirm nach dem Kampf.
- `music_battle`: im Kampf, auch in der Pause und bei der Kartenwahl.

`main.gd` wählt den Titel in jedem Bild nach seinem Zustand (`Sfx.set_track`). Beim Wechsel
blendet `Sfx` in 1,5 s über. Kurz vor dem Ende eines Titels (beide sind 150 s lang) setzt er
4 s lang von vorn darüber ein, so gibt es keine Pause und keinen harten Schnitt. Während
Sieg- oder Niederlagen-Melodie läuft die Musik 2,2 s lang 9 dB leiser (eigene Spur „Musik“).
Geprüft wird das alles mit `game/tests/music_check.gd` (`-- --musikcheck`, in `scripts/test.sh`).

## Google Play

Die Töne sind mit KI erzeugt. Das gehört in der Play Console zur Angabe über KI-Inhalte.

## Einstellungen

Vier Schalter im Fenster „Einstellungen“ (`board_einstellungen.gd`, Spielstand-Schlüssel in Klammern):

| Schalter | schaltet aus |
|---|---|
| Musik (`music`) | Menü- und Kampfmusik |
| Kampftöne (`battle_sound`) | Schüsse, Treffer, Explosionen, Wellenstart (`Sfx.is_battle_sound`) |
| Menütöne (`menu_sound`) | Knopf-Klick überall, alle Töne außerhalb des Kampfs (`Sfx.is_menu_sound`) |
| Alle Töne (`sound`) | alle Töne, nicht die Musik |

Sieg- und Niederlagen-Melodie nach dem Kampf zählen weder zu den Kampf- noch zu den Menütönen; sie verstummen nur
mit „Alle Töne“. Die Pause zeigt weiter nur „Töne“ (= Alle Töne) und „Musik“.
