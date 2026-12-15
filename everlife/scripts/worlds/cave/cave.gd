class_name Cave
extends Node2D
## The cave behind the boulder (web enterCave, leaveCave, updCave, cWalk): a winding tunnel up to the
## Dark Wizard's chamber. It stands far to the east of the map, like the house and the tomb.

const TILT := 0.78
const X0 := 100000.0            # web CX
const W := 1100.0
const H := 2480.0
const CENTER := Vector2(X0 + 550.0, 560.0)   # the chamber (web CM.cx/cy, CHOME)
const RX := 500.0
const RY := 360.0
const TW := 88.0                # half width of the tunnel
const PTS := [Vector2(X0 + 400, 2420), Vector2(X0 + 420, 2080), Vector2(X0 + 620, 1820), Vector2(X0 + 560, 1500),
	Vector2(X0 + 360, 1270), Vector2(X0 + 470, 1020), Vector2(X0 + 530, 850)]
const CORPSES := [[-215.0, 40.0, 1.0], [225.0, 15.0, -1.0], [20.0, -175.0, 1.0]]   # web CRP, from the centre

var world: ForestWorld
var marks: Array = []       # spells about to land (web MARKS)
var bolts: Array = []       # lightning just after it landed (web BOLTS)
var used := [false, false, false]   # corpses that have already risen
var minions: Array = []
var wizard: DarkWizard

static func inside(p: Vector2) -> bool:
	return p.x > X0 - 500.0 and p.x < 120000.0

static func in_chamber(p: Vector2, m := 0.0) -> bool:
	return Vector2((p.x - CENTER.x) / (RX - m), (p.y - CENTER.y) / (RY - m * TILT)).length_squared() < 1.0

## Web cWalk(): is there floor here, `m` px away from the rock?
static func walk(p: Vector2, m := 0.0) -> bool:
	if in_chamber(p, m):
		return true
	for i in PTS.size() - 1:
		if Geometry2D.get_closest_point_to_segment(p, PTS[i], PTS[i + 1]).distance_to(p) < TW - m:
			return true
	return false

static func corpse_at(i: int) -> Vector2:
	return CENTER + Vector2(CORPSES[i][0], CORPSES[i][1])

## Web TORCH: along the tunnel, alternating sides, then around the chamber. [position, side]
static func torches() -> Array:
	var out := []
	var side := 1.0
	for i in PTS.size() - 2:
		var a: Vector2 = PTS[i]
		var v: Vector2 = PTS[i + 1] - a
		var l := v.length()
		var n := Vector2(-v.y, v.x) / l
		var k := 120.0
		while k < l - 40.0:
			var s := signf(-n.x * side)
			out.append([a + v * (k / l) + n * side * (TW - 8.0), s if s != 0.0 else 1.0])
			side = -side
			k += 250.0
	for a in [-2.75, -2.3, -1.85, -1.35, -0.9, -0.45, 0.05, 0.5, 2.65, 3.1]:
		out.append([CENTER + Vector2(cos(a) * (RX - 16.0), sin(a) * (RY - 12.0)), -1.0 if cos(a) > 0.0 else 1.0])
	return out

func _ready() -> void:
	add_to_group("caves")
	var floor_art := CaveFloor.new()
	floor_art.z_index = -30
	add_child(floor_art)
	for q in torches():
		var t := CaveProp.new()
		t.side = q[1]
		t.position = q[0]
		world.actors.add_child(t)
	for i in CORPSES.size():
		var c := CaveProp.new()
		c.corpse = i
		c.cave = self
		c.side = CORPSES[i][2]
		c.position = corpse_at(i)
		world.actors.add_child(c)
	_walls()
	wizard = DarkWizard.new()
	wizard.cave = self
	wizard.story = world.story
	wizard.position = CENTER + Vector2(60, -160)
	world.actors.add_child(wizard)
	var spells := CaveSpells.new()
	spells.cave = self
	add_child(spells)
	var fx := CaveFx.new()
	fx.cave = self
	add_child(fx)

## The rock: the outline of the tunnel and the chamber, 12 px in from the floor's edge (web margin).
func _walls() -> void:
	var polys: Array[PackedVector2Array] = []
	var oval := PackedVector2Array()
	for i in 72:
		var a := i / 72.0 * TAU
		oval.append(CENTER + Vector2(cos(a) * (RX - 12.0), sin(a) * (RY - 12.0 * TILT)))
	polys.append(oval)
	for i in PTS.size() - 1:
		var seg := PackedVector2Array()
		var an: float = (PTS[i + 1] - PTS[i]).angle()
		for k in 9:
			seg.append(PTS[i] + Vector2.from_angle(an + PI / 2.0 + k / 8.0 * PI) * (TW - 12.0))
		for k in 9:
			seg.append(PTS[i + 1] + Vector2.from_angle(an - PI / 2.0 + k / 8.0 * PI) * (TW - 12.0))
		polys.append(seg)
	var shape := polys[0]
	var rest := polys.slice(1)
	var holes := []
	rest.reverse()   # from the chamber down, so each piece touches what is already joined
	for part in rest:
		for r in Geometry2D.merge_polygons(shape, part):
			if Geometry2D.is_polygon_clockwise(r):
				holes.append(r)
			else:
				shape = r
	var lines := PackedVector2Array()
	for poly in [shape] + holes:
		for i in poly.size():
			lines.append(poly[i])
			lines.append(poly[(i + 1) % poly.size()])
	var segments := ConcavePolygonShape2D.new()
	segments.segments = lines
	var cs := CollisionShape2D.new()
	cs.shape = segments
	var body := StaticBody2D.new()
	body.add_child(cs)
	add_child(body)

## Living players who are in the cave.
func players() -> Array:
	return get_tree().get_nodes_in_group("players").filter(func(p): return p.is_alive() and inside(p.global_position))

func enter(p: Node) -> void:
	if players().is_empty():
		reset()
	_move(p, PTS[0] + Vector2(0, -90), Vector2.UP)
	camera(p)

func leave(p: Node) -> void:
	_move(p, world.cv + Vector2(0, 78), Vector2.DOWN)
	p.get_node("Camera2D").position = Vector2.ZERO
	world.camera_outside(p)
	if players().is_empty():
		reset()

func camera(p: Node) -> void:
	var zoom: float = world._zoom()
	var view := get_viewport().get_visible_rect().size / zoom
	var r := Rect2(X0 - 80.0, -60.0, W + 160.0, H + 80.0)
	if r.size.x < view.x:
		r = r.grow_individual((view.x - r.size.x) / 2.0, 0, (view.x - r.size.x) / 2.0, 0)
	p.setup_camera(r, zoom)

func _move(p: Node, to: Vector2, facing: Vector2) -> void:
	p.global_position = to
	p.facing = facing
	p.dash = 0.0
	p.atk = 0.0
	for a in get_tree().get_nodes_in_group("arrows") + get_tree().get_nodes_in_group("projectiles"):
		a.queue_free()
	p.get_node("Camera2D").reset_smoothing.call_deferred()
	SaveManager.request(get_tree())
	for h in get_tree().get_nodes_in_group("hud"):
		if h.player == p:
			h.fade()

## Web caveReset(): no minions, no spells, the wizard whole again (unless he is dead).
func reset() -> void:
	marks.clear()
	bolts.clear()
	used = [false, false, false]
	for m in minions:
		if is_instance_valid(m):
			m.remove()
	minions.clear()
	wizard.reset()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	for p in get_tree().get_nodes_in_group("players"):
		if not p.is_alive():
			continue
		if not inside(p.global_position):
			_check_entrance(p)
			continue
		if p.global_position.y > PTS[0].y - 22.0:
			leave(p)
			continue
		_frame_camera(p)
	if players().is_empty():
		return
	for i in range(marks.size() - 1, -1, -1):
		var q: Dictionary = marks[i]
		q["t"] -= dt
		if q["t"] <= 0.0:
			marks.remove_at(i)
			if wizard.hp > 0:
				_strike(q)
	for i in range(bolts.size() - 1, -1, -1):
		bolts[i]["life"] -= dt
		if bolts[i]["life"] <= 0.0:
			bolts.remove_at(i)

## Web checkCaveEnter(): walking into the mouth, once the boulder is out of the way.
func _check_entrance(p: Node) -> void:
	if House.inside(p.global_position):
		return
	var mouth: Vector2 = world.cv + Vector2(0, 20)
	if Vector2(p.global_position.x - mouth.x, (p.global_position.y - mouth.y) / TILT).length() > 30.0:
		return
	for q in world.stones:
		if q.big and Vector2(q.position.x - mouth.x, (q.position.y - mouth.y) / TILT).length() < q.r + 30.0:
			return
	enter(p)

## Web camera in the cave: looks ahead up the tunnel, and towards the wizard when he wakes.
func _frame_camera(p: Node) -> void:
	var at: Vector2 = p.global_position
	var cam: Camera2D = p.get_node("Camera2D")
	var vh := get_viewport().get_visible_rect().size.y / cam.zoom.y
	var f := Vector2(at.x, at.y - vh * 0.05 - 10.0)
	var w := wizard.global_position
	if wizard.hp > 0 and wizard.st == "laugh":
		f = Vector2(at.x * 0.3 + w.x * 0.7, maxf(w.y - 40.0, at.y - vh * 0.5 - 30.0))
	elif wizard.hp > 0 and wizard.st == "fight":
		f = Vector2(at.x * 0.65 + w.x * 0.35,
				maxf(minf(at.y * 0.55 + (w.y - 60.0) * 0.45, at.y - vh * 0.12), at.y + 50.0 - vh * 0.5))
	cam.position = f - at

## A random spot in the chamber away from the players (web cRand).
func random_spot(m: float) -> Vector2:
	for k in 40:
		var a := randf() * TAU
		var r := sqrt(randf())
		var at := CENTER + Vector2(cos(a) * RX * r, sin(a) * RY * r)
		if in_chamber(at, m) and players().all(func(p): return Vector2(at.x - p.global_position.x, (at.y - p.global_position.y) / TILT).length() > 220.0):
			return at
	return CENTER

## The dead in the chamber get up (web raiseMinions): two at most.
func raise_minions() -> void:
	var alive := minions.filter(func(m): return is_instance_valid(m) and m.hp > 0).size()
	for i in 2 - alive:
		var c := 0 if not used[0] else (1 if not used[1] else (2 if not used[2] else -1))
		var at := corpse_at(c) if c >= 0 else random_spot(60.0)
		if c >= 0:
			used[c] = true
		for j in range(minions.size() - 1, -1, -1):
			if not is_instance_valid(minions[j]):
				minions.remove_at(j)
			elif minions[j].hp <= 0 and minions[j].gone > 8.0:
				minions[j].remove()
				minions.remove_at(j)
		var m := BoneMinion.new()
		m.story = world.story
		m.position = at
		m.fs = 1.0
		world.actors.add_child(m)
		minions.append(m)
		purple(at, 26, 10.0)
		ScreenFx.shake(6.0)

## Purple sparks (web purple()).
func purple(at: Vector2, n: int, z := 20.0) -> void:
	SpellFx.burst(world.actors, at, [Color("b07cff"), Color("e3cbff"), Color("7c4fd6")], n, 120.0, z + 15.0)

# ---- the wizard's spells landing (web zap) ----
func _strike(q: Dictionary) -> void:
	var kind: String = q["kind"]
	for w in get_tree().get_nodes_in_group("puddles"):
		if kind == "beam":
			if Geometry2D.get_closest_point_to_segment(w.position, q["from"], q["to"]).distance_to(w.position) < w.radius:
				w.zap()
		elif Vector2(w.position.x - q["at"].x, (w.position.y - q["at"].y) / TILT).length() < w.radius + q["r"]:
			w.zap()
	if kind == "beam":
		var from: Vector2 = q["from"]
		var to: Vector2 = q["to"]
		Snd.play("thunder", (from + to) / 2.0, true)
		ScreenFx.shake(6.0)
		bolts.append({"kind": "beam", "from": from, "to": to, "at": (from + to) / 2.0, "life": 0.28, "l0": 0.28})
		var u := (to - from).normalized()
		for p in players():
			if Geometry2D.get_closest_point_to_segment(p.global_position, from, to).distance_to(p.global_position) < 26.0:
				p.take_damage(Vector2(u.x, u.y / TILT), 34.0, 2.8)
		Allies.hurt_area(get_tree(), from, func(a): return Geometry2D.get_closest_point_to_segment(a, from, to).distance_to(a) < 26.0, 2.2)
		return
	var at: Vector2 = q["at"]
	var r: float = q["r"]
	var nova := kind == "nova"
	Snd.play("boom" if nova else "thunder", at, true)
	ScreenFx.shake(7.0 if nova else 6.0)
	bolts.append({"kind": kind, "at": at, "r": r, "life": 0.4 if nova else 0.32, "l0": 0.4 if nova else 0.32})
	if not nova:
		SpellFx.burst(world.actors, at, SpellFx.DIRT, 14)
	for p in players():
		var v := Vector2(p.global_position.x - at.x, (p.global_position.y - at.y) / TILT)
		if v.length() < r:
			p.take_damage(v.normalized(), 44.0 if nova else 30.0, 2.4 if nova else 3.2)
	Allies.hurt_area(get_tree(), at, func(a): return Vector2(a.x - at.x, (a.y - at.y) / TILT).length() < r, 2.0 if nova else 2.4)
