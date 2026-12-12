class_name FrostAnimal
extends Skeleton
## The shaggy snow crab and the long-necked snow horse (web FA, updFA, drawFA). They wander in peace and
## only fight back when struck; they leave meat, cooked if it was fire that killed them.

var kind := "crab"
var burnt := false          # killed by fire: the meat comes cooked
var _to := Vector2.ZERO
var _rest := randf() * 3.0
var _stuck := 0.0

func info() -> Dictionary:
	return FrostLayout.data()["animal_kinds"][kind]

func _enemy_ready() -> void:
	super()
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 9.0
	cs.shape = circle
	add_child(cs)
	max_hp = int(info()["hp"])
	hp = max_hp
	speed = info()["spm"]
	dmm = info()["dmm"]
	fs = 1.0 if randf() < 0.5 else -1.0

func xp_value() -> float:
	return info()["xp"]

func hit_kind() -> String:
	return "blood"

func hit_sound() -> String:
	return "flesh"

func hit_scale() -> float:
	return 0.9 if kind == "crab" else 1.0

func _on_respawn() -> void:
	super()
	burnt = false
	_to = Vector2.ZERO

func _drop_loot() -> void:
	var fire: bool = burnt or get_children().any(func(c): return c is Burning)
	var n := int(info()["meat"])
	for j in n:
		DropItem.spawn(get_parent(), global_position + Vector2((j - (n - 1) / 2.0) * 18.0, 6), "cmeat" if fire else "meat")

func _physics_process(dt: float) -> void:
	if DialogBox.is_open or hp <= 0 or ag > 0.0 or st != "chase":
		super(dt)
		return
	dt = status_dt(dt)
	if status.under:
		return
	update_mv()
	cd -= dt
	tick_knock(dt)
	_roam(dt)

## Web roam(): a short walk to somewhere near, then a rest.
func _roam(dt: float) -> void:
	if _to == Vector2.ZERO:
		_rest -= dt
		if _rest > 0.0:
			return
		for k in 30:
			var far := randf() < 0.25
			var q := Vector2(Frostmore.x0() + 80.0 + randf() * (Frostmore.size().x - 600.0), 80.0 + randf() * (Frostmore.size().y - 160.0)) if far \
					else global_position + Vector2(randf_range(-350, 350), randf_range(-250, 250))
			if Frostmore.walk(q) and Vector2(q.x - Frostmore.place("hearth").x, (q.y - Frostmore.place("hearth").y) / TILT).length() > 260.0:
				_to = q
				break
		_rest = 1.0 + randf() * 3.0
		_stuck = 0.0
		return
	var v := Vector2(_to.x - global_position.x, (_to.y - global_position.y) / TILT)
	if v.length() < 16.0:
		_to = Vector2.ZERO
		return
	var u := v.normalized()
	var before := global_position
	slide(Vector2(u.x, u.y * TILT) * float(info()["roam"]) * dt)
	fs = 1.0 if u.x > 0 else -1.0
	walk += dt * (12.0 if kind == "crab" else 8.0)
	_stuck = _stuck + dt if global_position.distance_to(before) < float(info()["roam"]) * dt * 0.3 else 0.0
	if _stuck > 1.0:
		_to = Vector2.ZERO

func _draw() -> void:
	FrostAnimalArt.draw(self, self)
