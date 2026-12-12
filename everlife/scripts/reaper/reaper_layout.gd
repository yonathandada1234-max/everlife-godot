class_name ReaperLayout
extends RefCounted
## Where the ruined huts and dead trees of Reaper's Gate stand. Same seeded numbers as the web game
## (RHU, RTR), so every hut and tree is where it was there. Positions are local to the area.

const TILT := 0.78

static var _made: Dictionary = {}
static var _s := 0

static func data() -> Dictionary:
	return GameData.of("reaper")

static func _q() -> float:
	_s = (_s * 16807) % 2147483647
	return _s / 2147483647.0

static func _dd(ax: float, ay: float, bx: float, by: float) -> float:
	return Vector2(ax - bx, (ay - by) / TILT).length()

## The stone path across the land (web pathR).
static func path_y(x: float) -> float:
	return 1400.0 + sin(x / 420.0) * 120.0 + sin(x / 170.0) * 28.0

## {"huts": [...], "trees": [...]}
static func get_layout() -> Dictionary:
	if not _made.is_empty():
		return _made
	var d := data()
	var W := float(d["w"])
	var H := float(d["h"])
	var gate := Vector2(d["gate"][0], d["gate"][1])
	var huts: Array = []
	var trees: Array = []
	_s = 6161
	var k := 0
	while k < 9000 and huts.size() < 30:
		k += 1
		var w := 100.0 + _q() * 70.0
		var dp := 60.0 + _q() * 45.0
		var ht := 55.0 + _q() * 45.0
		var x := 560.0 + _q() * (W - 760.0)
		var y := 230.0 + dp + _q() * (H - 360.0 - dp)
		var py := path_y(x)
		if y > py - 80.0 and y - dp < py + 80.0:
			continue
		if d["clusters"].any(func(c): return _dd(x, y - dp / 2.0, c[0], c[1]) < 230.0):
			continue
		if d["fires"].any(func(f): return _dd(x, y - dp / 2.0, f[0], f[1]) < 160.0):
			continue
		if _dd(x, y, gate.x, gate.y) < 460.0:
			continue
		if huts.any(func(h): return absf(h["x"] - x) < (h["w"] + w) / 2.0 + 70.0 and y > h["y"] - h["d"] - dp - 60.0 and y - dp < h["y"] + 60.0):
			continue
		var tp: Array = []
		for i in 7:
			tp.append(0.3 + _q() * 0.7)
		var bk: Array = []
		for i in 7:
			bk.append(0.45 + _q() * 0.55)
		var door := (_q() - 0.5) * 0.5
		var beam := _q() < 0.6
		var sd := 1 + int(floor(_q() * 9e5))
		huts.append({"x": x, "y": y, "w": w, "d": dp, "ht": ht, "tp": tp, "bk": bk, "door": door, "beam": beam, "sd": sd})
	k = 0
	while k < 6000 and trees.size() < 100:
		k += 1
		var x := 40.0 + _q() * (W - 80.0)
		var y := 60.0 + _q() * (H - 100.0)
		if absf(y - path_y(x)) < 70.0 or _dd(x, y, gate.x, gate.y) < 260.0:
			continue
		if d["clusters"].any(func(c): return _dd(x, y, c[0], c[1]) < 150.0) or d["fires"].any(func(f): return _dd(x, y, f[0], f[1]) < 120.0):
			continue
		if huts.any(func(h): return x > h["x"] - h["w"] / 2.0 - 45.0 and x < h["x"] + h["w"] / 2.0 + 45.0 and y > h["y"] - h["d"] - 40.0 and y < h["y"] + 60.0):
			continue
		if trees.any(func(o): return _dd(x, y, o["x"], o["y"]) < 95.0):
			continue
		var sz := 0.85 + _q() * 0.45
		var sd := 1 + int(floor(_q() * 9e5))
		trees.append({"x": x, "y": y, "sz": sz, "sd": sd})
	# room around the ruin where the Reaper sits
	var r: Dictionary = d["ruin"]
	var c := Vector2(r["x"], r["y"] - r["d"] / 2.0)
	huts = huts.filter(func(h): return not (absf(h["x"] - c.x) < r["w"] / 2.0 + h["w"] / 2.0 + 230.0 and h["y"] > r["y"] - r["d"] - 260.0 and h["y"] - h["d"] < r["y"] + 330.0))
	trees = trees.filter(func(o): return not (_dd(o["x"], o["y"], c.x, c.y) < 360.0 or (absf(o["x"] - c.x) < r["w"] / 2.0 + 60.0 and o["y"] > r["y"] - r["d"] - 60.0 and o["y"] < r["y"] + 80.0)))
	_made = {"huts": huts, "trees": trees}
	return _made
