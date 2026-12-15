class_name Yeti
extends Skeleton
## A yeti (web YT, updYeti): a big skeleton-like brawler with a freezing breath. Leaves fur. While the
## Warlord fights it only backs away.

var scared := false
var bcd := 3.0 + randf() * 3.0
var _roam := FrostRoam.new()

static func stats() -> Dictionary:
	return EnemyData.of("yeti")

func _enemy_ready() -> void:
	super()
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	cs.shape = circle
	add_child(cs)
	add_to_group("frost_reset")
	max_hp = int(stats()["hp"])
	hp = max_hp
	speed = stats()["spm"]
	dmm = stats()["dmm"]

func is_big() -> bool:
	return true

func xp_value() -> float:
	return stats()["xp"]

func hit_kind() -> String:
	return "blood"

func hit_sound() -> String:
	return "flesh"

func hit_scale() -> float:
	return 1.35

func _drop_loot() -> void:
	var n := int(stats()["luz"])
	for j in n:
		DropItem.spawn(get_parent(), global_position + Vector2((j - (n - 1) / 2.0) * 16.0, 10), "luz")
	DropItem.spawn(get_parent(), global_position + Vector2(12, 8), "fur")

func _on_respawn() -> void:
	super()
	bcd = 3.0 + randf() * 3.0
	_roam.clear()

## The player died or came back (web ytReset).
func reset() -> void:
	global_position = home
	hp = max_hp
	st = "chase"
	cd = 1.0
	kx = 0.0
	ky = 0.0
	ag = 0.0
	dead = 0.0
	foe = null
	status.clear()
	mark_rewarded()
	_on_respawn()

## Comes back a minute after its bones are gone, and only far from anyone (web o.dead <= -60).
func tick_dead(dt: float) -> bool:
	if hp > 0:
		return false
	dead -= dt
	if dead > -60.0:
		return true
	var at := home
	if not _far(at):
		for k in 20:
			var q := Vector2(Frostmore.x0() + 80.0 + randf() * (Frostmore.size().x - 600.0), 80.0 + randf() * (Frostmore.size().y - 160.0))
			if Frostmore.walk(q) and _far(q):
				at = q
				break
	if not _far(at):
		dead = -50.0
		return true
	global_position = at
	hp = max_hp
	kx = 0.0
	ky = 0.0
	ag = 0.0
	foe = null
	status.clear()
	_on_respawn()
	SpellFx.burst(get_parent(), at, Stranger.SNOW, 14, 90.0, 20.0)
	return true

func _far(at: Vector2) -> bool:
	return get_tree().get_nodes_in_group("players").all(func(p): return _dist_from(p.global_position, at) > 600.0)

func _warlord_fighting() -> bool:
	return get_tree().get_nodes_in_group("warlords").any(func(w): return w.bar_on())

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if hp <= 0:
		tick_dead(dt)
		return
	scared = _warlord_fighting()
	if scared:
		_scare(status_dt(dt))
		return
	if st == "bwind" or st == "breath":
		_breathe(status_dt(dt))
		return
	bcd -= dt
	target = pick_target()
	if target == null:
		return
	var v := Vector2(target.global_position.x - global_position.x, (target.global_position.y - global_position.y) / TILT)
	var d := maxf(v.length(), 0.001)
	if st == "chase" and bcd <= 0.0 and d > 80.0 and d < 210.0 and status.root_t <= 0.0 and status.frz_t <= 0.0:
		st = "bwind"
		t = 0.7
		ax = v.x / d
		ay = v.y / d
		fs = 1.0 if v.x > 0 else -1.0
		return
	if st == "chase" and target.is_in_group("players") and d > AGGRO_LOSE and ag <= 0.0:
		var sdt := status_dt(dt)
		update_mv()
		cd -= sdt
		tick_knock(sdt)
		if _roam.step(self, sdt, float(stats()["roam"]), 0.45):
			walk += sdt * 10.0
		return
	super(dt)

## The master is here: give him room (web ybScare).
func _scare(dt: float) -> void:
	if status.under:
		return
	update_mv()
	tick_knock(dt)
	st = "chase"
	cd = maxf(cd, 1.4)
	bcd = maxf(bcd, 4.0)
	t = 0.0
	did = false
	var p := nearest_player()
	if p == null:
		return
	var v := Vector2(global_position.x - p.global_position.x, (global_position.y - p.global_position.y) / TILT)
	var d := maxf(v.length(), 0.001)
	fs = -1.0 if v.x > 0 else 1.0
	if d < 460.0:
		var before := global_position
		slide(Vector2(v.x / d, v.y / d * TILT) * 108.0 * dt)
		if global_position.distance_to(before) > 0.0:
			walk += dt * 10.0

## Wind up, then a cone of frost.
func _breathe(dt: float) -> void:
	update_mv()
	tick_knock(dt)
	t -= dt
	if st == "bwind":
		if t <= 0.0:
			st = "breath"
			t = 0.55
			did = false
			Snd.play("yice", global_position)
		return
	var aim := Vector2(ax, ay)
	if dt > 0.0 and Engine.get_physics_frames() % 4 == 0:
		SpellFx.burst(get_parent(), global_position + Vector2(ax * 40.0, ay * 30.0), [Color.WHITE, Color("d6f0fa"), Color("a9dcef")], 10, 230.0, 45.0)
	if not did and t < 0.38:
		did = true
		for p in get_tree().get_nodes_in_group("players"):
			if p.is_alive() and p.dash <= 0.0 and _in_cone(p.global_position, aim):
				var v := Vector2(p.global_position.x - global_position.x, (p.global_position.y - global_position.y) / TILT)
				var before: float = p.state.hp
				p.take_damage(v.normalized(), 24.0, DayNight.damage_mult() * 1.21)
				if p.state.hp < before:
					Afflictions.of(p).chill = 2.6
		Allies.hurt_area(get_tree(), global_position, func(at): return _in_cone(at, aim), 1.2)
		for pud in get_tree().get_nodes_in_group("puddles"):
			if _in_cone(pud.global_position, aim):
				pud.freeze()
	if t <= 0.0:
		st = "chase"
		cd = 0.6
		bcd = 5.0 + randf() * 4.0

func _in_cone(at: Vector2, aim: Vector2) -> bool:
	var v := Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT)
	return v.length() <= 195.0 and absf(angle_difference(v.angle(), aim.angle())) < 0.55

func _paint() -> void:
	YetiArt.draw(_batch, self)
