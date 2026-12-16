class_name ClassEditor
extends RefCounted
## Editor Mode changes to a player's classes (web edSetLv / edWire / "Unlock paths").

static func lock_all(player: Node) -> void:
	var cs: ClassState = player.state.classes
	for c in ["druid", "feid"]:
		_clear_slots(cs, c)
		cs.unlocked.erase(c)
	cs.current = ""

static func _clear_slots(cs: ClassState, c: String) -> void:
	for k in cs.slots:
		if cs.slots[k] != "" and ClassRules.ability(cs.slots[k])["cls"] == c:
			cs.slots[k] = ""

static func set_level(player: Node, c: String, v: int) -> void:
	var d: Dictionary = player.state.classes.of_class(c)
	v = clampi(v, 1, int(GameData.of("classes")["level"]["max"]))
	d["pts"] = maxi(0, int(d["pts"]) + (v - int(d["lv"])))
	d["lv"] = v
	d["xp"] = 0

static func add_points(player: Node, c: String, n: int) -> void:
	player.state.classes.of_class(c)["pts"] += n

static func max_all(player: Node, c: String) -> void:
	var cs: ClassState = player.state.classes
	var n: Dictionary = cs.of_class(c)["n"]
	var all: Dictionary = GameData.of("abilities")["abilities"]
	for id in all:
		if all[id]["cls"] != c:
			continue
		n[id] = 1
		for q in AbilityTree.nodes(id):
			if q.has("ex") and AbilityTree.nodes(id).any(func(o): return o["id"] != q["id"] and o.get("ex", "") == q["ex"] and n.get(id + "." + o["id"], 0) > 0):
				continue
			if q.has("req") and not q["req"].any(func(x): return n.get(id + "." + x, 0) > 0):
				continue
			n[id + "." + q["id"]] = int(q["max"])

static func reset(player: Node, c: String) -> void:
	var cs: ClassState = player.state.classes
	var d := cs.of_class(c)
	d["n"] = {}
	d["pts"] = d["lv"]
	_clear_slots(cs, c)
