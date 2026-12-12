class_name ReaperFloor
extends Node2D
## The ground of Reaper's Gate (web reaperFC): ash, dry grass, cracks, the broken stone path, rubble and
## the bones of the dead. Built once from the web's seeded numbers and drawn in 512px pieces, so only what
## is on screen costs anything (no huge picture in memory).

const TILT := 0.78
const CELL := 512.0
const BONE_COLS := [Color("cfc6ad"), Color("bfb69c"), Color("d8d0b8")]
const DARK := Color("17121a")

var _s := 909
var _cells := [{}, {}]     # layer -> cell -> ops

## One 512px piece: all its shapes baked into a single mesh, so it costs one draw call.
class Piece extends Node2D:
	var ops: Array = []
	var _mesh := ArrayMesh.new()
	var _v := PackedVector2Array()
	var _c := PackedColorArray()

	func _tri(a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color) -> void:
		_v.append(a)
		_v.append(b)
		_v.append(c)
		_c.append(ca)
		_c.append(cb)
		_c.append(cc)

	## A shape that can be seen whole from its middle: a fan of triangles.
	func _fan(pts: PackedVector2Array, mid: Color, rim: Color) -> void:
		var o := Vector2.ZERO
		for p in pts:
			o += p
		o /= pts.size()
		for k in pts.size():
			_tri(o, pts[k], pts[(k + 1) % pts.size()], mid, rim, rim)

	func _seg(a: Vector2, b: Vector2, col: Color, w: float) -> void:
		var d := (b - a).normalized()
		var n := Vector2(-d.y, d.x) * w / 2.0
		_tri(a + n, b + n, b - n, col, col, col)
		_tri(a + n, b - n, a - n, col, col, col)

	func _line(pts: PackedVector2Array, col: Color, w: float) -> void:
		for k in pts.size() - 1:
			_seg(pts[k], pts[k + 1], col, w)

	func _ready() -> void:
		for op in ops:
			match op[0]:
				"g":   # a soft blob: solid in the middle, clear at the edge
					var r: Rect2 = op[1]
					var col: Color = op[2]
					_fan(SkelArt.ell_pts(r.get_center().x, r.get_center().y, r.size.x / 2.0, r.size.y / 2.0, 14), col, Color(col, 0.0))
				"p":
					_fan(op[1], op[2], op[2])
					if op[4] > 0.0:
						var l: PackedVector2Array = op[1].duplicate()
						l.append(l[0])
						_line(l, op[3], op[4])
				"l": _line(op[1], op[2], op[3])
				"c": _fan(SkelArt.ell_pts(op[1].x, op[1].y, op[2], op[2], 8), op[3], op[3])
				"m":
					for k in range(0, op[1].size(), 2):
						_seg(op[1][k], op[1][k + 1], op[2], op[3])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _v
		arrays[Mesh.ARRAY_COLOR] = _c
		_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		ops = []
		_v = PackedVector2Array()
		_c = PackedColorArray()

	func _draw() -> void:
		draw_mesh(_mesh, null)

func _q() -> float:
	_s = (_s * 16807) % 2147483647
	return _s / 2147483647.0

func _add(layer: int, at: Vector2, op: Array) -> void:
	var c := Vector2i((at / CELL).floor())
	if not _cells[layer].has(c):
		_cells[layer][c] = []
	_cells[layer][c].append(op)

func _ready() -> void:
	z_index = -8
	_build()
	var base := Polygon2D.new()
	var W := float(ReaperLayout.data()["w"])
	var H := float(ReaperLayout.data()["h"])
	base.polygon = PackedVector2Array([Vector2(-600, -400), Vector2(W + 600, -400), Vector2(W + 600, H + 400), Vector2(-600, H + 400)])
	base.color = Color("2b2930")
	add_child(base)
	for layer in 2:
		for c in _cells[layer]:
			var p := Piece.new()
			p.ops = _cells[layer][c]
			add_child(p)
	_cells = [{}, {}]

func _build() -> void:
	var d := ReaperLayout.data()
	var W := float(d["w"])
	var H := float(d["h"])
	var gate := Vector2(d["gate"][0], d["gate"][1])
	var huts: Array = ReaperLayout.get_layout()["huts"]
	var blob_cols := [Color8(52, 48, 60, 140), Color8(40, 36, 30, 128), Color8(30, 28, 36, 153)]
	for i in 650:
		var px := _q() * W
		var py := _q() * H
		var r := 40.0 + _q() * 150.0
		_add(0, Vector2(px, py), ["g", Rect2(px - r, py - r * TILT, r * 2.0, r * TILT * 2.0), blob_cols[i % 3]])
	for i in 3500:
		var px := _q() * W
		var py := _q() * H
		var pts := PackedVector2Array()
		for k in 3:
			pts.append(Vector2(px + k * 3.0, py))
			var tx := px + k * 3.0 + (_q() - 0.5) * 6.0
			pts.append(Vector2(tx, py - 4.0 - _q() * 6.0))
		_add(1, Vector2(px, py), ["m", pts, Color8(78, 80, 60, 128), 1.5])
	for i in 260:
		var px := _q() * W
		var p := Vector2(px, _q() * H)
		var pts := PackedVector2Array([p])
		for k in 4:
			p.x += (_q() - 0.5) * 40.0
			p.y += (_q() - 0.5) * 20.0
			pts.append(p)
		_add(1, pts[0], ["l", pts, Color8(15, 12, 18, 128), 1.4])
	var stone_cols := [Color("45424b"), Color("3d3a43"), Color("4b4852")]
	var X := 0.0
	while X < W:
		var cy := ReaperLayout.path_y(X)
		for k in 3:
			if _q() < 0.35:
				continue
			var px := X + (_q() - 0.5) * 12.0
			var py := cy + (k - 1) * 24.0 + (_q() - 0.5) * 10.0
			var r := 9.0 + _q() * 5.0
			var pts := PackedVector2Array()
			for j in 6:
				var a := j / 6.0 * 6.283
				var rk := r * (0.75 + _q() * 0.3)
				pts.append(Vector2(px + cos(a) * rk, py + sin(a) * rk * 0.7))
			_add(1, Vector2(px, py), ["p", pts, stone_cols[int(_q() * 3)], Color8(12, 10, 14, 178), 1.6])
		X += 26.0
	var rubble := [Color("4d4955"), Color("57535f"), Color("3e3b45")]
	for h in huts:
		for i in 14:
			var px: float = h["x"] + (_q() - 0.5) * (h["w"] + 70.0)
			var py: float = h["y"] + 4.0 + _q() * 26.0
			var r := 4.0 + _q() * 7.0
			_oval(Vector2(px, py), r, r * 0.65, _q(), rubble[i % 3], Color8(12, 10, 14, 178), 1.3)
	for f in d["fires"]:
		var at := Vector2(f[0], f[1])
		_add(1, at, ["g", Rect2(at - Vector2(90, 90 * TILT), Vector2(180, 180 * TILT)), Color8(8, 6, 10, 210)])
	var ok := func(px: float, py: float) -> bool:
		if huts.any(func(h): return px > h["x"] - h["w"] / 2.0 - 20.0 and px < h["x"] + h["w"] / 2.0 + 20.0 and py > h["y"] - h["d"] - 20.0 and py < h["y"] + 20.0):
			return false
		return Vector2(px - gate.x, (py - gate.y) / TILT).length() >= 150.0
	for i in 62:
		var px := 60.0 + _q() * (W - 120.0)
		var py := 60.0 + _q() * (H - 120.0)
		if ok.call(px, py):
			var a := _q() * 6.283
			_skeleton(px, py, a, 0.9 + _q() * 0.35)
	for i in 30:
		var px := 60.0 + _q() * (W - 120.0)
		var py := 60.0 + _q() * (H - 120.0)
		if ok.call(px, py):
			var a := (_q() - 0.5) * 1.2
			a += 3.14 if _q() < 0.5 else 0.0
			_corpse(px, py, a, 0.9 + _q() * 0.3)
	for i in 1250:
		var px := _q() * W
		var py := _q() * H
		if not ok.call(px, py):
			continue
		var k := _q()
		if k < 0.55:
			var a := _q() * 6.283
			var l := 7.0 + _q() * 10.0
			_bone(px, py, a, l, 1.8 + _q() * 1.4)
		elif k < 0.68:
			var sz := 3.5 + _q() * 2.5
			_skull(px, py, sz, _q() - 0.5)
		else:
			var col: Color = BONE_COLS[int(_q() * 3)]
			var rx := 1.4 + _q() * 2.0
			var ry := 1.0 + _q() * 1.2
			_oval(Vector2(px, py), rx, ry, _q() * 3.0, col, col, 0.0)

func _oval(at: Vector2, rx: float, ry: float, rot: float, fill: Color, line: Color, w: float) -> void:
	_add(1, at, ["p", Transform2D(rot, at) * SkelArt.ell_pts(0, 0, rx, ry, 10), fill, line, w])

## A thick bone line with its dark rim.
func _stick(at: Vector2, T: Transform2D, pts: Array, dark_w: float, w: float, col: Color) -> void:
	var p := T * PackedVector2Array(pts)
	_add(1, at, ["l", p, DARK, dark_w])
	_add(1, at, ["l", p, col, w])

func _bone(px: float, py: float, a: float, l: float, w: float) -> void:
	var e := Vector2(cos(a) * l / 2.0, sin(a) * l / 2.0 * 0.8)
	var col: Color = BONE_COLS[int(_q() * 3)]
	var at := Vector2(px, py)
	_add(1, at, ["l", PackedVector2Array([at - e, at + e]), DARK, w + 2.4])
	_add(1, at, ["l", PackedVector2Array([at - e, at + e]), col, w])
	for sg in [-1.0, 1.0]:
		_oval(at + e * sg, w * 0.62, w * 0.62, 0.0, col, DARK, 1.1)

func _skull(px: float, py: float, sz: float, a: float) -> void:
	var col: Color = BONE_COLS[int(_q() * 3)]
	var at := Vector2(px, py)
	var T := Transform2D(a, at)
	_add(1, at, ["p", T * SkelArt.ell_pts(0, 0, sz, sz * 0.85, 12), col, DARK, 1.6])
	_add(1, at, ["p", T * PackedVector2Array([Vector2(-sz * 0.45, sz * 0.5), Vector2(sz * 0.45, sz * 0.5), Vector2(sz * 0.45, sz * 0.95), Vector2(-sz * 0.45, sz * 0.95)]), col, DARK, 1.6])
	for sg in [-1.0, 1.0]:
		_add(1, at, ["c", T * Vector2(sg * sz * 0.38, 0), sz * 0.27, DARK])

func _skeleton(px: float, py: float, a: float, sc: float) -> void:
	var at := Vector2(px, py)
	var T := Transform2D(a, at) * Transform2D(Vector2(sc, 0), Vector2(0, sc * 0.85), Vector2.ZERO)
	_add(1, at, ["p", T * SkelArt.ell_pts(0, 2, 34, 10), Color(0, 0, 0, 0.25), DARK, 0.0])
	_stick(at, T, [Vector2(-14, 0), Vector2(14, 0)], 5.0 * sc, 2.6 * sc, BONE_COLS[0])
	for i in 4:
		var rx := -6.0 + i * 5.0
		for side in [-1.0, 1.0]:
			_stick(at, T, [Vector2(rx, 0), Vector2(rx + 2.2, side * 7.0), Vector2(rx, side * 12.0)], 3.8 * sc, 1.8 * sc, BONE_COLS[1])
	var k1 := (_q() - 0.5) * 10.0
	var k2 := (_q() - 0.5) * 10.0
	for l in [[6.0, -6.0, 4 + k1, -22.0], [4 + k1, -22.0, 14 + k1, -30.0], [6.0, 6.0, 2 + k2, 22.0], [2 + k2, 22.0, 12 + k2, 30.0],
			[-14.0, -3.0, -30.0, -8 + k1 * 0.5], [-30.0, -8 + k1 * 0.5, -44.0, -6.0], [-14.0, 3.0, -30.0, 8.0], [-30.0, 8.0, -44.0, 6 + k2 * 0.4]]:
		_stick(at, T, [Vector2(l[0], l[1]), Vector2(l[2], l[3])], 4.4 * sc, 2.2 * sc, BONE_COLS[2])
	_add(1, at, ["p", T * SkelArt.ell_pts(-14, 0, 5, 6, 12), BONE_COLS[0], DARK, 1.4])
	_skull(px + cos(a) * 21.0 * sc, py + sin(a) * 21.0 * sc * 0.85, 6.0 * sc, a + 1.57)

func _corpse(px: float, py: float, a: float, sc: float) -> void:
	var at := Vector2(px, py)
	var T := Transform2D(a, at) * Transform2D(Vector2(sc, 0), Vector2(0, sc * 0.8), Vector2.ZERO)
	_add(1, at, ["p", T * SkelArt.ell_pts(0, 3, 36, 12), Color(0, 0, 0, 0.3), DARK, 0.0])
	var body := PackedVector2Array()
	for i in 7:
		var t := i / 6.0
		body.append(Vector2(-28, -9).lerp(Vector2(-4, -15), t).lerp(Vector2(-4, -15).lerp(Vector2(20, -10), t), t))
	body.append_array(PackedVector2Array([Vector2(24, -3), Vector2(20, 9)]))
	for i in range(1, 7):
		var t := i / 6.0
		body.append(Vector2(20, 9).lerp(Vector2(-4, 15), t).lerp(Vector2(-4, 15).lerp(Vector2(-28, 9), t), t))
	body.append_array(PackedVector2Array([Vector2(-34, 5), Vector2(-30, 0), Vector2(-35, -4)]))
	var cloth := [Color("3b3134"), Color("33302f"), Color("40363a")]
	_add(1, at, ["p", T * body, cloth[int(_q() * 3)], Color("120e12"), 2.2])
	for i in 4:
		var x := -20.0 + i * 10.0
		_add(1, at, ["l", T * PackedVector2Array([Vector2(x, -11), Vector2(x + 2, 0), Vector2(x - 1, 11)]), Color8(18, 14, 18, 153), 1.3])
	_add(1, at, ["l", T * PackedVector2Array([Vector2(-26, -7), Vector2(-4, -11), Vector2(18, -8)]), Color8(110, 96, 92, 128), 1.3])
	_bone(px + cos(a + 0.5) * 18.0 * sc, py + sin(a + 0.5) * 14.0 * sc, a + 0.4, 16.0 * sc, 2.4)
	_skull(px + cos(a) * 30.0 * sc, py + sin(a) * 24.0 * sc, 6.5 * sc, a + 1.57)
