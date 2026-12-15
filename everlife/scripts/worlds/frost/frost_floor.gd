class_name FrostFloor
extends Node2D
## The ground of Frostmore (web frostFC): snow with soft drifts, specks and half-buried pebbles, and the
## wall of mountains along the east. Built once, in 512px pieces, so only what is on screen costs anything.

const TILT := 0.78
const CELL := 512.0
const INK := Color("2e2418")

var _cells := {}   # Vector2i -> MeshBrush

func _brush(at: Vector2) -> MeshBrush:
	var c := Vector2i((at / CELL).floor())
	if not _cells.has(c):
		_cells[c] = MeshBrush.new()
	return _cells[c]

func _ready() -> void:
	z_index = -8
	var d := FrostLayout.data()
	var W := float(d["w"])
	var H := float(d["h"])
	var base := Polygon2D.new()
	base.polygon = PackedVector2Array([Vector2(-600, -400), Vector2(W + 600, -400), Vector2(W + 600, H + 400), Vector2(-600, H + 400)])
	base.color = Color("e9eef1")
	add_child(base)
	var dice := FrostLayout.Dice.new(777)
	_snow(dice, W, H)
	for c in _cells:
		add_child(MeshBrush.sheet(_cells[c].mesh()))
	_cells = {}
	var m := MeshBrush.new()
	_mountains(m, dice, W, H)
	add_child(MeshBrush.sheet(m.mesh()))

func _snow(q: FrostLayout.Dice, W: float, H: float) -> void:
	for i in 560:
		var px := q.q() * W
		var py := q.q() * H
		var r := 30.0 + q.q() * 120.0
		var blue := q.q() < .5
		var col := Color(196 / 255.0, 212 / 255.0, 226 / 255.0, .55) if blue else Color(1, 1, 1, .75)
		_brush(Vector2(px, py)).blob(px, py, r, r * TILT, col)
	for i in 150:
		var px := q.q() * W
		var p := Vector2(px, q.q() * H)
		var l := 20.0 + q.q() * 40.0
		_brush(p).line(ReaperArt.quad(p, p + Vector2(l / 2.0, -6), p + Vector2(l, 0), 6), Color(170 / 255.0, 190 / 255.0, 210 / 255.0, .55), 2.0)
	for i in 2300:
		var col := Color(1, 1, 1, .4 + q.q() * .6)
		var px := q.q() * W
		var p := Vector2(px, q.q() * H)
		var b := _brush(p)
		b.tri(p, p + Vector2(1.6, 0), p + Vector2(1.6, 1.6), col, col, col)
		b.tri(p, p + Vector2(1.6, 1.6), p + Vector2(0, 1.6), col, col, col)
	for i in 40:
		var px := q.q() * (W - 500.0)
		var p := Vector2(px, q.q() * H)
		var rx := 5.0 + q.q() * 7.0
		var ry := 3.0 + q.q() * 3.0
		_brush(p).ell(p.x, p.y, rx, ry, Color("9aa1a8"))
		_brush(p).ell(p.x - 1, p.y - 2, 4, 1.8, Color("fbfdfe"))

func _mountains(m: MeshBrush, q: FrostLayout.Dice, W: float, H: float) -> void:
	var mx := func(y: float) -> float: return FrostLayout.mountain_x(y)
	var wall := PackedVector2Array([Vector2(W + 600, -400), Vector2(mx.call(0.0) + 6.0, -400)])
	var y := 0.0
	while y <= H:
		wall.append(Vector2(mx.call(y) + 6.0, y))
		y += 10.0
	wall.append(Vector2(mx.call(H) + 6.0, H + 400))
	wall.append(Vector2(W + 600, H + 400))
	m.poly(wall, Color("8c95a1"))
	var peaks := []
	for row in 3:
		var by := -60.0 + row * 55.0
		while by < H + 300.0:
			var at := by + q.q() * 40.0
			var w := 270.0 + q.q() * 170.0 - row * 25.0
			var h := 250.0 + q.q() * 160.0 - row * 35.0
			peaks.append({"row": row, "by": at, "w": w, "h": h, "o": row * 80.0 + q.q() * 40.0})
			by += 140.0 + q.q() * 60.0
	peaks.sort_custom(func(a, b): return a["by"] < b["by"] or (a["by"] == b["by"] and a["row"] > b["row"]))
	for p in peaks:
		var by: float = p["by"]
		var bx: float = mx.call(clampf(by, 0.0, H)) + p["o"] - 10.0
		var px: float = bx + p["w"] * .42
		var py: float = by - p["h"]
		var rx: float = bx + p["w"]
		var mid: float = px + p["w"] * .06
		var row: int = p["row"]
		var top := Vector2(px, py)
		m.poly(PackedVector2Array([Vector2(bx, by), top, Vector2(mid, by)]), [Color("b3bcc6"), Color("a5afba"), Color("98a3af")][row])
		m.poly(PackedVector2Array([top, Vector2(rx, by), Vector2(mid, by)]), [Color("727c88"), Color("67717d"), Color("5d6773")][row])
		var crack := Color(INK, .22)
		for k in 3:
			var t := .45 + k * .17
			var a := Vector2(px + (bx - px) * t, py + (by - py) * t)
			m.line(PackedVector2Array([a, a + Vector2(16.0 + q.q() * 22.0, 22)]), crack, 2.0)
			var c := Vector2(px + (rx - px) * t, py + (by - py) * t)
			m.line(PackedVector2Array([c, c + Vector2(-14.0 - q.q() * 18.0, 18)]), crack, 2.0)
		var sc := .36 + q.q() * .12
		var l := Vector2(px + (bx - px) * sc, py + (by - py) * sc)
		var r := Vector2(px + (rx - px) * sc, py + (by - py) * sc)
		var snow := PackedVector2Array([top, l])
		for k in range(1, 7):
			var t := k / 7.0
			snow.append(Vector2(l.x + (r.x - l.x) * t, l.y + (r.y - l.y) * t + (12.0 + q.q() * 12.0 if k % 2 else -6.0)))
		snow.append(r)
		m.poly(snow, Color("f6f9fb"))
		m.poly(PackedVector2Array([top, Vector2(mid + 4, l.y + 16), r]), Color(165 / 255.0, 186 / 255.0, 210 / 255.0, .6))
		m.line(PackedVector2Array([Vector2(bx, by), top, Vector2(rx, by)]), INK, 3.0)
		m.line(PackedVector2Array([top, Vector2(mid, by)]), Color(INK, .5), 1.6)
	var fy := -10.0
	while fy <= H + 10.0:
		m.ell(mx.call(fy) + 4.0, fy + 8.0, 36, 13, Color("eef3f6"), 14)
		fy += 22.0
