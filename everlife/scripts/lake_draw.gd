class_name LakeDraw
extends Node2D
## Port of drawLake(): sand ring, water, 4 koi swimming in circles, ripples, lily pads, a fish that jumps every 7 s,
## and swaying reeds. (The mermaid that rises when you punch the lake is not ported yet.)

const INK := Color("2e2418")
const TILT := 0.78
var lr := 150.0
var world: Node

func _process(_dt: float) -> void:
	if not Mobile.rest() and ViewUtil.near_view(self, global_position, lr + 60.0):
		queue_redraw()

func _blob(r: float, wob: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 41:
		var a := i / 40.0 * 6.283
		var rr := r + sin(a * 3 + .7) * wob + sin(a * 5 + 2) * wob * .5
		p.append(Vector2(cos(a) * rr, sin(a) * rr * TILT))
	return p

func _ell(c: Vector2, rx: float, ry: float, rot: float = 0.0, n: int = 14) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / float(n)
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p

func _fish(col: Color, _dark_eye: bool, _a: float, with_ink: bool) -> void:
	var body := _ell(Vector2.ZERO, 9.0, 4.0)
	_batch.draw_colored_polygon(body, col)
	var tail := PackedVector2Array([Vector2(-8, 0), Vector2(-14, -4), Vector2(-14, 4)])
	_batch.draw_colored_polygon(tail, col)
	if with_ink:
		var bl := body.duplicate()
		bl.append(body[0])
		_batch.draw_polyline(bl, INK, 1.6)
		var tl := tail.duplicate()
		tl.append(tail[0])
		_batch.draw_polyline(tl, INK, 1.6)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	var ws: float = world.ws if world else 0.12
	_batch.draw_colored_polygon(_blob(lr + 18, 6), Color("b8a06a"))
	_batch.draw_colored_polygon(_blob(lr, 6), Color("5f9fa0"))
	var edge := _blob(lr, 6)
	_batch.draw_polyline(edge, INK, 2.6)
	_batch.draw_colored_polygon(_blob(lr - 24, 5), Color("6fb0ad"))
	# 4 koi swimming (drawn in the squashed ground plane: scale(1, TILT))
	for i in 4:
		var ph := ts * (.35 + i * .07) + i * 1.6
		var rr := 48.0 + i * 22.0
		var f := Vector2(cos(ph) * rr, sin(ph) * rr * TILT)
		var dir := ph + PI / 2.0
		_batch.draw_set_transform(f, 0, Vector2.ONE)
		_batch.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, TILT), f) * Transform2D(dir, Vector2.ZERO))
		var col := Color(Color("f08a35") if i % 2 == 1 else Color("f3e8c6"), 0.55)
		_fish(col, false, dir, false)
		if i % 2 == 1:
			_batch.draw_circle(Vector2(3, 0), 1.8, Color("f3e8c6"))
		_batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# ripples
	for i in 3:
		var p := fposmod(ts * 0.5 + i / 3.0, 1.0)
		var c := Vector2([-60.0, 40.0, 10.0][i], [20.0, -40.0, 50.0][i]) * Vector2(1, TILT)
		var pts := _ell(c, 4.0 + p * 18.0, (4.0 + p * 18.0) * TILT, 0.0, 20)
		pts.append(pts[0])
		_batch.draw_polyline(pts, Color(230 / 255.0, 245 / 255.0, 238 / 255.0, 0.7 * (1.0 - p)), 1.6)
	# lily pads
	for l in [[.4, 95, 13, 1], [1.3, 70, 10, 0], [2.2, 105, 12, 0], [3.1, 60, 11, 1], [4.0, 100, 14, 0], [4.9, 85, 10, 0], [5.6, 110, 12, 1]]:
		var a: float = l[0]
		var c := Vector2(cos(a) * l[1], (sin(a) * l[1] + sin(ts + a) * 1.2) * TILT)
		var sz: float = l[2]
		var pts := PackedVector2Array([c])
		for i in 31:
			var an := a + .35 + 5.6 * i / 30.0
			pts.append(c + Vector2(cos(an), sin(an) * TILT) * sz)
		_batch.draw_colored_polygon(pts, Color("6f9a4a"))
		_batch.draw_polyline(pts, INK, 1.8)
		if l[3] == 1:
			for k in 5:
				var pa := k / 5.0 * 6.283
				_batch.draw_circle(c + Vector2(cos(pa), sin(pa) * TILT) * 3, 2.6, Color("f2b5c4"))
			_batch.draw_circle(c, 1.8, Color("f6d35c"))
	# fish that jumps every 7 s
	var jt := fposmod(ts, 7.0)
	if jt < 0.9:
		var p2 := jt / 0.9
		var ja := floorf(ts / 7.0) * 2.3
		var jx := cos(ja) * 60.0
		var jy := sin(ja) * 60.0 * TILT
		var h := sin(p2 * PI) * 26.0
		_batch.draw_set_transform(Vector2(jx + (p2 - .5) * 40.0, jy - h), (p2 - .5) * 2.2, Vector2.ONE)
		_fish(Color("f08a35"), true, 0.0, true)
		_batch.draw_circle(Vector2(5, -1), 1.0, INK)
		_batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if p2 > .75:
			var rp := _ell(Vector2(jx + 20.0, jy), 6.0 + (p2 - .75) * 60.0, (6.0 + (p2 - .75) * 60.0) * TILT, 0.0, 20)
			rp.append(rp[0])
			_batch.draw_polyline(rp, Color(Color("f3e8c6"), clampf((1.0 - p2) * 4.0, 0.0, 1.0)), 2.0)
	# reeds
	for i in 9:
		var a := 1.9 + i * .13 + (2.6 if i > 4 else 0.0)
		var rr := lr + 4.0
		var base := Vector2(cos(a) * rr, sin(a) * rr * TILT)
		var sw := sin(ts * 1.5 + i) * 1.5 * (1.0 + ws * 2.0)
		var top := base + Vector2(sw, -22.0 - (i % 3) * 4.0)
		_batch.draw_line(base, top, INK, 3.0)
		_batch.draw_line(base, top, Color("6f8c45"), 1.4)
		var cap := _ell(top, 2.2, 4.5)
		_batch.draw_colored_polygon(cap, Color("7a5236"))
