class_name EnchantSpot
extends Node2D
## The Enchantment Table in the cabin: its button opens the enchanting screen (web nearET, openEnch).

const TILT := 0.78
var prio := 0
var button_kind := "enchant"

func _ready() -> void:
	add_to_group("interactables")

func interact_dist(p: Node) -> float:
	return Vector2(p.global_position.x - position.x, (p.global_position.y - (position.y + 30.0)) / TILT).length()

func can_interact(p: Node) -> bool:
	return interact_dist(p) < 78.0

func button_anchor() -> Vector2:
	return position + Vector2(0, -88)

func interact(p: Node) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5   # over the HUD buttons
	add_child(layer)
	var screen := EnchantScreen.new()
	layer.add_child(screen)
	screen.open(p)
