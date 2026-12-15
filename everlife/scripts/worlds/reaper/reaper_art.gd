class_name ReaperArt
extends RefCounted
## Drawing helpers for the ruins: curves, filled and clipped shapes, brick courses, purple flames.

static func quad(a: Vector2, c: Vector2, b: Vector2, n := 8) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n + 1:
		var t := i / float(n)
		p.append(a.lerp(c, t).lerp(c.lerp(b, t), t))
	return p

static func cubic(a: Vector2, c1: Vector2, c2: Vector2, b: Vector2, n := 8) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n + 1:
		p.append(a.bezier_interpolate(c1, c2, b, i / float(n)))
	return p

static func shape(ci: Object, pts: PackedVector2Array, fill: Color, line: Color, w: float) -> void:
	if Geometry2D.triangulate_polygon(pts).size() > 0:
		ci.draw_colored_polygon(pts, fill)
	if w > 0.0:
		var l := pts.duplicate()
		l.append(l[0])
		ci.draw_polyline(l, line, w)

## A line kept inside a shape (web clip()).
static func clipped(ci: Object, inside: PackedVector2Array, line: PackedVector2Array, col: Color, w: float) -> void:
	for part in Geometry2D.intersect_polyline_with_polygon(line, inside):
		if part.size() > 1:
			ci.draw_polyline(part, col, w)

## Stone courses over a wall face.
static func bricks(ci: Object, inside: PackedVector2Array, x0: float, x1: float, y0: float, rows: int, rh: float, bw: float, off: float, col: Color, w: float) -> void:
	for r in rows:
		var y := y0 - r * rh
		clipped(ci, inside, PackedVector2Array([Vector2(x0, y), Vector2(x1, y)]), col, w)
		var x := x0 + (r % 2) * off
		while x < x1:
			clipped(ci, inside, PackedVector2Array([Vector2(x, y), Vector2(x, y - rh)]), col, w)
			x += bw

static func oval(ci: Object, at: Vector2, rx: float, ry: float, rot: float, fill: Color, line: Color, w: float) -> void:
	shape(ci, Transform2D(rot, at) * SkelArt.ell_pts(0, 0, rx, ry, 12), fill, line, w)

## One purple tongue of flame (web rkFl).
static func _tongue(x: float, y: float, h: float, w: float, t: float, k: float) -> PackedVector2Array:
	var s := sin(t * 9.0 + k * 2.1) * w * 0.4
	var hh := h * (0.82 + sin(t * 7.0 + k * 1.3) * 0.18)
	var p := quad(Vector2(x - w, y), Vector2(x - w * 0.9, y - hh * 0.55), Vector2(x + s, y - hh), 6)
	p.append_array(quad(Vector2(x + s, y - hh), Vector2(x + w * 0.9, y - hh * 0.55), Vector2(x + w, y), 6).slice(1))
	var low := quad(Vector2(x + w, y), Vector2(x, y + w * 0.55), Vector2(x - w, y), 6)
	p.append_array(low.slice(1, low.size() - 1))
	return p

## Web rkFlames: three layers of purple fire.
static func flames(ci: Object, x: float, y: float, h: float, w: float, t: float, k: float, a: float) -> void:
	var batch := Flames.new()
	batch.add(x, y, h, w, t, k, a)
	batch.draw(ci)

## Many flames gathered into a single draw call.
class Flames:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()

	func draw(ci: Object) -> void:
		if idx.is_empty():
			return
		if ci is DrawBatch:
			ci.draw_triangles(idx, pts, cols)
		else:
			RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), idx, pts, cols)

	func add(x: float, y: float, h: float, w: float, t: float, k: float, a: float) -> void:
		# three tongues in each, fanned from the base (no triangulation: many of these burn at once)
		for layer in [[y, h, w, k, Color8(124, 52, 240, 140)], [y - 1, h * 0.62, w * 0.55, k + 0.7, Color8(200, 150, 255, 140)],
				[y - 1, h * 0.3, w * 0.25, k + 1.3, Color8(245, 230, 255, 128)]]:
			var col: Color = layer[4]
			col.a *= a
			var edge := ReaperArt._tongue(x, layer[0], layer[1], layer[2], t, layer[3])
			var base := pts.size()
			pts.append(Vector2(x, layer[0]))
			pts.append_array(edge)
			for i in edge.size() + 1:
				cols.append(col)
			for i in edge.size():
				idx.append(base)
				idx.append(base + 1 + i)
				idx.append(base + 1 + (i + 1) % edge.size())
