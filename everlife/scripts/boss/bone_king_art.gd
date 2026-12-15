class_name BoneKingArt
extends RefCounted
## Look of the Bone King (web drawB, drawHammer, drawThrone, drawTeleB).

const INK := Color("2e2418")
const TILT := 0.78
const BONE := Color("e4dcc2")
const GOLD := Color("d9a441")
const RED := Color(205 / 255.0, 70 / 255.0, 50 / 255.0)

static func _oval(c: Object, x: float, y: float, rx: float, ry: float, col: Color) -> void:
	SkelArt.oval(c, x, y, rx, ry, col)

static func _line(c: Object, pts: Array, col: Color) -> void:
	var p := PackedVector2Array(pts)
	c.draw_polyline(p, INK, 5.0)
	c.draw_polyline(p, col, 2.4)

static func _shadow(c: Object, rx: float, scale := 1.0) -> void:
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(scale, scale * 0.38))
	c.draw_circle(Vector2.ZERO, rx, Color(INK, 0.22))
	c.draw_set_transform(Vector2.ZERO, 0, Vector2(scale, scale))

static func body(b: BoneKing) -> void:
	var big := Vector2(2.2, 2.2)
	if b.hp <= 0:
		b._batch.draw_set_transform(Vector2.ZERO, 0, big)
		SkelArt.poly(b._batch, [[-14, -4], [-5, -9], [8, -6], [15, -2], [5, 2], [-10, 2]], BONE)
		_oval(b._batch, -3, -11, 7, 7, BONE)
		if not b.is_minion():
			SkelArt.poly(b._batch, [[-8, -17], [-6, -23], [-2, -19], [1, -25], [4, -19], [8, -23], [9, -17]], GOLD)
		b._batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		return
	_shadow(b._batch, 34.0)
	_shadow(b._batch, 0.0, 2.2)
	var mv := b.walking
	var iw := 1.0 - mv
	var t := b.anim_t()
	var bob := -absf(sin(b.walk)) * 2.0 * mv + sin(t * 2.0) * 0.8 * iw
	var hb := sin(t * 2.0 - 0.8) * 0.7 * iw
	var C := Color.WHITE if b.fl > 0.0 else BONE
	var f := b.fs
	var sl := b.sit * 9.0
	for s in [-1.0, 1.0]:
		if b.sit <= 0.4:
			SkelArt.bone_leg(b._batch, s * 3.0, b.walk, s, f, C, mv)
		else:   # sitting on the throne
			_line(b._batch, [Vector2(s * 3, -14 + sl), Vector2(s * 3 + f * 9, -6 + sl * 0.4), Vector2(s * 3 + f * 9, 0)], C)
	var base := Transform2D(0.0, big, 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(0, sl + (bob * 0.5 if b.sit > 0.4 else bob))) * Transform2D(f * 0.05 * mv, Vector2.ZERO)
	b._batch.draw_set_transform_matrix(base)
	SkelArt.j_limb(b._batch, -f * 6.0, -32.0, -f * 10.0 - sin(b.walk) * 4.0 * mv, -20.0 + sin(t * 2.0) * 0.6 * iw, C, f, 1.0, 2.0 + sin(b.walk) * 0.8 * mv)
	SkelArt.poly(b._batch, [[-8, -35], [8, -35], [6, -16], [-6, -16]], C)
	for y in [-31, -27, -23]:
		b._batch.draw_line(Vector2(-7, y), Vector2(7, y), INK, 1.5)
	SkelArt.poly(b._batch, [[-14, -36], [-9, -42], [-5, -34]], Color("8a8f94"))
	SkelArt.poly(b._batch, [[14, -36], [9, -42], [5, -34]], Color("8a8f94"))
	b._batch.draw_set_transform_matrix(base * Transform2D(0.0, Vector2(f * 0.5 * mv, hb)) * Transform2D(sin(t * 1.1) * 0.04 * iw, Vector2.ZERO))
	_oval(b._batch, 0, -47, 10, 10, C)
	SkelArt.poly(b._batch, [[-6, -41], [6, -41], [4, -36], [-4, -36]], C)
	if not b.is_minion():
		SkelArt.poly(b._batch, [[-9, -55], [-7, -64], [-3, -58], [0, -67], [3, -58], [7, -64], [9, -55]], GOLD)
	var eyes := Color("e0452f") if b.st != "idle" and b.on else (INK if b.on else Color("5a4a3a"))
	if b.is_minion():
		eyes = Color("e7c4ff") if b.st != "idle" and b.on else Color("a874ff")
	b._batch.draw_circle(Vector2(-4, -47), 2.8, eyes)
	b._batch.draw_circle(Vector2(4, -47), 2.8, eyes)
	b._batch.draw_set_transform_matrix(base)
	_line(b._batch, [Vector2(f * 7, -32), Vector2(f * 14 + sin(t * 2.0) * 0.8 * iw, -24 + sin(t * 2.0 - 0.5) * 0.8 * iw)], C)
	b._batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

static func throne(c: Object) -> void:
	c.draw_set_transform(Vector2(0, 8), 0, Vector2(1.9, 0.72))
	c.draw_circle(Vector2.ZERO, 20.0, Color(INK, 0.22))
	c.draw_set_transform(Vector2(0, 8), 0, Vector2(1.9, 1.9))
	SkelArt.poly(c, [[-15, -2], [15, -2], [13, -14], [-13, -14]], Color("8b8778"))
	SkelArt.poly(c, [[-12, -14], [12, -14], [10, -44], [6, -48], [0, -46], [-6, -48], [-10, -44]], Color("9a9586"))
	c.draw_line(Vector2(-8, -24), Vector2(-3, -30), Color(INK, 0.45), 1.3)
	c.draw_line(Vector2(5, -36), Vector2(8, -30), Color(INK, 0.45), 1.3)
	_oval(c, 0, -40, 3.4, 3.4, BONE)
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

## The hammer head (at this node) and the chain back to the King's hand.
static func hammer(c: Object, b: BoneKing, at_pos: Vector2) -> void:
	var o := -at_pos   # world -> local
	var head := o + b.hammer + Vector2(0, -b.hammer_z - 10.0)
	var fly := b.st == "out" or b.st == "back"
	if b.hammer_z > 5.0 or fly:
		c.draw_set_transform(o + b.hammer, 0, Vector2(1, 0.38))
		c.draw_circle(Vector2.ZERO, 16.0, Color(INK, 0.22))
		c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if b.hp > 0:
		var hand := o + b.global_position + Vector2(b.fs * 31.0, -53.0 + b.sit * 20.0)
		var sag := 5.0 if b.hammer_z > 5.0 else 16.0
		for i in range(1, 10):
			var k := i / 10.0
			var p := hand.lerp(head, k) + Vector2(0, sin(k * PI) * sag)
			_oval(c, p.x, p.y, 4.0, 2.6, Color("6d7378"))
	c.draw_set_transform(head, Time.get_ticks_msec() / 60.0 if fly else 0.0, Vector2.ONE)
	SkelArt.poly(c, [[-17, -12], [17, -12], [17, 12], [-17, 12]], Color("7b8085"))
	c.draw_line(Vector2(-6, -12), Vector2(-6, 12), INK, 2.0)
	c.draw_line(Vector2(6, -12), Vector2(6, 12), INK, 2.0)
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

## Red ground marks before each attack.
static func warning(c: Object, b: BoneKing, at_pos: Vector2) -> void:
	if not b.on or b.hp <= 0:
		return
	var o := -at_pos
	var at := o + b.global_position
	var dir := Vector2(b.ax, b.ay * TILT)
	var a := atan2(b.ay, b.ax)
	match b.st:
		"sweep":
			c.draw_set_transform(at, 0, Vector2(1, TILT))
			var pts := PackedVector2Array([Vector2.ZERO])
			for i in 17:
				var an := a - 1.5 + 3.0 * i / 16.0
				pts.append(Vector2(cos(an), sin(an)) * 135.0)
			c.draw_colored_polygon(pts, Color(RED, clampf(0.12 + (0.62 - b.t) * 0.7, 0.0, 1.0)))
			pts.append(Vector2.ZERO)
			for i in pts.size() - 1:
				c.draw_dashed_line(pts[i], pts[i + 1], Color(RED, 0.8), 3.0, 10.0)
		"slam":
			c.draw_set_transform(o + Vector2(b.sx, b.sy), 0, Vector2(1, TILT))
			c.draw_circle(Vector2.ZERO, 44.0, Color(RED, 0.2))
			c.draw_circle(Vector2.ZERO, maxf(0.1, 44.0 * (1.0 - b.t / 0.68)), Color(RED, 0.5))
			c.draw_arc(Vector2.ZERO, 44.0, 0, TAU, 32, Color(RED, 0.85), 3.0)
		"throw":
			c.draw_line(at, at + dir * 450.0, Color(RED, clampf(0.2 + (0.6 - b.t) * 0.7, 0.0, 1.0)), 18.0)
		"chw":
			c.draw_line(at, at + dir * 210.0, Color(RED, clampf(0.22 + (0.5 - b.t) * 0.9, 0.0, 1.0)), 44.0)
		"chg":
			for off in [-30.0, -60.0]:
				var s: Vector2 = at + Vector2(0, off) - dir * 40.0
				c.draw_line(s, s - dir * 60.0, Color(243 / 255.0, 232 / 255.0, 198 / 255.0, 0.55), 4.0)
	c.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
