class_name Aegis
extends Node2D
## The Tide Charm's water shield around its wearer (web drawAegis). Frees itself when the time is up.

var left := 3.5
var dur := 3.5

func _process(dt: float) -> void:
	left -= dt
	if left <= 0.0 or not get_parent().is_alive():
		queue_free()
	queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	var a := minf(1.0, minf(left / 0.35, (dur - left) / 0.2 + 0.2))
	if left < 0.8 and sin(ts * 40.0) < 0.0:
		a *= 0.5
	var c := Vector2(0, -28)
	_batch.draw_colored_polygon(SkelArt.ell_pts(c.x, c.y, 34, 42, 36), Color(110 / 255.0, 190 / 255.0, 225 / 255.0, 0.28 * a))
	_ring(c, 34.0, 42.0, Color(225 / 255.0, 248 / 255.0, 1.0, 0.95 * a), 2.6)
	_ring(c, 36.0, 44.0, Color(46 / 255.0, 36 / 255.0, 24 / 255.0, 0.5 * a), 1.0)
	for i in 3:
		var yy := -24.0 + i * 20.0 + sin(ts * 2.4 + i * 2.0) * 3.0
		var half := 32.0 * sqrt(maxf(0.0, 1.0 - pow(yy / 42.0, 2.0)))
		var wave := PackedVector2Array()
		var x := -half
		while x <= half:
			wave.append(c + Vector2(x, yy + sin(x * 0.18 + ts * 3.0 + i) * 3.0))
			x += 6.0
		if wave.size() > 1:
			_batch.draw_polyline(wave, Color(235 / 255.0, 250 / 255.0, 1.0, 0.65 * a), 1.8)
	for i in 4:
		var an := ts * 2.2 + i * 1.57
		_batch.draw_circle(c + Vector2(cos(an) * 37.0, sin(an) * 45.0), 2.2, Color(200 / 255.0, 240 / 255.0, 1.0, 0.95 * a))

func _ring(c: Vector2, rx: float, ry: float, col: Color, w: float) -> void:
	var p := SkelArt.ell_pts(c.x, c.y, rx, ry, 36)
	p.append(p[0])
	_batch.draw_polyline(p, col, w)
