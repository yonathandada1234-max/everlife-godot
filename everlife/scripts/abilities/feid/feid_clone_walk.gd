class_name FeidCloneWalk
extends RefCounted
## How a Feid copy gets about (same idea as the Druid's creatures): straight at the goal, round obstacles on a
## remembered side, back along the player's own footsteps when the way is hidden, and a jump to the player if stuck.

const TILT := 0.78

## One step toward `goal`. True while the legs should move.
static func toward(c: FeidClone, goal: Vector2, sp: float, dt: float) -> bool:
	c.nav_t -= dt
	if c.nav_t <= 0.0:
		c.nav_t = 0.3
		c.way = Vector2.INF
		if not AbilityWorld.los(c, c.global_position, goal):
			var trail: Array = c.feid.trail
			for i in range(trail.size() - 1, -1, -1):
				var q: Vector2 = trail[i]
				if AbilityWorld.dist(q, c.global_position) < 700.0 and AbilityWorld.los(c, c.global_position, q):
					c.way = q
					break
	var g := goal
	if c.way != Vector2.INF:
		if AbilityWorld.dist(c.way, c.global_position) < 14.0:
			c.way = Vector2.INF
			c.nav_t = 0.0
		else:
			g = c.way
	var v := Vector2(g.x - c.global_position.x, (g.y - c.global_position.y) / TILT)
	var d := v.length()
	if d < 0.5:
		return false
	var st := minf(d, sp * dt)
	var u := v / d
	if _step(c, u, st):
		c.side = 0.0
		return true
	if c.side == 0.0:
		c.side = 1.0 if randf() < 0.5 else -1.0
	for r in [0.6, 1.2, 1.8]:
		if _step(c, u.rotated(r * c.side), st):
			return true
	c.side = -c.side   # the way round on this side is shut: try the other
	for r in [0.6, 1.2, 1.8, 2.4]:
		if _step(c, u.rotated(r * c.side), st):
			return true
	return false

static func _step(c: FeidClone, u: Vector2, st: float) -> bool:
	var q := c.global_position + Vector2(u.x * st, u.y * st * TILT)
	if AbilityWorld.blocked(c, q):
		return false
	c.global_position = q
	return true

## Called while it wants to walk: if it has hardly got anywhere for a while, it unravels to the player's side.
static func watch(c: FeidClone, dt: float) -> void:
	c.stuck_t += dt
	if c.stuck_t < 1.2:
		return
	var moved := AbilityWorld.dist(c.global_position, c.stuck_from)
	c.stuck_t = 0.0
	c.stuck_from = c.global_position
	if moved >= 14.0:
		return
	if c._target:   # something in the way of this foe: give it up for a moment
		c.ignore = c._target
		c.ignore_t = 3.0
		c._target = null
	else:
		warp(c)

static func warp(c: FeidClone) -> void:
	c.sparks(6)
	c.global_position = AbilityWorld.free_near(c, c.feid.player.global_position, 46.0)
	c.way = Vector2.INF
	c.nav_t = 0.0
	c.side = 0.0
	c.stuck_from = c.global_position
	c.sparks(10)

## Copies do not stand inside one another.
static func spread(c: FeidClone, gap: float, dt: float) -> void:
	for o in c.feid.clones:
		if o == c or not is_instance_valid(o):
			continue
		var v := Vector2(c.global_position.x - o.global_position.x, (c.global_position.y - o.global_position.y) / TILT)
		var d := v.length()
		if d >= gap:
			continue
		var u := v / d if d > 0.1 else Vector2.RIGHT.rotated(c.index * TAU / 3.0)
		_step(c, u, minf(gap - d, 60.0 * dt))
