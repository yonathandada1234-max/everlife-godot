class_name FireArt
extends RefCounted
## Flames (web flame()) shared by the campfire and burning trees.

const INK := Color("2e2418")

static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, out: PackedVector2Array) -> void:
	for i in 8:
		var t := i / 8.0
		out.append(a.bezier_interpolate(b, c, d, t))

static func shape(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	var top := Vector2(x, y - h)
	var low := Vector2(x, y + h * 0.3)
	_bez(top, Vector2(x + w * 0.9, y - h * 0.35), Vector2(x + w, y + h * 0.25), low, p)
	_bez(low, Vector2(x - w, y + h * 0.25), Vector2(x - w * 0.9, y - h * 0.35), top, p)
	return p

## Red outline flame with an orange and a yellow heart.
static func draw(c: CanvasItem, x: float, y: float, w: float, h: float) -> void:
	if w < 0.5 or h < 0.5:
		return
	var p := shape(x, y, w, h)
	c.draw_colored_polygon(p, Color("e0552f"))
	p.append(p[0])
	c.draw_polyline(p, INK, 1.6)
	c.draw_colored_polygon(shape(x, y + h * 0.15, w * 0.62, h * 0.68), Color("f08a35"))
	c.draw_colored_polygon(shape(x, y + h * 0.28, w * 0.32, h * 0.38), Color("f6d35c"))
