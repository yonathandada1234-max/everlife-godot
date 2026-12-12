class_name AthronosArt
extends RefCounted
## The Reaper's look (web drawRK, rkWing, rkTrident, rkGrip): one great black wing, a long thin cloak open
## over the ribs, a long skull, and a burning trident with a scythe blade.

const TILT := 0.78
const IK := Color("120d16")
const BONE := Color("e6dec6")

static func _P(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q in a:
		p.append(Vector2(q[0], q[1]))
	return p

## A smooth outline: start point, then [control, end] pairs.
static func _curve(start: Vector2, pairs: Array, n := 6) -> PackedVector2Array:
	var p := PackedVector2Array([start])
	var at := start
	for q in pairs:
		p.append_array(ReaperArt.quad(at, q[0], q[1], n).slice(1))
		at = q[1]
	return p

static func _stroke(ci: CanvasItem, pts: PackedVector2Array, w: float, col: Color, al: float) -> void:
	ci.draw_polyline(pts, Color(col, col.a * al), w)

static func _fill(ci: CanvasItem, pts: PackedVector2Array, fill: Color, al: float, w := 0.0, line := IK) -> void:
	ReaperArt.shape(ci, pts, Color(fill, fill.a * al), Color(line, line.a * al), w)

static func draw(ci: CanvasItem, o: Athronos) -> void:
	if o.st == "gone":
		return
	var t := Time.get_ticks_msec() / 1000.0
	var f: float = o.fs
	var sit := o.st == "sit"
	var rise := o.st == "rise"
	var al := 1.0
	var sink := 0.0
	if o.st == "die":
		var k := 1.0 - maxf(0.0, o.st_t) / 2.2
		al = 1.0 - k
		sink = k * 36.0
	var hov := 0.0 if sit else ((1.0 - o.st_t / 1.4) * 16.0 if rise else 24.0 + sin(t * 1.7) * 5.0)
	var fy := -o.z - hov + sink          # feet, measured from the ground spot
	var fl := o.fl > 0.0
	var sq := 0.8 if sit else (0.8 + 0.2 * minf(1.0, 1.0 - o.st_t / 1.4) if rise else 1.0)
	var bc := Color.WHITE if fl else BONE
	# the shadow lies on the ledge while he is still over the ruin
	var r := Athronos.ruin()
	var size: Dictionary = ReaperLayout.data()["ruin"]
	var on_ruin: bool = absf(o.global_position.x - r.x) < size["w"] / 2.0 and o.global_position.y > r.y - size["d"] - 4.0 and o.global_position.y < r.y + 4.0
	var sy: float = -size["ht"] if on_ruin else 0.0
	ci.draw_colored_polygon(SkelArt.ell_pts(0, sy, 40.0 - minf(20.0, hov * 0.3), 12), Color(7 / 255.0, 4 / 255.0, 11 / 255.0, 0.55 * al))
	ci.draw_colored_polygon(SkelArt.ell_pts(0, sy, 58, 16), Color(122 / 255.0, 60 / 255.0, 1.0, (0.16 + sin(t * 3.0) * 0.05) * al))
	var body := Transform2D(0.0, Vector2(f, sq), 0.0, Vector2(0, fy))
	ci.draw_set_transform_matrix(body)
	_wing(ci, body, t, al)
	var flames := [[-28, -4, 42], [-34, -50, 48], [-32, -100, 44], [-28, -150, 40], [-16, -200, 34], [22, -206, 34], [32, -152, 40], [36, -100, 44], [36, -50, 48], [30, -4, 42]]
	var cloak_fire := ReaperArt.Flames.new()
	for i in flames.size():
		cloak_fire.add(flames[i][0], flames[i][1], flames[i][2], 11, t, i * 1.37, 0.85 * al)
	cloak_fire.draw(ci)
	# bony feet dangling under the hem
	var bone := func(a: Vector2, b: Vector2, c: Vector2, w: float):
		var p := ReaperArt.quad(a, c, b)
		_stroke(ci, p, w + 2.6, IK, al)
		_stroke(ci, p, w, bc, al)
	bone.call(Vector2(-8, 0), Vector2(-12 + sin(t * 1.7) * 2, 30), Vector2(-9, 16), 3.2)
	bone.call(Vector2(8, 0), Vector2(6 + sin(t * 1.7 + 1) * 2, 28), Vector2(8, 14), 3.2)
	bone.call(Vector2(-12 + sin(t * 1.7) * 2, 30), Vector2(-20, 33), Vector2(-16, 32), 2.6)
	bone.call(Vector2(6 + sin(t * 1.7 + 1) * 2, 28), Vector2(-2, 31), Vector2(2, 30), 2.6)
	# long, narrow, close-fitting black cloak
	var wv := func(k: float) -> float: return sin(t * 3.2 + k * 1.9) * 3.5
	var cloak := _curve(Vector2(-24, -160), [[Vector2(-30, -128), Vector2(-19, -96)], [Vector2(-25, -52), Vector2(-27, -8)]])
	cloak.append_array(_P([[-24, 14 + wv.call(0.0)], [-18, -2], [-13, 22 + wv.call(1.0)], [-6, 0], [0, 26 + wv.call(2.0)], [6, 0], [12, 20 + wv.call(3.0)], [18, -2], [24, 14 + wv.call(4.0)], [28, -8]]))
	cloak.append_array(_curve(Vector2(28, -8), [[Vector2(27, -52), Vector2(21, -96)], [Vector2(32, -128), Vector2(26, -160)], [Vector2(1, -170), Vector2(-24, -160)]]).slice(1, -1))
	_fill(ci, cloak, Color("0f0b14"), al, 3.8)
	for x in [-15.0, -7.0, 9.0, 17.0]:
		_stroke(ci, ReaperArt.quad(Vector2(x * 0.7, -140), Vector2(x * 1.1, -60), Vector2(x + wv.call(x) * 0.5, 16)), 2.0, Color8(4, 2, 6, 204), al)
	_stroke(ci, ReaperArt.quad(Vector2(-21, -154), Vector2(-28, -90), Vector2(-24, -12)), 2.0, Color8(130, 96, 176, 89), al)
	for q in [[-14, -40, 2.5, 6], [16, -70, 2.5, 5], [-4, -22, 2, 4]]:
		ci.draw_colored_polygon(SkelArt.ell_pts(q[0], q[1], q[2], q[3], 10), Color(170 / 255.0, 100 / 255.0, 1.0, 0.45 * al))
	# the narrow opening at the chest: ribs and spine
	var chest := _curve(Vector2(-11, -160), [[Vector2(-14, -124), Vector2(-4, -94)]])
	chest.append_array(_curve(Vector2(8, -94), [[Vector2(18, -124), Vector2(15, -160)]]))
	_fill(ci, chest, Color("08050c"), al, 2.4)
	var pulse := 0.55 + sin(t * 4.0) * 0.15
	for ring in [[20.0, 0.16], [12.0, 0.3], [6.0, 0.45]]:
		ci.draw_circle(Vector2(2, -124), ring[0], Color(160 / 255.0, 80 / 255.0, 1.0, ring[1] * pulse * al))
	bone.call(Vector2(2, -160), Vector2(2, -96), Vector2(1, -128), 3.0)
	for i in 5:
		var y := -152.0 + i * 11.0
		var wd := 11.0 - i
		bone.call(Vector2(2, y), Vector2(-wd, y + 6), Vector2(-wd * 0.7, y - 2), 1.9)
		bone.call(Vector2(2, y), Vector2(wd + 3, y + 6), Vector2(wd * 0.7 + 3, y - 2), 1.9)
	# tight hood and long skull
	var hood := _curve(Vector2(-22, -158), [[Vector2(-28, -200), Vector2(-6, -226)], [Vector2(10, -232), Vector2(22, -216)], [Vector2(32, -192), Vector2(26, -158)], [Vector2(2, -150), Vector2(-22, -158)]])
	hood.remove_at(hood.size() - 1)
	_fill(ci, hood, Color("0d0911"), al, 3.2)
	ci.draw_colored_polygon(SkelArt.ell_pts(6, -188, 15, 22), Color(Color("050307"), al))
	_fill(ci, SkelArt.ell_pts(7, -192, 11.5, 15), bc, al, 2.2)
	_fill(ci, _P([[0, -180], [14, -180], [12.5, -169], [1.5, -169]]), bc, al, 2.2)
	var x := 3.5
	while x < 12.0:
		_stroke(ci, _P([[x, -180], [x, -172]]), 1.1, IK, al)
		x += 2.6
	var hole := Color(Color("07050a"), al)
	ci.draw_colored_polygon(SkelArt.ell_pts(2.5, -195, 3.8, 5, 10), hole)
	ci.draw_colored_polygon(SkelArt.ell_pts(12, -195, 3.8, 5, 10), hole)
	ci.draw_colored_polygon(_P([[7.3, -189], [5.8, -184.5], [8.8, -184.5]]), hole)
	_stroke(ci, _P([[9, -206], [5.5, -200], [8, -197]]), 1.2, IK, al)
	var eg := 1.0 if o.st == "roar" or o.st == "aim" else 0.75 + sin(t * 3.0) * 0.15
	for ex in [2.5, 12.0]:
		ci.draw_circle(Vector2(ex, -194), 5.0, Color(160 / 255.0, 80 / 255.0, 1.0, 0.35 * al * eg))
		ci.draw_colored_polygon(SkelArt.ell_pts(ex, -194, 1.8, 2.2, 8), Color(Color("e2c4ff"), al * eg))
	var chin := [[-20, 8], [2, 14], [22, 8]]
	var chin_fire := ReaperArt.Flames.new()
	for i in 3:
		chin_fire.add(chin[i][0], chin[i][1], 26, 8, t, i * 2.3 + 5, 0.8 * al)
	chin_fire.draw(ci)
	# trident and long skeletal arms (unflipped, so the trident can point anywhere)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
	var G := _grip(o, fy, f, t, sq)
	var dir := Vector2.from_angle(G[2])
	var near_hand := Vector2(G[0], G[1])
	var far_hand := near_hand + dir * 34.0
	_arm(ci, Vector2(-f * 18.0, fy - 158.0 * sq), far_hand, true, f, t, al, bc)
	var head := _trident(ci, near_hand, G[2], t, al, fl)
	_arm(ci, Vector2(f * 22.0, fy - 156.0 * sq), near_hand, false, f, t, al, bc)
	o.tip = o.global_position + head
	if o.orb != Vector2.INF:
		var at: Vector2 = o.orb - o.global_position
		var rad := 10.0 + sin(t * 12.0) * 1.5 + (6.0 * minf(1.0, 1.0 - o.st_t / 0.48) if o.st == "tw" else 0.0)
		ci.draw_circle(at, rad * 2.6, Color(110 / 255.0, 30 / 255.0, 1.0, 0.22))
		ci.draw_circle(at, rad * 1.6, Color(170 / 255.0, 90 / 255.0, 1.0, 0.6))
		ci.draw_circle(at, rad * 0.8, Color(240 / 255.0, 220 / 255.0, 1.0, 0.95))
		ReaperArt.flames(ci, at.x, at.y + 4.0, rad * 2.2, rad * 0.7, t, 3.0, 0.9)
	_speech(ci, o, fy, f, sq, al)
	if o.st == "grab" and is_instance_valid(o.prey):   # the thread that drags the ghost in
		var k := 1.0 - o.st_t / 0.45
		var b: Vector2 = o.prey.global_position - o.global_position
		var line := ReaperArt.quad(head, Vector2((head.x + b.x) / 2.0, minf(head.y, b.y - 60.0) - 40.0), b + Vector2(0, -50), 24)
		var col := Color(176 / 255.0, 124 / 255.0, 1.0, clampf(0.4 + k * 0.5, 0.0, 1.0))
		ci.draw_polyline(line, Color(col, col.a * 0.3), 9.0 + k * 3.0)
		var i := int(t * 30.0) % 3
		while i + 1 < line.size():
			ci.draw_line(line[i], line[i + 1], col, 3.0 + k * 3.0)
			i += 2

static func _wing(ci: CanvasItem, body: Transform2D, t: float, al: float) -> void:
	var fa := sin(t * 1.5) * 0.1
	ci.draw_set_transform_matrix(body * Transform2D(0.0, Vector2(-6, -150)) * Transform2D(-0.05 - fa, Vector2.ZERO))
	# leading edge from the shoulder blade up to the wrist and out to the tip
	var E := func(s: float) -> Vector2:
		var a := s / 0.45 if s < 0.45 else 1.0
		var b := 0.0 if s < 0.45 else (s - 0.45) / 0.55
		return Vector2(-a * 58.0 - b * 120.0, -a * 96.0 + b * 58.0)
	for i in range(11, -1, -1):   # feathers hang from the leading edge, the longest at the tip
		if i == 4 or i == 8:
			continue
		var s := 0.12 + i / 11.0 * 0.88
		var e: Vector2 = E.call(s)
		var l := 46.0 + s * 92.0 + sin(i * 2.7) * 8.0
		var ang := 1.95 + s * 0.55 + sin(t * 2.0 + i) * 0.03
		var w := 9.0 + s * 5.0
		var u := Vector2.from_angle(ang)
		var tip := e + u * l
		var n := Vector2(-sin(ang), cos(ang)) * w
		var feather := ReaperArt.quad(e + n * 0.6, e + u * l * 0.55 + n, tip)
		feather.append_array(_P([[tip.x - n.x * 0.3 - u.x * 6.0, tip.y - n.y * 0.3 - u.y * 6.0], [tip.x - n.x * 0.5, tip.y - n.y * 0.5]]))
		feather.append_array(ReaperArt.quad(tip - n * 0.5, e + u * l * 0.5 - n, e - n * 0.6).slice(1))
		_fill(ci, feather, Color("0e0a13") if i % 2 else Color("151019"), al, 2.2)
		_stroke(ci, PackedVector2Array([e, tip - u * 6.0]), 1.1, Color8(150, 100, 220, 71), al)
	for i in 7:   # small covert feathers along the top
		var s := 0.08 + i * 0.13
		var e: Vector2 = E.call(s)
		var ang := 2.1 + s * 0.4
		var at := e + Vector2.from_angle(ang) * 16.0
		_fill(ci, Transform2D(ang, at) * SkelArt.ell_pts(0, 0, 20, 8, 12), Color("120d17"), al, 1.8)
	var spine := PackedVector2Array([Vector2.ZERO, E.call(0.45), E.call(1.0)])
	_stroke(ci, spine, 11.0, IK, al)
	_stroke(ci, spine, 6.0, Color("1d1625"), al)
	_fill(ci, SkelArt.ell_pts(spine[1].x, spine[1].y, 4.5, 4.5, 10), Color("d9d0b8"), al, 2.0)
	var p: Vector2 = spine[2]
	_fill(ci, PackedVector2Array([p, p + Vector2(-16, 4), p + Vector2(-2, 7)]), Color("d9d0b8"), al, 2.0)
	ci.draw_set_transform_matrix(body)

## Web rkGrip: where the near hand holds the trident, and which way it points: [x, y, angle].
static func _grip(o: Athronos, fy: float, f: float, t: float, sq: float) -> Array:
	var sp := 0.8 if o.hp < o.max_hp * 0.5 else 1.0
	var aim := atan2(o.ay * TILT, o.ax)
	var cx := 0.0
	var cy := fy - 102.0 * sq
	match o.st:
		"sit": return [f * 36.0, fy - 74.0 * sq, -PI / 2.0 - f * 0.22]
		"rise": return [f * 36.0, fy - 90.0 * sq, -PI / 2.0 - f * 0.1]
		"roar": return [f * 28.0, fy - 168.0, -PI / 2.0 + f * 0.06]
		"sw":
			var k := 1.0 - maxf(0.0, o.st_t) / (0.6 * sp)
			var a := aim - f * (1.4 + 0.6 * minf(1.0, k * 1.6))
			return [cx + cos(a) * 24.0, cy - 14.0 * k + sin(a) * 14.0, a]
		"ss":
			var k := minf(1.0, 1.0 - o.st_t / 0.24)
			var a := aim - f * 1.5 + f * 3.0 * k
			return [cx + cos(a) * 30.0, cy + sin(a) * 18.0, a]
		"up", "hov", "dive": return [f * 14.0, fy - 186.0, PI / 2.0 + f * 0.12]
		"stuck": return [f * 12.0, fy - 74.0, PI / 2.0 + f * 0.08]
		"aim":
			var tr := sin(t * 60.0) * 1.2 if o.st_t < 0.26 * sp else 0.0
			return [cx - cos(aim) * 22.0 + tr, cy - sin(aim) * 22.0, aim]
		"thr", "rec":
			if o.lance > 0.0:
				var k := maxf(-20.0, o.lance - 175.0)
				return [cx + cos(aim) * k, cy + sin(aim) * k, aim]
		"grab":
			var at := Vector2(0, 0)
			if is_instance_valid(o.prey):
				at = o.prey.global_position - o.global_position
			return [cx + f * 20.0, cy - 10.0, atan2(at.y - 55.0 - cy, at.x)]
		"soak", "tw":
			var k := minf(1.0, 1.0 - o.st_t / (0.48 * sp)) if o.st == "tw" else 0.0
			return [f * (24.0 - k * 28.0), fy - 176.0 - k * 20.0, -PI / 2.0 - f * (0.15 + k * 0.5)]
	return [f * 36.0, fy - 96.0 * sq, -PI / 2.0 + f * 0.36 + sin(t * 1.3) * 0.05]

static func _arm(ci: CanvasItem, s: Vector2, h: Vector2, back: bool, f: float, t: float, al: float, bc: Color) -> void:
	var m := (s + h) / 2.0 + Vector2(f * (-8.0 if back else 10.0), 14)
	var cloth := Color("0b080e") if back else Color("141019")
	_stroke(ci, PackedVector2Array([s, m]), 13.0, IK, al)
	_stroke(ci, PackedVector2Array([s, m]), 8.5, cloth, al)
	_fill(ci, _P([[m.x - 6, m.y - 3], [m.x - 4, m.y + 10 + sin(t * 4.0) * 2.0], [m.x, m.y + 3], [m.x + 3, m.y + 11 + sin(t * 4.0 + 1.0) * 2.0], [m.x + 6, m.y - 2]]), cloth, al, 1.8)
	_stroke(ci, PackedVector2Array([m, h]), 6.5, IK, al)
	_stroke(ci, PackedVector2Array([m, h]), 3.2, bc, al)
	_fill(ci, SkelArt.ell_pts(m.x, m.y, 3.4, 3.4, 10), bc, al, 1.8)
	for k in [-1.0, 0.0, 1.0]:
		_stroke(ci, PackedVector2Array([h, h + Vector2(k * 4.0, 7)]), 1.6, IK, al)
	_fill(ci, SkelArt.ell_pts(h.x, h.y, 5, 5, 10), bc, al, 1.8)

## Web rkTrident. Returns where its head is (for the bombs).
static func _trident(ci: CanvasItem, at: Vector2, a: float, t: float, al: float, fl: bool) -> Vector2:
	var u := Vector2.from_angle(a)
	var side := Vector2(-u.y, u.x)
	var L := func(k: float, j: float) -> Vector2: return at + u * k + side * j
	var line := func(p0: Vector2, p1: Vector2, w: float, c: Color): _stroke(ci, PackedVector2Array([p0, p1]), w, c, al)
	line.call(L.call(-82, 0), L.call(118, 0), 10.0, IK)
	line.call(L.call(-82, 0), L.call(118, 0), 5.5, Color("3b2d46"))
	line.call(L.call(-40, 0), L.call(-28, 0), 7.0, Color("7c6a8c"))
	line.call(L.call(70, 0), L.call(86, 0), 7.0, Color("7c6a8c"))
	_fill(ci, PackedVector2Array([L.call(-82, -6), L.call(-104, 0), L.call(-82, 6)]), Color("8f7fa6"), al, 2.4)
	var M := Color.WHITE if fl else Color("c9bee0")
	# reaper blade curving back from the head
	var blade := ReaperArt.quad(L.call(112, 6), L.call(150, 64), L.call(118, 58))
	blade.append_array(ReaperArt.quad(L.call(118, 58), L.call(64, 78), L.call(40, 66)).slice(1))
	blade.append_array(ReaperArt.quad(L.call(40, 66), L.call(92, 52), L.call(104, 14)).slice(1))
	_fill(ci, blade, M, al, 2.8)
	_stroke(ci, ReaperArt.quad(L.call(116, 22), L.call(132, 56), L.call(70, 68)), 1.4, Color8(90, 60, 140, 153), al)
	for pts in [[[112, -26], [122, -24], [122, 24], [112, 26]], [[120, -6], [184, 0], [120, 6]],
			[[118, -26], [160, -30], [150, -22], [122, -16]], [[118, 26], [160, 30], [150, 22], [122, 16]]]:
		var shape := PackedVector2Array()
		for q in pts:
			shape.append(L.call(q[0], q[1]))
		_fill(ci, shape, M, al, 2.6)
	var glow: Vector2 = L.call(120, 0)
	ci.draw_circle(glow, 34.0, Color(140 / 255.0, 60 / 255.0, 1.0, 0.16 * al))
	ci.draw_circle(glow, 18.0, Color(190 / 255.0, 120 / 255.0, 1.0, 0.25 * al))
	var FP := [[184, 0], [170, -1], [156, -28], [148, -24], [156, 28], [146, 24], [132, 0], [140, 48], [126, 60], [104, 68], [80, 72], [58, 70], [118, 40]]
	var blade_fire := ReaperArt.Flames.new()
	for i in FP.size():
		var q: Vector2 = L.call(FP[i][0], FP[i][1])
		blade_fire.add(q.x, q.y, 20 + (i % 3) * 6, 6 + (i % 2) * 2, t, i * 1.7 + at.x * 0.01, 0.95 * al)
	blade_fire.draw(ci)
	return L.call(150, 0)

static func _speech(ci: CanvasItem, o: Athronos, fy: float, f: float, sq: float, al: float) -> void:
	var T := o.speak
	if T < 0.0 or T >= (4.0 if o.twice() else 8.0):
		return
	var two := not o.twice() and T >= 2.85
	var lines: Array = ["They promised me I would be", "the first to enjoy your soul."] if two else (["This time, I won't let you escape."] if o.twice() else ["I have been waiting for you."])
	var fade := minf(T - 2.85, 8.0 - T) if two else minf(T, (4.0 if o.twice() else 2.85) - T)
	var a := clampf(fade * 4.0, 0.0, 1.0) * al
	var font: Font = MenuStyle.FONT_TEXT
	var bw := 0.0
	for l in lines:
		bw = maxf(bw, font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 22.0)
	var bh := 8.0 + lines.size() * 19.0
	var bx := f * (bw / 2.0 + 34.0)
	var by := fy - 125.0 * sq
	var box := StyleBoxFlat.new()
	box.bg_color = Color(12 / 255.0, 8 / 255.0, 20 / 255.0, 0.85 * a)
	box.border_color = Color(176 / 255.0, 124 / 255.0, 1.0, 0.85 * a)
	box.set_border_width_all(2)
	box.set_corner_radius_all(9)
	ci.draw_style_box(box, Rect2(bx - bw / 2.0, by - bh / 2.0, bw, bh))
	var x1 := bx - f * (bw / 2.0 - 30.0)
	var x2 := bx - f * (bw / 2.0 - 16.0)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(maxf(x1, x2), by + bh / 2.0 - 2), Vector2(bx - f * (bw / 2.0 - 6.0), by + bh / 2.0 + 11), Vector2(minf(x1, x2), by + bh / 2.0 - 2)]), box.bg_color)
	for i in lines.size():
		var y: float = by + 0.5 + (i - (lines.size() - 1) / 2.0) * 19.0
		ci.draw_string(font, Vector2(bx - bw / 2.0, y + (font.get_ascent(15) - font.get_descent(15)) / 2.0), lines[i],
				HORIZONTAL_ALIGNMENT_CENTER, bw, 15, Color(Color("efe4ff"), a))
