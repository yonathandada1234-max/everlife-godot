class_name ClassRules
extends RefCounted
## Central actions of the class system (web cls_core.js): unlock, walk a path, learn, upgrade, equip, class XP.
## Definitions are in data/classes.json and data/abilities.json. Ability EFFECTS are not here (stage 5, part B).

static func ability(id: String) -> Dictionary:
	return GameData.of("abilities")["abilities"][id]

static func is_ability(id: String) -> bool:
	return GameData.of("abilities")["abilities"].has(id)

static func class_def(id: String) -> Dictionary:
	for c in GameData.of("classes")["classes"]:
		if c.get("id", "") == id:
			return c
	return {}

static func need(lv: int) -> int:   # web CLSCFG.need: round(40 * l^1.45)
	var n: Dictionary = GameData.of("classes")["level"]
	return int(roundf(float(n["base"]) * pow(lv, float(n["power"]))))

## Web clsUnlock(): a woken path starts with 1 upgrade point.
static func unlock(player: Node, c: String) -> void:
	var cs: ClassState = player.state.classes
	if class_def(c).is_empty() or cs.unlocked.has(c):
		return
	cs.unlocked.append(c)
	cs.of_class(c)["pts"] += 1

## "Walk this path": abilities of other classes are removed from the slots.
static func walk_path(player: Node, c: String) -> void:
	var cs: ClassState = player.state.classes
	if not cs.unlocked.has(c):
		return
	for k in cs.slots:
		if cs.slots[k] != "" and ability(cs.slots[k])["cls"] != c:
			cs.slots[k] = ""
	cs.current = c

static func learned(cs: ClassState, id: String) -> bool:
	var c: String = ability(id)["cls"]
	return cs.unlocked.has(c) and cs.of_class(c)["n"].get(id, 0) > 0

static func rank(cs: ClassState, id: String, node: String) -> int:
	return int(cs.of_class(ability(id)["cls"])["n"].get(id + "." + node, 0))

static func spent_in(cs: ClassState, id: String) -> int:
	var s := 0
	for q in AbilityTree.nodes(id):
		s += rank(cs, id, q["id"])
	return s

static func learn(player: Node, id: String) -> bool:
	var cs: ClassState = player.state.classes
	var c: String = ability(id)["cls"]
	var d := cs.of_class(c)
	if d["n"].get(id, 0) > 0 or d["pts"] < 1 or not cs.unlocked.has(c):
		return false
	d["pts"] -= 1
	d["n"][id] = 1
	return true

static func requirements_met(cs: ClassState, id: String, q: Dictionary) -> bool:
	var tier_need: Array = GameData.of("classes")["tier_need"]
	if spent_in(cs, id) < int(tier_need[int(q["t"]) - 1]):
		return false
	if q.has("req"):
		for x in q["req"]:
			if rank(cs, id, x) > 0:
				return true
		return false
	return true

## Web nodeSt(): "nolearn", "ex" (other choice taken), "own" (maxed), "lock", "part", "ok".
static func node_state(cs: ClassState, id: String, q: Dictionary) -> String:
	var r := rank(cs, id, q["id"])
	if not learned(cs, id):
		return "nolearn"
	if q.has("ex"):
		for o in AbilityTree.nodes(id):
			if o["id"] != q["id"] and o.get("ex", "") == q["ex"] and rank(cs, id, o["id"]) > 0:
				return "ex"
	if r >= int(q["max"]):
		return "own"
	if not requirements_met(cs, id, q):
		return "part" if r > 0 else "lock"
	return "part" if r > 0 else "ok"

static func can_buy(cs: ClassState, id: String, q: Dictionary) -> bool:
	var st := node_state(cs, id, q)
	return (st == "ok" or st == "part") and cs.of_class(ability(id)["cls"])["pts"] > 0 and requirements_met(cs, id, q)

static func buy(player: Node, id: String, node: String) -> bool:
	var cs: ClassState = player.state.classes
	for q in AbilityTree.nodes(id):
		if q["id"] == node and can_buy(cs, id, q):
			var d := cs.of_class(ability(id)["cls"])
			d["pts"] -= 1
			d["n"][id + "." + node] = rank(cs, id, node) + 1
			return true
	return false

## Web clsEquip(): 2 active + 2 passive slots; equipping again removes; a full pair replaces the second.
static func equip(player: Node, id: String) -> void:
	var cs: ClassState = player.state.classes
	if not learned(cs, id):
		return
	var a: String = ability(id)["ty"]
	var b := a + "2"
	if cs.slots[a] == id or cs.slots[b] == id:
		for k in [a, b]:
			if cs.slots[k] == id:
				cs.slots[k] = ""
	else:
		var free := func(k: String) -> bool: return cs.slots[k] == "" and player.state.bag.gear.get(k) == null
		var key := a if free.call(a) else b
		cs.slots[key] = id
		player.state.bag.gear[key] = null

## Web clsKill(): the walked class gets max(4, round(xp*.8)) class XP.
static func kill_xp(player: Node, enemy_xp: float) -> void:
	var d := GameData.of("classes")
	class_xp(player, player.state.classes.current, maxf(float(d["kill_xp_min"]), roundf(enemy_xp * float(d["kill_xp_mult"]))))

## Web clsXP(): each class level gives 1 upgrade point; max level 60.
static func class_xp(player: Node, c: String, amount: float) -> void:
	var cs: ClassState = player.state.classes
	if c == "" or not cs.unlocked.has(c) or amount <= 0.0:
		return
	var d := cs.of_class(c)
	var max_lv := int(GameData.of("classes")["level"]["max"])
	if d["lv"] >= max_lv:
		return
	var n := int(roundf(amount))
	d["xp"] += n
	var cname: String = class_def(c)["n"]
	FloatText.spawn(player.get_parent(), player.global_position + Vector2(10, -14), 104.0, "+%d %s" % [n, cname], Color("a6e36a"), 1.2)
	var up := false
	while d["lv"] < max_lv and d["xp"] >= need(d["lv"]):
		d["xp"] -= need(d["lv"])
		d["lv"] += 1
		d["pts"] += 1
		up = true
	if d["lv"] >= max_lv:
		d["xp"] = 0
	if up:
		Snd.play("lvl")
		var h := player.get_tree().get_first_node_in_group("hud")
		if h:
			h.toast("%s Level up! %s Level %d" % [cname, cname, d["lv"]])

## A fight is on: a foe nearby is close or was just struck, or a great foe's bar is up.
static func in_combat(player: Node) -> bool:
	for e in player.get_tree().get_nodes_in_group("enemies"):
		if e.hp <= 0:
			continue
		var d: float = e.global_position.distance_to(player.global_position)
		if d < 260.0 or (d < 600.0 and e.get("ag") != null and e.ag > 0.0) or (e.is_in_group("bosses") and e.has_method("bar_on") and e.bar_on()):
			return true
	return false

## Points this class has spent (0 = nothing to reset).
static func spent_points(cs: ClassState, c: String) -> int:
	var d := cs.of_class(c)
	return maxi(0, int(d["lv"]) - int(d["pts"]))

static func respec_fee() -> int:
	return int(GameData.of("classes")["respec_fee"])

## Reset one class at the Crystal for a few Luz bones: the points come back, level and XP stay.
## Returns "" when done, otherwise why not.
static func respec(player: Node, c: String) -> String:
	var cs: ClassState = player.state.classes
	if spent_points(cs, c) <= 0:
		return "Nothing to reset."
	if in_combat(player):
		return "Not during a fight."
	var bag: Inventory = player.state.bag
	if bag.count("luz") < respec_fee():
		return "You need %d Luz bones." % respec_fee()
	bag.counts["luz"] = bag.count("luz") - respec_fee()
	if cs.current == c:   # what these points made leaves the world, without death effects
		player.abilities.feid.clear()
		player.abilities.druid.clear()
	ClassEditor.reset(player, c)
	return ""

static func spent_total(id: String) -> int:
	return AbilityTree.max_points(id)
