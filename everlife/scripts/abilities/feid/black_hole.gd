class_name BlackHole
extends Node2D
## A sphere of black Feid that drags enemies in and grinds them (web fwUpdHole, fwDrawHole).

const TILT := 0.78

var feid: FeidPowers
var dur := 4.0
var R := 150.0
var pull := 1.0
var level := 0
var boom := 0.0
var boom_r := 120.0
var follow: Node2D = null   # Moving Void
var dr := 0.0               # ...and the damage it keeps off the one inside
var dps := 12.0
var _t := 0.0
var _tick := 0.0
var _rot := 0.0

func active() -> bool:
	return _t <= dur

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	_t += dt
	_rot += dt * 3.0
	queue_redraw()
	if follow and is_instance_valid(follow) and _t <= dur:
		global_position = follow.global_position
	if _t >= dur + 0.4:
		queue_free()
		return
	if _t > dur:
		if boom > 0.0:
			_explode()
		return
	_tick -= dt
	var bite := _tick <= 0.0
	if bite:
		_tick = 0.5
	for o in feid.foes():
		var v := Vector2(global_position.x - o.global_position.x, (global_position.y - o.global_position.y) / TILT)
		var d := v.length()
		if d > R:
			continue
		if bite:
			feid.hit(o, dps * 0.5, Vector2.ZERO, 0.0, true)
		if feid.movable(o, level) and d > 8.0:
			var sp := (70.0 + 170.0 * (1.0 - d / R)) * pull
			var step := minf(d - 6.0, sp * dt)
			var q: Vector2 = o.global_position + Vector2(v.x / d * step, v.y / d * step * TILT)
			if not AbilityWorld.blocked(o, q):
				o.global_position = q
			o.kx *= 0.8
			o.ky *= 0.8
	if randf() < dt * 30.0:
		var an := randf() * TAU
		var r := R * randf_range(0.6, 1.0)
		SpellFx.burst(feid.caster.world(), global_position + Vector2(cos(an) * r, sin(an) * r * TILT), FeidPassives.COLORS, 1, 25.0, 30.0)

## Singularity: one blast when the hole closes.
func _explode() -> void:
	var n := boom
	boom = 0.0
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, global_position) <= boom_r:
			feid.hit(o, n, AbilityWorld.toward(global_position, o.global_position))
	SpellFx.ring(get_parent(), global_position, boom_r, 0.35, Color("aa96ff"))
	Snd.play("boom", global_position)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var sc := _t / 0.3 if _t < 0.3 else (maxf(0.0, 1.0 - (_t - dur) / 0.4) if _t > dur else 1.0)
	if sc <= 0.01:
		return
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	for k in 24:
		var an := TAU * k / 24.0 - t * 0.3
		_batch.draw_arc(Vector2.ZERO, R, an, an + 0.1, 4, Color(155 / 255.0, 124 / 255.0, 240 / 255.0, 0.35 * sc), 2.0)
	if follow:
		_armor_ring(t, sc)
		return
	var c := Vector2(0, -34)
	_batch.draw_set_transform(c, 0, Vector2(sc, sc))
	_batch.draw_circle(Vector2.ZERO, 36.0, Color(120 / 255.0, 90 / 255.0, 220 / 255.0, 0.25))
	for k in 2:
		_batch.draw_set_transform(c, 0, Vector2(sc, sc * 0.36))
		var col := Color(111 / 255.0, 182 / 255.0, 1.0, 0.9) if k else Color(190 / 255.0, 160 / 255.0, 1.0, 0.95)
		for j in 4:
			var an := _rot * (-1.0 if k else 1.0) + k + j * PI / 2.0
			_batch.draw_arc(Vector2.ZERO, 34.0 - k * 6, an, an + 1.0, 10, col, 4.0)
	_batch.draw_set_transform(c, 0, Vector2(sc, sc))
	_batch.draw_circle(Vector2.ZERO, 19.0 + sin(t * 8.0) * 1.2, Color("05030a"))
	_batch.draw_arc(Vector2.ZERO, 19.0 + sin(t * 8.0) * 1.2, 0, TAU, 32, Color(200 / 255.0, 180 / 255.0, 1.0, 0.8), 2.0, true)

## Moving Void: a hollow black aura around whoever it follows, so the body stays in full view.
func _armor_ring(t: float, sc: float) -> void:
	_batch.draw_set_transform(Vector2(0, -28), 0, Vector2(sc, sc * 1.3))
	var r := 31.0 + sin(t * 6.0) * 1.2
	_batch.draw_arc(Vector2.ZERO, r + 3.0, 0, TAU, 40, Color(120 / 255.0, 90 / 255.0, 220 / 255.0, 0.28), 8.0, true)
	_batch.draw_arc(Vector2.ZERO, r, 0, TAU, 40, Color("05030a"), 5.0, true)
	for j in 4:
		var an := _rot + j * PI / 2.0
		_batch.draw_arc(Vector2.ZERO, r + 4.0, an, an + 0.7, 8, Color(190 / 255.0, 160 / 255.0, 1.0, 0.9), 2.0, true)
