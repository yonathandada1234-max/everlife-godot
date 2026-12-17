class_name ForestWorld
extends ForestWorldBuilder
## The first world ("forest"). Built from data/forest_world.json, which was exported from the web game
## (its seeded generator + recorded ground drawing), so layout and positions are identical.
## Pass 1: ground, river, lake, trees/bushes, walls/collision, player spawn, camera, the 5 sword skeletons.

func music_track(p: Node2D) -> String:
	if Reaper.inside(p.global_position):
		return "reaper"
	if Frostmore.inside(p.global_position):
		return "frost"
	return "" if House.inside(p.global_position) else "forest"

## What the ground sounds like under a step (web SND.update).
func step_surface(at: Vector2) -> String:
	if Reaper.inside(at):
		return "grass"
	if Frostmore.inside(at):
		return "snow"
	if Cave.inside(at) or Tomb.inside(at):
		return "path"
	if House.inside(at) or (absf(at.y - BY) < WaterRules.BW and absf(at.x - river_x(BY)) < WaterRules.RHW + 34.0):
		return "wood"
	return "path" if absf(at.y - (1390.0 + sin(at.x / 260.0) * 90.0)) < 58.0 else "grass"

func _en(a: float, s: float) -> float:
	return sin(a * .011 + s) * .55 + sin(a * .029 + s * 2.3) * .3 + sin(a * .067 + s * 4.1) * .15

## Port of eSide(): thickness of the (uneven) forest border on side t/b/l/r at coordinate a.
func edge_side(side: String, a: float) -> float:
	var cfg := {"t": 72.0, "b": 58.0, "l": 80.0, "r": 80.0}
	var seeds := {"t": 1.3, "b": 2.9, "l": 4.1, "r": 5.7}
	var v: float = cfg[side] * (1.0 + 0.42 * _en(a, seeds[side]))
	if side == "t" or side == "b":
		var dr := absf(a - river_x(20.0 if side == "t" else WH - 20.0))
		if dr < RHW + 70.0:
			v *= maxf(0.0, (dr - RHW - 12.0) / 58.0)
	if side == "b":
		var dg := absf(a - gate_x)
		if dg < 240.0:
			v *= maxf(0.0, (dg - 175.0) / 65.0)
	return maxf(0.0, v)

var water: WaterRules

## Called by every player after it moves: map rules that correct its position (co-op: any number of players).
func constrain_player(p: Node2D) -> void:
	if not House.inside(p.global_position) and not Frostmore.inside(p.global_position):
		water.apply(p)

func _ready() -> void:
	add_to_group("worlds")
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF   # only what moves in physics steps turns it on (Smooth)
	add_child(DrawCuller.new())   # before anything else is added, so it sees every collision shape
	water = WaterRules.new(self)
	d = JSON.parse_string(FileAccess.get_file_as_string("res://data/forest_world.json"))
	RXC = d["riverRXC"]
	BY = d["BY"]
	WW = d["WW"]
	WH = d["WH"]
	gate_x = d["GATE"]["x"]
	add_child(wind)
	add_child(HitFx.new())
	add_child(DashFx.new())
	var leaves := Leaves.new()
	leaves.wind = wind
	add_child(leaves)
	for p in get_tree().get_nodes_in_group("players"):
		var lock := LockOn.new()
		lock.player = p
		actors.add_child.call_deferred(lock)
	_build_ground()
	_build_lake()
	_build_cave()
	_build_river_fx()
	_build_stones()
	_build_bridge()
	_build_objects()
	ForestWalls.new(self).build()
	_add_edge("forest", Vector2.ZERO, Vector2(WW, WH))
	_spawn_enemies()
	king = BoneKing.new()
	king.story = story
	king.position = BoneKing.HOME
	actors.add_child(king)
	DayNight.night = 0.0
	var clock := WorldClock.new()
	clock.story = story
	add_child(clock)
	var journal := Journal.new()
	journal.story = story
	add_child(journal)
	var weather := Weather.new()
	weather.story = story
	add_child(weather)
	add_child(RainFx.new())
	var well := Well.new()
	well.story = story
	actors.add_child(well)
	add_child(NightTint.new())
	add_child(Sleeper.new())
	actors.add_child(HitSplash.new())
	actors.add_child(StuckArrows.new())
	var renewal := WorldRenewal.new()
	renewal.world = self
	add_child(renewal)
	var revival := BossRevival.new()
	revival.world = self
	add_child(revival)
	for i in 2:   # the two shades of the night
		var shade := Shade.new()
		shade.collision_layer = 4
		shade.collision_mask = 1
		var cs := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 9.0
		cs.shape = circle
		shade.add_child(cs)
		shade.spawn_t = 4.0 + i * 9.0 + randf() * 5.0
		actors.add_child(shade)
	actors.add_child(BrotherCorpse.new())
	var bambi := Bambi.new()
	bambi.story = story
	actors.add_child(bambi)
	var gate := AncientGate.new()
	gate.world = self
	gate.story = story
	gate.position = Vector2(d["GATE"]["x"], d["GATE"].get("y", WH - 190.0) - 60.0)
	actors.add_child(gate)
	var tomb := Tomb.new()
	tomb.world = self
	add_child(tomb)
	var frost := Frostmore.new()
	frost.world = self
	_later(frost, "Building Frostmore...")
	var cave := Cave.new()
	cave.world = self
	add_child(cave)
	var wildlife := Wildlife.new()
	wildlife.world = self
	add_child(wildlife)
	var mermaid := Mermaid.new()
	mermaid.story = story
	mermaid.lake = Vector2(d["AR"]["x"], d["AR"]["y"])
	mermaid.lake_r = d["LR"]
	actors.add_child(mermaid)
	var tom := Tom.new()
	tom.story = story
	actors.add_child(tom)
	var house := House.new()
	house.world = self
	add_child(house)
	var reaper := Reaper.new()
	reaper.world = self
	_later(reaper, "Building Reaper's Gate...")
	life = ForestLife.new()
	life.world = self
	add_child(life)
	var saves := SaveManager.new()
	saves.world = self
	add_child(saves)
	_setup_cameras()
	get_viewport().size_changed.connect(_setup_cameras)
	_build_later()

## Web hitPush(): is (x,y) inside another stone?
func hit_push(x: float, y: float, ex: Node) -> bool:
	for q in stones:
		if q != ex and absf(x - q.position.x) < q.r and absf(y - q.position.y) < q.r and Vector2(x - q.position.x, (y - q.position.y) / TILT).length() < q.r:
			return true
	return false

## Web tree test used by pushRock (blocked(px,py,true) = trees only, not the cave, walls or water).
func tree_at(x: float, y: float) -> bool:
	var sp := get_world_2d().direct_space_state
	var qp := PhysicsPointQueryParameters2D.new()
	qp.position = Vector2(x, y)
	qp.collision_mask = 8
	return not sp.intersect_point(qp, 1).is_empty()

## Web pushRock(): the centre may not enter the map edge or the cave mound; other stones block.
func stone_spot_bad(cx: float, cy: float, q: Node) -> bool:
	var r: float = q.r
	if cx < r or cy < r + 20.0 or cx > WW - r or cy > WH - r:
		return true
	var a := (cx - cv.x) / (158.0 + r * 0.6)
	var b := (cy - (cv.y - 28.0)) / (46.0 + r * 0.25)
	return a * a + b * b < 1.0 or hit_push(cx, cy, q)

## A tree of another region that should sway like the rest.
func add_tree(t: ForestObject) -> void:
	_trees.append(t)
	_tree_cols.clear()   # sorted into columns again on the next frame

## The world map's "Travel" button (web travel()).
func travel(p: Node, to: String) -> void:
	get_tree().call_group("frostmores", "travel", p, to)

const TREE_COL := 400.0   # trees grouped in columns this wide, so only the columns on screen are looked at
var _tree_cols := {}

func _process(dt: float) -> void:
	# tree sway: only trees near the screen (the rest are not visible anyway)
	var vr := ViewUtil.visible_rect(self).grow(120.0)
	var ts := Time.get_ticks_msec()
	if _tree_cols.is_empty():
		for t in _trees:
			var k := int(floorf(t.position.x / TREE_COL))
			if not _tree_cols.has(k):
				_tree_cols[k] = []
			_tree_cols[k].append(t)
	for k in range(int(floorf(vr.position.x / TREE_COL)), int(floorf(vr.end.x / TREE_COL)) + 1):
		for t in _tree_cols.get(k, []):
			if vr.has_point(t.position):
				t.sway(ws, ts, dt)

func _zoom() -> float:
	var vs := get_viewport().get_visible_rect().size
	return maxf(1.0, minf(vs.x, vs.y) / 480.0)   # web: S = max(1, min(W,H)/480)

## The camera that fits where this player now stands.
func camera_for(p: Node) -> void:
	p.reset_physics_interpolation()
	if Reaper.inside(p.global_position):
		get_tree().call_group("reapers", "camera", p)
	elif Cave.inside(p.global_position):
		get_tree().call_group("caves", "camera", p)
	elif Tomb.inside(p.global_position):
		get_tree().call_group("tombs", "camera", p)
	elif House.inside(p.global_position):
		camera_room(p)
	elif Frostmore.inside(p.global_position):
		get_tree().call_group("frostmores", "camera", p)
	else:
		camera_outside(p)

func _setup_cameras() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if p.has_method("setup_camera"):
			camera_for(p)

func camera_outside(p: Node) -> void:
	p.setup_camera(Rect2(0, 0, WW, WH), _zoom())

func camera_room(p: Node) -> void:
	var S := _zoom()
	p.setup_camera(House.camera_limits(get_viewport().get_visible_rect().size / S), S)

