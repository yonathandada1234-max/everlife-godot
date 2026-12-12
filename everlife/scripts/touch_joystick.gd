class_name TouchJoystick
extends Control
## On-screen joystick. Touch (or mouse-drag) in the left 60% of the screen. `value` is a vector of length 0..1.
## A faint ring is always shown at the bottom-left so you know it exists.

signal changed(vector: Vector2)

const RADIUS := 70.0
const MOUSE_ID := 99
var _finger := -1
var _center := Vector2.ZERO
var _knob := Vector2.ZERO
var value := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(queue_redraw)

func _rest_center() -> Vector2:
	return Vector2(130, get_viewport_rect().size.y - 130)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_press(e.index, e.pressed, e.position)
	elif e is InputEventScreenDrag:
		if e.index == _finger:
			_update_knob(e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_press(MOUSE_ID, e.pressed, e.position)
	elif e is InputEventMouseMotion and _finger == MOUSE_ID:
		_update_knob(e.position)

func _press(id: int, pressed: bool, pos: Vector2) -> void:
	if pressed and DialogBox.is_open:
		return
	if pressed and _finger == -1 and pos.x < get_viewport_rect().size.x * 0.6:
		_finger = id
		_center = pos
		_update_knob(pos)
	elif not pressed and id == _finger:
		_finger = -1
		_knob = Vector2.ZERO
		value = Vector2.ZERO
		changed.emit(value)
		queue_redraw()

func _update_knob(p: Vector2) -> void:
	_knob = (p - _center).limit_length(RADIUS)
	value = _knob / RADIUS
	changed.emit(value)
	queue_redraw()

func _draw() -> void:
	var c := _center if _finger != -1 else _rest_center()
	var a := 1.0 if _finger != -1 else 0.6
	draw_circle(c, RADIUS, Color(1, 1, 1, 0.14 * a))
	draw_arc(c, RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.5 * a), 2.0)
	draw_circle(c + _knob, 28, Color(1, 1, 1, 0.5 * a))
