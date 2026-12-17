class_name Frostmore
extends Node2D
## Frostmore, the snowland (web MAP 'frost': fWalk, travel). Reached from the world map once a player
## carries the Old Compass. Stands east of the first world.

const TILT := 0.78

var world: ForestWorld

static func x0() -> float:
	return FrostLayout.data()["x0"]

static func size() -> Vector2:
	return Vector2(FrostLayout.data()["w"], FrostLayout.data()["h"])

static func inside(p: Vector2) -> bool:
	return p.x > x0() - 1000.0 and p.x < x0() + size().x + 1000.0

static func place(key: String) -> Vector2:
	var q: Array = FrostLayout.data()[key]
	return Vector2(x0() + q[0], q[1])

static func arrival() -> Vector2:
	return place("arrival") + Vector2(160, 0)

## Web fWalk (the fixed parts: borders, mountains and pines).
static func walk(p: Vector2, fly := false) -> bool:
	var sz := size()
	var x := p.x - x0()
	if x < 16.0 or x > sz.x - 16.0 or p.y < 16.0 or p.y > sz.y - 12.0:
		return false
	if not fly and (p.y < FrostLayout.edge_side("t", x) or p.y > sz.y - FrostLayout.edge_side("b", x) or x < FrostLayout.edge_side("l", p.y)):
		return false
	if x > FrostLayout.mountain_x(p.y) + (30.0 if fly else -10.0):
		return false
	for o in FrostLayout.get_layout()["pines"] + [FrostLayout.granny_tree()]:
		if absf(o["x"] - x) < 34.0 and Vector2(x - o["x"], (p.y - o["y"]) / TILT).length() < o["cr"] + (2.0 if fly else 6.0):
			return false
	return true

func _ready() -> void:
	add_to_group("frostmores")
	var ground := FrostFloor.new()
	ground.position = Vector2(x0(), 0)
	add_child(ground)
	var snow := Snowfall.new()
	snow.wind = world.wind
	add_child(snow)
	_pines()
	_edge()
	_walls()
	_people()

## The hooded stranger, the giant, the horned ones at their fire, and the animals of the snow.
func _people() -> void:
	var stranger := Stranger.new()
	stranger.world = world
	world.actors.add_child(stranger)
	var giant := Giant.new()
	giant.world = world
	add_child(giant)
	var watch := WarlordWatch.new()
	watch.world = world
	watch.giant = giant
	add_child(watch)
	watch.reset.call_deferred()
	var merchant := Merchant.new()
	merchant.world = world
	world.actors.add_child(merchant)
	var marks := FrostMarks.new()
	add_child(marks)
	for q in FrostLayout.data()["yetis"]:
		var at := Vector2(x0() + q[0], q[1])
		for k in 40:
			if walk(at):
				break
			at = Vector2(x0() + q[0] + randf_range(-150, 150), q[1] + randf_range(-100, 100))
		var y := Yeti.new()
		y.position = at
		world.actors.add_child(y)
	var granny := Granny.new()
	granny.world = world
	world.actors.add_child(granny)
	var stone := LifeStone.new()
	stone.world = world
	world.actors.add_child(stone)
	var tribe := HornedTribe.new()
	tribe.world = world
	add_child(tribe)
	var d := FrostLayout.data()
	for q in d["animals"]:
		var at := Vector2(x0() + q[1], q[2])
		for k in 60:
			if walk(at):
				break
			at = Vector2(x0() + q[1] + randf_range(-180, 180), q[2] + randf_range(-120, 120))
		var a := FrostAnimal.new()
		a.kind = q[0]
		a.position = at
		world.actors.add_child(a)

func _pines() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 9   # like the forest: blocks bodies and arrows
	add_child(body)
	for o in FrostLayout.get_layout()["pines"] + [FrostLayout.granny_tree()]:
		var f := FrostPine.new()
		f.kind = "pine"
		f.data = o
		f.story = world.story
		f.position = Vector2(x0() + o["x"], o["y"])
		world.actors.add_child(f)
		world.add_tree(f)
		var r: float = o["cr"] + 6.0
		var cs := Shapes.ellipse(r, r * TILT, 20)
		cs.position = f.position
		body.add_child(cs)
		f.collider = cs

## The border band: darker ground, then the pines and rocks standing on it (walls are in _walls).
func _edge() -> void:
	var sz := size()
	var ground := MeshBrush.new()
	var fill := Color(176 / 255.0, 192 / 255.0, 204 / 255.0, .9)
	var rim := Color(120 / 255.0, 140 / 255.0, 158 / 255.0, .5)
	for side in ["t", "b", "l"]:
		var length := sz.y if side == "l" else sz.x
		var line := PackedVector2Array()
		var far := PackedVector2Array()
		var a := 0.0
		while true:
			var at := minf(a, length)
			var th := FrostLayout.edge_side(side, at)
			match side:
				"t":
					line.append(Vector2(at, th))
					far.append(Vector2(at, -400))
				"b":
					line.append(Vector2(at, sz.y - th))
					far.append(Vector2(at, sz.y + 400))
				"l":
					line.append(Vector2(th, at))
					far.append(Vector2(-600, at))
			if a >= length:
				break
			a += 18.0
		for i in line.size() - 1:
			ground.tri(far[i], line[i], line[i + 1], fill, fill, fill)
			ground.tri(far[i], line[i + 1], far[i + 1], fill, fill, fill)
		ground.line(line, rim, 10.0)
	var band := MeshBrush.sheet(ground.mesh())
	band.position = Vector2(x0(), 0)
	band.z_index = -7
	add_child(band)
	var variants := {}
	for it in FrostLayout.get_layout()["edge"]:
		var node: Node2D
		if it["pine"]:
			if not variants.has(it["v"]):
				var b := MeshBrush.new()
				FrostArt.pine_shadow(b, 1.0)
				FrostArt.pine(b, it["L"], it["ph"])
				variants[it["v"]] = b.mesh()
			node = MeshBrush.sheet(variants[it["v"]])
			node.scale = Vector2(it["sz"], it["sz"])
			node.rotation = sin(it["ph"]) * .012
		else:
			var b := MeshBrush.new()
			FrostArt.rock(b, it["pts"])
			node = MeshBrush.sheet(b.mesh())
		node.position = Vector2(x0() + it["x"], it["y"])
		world.actors.add_child(node)

func _walls() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	var sz := size()
	var X := x0()
	var quad := func(pts: Array) -> void:
		var cs := CollisionShape2D.new()
		var shape := ConvexPolygonShape2D.new()
		shape.points = PackedVector2Array(pts)
		cs.shape = shape
		body.add_child(cs)
	var a := 0.0
	while a < sz.x:
		var b := minf(a + 16.0, sz.x)
		quad.call([Vector2(X + a, -300), Vector2(X + b, -300), Vector2(X + b, maxf(16.0, FrostLayout.edge_side("t", b))), Vector2(X + a, maxf(16.0, FrostLayout.edge_side("t", a)))])
		quad.call([Vector2(X + a, sz.y - maxf(12.0, FrostLayout.edge_side("b", a))), Vector2(X + b, sz.y - maxf(12.0, FrostLayout.edge_side("b", b))), Vector2(X + b, sz.y + 300), Vector2(X + a, sz.y + 300)])
		a = b
	a = 0.0
	while a < sz.y:
		var b := minf(a + 16.0, sz.y)
		quad.call([Vector2(X - 300, a), Vector2(X + maxf(16.0, FrostLayout.edge_side("l", a)), a), Vector2(X + maxf(16.0, FrostLayout.edge_side("l", b)), b), Vector2(X - 300, b)])
		quad.call([Vector2(X + FrostLayout.mountain_x(a) - 10.0, a), Vector2(X + sz.x + 300, a), Vector2(X + sz.x + 300, b), Vector2(X + FrostLayout.mountain_x(b) - 10.0, b)])
		a = b

func camera(p: Node) -> void:
	var sz := size()
	p.setup_camera(Rect2(x0(), 0, sz.x, sz.y), world._zoom())

## Web travel(): from the world map, to Frostmore and back to the spot the player left.
func travel(p: Node, to: String) -> void:
	if to == "frost":
		p.state.back_at = [p.global_position.x, p.global_position.y]
		p.global_position = arrival()
		p.facing = Vector2.RIGHT
		p.face_side = 1.0
		camera(p)
	else:
		var back: Array = p.state.back_at
		var q: Array = FrostLayout.data()["forest_back"]
		p.global_position = Vector2(back[0], back[1]) if back.size() == 2 else Vector2(q[0], q[1])
		p.facing = Vector2.DOWN
		world.camera_for(p)
	p.dash = 0.0
	p.atk = 0.0
	get_tree().call_group("arrows", "queue_free")
	get_tree().call_group("passages", "fade_in", p, 1.2)
	get_tree().call_group("area_titles", "show_title", to, 0.0)
	SaveManager.request(get_tree())
