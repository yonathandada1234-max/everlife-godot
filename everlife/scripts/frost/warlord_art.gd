class_name WarlordArt
extends RefCounted
## The Yeti Warlord (web drawYetiBoss, drawBossTele): twice a yeti, with a sword and a hammer.

const TILT := 0.78
const INK := Color("2e2418")
const W0 := Color("e5ebef")
const SH := Color("bccad4")
const FC := Color("7d91a4")
const RED := Color(205 / 255.0, 70 / 255.0, 50 / 255.0)

static func _mir(a: float, f: float) -> float:
	return a if f > 0 else -PI - a

## The red ground marks of what is coming.
static func _tell(ci: CanvasItem, o: YetiWarlord) -> void:
	var st := o.st
	if st == "cw":
		YetiArt.wedge(ci, Vector2.ZERO, atan2(o.ay, o.ax), 1.15, 130.0, Color(RED, clampf(0.14 + (0.5 - o.t) * 0.7, 0.0, 1.0)), Color(RED, 0.75), 2.5)
	elif st == "tw":
		ci.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(0, TILT), Vector2.ZERO) * Transform2D(atan2(o.ay, o.ax), Vector2.ZERO))
		ci.draw_rect(Rect2(0, -32, 480, 64), Color(RED, clampf(0.1 + (0.62 - o.t) * 0.5, 0.0, 1.0)))
		ci.draw_rect(Rect2(0, -32, 480, 64), Color(RED, 0.75), false, 2.5)
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	elif st == "lw":
		var at := o.land - o.position
		var ring := PackedVector2Array()
		for i in 41:
			var a := TAU * i / 40.0
			ring.append(at + Vector2(cos(a) * 105.0, sin(a) * 105.0 * TILT))
		ci.draw_colored_polygon(ring.slice(0, 40), Color(RED, clampf(0.1 + (0.62 - o.t) * 0.55, 0.0, 1.0)))
		ci.draw_polyline(ring, Color(RED, 0.8), 2.5)

static func _sword(ci: CanvasItem, base: Transform2D, at: Vector2, a: float) -> void:
	ci.draw_set_transform_matrix(base * Transform2D(a, at))
	ci.draw_line(Vector2(-9, 0), Vector2(54, 0), INK, 7.5)
	ci.draw_line(Vector2(9, 0), Vector2(52, 0), Color("d8dfe4"), 4.2)
	ci.draw_line(Vector2(-8, 0), Vector2(7, 0), Color("5a3d28"), 5.5)
	SkelArt.oval(ci, -10, 0, 3.4, 3.4, Color("6f7780"))
	ci.draw_line(Vector2(8, -8), Vector2(8, 8), INK, 3.2)
	ci.draw_set_transform_matrix(base)

static func _hammer(ci: CanvasItem, base: Transform2D, at: Vector2, a: float, off := 0.0) -> void:
	ci.draw_set_transform_matrix(base * Transform2D(a, at) * Transform2D(0.0, Vector2(-off, 0)))
	ci.draw_line(Vector2(-15, 0), Vector2(32, 0), INK, 7.5)
	ci.draw_line(Vector2(-15, 0), Vector2(32, 0), Color("8a6a44"), 4.2)
	SkelArt.oval(ci, -15, 0, 3, 3, Color("5a3d28"))
	SkelArt.poly(ci, [[26, -12], [52, -12], [52, 12], [26, 12]], Color("6f7780"))
	ci.draw_rect(Rect2(28, -10, 6, 20), Color("a2abb3"))
	ci.draw_set_transform_matrix(base)

static func _paw(ci: CanvasItem, base: Transform2D, at: Vector2, a: float) -> void:
	ci.draw_set_transform_matrix(base * Transform2D(a, at))
	var w := 1.3
	var p := SkelArt.ell_pts(0, 0, 5 * w, 4.4 * w, 16)
	ci.draw_colored_polygon(p, Color("56657a"))
	p.append(p[0])
	ci.draw_polyline(p, INK, 1.4 * w)
	for k in [-2.0, 0.0, 2.0]:
		ci.draw_line(Vector2(3 * w, k * w * 0.8), Vector2(5.2 * w, k * w * 0.8), Color(20 / 255.0, 24 / 255.0, 30 / 255.0, 0.55), w)
	ci.draw_set_transform_matrix(base)

## Two-part furry arm: shoulder, elbow, paw. e = 0 cocked, 1 fully stretched. Returns the paw.
static func _arm(ci: CanvasItem, f: float, s: Vector2, a: float, e: float, C: Color, back: bool) -> Vector2:
	var aa := lerpf(a, _mir(PI / 2, f), 0.08 if back else 0.3)
	var rr := lerpf(13.0, 26.5, clampf(e, 0.0, 1.0))
	var h := s + Vector2(cos(aa) * rr, sin(aa) * rr + 4)
	var v := h - s
	var d := maxf(v.length(), 1.0)
	var hk := sqrt(maxf(0.0, 196.0 - (d / 2) * (d / 2)))
	var n := Vector2(-v.y, v.x) / d
	if n.y < -0.3 or (absf(n.y) <= 0.3 and n.x * f > 0):
		n = -n
	var el := (s + h) / 2.0 + n * hk
	ci.draw_line(s, el, INK, 13.0)
	ci.draw_line(el, h, INK, 12.0)
	ci.draw_line(s, el, C, 9.5)
	ci.draw_line(el, h, C, 8.5)
	var u := n if n != Vector2.ZERO else Vector2(0, 1)
	var side := Vector2(-u.y, u.x) * 3.5
	SkelArt.poly(ci, [[el.x + u.x * 3 + side.x, el.y + u.y * 3 + side.y], [el.x + u.x * 9, el.y + u.y * 9], [el.x + u.x * 3 - side.x, el.y + u.y * 3 - side.y]], C)
	var crease := Color(130 / 255.0, 150 / 255.0, 170 / 255.0, 0.6)
	for m in [(s + el) / 2.0, (el + h) / 2.0]:
		ci.draw_line(m + Vector2(-2, 0), m + Vector2(1, 3), crease, 1.1)
	return h

static func draw(ci: CanvasItem, o: YetiWarlord) -> void:
	if o.hp <= 0:
		var al := clampf(o.dead - 50.0, 0.0, 1.0)
		if al <= 0.0:
			return
		ci.modulate.a = al
		ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1.7, 1.7))
		SkelArt.poly(ci, [[-22, -2], [-15, -12], [0, -15], [15, -11], [23, -3], [8, 2], [-10, 2]], W0)
		SkelArt.oval(ci, -17, -8, 7, 6, W0)
		ci.draw_line(Vector2(10, 5), Vector2(44, 0), INK, 6.5)
		ci.draw_line(Vector2(10, 5), Vector2(44, 0), Color("cfd6dc"), 3.6)
		return
	ci.modulate.a = 1.0
	_tell(ci, o)
	var f := o.fs
	var st := o.st
	var z := o.z
	var tt := Time.get_ticks_msec() / 1000.0
	var sr := 36.0 * (1.0 - minf(0.5, z / 600.0))
	ci.draw_colored_polygon(SkelArt.ell_pts(0, 0, sr, sr * 0.38), Color(INK, 0.22))
	var cr := 0.0
	if st == "lw":
		cr = clampf((0.62 - o.t) / 0.4, 0.0, 1.0)
	elif st == "lr":
		cr = maxf(0.0, o.t / 0.8) * 0.7
	var base := Transform2D(Vector2(1.7 * (1.0 + 0.05 * cr), 0), Vector2(0, 1.7 * (1.0 - 0.1 * cr)), Vector2(0, -z))
	var C := Color.WHITE if o.fl > 0.0 else W0
	var wl := sin(o.walk) * 4.0
	var roar := st == "shout" or st == "fall"
	var rage := o.hp < o.max_hp * 0.5
	var last := 4 if rage else 3
	# weapon angles
	var sa := _mir(-1.0, f)
	var ha := _mir(-2.25, f)
	var holding := true
	var D := 0.2 if rage else 0.25
	var se := 0.5
	var he := 0.45
	if st == "cw":
		sa = _mir(-1.3, f)
		ha = _mir(-1.85, f)
		se = 0.05
		he = 0.05
	elif st == "cm":
		var p := clampf(1.0 - o.t / D, 0.0, 1.0)
		var e := p * p
		var sw := lerpf(_mir(-1.6, f), _mir(0.6, f), e)
		var ex := lerpf(0.05, 1.0, sin(minf(1.0, p * 1.15) * PI / 2))
		sa = _mir(-1.3, f)
		ha = _mir(-1.85, f)
		se = 0.15
		he = 0.15
		if o.k == last:
			sa = sw
			ha = sw
			se = ex
			he = ex
		elif o.k % 2 == 0:
			sa = sw
			se = ex
		else:
			ha = sw
			he = ex
	elif st == "tw":
		ha = _mir(-1.85, f)
		he = 0.0
	elif st == "tout" or st == "tback":
		ha = _mir(-0.1, f)
		holding = false
		he = 1.0 if st == "tout" else 0.7
	elif st == "lw" or st == "lf":
		sa = _mir(-1.3, f)
		ha = _mir(-1.85, f)
		se = 0.1
		he = 0.1
	elif st == "lr":
		sa = _mir(0.9, f)
		ha = _mir(0.9, f)
		se = 1.0
		he = 1.0
	elif roar:
		var j := sin(tt * 30.0) * 0.05
		sa = _mir(-1.3 + j, f)
		ha = _mir(-1.85 - j, f)
		se = 0.3
		he = 0.3
	var mv := o.mvb
	var iw := (1.0 - mv) * (1.0 if st in ["idle", "chase", "walk"] else 0.4)
	var bth := sin(tt * 1.8)
	var hl := sin(tt * 1.8 - 0.8) * iw
	ci.draw_set_transform_matrix(base)
	for s in [-1.0, 1.0]:
		var lf := maxf(0.0, cos(o.walk) * s) * 3.5 * mv
		SkelArt.oval(ci, s * 8 + wl * s * 0.6, -7 - lf, 7.5, 9, C)
		SkelArt.oval(ci, s * 8 + wl * s * 0.6, -1 - lf, 7.5, 3.8, FC)
	base = base * Transform2D(0.0, Vector2(0, -absf(sin(o.walk)) * 2.5 * mv + bth * 0.9 * iw))
	ci.draw_set_transform_matrix(base)
	var aw := sin(o.walk) * 0.12 * mv
	var ib := bth * 0.05 * iw
	var hh := _arm(ci, f, Vector2(-f * 17, -46), ha, 0.6 + 0.4 * (he - aw + ib), C, true)
	if holding:
		_hammer(ci, base, hh, ha)
	_paw(ci, base, hh, ha)
	# body
	ci.draw_set_transform_matrix(base * Transform2D(Vector2(1.0 + 0.03 * bth * iw, 0), Vector2(0, 1.0 + 0.04 * bth * iw), Vector2(0, -12)) * Transform2D(0.0, Vector2(0, 12)))
	SkelArt.poly(ci, YetiArt.tuft(0, -34, 19, 23, 20, 1.1), C)
	ci.draw_colored_polygon(SkelArt.ell_pts(f * 3, -30, 10, 13), SH)
	ci.draw_set_transform_matrix(base)
	ci.draw_line(Vector2(-14, -54), Vector2(13, -25), Color("5a3d28"), 4.5)
	ci.draw_rect(Rect2(-17, -27, 34, 5), Color("5a3d28"))
	ci.draw_rect(Rect2(-3.5, -27.5, 7, 6), Color("c9a24a"))
	for q in [[-8, -42], [7, -20], [-5, -17], [11, -40], [-12, -30]]:
		ci.draw_line(Vector2(q[0], q[1]), Vector2(q[0] + 3, q[1] + 5), Color(130 / 255.0, 150 / 255.0, 170 / 255.0, 0.65), 1.3)
	# head
	ci.draw_set_transform_matrix(base * Transform2D(sin(tt * 1.1) * 0.04 * iw, Vector2(f * 0.8 * mv, hl)))
	SkelArt.poly(ci, YetiArt.tuft(f * 2, -61, 12.5, 11.5, 14, 1.13), C)
	SkelArt.oval(ci, f * 5, -58.5, 8, 6.8, FC)
	ci.draw_circle(Vector2(f * 5 - 2.8, -61), 1.7, Color("d2503a"))
	ci.draw_circle(Vector2(f * 5 + 2.8, -61), 1.7, Color("d2503a"))
	ci.draw_line(Vector2(f * 5 - 6.5, -65.5), Vector2(f * 5 - 1, -62.5), INK, 2.2)
	ci.draw_line(Vector2(f * 5 + 6.5, -65.5), Vector2(f * 5 + 1, -62.5), INK, 2.2)
	ci.draw_line(Vector2(f * 5 + 5, -68), Vector2(f * 5 + 1.5, -58), Color("a33a3a"), 1.4)
	if roar or st in ["cw", "lw", "tw"]:
		ci.draw_colored_polygon(SkelArt.ell_pts(f * 6, -55, 3.6, 4.4 if roar else 3.4, 12), Color("2e3a48"))
	else:
		ci.draw_line(Vector2(f * 5 - 3, -55), Vector2(f * 5 + 3, -55), INK, 1.6)
	SkelArt.poly(ci, [[f * 5 - 4.5, -53.5], [f * 5 - 2.6, -48.5], [f * 5 - 1, -53.5]], Color("f6ecc8"))
	SkelArt.poly(ci, [[f * 5 + 1, -53.5], [f * 5 + 2.8, -48.5], [f * 5 + 4.5, -53.5]], Color("f6ecc8"))
	ci.draw_set_transform_matrix(base)
	# front arm and sword
	var sh := _arm(ci, f, Vector2(f * 15, -45), sa, se + aw + ib, C, false)
	_sword(ci, base, sh, sa)
	_paw(ci, base, sh, sa)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	if st == "tout" or st == "tback":   # the thrown hammer
		var at := Vector2(o.ax * o.length, o.ay * o.length * TILT)
		ci.draw_colored_polygon(SkelArt.ell_pts(at.x, at.y, 20, 7), Color(INK, 0.25))
		_hammer(ci, Transform2D.IDENTITY, at + Vector2(0, -26), tt * 16.0, 9.0)
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
