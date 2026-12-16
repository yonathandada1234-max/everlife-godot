class_name ReflectedShot
extends Node2D
## An enemy arrow thrown back by a Reflection shield. It is not in the "arrows" group, so it can never be
## reflected again.

var feid: FeidPowers
var vel := Vector2.ZERO
var dmg := 10.0
var life := 0.9

func _physics_process(dt: float) -> void:
	if DialogBox.is_open:
		return
	position += vel * dt
	life -= dt
	for o in feid.foes():
		if AbilityWorld.dist(o.global_position, position + Vector2(0, 20)) < o.shot_radius():
			feid.hit(o, dmg, vel.normalized())
			queue_free()
			return
	if life <= 0.0:
		queue_free()

func _draw() -> void:
	var back := -vel.normalized()
	draw_line(back * 18.0, -back * 8.0, Color("aa96ff"), 4.0, true)
	draw_circle(-back * 8.0, 4.0, Color("e6dcff"))
