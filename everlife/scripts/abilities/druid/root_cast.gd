class_name RootCast
extends RefCounted
## Root Ambush: seizing the target and its neighbours (web castRoot).

static func cast(dp: DruidPowers, chosen: Variant) -> bool:
	var T: Node = chosen if chosen != null else dp.pick_foe(dp.num("root", "range"))
	if T == null:
		return false
	dp.face(T.global_position)
	var hold := dp.num("root", "hold") + dp.num("root", "hold_r") * dp.rk("d_root", "hold")
	if T.is_big():
		T.status.root_t = maxf(T.status.root_t, hold)
		_grip(dp, T, "big", hold)
	else:
		var secs := dp.num("root", "under") + dp.rk("d_root", "deep")
		var grab := dp.num("root", "grab")
		T.status.root_t = grab
		var g := _grip(dp, T, "grab", secs + grab)
		g.dps = dp.num("root", "dps") / dp.num("root", "dps_secs") * (1.0 + dp.num("root", "dps_r") * dp.rk("d_root", "crush"))
		g.old = dp.num("root", "old") * dp.rk("d_root", "old")
	if dp.rk("d_root", "web") > 0:
		var n := 0
		for o in dp.foes():
			if o == T or n >= 2:
				continue
			if AbilityWorld.dist(o.global_position, T.global_position) < dp.num("root", "web_r"):
				var t := dp.num("root", "web_t")
				o.status.root_t = maxf(o.status.root_t, t)
				_grip(dp, o, "web", t)
				n += 1
	SpellFx.burst(dp.caster.world(), T.global_position, SpellFx.DIRT, 18)
	Snd.play("rock", T.global_position, true)
	Snd.play("crk", T.global_position)
	dp.caster.ability_xp(dp.num("root", "xp"))
	return true

static func _grip(dp: DruidPowers, o: Node, ph: String, t: float) -> RootGrip:
	var g := RootGrip.new()
	g.powers = dp
	g.foe = o
	g.ph = ph
	g.t = t
	g.total = t
	g.thorns = ph == "big" and dp.rk("d_root", "thorn") > 0
	dp.spawn(g, o.global_position)
	dp.roots.append(g)
	return g
