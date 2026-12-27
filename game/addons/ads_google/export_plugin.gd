@tool
extends EditorExportPlugin
## Googles Werbebibliothek (AdMob), nur in Bauten mit Werbung: scripts/build-play.sh mit ADS_LIB=1 oder Export-Merkmal
## „werbung“. Alle anderen Ausgaben enthalten nichts davon (geprüft in scripts/check-play-build.sh).
##
## libs/ enthält die fertigen Android-Teile von github.com/poingstudios/godot-admob-plugin, Version 5.1.0 für Godot 4.7.2
## (MIT, siehe LICENSE). Der übrige Teil jenes Moduls fehlt mit Absicht: Er lädt beim Öffnen des Projekts selbst Dateien
## nach. Angesprochen wird die Bibliothek aus game/scripts/ads_google.gd.

const LIBS := ["poing-godot-admob-ads-release.aar", "poing-godot-admob-core-release.aar"]
## gehören zur Version 5.1.0 der Bibliothek, nur zusammen mit ihr ändern
const DEPENDENCIES := ["com.google.android.libraries.ads.mobile.sdk:ads-mobile-sdk:1.4.0",
	"androidx.constraintlayout:constraintlayout:2.2.0"]
## Unsere App in AdMob. Sie steht auch in Testbauten, sonst kommt das Einwilligungsfenster nicht; ob echte Anzeigen
## geladen werden, entscheidet allein AdsGoogle.OWN_LIVE. ADMOB_APP_ID ersetzt sie bei Bedarf.
const APP_ID := "ca-app-pub-6138969095510032~5335318509"


func _get_name() -> String:
	return "AdsGoogle"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid


func _with_ads() -> bool:
	if OS.get_environment("ADS_LIB") == "1":
		return true
	var preset := get_export_preset()
	if preset == null:
		return false
	for f in preset.get_custom_features().split(",", false):
		if f.strip_edges() == "werbung":
			return true
	return false


func _get_android_libraries(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	var out := PackedStringArray()
	if _with_ads():
		for l in LIBS:
			out.append("res://addons/ads_google/libs/" + l)
	return out


func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	if not _with_ads():
		return PackedStringArray()
	print("AdsGoogle: Werbebibliothek eingetragen: ", DEPENDENCIES[0])
	return PackedStringArray(DEPENDENCIES)


func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
	if not _with_ads():
		return ""
	var id := OS.get_environment("ADMOB_APP_ID")
	if id == "":
		id = APP_ID
	return '<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="%s"/>\n' % id
