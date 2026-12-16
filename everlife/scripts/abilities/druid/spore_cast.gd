class_name SporeCast
extends RefCounted
## Spore Cloud: throwing the pod (web castSpore).

static func cast(dp: DruidPowers, at: Variant) -> bool:
	var pos := dp.player.global_position + Vector2(dp.player.facing.x * 110.0, dp.player.facing.y * 110.0 * AbilityWorld.TILT)
	if at != null:
		pos = at
		dp.face(pos)
	else:
		var T := dp.pick_foe(dp.num("spore", "range"))
		if T:
			pos = T.global_position
			dp.face(pos)
	while dp.alive_list(dp.clouds).size() >= int(dp.num("spore", "max")):
		dp.clouds.pop_front().queue_free()
	var c := SporeCloud.new()
	c.powers = dp
	c.R = dp.num("spore", "R") * (1.0 + dp.num("spore", "R_r") * dp.rk("d_spore", "wide"))
	c.t = dp.num("spore", "dur") + dp.num("spore", "dur_r") * dp.rk("d_spore", "lin")
	c.total = c.t
	c.dps = dp.num("spore", "dps") + dp.rk("d_spore", "vir")
	c.rot = dp.num("spore", "rot") * dp.rk("d_spore", "rot")
	c.choke = dp.rk("d_spore", "choke") > 0
	c.burst = dp.rk("d_spore", "burst") > 0
	c.drift = dp.rk("d_spore", "drift") > 0
	dp.spawn(c, pos)
	dp.clouds.append(c)
	Snd.play("splash", pos)
	Snd.play("rustle", pos)
	SpellFx.line(dp.caster.world(), "pod", dp.player.global_position + Vector2(0, -30), pos + Vector2(0, -10), 0.3)
	return true
