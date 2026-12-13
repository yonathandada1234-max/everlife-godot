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

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("layout_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	get_viewport().size_changed.connect(queue_redraw)

func _rest_center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("joy", Vector2(130, s.y - 130), s)

func _radius() -> float:
	return RADIUS * ControlLayout.size_scale()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		_press(e.index, e.pressed, e.position)
	elif e is InputEventScreenDrag:
		if e.index == _finger:
			_update_knob(e.position)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT:
		_press(MOUSE_ID, e.pressed, e.position)
	elif e is InputEventMouseMotion and _finger == MOUSE_ID:
		_update_knob(e.position)

func _press(id: int, pressed: bool, pos: Vector2) -> void:
	if pressed and DialogBox.is_open:
		return
	ControlLayout.ensure()
	var fixed := ControlLayout.jf   # web LAY.jf: only a touch near its place takes it
	var takes := pos.distance_to(_rest_center()) < _radius() * 2.2 if fixed else pos.x < get_viewport_rect().size.x * 0.6
	if pressed and _finger == -1 and takes:
		_finger = id
		_center = _rest_center() if fixed else pos
		_update_knob(pos)
	elif not pressed and id == _finger:
		_finger = -1
		_knob = Vector2.ZERO
		value = Vector2.ZERO
		changed.emit(value)
		queue_redraw()

func _update_knob(p: Vector2) -> void:
	_knob = (p - _center).limit_length(_radius())
	value = _knob / _radius()
	changed.emit(value)
	queue_redraw()

func _paint() -> void:
	var c := _center if _finger != -1 else _rest_center()
	var a := 1.0 if _finger != -1 else 0.6
	_batch.draw_circle(c, _radius(), Color(1, 1, 1, 0.14 * a))
	_batch.draw_arc(c, _radius(), 0, TAU, 48, Color(1, 1, 1, 0.5 * a), 2.0)
	_batch.draw_circle(c + _knob, 28 * ControlLayout.size_scale(), Color(1, 1, 1, 0.5 * a))
