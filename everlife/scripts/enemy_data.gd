class_name EnemyData
extends RefCounted
## Enemy stats live in data/enemies.json (copied from the web game), not in the logic scripts.

static var _all: Dictionary = {}

static func of(id: String) -> Dictionary:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	return _all[id]
