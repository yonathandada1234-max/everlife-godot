class_name Reaper
extends Node2D
## Reaper's Gate, the first place beyond death (web MAP 'reaper': rWalk, enterReaper). Always dark, and the
## clock of the living stands still while a player is here. Stands far to the east of everything else.

const TILT := 0.78
const X0 := 130000.0

var world: ForestWorld
var fires: Array = []
var gate_at := Vector2.ZERO
var boss: Athronos
var _motes := 0.0

static func inside(p: Vector2) -> bool:
	return p.x > X0 - 1000.0

static func size() -> Vector2:
	return Vector2(ReaperLayout.data()["w"], ReaperLayout.data()["h"])

static func spawn_point() -> Vector2:
	var s: Array = ReaperLayout.data()["spawn"]
	return Vector2(X0 + s[0], s[1])

## Web rWalk. `fly` ignores what only stops those who walk (the gate's pillars, black fires, trees).
static func walk(p: Vector2, fly := false) -> bool:
	var sz := size()
	var x := p.x - X0
	if x < 20.0 or x > sz.x - 20.0 or p.y < 24.0 or p.y > sz.y - 14.0:
		return false
	var d := ReaperLayout.data()
	var layout := ReaperLayout.get_layout()
	for h in layout["huts"]:
		if x > h["x"] - h["w"] / 2.0 - 6.0 and x < h["x"] + h["w"] / 2.0 + 6.0 and p.y > h["y"] - h["d"] - 4.0 and p.y < h["y"] + 6.0:
			return false
	var r: Dictionary = d["ruin"]
	if x > r["x"] - r["w"] / 2.0 - 8.0 and x < r["x"] + r["w"] / 2.0 + 8.0 and p.y > r["y"] - r["d"] - 6.0 and p.y < r["y"] + 8.0:
		return false
	if fly:
		return true
	if p.y < MapEdge.thickness("reaper", "t", x) or p.y > sz.y - MapEdge.thickness("reaper", "b", x) or x < MapEdge.thickness("reaper", "l", p.y) or x > sz.x - MapEdge.thickness("reaper", "r", p.y):
		return false   # the border band
	for s in [-1.0, 1.0]:
		if Vector2(x - (d["gate"][0] + s * 105.0), (p.y - d["gate"][1]) / TILT).length() < 30.0:
			return false
	for f in d["fires"]:
		if Vector2(x - f[0], (p.y - f[1]) / TILT).length() < 26.0:
			return false
	for o in layout["trees"]:
		if absf(o["x"] - x) < 30.0 and Vector2(x - o["x"], (p.y - o["y"]) / TILT).length() < 18.0:
			return false
	return true

func _ready() -> void:
	add_to_group("reapers")
	var d := ReaperLayout.data()
	var layout := ReaperLayout.get_layout()
	gate_at = Vector2(X0 + d["gate"][0], d["gate"][1])
	var ground := ReaperFloor.new()
	ground.position = Vector2(X0, 0)
	add_child(ground)
	for h in layout["huts"]:
		_prop("hut", h, Vector2(X0 + h["x"], h["y"]))
	for o in layout["trees"]:
		_prop("tree", o, Vector2(X0 + o["x"], o["y"]))
	for f in d["fires"]:
		fires.append(_prop("fire", {"ph": randf() * 6.0}, Vector2(X0 + f[0], f[1])))
	_prop("gate", {}, gate_at)
	_prop("ruin", d["ruin"], Vector2(X0 + d["ruin"]["x"], d["ruin"]["y"]))
	var dark := ReaperDark.new()
	dark.area = self
	add_child(dark)
	_walls()
	world._add_edge("reaper", Vector2(X0, 0), size())
	_people()
	boss = Athronos.new()
	boss.story = world.story
	boss.position = Vector2(X0 + d["ruin"]["x"], d["ruin"]["y"] - d["ruin"]["d"] / 2.0)
	world.actors.add_child(boss)
	var passage := Passage.new()
	passage.world = world
	passage.reaper = self
	add_child(passage)

func _prop(kind: String, info: Dictionary, at: Vector2) -> ReaperProp:
	var p := ReaperProp.new()
	p.kind = kind
	p.info = info
	p.position = at
	world.actors.add_child(p)
	return p

func _walls() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	var sz := size()
	var d := ReaperLayout.data()
	var layout := ReaperLayout.get_layout()
	var rects := [Rect2(X0 - 300, -300, 320, sz.y + 600), Rect2(X0 + sz.x - 20, -300, 320, sz.y + 600),
			Rect2(X0, -300, sz.x, 324), Rect2(X0, sz.y - 14, sz.x, 300)]
	for h in layout["huts"]:
		rects.append(Rect2(X0 + h["x"] - h["w"] / 2.0, h["y"] - h["d"], h["w"], h["d"]))
	var r: Dictionary = d["ruin"]
	rects.append(Rect2(X0 + r["x"] - r["w"] / 2.0, r["y"] - r["d"], r["w"], r["d"]))
	for rc in rects:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rc.size
		cs.shape = shape
		cs.position = rc.get_center()
		body.add_child(cs)
	# the border band (web eBlkM): walls follow its uneven line
	for side in ["t", "b", "l", "r"]:
		var horiz: bool = side == "t" or side == "b"
		var length := sz.x if horiz else sz.y
		var a := 0.0
		while a < length:
			var b := minf(a + 16.0, length)
			var ta := MapEdge.thickness("reaper", side, a)
			var tb := MapEdge.thickness("reaper", side, b)
			var pts: Array
			match side:
				"t": pts = [Vector2(a, -300), Vector2(b, -300), Vector2(b, tb), Vector2(a, ta)]
				"b": pts = [Vector2(a, sz.y - ta), Vector2(b, sz.y - tb), Vector2(b, sz.y + 300), Vector2(a, sz.y + 300)]
				"l": pts = [Vector2(-300, a), Vector2(ta, a), Vector2(tb, b), Vector2(-300, b)]
				_: pts = [Vector2(sz.x - ta, a), Vector2(sz.x + 300, a), Vector2(sz.x + 300, b), Vector2(sz.x - tb, b)]
			var cs := CollisionShape2D.new()
			var shape := ConvexPolygonShape2D.new()
			shape.points = Transform2D(0.0, Vector2(X0, 0)) * PackedVector2Array(pts)
			cs.shape = shape
			body.add_child(cs)
			a = b
	var rounds := []
	for s in [-1.0, 1.0]:
		rounds.append([gate_at + Vector2(s * 105.0, 0), 24.0])
	for f in d["fires"]:
		rounds.append([Vector2(X0 + f[0], f[1]), 18.0])
	for o in layout["trees"]:
		rounds.append([Vector2(X0 + o["x"], o["y"]), 10.0])
	for q in rounds:
		var cs := Shapes.ellipse(q[1], q[1] * TILT, 14)
		cs.position = q[0]
		body.add_child(cs)

## The ghosts around the three hamlets and the seven lost souls (web GH, SOULS).
func _people() -> void:
	var d := ReaperLayout.data()
	var i := 0
	for q in d["ghosts"]:
		var c: Array = d["clusters"][int(q[0])]
		var at := Vector2(X0 + c[0] + q[2], c[1] + q[3])
		for k in 60:
			if walk(at):
				break
			at = Vector2(X0 + c[0] + q[2] + (randf() - 0.5) * 200.0, c[1] + q[3] + (randf() - 0.5) * 140.0)
		var g: CharacterBody2D = GhostFrost.new() if q[1] == "frost" else (GhostFire.new() if q[1] == "fire" else GhostSupport.new())
		g.collision_layer = 4
		g.collision_mask = 1
		var cs := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 9.0
		cs.shape = circle
		g.add_child(cs)
		g.position = at
		world.actors.add_child(g)
	for k in 7:
		var soul := LostSoul.new()
		soul.woman = k % 2 == 1
		world.actors.add_child(soul)
		soul.reset()

## Web ghReset: every arrival finds the land as it was.
func reset() -> void:
	get_tree().call_group("arrows", "queue_free")
	for g in get_tree().get_nodes_in_group("ghosts"):
		g.global_position = g.home
		g.hp = g.max_hp
		g.dead = 0.0
		g.st = "idle" if g.kind == "fire" else "chase"
		g.cd = 1.2
		g.kx = 0.0
		g.ky = 0.0
		g.fl = 0.0
		g.ag = 0.0
		g.foe = null
		g.burst_done = false
		g.buffed = false
		g.status.clear()
		g.mark_rewarded()
		HitFx.forget(g)
	get_tree().call_group("souls", "reset")
	boss.reset()

## Purple motes rising from the black fires.
func _process(dt: float) -> void:
	_motes -= dt
	if _motes > 0.0:
		return
	_motes = 0.2
	for f in fires:
		if ViewUtil.near_view(self, f.global_position, 80.0):
			SpellFx.burst(world.actors, f.global_position, [Color("6a3fb0"), Color("1a1022"), Color("9a6ae0")], 1, 16.0, 28.0)

## Bring a player here (web enterReaper).
func enter(p: Node, delay := 0.2) -> void:
	reset()
	p.global_position = spawn_point()
	p.facing = Vector2.DOWN
	p.face_side = 1.0
	camera(p)
	SpellFx.burst(world.actors, p.global_position, [Color("b07cff"), Color("e3cbff"), Color("7c4fd6")], 18, 90.0, 10.0)
	get_tree().call_group("area_titles", "show_title", "reaper", delay)

func camera(p: Node) -> void:
	var sz := size()
	p.setup_camera(Rect2(X0, 0, sz.x, sz.y), world._zoom())
