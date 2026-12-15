class_name ForestWorld
extends Node2D
## The first world ("forest"). Built from data/forest_world.json, which was exported from the web game
## (its seeded generator + recorded ground drawing), so layout and positions are identical.
## Pass 1: ground, river, lake, trees/bushes, walls/collision, player spawn, camera, the 5 sword skeletons.

const TILT := 0.78
const RHW := 55.0   # river half width
const BW := 36.0    # bridge half length
const SKELETON := preload("res://scenes/skeleton.tscn")
const ARCHER := preload("res://scenes/archer.tscn")
const BANDIT := preload("res://scenes/bandit.tscn")

var d: Dictionary
var RXC: float
var BY: float
var WW: float
var WH: float
var gate_x: float
var cv := Vector2(330, 520)       # web CV (the cave)
var lake := Vector2.ZERO          # web AR
var wind := Wind.new()
var ws: float:                    # web WS: wind strength
	get:
		return wind.strength
var bandit: Node              # web BN
var story := StoryState.new()
var king: BoneKing
var life: ForestLife
var rock_moved := false           # web ROCK.moved
var stones: Array = []

@onready var actors: Node2D = $Actors

## Web mTick: the forest has its theme; inside the house it is quiet.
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

func river_x(y: float) -> float:
	return RXC + sin(y / 170.0) * 28.0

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
	add_child(NightTint.new())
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

## The far regions are built on the following frames, while the game waits paused behind the loading
## screen (one long frozen frame becomes several short ones). The save is loaded once they all exist.
signal built
var is_built := false
var loaded := false            # set by SaveManager once the save is in: the game can start
var build_progress := 0.0      # 0..1, for the loading screen
var build_status := "Building Lostgreen..."
var _pending: Array = []       # [node, child index it would have had, status text]

func _later(n: Node, status: String) -> void:
	_pending.append([n, get_child_count(), status])

func _build_later() -> void:
	get_tree().paused = true
	for i in _pending.size():
		var q: Array = _pending[i]
		build_status = q[2]
		build_progress = float(i) / (_pending.size() + 1)
		await get_tree().process_frame
		await get_tree().process_frame   # one drawn frame between the long steps
		add_child(q[0])
		move_child(q[0], q[1] + i)       # the place it had when everything was built at once
	_pending.clear()
	for p in get_tree().get_nodes_in_group("players"):   # damage-number glyphs ready before the first hit
		FloatText.warm(p.get_parent(), p.global_position)
	build_status = "Loading your game..."
	build_progress = 0.9
	await get_tree().process_frame
	is_built = true
	built.emit()

func _build_ground() -> void:
	var ops: Array = d["ground"]
	var first_p := -1
	var grad := -1
	for i in ops.size():
		if first_p < 0 and ops[i][0] == "p":
			first_p = i
		if first_p >= 0 and ops[i][0] == "r":
			grad = i
			break
	# layer 0: before the river; layer 1: river + gradient; layer 2: after
	var mid := GroundChunk.new()
	mid.z_index = -20
	mid.ops = ops.slice(first_p, grad + 1)
	add_child(mid)
	_chunked(ops.slice(0, first_p), -30)
	_chunked(ops.slice(grad + 1), -10)

func _op_pos(op: Array) -> Vector2:
	match op[0]:
		"e", "c", "r":
			return Vector2(op[1], op[2])
		"p":
			return Vector2(op[1][0][0], op[1][0][1])
		_:
			return Vector2(op[1][0][0][0], op[1][0][0][1])

func _chunked(ops: Array, z: int) -> void:
	var cell := 1000.0
	var groups := {}
	for op in ops:
		if op[0] == "r" and op[5] is String and op[3] >= WW:
			var base := GroundChunk.new()  # the plain ground colour
			base.z_index = z
			base.ops = [op]
			add_child(base)
			continue
		var p := _op_pos(op)
		var key := Vector2i(int(p.x / cell), int(p.y / cell))
		if not groups.has(key):
			groups[key] = []
		groups[key].append(op)
	for key in groups:
		var c := GroundChunk.new()
		c.z_index = z
		c.ops = groups[key]
		add_child(c)

func _build_lake() -> void:
	lake = Vector2(d["AR"]["x"], d["AR"]["y"])
	var l := LakeDraw.new()
	l.position = lake
	l.lr = d["LR"]
	l.world = self
	l.z_index = -9
	add_child(l)

func _build_river_fx() -> void:
	var r := RiverFx.new()
	r.rxc = RXC
	r.wh = WH
	r.world = self
	r.z_index = -9  # over the ground river, under the bridge (-8)
	add_child(r)

## Cave mound (web drawCave, sort key CV.y-20) + the panda on top (CV.y-19) + blocking mound ellipse.
func _build_cave() -> void:
	var c := CaveDraw.new()
	c.position = Vector2(cv.x, cv.y - 20.0)
	actors.add_child(c)
	var pd := Panda.new()
	pd.position = Vector2(cv.x, cv.y - 19.0)
	pd.cv = cv
	pd.world = self
	actors.add_child(pd)
	var body := StaticBody2D.new()
	body.collision_layer = 1
	add_child(body)
	var cs := Shapes.ellipse(158.0, 46.0)   # web inMound(): ellipse 158 x 46 around (CV.x, CV.y-28)
	cs.position = Vector2(cv.x, cv.y - 28.0)
	body.add_child(cs)

func _build_stones() -> void:
	for s in d["push"]:
		add_stone(s)

## One pushable stone, from its entry in forest_world.json ("push").
func add_stone(s: Dictionary) -> PushStone:
	var q := PushStone.new()
	q.position = Vector2(s["x"], s["y"])
	q.big = s["big"]
	q.r = s["r"]
	q.req = s["req"]
	q.ang = s["ang"]
	q.world = self
	actors.add_child(q)
	stones.append(q)
	return q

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

var _trees: Array = []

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

func _build_bridge() -> void:
	var b := BridgeDraw.new()
	var c := river_x(BY)
	b.x0 = c - RHW - 34.0
	b.x1 = c + RHW + 34.0
	b.by = BY
	b.bw = BW
	b.z_index = -8  # web: y=-2.5, drawn above the river/ground, below everything that is y-sorted
	add_child(b)

func _build_objects() -> void:
	var body := StaticBody2D.new()
	body.name = "Obstacles"
	body.collision_layer = 9  # layer 1 (blocks bodies) + layer 4 (value 8: trees, also stops arrows)
	add_child(body)
	var gate_at := Vector2(d["GATE"]["x"], d["GATE"].get("y", WH - 190.0))
	for o in d["objs"]:
		if AncientGate.clears(Vector2(o["x"], o["y"]), gate_at):
			continue
		var f := ForestObject.new()
		f.kind = o["k"]
		f.data = o
		f.position = Vector2(o["x"], o["y"])
		actors.add_child(f)
		_trees.append(f)
		if o["k"] != "bush":  # web blkObj(): bushes do not block. Radius cr+4, measured in tilted space.
			var tr: float = o["cr"] + 4.0
			var cs := Shapes.ellipse(tr, tr * TILT, 20)
			cs.position = f.position
			body.add_child(cs)
			f.collider = cs

func _add_edge(map: String, origin: Vector2, size: Vector2) -> void:
	var e := MapEdge.new()
	e.map = map
	e.world = self
	e.origin = origin
	e.size = size
	add_child(e)

func _spawn_enemies() -> void:
	# BN: the bandit, sitting at (380, 1280)
	var bn := BANDIT.instantiate()
	bn.position = Vector2(380, 1280)
	actors.add_child(bn)
	bandit = bn
	# SWS = the 5 sword skeletons, ARS = the 5 archers
	for s in d["archers"]:
		var a := ARCHER.instantiate()
		a.position = Vector2(s["x"], s["y"])
		a.dmm = s["dmm"]
		actors.add_child(a)
	for s in d["swords"]:
		var e := SKELETON.instantiate()
		e.position = Vector2(s["x"], s["y"])
		e.dmm = s["dmm"]
		actors.add_child(e)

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
