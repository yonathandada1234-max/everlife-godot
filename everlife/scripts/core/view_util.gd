class_name ViewUtil
extends RefCounted
## Performance helper: is a world point inside the visible area (plus margin)? Used to skip redraws/updates off screen.

static func visible_rect(node: CanvasItem) -> Rect2:
	var vp := node.get_viewport()
	var inv := vp.get_canvas_transform().affine_inverse()
	var tl: Vector2 = inv * Vector2.ZERO
	var br: Vector2 = inv * vp.get_visible_rect().size
	return Rect2(tl, br - tl)

static func near_view(node: CanvasItem, world_pos: Vector2, margin: float) -> bool:
	return visible_rect(node).grow(margin).has_point(world_pos)
