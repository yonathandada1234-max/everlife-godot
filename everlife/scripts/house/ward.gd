class_name Ward
extends Node2D
## The magic shield that flashes over the cabin when it is attacked (web cabWard, drawWard).

const TILT := 0.78
const RX := 158.0
const RY := 250.0

var door_at := Vector2.ZERO
var _t := 9.0        # seconds since the last blow
var _sound := 9.0
var _at := Vector2.ZERO
var _seed := 0

func _ready() -> void:
	add_to_group("wards")
	position = door_at + Vector2(0, 2)
	z_index = 50

## Web inHS(x, y, r): is this point inside the cabin?
func covers(p: Vector2, r: float) -> bool:
	var grow := r - 12.0
	return Rect2(door_at.x - 102, door_at.y - 74, 204, 90).grow(grow).has_point(p)

func hit(at: Vector2) -> void:
	_t = 0.0
	_at = at
	_seed = (_seed + 1) % 7
	if _sound > 0.26:
		_sound = 0.0
		Snd.play("ward", at)

func _process(dt: float) -> void:
	_sound += dt
	if _t < 1.3:
		_t += dt
		queue_redraw()

func _ellipse(rx: float, ry: float, from: float, to: float, at := Vector2.ZERO) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 33:
		var a := lerpf(from, to, i / 32.0)
		p.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return p

func _draw() -> void:
	if _t >= 1.2:
		return
	var a := 1.0 - _t / 1.2
	var e := a * a * (3.0 - 2.0 * a)
	var edge := _ellipse(RX, RY, PI, TAU)
	edge.append_array(_ellipse(RX, RX * TILT, 0.0, PI))
	var mid := Color(120 / 255.0, 170 / 255.0, 1.0, 0.12 * e)
	var rim := Color(150 / 255.0, 130 / 255.0, 1.0, 0.45 * e)
	for i in edge.size() - 1:
		draw_primitive(PackedVector2Array([Vector2(0, -110), edge[i], edge[i + 1]]), PackedColorArray([mid, rim, rim]), PackedVector2Array())
	edge.append(edge[0])
	draw_polyline(edge, Color(214 / 255.0, 236 / 255.0, 1.0, 0.85 * e), 3.0)
	var thin := Color(220 / 255.0, 230 / 255.0, 1.0, 0.35 * e)
	for m in [0.38, 0.72]:
		draw_polyline(_ellipse(RX * m, RY, PI, TAU), thin, 1.4)
	for h in [55.0, 115.0, 180.0]:
		var k := sqrt(maxf(0.0, 1.0 - (h / RY) * (h / RY)))
		draw_polyline(_ellipse(RX * k, RX * k * TILT, 0.0, TAU, Vector2(0, -h)), thin, 1.4)
	var now := Time.get_ticks_msec() / 1000.0
	for i in 14:
		var u := (((i * 53 + _seed * 17) % 100) / 100.0 * 2.0 - 1.0) * 0.9
		var at := Vector2(u * RX, -sqrt(maxf(0.0, 1.0 - u * u)) * RY * (0.25 + ((i * 29) % 70) / 100.0))
		var col := Color(Color("f4f0ff"), maxf(0.0, e * (0.45 + 0.55 * sin(now * 9.0 + i * 2.0))))
		draw_line(at + Vector2(-4, 0), at + Vector2(4, 0), col, 1.6)
		draw_line(at + Vector2(0, -4), at + Vector2(0, 4), col, 1.6)
	var spot := _at - position - Vector2(0, 30)   # rings spreading from where it was struck
	var rr := 16.0 + (1.0 - a) * 84.0
	draw_circle(spot, 36.0, Color(240 / 255.0, 248 / 255.0, 1.0, 0.3 * a))
	draw_set_transform(spot, 0, Vector2(1, 0.7))
	draw_arc(Vector2.ZERO, rr, 0, TAU, 40, Color(235 / 255.0, 245 / 255.0, 1.0, 0.9 * a), 3.0)
	draw_arc(Vector2.ZERO, rr * 0.62, 0, TAU, 32, Color(190 / 255.0, 170 / 255.0, 1.0, 0.6 * a), 1.8)
