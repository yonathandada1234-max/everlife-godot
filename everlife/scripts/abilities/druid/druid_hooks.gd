class_name DruidHooks
extends RefCounted
## Druid effects triggered by the world: a blow on the player, an enemy's death, Thorn Armor ending
## (web clsHurt, clsKill, thornEnd).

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
	var f := 1.0
	if thorn and A:
		var dm := dp.num("thorn", "dmg") + dp.num("thorn", "dmg_r") * dp.rk("d_thorn", "spike")
		dp.hit(A, dm, AbilityWorld.toward(me, A.global_position), dp.num("thorn", "kb"))
		if dp.thorn_xp < 10:
			dp.thorn_xp += 2
			dp.caster.ability_xp(2)
		if randf() < dp.num("thorn", "venom") * dp.rk("d_thorn", "venom"):
			dp.poison(A, dp.num("thorn", "venom_dps"), dp.num("thorn", "venom_t"))
		if dp.rk("d_thorn", "regrow") > 0:
			dp.heal(dm * dp.num("thorn", "regrow"))
	if thorn and dp.rk("d_thorn", "bark") > 0:
		f *= dp.num("thorn", "bark")
	if A and dp.passive("d_tox") and randf() < dp.num("tox", "ch") + dp.num("tox", "ch_r") * dp.rk("d_tox", "ch"):
		var dps := dp.num("tox", "dps") + dp.num("tox", "dps_r") * dp.rk("d_tox", "pot")
		var du := dp.num("tox", "dur") + dp.num("tox", "dur_r") * dp.rk("d_tox", "dur")
		dp.poison(A, dps, du)
		dp.caster.ability_xp(1)
		if dp.rk("d_tox", "spread") > 0:
			var B: Node = null
			var bd := dp.num("tox", "spread")
			for o in dp.foes():
				var d := AbilityWorld.dist(o.global_position, A.global_position)
				if o != A and d < bd:
					bd = d
					B = o
			if B:
				dp.poison(B, dps, du)
	if dp.passive("d_liv") and not dp.alive_list(dp.creatures).is_empty():
		_shield_with_creatures(dp, n * f * 20.0)
		return true
	return f

## Living Armor: the blow strikes the awakened creature(s) instead.
static func _shield_with_creatures(dp: DruidPowers, blow: float) -> void:
	var player := dp.player
	var dmg := maxf(1.0, blow) * (1.0 - dp.num("liv", "share_r") * dp.rk("d_liv", "share"))
	var tg: Array = dp.creatures.duplicate()
	if dp.rk("d_liv", "many") <= 0:
		var best: Node = tg[0]
		for a in tg:
			if a.hp > best.hp:
				best = a
		tg = [best]
	for a in tg:
		var share: float = dmg / tg.size() * a.damage_taken
		a.hp -= share
		a.flash = 0.15
		a.shielded_at = dp.now
		dp.text(a.global_position, 100.0 if a.kind == "tree" else 44.0, "-%d" % int(roundf(share)), "e7d28a", 0.8)
		SpellFx.line(dp.caster.world(), "link", player.global_position + Vector2(0, -28), a.global_position + Vector2(0, -50 if a.kind == "tree" else -16), 0.35)
	player.inv = maxf(player.inv, 0.6)
	player.flash = 0.12
	Snd.play("crk", player.global_position)
	SpellFx.burst(dp.caster.world(), player.global_position, SpellFx.LEAVES, 6, 100.0, 40.0)

static func on_kill(dp: DruidPowers, o: Node) -> void:
	var st: EnemyStatus = o.status
	if st.under:
		o.surface()
	var poisoned := st.psn > 0.0
	st.psn = 0.0
	if dp.caster.state().classes.current != "druid":
		return
	var at: Vector2 = o.global_position
	if poisoned and st.sb > 0.0:
		for q in dp.foes():
			if q != o and AbilityWorld.dist(q.global_position, at) < 95.0:
				dp.poison(q, st.sb, 4.0)
		SpellFx.burst(dp.caster.world(), at, [Color("9bc45a")], 18, 100.0, 30.0)
	if dp.passive("d_dec"):
		if poisoned:
			dp.rot_plant(at)
		elif dp.rk("d_dec", "spread") > 0 and dp.alive_list(dp.rot_plants).any(func(t): return AbilityWorld.dist(t.global_position, at) < t.R + 10.0):
			dp.rot_plant(at)
	if dp.passive("d_anc"):
		var killer: Node = null
		if is_instance_valid(st.last_ally) and Time.get_ticks_msec() - st.last_ally_ms < 1500 and st.last_ally is Creature:
			killer = st.last_ally
		var n := 3 if dp.rk("d_anc", "big") > 0 and o.is_big() else 1
		if killer and killer.hp > 0:
			killer.grow(n)
		if dp.rk("d_anc", "fast") > 0:
			for a in dp.alive_list(dp.creatures):
				if a != killer and a.hp > 0 and AbilityWorld.dist(a.global_position, at) < dp.num("anc", "near"):
					a.grow(1)
	if o.has_meta("root_kill") and dp.rk("d_root", "maw") > 0:
		var back := dp.caster.cost("d_root")
		dp.caster.gain(back)
		dp.text(dp.player.global_position, 80.0, "+%d Mana" % back, "b9a8ff", 1.0)
	o.remove_meta("root_kill")
	st.last_ally = null

static func thorn_end(dp: DruidPowers) -> void:
	var nr := dp.rk("d_thorn", "nova")
	if nr <= 0:
		return
	var wide := dp.rk("d_thorn", "nrad")
	var R := dp.num("thorn", "nova_R") * (1.0 + dp.num("thorn", "nova_R_r") * wide)
	var dm := dp.num("thorn", "nova_dmg") + dp.num("thorn", "nova_dmg_r") * wide
	var me := dp.player.global_position
	Snd.play("fimp", me, true)
	SpellFx.ring(dp.caster.world(), me, R, 0.5, Color("8fb35a"))
	SpellFx.burst(dp.caster.world(), me, [Color("5f7d36"), Color("8fb35a"), Color("3f5a24")], 30, 260.0, 24.0)
	for o in dp.foes():
		if AbilityWorld.dist(o.global_position, me) < R + (20.0 if o.is_big() else 0.0):
			dp.hit(o, dm, AbilityWorld.toward(me, o.global_position), dp.num("thorn", "nova_kb"))
