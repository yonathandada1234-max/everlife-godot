class_name FrostAnimalArt
extends RefCounted
## The looks of the snow crab and the snow horse (web drawFA, drawFTele).

const TILT := 0.78
const INK := Color("2e2418")

static func _stroke(ci: CanvasItem, pts: Array, col: Color, w: float) -> void:
	var p := PackedVector2Array(pts)
	ci.draw_polyline(p, INK, w + 3.0)
	ci.draw_polyline(p, col, w)

static func draw(ci: CanvasItem, o: FrostAnimal) -> void:
	var crab := o.kind == "crab"
	var f := o.fs
	if o.hp <= 0:
		var al := clampf(o.dead - 50.0, 0.0, 1.0)
		if al <= 0.0:
			return
		ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.5))
		if crab:
			SkelArt.oval(ci, 0, -8, 20, 11, Color("e9dfd2", al))
		else:
			SkelArt.oval(ci, 0, -8, 22, 9, Color("b08562", al))
			SkelArt.oval(ci, f * 28, -4, 6, 4, Color("b08562", al))
		ci.draw_set_transform(Vector2.ZERO)
		return
	var t := o.anim_t()
	var mv := o.mvb
	var iw := 1.0 - mv
	var wd := o.st == "wind"
	var sw := o.st == "swing"
	var wl := o.walk
	if wd:
		var a0 := atan2(o.ay, o.ax)
		var cone := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 1.2 + 2.4 * i / 12.0
			cone.append(Vector2(cos(an) * 66.0, sin(an) * 66.0 * TILT))
		ci.draw_colored_polygon(cone, Color(0.8, 0.27, 0.2, clampf(0.15 + (0.4 - o.t) * 1.05, 0.0, 1.0)))
		cone.append(cone[0])
		ci.draw_polyline(cone, Color(0.8, 0.27, 0.2, 0.7), 2.5)
	ci.draw_colored_polygon(SkelArt.ell_pts(0, 0, 17.0 if crab else 15.0, 6), Color(INK, 0.22))
	if crab:
		var fur := Color.WHITE if o.fl > 0.0 else Color("ece2d4")
		var claw := Color("d9774f")
		var bob := absf(sin(wl)) * 1.5
		for s in [-1.0, 1.0]:
			for k in 3:
				var ph := sin(wl + k * 2.1) * 3.0
				var bx: float = s * (8 + k * 5)
				ci.draw_polyline(PackedVector2Array([Vector2(bx, -9), Vector2(bx + s * 8, -12 + ph * 0.4), Vector2(bx + s * 11, 2 + ph * 0.3)]), INK, 2.4)
		var ca := -0.9 if wd else (0.5 if sw else sin(wl * 0.5) * 0.15)
		for s in [-1.0, 1.0]:
			var snap := 0.0
			if not wd and not sw:
				snap = (absf(sin(t * 18.0)) * 0.25 if sin(t * 2.3 + s * 1.7) > 0.75 else 0.0) + sin(t * 1.6 + s) * 0.08 * iw
			var T := Transform2D(s * (ca * 0.6 + snap), Vector2(s * 17, -15 - bob))
			ci.draw_set_transform_matrix(T)
			_stroke(ci, [Vector2.ZERO, Vector2(s * 8, -8)], claw, 3.0)
			ci.draw_set_transform_matrix(T * Transform2D(0.0, Vector2(s * 10, -12)))
			SkelArt.poly(ci, [[0, 4], [s * -4, -4], [s * 2, -11], [s * 9, -7], [s * 5, -2], [s * 10, 0], [s * 6, 5]], claw)
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
		var body := []
		for k in 26:
			var a := PI + k / 25.0 * PI
			var r := 1.0 if k % 2 else 1.12
			body.append([cos(a) * 20.0 * r, -8.0 - bob + sin(a) * 13.0 * r])
		body.append([19, -6 - bob])
		body.append([-19, -6 - bob])
		SkelArt.poly(ci, body, fur)
		ci.draw_colored_polygon(SkelArt.ell_pts(0, -9 - bob, 13, 4), Color("cdbba6"))
		for q in [[-10, -14], [-2, -18], [7, -15], [12, -11], [-14, -10], [3, -12]]:
			ci.draw_line(Vector2(q[0], q[1] - bob), Vector2(q[0] + 2, q[1] + 4 - bob), Color(150 / 255.0, 130 / 255.0, 110 / 255.0, 0.55), 1.2)
		for s in [-1.0, 1.0]:
			var es: float = sin(t * 2.6 + s * 2.0) * 1.6
			var eye := Vector2(s * 7 + es, -29.5 - bob)
			ci.draw_line(Vector2(s * 5, -20 - bob), Vector2(s * 7 + es, -28 - bob), INK, 2.0)
			ci.draw_circle(eye, 3.0, Color.WHITE)
			ci.draw_arc(eye, 3.0, 0, TAU, 12, INK, 1.6)
			ci.draw_circle(eye + Vector2(f * 0.8, 0), 1.3, INK)
	else:
		var coat := Color.WHITE if o.fl > 0.0 else Color("b58d6a")
		var dark := Color("8f6a4c")
		var mane := Color("f1f4f6")
		var lg := sin(wl) * 4.0
		for q in [[-10, 1], [-5, -1], [7, 1], [12, -1]]:
			ci.draw_line(Vector2(q[0] * f, -12), Vector2(q[0] * f + lg * q[1] * 0.5, 0), INK, 5.0)
		for q in [[-10, 1], [-5, -1], [7, 1], [12, -1]]:
			ci.draw_line(Vector2(q[0] * f, -12), Vector2(q[0] * f + lg * q[1] * 0.5, -1), dark, 2.6)
		var tail := ReaperArt.quad(Vector2(-f * 16, -17), Vector2(-f * (24 + sin(t * 3.2) * 3), -14 + cos(t * 3.2) * 2), Vector2(-f * (22 + sin(t * 3.2 - 0.8) * 4), -5), 8)
		ci.draw_polyline(tail, INK, 4.0)
		ci.draw_polyline(tail, mane, 2.4)
		var hbb := -absf(sin(wl)) * 1.5 * mv + sin(t * 2.0) * 0.5 * iw
		SkelArt.oval(ci, 0, -16 + hbb, 17, 8, coat)
		var hx := f * 16.0
		var hy := -66.0
		if wd:
			hx = f * 4.0
			hy = -72.0
		if sw:
			var p := 1.0 - o.t / 0.2
			hx = f * (8.0 + p * 26.0)
			hy = -70.0 + p * 44.0
		if not wd and not sw:
			hy += sin(t * 1.7) * 2.0 * iw + sin(wl) * 2.0 * mv
			hx += sin(t * 0.9) * 1.5 * iw
		hy += sin(wl * 0.5) * 1.5
		var neck := Vector2(f * 11, -19)
		var bend := Vector2(f * 14, -44)
		var line := ReaperArt.quad(neck, bend, Vector2(hx, hy), 10)
		ci.draw_polyline(line, INK, 10.0)
		ci.draw_polyline(line, coat, 6.6)
		ci.draw_polyline(ReaperArt.quad(neck + Vector2(-f * 3.5, -2), bend + Vector2(-f * 3.5, 0), Vector2(hx - f * 3.5, hy + 2), 10), mane, 2.2)
		ci.draw_set_transform(Vector2(hx, hy), f * (0.5 if sw else (-0.3 if wd else 0.25)))
		SkelArt.oval(ci, f * 5, 1, 8, 4.6, coat)
		SkelArt.oval(ci, f * 11, 2.4, 3.2, 2.8, dark)
		SkelArt.poly(ci, [[-f * 1, -3], [f * 1, -9], [f * 3, -3]], coat)
		ci.draw_circle(Vector2(f * 5, -0.5), 1.3, INK)
		ci.draw_set_transform(Vector2.ZERO)
	if o.hp < o.max_hp:
		o.draw_bar(-50.0 if crab else -90.0)
