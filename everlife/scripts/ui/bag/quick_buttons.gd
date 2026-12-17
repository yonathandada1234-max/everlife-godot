class_name QuickButtons
extends Control
## The two food buttons of one local player (web drawQuick, keys 1 and 2).

const INK := Color("2e2418")
var player: Node

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _ready() -> void:
	add_to_group("layout_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _center(i: int) -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("q%d" % i, Vector2(s.x - (258.0 if i else 204.0), s.y - 34.0), s)

func _input(e: InputEvent) -> void:
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if not press or player == null:
		return
	for i in 2:
		if player.state.bag.quick[i] != null and e.position.distance_to(_center(i)) < 22.0 * ControlLayout.size_scale() + 12.0:
			ItemActions.use_quick(player, i)
			get_viewport().set_input_as_handled()
			return

func _unhandled_key_input(e: InputEvent) -> void:
	if player and e.pressed and not e.echo and (e.physical_keycode == KEY_1 or e.physical_keycode == KEY_2):
		ItemActions.use_quick(player, 0 if e.physical_keycode == KEY_1 else 1)

var _shown := ""

## Painted again only when the quick items or their counts change (and twice a second, to be safe).
func _process(_dt: float) -> void:
	if player == null:
		return
	var bag: Inventory = player.state.bag
	var a: Variant = bag.quick[0]
	var b: Variant = bag.quick[1]
	var now := "%s%d%s%d" % [a, bag.count(a) if a != null else 0, b, bag.count(b) if b != null else 0] if Engine.get_process_frames() % 6 == 0 else _shown
	if now != _shown or Engine.get_process_frames() % 30 == 0:
		_shown = now
		queue_redraw()

func _paint() -> void:
	if player == null:
		return
	var bag: Inventory = player.state.bag
	for i in 2:
		var id: Variant = bag.quick[i]
		if id == null or bag.count(id) <= 0:
			continue
		var c := _center(i)
		ControlLayout.scale_around(_batch, c)
		_batch.draw_circle(c, 22.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.92))
		_batch.draw_arc(c, 22.0, 0, TAU, 32, INK, 3.5)
		_batch.draw_texture_rect(CrystalUI.icon(id), Rect2(c.x - 15, c.y - 16, 30, 30), false)
		_batch.draw_string_outline(ThemeDB.fallback_font, c + Vector2(0, 21), str(bag.count(id)), HORIZONTAL_ALIGNMENT_RIGHT, 22, 16, 6, INK)
		_batch.draw_string(ThemeDB.fallback_font, c + Vector2(0, 21), str(bag.count(id)), HORIZONTAL_ALIGNMENT_RIGHT, 22, 16, Color("fff7dc"))
		_batch.draw_set_transform(Vector2.ZERO)
