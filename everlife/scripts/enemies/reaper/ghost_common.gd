class_name GhostCommon
extends RefCounted
## What all three kinds of ghost share: the burst when they die and the light they give.

static func numbers() -> Dictionary:
	return EnemyData.of("ghost")

## Web GBL: a ghost bursts shortly after it dies. Call every tick while it is dead.
static func burst_on_death(g: Node) -> void:
	if g.hp > 0:
		g.burst_done = false
	elif not g.burst_done:
		g.burst_done = true
		var b := GhostBurst.new()
		b.kind = g.kind
		b.global_position = g.global_position
		g.get_parent().add_child(b)

static func light(g: Node2D, add: Callable) -> void:
	if g.hp > 0 and g.visible:
		add.call(g.global_position + Vector2(0, -50), 80.0 if g.kind == "fire" else 60.0, 0.5)
