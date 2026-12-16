class_name SporeCast
extends RefCounted
## Spore Cloud: throwing the pod (web castSpore); Toxic Aura keeps one cloud around the Druid.

static func cast(dp: DruidPowers, at: Variant) -> bool:
	var st := DruidStats.spore(dp.caster.state())
	var pos := dp.player.global_position + Vector2(dp.player.facing.x * 110.0, dp.player.facing.y * 110.0 * AbilityWorld.TILT)
	if at != null:
		pos = at
		dp.face(pos)
	else:
		var T := dp.pick_foe(dp.num("spore", "range"))
		if T:
			pos = T.global_position
			dp.face(pos)
	if st["spec"] == "aura":
		pos = dp.player.global_position
	var mine := dp.alive_list(dp.clouds).filter(func(c): return not c.spawned)
	while mine.size() >= st["max"]:
		var old: SporeCloud = mine.pop_front()
		dp.clouds.erase(old)
		old.queue_free()
	var c := cloud(dp, pos, st["R"], st["dur"], st["dps"], st)
	c.follow = st["spec"] == "aura"
	Snd.play("splash", pos)
	Snd.play("rustle", pos)
	if not c.follow:
		SpellFx.line(dp.caster.world(), "pod", dp.player.global_position + Vector2(0, -30), pos + Vector2(0, -10), 0.3)
	return true

static func cloud(dp: DruidPowers, pos: Vector2, R: float, dur: float, dps: float, st: Dictionary) -> SporeCloud:
	var c := SporeCloud.new()
	c.powers = dp
	c.R = R
	c.t = dur
	c.total = dur
	c.dps = dps
	c.vuln = st["vuln"]
	c.vuln_summons = st["vuln_summons"]
	dp.spawn(c, pos)
	dp.clouds.append(c)
	return c

## Pandemic: an enemy that died poisoned by a cloud leaves a smaller one (a limited number at a time).
static func pandemic(dp: DruidPowers, at: Vector2, from_dps: float) -> void:
	var st := DruidStats.spore(dp.caster.state())
	if st["spec"] != "pandemic" or dp.alive_list(dp.clouds).filter(func(c): return c.spawned).size() >= st["spawn_max"]:
		return
	var c := cloud(dp, at, st["spawn_r"], st["spawn_dur"], from_dps * st["spawn_dmg"], st)
	c.spawned = true
	SpellFx.burst(dp.caster.world(), at, [Color("9bc45a")], 18, 100.0, 30.0)
