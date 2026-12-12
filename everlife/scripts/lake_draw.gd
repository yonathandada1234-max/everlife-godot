class_name LakeDraw
extends Node2D
## Static part of drawLake(): sand ring, water, lily pads. (Fish, ripples and animation come in pass 2.)

const INK := Color("2e2418")
var lr := 150.0

func _blob(r: float, wob: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 41:
		var a := i / 40.0 * 6.283
		var rr := r + sin(a * 3 + .7) * wob + sin(a * 5 + 2) * wob * .5
		p.append(Vector2(cos(a) * rr, sin(a) * rr * 0.78))
	return p

func _draw() -> void:
	draw_colored_polygon(_blob(lr + 18, 6), Color("b8a06a"))
	draw_colored_polygon(_blob(lr, 6), Color("5f9fa0"))
	draw_polyline(_blob(lr, 6), INK, 2.6)
	draw_colored_polygon(_blob(lr - 24, 5), Color("6fb0ad"))
	for l in [[.4, 95, 13, 1], [1.3, 70, 10, 0], [2.2, 105, 12, 0], [3.1, 60, 11, 1], [4.0, 100, 14, 0], [4.9, 85, 10, 0], [5.6, 110, 12, 1]]:
		var a: float = l[0]
		var c := Vector2(cos(a) * l[1], sin(a) * l[1] * 0.78)
		var sz: float = l[2]
		var pts := PackedVector2Array([c])
		for i in 31:
			var an := a + .35 + 5.6 * i / 30.0
			pts.append(c + Vector2(cos(an), sin(an) * 0.78) * sz)
		draw_colored_polygon(pts, Color("6f9a4a"))
		draw_polyline(pts, INK, 1.8)
		if l[3] == 1:
			for k in 5:
				var pa := k / 5.0 * 6.283
				draw_circle(c + Vector2(cos(pa), sin(pa)) * 3, 2.6, Color("f2b5c4"))
			draw_circle(c, 1.8, Color("f6d35c"))
	for i in 9:
		var a := 1.9 + i * .13 + (2.6 if i > 4 else 0.0)
		var rr := lr + 4.0
		var base := Vector2(cos(a) * rr, sin(a) * rr * 0.78)
		var top := base + Vector2(0, -22 - (i % 3) * 4)
		draw_line(base, top, INK, 3.0)
		draw_line(base, top, Color("6f8c45"), 1.4)
		draw_circle(top, 3.2, Color("7a5236"))
