class_name CaveDraw
extends Node2D
## Port of drawCave(): the cave mound at CV (330,520) with its dark entrance. Node sits at (CV.x, CV.y-20) for y-sorting
## (web sort key CV.y-20); drawing is offset by +20.

const INK := Color("2e2418")

func _poly(pts: Array, fill: Color) -> void:
	SkelArt.poly(_batch, pts, fill)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_set_transform(Vector2(0, 20), 0, Vector2.ONE)
	# shadow
	var sh := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		sh.append(Vector2(cos(a) * 162.0, -6.0 + sin(a) * 30.0))
	_batch.draw_colored_polygon(sh, Color(INK, 0.25))
	_poly([[-158, -6], [-150, -48], [-118, -96], [-62, -132], [6, -146], [78, -128], [126, -88], [152, -44], [160, -6], [100, 6], [40, 10], [-40, 10], [-100, 6]], Color("8b8778"))
	_poly([[-118, -96], [-62, -132], [6, -146], [78, -128], [40, -118], [-20, -120], [-70, -104]], Color("9b978a"))
	for m in [[-92, -104, 18], [-40, -134, 14], [60, -126, 16], [112, -80, 12], [-130, -56, 11]]:
		var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0
			pts.append(Vector2(m[0] + cos(a) * m[2], m[1] + sin(a) * m[2] * 0.55))
		_batch.draw_colored_polygon(pts, Color("6f8c45"))
	for c in [[-96, -60, -80, -40], [96, -72, 110, -52], [-30, -100, -14, -88], [64, -96, 52, -78]]:
		_batch.draw_line(Vector2(c[0], c[1]), Vector2(c[2], c[3]), Color(INK, 0.4), 1.6)
	# entrance (two nested quadratic arches)
	_batch.draw_colored_polygon(_arch(46.0, -80.0, -74.0, 10.0), Color("2a221a"))
	var outline := _arch(46.0, -80.0, -74.0, 10.0)
	outline.append(outline[0])
	_batch.draw_polyline(outline, INK, 2.6)
	_batch.draw_colored_polygon(_arch(30.0, -56.0, -50.0, 10.0), Color("16120d"))
	for s in [[-70, 8, 10], [-56, 14, 7], [64, 10, 9], [80, 4, 7]]:
		var p := PackedVector2Array()
		for i in 6:
			var a := i / 6.0 * 6.283
			p.append(Vector2(s[0] + cos(a) * s[2], s[1] - 4 + sin(a) * s[2] * 0.7))
		_batch.draw_colored_polygon(p, Color("9a9586"))
		var l := p.duplicate()
		l.append(p[0])
		_batch.draw_polyline(l, INK, 2.4)

## moveTo(-w,10) quad(-w-4?,..) : web: M(-hw,10) Q(-hw-4, qy) (0, top) Q(hw+4, qy) (hw,10) Z
func _arch(hw: float, top: float, qy: float, base: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var c1 := Vector2(-hw - (4.0 if hw > 40.0 else 2.0), qy)
	var c2 := Vector2(hw + (4.0 if hw > 40.0 else 2.0), qy)
	for i in 13:
		var t := i / 12.0
		pts.append(Vector2(-hw, base) * (1 - t) * (1 - t) + c1 * 2 * t * (1 - t) + Vector2(0, top) * t * t)
	for i in 1 + 12:
		var t := i / 12.0
		pts.append(Vector2(0, top) * (1 - t) * (1 - t) + c2 * 2 * t * (1 - t) + Vector2(hw, base) * t * t)
	return pts
