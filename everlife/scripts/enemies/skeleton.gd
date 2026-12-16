class_name Skeleton
extends EnemyBase
## Melee skeleton: port of updF()/drawF() from the web game (the "F" skeleton, 50 HP).

var CHASE_SPEED: float = EnemyData.of("skeleton")["CHASE_SPEED"]   # web: v = 122*dt
var AGGRO_LOSE: float = EnemyData.of("skeleton")["AGGRO_LOSE"]    # web: d>420 and not recently hit -> stops chasing
var ATTACK_START: float = EnemyData.of("skeleton")["ATTACK_START"]   # web: d<62 and cd<=0 -> wind-up
var HIT_RANGE: float = EnemyData.of("skeleton")["HIT_RANGE"]
var WIND_TIME: float = EnemyData.of("skeleton")["WIND_TIME"]
var SWING_TIME: float = EnemyData.of("skeleton")["SWING_TIME"]
var AFTER_CD: float = EnemyData.of("skeleton")["AFTER_CD"]
var ENEMY_DMG_MULT: float = EnemyData.of("skeleton")["ENEMY_DMG_MULT"] # web: hurt(..., NS()*1.25*dmm) -> n*20 damage
var PLAYER_KNOCK: float = EnemyData.of("skeleton")["PLAYER_KNOCK"]

var did := false
var flip := 1.0     # web F._fl: which way it circles
var speed := 1.0    # web F.spm

func _enemy_ready() -> void:
	max_hp = EnemyData.of("skeleton")["hp"]
	hp = max_hp
	st = "chase"
	flip = 1.0 if randf() < 0.5 else -1.0

func _on_hit() -> void:
	if st == "wind":
		st = "chase"
		cd = 0.7

func _on_respawn() -> void:
	st = "chase"
	cd = 1.0

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if tick_dead(dt):
		return
	dt = status_dt(dt)
	if status.under:
		return
	update_mv()
	cd -= dt
	tick_knock(dt)
	target = pick_target()
	if target == null:
		return
	var dx := target.global_position.x - global_position.x
	var dy := (target.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	if st == "chase" and target.is_in_group("players") and d > AGGRO_LOSE and ag <= 0.0:
		return  # web: roams around here (not ported yet)
	match st:
		"chase":
			fs = 1.0 if dx > 0 else -1.0
			var s := _steer(dx, dy, d)
			if s.z > 0.0:
				var v := CHASE_SPEED * DayNight.speed_mult() * speed * dt * s.z
				slide(Vector2(s.x * v, s.y * v * TILT))
				walk += dt * 11.0 * s.z
			if d < ATTACK_START and cd <= 0.0:
				st = "wind"
				t = WIND_TIME
				ax = dx / d
				ay = dy / d
		"wind":
			t -= dt
			if t <= 0.0:
				st = "swing"
				t = SWING_TIME
				did = false
		"swing":
			t -= dt
			if not did and t < 0.09:
				did = true
				_swing_hit()
			if t <= 0.0:
				st = "chase"
				cd = AFTER_CD

## Port of steer(): returns (dirx, diry, speed factor).
func _steer(dx: float, dy: float, d: float) -> Vector3:
	var ux := dx / d
	var uy := dy / d
	var mx := 0.0
	var my := 0.0
	var mv := 0.0
	if d > 40.0:
		var fa := flip * 0.7 * clampf((d - 80.0) / 240.0, 0.0, 1.0)
		mx = ux * cos(fa) - uy * sin(fa)
		my = ux * sin(fa) + uy * cos(fa)
		mv = 1.0
	elif cd > 0.0:
		mx = -uy * flip
		my = ux * flip
		mv = 0.35
	var l := maxf(sqrt(mx * mx + my * my), 0.0001)
	return Vector3(mx / l, my / l, mv)

## Whoever stands in the red cone is struck.
func _in_swing(at: Vector2) -> bool:
	var v := Vector2(at.x - global_position.x, (at.y - global_position.y) / TILT)
	return v.length() < HIT_RANGE and absf(angle_difference(v.angle(), atan2(ay, ax))) < 1.2

func _swing_hit() -> void:
	var q := target
	# the summons standing in the swing are hit too, whoever it was aimed at
	for a in Allies.living(get_tree()):
		if a != q and _in_swing(a.global_position):
			Allies.hurt(a, AbilityWorld.toward(global_position, a.global_position), dmm)
	if q == null or not is_instance_valid(q):
		return
	var ddx := q.global_position.x - global_position.x
	var ddy := (q.global_position.y - global_position.y) / TILT
	var l := maxf(sqrt(ddx * ddx + ddy * ddy), 0.0001)
	if l < HIT_RANGE:
		var a := absf(angle_difference(atan2(ddy, ddx), atan2(ay, ax)))
		if a < 1.2:
			var before: float = q.state.hp if q.is_in_group("players") else 0.0
			hurt_target(q, Vector2(ddx / l, ddy / l), PLAYER_KNOCK, ENEMY_DMG_MULT * dmm * DayNight.damage_mult(), 25.0 * DayNight.damage_mult())
			if q.is_in_group("players") and q.state.hp < before:
				Snd.play("hit_sword", q.global_position, false, 1.06)
				_on_landed(q)

## The blow drew blood (ghosts add their own curse).
func _on_landed(_q: Node2D) -> void:
	pass

# ---- Look: port of drawF() ----
func _paint() -> void:
	if hp <= 0:
		draw_dead_pile()
		return
	var f := fs
	var tt := anim_t()
	var C := Color.WHITE if fl > 0.0 else BONE
	var wd := st == "wind"
	var swg := st == "swing"
	var iw := 1.0 - mvb
	var bob := -absf(sin(walk)) * 2.2 * mvb + sin(tt * 2.4) * 0.7 * iw
	if wd:  # telegraph cone (web drawFTele)
		var a0 := atan2(ay, ax)
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 1.2 + 2.4 * i / 12.0
			pts.append(Vector2(cos(an) * 66.0, sin(an) * 66.0 * TILT))
		_batch.draw_colored_polygon(pts, Color(0.8, 0.27, 0.2, 0.15 + (0.4 - t) * 1.05))
		var edge := PackedVector2Array(pts)
		edge.append(pts[0])
		_batch.draw_polyline(edge, Color(0.8, 0.27, 0.2, 0.7), 2.5)
	draw_shadow(15.0)
	for sgn in [-1.0, 1.0]:
		SkelArt.bone_leg(_batch, sgn * 3.0, walk, sgn, f, C, mvb)
	var lean := (-f * 0.1) if wd else ((f * 0.15 * sin(PI * (1.0 - t / SWING_TIME))) if swg else f * 0.06 * mvb)
	var body := Transform2D(0.0, Vector2(0, bob + (1.5 if wd else 0.0))) * Transform2D(lean, Vector2.ZERO)
	_batch.draw_set_transform_matrix(body)
	var bkx := -f * 5.0 - sin(walk) * 4.0 * mvb + (f * 4.0 if wd else (-f * 4.0 if swg else 0.0))
	var bky := -22.0 if wd else -17.0
	SkelArt.j_limb(_batch, -f * 3.0, -31.0, bkx, bky, C, f, 1.0, 2.0 + sin(walk) * 0.8 * mvb)
	SkelArt.poly(_batch, [[-7, -34], [7, -34], [5, -16], [-5, -16]], C)
	for y in [-30.0, -26.0, -22.0]:
		_batch.draw_line(Vector2(-6, y), Vector2(6, y), INK, 1.5)
	_batch.draw_set_transform_matrix(body * SkelArt.head_xform(f, tt, iw, mvb))
	SkelArt.skel_head(_batch, C, tt, 2.5 if wd else -1.0)
	SkelArt.poly(_batch, [[-11, -47], [-9, -58], [0, -61], [9, -58], [11, -47], [0, -50]], Color("7a7f84"))
	var eye := Color("d2503a") if wd else INK
	if DayNight.night > 0.5:   # the eyes of the dead glow at night
		_batch.draw_circle(Vector2(-4, -45), 5.4, Color(1.0, 140 / 255.0, 60 / 255.0, 0.35))
		_batch.draw_circle(Vector2(4, -45), 5.4, Color(1.0, 140 / 255.0, 60 / 255.0, 0.35))
		eye = eye if wd else Color("ffb347")
	_batch.draw_circle(Vector2(-4, -45), 2.6, eye)
	_batch.draw_circle(Vector2(4, -45), 2.6, eye)
	_batch.draw_set_transform_matrix(body)
	var a := (0.5 + sin(tt * 2.4) * 0.05 * iw) if f > 0 else (PI - 0.5 - sin(tt * 2.4) * 0.05 * iw)
	if wd:
		a = -1.4 if f > 0 else -1.74
	if swg:
		a = atan2(ay, ax) - 1.2 + 2.4 * (1.0 - t / SWING_TIME)
	var shx := f * 4.0
	var shy := -31.0
	var hx := shx + cos(a) * 11.0
	var hy := shy + sin(a) * 11.0 * TILT
	SkelArt.j_limb(_batch, shx, shy, hx, hy, C, f, 1.0, 2.5 + (1.6 if swg else 0.0) + sin(tt * 2.4) * 0.4 * iw)
	SkelArt.held_sword(_batch, hx, hy, a, 30.0, Color("cfd2d0"))
	_batch.draw_set_transform_matrix(Transform2D.IDENTITY)
	if swg:  # slash arc
		var al := minf(1.0, t * 8.0)
		var b := atan2(ay, ax)
		var p := 1.0 - t / 0.2
		var arc := PackedVector2Array()
		for i in 17:
			var an := b - 1.2 + 2.4 * p * i / 16.0
			arc.append(Vector2(cos(an) * 52.0, -20.0 + sin(an) * 52.0 * TILT))
		_batch.draw_polyline(arc, Color(INK, al), 10.0)
		_batch.draw_polyline(arc, Color(Color("f6ecc8"), al), 5.0)
	draw_bar(-72.0)
