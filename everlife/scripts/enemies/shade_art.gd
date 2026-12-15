class_name ShadeArt
extends RefCounted
## Look of a shade (web drawShade and its purple warning cone).

const INK := Color("2e2418")
const TILT := 0.78

static func _limb(c: Object, pts: PackedVector2Array, col: Color, ink: float, w: float) -> void:
	c.draw_polyline(pts, INK, ink)
	c.draw_polyline(pts, col, w)

static func draw(o: Shade) -> void:
	var dead := o.hp <= 0
	var k := minf(1.0, o.dying / 1.4) if dead else 0.0
	o.modulate.a = maxf(0.0, (1.0 - k) if dead else o.fade) * 0.93
	var t := Time.get_ticks_msec() / 1000.0
	var x := o.global_position.x
	if o.st == "wind" and not dead:
		var a0 := atan2(o.ay, o.ax)
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 1.2 + 2.4 * i / 12.0
			pts.append(Vector2(cos(an) * 66.0, sin(an) * 66.0 * TILT))
		o._batch.draw_colored_polygon(pts, Color(150 / 255.0, 90 / 255.0, 230 / 255.0, clampf(0.15 + (0.4 - o.t) * 1.05, 0.0, 1.0)))
		pts.append(pts[0])
		o._batch.draw_polyline(pts, Color(176 / 255.0, 124 / 255.0, 1.0, 0.8), 2.5)
	if not dead:
		o.draw_shadow(12.0)
	var C := Color("e9ddff") if o.fl > 0.0 else Color("2b2040")
	var f := o.fs
	var wl := sin(o.walk) * 5.0
	var wd := o.st == "wind"
	var sw := o.st == "swing"
	var sy := sin(t * 2.2 + x) * 1.5
	var hy := sin(t * 2.2 + x - 0.7) * 1.8
	var lean := -f * 0.12 if wd else (f * 0.16 if sw else f * 0.08 * o.mvb)
	var lift := Transform2D(0.0, Vector2(0, -k * 28.0))
	o._batch.draw_set_transform_matrix(lift)
	for s in [-1.0, 1.0]:
		_limb(o._batch, PackedVector2Array([Vector2(s * 2.5, -32), Vector2(s * 2.5 + wl * s, 0)]), C, 5.0, 2.6)
	var body := lift * Transform2D(0.0, Vector2(0, -30)) * Transform2D(lean, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 30))
	o._batch.draw_set_transform_matrix(body)
	SkelArt.poly(o._batch, [[-5, -68 + sy], [5, -68 + sy], [4 + sin(t * 3.0) * 0.8, -30], [-4 + sin(t * 3.0 + 1.0) * 0.8, -30]], C)
	for s in [-1.0, 1.0]:
		var raise: bool = (wd or sw) and s == f
		var hand := Vector2(s * 13 + f * 6, -82) if raise else Vector2(s * 9 + sin(t * 2.0 + s) * 1.5, -34 + wl * 0.3 * s)
		var shoulder := Vector2(s * 4, -64 + sy)
		var bend := (shoulder + hand) / 2.0 + Vector2(s * 3 + sin(t * 3.1 + s * 1.3) * 3.0, cos(t * 2.7 + s) * 2.5)
		var arm := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			arm.append(shoulder.lerp(bend, u).lerp(bend.lerp(hand, u), u))
		_limb(o._batch, arm, C, 4.6, 2.2)
		o._batch.draw_circle(hand, 2.3, C)
	var head := body * Transform2D(0.0, Vector2(0, -70 + sy)) * Transform2D(sin(t * 1.4 + x) * 0.12, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 70 - sy))
	o._batch.draw_set_transform_matrix(head)
	SkelArt.oval(o._batch, 0, -76 + hy, 5, 7.2, C)
	for s in [-1.0, 1.0]:
		o._batch.draw_circle(Vector2(s * 2.3 + f * 1.2, -77 + hy), 3.2, Color(190 / 255.0, 150 / 255.0, 1.0, 0.35))
		o._batch.draw_circle(Vector2(s * 2.3 + f * 1.2, -77 + hy), 1.3, Color("e8d8ff"))
	o._batch.draw_set_transform_matrix(lift)
	for i in 3:   # wisps rising off it
		var ph := fmod(t * 0.9 + i * 0.37, 1.0)
		o._batch.draw_line(Vector2(-6 + i * 6, -30 - ph * 8.0), Vector2(-6 + i * 6 + sin(ph * 6.0 + i) * 3.0, -52 - ph * 30.0), Color(176 / 255.0, 124 / 255.0, 1.0, 0.35 * (1.0 - ph) * 0.6 * 2.0), 1.6)
	o._batch.draw_set_transform_matrix(Transform2D.IDENTITY)
	if not dead and o.hp < o.max_hp:
		o.draw_bar(-96.0)
