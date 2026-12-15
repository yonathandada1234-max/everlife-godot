class_name CaveProp
extends Node2D
## A wall torch or one of the dead lying in the chamber (web drawTorch, drawGCorpse).

const INK := Color("2e2418")
const BONE := Color("d6cfba")

var side := 1.0
var corpse := -1     # -1 = a torch, otherwise which body
var cave: Node       # the Cave (corpses disappear when they rise)

func _ready() -> void:
	if corpse >= 0:
		return
	var glow := Sprite2D.new()   # the orange light it throws on the rock (added over the dark)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 150 / 255.0, 60 / 255.0, 0.22), Color(1, 150 / 255.0, 60 / 255.0, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	glow.texture = tex
	glow.scale = Vector2.ONE * (120.0 / 64.0)
	glow.position = Vector2(side * 6.0, -34)
	glow.z_index = 2001
	glow.z_as_relative = false
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = mat
	add_child(glow)

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position, 130.0):
		queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	if corpse >= 0:
		if not cave.used[corpse]:
			_body()
		return
	var t := Time.get_ticks_msec() / 1000.0
	var s := side
	_batch.draw_line(Vector2(-s * 4, -12), Vector2(s * 5, -36), INK, 6.0)
	_batch.draw_line(Vector2(-s * 4, -12), Vector2(s * 5, -36), Color("6b4a2c"), 3.2)
	SkelArt.poly(_batch, [[-s * 2 - 5, -18], [-s * 2 + 5, -18], [-s * 2 + 5, -14], [-s * 2 - 5, -14]], Color("5b5f63"))
	var fx := s * 6.0
	var fy := -38.0
	var fk := sin(t * 11.0 + position.x) * 1.6
	var fk2 := sin(t * 17.0 + position.y) * 1.2
	SkelArt.poly(_batch, [[fx - 7, fy + 2], [fx - 6, fy - 8], [fx + fk - 1, fy - 24 - fk2 * 2.0], [fx + 5, fy - 10], [fx + 7, fy + 2]], Color("e8662e"))
	_batch.draw_colored_polygon(PackedVector2Array([Vector2(fx - 4, fy + 1), Vector2(fx + fk2, fy - 15 - fk), Vector2(fx + 4, fy + 1)]), Color("f6c64a"))
	_batch.draw_colored_polygon(SkelArt.ell_pts(fx, fy - 2, 2.2, 3.5), Color("fff1c2"))

func _limb(a: Vector2, b: Vector2, w: float) -> void:
	_batch.draw_line(a, b, INK, w + 3.0)
	_batch.draw_line(a, b, BONE, w)
	SkelArt.oval(_batch, a.x, a.y, w * 0.75, w * 0.65, BONE)
	SkelArt.oval(_batch, b.x, b.y, w * 0.75, w * 0.65, BONE)

func _rib(a: Vector2, c: Vector2, b: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 9:
		var k := i / 8.0
		pts.append(a.lerp(c, k).lerp(c.lerp(b, k), k))
	_batch.draw_polyline(pts, INK, 4.6)
	_batch.draw_polyline(pts, BONE, 2.1)

func _body() -> void:
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(side, 1))
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 0, 74, 16), Color(INK, 0.25))
	_limb(Vector2(-20, 0), Vector2(-44, 6), 5)
	_limb(Vector2(-44, 6), Vector2(-68, 2), 4.5)
	_limb(Vector2(-20, -5), Vector2(-42, -11), 5)
	_limb(Vector2(-42, -11), Vector2(-64, -17), 4.5)
	_batch.draw_line(Vector2(-20, -2), Vector2(28, -4), INK, 7.0)
	_batch.draw_line(Vector2(-20, -2), Vector2(28, -4), BONE, 3.6)
	for i in 5:
		var x := -6.0 + i * 7.5
		_rib(Vector2(x, -3), Vector2(x + 5, -18), Vector2(x + 1, -23))
		_rib(Vector2(x, -3), Vector2(x + 5, 10), Vector2(x + 1, 14))
	_limb(Vector2(22, -6), Vector2(31, -25), 4)
	_limb(Vector2(31, -25), Vector2(18, -35), 3.5)
	_limb(Vector2(22, 1), Vector2(35, 15), 4)
	_limb(Vector2(35, 15), Vector2(22, 23), 3.5)
	SkelArt.poly(_batch, [[12, -11], [20, -22], [28, -11]], Color("7b7f84"))
	var skull := Transform2D(-0.2, Vector2(44, -6)) * SkelArt.ell_pts(0, 0, 14, 12)
	_batch.draw_colored_polygon(skull, BONE)
	skull.append(skull[0])
	_batch.draw_polyline(skull, INK, 2.4)
	SkelArt.poly(_batch, [[49, 3], [58, -1], [58, 6], [49, 9]], BONE)
	_batch.draw_circle(Vector2(45, -9), 3.2, INK)
	_batch.draw_circle(Vector2(51, -4), 2.6, INK)
