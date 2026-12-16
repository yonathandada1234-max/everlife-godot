class_name FeidCloneCaster
extends RefCounted
## A Feid copy uses the player's equipped abilities from its own mana, at its own strength (applied once).
## It never summons, and never uses Telekinesis (the objects are real and belong to the player).
## The copies take turns, so three of them never cast at once.

static func tick(c: FeidClone, target: Node, dt: float) -> void:
	var feid := c.feid
	var s := feid.caster.state()
	var bonus := 1.0 + (c.focus_mana if c.focus_until > FeidPassives.now_s() else 0.0)
	c.mana = minf(c.max_mana(), c.mana + Stats.mana_regen(s) * c.pct * bonus * dt)
	if c.guard_hp > 0.0:
		c.guard_t -= dt
		if c.guard_t <= 0.0:
			c.guard_hp = 0.0
	if target == null or feid.clock < feid.clone_cast_at or (Engine.get_physics_frames() + c.index) % 6 != 0:
		return   # deciding ten times a second is plenty
	var d := AbilityWorld.dist(target.global_position, c.global_position)
	for key in ["active", "active2"]:
		var id: String = s.classes.slots[key]
		if not id in ["f_push", "f_hole", "f_shield"]:
			continue
		var cost := feid.caster.cost(id) * c.pct
		match id:
			"f_push":
				if d > feid.push_range() * 0.7 or c.mana < cost:
					continue
				c.mana -= cost
				FeidCasts.push(feid, c.global_position, AbilityWorld.toward(c.global_position, target.global_position), c.atk_pct * c.power())
			"f_hole":
				if d > 300.0 or is_instance_valid(feid.hole) or c.mana < cost:
					continue
				c.mana -= cost
				FeidCasts.hole(feid, target.global_position, c, c.atk_pct * c.power())
			"f_shield":
				var st := FeidStats.shield(s)
				cost = (float(st["open"]) + float(st["upkeep"]) * float(st["clone_dur"])) * c.pct
				if d > 120.0 or c.guard_hp > 0.0 or c.mana < cost:
					continue
				c.mana -= cost
				c.guard_hp = float(st["hp"]) * c.pct
				c.guard_t = st["clone_dur"]
				c.sparks(8)
		feid.clone_cast_at = feid.clock + FeidStats.base("clone", "cast_gap")
		return
