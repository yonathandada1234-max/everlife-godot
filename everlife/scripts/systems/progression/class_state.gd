class_name ClassState
extends Resource
## One player's classes (web CLS + the 4 ability slots from GEAR).

@export var unlocked: Array = []      # web CLS.un
@export var current: String = ""      # web CLS.cur ("" = no path chosen)
@export var data: Dictionary = {}     # class id -> {lv, xp, pts, n: {ability or "ability.node": rank}}
@export var slots: Dictionary = {"active": "", "active2": "", "passive": "", "passive2": ""}

## Web clsD(): per-class record, created on first use.
func of_class(c: String) -> Dictionary:
	if not data.has(c):
		data[c] = {"lv": 1, "xp": 0, "pts": 0, "n": {}, "tree": AbilityTree.version(c)}
	return data[c]
