class_name ChestSpot
extends Node2D
## The Crafting Chest in the house: its button opens the chest screen (web nearCH, openChest).

const TILT := 0.78
var prio := 1
var button_kind := "chest"

func _ready() -> void:
	add_to_group("interactables")

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - (position.y + 18.0)) / TILT).length()

func can_interact(p: Node) -> bool:
	return interact_dist(p) < 70.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -86)

func interact(p: Node) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5   # over the HUD buttons
	add_child(layer)
	var screen := ChestScreen.new()
	layer.add_child(screen)
	screen.open(p)
