#!/bin/bash
# Prüft ein App-Bundle für Google Play: richtige App-Kennung, Zielversion mindestens 36 (Vorgabe von Google für neue
# Apps seit 31.08.2026), kein Recht, Apps zu installieren (also kein Selbst-Updater), Googles In-App-Update-Bibliothek
# vorhanden (addons/play_update), nur 64-Bit-ARM, Größe.
# Aufruf: scripts/check-play-build.sh build/play/station-play-….aab
#   BUNDLETOOL=/pfad/bundletool.jar   (für App-Kennung, Versionsnummer und Zielversion; ohne wird nur das Übrige geprüft)
#   ADS_LIB=1                         (Bau mit Werbung: dann muss Googles Werbebibliothek drin sein, sonst darf sie es nicht)
#   APP_ID=com.beispiel.spiel         (erwartete Kennung, sonst die der Vorgabe „Android Play“)
set -euo pipefail
cd "$(dirname "$0")/.."
AAB="${1:?Aufruf: scripts/check-play-build.sh datei.aab}"
MIN_TARGET=36
# Grenze von Google: 4 GB gepackter Download für das Grundmodul (developer.android.com/guide/app-bundle, gelesen 08.12.2026)
MAX_MB="${MAX_MB:-4000}"
WANT_ID="${APP_ID:-$(python3 - <<'PY'
import re
s = open("game/export_presets.cfg", encoding="utf-8").read()
print(re.search(r'package/unique_name="(.*?)"', s[s.index("[preset.2]"):]).group(1))
PY
)}"
fail=0
MAN="$(mktemp)"
unzip -p "$AAB" base/manifest/AndroidManifest.xml > "$MAN"

# Rechte: im Bundle liegt das Manifest als Binärdatei, die Namen der Rechte stehen darin lesbar
if strings "$MAN" | grep -q "REQUEST_INSTALL_PACKAGES"; then
  echo "FEHLER: Das Bundle verlangt das Recht, Apps zu installieren (Selbst-Updater)."; fail=1
else
  echo "ok: kein Recht, Apps zu installieren"
fi
echo "Rechte im Bundle: $(strings "$MAN" | grep -o 'android\.permission\.[A-Z_]*' | sort -u | tr '\n' ' ')"

# Googles In-App-Update: die Bibliothek muss im Programmcode des Bundles stecken (sonst merkt die App keine Updates)
DEXDIR="$(mktemp -d)"
unzip -q -o "$AAB" 'base/dex/*' -d "$DEXDIR"
# grep direkt auf die Dateien (kein „cat | grep -q“: mit pipefail scheitert das, sobald grep früh fündig wird)
if grep -aqs "com/google/android/play/core/appupdate/AppUpdateManagerFactory" "$DEXDIR"/base/dex/*.dex; then
  echo "ok: Googles In-App-Update-Bibliothek eingebunden"
else
  echo "FEHLER: Googles In-App-Update-Bibliothek fehlt (addons/play_update nicht beim Export geladen?)"; fail=1
fi
# Googles Werbebibliothek: nur in Bauten mit Werbung, dort aber vollständig (Bibliothek, Anbindung, App-ID)
ADS_CODE=0; ADS_GLUE=0; ADS_ID=0
grep -aqs "com/google/android/libraries/ads/mobile/sdk/" "$DEXDIR"/base/dex/*.dex && ADS_CODE=1
grep -aqs "com/poingstudios/godot/admob/ads/PoingGodotAdMob" "$DEXDIR"/base/dex/*.dex && ADS_GLUE=1
grep -aqs "com.google.android.gms.ads.APPLICATION_ID" "$MAN" && ADS_ID=1
if [ "${ADS_LIB:-}" = "1" ]; then
  if [ "$ADS_CODE$ADS_GLUE$ADS_ID" = "111" ]; then echo "ok: Bau mit Werbung, Googles Werbebibliothek eingebunden"
  else echo "FEHLER: Bau mit Werbung unvollständig (Bibliothek $ADS_CODE, Anbindung $ADS_GLUE, App-ID $ADS_ID)"; fail=1; fi
elif [ "$ADS_CODE$ADS_GLUE$ADS_ID" = "000" ] && ! grep -aqs "com.google.android.gms.permission.AD_ID" "$MAN"; then
  echo "ok: keine Werbebibliothek"
else
  echo "FEHLER: Bau ohne Werbung enthält Googles Werbebibliothek"; fail=1
fi
rm -rf "$DEXDIR"

# Bausteine: nur arm64-v8a
ABIS="$(unzip -Z1 "$AAB" | sed -n 's#^base/lib/\([^/]*\)/.*#\1#p' | sort -u | tr '\n' ' ')"
echo "Prozessor-Bausteine: $ABIS"
if [ "$ABIS" != "arm64-v8a " ]; then echo "FEHLER: erwartet nur arm64-v8a"; fail=1; fi

if [ -n "${BUNDLETOOL:-}" ]; then
  XML="$(java -jar "$BUNDLETOOL" dump manifest --bundle="$AAB")"
  ID="$(sed -n 's/.*<manifest[^>]* package="\([^"]*\)".*/\1/p' <<< "$XML" | head -1)"
  VCODE="$(sed -n 's/.*android:versionCode="\([^"]*\)".*/\1/p' <<< "$XML" | head -1)"
  VNAME="$(sed -n 's/.*android:versionName="\([^"]*\)".*/\1/p' <<< "$XML" | head -1)"
  TARGET="$(sed -n 's/.*android:targetSdkVersion="\([^"]*\)".*/\1/p' <<< "$XML" | head -1)"
  MINSDK="$(sed -n 's/.*android:minSdkVersion="\([^"]*\)".*/\1/p' <<< "$XML" | head -1)"
  echo "App-Kennung $ID · Version $VNAME ($VCODE) · Zielversion $TARGET · Mindestversion $MINSDK"
  if [ "$ID" != "$WANT_ID" ]; then echo "FEHLER: App-Kennung $ID, erwartet $WANT_ID"; fail=1; fi
  if [ "${TARGET:-0}" -lt "$MIN_TARGET" ]; then echo "FEHLER: Zielversion ${TARGET:-?}, Google verlangt mindestens $MIN_TARGET"; fail=1; fi
  if grep -q 'android:debuggable="true"' <<< "$XML"; then echo "FEHLER: Bundle ist als Testfassung (debuggable) gebaut"; fail=1; fi
else
  echo "Hinweis: ohne BUNDLETOOL keine Prüfung von App-Kennung, Versionsnummer und Zielversion"
fi

MB=$(( $(stat -c %s "$AAB") / 1048576 ))
echo "Größe: $MB MB"
if [ "$MB" -gt "$MAX_MB" ]; then echo "FEHLER: größer als $MAX_MB MB (Grenze von Google für das Grundmodul)"; fail=1; fi

# Signatur vorhanden (welcher Schlüssel, zeigt die Ausgabe des Baus)
if unzip -Z1 "$AAB" | grep -q '^META-INF/.*\.\(RSA\|EC\|DSA\)$'; then echo "ok: signiert"; else echo "FEHLER: nicht signiert"; fail=1; fi
rm -f "$MAN"
exit $fail
