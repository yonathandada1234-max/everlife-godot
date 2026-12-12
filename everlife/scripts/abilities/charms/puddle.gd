class_name Puddle
extends Node2D
## Water left on the ground (web src/puddle.js). It puts out burning. Lightning and ice on it come with
## the weapons and foes that can cause them.

const TILT := 0.78

var radius := 100.0
var left := 30.0
var _shape := PackedFloat32Array()
var _phase := randf() * 6.0
var shock := 0.0   # lightning in the water: seconds left
var _tick := 0.0

static func make(parent: Node, at: Vector2, r: float) -> void:
	var all := parent.get_tree().get_nodes_in_group("puddles")
	if all.size() >= 6:
		all[0].queue_free()
	var p := Puddle.new()
	p.position = at
	p.radius = r * 0.92
	var a := randf() * 6.0
	var b := randf() * 6.0
	for i in 36:
		var an := i / 36.0 * 6.283
		p._shape.append(0.9 + 0.07 * sin(an * 3.0 + a) + 0.05 * sin(an * 5.0 + b))
	p.z_index = -7   # on the ground, under everything that stands
	p.add_to_group("puddles")
	parent.add_child(p)
	parent.get_tree().call_group("gates", "on_water", at, p.radius)
	for fire in parent.get_tree().get_nodes_in_group("burning"):   # water puts out burning
		if p.covers(fire.get_parent().global_position):
			fire.queue_free()

## Lightning strikes the water (web pudZap): three seconds that burn everyone standing in it.
func zap() -> void:
	if shock <= 0.0:
		_tick = 0.0
		Snd.play("zap", position)
		SpellFx.ring(get_parent(), position, radius, 0.4, Color("d9c2ff"))
	shock = 3.0

func _shock_tick() -> void:
	for o in get_tree().get_nodes_in_group("enemies"):
		if o.hp > 0 and not o.status.under and covers(o.global_position):
			var who := get_tree().get_first_node_in_group("players")
			var mag: float = Stats.av(who.state, "mag") if who else 0.0
			o.magic_hit(int(roundf(9.0 * (1.0 + mag * 0.02))), Vector2.ZERO, 0.0, who, true)
	for p in get_tree().get_nodes_in_group("players"):
		if p.is_alive() and p.dash <= 0.0 and covers(p.global_position):
			p.take_damage(Vector2.ZERO, 0.0, 0.45)

func covers(at: Vector2) -> bool:
	return Vector2((at.x - position.x) / radius, (at.y - position.y) / (radius * TILT)).length() < 1.0

func _physics_process(dt: float) -> void:
	left -= dt
	if left <= 0.0:
		queue_free()
		return
	if shock > 0.0:
		shock -= dt
		_tick -= dt
		if _tick <= 0.0:
			_tick = 0.5
			_shock_tick()

func _path(k: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 36:
		var an := i / 36.0 * 6.283
		var r := radius * _shape[i] * k
		p.append(Vector2(cos(an) * r, sin(an) * r * TILT))
	return p

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var a := minf(1.0, left / 3.0)
	var edge := _path(1.0)
	draw_colored_polygon(edge, Color(52 / 255.0, 132 / 255.0, 205 / 255.0, 0.5 * a))
	edge.append(edge[0])
	draw_polyline(edge, Color(205 / 255.0, 236 / 255.0, 248 / 255.0, 0.55 * a), 2.0)
	if shock > 0.0:
		draw_colored_polygon(edge.slice(0, 36), Color(1.0, 240 / 255.0, 140 / 255.0, 0.2 * a))
		for i in 5:
			var an := fmod((floorf(t * 14.0) + i * 7.0) * 2.399, TAU)
			var r := radius * 0.15
			var zap_line := PackedVector2Array()
			for j in 5:
				zap_line.append(Vector2(cos(an) * r + randf_range(-7, 7), (sin(an) * r + randf_range(-7, 7)) * TILT))
				r += radius * 0.18
				an += randf_range(-0.3, 0.3)
			draw_polyline(zap_line, Color(1.0, 250 / 255.0, 190 / 255.0, 0.95 * a), 2.0)
	for i in 3:
		var k := fmod(t * 0.35 + i / 3.0 + _phase, 1.0)
		var ring := _path(0.25 + k * 0.7)
		ring.append(ring[0])
		draw_polyline(ring, Color(225 / 255.0, 245 / 255.0, 252 / 255.0, 0.45 * a * (1.0 - k) * 0.8), 1.4)
	draw_colored_polygon(SkelArt.ell_pts(-radius * 0.3, -radius * 0.18 * TILT, radius * 0.25, radius * 0.06), Color(1, 1, 1, 0.35 * a))
