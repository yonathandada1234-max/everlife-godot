class_name HitFx
extends Node2D
## What a blow looks like (web trackHits, impact, parts, splats, sparks): chips of bone or drops of blood,
## stains on the ground, a flash, the damage number. It watches the health of everyone who can be hurt,
## so no weapon or spell has to remember to ask. Animals die at once, so they call hit() themselves.

const TILT := 0.78
const INK := Color("2e2418")
const BLOOD := [Color("b0281e"), Color("8e1d15"), Color("cf3a2a")]
const BONES := [Color("ece4cc"), Color("d6ccae"), Color("bfb593")]
const SHADE := [Color("6a4aa8"), Color("3a2a5a"), Color("b07cff")]
const BURN := [Color("ff9a3c"), Color("f6d35c"), Color("e0552f")]
const POISON := [Color("a6e36a"), Color("6fbf4a"), Color("c9a0e6")]
const MAX_SPLATS := 110

static var _now: HitFx

var _parts: Array = []
var _splats: Array = []
var _sparks: Array = []
var _ground := Node2D.new()
var _air := Node2D.new()
var _wait := 5        # frames before watching: a loaded game must not splash
var _redraw := 0.0

func _ready() -> void:
	_now = self
	_ground.z_index = -6   # on the ground, under everything that stands
	_air.z_index = 2200    # over the dark of the cave
	for n in [_ground, _air]:
		add_child(n)
	_ground.draw.connect(_draw_ground)
	_air.draw.connect(_draw_air)

## The health this body has now is the normal one (it vanished rather than was hurt).
static func forget(o: Object) -> void:
	if o.has_meta("fx_hp"):
		o.remove_meta("fx_hp")

## A blow on an animal (web dmgAnimal -> impact).
static func hit_animal(o: Node2D, dmg: float, dir: Vector2, deer: bool, soft: bool) -> void:
	if _now:
		_now._impact(o.global_position, dmg, dir, "blood", 1.05 if deer else 0.6, o.hp <= 0, false, 1 if soft else 0)

## A chip thrown into the air that falls and slides (snow under a dash).
static func toss(at: Vector2, z: float, v: Vector2, vz: float, col: Color, size: float, life: float) -> void:
	if _now:
		_now._parts.append({"x": at.x, "y": at.y, "z": z, "vx": v.x, "vy": v.y, "vz": vz, "blood": false, "col": col, "sz": size, "life": life, "land": false, "rot": 0.0})

## Gold burst around a player who gained a level (web gainXP).
static func level_up(p: Node2D) -> void:
	if _now == null:
		return
	_now._sparks.append({"at": p.global_position, "z": 30.0, "a": -PI / 2.0, "life": 0.16, "big": true})
	for i in 26:
		var an := randf() * TAU
		var sp := 80.0 + randf() * 160.0
		_now._parts.append({"x": p.global_position.x, "y": p.global_position.y, "z": 20.0 + randf() * 30.0,
				"vx": cos(an) * sp, "vy": sin(an) * sp, "vz": 200.0 + randf() * 200.0, "blood": false,
				"col": [Color("f2c94c"), Color("fff3d0"), Color("e7b04c")][i % 3], "sz": 2.4, "life": 1.4, "land": false, "rot": randf() * 6.0})

func _watch() -> void:
	var players := get_tree().get_nodes_in_group("players")
	for p in players:
		var hp: float = p.state.hp
		var was: float = p.get_meta("fx_hp", hp)
		p.set_meta("fx_hp", hp)
		if _wait <= 0 and hp < was:
			ScreenFx.player_hit()
			_impact(p.global_position, was - hp, p.hurt_dir, "blood", 1.0, hp <= 0.0, true, 0)
			HurtMarks.on(p, "blood", 1.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		var hp: float = e.hp
		var was: float = e.get_meta("fx_hp", hp)
		e.set_meta("fx_hp", hp)
		if _wait > 0 or hp >= was:
			continue
		var from: Vector2 = e.global_position
		var best := 1e12
		for p in players:
			if p.global_position.distance_squared_to(e.global_position) < best:
				best = p.global_position.distance_squared_to(e.global_position)
				from = p.global_position
		var dir: Vector2 = e.global_position - from
		dir.y /= TILT
		var kind: String = e.hit_kind()
		var soft: int = e.soft_hit
		e.soft_hit = 0
		if soft > 0 and hp <= 0:
			soft = 0   # the blow that kills bursts like any other
		_impact(e.global_position, was - hp, dir.normalized(), kind, e.hit_scale(), hp <= 0, false, soft)
		if kind != "shade":
			HurtMarks.on(e, kind, e.hit_scale())

func _impact(at: Vector2, n0: float, dir: Vector2, kind: String, s: float, dead: bool, is_player: bool, soft: int) -> void:
	var number := "-%d" % int(roundf(n0))
	if soft > 0:   # burning and poison: a small coloured number and a few embers
		var cols: Array = POISON if soft == 2 else BURN
		_number(at, 22.0 * s + 40.0, number, cols[0], 0.7)
		for i in 6:
			_parts.append({"x": at.x + (randf() - 0.5) * 10.0 * s, "y": at.y, "z": 14.0 + randf() * 26.0 * s,
					"vx": (randf() - 0.5) * 30.0, "vy": (randf() - 0.5) * 20.0, "vz": 60.0 + randf() * 90.0, "blood": false,
					"col": cols[i % 3], "sz": 1.8, "life": 0.6, "land": false, "rot": 0.0})
		return
	var n := minf(4.0, n0 / (20.0 if is_player else 10.0))
	var big := s > 1.0
	var blood := kind == "blood"
	var z0 := 22.0 * s
	if not is_player:
		ScreenFx.impact(dead, big)
	var count := mini(45 if is_player else 18, int(roundf((13 if is_player else 6) * n * (1.15 if dead else 1.0) * (1.3 if big else 1.0) \
			if blood else (11 if is_player else 8) * n * (1.15 if dead else 1.0) * (1.3 if big else 1.0))))
	count = Mobile.fewer(count)
	var a0 := dir.angle()
	var cols: Array = SHADE if kind == "shade" else (BLOOD if blood else BONES)
	for i in count:
		var a := a0 + (randf() - 0.5) * (3.4 if dead else 1.7)
		var sp := (90.0 + randf() * 260.0) * (1.2 if big else 1.0)
		_parts.append({"x": at.x + (randf() - 0.5) * 8.0 * s, "y": at.y + (randf() - 0.5) * 5.0, "z": z0 + (randf() - 0.5) * 18.0 * s,
				"vx": cos(a) * sp, "vy": sin(a) * sp, "vz": 120.0 + randf() * 260.0, "blood": blood, "col": cols[i % 3],
				"sz": (2.0 + randf() * (2.6 if blood else 2.4)) * (1.4 if big else 1.0), "life": 1.6 if blood else 2.6, "land": false, "rot": randf() * 6.0})
	if blood:
		var r := (5.0 + n * 3.0 + (10.0 if dead else 0.0)) if is_player else (3.0 + n * 1.5 + (4.0 if dead else 0.0))
		_splat(at + Vector2(dir.x * 12.0, dir.y * 9.0), r * s, BLOOD[1])
		if dead and is_player:
			for i in 4:
				_splat(at + Vector2((randf() - 0.5) * 40.0, (randf() - 0.5) * 26.0), 4.0 + randf() * 6.0, BLOOD[i % 3])
	elif kind != "shade":
		for i in int(ceilf(n * 2.0 * s)):
			_splat(at + Vector2((randf() - 0.5) * 20.0 * s, (randf() - 0.5) * 12.0 * s), 2.0 + randf() * 3.0, Color(220 / 255.0, 210 / 255.0, 180 / 255.0, 0.7))
	_sparks.append({"at": at - Vector2(dir.x * 8.0, 0), "z": z0, "a": a0, "life": 0.16, "big": big or dead})
	_number(at, z0 + (70.0 if big else 44.0), number, Color("ff6a55") if is_player else Color("fff3d0"), 0.85)

func _number(at: Vector2, z: float, s: String, col: Color, life: float) -> void:
	FloatText.spawn(get_parent(), at + Vector2((randf() - 0.5) * 14.0, 0), z, s, col, life)

func _splat(at: Vector2, r: float, col: Color) -> void:
	var blobs := []
	for i in 2 + randi() % 4:
		blobs.append([Vector2((randf() - 0.5) * r * 1.6, (randf() - 0.5) * r * 1.1), r * (0.35 + randf() * 0.6)])
	while Mobile.on() and _splats.size() >= MAX_SPLATS / 4:
		_splats.pop_front()
	_splats.append({"at": at, "r": r, "col": col, "blobs": blobs, "life": 30.0})
	if _splats.size() > MAX_SPLATS:
		_splats.pop_front()
	_redraw = 0.0

func _process(dt: float) -> void:
	_watch()
	_wait -= 1
	for i in range(_parts.size() - 1, -1, -1):
		var q: Dictionary = _parts[i]
		q["life"] -= dt
		if q["life"] <= 0.0:
			_parts.remove_at(i)
			continue
		if not q["land"]:
			q["vz"] -= 1100.0 * dt
			q["z"] += q["vz"] * dt
			q["rot"] += dt * 9.0
		else:
			var d := pow(0.002, dt)
			q["vx"] *= d
			q["vy"] *= d
		q["x"] += q["vx"] * dt
		q["y"] += q["vy"] * dt * TILT
		if not q["land"] and q["z"] <= 0.0:
			q["z"] = 0.0
			q["land"] = true
			if q["blood"]:
				if randf() < 0.55:
					_splat(Vector2(q["x"], q["y"]), 1.4 + randf() * 2.4, q["col"])
				q["life"] = minf(q["life"], 0.05)
			else:
				q["vx"] *= 0.25
				q["vy"] *= 0.25
	for i in range(_sparks.size() - 1, -1, -1):
		_sparks[i]["life"] -= dt
		if _sparks[i]["life"] <= 0.0:
			_sparks.remove_at(i)
	for i in range(_splats.size() - 1, -1, -1):
		_splats[i]["life"] -= dt
		if _splats[i]["life"] <= 0.0:
			_splats.remove_at(i)
			_redraw = 0.0
	_redraw -= dt
	if _redraw <= 0.0:   # stains only change when they appear and as they fade
		_redraw = 0.2
		_ground.queue_redraw()
	_air.queue_redraw()

## Circles squashed by a transform: tiny ellipses far from the origin cannot be triangulated.
func _draw_ground() -> void:
	for q in _splats:
		var col: Color = q["col"]
		col.a *= minf(1.0, q["life"] / 6.0) * 0.85
		var at: Vector2 = q["at"]
		var squash := Vector2(1, TILT * 0.75)
		_ground.draw_set_transform(at, 0, squash)
		_ground.draw_circle(Vector2.ZERO, q["r"], col)
		for b in q["blobs"]:
			_ground.draw_set_transform(at + b[0], 0, squash)
			_ground.draw_circle(Vector2.ZERO, b[1], col)

func _draw_air() -> void:
	for q in _parts:
		var a := minf(1.0, q["life"] * 2.0)
		var at := Vector2(q["x"], q["y"] - q["z"])
		var col := Color(q["col"], a)
		var sz: float = q["sz"]
		if q["blood"]:
			_air.draw_set_transform(Vector2.ZERO)
			_air.draw_circle(at, sz, col)
		else:
			_air.draw_set_transform(at, q["rot"])
			var r := Rect2(-sz, -sz * 0.6, sz * 2.0, sz * 1.2)
			_air.draw_rect(r, col)
			_air.draw_rect(r, Color(INK, a), false, 1.0)
	_air.draw_set_transform(Vector2.ZERO)
	for q in _sparks:
		var p: float = 1.0 - q["life"] / 0.16
		var R: float = (34.0 if q["big"] else 22.0) * (0.5 + p)
		var at: Vector2 = q["at"] - Vector2(0, q["z"])
		for i in 6:
			var u := Vector2.from_angle(q["a"] + (i - 2.5) * 0.42)
			_air.draw_line(at + u * R * 0.35, at + u * R, Color(Color("fff7dc"), 1.0 - p), 5.0 if q["big"] else 3.5)
