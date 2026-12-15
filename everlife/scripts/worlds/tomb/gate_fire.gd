class_name GateFire
extends Node2D
## The purple magical fire in front of the gate (web drawGateFire, gFlame); steam and scorched ground
## once water has put it out.

const TILT := 0.78
const INK := Color("2e2418")
const LAYERS := [[Color(96 / 255.0, 30 / 255.0, 200 / 255.0, 0.9), 1.0], [Color("9b4dff"), 0.8], [Color("cf8bff"), 0.58], [Color("fde8ff"), 0.3]]

var gate: Node2D   # the AncientGate
var _tongues: Array = []   # flames lifting off: [x, y, life, life0, size, vx, vy]
var _glow := Sprite2D.new()

func _ready() -> void:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(170 / 255.0, 90 / 255.0, 1.0, 0.34), Color(140 / 255.0, 70 / 255.0, 240 / 255.0, 0.14), Color(140 / 255.0, 70 / 255.0, 240 / 255.0, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 128
	tex.height = 128
	_glow.texture = tex
	_glow.scale = Vector2(260, 170) / 64.0
	_glow.position = Vector2(0, 30 - 60)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	add_child(_glow)

func _process(dt: float) -> void:
	var story: StoryState = gate.story
	_glow.visible = story.gate_fire
	_glow.modulate.a = 0.85 + sin(Time.get_ticks_msec() / 1000.0 * 3.3) * 0.08
	if not story.gate_fire and gate.steam <= 0.0:
		return
	if not ViewUtil.near_view(self, global_position - Vector2(0, 60), 280.0):
		return
	for i in range(_tongues.size() - 1, -1, -1):
		var q: Array = _tongues[i]
		q[2] -= dt
		q[0] += q[5] * dt
		q[1] += q[6] * dt
		if q[2] <= 0.0:
			_tongues.remove_at(i)
	if not Mobile.rest():   # about 50 flames: on a phone every other frame is enough
		queue_redraw()

func _curve(a: Vector2, b: Vector2, c: Vector2, d: Vector2, out: PackedVector2Array) -> void:
	for i in 7:
		out.append(a.bezier_interpolate(b, c, d, i / 7.0))

func _shape(x: float, y: float, h: float, w: float, lean: float, ph: float, narrow: float) -> PackedVector2Array:
	var tip := Vector2(lerpf(x + lean * h * 0.45, x + lean * h * 0.45 + sin(ph * 2.3) * w * 0.35, narrow), y - h)
	var p := PackedVector2Array()
	_curve(Vector2(x - w, y), Vector2(x - w * 1.25, y - h * 0.35), Vector2(x - w * 0.55 + lean * h * 0.2, y - h * 0.7), tip, p)
	_curve(tip, Vector2(x + w * 0.55 + lean * h * 0.2, y - h * 0.7), Vector2(x + w * 1.25, y - h * 0.35), Vector2(x + w, y), p)
	p.append(Vector2(x + w, y))
	return p

func _flame(x: float, y: float, h: float, w: float, lean: float, ph: float, a: float) -> void:
	if h < 2.0 or w < 0.6:
		return
	for l in LAYERS:
		var sc: float = l[1]
		var hh := h * sc + (h * 0.08 if sc < 0.5 else 0.0)
		var col: Color = l[0]
		col.a *= a * (0.85 if sc > 0.9 else 1.0)
		_batch.draw_colored_polygon(_shape(x, y, hh, w * sc, lean, ph, sc), col)
	_batch.draw_polyline(_shape(x, y, h, w, lean, ph, 1.0), Color(46 / 255.0, 20 / 255.0, 70 / 255.0, 0.7 * a * 0.6), 1.3)

func _noise(t: float, k: float) -> float:
	return sin(t * 1.7 + k * 12.9) * 0.5 + sin(t * 3.1 + k * 4.3) * 0.3 + sin(t * 7.3 + k * 2.1) * 0.2

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var story: StoryState = gate.story
	_batch.draw_set_transform(Vector2(0, -60))   # this node sorts 60 px below the gate
	if not story.gate_fire:
		_batch.draw_colored_polygon(SkelArt.ell_pts(0, 25, 165, 69), Color(40 / 255.0, 34 / 255.0, 30 / 255.0, 0.18))
		var a: float = minf(1.0, gate.steam / 3.0) * 0.35
		for k in 7:
			var an := k / 6.0 * PI
			var at := Vector2(cos(an) * 112.0, sin(an) * 112.0 * TILT - 20.0 - fmod(t * 30.0 + k * 13, 40.0))
			_batch.draw_colored_polygon(SkelArt.ell_pts(at.x, at.y, 12, 8), Color(220 / 255.0, 240 / 255.0, 250 / 255.0, a))
		return
	var pulse := 0.85 + sin(t * 3.3) * 0.08 + sin(t * 7.9) * 0.05
	var wind := sin(t * 0.9) * 0.25 + sin(t * 2.3) * 0.12
	var top := Color(170 / 255.0, 90 / 255.0, 1.0, 0.0)
	var low := Color(170 / 255.0, 90 / 255.0, 1.0, 0.16 * pulse)
	_batch.draw_polygon(PackedVector2Array([Vector2(-118, -128), Vector2(118, -128), Vector2(118, 0), Vector2(-118, 0)]), PackedColorArray([top, top, low, low]))
	_batch.draw_colored_polygon(SkelArt.ell_pts(0, 31, 160, 70), Color(50 / 255.0, 16 / 255.0, 64 / 255.0, 0.24))
	var ring := []
	for k in 30:
		var a := -0.28 + k / 29.0 * (PI + 0.56)
		var r := 106.0 + sin(k * 2.3) * 7.0
		var h := 40.0 + _noise(t, k) * 16.0 + (k % 3) * 7.0 + maxf(0.0, sin(t * 2.2 + k * 0.9)) * 12.0
		var w := 11.5 + sin(t * 4.1 + k) * 1.6
		ring.append([cos(a) * r, sin(a) * r * TILT + 2.0, h * pulse, w, wind + sin(t * 3.0 + k * 1.3) * 0.18, t * 6.0 + k * 1.7])
	ring.sort_custom(func(p, q): return p[1] < q[1])
	for f in ring:
		_flame(f[0], f[1], f[2], f[3], f[4], f[5], 1.0)
	for k in 14:   # small flames at the base
		var a := k / 13.0 * PI
		_flame(cos(a) * 94.0, sin(a) * 94.0 * TILT + 6.0, 16.0 + _noise(t * 1.4, k + 40) * 7.0, 6.5, wind, t * 8.0 + k, 0.9)
	if randf() < 0.55:
		var a := -0.2 + randf() * (PI + 0.4)
		var life := 0.55 + randf() * 0.35
		_tongues.append([cos(a) * 106.0, sin(a) * 106.0 * TILT - 30.0 - randf() * 20.0, life, life, 6.0 + randf() * 5.0, (randf() - 0.5) * 14.0 + wind * 20.0, -60.0 - randf() * 50.0])
	for i in _tongues.size():
		var q: Array = _tongues[i]
		var k: float = q[2] / q[3]
		_flame(q[0], q[1], q[4] * 2.4 * k + 3.0, q[4] * k + 1.0, wind, t * 9.0 + i, k)
	for i in 24:   # embers rising
		var ph := fmod(t * (0.7 + (i % 5) * 0.12) + i * 0.37, 1.0)
		var a := fmod(i * 1.91, PI)
		var at := Vector2(cos(a) * (100.0 + (i % 4) * 5.0) + wind * 30.0 * ph, sin(a) * 106.0 * TILT - 24.0 - ph * 90.0)
		_batch.draw_circle(at, 1.3 + (i % 3) * 0.6, Color([Color("e3c2ff"), Color("fff0ff"), Color("a865ff")][i % 3], 1.0 - ph))
