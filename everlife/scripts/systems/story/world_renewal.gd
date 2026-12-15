class_name WorldRenewal
extends Node
## Every half game day the land puts back what is missing (web renew.js): small stones at their old places and
## burnt trees. Nothing appears or changes where a player can see it; that waits until they look away.

const HALF_DAY := 720.0
const TILT := 0.78

var world: ForestWorld
var _pending := false
var _tick := 0.0

static func area(p: Vector2) -> String:
	if p.x < 59000.0:
		return "forest"
	if Frostmore.inside(p):
		return "frost"
	return "reaper" if Reaper.inside(p) else "other"

func _seen(at: Vector2, margin: float) -> bool:
	return ViewUtil.near_view(world.actors, at, margin)

func _physics_process(dt: float) -> void:
	var now := int(world.story.clock / HALF_DAY)
	if world.story.renew_period < 0:
		world.story.renew_period = now
		return
	if now > world.story.renew_period:
		world.story.renew_period = now
		_pending = true
		_tick = 0.0
	if not _pending:
		return
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.5
		var stones_left := _stones()
		var trees_left := _trees()
		_pending = stones_left or trees_left

## Returns true if something is still to be put back later.
func _stones() -> bool:
	var players := get_tree().get_nodes_in_group("players")
	var have := {}
	for q in world.stones:
		if q.big:
			continue
		var at: Vector2 = q.position
		if at.x < -90000.0 and not players.is_empty():   # held in the air: counts where the holder is
			at = players[0].global_position
		var key := area(at)
		have[key] = int(have.get(key, 0)) + 1
	var left := false
	for key in ["forest", "frost", "reaper"]:
		var homes: Array = world.d["push"].filter(func(s): return not s["big"] and area(Vector2(s["x"], s["y"])) == key)
		var need: int = homes.size() - int(have.get(key, 0))
		for s in homes:
			if need <= 0:
				break
			var at := Vector2(s["x"], s["y"])
			var near := func(n: Node2D, r: float) -> bool: return Vector2(n.position.x - at.x, (n.position.y - at.y) / TILT).length() < r
			if world.stones.any(near.bind(40.0)) or players.any(near.bind(60.0)) or _seen(at, 90.0):
				continue
			world.add_stone(s)
			need -= 1
		left = left or need > 0
	return left

func _trees() -> bool:
	var left := false
	for o in get_tree().get_nodes_in_group("burnt_trees"):
		var fire: TreeFire = o.get_meta("fire")
		if not fire.charred:
			continue
		if _seen(o.global_position + Vector2(0, -50), 120.0):
			left = true
		else:
			o.regrow()
	return left
