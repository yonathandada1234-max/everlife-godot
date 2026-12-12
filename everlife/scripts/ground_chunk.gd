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

var _pending := PackedVector2Array()  # stroke segments batched into one draw call
var _pcol := Color(0, 0, 0, 0)
var _pw := 0.0

func _flush() -> void:
	if _pending.size() > 0:
		draw_multiline(_pending, _pcol, _pw)
		_pending = PackedVector2Array()

func _draw() -> void:
	for op in ops:
		if op[0] != "s":
			_flush()
		match op[0]:
			"e":
				var pts := PackedVector2Array()
				for i in 20:
					var a := TAU * i / 20.0
					pts.append(Vector2(op[1] + cos(a) * op[3], op[2] + sin(a) * op[4]))
				draw_colored_polygon(pts, css(op[5], op[6]))
			"c":
				draw_circle(Vector2(op[1], op[2]), op[3], css(op[4], op[5]))
			"p":
				var pts2 := PackedVector2Array()
				for q in op[1]:
					pts2.append(Vector2(q[0], q[1]))
				draw_colored_polygon(pts2, css(op[2], op[3]))
			"s":
				var col := css(op[2], op[4])
				if _pcol != col or _pw != op[3]:
					_flush()
					_pcol = col
					_pw = op[3]
				for seg in op[1]:
					for k in range(seg.size() - 1):
						_pending.append(Vector2(seg[k][0], seg[k][1]))
						_pending.append(Vector2(seg[k + 1][0], seg[k + 1][1]))
			"r":
				if op[5] is String:
					draw_rect(Rect2(op[1], op[2], op[3], op[4]), css(op[5], op[6]))
				else:
					_gradient_rect(op)
	_flush()

# horizontal gradient: stops = [[offset, color], ...]
func _gradient_rect(op: Array) -> void:
	var stops: Array = op[5]
	var x0: float = op[1]
	var w: float = op[3]
	for i in range(stops.size() - 1):
		var xa: float = x0 + w * stops[i][0]
		var xb: float = x0 + w * stops[i + 1][0]
		var ca := css(stops[i][1])
		var cb := css(stops[i + 1][1])
		var pts := PackedVector2Array([Vector2(xa, op[2]), Vector2(xb, op[2]), Vector2(xb, op[2] + op[4]), Vector2(xa, op[2] + op[4])])
		draw_polygon(pts, PackedColorArray([ca, cb, cb, ca]))
