class_name DruidStats
extends RefCounted
## Every number of the Druid's abilities for one player: the base value (data/abilities.json "druid"), the
## bought foundation / enhancement ranks (added together) and the chosen specialization with its mastery
## (data/druid_tree.json). The casts, the passives and the screen texts all read from here.

static func base(part: String, key: String) -> float:
	return float(GameData.of("abilities")["druid"][part][key])

static func _b(s: PlayerState, id: String, key: String) -> float:
	return AbilityTree.bonus(s.classes, id, key)

static func _v(s: PlayerState, id: String, key: String, def: float = 0.0) -> float:
	return AbilityTree.value(s.classes, id, key, def)

## The chosen specialization of an ability ("" = none).
static func spec(s: PlayerState, id: String) -> String:
	return AbilityTree.spec(s.classes, id).get("id", "")

static func worn(s: PlayerState, id: String) -> bool:
	return Creatures.worn_passive(s, id)

# ---- Nature Awakening and every summon ----
static func limit(s: PlayerState, kind: String) -> int:
	if kind == "tree":
		return int(_v(s, "d_wake", "trees", base("wake", "tree_limit")))
	return int(_v(s, "d_wake", "bushes", base("wake", "bush_limit")))

static func summon_hp_mult(s: PlayerState) -> float:
	var m := 1.0 + _b(s, "d_wake", "summon_hp")
	if worn(s, "d_liv"):
		m += base("liv", "summon_hp") + _b(s, "d_liv", "summon_hp")
	if worn(s, "d_anc"):
		m += _b(s, "d_anc", "summon_hp")
	return m

## {hp, atk} of a freshly woken tree or bush. Magic is applied once, here.
static func creature(s: PlayerState, kind: String) -> Dictionary:
	var hp := base("wake", kind + "_hp")
	var atk := base("wake", "atk") if kind == "tree" else base("wake", "atk") / 3.0
	if kind == "tree":
		hp = _v(s, "d_wake", "tree_hp", hp)
		atk = _v(s, "d_wake", "tree_atk", atk)
	hp *= _v(s, "d_wake", "hp_mult", 1.0) * summon_hp_mult(s)
	atk *= _v(s, "d_wake", "dmg_mult", 1.0) * (1.0 + _b(s, "d_wake", "summon_dmg")) * (1.0 + Stats.av(s, "mag") * base("wake", "atk_mag"))
	return {"hp": int(roundf(hp)), "atk": atk}

## Attack speed bonus every summon has from the upgrades (Nature's Haste, the Guardian's slowness).
static func summon_aspd(s: PlayerState) -> float:
	return _b(s, "d_wake", "summon_aspd") + _v(s, "d_wake", "aspd")

# ---- Ancient Growth ----
static func growth_cap(s: PlayerState) -> int:
	return int(base("anc", "cap") + _b(s, "d_anc", "stacks"))

## What one growth gives: {hp, atk, aspd, speed, reach, size} as fractions.
static func growth(s: PlayerState) -> Dictionary:
	var feed := _b(s, "d_anc", "per")
	var p := base("anc", "per")
	match spec(s, "d_anc"):
		"titan":
			return {"hp": _v(s, "d_anc", "hp") + feed, "atk": _v(s, "d_anc", "atk") + feed, "aspd": 0.0, "speed": 0.0, "reach": _v(s, "d_anc", "reach"), "size": _v(s, "d_anc", "size")}
		"predator":
			return {"hp": 0.0, "atk": _v(s, "d_anc", "atk") + feed, "aspd": _v(s, "d_anc", "aspd"), "speed": _v(s, "d_anc", "speed"), "reach": 0.0, "size": 0.0}
	return {"hp": p + feed, "atk": p + feed, "aspd": 0.0, "speed": 0.0, "reach": 0.0, "size": 0.0}

# ---- Root Ambush ----
static func root(s: PlayerState) -> Dictionary:
	var dmg := (1.0 + _b(s, "d_root", "dmg")) * _v(s, "d_root", "dmg_mult", 1.0)
	var longer := _b(s, "d_root", "hold")
	return {
		"spec": spec(s, "d_root"),
		"range": base("root", "range") * (1.0 + _b(s, "d_root", "range")),
		"hold": _v(s, "d_root", "secs", base("root", "hold")) + longer + _b(s, "d_root", "big_hold"),
		"under": _v(s, "d_root", "secs", base("root", "under")) + longer,
		"dps": base("root", "dps") / base("root", "dps_secs") * dmg,
		"targets": int(_v(s, "d_root", "targets", 1)), "spread_r": _v(s, "d_root", "spread_r"),
		"lifesteal": _v(s, "d_root", "lifesteal"),
		"instant": _v(s, "d_root", "instant") * (1.0 + _b(s, "d_root", "dmg")),
		"cast": _v(s, "d_root", "cast"), "impact_r": _v(s, "d_root", "impact_r"),
	}

# ---- Spore Cloud ----
static func spore(s: PlayerState) -> Dictionary:
	var sp := spec(s, "d_spore")
	var wide := 1.0 + _b(s, "d_spore", "radius")
	return {
		"spec": sp,
		"R": _v(s, "d_spore", "radius", base("spore", "R")) * wide,
		"dur": _v(s, "d_spore", "dur", base("spore", "dur")) + _b(s, "d_spore", "dur"),
		"dps": base("spore", "dps") * (1.0 + _b(s, "d_spore", "dmg")) * _v(s, "d_spore", "dmg_mult", 1.0),
		"max": int(_v(s, "d_spore", "max", base("spore", "max"))),
		# Parasitic Spores' weakness replaces Toxic Weakness, it does not add to it
		"vuln": _v(s, "d_spore", "vuln", _b(s, "d_spore", "vuln")), "vuln_summons": sp == "parasite",
		"spawn_r": _v(s, "d_spore", "spawn_r") * wide, "spawn_dur": _v(s, "d_spore", "spawn_dur"),
		"spawn_dmg": _v(s, "d_spore", "spawn_dmg"), "spawn_max": int(_v(s, "d_spore", "spawn_max")),
	}

# ---- Bloom of Life ----
static func bloom(s: PlayerState) -> Dictionary:
	var sp := spec(s, "d_bloom")
	var more := 1.0 + _b(s, "d_bloom", "heal")
	return {
		"spec": sp,
		"R": base("bloom", "R") * (1.0 + _b(s, "d_bloom", "radius")) * _v(s, "d_bloom", "radius_mult", 1.0),
		"pulses": int(base("bloom", "pulses")),
		"heal": _v(s, "d_bloom", "heal", base("bloom", "heal")) * more,
		"every": base("bloom", "every") + _b(s, "d_bloom", "every"),
		"cleanse": _b(s, "d_bloom", "cleanse") > 0.0 or sp == "sacred",
		"buff_dmg": _v(s, "d_bloom", "buff_dmg"), "buff_aspd": _v(s, "d_bloom", "buff_aspd"),
		"over_pct": _v(s, "d_bloom", "over_pct"), "over_r": _v(s, "d_bloom", "over_r"), "over_cap": _v(s, "d_bloom", "over_cap"),
	}

# ---- Thorn Armor ----
static func thorn(s: PlayerState) -> Dictionary:
	var sp := spec(s, "d_thorn")
	return {
		"spec": sp,
		"dur": _v(s, "d_thorn", "dur", base("thorn", "dur")) + _b(s, "d_thorn", "dur"),
		"dmg": _v(s, "d_thorn", "dmg", base("thorn", "dmg")) * (1.0 + _b(s, "d_thorn", "dmg")),
		"kb": base("thorn", "kb") * (1.0 + _b(s, "d_thorn", "kb")),
		"dr": _v(s, "d_thorn", "dr", _b(s, "d_thorn", "dr")),
		"boom": _v(s, "d_thorn", "boom"), "boom_pct": _v(s, "d_thorn", "boom_pct"),
		"boom_cap": _v(s, "d_thorn", "boom_cap"), "boom_r": _v(s, "d_thorn", "boom_r"),
		"phys": _v(s, "d_thorn", "phys"),
	}

# ---- passives ----
static func tox(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "d_tox"),
		"chance": base("tox", "ch") + _b(s, "d_tox", "chance"),
		"dps": base("tox", "dps") * (1.0 + _b(s, "d_tox", "dmg")),
		"dur": base("tox", "dur") + _b(s, "d_tox", "dur"),
		"refresh": _b(s, "d_tox", "refresh") > 0.0, "weaken": _b(s, "d_tox", "weaken"),
		"spread_r": _v(s, "d_tox", "spread_r"), "spread_n": int(_v(s, "d_tox", "spread_n")), "spread_pct": _v(s, "d_tox", "spread_pct"),
		"low_bonus": _v(s, "d_tox", "low_bonus"), "low_at": _v(s, "d_tox", "low_at"),
		"near_r": _v(s, "d_tox", "near_r"), "near_secs": _v(s, "d_tox", "near_secs"),
	}

static func liv(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "d_liv"),
		"range": _v(s, "d_liv", "range", base("liv", "range")) * (1.0 + _b(s, "d_liv", "protect_range")),
		"redirect": 1.0 + _b(s, "d_liv", "redirect"), "near_dr": _b(s, "d_liv", "near_dr"), "haste": _b(s, "d_liv", "haste"),
		"split_dr": _v(s, "d_liv", "split_dr"),
		"save_hp": _v(s, "d_liv", "save_hp"), "save_pct": _v(s, "d_liv", "save_pct"), "save_cd": _v(s, "d_liv", "save_cd"),
		"rage_dmg": _v(s, "d_liv", "rage_dmg"), "rage_aspd": _v(s, "d_liv", "rage_aspd"), "rage_t": _v(s, "d_liv", "rage_t"),
	}

static func dec(s: PlayerState) -> Dictionary:
	var sp := spec(s, "d_dec")
	var wide := 1.0 + _b(s, "d_dec", "radius")
	return {
		"spec": sp,
		"R": _v(s, "d_dec", "radius", base("dec", "R")) * wide,
		"dur": _v(s, "d_dec", "dur", base("dec", "dur")) + _b(s, "d_dec", "dur"),
		"dps": base("dec", "dps") * (1.0 + _b(s, "d_dec", "dmg")),
		"slow": _b(s, "d_dec", "slow"),
		"spawn_r": _v(s, "d_dec", "spawn_r") * wide, "spawn_dur": _v(s, "d_dec", "spawn_dur"),
		"spawn_pct": _v(s, "d_dec", "spawn_pct"), "spawn_max": int(_v(s, "d_dec", "spawn_max")),
		"heal": _v(s, "d_dec", "heal"),
		"boom": _v(s, "d_dec", "boom") * (1.0 + _b(s, "d_dec", "dmg")), "boom_r": _v(s, "d_dec", "boom_r") * wide,
	}

static func bond(s: PlayerState) -> Dictionary:
	return {
		"spec": spec(s, "d_bond"),
		"pct": base("bond", "pct") + _b(s, "d_bond", "pct"),
		"radius": base("bond", "radius") * (1.0 + _b(s, "d_bond", "radius")),
		"heal": _b(s, "d_bond", "heal"), "low_heal": _b(s, "d_bond", "low_heal"), "summon_heal": _b(s, "d_bond", "summon_heal"),
		"weapon_heal": _v(s, "d_bond", "weapon_heal"),
		"mana_pct": _v(s, "d_bond", "mana_pct"), "mana_cap": _v(s, "d_bond", "mana_cap"),
		"over_dmg": _v(s, "d_bond", "over_dmg"), "over_t": _v(s, "d_bond", "over_t"),
	}
