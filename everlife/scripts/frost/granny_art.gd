class_name GrannyArt
extends RefCounted
## The look of the old woman (web drawGranny) and Granny's speech bubble.

const INK := Color("2e2418")
const C := Color("5a4a52")
const SKN := Color("d8b48e")

static func _stroke(ci: CanvasItem, pts: PackedVector2Array, col: Color, outer: float, inner: float) -> void:
	ci.draw_polyline(pts, INK, outer)
	ci.draw_polyline(pts, col, inner)

static func _bubble(ci: CanvasItem, y: float, text: String) -> void:
	var font: Font = MenuStyle.FONT_TEXT
	var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 18.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color("f6ecd0")
	box.border_color = INK
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	ci.draw_style_box(box, Rect2(-tw / 2.0, y, tw, 26))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-5, y + 24), Vector2(0, y + 33), Vector2(5, y + 24)]), box.bg_color)
	ci.draw_polyline(PackedVector2Array([Vector2(-5, y + 25), Vector2(0, y + 33), Vector2(5, y + 25)]), INK, 2.0)
	ci.draw_string(font, Vector2(-tw / 2.0, y + 13 + (font.get_ascent(15) - font.get_descent(15)) / 2.0), text, HORIZONTAL_ALIGNMENT_CENTER, tw, 15, INK)

static func draw(ci: CanvasItem, g: Granny) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var sit := g.mode == "sit"
	var walk := g.mode == "walk"
	var shock := g.mode == "shock"
	var who := g.cat.nearest_player()
	var f := 1.0 if sit or who == null else (1.0 if who.global_position.x > g.global_position.x else -1.0)
	var talk := DialogBox.talk_amount(["Old Woman"])
	if g.say_t > 0.0 and g.say != "":
		var l := Snd.voice.level()
		talk = maxf(talk, 0.0 if l < 0.012 else minf(1.0, l * 8.0))
	var br := sin(t * 1.5)
	var ge := sin(t * 2.6) * 0.5 + 0.5 if talk > 0.0 else 0.0
	var at := Vector2(sin(t * 60.0) * 1.4 if shock else 0.0, -(absf(sin(t * 6.0)) * 1.5 if walk else 0.0))
	ci.modulate.a = g.a
	ci.draw_set_transform(at)
	ci.draw_colored_polygon(SkelArt.ell_pts(0, 0, 14, 5.3), Color(INK, 0.22))
	if shock:
		ci.draw_circle(Vector2(0, -28), 26.0 + (1.5 - g.t) * 12.0, Color(1.0, 120 / 255.0, 60 / 255.0, clampf(0.15 + (1.5 - g.t) * 0.3, 0.0, 1.0)))
	if sit:
		ReaperArt.shape(ci, SkelArt.ell_pts(0, -4, 14, 6), Color("3a2f28"), INK, 2.0)
	else:
		for s in [-1.0, 1.0]:
			var wl: float = sin(t * 6.0) * 3.0 * s if walk else 0.0
			_stroke(ci, PackedVector2Array([Vector2(s * 3, -12), Vector2(s * 3 + wl, 0)]), Color("3a2f28"), 5.0, 2.6)
	var by := -4.0 if sit else -10.0
	SkelArt.poly(ci, [[-11, by], [-9, by - 24], [-2, by - 29], [8, by - 27], [11, by]], C)
	var shawl := ReaperArt.quad(Vector2(-10, by - 20), Vector2(0, by - 10), Vector2(10, by - 20), 8)
	shawl.append_array(ReaperArt.quad(Vector2(9, by - 25), Vector2(0, by - 17), Vector2(-9, by - 25), 8))
	ReaperArt.shape(ci, shawl, Color("8a6a7a"), INK, 1.6)
	_stroke(ci, PackedVector2Array([Vector2(f * 13, by + 2), Vector2(f * 15, by - 24)]), Color("8a6a44"), 3.0, 1.6)
	for s in [-1.0, 1.0]:
		var stick: bool = s == f
		var hand := Vector2(f * 13 if stick else s * 5 - f * ge * 3.0, by - 20 if stick else by - 12 - ge * 6.0 + br * 0.4)
		_stroke(ci, PackedVector2Array([Vector2(s * 7, by - 24), hand]), C, 5.5, 3.2)
		SkelArt.oval(ci, hand.x, hand.y, 2.6, 2.6, SKN)
	var hy := by - 35.0 + (2.0 if sit else 0.0) + br * 0.7 + (sin(t * 5.0) * 0.8 if talk > 0.0 else 0.0)
	ReaperArt.shape(ci, SkelArt.ell_pts(f * 2, hy, 9, 9, 24), SKN, INK, 2.2)
	for s in [-1.0, 1.0]:
		ci.draw_polyline(ReaperArt.quad(Vector2(f * 2 + s * 7, hy - 4), Vector2(f * 2 + s * 11, hy + 4), Vector2(f * 2 + s * 9, hy + 10), 6), Color("d6d2cc"), 2.4)
	SkelArt.poly(ci, [[f * 2 - 11, hy + 1], [f * 2 - 8, hy - 12], [f * 2, hy - 16], [f * 2 + 8, hy - 12], [f * 2 + 11, hy + 1], [f * 2, hy - 6]], C)
	for s in [-1.0, 1.0]:
		_stroke(ci, ReaperArt.quad(Vector2(f * 2 + s * 5, hy - 11), Vector2(f * 2 + s * 14, hy - 20), Vector2(f * 2 + s * 12, hy - 8), 8), Color("e0d2b0"), 4.6, 2.4)
	if shock:
		for s in [-1.0, 1.0]:
			var eye := Vector2(f * 2 + s * 3.2, hy)
			ci.draw_circle(eye, 2.4, Color.WHITE)
			ci.draw_arc(eye, 2.4, 0, TAU, 12, INK, 1.0)
			ci.draw_circle(eye, 0.9, INK)
		ci.draw_colored_polygon(SkelArt.ell_pts(f * 2, hy + 5, 1.6, 2.2, 10), INK)
	else:
		for s in [-1.0, 1.0]:
			ci.draw_polyline(ReaperArt.quad(Vector2(f * 2 + s * 4.5, hy - 0.5), Vector2(f * 2 + s * 3, hy + 1), Vector2(f * 2 + s * 1.5, hy - 0.5), 5), INK, 1.5)
		if talk > 0.0:
			ci.draw_colored_polygon(SkelArt.ell_pts(f * 2, hy + 5.2, 1.8, 0.4 + talk * 1.6, 10), Color("5a2a22"))
		else:
			ci.draw_polyline(ReaperArt.quad(Vector2(f * 2 - 2, hy + 5), Vector2(f * 2, hy + 6.5), Vector2(f * 2 + 2, hy + 5), 5), INK, 1.5)
	if g.say_t > 0.0 and g.say != "":
		_bubble(ci, hy - 50.0, g.say)
	ci.draw_set_transform(Vector2.ZERO)
