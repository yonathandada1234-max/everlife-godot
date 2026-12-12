class_name GhostFire
extends Archer
## The fire ghost: keeps away and throws fireballs that set you burning (web GH 'fire').

var kind := "fire"
var buffed := false
var burst_done := false

func _enemy_ready() -> void:
	super()
	max_hp = int(GhostCommon.numbers()["hp"])
	hp = max_hp
	dmm = float(GhostCommon.numbers()["fire_dmm"])
	fiery = true
	add_to_group("ghosts")
	add_to_group("reaper_lights")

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

func _physics_process(dt: float) -> void:
	super(dt)
	GhostCommon.burst_on_death(self)

func reaper_lights(add: Callable) -> void:
	GhostCommon.light(self, add)

func _draw() -> void:
	if st == "aim" and hp > 0:   # web drawTele
		draw_dashed_line(Vector2.ZERO, Vector2(ax * 320.0, ay * 320.0 * TILT), Color(0.8, 0.27, 0.2, 0.3 + (0.8 - t) * 0.6), 5.0, 12.0)
	GhostArt.draw(self, self)
