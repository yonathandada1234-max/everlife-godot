class_name FeidStats
extends RefCounted
## Every number of the Feidweaver's abilities for one player: the base value (data/abilities.json "feid"), the
## bought foundation / enhancement ranks (added together) and the chosen specialization with its mastery
## (data/feid_tree.json). The casts, the passives and the screen texts all read from here.

static func base(part: String, key: String) -> float:
	return float(GameData.of("abilities")["feid"][part][key])

static func _b(s: PlayerState, id: String, key: String) -> float:
	return AbilityTree.bonus(s.classes, id, key)

static func _v(s: PlayerState, id: String, key: String, def: float = 0.0) -> float:
	return AbilityTree.value(s.classes, id, key, def)

static func spec(s: PlayerState, id: String) -> String:
	return AbilityTree.spec(s.classes, id).get("id", "")

## Magic's multiplier (web fwMag).
static func mag(s: PlayerState, k: float) -> float:
	return 1.0 + Stats.av(s, "mag") * k

static func clone(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_clone")
	var pct := _v(s, "f_clone", "pct", base("clone", "pct"))
	var guard := sp == "guardian"
	return {
		"spec": sp, "count": int(_v(s, "f_clone", "count", 1)), "pct": pct,
		"atk_pct": _v(s, "f_clone", "atk_pct", pct), "hp": roundf(s.max_hp * _v(s, "f_clone", "hp_pct", pct)),
		"dur": _v(s, "f_clone", "dur", base("clone", "dur")) + _b(s, "f_clone", "dur"),
		"speed": _b(s, "f_clone", "speed") + _v(s, "f_clone", "speed"),
		"react": _b(s, "f_clone", "react") > 0.0,
		"dr": _b(s, "f_clone", "dr") + _v(s, "f_clone", "guard_dr"),
		"taunt": _v(s, "f_clone", "taunt") if guard else 0.0,
	}

static func tk(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_tk")
	var cap := int(base("tk", "cap") + _b(s, "f_tk", "cap"))
	return {
		"spec": sp, "cap": maxi(cap, int(_v(s, "f_tk", "min_cap"))),
		"dmg": 1.0 + _b(s, "f_tk", "dmg"),
		"reach": base("tk", "reach") * (1.0 + _b(s, "f_tk", "range")),
		"speed": base("tk", "spd") * (1.0 + _b(s, "f_tk", "speed")),
		"heavy": _v(s, "f_tk", "heavy"), "heavy_cost": roundf(_v(s, "f_tk", "heavy_cost") * (1.0 + _b(s, "f_tk", "cost"))),
		"splash_r": _v(s, "f_tk", "splash_r"), "splash": _v(s, "f_tk", "splash"),
		"orbit_r": _v(s, "f_tk", "orbit_r"), "contact": _v(s, "f_tk", "contact"),
		"first": _v(s, "f_tk", "first", 1.0), "bounce": _v(s, "f_tk", "bounce"), "targets": int(_v(s, "f_tk", "targets", 1)), "bounce_r": _v(s, "f_tk", "bounce_r"),
	}

static func shield(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_shield")
	var dome := sp == "fortress"
	var cheap := 1.0 + _b(s, "f_shield", "cost")
	return {
		"spec": sp, "dome": dome,
		"hp": _v(s, "f_shield", "hp", base("shield", "hp")) * (1.0 + _b(s, "f_shield", "hp")),
		"clone_dur": base("shield", "clone_dur"),   # a copy's own wall; the player's lasts while there is Mana
		"arc": 4.0 if dome else base("shield", "arc") * (1.0 + _b(s, "f_shield", "arc")),   # a dome: past PI, so no side is open
		"radius": _v(s, "f_shield", "radius", base("shield", "rad")) * (1.0 + (_b(s, "f_shield", "arc") if dome else 0.0)),   # Coverage widens the dome
		"open": _v(s, "f_shield", "open", base("shield", "open")) * cheap,
		"upkeep": _v(s, "f_shield", "cost", float(GameData.of("abilities")["mana_cost"]["f_shield"])) * cheap * (1.0 + _b(s, "f_shield", "upkeep")),
		"proj": _b(s, "f_shield", "proj"),
		"reflect": _v(s, "f_shield", "reflect"), "convert": _v(s, "f_shield", "convert"), "convert_cap": _v(s, "f_shield", "convert_cap"),
	}

static func push(s: PlayerState) -> Dictionary:
	var shock := spec(s, "f_push") == "shock"
	return {
		"spec": spec(s, "f_push"),
		"range": _v(s, "f_push", "range", base("push", "range")) * (1.0 + _b(s, "f_push", "range")),
		"arc": 4.0 if shock else base("push", "arc"),
		"dmg": _v(s, "f_push", "dmg", base("push", "dmg")) * (1.0 + _b(s, "f_push", "dmg")) * mag(s, base("push", "mag")),
		"kb": _v(s, "f_push", "kb", base("push", "kb")) * (1.0 + _b(s, "f_push", "force")),
		"level": 2 if _b(s, "f_push", "medium") > 0.0 else 0,
	}

static func hole(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "f_hole"),
		"R": _v(s, "f_hole", "R", base("hole", "R")) * (1.0 + _b(s, "f_hole", "radius")),
		"dur": _v(s, "f_hole", "dur", base("hole", "dur")) + _b(s, "f_hole", "dur"),
		"dps": _v(s, "f_hole", "dps", base("hole", "dps")) * (1.0 + _b(s, "f_hole", "dmg")) * mag(s, base("hole", "mag")),
		"pull": _v(s, "f_hole", "pull", 1.0) * (1.0 + _b(s, "f_hole", "pull")),
		"level": int(_v(s, "f_hole", "lv")),   # which sizes it drags (see FeidPowers.movable)
		"follow": _v(s, "f_hole", "follow") > 0.0,
		"dr": _v(s, "f_hole", "dr"),
		"boom": _v(s, "f_hole", "boom") * mag(s, base("hole", "mag")), "boom_r": _v(s, "f_hole", "boom_r") * (1.0 + _b(s, "f_hole", "radius")),
	}

static func inf(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_inf")
	var up := 1.0 + _b(s, "f_inf", "special")
	var conv := _v(s, "f_inf", "conv", base("inf", "pct") + _b(s, "f_inf", "conv"))
	var charged := _b(s, "f_inf", "charged")
	if sp == "arcane":   # its value replaces base + Conversion; those ranks strengthen charged blows instead
		conv *= up
		charged += _b(s, "f_inf", "conv")
	return {
		"spec": sp,
		"conv": conv,
		"charged": charged,
		"wave": _v(s, "f_inf", "wave") * up, "wave_r": _v(s, "f_inf", "wave_r"), "blade": _v(s, "f_inf", "blade") * up,
	}

static func pulse(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "f_pulse"),
		"dmg": _v(s, "f_pulse", "dmg", base("pulse", "dmg")) * (1.0 + _b(s, "f_pulse", "dmg")) * mag(s, base("pulse", "mag")),
		"R": _v(s, "f_pulse", "R", base("pulse", "R")) * (1.0 + _b(s, "f_pulse", "radius")),
		"slow": base("pulse", "slow") + _b(s, "f_pulse", "slow"),
		"slow_t": base("pulse", "slow_t") + _b(s, "f_pulse", "slow_t"),
		"vs_slow": _b(s, "f_pulse", "vs_slow"),
		"trail": _v(s, "f_pulse", "trail") * mag(s, base("pulse", "mag")), "trail_t": _v(s, "f_pulse", "trail_t"), "trail_max": int(_v(s, "f_pulse", "trail_max")),
		"kb": _v(s, "f_pulse", "kb"), "big_slow": _v(s, "f_pulse", "big_slow"),
	}

static func absorb(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "f_abs"),
		"base": base("absorb", "s") + _b(s, "f_abs", "flat"), "flat": _b(s, "f_abs", "flat"), "plus": _v(s, "f_abs", "plus"),
		"double": _b(s, "f_abs", "double"), "extra": _b(s, "f_abs", "extra"), "strong": _b(s, "f_abs", "strong"), "eff": 1.0 + _b(s, "f_abs", "eff"),
		"thief": _v(s, "f_abs", "thief"), "thief_cap": _v(s, "f_abs", "thief_cap"),
		"magic": _v(s, "f_abs", "magic"), "magic_t": _v(s, "f_abs", "magic_t"),
	}

static func emp(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_emp")
	var more := _b(s, "f_emp", "pct")
	var up := base("emp", "pct") + more
	var player := up
	var summon := up
	if sp == "commander":
		player = _v(s, "f_emp", "player") + more
		summon = _v(s, "f_emp", "summon") + more
	return {
		"spec": sp, "player": player, "summon": summon,
		"R": base("emp", "R") * (1.0 + _b(s, "f_emp", "radius")),
		"dur": _v(s, "f_emp", "time", base("emp", "dur")) + _b(s, "f_emp", "dur"),
		# Battle Frenzy: a quarter of the Empowerment ranks goes into every stack
		"atk": _v(s, "f_emp", "atk") + more * 0.25, "aspd": _v(s, "f_emp", "aspd"), "move": _v(s, "f_emp", "move"), "stacks": int(_v(s, "f_emp", "stacks")),
		"shield": _v(s, "f_emp", "shield") + more * 0.5,
	}

static func dist(s: PlayerState) -> Dictionary:
	var sp := spec(s, "f_dist")
	return {
		"spec": sp,
		"slow": _v(s, "f_dist", "slow", base("dist", "slow")) + _b(s, "f_dist", "slow"),
		"R": base("dist", "R") * (1.0 + _b(s, "f_dist", "radius")) * _v(s, "f_dist", "radius_mult", 1.0),
		"delay": base("dist", "delay") + _b(s, "f_dist", "delay"),
		"aslow": _v(s, "f_dist", "aslow"), "proj": _v(s, "f_dist", "proj"),
		"dps": _v(s, "f_dist", "dps") * mag(s, base("pulse", "mag")),
		"f_dmg": _v(s, "f_dist", "f_dmg"), "f_aspd": _v(s, "f_dist", "f_aspd"), "f_heal": _v(s, "f_dist", "f_heal"), "f_mana": _v(s, "f_dist", "f_mana"),
	}
