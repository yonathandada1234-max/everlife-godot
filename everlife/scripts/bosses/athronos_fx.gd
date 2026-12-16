class_name AthronosFx
extends Node2D
## What the Reaper leaves and throws: the warnings on the ground, patches of purple fire, the bombs and
## their blasts (web RKF, RKBM, RKEX, drawRKTele). Lives on the boss but draws in world places.

const TILT := 0.78

class Flame extends Node2D:
	var r := 30.0
	var life := 4.0
	var max_life := 4.0
	var harm := true
	var ph := 0.0

	func _ready() -> void:
		add_to_group("reaper_flames")
		add_to_group("reaper_lights")

	func reaper_lights(add: Callable) -> void:
		add.call(global_position + Vector2(0, -12), 95.0, 0.8 * minf(1.0, life))

	func _physics_process(dt: float) -> void:
		if DialogBox.is_open:
			return
		life -= dt
		if life <= 0.0:
			queue_free()
			return
		if not harm or life >= max_life - 0.12:
			return
		for p in get_tree().get_nodes_in_group("players"):
			if p.state.hp > 0 and p.dash <= 0.0 and Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT).length() < r:
				if p.inv <= 0.0:
					p.take_damage(Vector2.ZERO, 0.0, 0.6)
				Afflictions.of(p).ignite(2.5)
		if Engine.get_physics_frames() % 6 != 0:
			return
		for a in Allies.living(get_tree()):   # summons burn too, once a second like the player
			if Vector2(a.global_position.x - global_position.x, (a.global_position.y - global_position.y) / TILT).length() < r and FeidPassives.now_s() >= float(a.get_meta("burn_at", 0.0)):
				a.set_meta("burn_at", FeidPassives.now_s() + 1.0)
				Allies.hurt(a, Vector2.ZERO, 0.6)

	func _process(_dt: float) -> void:
		if (Engine.get_process_frames() + get_index()) % 2 == 0:   # flicker at half rate
			queue_redraw()

	var _batch: Object = self

	func _draw() -> void:
		_batch = DrawBatch.new(self)
		_paint()
		_batch.flush()
		_batch = self

	func _paint() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		var a := minf(1.0, minf(life / 0.6, (max_life - life) / 0.2 + 0.2))
		_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
		_batch.draw_circle(Vector2.ZERO, r, Color(Color("2a0f4a"), a * 0.45))
		_batch.draw_set_transform(Vector2.ZERO)
		var batch := ReaperArt.Flames.new()
		for i in 4:
			var at := Vector2((i - 1.5) * r * 0.45, sin(i * 2.3 + ph) * r * 0.25)
			batch.add(at.x, at.y, (26.0 if harm else 20.0) + sin(t * 5.0 + i + ph) * 5.0, r * 0.28, t, i * 1.9 + ph, a)
		batch.draw(self)

## Bombs in flight, above everything that stands.
class BombSky extends Node2D:
	var fx: Node

	func _ready() -> void:
		top_level = true
		z_index = 1500

	func _process(_dt: float) -> void:
		queue_redraw()

	var _batch: Object = self

	func _draw() -> void:
		_batch = DrawBatch.new(self)
		_paint()
		_batch.flush()
		_batch = self

	func _paint() -> void:
		var t := Time.get_ticks_msec() / 1000.0
		for b in fx.bombs:
			var at: Vector2 = fx.bomb_at(b)
			for ring in [[34.0, Color(110 / 255.0, 30 / 255.0, 1.0, 0.22)], [21.0, Color(170 / 255.0, 90 / 255.0, 1.0, 0.55)], [10.0, Color(240 / 255.0, 220 / 255.0, 1.0, 0.95)]]:
				_batch.draw_circle(at, ring[0], ring[1])
			ReaperArt.flames(_batch, at.x, at.y + 5.0, 30.0, 9.0, t, b["to"].x * 0.01, 0.95)

var boss: Athronos
var bombs: Array = []
var blasts: Array = []
var _ground := Node2D.new()

func _ready() -> void:
	add_to_group("reaper_lights")
	_ground.top_level = true
	_ground.z_index = -2
	_ground.draw.connect(_draw_ground)
	add_child(_ground)
	var sky := BombSky.new()
	sky.fx = self
	add_child(sky)

func clear() -> void:
	bombs.clear()
	blasts.clear()
	if is_inside_tree():
		get_tree().call_group("reaper_flames", "queue_free")

func fire(at: Vector2, r: float, life: float, harm: bool) -> void:
	var all := get_tree().get_nodes_in_group("reaper_flames")
	if all.size() > 40:
		all[0].queue_free()
	var f := Flame.new()
	f.r = r
	f.life = life
	f.max_life = life
	f.harm = harm
	f.ph = randf() * 6.0
	f.position = at
	boss.get_parent().add_child(f)

func bomb(a: Vector2, b: Vector2, dur: float, radius: float) -> void:
	bombs.append({"from": a, "to": b, "t": 0.0, "dur": dur, "r": radius})

func blast(at: Vector2, radius: float, life: float) -> void:
	blasts.append({"at": at, "r": radius, "life": life})

func bomb_at(b: Dictionary) -> Vector2:
	var k := minf(1.0, b["t"] / b["dur"])
	var p: Vector2 = b["from"].lerp(b["to"], k)
	return p + Vector2(0, -sin(k * PI) * 150.0)

func reaper_lights(add: Callable) -> void:
	for b in bombs:
		add.call(bomb_at(b), 130.0, 0.85)
	for e in blasts:
		add.call(e["at"], 180.0, minf(1.0, 0.9 * e["life"] * 2.0))

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	for i in range(bombs.size() - 1, -1, -1):
		var b: Dictionary = bombs[i]
		b["t"] += dt
		if b["t"] >= b["dur"]:
			bombs.remove_at(i)
			boss.explode(b["to"], b["r"])
	for i in range(blasts.size() - 1, -1, -1):
		blasts[i]["life"] -= dt
		if blasts[i]["life"] <= 0.0:
			blasts.remove_at(i)

func _process(_dt: float) -> void:
	_ground.queue_redraw()

func _circle(at: Vector2, r: float, fill: Color, edge: Color, dashed: bool) -> void:
	_ground.draw_set_transform(at, 0, Vector2(1, TILT))
	_ground.draw_circle(Vector2.ZERO, r, fill)
	if dashed:
		var n := int(r / 6.0) + 8
		for i in n:
			_ground.draw_arc(Vector2.ZERO, r, TAU * i / n, TAU * (i + 0.6) / n, 4, edge, 2.5)
	else:
		_ground.draw_arc(Vector2.ZERO, r, 0, TAU, 48, edge, 2.5)
	_ground.draw_set_transform(Vector2.ZERO)

func _sector(at: Vector2, r: float, a0: float, a1: float, fill: Color, inner := 0.0) -> void:
	var pts := PackedVector2Array()
	for i in 17:
		pts.append(Vector2.from_angle(lerpf(a0, a1, i / 16.0)) * r)
	if inner > 0.0:
		for i in 17:
			pts.append(Vector2.from_angle(lerpf(a1, a0, i / 16.0)) * inner)
	else:
		pts.append(Vector2.ZERO)
	_ground.draw_set_transform(at, 0, Vector2(1, TILT))
	if absf(a1 - a0) > 0.05:
		_ground.draw_colored_polygon(pts, fill)
	_ground.draw_set_transform(Vector2.ZERO)

## Web drawRKTele.
func _draw_ground() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var o := boss
	var sp := 0.8 if o.hp < o.max_hp * 0.5 else 1.0
	var at := o.global_position
	var a := atan2(o.ay, o.ax)
	if o.st == "sw":
		var k := 1.0 - maxf(0.0, o.st_t) / (0.6 * sp)
		_sector(at, 190.0, a - 1.25, a + 1.25, Color(160 / 255.0, 90 / 255.0, 1.0, clampf(0.12 + k * 0.3, 0.0, 1.0)))
		var edge := PackedVector2Array([Vector2.ZERO])
		for i in 17:
			edge.append(Vector2.from_angle(a - 1.25 + 2.5 * i / 16.0) * 190.0)
		edge.append(Vector2.ZERO)
		_ground.draw_set_transform(at, 0, Vector2(1, TILT))
		_ground.draw_polyline(edge, Color(190 / 255.0, 140 / 255.0, 1.0, 0.85), 2.5)
		_ground.draw_set_transform(Vector2.ZERO)
	elif o.st == "ss":
		var k := minf(1.0, 1.0 - o.st_t / 0.24)
		_sector(at, 190.0, a - 1.25, a - 1.25 + 2.5 * minf(1.0, k * 1.3), Color(176 / 255.0, 110 / 255.0, 1.0, maxf(0.0, 0.5 * (1.0 - k * 0.6))), 70.0)
	elif o.st == "aim":
		var lock := o.st_t < 0.26 * sp
		var k := 1.0 - maxf(0.0, o.st_t) / (0.72 * sp)
		var fill := Color(200 / 255.0, 120 / 255.0, 1.0, 0.3 + sin(t * 40.0) * 0.1) if lock else Color(160 / 255.0, 90 / 255.0, 1.0, clampf(0.08 + k * 0.2, 0.0, 1.0))
		var edge := Color(230 / 255.0, 190 / 255.0, 1.0, 0.95) if lock else Color(190 / 255.0, 140 / 255.0, 1.0, 0.75)
		_ground.draw_set_transform_matrix(Transform2D(0.0, Vector2(1, TILT), 0.0, at) * Transform2D(a, Vector2.ZERO))
		_ground.draw_rect(Rect2(0, -24, o.reach_len, 48), fill)
		_ground.draw_rect(Rect2(0, -24, o.reach_len, 48), edge, false, 2.5)
		if lock:
			_ground.draw_line(Vector2.ZERO, Vector2(o.reach_len, 0), edge, 1.5)
		_ground.draw_set_transform(Vector2.ZERO)
	elif o.st == "tw":
		var p: Node2D = o._boss_t if o.on and is_instance_valid(o._boss_t) else o.nearest_player()   # where the bomb will land
		if p:
			_circle(p.global_position, 95.0, Color(0, 0, 0, 0), Color(190 / 255.0, 140 / 255.0, 1.0, 0.5), true)
	if o.st == "hov" or o.st == "dive":
		var lock := o.st == "dive" or o.st_t < 0.32
		var k := 1.0 if o.st == "dive" else 1.0 - o.st_t / 0.75
		var fill := Color(200 / 255.0, 120 / 255.0, 1.0, 0.3 + sin(t * 40.0) * 0.1) if lock else Color(160 / 255.0, 90 / 255.0, 1.0, clampf(0.1 + k * 0.25, 0.0, 1.0))
		_circle(o.aim, 115.0 * (1.0 if lock else 0.4 + k * 0.6), fill, Color(230 / 255.0, 190 / 255.0, 1.0, 0.95) if lock else Color(190 / 255.0, 140 / 255.0, 1.0, 0.8), not lock)
	for b in bombs:
		var k := minf(1.0, b["t"] / b["dur"])
		_circle(b["to"], b["r"] * (0.3 + k * 0.7), Color(160 / 255.0, 90 / 255.0, 1.0, 0.12 + k * 0.3), Color(0, 0, 0, 0), false)
		_circle(b["to"], b["r"], Color(0, 0, 0, 0), Color(210 / 255.0, 170 / 255.0, 1.0, 0.9), true)
	for e in blasts:
		var k: float = 1.0 - e["life"] / 0.5
		var al := clampf(1.0 - k, 0.0, 1.0)
		_ground.draw_set_transform(e["at"], 0, Vector2(1, TILT))
		_ground.draw_circle(Vector2.ZERO, e["r"] * maxf(0.1, 0.5 + k * 0.6), Color(170 / 255.0, 100 / 255.0, 1.0, 0.4 * al))
		_ground.draw_arc(Vector2.ZERO, e["r"] * maxf(0.1, 0.6 + k * 0.55), 0, TAU, 48, Color(Color("d8b8ff"), al), 6.0 * al + 1.0)
		_ground.draw_set_transform(Vector2.ZERO)
