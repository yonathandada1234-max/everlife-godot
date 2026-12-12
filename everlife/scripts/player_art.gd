class_name PlayerArt
extends RefCounted
## How a player is drawn (port of drawPlayer()). Used by the Player and by the Feid Clone.

const TILT := 0.78
# ---- Look: ported from drawPlayer() in the web game (no armor/gear yet) ----
const INK := Color("2e2418")
const SK := Color("ecc9a0")
const HC := Color("5b3a24")
const TUNIC := Color("f3eee2")

static func _poly(ci: CanvasItem, pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	ci.draw_colored_polygon(p, fill)
	var closed := p.duplicate()
	closed.append(p[0])
	ci.draw_polyline(closed, INK, 1.4, true)

static func draw(ci: CanvasItem, pose: Dictionary) -> void:
	var face_side: float = pose["face"]
	var walk: float = pose["walk"]
	var moving_blend: float = pose["mv"]
	var atk: float = pose["atk"]
	var facing: Vector2 = pose["facing"]
	var f := face_side
	var s := sin(walk) * 5.0
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * 2.3)
	var iw := 1.0 - moving_blend
	var bob := absf(sin(walk)) * -2.5 * (0.4 + 0.6 * moving_blend)
	# shadow
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	ci.draw_circle(Vector2.ZERO, 15, Color(INK, 0.22))
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# legs
	for leg in [[-3.6, s], [3.6, -s]]:
		var a := Vector2(leg[0], -14)
		var b := Vector2(leg[0] + leg[1], -1)
		ci.draw_line(a, b, INK, 6.5, true)
		ci.draw_line(a, b, SK, 3.4, true)
	for fx in [-3.6 + s, 3.6 - s]:
		ci.draw_set_transform(Vector2(fx + f * 1.4, 0), 0, Vector2(1, 2.2 / 3.9))
		ci.draw_circle(Vector2.ZERO, 3.9, Color("3a2a1e"))
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	# back arm, shorts, tunic, neck
	var bx := -f * 8.5 + s * 0.5
	ci.draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), INK, 6.4, true)
	ci.draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), TUNIC, 3.6, true)
	ci.draw_circle(Vector2(bx, -18.5), 2.6, SK)
	_poly(ci, [[-8.8,-16],[8.8,-16],[9.4,-9],[1.2,-9],[0,-11.5],[-1.2,-9],[-9.4,-9]], TUNIC)
	ci.draw_line(Vector2(-8.6, -14), Vector2(8.6, -14), Color("9bb3c9"), 1.3)
	_poly(ci, [[-7.6,-13],[-7,-30],[-4.5,-34.5],[4.5,-34.5],[7,-30],[7.6,-13]], TUNIC)
	ci.draw_rect(Rect2(-2.4, -38.5, 4.8, 4.5), SK)
	# head (mirrored by facing)
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(f * (1.0 + 0.025 * br * iw), 1.0 + 0.035 * br * iw))
	_ellipse(ci, Vector2(0, -46), 9.6, 10.4, SK)
	_poly(ci, [[-10,-43],[-11,-50],[-8.5,-55.5],[-3,-58.5],[3.5,-58],[8.5,-54.5],[10.6,-49],[9.5,-48.4],[7.5,-51.6],[4,-50],[1.5,-52.2],[-1.5,-49.6],[-4.5,-48.6],[-5.6,-44],[-7.5,-39.5],[-10,-40]], HC)
	_ellipse(ci, Vector2(-3.9, -44.5), 1.9, 2.7, SK)
	if fmod(t, 4.1) < 0.13:
		ci.draw_line(Vector2(1.2, -45.4), Vector2(4, -45.4), INK, 1.4)
		ci.draw_line(Vector2(5.4, -45.4), Vector2(8.2, -45.4), INK, 1.4)
	else:
		ci.draw_circle(Vector2(2.6, -45.6), 1.5, INK)
		ci.draw_circle(Vector2(6.8, -45.6), 1.5, INK)
	ci.draw_line(Vector2(1.2, -48.6), Vector2(3.8, -49.1), HC, 1.5)
	ci.draw_line(Vector2(5.6, -49.1), Vector2(8.2, -48.6), HC, 1.5)
	# front arm + fist (punch reaches toward the aim while attacking)
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	var hx := f * 10.0
	var hy := -22.0
	var hpx := hx + f
	var hpy := hy + 4.0
	if atk > 0.0:
		var pp := sin(PI * (1.0 - atk / Player.ATK_TIME))
		var ang := facing.angle()
		hpx = hx + cos(ang) * (6.0 + pp * 14.0)
		hpy = hy + sin(ang) * (6.0 + pp * 14.0) * TILT
	ci.draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), INK, 6.4, true)
	ci.draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), SK, 3.6, true)
	ci.draw_circle(Vector2(hpx, hpy), 4.2, INK)
	ci.draw_circle(Vector2(hpx, hpy), 2.9, SK)

static func _ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)
	ci.draw_polyline(pts, INK, 2.0, true)
