class_name EnemyStatus
extends RefCounted
## Effects abilities put on one enemy: rooted, slowed, poisoned, dragged underground (web rootT, slowT, psn, ug).

const RESPAWN := 60.0

var root_t := 0.0
var slow_t := 0.0
var fws_t := 0.0    # Feid slow (web _fwsT / _fwsP)
var fws_p := 0.0
var under := false
var frz_t := 0.0   # locked in ice by the Frost Charm (web frzT)
var psn := 0.0      # poison time left
var pdps := 0.0
var prt := 0.0      # poison: share of max health per second
var ptk := 0.0
var sb := 0.0       # Spore "burst": poison spreads when this enemy dies
var psn_by: Node = null
var last_ally: Node = null   # the creature / copy that hit last (web _lp, _lpt)
var last_ally_ms := 0

func clear() -> void:
	root_t = 0.0
	slow_t = 0.0
	fws_t = 0.0
	psn = 0.0
	sb = 0.0
	frz_t = 0.0
	last_ally = null

## Web icD(): returns the enemy's time step (0 while rooted, .35 while slowed). Poison runs on real time.
func tick(e: EnemyBase, dt: float) -> float:
	if under:
		return 0.0
	_poison(e, dt)
	var k := 1.0
	if root_t > 0.0:
		root_t -= dt
		k = 0.0
	elif frz_t > 0.0:
		frz_t -= dt
		k = 0.0
		if frz_t <= 0.0:
			_thaw(e)
	elif slow_t > 0.0:
		slow_t -= dt
		k = 0.35
	if fws_t > 0.0:
		fws_t -= dt
		k *= 1.0 - fws_p
	return dt * k

func _thaw(e: Node2D) -> void:
	SpellFx.burst(e.get_parent(), e.global_position, FrostCast.ICE, 30 if e is EnemyBase and e.is_big() else 18, 150.0, 30.0)
	Snd.play("shatter", e.global_position)

## For creatures that are not EnemyBase: the time left to them while frozen or slowed.
func cold_dt(e: Node2D, dt: float) -> float:
	if frz_t > 0.0:
		frz_t -= dt
		if frz_t <= 0.0:
			_thaw(e)
		return 0.0
	if slow_t > 0.0:
		slow_t -= dt
		return dt * 0.35
	return dt

func _poison(e: EnemyBase, dt: float) -> void:
	if psn <= 0.0 or e.hp <= 0:
		return
	psn -= dt
	ptk -= dt
	if ptk <= 0.0:
		ptk = 1.0
		var n := maxi(1, int(roundf(pdps + e.max_hp * prt)))
		FloatText.spawn(e.get_parent(), e.global_position, 60.0, "-%d" % n, Color("a6e36a"), 0.7)
		e.magic_hit(n, Vector2.ZERO, 0.0, psn_by, true)
		e.soft_hit = 2
	if psn <= 0.0:
		psn = 0.0
		sb = 0.0

## Web poison(): returns true when the enemy was not poisoned before.
func poison(dps: float, dur: float, rot: float, by: Node, burst := 0.0) -> bool:
	var fresh := psn <= 0.0
	psn = maxf(psn, dur)
	pdps = dps if fresh else maxf(pdps, dps)
	prt = rot if fresh else maxf(prt, rot)
	sb = maxf(sb, burst)
	psn_by = by
	if fresh:
		ptk = 1.0
	return fresh
