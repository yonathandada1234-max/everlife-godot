class_name Creature
extends Node2D
## An awakened tree or bush fighting for its Druid (web updPlants, plNav, plGrow, plDie).

const TILT := 0.78

var powers: DruidPowers
var kind := "tree"
var src: ForestObject
var hp := 100.0
var max_hp := 100.0
var atk0 := 10.0
var stacks := 0
var fs := 1.0
var walk := 0.0
var moving := false
var flash := 0.0
var cd := 0.8
var swing := 0.0
var wake := 1.0
var war_t := 0.0      # inside a War Blossom
var war_dmg := 0.0
var war_aspd := 0.0
var rage_t := 0.0     # Vengeful Guardian
var rage_dmg := 0.0
var rage_aspd := 0.0
var haste_t := 0.0    # quick on its feet for a moment
var haste := 0.0
var hits := 0
var shielded_at := -10.0
var emp_until := 0.0   # Feid Empowerment
var emp_pct := 0.0
var focus_until := 0.0   # Absolute Focus (Feid Distortion)
var focus_dmg := 0.0
var focus_aspd := 0.0
var seed_a := 0.0

var _ignore: Node = null
var _ignore_t := 0.0
var _check_pos := Vector2.INF
var _check_t := 0.0
var _nav_t := 0.0
var _way := []          # trail point being walked to
var _trail_from := 0
var _side := 0.0
var _look: CreatureLook

var damage_taken := 1.0   # share of a foe's blow it really takes
var knock := 1.0          # share of the knockback it really takes (Rooted Strength)
var _g := {}              # what one growth gives (DruidStats.growth)

func _ready() -> void:
	add_to_group("allies")
	seed_a = -1.0 if randf() < 0.5 else 1.0
	knock = 1.0 - AbilityTree.bonus(powers.caster.state().classes, "d_wake", "summon_kbres")
	_g = DruidStats.growth(powers.caster.state())
	_look = CreatureLook.new()
	_look.c = self
	add_child(_look)
	_resize()

## Bonuses of one kind are added together, then applied once.
func attack_power() -> float:
	var up := 0.0
	up += float(_g["atk"]) * stacks
	up += war_dmg if war_t > 0.0 else 0.0
	up += rage_dmg if rage_t > 0.0 else 0.0
	up += emp_pct if emp_until > FeidPassives.now_s() else 0.0
	up += powers.over_dmg()
	up += focus_dmg if focus_until > FeidPassives.now_s() else 0.0
	return atk0 * (1.0 + up)

func attack_speed() -> float:
	return maxf(0.3, 1.0 + DruidStats.summon_aspd(powers.caster.state()) + float(_g["aspd"]) * stacks + (war_aspd if war_t > 0.0 else 0.0) + (rage_aspd if rage_t > 0.0 else 0.0) + (focus_aspd if focus_until > FeidPassives.now_s() else 0.0))

func move_speed() -> float:
	return 1.0 + float(_g["speed"]) * stacks + (haste if haste_t > 0.0 else 0.0)

func _resize() -> void:
	var big := 1.45 if kind == "tree" and DruidStats.spec(powers.caster.state(), "d_wake") == "guardian" else 1.0
	scale = Vector2.ONE * big * (1.0 + float(_g["size"]) * stacks)

## `in_combat`: it fell fighting (only then do the death effects of the passives happen).
func die(in_combat := false) -> void:
	if is_queued_for_deletion():
		return
	Snd.play("crk", global_position)
	hp = 0.0
	powers.creatures.erase(self)
	var w := powers.caster.world()
	SpellFx.burst(w, global_position, SpellFx.LEAVES, 26 if kind == "tree" else 12, 150.0, 40.0 if kind == "tree" else 12.0)
	SpellFx.burst(w, global_position, SpellFx.DIRT, 8)
	src.regrow_at = powers.now + DruidPowers.num("wake", "regrow")
	if not powers.sleeping.has(src):
		powers.sleeping.append(src)
	if in_combat:
		DruidHooks.on_summon_death(powers, self)
	queue_free()

func grow(n: int) -> void:
	var cap := DruidStats.growth_cap(powers.caster.state())
	n = mini(n, cap - stacks)
	if n <= 0:
		return
	stacks += n
	var m := roundf(float(DruidStats.creature(powers.caster.state(), kind)["hp"]) * (1.0 + float(_g["hp"]) * stacks))
	hp += maxf(0.0, m - max_hp)
	max_hp = maxf(max_hp, m)
	_resize()
	powers.text(global_position, 110.0 if kind == "tree" else 50.0, "Growth %d" % stacks, "d7f5b0", 1.1)

## Eternal Growth: a new creature takes what fallen ones left.
func take_pool() -> void:
	var n := int(powers.pool)
	if n <= 0:
		return
	var before := stacks
	grow(n)
	powers.pool -= stacks - before

func _physics_process(dt: float) -> void:
	var player := powers.player
	if not player.is_alive() or DialogBox.is_open:
		return
	if hp <= 0.0:
		die(true)
		return
	cd -= dt
	flash -= dt
	war_t -= dt
	rage_t -= dt
	haste_t -= dt
	if swing > 0.0:
		swing -= dt
	if wake > 0.0:
		wake -= dt * 1.6
		return
	_act(dt)

func _act(dt: float) -> void:
	var player := powers.player
	var me := player.global_position
	var W: Dictionary = GameData.of("abilities")["druid"]["wake"]
	var K: Dictionary = W[kind]
	var reach: float = K["reach"] * (1.0 + float(_g["reach"]) * stacks)
	if _ignore_t > 0.0:
		_ignore_t -= dt
	else:
		_ignore = null
	var T: Node = null
	var bd := 9e9
	var foes := powers.foes()
	for o in foes:
		if o == _ignore or AbilityWorld.dist(o.global_position, me) > W["leash"]:
			continue
		var d := AbilityWorld.dist(o.global_position, global_position)
		if d < bd:
			bd = d
			T = o
	var goal := Vector2.ZERO
	var sp: float
	var stop: float
	if T:
		goal = T.global_position
		sp = K["speed"]
		stop = reach - 8.0
	else:
		var an := 0.7 + powers.creatures.find(self) * 1.95
		var rr: float = K["ring"]
		goal = me + Vector2(cos(an) * rr, sin(an) * rr * 0.55 * TILT + 10.0)
		sp = K["follow"]
		stop = 18.0
		if AbilityWorld.blocked(self, goal):
			goal = me
			stop = 64.0
	var v := Vector2(goal.x - global_position.x, (goal.y - global_position.y) / TILT)
	var d := maxf(v.length(), 1.0)
	moving = false
	if d > stop:
		var k := 1.0 if T else minf(2.4, 1.0 + d / 240.0)
		moving = _navigate(goal, sp * k * move_speed(), dt)
		_stuck_check(T, dt)
	else:
		_check_t = 0.0
		_check_pos = global_position
	if absf(v.x) > 2.0:
		fs = 1.0 if v.x > 0 else -1.0
	if moving:
		walk += dt * (8.0 if kind == "tree" else 12.0)
	if not T and AbilityWorld.dist(global_position, me) > W["warp"]:
		warp()
	if T and bd <= reach and cd <= 0.0:
		_strike(T, foes, K)

func _stuck_check(T: Node, dt: float) -> void:
	if _check_pos == Vector2.INF:
		_check_pos = global_position
		_check_t = 0.0
	_check_t += dt
	if _check_t >= (1.6 if T else 1.2):
		var moved := AbilityWorld.dist(global_position, _check_pos)
		_check_t = 0.0
		_check_pos = global_position
		if moved < 14.0:
			if T:
				_ignore = T
				_ignore_t = 3.0
			else:
				warp()

func _strike(T: Node, foes: Array, K: Dictionary) -> void:
	cd = float(K["hit_cd"]) / attack_speed()
	swing = 0.28
	hits += 1
	var dir := AbilityWorld.toward(global_position, T.global_position)
	var n := attack_power()
	var count := 1
	var dealt := _blow(T, n, dir, K["kb"])
	var w := powers.caster.world()
	var area := AbilityTree.value(powers.caster.state().classes, "d_wake", "area_r") if kind == "tree" else 0.0
	if area > 0.0:   # Ancient Guardian
		for o in foes:
			if o != T and o.hp > 0 and AbilityWorld.dist(o.global_position, T.global_position) < area:
				dealt += _blow(o, n, dir, K["kb"])
				count += 1
		SpellFx.ring(w, T.global_position, area, 0.45, Color("c9a46a"))
		SpellFx.burst(w, T.global_position, SpellFx.DIRT, 8)
		Snd.play("rock", global_position)
	SpellFx.burst(w, T.global_position, [Color("f6ecc8")], 4, 90.0, 30.0)
	powers.auras.bond(dealt, self)

func _blow(o: Node, n: float, dir: Vector2, kb: float) -> float:
	var before: float = o.hp
	o.status.last_ally = self
	o.status.last_ally_ms = Time.get_ticks_msec()
	powers.hit(o, n, dir, kb, true)
	return maxf(0.0, before - maxf(0.0, o.hp))

## Straight when clear, else follow the trail the player walked, steering round small obstacles.
func _navigate(goal: Vector2, sp: float, dt: float) -> bool:
	_nav_t -= dt
	if _nav_t <= 0.0:
		_nav_t = 0.3
		_way = []
		if not AbilityWorld.los(self, global_position, goal):
			var n := 0
			for i in range(powers.trail.size() - 1, -1, -1):
				var q: Array = powers.trail[i]
				if n >= 45 or q[1] < _trail_from:
					break
				if AbilityWorld.dist(q[0], global_position) > 700.0:
					continue
				n += 1
				if AbilityWorld.los(self, global_position, q[0]):
					_way = q
					break
		else:
			_trail_from = powers.trail_seq
	var g := goal
	if not _way.is_empty():
		g = _way[0]
		if AbilityWorld.dist(g, global_position) < 14.0:
			_trail_from = _way[1]
			_nav_t = 0.0
	var v := Vector2(g.x - global_position.x, (g.y - global_position.y) / TILT)
	var d := maxf(v.length(), 1.0)
	var u := v / d
	var st := minf(d, sp * dt)
	if _step(u, st):
		_side = 0.0
		return true
	if _side == 0.0:
		_side = 1.0 if randf() < 0.5 else -1.0
	var sd := _side
	for r in [0.6 * sd, 1.2 * sd, -0.6 * sd, -1.2 * sd, 1.8 * sd, -1.8 * sd]:
		if _step(u.rotated(r), st):
			if absf(r) > 1.0:
				_side = 1.0 if r > 0 else -1.0
			return true
	_side = -sd
	return false

func _step(u: Vector2, st: float) -> bool:
	var q := global_position + Vector2(u.x * st, u.y * st * TILT)
	if AbilityWorld.blocked(self, q):
		return false
	global_position = q
	return true

func warp() -> void:
	var w := powers.caster.world()
	SpellFx.burst(w, global_position, SpellFx.LEAVES, 8, 100.0, 30.0)
	global_position = AbilityWorld.free_near(self, powers.player.global_position, 46.0 + (20.0 if kind == "tree" else 0.0))
	_way = []
	_nav_t = 0.0
	_check_pos = Vector2.INF
	_trail_from = powers.trail_seq
	SpellFx.burst(w, global_position, SpellFx.LEAVES, 10, 100.0, 30.0)
