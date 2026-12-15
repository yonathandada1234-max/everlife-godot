class_name RoomShell
extends Node2D
## Walls and floor of the house inside (web drawRoom), or the low front wall with the doorway (drawFrontWall).

const INK := HouseArt.INK
var front := false

func _process(_dt: float) -> void:
	if front and ViewUtil.near_view(self, House.DOOR, 700.0):
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var x0 := House.X0 + 24.0
	var x1 := House.X0 + House.W - 24.0
	var H := House.H
	var door := House.DOOR.x
	if front:
		_front(x0, x1, H, door)
		return
	_batch.draw_rect(Rect2(House.X0 - 600, -500, House.W + 1200, H + 1000), Color("120d0a"))
	HouseArt.poly(_batch, [[x0, -70], [x1, -70], [x1, 88], [x0, 88]], Color("a9947a"))
	HouseArt.bricks(_batch, x0, -70, x1, 88, ["8e4f38", "84482f", "7a4129", "955741", "8a4c35"], 26, 11, 5)
	var dark := Color(0.07, 0.047, 0.031, 0.55)
	_batch.draw_polygon(PackedVector2Array([Vector2(x0, -70), Vector2(x1, -70), Vector2(x1, 88), Vector2(x0, 88)]), PackedColorArray([dark, dark, Color(dark, 0), Color(dark, 0)]))
	for bx in [x0 + 60.0, x1 - 60.0]:
		HouseArt.poly(_batch, [[bx - 9, -70], [bx + 9, -70], [bx + 9, 88], [bx - 9, 88]], Color("5e4128"))
	HouseArt.poly(_batch, [[x0, -78], [x1, -78], [x1, -64], [x0, -64]], Color("5e4128"))
	HouseArt.poly(_batch, [[x0, 88], [x1, 88], [x1, H], [x0, H]], Color("7a5636"))
	var r := 0
	var y := 88.0
	while y < H:   # floorboards
		_batch.draw_rect(Rect2(x0, y, x1 - x0, minf(26.0, H - y)), Color("82603d" if r % 2 else "765332"))
		_batch.draw_line(Vector2(x0, y), Vector2(x1, y), Color(0.157, 0.1, 0.063, 0.6), 1.6)
		var x := x0 + (r * 97) % 140
		while x < x1:
			_batch.draw_line(Vector2(x, y), Vector2(x, minf(y + 26.0, H)), Color(0.157, 0.1, 0.063, 0.6), 1.6)
			for ny in [6.0, 18.0]:
				if x + 8 < x1 and y + ny + 2 < H:
					_batch.draw_rect(Rect2(x + 6, y + ny, 2, 2), Color(0.118, 0.078, 0.047, 0.5))
			x += 170 + (r % 3) * 20
		for k in 4:
			var gx := x0 + float((r * 53 + k * 131) % int(x1 - x0 - 70))
			var dy := (k % 2) * 8.0
			if y + 16 < H:
				_batch.draw_polyline(HouseArt.curve(Vector2(gx, y + 8 + dy), Vector2(gx + 30, y + 6 + dy), Vector2(gx + 60, y + 9 + dy), 6), Color(0.157, 0.1, 0.063, 0.18), 1.0)
		r += 1
		y += 26.0
	_batch.draw_rect(Rect2(x0, 88, x1 - x0, 10), Color(0.118, 0.078, 0.047, 0.35))
	var lit := Color(1.0, 0.925, 0.706, 0.2)   # light from the doorway
	_batch.draw_polygon(PackedVector2Array([Vector2(door - 30, H), Vector2(door + 30, H), Vector2(door + 80, H - 210), Vector2(door - 80, H - 210)]), PackedColorArray([lit, lit, Color(lit, 0), Color(lit, 0)]))
	_batch.draw_rect(Rect2(x0, -70, x1 - x0, H + 70), INK, false, 3.0)
	for sx in [x0, x1 - 16.0]:
		_batch.draw_rect(Rect2(sx, -70, 16, H + 70), Color(0.07, 0.047, 0.031, 0.35))

func _front(x0: float, x1: float, H: float, door: float) -> void:
	var y := H - 12.0
	for seg in [[x0, door - 32.0], [door + 32.0, x1]]:
		var a: float = seg[0]
		var b: float = seg[1]
		HouseArt.poly(_batch, [[a, y], [b, y], [b, H + 14], [a, H + 14]], Color("9c8a70"))
		HouseArt.bricks(_batch, a, y, b, H + 14, ["8e4f38", "7a4129", "955741"], 26, 13, 7)
		_batch.draw_rect(Rect2(a, y, b - a, 26), INK, false, 2.6)
	var t := Time.get_ticks_msec() / 1000.0
	_batch.draw_rect(Rect2(door - 30, H + 2, 60, 12), Color(0.941, 0.886, 0.69, 0.75))
	for k in 7:
		var ph := fmod(t * 0.05 + k * 0.137, 1.0)
		var px := door - 50.0 + float((k * 37) % 100) + sin(t * 0.6 + k) * 8.0
		_batch.draw_circle(Vector2(px, H - 20.0 - ph * 190.0), 1.3, Color(1.0, 0.957, 0.824, 0.55 * sin(ph * PI) * 0.7))
