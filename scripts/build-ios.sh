#!/bin/bash
# Baut die iPhone-Ausgabe für TestFlight (Export-Vorgabe „iOS“ in game/export_presets.cfg, Merkmal „ios“):
# ohne Selbst-Updater (über neue Versionen informiert die TestFlight-App), ohne Testwerkzeuge.
#
# Läuft nur auf einem Mac mit Xcode. Normalfall: GitHub Actions, .github/workflows/ios-testflight.yml (von Hand zu starten).
# Ablauf: Godot schreibt das Xcode-Projekt (build/ios/station.xcodeproj), xcodebuild baut das Archiv und lädt es
# – wenn ein App-Store-Connect-Schlüssel da ist – direkt zu App Store Connect hoch; von dort geht es in TestFlight.
#
#   GODOT=/pfad/zu/godot            (sonst „godot“; Godot 4.7.2 mit iOS-Exportvorlagen)
#   VNAME=0.11.0                    (Versionsname, sonst der aus release.json)
#   IOS_TEAM_ID=ABCDE12345          (Team-ID aus dem Apple-Entwicklerkonto; ohne sie: nur Probebau ohne Signatur)
#   ASC_KEY_PATH=/pfad/AuthKey.p8  ASC_KEY_ID=…  ASC_ISSUER_ID=…   (App-Store-Connect-API-Schlüssel, nie im Projekt!)
#   Ohne ASC_KEY_PATH: nur Probebau ohne Signatur – zeigt, dass alles kompiliert, lädt nichts hoch.
#   APP_ID=com.beispiel.spiel       (Bundle-ID, sonst die der Vorgabe)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
APP_NAME="Wormhole Heroes"

# Build-Nummer wie bei Android: Minuten seit 01.01.2026, steigt mit jedem Bau (TestFlight verlangt eine neue je Upload)
CODE=$(( ($(date -u +%s) - 1767225600) / 60 ))
SHOWN_STAMP="$(TZ=Europe/Berlin date +'%d.%m. %H:%M')"
VNAME="${VNAME:-$(python3 -c 'import json;print(json.load(open("release.json"))["name"])')}"

# Nur die Vorgabe „iOS“ anfassen, die Android-Vorgaben bleiben, wie sie sind
python3 - "$VNAME" "$CODE" "${IOS_TEAM_ID:-}" "${APP_ID:-}" <<'PY'
import re, sys
vname, code, team, app_id = sys.argv[1:5]
p = "game/export_presets.cfg"
s = open(p, encoding="utf-8").read()
i = s.index('platform="iOS"')
i = s.rindex("[preset.", 0, i)
head, ios = s[:i], s[i:]
def put(key, val):
    global ios
    ios, n = re.subn(r'^%s=.*$' % re.escape(key), '%s="%s"' % (key, val), ios, count=1, flags=re.M)
    assert n == 1, key
put("application/short_version", vname)
put("application/version", code)
put("application/app_store_team_id", team or "ABCDE12345")   # Godot verlangt eine; der Probebau signiert nicht
if app_id:
    put("application/bundle_identifier", app_id)
open(p, "w", encoding="utf-8").write(head + ios)
PY
printf '{"code": %d, "name": "%s", "stamp": "%s"}\n' "$CODE" "$VNAME" "$SHOWN_STAMP" > game/build_info.json

rm -rf build/ios
mkdir -p build/ios
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true
# export_project_only: Godot schreibt nur das Xcode-Projekt, gebaut wird unten mit xcodebuild
"$GODOT" --headless --path game --export-release "iOS" ../build/ios/station.ipa
[ -d build/ios/station.xcodeproj ] || { echo "Godot hat kein Xcode-Projekt geschrieben"; exit 1; }

cd build/ios
COMMON=(-project station.xcodeproj -scheme station -configuration Release -destination "generic/platform=iOS"
        "INFOPLIST_KEY_CFBundleDisplayName=$APP_NAME")

if [ -z "${ASC_KEY_PATH:-}" ] || [ -z "${IOS_TEAM_ID:-}" ]; then
  xcodebuild "${COMMON[@]}" -archivePath station.xcarchive archive \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY=""
  echo "Fertig: Probebau ohne Signatur (Version $VNAME, Nummer $CODE) – nichts hochgeladen."
  exit 0
fi

AUTH=(-allowProvisioningUpdates -authenticationKeyPath "$ASC_KEY_PATH"
      -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID")
# Signatur „automatisch“: Xcode holt sich Zertifikat und Profil selbst über den API-Schlüssel (Cloud-Signatur)
xcodebuild "${COMMON[@]}" -archivePath station.xcarchive archive "${AUTH[@]}" \
  CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY="Apple Development" DEVELOPMENT_TEAM="$IOS_TEAM_ID"

cat > upload.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>upload</string>
  <key>teamID</key><string>$IOS_TEAM_ID</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict>
</plist>
PLIST
xcodebuild -exportArchive -archivePath station.xcarchive -exportOptionsPlist upload.plist -exportPath export "${AUTH[@]}"
echo "Fertig: Version $VNAME (Nummer $CODE) an App Store Connect übergeben. Nach der Verarbeitung (meist 10–30 Minuten)"
echo "erscheint sie in App Store Connect unter TestFlight."
