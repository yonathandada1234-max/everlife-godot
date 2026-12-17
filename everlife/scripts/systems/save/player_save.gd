class_name PlayerSave
extends RefCounted
## One player's part of the save (web save(): x, y, hp, die, cls, own, gear, attr, lv, xp, pts, qs, bk ...).

static func write(p: Node) -> Dictionary:
	var s: PlayerState = p.state
	var at: Vector2 = p.global_position
	if Reaper.inside(at):   # web rg: still dead, wake up where you were there
		pass
	elif Cave.inside(at):   # web: saved in the cave = wake up at its mouth
		for w in p.get_tree().get_nodes_in_group("worlds"):
			at = w.cv + Vector2(0, 78)
	elif Tomb.inside(at):   # web: saved in the tomb = wake up in front of the gate
		for g in p.get_tree().get_nodes_in_group("gates"):
			at = g.at() + Vector2(0, 46)
	elif House.inside(at):   # web: saved inside the house = wake up outside its door
		for w in p.get_tree().get_nodes_in_group("houses"):
			at = w.door_at + Vector2(0, 52)
	var b: Inventory = s.bag
	var c: ClassState = s.classes
	return {
		"x": at.x, "y": at.y, "hp": s.hp, "die": 0 if s.hp > 0 else 1,
		"attr": s.attr, "lv": s.level, "xp": s.xp, "pts": s.points,
		"cls": {"unlocked": c.unlocked, "current": c.current, "data": c.data, "slots": c.slots},
		"own": b.own, "gear": b.gear, "counts": b.counts, "known": b.known.keys(), "qs": b.quick, "bk": b.books.keys(), "am": b.ammo, "rs": s.rested_until, "fs": s.stones, "dl": s.death_at, "fp": s.back_at,
	}

static func apply(d: Dictionary, p: Node) -> void:
	var s: PlayerState = p.state
	for k in s.attr:
		s.attr[k] = clampi(int(d["attr"].get(k, 0)), 0, int(GameData.of("progression")["attr_max"]))
	s.stones = {}
	for id in d.get("fs", {}):
		if id in FeidStones.data()["stones"]:
			var st: Dictionary = d["fs"][id]
			s.stones[id] = {"r": clampi(int(st["r"]), 1, FeidStones.max_rank()), "w": str(st["w"])}
	s.level = maxi(1, int(d["lv"]))
	s.xp = int(d["xp"])
	s.points = int(d["pts"])
	s.max_hp = Stats.max_hp(s)
	s.hp = minf(s.max_hp, float(d["hp"])) if float(d["hp"]) > 0.0 else s.max_hp
	s.mana = Stats.max_mana(s)
	_classes(d["cls"], s.classes)
	TreeMigration.apply(s.classes)
	_bag(d, s.bag)
	s.rested_until = float(d.get("rs", 0.0))
	s.death_at = d.get("dl", [])
	s.back_at = d.get("fp", [])
	p.global_position = Vector2(d["x"], d["y"])
	if int(d["die"]) != 0:   # web: a game saved while dead plays the end of the death again
		s.hp = 0.0
		p.dead_t = p.DEATH_TIME - 0.4

static func _classes(d: Dictionary, c: ClassState) -> void:
	c.unlocked = d["unlocked"].duplicate()
	c.current = d["current"]
	c.data = {}
	for id in d["data"]:
		var r: Dictionary = d["data"][id]
		var ranks := {}
		for n in r["n"]:
			ranks[n] = int(r["n"][n])
		c.data[id] = {"lv": int(r["lv"]), "xp": int(r["xp"]), "pts": int(r["pts"]), "n": ranks, "tree": int(r.get("tree", 1))}
	for k in c.slots:
		c.slots[k] = d["slots"].get(k, "")

static func _bag(d: Dictionary, b: Inventory) -> void:
	b.own = d["own"].filter(func(id): return ItemData.is_gear(id))
	for k in b.gear:
		var id: Variant = d["gear"].get(k)
		b.gear[k] = id if id != null and id in b.own else null
	b.counts = {}
	for k in d["counts"]:
		b.counts[k] = int(d["counts"][k])
	b.known = {}
	for k in d["known"]:
		b.known[k] = true
	b.ammo = str(d.get("am", ""))
	b.books = {}
	for k in d["bk"]:
		b.books[k] = true
	b.quick = [d["qs"][0], d["qs"][1]]
	b.fresh = {}
