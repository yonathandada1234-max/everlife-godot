class_name FrostLayout
extends RefCounted
## The fixed shape of Frostmore: the mountain wall, the uneven borders, the snowy pines and what lines the
## edges. Built from the web game's seeded numbers, so everything stands where it does there.

const TILT := 0.78

static var _data: Dictionary = {}
static var _made: Dictionary = {}

class Dice:
	var s: int
	func _init(seed_value: int) -> void:
		s = seed_value
	func q() -> float:
		s = (s * 16807) % 2147483647
		return s / 2147483647.0

static func data() -> Dictionary:
	if _data.is_empty():
		_data = JSON.parse_string(FileAccess.get_file_as_string("res://data/frostmore.json"))
	return _data

## Web fmx(y), measured from the region's west edge: where the mountains begin.
static func mountain_x(y: float) -> float:
	return float(data()["w"]) - 470.0 + sin(y / 140.0) * 40.0 + sin(y / 53.0) * 14.0

## Web eSide('frost'): thickness of the border on side t/b/l at coordinate a (x in the region, or y).
static func edge_side(side: String, a: float) -> float:
	var e: Dictionary = data()["edge"]
	var s: float = e["seed_" + side]
	var x := a + float(data()["x0"]) if side != "l" else a   # the web measures with world coordinates
	var n := sin(x * .011 + s) * .55 + sin(x * .029 + s * 2.3) * .3 + sin(x * .067 + s * 4.1) * .15
	return maxf(0.0, float(e[side]) * (1.0 + .42 * n))

## The six-pointed outlines of a pine's three skirts.
static func _skirts(d: Dice) -> Array:
	var out := []
	for i in 3:
		var b := -22.0 - i * 24.0
		var w := 27.0 - i * 5.0
		var p := PackedVector2Array()
		for q in [[-w, b], [-w * .4, b + 4.0], [0.0, b - 2.0], [w * .4, b + 4.0], [w, b], [0.0, b - 36.0]]:
			var x: float = q[0] + (d.q() - .5) * 4.0
			var y: float = q[1] + (d.q() - .5) * 4.0
			p.append(Vector2(x, y))
		out.append(p)
	return out

## The great pine the old woman sits under (web BT).
static func granny_tree() -> Dictionary:
	var d := data()
	var g: Dictionary = d["granny_tree"]
	return {"k": "pine", "x": d["granny"][0] + g["at"][0], "y": d["granny"][1] + g["at"][1], "cr": g["cr"], "sz": g["sz"], "ph": g["ph"],
			"L": _skirts(Dice.new(int(g["seed"]))), "fruit": false}

## {"pines": [...], "edge": [...]}; positions are relative to the region's west edge.
static func get_layout() -> Dictionary:
	if _made.is_empty():
		_made = {"pines": _pines(), "edge": _edge()}
	return _made

static func _pines() -> Array:
	var d := data()
	var W := float(d["w"])
	var H := float(d["h"])
	var dice := Dice.new(4242)
	var out := []
	var k := 0
	while k < 3600 and out.size() < 175:
		k += 1
		var x := 60.0 + dice.q() * (W - 60.0)
		var y := 70.0 + dice.q() * (H - 110.0)
		if x > mountain_x(y) - 90.0:
			continue
		if d["tree_clear"].any(func(c): return Vector2(x - c[0], (y - c[1]) / TILT).length() < c[2]):
			continue
		if out.any(func(o): return Vector2(o["x"] - x, (o["y"] - y) / TILT).length() < 85.0):
			continue
		var sz := .85 + dice.q() * .4
		var ph := dice.q() * 6.0
		out.append({"k": "pine", "x": x, "y": y, "cr": 12.0 * sz, "sz": sz, "ph": ph, "L": _skirts(dice),
				"fruit": out.size() % 6 == 1 and sz < 1.5})
	return out

## Web eGen('frost'): pines and snowy rocks along the top, bottom and west edges.
static func _edge() -> Array:
	var W := float(data()["w"])
	var H := float(data()["h"])
	var dice := Dice.new(7771 + 5 * 313)
	var out := []
	var pines := 0
	for side in ["t", "b", "l"]:
		var horiz: bool = side != "l"
		var a1 := W if horiz else H
		for row in (1 if side == "b" else 2):
			var a := 10.0 + dice.q() * 20.0
			while a < a1 - 10.0:
				var th := edge_side(side, a)
				if th >= 24.0:
					var dep: float = th * .45 + dice.q() * th * .4 if row else 8.0 + dice.q() * 14.0
					var x := a
					var y := th - dep
					if side == "b":
						y = H - th + dep + 4.0
					elif side == "l":
						x = th - dep
						y = a
					if side == "t" and row == 0:
						y = maxf(y, 16.0)
					var u := dice.q()
					if side != "b" and u < .8:
						var sz := .85 + dice.q() * .45
						var ph := dice.q() * 6.0
						out.append({"pine": true, "x": x, "y": y, "sz": sz, "ph": ph, "L": _skirts(dice), "v": pines % 12})
						pines += 1
					else:
						var sz := .8 + dice.q() * .6 if side == "b" else .9 + dice.q() * .5
						var n := 7 + int(dice.q() * 3)
						var pts := PackedVector2Array()
						for i in n:
							var an := float(i) / n * 6.283
							var rx := (20.0 + dice.q() * 9.0) * sz
							var ry := (13.0 + dice.q() * 5.0) * sz
							pts.append(Vector2(cos(an) * rx, -12.0 * sz + sin(an) * ry))
						out.append({"pine": false, "x": x, "y": y, "pts": pts})
				a += (34.0 if horiz else 30.0) + dice.q() * (22.0 if horiz else 16.0)
	return out
