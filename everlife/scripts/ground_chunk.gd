class_name GroundChunk
extends Node2D
## Draws a list of recorded ground drawing ops (from the web game's pre-rendered ground).
## Op formats: ["e",x,y,rx,ry,color,alpha] ellipse, ["c",x,y,r,color,alpha] circle, ["p",pts,color,alpha] polygon,
## ["s",segments,color,width,alpha,dashed] strokes, ["r",x,y,w,h,color_or_gradient,alpha] rect.

var ops: Array = []

static func css(c: Variant, alpha: float = 1.0) -> Color:
	if c is String:
		var s: String = c
		if s.begins_with("#"):
			var col := Color(s)
			col.a *= alpha
			return col
		if s.begins_with("rgba("):
			var p := s.substr(5, s.length() - 6).split(",")
			return Color(float(p[0]) / 255.0, float(p[1]) / 255.0, float(p[2]) / 255.0, float(p[3]) * alpha)
	return Color(0, 0, 0, alpha)

var _mesh: Mesh

func _draw() -> void:
	if _mesh == null:
		var m := MeshBrush.new()
		for op in ops:
			_paint(m, op)
		_mesh = m.mesh()
	draw_mesh(_mesh, null)

## The whole chunk goes into one mesh: one draw call, however many shapes it holds.
func _paint(m: MeshBrush, op: Array) -> void:
	match op[0]:
		"e":
			m.ell(op[1], op[2], op[3], op[4], css(op[5], op[6]), 20)
		"c":
			m.ell(op[1], op[2], op[3], op[3], css(op[4], op[5]), 16)
		"p":
			var pts := PackedVector2Array()
			for q in op[1]:
				pts.append(Vector2(q[0], q[1]))
			m.poly(pts, css(op[2], op[3]))
		"s":
			var col := css(op[2], op[4])
			for seg in op[1]:
				for k in range(seg.size() - 1):
					m.segment(Vector2(seg[k][0], seg[k][1]), Vector2(seg[k + 1][0], seg[k + 1][1]), col, op[3])
		"r":
			if op[5] is String:
				_rect(m, op[1], op[1] + op[3], op[2], op[4], css(op[5], op[6]), css(op[5], op[6]))
			else:   # horizontal gradient: stops = [[offset, color], ...]
				var stops: Array = op[5]
				for i in range(stops.size() - 1):
					_rect(m, op[1] + op[3] * stops[i][0], op[1] + op[3] * stops[i + 1][0], op[2], op[4], css(stops[i][1]), css(stops[i + 1][1]))

func _rect(m: MeshBrush, xa: float, xb: float, y: float, h: float, ca: Color, cb: Color) -> void:
	m.tri(Vector2(xa, y), Vector2(xb, y), Vector2(xb, y + h), ca, cb, cb)
	m.tri(Vector2(xa, y), Vector2(xb, y + h), Vector2(xa, y + h), ca, cb, ca)
