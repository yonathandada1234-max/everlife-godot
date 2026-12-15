class_name DrawCuller
extends Node
## Keeps the renderer from walking through things that are never seen. Collision shapes draw nothing
## in the game, yet each one is a canvas item the engine visits every frame (thousands of them on the web).
## Hiding them changes nothing in the physics: a hidden shape still blocks.

func _enter_tree() -> void:
	get_tree().node_added.connect(_added)

func _ready() -> void:
	for n in get_tree().root.find_children("*", "CollisionShape2D", true, false) + get_tree().root.find_children("*", "CollisionPolygon2D", true, false):
		n.visible = false

func _exit_tree() -> void:
	get_tree().node_added.disconnect(_added)

func _added(n: Node) -> void:
	if n is CollisionShape2D or n is CollisionPolygon2D:
		n.visible = false
