class_name Allies
extends RefCounted
## What enemies see of the summoned fighters (web DA, PLN, FWC): the Hart Charm's deer, the Druid's awakened
## trees and bushes and the Feid copy. They are in the group "allies" and have `hp`.
## Web skTarget / bossTarget / bossPick / hitAlly.

const TILT := 0.78
const REACH := 380.0        # ordinary foes turn on a summon this near
const BOSS_REACH := 420.0
const BLOOD := [Color("a93226"), Color("7b241c"), Color("cf4b3a")]

static func living(tree: SceneTree) -> Array:
	return tree.get_nodes_in_group("allies").filter(func(a): return a.hp > 0 and not a.is_queued_for_deletion())

static func _d(a: Vector2, b: Vector2) -> float:
	return Vector2(a.x - b.x, (a.y - b.y) / TILT).length()

## The nearest of `player` (may be null) and the summons within `reach` of `from`. A Phantom Guardian that is
## close enough comes first, unless the foe cannot be taunted (bosses).
static func pick(tree: SceneTree, from: Vector2, player: Node2D, reach: float, taunted := true) -> Node2D:
	if taunted:
		for a in living(tree):
			if a is FeidClone and a.taunt > 0.0 and _d(a.global_position, from) <= a.taunt:
				return a
	var best := player
	var near := _d(player.global_position, from) if player else 1.0e9
	for a in living(tree):
		var d := _d(a.global_position, from)
		if d < reach and d < near:
			near = d
			best = a
	return best

## A foe's blow lands on a summon. `mult` is the strength of the blow (1 = an arrow).
static func hurt(a: Node2D, dir: Vector2, mult: float) -> void:
	if a.hp <= 0:
		return
	var dr: float = a.damage_taken if "damage_taken" in a else 1.0
	var dmg := maxf(1.0, roundf(14.0 * DayNight.damage_mult() * mult * dr))
	dmg *= _shielded(a, dmg)
	a.hp -= dmg
	var push: float = 12.0 * (a.knock if a is Creature else 1.0)
	var to := a.global_position + Vector2(dir.x * push, dir.y * push * TILT)
	if not AbilityWorld.blocked(a, to):
		a.global_position = to
	a.modulate = Color(2.0, 2.0, 2.0, a.modulate.a)
	var back := a.create_tween().set_parallel()
	for channel in ["modulate:r", "modulate:g", "modulate:b"]:
		back.tween_property(a, channel, 1.0, 0.15)
	SpellFx.burst(a.get_parent(), a.global_position, BLOOD, 8, 90.0, 26.0)
	Snd.play("flesh", a.global_position)

## Share of a blow left after a summon's shields: a Feid dome, Soul Protection, a copy's own Feid Shield.
static func _shielded(a: Node2D, dmg: float) -> float:
	var left := dmg
	for d in a.get_tree().get_nodes_in_group("domes"):
		left *= d.shelter(a, left)
	if left > 0.0 and a.has_meta("ward"):
		var w: Array = a.get_meta("ward")
		if FeidPassives.now_s() <= w[1]:
			var took := minf(w[0], left)
			w[0] -= took
			left -= took
	if left > 0.0 and a is FeidClone and a.guard_hp > 0.0:
		var took := minf(a.guard_hp, left)
		a.guard_hp -= took
		left -= took
	return left / dmg

## A marked area: every summon whose feet `inside` accepts is struck.
static func hurt_area(tree: SceneTree, from: Vector2, inside: Callable, mult: float) -> void:
	for a in living(tree):
		if inside.call(a.global_position):
			var v := Vector2(a.global_position.x - from.x, (a.global_position.y - from.y) / TILT)
			hurt(a, v.normalized(), mult)
