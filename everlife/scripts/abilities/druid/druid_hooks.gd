class_name DruidHooks
extends RefCounted
## Druid effects triggered by the world: a blow on the player, a death (enemy or creature), Thorn Armor ending
## (web clsHurt, clsKill, thornEnd).

## Returns true when nothing reaches the player, else the share of the blow that does.
static func on_hurt(dp: DruidPowers, n: float) -> Variant:
	var s: PlayerState = dp.caster.state()
	if s.classes.current != "druid":
		return 1.0
	var player := dp.player
	var me := player.global_position
	var A: Node = null
	var ad := dp.num("tox", "range")
	for o in dp.foes():
		var d := AbilityWorld.dist(o.global_position, me)
		if d < ad:
			ad = d
			A = o
	var thorn: bool = dp.caster.info("d_thorn")["t"] > 0.0 and ClassRules.learned(s.classes, "d_thorn")
	var dr := 0.0
	if thorn:
		var st := DruidStats.thorn(s)
		dr += float(st["dr"])
		if A:
			dp.hit(A, st["dmg"], AbilityWorld.toward(me, A.global_position), st["kb"])
			if dp.thorn_xp < 10:
				dp.thorn_xp += 2
				dp.caster.ability_xp(2)
		if st["spec"] == "explosion":
			dp.thorn_stored += maxf(1.0, n * 20.0 - s.bag.armor())
	if A and dp.passive("d_tox"):
		var st := DruidStats.tox(s)
		if randf() < st["chance"]:
			blood_poison(dp, A, st)
			dp.caster.ability_xp(1)
		if A.status.blood_dps > 0.0:   # Sapping Venom
			dr += float(st["weaken"])
	var f := 1.0 - minf(0.7, dr)
	if not dp.passive("d_liv"):
		return f
	var blow := maxf(1.0, n * f * 20.0)
	var through := LivingArmor.absorb(dp, blow)
	if LivingArmor.last_guardian(dp, maxf(1.0, n * f * through * 20.0 - s.bag.armor()) if through > 0.0 else 0.0):
		through = 0.0
	if through > 0.001:
		return f * through
	player.inv = maxf(player.inv, 0.6)
	player.flash = 0.12
	return true

## Toxic Blood's poison on one enemy (a proc, or Poisoned Skin).
static func blood_poison(dp: DruidPowers, o: Node, st: Dictionary) -> void:
	var dps: float = st["dps"]
	if st["spec"] == "retaliation":   # stronger the lower the health
		var s := dp.caster.state()
		var low := clampf((1.0 - s.hp / s.max_hp) / (1.0 - float(st["low_at"])), 0.0, 1.0)
		dps *= 1.0 + float(st["low_bonus"]) * low
	var left: float = o.status.psn
	dp.poison(o, dps, st["dur"])
	if left > 0.0 and not st["refresh"]:   # without Fresh Venom a new proc does not restart the time
		o.status.psn = left
	o.status.blood_dps = maxf(o.status.blood_dps, dps)

static func on_kill(dp: DruidPowers, o: Node) -> void:
	var st: EnemyStatus = o.status
	if st.under:
		o.surface()
	var poisoned := st.psn > 0.0
	var cloud := st.cloud_dps
	var blood := st.blood_dps
	st.psn = 0.0
	st.cloud_dps = 0.0
	st.blood_dps = 0.0
	if dp.caster.state().classes.current != "druid":
		return
	var s := dp.caster.state()
	var at: Vector2 = o.global_position
	if poisoned and cloud > 0.0:
		SporeCast.pandemic(dp, at, cloud)
	if poisoned and blood > 0.0 and dp.passive("d_tox"):
		_contagion(dp, o, at, blood)
	if dp.passive("d_dec"):
		_plague(dp, at)
	if dp.passive("d_anc"):
		_feed(dp, o, st)
	st.last_ally = null

static func _contagion(dp: DruidPowers, dead: Node, at: Vector2, blood: float) -> void:
	var st := DruidStats.tox(dp.caster.state())
	if st["spec"] != "contagious":
		return
	var near := dp.foes().filter(func(q): return q != dead and AbilityWorld.dist(q.global_position, at) < st["spread_r"])
	for q in near.slice(0, st["spread_n"]):   # not marked as blood poison: it does not spread again
		dp.poison(q, blood * float(st["spread_pct"]), st["dur"])
	SpellFx.burst(dp.caster.world(), at, [Color("9bc45a")], 14, 100.0, 30.0)

static func _plague(dp: DruidPowers, at: Vector2) -> void:
	var st := DruidStats.dec(dp.caster.state())
	if st["spec"] != "plague":
		return
	var zones := dp.alive_list(dp.rot_plants)
	if zones.filter(func(z): return z.spawned).size() >= st["spawn_max"]:
		return
	if zones.any(func(z): return AbilityWorld.dist(z.global_position, at) < z.R + 10.0):
		var z := dp.rot_zone(at, st["spawn_r"], st["spawn_dur"], float(st["dps"]) * float(st["spawn_pct"]), st)
		z.spawned = true

## Ancient Growth: the creature that killed grows; the others get what the upgrades give.
static func _feed(dp: DruidPowers, o: Node, st: EnemyStatus) -> void:
	var s := dp.caster.state()
	if is_instance_valid(st.last_ally) and Time.get_ticks_msec() - st.last_ally_ms < 1500 and st.last_ally is Creature and st.last_ally.hp > 0:
		st.last_ally.grow(1)
	var speed := AbilityTree.bonus(s.classes, "d_anc", "kill_speed")
	var mend := AbilityTree.bonus(s.classes, "d_anc", "kill_heal")
	for a in dp.alive_list(dp.creatures):
		if a.hp <= 0:
			continue
		if speed > 0.0:
			a.haste = speed
			a.haste_t = 3.0
		if mend > 0.0:
			a.hp = minf(a.max_hp, a.hp + a.max_hp * mend)

## A creature fell in battle: Eternal Growth keeps part of it, Decomposition rots (or bursts) where it stood.
static func on_summon_death(dp: DruidPowers, c: Creature) -> void:
	var s := dp.caster.state()
	if dp.passive("d_anc") and DruidStats.spec(s, "d_anc") == "eternal" and c.stacks > 0:
		dp.pool = minf(DruidStats.growth_cap(s), dp.pool + c.stacks * AbilityTree.value(s.classes, "d_anc", "transfer"))
		var weakest: Creature = null
		for a in dp.alive_list(dp.creatures):
			if a.hp > 0 and (weakest == null or a.stacks < weakest.stacks):
				weakest = a
		if weakest:
			weakest.take_pool()
	if not dp.passive("d_dec"):
		return
	var st := DruidStats.dec(s)
	var at := c.global_position
	if st["spec"] == "fungal":
		SpellFx.ring(dp.caster.world(), at, st["boom_r"], 0.45, Color("b98ad6"))
		SpellFx.burst(dp.caster.world(), at, [Color("8a5aa8"), Color("c8e08a")], 24, 220.0, 24.0)
		Snd.play("fimp", at, true)
		for q in dp.foes():
			if AbilityWorld.dist(q.global_position, at) < st["boom_r"]:
				dp.hit(q, st["boom"], AbilityWorld.toward(at, q.global_position), 200.0)
	else:
		dp.rot_zone(at, st["R"], st["dur"], st["dps"], st)

## Thorn Armor ran out: Thorn Explosion lets out what it stored (once per armor).
static func thorn_end(dp: DruidPowers) -> void:
	var st := DruidStats.thorn(dp.caster.state())
	if st["spec"] != "explosion":
		return
	var dm := minf(st["boom_cap"], float(st["boom"]) + dp.thorn_stored * float(st["boom_pct"]))
	dp.thorn_stored = 0.0
	var R: float = st["boom_r"]
	var me := dp.player.global_position
	Snd.play("fimp", me, true)
	SpellFx.ring(dp.caster.world(), me, R, 0.5, Color("8fb35a"))
	SpellFx.burst(dp.caster.world(), me, [Color("5f7d36"), Color("8fb35a"), Color("3f5a24")], 30, 260.0, 24.0)
	for o in dp.foes():
		if AbilityWorld.dist(o.global_position, me) < R + (20.0 if o.is_big() else 0.0):
			dp.hit(o, dm, AbilityWorld.toward(me, o.global_position), 300.0)
