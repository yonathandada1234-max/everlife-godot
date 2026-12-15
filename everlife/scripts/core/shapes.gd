class_name Shapes
extends RefCounted
## Collision ellipses as real polygons. Godot physics does not support a non-uniformly scaled CircleShape2D
## (it pushes bodies in wrong directions: teleporting / getting stuck).

static func ellipse(rx: float, ry: float, points := 32) -> CollisionShape2D:
	var p := PackedVector2Array()
	for i in points:
		var a := TAU * i / float(points)
		p.append(Vector2(cos(a) * rx, sin(a) * ry))
	var sh := ConvexPolygonShape2D.new()
	sh.points = p
	var cs := CollisionShape2D.new()
	cs.shape = sh
	return cs
