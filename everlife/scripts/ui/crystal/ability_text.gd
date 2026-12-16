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

static func _druid(s: PlayerState, id: String) -> String:
	var r := func(n: String) -> int: return _r(s, id, n)
	match id:
		"d_wake":
			var t := Creatures.base(s, "tree")
			var b := Creatures.base(s, "bush")
			var trees := Creatures.limit(s, "tree")
			return "Tree %d health, %s attack · Bush %d health, %s attack · Awake at once: %d tree%s, %d bushes" % [t["hp"], _num(t["atk"]), b["hp"], _num(b["atk"]), trees, "s" if trees > 1 else "", Creatures.limit(s, "bush")]
		"d_root":
			var secs: int = 3 + r.call("deep")
			var out := "Underground %ds · about %d damage" % [secs, _rnd(35.0 * (1.0 + 0.1 * r.call("crush")) / 3.0 * secs)]
			if r.call("old") > 0:
				out += " + %d%% health/s" % (2 * r.call("old"))
			return out + " · Holds large enemies %ss" % _num(2.5 + 1.5 * r.call("hold"))
		"d_spore":
			var out := "Cloud lasts %ds · %d poison/s" % [6 + 2 * r.call("lin"), 3 + r.call("vir")]
			if r.call("rot") > 0:
				out += " + %s%% health/s" % _num(0.4 * r.call("rot"))
			return out + " · Size +%d%%" % (15 * r.call("wide"))
		"d_bloom":
			return "%d pulses · heals %d each · Radius +%d%%" % [4 + 2 * r.call("pulse"), 12 + 3 * r.call("nect"), 15 * r.call("rad")]
		"d_thorn":
			var out := "Lasts %ds · cuts for %d" % [10 + 3 * r.call("last"), 8 + 3 * r.call("spike")]
			if r.call("venom") > 0:
				out += " · %d%% poison" % (20 * r.call("venom"))
			if r.call("nova") > 0:
				out += " · burst %d" % (20 + 6 * r.call("nrad"))
			return out
		"d_tox":
			return "%d%% chance · %d poison/s · %ds" % [20 + 8 * r.call("ch"), 3 + 2 * r.call("pot"), 4 + 2 * r.call("dur")]
		"d_liv":
			return "Your creature takes %d%% of each blow%s" % [100 - 8 * r.call("share"), ", split between all of them" if r.call("many") > 0 else ""]
		"d_dec":
			return "Rot plant lives %ds · %d poison/s · Area +%d%%" % [8 + 4 * r.call("life"), 3 + 2 * r.call("pot"), 20 * r.call("area")]
		"d_anc":
			return "+%d%% per growth · up to %d growths" % [_rnd(Creatures.growth_per(s) * 100.0), 10 + 3 * r.call("cap")]
		"d_bond":
			return "%d%% of their damage%s" % [6 + 2 * r.call("pct"), " · +1% per extra creature" if r.call("chorus") > 0 else ""]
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
