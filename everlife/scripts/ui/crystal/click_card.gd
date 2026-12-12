class_name ClickCard
extends PanelContainer
## A panel that behaves like a button but can hold any layout (the web cards are <button>s with content).

signal pressed

func _init(style: StyleBox) -> void:
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_PASS
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and not e.pressed and Rect2(Vector2.ZERO, size).has_point(e.position):
		accept_event()
		Snd.play("click")
		pressed.emit()
