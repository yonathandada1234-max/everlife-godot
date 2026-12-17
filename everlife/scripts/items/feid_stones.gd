class_name FeidStones
extends RefCounted
## Feid Stones (web FSDEF, FS): one player's stones, which weapon each is set in, and their rank.
## s.stones = { id: {"r": rank, "w": weapon id or ""} }. Numbers: data/stones.json.

const RANKS := ["I", "II", "III", "IV", "V"]

static var _data: Dictionary

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/stones.json"))
	return _data

static func def(id: String) -> Dictionary:
	return data()["stones"][id]

static func max_rank() -> int:
	return int(data()["max_rank"])

## The weapon icon's picture of a stone at a rank.
static func icon(id: String, rank: int) -> Texture2D:
	return CrystalUI.icon("fs_%s%d" % [id, rank])

static func value(id: String, rank: int) -> float:
	return float(def(id)["val"][clampi(rank, 1, max_rank()) - 1])

static func effect_text(id: String, rank: int) -> String:
	if def(id)["eff"] == "chill":
		return "Freeze buildup x%s" % str(value(id, rank))
	var v := int(roundf(value(id, rank) * 100.0))
	return "+%d%% Strength" % v if def(id)["eff"] == "str" else "%d%% Lifesteal" % v

## The stone set in this weapon, or "".
static func in_weapon(s: PlayerState, w: String) -> String:
	for id in s.stones:
		if w != "" and s.stones[id]["w"] == w:
			return id
	return ""

## Strength multiplier from the stone in the weapon in hand (web fsStrM()).
static func str_mult(s: PlayerState) -> float:
	var id := in_weapon(s, s.bag.weapon_id())
	if id == "" or def(id)["eff"] != "str":
		return 1.0
	return 1.0 + value(id, int(s.stones[id]["r"]))

## Lifesteal (web fsSnap / fsSteal): the health of every foe just before a weapon blow... Empty without
## the stone in the weapon in hand.
static func snapshot(p: Node) -> Dictionary:
	var out := {}
	var id := in_weapon(p.state, p.state.bag.weapon_id())
	if id == "" or not def(id)["eff"] in ["steal", "chill"] or not p.is_alive():
		return out
	for o in p.get_tree().get_nodes_in_group("enemies") + p.get_tree().get_nodes_in_group("bosses"):
		if o is FrostAnimal or o.hp <= 0 or (o.is_in_group("bandit") and not o.hostile):
			continue
		out[o] = o.hp
	return out

## ...and right after it: a share of what was taken comes back as health.
static func steal(p: Node, before: Dictionary) -> void:
	if before.is_empty():
		return
	var id := in_weapon(p.state, p.state.bag.weapon_id())
	if id != "" and def(id)["eff"] == "chill":
		_freeze(p, id, before)
		return
	var total := 0.0
	var best := 0.0
	var from: Node2D = null
	for o in before:
		if not is_instance_valid(o):
			continue
		var d: float = before[o] - maxf(0.0, o.hp)
		if d > 0.0:
			total += d
			if d > best:
				best = d
				from = o
	if total <= 0.0 or id == "" or not p.is_alive():
		return
	var s: PlayerState = p.state
	s.steal_acc += total * value(id, int(s.stones[id]["r"]))
	var n := int(floorf(s.steal_acc))
	if n >= 1:
		s.steal_acc -= n
		var heal := minf(n, s.max_hp - s.hp)
		if heal > 0.0:
			s.hp += heal
			FloatText.spawn(p.get_parent(), p.global_position, 70.0, "+%d" % int(heal), Color("7fe05a"), 0.9)
	if from:
		SpellFx.burst(p.get_parent(), from.global_position.lerp(p.global_position, 0.3), [Color("ff4a5a"), Color("ffb0b8")], 6, 60.0, 30.0)

## The Chill Stone: cold gathers in every foe this blow really hurt. A slow weapon brings more of it at once, a
## quick one less, so speed alone freezes nothing sooner.
static func _freeze(p: Node, id: String, before: Dictionary) -> void:
	var d: Dictionary = def(id)["freeze"]
	var cd := float(ItemData.weapon(p.state.bag.weapon_id())["cd"])
	var amount := value(id, int(p.state.stones[id]["r"])) * clampf(cd / float(d["cd_ref"]), 0.5, 2.0)
	for o in before:
		if is_instance_valid(o) and o.hp > 0 and o.hp < before[o]:
			HitSplash.hit(o, "chill")
			o.status.chill(o, d, amount)

## Central actions.
static func give(p: Node, id: String) -> void:
	var s: PlayerState = p.state
	if s.stones.has(id):
		return
	s.stones[id] = {"r": 1, "w": ""}
	s.bag.fresh["fs:" + id] = true
	Snd.play("pick")
	ItemActions.toast(p, "Obtained: " + def(id)["n"])
	SaveManager.request(p.get_tree())

static func set_in(p: Node, w: String, id: String) -> void:
	var s: PlayerState = p.state
	if not s.stones.has(id) or w not in s.bag.own:
		return
	var old := in_weapon(s, w)
	if old != "":
		s.stones[old]["w"] = ""
	s.stones[id]["w"] = w
	Snd.play("ward")
	SaveManager.request(p.get_tree())

static func unset(p: Node, w: String) -> void:
	var id := in_weapon(p.state, w)
	if id != "":
		p.state.stones[id]["w"] = ""
		SaveManager.request(p.get_tree())

static func upgrade(p: Node, id: String) -> bool:
	var s: PlayerState = p.state
	if not s.stones.has(id):
		return false
	var rank := int(s.stones[id]["r"])
	if rank >= max_rank():
		return false
	var need := int(def(id)["cost"][rank])
	if s.bag.count("luz") < need or s.level < int(def(id)["lv"][rank]):
		return false
	s.bag.counts["luz"] = s.bag.count("luz") - need
	s.stones[id]["r"] = rank + 1
	Snd.play("lvl")
	SaveManager.request(p.get_tree())
	return true
