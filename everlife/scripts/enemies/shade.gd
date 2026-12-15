class_name Shade
extends Skeleton
## The shades that walk at night (web SHD, updShades, drawShade): a swordsman of shadow, 80 HP,
## a little faster and stronger. It appears out of the dark around a player and burns away at dawn.

const XP := 25.0

var abroad := false      # web o.on
var spawn_t := 0.0       # web spT
var fade := 0.0          # web o.a
var dying := 0.0         # web o.dt
var _body: CollisionShape2D

func _enemy_ready() -> void:
	super()
	max_hp = 80
	hp = 0
	dmm = 1.3
	speed = 1.12
	mark_rewarded()
	add_to_group("shades")
	for c in get_children():
		if c is CollisionShape2D:
			_body = c
	_set_abroad(false)

func xp_value() -> float:
	return XP

func _drop_loot() -> void:
	pass   # nothing is left of a shade

func hit_kind() -> String:
	return "shade"

func hit_scale() -> float:
	return 1.15

func hit_sound() -> String:
	return "flesh"

func _set_abroad(on: bool) -> void:
	abroad = on
	visible = on
	if _body:
		_body.set_deferred("disabled", not on)

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if not abroad:
		_wait_for_night(dt)
		return
	if hp > 0:
		if DayNight.night < 0.3:   # dawn
			mark_rewarded()
			hp = 0
			HitFx.forget(self)   # it melts away, nobody struck it
			dying = 0.0
			_smoke(14)
			return
		fade = minf(1.0, fade + dt * 0.7)
		var p := nearest_player()
		if p and Campfire.near(get_tree(), p.global_position, Campfire.RADIUS + 40.0):   # someone is by a fire
			st = "chase"
			ag = 0.0
			fl -= dt
		else:
			super(dt)
		_keep_from_fire()
		return
	if dying == 0.0:
		_smoke(26)
	dying += dt
	if dying > 1.4:
		spawn_t = 40.0 + randf() * 50.0
		_set_abroad(false)

func _keep_from_fire() -> void:
	for f in get_tree().get_nodes_in_group("campfires"):
		var v := Vector2(global_position.x - f.position.x, (global_position.y - f.position.y) / TILT)
		if v.length() < Campfire.RADIUS:
			v = v.normalized() * Campfire.RADIUS
			global_position = f.position + Vector2(v.x, v.y * TILT)

func _smoke(n: int) -> void:
	SpellFx.burst(get_parent(), global_position, [Color("b07cff"), Color("e3cbff"), Color("7c4fd6")], n, 140.0, 30.0)

func _wait_for_night(dt: float) -> void:
	if DayNight.night <= 0.6:
		return
	spawn_t -= dt
	if spawn_t > 0.0:
		return
	var p := nearest_player()
	if p == null or House.inside(p.global_position) or Frostmore.inside(p.global_position):
		return
	var world: ForestWorld = get_tree().get_first_node_in_group("worlds")
	for k in 25:
		var an := randf() * TAU
		var r := 520.0 + randf() * 420.0
		var at := p.global_position + Vector2(cos(an) * r, sin(an) * r * TILT)
		if at.x < 80.0 or at.x > world.WW - 80.0 or at.y < 80.0 or at.y > world.WH - 80.0:
			continue
		if AbilityWorld.blocked(self, at) or absf(at.x - world.river_x(at.y)) < ForestWorld.RHW + 40.0 or Campfire.near(get_tree(), at, Campfire.RADIUS + 120.0):
			continue
		_appear(at)
		return
	spawn_t = 1.0

func _appear(at: Vector2) -> void:
	global_position = at
	home = at
	_last = at
	hp = max_hp
	_rewarded = false
	status = EnemyStatus.new()
	fade = 0.0
	dying = 0.0
	st = "chase"
	cd = 1.2
	kx = 0.0
	ky = 0.0
	fl = 0.0
	ag = 0.0
	foe = null
	_set_abroad(true)

func tick_dead(_dt: float) -> bool:
	return hp <= 0

func _paint() -> void:
	ShadeArt.draw(self)
