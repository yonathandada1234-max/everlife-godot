class_name CrystalSpot
extends Node2D
## The Crystal on the house table: its talk button opens the class screen (web nearCR, openCrystal).

const TILT := 0.78
var prio := 0
var button_kind := "crystal"

func _ready() -> void:
	add_to_group("interactables")

func can_interact(p: Node) -> bool:
	return interact_dist(p) < 82.0

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - (position.y + 40.0)) / TILT).length()

func button_anchor() -> Vector2:
	return position + Vector2(0, -95)

func button_ok_for(_p: Node) -> bool:
	return true

func interact(p: Node) -> void:
	for h in get_tree().get_nodes_in_group("class_screens"):
		if h.player == p:
			h.open()
