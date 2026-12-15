class_name FrostAnimal
extends Skeleton
## The shaggy snow crab and the long-necked snow horse (web FA, updFA, drawFA). They wander in peace and
## only fight back when struck; they leave meat, cooked if it was fire that killed them.

var kind := "crab"
var burnt := false          # killed by fire: the meat comes cooked
var _roam := FrostRoam.new()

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
	add_to_group("frost_reset")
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
	_roam.clear()

## The player died or came back (web faReset).
func reset() -> void:
	global_position = home
	hp = max_hp
	st = "chase"
	cd = 1.0
	kx = 0.0
	ky = 0.0
	ag = 0.0
	dead = 0.0
	foe = null
	status.clear()
	mark_rewarded()
	_on_respawn()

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
	if _roam.step(self, dt, float(info()["roam"]), 0.25):
		walk += dt * (12.0 if kind == "crab" else 8.0)

func _paint() -> void:
	FrostAnimalArt.draw(_batch, self)
