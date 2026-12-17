class_name Projectile
extends Node2D
## A player's arrow or fireball (web fire(), updProj0(), drawProj()). Fire sets trees and foes alight,
## lights piles of branches, and a charged fireball bursts.

const TILT := 0.78
const INK := Color("2e2418")

var owner_player: Node
var fire := false
var charge_mult := 1.0   # web q.m
var vel := Vector2.ZERO
var life := 0.75
var angle := 0.0
var ammo := ""   # a special arrow (see Ammo)

static func shoot(p: Node, aim: float, is_fire: bool, mult: float) -> void:
	var q := Projectile.new()
	q.owner_player = p
	q.fire = is_fire
	q.charge_mult = mult
	q.angle = aim
	var speed := 430.0 if is_fire else 600.0
	q.vel = Vector2(cos(aim) * speed, sin(aim) * speed * TILT)
	q.life = (0.85 if is_fire else 0.75) + (mult - 1.0) * 0.25
	q.position = p.global_position + Vector2(cos(aim) * 18.0, sin(aim) * 18.0 * TILT)
	if not is_fire and p.state.bag.weapon_id() == "bow":
		q.ammo = Ammo.loosed(p)
	Snd.play("fire" if is_fire else "bow", p.global_position)
	p.get_parent().add_child(q)

func _ready() -> void:
	add_to_group("projectiles")

func _off(o: Vector2, dy := 0.0) -> float:
	return Vector2(position.x - o.x, (position.y - o.y + dy) / TILT).length()

func _physics_process(dt: float) -> void:
	if DialogBox.is_open or is_queued_for_deletion():
		return
	position += vel * dt
	life -= dt
	queue_redraw()
	var hit: Node = null
	var dead := life <= 0.0 or _blocked()
	if not dead:
		hit = _target()
		if hit:
			dead = true
			_strike(hit)
	if dead:
		if not fire and hit == null and life <= 0.0:   # flew its whole range: it drops and sticks in the ground
			StuckArrows.drop(self, position, vel, _tip())
		if fire and charge_mult >= 1.2:
			Blast.explode(self, hit)
		elif fire:
			Snd.play("fimp", global_position)
		queue_free()

## Trees, the cabin, the walls of the house, and branches a fireball lights.
func _blocked() -> bool:
	var world: ForestWorld = get_tree().get_first_node_in_group("worlds")
	for o in get_tree().get_nodes_in_group("trees"):
		if o.kind in ["bush", "char"] or o.awake:
			continue
		var cr: float = o.data.get("cr", 0.0)
		if cr > 0.0 and _off(o.position) < cr + 3.0:
			o.hit_shake()
			if fire:
				TreeFire.burn(o, world.story)
			return true
	if Cave.inside(position):
		return not Cave.walk(position)
	if Tomb.inside(position):
		return not Tomb.walk(position)
	if House.inside(position):
		return not HomeFurnishing._walk(position)
	for w in get_tree().get_nodes_in_group("wards"):
		if w.covers(position, 4.0):
			w.hit(position)
			return true
	if fire:
		for d in get_tree().get_nodes_in_group("drops"):
			if d.id == "branch" and not d.is_queued_for_deletion() and _off(d.position) < 22.0:
				return Campfire.try_light(d, world)
	return false

func _target() -> Node:
	for o in get_tree().get_nodes_in_group("enemies"):
		if o.hp <= 0 or o.status.under:
			continue
		if _off(o.global_position, o.shot_lift()) < o.shot_radius():
			return o
	for a in get_tree().get_nodes_in_group("animals"):
		if a.hp > 0 and _off(a.global_position) < (26.0 if a.deer else 17.0):
			return a
	return null

func _strike(o: Node) -> void:
	var p := owner_player
	if not is_instance_valid(p):
		return
	var dmg: int = p.attack_damage(charge_mult)
	if ammo != "":
		dmg = maxi(1, int(roundf(dmg * float(Ammo.of(ammo)["dmg_mult"]))))
	if fire:
		dmg = maxi(1, int(roundf(dmg * Weather.fire_mult(o.global_position))))
	var dir := Vector2(cos(angle), sin(angle))
	o.last_hit_by = p
	var before := FeidStones.snapshot(p)
	if not fire:
		Snd.play("hit_arrow", o.global_position)
		o.quiet_hit = true
	if o is Animal:
		o.hurt(dmg, dir, p, fire)
	else:
		if o is FrostAnimal:
			o.burnt = fire
		var hp0: float = o.hp
		o.take_hit(int(roundf(dmg * o.status.taken())), dir)
		p.abilities.druid.on_weapon_hit(hp0 - maxf(0.0, o.hp))
		p.abilities.on_weapon_attack(o, dmg)
		if hp0 > o.hp:
			Ammo.land(ammo, o, p)
	FeidStones.steal(p, before)
	if fire:
		Burning.ignite(o, p)

func _tip() -> Color:
	return Color("8ed04a" if ammo == "parrow" else ("b0396a" if ammo == "warrow" else "cfd2d0"))

var _batch: Object = self

func _draw() -> void:
	_batch = DrawBatch.new(self)
	_paint()
	_batch.flush()
	_batch = self

func _paint() -> void:
	_batch.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.38))
	_batch.draw_circle(Vector2.ZERO, 7.0 if fire else 5.0, Color(INK, 0.22))
	if not fire:
		_batch.draw_set_transform(Vector2(0, -20), vel.angle(), Vector2.ONE)
		_batch.draw_line(Vector2(-15, 0), Vector2(9, 0), INK, 4.0)
		_batch.draw_line(Vector2(-15, 0), Vector2(9, 0), Color("d9c9a0"), 2.0)
		SkelArt.poly(_batch, [[9, -4], [17, 0], [9, 4]], _tip())
		_batch.draw_line(Vector2(-15, 0), Vector2(-19, -4), Color("c4553d"), 2.4)
		_batch.draw_line(Vector2(-15, 0), Vector2(-19, 4), Color("c4553d"), 2.4)
		return
	_batch.draw_set_transform(Vector2(0, -20))
	for k in [3, 2, 1]:
		_batch.draw_circle(-vel * k * 0.014, 8.0 - k * 1.4, Color(Color("e0752f"), minf(1.0, 0.6 / k)))
	var r := (9.0 + sin(Time.get_ticks_msec() / 50.0) * 1.2) * pow(charge_mult, 0.65)
	_batch.draw_circle(Vector2.ZERO, r, Color("e0752f"))
	_batch.draw_arc(Vector2.ZERO, r, 0, TAU, 24, INK, 2.0)
	_batch.draw_circle(Vector2.ZERO, r * 0.55, Color("f6d35c"))
