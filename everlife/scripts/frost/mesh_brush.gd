class_name MeshBrush
extends RefCounted
## Paints shapes into one mesh, so a whole drawing costs a single draw call.

var _v := PackedVector2Array()
var _c := PackedColorArray()

## A node that shows one finished mesh.
class Sheet extends Node2D:
	var shown: Mesh
	func _draw() -> void:
		draw_mesh(shown, null)

static func sheet(of_mesh: Mesh) -> Sheet:
	var s := Sheet.new()
	s.shown = of_mesh
	return s

func tri(a: Vector2, b: Vector2, c: Vector2, ca: Color, cb: Color, cc: Color) -> void:
	_v.append(a)
	_v.append(b)
	_v.append(c)
	_c.append(ca)
	_c.append(cb)
	_c.append(cc)

## Any simple polygon.
func poly(pts: PackedVector2Array, col: Color) -> void:
	var idx := Geometry2D.triangulate_polygon(pts)
	for k in range(0, idx.size(), 3):
		tri(pts[idx[k]], pts[idx[k + 1]], pts[idx[k + 2]], col, col, col)

func ell(cx: float, cy: float, rx: float, ry: float, col: Color, n := 12) -> void:
	var mid := Vector2(cx, cy)
	for k in n:
		var a := TAU * k / n
		var b := TAU * (k + 1) / n
		tri(mid, mid + Vector2(cos(a) * rx, sin(a) * ry), mid + Vector2(cos(b) * rx, sin(b) * ry), col, col, col)

## A soft blob: solid in the middle, clear at the rim.
func blob(cx: float, cy: float, rx: float, ry: float, col: Color) -> void:
	var mid := Vector2(cx, cy)
	var rim := Color(col, 0.0)
	for k in 14:
		var a := TAU * k / 14.0
		var b := TAU * (k + 1) / 14.0
		tri(mid, mid + Vector2(cos(a) * rx, sin(a) * ry), mid + Vector2(cos(b) * rx, sin(b) * ry), col, rim, rim)

func line(pts: PackedVector2Array, col: Color, w: float, closed := false) -> void:
	var p := pts.duplicate()
	if closed:
		p.append(p[0])
	for k in p.size() - 1:
		var d := (p[k + 1] - p[k]).normalized()
		var n := Vector2(-d.y, d.x) * w / 2.0
		var e := d * w * 0.3   # a little overlap closes the corners
		tri(p[k] - e + n, p[k + 1] + e + n, p[k + 1] + e - n, col, col, col)
		tri(p[k] - e + n, p[k + 1] + e - n, p[k] - e - n, col, col, col)

## A straight stroke with square ends (no overlap, so it also suits see-through colours).
func segment(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	var d := (b - a).normalized()
	var n := Vector2(-d.y, d.x) * w / 2.0
	tri(a + n, b + n, b - n, col, col, col)
	tri(a + n, b - n, a - n, col, col, col)

func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	if _v.is_empty():
		return m
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_COLOR] = _c
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
