class_name FeidPassives
extends Node
## Infusion, Pulse and Distortion, and the buffs the Feidweaver is carrying (web fwInf, fwPulse, fwUpdDist).
## What a kill gives is in feid_kills.gd.

const COLORS := [Color("9b7cf0"), Color("6fb6ff"), Color("e6dcff"), Color("bfe0ff")]
const TILT := 0.78

var feid: FeidPowers
var distorting := false
var _still := 0.0
var _last := Vector2.ZERO
var _fade := 0.0
var _press_t := 0.0
var _emp_until := 0.0
var _emp_pct := 0.0
var _emp_stacks := 0        # Battle Frenzy
var _emp_aspd := 0.0
var _emp_move := 0.0
var _over_until := 0.0      # Arcane Overflow
var _over_pct := 0.0
var _ward := 0.0            # Soul Protection
var _ward_until := 0.0
var _blade_until := 0.0     # Spellblade
var _strikes := 0           # Feid Strike
var _thief_at := 0.0        # Energy Thief: start of the current second, and what it gave in it
var _thief_got := 0.0
var _pulse_at := 0.0
var _trails: FeidTrails
var _ring: DistortionRing

static func now_s() -> float:
	return Time.get_ticks_msec() / 1000.0

func _ready() -> void:
	_ring = DistortionRing.new()
	_ring.passives = self
	add_child(_ring)
	_trails = FeidTrails.new()
	_trails.passives = self
	add_child(_trails)

func reset() -> void:
	distorting = false
	_still = 0.0

## Something of the path is still running (cleared when the path is left).
func busy() -> bool:
	return distorting or _trails.any() or _ward > 0.0 or _emp_until > now_s()

func clear_buffs() -> void:
	_emp_until = 0.0
	_over_until = 0.0
	_ward = 0.0
	_blade_until = 0.0
	_trails.clear()

# ---- buffs ----
## Attack bonus from Soul Empowerment (web fwEmpM).
func empower() -> float:
	return 1.0 + (_emp_pct * maxi(1, _emp_stacks) if _emp_until > now_s() else 0.0)

## Arcane Overflow's magic bonus.
func overflow() -> float:
	return _over_pct if _over_until > now_s() else 0.0

## Multiplier of ability damage: the bonuses are added, not multiplied.
func ability_power() -> float:
	return empower() + overflow()

func aspd_bonus() -> float:
	return _emp_aspd * _emp_stacks if _emp_until > now_s() else 0.0

func move_bonus() -> float:
	return _emp_move * _emp_stacks if _emp_until > now_s() else 0.0

func empower_self(pct: float, secs: float, max_stacks: int, aspd: float, move: float) -> void:
	_emp_stacks = mini(max_stacks, _emp_stacks + 1) if max_stacks > 0 and _emp_until > now_s() else 1
	_emp_until = now_s() + secs
	_emp_pct = pct
	_emp_aspd = aspd
	_emp_move = move

func emp_stacks() -> int:
	return _emp_stacks if _emp_until > now_s() else 1

func overflow_start(pct: float, secs: float) -> void:
	_over_pct = pct
	_over_until = now_s() + secs

## A shield refreshes to its own size; capacities are never added together.
func ward_up(amount: float, secs: float) -> void:
	_ward = amount
	_ward_until = now_s() + secs

## Returns the share of a blow that gets past Soul Protection.
func ward_take(dmg: float) -> float:
	if _ward <= 0.0 or now_s() > _ward_until or dmg <= 0.0:
		return 1.0
	var took := minf(_ward, dmg)
	_ward -= took
	return 1.0 - took / dmg

# ---- Feid Infusion ----
## Extra weapon damage from Magic (never for Magic weapons, web fwInf).
func infusion(charged := false) -> float:
	if not feid.passive("f_inf"):
		return 0.0
	var s := feid.caster.state()
	if String(ItemData.weapon(s.bag.weapon_id()).get("tag", "")).begins_with("Magic"):
		return 0.0
	var st := FeidStats.inf(s)
	var p: float = st["conv"]
	if st["spec"] == "arcane":   # Conversion ranks are inside the 5%: they strengthen charged blows instead
		p *= 1.0 + AbilityTree.bonus(s.classes, "f_inf", "special")
	if charged:
		p += float(st["charged"]) + (AbilityTree.bonus(s.classes, "f_inf", "conv") if st["spec"] == "arcane" else 0.0)
	return Stats.av(s, "mag") * 2.0 * p

## A successful active cast charges the blade.
func on_cast() -> void:
	if feid.passive("f_inf") and FeidStats.spec(feid.caster.state(), "f_inf") == "blade":
		_blade_until = now_s() + 5.0

## One weapon attack that hit (counted once, however many it struck). `dmg`: the attack's damage.
func on_weapon_hit(o: Node, dmg: float) -> void:
	if feid.caster.state().classes.current != "feid" or not o is EnemyBase:
		return
	_thief()
	if not feid.passive("f_inf"):
		return
	var s := feid.caster.state()
	var st := FeidStats.inf(s)
	if st["spec"] == "blade" and _blade_until > now_s():
		_blade_until = 0.0
		if o.hp > 0:
			o.magic_hit(maxi(1, int(roundf(dmg * float(st["blade"]) * o.status.taken()))), Vector2.ZERO, 0.0, feid.player, true)
			SpellFx.burst(feid.caster.world(), o.global_position, COLORS, 8, 110.0, 24.0)
	elif st["spec"] == "strike" and not String(ItemData.weapon(s.bag.weapon_id()).get("tag", "")).begins_with("Magic"):
		_strikes += 1
		if _strikes >= 4:
			_strikes = 0
			var at: Vector2 = o.global_position
			for q in feid.foes():
				if AbilityWorld.dist(q.global_position, at) <= float(st["wave_r"]):
					feid.hit(q, float(st["wave"]) * FeidStats.mag(s, FeidPowers.num("pulse", "mag")) * ability_power(), AbilityWorld.toward(at, q.global_position))
			SpellFx.ring(feid.caster.world(), at, st["wave_r"], 0.28, Color("6fb6ff"))

## Energy Thief: weapon hits give Mana, up to a limit each second.
func _thief() -> void:
	if not feid.passive("f_abs"):
		return
	var st := FeidStats.absorb(feid.caster.state())
	if st["spec"] != "thief":
		return
	if now_s() - _thief_at >= 1.0:
		_thief_at = now_s()
		_thief_got = 0.0
	var n: float = st["thief"] * st["eff"] + float(st["flat"]) * 0.2
	if randf() < st["double"]:
		n *= 2.0
	if randf() < st["extra"]:
		n += 0.2
	n = minf(n, float(st["thief_cap"]) - _thief_got)
	if n > 0.0:
		_thief_got += n
		feid.caster.gain(n)

# ---- Feid Pulse ----
## Called once for every dash that really starts.
func on_dash() -> void:
	if not feid.passive("f_pulse") or not feid.player.is_alive() or now_s() - _pulse_at < 0.12:
		return
	_pulse_at = now_s()
	var s := feid.caster.state()
	var st := FeidStats.pulse(s)
	var me := feid.player.global_position
	var R: float = st["R"]
	var kind: String = st["spec"]
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, me) > R + (24.0 if o.is_big() else 0.0):
			continue
		var dm: float = st["dmg"] * ability_power()
		if o.status.fws_t > 0.0 or o.status.slow_t > 0.0:
			dm *= 1.0 + float(st["vs_slow"])
		var kb := -1.0
		var p: float = st["slow"]
		if kind == "repel":
			kb = st["kb"] if feid.size_of(o) == 0 else 0.0
			if feid.size_of(o) >= 2:
				p = maxf(p, st["big_slow"])
		feid.hit(o, dm, AbilityWorld.toward(me, o.global_position), kb)
		feid.slow(o, p, st["slow_t"])
	SpellFx.ring(feid.caster.world(), me, R, 0.28, Color("aa96ff"))
	if kind == "trail":
		_trails.begin(st, me)

func ring_alpha() -> float:
	return _fade

func radius() -> float:
	return FeidStats.dist(feid.caster.state())["R"]

# ---- Feid Distortion: stand still and space bends around you ----
func _physics_process(dt: float) -> void:
	var player := feid.player
	if DialogBox.is_open:
		return
	if not feid.passive("f_dist") or not player.is_alive():
		reset()
		return
	var moved := player.global_position.distance_to(_last)
	_last = player.global_position
	if moved > 0.6 or player.dash > 0.0:
		reset()
		return
	_still += dt
	var st := FeidStats.dist(feid.caster.state())
	if not distorting and _still >= float(st["delay"]):
		distorting = true
		Snd.play("ward")
		_fade = 0.0
	if not distorting:
		return
	_fade = minf(1.0, _fade + dt * 3.0)
	var R: float = st["R"]
	var me := player.global_position
	_press_t -= dt
	var bite: bool = _press_t <= 0.0 and float(st["dps"]) > 0.0
	if bite:
		_press_t = 0.5
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, me) < R:
			feid.slow(o, st["slow"], 0.15)
			if bite:
				feid.hit(o, float(st["dps"]) * 0.5 * ability_power(), Vector2.ZERO, 0.0, true)
	var arrow_slow: float = st["proj"] if float(st["proj"]) > 0.0 else st["slow"]
	for a in get_tree().get_nodes_in_group("arrows"):
		if AbilityWorld.dist(a.position + Vector2(0, 20), me) < R:
			a.position -= a.vel * dt * arrow_slow
			a.life += dt * arrow_slow
	if st["spec"] == "focus":   # for the summons only, never for the player
		for a in Allies.living(get_tree()):
			if not (a is FeidClone or a is Creature) or AbilityWorld.dist(a.global_position, me) >= R:
				continue
			a.focus_until = now_s() + 0.2
			a.focus_dmg = st["f_dmg"]
			a.focus_aspd = st["f_aspd"]
			if a is FeidClone:
				a.focus_mana = st["f_mana"]
			a.hp = minf(a.max_hp, a.hp + a.max_hp * float(st["f_heal"]) * dt)
