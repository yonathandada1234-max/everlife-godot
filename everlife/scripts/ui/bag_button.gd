class_name BagButton
extends Control
## The bag button at the top right (web bI = {x:W-88, y:34, r:20}). Opens the character screen for ONE local player.

const INK := Color("2e2418")
@export var player_path: NodePath
var player: Node
var screen: CharacterScreen
var class_screen := ClassScreen.new()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player = get_node_or_null(player_path)
	screen = CharacterScreen.new()
	screen.player = player
	class_screen.player = player
	var top := CanvasLayer.new()   # panels cover every HUD button
	top.layer = 5
	add_child(top)
	top.add_child.call_deferred(screen)
	top.add_child.call_deferred(class_screen)

func can_open() -> bool:
	return player != null and not get_tree().paused and not screen.visible and not class_screen.visible and not DialogBox.is_open and player.is_alive()

func _center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("bag", Vector2(s.x - 88.0, 34.0), s)

func _input(e: InputEvent) -> void:
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if press and can_open() and e.position.distance_to(_center()) < 32.0 * Mobile.ui_k():
		Snd.play("click")
		screen.open()
		get_viewport().set_input_as_handled()

## Web keys: I or Tab open the bag.
func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and (e.physical_keycode == KEY_I or e.keycode == KEY_TAB) and can_open():
		screen.open()
		get_viewport().set_input_as_handled()

var _shown := false

## The button only changes with its "something new" dot (and is repainted twice a second, to be safe).
func _process(_dt: float) -> void:
	var news: bool = player != null and (player.state.points > 0 or not player.state.bag.fresh.is_empty())
	if news != _shown or Engine.get_process_frames() % 30 == 0:
		_shown = news
		queue_redraw()

func _paint() -> void:
	if player == null:
		return
	var c := _center()
	ControlLayout.scale_around(_batch, c, Mobile.ui_k())
	_batch.draw_circle(c, 20.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.9))
	_batch.draw_arc(c, 20.0, 0, TAU, 32, INK, 3.5)
	var o := c + Vector2(0, 2)   # web drawBagBtn()
	var body := PackedVector2Array([o + Vector2(-9, -5), o + Vector2(9, -5), o + Vector2(10, 9), o + Vector2(-10, 9)])
	_batch.draw_colored_polygon(body, Color("a27a4c"))
	body.append(body[0])
	_batch.draw_polyline(body, INK, 2.4)
	_batch.draw_arc(o + Vector2(0, -5), 5.0, PI, TAU, 12, INK, 2.4)
	_batch.draw_line(o + Vector2(-9, 1), o + Vector2(9, 1), INK, 2.4)
	if player.state.points > 0 or not player.state.bag.fresh.is_empty():   # web: something new to look at
		_batch.draw_circle(c + Vector2(15, -14), 5.0, Color("d9a441"))
		_batch.draw_arc(c + Vector2(15, -14), 5.0, 0, TAU, 12, INK, 1.6)
