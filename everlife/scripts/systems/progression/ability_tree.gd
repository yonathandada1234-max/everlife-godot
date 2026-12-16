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

# The numbers are asked for every frame (passives, held objects, buttons), so what never changes is worked
# out once per ability: its class, the save keys of its nodes and the specializations' keys. Only the ranks
# are read live, so there is nothing to invalidate.
static var _info := {}

static func _of(id: String) -> Dictionary:
	if _info.has(id):
		return _info[id]
	var mods := {}    # bonus name -> [[save key, value per rank], ...]
	for q in nodes(id):
		if q.has("mod"):
			for k in q["mod"]:
				if not mods.has(k):
					mods[k] = []
				mods[k].append([id + "." + q["id"], float(q["mod"][k])])
	var specs: Array = []   # [save key, mastery save key, entry]
	var file := file_of(id)
	if not file.is_empty():
		for s in file["abilities"][id]["specs"]:
			specs.append([id + "." + s["id"], id + "." + s["id"] + "_m", s])
	_info[id] = {"cls": ClassRules.ability(id)["cls"], "mods": mods, "specs": specs}
	return _info[id]

static func _chosen(cs: ClassState, info: Dictionary) -> Array:
	var n: Dictionary = cs.of_class(info["cls"])["n"]
	for sp in info["specs"]:
		if n.get(sp[0], 0) > 0:
			return sp
	return []

## The chosen specialization's entry, or {}.
static func spec(cs: ClassState, id: String) -> Dictionary:
	var sp := _chosen(cs, _of(id))
	return {} if sp.is_empty() else sp[2]

## Sum of one bonus over the bought foundation and enhancement ranks (bonuses add up, never multiply).
static func bonus(cs: ClassState, id: String, key: String) -> float:
	var info := _of(id)
	var list: Variant = info["mods"].get(key)
	if list == null:
		return 0.0
	var n: Dictionary = cs.of_class(info["cls"])["n"]
	var v := 0.0
	for m in list:
		v += m[1] * int(n.get(m[0], 0))
	return v

## A property the specialization replaces: its mastery value at the reached rank, else its own, else `def`.
static func value(cs: ClassState, id: String, key: String, def: float = 0.0) -> float:
	var info := _of(id)
	var sp := _chosen(cs, info)
	if sp.is_empty():
		return def
	var s: Dictionary = sp[2]
	var v := float(s["set"].get(key, def))
	for i in mini(int(cs.of_class(info["cls"])["n"].get(sp[1], 0)), s["m"].size()):
		v = float(s["m"][i].get(key, v))
	return v
