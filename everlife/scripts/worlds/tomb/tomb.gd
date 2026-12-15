class_name Tomb
extends Node2D
## Myrel's Tomb, under the Ancient Gate (web enterTomb, leaveTomb, updTomb, tWalk, tombCam). The room stands
## far to the east of the map, like the house.

const TILT := 0.78
const X0 := 95000.0
const W := 1000.0
const H := 820.0
const LADDER := Vector2(X0 + 190.0, 150.0)
const STONE := Vector2(X0 + 500.0, 430.0)
const SHELF := Vector2(X0 + 770.0, 330.0)
const PILLARS := [Vector2(X0 + 250.0, 330.0), Vector2(X0 + 750.0, 560.0), Vector2(X0 + 250.0, 600.0), Vector2(X0 + 760.0, 170.0)]

var world: ForestWorld
var _locked := {}         # player -> just climbed down, don't climb back at once
var _event_t := 0.0
var _event_p: Node = null
var _given := false

static func inside(p: Vector2) -> bool:
	return p.x > X0 - 500.0 and p.x < X0 + 3000.0

func event_time() -> float:
	return _event_t if _event_p != null else 0.0

func event_player() -> Node2D:
	return _event_p

func scroll_taken() -> bool:
	return get_tree().get_nodes_in_group("players").all(func(p): return p.state.bag.books.has("myrel"))

func _ready() -> void:
	add_to_group("tombs")
	var room := TombRoom.new()
	room.at = Vector2(X0, 0)
	add_child(room)
	for at in PILLARS:
		_prop("pillar", at)
	_prop("shelf", SHELF)
	_prop("stone", STONE)
	var fx := TombFx.new()
	fx.tomb = self
	add_child(fx)
	_walls()

func _prop(kind: String, at: Vector2) -> void:
	var p := TombProp.new()
	p.kind = kind
	p.tomb = self
	p.position = at
	world.actors.add_child(p)

## Web tWalk(x, y, 12), as solid bodies.
func _walls() -> void:
	var body := StaticBody2D.new()
	add_child(body)
	for r in [Rect2(X0 - 200, -300, 292, H + 600), Rect2(X0 + W - 92, -300, 292, H + 600), Rect2(X0, -300, W, 450),
			Rect2(X0, H - 65, W, 200), Rect2(STONE.x - 124, STONE.y - 74, 248, 118), Rect2(SHELF.x - 57, SHELF.y - 40, 114, 58),
			Rect2(LADDER.x - 44, 0, 88, LADDER.y + 6)]:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = r.size
		cs.shape = shape
		cs.position = r.get_center()
		body.add_child(cs)
	for at in PILLARS:
		var cs := Shapes.ellipse(38.0, 38.0 * TILT, 20)
		cs.position = at
		body.add_child(cs)

## Web tWalk with no margin (fireballs and arrows).
static func walk(p: Vector2) -> bool:
	if p.x < X0 + 80 or p.x > X0 + W - 80 or p.y < 150 or p.y > H - 60:
		return false
	if absf(p.x - STONE.x) < 118 and p.y > STONE.y - 70 and p.y < STONE.y + 40:
		return false
	if absf(p.x - SHELF.x) < 52 and p.y > SHELF.y - 40 and p.y < SHELF.y + 14:
		return false
	for at in PILLARS:
		if Vector2(p.x - at.x, (p.y - at.y) / TILT).length() < 26.0:
			return false
	return true

func camera(p: Node) -> void:
	var zoom: float = world._zoom()
	var view := get_viewport().get_visible_rect().size / zoom
	var r := Rect2(X0 - 20.0, -120.0, W + 40.0, H + 160.0)
	if r.size.x < view.x:
		r = r.grow_individual((view.x - r.size.x) / 2.0, 0, (view.x - r.size.x) / 2.0, 0)
	if r.size.y < view.y:
		r = r.grow_individual(0, (view.y - r.size.y) / 2.0, 0, (view.y - r.size.y) / 2.0)
	p.setup_camera(r, zoom)

func enter(p: Node) -> void:
	_locked[p] = true
	_move(p, LADDER + Vector2(0, 38), Vector2.DOWN)
	camera(p)
	ItemActions.toast(p, "Myrel’s Tomb")

func _leave(p: Node) -> void:
	var gate: Node = get_tree().get_first_node_in_group("gates")
	gate.lock(p)
	_move(p, gate.at() + Vector2(0, 46), Vector2.DOWN)
	p.get_node("Camera2D").position = Vector2.ZERO
	world.camera_outside(p)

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

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	for p in get_tree().get_nodes_in_group("players"):
		if not p.is_alive() or not inside(p.global_position):
			continue
		var at: Vector2 = p.global_position
		var event: bool = _event_p == p
		if _locked.has(p) and at.y > LADDER.y + 56.0:
			_locked.erase(p)
		if not event and not _locked.has(p) and at.y < LADDER.y + 46.0 and absf(at.x - LADDER.x) < 58.0 and p.facing.y < -0.15:
			_leave(p)
			continue
		if not p.state.bag.books.has("myrel") and Vector2(at.x - SHELF.x, (at.y - (SHELF.y + 30.0)) / TILT).length() < 52.0:
			p.state.bag.books["myrel"] = true
			Snd.play("pick")
			ItemActions.toast(p, "You found an ancient scroll.")
			SaveManager.request(get_tree())
		if not world.story.tomb_done and _event_p == null and Vector2(at.x - STONE.x, (at.y - STONE.y) / TILT).length() < 190.0:
			_event_p = p
			_event_t = 0.0
			_given = false
			p.scripted = true
		_frame_camera(p, at)
	_run_event(dt)

## The view leans towards the sarcophagus as you come near (web tombCam).
func _frame_camera(p: Node, at: Vector2) -> void:
	var d := Vector2(at.x - STONE.x, (at.y - STONE.y) / TILT).length()
	var w := 0.55 if _event_p != null else clampf((520.0 - d) / 500.0, 0.0, 0.4)
	var cam: Camera2D = p.get_node("Camera2D")
	var view := get_viewport().get_visible_rect().size / cam.zoom
	cam.position = (STONE + Vector2(0, -40) - at) * w + Vector2(0, -view.y * 0.06)

## The light inside the tomb wakes and passes into the player.
func _run_event(dt: float) -> void:
	if _event_p == null:
		return
	var p := _event_p
	_event_t += dt
	var t := _event_t
	var sparks := [Color("fff3c4"), Color("ffe08a"), Color("ffffff")]
	if t < 1.8 and randf() < t * 0.8 * dt * 60.0:
		SpellFx.burst(world.actors, STONE + Vector2(randf_range(-70, 70), -10 + randf_range(-24, 24)), sparks, 1, 30.0, 30.0)
	if t >= 3.4 and t < 4.2 and randf() < 0.5:
		SpellFx.burst(world.actors, p.global_position, sparks, 3, 90.0, 40.0)
	if t >= 4.2 and not _given:
		_given = true
		ScreenFx.shake(6.0, 0.12)
		SpellFx.burst(world.actors, p.global_position, sparks, 30, 160.0, 40.0)
		Snd.play("ward", p.global_position)
	if t >= 6.0:
		p.scripted = false
		_event_p = null
		world.story.tomb_done = true
		if not p.state.bag.has("mbone"):
			ItemActions.receive(p, "mbone")
		SaveManager.request(get_tree())
