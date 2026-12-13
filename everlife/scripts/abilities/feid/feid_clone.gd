class_name FeidClone
extends Node2D
## A copy of the player woven from Feid that fights beside them (web fwUpdClone, fwDrawClone).
## It carries the player's weapon.

const TILT := 0.78
const ATK_TIME := 0.25

var feid: FeidPowers
var pct := 0.5
var hp := 70.0
var max_hp := 70.0
var t := 15.0
var fs := 1.0
var facing := Vector2.RIGHT
var walk := 0.0
var atk := 0.0
var cd := 0.5
var emp_until := 0.0
var emp_pct := 0.0
var _hit_done := true
var _mv := 0.0
var _age := 0.0
var _target: Node = null
var _trail: Array = []
var _step_k := 0
var _look := Node2D.new()

func _ready() -> void:
	add_to_group("allies")
	add_child(_look)
	_look.draw.connect(func(): PlayerArt.draw(_look, PlayerArt.pose(feid.caster.state().bag, fs, walk, _mv, atk, facing)))

func sparks(n: int) -> void:
	SpellFx.burst(feid.caster.world(), global_position, FeidPassives.COLORS, n, 140.0, 30.0)

func unravel() -> void:
	if is_queued_for_deletion():
		return
	sparks(20)
	Snd.play("shade", global_position, true)
	queue_free()

## Web fwCloneDmg(): the player's weapon, at the clone's share of strength.
func damage() -> int:
	var s := feid.caster.state()
	var base := Stats.weapon_damage(s) + feid.passives.infusion()
	var emp := 1.0 + emp_pct if emp_until > FeidPassives.now_s() else 1.0
	return int(roundf(roundf(base) * pct * emp))

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	t -= dt
	_age += dt
	if t <= 0.0 or hp <= 0.0:
		unravel()
		return
	var player := feid.player
	var me := player.global_position
	var from_player := AbilityWorld.dist(global_position, me)
	if from_player > 700.0:
		global_position = AbilityWorld.free_near(self, me, 46.0)
		sparks(10)
	if not is_instance_valid(_target) or _target.hp <= 0 or _target.status.under or AbilityWorld.dist(_target.global_position, global_position) > 400.0:
		_target = null
		var bd := 320.0
		for o in feid.foes():
			var d := AbilityWorld.dist(o.global_position, global_position)
			if d < bd and AbilityWorld.dist(o.global_position, me) < 480.0:
				bd = d
				_target = o
	var sp := 195.0 * Stats.move_mult(feid.caster.state())
	var moving := false
	if _target:
		var d := AbilityWorld.dist(_target.global_position, global_position)
		if d > 56.0:
			moving = _walk_to(_target.global_position, sp, dt)
		var u := AbilityWorld.toward(global_position, _target.global_position)
		if atk <= 0.0:
			facing = u
			if absf(u.x) > 0.2:
				fs = 1.0 if u.x > 0 else -1.0
		cd -= dt
		if cd <= 0.0 and atk <= 0.0 and d <= 56.0 + 14.0:
			atk = ATK_TIME
			_hit_done = false
			cd = float(ItemData.weapon(feid.caster.state().bag.weapon_id())["cd"]) / Stats.attack_speed_mult(feid.caster.state()) * 1.05
	else:
		cd = maxf(cd - dt, 0.0)
		if from_player > 80.0:
			var goal := me + Vector2(-player.facing.x * 46.0 + (-30.0 if player.face_side > 0 else 30.0), -player.facing.y * 30.0 * TILT + 10.0)
			moving = _walk_to(goal, sp * 1.5 if from_player > 260.0 else sp, dt)
			if absf(goal.x - global_position.x) > 4.0:
				fs = 1.0 if goal.x > global_position.x else -1.0
				facing = Vector2(fs, 0)
	if moving:
		walk += dt * 12.0
		if int(floor(walk / PI)) != _step_k:
			_step_k = int(floor(walk / PI))
			if from_player < 600.0:
				for w in get_tree().get_nodes_in_group("worlds"):
					Snd.play("step_" + w.step_surface(global_position), null, false, 0.7 * maxf(0.3, 1.0 - from_player / 600.0))
	_mv += ((1.0 if moving or atk > 0.0 else 0.0) - _mv) * 0.15
	if atk > 0.0:
		atk -= dt
		if not _hit_done and atk < 0.17:
			_hit_done = true
			_punch()
	modulate.a = 0.88 * clampf(minf(t / 1.2, _age * 3.0), 0.0, 1.0)
	_look.queue_redraw()
	queue_redraw()

## Straight toward the goal, turning aside round obstacles; jumps to the player if completely stuck.
func _walk_to(goal: Vector2, sp: float, dt: float) -> bool:
	var v := Vector2(goal.x - global_position.x, (goal.y - global_position.y) / TILT)
	if v.length() < 6.0:
		return false
	var st := minf(v.length(), sp * dt)
	var u := v.normalized()
	for r in [0.0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8]:
		var w := u.rotated(r)
		var q := global_position + Vector2(w.x * st, w.y * st * TILT)
		if not AbilityWorld.blocked(self, q):
			global_position = q
			return true
	global_position = AbilityWorld.free_near(self, feid.player.global_position, 46.0)
	return false

func _punch() -> void:
	var held: String = feid.caster.state().bag.weapon_id()
	Snd.play("swing_fists" if held in ["", "fists"] else ("swing_lsword" if held == "lsword" else "swing"))
	var dm := damage()
	for o in feid.foes():
		var v := Vector2(o.global_position.x - global_position.x, (o.global_position.y - global_position.y) / TILT)
		if v.length() > 80.0 * 0.65 + (30.0 if o.is_big() else 0.0) or absf(v.angle_to(facing)) >= 1.3:
			continue
		o.status.last_ally = self
		o.status.last_ally_ms = Time.get_ticks_msec()
		o.magic_hit(maxi(1, dm), v.normalized(), 180.0, feid.player)

func _draw() -> void:
	var time := Time.get_ticks_msec() / 1000.0
	draw_set_transform(Vector2(0, -26), 0, Vector2(1, 46.0 / 40.0))
	draw_circle(Vector2.ZERO, 36.0, Color(155 / 255.0, 124 / 255.0, 240 / 255.0, 0.2))
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT * 0.5))
	draw_arc(Vector2.ZERO, 18.0 + sin(time * 5.0) * 2.0, 0, TAU, 32, Color(190 / 255.0, 170 / 255.0, 1.0, 0.6), 2.0)
	draw_set_transform(Vector2.ZERO)
	if hp < max_hp:
		draw_rect(Rect2(-17, -72, 34, 5), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(-17, -72, 34.0 * maxf(0.0, hp / max_hp), 5), Color("a58cff"))
	draw_rect(Rect2(-17, -66, 34, 3), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(-17, -66, 34, 3), Color("7d6be0"))   # the copy's own mana (never spent)
