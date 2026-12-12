class_name TouchJoystick
extends Control
## On-screen joystick. Touch the left part of the screen and drag. Emits `changed(vector)` (length 0..1).

signal changed(vector: Vector2)

const RADIUS := 70.0
var _finger := -1
var _center := Vector2.ZERO
var _knob := Vector2.ZERO
var value := Vector2.ZERO

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and _finger == -1 and e.position.x < get_viewport_rect().size.x * 0.6:
			_finger = e.index
			_center = e.position
			_update_knob(e.position)
		elif not e.pressed and e.index == _finger:
			_finger = -1
			_update_knob(_center)
			value = Vector2.ZERO
			changed.emit(value)
			queue_redraw()
	elif e is InputEventScreenDrag and e.index == _finger:
		_update_knob(e.position)

func _update_knob(p: Vector2) -> void:
	_knob = (p - _center).limit_length(RADIUS)
	value = _knob / RADIUS
	changed.emit(value)
	queue_redraw()

func _draw() -> void:
	if _finger == -1:
		return
	draw_circle(_center, RADIUS, Color(1, 1, 1, 0.12))
	draw_arc(_center, RADIUS, 0, TAU, 48, Color(1, 1, 1, 0.4), 2.0)
	draw_circle(_center + _knob, 28, Color(1, 1, 1, 0.45))
