class_name PlayerState
extends Resource
## Game state for ONE player (kept out of scene nodes so it can sync over the network later).
## Values copied from reference_web: P={... hp:140 ...}

@export var hp: float = 140.0
@export var max_hp: float = 140.0
@export var agi: int = 0  # web ATTR.agi
@export var strength: int = 0  # web ATTR.str (a pushing stone needs 2 / 4)  # MSPD() = 1 + agi*.004 in the web game

func move_speed_mult() -> float:
	return 1.0 + agi * 0.004
