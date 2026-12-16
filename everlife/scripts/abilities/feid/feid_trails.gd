class_name FeidTrails
extends Node2D
## Void Trail: the burning paths dashes leave on the ground. Overlapping paths never add up on one enemy.

const COL := Color(155 / 255.0, 124 / 255.0, 240 / 255.0)
const WIDTH := 24.0   # how near a path an enemy must be

var passives: FeidPassives
var _list: Array = []   # {pts, t, dps}
var _tick := 0.0

func _ready() -> void:
	top_level = true
	z_index = -4

func any() -> bool:
	return not _list.is_empty()

func clear() -> void:
	_list.clear()
	queue_redraw()

func begin(st: Dictionary, at: Vector2) -> void:
	while _list.size() >= int(st["trail_max"]):
		_list.pop_front()
	_list.append({"pts": PackedVector2Array([at]), "t": float(st["trail_t"]), "dps": float(st["trail"])})

func _physics_process(dt: float) -> void:
	if _list.is_empty() or DialogBox.is_open:
		return
	var player := passives.feid.player
	if player.dash > 0.0:
		_list.back()["pts"].append(player.global_position)
	var i := _list.size() - 1
	while i >= 0:
		_list[i]["t"] -= dt
		if _list[i]["t"] <= 0.0:
			_list.remove_at(i)
		i -= 1
	_tick -= dt
	if _tick <= 0.0 and not _list.is_empty():
		_tick = 0.5
		for o in passives.feid.foes():
			var dps := 0.0
			for tr in _list:
				if _near(tr["pts"], o.global_position):
					dps = maxf(dps, tr["dps"])
			if dps > 0.0:
				passives.feid.hit(o, dps * 0.5 * passives.ability_power(), Vector2.ZERO, 0.0, true)
	queue_redraw()

func _near(pts: PackedVector2Array, p: Vector2) -> bool:
	for i in maxi(1, pts.size() - 1):
		var a := pts[i]
		var b := pts[mini(i + 1, pts.size() - 1)]
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b) if a != b else a) < WIDTH:
			return true
	return false

var _batch: Object = self   # see DrawBatch

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	for tr in _list:
		var al := clampf(float(tr["t"]) * 2.0, 0.0, 1.0)
		var pts: PackedVector2Array = tr["pts"]
		if pts.size() < 2:
			continue
		_batch.draw_polyline(pts, Color(COL, 0.25 * al), WIDTH, true)
		_batch.draw_polyline(pts, Color(0.9, 0.86, 1.0, 0.7 * al), 3.0, true)
