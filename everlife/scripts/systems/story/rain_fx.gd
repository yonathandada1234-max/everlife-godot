class_name RainFx
extends Node2D
## The falling rain: streaks and a grey-blue veil over whatever of Lostgreen is on screen. All the streaks are
## one draw call, from arrays made once.

const SLANT := Vector2(-3.0, 16.0)
const SPEED := 620.0

var _seed := PackedVector2Array()
var _lines := PackedVector2Array()
var _fall := 0.0
var _on := false
var _view := Rect2()

func _ready() -> void:
	z_index = 3050   # over the night tint
	var n := Mobile.fewer(int(Weather.num("drops")))
	for i in n:
		_seed.append(Vector2(randf(), randf()))
	_lines.resize(n * 2)

func _process(dt: float) -> void:
	_view = ViewUtil.visible_rect(self)
	var on := Weather.wet(_view.get_center())
	if on:
		_fall += dt
	if on or _on:
		queue_redraw()
	_on = on

func _draw() -> void:
	if not _on:
		return
	var v := _view.grow(30.0)
	draw_rect(v, Color(0.22, 0.3, 0.45, 0.14))
	for i in _seed.size():
		var s := _seed[i]
		# fixed to the ground, so walking does not drag the rain along with the camera
		var p := Vector2(v.position.x + fposmod(s.x * v.size.x - v.position.x - _fall * 90.0, v.size.x),
				v.position.y + fposmod(s.y * v.size.y - v.position.y + _fall * SPEED * (0.85 + s.x * 0.3), v.size.y))
		_lines[i * 2] = p
		_lines[i * 2 + 1] = p + SLANT
	draw_multiline(_lines, Color(0.78, 0.86, 1.0, 0.55), 1.4)
