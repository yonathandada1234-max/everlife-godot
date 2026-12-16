class_name FeidKills
extends RefCounted
## What an enemy's death gives the Feidweaver: Energy Absorption and Soul Empowerment (web fwKill).
## Called once per death, whether the player or one of the player's summons struck the last blow.

static func on_kill(feid: FeidPowers, o: Node, by_player: bool) -> void:
	if not by_player or feid.caster.state().classes.current != "feid":
		return
	if feid.passive("f_abs"):
		_absorb(feid, o)
	if feid.passive("f_emp"):
		_empower(feid, o)

## 0 ordinary, 1 elite, 2 miniboss, 3 boss.
static func rank_of(o: Node) -> int:
	if o.is_boss():
		return 3 if o.max_hp >= 200 else 2
	if o.max_hp >= 150:
		return 2
	return 1 if o.is_big() or o.max_hp >= 100 else 0

static func _absorb(feid: FeidPowers, o: Node) -> void:
	var st := FeidStats.absorb(feid.caster.state())
	if st["spec"] == "thief":
		return
	var rank := rank_of(o)
	var n: float = st["base"]
	if st["spec"] == "devour":
		n = [3.0, 6.0, 12.0, 20.0][rank] + float(st["plus"]) + float(st["flat"])
	n *= float(st["eff"])
	if rank > 0:
		n *= 1.0 + float(st["strong"])
	if randf() < st["double"]:
		n *= 2.0
	if randf() < st["extra"]:
		n += 1.0
	var full := feid.caster.state().mana >= Stats.max_mana(feid.caster.state()) - 0.5
	if st["spec"] == "overflow" and full:
		feid.passives.overflow_start(float(st["magic"]) * float(st["eff"]), st["magic_t"])
	feid.caster.gain(n)
	FloatText.spawn(feid.caster.world(), feid.player.global_position, 84.0, "+%d Mana" % int(n), Color("b9a8ff"), 0.9)

static func _empower(feid: FeidPowers, o: Node) -> void:
	var st := FeidStats.emp(feid.caster.state())
	var R: float = st["R"]
	var dur: float = st["dur"]
	var kind: String = st["spec"]
	var me := feid.player.global_position
	var allies: Array = feid.caster.druid.creatures.duplicate()
	allies.append_array(feid.alive_clones())
	var near := feid.player.is_alive() and AbilityWorld.dist(me, o.global_position) < R
	if kind == "protect":
		if near:
			feid.passives.ward_up(feid.caster.state().max_hp * float(st["shield"]), dur)
		for a in allies:
			if is_instance_valid(a) and a.hp > 0 and AbilityWorld.dist(a.global_position, o.global_position) < R:
				a.set_meta("ward", [a.max_hp * float(st["shield"]), FeidPassives.now_s() + dur])
		SpellFx.ring(feid.caster.world(), o.global_position, R * 0.6, 0.4, Color("9ec8ff"))
		return
	if near:
		if kind == "frenzy":
			feid.passives.empower_self(st["atk"], dur, st["stacks"], st["aspd"], st["move"])
		else:
			feid.passives.empower_self(st["player"], dur, 0, 0.0, 0.0)
	var pct: float = float(st["atk"]) * feid.passives.emp_stacks() if kind == "frenzy" else st["summon"]
	for a in allies:
		if is_instance_valid(a) and a.hp > 0 and AbilityWorld.dist(a.global_position, o.global_position) < R:
			a.emp_until = FeidPassives.now_s() + dur
			a.emp_pct = pct
	SpellFx.ring(feid.caster.world(), o.global_position, R * 0.6, 0.4, Color("f0dc8c"))
