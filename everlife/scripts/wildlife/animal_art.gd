class_name AnimalArt
extends RefCounted
## The forest animals (web drawAnimal). a: {deer, buck, sleep, moving, flash, walk, fs, hp, max}.

const INK := Color("2e2418")

static func _shadow(c: CanvasItem, r: float) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	c.draw_circle(Vector2.ZERO, r, Color(INK, 0.22))

static func rabbit(c: CanvasItem, sleep: bool, moving: bool, flash: bool, walk: float, fs: float) -> void:
	_shadow(c, 9.0)
	var hop := -absf(sin(walk)) * 6.0 if moving else 0.0
	c.draw_set_transform(Vector2(0, hop), 0, Vector2(fs, 1))
	var C := Color.WHITE if flash else Color("b9a089")
	SkelArt.oval(c, -1, -6 if sleep else -8, 9, 5.5 if sleep else 7.0, C)
	SkelArt.oval(c, -9, -7 if sleep else -9, 3.2, 3.2, Color("f3eee2"))
	SkelArt.oval(c, 7, -10 if sleep else -14, 5.5, 5, C)
	if sleep:
		SkelArt.oval(c, 4, -14, 4.5, 1.8, C)
		c.draw_line(Vector2(8, -10), Vector2(11, -10), INK, 1.4)
	else:
		for ear in [[5.5, -0.28], [8.5, 0.14]]:
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2(0, hop)) * Transform2D(0.0, Vector2(fs, 1), 0.0, Vector2.ZERO) * Transform2D(ear[1], Vector2(ear[0], -18)))
			SkelArt.oval(c, 0, -6, 2.2, 6.2, C)
		c.draw_set_transform(Vector2(0, hop), 0, Vector2(fs, 1))
		c.draw_circle(Vector2(9, -15), 1.5, INK)
	c.draw_circle(Vector2(12.3, -9 if sleep else -13), 1.4, Color("e88a9a"))
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

static func deer(c: CanvasItem, at: Vector2, buck: bool, sleep: bool, moving: bool, flash: bool, walk: float, fs: float) -> void:
	c.draw_set_transform(at, 0, Vector2(1, 0.38))
	c.draw_circle(Vector2.ZERO, 20.0, Color(INK, 0.22))
	c.draw_set_transform(at, 0, Vector2(fs, 1))
	var C := Color.WHITE if flash else Color("a46f3f")
	var ly := -8.0 if sleep else -20.0
	var hy := 14.0 if sleep else 0.0
	if not sleep:
		for leg in [[-11.0, 0.0], [-6.0, 2.0], [8.0, 1.0], [13.0, 3.0]]:
			var sw: float = sin(walk + leg[1]) * 4.0 if moving else 0.0
			c.draw_line(Vector2(leg[0], -16), Vector2(leg[0] + sw, 0), INK, 4.5)
			c.draw_line(Vector2(leg[0], -16), Vector2(leg[0] + sw, 0), Color("7d532e"), 2.3)
	SkelArt.oval(c, 0, ly, 16, 8.5, C)
	SkelArt.oval(c, -15, ly - 2, 3, 2.6, Color("f3eee2"))
	SkelArt.poly(c, [[9, ly - 4], [14, -36 + hy], [19, -34 + hy], [15, ly + 2]], C)
	SkelArt.oval(c, 18, -38 + hy, 5.5, 4.6, C)
	SkelArt.oval(c, 23, -36 + hy, 3, 2.4, Color("d9b28a"))
	SkelArt.oval(c, 14, -42 + hy, 2, 4, C)
	if buck:
		for h in [[Vector2(16, -42), Vector2(14, -53), Vector2(10, -51)], [Vector2(20, -42), Vector2(22, -53), Vector2(26, -51)]]:
			var up := Vector2(0, hy)
			for col in [[INK, 3.6], [Color("e8d9b0"), 1.7]]:
				c.draw_line(h[0] + up, h[1] + up, col[0], col[1])
				c.draw_line((h[0] + h[1]) / 2.0 + up, h[2] + up, col[0], col[1])
	if sleep:
		c.draw_line(Vector2(18, -39 + hy), Vector2(21, -39 + hy), INK, 1.4)
	else:
		c.draw_circle(Vector2(19.5, -39 + hy), 1.5, INK)
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
