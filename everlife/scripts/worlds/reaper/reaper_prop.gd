class_name ReaperProp
extends Node2D
## One thing standing in Reaper's Gate: a ruined hut, a dead tree, a black fire, the gate you wake by, or
## the great ruin the Reaper sits on (web drawRHut, drawRTree, drawBFire, drawRGate, drawRKRuin).

const INK := Color("2e2418")
const STONE_INK := Color("141016")
const RUIN_INK := Color("120d16")

var kind := "hut"
var info: Dictionary = {}     # the layout entry
var _s := 0
var _segs: Array = []         # the branches of a dead tree
var _th := 0.0
var _lean := 0.0
var _wait := 0.0

func _q() -> float:
	_s = (_s * 16807) % 2147483647
	return _s / 2147483647.0

func _ready() -> void:
	if kind == "tree":
		scale = Vector2.ONE * float(info["sz"])
		_grow()

func _process(dt: float) -> void:
	if kind == "hut" or not ViewUtil.near_view(self, global_position, 420.0):
		return
	if kind == "tree":
		rotation = sin(Time.get_ticks_msec() / 1900.0 + info["sd"]) * 0.006
		return
	_wait -= dt
	if _wait <= 0.0:
		_wait = 0.05 if kind == "fire" else 0.1
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	call("_" + kind)

func _ell(x: float, y: float, rx: float, ry: float, col: Color) -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(x, y, rx, ry), col)

func _P(a: Array) -> PackedVector2Array:
	var p := PackedVector2Array()
	for q in a:
		p.append(Vector2(q[0], q[1]))
	return p

func _hut() -> void:
	_s = int(info["sd"])
	var w: float = info["w"]
	var d: float = info["d"]
	var ht: float = info["ht"]
	var tp: Array = info["tp"]
	var bk: Array = info["bk"]
	var n := tp.size() - 1
	var X := func(i: int) -> float: return -w / 2.0 + i * w / n
	var IK := STONE_INK
	_ell(6, 2, w * 0.62, 16, Color(0, 0, 0, 0.35))
	# back wall (inner face) and its broken top
	var bt := -d
	var back := PackedVector2Array([Vector2(-w / 2.0, bt)])
	for i in n + 1:
		back.append(Vector2(X.call(i), bt - ht * 0.9 * bk[i]))
	back.append(Vector2(w / 2.0, bt))
	ReaperArt.shape(_batch, back, Color("423e49"), IK, 2.6)
	ReaperArt.bricks(_batch, back, -w / 2.0, w / 2.0, bt, 8, 13.0, 26.0, 13.0, Color8(15, 12, 18, 115), 1.3)
	_batch.draw_rect(Rect2(-w / 2.0, bt, w, d), Color("1b191f"))
	for i in 9:
		var ax := (_q() - 0.5) * w * 0.8
		var ay := bt + 8.0 + _q() * (d - 14.0)
		var rx := 5.0 + _q() * 6.0
		var ry := 3.0 + _q() * 3.0
		ReaperArt.oval(_batch, Vector2(ax, ay), rx, ry, _q(), Color("3a3740") if i % 2 == 0 else Color("46424d"), IK, 1.2)
	# side walls seen from above
	for sg in [-1.0, 1.0]:
		var i0 := 0 if sg < 0 else n
		var fh: float = ht * tp[i0]
		var bh: float = ht * 0.9 * bk[i0]
		ReaperArt.shape(_batch, _P([[sg * w / 2.0 - 7, -fh], [sg * w / 2.0 - 7, bt - bh], [sg * w / 2.0 + 7, bt - bh], [sg * w / 2.0 + 7, -fh]]), Color("5d5966"), IK, 2.4)
	if info["beam"]:   # a fallen roof beam
		var bx := (_q() - 0.5) * w * 0.4
		var T := Transform2D((_q() - 0.5) * 0.9, Vector2(bx, bt + d * 0.45))
		ReaperArt.shape(_batch, T * _P([[-w * 0.42, -5], [w * 0.42, -5], [w * 0.42, 5], [-w * 0.42, 5]]), Color("3a2c24"), IK, 2.2)
		_batch.draw_line(T * Vector2(-w * 0.38, -1), T * Vector2(w * 0.3, 1), Color8(20, 14, 10, 128), 1.0)
	# front wall with a jagged top and a dark doorway
	var top := func(i: int) -> float: return -ht * tp[i]
	var front := PackedVector2Array([Vector2(-w / 2.0, 0)])
	for i in n + 1:
		front.append(Vector2(X.call(i), top.call(i)))
		if i < n:
			front.append(Vector2(X.call(i) + w / n * 0.5, (top.call(i) + top.call(i + 1)) / 2.0 + (_q() - 0.3) * 10.0))
	front.append(Vector2(w / 2.0, 0))
	ReaperArt.shape(_batch, front, Color("57535e"), IK, 0.0)
	for r in 9:
		var y := -r * 12.0
		ReaperArt.clipped(_batch, front, _P([[-w / 2.0, y], [w / 2.0, y]]), Color8(15, 12, 18, 128), 1.4)
		var x := -w / 2.0 + (r % 2) * 12.0 + _q() * 4.0
		while x < w / 2.0:
			ReaperArt.clipped(_batch, front, _P([[x, y], [x, y - 12.0]]), Color8(15, 12, 18, 128), 1.4)
			x += 24.0
	for part in Geometry2D.intersect_polygons(front, _P([[-w / 2.0, -ht], [-w * 0.15, -ht], [-w * 0.15, 0], [-w / 2.0, 0]])):
		_batch.draw_colored_polygon(part, Color(1, 1, 1, 0.05))
	for part in Geometry2D.intersect_polygons(front, _P([[w * 0.2, -ht], [w * 0.5, -ht], [w * 0.5, 0], [w * 0.2, 0]])):
		_batch.draw_colored_polygon(part, Color(0, 0, 0, 0.18))
	var dx: float = info["door"] * w
	var dw := 22.0
	var dh := minf(40.0, ht * 0.55)
	var door := PackedVector2Array([Vector2(dx - dw / 2.0, 0)])
	door.append_array(ReaperArt.quad(Vector2(dx - dw / 2.0, -dh + 10), Vector2(dx, -dh - 6), Vector2(dx + dw / 2.0, -dh + 10)))
	door.append(Vector2(dx + dw / 2.0, 0))
	ReaperArt.shape(_batch, door, Color("0b090c"), IK, 2.2)
	var edge := PackedVector2Array([Vector2(-w / 2.0, 0)])
	var light := PackedVector2Array()
	for i in n + 1:
		edge.append(Vector2(X.call(i), top.call(i)))
		light.append(Vector2(X.call(i), top.call(i) + 2.0))
	edge.append(Vector2(w / 2.0, 0))
	_batch.draw_polyline(edge, IK, 3.0)
	_batch.draw_polyline(light, Color8(150, 145, 160, 89), 1.4)
	for i in 5:
		var px := (_q() - 0.5) * (w + 30.0)
		var r := 4.0 + _q() * 7.0
		var py := 3.0 + _q() * 6.0
		ReaperArt.oval(_batch, Vector2(px, py), r, r * 0.6, _q(), Color("4d4955") if i % 2 == 0 else Color("5d5966"), IK, 1.3)

func _grow() -> void:
	_s = int(info["sd"])
	_th = 100.0 + _q() * 40.0
	_lean = (_q() - 0.5) * 0.3
	_branch(0, -_th * 0.95, -1.57 + _lean, _th * 0.28, 6.0, 3)
	_branch(0, -_th * 0.7, -1.57 + _lean - 0.9, _th * 0.3, 5.0, 2)
	_branch(0, -_th * 0.55, -1.57 + _lean + 0.95, _th * 0.26, 4.5, 2)

func _branch(x0: float, y0: float, a: float, l: float, w: float, dp: int) -> void:
	var x1 := x0 + cos(a) * l
	var y1 := y0 + sin(a) * l
	var mx := (x0 + x1) / 2.0 + (_q() - 0.5) * l * 0.35
	var my := (y0 + y1) / 2.0 + (_q() - 0.5) * l * 0.2
	_segs.append([ReaperArt.quad(Vector2(x0, y0), Vector2(mx, my), Vector2(x1, y1), 5), w, Vector2(x1, y1)])
	if dp <= 0 or l < 9.0:
		return
	var k := 2 if dp > 2 else 1 + (1 if _q() < 0.6 else 0)
	for i in k:
		var na := a + (_q() - 0.5) * 1.4 + (0.45 if i else -0.45)
		var nl := l * (0.58 + _q() * 0.2)
		_branch(x1, y1, na, nl, w * 0.62, dp - 1)
	if _q() < 0.3:
		var cx := x1 + (_q() - 0.5) * 8.0
		var tx := x1 + (_q() - 0.5) * 14.0
		var tip := Vector2(tx, y1 - 10.0 - _q() * 6.0)
		_segs.append([ReaperArt.quad(Vector2(x1, y1), Vector2(cx, y1 - 6.0), tip, 4), 1.2, tip])

func _tree() -> void:
	var IK := Color("100c10")
	var TC := Color("2a2226")
	_ell(6, 2, 26, 8, Color(0, 0, 0, 0.4))
	for pass_col in [[3.0, IK], [0.0, TC]]:
		for sg in _segs:
			_batch.draw_polyline(sg[0], pass_col[1], sg[1] + pass_col[0])
	var trunk := PackedVector2Array()
	trunk.append_array(ReaperArt.quad(Vector2(-9, 0), Vector2(-7, -_th * 0.5), Vector2(-3 + _lean * _th * 0.4, -_th)))
	trunk.append_array(ReaperArt.quad(Vector2(3 + _lean * _th * 0.4, -_th), Vector2(7, -_th * 0.5), Vector2(9, 0)))
	ReaperArt.shape(_batch, trunk, TC, IK, 2.6)
	_batch.draw_polyline(ReaperArt.quad(Vector2(-6, -4), Vector2(-5, -_th * 0.5), Vector2(-2 + _lean * _th * 0.4, -_th * 0.9)), Color8(120, 108, 130, 115), 1.6)
	for i in 4:
		var y := -12.0 - _q() * _th * 0.7
		_batch.draw_polyline(ReaperArt.quad(Vector2(-3, y), Vector2(1, y - 6), Vector2(0, y - 14)), Color8(10, 8, 10, 153), 1.2)
	for sg in [-1.0, 1.0]:
		var root := ReaperArt.quad(Vector2(sg * 6, -4), Vector2(sg * 14, 0), Vector2(sg * 20, 4))
		_batch.draw_polyline(root, IK, 6.0)
		_batch.draw_polyline(root, TC, 3.4)
	_ell(1, -_th * 0.42, 2.6, 4.4, Color(0, 0, 0, 0.4))
	for i in 4:
		var sg: Array = _segs[int(_q() * _segs.size()) % _segs.size()]
		var at: Vector2 = sg[2] + Vector2(0, 2)
		ReaperArt.oval(_batch, at, 2.4, 1.5, _q() * 3.0, Color("5a2e22") if i % 2 == 0 else Color("4a3a24"), IK, 0.0)

func _fire() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var ph: float = info["ph"]
	_ell(0, -2, 60, 26, Color8(120, 70, 210, 40))
	_ell(0, -2, 34, 15, Color8(120, 70, 210, 40))
	for i in 7:
		var a := i / 7.0 * 6.283
		SkelArt.oval(_batch, cos(a) * 22.0, sin(a) * 22.0 * 0.5 + 2.0, 7, 4.6, [Color("3a3740"), Color("46424d"), Color("2f2d34")][i % 3])
	for a in [0.5, -0.4, 1.6]:
		var T := Transform2D(a, Vector2.ZERO)
		ReaperArt.shape(_batch, T * _P([[-16, -3.5], [16, -3.5], [16, 3.5], [-16, 3.5]]), Color("1c1412"), INK, 2.0)
		_batch.draw_line(T * Vector2(-6, 0), T * Vector2(4, 0), Color8(150, 100, 230, 128), 2.0)
	for q in [[-11, 6, 26, 0.0], [10, 6, 30, 1.7], [-4, 8, 40, 3.1], [5, 7, 46, 4.4], [0, 5, 34, 5.6]]:
		_tongue(t, ph, q[0], q[1], q[2], q[3], Color("07050a"), Color8(170, 120, 255, 242), 2.0)
	for q in [[-3, 4, 22, 2.2], [4, 3.5, 26, 0.9]]:
		_tongue(t, ph, q[0], q[1], q[2], q[3], Color("2b1646"), Color8(120, 80, 200, 178), 1.2)
	for k in 3:
		var p := fmod(t * 0.45 + k / 3.0 + ph, 1.0)
		_batch.draw_circle(Vector2(sin(t + k * 2) * 6.0 + p * 8.0, -50.0 - p * 60.0), 6.0 + p * 12.0, Color(10 / 255.0, 8 / 255.0, 14 / 255.0, 0.3 * (1.0 - p)))

func _tongue(t: float, f_ph: float, bx: float, w: float, h: float, ph: float, fill: Color, edge: Color, lw: float) -> void:
	var fl := sin(t * 8.0 + ph + f_ph) * 3.0
	var tip := Vector2(bx + sin(t * 5.3 + ph) * 4.0, -h - fl)
	var pts := ReaperArt.cubic(Vector2(bx - w, -1), Vector2(bx - w * 1.1, -h * 0.35), Vector2(tip.x - w * 0.9 + sin(t * 7.0 + ph) * 2.0, -h * 0.62), tip, 7)
	var down := ReaperArt.cubic(tip, Vector2(tip.x + w * 0.5, -h * 0.6), Vector2(bx + w * 1.2, -h * 0.4), Vector2(bx + w, -1), 7)
	pts.append_array(down.slice(1))
	ReaperArt.shape(_batch, pts, fill, edge, lw)

func _gate() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_ell(0, 4, 170, 30, Color(0, 0, 0, 0.4))
	_ell(0, -20, 110, 60, Color(110 / 255.0, 70 / 255.0, 180 / 255.0, 0.07 + sin(t * 1.3) * 0.02))
	_ell(0, -20, 60, 34, Color(110 / 255.0, 70 / 255.0, 180 / 255.0, 0.07))
	for sg in [-1.0, 1.0]:
		var px: float = sg * 105.0
		SkelArt.poly(_batch, [[px - 26, 4], [px - 24, -232], [px + 24, -232], [px + 26, 4]], Color("36333c"))
		for r in 12:
			var y := -r * 20.0
			_batch.draw_line(Vector2(px - 24, y), Vector2(px + 24, y), Color8(12, 10, 14, 128), 1.5)
			var x := px + (-6.0 if r % 2 else 8.0)
			_batch.draw_line(Vector2(x, y), Vector2(x, y - 20), Color8(12, 10, 14, 128), 1.5)
		_batch.draw_rect(Rect2(px - 24, -232, 14, 236), Color(1, 1, 1, 0.05))
		SkelArt.poly(_batch, [[px - 32, 6], [px - 32, -10], [px + 32, -10], [px + 32, 6]], Color("2d2a32"))
		SkelArt.poly(_batch, [[px - 31, -232], [px - 31, -248], [px + 31, -248], [px + 31, -232]], Color("2d2a32"))
		var glow := Color(Color("b07cff"), 0.55 + sin(t * 1.7 + sg) * 0.25)
		for k in 4:
			var y := -60.0 - k * 38.0
			_batch.draw_polyline(_P([[px - 6, y], [px, y - 10], [px + 6, y]]), glow, 2.0)
			_batch.draw_line(Vector2(px, y - 10), Vector2(px, y - 20), glow, 2.0)
	# the broken arch: the left half still stands, the right half has fallen
	var arch := ReaperArt.quad(Vector2(-136, -246), Vector2(-120, -330), Vector2(-10, -338))
	arch.append_array(_P([[8, -322], [-2, -306]]))
	arch.append_array(ReaperArt.quad(Vector2(-2, -306), Vector2(-92, -302), Vector2(-76, -246)).slice(1))
	ReaperArt.shape(_batch, arch, Color("36333c"), INK, 3.0)
	ReaperArt.shape(_batch, _P([[136, -246], [122, -286], [104, -280], [92, -298], [76, -262], [76, -246]]), Color("36333c"), INK, 3.0)
	SkelArt.oval(_batch, -30, -318, 13, 11, Color("cfc6ad"))
	for sx in [-34.5, -25.5]:
		_batch.draw_circle(Vector2(sx, -319), 3.4, INK)
		_batch.draw_circle(Vector2(sx, -319), 1.4, Color(Color("b07cff"), 0.5 + sin(t * 2.0) * 0.3))
	var chain := PackedVector2Array()
	for k in 7:
		var y := -240.0 + k * 11.0
		var x := -90.0 + sin(t * 0.9 + k * 0.6) * 2.0
		chain.append_array(_P([[x, y], [x + 2, y + 9]]))
	_batch.draw_multiline(chain, INK, 3.0)
	_batch.draw_multiline(chain, Color("5d5966"), 1.6)
	for q in [[70, 18, 10], [92, 30, 7], [50, 28, 6], [130, 14, 8]]:
		SkelArt.oval(_batch, q[0], q[1], q[2], q[2] * 0.65, Color("3d3a43"))

func _ruin() -> void:
	_s = 4747
	var w: float = info["w"]
	var d: float = info["d"]
	var ht: float = info["ht"]
	var IK := RUIN_INK
	var t := Time.get_ticks_msec() / 1000.0
	_ell(8, 4, w * 0.64, 22, Color(0, 0, 0, 0.4))
	var rt := -ht
	var rb := -ht - d
	var roof := _P([[-w / 2, rt], [w / 2, rt], [w / 2, rb + 40], [w / 2 - 26, rb + 22], [w / 2 - 40, rb + 30], [w / 2 - 62, rb], [-w / 2, rb]])
	ReaperArt.shape(_batch, roof, Color("4a4654"), IK, 3.0)
	for r in 5:
		var y := rb + r * 28.0
		ReaperArt.clipped(_batch, roof, _P([[-w / 2, y], [w / 2, y]]), Color8(15, 12, 18, 128), 1.4)
		var x := -w / 2.0 + (r % 2) * 30.0
		while x < w / 2.0:
			ReaperArt.clipped(_batch, roof, _P([[x, y], [x, y + 28]]), Color8(15, 12, 18, 128), 1.4)
			x += 60.0
	for i in 10:
		var ax := -w / 2.0 + _q() * w
		var ay := rb + _q() * d
		var rx := 8.0 + _q() * 14.0
		var ry := 5.0 + _q() * 7.0
		for part in Geometry2D.intersect_polygons(roof, Transform2D(_q(), Vector2(ax, ay)) * SkelArt.ell_pts(0, 0, rx, ry, 12)):
			_batch.draw_colored_polygon(part, Color8(70, 66, 80, 204) if i % 2 == 0 else Color8(38, 35, 44, 204))
	ReaperArt.shape(_batch, _P([[-w / 2 + 30, rb + 18], [-w / 2 + 70, rb + 12], [-w / 2 + 64, rb + 40], [-w / 2 + 34, rb + 44]]), Color("1b1820"), IK, 2.0)
	# front wall with a jagged broken top edge
	var front := PackedVector2Array([Vector2(-w / 2.0, 0), Vector2(-w / 2.0, rt)])
	for i in 13:
		var x := -w / 2.0 + i * w / 12.0
		front.append(Vector2(x, rt + (7.0 if i % 3 == 1 else (-4.0 if i % 4 == 2 else 2.0)) * (1.0 if _q() < 0.5 else 0.6)))
	front.append(Vector2(w / 2.0, 0))
	ReaperArt.shape(_batch, front, Color("38343f"), IK, 3.2)
	ReaperArt.bricks(_batch, front, -w / 2.0, w / 2.0, 0.0, 9, 15.0, 32.0, 16.0, Color8(12, 10, 15, 140), 1.5)
	for i in 7:
		var px := -w / 2.0 + _q() * (w - 30.0)
		var py := -ht + _q() * (ht - 20.0)
		_batch.draw_rect(Rect2(px, py, 28, 14), Color8(20, 17, 24, 191))
	for i in 5:
		var at := Vector2(-w / 2.0 + _q() * w, rt + 4.0)
		var crack := PackedVector2Array([at])
		for k in 5:
			at.x += (_q() - 0.5) * 20.0
			at.y += 8.0 + _q() * 12.0
			crack.append(at)
		ReaperArt.clipped(_batch, front, crack, Color8(10, 8, 12, 204), 1.8)
	# sealed doorway
	var door := PackedVector2Array([Vector2(-34, 0)])
	door.append_array(ReaperArt.quad(Vector2(-34, -62), Vector2(0, -96), Vector2(34, -62)))
	door.append(Vector2(34, 0))
	ReaperArt.shape(_batch, door, Color("0c0a0f"), IK, 3.0)
	for i in 9:
		var px := -28.0 + _q() * 56.0
		var py := -4.0 - _q() * 30.0
		var r := 6.0 + _q() * 7.0
		var rock := PackedVector2Array()
		for j in 6:
			var a := j / 6.0 * 6.283
			var rk := r * (0.7 + _q() * 0.35)
			rock.append(Vector2(px + cos(a) * rk, py + sin(a) * rk * 0.75))
		ReaperArt.shape(_batch, rock, [Color("4b4752"), Color("3e3a45"), Color("56525e")][i % 3], IK, 1.6)
	for sg in [-1.0, 1.0]:   # broken corner pillars
		var px: float = sg * (w / 2.0 - 4.0)
		var top := rt - (58.0 if sg < 0 else 30.0)
		ReaperArt.shape(_batch, _P([[px - 15, 0], [px - 15, top + 8], [px - 6, top], [px + 3, top + 10], [px + 15, top + 4], [px + 15, 0]]), Color("55515f"), IK, 3.0)
		var y := -20.0
		while y > top + 10.0:
			_batch.draw_line(Vector2(px - 15, y), Vector2(px + 15, y), Color8(12, 10, 15, 128), 1.4)
			y -= 22.0
	for q in [[-w / 2 + 24, rb + 10], [w / 2 - 90, rb + 8]]:
		var px: float = q[0]
		var py: float = q[1]
		ReaperArt.shape(_batch, _P([[px - 12, py + 16], [px - 12, py - 14], [px - 2, py - 22], [px + 12, py - 12], [px + 12, py + 16]]), Color("55515f"), IK, 2.4)
	var BC := [Color("cfc6ad"), Color("bfb69c"), Color("d8d0b8")]
	for px in [-92.0, -58.0, 64.0, 104.0]:   # skulls on the ledge
		var col: Color = BC[int(_q() * 3)]
		ReaperArt.oval(_batch, Vector2(px, rt + 2), 7, 6.5, 0.0, col, IK, 1.5)
		ReaperArt.shape(_batch, _P([[px - 3.5, rt + 6], [px + 3.5, rt + 6], [px + 3.5, rt + 9.5], [px - 3.5, rt + 9.5]]), col, IK, 1.5)
		_batch.draw_circle(Vector2(px - 2.6, rt + 2), 1.9, IK)
		_batch.draw_circle(Vector2(px + 2.6, rt + 2), 1.9, IK)
	for i in 22:
		var px := (_q() - 0.5) * (w + 80.0)
		var py := 2.0 + _q() * 24.0
		var r := 4.0 + _q() * 9.0
		ReaperArt.oval(_batch, Vector2(px, py), r, r * 0.65, _q(), [Color("4d4955"), Color("57535f"), Color("3e3b45")][i % 3], IK, 1.3)
	# glowing runes on the front wall
	var gl := Color(Color("b07cff"), 0.5 + sin(t * 1.8) * 0.25)
	for rune in [[-104.0, -70.0, 0], [-74.0, -58.0, 1], [78.0, -66.0, 2], [108.0, -52.0, 3]]:
		var lines: Array = []
		match rune[2]:
			0: lines = [_P([[0, -9], [0, 9]]), _P([[-6, -3], [6, 3]])]
			1: lines = [_P([[-6, 8], [0, -8], [6, 8]])]
			2:
				var arc := PackedVector2Array()
				for i in 17:
					arc.append(Vector2.from_angle(5.2 * i / 16.0) * 6.0)
				lines = [arc, _P([[0, -9], [0, 9]])]
			3: lines = [_P([[-6, -8], [6, 0], [-6, 8]])]
		for l in lines:
			var moved: PackedVector2Array = Transform2D(0.0, Vector2(rune[0], rune[1])) * l
			_batch.draw_polyline(moved, Color(gl, gl.a * 0.3), 7.0)
			_batch.draw_polyline(moved, gl, 2.2)
