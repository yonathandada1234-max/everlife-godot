class_name AbilityWorld
extends RefCounted
## What abilities need to know about the world: enemies, distances (tilted ground), solid spots.

const TILT := 0.78

static func dist(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

## Unit vector a -> b in ground space.
static func toward(a: Vector2, b: Vector2) -> Vector2:
	var v := Vector2(b.x - a.x, (b.y - a.y) / TILT)
	return v.normalized() if v.length() > 0.001 else Vector2.RIGHT

## Web allyFoes(): living enemies above ground; the bandit only once he is hostile.
static func foes(tree: SceneTree) -> Array:
	var out := []
	for o in tree.get_nodes_in_group("enemies"):
		if o.hp <= 0 or o.status.under or (o is Bandit and not o.hostile):
			continue
		out.append(o)
	return out

## Web blocked(x,y): walls, water, trees, stones. fly = trees only.
static func blocked(node: Node2D, p: Vector2, fly := false) -> bool:
	if Cave.inside(p):   # solid rock has no body to hit, only its edge
		return not Cave.walk(p, 0.0 if fly else 20.0)
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = 8 if fly else 1
	return not node.get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()

## Line of sight on the ground, sampled every 16 px (web los()).
static func los(node: Node2D, a: Vector2, b: Vector2) -> bool:
	var n := int(ceilf(dist(a, b) / 16.0))
	for i in range(1, n):
		if blocked(node, a.lerp(b, float(i) / n)):
			return false
	return true

## A free spot near a point (web freeNear()).
static func free_near(node: Node2D, p: Vector2, r0: float) -> Vector2:
	for k in 24:
		var an := k * 2.4 + randf() * 0.4
		var rr := r0 + (k % 4) * 16.0
		var q := p + Vector2(cos(an) * rr, sin(an) * rr * TILT)
		if not blocked(node, q) and los(node, p, q):
			return q
	return p
