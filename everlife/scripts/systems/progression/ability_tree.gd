class_name AbilityTree
extends RefCounted
## The specialization trees (data/<class>_tree.json): node lists, the chosen specialization and the numbers
## the bought upgrades give. A class without a tree file keeps the node list in abilities.json.

static var _nodes := {}   # ability id -> node list, built once

## The tree file that describes this ability, or {}.
static func file_of(id: String) -> Dictionary:
	for f in GameData.of("classes")["trees"]:
		var t := GameData.of(f)
		if t["abilities"].has(id):
			return t
	return {}

## The tree file of a class, or {}.
static func of_class(c: String) -> Dictionary:
	for f in GameData.of("classes")["trees"]:
		var t := GameData.of(f)
		if t["class"] == c:
			return t
	return {}

static func version(c: String) -> int:
	return int(of_class(c).get("version", 1))

## Every node that can be bought: foundation and enhancement, the specializations (tier 3, one of them),
## and one three-rank mastery per specialization (tier 4).
static func nodes(id: String) -> Array:
	if _nodes.has(id):
		return _nodes[id]
	var file := file_of(id)
	var out: Array = []
	if file.is_empty():
		out = ClassRules.ability(id)["nodes"]
	else:
		var A: Dictionary = file["abilities"][id]
		out.append_array(A["nodes"])
		for s in A["specs"]:
			out.append({"id": s["id"], "t": 3, "max": 1, "ex": "spec", "n": s["n"], "d": s["d"]})
		for s in A["specs"]:
			out.append({"id": s["id"] + "_m", "t": 4, "max": s["md"].size(), "req": [s["id"]], "spec": s["id"],
				"n": s["n"] + " Mastery", "d": " ".join(s["md"]), "ranks": s["md"]})
	_nodes[id] = out
	return out

## Upgrade points one ability can take (one specialization and its mastery).
static func max_points(id: String) -> int:
	var total := 0
	var spec := 0
	for q in nodes(id):
		if q.get("ex", "") == "spec":
			spec = 1
		elif not q.has("spec"):
			total += int(q["max"])
	if spec > 0:
		for q in nodes(id):
			if q.has("spec"):
				return total + spec + int(q["max"])
	return total

static func _rank(cs: ClassState, id: String, node: String) -> int:
	return ClassRules.rank(cs, id, node)

## The chosen specialization's entry, or {}.
static func spec(cs: ClassState, id: String) -> Dictionary:
	var file := file_of(id)
	if file.is_empty():
		return {}
	for s in file["abilities"][id]["specs"]:
		if _rank(cs, id, s["id"]) > 0:
			return s
	return {}

## Sum of one bonus over the bought foundation and enhancement ranks (bonuses add up, never multiply).
static func bonus(cs: ClassState, id: String, key: String) -> float:
	var v := 0.0
	for q in nodes(id):
		if q.has("mod") and q["mod"].has(key):
			v += float(q["mod"][key]) * _rank(cs, id, q["id"])
	return v

## A property the specialization replaces: its mastery value at the reached rank, else its own, else `def`.
static func value(cs: ClassState, id: String, key: String, def: float = 0.0) -> float:
	var s := spec(cs, id)
	if s.is_empty():
		return def
	var v := float(s["set"].get(key, def))
	for i in mini(_rank(cs, id, s["id"] + "_m"), s["m"].size()):
		v = float(s["m"][i].get(key, v))
	return v
