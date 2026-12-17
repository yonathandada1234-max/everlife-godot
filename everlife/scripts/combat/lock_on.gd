class_name LockOn
extends Node2D
## Lock on (web src/lock.js): a small toggle by the attack button. While it is on, a plain attack turns to
## the nearest enemy in reach, and a dashed ring marks that enemy. This node is the ring of one player.

const TILT := 0.78
const PATH := "user://lock.cfg"

var player: Node

static var _on := false
static var _read := false

static func is_on() -> bool:
	if not _read:
		_read = true
		var f := ConfigFile.new()
		if f.load(PATH) == OK:
			_on = f.get_value("lock", "on", false)
	return _on

static func toggle() -> void:
	_on = not is_on()
	var f := ConfigFile.new()
	f.set_value("lock", "on", _on)
	f.save(PATH)
	Snd.play("click")

## The enemy a tap would hit, or null.
static func target(p: Node) -> Node2D:
	var w: String = p.state.bag.weapon_id()
	var best: Node2D = null
	var near := 400.0 if w == "twand" else (430.0 if w in ["bow", "wand"] else 175.0)
	for o in p.get_tree().get_nodes_in_group("enemies"):
		if o.hp <= 0 or o.status.under or ("hostile" in o and not o.hostile):
			continue
		var d := Vector2(o.global_position.x - p.global_position.x, (o.global_position.y - p.global_position.y) / TILT).length()
		if d < near:
			near = d
			best = o
	return best

## Turns the player towards the target (web lockFace).
static func face(p: Node) -> void:
	if not is_on() or p.state.hp <= 0:
		return
	var o := target(p)
	if o == null:
		return
	var v := Vector2(o.global_position.x - p.global_position.x, (o.global_position.y - p.global_position.y) / TILT).normalized()
	if v == Vector2.ZERO:
		return
	p.facing = v
	if absf(v.x) > 0.2:
		p.face_side = 1.0 if v.x > 0.0 else -1.0

var _o: Node2D

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON   # glides with its target

func _physics_process(_dt: float) -> void:
	var was := _o
	_o = target(player) if is_on() and player.state.hp > 0 else null
	visible = _o != null
	if _o:
		global_position = _o.global_position + Vector2(0, -0.5)
		if _o != was:
			reset_physics_interpolation()

func _process(_dt: float) -> void:
	if _o:
		queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	if _o == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var r := (44.0 if _o.is_boss() else 26.0) * (1.0 + 0.06 * sin(t * 6.0))
	_batch.draw_set_transform(Vector2(0, 0.5), 0, Vector2(1, TILT * 0.62))
	var n := maxi(4, int(TAU * r / 14.0))
	for i in n:
		var a := i * TAU / n + t * 30.0 / r
		_batch.draw_arc(Vector2.ZERO, r, a, a + TAU / n * 8.0 / 14.0, 4, Color(232 / 255.0, 178 / 255.0, 58 / 255.0, 0.95), 3.0)
