class_name Archer
extends EnemyBase
## Skeleton archer: port of updE()/drawEnemy()/drawTele() from the web game (50 HP, "ARS" list).
## Keeps its distance (retreats under 190, approaches over 300), aims 0.65 s, shoots an arrow.

const ARROW := preload("res://scenes/arrow.tscn")
var MOVE_SPEED: float = EnemyData.of("archer")["MOVE_SPEED"]
var AGGRO_LOSE: float = EnemyData.of("archer")["AGGRO_LOSE"]
var AIM_TIME: float = EnemyData.of("archer")["AIM_TIME"]
var ARROW_SPEED: float = EnemyData.of("archer")["ARROW_SPEED"]
var ARROW_DMG_MULT: float = EnemyData.of("archer")["ARROW_DMG_MULT"]  # web: n = NS()*1.25*dmm

var sd := 1.0   # web E._sd (strafe side)
var ss := 0.0   # web E._ss
var sk := 0.0   # web E._sk
var speed := 1.0      # web E.spm
var fiery := false     # web E.gf: throws fireballs

func _enemy_ready() -> void:
	max_hp = EnemyData.of("archer")["hp"]
	hp = max_hp
	st = "idle"
	cd = 1.5
	sd = -1.0 if randf() < 0.5 else 1.0

func _on_hit() -> void:
	if st == "aim":
		st = "idle"
		cd = 1.0

func _on_respawn() -> void:
	st = "idle"
	cd = 1.5

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	if tick_dead(dt):
		return
	dt = status_dt(dt)
	if status.under:
		return
	update_mv()
	tick_knock(dt)
	target = pick_target()
	if target == null:
		st = "idle"
		cd = maxf(cd, 0.6)
		return
	var dx := target.global_position.x - global_position.x
	var dy := (target.global_position.y - global_position.y) / TILT
	var d := maxf(sqrt(dx * dx + dy * dy), 0.0001)
	if target.is_in_group("players") and d > AGGRO_LOSE and ag <= 0.0:
		st = "idle"  # web: roams here (not ported yet)
		cd = maxf(cd, 0.6)
		return
	fs = 1.0 if dx > 0 else -1.0
	if st == "idle":
		var px := -dy / d
		var py := dx / d
		var mx := 0.0
		var my := 0.0
		if d < 190.0:
			mx = -dx / d * 0.8 + px * sd * 0.6
			my = -dy / d * 0.8 + py * sd * 0.6
			if blocked_at(Vector2(mx * 24.0, my * 24.0 * TILT)):
				sd = -sd
				mx = -dx / d * 0.8 + px * sd * 0.6
				my = -dy / d * 0.8 + py * sd * 0.6
		elif d > 300.0:
			mx = dx / d
			my = dy / d
		else:
			ss -= dt
			if ss <= 0.0:
				ss = 1.2 + randf() * 1.6
				sk = 0.0 if randf() < 0.35 else (-1.0 if randf() < 0.5 else 1.0)
			mx = px * sk * 0.75
			my = py * sk * 0.75
		var ml := sqrt(mx * mx + my * my)
		var moved := false
		if ml > 0.05:
			var k := minf(1.0, ml) / ml
			var before := global_position
			slide(Vector2(mx * k * MOVE_SPEED * speed * dt, my * k * MOVE_SPEED * speed * dt * TILT))
			moved = global_position.distance_to(before) > 0.0
		walk += dt * (10.0 if moved else 0.0)
		cd -= dt
		if cd <= 0.0 and d < 300.0:
			st = "aim"
			t = 0.5 if DayNight.night > 0.5 else AIM_TIME
	elif st == "aim":
		if t > 0.25:
			ax = dx / d
			ay = dy / d
		t -= dt
		if t <= 0.0:
			var a := ARROW.instantiate()
			a.position = Vector2(global_position.x, global_position.y - 20.0)
			a.dir = Vector2(ax, ay)
			a.vel = Vector2(ax, ay * TILT) * ARROW_SPEED * DayNight.speed_mult()
			a.n = ARROW_DMG_MULT * dmm * DayNight.damage_mult()
			if status.drunk_t > 0.0:
				a.drunk_shooter = self
			a.fiery = fiery
			get_parent().add_child(a)
			Snd.play("arrow", global_position)
			st = "idle"
			cd = 1.15 + randf() * 0.5

# ---- Look: port of drawEnemy() + drawTele() ----
func _paint() -> void:
	if hp <= 0:
		draw_dead_pile()
		return
	var f := fs
	var tt := anim_t()
	var C := Color.WHITE if fl > 0.0 else BONE
	var iw := 1.0 - mvb
	var aim := st == "aim"
	var bob := -absf(sin(walk)) * 2.2 * mvb + sin(tt * 2.6) * 0.7 * iw
	if aim:  # web drawTele: dashed red aim line
		var col := Color(0.8, 0.27, 0.2, 0.3 + (0.8 - t) * 0.6)
		var end := Vector2(ax * 320.0, ay * 320.0 * TILT)
		_batch.draw_dashed_line(Vector2.ZERO, end, col, 5.0, 12.0)
	draw_shadow(14.0)
	for sgn in [-1.0, 1.0]:
		SkelArt.bone_leg(_batch, sgn * 3.0, walk, sgn, f, C, mvb)
	var body := Transform2D(0.0, Vector2(0, bob)) * Transform2D(f * (0.06 * mvb - (0.05 if aim else 0.0)), Vector2.ZERO)
	_batch.draw_set_transform_matrix(body)
	var pull := (7.0 + sin(tt * 40.0) * 0.4) if aim else 0.0
	var bx := f * 6.0
	var by := -28.0 + sin(tt * 2.6 - 0.4) * 0.8 * iw
	var sx := bx + f * (5.0 - pull)
	if aim:
		SkelArt.j_limb(_batch, -f * 3.0, -31.0, sx, by, C, f, 1.0, 4.0)
		SkelArt.oval(_batch, sx, by, 2.2, 2.2, C)
	else:
		SkelArt.j_limb(_batch, -f * 3.0, -31.0, -f * 5.0 - sin(walk) * 4.0 * mvb, -17.0 + sin(tt * 2.6) * 0.5 * iw, C, f, 1.0, 2.0 + sin(walk) * 0.8 * mvb)
	SkelArt.poly(_batch, [[-7, -34], [7, -34], [5, -16], [-5, -16]], C)
	for y in [-30.0, -26.0, -22.0]:
		_batch.draw_line(Vector2(-6, y), Vector2(6, y), INK, 1.5)
	_batch.draw_set_transform_matrix(body * SkelArt.head_xform(f, tt, iw, mvb))
	SkelArt.skel_head(_batch, C, tt, 0.0 if aim else -1.0)
	var eye := Color("d2503a") if aim else INK
	if DayNight.night > 0.5:
		_batch.draw_circle(Vector2(-4, -47), 5.6, Color(1.0, 140 / 255.0, 60 / 255.0, 0.35))
		_batch.draw_circle(Vector2(4, -47), 5.6, Color(1.0, 140 / 255.0, 60 / 255.0, 0.35))
		eye = eye if aim else Color("ffb347")
	_batch.draw_circle(Vector2(-4, -47), 2.8, eye)
	_batch.draw_circle(Vector2(4, -47), 2.8, eye)
	# bow (in body space, mirrored by facing)
	_batch.draw_set_transform_matrix(body * Transform2D(Vector2(f, 0), Vector2(0, 1), Vector2(bx, by)))
	var arc := PackedVector2Array()
	for i in 13:
		var an := -1.2 + 2.4 * i / 12.0
		arc.append(Vector2(cos(an) * 14.0, sin(an) * 14.0))
	_batch.draw_polyline(arc, INK, 3.5)
	_batch.draw_polyline(PackedVector2Array([Vector2(5, -13), Vector2(5 - pull, 0), Vector2(5, 13)]), INK, 1.0)
	if aim:
		_batch.draw_line(Vector2(5 - pull, 0), Vector2(19, 0), INK, 3.0)
		_batch.draw_line(Vector2(5 - pull, 0), Vector2(19, 0), Color("8a6a44"), 1.4)
		SkelArt.poly(_batch, [[19, -2.6], [24, 0], [19, 2.6]], Color("cfd2d0"))
	_batch.draw_set_transform_matrix(body)
	SkelArt.j_limb(_batch, f * 4.0, -31.0, bx + f * 14.0, by, C, f, 1.0, 3.0)
	SkelArt.oval(_batch, bx + f * 14.0, by, 2.3, 2.3, C)
	_batch.draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_bar(-70.0)
