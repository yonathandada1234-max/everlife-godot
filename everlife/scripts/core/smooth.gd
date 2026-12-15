class_name Smooth
extends RefCounted
## Smooth motion between physics steps (physics interpolation). The world has it off; a body that moves
## in _physics_process turns it on, and is drawn between its last two steps, so it glides instead of
## jumping when a frame shows zero or two steps. A long jump (a door, a respawn) is not smoothed.

const JUMP := 300.0

static func on(n: Node2D) -> void:
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	n.set_meta("smooth_at", n.global_position)

## Call at the end of each physics step.
static func step(n: Node2D) -> void:
	var was: Vector2 = n.get_meta("smooth_at", n.global_position)
	if was.distance_to(n.global_position) > JUMP:
		n.reset_physics_interpolation()
	n.set_meta("smooth_at", n.global_position)
