class_name CaveFloor
extends Node2D
## The floor and rock of the cave (web caveFC). Thousands of small shapes, so it is painted once into a
## picture and shown as one sprite. The "random" numbers are the web's, so every pebble is where it was.

const TILT := 0.78
const ROCK := Color("463d35")
const BONES := [Color("d8cfb4"), Color("cbc1a4"), Color("e2dac2")]
const DARK := Color("1d1612")

var _sd := 91
var _c: Node2D   # what is being painted on

func _ready() -> void:
	var void_rect := Polygon2D.new()
	void_rect.color = Color("0b0908")
	void_rect.polygon = PackedVector2Array([Vector2(Cave.X0 - 2000, -1500), Vector2(Cave.X0 + 3000, -1500),
			Vector2(Cave.X0 + 3000, 4000), Vector2(Cave.X0 - 2000, 4000)])
	add_child(void_rect)
	var view := SubViewport.new()
	view.size = Vector2i(int(Cave.W), int(Cave.H))
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var painter := Node2D.new()
	painter.draw.connect(_paint.bind(painter))
	view.add_child(painter)
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.position = Vector2(Cave.X0, 0)
	sprite.texture = view.get_texture()
	add_child(sprite)

func _rr() -> float:
	_sd = _sd * 16807 % 2147483647
	return _sd / 2147483647.0

func _walk(x: float, y: float, m: float) -> bool:
	return Cave.walk(Vector2(Cave.X0 + x, y), m)

## The tunnel and chamber, `m` px fatter (or thinner) than the floor.
func _shape(m: float, col: Color) -> void:
	var off := Vector2(-Cave.X0, 0)
	for i in Cave.PTS.size() - 1:
		_c.draw_line(Cave.PTS[i] + off, Cave.PTS[i + 1] + off, col, 2.0 * (Cave.TW + m))
	for p in Cave.PTS:
		_c.draw_circle(p + off, Cave.TW + m, col)
	_c.draw_colored_polygon(SkelArt.ell_pts(Cave.CENTER.x - Cave.X0, Cave.CENTER.y, Cave.RX + m, Cave.RY + m * TILT), col)

func _bone(px: float, py: float, a: float, l: float, w: float) -> void:
	var e := Vector2(cos(a) * l / 2.0, sin(a) * l / 2.0 * 0.8)
	var at := Vector2(px, py)
	_c.draw_line(at - e, at + e, DARK, w + 2.4)
	var col: Color = BONES[int(_rr() * 3.0)]
	_c.draw_line(at - e, at + e, col, w)
	for sgn in [-1.0, 1.0]:
		for o in [-1.0, 1.0]:
			var k: Vector2 = at + e * sgn + Vector2(-sin(a) * o * w * 0.45, cos(a) * o * w * 0.4)
			_c.draw_circle(k, w * 0.55 + 0.6, DARK)
			_c.draw_circle(k, w * 0.55 - 0.6, col)

func _skull(px: float, py: float, sz: float) -> void:
	var col: Color = BONES[int(_rr() * 3.0)]
	_c.draw_colored_polygon(SkelArt.ell_pts(px, py, sz + 0.8, sz * 0.85 + 0.8), DARK)
	_c.draw_colored_polygon(SkelArt.ell_pts(px, py, sz - 0.8, sz * 0.85 - 0.8), col)
	var jaw := Rect2(px - sz * 0.45, py + sz * 0.5, sz * 0.9, sz * 0.45)
	_c.draw_rect(jaw, col)
	_c.draw_rect(jaw, DARK, false, 1.6)
	_c.draw_circle(Vector2(px - sz * 0.38, py), sz * 0.26, DARK)
	_c.draw_circle(Vector2(px + sz * 0.38, py), sz * 0.26, DARK)

func _paint(c: Node2D) -> void:
	_c = c
	_sd = 91
	c.draw_rect(Rect2(0, 0, Cave.W, Cave.H), Color("0b0908"))
	_shape(60, Color("211c19"))
	_shape(34, Color("2c2622"))
	var stone := [Color("3b3430"), Color("453d37"), Color("332d29"), Color("4d443d")]
	for i in 1400:
		var px := _rr() * Cave.W
		var py := _rr() * Cave.H
		if _walk(px, py, 2) or not _walk(px, py, -58):
			continue
		var r0 := 8.0 + _rr() * 18.0
		var n := 6 + int(_rr() * 3.0)
		var pts := PackedVector2Array()
		for k in n:
			var a := float(k) / n * TAU
			var rk := r0 * (0.75 + _rr() * 0.35)
			pts.append(Vector2(px + cos(a) * rk, py + sin(a) * rk * 0.8))
		c.draw_colored_polygon(pts, stone[i % 4])
		pts.append(pts[0])
		c.draw_polyline(pts, Color(20 / 255.0, 15 / 255.0, 12 / 255.0, 0.8), 1.6)
	_shape(5, Color("16110d"))
	_shape(0, ROCK)
	_shape(-34, ROCK.lerp(Color("4f453c"), 0.55))
	for i in 2600:
		var px := _rr() * Cave.W
		var py := _rr() * Cave.H
		if not _walk(px, py, 6):
			continue
		var col := Color(25 / 255.0, 18 / 255.0, 14 / 255.0, 0.22) if _rr() < 0.5 else Color(120 / 255.0, 105 / 255.0, 90 / 255.0, 0.12)
		var rx := 2.0 + _rr() * 9.0
		var ry := 1.5 + _rr() * 4.0
		c.draw_colored_polygon(SkelArt.ell_pts(px, py, rx, ry), col)
	for i in 160:
		var px := _rr() * Cave.W
		var py := _rr() * Cave.H
		if not _walk(px, py, 14):
			continue
		var crack := PackedVector2Array([Vector2(px, py)])
		var q := Vector2(px, py)
		for k in 3:
			q.x += (_rr() - 0.5) * 26.0
			q.y += (_rr() - 0.3) * 12.0
			crack.append(q)
		c.draw_polyline(crack, Color(20 / 255.0, 15 / 255.0, 12 / 255.0, 0.45), 1.4)
	for i in 1800:
		var px := _rr() * Cave.W
		var py := _rr() * Cave.H
		if not _walk(px, py, 16):
			continue
		var near := false
		for j in Cave.CORPSES.size():
			if Vector2(Cave.X0 + px, py).distance_to(Cave.corpse_at(j)) < 80.0:
				near = true
		if near:
			continue
		var k := _rr()
		if k < 0.45:
			var a := _rr() * TAU
			var l := 8.0 + _rr() * 12.0
			var w := 2.0 + _rr() * 1.6
			_bone(px, py, a, l, w)
		elif k < 0.7:
			var a := _rr() * TAU
			var sz := 4.0 + _rr() * 5.0
			c.draw_arc(Vector2(px, py), sz, a, a + 2.2, 10, DARK, 3.6)
			c.draw_arc(Vector2(px, py), sz, a, a + 2.2, 10, BONES[0], 1.8)
		elif k < 0.82:
			_skull(px, py, 4.0 + _rr() * 3.0)
		else:
			var col: Color = BONES[int(_rr() * 3.0)]
			var rx := 1.5 + _rr() * 2.5
			var ry := 1.0 + _rr() * 1.5
			var rot := _rr() * 3.0
			var oval := Transform2D(rot, Vector2(px, py)) * SkelArt.ell_pts(0, 0, rx, ry)
			c.draw_colored_polygon(oval, col)
	for i in 26:
		var px := Cave.CENTER.x - Cave.X0 + (_rr() - 0.5) * Cave.RX * 1.6
		var py := Cave.CENTER.y + (_rr() - 0.5) * Cave.RY * 1.6
		if not Cave.in_chamber(Vector2(Cave.X0 + px, py), 40):
			continue
		for k in 7:
			var x := px + (_rr() - 0.5) * 22.0
			var y := py + (_rr() - 0.5) * 12.0
			var a := _rr() * TAU
			var l := 10.0 + _rr() * 10.0
			_bone(x, y, a, l, 2.4)
		_skull(px + 4, py - 6, 5.5)
	var exit: Vector2 = Cave.PTS[0] + Vector2(-Cave.X0, 40)   # daylight from outside
	for i in 16:
		c.draw_circle(exit, 170.0 - i * 10.0, Color(220 / 255.0, 230 / 255.0, 190 / 255.0, 0.55 / 16.0))
