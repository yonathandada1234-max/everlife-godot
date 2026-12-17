class_name CaveSpells
extends Node2D
## The wizard's warnings on the floor and his lightning (web drawCaveTele, drawBolts).

const TILT := 0.78
const PURPLE := Color(176 / 255.0, 124 / 255.0, 1.0)

var cave: Node
var _ground := Node2D.new()
var _sky := Node2D.new()

func _ready() -> void:
	_ground.z_index = -5
	_sky.z_index = 1500   # under the dark, which opens a hole around every bolt
	for n in [_ground, _sky]:
		add_child(n)
	_ground.draw.connect(_draw_marks)
	_sky.draw.connect(_draw_bolts)

var _was := false

func _process(_dt: float) -> void:
	var on: bool = not (cave.marks.is_empty() and cave.bolts.is_empty())
	if on or _was:
		_ground.queue_redraw()
		_sky.queue_redraw()
	_was = on

func _dashed_ring(r: float, col: Color, width: float, dash: float, gap: float) -> void:
	var n := maxi(4, int(TAU * r / (dash + gap)))
	for i in n:
		var a := i * TAU / n
		_ground.draw_arc(Vector2.ZERO, r, a, a + TAU / n * dash / (dash + gap), 4, col, width)

func _draw_marks() -> void:
	for q in cave.marks:
		var p: float = 1.0 - q["t"] / q["t0"]
		if q["kind"] == "beam":
			var a: Vector2 = q["from"]
			var b: Vector2 = q["to"]
			_ground.draw_set_transform(Vector2.ZERO)
			_ground.draw_line(a, b, Color(PURPLE, 0.18 + p * 0.4), 40.0)
			_ground.draw_circle(a, 20.0, Color(PURPLE, 0.18 + p * 0.4))
			_ground.draw_circle(b, 20.0, Color(PURPLE, 0.18 + p * 0.4))
			_ground.draw_dashed_line(a, b, Color(235 / 255.0, 220 / 255.0, 1.0, 0.8), 2.0, 10.0)
			continue
		var r: float = q["r"]
		_ground.draw_set_transform(q["at"], 0, Vector2(1, TILT))
		var edge := Color(225 / 255.0, 200 / 255.0, 1.0, 0.9)
		if q["kind"] == "bolt":
			_ground.draw_circle(Vector2.ZERO, r, Color(PURPLE, 0.14 + p * 0.25))
			_ground.draw_circle(Vector2.ZERO, maxf(0.1, r * p), Color(225 / 255.0, 200 / 255.0, 1.0, 0.25 + p * 0.35))
			_dashed_ring(r, edge, 2.5, 8.0, 6.0)
		else:
			_ground.draw_circle(Vector2.ZERO, r, Color(PURPLE, 0.12 + p * 0.22))
			_ground.draw_arc(Vector2.ZERO, maxf(0.1, r * p), 0, TAU, 40, edge, 3.0)
			_dashed_ring(r, edge, 3.0, 10.0, 7.0)

func _zig(a: Vector2, b: Vector2, n: int, amp: float) -> PackedVector2Array:
	var pts := PackedVector2Array([a])
	var v := b - a
	var side := Vector2(-v.y, v.x).normalized()
	for i in range(1, n):
		pts.append(a + v * (float(i) / n) + side * ((randf() - 0.5) * amp * 2.0))
	pts.append(b)
	return pts

func _strk(pts: PackedVector2Array, a: float) -> void:
	_sky.draw_polyline(pts, Color(PURPLE, 0.85 * a), 10.0)
	_sky.draw_polyline(pts, Color(Color("efe2ff"), a), 4.0)
	_sky.draw_polyline(pts, Color(1, 1, 1, a), 1.6)

func _draw_bolts() -> void:
	for b in cave.bolts:
		var k: float = b["life"] / b["l0"]
		var a := minf(1.0, k * 1.6)
		_sky.draw_set_transform(Vector2.ZERO)
		if b["kind"] == "bolt":
			var at: Vector2 = b["at"]
			_strk(_zig(at + Vector2((randf() - 0.5) * 30.0, -420), at, 9, 16), a)
			_sky.draw_polyline(_zig(at + Vector2(0, -160), at + Vector2((randf() - 0.5) * 70.0, -60), 4, 10), Color(Color("e3cbff"), a), 2.0)
			_sky.draw_set_transform(at, 0, Vector2(1, TILT))
			_sky.draw_circle(Vector2.ZERO, 30.0 + (1.0 - k) * 30.0, Color(240 / 255.0, 230 / 255.0, 1.0, k * 0.7 * a))
		elif b["kind"] == "beam":
			for i in 2:
				_strk(_zig(b["from"] + Vector2(0, -30), b["to"], 14, 14), a)
		else:
			var at: Vector2 = b["at"]
			var r: float = b["r"] * (1.05 - k * 0.3)
			for i in 10:
				var an := i / 10.0 * TAU + randf() * 0.3
				_strk(_zig(at + Vector2(0, -14), at + Vector2(cos(an) * r, sin(an) * r * TILT), 5, 10), a)
