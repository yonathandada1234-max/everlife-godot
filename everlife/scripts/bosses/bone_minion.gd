class_name BoneMinion
extends BoneKing
## A skeleton the Dark Wizard raises (web MN, updBX): the Bone King's hammer and moves, without the crown.

var gone := 0.0   # how long it has lain broken

static func m(key: String) -> float:
	return EnemyData.of("bone_minion")[key]

func _enemy_ready() -> void:
	home = Cave.CENTER
	max_hp = int(m("hp"))
	hp = max_hp
	hit_reach = 118.0
	st = "idle"
	cd = 1.6
	on = true
	rise = 1.3
	collision_layer = 4
	collision_mask = 0
	hammer = home + Vector2(50, 0)
	_look.boss = self
	_look.throne = false
	get_parent().add_child.call_deferred(_look)

func xp_value() -> float:
	return m("xp")

func class_xp_value() -> float:
	return m("xp")

func is_boss() -> bool:
	return false

func is_minion() -> bool:
	return true

func bar_on() -> bool:
	return false

func _drop_loot() -> void:
	for j in int(m("luz")):
		DropItem.spawn(get_parent(), global_position + Vector2((j - 1) * 16.0 + randf_range(-3, 3), 10.0 + randf_range(-4, 4)), "luz")

func remove() -> void:
	_look.queue_free()
	queue_free()

func _physics_process(dt: float) -> void:
	if hp <= 0 and not DialogBox.is_open:
		gone += dt
	super(dt)
