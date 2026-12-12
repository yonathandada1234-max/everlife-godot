class_name DashFx
extends Node2D
## What a dash leaves behind (web dashFX, drawGM, drawWind): two skid lines on the ground, streaks of
## wind, a puff where it starts and ends, and thrown snow in Frostmore. Only outdoors in the forest and
## the snow, as in the web game. This node draws on the ground; its child draws in the air.

const TILT := 0.78
const STEP := 0.016
const MAX_MARKS := 160
const FROST_X := 59000.0   # the snowland starts here
const EAST_END := 64800.0  # beyond it lie the house, the cave and the dead land: no marks there
const SNOW := [Color("ffffff"), Color("e6eef5"), Color("cfdbe7")]

var _marks: Array = []
var _wind: Array = []
var _puffs: Array = []
var _dashing := {}   # player -> time waiting for the next mark (web P._ac)
var _air := Node2D.new()
var _dirty := false

func _ready() -> void:
	z_index = -6   # on the ground, under everything that stands
	_air.z_as_relative = false
	_air.z_index = 30
	_air.draw.connect(_draw_air)
	add_child(_air)

func _physics_process(dt: float) -> void:
	for p in get_tree().get_nodes_in_group("players"):
		_track(p, dt)
	for list in [_marks, _wind, _puffs]:
		for i in range(list.size() - 1, -1, -1):
			list[i]["life"] -= dt
			if list[i]["life"] <= 0.0:
				list.remove_at(i)
	if _marks.size() > MAX_MARKS:
		_marks = _marks.slice(_marks.size() - MAX_MARKS)
	var busy := not (_marks.is_empty() and _wind.is_empty() and _puffs.is_empty())
	if busy or _dirty:
		queue_redraw()
		_air.queue_redraw()
	_dirty = busy

func _track(p: Player, dt: float) -> void:
	var at := p.global_position
	var outdoors := at.x < EAST_END
	var frost := outdoors and at.x >= FROST_X
	if p.dash <= 0.0 or not p.is_alive():
		if _dashing.erase(p) and outdoors:
			_puffs.append({"at": at, "life": 0.4, "r": 7.0, "frost": frost})
		return
	if not _dashing.has(p):
		_dashing[p] = 0.0
		if outdoors:
			_puffs.append({"at": at, "life": 0.45, "r": 9.0, "frost": frost})
	_dashing[p] += dt
	var a := Vector2(p.facing.x, p.facing.y * TILT).angle()
	while _dashing[p] > STEP:
		_dashing[p] -= STEP
		if not outdoors:
			continue
		_marks.append({"at": at + Vector2((randf() - 0.5) * 4.0, (randf() - 0.5) * 3.0), "a": a, "life": 1.6, "w": 0.8 + randf() * 0.4, "frost": frost})
		_wind.append({"at": at, "a": a, "life": 0.3, "h": -10.0 - randf() * 38.0, "len": 20.0 + randf() * 26.0, "b": (randf() - 0.5) * 6.0, "frost": frost})
		if frost and randf() < 0.45:
			var an := a + PI + (randf() - 0.5) * 1.4
			var sp := 60.0 + randf() * 90.0
			HitFx.toss(at, 2.0, Vector2(cos(an) * sp, sin(an) * sp / TILT), 90.0 + randf() * 120.0, SNOW[randi() % 3], 1.8 + randf() * 1.4, 0.7)

func _draw() -> void:
	if _marks.is_empty():
		return
	for frost in [false, true]:
		var dark := PackedVector2Array()
		var dark_cols := PackedColorArray()
		var light := PackedVector2Array()
		var light_cols := PackedColorArray()
		for m in _marks:
			if m["frost"] != frost:
				continue
			var al := minf(1.0, m["life"] / 0.7)
			var t := Transform2D(m["a"], m["at"]) * Transform2D(Vector2(m["w"], 0), Vector2(0, 1), Vector2.ZERO)
			for q in [Vector2(-8, -2.5), Vector2(6, -1.6), Vector2(-7, 3.2), Vector2(7, 2.2)]:
				dark.append(t * q)
			for q in [Vector2(-8, -3.4), Vector2(6, -2.5), Vector2(-7, 2.3), Vector2(7, 1.3)]:
				light.append(t * q)
			var dc := Color(118 / 255.0, 142 / 255.0, 168 / 255.0, al * 0.5) if frost else Color(58 / 255.0, 74 / 255.0, 34 / 255.0, al * 0.35)
			var lc := Color(1, 1, 1, al * 0.95) if frost else Color(226 / 255.0, 232 / 255.0, 182 / 255.0, al * 0.6)
			for i in 2:   # one colour per line segment
				dark_cols.append(dc)
				light_cols.append(lc)
		if dark.is_empty():
			continue
		draw_multiline_colors(dark, dark_cols, 3.2 if frost else 2.6)
		draw_multiline_colors(light, light_cols, 2.0 if frost else 1.6)

func _draw_air() -> void:
	for w in _wind:
		var p: float = 1.0 - w["life"] / 0.3
		var col := Color(150 / 255.0, 178 / 255.0, 205 / 255.0) if w["frost"] else Color(1.0, 250 / 255.0, 232 / 255.0)
		col.a = (1.0 - p) * 0.75
		var b: float = w["b"]
		_air.draw_set_transform(w["at"] + Vector2(0, w["h"]), w["a"])
		_air.draw_polyline(ReaperArt.quad(Vector2(-10.0 - p * 16.0, b), Vector2(-w["len"] * 0.6 - p * 14.0, b - 4.0 - p * 4.0), Vector2(-w["len"] - 10.0 - p * 22.0, b - 1.0), 6), col, 2.4 * (1.0 - p * 0.5))
	_air.draw_set_transform(Vector2.ZERO)
	for q in _puffs:
		var p: float = 1.0 - q["life"] / 0.45
		var rr: float = q["r"] * (1.0 + p * 2.4)
		var alpha := clampf(1.0 - p, 0.0, 1.0) * 0.8
		var at: Vector2 = q["at"]
		var ring := SkelArt.ell_pts(at.x, at.y, rr, rr * TILT * 0.55, 20)
		if q["frost"]:
			_air.draw_colored_polygon(ring, Color(245 / 255.0, 249 / 255.0, 252 / 255.0, 0.55 * alpha))
		ring.append(ring[0])
		_air.draw_polyline(ring, Color(Color.WHITE if q["frost"] else Color("f3e8c6"), alpha), 3.0 * (1.0 - p * 0.6))
		var dust := Color(170 / 255.0, 196 / 255.0, 222 / 255.0, 0.9) if q["frost"] else Color(210 / 255.0, 196 / 255.0, 150 / 255.0, 0.8)
		dust.a *= alpha
		for i in 5:
			var an: float = i * 1.26 + at.x * 0.1
			var d := rr * 0.9
			_air.draw_circle(at + Vector2(cos(an) * d, sin(an) * d * TILT * 0.55 - p * 6.0), maxf(0.1, 2.2 * (1.0 - p)), dust)
