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

@onready var actors: Node2D = $Actors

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

func _ready() -> void:
	d = JSON.parse_string(FileAccess.get_file_as_string("res://data/forest_world.json"))
	RXC = d["riverRXC"]
	BY = d["BY"]
	WW = d["WW"]
	WH = d["WH"]
	gate_x = d["GATE"]["x"]
	_build_ground()
	_build_lake()
	_build_bridge()
	_build_objects()
	_build_walls()
	_spawn_enemies()
	_setup_cameras()
	get_viewport().size_changed.connect(_setup_cameras)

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
	var lake := LakeDraw.new()
	lake.position = Vector2(d["AR"]["x"], d["AR"]["y"])
	lake.lr = d["LR"]
	lake.z_index = -9
	add_child(lake)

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
	for o in d["objs"]:
		var f := ForestObject.new()
		f.kind = o["k"]
		f.data = o
		f.position = Vector2(o["x"], o["y"])
		actors.add_child(f)
		if o["k"] != "bush":  # web blkObj(): bushes do not block. Radius cr+4, measured in tilted space.
			var cs := CollisionShape2D.new()
			var sh := CircleShape2D.new()
			sh.radius = o["cr"] + 4.0
			cs.shape = sh
			cs.position = f.position
			cs.scale = Vector2(1, TILT)
			body.add_child(cs)

func _quad(body: StaticBody2D, pts: PackedVector2Array) -> void:
	var cs := CollisionShape2D.new()
	var sh := ConvexPolygonShape2D.new()
	sh.points = pts
	cs.shape = sh
	body.add_child(cs)

func _build_walls() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	var step := 16.0
	# forest border (uneven, from eSide) - at least 14px like the web's pOK()
	var x := 0.0
	while x < WW:
		var x2 := minf(x + step, WW)
		var t0 := maxf(edge_side("t", x), 14.0)
		var t1 := maxf(edge_side("t", x2), 14.0)
		var b0 := WH - maxf(edge_side("b", x), 14.0)
		var b1 := WH - maxf(edge_side("b", x2), 14.0)
		_quad(body, PackedVector2Array([Vector2(x, -300), Vector2(x2, -300), Vector2(x2, t1), Vector2(x, t0)]))
		_quad(body, PackedVector2Array([Vector2(x, b0), Vector2(x2, b1), Vector2(x2, WH + 300), Vector2(x, WH + 300)]))
		x = x2
	var y := 0.0
	while y < WH:
		var y2 := minf(y + step, WH)
		var l0 := maxf(edge_side("l", y), 14.0)
		var l1 := maxf(edge_side("l", y2), 14.0)
		var r0 := WW - maxf(edge_side("r", y), 14.0)
		var r1 := WW - maxf(edge_side("r", y2), 14.0)
		_quad(body, PackedVector2Array([Vector2(-300, y), Vector2(l0, y), Vector2(l1, y2), Vector2(-300, y2)]))
		_quad(body, PackedVector2Array([Vector2(r0, y), Vector2(WW + 300, y), Vector2(WW + 300, y2), Vector2(r1, y2)]))
		y = y2
	# river: blocked where |x - riverX(y)| < RHW+10, except on the bridge (|y-BY| < BW-4)
	var hw := RHW + 10.0
	for seg in [[0.0, BY - (BW - 4.0)], [BY + (BW - 4.0), WH]]:
		var ya: float = seg[0]
		while ya < seg[1]:
			var yb := minf(ya + 8.0, seg[1])
			_quad(body, PackedVector2Array([
				Vector2(river_x(ya) - hw, ya), Vector2(river_x(ya) + hw, ya),
				Vector2(river_x(yb) + hw, yb), Vector2(river_x(yb) - hw, yb)]))
			ya = yb
	# lake: blocked inside radius LR+8 (tilted)
	var lcs := CollisionShape2D.new()
	var lsh := CircleShape2D.new()
	lsh.radius = float(d["LR"]) + 8.0
	lcs.shape = lsh
	lcs.position = Vector2(d["AR"]["x"], d["AR"]["y"])
	lcs.scale = Vector2(1, TILT)
	body.add_child(lcs)
	# gate across the bottom opening (web gateHit; closed + fire at start)
	var gx: float = d["GATE"]["x"]
	var gy: float = d["GATE"]["y"]
	_quad(body, PackedVector2Array([Vector2(gx - 118, gy - 128), Vector2(gx + 118, gy - 128), Vector2(gx + 118, gy + 4), Vector2(gx - 118, gy + 4)]))
	var fcs := CollisionShape2D.new()
	var fsh := CircleShape2D.new()
	fsh.radius = 104.0
	fcs.shape = fsh
	fcs.position = Vector2(gx, gy)
	fcs.scale = Vector2(1, TILT)
	body.add_child(fcs)

func _spawn_enemies() -> void:
	# BN: the bandit, sitting at (380, 1280)
	var bn := BANDIT.instantiate()
	bn.position = Vector2(380, 1280)
	actors.add_child(bn)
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

func _setup_cameras() -> void:
	var vs := get_viewport().get_visible_rect().size
	var S := maxf(1.0, minf(vs.x, vs.y) / 480.0)  # web: S = max(1, min(W,H)/480)
	for p in get_tree().get_nodes_in_group("players"):
		if p.has_method("setup_camera"):
			p.setup_camera(Rect2(0, 0, WW, WH), S)
