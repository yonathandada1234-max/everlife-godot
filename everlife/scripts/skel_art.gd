class_name SkelArt
extends RefCounted
## Shared drawing helpers ported from the web game (poly, oval, jLimb, boneLeg, skelHead, heldSword).
## All functions draw on the CanvasItem `ci` and must be called inside its _draw().

const INK := Color("2e2418")

static func ell_pts(cx: float, cy: float, rx: float, ry: float, n: int = 20) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / float(n)
		p.append(Vector2(cx + cos(a) * rx, cy + sin(a) * ry))
	return p

static func poly(ci: CanvasItem, pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	ci.draw_colored_polygon(p, fill)
	var c := p.duplicate()
	c.append(p[0])
	ci.draw_polyline(c, INK, 2.4)
	var g := PackedVector2Array()
	for v in c:
		g.append(v + Vector2(1.3, 0.9))
	ci.draw_polyline(g, Color(INK, 0.4), 1.1)

static func oval(ci: CanvasItem, x: float, y: float, rx: float, ry: float, c: Color) -> void:
	var p := ell_pts(x, y, rx, ry)
	ci.draw_colored_polygon(p, c)
	var l := p.duplicate()
	l.append(p[0])
	ci.draw_polyline(l, INK, 2.4)

static func j_limb(ci: CanvasItem, x1: float, y1: float, x2: float, y2: float, C: Color, f: float, w: float, bend: float) -> Vector2:
	var dx := x2 - x1
	var dy := y2 - y1
	var l := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	var px := -dy / l
	var py := dx / l
	if py < -0.3 or (absf(py) <= 0.3 and px * f > 0):
		px = -px
		py = -py
	var ex := (x1 + x2) / 2.0 + px * bend * w
	var ey := (y1 + y2) / 2.0 + py * bend * w
	var pts := PackedVector2Array([Vector2(x1, y1), Vector2(ex, ey), Vector2(x2, y2)])
	ci.draw_polyline(pts, INK, 4.8 * w)
	ci.draw_polyline(pts, C, 2.4 * w)
	ci.draw_circle(Vector2(ex, ey), 1.9 * w + 0.5, INK)
	ci.draw_circle(Vector2(ex, ey), 1.9 * w - 0.4, C)
	return Vector2(ex, ey)

static func bone_leg(ci: CanvasItem, sx: float, walk: float, s: float, f: float, C: Color, mv: float) -> void:
	var ph := sin(walk) * s
	var fx := sx + ph * 4.0 * maxf(mv, 0.15)
	var lift := maxf(0.0, cos(walk) * s) * 3.0 * mv
	var kx := sx + ph * 1.6 * mv + f * 2.0
	var ky := -7.0 - lift * 0.5
	var pts := PackedVector2Array([Vector2(sx, -14), Vector2(kx, ky), Vector2(fx, -lift)])
	ci.draw_polyline(pts, INK, 5.0)
	ci.draw_polyline(pts, C, 2.4)

## Transform of the head relative to the body (web skelHead: translate + rotate before drawing).
static func head_xform(f: float, t: float, iw: float, mv: float) -> Transform2D:
	return Transform2D(0.0, Vector2(f * 0.5 * mv, sin(t * 2.6 - 0.9) * 0.7 * iw)) * Transform2D(sin(t * 1.3) * 0.06 * iw, Vector2.ZERO)

## Head circle + jaw. jaw < 0 means "auto" (web passes null).
static func skel_head(ci: CanvasItem, C: Color, t: float, jaw: float) -> void:
	var p := ell_pts(0, -46, 10, 10, 24)
	ci.draw_colored_polygon(p, C)
	var l := p.duplicate()
	l.append(p[0])
	ci.draw_polyline(l, INK, 2.4)
	var jd := jaw
	if jaw < 0.0:
		jd = absf(sin(t * 24.0)) * 2.2 if sin(t * 1.7) > 0.82 else 0.0
	poly(ci, [[-6, -40 + jd], [6, -40 + jd], [4, -35 + jd], [-4, -35 + jd]], C)

static func held_sword(ci: CanvasItem, hx: float, hy: float, a: float, L: float, bc: Color, tilt: float = 0.78) -> void:
	var dx := cos(a)
	var dy := sin(a) * tilt * 1.2
	var l := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	var nx := -dy / l
	var ny := dx / l
	var px := hx - dx * 6.0
	var py := hy - dy * 6.0
	var gx := hx + dx * 4.5
	var gy := hy + dy * 4.5
	var tx := hx + dx * (L - 6.0)
	var ty := hy + dy * (L - 6.0)
	ci.draw_line(Vector2(gx, gy), Vector2(tx, ty), INK, 6.0)
	ci.draw_line(Vector2(gx, gy), Vector2(tx, ty), bc, 3.0)
	ci.draw_line(Vector2(px, py), Vector2(gx, gy), INK, 5.0)
	ci.draw_line(Vector2(px, py), Vector2(gx, gy), Color("5a3d28"), 2.6)
	ci.draw_line(Vector2(gx + nx * 5, gy + ny * 5), Vector2(gx - nx * 5, gy - ny * 5), INK, 3.4)
	ci.draw_line(Vector2(gx + nx * 5, gy + ny * 5), Vector2(gx - nx * 5, gy - ny * 5), Color("8a8f94"), 1.6)
	ci.draw_circle(Vector2(px, py), 2.4, INK)
	ci.draw_circle(Vector2(px, py), 1.9, Color("8a8f94"))
