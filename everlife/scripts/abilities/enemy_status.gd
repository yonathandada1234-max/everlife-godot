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
var carry := 0.0    # poison: fraction of a point left over from earlier ticks
var cloud_dps := 0.0   # poisoned by a Spore Cloud of this strength (Pandemic)
var blood_dps := 0.0   # poisoned by Toxic Blood of this strength (Contagious Blood)
var vuln := 0.0        # takes this much more damage (spores), until vuln_until
var vuln_summons := false
var vuln_until := 0
var psn_by: Node = null
var last_ally: Node = null   # the creature / copy that hit last (web _lp, _lpt)
var last_ally_ms := 0
# world expansion: poison arrows, wine arrows, the Chill Stone (all hidden: nothing is shown on screen)
var venom_t := 0.0     # ramping arrow poison, apart from the Druid's
var venom_k := 0       # ticks dealt since it took hold
var venom_next := 0.0
var venom_by: Node = null
var _venom: Dictionary = {}
var wine := 0.0        # drunkenness gathering
var wine_idle := 0.0
var wine_wait := 0.0   # no more drink for this long
var drunk_t := 0.0
var _wine: Dictionary = {}
var cold := 0.0        # freeze gathering (Chill Stone)
var cold_idle := 0.0
var cold_wait := 0.0   # thawed just now: no more cold for this long
var chill_t := 0.0     # the slight drag of the cold
var _cold: Dictionary = {}

func clear() -> void:
	root_t = 0.0
	slow_t = 0.0
	fws_t = 0.0
	psn = 0.0
	cloud_dps = 0.0
	blood_dps = 0.0
	carry = 0.0
	vuln_until = 0
	frz_t = 0.0
	last_ally = null
	sober()

## What the new effects leave behind is gone with death.
func sober() -> void:
	venom_t = 0.0
	venom_k = 0
	wine = 0.0
	wine_wait = 0.0
	drunk_t = 0.0
	cold = 0.0
	cold_wait = 0.0
	chill_t = 0.0

## Web icD(): returns the enemy's time step (0 while rooted, .35 while slowed). Poison runs on real time.
## The last frame any creature wore a cold or wine mark (FrostMarks only paints then).
static var marked := -10

func tick(e: EnemyBase, dt: float) -> float:
	if under:
		return 0.0
	if frz_t > 0.0 or slow_t > 0.0 or drunk_t > 0.0:
		marked = Engine.get_process_frames()
	_poison(e, dt)
	_venom_tick(e, dt)
	_fade_meters(dt)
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
	if chill_t > 0.0:
		chill_t -= dt
		k *= 1.0 - float(_cold.get("slow", 0.0))
	return dt * k

func _thaw(e: Node2D) -> void:
	SpellFx.burst(e.get_parent(), e.global_position, FrostCast.ICE, 30 if e is EnemyBase and e.is_big() else 18, 150.0, 30.0)
	Snd.play("shatter", e.global_position)

## For creatures that are not EnemyBase: the time left to them while frozen or slowed.
func cold_dt(e: Node2D, dt: float) -> float:
	if frz_t > 0.0 or slow_t > 0.0:
		marked = Engine.get_process_frames()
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
		carry += pdps + e.max_hp * prt
		var n := maxi(1, int(carry))
		carry = maxf(0.0, carry - n)
		FloatText.spawn(e.get_parent(), e.global_position, 60.0, "-%d" % n, Color("a6e36a"), 0.7)
		e.magic_hit(n, Vector2.ZERO, 0.0, psn_by, true)
		e.soft_hit = 2
	if psn <= 0.0:
		psn = 0.0
		cloud_dps = 0.0
		blood_dps = 0.0

## Web poison(): returns true when the enemy was not poisoned before.
func poison(dps: float, dur: float, rot: float, by: Node) -> bool:
	var fresh := psn <= 0.0
	psn = maxf(psn, dur)
	pdps = dps if fresh else maxf(pdps, dps)
	prt = rot if fresh else maxf(prt, rot)
	psn_by = by
	if fresh:
		ptk = 1.0
		carry = 0.0
	return fresh

## The enemy takes `more` extra damage for `secs` (the strongest wins, never added up).
func weaken(more: float, summons: bool, secs: float) -> void:
	var now := Time.get_ticks_msec()
	if now > vuln_until:
		vuln = 0.0
		vuln_summons = false
	vuln = maxf(vuln, more)
	vuln_summons = vuln_summons or summons
	vuln_until = maxi(vuln_until, now + int(secs * 1000.0))

## Damage multiplier for a blow by the player (`summon`: by one of their creatures).
func taken(summon := false) -> float:
	if Time.get_ticks_msec() > vuln_until or (summon and not vuln_summons):
		return 1.0
	return 1.0 + vuln

# ---- world expansion ----
## A poison arrow: each second bites harder than the last, up to a ceiling. Another arrow only starts the
## time over: it neither stacks nor winds the ramp back.
func envenom(d: Dictionary, by: Node) -> void:
	if venom_t <= 0.0:
		venom_k = 0
		venom_next = 1.0
	_venom = d
	venom_t = float(d["dur"])
	venom_by = by

func _venom_tick(e: EnemyBase, dt: float) -> void:
	if venom_t <= 0.0 or e.hp <= 0:
		return
	venom_t -= dt
	venom_next -= dt
	if venom_next > 0.0:
		return
	venom_next += 1.0
	var n := mini(int(_venom["max"]), int(_venom["start"]) + venom_k * int(_venom["step"]))
	venom_k += 1
	FloatText.spawn(e.get_parent(), e.global_position, 74.0, "-%d" % n, Color("7fd13a"), 0.7)
	e.magic_hit(n, Vector2.ZERO, 0.0, venom_by if is_instance_valid(venom_by) else null, true)
	e.soft_hit = 2

## A wine arrow: enough of them and the head swims (see EnemyBase.drunk_foe).
func drink(e: EnemyBase, d: Dictionary) -> void:
	if drunk_t > 0.0 or wine_wait > 0.0:
		return
	var boss := FrostCast.is_boss_foe(e)
	_wine = d
	wine += float(d["per"])
	wine_idle = 0.0
	if wine < float(d["need_boss"] if boss else (d["need_big"] if e.is_big() else d["need"])):
		return
	wine = 0.0
	drunk_t = float(d["boss_dur"] if boss else d["dur"])
	wine_wait = drunk_t + float(d["immune"])
	e.foe = null
	FloatText.spawn(e.get_parent(), e.global_position, 90.0, "Hic!", Color("ff9ec4"), 1.0)

## A weapon blow with the Chill Stone: `amount` gathers until the foe freezes. Great foes take far more.
func chill(o: Node2D, d: Dictionary, amount: float) -> void:
	if frz_t > 0.0 or cold_wait > 0.0:
		return
	var boss := FrostCast.is_boss_foe(o)
	_cold = d
	cold += amount
	cold_idle = 0.0
	chill_t = float(d["slow_t"])
	var big: bool = o is EnemyBase and o.is_big()
	if cold < float(d["need_boss"] if boss else (d["need_big"] if big else d["need"])):
		return
	cold = 0.0
	chill_t = 0.0
	frz_t = float(d["boss_freeze"] if boss else d["freeze"])
	cold_wait = frz_t + float(d["boss_resist"] if boss else d["resist"])
	if o is EnemyBase and o.st == "aim":
		o.st = "idle"
	Snd.play("icex", o.global_position)
	SpellFx.burst(o.get_parent(), o.global_position, FrostCast.ICE, 14, 120.0, 25.0)

func _fade_meters(dt: float) -> void:
	drunk_t = maxf(0.0, drunk_t - dt)
	wine_wait = maxf(0.0, wine_wait - dt)
	cold_wait = maxf(0.0, cold_wait - dt)
	if wine > 0.0:
		wine_idle += dt
		if wine_idle > float(_wine["decay_after"]):
			wine = maxf(0.0, wine - float(_wine["decay"]) * dt)
	if cold > 0.0:
		cold_idle += dt
		if cold_idle > float(_cold["decay_after"]):
			cold = maxf(0.0, cold - float(_cold["decay"]) * dt)
