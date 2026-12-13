class_name Plant
extends Node2D
## A forageable bush, mushroom or flower (web plants, drawPlant). Walk over it when ripe to pick it.

const INK := Color("2e2418")
const TILT := 0.78

var kind := "berry"
var ripe := true
var ripen_t := 0.0
var life: ForestLife

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("plants")

func _physics_process(dt: float) -> void:
	if not ripe:
		ripen_t -= dt
		ripe = ripen_t <= 0.0
		return
	for p in get_tree().get_nodes_in_group("players"):
		if p.is_alive() and Vector2(p.global_position.x - position.x, (p.global_position.y - position.y) / TILT).length() < 26.0:
			ItemActions.receive(p, kind)
			Snd.play("pick")
			life.picked()
			queue_free()
			return

func _process(_dt: float) -> void:
	if not Mobile.rest() and ViewUtil.near_view(self, global_position, 60.0):
		queue_redraw()

func _oval(x: float, y: float, rx: float, ry: float, col: Color) -> void:
	_batch.draw_set_transform(Vector2(x, y), 0, Vector2(1, ry / rx))
	_batch.draw_circle(Vector2.ZERO, rx, col)
	_batch.draw_arc(Vector2.ZERO, rx, 0, TAU, 20, INK, 1.6, true)
	_batch.draw_set_transform(Vector2.ZERO)

func _paint() -> void:
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 13.0 if ripe else 6.0, Color(INK, 0.22))
	_batch.draw_set_transform(Vector2.ZERO)
	if not ripe:
		_batch.draw_line(Vector2.ZERO, Vector2(0, -8), INK, 4.0)
		_batch.draw_line(Vector2.ZERO, Vector2(0, -8), Color("6f9a4a"), 2.0)
		_oval(-5, -10, 5, 2.6, Color("7fa856"))
		_oval(5, -11, 5, 2.6, Color("7fa856"))
		return
	if kind == "berry":
		_oval(0, -11, 14, 10, Color("5d8a4a"))
		_oval(-6, -8, 8, 6, Color("4f7a45"))
		for b in [Vector2(-7, -15), Vector2(4, -18), Vector2(8, -9), Vector2(-1, -6)]:
			_oval(b.x, b.y, 3.2, 3.2, Color("f08a35"))
			_batch.draw_circle(b + Vector2(-1, -1.2), 1.0, Color("fff3d0"))
	elif kind == "shroom":
		_batch.draw_colored_polygon(PackedVector2Array([Vector2(-3.5, 0), Vector2(-3, -11), Vector2(3, -11), Vector2(3.5, 0)]), Color("efe6cf"))
		var cap := PackedVector2Array()
		for i in 17:
			var k := i / 16.0
			cap.append(Vector2(-12, -10).lerp(Vector2(0, -30), k).lerp(Vector2(0, -30).lerp(Vector2(12, -10), k), k))
		_batch.draw_colored_polygon(cap, Color("7d4f9e"))
		cap.append(cap[0])
		_batch.draw_polyline(cap, INK, 2.4, true)
		for d in [[-5, -16, 2.4], [3, -19, 2.0], [7, -13, 1.8]]:
			_batch.draw_circle(Vector2(d[0], d[1]), d[2], Color("f3eee2"))
	else:
		var stem := PackedVector2Array()
		for i in 9:
			var k := i / 8.0
			stem.append(Vector2(-2, 0).lerp(Vector2(-3, -14), k).lerp(Vector2(-3, -14).lerp(Vector2(6, -22), k), k))
		_batch.draw_polyline(stem, INK, 4.0, true)
		_batch.draw_polyline(stem, Color("5d8a4a"), 2.0, true)
		_oval(-7, -7, 5, 2.4, Color("6f8c45"))
		for b in [Vector2(6, -21), Vector2(-4, -14)]:
			var bell := PackedVector2Array([b + Vector2(-4.5, 7), b + Vector2(-3, 0), b + Vector2(3, 0), b + Vector2(4.5, 7), b + Vector2(0, 8)])
			_batch.draw_colored_polygon(bell, Color("a9c6e6"))
			bell.append(bell[0])
			_batch.draw_polyline(bell, INK, 1.4, true)
	var t := fmod(Time.get_ticks_msec() / 1000.0 + position.x * 0.013, 4.0)
	if t < 0.35:   # glint
		var a := 1.0 - t / 0.35
		var rr := 3.0 + 5.0 * (1.0 - a)
		var col := Color(1.0, 0.97, 0.86, a)
		_batch.draw_line(Vector2(-rr, -26), Vector2(rr, -26), col, 2.0)
		_batch.draw_line(Vector2(0, -26 - rr), Vector2(0, -26 + rr), col, 2.0)
