class_name MapArt
extends RefCounted
## The drawing on the old map (web buildWM), in its own 1000x560 coordinates.

const INK := Color("3a2a18")
const PAPER := Color("efe0b6")

## Web wmBlob(): a wobbly closed shape, the same every time for the same seed.
static func blob(cx: float, cy: float, rx: float, ry: float, seed_n: int, n := 28, wob := 0.12) -> PackedVector2Array:
	var s := seed_n
	var pts := []
	for i in n:
		var a := float(i) / n * 6.283
		s = (s * 16807) % 2147483647
		var k := 1.0 + (float(s) / 2147483647.0 - 0.5) * wob * 2.0 + sin(a * 3.0 + seed_n) * wob * 0.5
		pts.append(Vector2(cx + cos(a) * rx * k, cy + sin(a) * ry * k))
	var out := PackedVector2Array()
	for i in n:
		var p: Vector2 = pts[i]
		var from: Vector2 = (pts[(i + n - 1) % n] + p) / 2.0
		var to: Vector2 = (p + pts[(i + 1) % n]) / 2.0
		for j in 4:
			var t := j / 4.0
			out.append(from.lerp(p, t).lerp(p.lerp(to, t), t))
	return out

static func _shape(c: CanvasItem, pts: PackedVector2Array, fill: Color, width := 0.0, line := INK) -> void:
	if fill.a > 0.0:
		c.draw_colored_polygon(pts, fill)
	if width > 0.0:
		var p := pts.duplicate()
		p.append(pts[0])
		c.draw_polyline(p, line, width, true)

static func _tri(c: CanvasItem, pts: Array, fill: Color, width: float) -> void:
	_shape(c, PackedVector2Array(pts), fill, width)

static func _text(c: CanvasItem, font: Font, at: Vector2, text: String, size: int, halo := false) -> void:
	var p := at - Vector2(200, 0)
	if halo:
		c.draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_CENTER, 400, size, 5, PAPER)
	c.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_CENTER, 400, size, INK)

static func _tree(c: CanvasItem, x: float, y: float, col: Color, snow := false) -> void:
	_tri(c, [Vector2(x - 8, y + 6), Vector2(x, y - 12), Vector2(x + 8, y + 6)], col, 1.8)
	if snow:
		_tri(c, [Vector2(x - 4, y - 3), Vector2(x, y - 12), Vector2(x + 4, y - 3)], Color("f6f8f8"), 0.0)
	c.draw_line(Vector2(x, y + 6), Vector2(x, y + 10), INK, 2.0)

static func _glyph(c: CanvasItem, k: String, x: float, y: float) -> void:
	match k:
		"peaks":
			_tri(c, [Vector2(x - 18, y + 12), Vector2(x, y - 16), Vector2(x + 18, y + 12)], Color("b9b2a0", 0.5), 2.4)
		"frost":
			for l in [[-11, 0, 11, 0], [-6, -10, 6, 10], [6, -10, -6, 10]]:
				c.draw_line(Vector2(x + l[0], y + l[1]), Vector2(x + l[2], y + l[3]), Color("7d8fa0", 0.5), 2.6)
		"sands":
			for d in [-22.0, 0.0]:
				c.draw_arc(Vector2(x + d + 11, y + 6), 11.0, PI, TAU, 10, Color("a88b4c", 0.5), 2.8)
		"marsh":
			for l in [[0, -3], [7, 9]]:
				c.draw_line(Vector2(x + l[0], y + 10), Vector2(x + l[1], y - 8), Color("6d7a4c", 0.5), 2.4)
		"isles":
			c.draw_arc(Vector2(x, y + 8), 9.0, PI, TAU, 10, Color(INK, 0.5), 2.0)

## here: the region the player is in; open: which regions are discovered; picked: the tapped one.
static func draw(c: CanvasItem, here: String, open: Array, picked: String) -> void:
	var R: Dictionary = GameData.of("world_map")["regions"]
	var page := blob(500, 280, 505, 290, 7, 46, 0.045)
	_shape(c, page, Color("e0c792"))
	_shape(c, blob(500, 280, 430, 240, 7, 46, 0.045), Color("f1e2bb", 0.6))
	_shape(c, page, Color(0, 0, 0, 0), 16.0, Color("6b4a22", 0.28))
	_shape(c, page, Color(0, 0, 0, 0), 4.0)
	_shape(c, blob(500, 282, 468, 252, 11, 36, 0.03), Color("b9c7ad", 0.75))
	for p in [[120, 110], [180, 500], [820, 90], [900, 470], [620, 520], [90, 300], [760, 520], [300, 60]]:
		c.draw_arc(Vector2(p[0] + 8, p[1] + 3), 8.0, PI + 0.4, TAU - 0.4, 8, Color("6d8577"), 2.4)
		c.draw_arc(Vector2(p[0] + 24, p[1] - 3), 8.0, 0.4, PI - 0.4, 8, Color("6d8577"), 2.4)
	_shape(c, blob(455, 288, 360, 214, 23, 40, 0.09), Color("e2cc96"), 3.5)
	var I: Dictionary = R["isles"]
	_shape(c, blob(I["cx"], I["cy"], I["rx"], I["ry"], 31, 20, 0.18), Color("e2cc96"), 3.0)
	_shape(c, blob(I["cx"] - 70, I["cy"] + 58, 24, 17, 37, 14, 0.2), Color("e2cc96"), 2.6)
	var F: Dictionary = R["forest"]
	_roads(c, R, Vector2(F["cx"], F["cy"]), open)
	for k in R:
		if k != "forest":
			_land(c, k, R[k], k in open, picked == k)
	_forest(c, F, picked == "forest")
	var H: Dictionary = R[here]
	var pin := Vector2(H["cx"] + 20, H["cy"] - 6)
	_shape(c, PackedVector2Array([pin, pin + Vector2(-9, -14), pin + Vector2(-11, -27), pin + Vector2(-6, -34), pin + Vector2(0, -36),
		pin + Vector2(6, -34), pin + Vector2(11, -27), pin + Vector2(9, -14)]), Color("b8402f"), 2.6)
	c.draw_circle(pin + Vector2(0, -24), 5.0, PAPER)
	_decor(c)

## The dashed roads out of the forest.
static func _roads(c: CanvasItem, R: Dictionary, from: Vector2, open: Array) -> void:
	for k in R:
		if k == "forest":
			continue
		var to := Vector2(R[k]["cx"], R[k]["cy"])
		var mid := (from + to) / 2.0 + Vector2((to.y - from.y) * 0.18, -(to.x - from.x) * 0.12)
		var on: bool = k in open
		var col := Color("8a3a2a", 0.85) if on else Color(INK, 0.5)
		for j in range(0, 20, 2):
			var a := j / 20.0
			var b := (j + (1.3 if on else 0.6)) / 20.0
			c.draw_line(from.lerp(mid, a).lerp(mid.lerp(to, a), a), from.lerp(mid, b).lerp(mid.lerp(to, b), b), col, 3.4 if on else 2.6, true)

static func _land(c: CanvasItem, k: String, r: Dictionary, on: bool, picked: bool) -> void:
	var isle: bool = r.get("isle", false)
	var shape := blob(r["cx"], r["cy"], r["rx"], r["ry"], 31, 20, 0.18) if isle else blob(r["cx"], r["cy"], r["rx"], r["ry"], k.length() * 13 + 5, 26, 0.14)
	if not isle:
		_shape(c, shape, Color(String(r["col"])), 3.0 if on else 2.6)
	var at := Vector2(r["cx"], r["cy"])
	if on and k == "frost":
		_frost(c, at)
	else:
		for d in [[-0.4, -0.1], [0.1, -0.25], [0.35, 0.15], [-0.15, 0.3]]:
			_glyph(c, k, at.x + d[0] * r["rx"], at.y + d[1] * r["ry"])
		_shape(c, shape, Color("eadbb4", 0.55))   # fog
		c.draw_circle(at, 17.0, PAPER)
		c.draw_arc(at, 17.0, 0, TAU, 24, INK, 2.6, true)
		_text(c, MenuStyle.FONT_TEXT, at + Vector2(0, 8), "?", 24)
	if picked:
		_shape(c, shape, Color(1, 1, 1, 0.18), 3.0, Color("8a3a2a"))
	if on:
		_text(c, MenuStyle.FONT_TITLE, at + Vector2(0, r["ry"] + 30), r["n"], 30, true)

static func _frost(c: CanvasItem, at: Vector2) -> void:
	for d in [[-50, -18], [-22, -30], [-35, 12], [-5, 0], [15, 24], [-58, 20], [10, -26]]:
		_tree(c, at.x + d[0], at.y + d[1], Color("56785f"), true)
	var line := PackedVector2Array()
	for d in [[38, -52], [56, -30], [46, -12], [66, 8], [50, 30], [70, 52]]:
		line.append(at + Vector2(d[0], d[1]))
	c.draw_polyline(line, INK, 3.0, true)
	for dy in [-34.0, -2.0, 30.0]:
		_tri(c, [at + Vector2(46, dy + 12), at + Vector2(62, dy - 10), at + Vector2(80, dy + 12)], Color("a7adb4"), 2.0)
		_tri(c, [at + Vector2(56, dy - 2), at + Vector2(62, dy - 10), at + Vector2(68, dy - 2)], Color("f6f8f8"), 0.0)

static func _forest(c: CanvasItem, F: Dictionary, picked: bool) -> void:
	var x: float = F["cx"]
	var y: float = F["cy"]
	_shape(c, blob(x, y, F["rx"], F["ry"], 99, 30, 0.12), Color(String(F["col"])).lightened(0.12 if picked else 0.0), 3.0)
	var river := PackedVector2Array([Vector2(x - 62, y - 62), Vector2(x - 56, y - 48), Vector2(x - 58, y - 28), Vector2(x - 64, y), Vector2(x - 62, y + 24), Vector2(x - 60, y + 62)])
	c.draw_polyline(river, Color("5f8f90"), 5.0, true)
	_shape(c, SkelArt.ell_pts(x - 28, y - 30, 13, 8), Color("6fa09d"), 2.0)
	c.draw_arc(Vector2(x - 72, y + 8), 12.0, PI, TAU, 12, INK, 2.2)
	for d in [[-5, -40], [30, -34], [55, -10], [10, -8], [40, 22], [-2, 30], [70, 28], [25, 50], [-38, 40], [60, -40], [-20, 8]]:
		_tree(c, x + d[0], y + d[1], Color("5d8a3e"))
	_text(c, MenuStyle.FONT_TITLE, Vector2(x, y + F["ry"] + 30), F["n"], 30, true)

static func _decor(c: CanvasItem) -> void:
	for s in [[160, 140, 70], [820, 420, 90], [560, 480, 50], [300, 200, 40], [880, 140, 60], [90, 430, 55]]:
		for k in [1.0, 0.65, 0.35]:
			c.draw_circle(Vector2(s[0], s[1]), s[2] * k, Color("8a6530", 0.05))
	for x in [333.0, 667.0]:
		c.draw_line(Vector2(x, 8), Vector2(x, 552), Color("6b4a22", 0.18), 2.0)
	c.draw_line(Vector2(8, 282), Vector2(992, 278), Color("6b4a22", 0.18), 2.0)
	var o := Vector2(70, 62)
	var ribbon := PackedVector2Array()
	for p in [[-10, -26], [250, -26], [236, 0], [250, 26], [-10, 26], [4, 0]]:
		ribbon.append(o + Vector2(p[0], p[1]))
	_shape(c, ribbon, Color("c9923a"), 3.5)
	_text(c, MenuStyle.FONT_TITLE, o + Vector2(120, 13), "Everlife", 42)
	var m := Vector2(905, 470)
	c.draw_circle(m, 34.0, Color(PAPER, 0.9))
	c.draw_arc(m, 34.0, 0, TAU, 32, INK, 2.6, true)
	var star := PackedVector2Array()
	for p in [[0, -30], [7, -7], [30, 0], [7, 7], [0, 30], [-7, 7], [-30, 0], [-7, -7]]:
		star.append(m + Vector2(p[0], p[1]))
	_shape(c, star, Color("e2cc96"), 2.2)
	_tri(c, [m + Vector2(0, -30), m + Vector2(7, -7), m, m + Vector2(-7, -7)], Color("b8402f"), 2.0)
	_text(c, MenuStyle.FONT_TEXT, m + Vector2(0, -38), "N", 20)
