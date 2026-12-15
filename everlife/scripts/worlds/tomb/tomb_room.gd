class_name TombRoom
extends Node2D
## The floor and walls of Myrel's Tomb (web tombFloor, drawTombRoom). Drawn once.

const INK := Color("2e2418")

var at := Vector2.ZERO    # top-left (TX0, 0)
var w := 1000.0
var h := 820.0

func _ready() -> void:
	z_index = -30
	position = at

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_rect(Rect2(-600, -400, w + 1200, h + 800), Color("120d0a"))
	_batch.draw_rect(Rect2(0, 0, w, h), Color("2b2620"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var tones := [Color("4a443b"), Color("433d35"), Color("504a40"), Color("3e3931"), Color("47413a")]
	var r := 0
	while r * 58 < h:
		var k := -1
		while k * 86 < w + 86:
			var X := k * 86.0 + (r % 2) * 43.0
			var Y := r * 58.0
			var slab := PackedVector2Array([
				Vector2(X + 4 + rng.randf() * 3, Y + 4), Vector2(X + 82 - rng.randf() * 3, Y + 3 + rng.randf() * 3),
				Vector2(X + 83, Y + 54 - rng.randf() * 3), Vector2(X + 3 + rng.randf() * 3, Y + 55)])
			_batch.draw_colored_polygon(slab, tones[rng.randi() % 5])
			slab.append(slab[0])
			_batch.draw_polyline(slab, Color(20 / 255.0, 16 / 255.0, 12 / 255.0, 0.55), 2.0)
			if rng.randf() < 0.3:
				_batch.draw_polyline(PackedVector2Array([Vector2(X + 10 + rng.randf() * 40, Y + 8), Vector2(X + 20 + rng.randf() * 40, Y + 30), Vector2(X + 14 + rng.randf() * 50, Y + 50)]), Color(20 / 255.0, 16 / 255.0, 12 / 255.0, 0.4), 1.3)
			if rng.randf() < 0.18:
				_batch.draw_colored_polygon(SkelArt.ell_pts(X + rng.randf() * 80, Y + rng.randf() * 50, 10 + rng.randf() * 14, 5 + rng.randf() * 6), Color(110 / 255.0, 130 / 255.0, 70 / 255.0, 0.35))
			k += 1
		r += 1
	_wall_and_ladder()

func _wall_and_ladder() -> void:
	_batch.draw_rect(Rect2(0, -120, w, 240), Color("3a342c"))
	var joint := Color(15 / 255.0, 12 / 255.0, 9 / 255.0, 0.6)
	for r in 7:
		var y := -120.0 + r * 34.0
		_batch.draw_line(Vector2(0, y), Vector2(w, y), joint, 2.0)
		var x := (r % 2) * 40.0
		while x < w:
			_batch.draw_line(Vector2(x, y), Vector2(x, minf(y + 34.0, 120.0)), joint, 2.0)
			x += 80.0
	_batch.draw_rect(Rect2(0, 90, w, 30), Color(0, 0, 0, 0.35))
	_batch.draw_line(Vector2(0, 120), Vector2(w, 120), INK, 3.0)
	for root in [[120, 140, 7], [330, 90, 5], [420, 170, 8], [610, 120, 6], [700, 200, 9], [880, 110, 6]]:
		var x0: float = root[0]
		var l: float = root[1]
		var a := Vector2(x0, -120)
		var b := Vector2(x0 + sin(x0) * 26.0, -120 + l * 0.5)
		var c := Vector2(x0 + sin(x0 * 1.7) * 18.0, -120 + l)
		var pts := PackedVector2Array()
		for i in 11:
			pts.append(a.lerp(b, i / 10.0).lerp(b.lerp(c, i / 10.0), i / 10.0))
		_batch.draw_polyline(pts, Color("4d3a28"), root[2])
	for shaft in [[360, 70], [640, 50]]:   # light from cracks above
		var x0: float = shaft[0]
		var sw: float = shaft[1]
		var on := Color(200 / 255.0, 220 / 255.0, 170 / 255.0, 0.12)
		var off := Color(on, 0.0)
		_batch.draw_polygon(PackedVector2Array([Vector2(x0, -120), Vector2(x0 + sw, -120), Vector2(x0 + sw + 140, h), Vector2(x0 + 60, h)]), PackedColorArray([on, on, off, off]))
	_batch.draw_rect(Rect2(-40, -120, 120, h + 160), Color("1c1814"))
	_batch.draw_rect(Rect2(w - 80, -120, 120, h + 160), Color("1c1814"))
	_batch.draw_line(Vector2(80, 120), Vector2(80, h - 40), INK, 3.0)
	_batch.draw_line(Vector2(w - 80, 120), Vector2(w - 80, h - 40), INK, 3.0)
	# the ladder up
	var lx := 190.0
	for pass_ in [[INK, 7.0], [Color("7a5a3a"), 4.0]]:
		for dx in [-18.0, 18.0]:
			_batch.draw_line(Vector2(lx + dx, -120), Vector2(lx + dx, 154), pass_[0], pass_[1])
		var y := -110.0
		while y < 150.0:
			_batch.draw_line(Vector2(lx - 18, y), Vector2(lx + 18, y), pass_[0], pass_[1])
			y += 22.0
	_batch.draw_colored_polygon(SkelArt.ell_pts(lx, -110, 40, 14), Color(1, 240 / 255.0, 200 / 255.0, 0.08))
