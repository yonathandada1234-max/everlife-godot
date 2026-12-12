class_name PlayerInput
extends Node
## Local controller: reads keyboard + touch joystick and sends a move REQUEST to the Player it controls.
## (Later a network controller can send the same request.)

@export var player: Player
@export var joystick: TouchJoystick

func _physics_process(_dt: float) -> void:
	if player == null:
		return
	var d := Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if joystick:
		d += joystick.value
	player.request_move(d)
