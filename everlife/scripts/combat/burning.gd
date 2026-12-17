class_name Burning
extends Node2D
## A foe or animal on fire (web burnOn, updBurn, drawFlames): small damage every second for four
## seconds. Child of whatever burns.

const INK := Color("2e2418")
var left := 4.0
var tick := 1.0
var who: Node

static func ignite(target: Node, by: Node) -> void:
	if target.hp <= 0:
		return
	for c in target.get_children():
		if c is Burning and not c.is_queued_for_deletion():
			c.left = 4.0
			c.who = by
			return
	var b := Burning.new()
	b.who = by
	target.add_child(b)

func _ready() -> void:
	add_to_group("burning")

func _physics_process(dt: float) -> void:
	var o := get_parent()
	if o.hp <= 0:
		queue_free()
		return
	if DialogBox.is_open:
		return
	left -= dt
	tick -= dt
	if tick <= 0.0:
		tick = 1.0
		var mag: float = Stats.av(who.state, "mag") if is_instance_valid(who) else 0.0
		var n := maxi(1, int(roundf((3 + int(floor(mag * 0.5))) * Weather.fire_mult(o.global_position))))
		var by: Node = who if is_instance_valid(who) else null
		if o is Animal:
			o.hurt(n, Vector2.ZERO, by, true)
		else:
			o.magic_hit(n, Vector2.ZERO, 0.0, by, true)
	if left <= 0.0:
		queue_free()

func _process(_dt: float) -> void:
	queue_redraw()

func _flame(h: float, w: float, low: float, col: Color) -> void:
	var p := PackedVector2Array()
	var top := Vector2(0, -h)
	var bottom := Vector2(0, low)
	for i in 8:
		p.append(top.bezier_interpolate(top.lerp(Vector2(w, -h * 0.2), 0.67), bottom.lerp(Vector2(w, -h * 0.2), 0.67), bottom, i / 8.0))
	for i in 8:
		p.append(bottom.bezier_interpolate(bottom.lerp(Vector2(-w, -h * 0.2), 0.67), top.lerp(Vector2(-w, -h * 0.2), 0.67), top, i / 8.0))
	draw_colored_polygon(p, col)

func _draw() -> void:
	var o := get_parent()
	var now := float(Time.get_ticks_msec())
	var king := o is BoneKing
	var sc := 2.2 if king else ((1.1 if o.deer else 0.6) if o is Animal else 1.0)
	var alpha := minf(1.0, left * 1.5)
	for f in [[-6.0, -18.0, 7.0], [5.0, -28.0, 8.0], [-1.0, -38.0, 6.0]]:
		var flick := sin(now / 70.0 + f[0]) * 1.5
		var r: float = f[2]
		draw_set_transform(Vector2(f[0], f[1]) * sc, 0, Vector2(sc, sc))
		_flame(r * 1.9 + flick, r, r * 0.55, Color(240 / 255.0, 120 / 255.0, 40 / 255.0, 0.85 * alpha))
		_flame(r * 1.1 + flick * 0.5, r * 0.5, r * 0.3, Color(1.0, 215 / 255.0, 100 / 255.0, 0.95 * alpha))
	draw_set_transform(Vector2.ZERO)
	var by := -150.0 if king else ((-70.0 if o.deer else -42.0) if o is Animal else -86.0)   # the burning mark
	draw_circle(Vector2(0, by), 7.5, INK)
	draw_set_transform(Vector2(0, by))
	_flame(5.0, 4.0, 4.0, Color("ff9a3c"))
