@tool
extends EditorPlugin
## Meldet beim Export die Export-Erweiterung an, die Googles In-App-Update-Bibliothek einbindet.

var _export: EditorExportPlugin


func _enter_tree() -> void:
	_export = preload("res://addons/play_update/export_plugin.gd").new()
	add_export_plugin(_export)


func _exit_tree() -> void:
	remove_export_plugin(_export)
	_export = null
