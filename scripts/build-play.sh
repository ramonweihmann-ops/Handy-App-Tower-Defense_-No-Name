#!/bin/bash
# Baut die Ausgabe für Google Play: ein App-Bundle (.aab) mit dem Export-Merkmal „play“ – ohne Selbst-Updater, ohne das
# Recht, Apps zu installieren, ohne Testwerkzeuge (Export-Vorgabe „Android Play“ in game/export_presets.cfg).
# Hochgeladen wird von Hand in der Play Console; dieses Skript lädt nichts hoch.
#
# Normalfall: GitHub Actions, .github/workflows/android-play.yml (nur von Hand zu starten).
# Voraussetzungen: Godot 4.7.2 mit Android-Exportvorlagen, Android SDK und Java 17 in den Godot-Einstellungen.
#   GODOT=/pfad/zu/godot          (sonst „godot“)
#   PLAY_KEYSTORE=/pfad/datei.jks PLAY_KEYSTORE_USER=…  PLAY_KEYSTORE_PASSWORD=…   (Upload-Schlüssel, nie im Projekt!)
#   Ohne PLAY_KEYSTORE signiert der Pilot-Testschlüssel: nur zum Prüfen des Baus, NICHT zum Hochladen.
#   VNAME=0.11.0                  (Versionsname, sonst der aus release.json)
#   APP_ID=com.beispiel.spiel     (App-Kennung, sonst die der Vorgabe; nach dem ersten Hochladen nie mehr änderbar)
#   ADS_LIB=1                     (nur nach Freigabe: Werbung an, mit Googles Bibliothek; docs/WERBUNG.md)
#   ADMOB_APP_ID=ca-app-pub-…~…   (andere App-ID, sonst unsere aus export_plugin.gd)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"

# Versionsnummer wie beim Piloten: Minuten seit 01.01.2026, steigt mit jedem Bau
CODE=$(( ($(date -u +%s) - 1767225600) / 60 ))
SHOWN_STAMP="$(TZ=Europe/Berlin date +'%d.%m. %H:%M')"
VNAME="${VNAME:-$(python3 -c 'import json;print(json.load(open("release.json"))["name"])')}"
sed -i "s/^version\/code=.*/version\/code=$CODE/" game/export_presets.cfg
sed -i "s/^version\/name=.*/version\/name=\"$VNAME\"/" game/export_presets.cfg
if [ -n "${APP_ID:-}" ]; then
  # nur in der Vorgabe „Android Play“ (preset.2), der Pilot behält seine Kennung
  python3 - "$APP_ID" <<'PY'
import re, sys
p = "game/export_presets.cfg"
s = open(p, encoding="utf-8").read()
i = s.index("[preset.2]")
head, play = s[:i], s[i:]
play, n = re.subn(r'package/unique_name=".*?"', 'package/unique_name="%s"' % sys.argv[1], play)
assert n == 1, "App-Kennung in der Vorgabe „Android Play“ nicht gefunden"
if sys.argv[1].endswith(".werbetest"):
    # Test-App neben dem richtigen Spiel: eigener Name, damit man beide unterscheiden kann
    play, n = re.subn(r'package/name=".*?"', 'package/name="Werbetest"', play)
    assert n == 1, "App-Name in der Vorgabe „Android Play“ nicht gefunden"
open(p, "w", encoding="utf-8").write(head + play)
PY
fi
SUFFIX=""
if [ "${ADS_LIB:-}" = "1" ]; then
  export ADS_LIB
  SUFFIX="-werbung"
  sed -i 's/^custom_features="play"$/custom_features="play,werbung"/' game/export_presets.cfg
  grep -q '^custom_features="play,werbung"$' game/export_presets.cfg || { echo "FEHLER: Merkmal „werbung“ nicht gesetzt"; exit 1; }
fi
printf '{"code": %d, "name": "%s", "stamp": "%s"}\n' "$CODE" "$VNAME" "$SHOWN_STAMP" > game/build_info.json

if [ -n "${PLAY_KEYSTORE:-}" ]; then
  export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PLAY_KEYSTORE"
  export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$PLAY_KEYSTORE_USER"
  export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$PLAY_KEYSTORE_PASSWORD"
  KEY_NOTE="Upload-Schlüssel"
else
  export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PWD/android/pilot-test.keystore"
  export GODOT_ANDROID_KEYSTORE_RELEASE_USER="pilot"
  export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="android"
  KEY_NOTE="Pilot-Testschlüssel – NICHT bei Google Play hochladen"
fi

# Googles In-App-Update-Bibliothek einbinden (game/addons/play_update/export_plugin.gd)
export PLAY_UPDATE_LIB=1

rm -rf build/play
mkdir -p build/play
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true
# Das App-Bundle braucht den Gradle-Bau; die Bauvorlage dafür legt Godot unter game/android/ an (nicht im Projekt)
"$GODOT" --headless --path game --install-android-build-template --export-release "Android Play" ../build/play/station.aab

AAB="station-play-$VNAME-$CODE$SUFFIX.aab"
mv build/play/station.aab "build/play/$AAB"
echo "Fertig: build/play/$AAB (Version $VNAME, Nummer $CODE, signiert mit: $KEY_NOTE)"
echo "AAB_FILE=build/play/$AAB" >> "${GITHUB_OUTPUT:-/dev/null}"
