class_name ThornFx
extends Node2D
## Thorny vines turning around the player while Thorn Armor holds; one node behind, one in front (web drawThorns).

const INK := Color("2e2418")

var powers: DruidPowers
var front := false

func _process(_dt: float) -> void:
	queue_redraw()

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var s: Dictionary = powers.caster.info("d_thorn")
	if s["t"] <= 0.0 or not powers.player.is_alive():
		return
	var ts := Time.get_ticks_msec() / 1000.0
	var al := clampf(minf((s["dur"] - s["t"]) / 0.3, s["t"] / 0.4), 0.0, 1.0)
	if s["t"] < 1.5 and sin(ts * 30.0) < 0.0:
		al *= 0.5
	for ring in [[-10.0, 24.0, 0.0], [-30.0, 21.0, 1.4], [-48.0, 15.0, 2.6]]:
		var h: float = ring[0]
		var rx: float = ring[1]
		var ph: float = ring[2]
		var run := PackedVector2Array()
		var angles: Array = []
		for k in 29:
			var an := k / 28.0 * TAU + ts * (0.8 + ph * 0.1) + ph
			var y := sin(an)
			if (y > 0.0) != front:
				_vine(run, angles, al)
				run = PackedVector2Array()
				angles = []
				continue
			run.append(Vector2(cos(an) * rx, h + y * rx * 0.34 + sin(an * 5.0 + ts * 3.0) * 1.2))
			angles.append(an)
		_vine(run, angles, al)

func _vine(pts: PackedVector2Array, angles: Array, al: float) -> void:
	if pts.size() < 2:
		return
	_batch.draw_polyline(pts, Color(INK, al), 5.4, true)
	_batch.draw_polyline(pts, Color(Color("5f7d36"), al), 3.0, true)
	for i in range(0, pts.size(), 3):
		var n := Vector2(cos(angles[i]), sin(angles[i]) * 0.34)
		var q := pts[i]
		var tri := PackedVector2Array([q + Vector2(-n.y * 2, n.x * 2 - 1), q + Vector2(n.x * 7, n.y * 7 - 3), q + Vector2(n.y * 2, -n.x * 2 - 1)])
		if Geometry2D.triangulate_polygon(tri).is_empty():
			continue
		_batch.draw_colored_polygon(tri, Color(Color("e8f0c0"), al))
		tri.append(tri[0])
		_batch.draw_polyline(tri, Color(INK, al), 1.2, true)
