class_name ScreenLayer
extends RefCounted
## A screen-space layer (text over a boss, a death screen, a chest panel) for a node that lives in the world.
## The world is drawn in its own view (see WorldView), so a layer added inside it would sit under the HUD
## and follow the world's resolution. This puts it on the real screen, sharp and above the HUD as asked,
## and frees it together with its owner.

static func make(owner: Node, layer: int) -> CanvasLayer:
	var l := CanvasLayer.new()
	l.layer = layer
	var view := owner.get_viewport()
	if view is SubViewport and view.get_parent() != null:
		if view.get_parent().is_node_ready():   # at once, so the screen can be opened right away
			view.get_parent().add_child(l)
		else:   # while the world itself is still being built
			view.get_parent().add_child.call_deferred(l)
		owner.tree_exiting.connect(l.queue_free)
	else:
		owner.add_child(l)
	return l
