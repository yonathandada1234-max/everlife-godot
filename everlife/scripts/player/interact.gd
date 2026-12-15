class_name Interact
extends RefCounted
## Finds the thing the "interact" button (web talk button) is currently offering to a player.
## Interactables join group "interactables" and implement:
##   can_interact(player) -> bool, interact_dist(player) -> float, prio: int (lower wins), button_anchor() -> Vector2 (world),
##   button_kind: "talk" | "push", button_ok() -> bool, interact(player)

static func pick(tree: SceneTree, player: Node) -> Node:
	if DialogBox.is_open or player == null or not player.is_alive():
		return null
	var best: Node = null
	var bd := 1e9
	for n in tree.get_nodes_in_group("interactables"):
		if not n.can_interact(player):
			continue
		var d: float = n.interact_dist(player)
		if best == null or n.prio < best.prio or (n.prio == best.prio and d < bd):
			best = n
			bd = d
	return best
