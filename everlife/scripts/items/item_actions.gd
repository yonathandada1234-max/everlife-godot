class_name ItemActions
extends RefCounted
## Central actions on one player's inventory: receive, equip, drop, eat (web pickup, toggleItem, dropItem, eat, useQ).

static func _hud(p: Node) -> Node:
	return p.get_tree().get_first_node_in_group("hud")

static func toast(p: Node, s: String) -> void:
	var h := _hud(p)
	if h:
		h.toast(s)

static func _rise(p: Node, z: float, s: String, col: Color, life := 0.9) -> void:
	FloatText.spawn(p.get_parent(), p.global_position, z, s, col, life)

## Something was picked up off the ground.
static func receive(p: Node, id: String) -> void:
	SaveManager.request(p.get_tree())
	var bag: Inventory = p.state.bag
	if ItemData.is_gear(id):
		if id not in bag.own:
			bag.own.append(id)
		bag.fresh[id] = true
		toast(p, "You got: %s" % ItemData.title(id))
		return
	bag.counts[id] = bag.count(id) + 1
	match id:
		"luz":
			_rise(p, 66.0, "+1 Luz", Color("efe6cf"))
		"coal":
			_rise(p, 66.0, "+1 Charcoal", Color("cfc6b8"))
		"branch":
			_rise(p, 66.0, "+1 Branch", Color("e6cfa0"))
		_:
			bag.fresh[id] = true
			if ItemData.is_food(id):
				toast(p, "Picked up: %s" % ItemData.title(id, bag.known.has(id)))
			else:
				_rise(p, 66.0, "+1 %s" % ItemData.title(id), Color("efe6cf"), 1.0)

## Equip / Remove. Food is eaten instead.
static func toggle(p: Node, id: String) -> String:
	var bag: Inventory = p.state.bag
	if ClassRules.is_ability(id):   # a class ability in a slot: Equip / Remove
		ClassRules.equip(p, id)
		return ""
	if ItemData.is_food(id):
		return eat(p, id)
	if id not in bag.own:
		return ""
	var slot: String = ItemData.gear(id)["slot"]
	if slot == "key":
		return ""
	if slot == "active" or slot == "passive":
		if bag.is_worn(id):
			for k in [slot, slot + "2"]:
				if bag.gear[k] == id:
					bag.gear[k] = null
		else:
			var cs: ClassState = p.state.classes
			var key := slot if bag.gear.get(slot) == null and cs.slots.get(slot, "") == "" else slot + "2"
			bag.gear[key] = id
			cs.slots[key] = ""
	else:
		bag.gear[slot] = null if bag.is_worn(id) else id
	bag.fresh.erase(id)
	return ""

## Returns the message shown in the bag.
static func eat(p: Node, id: String) -> String:
	var bag: Inventory = p.state.bag
	if bag.count(id) <= 0:
		return ""
	bag.counts[id] = bag.count(id) - 1
	Snd.play("eat")
	var f: Dictionary = ItemData.db()["food"][id]
	var was := f.has("known") or bag.known.has(id)
	bag.known[id] = true
	var st: PlayerState = p.state
	var before := st.hp
	var eff := float(f["eff"])
	var world := p.get_tree().get_first_node_in_group("worlds")
	if eff > 0.0 and world and world.story.clock < st.rested_until:
		eff = roundf(eff * 1.1)
	st.hp = clampf(st.hp + eff, 1.0, st.max_hp)
	var got := int(roundf(st.hp - before))
	var msg: String
	if f["eff"] > 0:
		msg = "You ate %s. %s" % [f["n"], "+%d health!" % got if got > 0 else "You were already at full health."]
	elif f["eff"] < 0:
		msg = "%s%s is poisonous! %d health." % ["" if was else "Uh oh... ", f["n"], got]
	else:
		msg = "You ate %s. Nothing happened." % f["n"]
	if not was:
		msg += " Now you know what it is."
	if got != 0:
		_rise(p, 62.0, ("+" if got > 0 else "") + str(got), Color("8fe08a") if got > 0 else Color("d29be6"), 1.2)
	return msg

static func toggle_quick(bag: Inventory, id: String) -> void:
	var i := bag.quick.find(id)
	if i >= 0:
		bag.quick[i] = null
		return
	var e := bag.quick.find(null)
	bag.quick[e if e >= 0 else 1] = id

static func use_quick(p: Node, i: int) -> void:
	var bag: Inventory = p.state.bag
	var id: Variant = bag.quick[i]
	if id == null or bag.count(id) <= 0 or not p.is_alive():
		return
	var msg := eat(p, id)
	if msg != "":
		toast(p, msg)

## Put one of something back on the ground in front of the player. Key items and worn gear stay.
static func drop(p: Node, id: String) -> bool:
	var bag: Inventory = p.state.bag
	if id == "bed":   # furniture is not dropped on the ground: it is set up at home
		var home := p.get_tree().get_first_node_in_group("furnishing")
		if bag.count(id) <= 0 or not home.place_bed(p):
			return false
		bag.counts[id] = bag.count(id) - 1
		SaveManager.request(p.get_tree())
		return true
	if ItemData.is_gear(id):
		if id not in bag.own or bag.is_worn(id) or ItemData.gear(id)["slot"] == "key":
			return false
		bag.own.erase(id)
		bag.fresh.erase(id)
	elif bag.count(id) > 0:
		bag.counts[id] = bag.count(id) - 1
		if bag.counts[id] <= 0 and id in bag.quick:
			bag.quick[bag.quick.find(id)] = null
	else:
		return false
	var at: Vector2 = p.global_position + Vector2(p.facing.x * 24.0 + randf_range(-7, 7), p.facing.y * 18.0 * 0.78 + 12.0 + randf_range(-4, 4))
	DropItem.spawn(p.get_parent(), at, id, p)
	SaveManager.request(p.get_tree())
	return true
