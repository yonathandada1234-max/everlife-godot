class_name LivingArmor
extends RefCounted
## The Living Armor passive: blows meant for the Druid strike the creatures; what they cannot take gets through.

const SAVED_AT := "liv_saved_at"

## `blow` in health points. Returns the share of the blow that still reaches the player (0..1).
static func absorb(dp: DruidPowers, blow: float) -> float:
	var st := DruidStats.liv(dp.caster.state())
	var me := dp.player.global_position
	var near: Array = dp.alive_list(dp.creatures).filter(func(a): return a.hp > 0 and AbilityWorld.dist(a.global_position, me) <= st["range"])
	if near.is_empty():
		return 1.0
	var closest: Node = near[0]
	var strongest: Node = near[0]
	for a in near:
		if AbilityWorld.dist(a.global_position, me) < AbilityWorld.dist(closest.global_position, me):
			closest = a
		if a.hp > strongest.hp:
			strongest = a
	var takers: Array = near if st["spec"] == "burden" else [strongest]
	var total: float = blow * float(st["redirect"]) * (1.0 - (float(st["split_dr"]) if takers.size() > 1 else 0.0))
	var lost := 0.0   # part of the blow nobody could take
	for a in takers:
		var share: float = total / takers.size() * a.damage_taken * (1.0 - (float(st["near_dr"]) if a == closest else 0.0))
		var took: float = minf(share, a.hp)
		lost += (1.0 - took / share) / takers.size() if share > 0.0 else 0.0
		a.hp -= took
		a.flash = 0.15
		if st["haste"] > 0.0:
			a.haste = st["haste"]
			a.haste_t = 2.0
		if st["rage_t"] > 0.0:   # refreshed, never stacked
			a.rage_dmg = st["rage_dmg"]
			a.rage_aspd = st["rage_aspd"]
			a.rage_t = st["rage_t"]
		dp.text(a.global_position, 100.0 if a.kind == "tree" else 44.0, "-%d" % int(roundf(took)), "e7d28a", 0.8)
		SpellFx.line(dp.caster.world(), "link", me + Vector2(0, -28), a.global_position + Vector2(0, -50 if a.kind == "tree" else -16), 0.35)
	Snd.play("crk", me)
	SpellFx.burst(dp.caster.world(), me, SpellFx.LEAVES, 6, 100.0, 40.0)
	return lost

## Last Guardian: a blow that would kill takes a creature instead. true = the player was saved.
static func last_guardian(dp: DruidPowers, damage: float) -> bool:
	var s := dp.caster.state()
	var st := DruidStats.liv(s)
	if st["spec"] != "last" or damage < s.hp or dp.now - float(dp.get_meta(SAVED_AT, -1.0e9)) < st["save_cd"]:
		return false
	var me := dp.player.global_position
	for a in dp.alive_list(dp.creatures):
		if a.hp > 0 and AbilityWorld.dist(a.global_position, me) <= st["range"]:
			dp.set_meta(SAVED_AT, dp.now)
			s.hp = maxf(float(st["save_hp"]), s.max_hp * float(st["save_pct"]))
			SpellFx.ring(dp.caster.world(), me, 60.0, 0.5, Color("8fe07a"))
			dp.text(me, 90.0, "Last Guardian!", "d7f5b0", 1.4)
			a.die(true)
			return true
	return false
