class_name Ammo
extends RefCounted
## The bow's special arrows (world expansion). No arrow ever runs out; poison and wine arrows are bought once
## and chosen with the arrow button above the weapon slot in the bag. Numbers: data/ammo.json.

static var _data: Dictionary

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/ammo.json"))
	return _data

static func of(id: String) -> Dictionary:
	return data()[id]

## Special arrows never run out: having one of a kind in the bag means having that kind for good.
static func owned(bag: Inventory, id: String) -> bool:
	return id == "" or bag.count(id) > 0

## Central action: the next kind of arrow the player has (the button in the bag).
static func next(p: Node) -> void:
	var bag: Inventory = p.state.bag
	var order: Array = data()["order"]
	var at := maxi(0, order.find(bag.ammo))
	for i in range(1, order.size() + 1):
		var id: String = order[(at + i) % order.size()]
		if owned(bag, id):
			if id != bag.ammo:
				bag.ammo = id
				Snd.play("pick")
				SaveManager.request(p.get_tree())
			return

## Central action: load this kind of arrow ("" = plain arrows).
static func load(p: Node, id: String) -> void:
	var bag: Inventory = p.state.bag
	if not owned(bag, id) or bag.ammo == id:
		return
	bag.ammo = id
	Snd.play("pick")
	SaveManager.request(p.get_tree())

## The kind the bow is loosing ("" = a plain arrow).
static func loosed(p: Node) -> String:
	var bag: Inventory = p.state.bag
	return bag.ammo if owned(bag, bag.ammo) else ""

## What an arrow that drew blood leaves in an enemy.
static func land(id: String, o: Node, by: Node) -> void:
	if id == "" or not o is EnemyBase or o.status.under or o.hp <= 0:
		return
	var d: Dictionary = of(id)
	if d.has("venom"):
		o.status.envenom(d["venom"], by)
		HitSplash.hit(o, "poison")
	if d.has("wine"):
		o.status.drink(o, d["wine"])
