class_name PushWave
extends Node2D
## The expanding wave of Feid Push (web fwDrawWave).

const TILT := 0.78
const LIFE := 0.42

var aim := 0.0
var R := 170.0
var half := 0.6
var _life := LIFE

static func spawn(parent: Node, at: Vector2, angle: float, radius: float, arc: float) -> void:
	var w := PushWave.new()
	w.aim = angle
	w.R = radius
	w.half = arc
	w.position = at
	w.z_index = 2
	parent.add_child(w)

func _process(dt: float) -> void:
	_life -= dt
	if _life <= 0.0:
		queue_free()
	queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var k := 1.0 - _life / LIFE
	var r := 20.0 + R * k
	_batch.draw_set_transform(Vector2(0, -18), 0, Vector2(1, TILT))
	for i in 3:
		var rr := r - i * 14.0
		if rr <= 1.0:
			continue
		var col := Color(111 / 255.0, 182 / 255.0, 1.0, 0.8) if i % 2 else Color(170 / 255.0, 140 / 255.0, 1.0, 0.85)
		col.a *= maxf(0.0, (1.0 - k) * 0.9)
		_batch.draw_arc(Vector2.ZERO, rr, aim - half, aim + half, 24, col, 10.0 - i * 3.0, true)
