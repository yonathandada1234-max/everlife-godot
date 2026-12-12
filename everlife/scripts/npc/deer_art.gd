class_name DeerArt
extends RefCounted
## Bambi and the crate that is their shop counter (web drawDeer). sit: grieving on the ground; talk: mouth 0..1.

const INK := Color("2e2418")
const FUR := Color("caa56f")

static func _bone(c: CanvasItem, pts: Array) -> void:
	var p := PackedVector2Array(pts)
	c.draw_polyline(p, INK, 5.0)
	c.draw_polyline(p, FUR, 2.4)

static func draw(c: CanvasItem, sit: bool, talk: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * (1.1 if sit else 1.8))
	var ge := sin(t * 2.7) * 0.5 + 0.5 if talk > 0.0 else 0.0
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	c.draw_circle(Vector2.ZERO, 22.0 if sit else 18.0, Color(INK, 0.22))
	var base := Transform2D.IDENTITY
	if sit:
		base = Transform2D(0.0, Vector2(0, 11))
	c.draw_set_transform_matrix(base)
	for s in [-1.0, 1.0]:
		if sit:
			_bone(c, [Vector2(s * 5, -12), Vector2(s * 5 + 9, -9), Vector2(s * 5 + 13, -2)])
		else:
			_bone(c, [Vector2(s * 4, -14), Vector2(s * 4, -1)])
	var k := 1.0 + br * 0.035
	c.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(1.0 + br * 0.025, k), 0.0, Vector2(0, -12 + 12 * k)))
	SkelArt.poly(c, [[-11, -12], [-8, -38], [8, -38], [11, -12]], Color("6b5b8a"))
	SkelArt.poly(c, [[-10, -24], [10, -24], [10, -21], [-10, -21]], Color("d9a441"))
	c.draw_set_transform_matrix(base)
	SkelArt.oval(c, -12, -26 + br * 0.5, 4, 5, FUR)
	SkelArt.oval(c, 12 + ge * 2.0, -26 + br * 0.5 - ge * 7.0, 4, 5, FUR)
	var tilt := sin(t * 0.9) * 0.035 + (sin(t * 2.3) * 0.04 if talk > 0.0 else 0.0)
	var bob := br * 0.8 + (sin(t * 5.0) if talk > 0.0 else 0.0)
	var head := base * Transform2D(0.0, Vector2(0, bob - 46.0)) * Transform2D(tilt, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 46))
	if sit:   # head bowed
		head = head * Transform2D(0.0, Vector2(0, -38)) * Transform2D(0.18, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 42))
	c.draw_set_transform_matrix(head)
	for s in [-1.0, 1.0]:   # antlers
		for col in [[INK, 4.0], [Color("e8d9b0"), 1.8]]:
			c.draw_polyline(PackedVector2Array([Vector2(s * 4, -58), Vector2(s * 9, -72), Vector2(s * 15, -78)]), col[0], col[1])
			c.draw_line(Vector2(s * 9, -72), Vector2(s * 8, -80), col[0], col[1])
	SkelArt.oval(c, -9, -57.0 - (1.8 if fmod(t, 5.3) < 0.18 else 0.0), 3.5, 5.5, FUR)
	SkelArt.oval(c, 9, -57, 3.5, 5.5, FUR)
	SkelArt.oval(c, 0, -50, 8.5, 11, FUR)
	SkelArt.oval(c, 0, -43, 4.5, 3.8, Color("e6cfa6"))
	c.draw_circle(Vector2(0, -45), 1.7, INK)
	if not sit:
		if fmod(t, 3.9) >= 0.13:
			c.draw_circle(Vector2(-3.5, -53), 1.8, INK)
			c.draw_circle(Vector2(3.5, -53), 1.8, INK)
		else:
			c.draw_line(Vector2(-5.2, -53), Vector2(-1.8, -53), INK, 1.4)
			c.draw_line(Vector2(1.8, -53), Vector2(5.2, -53), INK, 1.4)
	if talk > 0.0:
		c.draw_colored_polygon(SkelArt.ell_pts(0, -41.3, 1.9, 0.4 + talk * 1.7), Color("5a2a22"))
	if sit:   # closed, heavy eyes
		for e in [-1.0, 1.0]:
			c.draw_arc(Vector2(e * 3.5, -54), 2.2, 0.3, 2.8, 8, INK, 1.6)
	c.draw_set_transform(Vector2(44, 6), 0, Vector2.ONE)   # the crate and a glowberry
	SkelArt.poly(c, [[-16, -14], [16, -14], [16, 6], [-16, 6]], Color("8a6a44"))
	c.draw_line(Vector2(-8, -16), Vector2(8, -22), INK, 3.0)
	c.draw_line(Vector2(-8, -16), Vector2(8, -22), Color("8a6a44"), 1.5)
	c.draw_circle(Vector2(9, -22), 4.0, Color("f08a35"))
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
