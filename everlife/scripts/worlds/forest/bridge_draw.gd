class_name BridgeDraw
extends Node2D
## Port of drawBridge(): planks over the river. Walkable when |y - BY| < BW - 4 (see forest_world.gd walls).

const INK := Color("2e2418")
var x0 := 0.0
var x1 := 0.0
var by := 0.0
var bw := 36.0

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.soft = true   # drawn once and kept
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var pts := PackedVector2Array([Vector2(x0, by - bw), Vector2(x1, by - bw), Vector2(x1, by + bw), Vector2(x0, by + bw)])
	_batch.draw_colored_polygon(pts, Color("8f6e46"))
	var closed := pts.duplicate()
	closed.append(pts[0])
	_batch.draw_polyline(closed, INK, 2.4)
	var ghost := PackedVector2Array()
	for v in closed:
		ghost.append(v + Vector2(1.3, 0.9))
	_batch.draw_polyline(ghost, Color(INK, 0.4), 1.1)
	var px := x0 + 10.0
	while px < x1:
		_batch.draw_line(Vector2(px, by - bw), Vector2(px, by + bw), Color(INK, 0.5), 1.5)
		px += 13.0
	for yy in [by - bw, by + bw]:
		_batch.draw_line(Vector2(x0, yy), Vector2(x1, yy), INK, 7.0)
		_batch.draw_circle(Vector2(x0, yy), 3.5, INK)
		_batch.draw_circle(Vector2(x1, yy), 3.5, INK)
		_batch.draw_line(Vector2(x0, yy), Vector2(x1, yy), Color("6b4a2c"), 3.5)
		var qx := x0 + 4.0
		while qx <= x1:
			_batch.draw_line(Vector2(qx, yy), Vector2(qx, yy - 15), INK, 6.0)
			_batch.draw_line(Vector2(qx, yy), Vector2(qx, yy - 15), Color("6b4a2c"), 3.0)
			qx += 36.0
