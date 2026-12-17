class_name Inventory
extends Resource
## What ONE player owns (web OWN, GEAR, CONS, LUZ, COAL, BRN, MAT, KNOWN, QS, NEWI/NEWC, BOOKS).

@export var own: Array = []              # gear ids, in the order they were found
@export var gear: Dictionary = {}        # slot -> id or null
@export var counts: Dictionary = {}      # stacked things: food, "luz", "coal", "branch", materials
@export var known: Dictionary = {}       # food that was tasted
@export var fresh: Dictionary = {}       # red dot: not looked at yet
@export var quick: Array = [null, null]  # the two food buttons (keys 1 / 2)
@export var books: Dictionary = {}
@export var ammo := ""                   # the arrow the bow looses ("" = plain, endless)

func _init() -> void:
	var s: Dictionary = ItemData.db()["start"]
	own = s["own"].duplicate()
	gear = s["gear"].duplicate()

func count(id: String) -> int:
	return int(counts.get(id, 0))

func has(id: String) -> bool:
	return id in own or count(id) > 0

func weapon_id() -> String:
	var w: Variant = gear.get("weapon")
	return w if w != null else ""

func is_worn(id: String) -> bool:
	return weapon_id() == "" if id == "fists" else id in gear.values()

## Web DEFT(): armor of everything worn.
func armor() -> int:
	var total := 0
	for slot in ["weapon", "head", "cape", "shirt", "pants", "neck", "ring", "feet"]:
		var id: Variant = gear.get(slot)
		if id != null:
			total += int(ItemData.gear(id).get("def", 0))
	return total
