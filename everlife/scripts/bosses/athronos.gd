class_name Athronos
extends EnemyBase
## The Reaper, boss of Reaper's Gate (web RK, rkTick, rk2Move). Sits on a ruin and wakes when a player comes
## close. If he was beaten once and the player dies again, he returns stronger and with new attacks.
## Drawing: athronos_art.gd. Fire, bombs and warnings: athronos_fx.gd. Numbers: data/enemies.json.

const PURPLE := [Color("b07cff"), Color("e3cbff"), Color("7c4fd6")]

var story: StoryState
var z := 0.0              # height above the ground
var on := false           # awake and fighting
var st_t := 0.0
var bcd := 5.0            # until he may take a ghost
var fcd := 0.0            # until he may fly again
var ncd := 2.5            # until a round-two move
var aim := Vector2.ZERO   # the marked spot (web lx, ly)
var reach_len := 300.0    # thrust length
var lance := 0.0
var struck := false
var shots := 0
var last := ""
var prey: Node2D          # the ghost he is taking
var prey_at := Vector2.ZERO
var orb := Vector2.INF
var orb_from := Vector2.ZERO
var tip := Vector2.INF    # where the trident's head is (set by the drawing)
var speak := -1.0         # seconds since he began speaking
var die_t := 0.0
var from := Vector2.ZERO
var from_z := 0.0
var fx: AthronosFx
var _drawn := 0           # when the drawing was last rebuilt (msec)

static func n(key: String) -> float:
	return float(EnemyData.of("athronos")[key])

static func ruin() -> Vector2:
	var r: Dictionary = ReaperLayout.data()["ruin"]
	return Vector2(Reaper.X0 + r["x"], r["y"])

static func ledge() -> float:
	return ReaperLayout.data()["ruin"]["ht"]

func seat() -> Vector2:
	return ruin() - Vector2(0, ReaperLayout.data()["ruin"]["d"] / 2.0)

func twice() -> bool:
	return story.reaper_twice

## Damage of every blow of his grows by 15% the second time.
func might() -> float:
	return n("twice_mult") if twice() else 1.0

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

# ---- helpers ----
func _fly(v: Vector2) -> void:
	if Reaper.walk(global_position + Vector2(v.x, 0), true):
		global_position.x += v.x
	if Reaper.walk(global_position + Vector2(0, v.y), true):
		global_position.y += v.y

func _go(state: String, seconds: float) -> void:
	st = state
	st_t = seconds

func purple(at: Vector2, count: int, lift: float) -> void:
	SpellFx.burst(get_parent(), at + Vector2(0, -lift), PURPLE, count, 90.0, 8.0)

func _say(name: String) -> void:
	Snd.cue("athronos", 1 if name == "rk02" else 0)

## A blow that lands on every player for whom `inside` answers true (web allT).
func _blow(inside: Callable, knock: float, mult: float, burn: float, fixed_dir := Vector2.ZERO) -> bool:
	var landed := false
	for p in get_tree().get_nodes_in_group("players"):
		var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
		if p.state.hp <= 0 or not inside.call(v):
			continue
		landed = true
		var before: float = p.state.hp
		p.take_damage(fixed_dir if fixed_dir != Vector2.ZERO else v.normalized(), knock, mult * might())
		if p.state.hp < before and burn > 0.0:
			var a := Afflictions.of(p)
			a.burn_hit = n("twice_burn") if twice() else 6.0
			a.ignite(burn)
	Allies.hurt_area(get_tree(), global_position, func(at): return inside.call(Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT)), mult * might() * 0.9)
	return landed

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
