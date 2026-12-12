class_name FeidPassives
extends Node
## Infusion, Pulse, Absorption, Empowerment, Distortion (web fwInf, fwPulse, fwKill, fwUpdDist).

const COLORS := [Color("9b7cf0"), Color("6fb6ff"), Color("e6dcff"), Color("bfe0ff")]

var feid: FeidPowers
var distorting := false
var _still := 0.0
var _last := Vector2.ZERO
var _fade := 0.0
var _emp_until := 0.0
var _emp_pct := 0.0
var _pulse_at := 0.0
var _ring: DistortionRing

static func now_s() -> float:
	return Time.get_ticks_msec() / 1000.0

func _ready() -> void:
	_ring = DistortionRing.new()
	_ring.passives = self
	add_child(_ring)

func reset() -> void:
	distorting = false
	_still = 0.0

## Attack multiplier while empowered (web fwEmpM(P)).
func empower() -> float:
	return 1.0 + _emp_pct if _emp_until > now_s() else 1.0

func radius() -> float:
	return FeidPowers.num("dist", "R") * (1.0 + FeidPowers.num("dist", "RR") * feid.rk("f_dist", "exp"))

func ring_alpha() -> float:
	return _fade

## Extra melee damage from Feid Infusion.
func infusion() -> float:
	if not feid.passive("f_inf"):
		return 0.0
	var p := FeidPowers.num("inf", "pct") + FeidPowers.num("inf", "pctR") * feid.rk("f_inf", "conv")
	return Stats.av(feid.caster.state(), "mag") * 2.0 * p

## Every dash releases a small wave.
func on_dash() -> void:
	if not feid.passive("f_pulse") or not feid.player.is_alive() or now_s() - _pulse_at < 0.5:
		return
	_pulse_at = now_s()
	var me := feid.player.global_position
	var R := FeidPowers.num("pulse", "R") * (1.0 + FeidPowers.num("pulse", "RR") * feid.rk("f_pulse", "rad"))
	var dm := FeidPowers.num("pulse", "dmg") * (1.0 + FeidPowers.num("pulse", "dmgR") * feid.rk("f_pulse", "pow")) * feid.mag(FeidPowers.num("pulse", "mag")) * empower()
	var dis := feid.rk("f_pulse", "dis")
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, me) > R + (24.0 if o.is_big() else 0.0):
			continue
		feid.hit(o, dm, AbilityWorld.toward(me, o.global_position))
		if dis > 0:
			o.status.fws_t = maxf(o.status.fws_t, 1.0)
			o.status.fws_p = maxf(o.status.fws_p, FeidPowers.num("pulse", "slow") * dis)
	SpellFx.ring(feid.caster.world(), me, R, 0.28, Color("aa96ff"))

## by_player: false when the bandit or a skeleton made the kill.
func on_kill(o: Node, by_player: bool) -> void:
	if not by_player:
		return
	var me := feid.player.global_position
	if feid.passive("f_abs"):
		var s := FeidPowers.num("absorb", "s") + FeidPowers.num("absorb", "sR") * feid.rk("f_abs", "abs")
		if randf() < FeidPowers.num("absorb", "ovf") * feid.rk("f_abs", "ovf"):
			s *= 2.0
		feid.caster.gain(s)
		FloatText.spawn(feid.caster.world(), me, 84.0, "+%d Mana" % int(s), Color("b9a8ff"), 0.9)
	if not feid.passive("f_emp"):
		return
	var F: Dictionary = GameData.of("abilities")["feid"]["emp"]
	var R := float(F["R"]) * (1.0 + float(F["RR"]) * feid.rk("f_emp", "inf"))
	var dur := float(F["dur"]) + feid.rk("f_emp", "per")
	var rank := feid.rk("f_emp", "emp")
	var pct: float = F["pctR"][rank] if rank > 0 else F["pct"]
	if AbilityWorld.dist(me, o.global_position) < R and feid.player.is_alive():
		_emp_until = now_s() + dur
		_emp_pct = pct
	var allies: Array = feid.caster.druid.creatures.duplicate()
	if is_instance_valid(feid.clone):
		allies.append(feid.clone)
	for a in allies:
		if is_instance_valid(a) and a.hp > 0 and AbilityWorld.dist(a.global_position, o.global_position) < R:
			a.emp_until = now_s() + dur
			a.emp_pct = pct
	SpellFx.ring(feid.caster.world(), o.global_position, R * 0.6, 0.4, Color("f0dc8c"))

## Distortion: stand still and space slows enemies and arrows around you.
func _physics_process(dt: float) -> void:
	var player := feid.player
	if not feid.passive("f_dist") or not player.is_alive():
		reset()
		return
	var moved := player.global_position.distance_to(_last)
	_last = player.global_position
	if moved > 0.6 or player.dash > 0.0:
		reset()
		return
	_still += dt
	var rank := feid.rk("f_dist", "foc")
	var delay := FeidPowers.num("dist", "delay") - FeidPowers.num("dist", "delayR") * rank - (0.25 if rank >= 3 else 0.0)
	if not distorting and _still >= delay:
		distorting = true
		Snd.play("ward")
		_fade = 0.0
	if not distorting:
		return
	_fade = minf(1.0, _fade + dt * 3.0)
	var R := radius()
	var slow := FeidPowers.num("dist", "slow") + FeidPowers.num("dist", "slowR") * feid.rk("f_dist", "dis")
	var me := player.global_position
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, me) < R:
			o.status.fws_t = maxf(o.status.fws_t, 0.15)
			o.status.fws_p = maxf(slow, o.status.fws_p if o.status.fws_t > 0.2 else 0.0)
	for a in get_tree().get_nodes_in_group("arrows"):
		if AbilityWorld.dist(a.position + Vector2(0, 20), me) < R:
			a.position -= a.vel * dt * slow
			a.life += dt * slow
