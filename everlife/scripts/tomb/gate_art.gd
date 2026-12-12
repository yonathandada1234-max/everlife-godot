class_name GateArt
extends RefCounted
## The Ancient Gate's stonework (web drawGate). `slide` 0..1 = how far the stone door has risen.

const INK := Color("2e2418")

static func _p(c: CanvasItem, pts: Array, col: String) -> void:
	SkelArt.poly(c, pts, Color(col))

static func draw(c: CanvasItem, open: bool, slide: float) -> void:
	c.draw_colored_polygon(SkelArt.ell_pts(0, 6, 150, 26), Color(INK, 0.26))
	# stepped platform, main block and pediment
	_p(c, [[-140, 8], [-132, -6], [132, -6], [140, 8]], "9a9488")
	_p(c, [[-128, -6], [-122, -18], [122, -18], [128, -6]], "aaa496")
	_p(c, [[-116, -18], [-116, -126], [116, -126], [116, -18]], "a39d90")
	var line := Color(INK, 0.28)
	for k in 6:
		var y := -108.0 + k * -18.0
		if y >= -126.0:
			c.draw_line(Vector2(-116, y), Vector2(116, y), line, 1.4)
	for r in 6:
		var y0 := -18.0 - r * 18.0
		var x := -116.0 + (22.0 if r % 2 else 0.0)
		while x < 116.0:
			c.draw_line(Vector2(x, y0), Vector2(x, y0 - 18.0), line, 1.4)
			x += 44.0
	_p(c, [[-128, -126], [0, -178], [128, -126]], "958f82")
	_p(c, [[-134, -120], [-134, -130], [134, -130], [134, -120]], "8c8679")
	var carve := Color(INK, 0.55)
	c.draw_polyline(PackedVector2Array([Vector2(-34, -146), Vector2(-16, -149), Vector2(0, -160), Vector2(16, -149), Vector2(34, -146)]), carve, 1.8)
	for s in [[-22, -148, -30, -160], [22, -148, 30, -160], [-12, -153, -16, -166], [12, -153, 16, -166]]:
		c.draw_line(Vector2(s[0], s[1]), Vector2(s[2], s[3]), carve, 1.8)
	c.draw_circle(Vector2(0, -142), 4.0, Color(INK, 0.45))
	# pillars
	for s in [-1.0, 1.0]:
		var x: float = s * 92.0
		_p(c, [[x - 11, -18], [x - 11, -122], [x + 11, -122], [x + 11, -18]], "b3ad9f")
		_p(c, [[x - 15, -122], [x - 15, -130], [x + 15, -130], [x + 15, -122]], "9d9789")
		_p(c, [[x - 14, -18], [x - 14, -24], [x + 14, -24], [x + 14, -18]], "9d9789")
		for dx in [-4.0, 4.0]:
			c.draw_line(Vector2(x + dx, -28), Vector2(x + dx, -118), Color(INK, 0.3), 1.2)
	# the doorway
	var arch := _arch()
	c.draw_colored_polygon(arch, Color("17120d"))
	if open or slide > 0.0:   # a ladder going down
		var wood := Color("5a4632")
		c.draw_line(Vector2(-12, -70), Vector2(-12, -18), wood, 3.0)
		c.draw_line(Vector2(12, -70), Vector2(12, -18), wood, 3.0)
		var y := -62.0
		while y < -18.0:
			c.draw_line(Vector2(-12, y), Vector2(12, y), wood, 3.0)
			y += 10.0
	var rim := arch.duplicate()
	rim.append(rim[0])
	c.draw_polyline(rim, INK, 3.0)
	if slide < 1.0:
		_slab(c, arch, slide * 92.0)
	# cracks, moss and roots
	c.draw_polyline(PackedVector2Array([Vector2(-70, -126), Vector2(-64, -104), Vector2(-70, -92)]), carve, 1.4)
	c.draw_polyline(PackedVector2Array([Vector2(58, -60), Vector2(66, -48), Vector2(62, -34)]), carve, 1.4)
	for m in [[-104, -124, 16, 6], [-60, -128, 12, 5], [76, -127, 18, 6], [110, -30, 8, 14], [-110, -40, 7, 12], [40, -176, 10, 4]]:
		c.draw_colored_polygon(SkelArt.ell_pts(m[0], m[1], m[2], m[3]), Color("7d8b4f"))
	for root in [[Vector2(-118, -90), Vector2(-132, -50), Vector2(-124, -6)], [Vector2(118, -110), Vector2(136, -70), Vector2(126, -8)]]:
		var pts := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			pts.append(root[0].lerp(root[1], t).lerp(root[1].lerp(root[2], t), t))
		c.draw_polyline(pts, Color("5b4430"), 5.0)
		c.draw_polyline(pts, INK, 1.2)

static func _arch() -> PackedVector2Array:
	var arch := PackedVector2Array([Vector2(-36, -18), Vector2(-36, -80)])
	for i in range(1, 9):
		var t := i / 8.0
		arch.append(Vector2(-36, -80).lerp(Vector2(-36, -106), t).lerp(Vector2(-36, -106).lerp(Vector2(0, -108), t), t))
	for i in range(1, 9):
		var t := i / 8.0
		arch.append(Vector2(0, -108).lerp(Vector2(36, -106), t).lerp(Vector2(36, -106).lerp(Vector2(36, -80), t), t))
	arch.append(Vector2(36, -18))
	return arch

## The stone door, lifted by `up` pixels and seen only through the doorway.
static func _slab(c: CanvasItem, arch: PackedVector2Array, up: float) -> void:
	var slab := PackedVector2Array()
	for q in [[-34, -18], [-34, -80], [-24, -100], [0, -106], [24, -100], [34, -80], [34, -18]]:
		slab.append(Vector2(q[0], q[1] - up))
	for part in Geometry2D.intersect_polygons(slab, arch):
		c.draw_colored_polygon(part, Color("8f897c"))
		part.append(part[0])
		c.draw_polyline(part, INK, 2.4)
	var col := Color(INK, 0.5)
	for s in [[0, -30, 0, -64], [0, -56, -10, -66], [-10, -66, -20, -84], [-8, -62, -16, -66], [-14, -72, -24, -74], [0, -56, 10, -66], [10, -66, 20, -84], [8, -62, 16, -66], [14, -72, 24, -74]]:
		var a := Vector2(s[0], s[1] - up)
		var b := Vector2(s[2], s[3] - up)
		if Geometry2D.is_point_in_polygon(a, arch) and Geometry2D.is_point_in_polygon(b, arch):
			c.draw_line(a, b, col, 1.8)
	if Geometry2D.is_point_in_polygon(Vector2(0, -51 - up), arch):
		c.draw_arc(Vector2(0, -44 - up), 7.0, 0, TAU, 16, col, 1.8)
