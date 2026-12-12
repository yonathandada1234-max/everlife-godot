class_name RiverFx
extends Node2D
## Port of drawRiver(): moving light/dark water patches, glints, small fish shadows swimming upstream,
## and a big fish that jumps now and then. Drawn on top of the ground, under the bridge.

const RHW := 55.0
const INK := Color("2e2418")
var world: Node
var rxc := 1530.0
var wh := 2600.0
var _bf_t := -1.0
var _bf_next := 5.0
var _bf_x := 0.0
var _bf_y := 0.0
var _bf_d := 1.0

func riv(y: float) -> float:
	return rxc + sin(y / 170.0) * 28.0

func _process(_dt: float) -> void:
	var vr := ViewUtil.visible_rect(self)
	var cx := riv(vr.get_center().y)
	if cx + RHW + 60.0 > vr.position.x and cx - RHW - 60.0 < vr.end.x:
		queue_redraw()

func _inside_river(poly: PackedVector2Array) -> bool:
	for v in poly:
		if absf(v.x - riv(v.y)) > RHW - 2.0:
			return false
	return true

func _ell(c: Vector2, rx: float, ry: float, rot: float = 0.0, n: int = 14) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / float(n)
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p

func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	var tl: Vector2 = inv * Vector2.ZERO
	var br: Vector2 = inv * get_viewport_rect().size
	var y0 := tl.y - 40.0
	var y1 := br.y + 40.0
	var vw := br.x - tl.x
	var vh := br.y - tl.y
	var cy := tl.y + vh / 2.0
	if not (riv(cy) + RHW + 60.0 > tl.x and riv(cy) - RHW - 60.0 < tl.x + vw):
		return
	# river slice used as the clip region for the patches
	var clip := PackedVector2Array()
	var y := y0
	while y <= y1 + 12.0:
		clip.append(Vector2(riv(y) - RHW + 1.0, y))
		y += 12.0
	var yl := floorf((y1 + 12.0 - y0) / 12.0) * 12.0 + y0
	while yl >= y0:
		clip.append(Vector2(riv(yl) + RHW - 1.0, yl))
		yl -= 12.0
	# moving patches
	for j in 8:
		var off := -40.0 + j * 11.5 + sin(j * 2.3) * 5.0
		var sp := 34.0 + float((j * 7) % 4) * 9.0
		var gap := 150.0 + float(j % 3) * 40.0
		var ln := 38.0 + float(j % 4) * 12.0
		var wd := 8.0 + float(j % 3) * 3.0
		var lt := j % 2 == 0
		var ph := fposmod(t * sp + j * 71.0, gap)
		var col := Color(150 / 255.0, 215 / 255.0, 205 / 255.0, 0.30) if lt else Color(48 / 255.0, 110 / 255.0, 115 / 255.0, 0.20)
		var yy := floorf(y0 / gap) * gap + ph - ln
		while yy < y1 + ln:
			var cx := riv(yy) + off + sin(t * 0.8 + yy / 60.0 + j) * 4.0
			var a := atan2(riv(yy + 20.0) - riv(yy - 20.0), 40.0)
			for e in [[Vector2(cx, yy), wd, ln * 0.5], [Vector2(cx, yy) + Vector2(0, ln * 0.12).rotated(-a), wd * 0.6, ln * 0.32]]:
				var poly := _ell(e[0], e[1], e[2], -a)
				if _inside_river(poly):
					draw_colored_polygon(poly, col)
					continue
				for r in Geometry2D.intersect_polygons(poly, clip):
					if r.size() >= 3 and not Geometry2D.triangulate_polygon(r).is_empty():
						draw_colored_polygon(r, col)
			yy += gap
	# glints
	for k in 10:
		var gp := 260.0
		var ys := fposmod(k * gp * 0.37 + t * 48.0, gp) + floorf(y0 / gp) * gp
		var yy2 := ys
		while yy2 < y1:
			var q := fposmod(t * 0.5 + k * 0.31, 1.0)
			var cx2 := riv(yy2) + sin(k * 4.1) * 34.0
			draw_colored_polygon(_ell(Vector2(cx2, yy2), 2.2, 5.0), Color(235 / 255.0, 250 / 255.0, 245 / 255.0, sin(q * PI) * 0.45))
			yy2 += gp
	# small fish shadows swimming upstream
	for k in 16:
		var per := wh + 200.0
		var fy := fposmod(k * per / 16.0 - t * (16.0 + (k % 3) * 5.0), per) - 100.0
		if fy < y0 or fy > y1:
			continue
		var fx := riv(fy) + sin(t * 0.6 + k * 1.9) * 30.0
		var w := sin(t * 9.0 + k) * 0.25
		var m := k % 3
		var col2 := Color(Color("24494c"), 0.42)
		draw_set_transform(Vector2(fx, fy), -PI / 2.0 + w * 0.4, Vector2.ONE)
		draw_colored_polygon(_ell(Vector2.ZERO, 7.0 + m, 2.8), col2)
		draw_colored_polygon(PackedVector2Array([Vector2(-6 - m, 0), Vector2(-11 - m, -3 + w * 4), Vector2(-11 - m, 3 + w * 4)]), col2)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	_big_fish(t, tl, vh)

func _big_fish(t: float, tl: Vector2, vh: float) -> void:
	if _bf_t < 0.0 and t > _bf_next:
		_bf_y = tl.y + vh * (0.25 + randf() * 0.5)
		_bf_x = riv(_bf_y) + (randf() - 0.5) * 50.0
		_bf_d = 1.0 if randf() < 0.5 else -1.0
		_bf_t = t
	if _bf_t < 0.0:
		return
	var p := (t - _bf_t) / 1.15
	if p > 1.6:
		_bf_t = -1.0
		_bf_next = t + 9.0 + randf() * 10.0
		return
	var sx := _bf_x - _bf_d * 22.0
	var ex := _bf_x + _bf_d * 22.0
	_ring(sx, _bf_y, p * 1.6)
	_ring(ex, _bf_y + 10.0, (p - 0.95) * 1.6)
	if p <= 1.0:
		var fx := sx + (ex - sx) * p
		var fy := _bf_y + 10.0 * p - sin(p * PI) * 46.0
		draw_set_transform(Vector2(fx, _bf_y + 10.0 * p), 0, Vector2(1, 1))
		draw_colored_polygon(_ell(Vector2.ZERO, 16.0, 4.0), Color(INK, 0.25))
		draw_set_transform(Vector2(fx, fy), (p - 0.5) * 2.4 * _bf_d, Vector2(_bf_d, 1))
		var tail := PackedVector2Array([Vector2(-16, 0), Vector2(-25, -7), Vector2(-23, 0), Vector2(-25, 7)])
		draw_colored_polygon(tail, Color("7d9aa3"))
		var tl2 := tail.duplicate()
		tl2.append(tail[0])
		draw_polyline(tl2, INK, 2.0)
		var fin := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			fin.append(Vector2(-4, -7) * (1 - u) * (1 - u) + Vector2(2, -13) * 2 * u * (1 - u) + Vector2(8, -7) * u * u)
		draw_colored_polygon(fin, Color("7d9aa3"))
		var fl := fin.duplicate()
		fl.append(fin[0])
		draw_polyline(fl, INK, 2.0)
		var body := _ell(Vector2.ZERO, 18.0, 7.5, 0.0, 20)
		draw_colored_polygon(body, Color("9fb9bf"))
		var bl := body.duplicate()
		bl.append(body[0])
		draw_polyline(bl, INK, 2.0)
		draw_colored_polygon(_ell(Vector2(2, 3), 13.0, 3.0), Color("e2ecea"))
		draw_colored_polygon(_ell(Vector2(-1, 0.5), 12.0, 1.6), Color(Color("c9705a"), 0.6))
		for s in [[-8, -3], [-3, -4], [3, -3.5], [-6, -1]]:
			draw_circle(Vector2(s[0], s[1]), 1.0, Color("5a7077"))
		draw_circle(Vector2(11, -1.5), 2.2, Color.WHITE)
		draw_circle(Vector2(11.6, -1.5), 1.2, INK)
		var gill := PackedVector2Array()
		for i in 7:
			var u := i / 6.0
			gill.append(Vector2(6, -5) * (1 - u) * (1 - u) + Vector2(8, 0) * 2 * u * (1 - u) + Vector2(6, 5) * u * u)
		draw_polyline(gill, INK, 1.2)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		if p < 0.25 or p > 0.8:
			var q := p / 0.25 if p < 0.25 else (p - 0.8) / 0.2
			for k in 5:
				var ax := (sx if p < 0.25 else ex) + (k - 2) * 6.0
				var ay := _bf_y + (0.0 if p < 0.25 else 10.0) - sin(q * PI) * (10.0 + (k % 2) * 8.0)
				draw_circle(Vector2(ax + (k - 2) * q * 5.0, ay), 1.8, Color(235 / 255.0, 248 / 255.0, 245 / 255.0, 0.9))

func _ring(cx: float, cy: float, q: float) -> void:
	if q < 0.0 or q > 1.0:
		return
	var col := Color(240 / 255.0, 250 / 255.0, 245 / 255.0, 1.0 - q)
	var a := _ell(Vector2(cx, cy), 6.0 + q * 26.0, (6.0 + q * 26.0) * 0.45, 0.0, 24)
	a.append(a[0])
	draw_polyline(a, col, 2.0)
	var b := _ell(Vector2(cx, cy), 3.0 + q * 14.0, (3.0 + q * 14.0) * 0.45, 0.0, 24)
	b.append(b[0])
	draw_polyline(b, col, 2.0)
