class_name MerchantData
extends RefCounted
## The night merchant's wares and buying rules (world expansion; data/merchant.json). Same shape as ShopData, so
## ShopScreen serves both. The stock of one visit lives in story.merchant = {"visit": n, "stock": {offer: left}}.

static func db() -> Dictionary:
	return GameData.of("merchant")

## Which night's visit the clock is in, or -1 while he is away.
static func visit_at(clock: float) -> int:
	var from := float(db()["arrive_hour"]) * 60.0
	var h := fmod(clock, 1440.0)
	if h < from and h >= float(db()["leave_hour"]) * 60.0:
		return -1
	return int(floorf((clock - from) / 1440.0))

## A new visit gets a new pick of the wares ("rotate" in merchant.json; off = everything, every visit). The same
## visit never restocks, whatever is reloaded: what was bought stays sold.
static func stock_for(story: StoryState, visit: int, players: Array) -> void:
	if visit < 0:
		return
	var pool: Array = db()["offers"].filter(func(o): return not players.any(func(p): return has(p, o)))
	if int(story.merchant.get("visit", -999)) == visit:
		if not db().get("rotate", true):   # a visit picked under rotation still gets the missing wares
			var stock: Dictionary = story.merchant.get("stock", {})
			for o in pool:
				if not stock.has(o["id"]):
					stock[o["id"]] = 1
		return
	var picked := pool.duplicate()
	if db().get("rotate", true):
		picked.shuffle()
		picked = picked.slice(0, int(db()["offers_per_visit"]))
	var stock := {}
	for o in picked:
		stock[o["id"]] = 1
	story.merchant.merge({"visit": visit, "stock": stock}, true)
	for k in ["x", "y", "dir", "down"]:
		story.merchant.erase(k)

## A thing that is bought only once, and is already this player's.
static func has(p: Node, o: Dictionary) -> bool:
	if o.has("stone"):
		return p.state.stones.has(o["stone"])
	return o.get("once", false) and p.state.bag.count(o["give"]) > 0

static func title() -> String:
	return String(db()["name"])

static func greeting() -> String:
	return String(db()["shop_line"])

static func speaker() -> String:
	return String(db()["name"])

static func restock(_story: StoryState) -> void:
	pass

static func rows(p: Node, story: StoryState) -> Array:
	var out := []
	var stock: Dictionary = story.merchant.get("stock", {})
	for o in db()["offers"]:
		if not stock.has(o["id"]):
			continue
		var row: Dictionary = o.duplicate()
		row["ok"] = int(stock[row["id"]]) > 0 and not has(p, row)
		row["sold"] = "Sold"
		out.append(row)
	return out

static func buy(p: Node, story: StoryState, row: Dictionary) -> String:
	var bag: Inventory = p.state.bag
	var stock: Dictionary = story.merchant.get("stock", {})
	var cost := int(row["price"])
	if int(stock.get(row["id"], 0)) <= 0 or has(p, row):
		return "“Gone, gone! Hihihi!”"
	if GameFlow.editor:
		bag.counts["luz"] = maxi(bag.count("luz"), 999)
	if bag.count("luz") < cost:
		return "“No bones, no gifts! Shishishi...”"
	if not GameFlow.editor:
		bag.counts["luz"] = bag.count("luz") - cost
	stock[row["id"]] = 0
	if row.has("stone"):
		FeidStones.give(p, row["stone"])
	else:
		var id: String = row["give"]
		bag.counts[id] = bag.count(id) + int(row["count"])
		bag.fresh[id] = true
	SaveManager.request(p.get_tree())
	return "“Hihihihi! A fine choice!”"
