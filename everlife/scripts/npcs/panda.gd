class_name Panda
extends Node2D
## The panda sitting on the cave (web PDA / drawPanda). Says two lines when you walk within 270 px of the cave.
## Its voice speaks the first line as it starts and the second one 3.9 s later (web pan01 / pan02).
## Node sits at (330, 501) for y-sorting (web key CV.y-19); the body is drawn at PDA = (CV.x+112, CV.y-70).

const TILT := 0.78
const INK := Color("2e2418")
const RB := Color("5e6f4a")
const RB2 := Color("4c5b3c")
const FUR := Color("f3eee2")
const DARK := Color("2e2a26")

var cv := Vector2(330, 520)
var say := 0.0
var cdt := 0.0
var near := false
var _second := true   # web PDA.v2: the second line was already spoken
var world: Node

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (see DrawBatch)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _local_origin() -> Vector2:
	return Vector2(112, -70 - (-19))  # PDA relative to this node (node y = CV.y-19)

func _physics_process(dt: float) -> void:
	cdt -= dt
	if say > 0.0:
		say -= dt
	var p := _player()
	var nr := false
	if p != null:
		var d := Vector2(p.global_position.x - cv.x, (p.global_position.y - cv.y) / TILT).length()
		nr = d < 270.0 and p.is_alive()
	if nr and not near and cdt <= 0.0:
		say = 8.5
		cdt = 25.0
		_second = false
		Snd.cue("panda", 0)
	if say > 0.0 and say <= 4.6 and not _second:
		_second = true
		Snd.cue("panda", 1)
	near = nr
	if ViewUtil.near_view(self, global_position + Vector2(112, -70), 330.0):
		queue_redraw()

func _player() -> Node:
	var n := get_tree().get_nodes_in_group("players")
	return n[0] if n.size() > 0 else null

func _oval(c: Vector2, rx: float, ry: float, col: Color, rot: float = 0.0, outline: float = 2.4) -> void:
	var pts := PackedVector2Array()
	for i in 20:
		var a := TAU * i / 20.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	_batch.draw_colored_polygon(pts, col)
	if outline > 0.0:
		var l := pts.duplicate()
		l.append(pts[0])
		_batch.draw_polyline(l, INK, outline)

func _flap() -> float:
	var t := Time.get_ticks_msec() / 1000.0
	return maxf(0.0, sin(t * 17.0) * 0.6 + sin(t * 7.3) * 0.5)

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * 1.6) * 0.8
	var p := _player()
	var lk := 0.0
	if p != null:
		lk = clampf((p.global_position.x - (cv.x + 112.0)) / 120.0, -1.0, 1.0)
	var o := _local_origin()
	_batch.draw_set_transform(o, 0, Vector2.ONE)
	# legs dangling over the edge
	for l in [[-6.0, sin(t * 1.3) * 2.0], [6.0, sin(t * 1.3 + 2.0) * 2.0]]:
		var a := Vector2(l[0], -4)
		var b := Vector2(l[0] + l[1], 12)
		_batch.draw_line(a, b, INK, 7.0)
		_batch.draw_line(a, b, RB2, 4.4)
		_oval(Vector2(l[0] + l[1], 14), 4.4, 2.6, DARK, 0.0, 0.0)
	_batch.draw_set_transform(o + Vector2(0, br * 0.3), 0, Vector2.ONE)
	SkelArt.poly(_batch, [[-13, 0], [-11, -26], [-6, -31], [6, -31], [11, -26], [13, 0]], RB)
	SkelArt.poly(_batch, [[-14, -3], [14, -3], [14, 2], [-14, 2]], RB2)
	_batch.draw_polyline(PackedVector2Array([Vector2(-6, -31), Vector2(2, -14), Vector2(6, -31)]), RB2, 1.6)
	_batch.draw_circle(Vector2(2, -14), 1.8, Color("c9a24a"))
	for s2 in [-1.0, 1.0]:
		var pts := PackedVector2Array([Vector2(s2 * 10, -26), Vector2(s2 * 12, -12), Vector2(s2 * 6, -4)])
		_batch.draw_polyline(pts, INK, 6.6)
		_batch.draw_polyline(pts, RB, 4.0)
		SkelArt.oval(_batch, s2 * 5.5, -3.5, 3.2, 3.0, DARK)
	var tk := 0.0
	if say > 0.0:
		tk = _flap()
	_batch.draw_set_transform(o + Vector2(0, br * 0.3) + Vector2(lk * 1.5, br * 0.4 + (sin(t * 5.0) * 0.8 if tk > 0.0 else 0.0)), 0, Vector2.ONE)
	SkelArt.oval(_batch, -11, -50, 5.5, 5.5, DARK)
	SkelArt.oval(_batch, 11, -50, 5.5, 5.5, DARK)
	_oval(Vector2(0, -41), 13.5, 12.0, FUR)
	for e in [-1.0, 1.0]:
		_oval(Vector2(e * 5.2 + lk * 1.2, -42), 4.2, 5.6, DARK, e * -0.5, 0.0)
		if fmod(t, 5.0) < 0.12:
			_batch.draw_line(Vector2(e * 5.2 + lk * 1.2 - 1.6, -42.5), Vector2(e * 5.2 + lk * 1.2 + 1.6, -42.5), FUR, 1.3)
		else:
			_batch.draw_circle(Vector2(e * 5.2 + lk * 2.0, -42.5), 1.5, Color.WHITE)
	_oval(Vector2(lk * 1.5, -36.5), 2.6, 1.8, DARK, 0.0, 0.0)
	if tk > 0.0:
		_oval(Vector2(lk * 1.5, -33.3), 2.0, 0.4 + tk * 1.8, Color("5a2a22"), 0.0, 0.0)
	else:
		var q := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			q.append(Vector2(lk * 1.5 - 2.5, -33.5) * (1 - u) * (1 - u) + Vector2(lk * 1.5, -32.3) * 2 * u * (1 - u) + Vector2(lk * 1.5 + 2.5, -33.5) * u * u)
		_batch.draw_polyline(q, INK, 1.2)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if say > 0.0:
		_bubble(o)

func _bubble(o: Vector2) -> void:
	var s1 := say > 4.6
	var a: float = minf(1.0, minf((say - 4.6) * 3.0, (8.5 - say) * 6.0)) if s1 else minf(1.0, minf(say * 3.0, (4.6 - say) * 6.0))
	var tx := "You took your time, human." if s1 else "So... how did it go with Princess Lee?"
	var font := ThemeDB.fallback_font
	var w := font.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18.0
	var by0 := -66.0 + o.y      # PDA.y-66 in panda space (o.y = PDA.y - node.y)
	# keep inside the visible area (web clamps to the camera)
	var inv := get_viewport().get_canvas_transform().affine_inverse()
	var vis_tl: Vector2 = inv * Vector2.ZERO
	var vis_br: Vector2 = inv * get_viewport_rect().size
	var gp := global_position
	var pda_x := gp.x + o.x
	var right := pda_x + 22.0 + w < vis_br.x - 8.0
	var bx_w := pda_x + 22.0 if right else maxf(vis_tl.x + 8.0, pda_x - 22.0 - w)
	var by_w := maxf(gp.y + by0, vis_tl.y + 84.0 / get_viewport().get_canvas_transform().get_scale().y)
	var bx := bx_w - gp.x
	var by := by_w - gp.y
	var tail := absf(by - by0) < 4.0
	var col := Color("f6ecd0")
	col.a = a
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(INK, a)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	_batch.draw_style_box(sb, Rect2(bx, by, w, 26))
	if tail:
		var ex := bx if right else bx + w
		var sd := -1.0 if right else 1.0
		_batch.draw_colored_polygon(PackedVector2Array([Vector2(ex - sd, by + 8), Vector2(ex + sd * 8, by + 16), Vector2(ex - sd, by + 17)]), col)
		_batch.draw_polyline(PackedVector2Array([Vector2(ex - sd, by + 8), Vector2(ex + sd * 8, by + 16), Vector2(ex - sd, by + 17)]), Color(INK, a), 2.0)
	_batch.draw_string(font, Vector2(bx, by + 18.5), tx, HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color(INK, a))
