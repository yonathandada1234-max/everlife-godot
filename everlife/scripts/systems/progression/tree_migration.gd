class_name TreeMigration
extends RefCounted
## Moves a saved class onto a newer upgrade tree, once: old upgrades that have an equivalent keep their ranks,
## every other rank is given back as a point. Learned abilities, levels and slots stay; no specialization is picked.

static func apply(cs: ClassState) -> void:
	for c in cs.data:
		var file := AbilityTree.of_class(c)
		var d: Dictionary = cs.data[c]
		if file.is_empty() or int(d.get("tree", 1)) >= AbilityTree.version(c):
			continue
		_move(cs, d, file)
		d["tree"] = AbilityTree.version(c)

static func _move(cs: ClassState, d: Dictionary, file: Dictionary) -> void:
	var old: Dictionary = d["n"]
	var n := {}
	var refund := 0
	var wanted := {}   # ability -> {node: rank}
	for k in old:
		var parts: PackedStringArray = k.split(".")
		if parts.size() == 1:
			n[k] = old[k]
			continue
		var to: String = file["migrate"].get(k, "")
		if to == "" or not old.has(parts[0]):
			refund += int(old[k])
			continue
		var at := to.split(".")
		if not wanted.has(at[0]):
			wanted[at[0]] = {}
		wanted[at[0]][at[1]] = int(old[k])
	d["n"] = n
	# tier by tier, so an enhancement only stays when its requirement is still met
	for id in wanted:
		for q in AbilityTree.nodes(id):
			var have: int = wanted[id].get(q["id"], 0)
			if have <= 0:
				continue
			var keep := mini(have, int(q["max"])) if ClassRules.requirements_met(cs, id, q) else 0
			if keep > 0:
				n[id + "." + q["id"]] = keep
			refund += have - keep
	d["pts"] = int(d["pts"]) + refund
