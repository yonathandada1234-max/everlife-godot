class_name GhostFrost
extends Skeleton
## The frost ghost: rushes in with claws; a wound from it slows the legs (web GH 'frost').

var kind := "frost"
var buffed := false
var burst_done := false

func _enemy_ready() -> void:
	super()
	max_hp = int(GhostCommon.numbers()["hp"])
	hp = max_hp
	dmm = 1.0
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

func _on_landed(q: Node2D) -> void:
	if q.is_in_group("players"):
		Afflictions.of(q).freeze_legs(2.6)
		Snd.play("icex", global_position)

func _physics_process(dt: float) -> void:
	super(dt)
	GhostCommon.burst_on_death(self)

func reaper_lights(add: Callable) -> void:
	GhostCommon.light(self, add)

func _paint() -> void:
	if st == "wind":   # web drawFTele
		var a0 := atan2(ay, ax)
		var pts := PackedVector2Array([Vector2.ZERO])
		for i in 13:
			var an := a0 - 1.2 + 2.4 * i / 12.0
			pts.append(Vector2(cos(an) * 66.0, sin(an) * 66.0 * TILT))
		_batch.draw_colored_polygon(pts, Color(0.8, 0.27, 0.2, 0.15 + (0.4 - t) * 1.05))
		pts.append(pts[0])
		_batch.draw_polyline(pts, Color(0.8, 0.27, 0.2, 0.7), 2.5)
	GhostArt.draw(_batch, self)
