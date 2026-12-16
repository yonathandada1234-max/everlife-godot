class_name FeidClone
extends Node2D
## A copy of the player woven from Feid that fights beside them (web fwUpdClone, fwDrawClone).
## It carries the player's weapon; its use of abilities is in feid_clone_caster.gd.

const TILT := 0.78
const ATK_TIME := 0.25

var feid: FeidPowers
var pct := 0.5          # its share of the player's stats (mana, abilities)
var atk_pct := 0.5      # its share of the player's attack
var hp := 70.0
var max_hp := 70.0
var t := 15.0
var index := 0
var speed := 0.0
var react := false
var damage_taken := 1.0
var taunt := 0.0        # Phantom Guardian: foes this close turn on it (never bosses)
var guardian := false
var mana := 0.0
var fs := 1.0
var facing := Vector2.RIGHT
var walk := 0.0
var atk := 0.0
var cd := 0.5
var emp_until := 0.0
var emp_pct := 0.0
var focus_until := 0.0  # Absolute Focus
var focus_dmg := 0.0
var focus_aspd := 0.0
var focus_mana := 0.0
var guard_hp := 0.0     # its own Feid Shield
var guard_t := 0.0
var _hit_done := true
var _mv := 0.0
var _age := 0.0
var _target: Node = null
var _step_k := 0
# getting about (FeidCloneWalk)
var way := Vector2.INF
var nav_t := 0.0
var side := 0.0
var stuck_t := 0.0
var stuck_from := Vector2.INF
var _walking := false
var ignore: Node = null     # a foe it could not reach, left alone for a moment
var ignore_t := 0.0
var _look := Node2D.new()

func setup(st: Dictionary, i: int) -> void:
	index = i
	pct = st["pct"]
	atk_pct = st["atk_pct"]
	max_hp = st["hp"]
	hp = max_hp
	t = st["dur"]
	speed = st["speed"]
	react = st["react"]
	damage_taken = 1.0 - float(st["dr"])
	taunt = st["taunt"]
	guardian = st["spec"] == "guardian"
	fs = feid.player.face_side
	facing = feid.player.facing
	mana = max_mana()
	if react:
		cd = 0.2

func _ready() -> void:
	add_to_group("allies")
	add_child(_look)
	_look.draw.connect(_paint_body)

## The hero's body, batched into a few draw calls the same way the hero is (see DrawBatch).
func _paint_body() -> void:
	var b := DrawBatch.new(_look)
	b.round_caps = true
	PlayerArt.draw(b, PlayerArt.pose(feid.caster.state().bag, fs, walk, _mv, atk, facing))
	b.flush()

func max_mana() -> float:
	return Stats.max_mana(feid.caster.state()) * pct

## Attack multiplier from Soul Empowerment and Absolute Focus, added together.
func power() -> float:
	var now := FeidPassives.now_s()
	return 1.0 + (emp_pct if emp_until > now else 0.0) + (focus_dmg if focus_until > now else 0.0)

func sparks(n: int) -> void:
	SpellFx.burst(feid.caster.world(), global_position, FeidPassives.COLORS, n, 140.0, 30.0)

func unravel() -> void:
	if is_queued_for_deletion():
		return
	sparks(20)
	Snd.play("shade", global_position, true)
	queue_free()

## Web fwCloneDmg(): the player's weapon, at the copy's share of strength.
func damage() -> int:
	var base := Stats.weapon_damage(feid.caster.state()) + feid.passives.infusion()
	return int(roundf(roundf(base) * atk_pct * power()))

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	t -= dt
	_age += dt
	ignore_t -= dt
	if ignore_t <= 0.0:
		ignore = null
	if t <= 0.0 or hp <= 0.0:
		unravel()
		return
	var player := feid.player
	var me := player.global_position
	var from_player := AbilityWorld.dist(global_position, me)
	if from_player > 700.0:
		FeidCloneWalk.warp(self)
	if not is_instance_valid(_target) or _target.hp <= 0 or _target.status.under or AbilityWorld.dist(_target.global_position, global_position) > 400.0:
		_target = feid.nearest(feid.foes().filter(func(o): return o != ignore and AbilityWorld.dist(o.global_position, me) < 480.0), global_position, 400.0 if react else 320.0)
	var sp := 195.0 * Stats.move_mult(feid.caster.state()) * (1.0 + speed)
	var moving := false
	if _target:
		var d := AbilityWorld.dist(_target.global_position, global_position)
		var u := AbilityWorld.toward(global_position, _target.global_position)
		var goal: Vector2 = _target.global_position
		if guardian:   # it stands on the player's side of the foe, between the two
			var back := AbilityWorld.toward(goal, me)
			goal += Vector2(back.x * 45.0, back.y * 45.0 * TILT)
		_walking = d > (46.0 if _walking else 56.0)   # it closes right in before stopping, so the legs do not flicker
		if _walking:
			moving = FeidCloneWalk.toward(self, goal, sp, dt)
		if atk <= 0.0:
			facing = u
			if absf(u.x) > 0.2:
				fs = 1.0 if u.x > 0 else -1.0
		cd -= dt * (1.0 + (focus_aspd if focus_until > FeidPassives.now_s() else 0.0))
		if cd <= 0.0 and atk <= 0.0 and d <= 56.0 + 14.0:
			atk = ATK_TIME
			_hit_done = false
			cd = float(ItemData.weapon(feid.caster.state().bag.weapon_id())["cd"]) / Stats.attack_speed_mult(feid.caster.state()) * (0.95 if react else 1.05)
	else:
		cd = maxf(cd - dt, 0.0)
		var beside: float = (-30.0 if player.face_side > 0 else 30.0) + [0.0, -40.0, 40.0][index % 3]
		var goal := me + Vector2(-player.facing.x * 46.0 + beside, -player.facing.y * 30.0 * TILT + 10.0)
		# sets off once left behind, then keeps pace until it is back in its place
		var off := AbilityWorld.dist(goal, global_position)
		_walking = off > (1.0 if _walking else 30.0)
		if _walking:
			var pace := maxf(sp * 1.5 if from_player > 260.0 else sp, player.velocity.length() * 1.15)
			moving = FeidCloneWalk.toward(self, goal, pace, dt)
			if absf(goal.x - global_position.x) > 4.0:
				fs = 1.0 if goal.x > global_position.x else -1.0
				facing = Vector2(fs, 0)
	FeidCloneCaster.tick(self, _target, dt)
	if _walking:
		FeidCloneWalk.watch(self, dt)
	else:
		stuck_t = 0.0
		stuck_from = global_position
	FeidCloneWalk.spread(self, 24.0, dt)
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
	# a body costs as much to paint as the hero: 30 times a second is enough for a copy, and only on screen
	if (Engine.get_physics_frames() + index) % 2 == 0 and ViewUtil.near_view(self, global_position, 80.0):
		_look.queue_redraw()
		queue_redraw()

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
		o.magic_hit(maxi(1, int(roundf(dm * o.status.taken(true)))), v.normalized(), 180.0, feid.player)

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var time := Time.get_ticks_msec() / 1000.0
	_batch.draw_set_transform(Vector2(0, -26), 0, Vector2(1, 46.0 / 40.0))
	_batch.draw_circle(Vector2.ZERO, 36.0, Color(155 / 255.0, 124 / 255.0, 240 / 255.0, 0.2))
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT * 0.5))
	_batch.draw_arc(Vector2.ZERO, 18.0 + sin(time * 5.0) * 2.0, 0, TAU, 32, Color(190 / 255.0, 170 / 255.0, 1.0, 0.6), 2.0)
	_batch.draw_set_transform(Vector2.ZERO)
	if guard_hp > 0.0:
		var a := facing.angle()
		_batch.draw_arc(Vector2(0, -28), 34.0, a - 0.9, a + 0.9, 16, Color(230 / 255.0, 220 / 255.0, 1.0, 0.9), 4.0, true)
	if hp < max_hp:
		_batch.draw_rect(Rect2(-17, -72, 34, 5), Color(0, 0, 0, 0.45))
		_batch.draw_rect(Rect2(-17, -72, 34.0 * maxf(0.0, hp / max_hp), 5), Color("a58cff"))
	_batch.draw_rect(Rect2(-17, -66, 34, 3), Color(0, 0, 0, 0.45))
	_batch.draw_rect(Rect2(-17, -66, 34.0 * clampf(mana / maxf(1.0, max_mana()), 0.0, 1.0), 3), Color("7d6be0"))
