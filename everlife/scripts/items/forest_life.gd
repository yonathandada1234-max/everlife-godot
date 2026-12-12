class_name ForestLife
extends Node
## What grows and drops in the forest: plants, fallen branches, the key in Editor Mode (web initLife, updLife).
## The web clock runs 2 minutes per second, so its "minutes" are halved here to seconds.

const TILT := 0.78
const MAX_PLANTS := 30

var world: ForestWorld
var _grow: Array = []   # seconds until each missing plant tries to sprout
var _branch_t := 15.0
var _started := false
var _frames := 0

static func _plant_kind() -> String:
	var q := randf()
	return "berry" if q < 0.42 else ("shroom" if q < 0.72 else "bell")

func _physics_process(dt: float) -> void:
	_frames += 1
	if GameFlow.editor:   # web Editor Mode: the purse never runs low
		for p in get_tree().get_nodes_in_group("players"):
			if p.state.bag.count("luz") < 999:
				p.state.bag.counts["luz"] = 999
	if _frames < 3:   # the physics space has to know the trees first
		return
	if not _started:
		_start()
		return
	_branch_t -= dt
	if _branch_t <= 0.0:
		_branch_t = (14.0 + randf() * 20.0) / 2.0
		var n := get_tree().get_nodes_in_group("drops").filter(func(d): return d.natural).size()
		var at: Variant = _free_spot(300.0)
		if n < 22 and at != null:
			_branch(at)
	for i in range(_grow.size() - 1, -1, -1):
		_grow[i] -= dt
		if _grow[i] > 0.0:
			continue
		if get_tree().get_nodes_in_group("plants").size() >= MAX_PLANTS:
			_grow[i] = 15.0
			continue
		var at: Variant = _free_spot(260.0)
		if at == null:
			_grow[i] = 5.0
			continue
		var q := _plant(at)
		q.ripe = false
		q.ripen_t = (60.0 + randf() * 60.0) / 2.0
		_grow.remove_at(i)

func _start() -> void:
	_started = true
	for i in 24:
		var at: Variant = _free_spot(0.0)
		if at != null:
			_plant(at)
	for i in range(get_tree().get_nodes_in_group("plants").size(), MAX_PLANTS):
		_grow.append((40.0 + i * 30.0 - 24 * 30.0) / 2.0)
	for i in 8:
		var at: Variant = _free_spot(0.0)
		if at != null:
			_branch(at)
	if GameFlow.editor:
		# The house key is dropped by the giant at the south gate, who is not built yet:
		# in Editor Mode it lies just by the start so the house can be tested.
		for p in get_tree().get_nodes_in_group("players"):
			if not p.state.bag.has("hkey"):
				DropItem.spawn(world.actors, p.global_position + Vector2(90, 30), "hkey")

## For the save: seconds left before each missing plant sprouts.
func grow_times() -> Array:
	return _grow.duplicate()

## A loaded game brings its own plants and ground items (web lifeLoad).
func restore(plants: Array, grow: Array, drops: Array) -> void:
	_started = true
	_grow = grow.duplicate()
	for q in plants:
		var plant := _plant(Vector2(q[0], q[1]))
		plant.kind = q[2]
		plant.ripe = q[3]
		plant.ripen_t = q[4]
	for q in drops:
		DropItem.spawn(world.actors, Vector2(q[0], q[1]), q[2]).natural = q[3]

## Time passed at once (the "+1h" button): growing things catch up.
func skip(secs: float) -> void:
	_branch_t -= secs
	for i in _grow.size():
		_grow[i] -= secs
	for q in get_tree().get_nodes_in_group("plants"):
		if not q.ripe:
			q.ripen_t -= secs

func picked() -> void:
	_grow.append((120.0 + randf() * 180.0) / 2.0)

func _branch(at: Vector2) -> void:
	DropItem.spawn(world.actors, at, "branch").natural = true

func _plant(at: Vector2) -> Plant:
	var q := Plant.new()
	q.kind = _plant_kind()
	q.position = at
	q.life = self
	world.actors.add_child(q)
	return q

func free_spot(min_player: float) -> Variant:
	return _free_spot(min_player)

## Web freeSpot(): open ground away from water, people and other plants.
func _free_spot(min_player: float) -> Variant:
	var space := world.get_world_2d().direct_space_state
	var qp := PhysicsPointQueryParameters2D.new()
	qp.collision_mask = 1
	for k in 80:
		var p := Vector2(80 + randf() * (world.WW - 160), 80 + randf() * (world.WH - 160))
		qp.position = p
		if not space.intersect_point(qp, 1).is_empty() or absf(p.x - world.river_x(p.y)) < ForestWorld.RHW + 40.0:
			continue
		if Vector2(p.x - world.lake.x, (p.y - world.lake.y) / TILT).length() < float(world.d["LR"]) + 40.0:
			continue
		if p.distance_to(Vector2(1750, 575)) < 120.0 or p.distance_to(Vector2(380, 1280)) < 170.0:
			continue
		if p.distance_to(Vector2(world.d["HSE"]["x"], world.d["HSE"]["y"])) < 150.0:   # nothing grows on the house
			continue
		if min_player > 0.0 and get_tree().get_nodes_in_group("players").any(func(q): return Vector2(q.global_position.x - p.x, (q.global_position.y - p.y) / TILT).length() < min_player):
			continue
		if get_tree().get_nodes_in_group("plants").any(func(q): return q.position.distance_to(p) < 80.0):
			continue
		return p
	return null
