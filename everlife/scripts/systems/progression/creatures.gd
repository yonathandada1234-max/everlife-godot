class_name Creatures
extends RefCounted
## The Druid's awakened creatures for one player (web plBase, plLimit). The numbers come from DruidStats.

static func worn_passive(s: PlayerState, id: String) -> bool:
	var cs := s.classes
	return (cs.slots["passive"] == id or cs.slots["passive2"] == id) and ClassRules.learned(cs, id) and cs.current == ClassRules.ability(id)["cls"]

static func limit(s: PlayerState, kind: String) -> int:
	return DruidStats.limit(s, kind)

static func base(s: PlayerState, kind: String) -> Dictionary:
	return DruidStats.creature(s, kind)
