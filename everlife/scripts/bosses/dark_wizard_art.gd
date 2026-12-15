class_name DarkWizardArt
extends RefCounted
## Look of the Dark Wizard (web drawWZ) and his speech bubble (web wzBubble).

const INK := Color("2e2418")
const HAND := Color("b8c7a0")
const SKULL := Color("d6cfba")

static func _line(c: Object, a: Vector2, b: Vector2, col: Color, outer := 7.0, inner := 4.4) -> void:
	c.draw_line(a, b, INK, outer)
	c.draw_line(a, b, col, inner)

static func body(o: DarkWizard) -> void:
	var t := o.anim_t()
	if o.hp <= 0:
		o._batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 30, 9), Color(INK, 0.25))
		SkelArt.poly(o._batch, [[-26, 0], [-18, -9], [-4, -12], [10, -10], [24, -4], [26, 1], [8, 4], [-14, 4]], Color("3a2a4e"))
		o._batch.draw_line(Vector2(-30, 8), Vector2(18, 12), Color("4a3426"), 3.0)
		SkelArt.oval(o._batch, 22, 12, 5, 4.5, SKULL)
		return
	o.draw_shadow(20.0)
	var f := o.fs
	var flash := o.fl > 0.0
	var laugh := o.st == "laugh"
	var taunt := o.taunt > 0.0
	var look := o.st == "look"
	var cast := o.cast > 0.0 or o.act == "raise"
	var wl := sin(o.walk) * 2.0
	o.update_mv()
	var mv := o.mvb
	var iw := 1.0 - mv
	var br := sin(t * 2.0)
	var tr := sin(t * 35.0) * 0.8 if cast else 0.0
	var hw := sin(t * 4.0) * 1.3
	var at := Vector2.ZERO
	if laugh:
		at = Vector2(sin(t * 30.0) * 1.5, absf(sin(t * 15.0)) * -2.0)
	var base := Transform2D(0.0, Vector2(1.25, 1.25), 0.0, at) \
			* Transform2D(0.0, Vector2(0, br * 0.9 * iw - absf(sin(o.walk)) * 1.5 * mv)) * Transform2D(f * 0.05 * mv, Vector2.ZERO)
	if look:
		base = base * Transform2D(0.0, Vector2(0, 4)) * Transform2D(f * 0.18, Vector2.ZERO)
	var robe := Color.WHITE if flash else Color("3a2a4e")
	var robe2 := Color("f4f4f4") if flash else Color("2a1d39")
	var trim := Color.WHITE if flash else Color("5b3f78")
	o._batch.draw_set_transform_matrix(base)
	# back arm
	var bx := -f * (13.0 if cast or laugh else 11.0) - (0.0 if cast or laugh else sin(o.walk) * 3.0 * mv) + tr
	var by := (-50.0 if cast else (-40.0 if laugh else -18.0 + sin(t * 2.0 + 0.4) * 1.2 * iw)) + tr
	_line(o._batch, Vector2(-f * 7, -32), Vector2(bx, by), robe2)
	if cast:
		SkelArt.oval(o._batch, -f * 13 + tr, -51 + tr, 2.8, 2.8, HAND)
	# robe
	SkelArt.poly(o._batch, [[-15 - hw * 0.6, 0], [-11, -3 + wl * 0.3 + hw], [-7, 0], [-3, -3 - hw * 0.7], [1, 0], [5, -3 - wl * 0.3 + hw * 0.8],
			[9, 0], [13, -3 - hw], [15 + hw * 0.6, 0], [10, -30], [7, -38], [-7, -38], [-10, -30]], robe)
	o._batch.draw_line(Vector2(-1, -36), Vector2(-2, -2), trim, 1.6)
	SkelArt.poly(o._batch, [[-10, -24], [10, -24], [10, -20], [-10, -20]], Color("22172f"))
	SkelArt.oval(o._batch, 0, -22, 3, 3, SKULL)
	o._batch.draw_circle(Vector2(-1, -22.5), 0.7, INK)
	o._batch.draw_circle(Vector2(1, -22.5), 0.7, INK)
	# hood and face
	var head := Transform2D(0.0, Vector2(f * 0.5 * mv + (sin(t * 28.0) * 0.7 if taunt else 0.0),
			sin(t * 2.0 - 0.8) * 0.8 * iw - (absf(sin(t * 14.0)) * 1.2 if taunt else 0.0))) \
			* Transform2D(0.0, Vector2(0, -38)) * Transform2D(sin(t * 1.2) * 0.06 * iw, Vector2.ZERO) * Transform2D(0.0, Vector2(0, 38))
	o._batch.draw_set_transform_matrix(base * head)
	SkelArt.poly(o._batch, [[-9, -37], [-11, -47], [-7, -57], [f * 6, -66], [6, -57], [10, -47], [9, -37]], robe2)
	o._batch.draw_colored_polygon(SkelArt.ell_pts(f * 2, -47, 6.4, 7.2), Color("120a19"))
	var glow := 1.0 if laugh or cast or taunt else 0.75 + sin(t * 3.0) * 0.2
	for x in [-2.6, 2.6]:
		o._batch.draw_circle(Vector2(f * 2 + x, -48.5), 3.2, Color(168 / 255.0, 116 / 255.0, 1.0, 0.35 * glow))
		o._batch.draw_circle(Vector2(f * 2 + x, -48.5), 1.5, Color(Color("c79bff"), glow))
	if laugh or taunt:
		o._batch.draw_colored_polygon(PackedVector2Array([Vector2(f * 2 - 3.6, -44), Vector2(f * 2 + 3.6, -44), Vector2(f * 2, -40.5 + sin(t * 30.0) * 0.8)]), Color("e9e2f2"))
	o._batch.draw_set_transform_matrix(base)
	# front arm and staff
	var hx := f * (13.0 if laugh and not cast else 12.0) + tr
	var hy := (-52.0 if cast else (-34.0 if laugh else -24.0 + sin(t * 2.0 + 0.6) * 1.2 * iw)) + tr
	var sx := hx + f
	var top := hy - 24.0
	_line(o._batch, Vector2(sx, top), Vector2(sx, hy + 22), Color("5a3e2b"), 5.0, 2.6)
	SkelArt.oval(o._batch, sx, top - 3, 4.6, 4.2, SKULL)
	o._batch.draw_circle(Vector2(sx - 1.6, top - 3.4), 1.0, INK)
	o._batch.draw_circle(Vector2(sx + 1.6, top - 3.4), 1.0, INK)
	var pg := minf(1.0, 0.6 + sin(t * 5.0) * 0.2 + (0.4 if cast else 0.0))
	var orb := 3.8 + (1.5 + sin(t * 20.0) if cast else 0.0)
	o._batch.draw_circle(Vector2(sx, top - 11), orb * 2.2, Color(Color("b07cff"), 0.25 * pg))
	o._batch.draw_circle(Vector2(sx, top - 11), orb, Color(Color("b07cff"), pg))
	o._batch.draw_circle(Vector2(sx, top - 11), 1.5, Color(1, 1, 1, pg))
	_line(o._batch, Vector2(f * 7, -32), Vector2(hx, hy), robe)
	SkelArt.oval(o._batch, hx, hy, 2.8, 2.8, HAND)
	o._batch.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if look and randf() < 0.3:
		o.cave.purple(o.global_position + Vector2(f * 30, 0), 1, 6.0)

class Bubble extends Node2D:
	func _ready() -> void:
		z_index = 2500   # over the dark
		z_as_relative = false

	func _process(_dt: float) -> void:
		queue_redraw()

	func _draw() -> void:
		var o := get_parent() as DarkWizard
		if o.say <= 0.0 or o.hp <= 0:
			return
		var a := minf(1.0, minf(o.say * 3.0, (3.3 - o.say) * 6.0))
		var l1 := "Hehehe... HAHAHA!" if o.say_k == 2 else "HAHAHAHA!"
		var l2 := "Stop moving!" if o.say_k > 0 else "A new skeleton! A new skeleton!"
		var font: Font = MenuStyle.FONT_TEXT
		var w := maxf(font.get_string_size(l1, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x, font.get_string_size(l2, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x) + 22.0
		var right := get_viewport().get_canvas_transform() * (o.global_position + Vector2(30, 0))
		var fits: bool = right.x + w * get_viewport().get_canvas_transform().get_scale().x < get_viewport_rect().size.x - 8.0
		var bx := 30.0 if fits else -30.0 - w
		var by := -96.0
		var tx := bx if fits else bx + w
		var dd := -1.0 if fits else 1.0
		var paper := Color(Color("efe6f6"), a)
		var ink := Color(INK, a)
		var box := StyleBoxFlat.new()
		box.bg_color = paper
		box.border_color = ink
		box.set_border_width_all(2)
		box.set_corner_radius_all(9)
		draw_style_box(box, Rect2(bx, by, w, 44))
		var tail := PackedVector2Array([Vector2(tx - dd, by + 14), Vector2(tx + dd * 10, by + 24), Vector2(tx - dd, by + 26)])
		draw_colored_polygon(tail, paper)
		draw_polyline(tail, ink, 2.2)
		draw_string(font, Vector2(bx + sin(Time.get_ticks_msec() / 40.0) * 1.2, by + 19), l1, HORIZONTAL_ALIGNMENT_CENTER, w, 17, Color(Color("3a2a4e"), a))
		draw_string(font, Vector2(bx, by + 37), l2, HORIZONTAL_ALIGNMENT_CENTER, w, 15, ink)
