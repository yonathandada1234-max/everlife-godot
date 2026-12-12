class_name YetiArt
extends RefCounted
## The look of a yeti, its breath and its tell (web drawYeti, drawBreathTele).

const TILT := 0.78
const INK := Color("2e2418")

static func line(ci: CanvasItem, pts: Array, col: Color, w: float) -> void:
	ci.draw_polyline(PackedVector2Array(pts), col, w)

static func disc(ci: CanvasItem, at: Vector2, r: float, col: Color) -> void:
	ci.draw_circle(at, r, col)

## A ragged ring of fur.
static func tuft(cx: float, cy: float, rx: float, ry: float, n: int, spike: float) -> Array:
	var p := []
	for k in n:
		var a := k / float(n) * TAU
		var r := 1.0 if k % 2 else spike
		p.append([cx + cos(a) * rx * r, cy + sin(a) * ry * r])
	return p

## A ground wedge (web arc from the feet), squashed by the tilt.
static func wedge(ci: CanvasItem, at: Vector2, a: float, half: float, r: float, fill: Color, edge := Color.TRANSPARENT, w := 0.0, r0 := 0.0) -> void:
	var p := PackedVector2Array([at + Vector2.from_angle(a) * r0 * Vector2(1, TILT)])
	for i in 17:
		var an := a - half + 2.0 * half * i / 16.0
		p.append(at + Vector2(cos(an) * r, sin(an) * r * TILT))
	if r > 2.0 and fill.a > 0.0:
		ci.draw_colored_polygon(p, fill)
	if w > 0.0:
		p.append(p[0])
		ci.draw_polyline(p, edge, w)

static func draw(ci: CanvasItem, o: Yeti) -> void:
	var W0 := Color("f1f4f6")
	var SH := Color("d5dee6")
	var FC := Color("8fa6b8")
	if o.hp <= 0:
		var al := clampf(o.dead - 50.0, 0.0, 1.0)
		if al <= 0.0:
			return
		ci.modulate.a = al
		SkelArt.poly(ci, [[-22, -2], [-15, -12], [0, -15], [15, -11], [23, -3], [8, 2], [-10, 2]], W0)
		SkelArt.oval(ci, -17, -8, 7, 6, W0)
		return
	ci.modulate.a = 1.0
	var st := o.st
	var f := o.fs
	if st == "bwind" or st == "breath":
		wedge(ci, Vector2.ZERO, atan2(o.ay, o.ax), 0.55, 190.0,
				Color(140 / 255.0, 200 / 255.0, 235 / 255.0, 0.12 + (0.7 - o.t) * 0.35) if st == "bwind" else Color(200 / 255.0, 235 / 255.0, 250 / 255.0, 0.28),
				Color(120 / 255.0, 190 / 255.0, 230 / 255.0, 0.8), 2.5)
	elif st == "wind":
		wedge(ci, Vector2.ZERO, atan2(o.ay, o.ax), 1.2, 66.0, Color(0.8, 0.27, 0.2, clampf(0.15 + (0.4 - o.t) * 1.05, 0.0, 1.0)), Color(0.8, 0.27, 0.2, 0.7), 2.5)
	var jit := Vector2(sin(Time.get_ticks_msec() / 28.0 + o.position.x) * 1.2 if o.scared else 0.0, 0)
	ci.draw_colored_polygon(SkelArt.ell_pts(jit.x, 0, 20, 7.6), Color(INK, 0.22))
	var C := Color.WHITE if o.fl > 0.0 else W0
	var wl := sin(o.walk) * 4.0
	var wd := st == "wind"
	var sw := st == "swing"
	var bw := st == "bwind"
	var br := st == "breath"
	var mv := o.mvb
	var iw := 1.0 - mv
	var t := o.anim_t()
	var bth := sin(t * 2.1)
	var bob := -absf(sin(o.walk)) * 2.5 * mv + bth * 0.8 * iw
	var hl := sin(t * 2.1 - 0.8) * iw
	ci.draw_set_transform(jit)
	for s in [-1.0, 1.0]:
		var lf := maxf(0.0, cos(o.walk) * s) * 3.5 * mv
		SkelArt.oval(ci, s * 8 + wl * s * 0.6, -7 - lf, 7, 9, C)
		SkelArt.oval(ci, s * 8 + wl * s * 0.6, -1 - lf, 7, 3.5, FC)
	var body := Transform2D(0.0, jit + Vector2(0, bob)) * Transform2D(f * 0.05 * mv + (-f * 0.08 if wd else (f * 0.1 if sw else 0.0)), Vector2.ZERO)
	ci.draw_set_transform_matrix(body * Transform2D(Vector2(1.0 + 0.03 * bth * iw, 0), Vector2(0, 1.0 + 0.04 * bth * iw), Vector2(0, -12)) * Transform2D(0.0, Vector2(0, 12)))
	SkelArt.poly(ci, tuft(0, -34, 19, 23, 20, 1.1), C)
	ci.draw_colored_polygon(SkelArt.ell_pts(f * 3, -30, 10, 13), SH)
	ci.draw_set_transform_matrix(body)
	for s in [-1.0, 1.0]:
		var front: bool = s == f
		var hand := Vector2(s * 21 - wl * s * 0.9 * mv + sin(t * 2.1 + s) * 0.8 * iw, -13 + absf(wl) * 0.4 * mv + bth * 0.6 * iw)
		if front and wd:
			hand = Vector2(f * 16, -64)
		if front and sw:
			var p := 1.0 - o.t / 0.2
			hand = Vector2(f * (16 + p * 16), -64 + p * 54)
		ci.draw_line(Vector2(s * 14, -46), hand, INK, 13.0)
		ci.draw_line(Vector2(s * 14, -46), hand, C, 9.5)
		SkelArt.oval(ci, hand.x, hand.y, 5.6, 5, FC)
	ci.draw_set_transform_matrix(body * Transform2D(sin(t * 1.2) * 0.05 * iw, Vector2(f * 0.8 * mv, hl)))
	SkelArt.poly(ci, tuft(f * 2, -60, 12, 11, 14, 1.13), C)
	SkelArt.oval(ci, f * 5, -58, 7.5, 6.5, FC)
	disc(ci, Vector2(f * 5 - 2.6, -60), 1.4, INK)
	disc(ci, Vector2(f * 5 + 2.6, -60), 1.4, INK)
	ci.draw_line(Vector2(f * 5 - 5.5, -63.5), Vector2(f * 5 - 1, -62), INK, 1.6)
	ci.draw_line(Vector2(f * 5 + 5.5, -63.5), Vector2(f * 5 + 1, -62), INK, 1.6)
	if bw or br:
		ci.draw_colored_polygon(SkelArt.ell_pts(f * 6, -54.5, 3, 3.5 if br else 2.4, 12), Color("2e3a48"))
		if bw:
			disc(ci, Vector2(f * 9, -55), 3.0 + (0.7 - o.t) * 7.0, Color(170 / 255.0, 225 / 255.0, 250 / 255.0, 0.6))
	else:
		ci.draw_line(Vector2(f * 5 - 2.5, -54.5), Vector2(f * 5 + 2.5, -54.5), INK, 1.4)
	ci.draw_set_transform_matrix(body)
	for q in [[-8, -40], [6, -24], [-4, -18], [10, -42], [-12, -28]]:
		ci.draw_line(Vector2(q[0], q[1]), Vector2(q[0] + 3, q[1] + 5), Color(150 / 255.0, 170 / 255.0, 190 / 255.0, 0.6), 1.3)
	ci.draw_set_transform(jit)
	ci.draw_rect(Rect2(-20, -84, 40, 9), INK)
	ci.draw_rect(Rect2(-18, -82, 36, 5), Color("6b3a3a"))
	ci.draw_rect(Rect2(-18, -82, 36.0 * o.hp / o.max_hp, 5), Color("cf4b3a"))
	ci.draw_set_transform(Vector2.ZERO)
