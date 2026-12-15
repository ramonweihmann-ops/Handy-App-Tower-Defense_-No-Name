@tool
extends EditorExportPlugin
## Nur Ausgabe für Google Play (Export-Merkmal „play“, Gradle-Bau): bindet Googles In-App-Update-Bibliothek ein.
## Aufgerufen wird sie zur Laufzeit über JavaClassWrapper (game/scripts/updater.gd), eigener Java-Code ist nicht nötig.
## Die Pilot-Ausgabe (ohne Gradle-Bau) bleibt unverändert. Geprüft wird das in scripts/check-play-build.sh.

const DEPENDENCY := "com.google.android.play:app-update:2.1.0"


func _get_name() -> String:
	return "PlayUpdate"


func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid


func _is_play_export() -> bool:
	# scripts/build-play.sh setzt den Schalter; zusätzlich das Merkmal der Vorgabe, falls Godot sie hier kennt
	if OS.get_environment("PLAY_UPDATE_LIB") == "1":
		return true
	var preset := get_export_preset()
	if preset == null:
		return false
	for f in preset.get_custom_features().split(",", false):
		if f.strip_edges() == "play":
			return true
	return false


func _get_android_dependencies(_platform: EditorExportPlatform, _debug: bool) -> PackedStringArray:
	if _is_play_export():
		print("PlayUpdate: Bibliothek eingetragen: ", DEPENDENCY)
		return PackedStringArray([DEPENDENCY])
	return PackedStringArray()
