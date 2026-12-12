class_name Skeleton
extends CharacterBody2D
## Melee skeleton. Port of updF()/drawF() from the web game (the "F" skeleton, 50 HP).
## Target = nearest living node in group "players". Joins group "enemies".

const TILT := 0.78
const MAX_HP := 50
const CHASE_SPEED := 122.0   # web: v = 122*dt
const AGGRO_LOSE := 420.0    # web: d>420 and not recently hit -> stops chasing
const ATTACK_START := 62.0   # web: d<62 and cd<=0 -> wind-up
const HIT_RANGE := 70.0
const WIND_TIME := 0.3
const SWING_TIME := 0.14
const AFTER_CD := 0.55
const ENEMY_DMG_MULT := 1.25 # web: hurt(..., NS()*1.25*dmm) -> 1.25*20 = 25 damage by day
const PLAYER_KNOCK := 30.0
const RESPAWN_TIME := 60.0
const RESPAWN_BLOCK_DIST := 520.0

const INK := Color("2e2418")
const BONE := Color("e8e0c8")

var hp := MAX_HP
var st := "chase"   # chase / wind / swing
var t := 0.0
var cd := 0.0
var fl := 0.0       # hit flash
var kx := 0.0
var ky := 0.0
var dead := 0.0
var fs := -1.0
var walk := 0.0
var ax := 1.0
var ay := 0.0
var did := false
var ag := 0.0       # aggro timer (set to 6 when hit)
var flip := 1.0     # web F._fl: which way it circles
var mvb := 0.0
var target: Node2D
var home := Vector2.ZERO
var dmm := 1.0      # web: F.dmm (damage multiplier, 1.1 for the first-world skeletons)

func _ready() -> void:
	add_to_group("enemies")
	home = global_position
	flip = 1.0 if randf() < 0.5 else -1.0

func _nearest_player() -> Node2D:
	var best: Node2D = null
	var bd := 1e9
	for p in get_tree().get_nodes_in_group("players"):
		if p.has_method("is_alive") and not p.is_alive():
			continue
		var d := _dist(p.global_position)
		if d < bd:
			bd = d
			best = p
	return best

func _dist(p: Vector2) -> float:
	return Vector2(p.x - global_position.x, (p.y - global_position.y) / TILT).length()

## Central action: receive a hit (called by the attacker).
func take_hit(dmg: int, dir: Vector2) -> void:
	if hp <= 0:
		return
	hp -= dmg
	fl = 0.15
	kx = dir.x * 260.0
	ky = dir.y * 260.0 * TILT
	ag = 6.0
	if hp <= 0:
		dead = RESPAWN_TIME
	if st == "wind":
		st = "chase"
		cd = 0.7

func _slide(v: Vector2) -> void:
	move_and_collide(Vector2(v.x, 0.0))
	move_and_collide(Vector2(0.0, v.y))

func _physics_process(dt: float) -> void:
	queue_redraw()
	if hp <= 0:
		dead -= dt
		if dead <= 0.0:
			var near := false
			for p in get_tree().get_nodes_in_group("players"):
				if _dist_from(p.global_position, home) <= RESPAWN_BLOCK_DIST:
					near = true
			if not near:
				global_position = home
				hp = MAX_HP
				st = "chase"
				cd = 1.0
				kx = 0.0
				ky = 0.0
				ag = 0.0
		return
	fl -= dt
	ag -= dt
	cd -= dt
	_slide(Vector2(kx, ky) * dt)
	var dk := pow(0.01, dt)
	kx *= dk
	ky *= dk
	target = _nearest_player()
	if target == null:
		mvb += (0.0 - mvb) * 0.15
		return
	var dx := target.global_position.x - global_position.x
	var dy := (target.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	if st == "chase" and d > AGGRO_LOSE and ag <= 0.0:
		mvb += (0.0 - mvb) * 0.15
		return  # web: roams around here (not ported yet)
	match st:
		"chase":
			fs = 1.0 if dx > 0 else -1.0
			var s := _steer(dx, dy, d)
			if s.z > 0.0:
				var v := CHASE_SPEED * dt * s.z
				_slide(Vector2(s.x * v, s.y * v * TILT))
				walk += dt * 11.0 * s.z
			mvb += ((1.0 if s.z > 0.0 else 0.0) - mvb) * 0.15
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
		var c := cos(fa)
		var s := sin(fa)
		mx = ux * c - uy * s
		my = ux * s + uy * c
		mv = 1.0
	elif cd > 0.0:
		mx = -uy * flip
		my = ux * flip
		mv = 0.35
	var l := maxf(sqrt(mx * mx + my * my), 0.0001)
	return Vector3(mx / l, my / l, mv)

func _swing_hit() -> void:
	var q := target
	if q == null or not q.has_method("take_damage"):
		return
	var ddx := q.global_position.x - global_position.x
	var ddy := (q.global_position.y - global_position.y) / TILT
	var l := maxf(sqrt(ddx * ddx + ddy * ddy), 0.0001)
	if l < HIT_RANGE:
		var a := absf(angle_difference(atan2(ddy, ddx), atan2(ay, ax)))
		if a < 1.2:
			q.take_damage(Vector2(ddx / l, ddy / l), PLAYER_KNOCK, ENEMY_DMG_MULT * dmm)

func _dist_from(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

# ---- Look (simplified port of drawF) ----
func _poly(pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	draw_colored_polygon(p, fill)
	var c := p.duplicate()
	c.append(p[0])
	draw_polyline(c, INK, 1.5, true)

func _limb(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	draw_line(a, b, INK, w + 2.4, true)
	draw_line(a, b, col, w, true)

func _draw() -> void:
	if hp <= 0:
		var al := clampf(dead, 0.0, 1.0)
		var col := Color(BONE, al)
		var pts := PackedVector2Array([Vector2(-12, -3), Vector2(-4, -7), Vector2(6, -4), Vector2(12, -2), Vector2(4, 1), Vector2(-8, 1)])
		draw_colored_polygon(pts, col)
		draw_circle(Vector2(-2, -8), 5, col)
		return
	var f := fs
	var tt := Time.get_ticks_msec() / 1000.0
	var C := Color.WHITE if fl > 0.0 else BONE
	var wd := st == "wind"
	var swg := st == "swing"
	var iw := 1.0 - mvb
	var bob := -absf(sin(walk)) * 2.2 * mvb + sin(tt * 2.4) * 0.7 * iw
	# telegraph cone while winding up
	if wd:
		var a0 := atan2(ay, ax)
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 1.2 + 2.4 * i / 12.0
			pts.append(Vector2(cos(an) * 66.0, sin(an) * 66.0 * TILT))
		draw_colored_polygon(pts, Color(0.8, 0.27, 0.2, 0.15 + (0.4 - t) * 1.05))
	# shadow
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	draw_circle(Vector2.ZERO, 15, Color(INK, 0.22))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for sgn in [-1.0, 1.0]:
		_limb(Vector2(sgn * 3.0, -17), Vector2(sgn * 3.0 + sin(walk + (0.0 if sgn > 0 else PI)) * 5.0 * mvb, -1), C, 3.0)
	draw_set_transform(Vector2(0, bob + (1.5 if wd else 0.0)), 0, Vector2.ONE)
	_limb(Vector2(-f * 3.0, -31), Vector2(-f * 5.0 - sin(walk) * 4.0 * mvb, -17.0 if not wd else -22.0), C, 2.0)
	_poly([[-7, -34], [7, -34], [5, -16], [-5, -16]], C)
	for y in [-30.0, -26.0, -22.0]:
		draw_line(Vector2(-6, y), Vector2(6, y), INK, 1.5)
	draw_circle(Vector2(0, -46), 10.0, INK)
	draw_circle(Vector2(0, -46), 8.8, C)
	_poly([[-6, -40], [6, -40], [4, -35], [-4, -35]], C)
	_poly([[-11, -47], [-9, -58], [0, -61], [9, -58], [11, -47], [0, -50]], Color("7a7f84"))
	var eye := Color("d2503a") if wd else INK
	draw_circle(Vector2(-4, -45), 2.6, eye)
	draw_circle(Vector2(4, -45), 2.6, eye)
	# sword arm
	var a := (0.5 if f > 0 else PI - 0.5)
	if wd:
		a = -1.4 if f > 0 else -1.74
	if swg:
		a = atan2(ay, ax) - 1.2 + 2.4 * (1.0 - t / SWING_TIME)
	var sh := Vector2(f * 4.0, -31.0)
	var hand := sh + Vector2(cos(a) * 11.0, sin(a) * 11.0 * TILT)
	_limb(sh, hand, C, 2.5)
	var tip := hand + Vector2(cos(a) * 30.0, sin(a) * 30.0 * TILT * 1.2)
	draw_line(hand, tip, INK, 5.4, true)
	draw_line(hand, tip, Color("cfd2d0"), 3.0, true)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# HP bar (web: INK frame, #6b3a3a back, #cf4b3a fill)
	draw_rect(Rect2(-17, -72, 34, 9), INK)
	draw_rect(Rect2(-15, -70, 30, 5), Color("6b3a3a"))
	draw_rect(Rect2(-15, -70, 30.0 * hp / MAX_HP, 5), Color("cf4b3a"))
