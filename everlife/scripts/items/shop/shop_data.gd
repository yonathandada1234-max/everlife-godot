class_name ShopData
extends RefCounted
## What Bambi sells (data/shop.json) and the buying rules (web renderShop / buy). Luz bones are the money.

static func db() -> Dictionary:
	return GameData.of("shop")

static func title() -> String:
	return "Bambi’s Shop"

static func greeting() -> String:
	return String(db()["default_message"])

static func speaker() -> String:
	return "Bambi"

static func price(id: String) -> int:
	for r in db()["rows"]:
		if r["id"] == id:
			return int(r["price"])
	return 0

## A new game day refills the shelves.
static func restock(story: StoryState) -> void:
	var day := int(story.clock / 1440.0)
	if day > story.shop_day:
		story.shop_day = day
		story.shop_berry = int(db()["daily"]["berry"])
		story.shop_rope = int(db()["daily"]["rope"])

static func rows(p: Node, story: StoryState) -> Array:
	var bag: Inventory = p.state.bag
	var out := []
	for r in db()["rows"]:
		var row: Dictionary = r.duplicate()
		var id: String = row["id"]
		var ok := true
		var sold := ""
		match id:
			"berry":
				ok = story.shop_berry > 0
				sold = "Sold out"
				row["info"] = row["info"] % story.shop_berry
			"rope":
				ok = story.shop_rope > 0
				sold = "Sold out"
				row["info"] = row["info"] % story.shop_rope
			"wmap":
				ok = not story.map_got
				sold = "Sold"
			"compass":
				if p.state.level < 2 and "compass" not in bag.own:
					continue
				ok = "compass" not in bag.own
				sold = "Sold"
			_:
				ok = id not in bag.own
				sold = "Sold"
		row["ok"] = ok
		row["sold"] = sold
		out.append(row)
	return out

## Returns what Bambi says.
static func buy(p: Node, story: StoryState, row: Dictionary) -> String:
	var bag: Inventory = p.state.bag
	var cost := int(row["price"])
	if GameFlow.editor:
		bag.counts["luz"] = maxi(bag.count("luz"), 999)
	if bag.count("luz") < cost:
		return "“You don’t have enough Luz bones for that.”"
	if not GameFlow.editor:
		bag.counts["luz"] = bag.count("luz") - cost
	var id: String = row["id"]
	var said := ""
	match id:
		"berry":
			story.shop_berry -= 1
			bag.counts["berry"] = bag.count("berry") + 1
			bag.known["berry"] = true
			bag.fresh["berry"] = true
			said = "“Pleasure doing business.”" if story.shop_berry > 0 else "“That was the last of them. Sorry... come back tomorrow.”"
		"rope":
			story.shop_rope -= 1
			bag.counts["rope"] = bag.count("rope") + 1
			bag.fresh["rope"] = true
			said = "“Strong rope. Don’t ask where it came from.”" if story.shop_rope > 0 else "“That was the last coil for today. Come back tomorrow.”"
		"wmap":
			story.map_got = true
			story.map_seen = false
			said = "“Most of it is blank. Whoever went out to fill it in never came back.”"
		_:
			bag.own.append(id)
			bag.fresh[id] = true
			if id == "compass":
				story.map_seen = false
				said = "“Follow the needle. And dress warm.”"
			else:
				said = "“Take good care of it. It’s the last bow I have.”"
	SaveManager.request(p.get_tree())
	return said
