class_name MitziArt
extends RefCounted
## The look of the big orange cat (web drawCat, drawCatBones).

const INK := Color("2e2418")

static func _stroke(ci: CanvasItem, pts: PackedVector2Array, col: Color, outer: float, inner: float) -> void:
	ci.draw_polyline(pts, INK, outer)
	ci.draw_polyline(pts, col, inner)

static func draw(ci: CanvasItem, c: Mitzi) -> void:
	if c.mode == "dead" and not c.handled:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var lick := c.mode == "lick"
	var home := c.mode == "home"
	var fight := c.mode == "fight"
	var f := 1.0 if lick else c.fs
	var O := Color.WHITE if c.fl > 0.0 else Color("d98c4a")
	var D := Color("b8692f")
	var BL := Color("f0c28e")
	if c.mode == "dead":
		ci.draw_set_transform(Vector2.ZERO, 0.15)
		SkelArt.poly(ci, [[-26, -4], [-20, -16], [10, -18], [26, -8], [22, 0], [-18, 2]], Color("d98c4a", 0.9))
		ci.draw_set_transform(Vector2.ZERO)
		return
	ci.draw_colored_polygon(SkelArt.ell_pts(0, 0, 24, 9), Color(INK, 0.22))
	var wl := sin(c.walk) * 3.0
	var wd := c.st == "wind" and fight
	var sw := c.st == "swing" and fight
	_stroke(ci, ReaperArt.quad(Vector2(-f * 24, -18), Vector2(-f * 44, -30 + sin(t * 3.0) * 4.0), Vector2(-f * 38, -52), 10), O, 8.0, 5.0)
	for s in [-1.0, 1.0]:
		for fr in [false, true]:
			var x: float = (f * 14.0 if fr else -f * 12.0) + s * 4.0 + (wl if fr else -wl) * 0.6
			SkelArt.oval(ci, x, -4, 5, 5, O)
	ReaperArt.shape(ci, SkelArt.ell_pts(0, -20, 28, 19, 28), O, INK, 2.6)
	ci.draw_colored_polygon(SkelArt.ell_pts(f * 6, -13, 14, 9), BL)
	for x in [-14.0, -5.0, 4.0]:
		ci.draw_polyline(ReaperArt.quad(Vector2(-f * x, -36), Vector2(-f * (x + 3), -28), Vector2(-f * x, -22), 6), D, 3.0)
	var hx := f * (24.0 if lick else 22.0)
	var hy := -18.0 + sin(t * 5.0) * 2.0 if lick else (-26.0 if home else -34.0)
	if wd or sw:
		var p := 1.0 - c.t / 0.2 if sw else 0.0
		var paw := Vector2(f * (26.0 + p * 10.0), -46.0 if wd else -46.0 + p * 36.0)
		_stroke(ci, PackedVector2Array([Vector2(f * 16, -26), paw]), O, 9.0, 6.0)
		if sw:
			for k in [-4.0, 0.0, 4.0]:
				ci.draw_line(paw + Vector2(k, -8), paw + Vector2(k + f * 6, 8), Color.WHITE, 2.0)
	for s in [-1.0, 1.0]:
		SkelArt.poly(ci, [[hx + s * 5, hy - 8], [hx + s * 11, hy - 20], [hx + s * 12, hy - 6]], O)
	ReaperArt.shape(ci, SkelArt.ell_pts(hx, hy, 13, 13, 24), O, INK, 2.6)
	ci.draw_line(Vector2(hx - 4, hy - 12), Vector2(hx - 3, hy - 6), D, 2.4)
	ci.draw_line(Vector2(hx + 4, hy - 12), Vector2(hx + 3, hy - 6), D, 2.4)
	if lick or home:
		for s in [-1.0, 1.0]:
			ci.draw_polyline(ReaperArt.quad(Vector2(hx + s * 7, hy - 1), Vector2(hx + s * 4.5, hy + 1.5), Vector2(hx + s * 2, hy - 1), 6), INK, 1.6)
		if lick and sin(t * 5.0) > 0.0:
			ci.draw_colored_polygon(SkelArt.ell_pts(hx + f * 2, hy + 9, 3, 4, 12), Color("e07a8a"))
		if home:
			ci.draw_string(MenuStyle.FONT_TEXT, Vector2(hx + f * 14 - 10, hy - 22 - fmod(t * 10.0, 10.0)), "z", HORIZONTAL_ALIGNMENT_CENTER, 20, 13, Color(INK, 0.6))
	else:
		for s in [-1.0, 1.0]:
			var eye := SkelArt.ell_pts(hx + s * 5, hy - 1, 3.4, 2.6, 12)
			ReaperArt.shape(ci, eye, Color("f6d35c"), INK, 1.0)
			ci.draw_rect(Rect2(hx + s * 5 - 0.8, hy - 3, 1.6, 4), INK)
			ci.draw_line(Vector2(hx + s * 9, hy - 6), Vector2(hx + s * 2, hy - 3.5), INK, 1.8)
		ci.draw_colored_polygon(SkelArt.ell_pts(hx, hy + 6, 3, 2.4, 10), INK)
	for s in [-1.0, 1.0]:
		for k in [-2.0, 2.0]:
			ci.draw_line(Vector2(hx + s * 6, hy + 3 + k * 0.5), Vector2(hx + s * 16, hy + 2 + k * 1.5), Color(INK, 0.6), 1.0)
	if (fight or c.mode == "follow") and c.hp < c.max_hp:
		ci.draw_rect(Rect2(-20, -66, 40, 9), INK)
		ci.draw_rect(Rect2(-18, -64, 36, 5), Color("6b3a3a"))
		ci.draw_rect(Rect2(-18, -64, 36.0 * c.hp / c.max_hp, 5), Color("cf4b3a"))

## What is left of something she ate.
static func bones(ci: CanvasItem) -> void:
	var B := Color("ece4cf")
	for q in [[-26, 0, 22, -2], [-16, -6, -12, 6], [-6, -7, -2, 7], [4, -7, 8, 6], [14, -6, 16, 5]]:
		_stroke(ci, PackedVector2Array([Vector2(q[0], q[1]), Vector2(q[2], q[3])]), B, 5.5, 3.0)
	SkelArt.oval(ci, 30, -4, 9, 7, B)
	ci.draw_circle(Vector2(28, -5), 1.6, INK)
	ci.draw_circle(Vector2(33, -5), 1.6, INK)
	for q in [[-30, 3], [-20, 7], [12, 8], [20, -8]]:
		ci.draw_colored_polygon(SkelArt.ell_pts(q[0], q[1], 5, 2.5, 10), Color("f4f7f9"))
