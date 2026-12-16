class_name FrostCast
extends Node2D
## The Frost Charm (web castFrost, frostHit): a cone of cold that locks foes in ice. Bosses only slow.
## This node is the burst of the cone itself.

const TILT := 0.78
const R := 210.0
const ICE := [Color("ffffff"), Color("cdeef9"), Color("9fd6ea")]

var aim := 0.0
var _life := 0.5

static func cast(p: Player, dir: Vector2) -> void:
	var d := dir.normalized() if dir.length() > 0.0 else p.facing
	p.facing = d
	if absf(d.x) > 0.2:
		p.face_side = 1.0 if d.x > 0.0 else -1.0
	Snd.play(ItemData.gear("frostc")["cast_sound"], p.global_position)
	ScreenFx.shake(4.0)
	var w := p.get_parent()
	var cone := FrostCast.new()
	cone.aim = d.angle()
	cone.position = p.global_position
	cone.z_index = 20
	w.add_child(cone)
	var tree := p.get_tree()
	for o in AbilityWorld.foes(tree) + tree.get_nodes_in_group("animals"):
		if o.hp <= 0 or (o.is_in_group("bosses") and not o.bar_on()):
			continue
		if _inside(p, o.global_position, radius_of(o), cone.aim):
			hit(o)
	for gate in tree.get_nodes_in_group("gates"):
		if gate.story.gate_fire and _inside(p, gate.at() + Vector2(0, 30), 130.0, cone.aim):
			gate.quench()
	for pud in tree.get_nodes_in_group("puddles"):
		if _inside(p, pud.global_position, pud.radius / 0.92 * 0.7, cone.aim):
			pud.freeze()
	for k in 3:
		var a := cone.aim + (k - 1) * 0.7
		SpellFx.burst(w, p.global_position + Vector2(cos(a) * 70.0, sin(a) * 55.0), ICE, 15, 200.0, 25.0)

static func _inside(p: Player, at: Vector2, r: float, aim_at: float) -> bool:
	var v := Vector2(at.x - p.global_position.x, (at.y - p.global_position.y) / TILT)
	var d := v.length()
	return d <= R + r and (d < r + 20.0 or absf(angle_difference(v.angle(), aim_at)) < 1.1)

static func is_boss_foe(o: Node) -> bool:
	return o.is_in_group("bosses") or (o is EnemyBase and o.is_boss())

static func radius_of(o: Node) -> float:
	return 36.0 if is_boss_foe(o) else (28.0 if o is EnemyBase and o.is_big() else 20.0)

## Web frostHit().
static func hit(o: Node) -> void:
	if is_boss_foe(o):
		o.status.slow_t = 3.0
		o.status.frz_t = 0.0
	else:
		o.status.frz_t = 3.0
		o.status.slow_t = 0.0
		if o is EnemyBase and o.st == "aim":
			o.st = "idle"
	SpellFx.burst(o.get_parent(), o.global_position, ICE, 14, 120.0, 25.0)

func _process(dt: float) -> void:
	_life -= dt
	if _life <= 0.0:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var q := 1.0 - _life / 0.5
	var r := R * (0.45 + q * 0.6)
	YetiArt.wedge(self, Vector2(0, -14), aim, 1.1, r, Color(170 / 255.0, 225 / 255.0, 248 / 255.0, 0.38 * (1.0 - q)))
	var arc := PackedVector2Array()
	for i in 21:
		var a := aim - 1.1 + 2.2 * i / 20.0
		arc.append(Vector2(cos(a) * r, -14.0 + sin(a) * r * TILT))
	draw_polyline(arc, Color(235 / 255.0, 250 / 255.0, 1.0, 0.9 * (1.0 - q)), 4.0 * (1.0 - q) + 1.0)
