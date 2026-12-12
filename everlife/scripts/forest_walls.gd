class_name ForestWalls
extends RefCounted
## Collision of the first world: map border, river, lake, gate. Port of pOK()/blocked() for the forest map.

const TILT := 0.78
const RHW := 55.0   # river half width
const BW := 36.0    # bridge half length

var w: ForestWorld

func _init(world: ForestWorld) -> void:
	w = world

func _quad(body: StaticBody2D, pts: PackedVector2Array) -> void:
	var cs := CollisionShape2D.new()
	var sh := ConvexPolygonShape2D.new()
	sh.points = pts
	cs.shape = sh
	body.add_child(cs)

func build() -> void:
	var body := StaticBody2D.new()
	body.name = "Walls"
	w.add_child(body)
	var step := 16.0
	# forest border (uneven, from eSide) - at least 14px like the web's pOK()
	var x := 0.0
	while x < w.WW:
		var x2 := minf(x + step, w.WW)
		var t0 := maxf(w.edge_side("t", x), 14.0)
		var t1 := maxf(w.edge_side("t", x2), 14.0)
		var b0 := w.WH - maxf(w.edge_side("b", x), 14.0)
		var b1 := w.WH - maxf(w.edge_side("b", x2), 14.0)
		_quad(body, PackedVector2Array([Vector2(x, -300), Vector2(x2, -300), Vector2(x2, t1), Vector2(x, t0)]))
		_quad(body, PackedVector2Array([Vector2(x, b0), Vector2(x2, b1), Vector2(x2, w.WH + 300), Vector2(x, w.WH + 300)]))
		x = x2
	var y := 0.0
	while y < w.WH:
		var y2 := minf(y + step, w.WH)
		var l0 := maxf(w.edge_side("l", y), 14.0)
		var l1 := maxf(w.edge_side("l", y2), 14.0)
		var r0 := w.WW - maxf(w.edge_side("r", y), 14.0)
		var r1 := w.WW - maxf(w.edge_side("r", y2), 14.0)
		_quad(body, PackedVector2Array([Vector2(-300, y), Vector2(l0, y), Vector2(l1, y2), Vector2(-300, y2)]))
		_quad(body, PackedVector2Array([Vector2(r0, y), Vector2(w.WW + 300, y), Vector2(w.WW + 300, y2), Vector2(r1, y2)]))
		y = y2
	# river: blocked where |x - riverX(y)| < RHW+10, except on the bridge (|y-w.BY| < BW-4)
	var hw := RHW + 10.0
	for seg in [[0.0, w.BY - (BW - 4.0)], [w.BY + (BW - 4.0), w.WH]]:
		var ya: float = seg[0]
		while ya < seg[1]:
			var yb := minf(ya + 8.0, seg[1])
			_quad(body, PackedVector2Array([
				Vector2(w.river_x(ya) - hw, ya), Vector2(w.river_x(ya) + hw, ya),
				Vector2(w.river_x(yb) + hw, yb), Vector2(w.river_x(yb) - hw, yb)]))
			ya = yb
	# lake: blocked inside radius LR+8 (tilted)
	var lcs := CollisionShape2D.new()
	var lsh := CircleShape2D.new()
	lsh.radius = float(w.d["LR"]) + 8.0
	lcs.shape = lsh
	lcs.position = Vector2(w.d["AR"]["x"], w.d["AR"]["y"])
	lcs.scale = Vector2(1, TILT)
	body.add_child(lcs)
	# gate across the bottom opening (web gateHit; closed + fire at start)
	var gx: float = w.d["GATE"]["x"]
	var gy: float = w.d["GATE"]["y"]
	_quad(body, PackedVector2Array([Vector2(gx - 118, gy - 128), Vector2(gx + 118, gy - 128), Vector2(gx + 118, gy + 4), Vector2(gx - 118, gy + 4)]))
	var fcs := CollisionShape2D.new()
	var fsh := CircleShape2D.new()
	fsh.radius = 104.0
	fcs.shape = fsh
	fcs.position = Vector2(gx, gy)
	fcs.scale = Vector2(1, TILT)
	body.add_child(fcs)
