class_name CrystalButton
extends Control
## TEMPORARY, Editor Mode only (not in the web game): a crystal button that opens the class screen (the Crystal).
## In the web game the Crystal stands in the cabin; remove this button once the cabin is built.

const INK := Color("2e2418")
var bag: BagButton
var classes: ClassScreen

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("crystal", Vector2(s.x - 192.0, 34.0), s)   # left of the map button (web bWM is at -140)

func _input(e: InputEvent) -> void:
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if press and e.position.distance_to(_center()) < 26.0 * Mobile.ui_k() and bag.can_open():
		classes.open()
		get_viewport().set_input_as_handled()

func _paint() -> void:
	var c := _center()
	ControlLayout.scale_around(_batch, c, Mobile.ui_k())
	_batch.draw_circle(c, 20.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.9))
	_batch.draw_arc(c, 20.0, 0, TAU, 32, INK, 3.5)
	var gem := PackedVector2Array([c + Vector2(0, -12), c + Vector2(8, -2), c + Vector2(0, 12), c + Vector2(-8, -2)])
	_batch.draw_colored_polygon(gem, Color("8fd3df"))
	gem.append(gem[0])
	_batch.draw_polyline(gem, INK, 2.4)
	_batch.draw_line(c + Vector2(-8, -2), c + Vector2(8, -2), INK, 1.6)
