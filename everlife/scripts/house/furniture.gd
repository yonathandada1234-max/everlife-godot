class_name Furniture
extends Node2D
## One piece standing in the house: "hearth", "table" (with the Crystal), "chest", "enchant", "book" on the floor
## (web drawHearth, drawTable, drawChest, drawET, drawFloorBook).

const INK := HouseArt.INK
var kind := ""

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position, 400.0):
		queue_redraw()   # flames, the Crystal and the Feid glows move

func _p(pts: Array, fill: String, width := 1.6) -> void:
	HouseArt.poly(_batch, pts, Color(fill), width)

## A soft round light.
func _glow(at: Vector2, r: float, col: Color, a: float) -> void:
	for i in 6:
		_batch.draw_circle(at, r * (1.0 - i / 6.0), Color(col, a / 6.0))

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	call("_" + kind, Time.get_ticks_msec() / 1000.0)

func _hearth(t: float) -> void:
	_p([[-58, -14], [58, -14], [58, -160], [-58, -160]], "8d877b")
	HouseArt.bricks(_batch, -58, -160, 58, -14, ["9e988b", "8a8478", "a7a194", "938d80"], 28, 15, 7)
	_batch.draw_rect(Rect2(-58, -160, 116, 146), INK, false, 2.6)
	var mantel := [[-92, 6], [92, 6], [92, -60], [78, -72], [-78, -72], [-92, -60]]
	_p(mantel, "9a9488")
	HouseArt.bricks(_batch, -92, -60, 92, 6, ["a8a294", "948e81", "b1ab9d", "9b9588"], 32, 16, 5)
	var line := PackedVector2Array()
	for q in mantel:
		line.append(Vector2(q[0], q[1]))
	line.append(line[0])
	_batch.draw_polyline(line, INK, 3.0, true)
	var mouth := PackedVector2Array([Vector2(-50, 6)])
	mouth.append_array(HouseArt.curve(Vector2(-50, -30), Vector2(-50, -58), Vector2(0, -60)))
	mouth.append_array(HouseArt.curve(Vector2(0, -60), Vector2(50, -58), Vector2(50, -30)).slice(1))
	mouth.append(Vector2(50, 6))
	_batch.draw_colored_polygon(mouth, Color("1d1612"))
	mouth.append(mouth[0])
	_batch.draw_polyline(mouth, INK, 3.0, true)
	HouseArt.oval(_batch, Vector2(0, 2), 38, 6, Color(0.47, 0.43, 0.39, 0.55))
	for log in [[Vector2(-26, 0), Vector2(18, -8)], [Vector2(-10, -6), Vector2(28, 2)]]:
		_batch.draw_line(log[0], log[1], INK, 7.0)
		_batch.draw_line(log[0], log[1], Color("2e2420"), 4.5)
	_glow(Vector2(0, -14), 62, Color(0.35, 0.63, 1.0), 0.55)
	var flames := [[-22, 26, "2f63c9"], [16, 30, "2f63c9"], [-4, 40, "3d7fe0"], [-14, 30, "5fa8f0"], [10, 34, "5fa8f0"], [0, 24, "bfe6ff"], [-6, 16, "eef8ff"]]
	for k in flames.size():   # the blue Feid fire
		var fx: float = flames[k][0]
		var w := 13.0 if k < 3 else (9.0 if k < 5 else 6.0)
		var sway := sin(t * 7.0 + k * 1.9) * 4.0
		var hh: float = flames[k][1] * (0.85 + sin(t * 9.0 + k * 2.7) * 0.15)
		var f := HouseArt.curve(Vector2(fx - w, 0), Vector2(fx - w * 1.1, -hh * 0.5), Vector2(fx + sway, -hh), 8)
		f.append_array(HouseArt.curve(Vector2(fx + sway, -hh), Vector2(fx + w * 1.1, -hh * 0.5), Vector2(fx + w, 0), 8).slice(1))
		_batch.draw_colored_polygon(f, Color(flames[k][2]))
	for k in 4:
		var ph := fmod(t * 0.9 + k * 0.27, 1.0)
		_batch.draw_circle(Vector2(sin(k * 2.3 + t * 2.0) * 14.0, -10.0 - ph * 50.0), 1.4, Color(0.81, 0.93, 1.0, 1.0 - ph))
	_p([[-104, -72], [104, -72], [104, -86], [-104, -86]], "6b4a2c")
	_batch.draw_line(Vector2(-100, -79), Vector2(100, -79), Color(0.118, 0.078, 0.047, 0.4), 1.2)
	_p([[-60, 8], [60, 8], [66, 20], [-66, 20]], "8a8478")

func _table(t: float) -> void:
	HouseArt.oval(_batch, Vector2(0, 2), 70, 12, Color(0.118, 0.078, 0.047, 0.3))
	for lx in [-52.0, 52.0]:
		_p([[lx - 5, -40], [lx + 5, -40], [lx + 5, 0], [lx - 5, 0]], "5e4128")
	_p([[-64, -58], [64, -58], [64, -36], [-64, -36]], "8f6b45")
	for y in [-51.0, -44.0]:
		_batch.draw_line(Vector2(-64, y), Vector2(64, y), Color(0.157, 0.1, 0.063, 0.45), 1.3)
	_p([[-64, -36], [64, -36], [64, -28], [-64, -28]], "6b4a2c")
	var pu := 0.5 + sin(t * 1.5) * 0.5
	var R0 := 17.0
	var c := Vector2(4, -54)
	var ball := Vector2(c.x, c.y - R0 - 6.0)
	_glow(ball, 80, Color(0.55, 0.745, 1.0), 0.28 + pu * 0.18)
	HouseArt.oval(_batch, c + Vector2(0, 3), 16, 4, Color(0.118, 0.078, 0.047, 0.35))
	_p([[c.x - 14, c.y + 2], [c.x + 14, c.y + 2], [c.x + 10, c.y - 5], [c.x - 10, c.y - 5]], "8a6a3a")
	_p([[c.x - 9, c.y - 5], [c.x + 9, c.y - 5], [c.x + 11, c.y - 10], [c.x - 11, c.y - 10]], "b08a4a")
	_batch.draw_circle(ball, R0, Color("3d4fa0"))
	_batch.draw_circle(ball + Vector2(-1, -1), R0 * 0.82, Color("5d7fd0"))
	_batch.draw_circle(ball + Vector2(-3, -4), R0 * 0.5, Color("9cc8f2"))
	_batch.draw_circle(ball + Vector2(-5, -6), R0 * 0.2, Color("e8f4ff"))
	for k in 3:
		var a := t * (0.7 + k * 0.3) + k * 2.1
		_batch.draw_set_transform(ball + Vector2(cos(a) * 3.0, sin(a * 1.3) * 3.0), a * 0.8, Vector2(1, 0.45))
		_batch.draw_arc(Vector2.ZERO, R0 * 0.62, 0, 4.2, 16, Color(Color(["ffffff", "c9b6ff", "bfe6ff"][k]), 0.55), 2.4 - k * 0.5)
		_batch.draw_set_transform(Vector2.ZERO)
	_batch.draw_circle(ball + Vector2(sin(t * 0.9) * 3.0, cos(t * 1.1) * 2.0), 4.0 + pu * 1.5, Color(1, 1, 1, 0.25 + pu * 0.3))
	_batch.draw_arc(ball, R0, 0, TAU, 32, INK, 2.4, true)
	_batch.draw_arc(ball, R0 - 4.0, 3.5, 4.4, 8, Color(1, 1, 1, 0.85), 2.4, true)
	_batch.draw_circle(ball + Vector2(7, 7), 1.6, Color(1, 1, 1, 0.9))
	_p([[c.x - 12, c.y - 9], [c.x - 6, c.y - 14], [c.x - 3, c.y - 9]], "b08a4a")
	_p([[c.x + 12, c.y - 9], [c.x + 6, c.y - 14], [c.x + 3, c.y - 9]], "b08a4a")

func _chest(t: float) -> void:
	var pu := 0.5 + sin(t * 2.0) * 0.5
	HouseArt.oval(_batch, Vector2(0, 3), 46, 9, Color(0.118, 0.078, 0.047, 0.3))
	_glow(Vector2(0, -24), 70, Color(0.667, 0.55, 1.0), 0.18 + pu * 0.12)
	_p([[-40, 0], [40, 0], [40, -30], [-40, -30]], "7a5232")
	_batch.draw_line(Vector2(-40, -15), Vector2(40, -15), Color(0.157, 0.1, 0.063, 0.5), 1.4)
	_p([[-42, -30], [42, -30], [38, -50], [-38, -50]], "8f6b45")
	_p([[-38, -50], [38, -50], [30, -58], [-30, -58]], "a07a50")
	for bx in [-28.0, 28.0]:
		_p([[bx - 4, 0], [bx + 4, 0], [bx + 4, -30], [bx + 3, -50], [bx + 2, -58], [bx - 2, -58], [bx - 3, -50], [bx - 4, -30]], "4a4440")
	_p([[-6, -36], [6, -36], [6, -22], [-6, -22]], "c9a24a")
	_batch.draw_circle(Vector2(0, -30), 1.8, INK)
	var rune := Color(0.788, 0.714, 1.0, 0.55 + pu * 0.45)
	for sx in [-16.0, 16.0]:
		_batch.draw_polyline(PackedVector2Array([Vector2(sx - 4, -10), Vector2(sx, -20), Vector2(sx + 4, -10)]), rune, 1.8)
		_batch.draw_line(Vector2(sx - 3, -14), Vector2(sx + 3, -14), rune, 1.8)

func _enchant(t: float) -> void:
	HouseArt.oval(_batch, Vector2(0, 6), 66, 14, Color(INK, 0.28))
	for s in [-1.0, 1.0]:
		_p([[s * 44 - 10, 4], [s * 44 - 12, -26], [s * 44 + 12, -26], [s * 44 + 10, 4]], "8f8a7f")
		_batch.draw_line(Vector2(s * 44 - 8, -12), Vector2(s * 44 + 8, -14), Color(INK, 0.35), 1.4)
	_p([[-60, -26], [-56, -44], [56, -44], [60, -26]], "7a5638")
	_p([[-56, -44], [-48, -54], [48, -54], [56, -44]], "9a7048")
	for y in [-48.0, -38.0, -31.0]:
		_batch.draw_line(Vector2(-52, y), Vector2(52, y), Color(INK, 0.4), 1.3)
	var carve := Color(0.69, 0.59, 1.0, 0.55 + 0.25 * sin(t * 2.0))
	_batch.draw_polyline(PackedVector2Array([Vector2(-30, -35), Vector2(-22, -30), Vector2(-14, -35)]), carve, 2.0)
	_batch.draw_polyline(PackedVector2Array([Vector2(14, -35), Vector2(22, -30), Vector2(30, -35)]), carve, 2.0)
	_batch.draw_arc(Vector2(0, -33), 4.0, 0, TAU, 12, carve, 2.0)
	_p([[-14, -54], [-10, -62], [10, -62], [14, -54]], "a39d90")
	HouseArt.oval(_batch, Vector2(0, -61), 9, 2.5, Color(0.608, 0.486, 0.94, 0.5))
	for q in [[-38, -56, "9a968a"], [-28, -58, "7d6f62"], [30, -57, "8e8a80"], [40, -55, "a8957f"]]:
		HouseArt.oval(_batch, Vector2(q[0], q[1]), 5.6, 4.2, INK)
		HouseArt.oval(_batch, Vector2(q[0], q[1]), 4.4, 3.0, Color(q[2]))
	for i in 4:
		var rise := fmod(t * 14.0 + i * 9.0, 26.0)
		_batch.draw_circle(Vector2(sin(t * 1.3 + i * 1.6) * 8.0, -70.0 - rise), 2.4, Color(0.667, 0.59, 1.0, 0.35 * (1.0 - rise / 26.0)))

func _book(t: float) -> void:
	HouseArt.oval(_batch, Vector2(2, 3), 20, 6, Color(0.118, 0.078, 0.047, 0.3))
	_batch.draw_set_transform(Vector2.ZERO, -0.22)
	_p([[-16, -12], [16, -12], [16, 8], [-16, 8]], "efe2c0")
	_p([[-18, -15], [14, -15], [14, 6], [-18, 6]], "7a3b2e")
	_p([[-18, -15], [-12, -15], [-12, 6], [-18, 6]], "5e2a20")
	_batch.draw_rect(Rect2(9, -14, 4, 4), Color("d9b45a"))
	_batch.draw_rect(Rect2(9, 1, 4, 4), Color("d9b45a"))
	_batch.draw_rect(Rect2(-6, -10, 14, 10), Color("d9b45a"), false, 1.3)
	var a := fmod(t * 0.6, 2.4)
	if a < 1.0:
		var s := sin(a * PI) * 3.0
		if s > 0.2:
			_batch.draw_line(Vector2(8 - s * 2, -22), Vector2(8 + s * 2, -22), Color("fff7dc"), 1.4)
			_batch.draw_line(Vector2(8, -22 - s * 2), Vector2(8, -22 + s * 2), Color("fff7dc"), 1.4)
