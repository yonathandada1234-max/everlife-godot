class_name PlayerInput
extends Node
## Local controller: reads keyboard + touch joystick and sends a move REQUEST to the Player it controls.
## (Later a network controller can send the same request.)

@export var player_path: NodePath
@export var joystick_path: NodePath

var player: Node
var joystick: Node

func _ready() -> void:
	player = get_node_or_null(player_path)
	joystick = get_node_or_null(joystick_path)
	if player == null:
		push_error("PlayerInput: player not found at " + str(player_path))

func _unhandled_input(e: InputEvent) -> void:
	# web: Space = dash
	if _dash_key(e) and player:
		player.request_dash()
		get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_E or e.physical_keycode == KEY_E) and player:
		player.request_interact()
	# web: L = first ability, O = second
	if e is InputEventKey and e.pressed and not e.echo and player:
		for slot in 2:
			var k: Key = [KEY_L, KEY_O][slot]
			if e.keycode == k or e.physical_keycode == k:
				player.request_ability(slot)
	# web: J or K = attack
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_J or e.keycode == KEY_K or e.physical_keycode == KEY_J or e.physical_keycode == KEY_K):
		if player:
			player.request_attack()

func _dash_key(e: InputEvent) -> bool:
	return e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_SPACE or e.physical_keycode == KEY_SPACE)

func _key(k: Key) -> float:
	return 1.0 if (Input.is_physical_key_pressed(k) or Input.is_key_pressed(k)) else 0.0

func _physics_process(_dt: float) -> void:
	if player == null:
		return
	var d := Vector2(
		maxf(_key(KEY_D), _key(KEY_RIGHT)) - maxf(_key(KEY_A), _key(KEY_LEFT)),
		maxf(_key(KEY_S), _key(KEY_DOWN)) - maxf(_key(KEY_W), _key(KEY_UP)))
	if joystick:
		d += joystick.value
	player.request_move(d)
