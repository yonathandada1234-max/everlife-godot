class_name FrostMarks
extends Node2D
## What the cold leaves on every foe (web drawFrostW): the block of ice on the frozen, the frost ring
## around the slowed.

func _ready() -> void:
	z_index = 25
	top_level = true

## Painted only while some creature is marked, and once more to clear the last mark.
func _process(_dt: float) -> void:
	if Engine.get_process_frames() - EnemyStatus.marked <= 3:
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if Engine.get_process_frames() - EnemyStatus.marked > 3:
		return
	for group in ["enemies", "animals"]:
		for o in get_tree().get_nodes_in_group(group):
			_marks(o, t)

func _marks(o: Node2D, t: float) -> void:
	if o.hp <= 0 or not o.visible or o.status.under or (o is Bandit and not o.hostile):
		return
	if o.status.frz_t > 0.0:
		_block(o, t)
	elif o.status.slow_t > 0.0:
		_ring(o, t)
	if o.status.drunk_t > 0.0:
		_bubbles(o, t)

func _block(o: Node2D, t: float) -> void:
	var left: float = o.status.frz_t
	var s := 1.35 if o is Yeti else (0.85 if o is FrostAnimal or o.is_in_group("animals") else 1.05)
	var a := minf(0.92, (3.0 - left) * 6.0 + 0.2) * (0.6 + sin(t * 60.0) * 0.3 if left < 0.3 else 1.0)
	_batch.draw_set_transform(o.global_position, 0, Vector2(s, s))
	var block := PackedVector2Array([Vector2(-22, 4), Vector2(-27, -28), Vector2(-15, -64), Vector2(4, -72), Vector2(21, -58), Vector2(27, -22), Vector2(21, 6), Vector2(0, 11)])
	_batch.draw_colored_polygon(block, Color(170 / 255.0, 222 / 255.0, 242 / 255.0, 0.55 * a))
	block.append(block[0])
	_batch.draw_polyline(block, Color(Color("2e2418"), a), 2.4)
	_batch.draw_colored_polygon(PackedVector2Array([Vector2(-17, -50), Vector2(-10, -62), Vector2(-6, -20), Vector2(-13, -14)]), Color(1, 1, 1, 0.55 * a))
	var shine := Color(1, 1, 1, 0.75 * a)
	_batch.draw_line(Vector2(8, -60), Vector2(14, -40), shine, 1.6)
	_batch.draw_polyline(PackedVector2Array([Vector2(-4, -36), Vector2(6, -26), Vector2(2, -12)]), shine, 1.6)
	_batch.draw_set_transform(Vector2.ZERO)

## Wine gone to its head: rosy bubbles going round above it.
func _bubbles(o: Node2D, t: float) -> void:
	for i in 4:
		var a := t * 5.0 + i * TAU / 4.0
		var at := o.global_position + Vector2(cos(a) * 18.0, -68.0 + sin(a) * 6.0)
		_batch.draw_circle(at, 4.0 - i * 0.5, Color(0.88, 0.35, 0.6, 0.9))
		_batch.draw_circle(at + Vector2(-1, -1), 1.3, Color(1, 0.85, 0.92, 0.9))

func _ring(o: Node2D, t: float) -> void:
	var big: bool = o is EnemyBase and o.is_big()
	var R := 44.0 if big else 26.0
	var a: float = minf(1.0, o.status.slow_t)
	var at := o.global_position
	_batch.draw_colored_polygon(SkelArt.ell_pts(at.x, at.y, R, R * 0.36), Color(150 / 255.0, 210 / 255.0, 240 / 255.0, 0.25 * a))
	var edge := Color(210 / 255.0, 240 / 255.0, 1.0, 0.85 * a)
	for i in 14:
		var from := t * 1.3 + i * TAU / 14.0
		_batch.draw_line(at + Vector2(cos(from) * R, sin(from) * R * 0.36), at + Vector2(cos(from + 0.26) * R, sin(from + 0.26) * R * 0.36), edge, 2.0)
	var flake := Color(Color("e6f7fd"), a)
	for k in 5:
		var an := t * 1.2 + k * 1.256
		var p := at + Vector2(cos(an) * R * 0.8, -(60.0 if big else 30.0) + sin(an * 1.3) * R * 0.5)
		for d in [Vector2(3.5, 0), Vector2(0, 3.5), Vector2(2.5, 2.5), Vector2(2.5, -2.5)]:
			_batch.draw_line(p - d, p + d, flake, 1.8)
