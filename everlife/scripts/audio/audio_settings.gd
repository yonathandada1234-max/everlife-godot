class_name AudioSettings
extends RefCounted
## Master Volume / Music / Sounds (web ST, kept in localStorage). One per device, not part of the save.

const PATH := "user://audio.json"

static func load_values() -> Dictionary:
	var v: Dictionary = GameData.of("audio")["settings"].duplicate()
	if FileAccess.file_exists(PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			for k in v:
				if d.has(k):
					v[k] = clampf(float(d[k]), 0.0, 1.0)
	return v

static func store(values: Dictionary) -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(values))
