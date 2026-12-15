class_name HurtMarks
extends Node2D
## Cracks on bone or wounds on flesh that pile up as health drops (web drawMarks). A child of the body.

const INK := Color("2e2418")
const BLOOD := [Color("b0281e"), Color("8e1d15")]

var kind := "bone"
var size := 1.0
var _marks: Array = []
var _shown := -1
var _bob := 0.0

static func on(body: Node, what: String, scale_of: float) -> void:
	for c in body.get_children():
		if c is HurtMarks:
			return
	var m := HurtMarks.new()
	m.kind = what
	m.size = scale_of
	body.add_child(m)

func _ready() -> void:
	for i in 8:
		var at := Vector2((randf() - 0.5) * 11.0, -50.0 + randf() * 9.0) if i % 3 == 1 else Vector2((randf() - 0.5) * 12.0, -16.0 - randf() * 19.0)
		_marks.append([at, randf() * 6.0])

func _process(_dt: float) -> void:
	var o := get_parent()
	var player := o.is_in_group("players")
	var hp: float = o.state.hp if player else o.hp
	var full: float = o.state.max_hp if player else o.max_hp
	var n := 0 if hp <= 0.0 or hp >= full else mini(8, int(ceilf((1.0 - hp / full) * 8.0)))
	var bob := absf(sin(o.walk)) * -2.5 if player else 0.0
	if n != _shown or bob != _bob:
		_shown = n
		_bob = bob
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_set_transform(Vector2(0, _bob), 0, Vector2(size, size))
	for i in maxi(0, _shown):
		var at: Vector2 = _marks[i][0]
		var a: float = _marks[i][1]
		var big := i >= 4
		if kind == "bone":
			_batch.draw_polyline(PackedVector2Array([at, at + Vector2(cos(a) * 3.0, sin(a) * 3.0 + 2.0),
					at + Vector2(cos(a + 1.2) * 2.0, 5), at + Vector2(cos(a) * 4.0, 7.0 + (2.0 if big else 0.0))]), INK, 1.9 if big else 1.4)
			if big:
				_batch.draw_circle(at + Vector2(1, 1), 1.6, INK)
			continue
		_batch.draw_colored_polygon(Transform2D(a, at) * SkelArt.ell_pts(0, 0, 3.6 if big else 2.6, 2.6 if big else 1.9), BLOOD[i % 2])
		_batch.draw_line(at, at + Vector2(0.5, 4.0 + (4.0 if big else 2.0)), BLOOD[1], 2.0 if big else 1.5)
		if big:
			_batch.draw_line(at + Vector2(-3, -2), at + Vector2(3, 1), Color(INK, 0.7), 1.3)
