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
	return {"story": world.story.to_dict(), "bn": world.bandit.hp <= 0, "pk": stones, "cv": world.rock_moved, "pl": plants, "gq": world.life.grow_times(), "dp": drops}

## Does a player already have the crown (or traded it away)?
static func tree_has_crown(world: ForestWorld) -> bool:
	return world.story.crown_taken

static func apply(d: Dictionary, world: ForestWorld) -> void:
	world.story.from_dict(d.get("story", {}))
	if world.story.mermaid_done:
		for m in world.get_tree().get_nodes_in_group("mermaid"):
			m.st = 4
	if world.story.bone_done:
		world.king.settle()
		if not tree_has_crown(world):   # web d.dr: still lying by the throne
			CrownDrop.spawn(world.actors, BoneKing.HOME + Vector2(0, 30))
	var stones: Array = d["pk"]
	for i in mini(stones.size(), world.stones.size()):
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
