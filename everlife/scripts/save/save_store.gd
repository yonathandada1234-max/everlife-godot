class_name SaveStore
extends RefCounted
## The save files (web localStorage). Editor Mode has its own, so it never touches the real save.

static var folder := "user://"   # automated tests point this somewhere else, away from the real save

static func path(editor: bool) -> String:
	return folder + ("everlife_editor_save.json" if editor else "everlife_save.json")

static func has(editor := false) -> bool:
	return FileAccess.file_exists(path(editor))

static func read(editor := false) -> Dictionary:
	if not has(editor):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path(editor)))
	return d if d is Dictionary else {}

## Written to a spare file first, so a crash in the middle cannot ruin the save.
static func write(data: Dictionary, editor := false) -> void:
	var tmp := path(editor) + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	DirAccess.rename_absolute(tmp, path(editor))

static func clear(editor := false) -> void:
	if has(editor):
		DirAccess.remove_absolute(path(editor))
