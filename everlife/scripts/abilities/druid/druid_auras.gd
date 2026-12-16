class_name DruidAuras
extends RefCounted
## What the Druid's passives and specializations do over time or on a blow: Symbiosis, War Blossom,
## Poisoned Skin, healing zones, Nature's Bond.

var dp: DruidPowers
var _near_plant := false
var _war_t := 0.0
var _war_dmg := 0.0
var _war_as := 0.0
var _over_until := 0.0
var _over := 0.0
var _mana_t := 0.0
var _mana_used := 0.0
var _bond := 0.0         # fraction of a point of healing not shown yet
var _soft := 0.0         # the same for auras and healing zones
var _calm := 0.0         # time without an enemy near (ends the encounter)
var _tick := 0.0
var _skin := {}          # enemy -> seconds it stayed close

func war(dmg: float, aspd: float, secs: float) -> void:
	_war_dmg = dmg
	_war_as = aspd
	_war_t = secs

func war_aspd() -> float:
	return _war_as if _war_t > 0.0 else 0.0

func over_dmg() -> float:
	return _over if dp.now < _over_until else 0.0

## Added to the player's other attack bonuses.
func attack_bonus(physical: bool) -> float:
	var v := _war_dmg if _war_t > 0.0 else 0.0
	var s := dp.caster.state()
	if _near_plant:
		v += AbilityTree.value(s.classes, "d_wake", "aura_atk")
	if physical and dp.caster.info("d_thorn")["t"] > 0.0:
		v += float(DruidStats.thorn(s)["phys"])
	return v

## Kindred Grove: the summons receive more healing.
func summon_healing() -> float:
	return 1.0 + (float(DruidStats.bond(dp.caster.state())["summon_heal"]) if dp.passive("d_bond") else 0.0)

func tick(dt: float) -> void:
	_war_t -= dt
	_mana_t += dt
	if _mana_t >= 1.0:
		_mana_t = 0.0
		_mana_used = 0.0
	_tick += dt
	if _tick < 0.25:
		return
	var step := _tick
	_tick = 0.0
	if not dp.player.is_alive():
		_near_plant = false
		return
	var me := dp.player.global_position
	_plants(me, step)
	_zones(me, step)
	_skin_poison(me, step)
	_encounter(me, step)

func _soft_heal(n: float) -> void:
	_soft += n
	if _soft >= 1.0:
		var h := floorf(_soft)
		_soft -= h
		dp.heal(h, "b9f08a")

## Symbiosis: one aura, however many plants overlap.
func _plants(me: Vector2, step: float) -> void:
	var s := dp.caster.state()
	var r := AbilityTree.value(s.classes, "d_wake", "aura_r")
	_near_plant = r > 0.0 and s.classes.current == "druid" and dp.alive_list(dp.creatures).any(func(a): return a.hp > 0 and AbilityWorld.dist(a.global_position, me) < r)
	if _near_plant:
		_soft_heal(AbilityTree.value(s.classes, "d_wake", "aura_heal") * step)

## Cycle of Life: the strongest healing zone counts, they do not add up.
func _zones(me: Vector2, step: float) -> void:
	var mine := 0.0
	for z in dp.alive_list(dp.rot_plants):
		if z.heal > 0.0 and AbilityWorld.dist(me, z.global_position) < z.R:
			mine = maxf(mine, z.heal)
	if mine > 0.0:
		_soft_heal(mine * step)
	for a in dp.alive_list(dp.creatures):
		var best := 0.0
		for z in dp.rot_plants:
			if z.heal > 0.0 and AbilityWorld.dist(a.global_position, z.global_position) < z.R:
				best = maxf(best, z.heal)
		if best > 0.0:
			a.hp = minf(a.max_hp, a.hp + best * step * summon_healing())

## Poisoned Skin: enemies that stay close are poisoned without attacking.
func _skin_poison(me: Vector2, step: float) -> void:
	if not dp.passive("d_tox"):
		return
	var st := DruidStats.tox(dp.caster.state())
	if st["spec"] != "skin":
		return
	var near := {}
	for o in dp.foes():
		if AbilityWorld.dist(o.global_position, me) > st["near_r"] + (20.0 if o.is_big() else 0.0):
			continue
		near[o] = float(_skin.get(o, 0.0)) + step
		if near[o] >= st["near_secs"]:
			DruidHooks.blood_poison(dp, o, st)
	_skin = near

## Eternal Growth's pool empties when the fight is over.
func _encounter(me: Vector2, step: float) -> void:
	if dp.pool <= 0.0:
		return
	_calm = 0.0 if dp.foes().any(func(o): return AbilityWorld.dist(o.global_position, me) < 600.0) else _calm + step
	if _calm > 5.0:
		dp.pool = 0.0

## Nature's Bond: part of what a creature deals comes back to the Druid.
func bond(dealt: float, from: Creature) -> void:
	if dealt <= 0.0 or not dp.passive("d_bond") or not dp.player.is_alive():
		return
	var s := dp.caster.state()
	var st := DruidStats.bond(s)
	if AbilityWorld.dist(from.global_position, dp.player.global_position) > st["radius"]:
		return
	if st["spec"] == "energy":
		var got := minf(dealt * float(st["mana_pct"]), float(st["mana_cap"]) - _mana_used)
		if got > 0.0:
			_mana_used += got
			dp.caster.gain(got)
		return
	if st["spec"] == "overgrowth" and s.hp >= s.max_hp - 0.5:
		_over = st["over_dmg"]
		_over_until = dp.now + float(st["over_t"])
		return
	var more: float = st["heal"] + (float(st["low_heal"]) if s.hp < s.max_hp * 0.5 else 0.0)
	_bond += dealt * float(st["pct"]) * (1.0 + more)
	if _bond >= 1.0:
		var h := floorf(_bond)
		_bond -= h
		dp.heal(h, "b9f08a")

## Mutual Bond: the player's weapon blows heal the injured creatures.
func weapon_hit(dealt: float) -> void:
	if dealt <= 0.0 or not dp.passive("d_bond"):
		return
	var pct := float(DruidStats.bond(dp.caster.state())["weapon_heal"])
	if pct <= 0.0:
		return
	var hurt := dp.alive_list(dp.creatures).filter(func(a): return a.hp > 0 and a.hp < a.max_hp)
	for a in hurt:
		a.hp = minf(a.max_hp, a.hp + dealt * pct / hurt.size() * summon_healing())
