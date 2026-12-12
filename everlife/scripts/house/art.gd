class_name HouseArt
extends RefCounted
## Small drawing helpers shared by the house drawings (web poly / ellipse with the ink outline).

const INK := Color("2e2418")
const TILT := 0.78

static func poly(ci: CanvasItem, pts: Array, fill: Color, width := 1.6) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	ci.draw_colored_polygon(p, fill)
	p.append(p[0])
	ci.draw_polyline(p, INK, width, true)

static func oval(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	ci.draw_set_transform(c, 0, Vector2(1, ry / rx))
	ci.draw_circle(Vector2.ZERO, rx, col)
	ci.draw_set_transform(Vector2.ZERO)

static func curve(a: Vector2, b: Vector2, c: Vector2, n := 12) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n + 1:
		var k := i / float(n)
		p.append(a.lerp(b, k).lerp(b.lerp(c, k), k))
	return p

## Fill a rectangle with rows of coloured bricks (web bricks()).
static func bricks(ci: CanvasItem, x0: float, y0: float, x1: float, y1: float, cols: Array, bw: float, bh: float, seed: int) -> void:
	var r := 0
	var y := y1 - bh
	while y > y0 - bh:
		var off := bw / 2.0 if r % 2 else 0.0
		var x := x0 - off
		var k := 0
		while x < x1:
			var h := absi((r * 31 + k * 17 + seed) * 2654435761) % 97
			var rect := Rect2(x + 1.4, y + 1.4, bw - 2.8, bh - 2.8).intersection(Rect2(x0, y0, x1 - x0, y1 - y0))
			if rect.size.x > 0.0 and rect.size.y > 0.0:
				ci.draw_rect(rect, Color(cols[h % cols.size()]))
				if h % 11 == 0:
					ci.draw_rect(rect, Color(INK, 0.16))
			x += bw
			k += 1
		y -= bh
		r += 1
