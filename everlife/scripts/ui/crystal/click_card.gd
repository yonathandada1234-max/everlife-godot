class_name ClickCard
extends PanelContainer
## A panel that behaves like a button but can hold any layout (the web cards are <button>s with content).
## A press that turned into a drag (scrolling the page) is not a tap.

signal pressed

var _down := Vector2.ZERO

func _init(style: StyleBox) -> void:
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = e.position
		elif Rect2(Vector2.ZERO, size).has_point(e.position) and e.position.distance_to(_down) < 14.0:
			accept_event()
			Snd.play("click")
			pressed.emit()
