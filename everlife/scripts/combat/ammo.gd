class_name Ammo
extends RefCounted
## The bow's special arrows (world expansion). Plain arrows never run out; poison and wine arrows are counted in
## the bag and chosen with the arrow button. Numbers: data/ammo.json.

static var _data: Dictionary

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/ammo.json"))
	return _data

static func of(id: String) -> Dictionary:
	return data()[id]

## Central action: the next kind of arrow that there is any of.
static func next(p: Node) -> void:
	var bag: Inventory = p.state.bag
	var order: Array = data()["order"]
	var at := maxi(0, order.find(bag.ammo))
	for i in range(1, order.size() + 1):
		var id: String = order[(at + i) % order.size()]
		if id == "" or bag.count(id) > 0:
			if id != bag.ammo:
				bag.ammo = id
				Snd.play("pick")
				SaveManager.request(p.get_tree())
			return

## The kind the bow just loosed ("" = a plain arrow): one is used up as it leaves the string.
static func use(p: Node) -> String:
	var bag: Inventory = p.state.bag
	var id: String = bag.ammo
	if id == "":
		return ""
	if bag.count(id) <= 0:
		bag.ammo = ""
		return ""
	bag.counts[id] = bag.count(id) - 1
	if bag.count(id) <= 0:
		bag.ammo = ""
	return id

## What an arrow that drew blood leaves in an enemy.
static func land(id: String, o: Node, by: Node) -> void:
	if id == "" or not o is EnemyBase or o.status.under or o.hp <= 0:
		return
	var d: Dictionary = of(id)
	if d.has("venom"):
		o.status.envenom(d["venom"], by)
	if d.has("wine"):
		o.status.drink(o, d["wine"])
