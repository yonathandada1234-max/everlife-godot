class_name FrostArt
extends RefCounted
## The snowy pine (web drawFTree0) and the snow-capped border rock (web drawERock), painted into a mesh.

const INK := Color("2e2418")
const C := [Color("3d6152"), Color("476d5d"), Color("527a68")]
const HL := [Color("5b8473"), Color("67917f"), Color("75a08c")]
const DK := [Color("2c4a3e"), Color("345548"), Color("3f6152")]

static func pine_shadow(b: MeshBrush, sz: float) -> void:
	b.ell(5, 2, 23.0 * sz, 7.0 * sz, Color(110 / 255.0, 135 / 255.0, 160 / 255.0, .25), 14)
	b.ell(0, 1, 13.0 * sz, 4.5 * sz, Color("f8fbfc"), 14)

static func _clip(b: MeshBrush, inside: PackedVector2Array, shape: PackedVector2Array, col: Color) -> void:
	for part in Geometry2D.intersect_polygons(shape, inside):
		b.poly(part, col)

## Trunk, three snow-laden skirts and the specks of snow. `ph` varies the small details.
static func pine(b: MeshBrush, skirts: Array, ph: float) -> void:
	var trunk := PackedVector2Array([Vector2(-5, 0), Vector2(-3, -30), Vector2(3, -30), Vector2(5, 0)])
	b.poly(trunk, Color("6b5238"))
	b.line(trunk, INK, 2.4, true)
	var bark := Color(46 / 255.0, 36 / 255.0, 24 / 255.0, .35)
	b.line(PackedVector2Array([Vector2(-1, -4), Vector2(-1, -22)]), bark, 1.2)
	b.line(PackedVector2Array([Vector2(2, -8), Vector2(2, -15)]), bark, 1.2)
	for i in 3:
		var l: PackedVector2Array = skirts[i]
		var base := -22.0 - i * 24.0
		var w := 27.0 - i * 5.0
		b.poly(l, C[i])
		_clip(b, l, PackedVector2Array([Vector2(w * .15, base - 30), Vector2(w + 3, base + 1), Vector2(w * .4, base + 6), Vector2(w * .05, base)]), Color(DK[i], .6))
		_clip(b, l, PackedVector2Array([Vector2(-2, base - 31), Vector2(-w * .62, base - 5), Vector2(-w * .25, base - 7)]), Color(HL[i], .85))
		for k in 5:
			var xx := -w * .78 + k * w * .39 + sin(ph * 3.0 + k * 1.7 + i) * 2.5
			var yy := base - 2.0 + absf(xx) * .05
			b.line(PackedVector2Array([Vector2(xx, yy), Vector2(xx + (2.0 if xx < 0 else -2.0), yy - 7.0)]), DK[i], 1.4)
		var sb := base - 17.0 + i * .5
		var cap := PackedVector2Array([Vector2(0, base - 40), Vector2(-w * .62, sb + 2)])
		for k in 6:
			var xx := -w * .62 + k * (w * 1.24 / 5.0)
			var dy := (5.0 if k % 2 else 0.0) + sin(ph * 5.0 + k * 2.3 + i) * 2.0
			var from := cap[cap.size() - 1]
			cap.append_array(ReaperArt.quad(from, Vector2(xx - w * .12, sb + dy + 4.0), Vector2(xx, sb + dy), 4).slice(1))
		cap.append(Vector2(w * .62, sb + 2))
		_clip(b, l, cap, Color("f6fafc"))
		var shade := PackedVector2Array([Vector2(1, base - 38), Vector2(w * .62, sb + 2)])
		shade.append_array(ReaperArt.quad(shade[1], Vector2(w * .4, sb + 8), Vector2(w * .2, sb + 4), 4).slice(1))
		shade.append_array(ReaperArt.quad(Vector2(w * .2, sb + 4), Vector2(w * .12, base - 24), Vector2(1, base - 38), 6).slice(1, -1))
		_clip(b, l, shade, Color("cddfea"))
		_clip(b, l, PackedVector2Array([Vector2(-1, base - 38), Vector2(-w * .35, base - 22), Vector2(-w * .18, base - 23)]), Color.WHITE)
		for s in [-1.0, 1.0]:
			_clip(b, l, Transform2D(s * -.25, Vector2(s * (w * .8), base - 1.0 + (.5 if s > 0 else 0.0))) * SkelArt.ell_pts(0, 0, 5.5, 2.6, 10), Color("eef5f8"))
		b.line(l, INK, 2.2, true)
		b.line(ReaperArt.quad(Vector2(-w * .3, sb + 1), Vector2(-w * .15, sb + 5), Vector2(0, sb + 2), 5), Color(120 / 255.0, 150 / 255.0, 175 / 255.0, .55), 1.1)
	for k in 4:
		var a := ph * 7.0 + k * 2.1
		b.ell(sin(a) * 14.0, -30.0 - fmod(k * 23.0 + ph * 10.0, 50.0), 1.3, 1.3, Color(1, 1, 1, .9), 8)

static func rock(b: MeshBrush, pts: PackedVector2Array) -> void:
	b.ell(4, 2, 26, 9, Color(INK, .22), 14)
	b.poly(pts, Color("8f9cab"))
	_clip(b, pts, Transform2D(-.3, Vector2(pts[4 % pts.size()].x * .3 - 6.0, -18)) * SkelArt.ell_pts(0, 0, 16, 7, 14), Color("b3c0cc"))
	_clip(b, pts, SkelArt.ell_pts(10, -2, 18, 6, 14), Color(Color("6e7a88"), .6))
	_clip(b, pts, SkelArt.ell_pts(-2, -22, 20, 7, 14), Color("f6fafc"))
	b.line(pts, INK, 2.4, true)
