class_name Blast
extends Node2D
## The burst of a charged fireball (web explode, drawExpl): hurts and ignites everything near.

const TILT := 0.78
var radius := 55.0
var _left := 0.45

static func explode(q: Projectile, direct: Node) -> void:
	var p := q.owner_player
	Snd.play("fimp", q.global_position, q.charge_mult > 1.5)
	ScreenFx.shake(5.0)
	var b := Blast.new()
	b.radius = 55.0 + 45.0 * (q.charge_mult - 1.0)
	b.position = q.position
	b.z_index = 40
	q.get_parent().add_child(b)
	SpellFx.burst(q.get_parent(), q.global_position, [Color("ff9a3c"), Color("f6d35c"), Color("e0552f")], 22, 160.0, 24.0)
	if not is_instance_valid(p):
		return
	var dmg := maxi(2, int(roundf(Stats.weapon_damage(p.state) * 0.5 * q.charge_mult)))
	for o in q.get_tree().get_nodes_in_group("enemies") + q.get_tree().get_nodes_in_group("animals"):
		if o == direct or o.hp <= 0 or o.status.under:
			continue
		var v := Vector2(o.global_position.x - q.position.x, (o.global_position.y - q.position.y) / TILT)
		if v.length() >= b.radius + (25.0 if o is BoneKing else 0.0):
			continue
		o.last_hit_by = p
		var here := maxi(1, int(roundf(dmg * Weather.fire_mult(o.global_position))))
		if o is Animal:
			o.hurt(here, v.normalized(), p, true)
		else:
			o.take_hit(here, v.normalized())
		Burning.ignite(o, p)

func _process(dt: float) -> void:
	_left -= dt
	if _left <= 0.0:
		queue_free()
	queue_redraw()

func _draw() -> void:
	var k := clampf(1.0 - _left / 0.45, 0.0, 1.0)
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, TILT))
	draw_circle(Vector2.ZERO, radius * (0.4 + k * 0.6), Color(Color("f6a04a"), (1.0 - k) * 0.55))
	draw_arc(Vector2.ZERO, radius * (0.5 + k * 0.55), 0, TAU, 48, Color(Color("ffd56b"), 1.0 - k), 6.0 * (1.0 - k) + 1.0)
