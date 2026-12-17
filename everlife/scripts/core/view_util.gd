class_name ViewUtil
extends RefCounted
## Performance helper: is a world point inside the visible area (plus margin)? Used to skip redraws/updates off screen.

## Hundreds of nodes ask this every frame, so the answer is worked out once per frame and viewport.
static var _rect := Rect2()
static var _frame := -1
static var _view: Viewport

static func visible_rect(node: CanvasItem) -> Rect2:
	var vp := node.get_viewport()
	var frame := Engine.get_process_frames()
	if frame != _frame or vp != _view:
		_frame = frame
		_view = vp
		var inv := vp.get_canvas_transform().affine_inverse()
		var tl: Vector2 = inv * Vector2.ZERO
		_rect = Rect2(tl, inv * vp.get_visible_rect().size - tl)
	return _rect

static func near_view(node: CanvasItem, world_pos: Vector2, margin: float) -> bool:
	return visible_rect(node).grow(margin).has_point(world_pos)
