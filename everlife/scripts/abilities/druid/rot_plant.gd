class_name RotPlant
extends Node2D
## Decomposition's poisonous plant (web updRot, drawRot).

const TILT := 0.78
const INK := Color("2e2418")

var powers: DruidPowers
var R := 60.0
var t := 8.0
var total := 8.0
var dps := 3.0
var slow := 0.0        # Clinging Mire
var heal := 0.0        # Cycle of Life: a healing zone (the healing itself is in DruidAuras)
var spawned := false   # left by an enemy that died in another zone (Rotting Plague)

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	t -= dt
	if t <= 0.0:
		powers.rot_plants.erase(self)
		queue_free()
		return
	if heal <= 0.0:
		for o in powers.foes():
			if AbilityWorld.dist(o.global_position, global_position) < R:
				powers.poison(o, dps, 3.0)
				if slow > 0.0:
					o.status.fws_t = maxf(o.status.fws_t, 0.3)
					o.status.fws_p = maxf(o.status.fws_p, slow)
	queue_redraw()

func _oval(p: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		var a := TAU * i / 16.0
		pts.append(p + Vector2(cos(a) * rx, sin(a) * ry))
	_batch.draw_colored_polygon(pts, col)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec() / 1000.0
	modulate.a = clampf(minf((total - t) / 0.4, t / 0.6), 0.0, 1.0)
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	_batch.draw_circle(Vector2.ZERO, R, Color(120 / 255.0, 190 / 255.0, 90 / 255.0, 0.16) if heal > 0.0 else Color(140 / 255.0, 100 / 255.0, 170 / 255.0, 0.16))
	_batch.draw_arc(Vector2.ZERO, R, 0, TAU, 40, Color(190 / 255.0, 240 / 255.0, 140 / 255.0, 0.55) if heal > 0.0 else Color(190 / 255.0, 150 / 255.0, 220 / 255.0, 0.45), 1.6)
	var g := clampf((total - t) / 0.5, 0.01, 1.0)
	for sx in [-1.0, 1.0]:
		_batch.draw_set_transform(Vector2.ZERO, sx * 0.5, Vector2(g, g))
		_batch.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(sx * 5, -10), Vector2(sx * 3, -22), Vector2(0, -6)]), Color("6e8c3e"))
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(g, g))
	_oval(Vector2(0, -14), 11.0, 13.0, INK)
	_oval(Vector2(0, -14), 9.0, 11.0, Color("6fa34a") if heal > 0.0 else Color("8a5aa8"))
	_oval(Vector2(-3, -18), 3.0, 4.0, Color("a9d67a") if heal > 0.0 else Color("b98ad6"))
	for p in [Vector2(-4, -8), Vector2(4, -12), Vector2(1, -21)]:
		_batch.draw_circle(p, 1.6, Color("c8e08a"))
	for k in 4:
		var up := fmod(ts * 18.0 + k * 12, 40.0)
		_batch.draw_circle(Vector2(sin(ts * 2.0 + k * 1.7) * 8.0, -26.0 - up), 3.0 + up * 0.08, Color(180 / 255.0, 220 / 255.0, 110 / 255.0, 0.5))
