class_name HatEye
extends Control
## The restless pupil on the Secret-Revealing Hat's icon (the icon itself has the white of the eye).

const EYE := Vector2(0.5, 0.53)   # where the eye sits in the icon
var _t := 0.0
var _at := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	_t += dt
	var look := Vector2(sin(_t * 1.3) + sin(_t * 3.1) * 0.4, sin(_t * 2.1) * 0.5)
	var next := (look * 0.035).snapped(Vector2(0.01, 0.01))
	if next != _at:
		_at = next
		queue_redraw()

func _draw() -> void:
	var s := minf(size.x, size.y)
	var mid := size / 2.0 + (EYE - Vector2(0.5, 0.5) + _at) * s
	draw_circle(mid, s * 0.055, Color("1e1610"), true, -1.0, true)
	draw_circle(mid + Vector2(-0.02, -0.02) * s, s * 0.018, Color.WHITE, true, -1.0, true)
