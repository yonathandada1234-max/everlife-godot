class_name RootCast
extends RefCounted
## Root Ambush: seizing the target, spreading to neighbours (Root Network) or erupting (Devouring Earth) (web castRoot).

static func cast(dp: DruidPowers, chosen: Variant) -> bool:
	var st := DruidStats.root(dp.caster.state())
	var T: Node = chosen if chosen != null else dp.pick_foe(st["range"])
	if T == null:
		return false
	dp.face(T.global_position)
	if st["spec"] == "devour":
		var g := _grip(dp, null, "devour", st["cast"], T.global_position)
		g.damage = st["instant"]
		g.R = st["impact_r"]
	else:
		_seize(dp, T, st)
		if st["targets"] > 1:   # Root Network: on to the nearest others
			var near := dp.foes().filter(func(o): return o != T and AbilityWorld.dist(o.global_position, T.global_position) < st["spread_r"])
			near.sort_custom(func(a, b): return AbilityWorld.dist(a.global_position, T.global_position) < AbilityWorld.dist(b.global_position, T.global_position))
			for o in near.slice(0, st["targets"] - 1):
				_seize(dp, o, st)
	SpellFx.burst(dp.caster.world(), T.global_position, SpellFx.DIRT, 18)
	Snd.play("rock", T.global_position, true)
	Snd.play("crk", T.global_position)
	dp.caster.ability_xp(dp.num("root", "xp"))
	return true

## A large enemy is held where it stands, a small one is dragged under and crushed.
static func _seize(dp: DruidPowers, o: Node, st: Dictionary) -> void:
	if o.is_big():
		o.status.root_t = maxf(o.status.root_t, st["hold"])
		var g := _grip(dp, o, "big", st["hold"], o.global_position)
		g.dps = st["dps"] if st["lifesteal"] > 0.0 else 0.0   # Life Drain also drains what it cannot drag down
		g.lifesteal = st["lifesteal"]
	else:
		var grab := dp.num("root", "grab")
		o.status.root_t = grab
		var g := _grip(dp, o, "grab", st["under"] + grab, o.global_position)
		g.dps = st["dps"]
		g.lifesteal = st["lifesteal"]

static func _grip(dp: DruidPowers, o: Node, ph: String, t: float, at: Vector2) -> RootGrip:
	var g := RootGrip.new()
	g.powers = dp
	g.foe = o
	g.ph = ph
	g.t = t
	g.total = t
	dp.spawn(g, at)
	dp.roots.append(g)
	return g
