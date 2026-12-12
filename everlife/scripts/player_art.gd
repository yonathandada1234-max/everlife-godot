class_name PlayerArt
extends RefCounted
## How a player is drawn (port of drawPlayer()). Used by the Player and by the Feid Clone.

const TILT := 0.78
# ---- Look: ported from drawPlayer() in the web game ----
const INK := Color("2e2418")
const SK := Color("ecc9a0")
const HC := Color("5b3a24")
const TUNIC := Color("f3eee2")
const SHIRT := Color("4f7570")
const PANTS := Color("7a5c3e")
const CAPE := Color("c4553d")

static func pose(bag: Inventory, face: float, walk: float, mv: float, atk: float, facing: Vector2) -> Dictionary:
	return {"face": face, "walk": walk, "mv": mv, "atk": atk, "facing": facing, "gear": bag.gear}

static func _poly(ci: CanvasItem, pts: Array, fill: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	ci.draw_colored_polygon(p, fill)
	var closed := p.duplicate()
	closed.append(p[0])
	ci.draw_polyline(closed, INK, 1.4, true)

static func draw(ci: CanvasItem, pose: Dictionary) -> void:
	var face_side: float = pose["face"]
	var walk: float = pose["walk"]
	var moving_blend: float = pose["mv"]
	var atk: float = pose["atk"]
	var facing: Vector2 = pose["facing"]
	var gear: Dictionary = pose["gear"]
	var weapon: String = gear["weapon"] if gear.get("weapon") != null else ""
	var pants: bool = gear.get("pants") != null
	var shirt: bool = gear.get("shirt") != null
	var cape: bool = gear.get("cape") != null
	var sleeve := SHIRT if shirt else SK
	var f := face_side
	var s := sin(walk) * 5.0
	var t := Time.get_ticks_msec() / 1000.0
	var br := sin(t * 2.3)
	var iw := 1.0 - moving_blend
	var bob := absf(sin(walk)) * -2.5 * (0.4 + 0.6 * moving_blend)
	# shadow
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	ci.draw_circle(Vector2.ZERO, 15, Color(INK, 0.22))
	ci.draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# legs
	for leg in [[-3.6, s], [3.6, -s]]:
		var a := Vector2(leg[0], -14)
		var b := Vector2(leg[0] + leg[1], -1)
		ci.draw_line(a, b, INK, 7.5 if pants else 6.5, true)
		ci.draw_line(a, b, PANTS if pants else SK, 4.5 if pants else 3.4, true)
	for fx in [-3.6 + s, 3.6 - s]:
		ci.draw_set_transform(Vector2(fx + f * 1.4, 0), 0, Vector2(1, 2.2 / 3.9))
		ci.draw_circle(Vector2.ZERO, 3.9, Color("3a2a1e"))
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	# back arm, shorts, tunic, neck
	var bx := -f * 8.5 + s * 0.5
	ci.draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), INK, 6.4, true)
	ci.draw_line(Vector2(-f * 6.5, -31), Vector2(bx, -19), sleeve, 3.6, true)
	ci.draw_circle(Vector2(bx, -18.5), 2.6, SK)
	if pants:
		_poly(ci, [[-8.5,-16],[8.5,-16],[8.8,-11],[-8.8,-11]], PANTS)
	else:
		_poly(ci, [[-8.8,-16],[8.8,-16],[9.4,-9],[1.2,-9],[0,-11.5],[-1.2,-9],[-9.4,-9]], TUNIC)
		ci.draw_line(Vector2(-8.6, -14), Vector2(8.6, -14), Color("9bb3c9"), 1.3)
	if shirt:
		_poly(ci, [[-8,-13],[-9.5,-30],[-6.5,-35],[6.5,-35],[9.5,-30],[8,-13]], SHIRT)
		ci.draw_line(Vector2(-7.6, -17), Vector2(7.6, -17), Color("3d5d59"), 1.4)
	else:
		_poly(ci, [[-7.6,-13],[-7,-30],[-4.5,-34.5],[4.5,-34.5],[7,-30],[7.6,-13]], TUNIC)
	ci.draw_rect(Rect2(-2.4, -38.5, 4.8, 4.5), SK)
	if cape:   # the red scarf and its tail
		_poly(ci, [[-8.5,-35],[8.5,-35],[9.5,-29.5],[-9.5,-29.5]], CAPE)
		var c0 := Vector2(f * -4.0, -29)
		var tip := Vector2(f * -12.0, -15)
		var mid := (c0 + tip) / 2.0
		var n := Vector2(-(tip.y - c0.y), tip.x - c0.x).normalized() * 3.0
		var tail := []
		for v in [c0 + n * 1.3, mid + n, tip + n * 0.4, tip - n * 0.4, mid - n, c0 - n * 1.3]:
			tail.append([v.x, v.y])
		_poly(ci, tail, CAPE)
	# head (mirrored by facing)
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(f * (1.0 + 0.025 * br * iw), 1.0 + 0.035 * br * iw))
	_ellipse(ci, Vector2(0, -46), 9.6, 10.4, SK)
	_poly(ci, [[-10,-43],[-11,-50],[-8.5,-55.5],[-3,-58.5],[3.5,-58],[8.5,-54.5],[10.6,-49],[9.5,-48.4],[7.5,-51.6],[4,-50],[1.5,-52.2],[-1.5,-49.6],[-4.5,-48.6],[-5.6,-44],[-7.5,-39.5],[-10,-40]], HC)
	_ellipse(ci, Vector2(-3.9, -44.5), 1.9, 2.7, SK)
	if fmod(t, 4.1) < 0.13:
		ci.draw_line(Vector2(1.2, -45.4), Vector2(4, -45.4), INK, 1.4)
		ci.draw_line(Vector2(5.4, -45.4), Vector2(8.2, -45.4), INK, 1.4)
	else:
		ci.draw_circle(Vector2(2.6, -45.6), 1.5, INK)
		ci.draw_circle(Vector2(6.8, -45.6), 1.5, INK)
	ci.draw_line(Vector2(1.2, -48.6), Vector2(3.8, -49.1), HC, 1.5)
	ci.draw_line(Vector2(5.6, -49.1), Vector2(8.2, -48.6), HC, 1.5)
	if gear.get("head") == "crown":
		_poly(ci, [[-9,-56],[-11,-67],[-4.5,-61.5],[0,-70],[4.5,-61.5],[11,-67],[9,-56]], Color("d9a441"))
		ci.draw_circle(Vector2(0, -59.5), 2.0, Color("cf4b3a"))
	# front arm: the weapon swings, bare fists punch toward the aim
	ci.draw_set_transform(Vector2(sin(walk) * 0.9 * moving_blend, bob + br * 1.3 * iw), 0, Vector2(1.0 + 0.025 * br * iw, 1.0 + 0.035 * br * iw))
	var hx := f * 10.0
	var hy := -22.0
	var p := 1.0 - atk / Player.ATK_TIME
	var aim := facing.angle()
	var sw := aim - 1.1 + 2.2 * p
	var ranged := weapon == "bow" or weapon == "twand" or weapon == "wand"
	if weapon != "" and weapon != "bow" and atk > 0.0:
		var pk := sin(PI * p)
		var ang := aim if ranged else sw
		var reach := 7.0 + pk * 10.0 if ranged else 10.0 + pk * 5.0
		hx = f * 6.5 + cos(ang) * reach
		hy = -29.0 + sin(ang) * reach * TILT
	var hpx := hx
	var hpy := hy
	if weapon == "":
		var pp := sin(PI * p) if atk > 0.0 else 0.0
		hpx = hx + (cos(aim) * (6.0 + pp * 14.0) if atk > 0.0 else f)
		hpy = hy + (sin(aim) * (6.0 + pp * 14.0) * TILT if atk > 0.0 else 4.0)
	ci.draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), INK, 6.4, true)
	ci.draw_line(Vector2(f * 6.5, -31), Vector2(hpx, hpy), sleeve, 3.6, true)
	if weapon == "":
		ci.draw_circle(Vector2(hpx, hpy), 4.2, INK)
		ci.draw_circle(Vector2(hpx, hpy), 2.9, SK)
	else:
		_weapon(ci, weapon, Vector2(hx, hy), sw if atk > 0.0 else (-0.9 if f > 0 else -2.24), atk, facing, f)
	ci.draw_set_transform(Vector2.ZERO)
	if atk > 0.0 and not ranged:   # the swing arc
		var chv: float = pose.get("chv", 0.0)
		var R: float = {"yhammer": 62.0, "lsword": 56.0, "": 30.0}.get(weapon, 50.0) * (1.0 + chv * 0.35)
		var A := 1.1 if weapon != "" else 0.6
		ci.draw_set_transform(Vector2(0, -20), 0, Vector2(1, TILT))
		var al := minf(1.0, atk * 6.0)
		if p > 0.02:
			ci.draw_arc(Vector2.ZERO, R, aim - A, aim - A + A * 2.0 * p, 20, Color(INK, al), 11.0, true)
			ci.draw_arc(Vector2.ZERO, R, aim - A, aim - A + A * 2.0 * p, 20, Color(Color("ffd56b" if chv > 0.2 else "f6ecc8"), al), 6.0 + chv * 4.0, true)
		ci.draw_set_transform(Vector2.ZERO)

## The weapon in the hand (web drawPlayer(), weapon branch).
static func _weapon(ci: CanvasItem, weapon: String, h: Vector2, a: float, atk: float, facing: Vector2, f: float) -> void:
	if weapon == "bow":
		var ba := facing.angle() if atk > 0.0 else (-0.35 if f > 0 else PI + 0.35)
		var dir := Vector2.from_angle(ba)
		var side := dir.orthogonal()
		var arc := PackedVector2Array()
		for i in 13:
			arc.append(h - dir * 4.0 + Vector2.from_angle(ba - 1.25 + i / 12.0 * 2.5) * 14.0)
		ci.draw_polyline(arc, INK, 5.0, true)
		ci.draw_polyline(arc, Color("8a6a44"), 2.6, true)
		var pull := -7.0 * sin(PI * (1.0 - atk / Player.ATK_TIME)) if atk > 0.0 else 0.0
		ci.draw_polyline(PackedVector2Array([arc[0], h - dir * 4.0 + dir * pull, arc[12]]), Color("efe6cf"), 1.3, true)
	else:
		var L: float = {"lsword": 34.0, "yhammer": 36.0, "twand": 32.0}.get(weapon, 26.0)
		var tip := h + Vector2(cos(a) * L, sin(a) * L * TILT * 1.2)
		var col := Color("4a3866") if weapon == "twand" else (Color("8a6a44") if weapon == "yhammer" or weapon == "wand" else (Color("e3e6e8") if weapon == "lsword" else Color("d9d2b8")))
		ci.draw_line(h, tip, INK, 5.4 if weapon == "lsword" else 6.0, true)
		ci.draw_line(h, tip, col, 2.6 if weapon == "lsword" else 3.0, true)
		if weapon == "yhammer":
			var head := Transform2D(a, tip) * PackedVector2Array([Vector2(-4, -9), Vector2(11, -9), Vector2(11, 9), Vector2(-4, 9)])
			ci.draw_colored_polygon(head, Color("5b6670"))
			head.append(head[0])
			ci.draw_polyline(head, INK, 2.4, true)
		if weapon == "lsword":
			ci.draw_line(h, h + Vector2(cos(a) * 5.0, sin(a) * 5.0 * TILT * 1.2), Color("b8402f"), 3.6)
		if weapon == "wand":
			ci.draw_circle(tip, 5.0, Color("f08a35"))
			ci.draw_circle(tip, 2.5, Color("f6d35c"))
		if weapon == "twand":
			ci.draw_circle(tip, 9.0, Color(0.69, 0.49, 1.0, 0.35))
			ci.draw_circle(tip, 4.5, Color("b07cff"))
			ci.draw_circle(tip, 1.8, Color("fff7a8"))
	ci.draw_circle(h, 2.8, SK)

static func _ellipse(ci: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 25:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	ci.draw_colored_polygon(pts, col)
	ci.draw_polyline(pts, INK, 2.0, true)
