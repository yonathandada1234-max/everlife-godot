class_name ThunderWand
extends Node2D
## The Thunder Wand's piercing bolt (web zapLine): 400 long (520 charged), hits everything on the line;
## a charged bolt bursts where it ends. This node is the flash of light that stays for a moment.

const TILT := 0.78

var paths: Array = []
var width := 1.0
var ring_at := Vector2.INF   # where a charged bolt burst
var life := 0.26

static func cast(p: Node, aim: float, mult: float) -> void:
	var ch := mult >= 1.2
	var u := Vector2(cos(aim), sin(aim))
	var from: Vector2 = p.global_position
	var world: ForestWorld = p.get_tree().get_first_node_in_group("worlds")
	var reach := _blocked_at(p, from, u, 520.0 if ch else 400.0, world)
	var ends := from + Vector2(u.x * reach, u.y * reach * TILT)
	if not House.inside(from):   # a pile of branches on the way catches fire
		for d in p.get_tree().get_nodes_in_group("drops"):
			if d.id != "branch" or d.is_queued_for_deletion():
				continue
			var r := Vector2(d.position.x - from.x, (d.position.y - from.y) / TILT)
			if r.dot(u) > 10.0 and r.dot(u) < reach and absf(r.cross(u)) < 18.0 and Campfire.try_light(d, world):
				break
	for w in p.get_tree().get_nodes_in_group("puddles"):
		var r := Vector2(w.position.x - from.x, (w.position.y - from.y) / TILT)
		if (r - u * clampf(r.dot(u), 0.0, reach)).length() < w.radius:
			w.zap()
	Snd.play("zap", from, ch)
	ScreenFx.shake(8.0 if ch else 3.0)
	var targets: Array = p.get_tree().get_nodes_in_group("enemies") + p.get_tree().get_nodes_in_group("animals")
	var dmg: int = p.attack_damage(mult)
	var wide := 22.0 if ch else 12.0
	var done := []
	for o in targets:
		if not _alive(o):
			continue
		var r := Vector2(o.global_position.x - from.x, (o.global_position.y - _lift(o) - from.y) / TILT)
		var rad := _radius(o)
		if r.dot(u) > -10.0 and r.dot(u) < reach + rad and absf(r.cross(u)) < rad + wide * 0.6:
			done.append(o)
			_hit(o, dmg, u, p)
	if not done.is_empty():
		p.abilities.on_weapon_attack(done[0], dmg)
	var fx := ThunderWand.new()
	var seg := 13 if ch else 10
	var side := Vector2(-u.y, u.x)
	var main := PackedVector2Array([from + Vector2(u.x * 16.0, -20.0 + u.y * 16.0 * TILT)])
	for i in range(1, seg + 1):
		var k := 16.0 + (reach - 16.0) * i / seg
		var j := 0.0 if i == seg else (randf() - 0.5) * (36.0 if ch else 26.0)
		var q := u * k + side * j
		main.append(from + Vector2(q.x, -20.0 + q.y * TILT))
	fx.paths.append(main)
	for f in (3 if ch else 1):   # side forks
		var c: Vector2 = main[2 + randi() % (seg - 4)]
		var an := aim + (randf() - 0.5) * 1.6
		var ln := 40.0 + randf() * 50.0
		var fork := PackedVector2Array([c])
		for i in 4:
			c += Vector2(cos(an) * ln / 4.0 + (randf() - 0.5) * 10.0, (sin(an) * ln / 4.0 + (randf() - 0.5) * 10.0) * TILT)
			fork.append(c)
		fx.paths.append(fork)
	fx.width = 1.7 if ch else 1.0
	if ch:
		fx.ring_at = ends
		var splash := int(roundf(dmg * 0.6))
		for o in targets:
			if not _alive(o) or o in done:
				continue
			if Vector2(o.global_position.x - ends.x, (o.global_position.y - _lift(o) - ends.y) / TILT).length() < 75.0 + _radius(o) * 0.5:
				_hit(o, splash, u, p)
		SpellFx.burst(p.get_parent(), ends, [Color("fff7a8"), Color("cdb4ff"), Color("b07cff")], 16, 150.0, 25.0)
	p.get_parent().add_child(fx)

## How far the bolt goes: trees and the cabin stop it (and a tree catches fire).
static func _blocked_at(p: Node, from: Vector2, u: Vector2, reach: float, world: ForestWorld) -> float:
	if Cave.inside(from):
		return reach
	var block: Node = null
	for o in p.get_tree().get_nodes_in_group("trees"):
		var cr: float = o.data.get("cr", 0.0)
		if o.kind in ["bush", "char"] or o.awake or cr <= 0.0:
			continue
		var r := Vector2(o.position.x - from.x, (o.position.y - from.y) / TILT)
		if r.dot(u) >= 16.0 and r.dot(u) <= reach and absf(r.cross(u)) < cr + 4.0:
			reach = r.dot(u)
			block = o
	if block:
		block.hit_shake()
		TreeFire.burn(block, world.story)
	var k := 24.0
	while k <= reach:
		var at := from + Vector2(u.x * k, u.y * k * TILT)
		for w in p.get_tree().get_nodes_in_group("wards"):
			if w.covers(at, 4.0):
				w.hit(at)
				return k
		k += 12.0
	return reach

static func _alive(o: Node) -> bool:
	if o.hp <= 0:
		return false
	return o is Animal or not o.status.under

static func _lift(o: Node) -> float:
	return o.shot_lift() if o.has_method("shot_lift") else 0.0

static func _radius(o: Node) -> float:
	return o.shot_radius() if o.has_method("shot_lift") and o.shot_lift() > 0.0 else 24.0

static func _hit(o: Node, n: int, u: Vector2, p: Node) -> void:
	var before := FeidStones.snapshot(p)
	_blow(o, n, u, p)
	FeidStones.steal(p, before)

static func _blow(o: Node, n: int, u: Vector2, p: Node) -> void:
	o.last_hit_by = p
	n = int(roundf(n * o.status.taken()))
	var hp0: float = o.hp
	if o is Animal:
		o.hurt(n, u, p, true)
	elif o.has_method("magic_hit"):
		o.magic_hit(n, u, -1.0, p)
	else:
		o.take_hit(n, u)
	p.abilities.druid.on_weapon_hit(hp0 - maxf(0.0, o.hp))

func _ready() -> void:
	z_index = 1600

func _process(dt: float) -> void:
	life -= dt
	if life <= -0.19:
		queue_free()
		return
	queue_redraw()

var _batch: Object = self   # where this node's drawing goes: a DrawBatch while drawing (smooth edges, one GPU buffer)

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	var at := -position
	var a := maxf(0.0, life / 0.26)
	if a > 0.0:
		for layer in [[11.0, Color(124 / 255.0, 79 / 255.0, 214 / 255.0, 0.45)], [6.0, Color("cdb4ff")], [2.6, Color.WHITE]]:
			var col: Color = layer[1]
			col.a *= minf(1.0, a * 1.5)
			for i in paths.size():
				_batch.draw_polyline(Transform2D(0.0, at) * paths[i], col, layer[0] * width * (0.55 if i > 0 else 1.0))
	if ring_at != Vector2.INF:
		var k := maxf(0.0, (life + 0.19) / 0.45)
		_batch.draw_set_transform(at + ring_at, 0, Vector2(1, TILT))
		_batch.draw_circle(Vector2.ZERO, 75.0 * (1.15 - k * 0.4), Color(Color("b07cff"), k * 0.25))
		_batch.draw_arc(Vector2.ZERO, 75.0 * (1.15 - k * 0.4), 0, TAU, 40, Color(Color("d9c2ff"), k * 0.85), 5.0 * k + 1.0)
