class_name FrostRoam
extends RefCounted
## Web roam() in the snowland: a short walk to somewhere near (now and then far), then a rest.

var _to := Vector2.ZERO
var _rest := randf() * 3.0
var _stuck := 0.0

func clear() -> void:
	_to = Vector2.ZERO

## Moves the walker; true when it actually walked.
func step(o: EnemyBase, dt: float, speed: float, far_chance: float) -> bool:
	if _to == Vector2.ZERO:
		_rest -= dt
		if _rest > 0.0:
			return false
		var hearth := Frostmore.place("hearth")
		for k in 30:
			var far := randf() < far_chance
			var q := Vector2(Frostmore.x0() + 80.0 + randf() * (Frostmore.size().x - 600.0), 80.0 + randf() * (Frostmore.size().y - 160.0)) if far \
					else o.global_position + Vector2(randf_range(-350, 350), randf_range(-250, 250))
			if Frostmore.walk(q) and Vector2(q.x - hearth.x, (q.y - hearth.y) / EnemyBase.TILT).length() > 260.0:
				_to = q
				break
		_rest = 1.0 + randf() * 3.0
		_stuck = 0.0
		return false
	var v := Vector2(_to.x - o.global_position.x, (_to.y - o.global_position.y) / EnemyBase.TILT)
	if v.length() < 16.0:
		_to = Vector2.ZERO
		return false
	var u := v.normalized()
	var before := o.global_position
	o.slide(Vector2(u.x, u.y * EnemyBase.TILT) * speed * dt)
	o.fs = 1.0 if u.x > 0 else -1.0
	var moved := o.global_position.distance_to(before)
	_stuck = _stuck + dt if moved < speed * dt * 0.3 else 0.0
	if _stuck > 1.0:
		_to = Vector2.ZERO
	return moved > 0.0
