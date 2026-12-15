class_name WorldSave
extends RefCounted
## The forest's part of the save: the bandit, the stones, plants, and everything lying on the ground
## (web save(): bn, pk, cv, pl, gq, dp).

static func write(world: ForestWorld) -> Dictionary:
	var tree := world.get_tree()
	var stones := []
	for q in world.stones:
		var at: Vector2 = q.position
		if at.x < -90000.0:   # web: a stone held in the air is saved where the player stands
			var p := tree.get_first_node_in_group("players")
			at = p.global_position
		stones.append([at.x, at.y])
	var plants := []
	for q in tree.get_nodes_in_group("plants"):
		if not q.is_queued_for_deletion():
			plants.append([q.position.x, q.position.y, q.kind, q.ripe, q.ripen_t])
	var drops := []
	for q in tree.get_nodes_in_group("drops"):
		if not q.is_queued_for_deletion():
			drops.append([q.position.x, q.position.y, q.id, q.natural])
	var fires := []
	for f in tree.get_nodes_in_group("campfires"):
		fires.append([f.position.x, f.position.y, f.until, f.dur])
	var burnt := []
	for o in tree.get_nodes_in_group("burnt_trees"):
		var fire: TreeFire = o.get_meta("fire")
		burnt.append([o.position.x, o.position.y, fire.burn_at, fire.charred])
	return {"fr": fires, "tb": burnt, "story": world.story.to_dict(), "bn": world.bandit.hp <= 0, "pk": stones, "cv": world.rock_moved, "pl": plants, "gq": world.life.grow_times(), "dp": drops}

## Does a player already have the crown (or traded it away)?
static func tree_has_crown(world: ForestWorld) -> bool:
	return world.story.crown_taken

static func apply(d: Dictionary, world: ForestWorld) -> void:
	world.story.from_dict(d.get("story", {}))
	for f in d.get("fr", []):
		Campfire.spawn(world, Vector2(f[0], f[1]), f[2], f[3])
	for b in d.get("tb", []):
		for o in world.get_tree().get_nodes_in_group("trees"):
			if o.position.distance_to(Vector2(b[0], b[1])) < 2.0:
				var fire := TreeFire.burn(o, world.story, b[2], true)
				if fire and b[3]:
					fire.char_now(false)
				break
	if world.story.mermaid_done:
		for m in world.get_tree().get_nodes_in_group("mermaid"):
			m.st = 4
	if world.story.bone_done:
		world.king.settle()
		if not tree_has_crown(world):   # web d.dr: still lying by the throne
			CrownDrop.spawn(world.actors, BoneKing.HOME + Vector2(0, 30))
	if world.story.wizard_done:
		for c in world.get_tree().get_nodes_in_group("caves"):
			c.reset()
		for p in world.get_tree().get_nodes_in_group("players"):
			if not p.state.bag.own.has("twand"):   # web: his staff is yours even if it was left behind
				p.state.bag.own.append("twand")
				p.state.bag.fresh["twand"] = true
	if world.story.tom_stone:   # Tom's gift from before the stones existed
		for p in world.get_tree().get_nodes_in_group("players"):
			if not p.state.stones.has("mewen"):
				p.state.stones["mewen"] = {"r": 1, "w": ""}
				p.state.bag.fresh["fs:mewen"] = true
	var stones: Array = d["pk"]
	while world.stones.size() < stones.size():   # stones the land grew back
		world.add_stone(world.d["push"].filter(func(s): return not s["big"])[0])
	for i in stones.size():
		world.stones[i].put(Vector2(stones[i][0], stones[i][1]))
	world.rock_moved = d["cv"]
	if d["bn"]:
		world.bandit.hp = 0
		world.bandit.dead = EnemyBase.RESPAWN_TIME
		world.bandit.mark_rewarded()   # already killed: no XP or loot again
	world.life.restore(d["pl"], d["gq"], d["dp"])
	if d["bn"]:   # web: the longsword is put back if it was never picked up
		var have := world.get_tree().get_nodes_in_group("players").any(func(p): return p.state.bag.has("lsword"))
		if not have and not d["dp"].any(func(q): return q[2] == "lsword"):
			DropItem.spawn(world.actors, world.bandit.position + Vector2(22, 10), "lsword")
