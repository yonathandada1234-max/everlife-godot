class_name AmmoButton
extends Control
## Which arrow the bow will loose (key R). Shows only with the bow in hand and special arrows in the bag.

const INK := Color("2e2418")
const RADIUS := 22.0
var player: Node
var _shown := [false, "", 0]

func _ready() -> void:
	add_to_group("layout_users")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout_direction = Control.LAYOUT_DIRECTION_LTR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _center() -> Vector2:
	var s := get_viewport_rect().size
	return ControlLayout.at("ammo", Vector2(s.x - 58.0, s.y - 215.0), s)

func _on() -> bool:
	if player == null or player.state.bag.weapon_id() != "bow":
		return false
	var bag: Inventory = player.state.bag
	return bag.ammo != "" or bag.count("parrow") > 0 or bag.count("warrow") > 0

func _input(e: InputEvent) -> void:
	var press: bool = (e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if press and _on() and e.position.distance_to(_center()) < RADIUS * ControlLayout.size_scale() + 10.0:
		Ammo.next(player)
		get_viewport().set_input_as_handled()

func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.physical_keycode == KEY_R and _on():
		Ammo.next(player)

func _process(_dt: float) -> void:
	var on := _on()
	var id: String = player.state.bag.ammo if on else ""
	var n: int = player.state.bag.count(id) if on and id != "" else 0
	if _shown[0] != on or _shown[1] != id or _shown[2] != n:
		_shown = [on, id, n]
		queue_redraw()

func _draw() -> void:
	if not _on():
		return
	var bag: Inventory = player.state.bag
	var c := _center()
	ControlLayout.scale_around(self, c)
	draw_circle(c, RADIUS, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.92))
	draw_arc(c, RADIUS, 0, TAU, 32, INK, 3.5, true)
	draw_texture_rect(CrystalUI.icon("arrow" if bag.ammo == "" else bag.ammo), Rect2(c.x - 15, c.y - 15, 30, 30), false)
	if bag.ammo != "":
		draw_string_outline(ThemeDB.fallback_font, c + Vector2(0, 21), str(bag.count(bag.ammo)), HORIZONTAL_ALIGNMENT_RIGHT, 22, 16, 6, INK)
		draw_string(ThemeDB.fallback_font, c + Vector2(0, 21), str(bag.count(bag.ammo)), HORIZONTAL_ALIGNMENT_RIGHT, 22, 16, Color("fff7dc"))
