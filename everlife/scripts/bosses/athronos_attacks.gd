class_name AthronosAttacks
extends AthronosBase
## All of the Reaper's moves: prowl, slash, thrust, hurl, dive and the round-two moves (web rkTick / rk2Move).
## The fight itself (waking, hits, death, the main loop) is in athronos.gd.

func _prowl(dt: float, dx: float, dy: float, d: float, rage: bool, sp: float) -> void:
	fs = 1.0 if dx > 0 else -1.0
	cd -= dt
	bcd -= dt
	fcd -= dt
	if d > 150.0:
		var v := (128.0 if rage else 105.0) * (1.61 if twice() else 1.0)
		_fly(Vector2(dx / d, dy / d * TILT) * v * dt)
	elif d < 85.0:
		_fly(Vector2(-dx / d, -dy / d * TILT) * 60.0 * dt)
	if bcd <= 0.0:
		var near: Node2D = null
		var best := 200.0
		for g in get_tree().get_nodes_in_group("ghosts"):
			if g.hp > 0 and _dist(g.global_position) < best:
				best = _dist(g.global_position)
				near = g
		if near:
			_go("grab", 0.45)
			prey = near
			prey_at = near.global_position
			bcd = 11.0
			fs = 1.0 if near.global_position.x > global_position.x else -1.0
			Snd.play("ward", near.global_position)
			return
	if twice() and _returned_choice(dt, dx, d):
		return
	if (rage or twice()) and cd <= 0.0 and fcd <= 0.0 and d < 520.0 and randf() < 0.5:
		_go("up", 0.65)
		fcd = 7.0
		Snd.play("ward", global_position)
		Snd.play("dash", global_position)
		return
	if cd > 0.0:
		return
	var a := ""
	if d < 230.0:
		a = "sw" if randf() < 0.58 else "aim"
	elif d < 440.0:
		a = "aim" if randf() < 0.75 else "sw"
	if a != "" and a == last and randf() < 0.5:
		a = "aim" if a == "sw" else "sw"
	if a == "sw":
		last = a
		_go("sw", 0.6 * sp)
		ax = dx / d
		ay = dy / d
	elif a == "aim":
		last = a
		_go("aim", 0.72 * sp)
		aim = global_position + Vector2(dx, dy * TILT)

# ---- attack 1: a wide trident slash that leaves purple fire on the ground ----
func _slash_wind(dt: float, dx: float, dy: float, d: float, sp: float) -> void:
	st_t -= dt
	if st_t > 0.2 * sp:
		ax = dx / d
		ay = dy / d
	fs = 1.0 if ax > 0 else -1.0
	if st_t <= 0.0:
		_go("ss", 0.24)
		struck = false
		Snd.play("ysw", global_position)
		Snd.play("fire", global_position)
		ScreenFx.shake(6.0)

func _slash(dt: float, sp: float) -> void:
	st_t -= dt
	if not struck and st_t < 0.14:
		struck = true
		var a0 := atan2(ay, ax)
		_blow(func(v: Vector2): return v.length() < 190.0 and absf(angle_difference(v.angle(), a0)) < 1.25, 70.0, 3.2, 3.0)
		ScreenFx.shake(7.0)
		for i in 7:
			var a := a0 - 1.1 + i * 0.367
			var r := 100.0 + (i % 2) * 60.0
			fx.fire(global_position + Vector2(cos(a) * r, sin(a) * r * TILT), 30.0, 4.5, true)
	if st_t <= 0.0:
		_go("rec", 0.55 * sp)

# ---- attack 2: aim at the player, lock the spot, then a fast narrow thrust ----
func _thrust_aim(dt: float, p: Node2D, sp: float) -> void:
	st_t -= dt
	if st_t > 0.26 * sp:
		aim = p.global_position
	var e := Vector2(aim.x - global_position.x, (aim.y - global_position.y) / TILT)
	var u := e.normalized()
	ax = u.x
	ay = u.y
	fs = 1.0 if ax > 0 else -1.0
	reach_len = clampf(e.length() + 50.0, 220.0, 380.0)
	if st_t <= 0.0:
		_go("thr", 0.17)
		lance = 0.0
		struck = false
		Snd.play("hthrow", global_position)
		Snd.play("fire", global_position)
		ScreenFx.shake(5.0)

func _thrust(dt: float, sp: float) -> void:
	st_t -= dt
	var k := minf(1.0, 1.0 - st_t / 0.17)
	_fly(Vector2(ax, ay * TILT) * 420.0 * dt)
	lance = minf(1.0, k * 1.5) * reach_len
	if not struck:
		var u := Vector2(ax, ay)
		struck = _blow(func(v: Vector2):
			var along := v.dot(u)
			return along > -10.0 and along < lance + 18.0 and absf(v.cross(u)) < 30.0, 60.0, 4.0, 2.0, u)
	if st_t <= 0.0:
		_go("rec", 0.6 * sp)
		ScreenFx.shake(4.0)

func _recover(dt: float, rage: bool, sp: float) -> void:
	st_t -= dt
	lance = maxf(0.0, lance - dt * 900.0)
	if st_t <= 0.0:
		st = "move"
		cd = ((0.35 if rage else 0.6) + randf() * 0.4) * (0.57 if twice() else 1.0)
		lance = 0.0

# ---- attack 3: take a nearby ghost, draw its energy in and hurl it as a purple fire bomb ----
func _hurl(dt: float, p: Node2D, dx: float, sp: float) -> void:
	st_t -= dt
	var head := tip if tip != Vector2.INF else global_position + Vector2(0, -180)
	match st:
		"grab":
			if not is_instance_valid(prey) or prey.hp <= 0:
				st = "move"
				cd = 0.4
				return
			prey.global_position = prey_at
			prey.kx = 0.0
			prey.ky = 0.0
			prey.fl = 0.1
			if st_t <= 0.0:
				purple(prey_at, 30, 40.0)
				Snd.play("shade", prey_at, true)
				ScreenFx.shake(5.0)
				prey.mark_rewarded()
				prey.burst_done = true
				HitFx.forget(prey)
				prey.hp = 0
				prey.dead = 60.0
				orb_from = prey_at + Vector2(0, -55)
				orb = orb_from
				_go("soak", 0.45)
		"soak":
			fs = 1.0 if dx > 0 else -1.0
			var k := minf(1.0, 1.0 - st_t / 0.45)
			orb = orb_from.lerp(head, k) + Vector2(0, -sin(k * PI) * 40.0)
			if st_t <= 0.0:
				_go("tw", 0.48 * sp)
		"tw":
			fs = 1.0 if dx > 0 else -1.0
			orb = head
			if st_t <= 0.0:
				fx.bomb(head, p.global_position, 0.8, 95.0)
				orb = Vector2.INF
				_go("rec", 0.45 * sp)
				Snd.play("fire", global_position)
				Snd.play("hthrow", global_position)

## A bomb of his has landed.
func explode(at: Vector2, radius: float) -> void:
	ScreenFx.shake(10.0)
	Snd.play("boom", at, true)
	Snd.play("fimp", at, true)
	purple(at, 36, 10.0)
	fx.blast(at, radius, 0.5)
	Allies.hurt_area(get_tree(), at, func(q): return Vector2(q.x - at.x, (q.y - at.y) / TILT).length() < radius, 2.4)
	for p in get_tree().get_nodes_in_group("players"):
		var v := Vector2(p.global_position.x - at.x, (p.global_position.y - at.y) / TILT)
		if v.length() < radius and p.state.hp > 0:
			var before: float = p.state.hp
			p.take_damage(v.normalized(), 64.0, 3.0 * might())
			if p.state.hp < before:
				Afflictions.of(p).ignite(3.0)
	for i in 6:
		var a := i / 5.0 * 6.283 + randf() * 0.6
		var r := 38.0 + randf() * 34.0 if i else 0.0
		fx.fire(at + Vector2(cos(a) * r, sin(a) * r * TILT), 30.0, 4.2 + randf(), true)

# ---- attack 4 (below half health): fly up, mark the spot, dive and drive the trident into the ground ----
func _dive(dt: float, p: Node2D, dx: float) -> void:
	st_t -= dt
	match st:
		"up":
			var k := minf(1.0, 1.0 - st_t / 0.65)
			z = sin(k * PI / 2.0) * 230.0
			fs = 1.0 if dx > 0 else -1.0
			if randf() < dt * 40.0:
				purple(global_position + Vector2((randf() - 0.5) * 40.0, 0), 1, z + 20.0)
			if st_t <= 0.0:
				_go("hov", 0.75)
				aim = p.global_position
		"hov":
			fs = 1.0 if dx > 0 else -1.0
			z = 230.0 + sin(st_t * 12.0) * 4.0
			if st_t > 0.32:
				aim = p.global_position
			if st_t <= 0.0:
				_go("dive", 0.24)
				from = global_position
				if not Reaper.walk(aim, true):
					aim = global_position
				Snd.play("dash", global_position)
		"dive":
			var k := minf(1.0, 1.0 - st_t / 0.24)
			var e := k * k
			global_position = from.lerp(aim, e)
			z = 230.0 * (1.0 - e)
			if st_t <= 0.0:
				z = 0.0
				global_position = aim
				_go("stuck", 1.0)
				ScreenFx.shake(15.0)
				Snd.play("boom", global_position, true)
				Snd.play("fimp", global_position, true)
				Snd.play("hsmash", global_position, true)
				purple(global_position, 46, 10.0)
				fx.blast(global_position, 115.0, 0.55)
				_blow(func(v: Vector2): return v.length() < 115.0, 80.0, 3.6, 3.0)
				fx.fire(global_position + Vector2(0, 6), 30.0, 4.0, true)
				for i in 8:
					var a := i / 8.0 * 6.283 + randf() * 0.3
					var r := 70.0 + (i % 2) * 40.0
					fx.fire(global_position + Vector2(cos(a) * r, sin(a) * r * TILT), 28.0, 4.0 + randf(), true)
		"stuck":
			if st_t <= 0.0:
				st = "move"
				cd = 0.45

# ---- the returned Reaper (web rk2.js): spin, shadow step, soul rain ----
func _returned_choice(dt: float, dx: float, d: float) -> bool:
	ncd -= dt
	if cd > 0.0 or ncd > 0.0 or randf() < 0.45:
		return false
	var a := ""
	if d < 210.0:
		a = "spw" if randf() < 0.6 else "tpo"
	elif d < 620.0:
		a = "rn" if randf() < 0.55 else "tpo"
	else:
		return false
	ncd = 3.5 + randf() * 2.0
	st = a
	fs = 1.0 if dx > 0 else -1.0
	if a == "spw":
		st_t = 0.55
		Snd.play("ward", global_position)
	elif a == "tpo":
		st_t = 0.38
		Snd.play("shade", global_position, true)
		purple(global_position, 20, 40.0)
	else:
		st_t = 0.6
		shots = 0
		Snd.play("ward", global_position)
	return true

func _returned_move(dt: float, p: Node2D, dx: float, dy: float, d: float, sp: float) -> void:
	st_t -= dt
	match st:
		"spw":
			fs = 1.0 if sin(st_t * 30.0) > 0 else -1.0
			if randf() < dt * 50.0:
				purple(global_position + Vector2((randf() - 0.5) * 150.0, (randf() - 0.5) * 60.0), 1, 20.0)
			if st_t <= 0.0:
				_go("spn", 0.3)
				Snd.play("ysw", global_position)
				Snd.play("fire", global_position)
				ScreenFx.shake(9.0)
				fx.blast(global_position, 175.0, 0.5)
				_blow(func(v: Vector2): return v.length() < 175.0, 75.0, 3.2, 3.0)
				for i in 10:
					var a := i / 10.0 * 6.283
					var r := 125.0 + (i % 2) * 35.0
					fx.fire(global_position + Vector2(cos(a) * r, sin(a) * r * TILT), 26.0, 3.8, true)
		"spn":
			fs = 1.0 if sin(st_t * 40.0) > 0 else -1.0
			if st_t <= 0.0:
				_go("rec", 0.5 * sp)
		"tpo":
			if randf() < dt * 40.0:
				purple(global_position + Vector2((randf() - 0.5) * 50.0, 0), 1, 20.0 + randf() * 120.0)
			if st_t > 0.0:
				return
			var face: Vector2 = p.facing if p is Player else nearest_player().facing
			var at := p.global_position - Vector2(face.x, face.y * TILT) * 120.0
			if not Reaper.walk(at, true):
				at = p.global_position + Vector2(global_position.x - p.global_position.x, global_position.y - p.global_position.y) / d * 120.0
			if Reaper.walk(at, true):
				purple(global_position, 26, 30.0)
				global_position = at
				purple(global_position, 26, 30.0)
				Snd.play("shade", global_position, true)
			var e := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT).normalized()
			ax = e.x
			ay = e.y
			fs = 1.0 if ax > 0 else -1.0
			_go("sw", 0.32)
		"rn":
			fs = 1.0 if dx > 0 else -1.0
			if randf() < dt * 30.0:
				purple(global_position + Vector2((randf() - 0.5) * 40.0, 0), 1, 150.0 + randf() * 60.0)
			if st_t <= 0.0:
				var head := tip if tip != Vector2.INF else global_position + Vector2(0, -180)
				var j := 60.0 if shots else 0.0
				fx.bomb(head, p.global_position + Vector2((randf() - 0.5) * 2.0 * j, (randf() - 0.5) * j), 0.7, 70.0)
				Snd.play("hthrow", global_position)
				Snd.play("fire", global_position)
				shots += 1
				if shots >= 4:
					_go("rec", 0.6 * sp)
				else:
					st_t = 0.18

