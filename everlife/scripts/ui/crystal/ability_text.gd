class_name AbilityText
extends RefCounted
## The "Now:" summary of an ability for one player (web abNow + feCostTxt).

static func _r(s: PlayerState, id: String, node: String) -> int:
	return ClassRules.rank(s.classes, id, node)

## Web fwMag(k) = 1 + AV(mag)*k
static func _mag(s: PlayerState, k: float) -> float:
	return 1.0 + Stats.av(s, "mag") * k

static func mana_cost(s: PlayerState, id: String) -> int:
	var d := GameData.of("abilities")
	if not d["mana_cost"].has(id):
		return 0
	var c: float = d["mana_cost"][id]
	if id.begins_with("d_"):   # the specialization's price, then the efficiency upgrades
		c = AbilityTree.value(s.classes, id, "cost", c) * (1.0 + AbilityTree.bonus(s.classes, id, "cost"))
	if id == "f_clone":
		c *= 1.0 - float(d["mana"]["clone_eff"]) * _r(s, "f_clone", "rec")
	return maxi(0, int(roundf(c)))

## The ability's chips with the real Mana price (specializations and upgrades change it).
static func chips(s: PlayerState, id: String) -> Array:
	if not id.begins_with("d_"):
		return ClassRules.ability(id)["chips"]
	return ClassRules.ability(id)["chips"].map(func(c): return "Mana · %d" % mana_cost(s, id) if c.begins_with("Mana ·") else c)

static func cost_text(s: PlayerState, id: String) -> String:
	var A := ClassRules.ability(id)
	if A["ty"] != "active" or A.get("phys", false):
		return ""
	var t := "Mana %d" % mana_cost(s, id)
	if id == "f_tk":
		t += " per object · %d/s each while held" % int(GameData.of("abilities")["mana"]["tk_hold"])
	elif id == "f_shield":
		t += " per second"
	return t

## A number as JavaScript would print it (no trailing ".0").
static func _js(v: float) -> String:
	return str(int(v)) if v == floorf(v) else str(snappedf(v, 0.001))

static func _num(v: float) -> String:
	return _js(roundf(v * 10.0) / 10.0)

static func _pc(v: float) -> String:
	return "%d%%" % int(roundf(v * 100.0))

static func _rnd(v: float) -> int:
	return int(roundf(v))

static func now(s: PlayerState, id: String) -> String:
	var t := _druid(s, id) if id.begins_with("d_") else _feid(s, id)
	var cost := cost_text(s, id)
	if cost == "" or id == "f_clone":
		return t
	return cost + (" · " + t if t != "" else "")

## The "Now:" summary as it would read with one more rank of a node.
static func after(s: PlayerState, id: String, node: String) -> String:
	var n: Dictionary = s.classes.of_class(ClassRules.ability(id)["cls"])["n"]
	var key := id + "." + node
	var had: Variant = n.get(key)
	n[key] = int(n.get(key, 0)) + 1
	var text := now(s, id)
	if had == null:
		n.erase(key)
	else:
		n[key] = had
	return text

static func _druid(s: PlayerState, id: String) -> String:
	match id:
		"d_wake":
			var parts: Array = []
			for k in ["tree", "bush"]:
				var n := DruidStats.limit(s, k)
				if n > 0:
					var c := DruidStats.creature(s, k)
					parts.append("%d %s%s: %d health, %s attack" % [n, k if k == "tree" else "bush", ("s" if k == "tree" else "es") if n > 1 else "", c["hp"], _num(c["atk"])])
			var aspd := DruidStats.summon_aspd(s)
			if aspd != 0.0:
				parts.append("Attack speed %s%s" % ["+" if aspd > 0 else "", _pc(aspd)])
			var area := AbilityTree.value(s.classes, id, "area_r")
			if area > 0.0:
				parts.append("Area %d" % _rnd(area))
			var aura := AbilityTree.value(s.classes, id, "aura_r")
			if aura > 0.0:
				parts.append("Aura %d: %s health/s, +%s attack" % [_rnd(aura), _num(AbilityTree.value(s.classes, id, "aura_heal")), _pc(AbilityTree.value(s.classes, id, "aura_atk"))])
			return " · ".join(parts)
		"d_root":
			var st := DruidStats.root(s)
			if st["spec"] == "devour":
				return "%d damage at once · radius %d · range %d" % [_rnd(st["instant"]), _rnd(st["impact_r"]), _rnd(st["range"])]
			var out := "%s damage/s · Underground %ss · Holds large %ss · Range %d" % [_num(st["dps"]), _num(st["under"]), _num(st["hold"]), _rnd(st["range"])]
			if st["targets"] > 1:
				out += " · %d enemies within %d" % [st["targets"], _rnd(st["spread_r"])]
			if st["lifesteal"] > 0.0:
				out += " · %s lifesteal" % _pc(st["lifesteal"])
			return out
		"d_spore":
			var st := DruidStats.spore(s)
			var out := "%s poison/s · %ss · radius %d" % [_num(st["dps"]), _num(st["dur"]), _rnd(st["R"])]
			if st["vuln"] > 0.0:
				out += " · +%s damage taken" % _pc(st["vuln"])
			if st["spec"] == "pandemic":
				out += " · up to %d new clouds (%ss, radius %d)" % [st["spawn_max"], _num(st["spawn_dur"]), _rnd(st["spawn_r"])]
			elif st["spec"] == "aura":
				out += " · follows you"
			return out
		"d_bloom":
			var st := DruidStats.bloom(s)
			var out := "%d pulses, every %ss · heals %s · radius %d" % [st["pulses"], _num(st["every"]), _num(st["heal"]), _rnd(st["R"])]
			if st["cleanse"]:
				out += " · removes fire and frost"
			if st["buff_dmg"] > 0.0:
				out += " · +%s damage, +%s attack speed" % [_pc(st["buff_dmg"]), _pc(st["buff_aspd"])]
			if st["over_pct"] > 0.0:
				out += " · %s overheal as damage (max %d, radius %d)" % [_pc(st["over_pct"]), _rnd(st["over_cap"]), _rnd(st["over_r"])]
			return out
		"d_thorn":
			var st := DruidStats.thorn(s)
			var out := "Lasts %ss · cuts for %s · knockback %d" % [_num(st["dur"]), _num(st["dmg"]), _rnd(st["kb"])]
			if st["dr"] > 0.0:
				out += " · %s less damage taken" % _pc(st["dr"])
			if st["spec"] == "explosion":
				out += " · burst %d + %s stored (max %d, radius %d)" % [_rnd(st["boom"]), _pc(st["boom_pct"]), _rnd(st["boom_cap"]), _rnd(st["boom_r"])]
			if st["phys"] > 0.0:
				out += " · +%s physical attack" % _pc(st["phys"])
			return out
		"d_tox":
			var st := DruidStats.tox(s)
			var out := "%s chance · %s poison/s · %ss" % [_pc(st["chance"]), _num(st["dps"]), _num(st["dur"])]
			if st["refresh"]:
				out += " · refreshes"
			if st["weaken"] > 0.0:
				out += " · they hit %s weaker" % _pc(st["weaken"])
			match st["spec"]:
				"contagious":
					out += " · spreads to %d (radius %d, %s strength)" % [st["spread_n"], _rnd(st["spread_r"]), _pc(st["spread_pct"])]
				"retaliation":
					out += " · up to +%s at low health" % _pc(st["low_bonus"])
				"skin":
					out += " · near (%d) for %ss" % [_rnd(st["near_r"]), _js(st["near_secs"])]
			return out
		"d_liv":
			var st := DruidStats.liv(s)
			var out := "Range %d · creatures take %s of each blow" % [_rnd(st["range"]), _pc(st["redirect"])]
			match st["spec"]:
				"burden":
					out += " · split between them"
					if st["split_dr"] > 0.0:
						out += ", %s less" % _pc(st["split_dr"])
				"last":
					out += " · saves you once every %ds (%s)" % [_rnd(st["save_cd"]), _pc(st["save_pct"]) + " health" if st["save_pct"] > 0.0 else "1 health"]
				"vengeful":
					out += " · +%s damage, +%s attack speed for %ss" % [_pc(st["rage_dmg"]), _pc(st["rage_aspd"]), _num(st["rage_t"])]
			return out
		"d_dec":
			var st := DruidStats.dec(s)
			if st["spec"] == "fungal":
				return "Explodes for %d · radius %d" % [_rnd(st["boom"]), _rnd(st["boom_r"])]
			if st["spec"] == "cycle":
				return "Heals %s/s · %ss · radius %d" % [_num(st["heal"]), _num(st["dur"]), _rnd(st["R"])]
			var out := "%s poison/s · %ss · radius %d" % [_num(st["dps"]), _num(st["dur"]), _rnd(st["R"])]
			if st["slow"] > 0.0:
				out += " · slows %s" % _pc(st["slow"])
			if st["spec"] == "plague":
				out += " · up to %d more zones (%ss, radius %d)" % [st["spawn_max"], _num(st["spawn_dur"]), _rnd(st["spawn_r"])]
			return out
		"d_anc":
			var g := DruidStats.growth(s)
			var parts: Array = []
			for k in [["hp", "health"], ["atk", "attack"], ["aspd", "attack speed"], ["speed", "speed"], ["reach", "reach"], ["size", "size"]]:
				if g[k[0]] > 0.0:
					parts.append("+%s%% %s" % [_num(snappedf(g[k[0]] * 100.0, 0.01)) if k[0] != "aspd" else _js(snappedf(g[k[0]] * 100.0, 0.01)), k[1]])
			var out := "Per kill: %s · up to %d" % [", ".join(parts), DruidStats.growth_cap(s)]
			if DruidStats.spec(s, id) == "eternal":
				out += " · %s passes on" % _pc(AbilityTree.value(s.classes, id, "transfer"))
			return out
		"d_bond":
			var st := DruidStats.bond(s)
			var out := "%s of their damage within %d" % [_pc(st["pct"]), _rnd(st["radius"])]
			match st["spec"]:
				"mutual":
					out += " · your weapon heals them %s" % _pc(st["weapon_heal"])
				"energy":
					out = "%s%% of their damage as Mana (max %s/s)" % [_js(snappedf(st["mana_pct"] * 100.0, 0.01)), _num(st["mana_cap"])]
				"overgrowth":
					out += " · at full health +%s summon damage" % _pc(st["over_dmg"])
			return out
	return ""

static func _feid(s: PlayerState, id: String) -> String:
	var F: Dictionary = GameData.of("abilities")["feid"]
	var C: Dictionary = F.get({"f_abs": "absorb"}.get(id, id.trim_prefix("f_")), {})
	var r := func(n: String) -> int: return _r(s, id, n)
	match id:
		"f_clone":
			return "%s of your strength · lasts %ds · %s" % [_pc(C["pct"] + C["pctR"] * r.call("pow")), int(C["dur"] + C["durR"] * r.call("dur")), cost_text(s, id)]
		"f_tk":
			var m: float = (1.0 + C["impR"] * r.call("imp")) * _mag(s, C["mag"])
			return "Carry %d · Stone %d · Branch %d · Reach %d" % [mini(4, int(C["cap"]) + r.call("cap")), _rnd(C["dmg"]["stone"] * m), _rnd(C["dmg"]["branch"] * m), _rnd(C["reach"] * (1.0 + C["reachR"] * r.call("reach")))]
		"f_shield":
			return "Holds %d damage · up to %ds · width +%d%%" % [_rnd(C["hp"] * (1.0 + C["hpR"] * r.call("res"))), int(C["dur"] + C["durR"] * r.call("sus")), 15 * r.call("cov")]
		"f_push":
			return "%d damage · range %d · throws %s enemies" % [_rnd(C["dmg"] * (1.0 + C["dmgR"] * r.call("dest")) * _mag(s, C["mag"])), _rnd(C["range"] * (1.0 + C["rangeR"] * r.call("reach"))), _sizes(r.call("force"))]
		"f_hole":
			return "%d damage/s · lasts %ds · pulls %s enemies" % [_rnd(C["dps"] * (1.0 + C["dpsR"] * r.call("sing")) * _mag(s, C["mag"])), int(C["dur"] + C["durR"] * r.call("pers")), _sizes(r.call("grav"))]
		"f_inf":
			var pct: float = C["pct"] + C["pctR"] * r.call("conv")
			var out := "%s of Magic" % _pc(pct)
			if r.call("chg") > 0:
				out += " · +%.1f%% when charged" % (C["ch"] * r.call("chg") * 100.0)
			return out + " · now +%s damage" % _num(Stats.av(s, "mag") * 2.0 * pct)
		"f_pulse":
			var out := "%d damage · radius %d" % [_rnd(C["dmg"] * (1.0 + C["dmgR"] * r.call("pow")) * _mag(s, C["mag"])), _rnd(C["R"] * (1.0 + C["RR"] * r.call("rad")))]
			if r.call("dis") > 0:
				out += " · slows %d%% for 1s" % (5 * r.call("dis"))
			return out
		"f_abs":
			var out := "+%d Mana per kill" % int(C["s"] + C["sR"] * r.call("abs"))
			if r.call("ovf") > 0:
				out += " · %d%% chance for double" % (5 * r.call("ovf"))
			return out
		"f_emp":
			var rank: int = r.call("emp")
			var p: float = C["pctR"][rank] if rank > 0 else C["pct"]
			return "+%s attack · %ds · radius %d" % [_pc(p), int(C["dur"]) + r.call("per"), _rnd(C["R"] * (1.0 + C["RR"] * r.call("inf")))]
		"f_dist":
			var foc: int = r.call("foc")
			var delay: float = C["delay"] - C["delayR"] * foc - (0.25 if foc >= 3 else 0.0)
			return "Slows %s · radius %d · forms after %ss" % [_pc(C["slow"] + C["slowR"] * r.call("dis")), _rnd(C["R"] * (1.0 + C["RR"] * r.call("exp"))), _js(delay)]
	return ""

static func _sizes(rank: int) -> String:
	return "small, medium and large" if rank >= 3 else ("small and medium" if rank >= 2 else "small")
