class_name AttackCharge
extends Node2D
## Holding the attack button (web A, chgF, drawCharge, drawAim): drag to aim, hold to charge,
## let go to attack. Child of one Player; whoever controls that player calls press / drag / release.

const TILT := 0.78
const INK := Color("2e2418")

var on := false
var held := 0.0
var moved := false
var dir := Vector2.RIGHT
var _player: Node   # the Player

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	_player = get_parent()
	z_index = 60

func press() -> void:
	on = true
	held = 0.0
	moved = false
	dir = _player.facing

func drag(from_button: Vector2) -> void:
	if on and from_button.length() > 25.0:
		moved = true
		dir = from_button.normalized()

func charge() -> float:
	return clampf((held - 0.22) / 0.9, 0.0, 1.0) if on else 0.0

func aiming() -> bool:
	return moved or held > 0.22

func release() -> void:
	if not on:
		return
	var c := charge()
	var aim := dir if aiming() else Vector2.ZERO
	on = false
	_player.request_attack(c if c >= 0.2 else 0.0, aim)

func _process(dt: float) -> void:
	if on:
		held += dt
		if not _player.is_alive():
			on = false
	queue_redraw()

func _dashed(points: PackedVector2Array, col: Color, width: float, dash: float, gap: float) -> void:
	var carry := 0.0
	for i in points.size() - 1:
		var a := points[i]
		var step := points[i + 1] - a
		var length := step.length()
		if length <= 0.0:
			continue
		var u := step / length
		var s := -carry
		while s < length:
			var from := maxf(s, 0.0)
			var to := minf(s + dash, length)
			if to > from:
				_batch.draw_line(a + u * from, a + u * to, col, width)
			s += dash + gap
		carry = length - (s - dash - gap)

func _paint() -> void:
	if not on or not aiming():
		return
	var now := float(Time.get_ticks_msec())
	var c := charge()
	var weapon: String = _player.state.bag.weapon_id()
	if c > 0.0:
		var full := c >= 1.0
		var gold := Color("ffd56b")
		_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT * 0.62))
		_batch.draw_arc(Vector2.ZERO, 27.0, 0, TAU, 40, Color(INK, 0.4), 7.0)
		_batch.draw_arc(Vector2.ZERO, 27.0, -PI / 2.0, -PI / 2.0 + c * TAU, 40, gold if full else Color("f3e8c6"), 4.5 + (sin(now / 60.0) * 1.6 if full else 0.0))
		_batch.draw_set_transform(Vector2.ZERO)
		_batch.draw_circle(Vector2(_player.face_side * 10.0, -22), 5.0 + c * 7.0 + (sin(now / 70.0) * 2.0 if full else 0.0), Color(gold if full else Color("fff3d0"), 0.25 + c * 0.45))
	var a := dir.angle()
	if weapon in ["bow", "wand", "twand"]:
		var col := Color(190 / 255.0, 150 / 255.0, 1.0, 0.85) if weapon == "twand" else (Color(240 / 255.0, 138 / 255.0, 53 / 255.0, 0.75) if weapon == "wand" else Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.85))
		_dashed(PackedVector2Array([Vector2(0, -20), Vector2(cos(a) * 380.0, -20.0 + sin(a) * 380.0 * TILT)]), col, 3.0, 10.0, 8.0)
		return
	var fan := PackedVector2Array([Vector2(0, -20)])
	for i in 17:
		var an := a - 1.1 + i / 16.0 * 2.2
		fan.append(Vector2(cos(an) * 78.0, -20.0 + sin(an) * 78.0 * TILT))
	_batch.draw_colored_polygon(fan, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.28))
	fan.append(fan[0])
	_dashed(fan, Color(INK, 0.6), 2.0, 8.0, 6.0)
