class_name Athronos
extends AthronosAttacks
## The Reaper, boss of Reaper's Gate (web RK, rkTick, rk2Move). Sits on a ruin and wakes when a player comes
## close. If he was beaten once and the player dies again, he returns stronger and with new attacks.
## Drawing: athronos_art.gd. Fire, bombs and warnings: athronos_fx.gd. Numbers: data/enemies.json.

func _enemy_ready() -> void:
	add_to_group("bosses")
	add_to_group("boss_music")
	add_to_group("reaper_lights")
	collision_layer = 4
	collision_mask = 0
	fx = AthronosFx.new()
	fx.boss = self
	add_child(fx)
	reset()

## Back on his ruin, asleep (web rkReset).
func reset() -> void:
	max_hp = int(round(n("hp") * might()))
	orb = Vector2.INF
	on = false
	speak = -1.0
	if fx:
		fx.clear()
	if story.reaper_dead:
		hp = 0
		st = "gone"
		visible = false
		return
	visible = true
	hp = max_hp
	global_position = seat()
	z = ledge()
	st = "sit"
	st_t = 0.0
	cd = 1.5
	bcd = 5.0
	fcd = 0.0
	ncd = 2.5
	fl = 0.0
	lance = 0.0
	last = ""
	fs = -1.0
	z_index = 1
	status.clear()
	mark_rewarded()
	HitFx.forget(self)

func on_player_respawn() -> void:
	pass   # every arrival resets him (Reaper.reset)

func is_boss() -> bool:
	return true

func is_big() -> bool:
	return true

func xp_value() -> float:
	return n("xp")

func hit_scale() -> float:
	return 2.0

func shot_radius() -> float:
	return 40.0

func shot_lift() -> float:
	return z

func boss_name() -> String:
	return "Athronos"

func bar_on() -> bool:
	return on and hp > 0 and get_tree().get_nodes_in_group("players").any(func(p): return p.state.hp > 0 and Reaper.inside(p.global_position))

func bar_colors() -> Array:
	return [Color("2e1f40"), Color("b07cff")]

func music_track(p: Node2D) -> String:
	var fighting := hp > 0 and st not in ["sit", "gone", "die", "up", "hov", "dive", "stuck", "spw", "spn", "tpo", "rn"]
	return "rk" if fighting and Reaper.inside(p.global_position) else ""

func reaper_lights(add: Callable) -> void:
	if st != "gone":
		add.call(global_position + Vector2(0, -z - 130.0), 260.0, 0.62)

# ---- being hit: never pushed, and untouchable until the roar is over ----
func take_hit(dmg: int, _dir: Vector2) -> void:
	_damage(dmg, false)

func magic_hit(amount: int, _dir: Vector2, _kb: float, who: Node, soft := false) -> void:
	if on and hp > 0:
		last_hit_by = who
	_damage(amount, soft)

func hit_by_rock(amount: float, _dir: Vector2, _is_big: bool) -> void:
	_damage(int(amount), false)

func hit_by_bandit(amount: float, _dir: Vector2, _who: Node) -> void:
	_damage(int(amount), false)

func _damage(amount: int, soft: bool) -> void:
	if hp <= 0 or not on:
		quiet_hit = false
		return
	hp -= amount
	fl = 0.15
	_impact(soft)

func _drop_loot() -> void:
	for j in int(n("luz")):
		DropItem.spawn(get_parent(), global_position + Vector2((j - 2.5) * 16.0, 10.0 + randf_range(-4, 4)), "luz")

func _physics_process(dt: float) -> void:
	if DialogBox.is_open or st == "gone":
		return
	if speak >= 0.0 and speak < 9.0:
		speak += dt
	if st != "die" and hp <= 0:
		_die()
	if st == "die":
		st_t -= dt
		if randf() < dt * 30.0:
			purple(global_position + Vector2((randf() - 0.5) * 70.0, 0), 2, 30.0 + randf() * 110.0)
		if st_t <= 0.0:
			st = "gone"
			visible = false
			get_tree().call_group("passages", "boss_down")
		return
	dt = status_dt(dt)
	fl -= dt
	var p := boss_target(dt) if on else nearest_player()
	if p == null or not Reaper.inside(p.global_position):
		if st != "sit" and st != "move":
			_go("move", 0.0)
			lance = 0.0
			orb = Vector2.INF
		cd = 1.5
		return
	var dx := p.global_position.x - global_position.x
	var dy := (p.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.001)
	var rage := hp < max_hp * 0.5
	var sp := (0.8 if rage else 1.0) * (0.63 if twice() else 1.0)
	if st in ["sit", "rise", "desc", "roar"]:
		_wake(dt, p, dx)
		return
	if d > 1500.0:
		reset()
		return
	match st:
		"move": _prowl(dt, dx, dy, d, rage, sp)
		"sw": _slash_wind(dt, dx, dy, d, sp)
		"ss": _slash(dt, sp)
		"aim": _thrust_aim(dt, p, sp)
		"thr": _thrust(dt, sp)
		"rec": _recover(dt, rage, sp)
		"grab", "soak", "tw": _hurl(dt, p, dx, sp)
		"up", "hov", "dive", "stuck": _dive(dt, p, dx)
		"spw", "spn", "tpo", "rn": _returned_move(dt, p, dx, dy, d, sp)
		_: st = "move"

## The introduction: rise on the roof, float down, roar. No attacks and no damage until it ends.
func _wake(dt: float, p: Node2D, dx: float) -> void:
	fs = 1.0 if dx > 0 else -1.0
	match st:
		"sit":
			var r := ruin()
			if p.state.hp > 0 and Vector2(p.global_position.x - r.x, (p.global_position.y - r.y) / TILT).length() < 360.0:
				_go("rise", 1.4)
				Snd.play("boom", global_position, true)
				ScreenFx.shake(6.0)
				get_tree().call_group("area_titles", "show_title", "Athronos", 0.2)
				speak = 0.0
				_say("rk02" if twice() else "rk01")
		"rise":
			st_t -= dt
			if randf() < dt * 30.0:
				purple(global_position + Vector2((randf() - 0.5) * 60.0, 0), 1, z + 20.0 + randf() * 120.0)
			if st_t <= 0.0:
				_go("desc", 1.5)
				from = global_position
				from_z = z
				Snd.play("ward", global_position)
		"desc":
			st_t -= dt
			var k := minf(1.0, 1.0 - st_t / 1.5)
			var e := k * k * (3.0 - 2.0 * k)
			var land := ruin() + Vector2(0, 125)
			global_position = from.lerp(land, e)
			z = from_z * (1.0 - e) + sin(k * PI) * 50.0
			if st_t <= 0.0:
				z = 0.0
				z_index = 0
				_go("roar", 1.8 if twice() else 4.9)
				ScreenFx.shake(11.0)
				Snd.play("fimp", global_position, true)
				Snd.play("boom", global_position, true)
				purple(global_position, 34, 10.0)
				for i in 7:
					var a := i / 7.0 * 6.283
					fx.fire(global_position + Vector2(cos(a) * 80.0, sin(a) * 80.0 * TILT), 24.0, 1.6, false)
		"roar":
			st_t -= dt
			if st_t <= 0.0:
				st = "move"
				on = true
				cd = 0.9

func _die() -> void:
	on = false
	story.reaper_dead = true
	_go("die", 2.2)
	speak = -1.0
	orb = Vector2.INF
	Snd.voice.stop()
	fx.clear()
	ScreenFx.shake(12.0)
	Snd.play("boom", global_position, true)
	Snd.play("ward", global_position)
	purple(global_position, 44, 60.0)
	SaveManager.request(get_tree())

## The base class gives the kill's rewards from here.
func _process(_dt: float) -> void:
	_check_kill()
	# his many shapes are rebuilt 30 times a second; in fast moves every frame
	var fast := st in ["desc", "ss", "thr", "up", "dive", "spn"]
	if st != "gone" and (fast or Time.get_ticks_msec() - _drawn >= 30) and ViewUtil.near_view(self, global_position + Vector2(0, -z), 420.0):
		_drawn = Time.get_ticks_msec()
		queue_redraw()

func _paint() -> void:
	AthronosArt.draw(_batch, self)
