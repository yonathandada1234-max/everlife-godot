class_name BrotherCorpse
extends Node2D
## Bambi's brother where the bandit sits (web drawCorpse, BNH).

const AT := Vector2(380, 1280)   # web BNH
const INK := Color("2e2418")
const FUR := Color("b89466")

func _ready() -> void:
	position = AT + Vector2(0, -3)

func _bone(a: Vector2, b: Vector2, col: Color, w: float, ink: float) -> void:
	_batch.draw_line(a, b, INK, ink)
	_batch.draw_line(a, b, col, w)

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_batch.soft = true   # drawn once and kept
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_set_transform(Vector2(4, 9), 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 26.0, Color(INK, 0.22))
	_batch.draw_set_transform(Vector2(4, 9), 0, Vector2.ONE)
	for y in [[-6.0, -4.0], [-2.0, 1.0]]:
		_bone(Vector2(-17, y[0]), Vector2(-31, y[1]), FUR, 2.4, 5.0)
		_batch.draw_colored_polygon(SkelArt.ell_pts(-32, y[1], 2.4, 1.8), INK)
	SkelArt.poly(_batch, [[-19, -11], [12, -13], [15, -1], [-19, 0]], Color("56684a"))
	_batch.draw_line(Vector2(-3, -12), Vector2(-3, -0.5), Color("8a6a44"), 2.4)
	_bone(Vector2(5, -11), Vector2(9, 2), FUR, 2.2, 4.6)
	for h in [[Vector2(19, -15), Vector2(15, -25), Vector2(11, -23)], [Vector2(22, -15), Vector2(24, -26), Vector2(28, -24)]]:
		_bone(h[0], h[1], Color("e8d9b0"), 1.6, 3.4)
		_bone((h[0] + h[1]) / 2.0, h[2], Color("e8d9b0"), 1.6, 3.4)
	SkelArt.oval(_batch, 21, -8, 8.5, 7, FUR)
	SkelArt.oval(_batch, 28, -6, 4.2, 3.2, Color("e6cfa6"))
	SkelArt.oval(_batch, 15, -13, 2, 3.4, FUR)
	for x in [19.0, 24.0]:
		_batch.draw_line(Vector2(x - 1.6, -11.6), Vector2(x + 1.6, -8.4), INK, 1.4)
		_batch.draw_line(Vector2(x + 1.6, -11.6), Vector2(x - 1.6, -8.4), INK, 1.4)
