class_name Creatures
extends RefCounted
## Numbers of the Druid's awakened creatures (web plBase, plLimit, gPer). The creatures themselves come with the abilities.

static func _worn_passive(s: PlayerState, id: String) -> bool:
	var cs := s.classes
	return (cs.slots["passive"] == id or cs.slots["passive2"] == id) and ClassRules.learned(cs, id) and cs.current == ClassRules.ability(id)["cls"]

static func limit(s: PlayerState, kind: String) -> int:
	var grove := ClassRules.rank(s.classes, "d_wake", "grove")
	return (1 if kind == "tree" else 2) + grove

static func growth_per(s: PlayerState) -> float:
	return 0.05 + 0.02 * ClassRules.rank(s.classes, "d_anc", "per")

static func base(s: PlayerState, kind: String) -> Dictionary:
	var cs := s.classes
	var kin := ClassRules.rank(cs, "d_wake", "kin")
	var hp_m := 1.0 + 0.15 * ClassRules.rank(cs, "d_wake", "hp")
	if _worn_passive(s, "d_liv"):
		hp_m += 0.1 * ClassRules.rank(cs, "d_liv", "tough")
	var atk_m := (1.0 + 0.1 * ClassRules.rank(cs, "d_wake", "pow")) * (1.0 + Stats.av(s, "mag") * 0.008)
	if kind == "tree":
		return {"hp": int(roundf(100.0 * hp_m)), "atk": 10.0 * atk_m}
	return {"hp": int(roundf(40.0 * hp_m)), "atk": 10.0 * (1.0 / 3.0 + kin / 6.0) * atk_m}
