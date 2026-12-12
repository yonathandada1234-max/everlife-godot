class_name GameData
extends RefCounted
## Loads the JSON data files exported from the web game (once).

static var _cache := {}

static func of(file: String) -> Dictionary:
	if not _cache.has(file):
		_cache[file] = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
	return _cache[file]
