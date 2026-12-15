class_name Mitzi
extends Skeleton
## Mitzi, the old woman's big grumpy cat (web CAT, drawCat). Licks herself by the mountains until someone
## comes near, then fights. Granny (frost/granny.gd) moves her between "lick", "fight", "follow", "home"
## and "dead".

var mode := "lick"
var handled := false   # Granny has taken notice of the death

static func stats() -> Dictionary:
	return EnemyData.of("mitzi")

func _enemy_ready() -> void:
	super()
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 12.0
	cs.shape = circle
	add_child(cs)
	max_hp = int(stats()["hp"])
	hp = max_hp
	speed = stats()["spm"]
	dmm = stats()["dmm"]

func is_boss() -> bool:
	return true

func xp_value() -> float:
	return stats()["xp"]

func class_xp_value() -> float:
	return stats()["xp"]

func hit_kind() -> String:
	return "blood"

func hit_sound() -> String:
	return "flesh"

func hit_scale() -> float:
	return 1.4

## She never comes back.
func tick_dead(_dt: float) -> bool:
	return hp <= 0

## Only a fighting or following cat can be struck (web CATL).
func set_mode(m: String) -> void:
	mode = m
	var open := m == "lick" or m == "fight" or m == "follow"
	if open and not is_in_group("enemies"):
		add_to_group("enemies")
	elif not open and is_in_group("enemies"):
		remove_from_group("enemies")
	collision_layer = 4 if open else 0
	queue_redraw()

func _physics_process(dt: float) -> void:
	if mode == "fight" and hp > 0:
		ag = maxf(ag, 2.0)
		super(dt)

func _process(dt: float) -> void:
	if mode == "home" or mode == "dead":
		if mode == "dead":
			super(dt)
		else:
			queue_redraw()
		return
	super(dt)

func _paint() -> void:
	MitziArt.draw(_batch, self)
