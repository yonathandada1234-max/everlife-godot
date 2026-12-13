class_name ForestBody
extends Node2D
## The drawn body of a tree / bush (child of ForestObject, so it can sway without redrawing).
## Port of drawObj0(). The whole tree is painted once into a mesh, so it costs one draw call a frame.

const INK := Color("2e2418")
var kind := "pine"
var data: Dictionary = {}
var shadow := false          # the soft ellipse at its foot
var _b: MeshBrush
var _mesh: Mesh
var _made := ""

func _poly(pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	_b.poly(p, fill)
	var c := p.duplicate()
	c.append(p[0])
	_b.line(c, INK, 2.4)
	var c2 := PackedVector2Array()
	for v in c:
		c2.append(v + Vector2(1.3, 0.9))
	_b.line(c2, Color(INK, 0.4), 1.1)

func _line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	_b.line(PackedVector2Array([a, b]), col, w)

func _clip_fill(shape: Array, other: PackedVector2Array, col: Color) -> void:
	var s := PackedVector2Array()
	for q in shape:
		s.append(Vector2(q[0], q[1]))
	for r in Geometry2D.intersect_polygons(s, other):
		_b.poly(r, col)

func _ell(cx: float, cy: float, rx: float, ry: float, rot: float = 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		var v := Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)
		p.append(Vector2(cx, cy) + v)
	return p

func _circ(cx: float, cy: float, r: float) -> PackedVector2Array:
	return _ell(cx, cy, r, r)

func _draw() -> void:
	if _made != kind:
		_made = kind
		_b = MeshBrush.new()
		if shadow:
			var rx := 24.0 if kind == "pine" else (28.0 if kind == "round" else 16.0)
			_b.ell(0, 0, rx, rx * 0.38, Color(INK, 0.22), 24)
		_paint()
		_mesh = _b.mesh()
		_b = null
	draw_mesh(_mesh, null)

func _paint() -> void:
	match kind:
		"pine": _draw_pine()
		"round": _draw_round()
		_: _draw_bush()

func _draw_pine() -> void:
	_poly(data["T"], Color("6b5238"))
	_line(Vector2(-1, -4), Vector2(-1, -22), Color(INK, 0.35), 1.2)
	var c := [Color("587637"), Color("678642"), Color("7a9a4d")]
	var hl := [Color("6c8a45"), Color("7d9b50"), Color("91b061")]
	var dk := [Color("46622b"), Color("557336"), Color("66843f")]
	for i in 3:
		var l: Array = data["L"][i]
		_poly(l, c[i])
		var b := -22.0 - i * 24.0
		var w := 27.0 - i * 5.0
		var j: Array = data["D"][i] if data.has("D") else [0, 0, 0]
		var lp := PackedVector2Array()
		for q in l:
			lp.append(Vector2(q[0], q[1]))
		_clip_fill([[w * .15, b - 30], [w + 3, b + 1], [w * .4, b + 6], [w * .05, b]], lp, Color(dk[i], 0.55))
		_clip_fill([[-2, b - 31], [-w * .62, b - 5], [-w * .25, b - 7]], lp, Color(hl[i], 0.9))
		for k in 4:
			var xx: float = -w * .7 + k * w * .47 + j[k % 3] * 6.0
			var yy: float = b - 3 + absf(xx) * .05
			_line(Vector2(xx, yy), Vector2(xx + (2 if xx < 0 else -2), yy - 8), dk[i], 1.4)
		_b.line(PackedVector2Array([Vector2(-w * .35, b - 12), Vector2(-w * .2, b - 17), Vector2(-w * .05, b - 12)]), hl[i], 1.3)

func _draw_round() -> void:
	_poly(data["T"], Color("6b5238"))
	var tc := Color(INK, 0.4)
	_line(Vector2(-1, -6), Vector2(-2, -26), tc, 1.3)
	_line(Vector2(-2, -18), Vector2(-9, -30), tc, 1.3)
	_line(Vector2(1, -20), Vector2(8, -31), tc, 1.3)
	_poly(data["C"], Color("6f8c45"))
	var cp := PackedVector2Array()
	for q in data["C"]:
		cp.append(Vector2(q[0], q[1]))
	for r in Geometry2D.intersect_polygons(cp, _ell(6, -30, 40, 16)):
		_b.poly(r, Color(Color("58743a"), 0.8))
	for cc in [[-14, -68, 13], [2, -74, 11], [-22, -56, 9], [14, -64, 8]]:
		for r in Geometry2D.intersect_polygons(cp, _circ(cc[0], cc[1], cc[2])):
			_b.poly(r, Color(Color("85a556"), 0.85))
	for r in Geometry2D.intersect_polygons(cp, _ell(-12, -72, 6, 3.5, -0.5)):
		_b.poly(r, Color("9dbd68"))
	if data.has("D"):
		for m in data["D"]:
			var col := Color("9ab964") if m[1] < -56 else Color("4f6a33")
			var rot: float = m[2] * 0.3 - 0.15
			var o := Vector2(m[0], m[1])
			var pts := PackedVector2Array()
			for k in 9:
				var t := k / 8.0
				var p := Vector2(-4, -2) * (1 - t) * (1 - t) + Vector2(0, 2) * 2 * t * (1 - t) + Vector2(4, -2) * t * t
				pts.append(o + p.rotated(rot))
			_b.line(pts, col, 1.5)
			_line(o + Vector2(0, 1).rotated(rot), o + Vector2(0, -3).rotated(rot), col, 1.5)
	for i in 3:
		var arc := PackedVector2Array()
		for k in 12:
			arc.append(Vector2(-10 + i * 8, -60 + (i % 2) * 6) + Vector2.from_angle(lerpf(3.5, 5.8, k / 11.0)) * 7.0)
		_b.line(arc, Color("8fae5a"), 1.5)

func _draw_bush() -> void:
	_poly(data["C"], Color("7f9a4c"))
	var cp := PackedVector2Array()
	for q in data["C"]:
		cp.append(Vector2(q[0], q[1]))
	for r in Geometry2D.intersect_polygons(cp, _ell(3, -2, 20, 7)):
		_b.poly(r, Color(Color("677f3c"), 0.7))
	for cc in [[-6, -15, 6], [4, -17, 4.5]]:
		for r in Geometry2D.intersect_polygons(cp, _circ(cc[0], cc[1], cc[2])):
			_b.poly(r, Color(Color("98b463"), 0.9))
	if data.has("D"):
		for m in data["D"]:
			var pts := PackedVector2Array()
			for k in 7:
				var t := k / 6.0
				pts.append(Vector2(m[0] - 3, m[1] - 1) * (1 - t) * (1 - t) + Vector2(m[0], m[1] + 2) * 2 * t * (1 - t) + Vector2(m[0] + 3, m[1] - 1) * t * t)
			_b.line(pts, Color("5c7536"), 1.3)
