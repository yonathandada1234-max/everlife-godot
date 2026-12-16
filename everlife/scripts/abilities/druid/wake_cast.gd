class_name WakeCast
extends RefCounted
## Nature Awakening: which tree or bush wakes, and waking it (web castWake).

static func wake_ok(dp: DruidPowers, o: ForestObject) -> bool:
	if Creatures.limit(dp.caster.state(), "bush" if o.kind == "bush" else "tree") <= 0:   # Ancient Guardian wakes trees only
		return false
	return not o.awake and o.kind in ["pine", "round", "bush"] and o.global_position.distance_to(Tom.FOOT) >= 4.0   # not Tom's tree

static func wake_target(dp: DruidPowers) -> ForestObject:
	var best: ForestObject = null
	var bs := 1e9
	for o in dp.get_tree().get_nodes_in_group("trees"):
		if not wake_ok(dp, o):
			continue
		var v: Vector2 = o.global_position - dp.player.global_position
		v.y /= AbilityWorld.TILT
		var d := v.length()
		if d > dp.num("wake", "range"):
			continue
		var s := d - v.dot(dp.player.facing) / maxf(d, 1.0) * 60.0
		if s < bs:
			bs = s
			best = o
	return best

static func cast(dp: DruidPowers, chosen: Variant) -> bool:
	var o: ForestObject = chosen if chosen != null else wake_target(dp)
	if o == null:
		return false
	var kind := "bush" if o.kind == "bush" else "tree"
	var same: Array = dp.alive_list(dp.creatures).filter(func(a): return a.kind == kind)
	while same.size() >= Creatures.limit(dp.caster.state(), kind):
		same.pop_front().die()   # replaced, not killed: no death effects
	var b := Creatures.base(dp.caster.state(), kind)
	o.set_awake(true)
	Snd.play("rustle", o.global_position)
	Snd.play("crk", o.global_position)
	var a := Creature.new()
	a.powers = dp
	a.kind = kind
	a.src = o
	a.max_hp = b["hp"]
	a.hp = b["hp"]
	a.atk0 = b["atk"]
	a.fs = -1.0 if dp.player.global_position.x < o.global_position.x else 1.0
	dp.spawn(a, o.global_position + Vector2(0, 1))
	dp.creatures.append(a)
	a.take_pool()
	dp.face(o.global_position)
	var big := kind == "tree"
	SpellFx.burst(dp.caster.world(), o.global_position, SpellFx.LEAVES, 30 if big else 14, 160.0, 60.0 if big else 20.0)
	SpellFx.burst(dp.caster.world(), o.global_position, SpellFx.DIRT, 14)
	SpellFx.line(dp.caster.world(), "link", dp.player.global_position + Vector2(0, -30), o.global_position + Vector2(0, -50 if big else -14), 0.45)
	dp.caster.ability_xp(dp.num("wake", "xp"))
	return true
