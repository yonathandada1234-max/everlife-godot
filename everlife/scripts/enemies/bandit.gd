class_name Bandit
extends BanditDialog
## The Bandit (web "BN"): sits at his spot until you come near, talks, may turn hostile.
## Port of updBN()/dmgBN()/hitBN()/openBandit()/drawBandit(). Home (380,1280). 160 HP.


var SPEED: float = EnemyData.of("bandit")["SPEED"]
var HOME_SPEED: float = EnemyData.of("bandit")["HOME_SPEED"]
var did := false
var bn_target: Node2D
var _by_sk := false

func xp_value() -> float:
	return EnemyData.of("bandit")["xp"]

func _enemy_ready() -> void:
	max_hp = EnemyData.of("bandit")["hp"]
	hp = max_hp
	hit_reach = 82.0
	st = "idle"
	cd = 1.0
	fs = 1.0
	add_to_group("bandit")
	add_to_group("interactables")

func _on_hit() -> void:
	pass


## Player melee (web hitBN -> dmgBN(angle, 260) with the player's damage): he turns hostile.
func take_hit(dmg: int, dir: Vector2) -> void:
	bandit_damage(dir.angle(), 260.0, float(dmg), false)

func hit_kind() -> String:
	return "blood"

func hit_sound() -> String:
	return "flesh"

func is_boss() -> bool:
	return true

func is_big() -> bool:
	return true   # web isBoss(BN)

## Ability and summon damage: he turns hostile (web hitFoe -> dmgBN).
func magic_hit(n: int, dir: Vector2, kb: float, who: Node, soft := false) -> void:
	if hp <= 0:
		return
	last_hit_by = who
	bandit_damage(dir.angle(), 0.0 if soft else (kb if kb >= 0.0 else 200.0), float(n), false)

## A rolling stone hits the bandit (web dmgBN(angle,320,n)): he turns hostile.
func hit_by_rock(n: float, dir: Vector2, _is_big: bool) -> void:
	bandit_damage(dir.angle(), 320.0, n, false)

## web dmgBN(a,k,amt,sk): sk=true means the damage came from skeletons (no hostility change).
func bandit_damage(a: float, k: float, amt: float, sk: bool) -> void:
	if hp <= 0:
		return
	hp -= int(amt)
	fl = 0.15
	_impact(k == 0.0)
	if sk:
		_by_sk = true
		last_hit_by = null
	else:
		hostile = true
		talked = true
		_by_sk = false
		DialogBox.interrupt(get_tree(), "Bandit")   # hit while talking: no more words, he fights
	kx = cos(a) * k
	ky = sin(a) * k * TILT
	if hp <= 0:
		var h := _hud()
		if h:
			h.toast("Bandit defeated! He dropped his longsword.")
	if st == "wind":
		st = "idle"
		cd = 0.6


func _alive(n: Node) -> bool:
	return n.is_alive() if n.has_method("is_alive") else n.hp > 0

func _bn_target() -> Node2D:
	var best: Node2D = null
	var bd := 260.0
	for o in get_tree().get_nodes_in_group("enemies"):
		if o == self or o.hp <= 0 or o.status.under:
			continue
		var d := _dist(o.global_position)
		if d < bd:
			bd = d
			best = o
	for o in Allies.living(get_tree()):   # web bnTarget: summons are fair game
		var d := _dist(o.global_position)
		if d < bd:
			bd = d
			best = o
	var p := nearest_player()
	if hostile and p != null and status.drunk_t <= 0.0:
		var dp := _dist(p.global_position)
		if dp < 520.0 and (best == null or dp < bd):
			return p
	return best

func _hurt(q: Node2D, dir: Vector2, knock: float, n_mult: float, flat: float) -> void:
	if q.has_method("take_damage"):
		q.take_damage(dir, knock, n_mult)
		var wide := knock > 30.0   # the same reach catches the summons beside the player
		Allies.hurt_area(get_tree(), global_position, func(at):
			var v := Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT)
			return (v.length() < 108.0 and absf(angle_difference(v.angle(), atan2(ay, ax))) < 0.95) if wide else v.length() < 40.0, 1.6 if wide else 1.4)
	elif q.has_method("hit_by_bandit"):
		q.hit_by_bandit(flat, dir, self)
	elif q.is_in_group("allies"):   # web bnHitAlly: a hostile bandit's blow also catches whoever stands in it
		var cone := knock > 30.0
		Allies.hurt(q, dir, 1.6 if cone else 1.4)
		var p := nearest_player()
		if not hostile or p == null:
			return
		var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
		if (v.length() < 108.0 and absf(angle_difference(v.angle(), atan2(ay, ax))) < 0.95) if cone else v.length() < 40.0:
			p.take_damage(v.normalized() if cone else Vector2(ax, ay), knock, n_mult)

func _physics_process(dt: float) -> void:
	if hp <= 0:
		return
	if DialogBox.is_open:
		return
	dt = status_dt(dt)
	update_mv()
	fl -= dt
	slide(Vector2(kx, ky) * dt)
	var dk := pow(0.01, dt)
	kx *= dk
	ky *= dk
	var pl := nearest_player()
	var dp := _dist(pl.global_position) if pl != null else 1e9
	if hostile and dp > 800.0:
		hostile = false
		talked = false
	if not hostile and not talked and dp < 140.0 and st == "idle":
		fs = 1.0 if pl.global_position.x > global_position.x else -1.0
		sit = 0.0
		talked = true
		open_bandit()
		return
	var T := _bn_target()
	if st != "idle" and bn_target != null and is_instance_valid(bn_target) and _alive(bn_target):
		T = bn_target
	cd -= dt
	if T == null:
		st = "idle"
		var hx := home.x - global_position.x
		var hy := (home.y - global_position.y) / TILT
		var hd := sqrt(hx * hx + hy * hy)
		if hd > 12.0:
			sit = 0.0
			slide(Vector2(hx / hd * HOME_SPEED * dt, hy / hd * HOME_SPEED * dt * TILT))
			walk += dt * 10.0
			fs = 1.0 if hx > 0 else -1.0
		else:
			sit = minf(1.0, sit + dt * 2.0)
			fs = 1.0
		return
	sit = 0.0
	var dx := T.global_position.x - global_position.x
	var dy := (T.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	match st:
		"idle":
			fs = 1.0 if dx > 0 else -1.0
			if d > 70.0:
				slide(Vector2(dx / d * SPEED * dt, dy / d * SPEED * dt * TILT))
				walk += dt * 11.0
			if cd <= 0.0:
				ax = dx / d
				ay = dy / d
				bn_target = T
				if d < 95.0:
					st = "wind"
					t = 0.4
				elif d > 120.0 and d < 320.0 and randf() < 0.65:
					st = "dashw"
					t = 0.42
				else:
					cd = 0.3
		"wind":
			t -= dt
			if t <= 0.0:
				st = "swing"
				t = 0.22
				var ddx := T.global_position.x - global_position.x
				var ddy := (T.global_position.y - global_position.y) / TILT
				if sqrt(ddx * ddx + ddy * ddy) < 108.0:
					var a := absf(angle_difference(atan2(ddy, ddx), atan2(ay, ax)))
					if a < 0.95:
						var l := maxf(sqrt(ddx * ddx + ddy * ddy), 0.0001)
						_hurt(T, Vector2(ddx / l, ddy / l), 32.0, 1.4, 24.0)
		"swing":
			t -= dt
			if t <= 0.0:
				st = "idle"
				cd = 0.8
		"dashw":
			t -= dt
			if t > 0.2:
				ax = dx / d
				ay = dy / d
			fs = 1.0 if ax > 0 else -1.0
			if t <= 0.0:
				st = "dash"
				t = 0.28
				did = false
		"dash":
			t -= dt
			slide(Vector2(ax * 960.0 * dt, ay * 960.0 * dt * TILT))
			if not did and _dist(T.global_position) < 34.0:
				did = true
				_hurt(T, Vector2(ax, ay), 24.0, 1.3, 20.0)
			if t <= 0.0:
				st = "idle"
				cd = 0.2

# ---- Look: port of drawBandit() / drawBNTele() ----

## The bandit leaves his longsword (web dmgBN) instead of Luz bones.
func _drop_loot() -> void:
	for p in get_tree().get_nodes_in_group("players"):
		if p.state.bag.has("lsword"):
			return
	if get_tree().get_nodes_in_group("drops").any(func(d): return d.id == "lsword"):
		return
	var h := _hud()
	if h:
		h.toast("Bandit defeated! He dropped his longsword.")
	DropItem.spawn(get_parent(), global_position + Vector2(22, 10), "lsword")
