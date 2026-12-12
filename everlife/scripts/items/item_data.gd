class_name ItemData
extends RefCounted
## Read access to data/items.json (web ITEMS, FISTS, FOOD, MATDEF and the Luz / Charcoal / Branch texts).

static func db() -> Dictionary:
	return GameData.of("items")

static func is_gear(id: String) -> bool:
	return db()["items"].has(id)

static func is_food(id: String) -> bool:
	return db()["food"].has(id)

## "" means fists.
static func weapon(id: String) -> Dictionary:
	return db()["items"][id] if id != "" else db()["fists"]

static func gear(id: String) -> Dictionary:
	return db()["fists"] if id == "fists" else db()["items"].get(id, {})

static func title(id: String, known := true) -> String:
	if id == "fists" or is_gear(id):
		return gear(id)["n"]
	if is_food(id):
		var f: Dictionary = db()["food"][id]
		return f["n"] if known or f.has("known") else f["unk"]
	if db()["materials"].has(id):
		return db()["materials"][id]["n"]
	return db()["misc"].get(id, {}).get("n", id)
