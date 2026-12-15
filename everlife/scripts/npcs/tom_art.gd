class_name TomArt
extends RefCounted
## Tom the bear in his tree (web drawBear). Drawn around his seat, 76 above the foot of the tree.
## talk: mouth opening 0..1; listening: his dialog is open; happy: the Bone King is gone.

const INK := Color("2e2418")
const B := Color("8a5a3a")

static func draw(c: CanvasItem, seat: Vector2, talk: float, listening: bool, happy: bool, alert: bool) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var ph := fmod(t, 7.5) / 7.5
	var sg := sin(ph / 0.3 * PI) if happy and ph < 0.3 else 0.0   # a contented stretch now and then
	var br := sin(t * (1.3 if happy else 1.7)) * (1.0 - sg) + sg * 1.6
	var ge := sin(t * 3.1) * 0.5 + 0.5 if talk > 0.0 else 0.0
	var base := Transform2D(0.0, seat + Vector2(0, sin(t * 2.0) * 1.2))
	c.draw_set_transform_matrix(base)
	_oval(c, Vector2(-9, 4), 6, 8, B)
	_oval(c, Vector2(9, 4), 6, 8, B)
	c.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(1 + br * 0.025, 1 + br * 0.035), 0.0, Vector2(0, 4 - 4 * (1 + br * 0.035))))
	_oval(c, Vector2(0, -10), 14, 14, B)
	_oval(c, Vector2(0, -8), 8, 9, Color("c9a27a"))
	c.draw_set_transform_matrix(base)
	if happy:
		c.draw_set_transform_matrix(base * Transform2D(1.15, Vector2(-7, -9 + br * 0.5)))
		_oval(c, Vector2.ZERO, 5, 9, B)
		c.draw_set_transform_matrix(base)
	else:
		_oval(c, Vector2(-15, -10 + br * 0.6), 5, 9, B)
	c.draw_set_transform_matrix(base * Transform2D(-ge * 0.5, Vector2(15, -10 + br * 0.6)))
	_oval(c, Vector2(0, -ge * 4), 5, 9, B)
	var bob := br * 0.8 - sg * 1.2 + (sin(t * 5.2) * 1.1 if talk > 0.0 else 0.0)
	var tilt := 0.06 + sin(t * 0.8) * 0.04 if listening and talk == 0.0 else sin(t * 0.9) * 0.03 - sg * 0.06
	var head := base * Transform2D(0.0, Vector2(0, bob - 30)) * Transform2D(tilt, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 30))
	c.draw_set_transform_matrix(head)
	var tw := 1.6 if fmod(t, 6.1) < 0.2 else 0.0   # an ear twitch
	_oval(c, Vector2(-9, -41), 4.5, 4.5, B)
	_oval(c, Vector2(9, -41 - tw), 4.5, 4.5, B)
	_oval(c, Vector2(0, -32), 12, 11, B)
	_oval(c, Vector2(0, -28), 6, 4.5, Color("d8b48a"))
	_fill(c, Vector2(0, -30), 2.4, 1.8, INK)
	if sg > 0.35 and talk == 0.0:
		for e in [-4.5, 4.5]:
			c.draw_arc(Vector2(e, -32.8), 2.1, PI + 0.35, TAU - 0.35, 8, INK, 1.5)
	elif fmod(t, 4.3) < 0.13:
		c.draw_line(Vector2(-6.3, -34), Vector2(-2.7, -34), INK, 1.5)
		c.draw_line(Vector2(2.7, -34), Vector2(6.3, -34), INK, 1.5)
	else:
		c.draw_circle(Vector2(-4.5, -34), 1.8, INK)
		c.draw_circle(Vector2(4.5, -34), 1.8, INK)
	if talk > 0.0:
		_oval(c, Vector2(0, -26.4), 2.6, 0.6 + talk * 2.2, Color("5a2a22"), 1.3)
	else:
		c.draw_arc(Vector2(0, -27), 3.4 if happy else 2.5, 0.2, 2.9, 10, INK, 1.5)
	c.draw_set_transform_matrix(base)
	if alert:   # the "!" bubble
		_oval(c, Vector2(0, -62), 10, 10, Color("f3e8c6"))
		c.draw_string(MenuStyle.FONT_TEXT, Vector2(-10, -54), "!", HORIZONTAL_ALIGNMENT_CENTER, 20, 20, INK)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)

static func _points(at: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(at + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

static func _fill(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color) -> void:
	c.draw_colored_polygon(_points(at, rx, ry), col)

static func _oval(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, ink := 2.4) -> void:
	var pts := _points(at, rx, ry)
	c.draw_colored_polygon(pts, col)
	pts.append(pts[0])
	c.draw_polyline(pts, INK, ink)
