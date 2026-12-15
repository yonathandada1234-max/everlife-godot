class_name TombProp
extends Node2D
## A pillar, the old shelf or Myrel's sarcophagus (web drawPillar, drawShelf, drawTombStone, tRoot).

const INK := Color("2e2418")

var kind := "pillar"
var tomb: Node   # the Tomb (for the event and whether the scroll is gone)

func _process(_dt: float) -> void:
	if ViewUtil.near_view(self, global_position, 260.0) and kind != "pillar":
		queue_redraw()

func _p(pts: Array, col: String) -> void:
	SkelArt.poly(_batch, pts, Color(col))

func _e(x: float, y: float, rx: float, ry: float, col: Color) -> void:
	_batch.draw_colored_polygon(SkelArt.ell_pts(x, y, rx, ry), col)

func _quad(a: Vector2, b: Vector2, c: Vector2, n := 8) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n + 1:
		p.append(a.lerp(b, i / float(n)).lerp(b.lerp(c, i / float(n)), i / float(n)))
	return p

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	call("_" + kind)

func _pillar() -> void:
	_e(0, 4, 32, 10, Color(0, 0, 0, 0.35))
	_p([[-20, 0], [-20, -150], [20, -150], [20, 0]], "5a544a")
	_p([[-26, -150], [-26, -162], [26, -162], [26, -150]], "4d473e")
	_p([[-26, 0], [-26, -10], [26, -10], [26, 0]], "4d473e")
	for x in [-7.0, 7.0]:
		_batch.draw_line(Vector2(x, -14), Vector2(x, -146), Color(15 / 255.0, 12 / 255.0, 9 / 255.0, 0.5), 1.5)
	_batch.draw_polyline(_quad(Vector2(-20, -120), Vector2(8, -100), Vector2(-6, -60)), Color("4d3a28"), 5.0)
	_batch.draw_polyline(_quad(Vector2(-6, -60), Vector2(-22, -30), Vector2(4, -4)), Color("4d3a28"), 5.0)

func _shelf() -> void:
	_e(0, 14, 56, 12, Color(0, 0, 0, 0.4))
	_p([[-50, 12], [-50, -96], [50, -96], [50, 12]], "5c4430")
	for y in [-64.0, -30.0]:
		_p([[-46, y], [-46, y - 5], [46, y - 5], [46, y]], "7a5a3a")
	_p([[-50, 12], [-50, 4], [50, 4], [50, 12]], "4a3626")
	for r in [[-40, -70, 8, 22], [-30, -68, 6, 20], [26, -70, 9, 24], [-38, -34, 14, 8], [20, -36, 18, 10]]:
		_batch.draw_rect(Rect2(r[0], r[1], r[2], r[3]), Color(20 / 255.0, 14 / 255.0, 10 / 255.0, 0.6))
	var web := Color(200 / 255.0, 200 / 255.0, 190 / 255.0, 0.25)
	_batch.draw_line(Vector2(-46, -92), Vector2(-30, -78), web, 1.0)
	_batch.draw_line(Vector2(30, -96), Vector2(46, -82), web, 1.0)
	if not tomb.scroll_taken():
		var t := Time.get_ticks_msec() / 1000.0
		_e(0, -40, 26, 12, Color(1, 236 / 255.0, 170 / 255.0, 0.18 + sin(t * 2.4) * 0.08))
		_batch.draw_set_transform(Vector2(-2, -40), -0.08)
		_p([[-18, -4], [18, -4], [18, 4], [-18, 4]], "e6d3a6")
		SkelArt.oval(_batch, -18, 0, 4, 5.5, Color("d9c08e"))
		SkelArt.oval(_batch, 18, 0, 4, 5.5, Color("d9c08e"))
		_batch.draw_line(Vector2(2, -4), Vector2(2, 4), Color("7a3b2e"), 2.0)

func _root(pts: Array, w0: float) -> void:
	for layer in [[w0 + 5.0, INK], [w0, Color("5b4430")]]:
		for k in range(1, pts.size()):
			var f := 1.0 - (k - 1) / float(pts.size() - 1) * 0.75
			var a := Vector2(pts[k - 1][0], pts[k - 1][1])
			var b := Vector2(pts[k][0], pts[k][1])
			var width := maxf(1.5, layer[0] * f) if layer[1] != INK else maxf(1.5, w0 * f + 5.0 * f)
			var mid := (a + b) / 2.0 + Vector2(a.y - b.y, b.x - a.x) * 0.18
			_batch.draw_polyline(_quad(a, mid, b, 6), layer[1], width)
			_batch.draw_circle(b, width / 2.0, layer[1])
	var hi := PackedVector2Array()
	for q in pts:
		hi.append(Vector2(q[0], q[1] - 2))
	_batch.draw_polyline(hi, Color(160 / 255.0, 125 / 255.0, 80 / 255.0, 0.45), 1.6)

func _stone() -> void:
	var ev: float = tomb.event_time()
	_e(0, 26, 190, 48, Color(0, 0, 0, 0.45))
	_p([[-176, 36], [-166, 14], [166, 14], [176, 36]], "4b4638")
	_p([[-166, 14], [-152, -34], [152, -34], [166, 14]], "5a5442")
	var cut := Color(15 / 255.0, 12 / 255.0, 9 / 255.0, 0.45)
	for s in [[-90, -84], [0, 0], [90, 84]]:
		_batch.draw_line(Vector2(s[0], 14), Vector2(s[1], -34), cut, 1.5)
	_p([[-118, 4], [-118, -40], [118, -40], [118, 4]], "67614f")
	for x in [-78.0, -26.0, 26.0, 78.0]:
		_batch.draw_line(Vector2(x, -4), Vector2(x, -36), cut, 1.6)
	for x in [-52.0, 0.0, 52.0]:
		_batch.draw_polyline(PackedVector2Array([Vector2(x - 8, -28), Vector2(x, -14), Vector2(x + 8, -28)]), Color(cut, 0.35), 1.6)
	_p([[-122, -40], [-108, -124], [108, -124], [122, -40]], "857f6e")
	_p([[-112, -48], [-100, -116], [100, -116], [112, -48]], "908a78")
	_figure()
	var light := 0.0
	if ev > 0.0:
		light = minf(1.0, ev / 1.8) * (1.0 if ev < 4.4 else maxf(0.0, 1.0 - (ev - 4.4) / 1.2))
	if light > 0.0:
		var cracks := [[[-96, -110], [-70, -92], [-76, -70], [-58, -56]], [[26, -118], [34, -96], [22, -80], [30, -60]], [[86, -112], [98, -84], [90, -64]], [[-40, -40], [-34, -24], [-42, -8]], [[60, -40], [66, -20]]]
		_e(0, -70, 200, 130, Color(1, 240 / 255.0, 190 / 255.0, 0.2 * light))
		_e(0, -75, 110, 70, Color(1, 240 / 255.0, 190 / 255.0, 0.2 * light))
		for c in cracks:
			var pts := PackedVector2Array()
			for q in c:
				pts.append(Vector2(q[0], q[1]))
			_batch.draw_polyline(pts, Color(1, 236 / 255.0, 170 / 255.0, 0.25 * light), 7.0)
			_batch.draw_polyline(pts, Color(1, 236 / 255.0, 170 / 255.0, 0.85 * light), 3.0)
	_root([[-196, 28], [-150, 6], [-120, -30], [-104, -66], [-70, -112], [-30, -122]], 11)
	_root([[170, -150], [128, -118], [104, -86], [86, -52], [96, -20], [124, 8], [150, 26]], 12)
	_root([[40, -170], [30, -130], [6, -112], [-14, -96]], 7)
	_root([[-150, -150], [-130, -120], [-118, -90], [-122, -50]], 6)
	_root([[118, -40], [108, -20], [112, 2], [100, 20]], 5)
	_root([[-118, -36], [-130, -10], [-122, 14], [-140, 30]], 5)
	for m in [[-112, -70, 12, 5], [96, -100, 14, 5], [-30, -118, 10, 4], [130, -8, 9, 4], [-150, 8, 12, 4], [60, -122, 8, 3]]:
		_e(m[0], m[1], m[2], m[3], Color("6f7f44"))

func _body() -> PackedVector2Array:
	var p := PackedVector2Array([Vector2(-50, -11)])
	for seg in [[Vector2(-30, -16), Vector2(10, -14)], [Vector2(52, -12), Vector2(70, -6)], [Vector2(78, 0), Vector2(70, 6)], [Vector2(52, 12), Vector2(10, 14)], [Vector2(-30, 16), Vector2(-50, 11)]]:
		var q := _quad(p[p.size() - 1], seg[0], seg[1], 6)
		for i in range(1, q.size()):
			p.append(q[i])
	return p

## The carved figure on the lid: a person with deer antlers.
func _figure() -> void:
	var stone := Color("a29b88")
	var shade := Color(30 / 255.0, 24 / 255.0, 16 / 255.0, 0.55)
	var dark := Color(30 / 255.0, 24 / 255.0, 16 / 255.0, 0.8)
	for layer in [[Vector2(2, -79), shade], [Vector2(0, -82), stone]]:
		_batch.draw_set_transform(layer[0])
		_batch.draw_colored_polygon(_body(), layer[1])
		_e(-64, 0, 13, 11, layer[1])
	var edge := _body()
	edge.append(edge[0])
	_batch.draw_polyline(edge, dark, 2.0)
	_batch.draw_arc(Vector2(-64, 0), 12.0, 0, TAU, 20, dark, 2.0)
	_batch.draw_polyline(_quad(Vector2(-40, -6), Vector2(-14, 8), Vector2(8, -2)), dark, 1.6)
	_batch.draw_polyline(_quad(Vector2(-40, 6), Vector2(-14, -8), Vector2(8, 2)), dark, 1.6)
	_batch.draw_line(Vector2(20, -12), Vector2(22, 12), dark, 1.6)
	_batch.draw_polyline(_quad(Vector2(44, -9), Vector2(58, 0), Vector2(44, 9)), dark, 1.6)
	for y in [-3.0, 3.0]:
		_batch.draw_line(Vector2(-68, y), Vector2(-62, y), dark, 1.6)
	for sy in [-1.0, 1.0]:
		for layer in [[7.0, dark], [4.0, stone]]:
			_batch.draw_polyline(PackedVector2Array([Vector2(-70, sy * 8), Vector2(-82, sy * 20), Vector2(-90, sy * 34), Vector2(-92, sy * 46)]), layer[1], layer[0])
			for s in [[-80, 18, -98, 14], [-87, 28, -104, 28], [-90, 38, -80, 48], [-96, 14, -104, 8]]:
				_batch.draw_line(Vector2(s[0], sy * s[1]), Vector2(s[2], sy * s[3]), layer[1], layer[0])
	_batch.draw_set_transform(Vector2.ZERO)
