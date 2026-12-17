class_name MerchantArt
extends RefCounted
## The Old Merchant, fat in his furs, on a shaggy white deer. Feet of the deer at (0, 0), facing right.

const INK := Color("2e2418")
const COAT := Color("f4f7fa")
const SHADE := Color("cfd9e2")
const FUR := Color("7a5636")
const TRIM := Color("e6d3ae")
const SKIN := Color("e9b992")
const HORN := Color("b08a5a")

static func _oval(b: Object, c: Vector2, rx: float, ry: float, col: Color, ink := 2.2) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	b.draw_colored_polygon(pts, col)
	if ink > 0.0:
		b.draw_polyline(pts, INK, ink, true)

static func _leg(b: Object, x: float, swing: float, lift: float) -> void:
	var a := Vector2(x, -26)
	var c := Vector2(x + swing * 14.0, -2.0 - lift * 9.0)
	b.draw_line(a, c, INK, 9.0, true)
	b.draw_line(a, c, SHADE, 5.0, true)
	b.draw_circle(c, 3.6, INK)

## `air`: 0 standing, 1 galloping through the sky. `t`: seconds, for his small movements.
static func draw(b: Object, air: float, t: float) -> void:
	var bob := sin(t * 2.2) * 1.4
	var i := 0
	for x in [-24.0, -12.0, 14.0, 26.0]:
		var ph := t * 13.0 + (0.0 if x < 0.0 else PI) + (i % 2) * 0.7   # hind pair, then fore pair
		_leg(b, x, sin(ph) * air, maxf(0.0, cos(ph)) * air)
		i += 1
	# the deer: a shaggy body, neck, head and antlers
	_oval(b, Vector2(0, -38), 34, 19, COAT)
	for k in 7:
		_oval(b, Vector2(-26 + k * 8.6, -24 + absf(k - 3) * -0.6), 5.5, 5.0, COAT, 1.8)
	_oval(b, Vector2(-33, -44), 7, 6, COAT)
	var cloth := PackedVector2Array([Vector2(-20, -56), Vector2(12, -56), Vector2(15, -34), Vector2(-23, -34)])
	b.draw_colored_polygon(cloth, Color("a4443a"))
	cloth.append(cloth[0])
	b.draw_polyline(cloth, INK, 2.0, true)
	b.draw_line(Vector2(-22, -38), Vector2(14, -38), TRIM, 3.0, true)
	b.draw_colored_polygon(PackedVector2Array([Vector2(20, -46), Vector2(36, -68), Vector2(46, -60), Vector2(34, -32)]), COAT)
	b.draw_line(Vector2(20, -46), Vector2(36, -68), INK, 2.2, true)
	b.draw_line(Vector2(46, -60), Vector2(34, -32), INK, 2.2, true)
	_oval(b, Vector2(46, -68), 14, 10, COAT)
	_oval(b, Vector2(58, -65), 4, 3.5, INK, 0.0)
	b.draw_circle(Vector2(47, -71), 2.0, INK)
	_oval(b, Vector2(33, -74), 7, 3.5, SHADE)
	for side in [0.0, 9.0]:
		var root := Vector2(40 + side, -76)
		var tip := root + Vector2(-4 + side * 0.6, -26)
		for seg in [[root, tip], [root.lerp(tip, 0.45), root.lerp(tip, 0.45) + Vector2(10, -8)], [root.lerp(tip, 0.75), root.lerp(tip, 0.75) + Vector2(-10, -7)]]:
			b.draw_line(seg[0], seg[1], INK, 5.5, true)
			b.draw_line(seg[0], seg[1], HORN, 2.6, true)
	# the merchant: round belly in furs, hood, beard, and a sack behind him
	_oval(b, Vector2(-24, -66 + bob), 13, 15, Color("8a6a44"))
	_oval(b, Vector2(-4, -68 + bob), 19, 20, FUR)
	b.draw_line(Vector2(-4, -86 + bob), Vector2(-4, -52 + bob), TRIM, 5.0, true)
	_oval(b, Vector2(2, -50), 9, 6, Color("4a3222"))
	_oval(b, Vector2(2, -92 + bob), 14, 13, TRIM)
	_oval(b, Vector2(4, -91 + bob), 9.5, 9, SKIN)
	_oval(b, Vector2(6, -85 + bob), 9, 7, Color("e9e9e9"), 1.6)
	b.draw_line(Vector2(2, -94 + bob), Vector2(5, -93 + bob), INK, 2.0, true)
	b.draw_line(Vector2(9, -93 + bob), Vector2(12, -94 + bob), INK, 2.0, true)
	b.draw_circle(Vector2(9, -90 + bob), 2.6, Color("d98a70"))
	b.draw_line(Vector2(6, -68 + bob), Vector2(24, -58 + sin(t * 3.0) * 2.0), INK, 8.0, true)
	b.draw_line(Vector2(6, -68 + bob), Vector2(24, -58 + sin(t * 3.0) * 2.0), FUR, 4.5, true)
