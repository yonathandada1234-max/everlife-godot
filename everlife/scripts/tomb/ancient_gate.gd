class_name AncientGate
extends Node2D
## The Ancient Gate in the south of the forest (web GATE, gateHit, updGate, gateDlg, gateQuench).
## A magical fire guards it; water puts the fire out; then the door can be opened and entered.

const TILT := 0.78

var world: ForestWorld
var story: StoryState
var prio := 0
var button_kind := "talk"
var steam := 0.0
var _opening := 0.0
var _locked := {}     # player -> true until they step away (web GATE.cd)
var _warned := 0.0
var _fire_shape: CollisionShape2D

## Web: the trees around the gate are cleared away.
static func clears(at: Vector2, gate_at: Vector2) -> bool:
	return absf(at.x - gate_at.x) < 240.0 and at.y > gate_at.y - 260.0 and at.y < gate_at.y + 230.0

func _ready() -> void:
	add_to_group("gates")
	add_to_group("interactables")
	var body := StaticBody2D.new()
	var block := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(248, 136)
	block.shape = rect
	block.position = Vector2(0, -60 + 60)   # the node sorts 60 px above the gate
	body.add_child(block)
	_fire_shape = CollisionShape2D.new()
	var ring := PackedVector2Array()
	var from := asin(-20.0 / (104.0 * TILT))
	for i in 17:
		var a := lerpf(from, PI - from, i / 16.0)
		ring.append(Vector2(cos(a) * 104.0, sin(a) * 104.0 * TILT + 60.0))
	var poly := ConvexPolygonShape2D.new()
	poly.points = ring
	_fire_shape.shape = poly
	body.add_child(_fire_shape)
	add_child(body)
	var fire := GateFire.new()
	fire.gate = self
	fire.position = Vector2(0, 120)
	world.actors.add_child.call_deferred(fire)
	fire.set_deferred("position", at() + Vector2(0, 60))

## The gate's own point on the map (web GATE.x, GATE.y). This node sits 60 px higher so things sort right.
func at() -> Vector2:
	return position + Vector2(0, 60)

func _dist(p: Vector2) -> float:
	return Vector2(p.x - at().x, (p.y - at().y) / TILT).length()

func interact_dist(p: Node) -> float:
	return _dist(p.global_position)

func can_interact(p: Node) -> bool:
	var v: Vector2 = p.global_position - at()
	return not story.gate_fire and not story.gate_open and _opening == 0.0 and absf(v.x) < 70.0 and v.y > 0.0 and v.y < 90.0

func button_anchor() -> Vector2:
	return at() + Vector2(0, -70)

func interact(_p: Node) -> void:
	var d: DialogBox = get_tree().get_first_node_in_group("dialog")
	d.show_dialog("Ancient Gate", "A heavy stone door. The air seeping from its cracks is cold and very old.",
		[["Open it.", _open], ["Leave it.", d.close]])

func _open() -> void:
	get_tree().get_first_node_in_group("dialog").close()
	_opening = 0.001
	Snd.play("rock", at(), true)
	ScreenFx.shake(6.0)

## Water was poured nearby (web gateQuench, from a puddle).
func on_water(where: Vector2, r: float) -> void:
	if story.gate_fire and Vector2(at().x - where.x, (at().y + 30.0 - where.y) / TILT).length() < r + 150.0:
		quench()

func quench() -> void:
	if not story.gate_fire:
		return
	story.gate_fire = false
	steam = 6.0
	Snd.play("shatter", at())
	Snd.play("fimp", at(), true)
	ScreenFx.shake(8.0, 0.08)
	for k in range(0, 26, 2):
		var a := k / 26.0 * PI
		SpellFx.burst(world.actors, at() + Vector2(cos(a) * 110.0, sin(a) * 110.0 * TILT), [Color("e8f8fb"), Color("bfe9f6"), Color("d9a8ff")], 4, 80.0, 16.0)
	for p in get_tree().get_nodes_in_group("players"):
		ItemActions.toast(p, "The magical fire dies out.")
	SaveManager.request(get_tree())

## Just climbed out: walk away before the doorway takes you again (web GATE.cd).
func lock(p: Node) -> void:
	_locked[p] = true

func slide() -> float:
	return 1.0 if story.gate_open else (minf(1.0, _opening / 1.6) if _opening > 0.0 else 0.0)

func _physics_process(dt: float) -> void:
	steam -= dt
	_warned -= dt
	_fire_shape.disabled = not story.gate_fire
	if _opening > 0.0 and not story.gate_open:
		_opening += dt
		if randf() < 0.5:
			SpellFx.burst(world.actors, at() + Vector2(randf_range(-30, 30), 4), [Color("b7ab95")], 2, 40.0, 6.0)
		if _opening >= 1.6:
			story.gate_open = true
			_opening = 0.0
			SaveManager.request(get_tree())
	for p in get_tree().get_nodes_in_group("players"):
		if not p.is_alive():
			continue
		var v: Vector2 = p.global_position - at()
		var d := _dist(p.global_position)
		if story.gate_fire:
			if d < 190.0 and v.y > 0.0 and _warned <= 0.0:
				ItemActions.toast(p, "The flames are too fierce to pass.")
				_warned = 12.0
			if d < 150.0 and v.y > -30.0 and p.inv <= 0.0 and p.dash <= 0.0:
				p.take_damage(Vector2(v.x, v.y / TILT).normalized(), 46.0, 0.9)
				Snd.play("fimp", p.global_position)
				ScreenFx.shake(4.0)
				SpellFx.burst(world.actors, p.global_position, [Color("d9a8ff"), Color("f2d4ff"), Color("9a52f0")], 10, 110.0, 30.0)
		if _locked.has(p):
			if d > 110.0:
				_locked.erase(p)
		elif story.gate_open and absf(v.x) < 30.0 and v.y < 16.0 and v.y > -6.0:
			_locked[p] = true
			get_tree().call_group("tombs", "enter", p)

var _drawn := Vector2(-1, -1)   # (open, slide) last painted: the stone door only changes while it opens

func _process(_dt: float) -> void:
	var now := Vector2(1.0 if story.gate_open else 0.0, slide())
	if now != _drawn:
		_drawn = now
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.draw_set_transform(Vector2(0, 60))
	GateArt.draw(_batch, story.gate_open, slide())
	_batch.flush()
	_batch = self
