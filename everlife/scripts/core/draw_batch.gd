class_name DrawBatch
extends RefCounted
## Collects one node's drawing for this frame into a single triangle list, then hands it to the GPU in one go.
## On the web every draw_circle / draw_polyline / draw_arc / draw_colored_polygon / antialiased draw_line
## made the engine create a new GPU buffer each frame (about 140 a frame); a batch makes one.
## It answers the same draw_* calls as a CanvasItem, so drawing code can take either:
##   var b := DrawBatch.new(self)
##   SomeArt.draw(b, ...)
##   b.flush()
## Text, textures and meshes are passed to the node itself, in order.

var ci: CanvasItem
var modulate: Color:   # art that fades the whole node sets this while drawing
	get: return ci.modulate
	set(v): ci.modulate = v
var _xf := Transform2D.IDENTITY
var _pts := PackedVector2Array()
var _cols := PackedColorArray()
var _idx := PackedInt32Array()
var _node_xf := false   # the node itself has a transform set for pass-through drawing
var round_caps := false   # line ends drawn round, as the web game sets lineCap="round" for its characters
var _px := 1.0          # one screen pixel, in the node's units (for the soft edge of antialiased lines)

## Made once and reused by every batch: a unit disc for each segment count, and the triangles of a strip.
## Soft one-pixel edges, as the web canvas gives every shape (off on Quality Low). They cost time, so only art
## that is drawn enlarged (where stairs show most) or drawn once and kept (`soft`) gets them.
static var smooth := true
var soft := false
var _no_rim := false

func _soft_here() -> bool:
	if not smooth:
		return false
	if soft:
		return true
	var sc := _xf.get_scale()
	return absf(sc.x) > 1.2 or absf(sc.y) > 1.2
static var _discs := {}   # n -> [PackedVector2Array centre + n rim points, PackedInt32Array]
static var _strips := {}  # points * 2 + (1 if antialiased) -> PackedInt32Array

static func _disc(n: int) -> Array:
	if not _discs.has(n):
		var ring := PackedVector2Array()
		ring.resize(n + 1)
		var tris := PackedInt32Array()
		tris.resize(n * 3)
		for i in n:
			ring[i + 1] = Vector2.from_angle(TAU * i / n)
			tris[i * 3 + 1] = i + 1
			tris[i * 3 + 2] = 1 if i == n - 1 else i + 2
		_discs[n] = [ring, tris]
	return _discs[n]

## Triangles of the soft rim around a disc: rim point i+1 to the clear ring point n+1+i.
static var _rims := {}

static func _rim(n: int) -> PackedInt32Array:
	if not _rims.has(n):
		var tris := PackedInt32Array()
		for i in n:
			var a := i + 1
			var b := 1 if i == n - 1 else i + 2
			tris.append_array([a, b, n + 1 + i, b, n + 1 + (b - 1), n + 1 + i])
		_rims[n] = tris
	return _rims[n]

static func _strip(n: int, aa: bool) -> PackedInt32Array:
	var key := n * 2 + int(aa)
	if not _strips.has(key):
		var per := 4 if aa else 2
		var tris := PackedInt32Array()
		for i in n - 1:
			var a := i * per
			var b := a + per
			tris.append_array([a, a + 1, b, a + 1, b + 1, b])
			if aa:
				tris.append_array([a + 2, a, b + 2, a, b, b + 2, a + 1, a + 3, b + 1, a + 3, b + 3, b + 1])
		_strips[key] = tris
	return _strips[key]

func _init(item: CanvasItem) -> void:
	ci = item
	var k := item.get_global_transform_with_canvas().get_scale().x * item.get_viewport().get_final_transform().get_scale().x
	_px = 1.0 / maxf(k, 0.001)

## Sends what was collected so far (call once at the end of _draw).
func flush() -> void:
	if _node_xf:
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)
		_node_xf = false
	if _idx.is_empty():
		return
	RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _idx, _pts, _cols)
	_pts = PackedVector2Array()
	_cols = PackedColorArray()
	_idx = PackedInt32Array()

func draw_set_transform(pos: Vector2, rot := 0.0, scale := Vector2.ONE) -> void:
	_xf = Transform2D(rot, scale, 0.0, pos)

func draw_set_transform_matrix(m: Transform2D) -> void:
	_xf = m

func _add(local: PackedVector2Array, col: Color, tris: PackedInt32Array, m := Transform2D.IDENTITY) -> void:
	var base := _pts.size()
	_pts.append_array((_xf * m) * local)
	var n := local.size()
	var c := PackedColorArray()
	c.resize(n)
	c.fill(col)
	_cols.append_array(c)
	for i in tris:
		_idx.append(base + i)

## Ready-made triangles (indices into pts), each point with its own colour.
func draw_triangles(idx: PackedInt32Array, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	var base := _pts.size()
	_pts.append_array(_xf * pts)
	_cols.append_array(cols)
	for i in idx:
		_idx.append(base + i)

func draw_colored_polygon(p: PackedVector2Array, col: Color, _uvs := PackedVector2Array(), _tex: Texture2D = null) -> void:
	if p.size() < 3:
		return
	var tris := Geometry2D.triangulate_polygon(p)
	if tris.is_empty():
		return
	_add(p, col, tris)

func draw_polygon(p: PackedVector2Array, colors: PackedColorArray, _uvs := PackedVector2Array(), _tex: Texture2D = null) -> void:
	if colors.size() == 1 or colors.size() != p.size():
		draw_colored_polygon(p, colors[0] if colors.size() > 0 else Color.WHITE)
		return
	var tris := Geometry2D.triangulate_polygon(p)
	if tris.is_empty():
		return
	var base := _pts.size()
	_pts.append_array(_xf * p)
	_cols.append_array(colors)
	for i in tris:
		_idx.append(base + i)

## A strip around the points, joined the way the engine joins a wide polyline. Antialiased lines get a
## one-pixel soft edge, as the engine gives them.
func draw_polyline(p: PackedVector2Array, col: Color, width := -1.0, aa := false) -> void:
	var n := p.size()
	if n < 2:
		return
	aa = aa or (col.a >= 0.6 and _soft_here())   # faint lines show no stairs
	var h := maxf(width, 1.0) * 0.5
	var f := 0.0
	if aa:
		var sc := _xf.get_scale()
		f = _px / maxf((absf(sc.x) + absf(sc.y)) * 0.5, 0.001)
		h = maxf(h - f * 0.5, f * 0.25)
	if round_caps and width > 1.5 and p[0] != p[n - 1]:
		_cap(p[0], width * 0.5, col)
		_cap(p[n - 1], width * 0.5, col)
	var per := 4 if aa else 2
	var strip := PackedVector2Array()
	strip.resize(n * per)
	var prev := (p[1] - p[0]).normalized().orthogonal()
	for i in n:
		var t := prev if i == n - 1 else (p[i + 1] - p[i]).normalized().orthogonal()
		if i == 0:
			prev = t
		var dir := (t + prev).normalized()
		dir /= maxf(dir.dot(t), 0.5)   # a corner keeps the line its full width (miter, limited like the canvas)
		prev = t
		strip[i * per] = p[i] + dir * h
		strip[i * per + 1] = p[i] - dir * h
		if aa:
			strip[i * per + 2] = p[i] + dir * (h + f)
			strip[i * per + 3] = p[i] - dir * (h + f)
	var tris := _strip(n, aa)
	if not aa:
		_add(strip, col, tris)
		return
	var cols := PackedColorArray()
	cols.resize(n * 4)
	var clear := Color(col, 0.0)
	for i in n:
		cols[i * 4] = col
		cols[i * 4 + 1] = col
		cols[i * 4 + 2] = clear
		cols[i * 4 + 3] = clear
	var base := _pts.size()
	_pts.append_array(_xf * strip)
	_cols.append_array(cols)
	for i in tris:
		_idx.append(base + i)

func draw_line(a: Vector2, b: Vector2, col: Color, width := -1.0, aa := false) -> void:
	if a == b:
		return
	if aa or (col.a >= 0.6 and _soft_here()):
		draw_polyline(PackedVector2Array([a, b]), col, width, true)
		return
	if round_caps and width > 1.5:
		_cap(a, width * 0.5, col)
		_cap(b, width * 0.5, col)
	var off := (b - a).normalized().orthogonal() * maxf(width, 1.0) * 0.5
	_add(PackedVector2Array([a + off, b + off, b - off, a - off]), col, PackedInt32Array([0, 1, 2, 0, 2, 3]))

func draw_dashed_line(a: Vector2, b: Vector2, col: Color, width := -1.0, dash := 2.0, _aligned := true, _aa := false) -> void:
	var len := a.distance_to(b)
	if len <= 0.0 or dash <= 0.0:
		return
	var d := (b - a) / len
	var t := 0.0
	var on := true
	while t < len:
		var e := minf(t + dash, len)
		if on:
			draw_line(a + d * t, a + d * e, col, width)
		on = not on
		t = e

func draw_multiline(p: PackedVector2Array, col: Color, width := -1.0, _aa := false) -> void:
	for i in range(0, p.size() - 1, 2):
		draw_line(p[i], p[i + 1], col, width)

## A round line end: a small disc under the stroke.
func _cap(c: Vector2, r: float, col: Color) -> void:
	var keep := round_caps
	round_caps = false
	_no_rim = true
	draw_circle(c, r, col)
	_no_rim = false
	round_caps = keep

func _segments(r: float) -> int:
	var s := r * maxf(_xf.get_scale().x, _xf.get_scale().y)
	return clampi(int(s * 0.9) + 8, 10, 48)

func draw_circle(c: Vector2, r: float, col: Color, filled := true, width := -1.0, _aa := false) -> void:
	if r <= 0.0:
		return
	if not filled:
		draw_arc(c, r, 0.0, TAU, _segments(r), col, width)
		return
	var n := _segments(r)
	var d := _disc(n)
	var sc := _xf.get_scale()
	var k := (absf(sc.x) + absf(sc.y)) * 0.5
	if _no_rim or r * k / _px < 3.0 or not _soft_here():   # tiny dots, faint shadows and line ends need no rim
		_add(d[0], col, d[1], Transform2D(0.0, Vector2(r, r), 0.0, c))
		return
	# a disc with a one-pixel soft rim (big shapes and shadows would show stairs otherwise)
	var f := _px / maxf(k, 0.001)
	var base := _pts.size()
	_pts.append_array((_xf * Transform2D(0.0, Vector2(r - f * 0.5, r - f * 0.5), 0.0, c)) * d[0])
	var rim: PackedVector2Array = (_xf * Transform2D(0.0, Vector2(r + f * 0.5, r + f * 0.5), 0.0, c)) * d[0]
	_pts.append_array(rim.slice(1))
	var cols := PackedColorArray()
	cols.resize(n + 1)
	cols.fill(col)
	_cols.append_array(cols)
	cols.resize(n)
	cols.fill(Color(col, 0.0))
	_cols.append_array(cols)
	for i in d[1]:
		_idx.append(base + i)
	for i in _rim(n):
		_idx.append(base + i)

func draw_arc(c: Vector2, r: float, a0: float, a1: float, n: int, col: Color, width := -1.0, aa := false) -> void:
	var p := PackedVector2Array()
	p.resize(n)
	for i in n:
		p[i] = c + Vector2.from_angle(lerpf(a0, a1, float(i) / maxf(1.0, n - 1))) * r
	draw_polyline(p, col, width, aa)

func draw_rect(rect: Rect2, col: Color, filled := true, width := -1.0, _aa := false) -> void:
	var p := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	if filled:
		_add(p, col, PackedInt32Array([0, 1, 2, 0, 2, 3]))
	else:
		p.append(p[0])
		draw_polyline(p, col, width)

# --- passed through to the node, after what is already collected, under the same transform ---

func _pass() -> void:
	flush()
	ci.draw_set_transform_matrix(_xf)
	_node_xf = true

func draw_string(font: Font, pos: Vector2, text: String, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, size := 16, col := Color.WHITE) -> void:
	_pass()
	ci.draw_string(font, pos, text, align, width, size, col)

func draw_string_outline(font: Font, pos: Vector2, text: String, align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0, size := 16, outline := 1, col := Color.WHITE) -> void:
	_pass()
	ci.draw_string_outline(font, pos, text, align, width, size, outline, col)

func draw_texture(tex: Texture2D, pos: Vector2, mod := Color.WHITE) -> void:
	_pass()
	ci.draw_texture(tex, pos, mod)

func draw_texture_rect(tex: Texture2D, rect: Rect2, tile: bool, mod := Color.WHITE) -> void:
	_pass()
	ci.draw_texture_rect(tex, rect, tile, mod)

func draw_mesh(mesh: Mesh, tex: Texture2D, xf := Transform2D.IDENTITY, mod := Color.WHITE) -> void:
	_pass()
	ci.draw_mesh(mesh, tex, xf, mod)

func draw_style_box(box: StyleBox, rect: Rect2) -> void:
	_pass()
	ci.draw_style_box(box, rect)
