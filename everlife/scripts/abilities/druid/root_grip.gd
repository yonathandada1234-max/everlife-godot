class_name RootGrip
extends Node2D
## Roots around one enemy (web updRoots, drawRootFx). ph: "grab" then "under" (small enemy dragged below),
## "big" (holds a large one), "web" (holds a neighbour).

const INK := Color("2e2418")

var powers: DruidPowers
var foe: Node
var ph := "grab"
var t := 1.0
var total := 1.0
var dps := 0.0
var lifesteal := 0.0   # Life Drain
var damage := 0.0      # Devouring Earth: one blow to all within R
var R := 0.0
var _tick := 0.5

func _end() -> void:
	powers.roots.erase(self)
	queue_free()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if ph == "devour":
		t -= dt
		if t <= 0.0 and damage > 0.0:
			_erupt()
		if t < -0.35:
			_end()
			return
		queue_redraw()
		return
	if not is_instance_valid(foe):
		queue_free()
		return
	t -= dt
	if ph == "big" or ph == "web":
		if foe.hp <= 0 or t <= 0.0:
			_end()
			return
		if dps > 0.0:
			_tick -= dt
			if _tick <= 0.0:
				_tick = 0.5
				_hurt(maxi(1, int(roundf(dps * 0.5))))
		global_position = foe.global_position
	elif ph == "grab":
		if foe.hp <= 0:
			_end()
			return
		global_position = foe.global_position
		if t <= total - DruidPowers.num("root", "grab"):
			ph = "under"
			_tick = 0.5
			foe.status.psn = 0.0
			foe.go_under()
			SpellFx.burst(powers.caster.world(), global_position, SpellFx.DIRT, 14)
	else:
		_under(dt)
	queue_redraw()

func _under(dt: float) -> void:
	if not foe.status.under:
		_end()
		return
	if not powers.player.is_alive():
		foe.surface()
		_end()
		return
	_tick -= dt
	if _tick <= 0.0:
		_tick = 0.5
		var n := maxi(1, int(roundf(dps * 0.5)))
		powers.text(global_position + Vector2(randf_range(-6, 6), 0), 20.0, "-%d" % n, "c9a46a", 0.7)
		if foe.hp - n <= 0:
			foe.surface()
			_hurt(n)
			SpellFx.burst(powers.caster.world(), global_position, SpellFx.DIRT, 20)
			_end()
			return
		_hurt(n)
	if t <= 0.0:
		foe.surface()
		foe.status.slow_t = maxf(foe.status.slow_t, 0.8)
		SpellFx.burst(powers.caster.world(), global_position, SpellFx.DIRT, 16)
		_end()

## Life Drain heals from what was really taken (never from overkill).
func _hurt(n: int) -> void:
	var before: float = foe.hp
	foe.magic_hit(maxi(1, int(roundf(n * foe.status.taken()))), Vector2.ZERO, 0.0, powers.player, true)
	foe.soft_hit = 2
	if lifesteal > 0.0:
		powers.heal((before - maxf(0.0, foe.hp)) * lifesteal, "b9f08a")

func _erupt() -> void:
	for o in powers.foes():
		if AbilityWorld.dist(o.global_position, global_position) < R + (20.0 if o.is_big() else 0.0):
			powers.hit(o, damage, AbilityWorld.toward(global_position, o.global_position), 0.0)
	damage = 0.0
	Snd.play("rock", global_position, true)
	SpellFx.burst(powers.caster.world(), global_position, SpellFx.DIRT, 22)

func _curl(base: Vector2, h: float, ang: float, p: float, w: float) -> void:
	if p <= 0.0:
		return
	var tip := base + Vector2(cos(ang) * h * 0.55 * p, -h * p)
	var mid := base + Vector2(cos(ang) * h * 0.9, -h * 0.45 * p)
	var pts := PackedVector2Array()
	for i in 11:
		var k := i / 10.0
		pts.append(base.lerp(mid, k).lerp(mid.lerp(tip, k), k))
	_batch.draw_polyline(pts, INK, w + 3.2, true)
	_batch.draw_polyline(pts, Color("7a5634"), w, true)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var ts := Time.get_ticks_msec()
	if ph == "devour":
		var up := clampf(1.0 - t / maxf(total, 0.01), 0.0, 1.0)
		modulate.a = clampf((t + 0.35) / 0.35, 0.0, 1.0)
		_batch.draw_set_transform(Vector2(0, 2), 0, Vector2(1, 0.78))
		_batch.draw_circle(Vector2.ZERO, R, Color(70 / 255.0, 50 / 255.0, 30 / 255.0, 0.3))
		_batch.draw_set_transform(Vector2.ZERO)
		if t <= 0.0:
			for k in 11:
				var an := k / 11.0 * TAU + 0.3
				var d := R * (0.45 if k % 2 else 0.85)
				_curl(Vector2(cos(an) * d, sin(an) * d * 0.78 + 2.0), 34.0 + 10.0 * sin(k * 2.1), an + PI * 0.85, up, 4.5)
		return
	if ph == "under":
		var q := Vector2(sin(ts / 60.0) * 1.5, 0)
		_batch.draw_set_transform(q, 0, Vector2(1, 8.0 / 24.0))
		_batch.draw_circle(Vector2.ZERO, 24.0, INK)
		_batch.draw_circle(Vector2.ZERO, 21.6, Color("5a4330"))
		_batch.draw_set_transform(q)
		for k in 4:
			var an := k * 1.6 + ts / 500.0
			_curl(Vector2(cos(an) * 16.0, sin(an) * 4.0), 16.0 + sin(ts / 140.0 + k) * 5.0, an + 1.6, 1.0, 3.0)
		return
	var big := ph != "grab"
	var p := minf(1.0, (total - t) / 0.3)
	var R := (26.0 if foe.is_big() else 16.0) if big else 16.0
	var H := 32.0 if foe.is_big() else 30.0
	modulate.a = clampf(t / 0.35, 0.0, 1.0)
	_batch.draw_set_transform(Vector2(0, 2), 0, Vector2(1, 0.34))
	_batch.draw_circle(Vector2.ZERO, R + 8.0, Color(70 / 255.0, 50 / 255.0, 30 / 255.0, 0.35))
	_batch.draw_set_transform(Vector2.ZERO)
	var n := 7 if big else 5
	for k in n:
		var an := float(k) / n * TAU + 0.3
		_curl(Vector2(cos(an) * R, sin(an) * R * 0.34 + 2.0), H * (0.75 + 0.25 * sin(k * 2.1)), an + PI * 0.85, p, 4.5 if big else 3.6)
