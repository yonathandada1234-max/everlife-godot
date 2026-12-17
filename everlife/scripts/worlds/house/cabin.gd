class_name Cabin
extends Node2D
## The house in the north-east of the forest, seen from outside (web drawCabin). Its door is handled by House.

const INK := HouseArt.INK
const BW := 104.0
const WT := -100.0
const RY := -186.0

func _ready() -> void:
	scale = Vector2(0.86, 0.86)

func _p(pts: Array, fill: String, width := 1.6) -> void:
	HouseArt.poly(_batch, pts, Color(fill), width)

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.soft = true   # drawn once and kept
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	HouseArt.oval(_batch, Vector2(8, 4), 132, 24, Color(INK, 0.24))
	_p([[-BW, 0], [-BW, WT], [BW, WT], [BW, 0]], "cdb592")
	HouseArt.bricks(_batch, -BW, WT, BW, 0, ["b4654a", "a65a40", "9b5139", "bd7155", "a96046", "8f4a34"], 24, 10, 3)
	HouseArt.oval(_batch, Vector2(-70, -30), 16, 24, Color(0.235, 0.157, 0.118, 0.18))
	HouseArt.oval(_batch, Vector2(80, -62), 10, 18, Color(0.235, 0.157, 0.118, 0.18))
	_batch.draw_polyline(PackedVector2Array([Vector2(-40, -104), Vector2(-36, -92), Vector2(-40, -84), Vector2(-34, -74)]), Color(INK, 0.55), 1.4)
	_batch.draw_polyline(PackedVector2Array([Vector2(62, -20), Vector2(66, -10), Vector2(62, 0)]), Color(INK, 0.55), 1.4)
	for m in [[-96, -4, 10], [-82, -2, 7], [92, -3, 9], [40, -1, 6], [-30, -2, 5]]:
		HouseArt.oval(_batch, Vector2(m[0], m[1]), m[2], m[2] * 0.55, Color("6f8c45"))
	_batch.draw_rect(Rect2(-BW, WT, BW * 2, -WT), INK, false, 3.0)
	for s in [-1.0, 1.0]:   # windows and shutters
		var wx: float = s * 64.0
		_p([[wx - 17, -74], [wx + 17, -74], [wx + 17, -42], [wx - 17, -42]], "2f3a3c")
		_batch.draw_colored_polygon(PackedVector2Array([Vector2(wx - 13, -70), Vector2(wx - 3, -70), Vector2(wx - 13, -56)]), Color(0.667, 0.784, 0.824, 0.28))
		_batch.draw_line(Vector2(wx, -74), Vector2(wx, -42), Color("6b4a2c"), 3.0)
		_batch.draw_line(Vector2(wx - 17, -58), Vector2(wx + 17, -58), Color("6b4a2c"), 3.0)
		_batch.draw_rect(Rect2(wx - 17, -74, 34, 32), INK, false, 2.4)
		_p([[wx - 17, -40], [wx + 17, -40], [wx + 20, -35], [wx - 20, -35]], "8a6a44")
		_batch.draw_set_transform(Vector2(wx + s * 19.0, -74), 0.18 if s > 0 else 0.0)
		_p([[0, 0], [s * 12, 0], [s * 12, 32], [0, 32]], "6e5a3a")
		for dx in [4.0, 8.0]:
			_batch.draw_line(Vector2(s * dx, 2), Vector2(s * dx, 30), Color(INK, 0.5), 1.2)
		_batch.draw_set_transform(Vector2.ZERO)
	_p([[-26, 6], [26, 6], [22, 0], [-22, 0]], "9a968a")   # the door
	_p([[-24, 0], [-24, -60], [-18, -68], [18, -68], [24, -60], [24, 0]], "5a3b22")
	_p([[-19, 0], [-19, -58], [-14, -63], [14, -63], [19, -58], [19, 0]], "7a5232")
	for x in [-9.5, 0.0, 9.5]:
		_batch.draw_line(Vector2(x, -62), Vector2(x, -1), Color(INK, 0.55), 1.4)
	for y in [-50.0, -14.0]:
		_batch.draw_rect(Rect2(-19, y, 22, 4.5), Color("2b2622"))
		_batch.draw_rect(Rect2(-19, y, 22, 4.5), INK, false, 1.2)
	_p([[9, -36], [15, -36], [15, -22], [9, -22]], "a88a4a")
	_batch.draw_circle(Vector2(12, -31.5), 1.7, INK)
	_batch.draw_rect(Rect2(11.3, -31, 1.4, 5), INK)
	# roof and chimney
	_p([[-BW + 4, RY + 10], [50, RY + 10], [50, RY - 36], [74, RY - 36], [74, RY + 10], [BW - 4, RY + 10], [BW + 20, WT + 12], [-BW - 20, WT + 12]], "7a3a2a")
	HouseArt.bricks(_batch, 50, RY - 36, 74, RY + 8, ["a65a40", "8f4a34", "b4654a"], 12, 7, 9)
	_batch.draw_rect(Rect2(50, RY - 36, 24, 44), INK, false, 2.6)
	_p([[46, RY - 42], [78, RY - 42], [78, RY - 35], [46, RY - 35]], "6b665c")
	var roof := PackedVector2Array([Vector2(-BW - 20, WT + 12), Vector2(BW + 20, WT + 12), Vector2(BW - 4, RY + 10), Vector2(-BW + 4, RY + 10)])
	var tiles := ["c4503a", "b4452f", "a83e2b", "bc4a33", "9e3a28", "c85a42"]
	for r in 10:   # roof tiles, kept inside the sloping sides
		var y := WT + 12.0 - r * 10.6
		var half := lerpf(BW + 20.0, BW - 4.0, clampf((WT + 12.0 - y + 5.0) / (WT + 2.0 - RY), 0.0, 1.0))
		var x := -BW - 30.0 - (8.0 if r % 2 else 0.0)
		var k := 0
		while x < BW + 30.0:
			var h := absi((r * 41 + k * 23) * 2654435761) % 101
			if x >= -half - 6.0 and x + 16.0 <= half + 6.0:
				var tile := PackedVector2Array([Vector2(x, y), Vector2(x, y - 6)])
				tile.append_array(HouseArt.curve(Vector2(x, y - 6), Vector2(x + 8, y - 13), Vector2(x + 16, y - 6), 6).slice(1))
				tile.append_array(HouseArt.curve(Vector2(x + 16, y), Vector2(x + 8, y + 4), Vector2(x, y), 6).slice(0, 6))
				_batch.draw_colored_polygon(tile, Color("4a2418") if h % 23 == 0 else Color(tiles[h % tiles.size()]))
				tile.append(tile[0])
				_batch.draw_polyline(tile, Color(0.18, 0.094, 0.063, 0.55), 1.1)
				if h % 13 == 0:
					HouseArt.oval(_batch, Vector2(x + 8, y - 3), 7, 4, Color(0.435, 0.549, 0.271, 0.85))
			x += 16.0
			k += 1
	roof.append(roof[0])
	_batch.draw_polyline(roof, INK, 3.0, true)
	_p([[-BW + 2, RY + 12], [BW - 2, RY + 12], [BW - 6, RY + 4], [-BW + 6, RY + 4]], "7a3a2a")
	_batch.draw_rect(Rect2(-BW, WT, BW * 2, 8), Color(INK, 0.28))
