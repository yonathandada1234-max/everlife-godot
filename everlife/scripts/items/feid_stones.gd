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
	return "+%d%% Strength" % int(roundf(value(id, rank) * 100.0))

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
