class_name GhostSupport
extends EnemyBase
## The support ghost: never attacks. It hangs behind a fighting ghost and makes the ones near it stronger,
## faster and slowly whole again (web updSup, ghBuff).

var kind := "sup"
var buffed := false
var burst_done := false
var _cords := Node2D.new()

func _enemy_ready() -> void:
	var n := GhostCommon.numbers()
	max_hp = int(n["hp"])
	hp = max_hp
	st = "chase"
	add_to_group("ghosts")
	add_to_group("reaper_lights")
	_cords.z_index = -3
	_cords.draw.connect(_draw_cords)
	add_child(_cords)

func xp_value() -> float:
	return float(GhostCommon.numbers()["xp"])

func hit_kind() -> String:
	return "shade"

func hit_scale() -> float:
	return 1.15

func hit_sound() -> String:
	return "flesh"

func _drop_loot() -> void:
	pass

func reaper_lights(add: Callable) -> void:
	GhostCommon.light(self, add)

func _on_respawn() -> void:
	st = "chase"

func _others() -> Array:
	return get_tree().get_nodes_in_group("ghosts").filter(func(q): return q != self and q.kind != "sup")

var _heal := 0.0

func _buff(dt: float) -> void:
	var n := GhostCommon.numbers()
	var alive := hp > 0
	for o in _others():
		var on: bool = o.hp > 0 and alive and _dist(o.global_position) < float(n["buff_range"])
		if on == o.buffed and not on:
			continue
		o.buffed = on
		o.dmm = (float(n["fire_dmm"]) if o.kind == "fire" else 1.0) * (float(n["buff_dmm"]) if on else 1.0)
		o.speed = float(n["buff_spm"]) if on else 1.0
	_heal += dt * float(n["heal"])
	if _heal >= 1.0:
		var whole := int(_heal)
		_heal -= whole
		for o in _others():
			if o.buffed and o.hp < o.max_hp:
				o.hp = mini(o.max_hp, o.hp + whole)
				HitFx.forget(o)

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	_buff(dt)
	_cords.queue_redraw()
	GhostCommon.burst_on_death(self)
	if tick_dead(dt):
		return
	dt = status_dt(dt)
	if status.under:
		return
	update_mv()
	tick_knock(dt)
	var p := nearest_player()
	if p == null:
		return
	var near: Node2D = null
	var bd := 700.0
	for q in _others():
		if q.hp > 0 and _dist(q.global_position) < bd:
			bd = _dist(q.global_position)
			near = q
	var goal := home
	var px := p.global_position.x - global_position.x
	var py := (p.global_position.y - global_position.y) / TILT
	var pd := maxf(sqrt(px * px + py * py), 0.001)
	if near:
		var a := Vector2(p.global_position.x - near.global_position.x, (p.global_position.y - near.global_position.y) / TILT).normalized()
		goal = near.global_position - Vector2(a.x, a.y * TILT) * 75.0
	var m := Vector2(goal.x - global_position.x, (goal.y - global_position.y) / TILT)
	var go := m.length() > 24.0
	m = m.normalized()
	if pd < 150.0:
		m = Vector2(-px / pd, -py / pd)
		go = true
	if go:
		var v := float(GhostCommon.numbers()["sup_speed"]) * dt
		slide(Vector2(m.x * v, m.y * v * TILT))
		walk += dt * 6.0
	fs = 1.0 if p.global_position.x > global_position.x else -1.0

## Web drawGTethers: threads of green light to those it strengthens.
func _draw_cords() -> void:
	if hp <= 0:
		return
	var t := Time.get_ticks_msec() / 1000.0
	for o in _others():
		if not o.buffed or o.hp <= 0 or _dist(o.global_position) > float(GhostCommon.numbers()["buff_range"]):
			continue
		var a := Vector2(0, -50)
		var b: Vector2 = o.global_position - global_position + Vector2(0, -40)
		var mid := (a + b) / 2.0 + Vector2(0, -20.0 + sin(t * 3.0 + o.global_position.x) * 8.0)
		var line := ReaperArt.quad(a, mid, b, 16)
		_cords.draw_polyline(line, Color(168 / 255.0, 1.0, 176 / 255.0, 0.18), 5.0)
		_cords.draw_polyline(line, Color(200 / 255.0, 1.0, 205 / 255.0, 0.45), 1.4)

func _paint() -> void:
	GhostArt.draw(_batch, self)
