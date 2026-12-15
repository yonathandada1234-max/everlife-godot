class_name ForestWorldBuilder
extends ForestWorldBase
## Builds the first world piece by piece: ground, lake, river, cave, stones, bridge, trees, walls, enemies,
## and the later regions on following frames while the loading screen is up.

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
